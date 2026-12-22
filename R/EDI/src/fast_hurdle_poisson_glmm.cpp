// Zero-truncated Poisson GLMM for the count component of a hurdle Poisson GLMM.
//
// The hurdle likelihood factors into independent zi (logistic) and count
// (zero-truncated Poisson) components with separate random intercepts.
// This file handles the count component via Gauss-Hermite quadrature.
//
// Model (count component, positive observations only):
//   y_ij | u_i ~ TruncPoisson(exp(X_ij' beta + u_i)),  y_ij >= 1
//   u_i ~ N(0, sigma^2)
//
// Parameter vector: par = [beta_0, beta_1(treatment), ..., beta_{p-1}, log_sigma]
//   Total length: p + 1

#ifdef EDI_CORE_ONLY
#include "_helper_functions_core.h"
#include "result_map.h"
#else
#include "_helper_functions.h"
#include "result_map_rcpp.h"
#include <RcppEigen.h>
#endif
#include "_glmm_engine.h"
#include <cmath>
#include <vector>
#include <algorithm>
#include <numeric>
#include <limits>
#include <optional>
#include <memory>
#include <string>
#include <stdexcept>

#ifndef EDI_CORE_ONLY
using namespace Rcpp;
#endif

namespace {

// The Gauss-Hermite rule and the soft log_sigma barrier are the shared
// glmm:: versions from _glmm_engine.h (v1.0.7-TODO-54).
using GHRuleHP = glmm::GHRule;

inline double log_one_minus_exp_neg_hp(double lam, double eneg, double eta) {
	if (lam < 1e-10) return eta;
	// log1p(-x) = -x + O(x^2); at x < 1e-7 the absolute error is < 5.1e-15.
	return (eneg < 1e-7) ? -eneg : std::log1p(-eneg);
}

struct HurdlePoissonGLMMData {
	Eigen::MatrixXd X_s;
	Eigen::VectorXd y_s;
	Eigen::VectorXd weights_s;
	Eigen::VectorXd log_fact_y;
	std::vector<int> grp_start;
	std::vector<int> grp_size;
	std::vector<double> grp_weight;
	int n, p, G, max_grp_sz;
	GHRuleHP gh;

	HurdlePoissonGLMMData(
		const Eigen::Ref<const Eigen::MatrixXd>& X,
		const Eigen::Ref<const Eigen::VectorXd>& y,
		const std::vector<int>& group_id,
		int n_gh,
		const Eigen::VectorXd* row_weights = nullptr
	) : n((int)X.rows()), p((int)X.cols()), gh(glmm::gauss_hermite_rule_accurate(n_gh)) {

		std::vector<int> ord(n);
		std::iota(ord.begin(), ord.end(), 0);
		std::stable_sort(ord.begin(), ord.end(),
			[&](int a, int b){ return group_id[a] < group_id[b]; });

		X_s.resize(n, p);
		y_s.resize(n);
		weights_s.resize(n);
		log_fact_y.resize(n);
		for (int i = 0; i < n; ++i) {
			X_s.row(i) = X.row(ord[i]);
			y_s[i] = y[ord[i]];
			weights_s[i] = (row_weights != nullptr && row_weights->size() == n) ?
				std::max(0.0, (*row_weights)[ord[i]]) : 1.0;
			log_fact_y[i] = std::lgamma(y_s[i] + 1.0);
		}

		int prev = -1;
		for (int i = 0; i < n; ++i) {
			int g = group_id[ord[i]];
			if (g != prev) {
				grp_start.push_back(i);
				grp_size.push_back(1);
				grp_weight.push_back(weights_s[i]);
				prev = g;
			} else {
				grp_size.back()++;
				grp_weight.back() += weights_s[i];
			}
		}
		for (int g = 0; g < (int)grp_weight.size(); ++g) {
			grp_weight[g] /= std::max(1, grp_size[g]);
		}
		G = (int)grp_start.size();
		max_grp_sz = (G > 0) ? *std::max_element(grp_size.begin(), grp_size.end()) : 1;
	}
};

// v1.1.0-TODO-324 (2026-12-15): adaptive Gauss-Hermite quadrature. The plain rule (nodes sqrt(2) sigma x_k,
// what this kernel used with 7 nodes) does not converge on matched pairs with a large pair variance or large
// counts: there a pair's posterior for u is far narrower than its N(0, sigma^2) prior, and even 200 plain nodes
// left the treatment estimate tens of SEs from the converged value. Each pair's integral
//   I_g = int prod_i f(y_gi | u) phi(u; 0, sigma^2) du
// is now computed with the rule centred at the pair's conditional mode mu_g and scaled by
// s_g = (-h_g''(mu_g))^(-1/2), h_g(u) = sum_i log f(y_gi | u) + log phi(u; 0, sigma^2):
//   u_gk = mu_g + sqrt(2) s_g x_k,
//   I_g ~ sum_k w_k exp(x_k^2) sqrt(2) s_g phi(u_gk; 0, sigma^2) prod_i f(y_gi | u_gk)
// (mu_g = 0, s_g = sigma is the plain rule), with weights accurate in relative terms
// (glmm::gauss_hermite_rule_accurate()). Every evaluation recentres at its own parameter
// (glmm::adaptive_gh_centre(): Newton from u = 0, so the result does not depend on the evaluation history).
// The gradient is the exact gradient of this quadrature, including the terms from the centres' and scales'
// own dependence on the parameter (implicit-function derivatives of the mode, which need the third
// derivative of the zero-truncated Poisson log density, glmm::ztpoisson_d3()). The Hessian is central
// differences of that gradient (see hessian()). Two simpler schemes
// were tried and dropped: holding the centres fixed through a whole optimizer run and recentring between runs
// (on pairs with counts in the hundreds s_g is ~0.02, the fixed nodes pin each pair's mode near its old centre,
// and the alternation stalled 0.4 log-likelihood units short of the maximum), and recentring every evaluation
// but leaving out the centre terms of the gradient (at 30-40 nodes the L-BFGS line search failed outright on
// such data, and at 10-20 nodes a fifth of fits ended unconverged). The centres do not depend on the case
// weights, which multiply each pair's integrated log-likelihood (DECISION-v1.1.0-TODO-321c).
class HurdlePoissonGLMMObjective {
	const HurdlePoissonGLMMData& dat;
	// Preallocated column-major buffers: element [i + k*max_grp_sz] = obs i at node k.
	// Sized once at construction; reused across every operator() and hessian() call
	// to eliminate G*K heap allocations per optimizer step.
	std::vector<double> m_lam;   // exp(eta0[i] + u_gk)
	std::vector<double> m_eneg;  // exp(-lam[i,k]) — shared by ll and gradient
	std::vector<double> m_w;     // per-obs gradient weight accumulator
	std::vector<double> m_exp_bvals;
	std::vector<double> m_exp_eta0;
	std::vector<double> m_mu;    // per-pair quadrature centre (conditional mode of u)
	std::vector<double> m_scale; // per-pair quadrature scale s_g
	Eigen::VectorXd m_base_log_w; // log(w_k) + x_k^2, w_k the raw Gauss-Hermite weight
	Eigen::VectorXd m_b_vals;     // u_gk of the current pair
	Eigen::VectorXd m_dprior;     // d log phi(u_gk; 0, sigma^2) / d log sigma = u_gk^2 / sigma^2 - 1
	Eigen::VectorXd m_log_terms;
	Eigen::VectorXd m_post_weights;
	Eigen::VectorXd m_eta0;
	Eigen::VectorXd m_hut, m_huut, m_dmu, m_ds; // centre / scale parameter-derivatives of the current pair
	// v1.1.0-TODO-294 plan TODO-22: per-pair scores, filled by operator() only when set (post-fit).
	glmm_sandwich::ClusterScoreCapture m_capture;

	// Score and second derivative of log f(y | eta) for the zero-truncated Poisson (same guards as before).
	static inline void ztp_derivs(double y, double lam, double eneg, double& res, double& d2e) {
		if (lam > 30.0) {
			res = y - lam;
			d2e = -lam;
		} else if (lam < 1e-8) {
			res = y - 1.0;
			d2e = -lam / 2.0;
		} else {
			const double one_minus = 1.0 - eneg;
			res = y - lam / one_minus;
			d2e = -lam * (one_minus - lam * eneg) / (one_minus * one_minus);
		}
	}

	// h_g(u) up to a constant, with its first and second derivatives.
	inline void pair_log_posterior(int sz, const double* y_g, double u, double inv_s2,
	                               double& h, double& d1, double& d2) const {
		h = -0.5 * u * u * inv_s2;
		d1 = -u * inv_s2;
		d2 = -inv_s2;
		for (int i = 0; i < sz; ++i) {
			const double eta = m_eta0[i] + u;
			const double lam = std::exp(std::min(eta, 700.0));
			const double eneg = std::exp(-lam);
			h += y_g[i] * eta - lam - log_one_minus_exp_neg_hp(lam, eneg, eta);
			double res, d2e;
			ztp_derivs(y_g[i], lam, eneg, res, d2e);
			d1 += res;
			d2 += d2e;
		}
	}

	// Nodes u_gk, d log phi / d log sigma and the node log-weights (prior and Jacobian included) of pair gi.
	inline void pair_nodes(int gi, double sigma, double log_sigma) {
		const int K = (int)dat.gh.nodes.size();
		const double mu = m_mu[gi];
		const double s = m_scale[gi];
		const double inv_s2 = 1.0 / (sigma * sigma);
		const double log_jac = std::log(std::sqrt(2.0) * s) - 0.5 * std::log(2.0 * M_PI) - log_sigma;
		for (int k = 0; k < K; ++k) {
			const double b = mu + std::sqrt(2.0) * s * dat.gh.nodes[k];
			m_b_vals[k] = b;
			m_exp_bvals[k] = std::exp(std::min(b, 700.0));
			m_dprior[k] = b * b * inv_s2 - 1.0;
			m_log_terms[k] = m_base_log_w[k] + log_jac - 0.5 * b * b * inv_s2;
		}
	}

	// Fills m_lam / m_eneg for pair gi (m_eta0 must hold X_g beta) and adds the data log-likelihood to m_log_terms.
	inline void pair_forward(int sz, const double* y_g, const double* lfg) {
		const int K = (int)dat.gh.nodes.size();
		for (int i = 0; i < sz; ++i) m_exp_eta0[i] = std::exp(std::min(m_eta0[i], 700.0));
		for (int k = 0; k < K; ++k) {
			const double eb = m_exp_bvals[k];
			const double bk = m_b_vals[k];
			double* lam_k  = m_lam.data()  + k * dat.max_grp_sz;
			double* eneg_k = m_eneg.data() + k * dat.max_grp_sz;
			double ll_k = 0.0;
			for (int i = 0; i < sz; ++i) {
				const double lam = m_exp_eta0[i] * eb;
				const double eneg = std::exp(-lam);
				lam_k[i]  = lam;
				eneg_k[i] = eneg;
				const double eta_ki = m_eta0[i] + bk;
				// log(1-exp(-lam)): for tiny lam use log(lam)=eta_ki (avoids cancellation).
				ll_k += y_g[i] * eta_ki - lam - lfg[i] - log_one_minus_exp_neg_hp(lam, eneg, eta_ki);
			}
			m_log_terms[k] += ll_k;
		}
	}

public:
	explicit HurdlePoissonGLMMObjective(const HurdlePoissonGLMMData& d) : dat(d) {
		const int K = (int)d.gh.nodes.size();
		const int total = d.p + 1;
		m_lam.resize(d.max_grp_sz * K);
		m_eneg.resize(d.max_grp_sz * K);
		m_w.resize(d.max_grp_sz);
		m_exp_bvals.resize(K);
		m_exp_eta0.resize(d.max_grp_sz);
		m_mu.assign(d.G, 0.0);
		m_scale.assign(d.G, 1.0);
		m_base_log_w = d.gh.log_norm_weights.array() + 0.5 * std::log(M_PI) + d.gh.nodes.array().square();
		m_b_vals.resize(K);
		m_dprior.resize(K);
		m_log_terms.resize(K);
		m_post_weights.resize(K);
		m_eta0.resize(d.max_grp_sz);
		m_hut.resize(total);
		m_huut.resize(total);
		m_dmu.resize(total);
		m_ds.resize(total);
	}

	// Moves every pair's quadrature centre to its conditional mode at `par` and its scale to
	// (-h_g'')^(-1/2) there (glmm::adaptive_gh_centre()).
	void recentre(const Eigen::Ref<const Eigen::VectorXd>& par) {
		const int p = dat.p;
		const double sigma = std::exp(par[p]);
		const double inv_s2 = 1.0 / (sigma * sigma);
		for (int gi = 0; gi < dat.G; ++gi) {
			const int gs = dat.grp_start[gi];
			const int sz = dat.grp_size[gi];
			m_eta0.head(sz).noalias() = dat.X_s.middleRows(gs, sz) * par.head(p);
			const double* y_g = dat.y_s.data() + gs;
			double mu = 0.0, scale = sigma;
			glmm::adaptive_gh_centre([&](double u, double& h, double& d1, double& d2) {
				pair_log_posterior(sz, y_g, u, inv_s2, h, d1, d2);
			}, sigma, mu, scale);
			m_mu[gi] = mu;
			m_scale[gi] = scale;
		}
	}

	// G x (p + 1) matrix that operator() fills with each pair's weighted log-likelihood score (barrier
	// excluded; zero for a pair of weight 0); nullptr (every optimizer call) turns it off.
	void set_score_capture(Eigen::MatrixXd* score_g) { m_capture.rows = score_g; }

	double operator()(const Eigen::Ref<const Eigen::VectorXd>& par, Eigen::Ref<Eigen::VectorXd> grad) {
		recentre(par);
		const double log_sigma = par[dat.p];
		const double sigma     = std::exp(log_sigma);
		const double inv_s2    = 1.0 / (sigma * sigma);
		const int p = dat.p;
		const int K = (int)dat.gh.nodes.size();

		double total_nll = glmm::soft_barrier(log_sigma);
		grad.setZero();
		const double d = std::abs(log_sigma) - 5.0;
		if (d > 0.0) grad[p] += 20.0 * d * (log_sigma > 0 ? 1.0 : -1.0);
		m_capture.start(dat.G, p + 1);

		for (int gi = 0; gi < dat.G; ++gi) {
			const double group_weight = dat.grp_weight[gi];
			if (group_weight <= 0.0) continue;
			m_capture.begin(grad);
			const int gs = dat.grp_start[gi];
			const int sz = dat.grp_size[gi];
			m_eta0.head(sz).noalias() = dat.X_s.middleRows(gs, sz) * par.head(p);
			const double* y_g = dat.y_s.data() + gs;
			const double* lfg = dat.log_fact_y.data() + gs;

			pair_nodes(gi, sigma, log_sigma);
			pair_forward(sz, y_g, lfg);

			const double ll_g = glmm::log_sum_exp_and_weights(m_log_terms, m_post_weights);
			if (!std::isfinite(ll_g)) { grad.setZero(); return 1e100; }
			total_nll -= group_weight * ll_g;

			// Gradient: accumulate per-obs weights across all K nodes, then one GEMV per group.
			double* w_g = m_w.data();
			std::fill(w_g, w_g + sz, 0.0);
			double w_sigma = 0.0;
			// S1 = E[A_k], S2 = E[A_k sqrt(2) x_k], A_k = d(node log-integrand)/d u_gk, for the centre terms below.
			double S1 = 0.0, S2 = 0.0;

			for (int k = 0; k < K; ++k) {
				const double post_k = m_post_weights[k];
				if (post_k < 1e-15) continue;
				const double* lam_k  = m_lam.data()  + k * dat.max_grp_sz;
				const double* eneg_k = m_eneg.data() + k * dat.max_grp_sz;
				double score_sum = 0.0;
				for (int i = 0; i < sz; ++i) {
					const double lam  = lam_k[i];
					const double eneg = eneg_k[i];
					const double si   = (lam > 30.0) ? (y_g[i] - lam)
					                  : (lam < 1e-8)  ? (y_g[i] - 1.0)
					                  :                  (y_g[i] - lam / (1.0 - eneg));
					w_g[i] += post_k * si;
					score_sum += si;
				}
				w_sigma += post_k * m_dprior[k];
				const double A_k = score_sum - m_b_vals[k] * inv_s2;
				S1 += post_k * A_k;
				S2 += post_k * A_k * std::sqrt(2.0) * dat.gh.nodes[k];
			}

			const auto Xg = dat.X_s.middleRows(gs, sz);
			const Eigen::Map<const Eigen::VectorXd> w_vec(w_g, sz);
			grad.head(p).noalias() -= group_weight * (Xg.transpose() * w_vec);
			grad[p] -= group_weight * w_sigma;

			// The centre mu_g and scale s_g are functions of the parameters, so the quadrature's exact
			// gradient adds S1 dmu/dtheta + (S2 + 1/s_g) ds/dtheta (the 1/s_g from log(sqrt(2) s_g)); see
			// glmm::adaptive_gh_centre_derivatives(). These terms are derivatives of the quadrature error and
			// shrink as the rule converges, but without them the gradient is not that of the objective.
			const double mu = m_mu[gi];
			double sum_d2 = 0.0, sum_d3 = 0.0;
			m_hut.setZero();
			m_huut.setZero();
			for (int i = 0; i < sz; ++i) {
				const double eta = m_eta0[i] + mu;
				const double lam = std::exp(std::min(eta, 700.0));
				double res, d2e;
				ztp_derivs(y_g[i], lam, std::exp(-lam), res, d2e);
				const double d3e = glmm::ztpoisson_d3(lam);
				m_hut.head(p).noalias() += d2e * Xg.row(i).transpose();
				m_huut.head(p).noalias() += d3e * Xg.row(i).transpose();
				sum_d2 += d2e;
				sum_d3 += d3e;
			}
			const double Hc = sum_d2 - inv_s2;
			if (std::isfinite(Hc) && Hc < 0.0) {
				m_hut[p] = 2.0 * mu * inv_s2;
				m_huut[p] = 2.0 * inv_s2;
				glmm::adaptive_gh_centre_derivatives(m_hut, m_huut, sum_d3, Hc, m_scale[gi], m_dmu, m_ds);
				grad.noalias() -= group_weight * (S1 * m_dmu + (S2 + 1.0 / m_scale[gi]) * m_ds);
			}
			m_capture.end(gi, grad);
		}
		return total_nll;
	}

	// Hessian of the (penalized) negative log-likelihood: central differences of the exact gradient above,
	// step 6e-6 max(1, |par_j|) (about the cube root of machine epsilon), symmetrized. The Louis identity this
	// replaces held the centres fixed, so it was not the derivative of the reported score (off by up to ~2e-3
	// relatively at 7 nodes); the differences are accurate to ~1e-8 relatively at every node count, cost
	// 2 (p + 1) gradient evaluations, and keep the Newton polish and the observed information consistent with
	// the likelihood the fit maximizes. NaN when a perturbed evaluation fails.
	Eigen::MatrixXd hessian(const Eigen::Ref<const Eigen::VectorXd>& par) {
		const int total = dat.p + 1;
		Eigen::MatrixXd H(total, total);
		Eigen::VectorXd x = par, g_plus(total), g_minus(total);
		for (int j = 0; j < total; ++j) {
			const double h = 6e-6 * std::max(1.0, std::abs(par[j]));
			x[j] = par[j] + h;
			const double f_plus = (*this)(x, g_plus);
			x[j] = par[j] - h;
			const double f_minus = (*this)(x, g_minus);
			x[j] = par[j];
			if (!(f_plus < 1e99) || !(f_minus < 1e99)) {
				return Eigen::MatrixXd::Constant(total, total, std::numeric_limits<double>::quiet_NaN());
			}
			// difference the barrier-free gradient: the barrier's second derivative jumps at |log_sigma| = 5,
			// where fits at the sigma -> 0 boundary sit; its Hessian is added back analytically
			g_plus[dat.p] -= glmm::soft_barrier_grad(x[dat.p] + (j == dat.p ? h : 0.0));
			g_minus[dat.p] -= glmm::soft_barrier_grad(x[dat.p] - (j == dat.p ? h : 0.0));
			H.col(j) = (g_plus - g_minus) / (2.0 * h);
		}
		H = 0.5 * (H + H.transpose());
		H(dat.p, dat.p) += glmm::soft_barrier_hessian(par[dat.p]);
		return H;
	}
};

} // namespace

// Portable core. Filters to positive-count observations (truncated Poisson
// component) and fits via optimize_fixed_likelihood, exactly mirroring
// fast_hurdle_poisson_glmm_cpp below (which becomes a thin SEXP-unwrapping
// shim over this). Preserves all hot-loop perf work in
// HurdlePoissonGLMMObjective (preallocated lam/eneg buffers, exp-sharing,
// single GEMV per group, estimate_only early return) unchanged.
static std::vector<int> hurdle_poisson_positive_rows(
    const Eigen::Ref<const Eigen::VectorXd>& y, Eigen::Index n, const double* weights) {
    std::vector<int> rows;
    rows.reserve(n);
    for (int i = 0; i < n; ++i) {
        if (y[i] > 0.0 && (!weights || weights[i] > 0.0)) rows.push_back(i);
    }
    return rows;
}

struct HurdlePoissonPositiveData {
    Eigen::MatrixXd X;
    Eigen::VectorXd y;
    Eigen::VectorXd weights;
    std::vector<int> group_id;
};

static HurdlePoissonPositiveData subset_hurdle_poisson_rows(
    const Eigen::Ref<const Eigen::MatrixXd>& X, const Eigen::Ref<const Eigen::VectorXd>& y,
    const Eigen::Ref<const Eigen::VectorXi>& group_id, const std::vector<int>& rows, const double* weights) {
    const Eigen::Index n = static_cast<Eigen::Index>(rows.size());
    HurdlePoissonPositiveData positive{
        Eigen::MatrixXd(n, X.cols()), Eigen::VectorXd(n), Eigen::VectorXd(weights ? n : 0),
        std::vector<int>(n)};
    for (Eigen::Index k = 0; k < n; ++k) {
        const int i = rows[k];
        positive.X.row(k) = X.row(i);
        positive.y[k] = y[i];
        positive.group_id[k] = group_id[i];
        if (weights) positive.weights[k] = weights[i];
    }
    return positive;
}

// v1.1.0-TODO-321: the case-weighted fit (row_weights may be null = unit weights). Each matched pair's
// marginal (integrated) log-likelihood is multiplied by the mean weight of its positive-weight rows
// (HurdlePoissonGLMMData::grp_weight; the same weighting as the get_hurdle_poisson_glmm_weighted_*
// evaluators), so integer pair weights equal replicating whole pairs. Rows with weight 0 are dropped.
static edi::ResultMap fast_hurdle_poisson_glmm_weighted_internal(
    const Eigen::Ref<const Eigen::MatrixXd>& X,
    const Eigen::Ref<const Eigen::VectorXd>& y,
    const Eigen::Ref<const Eigen::VectorXi>& group_id,
    int j_T,
    std::optional<Eigen::VectorXd> warm_start_params,
    bool smart_cold_start,
    bool estimate_only,
    int n_gh,
    int maxit,
    double eps_g,
    std::string optimization_alg,
    std::optional<Eigen::VectorXi> fixed_idx,
    std::optional<Eigen::VectorXd> fixed_values,
    std::optional<Eigen::MatrixXd> warm_start_fisher_info,
    const Eigen::VectorXd* row_weights
) {
    const int n_all = (int)X.rows();
    const int p     = (int)X.cols();
    const int total = p + 1;
    if (row_weights != nullptr) {
        if (row_weights->size() != n_all)
            throw std::invalid_argument("row_weights length must equal nrow(X)");
        if (!row_weights->allFinite() || (row_weights->array() < 0.0).any())
            throw std::invalid_argument("row_weights must be finite and nonnegative");
    }
    const double* w_ptr = row_weights ? row_weights->data() : nullptr;

    // Filter to positive-count (positive-weight) observations (truncated Poisson component)
    const auto pos_idx = hurdle_poisson_positive_rows(y, n_all, w_ptr);
    const int n_pos = (int)pos_idx.size();

    if (n_pos <= p) {
        return edi::ResultMap()
            .set("params", Eigen::VectorXd::Constant(total, std::numeric_limits<double>::quiet_NaN()))
            .set("b", Eigen::VectorXd::Constant(p, std::numeric_limits<double>::quiet_NaN()))
            .set("log_sigma", std::numeric_limits<double>::quiet_NaN())
            .set("ssq_b_T", std::numeric_limits<double>::quiet_NaN())
            .set("converged", false)
            .set("hit_iteration_cap", false)
            .set("neg_loglik", std::numeric_limits<double>::quiet_NaN())
            .set("gradient_norm", std::numeric_limits<double>::quiet_NaN())
            .set("variance_boundary_hit", std::monostate{});
    }

    const auto positive = subset_hurdle_poisson_rows(X, y, group_id, pos_idx, w_ptr);
    HurdlePoissonGLMMData dat(positive.X, positive.y, positive.group_id, n_gh,
        row_weights ? &positive.weights : nullptr);

    Eigen::VectorXd par(total);
    if (warm_start_params.has_value()) {
        if (warm_start_params->size() != total)
            throw std::invalid_argument("warm_start_params must have length ncol(X) + 1");
        if (!warm_start_params->allFinite())
            throw std::invalid_argument("warm_start_params must contain only finite values");
        par = *warm_start_params;
    } else if (smart_cold_start) {
        par.setZero();
        Eigen::VectorXd log_y = positive.y.array().log().matrix();
        Eigen::VectorXd legacy_beta = Eigen::VectorXd::Zero(p);
        if (try_safe_ols_solve(positive.X, log_y, legacy_beta)) {
            par.head(p) = legacy_beta;
        }
        par[total - 1] = -3.0;
    } else {
        par.head(p).setZero();
        par[total - 1] = -3.0;
    }

    HurdlePoissonGLMMObjective obj(dat);
    FixedParamSpec fixed_spec = make_fixed_param_spec(total, fixed_idx, fixed_values);

    Eigen::MatrixXd info_start;
    Eigen::MatrixXd* info_start_ptr = nullptr;
    if (warm_start_fisher_info.has_value()) {
        info_start = *warm_start_fisher_info;
        if (info_start.rows() != total || info_start.cols() != total)
            throw std::invalid_argument("warm_start_fisher_info must be square with ncol(X) + 1 rows");
        if (!info_start.allFinite())
            throw std::invalid_argument("warm_start_fisher_info must contain only finite values");
        info_start_ptr = &info_start;
    }

    double neg_ll = std::numeric_limits<double>::quiet_NaN();
    bool converged = false;
    int niter = maxit;
    bool hit_iteration_cap = false;
    double gradient_norm = std::numeric_limits<double>::quiet_NaN();
    FixedParamSpec covariance_spec = fixed_spec;  // plus log sigma when it is held at its boundary
    try {
        LikelihoodFitResult fit = optimize_fixed_likelihood(obj, par, fixed_spec, maxit, eps_g, optimization_alg, "lbfgs", 0, info_start_ptr);
        // Small sigma is a flat region in log sigma, so a fit can stop there without a verdict. Two cases:
        //  - the pair variance's MLE is 0: judged by the shared variance-boundary rule
        //    (DECISION-v1.1.0-TODO-324c) with log sigma held at the barrier's edge, where the barrier is 0;
        //  - the MLE is interior and the fit stalled near its start (log sigma = -3): restarted from its
        //    coefficients with a larger sigma, as the combined KK kernel below does.
        const auto certify_boundary = [&](LikelihoodFitResult& f) {
            const std::vector<EdiVarianceLowerBound> bounds{{total - 1, -glmm::kSigmaPenaltyCenter}};
            EdiVarianceBoundaryCertification bc =
                certify_variance_lower_bound(obj, f, fixed_spec, bounds, maxit, eps_g);
            if (!bc.certified) return false;
            f = bc.fit;
            covariance_spec = bc.spec;
            return true;
        };
        if (!fit.converged && !certify_boundary(fit) && fit.params.allFinite() && std::isfinite(fit.value)) {
            for (const double log_sigma_start : {-1.0, 0.5}) {
                Eigen::VectorXd from = fit.params;
                from[total - 1] = log_sigma_start;
                LikelihoodFitResult alt = optimize_fixed_likelihood(obj, apply_fixed_values(from, fixed_spec),
                    fixed_spec, maxit, eps_g, optimization_alg, "lbfgs", 0, nullptr);
                const bool usable = alt.converged || certify_boundary(alt);
                if (usable && alt.value <= fit.value + 1e-9 * std::max(1.0, std::abs(fit.value))) {
                    fit = alt;
                    break;
                }
                covariance_spec = fixed_spec;
            }
        }
        par       = fit.params;
        neg_ll    = fit.value;
        converged = std::isfinite(neg_ll) && fit.converged;
        // Same isfinite(neg_ll) gate as converged: a non-finite objective is
        // a distinct failure, not "ran out of iterations"
        // (optimizer_diagnostics_report.md TODO-4).
        hit_iteration_cap = std::isfinite(neg_ll) && fit.hit_iteration_cap;
        niter = fit.niter;
        gradient_norm = fit.gradient_norm;
    } catch (...) {
        return edi::ResultMap()
            .set("params", par)
            .set("b", par.head(p))
            .set("log_sigma", par[total - 1])
            .set("ssq_b_T", std::numeric_limits<double>::quiet_NaN())
            .set("converged", false)
            .set("hit_iteration_cap", false)
            .set("neg_loglik", std::numeric_limits<double>::quiet_NaN())
            .set("gradient_norm", std::numeric_limits<double>::quiet_NaN())
            .set("variance_boundary_hit", std::monostate{});
    }
    const bool variance_boundary_hit = glmm::glmm_variance_boundary_hit(par[total - 1]);

    const double pen         = glmm::soft_barrier(par[total - 1]);
    const double true_neg_ll = neg_ll - pen;

    // Early return: skip score/Hessian computation when only point estimates are needed.
    if (estimate_only) {
        Eigen::MatrixXd vcov_na = Eigen::MatrixXd::Constant(total, total, std::numeric_limits<double>::quiet_NaN());
        return edi::ResultMap()
            .set("params", par)
            .set("b", par.head(p))
            .set("log_sigma", par[total - 1])
            .set("ssq_b_T", std::numeric_limits<double>::quiet_NaN())
            .set("vcov", vcov_na)
            .set("converged", converged)
            .set("num_iter", niter)
            .set("hit_iteration_cap", hit_iteration_cap)
            .set("neg_loglik", true_neg_ll)
            .set("neg_ll", true_neg_ll)
            .set("loglik", std::isfinite(true_neg_ll) ? -true_neg_ll : std::numeric_limits<double>::quiet_NaN())
            .set("gradient_norm", gradient_norm)
            .set("variance_boundary_hit", variance_boundary_hit);
    }

    Eigen::VectorXd score(total);
    obj(par, score);
    score[total - 1] -= glmm::soft_barrier_grad(par[total - 1]);
    score = -score;
    Eigen::MatrixXd information = obj.hessian(par);
    information(total - 1, total - 1) -= glmm::soft_barrier_hessian(par[total - 1]);

    double ssq_b_T = std::numeric_limits<double>::quiet_NaN();
    Eigen::MatrixXd vcov = Eigen::MatrixXd::Constant(total, total, std::numeric_limits<double>::quiet_NaN());
    if (converged) {
        Eigen::MatrixXd information_free = subset_matrix(information, covariance_spec.free_idx, covariance_spec.free_idx);
        Eigen::MatrixXd cov_free = covariance_from_information(information_free);
        vcov = expand_free_covariance(total, covariance_spec, cov_free, true);
        if (j_T < p) ssq_b_T = vcov(j_T, j_T);
    }

    Eigen::MatrixXd neg_information = -information;
    return edi::ResultMap()
        .set("params", par)
        .set("b", par.head(p))
        .set("log_sigma", par[total - 1])
        .set("ssq_b_T", ssq_b_T)
        .set("vcov", vcov)
        .set("score", score)
        .set("observed_information", information)
        .set("information", information)
        .set("information_type", std::string("observed"))
        .set("hessian", neg_information)
        .set("converged", converged)
        .set("num_iter", niter)
        .set("hit_iteration_cap", hit_iteration_cap)
        .set("neg_loglik", true_neg_ll)
        .set("neg_ll", true_neg_ll)
        .set("loglik", std::isfinite(true_neg_ll) ? -true_neg_ll : std::numeric_limits<double>::quiet_NaN())
        .set("fisher_information", information)
        .set("gradient_norm", gradient_norm)
        .set("variance_boundary_hit", variance_boundary_hit);
}

// Unweighted entry point; its signature is declared by prototype in python/cpp/bindings_glmm.cpp.
edi::ResultMap fast_hurdle_poisson_glmm_internal(
    const Eigen::Ref<const Eigen::MatrixXd>& X,
    const Eigen::Ref<const Eigen::VectorXd>& y,
    const Eigen::Ref<const Eigen::VectorXi>& group_id,
    int j_T,
    std::optional<Eigen::VectorXd> warm_start_params = std::nullopt,
    bool smart_cold_start = true,
    bool estimate_only = false,
    int n_gh = 40,
    int maxit = 300,
    double eps_g = 1e-6,
    std::string optimization_alg = "lbfgs",
    std::optional<Eigen::VectorXi> fixed_idx = std::nullopt,
    std::optional<Eigen::VectorXd> fixed_values = std::nullopt,
    std::optional<Eigen::MatrixXd> warm_start_fisher_info = std::nullopt
) {
    return fast_hurdle_poisson_glmm_weighted_internal(X, y, group_id, j_T, std::move(warm_start_params),
        smart_cold_start, estimate_only, n_gh, maxit, eps_g, std::move(optimization_alg),
        std::move(fixed_idx), std::move(fixed_values), std::move(warm_start_fisher_info), nullptr);
}

// KK combined hurdle-Poisson likelihood (InferenceCountKKHurdlePoissonOneLik).
// Native port (2026-12-14): replaces the R stats::optim(BFGS)
// fit of fit_combined_hurdle(). The negative log-likelihood is the sum of
//   (a) the zero-truncated Poisson GLMM on the matched positive counts (the
//       HurdlePoissonGLMMObjective above, reused unchanged: adaptive
//       Gauss-Hermite with n_gh nodes, default 40 (v1.1.0-TODO-324), row
//       weights averaged per pair), included only when there are
//       more positive (positive-weight) matched rows than coefficients, as in
//       the R helper kk_hurdle_matched_contribution(); and
//   (b) a weighted Poisson log-likelihood on the reservoir rows.
// Parameters: [beta (p), log_sigma]. When (a) is absent log_sigma does not
// enter the likelihood and is held at its start value (what optim did: a zero
// gradient never moves it). The soft log_sigma barrier of the GLMM kernels is
// used while optimizing (as in fast_hurdle_poisson_glmm_internal) and removed
// from the reported neg_loglik, score and information. The information is the
// Hessian of the negative log-likelihood (observed information): the GLMM
// part's Hessian (central differences of its exact gradient) plus
// X_r' diag(w mu) X_r.
namespace {
class KKCombinedHurdlePoissonObjective {
	std::unique_ptr<HurdlePoissonGLMMData> m_dat;
	std::unique_ptr<HurdlePoissonGLMMObjective> m_matched;
	Eigen::MatrixXd m_Xr;
	Eigen::VectorXd m_yr, m_wr, m_lfr;
	int m_p;
	Eigen::VectorXd m_grad_m, m_eta_r, m_mu_r;

public:
	KKCombinedHurdlePoissonObjective(std::unique_ptr<HurdlePoissonGLMMData> dat,
	                                 const Eigen::Ref<const Eigen::MatrixXd>& X_res,
	                                 const Eigen::Ref<const Eigen::VectorXd>& y_res,
	                                 const Eigen::Ref<const Eigen::VectorXd>& w_res,
	                                 int p)
		: m_dat(std::move(dat)), m_Xr(X_res), m_yr(y_res), m_wr(w_res), m_p(p) {
		if (m_dat) m_matched = std::make_unique<HurdlePoissonGLMMObjective>(*m_dat);
		m_lfr.resize(m_yr.size());
		for (Eigen::Index i = 0; i < m_yr.size(); ++i) m_lfr[i] = std::lgamma(m_yr[i] + 1.0);
		m_grad_m.resize(p + 1);
	}

	bool uses_matched() const { return static_cast<bool>(m_matched); }

	// Penalized objective (barrier included when the matched part is used).
	double operator()(const Eigen::Ref<const Eigen::VectorXd>& par, Eigen::Ref<Eigen::VectorXd> grad) {
		grad.setZero();
		double total = 0.0;
		if (m_matched) {
			total = (*m_matched)(par, m_grad_m);
			if (!(total < 1e99)) { grad.setZero(); return 1e100; }
			grad = m_grad_m;
		}
		if (m_Xr.rows() > 0) {
			m_eta_r.noalias() = m_Xr * par.head(m_p);
			m_mu_r = m_eta_r.array().min(700.0).exp().matrix();
			double nll_r = 0.0;
			for (Eigen::Index i = 0; i < m_yr.size(); ++i) {
				if (m_wr[i] <= 0.0) continue;
				nll_r += m_wr[i] * (m_mu_r[i] - m_yr[i] * m_eta_r[i] + m_lfr[i]);
			}
			total += nll_r;
			const Eigen::VectorXd resid = m_wr.cwiseProduct(m_mu_r - m_yr);
			grad.head(m_p).noalias() += m_Xr.transpose() * resid;
		}
		if (!std::isfinite(total) || !grad.allFinite()) { grad.setZero(); return 1e100; }
		return total;
	}

	// Hessian of the penalized objective.
	Eigen::MatrixXd hessian(const Eigen::Ref<const Eigen::VectorXd>& par) {
		Eigen::MatrixXd H = Eigen::MatrixXd::Zero(m_p + 1, m_p + 1);
		if (m_matched) H = m_matched->hessian(par);
		if (m_Xr.rows() > 0) {
			const Eigen::VectorXd eta = m_Xr * par.head(m_p);
			const Eigen::VectorXd wmu = m_wr.cwiseProduct(eta.array().min(700.0).exp().matrix());
			H.topLeftCorner(m_p, m_p).noalias() += m_Xr.transpose() * wmu.asDiagonal() * m_Xr;
		}
		return H;
	}

	double barrier(double log_sigma) const { return m_matched ? glmm::soft_barrier(log_sigma) : 0.0; }
	double barrier_grad(double log_sigma) const { return m_matched ? glmm::soft_barrier_grad(log_sigma) : 0.0; }
	double barrier_hessian(double log_sigma) const { return m_matched ? glmm::soft_barrier_hessian(log_sigma) : 0.0; }
};
} // namespace

edi::ResultMap fast_kk_combined_hurdle_poisson_internal(
    const Eigen::Ref<const Eigen::MatrixXd>& X_matched,
    const Eigen::Ref<const Eigen::VectorXd>& y_matched,
    const Eigen::Ref<const Eigen::VectorXi>& group_id,
    const Eigen::Ref<const Eigen::VectorXd>& weights_matched,   // length 0: unweighted
    const Eigen::Ref<const Eigen::MatrixXd>& X_reservoir,
    const Eigen::Ref<const Eigen::VectorXd>& y_reservoir,
    const Eigen::Ref<const Eigen::VectorXd>& weights_reservoir, // length 0: all 1
    int j_T,
    std::optional<Eigen::VectorXd> start = std::nullopt,
    bool estimate_only = false,
    std::string optimization_alg = "lbfgs",
    int maxit = 300,
    double tol = 1e-8,
    std::optional<Eigen::VectorXi> fixed_idx = std::nullopt,
    std::optional<Eigen::VectorXd> fixed_values = std::nullopt,
    int n_gh = 40
) {
    const int p = (int)std::max(X_matched.cols(), X_reservoir.cols());
    const int total = p + 1;
    const double nan = std::numeric_limits<double>::quiet_NaN();
    if (p < 1) throw std::invalid_argument("the design must have at least one column");
    if (X_matched.rows() > 0 && X_matched.cols() != p) throw std::invalid_argument("X_matched and X_reservoir must have the same columns");
    if (X_reservoir.rows() > 0 && X_reservoir.cols() != p) throw std::invalid_argument("X_matched and X_reservoir must have the same columns");
    if (y_matched.size() != X_matched.rows() || group_id.size() != X_matched.rows())
        throw std::invalid_argument("X_matched, y_matched and group_id must have one entry per matched row");
    if (weights_matched.size() != 0 && weights_matched.size() != X_matched.rows())
        throw std::invalid_argument("weights_matched must be empty or have one entry per matched row");
    if (y_reservoir.size() != X_reservoir.rows())
        throw std::invalid_argument("y_reservoir must have one entry per reservoir row");
    if (weights_reservoir.size() != 0 && weights_reservoir.size() != X_reservoir.rows())
        throw std::invalid_argument("weights_reservoir must be empty or have one entry per reservoir row");
    if (j_T < 0 || j_T >= p) throw std::invalid_argument("j_T is a 0-based column index and must be in [0, ncol(X) - 1]");

    Eigen::VectorXd par(total);
    if (start.has_value()) {
        if (start->size() != total) throw std::invalid_argument("start must have length ncol(X) + 1");
        if (!start->allFinite()) throw std::invalid_argument("start must contain only finite values");
        par = *start;
    } else {
        par.setZero();
        par[p] = -3.0;
    }

    // Matched part: positive (and positive-weight) rows, used only when they
    // outnumber the coefficients (kk_hurdle_matched_contribution()).
    const bool weighted_m = weights_matched.size() > 0;
    const double* wm_ptr = weighted_m ? weights_matched.data() : nullptr;
    const auto pos_idx = hurdle_poisson_positive_rows(y_matched, X_matched.rows(), wm_ptr);
    std::unique_ptr<HurdlePoissonGLMMData> mdat;
    if ((int)pos_idx.size() > p) {
        const auto positive = subset_hurdle_poisson_rows(X_matched, y_matched, group_id, pos_idx, wm_ptr);
        mdat = std::make_unique<HurdlePoissonGLMMData>(positive.X, positive.y, positive.group_id, n_gh,
            weighted_m ? &positive.weights : nullptr);
    }
    Eigen::VectorXd w_res = weights_reservoir.size() > 0 ? Eigen::VectorXd(weights_reservoir)
                                                         : Eigen::VectorXd::Ones(X_reservoir.rows());
    for (Eigen::Index i = 0; i < w_res.size(); ++i) if (!std::isfinite(w_res[i]) || w_res[i] < 0.0) w_res[i] = 0.0;
    const bool matched_used = static_cast<bool>(mdat);
    KKCombinedHurdlePoissonObjective obj(std::move(mdat), X_reservoir, y_reservoir, w_res, p);

    // Without the matched part log_sigma is not identified: hold it at its start.
    std::optional<Eigen::VectorXi> fi = fixed_idx;
    std::optional<Eigen::VectorXd> fv = fixed_values;
    if (!matched_used) {
        bool already = false;
        if (fi.has_value()) for (int i = 0; i < fi->size(); ++i) if ((*fi)[i] == total) already = true;
        if (!already) {
            const int k = fi.has_value() ? (int)fi->size() : 0;
            Eigen::VectorXi fi2(k + 1);
            Eigen::VectorXd fv2(k + 1);
            for (int i = 0; i < k; ++i) { fi2[i] = (*fi)[i]; fv2[i] = (*fv)[i]; }
            fi2[k] = total;
            fv2[k] = par[p];
            fi = fi2;
            fv = fv2;
        }
    }
    FixedParamSpec fixed_spec = make_fixed_param_spec(total, fi, fv);

    const std::string alg = normalize_optimizer_algorithm(optimization_alg, "lbfgs", false);
    const Eigen::VectorXi& free_idx = fixed_spec.free_idx;
    bool ls_free = false;
    for (int i = 0; i < free_idx.size(); ++i) if (free_idx[i] == p) ls_free = true;

    auto run = [&](const std::string& a, const Eigen::VectorXd& from, LikelihoodFitResult& out) -> bool {
        try {
            out = optimize_fixed_likelihood(obj, from, fixed_spec, maxit, tol, a, "lbfgs");
            return out.params.allFinite() && std::isfinite(out.value) && out.value < 1e99;
#ifndef EDI_CORE_ONLY
        } catch (Rcpp::internal::InterruptedException&) {
            throw;
#endif
        } catch (const std::invalid_argument&) {
            throw;
        } catch (...) {
            return false;
        }
    };
    auto free_hessian_pd = [&](const Eigen::VectorXd& x) -> bool {
        const Eigen::MatrixXd Hf = subset_matrix(obj.hessian(x), free_idx, free_idx);
        if (!Hf.allFinite()) return false;
        Eigen::LLT<Eigen::MatrixXd> llt(0.5 * (Hf + Hf.transpose()));
        return llt.info() == Eigen::Success;
    };
    auto better = [](const LikelihoodFitResult& a, const LikelihoodFitResult& b) {
        // a strictly better than b (lower objective beyond rounding)
        return a.value < b.value - 1e-10 * std::max(1.0, std::abs(b.value));
    };

    // (1) The requested optimizer from the caller's start.
    LikelihoodFitResult best;
    bool have = run(alg, par, best);
    int total_iter = have ? best.niter : 0;
    // (2) The likelihood is not convex in log_sigma: it flattens to a plateau
    // as log_sigma -> -Inf (the sigma = 0 boundary) and has negative curvature
    // between the plateau and the interior optimum. Newton steps on the
    // indefinite Hessian there can stall short of the optimum, and either
    // optimizer started on the plateau stays on it. So: when the requested
    // optimizer was Newton and it did not end at a point with a positive
    // definite free Hessian, also run L-BFGS from the start; and when the best
    // fit sits near the boundary (log_sigma <= -4) or its free Hessian is not
    // positive definite (an L-BFGS stop in the negative-curvature region),
    // restart L-BFGS from its coefficients with log_sigma = -1, then 0.5 if
    // still needed. The lowest objective is kept.
    if (matched_used && ls_free) {
        if (alg != "lbfgs" && (!have || !best.converged || !free_hessian_pd(best.params))) {
            LikelihoodFitResult alt;
            if (run("lbfgs", par, alt)) {
                total_iter += alt.niter;
                if (!have || better(alt, best) || (!best.converged && alt.converged && !better(best, alt))) best = alt;
                have = true;
            }
        }
        if (have && (best.params[p] <= -4.0 || !free_hessian_pd(best.params))) {
            for (const double ls_restart : {-1.0, 0.5}) {
                Eigen::VectorXd from = best.params;
                from[p] = ls_restart;
                LikelihoodFitResult alt;
                bool back_at_boundary = false;
                if (run("lbfgs", from, alt)) {
                    total_iter += alt.niter;
                    back_at_boundary = alt.params[p] <= -4.0;
                    if (better(alt, best)) best = alt;
                }
                // done when the best is an interior local minimum, or when the
                // restart went back to the boundary (the sigma = 0 limit is the fit)
                if (back_at_boundary || (best.params[p] > -4.0 && free_hessian_pd(best.params))) break;
            }
        }
    }
    // (3) Polish: damped Newton steps on the free parameters while their
    // Hessian is positive definite, until the free gradient is at rounding
    // level. L-BFGS often stops on its relative-decrease rule with a gradient
    // of 1e-4 to 1e-3 left; this makes the returned optimum (and so the
    // estimate) independent of which optimizer got close first.
    if (have) {
        Eigen::VectorXd x = best.params;
        Eigen::VectorXd g(total), gc(total);
        double f = obj(x, g);
        Eigen::VectorXd gf = subset_vector(g, free_idx);
        int n_polish = 0;
        for (int it = 0; it < 25 && std::isfinite(f) && f < 1e99; ++it) {
            if (gf.norm() <= 1e-10 * std::max(1.0, std::abs(f))) break;
            const Eigen::MatrixXd Hf = subset_matrix(obj.hessian(x), free_idx, free_idx);
            if (!Hf.allFinite()) break;
            Eigen::LLT<Eigen::MatrixXd> llt(0.5 * (Hf + Hf.transpose()));
            if (llt.info() != Eigen::Success) break;
            const Eigen::VectorXd step = llt.solve(gf);
            if (!step.allFinite()) break;
            bool accepted = false;
            for (double t = 1.0; t > 1e-6; t *= 0.5) {
                Eigen::VectorXd cand = x;
                for (int i = 0; i < free_idx.size(); ++i) cand[free_idx[i]] -= t * step[i];
                const double fc = obj(cand, gc);
                if (!std::isfinite(fc) || fc >= 1e99 || !gc.allFinite()) continue;
                const Eigen::VectorXd gcf = subset_vector(gc, free_idx);
                if (fc < f || (fc <= f + 1e-12 * std::max(1.0, std::abs(f)) && gcf.norm() < gf.norm())) {
                    x = cand; f = fc; g = gc; gf = gcf;
                    accepted = true;
                    break;
                }
            }
            if (!accepted) break;
            ++n_polish;
        }
        if (n_polish > 0) {
            best.params = x;
            best.value = f;
            best.gradient_norm = gf.norm();
            total_iter += n_polish;
        }
        if (gf.norm() <= 1e-6 * std::max(1.0, std::abs(f)) && free_hessian_pd(x)) {
            // a stationary point with a positive definite Hessian: a local minimum
            best.converged = true;
            best.hit_iteration_cap = false;
            best.gradient_norm = gf.norm();
        }
    }

    double pen_neg_ll = have ? best.value : nan;
    if (have) par = best.params;
    const bool converged = have && std::isfinite(pen_neg_ll) && best.converged && par.allFinite();
    const bool hit_iteration_cap = have && best.hit_iteration_cap && !converged;
    const int niter = total_iter;
    const double gradient_norm = have ? best.gradient_norm : nan;
    const bool failed = !have;
    if (failed || !par.allFinite()) {
        return edi::ResultMap()
            .set("params", par)
            .set("b", par.head(p))
            .set("log_sigma", par[p])
            .set("ssq_b_T", nan)
            .set("converged", false)
            .set("num_iter", niter)
            .set("hit_iteration_cap", false)
            .set("neg_loglik", nan)
            .set("neg_ll", nan)
            .set("gradient_norm", nan)
            .set("min_eigenvalue_information", nan)
            .set("variance_boundary_hit", std::monostate{})
            .set("matched_part_used", matched_used)
            .set("optimization_alg", alg);
    }

    const double ls = par[p];
    const double neg_ll = pen_neg_ll - obj.barrier(ls);
    const bool variance_boundary_hit = matched_used && glmm::glmm_variance_boundary_hit(ls);

    Eigen::VectorXd grad(total);
    obj(par, grad);
    grad[p] -= obj.barrier_grad(ls);
    Eigen::VectorXd score = -grad;
    Eigen::MatrixXd information = obj.hessian(par);
    information(p, p) -= obj.barrier_hessian(ls);
    information = 0.5 * (information + information.transpose());

    // Free block of the information, over the parameters this fit moved
    // (caller-fixed ones and, without the matched part, log_sigma excluded).
    Eigen::MatrixXd info_free = subset_matrix(information, fixed_spec.free_idx, fixed_spec.free_idx);
    double min_eig = nan;
    if (info_free.size() > 0 && info_free.allFinite()) {
        Eigen::SelfAdjointEigenSolver<Eigen::MatrixXd> es(info_free, Eigen::EigenvaluesOnly);
        if (es.info() == Eigen::Success) min_eig = es.eigenvalues().minCoeff();
    }

    double ssq_b_T = nan;
    Eigen::MatrixXd vcov = Eigen::MatrixXd::Constant(total, total, nan);
    if (!estimate_only && converged) {
        Eigen::MatrixXd cov_free = covariance_from_information(info_free);
        vcov = expand_free_covariance(total, fixed_spec, cov_free, true);
        ssq_b_T = vcov(j_T, j_T);
    }

    return edi::ResultMap()
        .set("params", par)
        .set("b", par.head(p))
        .set("log_sigma", ls)
        .set("ssq_b_T", ssq_b_T)
        .set("vcov", vcov)
        .set("score", score)
        .set("observed_information", information)
        .set("information", information)
        .set("fisher_information", information)
        .set("information_type", std::string("observed"))
        .set("hessian", Eigen::MatrixXd(-information))
        .set("converged", converged)
        .set("num_iter", niter)
        .set("hit_iteration_cap", hit_iteration_cap)
        .set("neg_loglik", neg_ll)
        .set("neg_ll", neg_ll)
        .set("loglik", std::isfinite(neg_ll) ? -neg_ll : nan)
        .set("gradient_norm", gradient_norm)
        .set("min_eigenvalue_information", min_eig)
        .set("variance_boundary_hit", variance_boundary_hit)
        .set("matched_part_used", matched_used)
        .set("optimization_alg", alg);
}

#ifndef EDI_CORE_ONLY
namespace {
// v1.0.6-TODO-140 (4), 2026-11-19: argument checks for the exported fit.
// Without them a y of length 0, a group_id shorter than y or an out-of-range
// j_T read out of bounds (the derivative/likelihood exports already check their
// dimensions). Named hpg_* because a unity build puts several kernels'
// anonymous namespaces in one translation unit.
inline void hpg_check_kernel_inputs(SEXP y, Eigen::Index n_X, Eigen::Index p_X, Eigen::Index n_group, int j_T) {
	if (Rf_isNull(y)) {
		Rcpp::stop("fast_hurdle_poisson_glmm_cpp: y must be a numeric vector with one entry per row of X (got NULL)");
	}
	if (!Rf_isNumeric(y) && !Rf_isLogical(y)) {
		Rcpp::stop("fast_hurdle_poisson_glmm_cpp: y must be a numeric vector");
	}
	const R_xlen_t n_y = Rf_xlength(y);
	if (n_y == 0 || n_X == 0) {
		Rcpp::stop("fast_hurdle_poisson_glmm_cpp: y and X must have at least one row (y has %d entries, X has %d rows)", (int)n_y, (int)n_X);
	}
	if (n_y != (R_xlen_t)n_X || n_group != n_X) {
		Rcpp::stop("fast_hurdle_poisson_glmm_cpp: X has %d rows, y has %d entries and group_id has %d entries; they must agree",
		           (int)n_X, (int)n_y, (int)n_group);
	}
	if (j_T < 0 || j_T >= p_X) {
		Rcpp::stop("fast_hurdle_poisson_glmm_cpp: j_T is a 0-based column index and must be between 0 and ncol(X) - 1 = %d (got %d)",
		           (int)p_X - 1, j_T);
	}
}
} // namespace

static HurdlePoissonGLMMData make_hurdle_poisson_glmm_test_data(
    const Eigen::Map<Eigen::MatrixXd>& X_r, const Eigen::Map<const Eigen::VectorXd>& y,
    const Eigen::Map<Eigen::VectorXi>& group_id_r,
    const Eigen::Map<const Eigen::VectorXd>* weights, Eigen::Index params_size, int n_gh) {
	if (X_r.rows() != y.size() || X_r.rows() != group_id_r.size() || (weights && X_r.rows() != weights->size())) {
		if (weights) {
			Rcpp::stop("Dimension mismatch: X_r has %d rows, y_r has %d elements, group_id_r has %d elements, weights_r has %d elements",
			           X_r.rows(), y.size(), group_id_r.size(), weights->size());
		}
		Rcpp::stop("Dimension mismatch: X_r has %d rows, y_r has %d elements, group_id_r has %d elements",
		           X_r.rows(), y.size(), group_id_r.size());
	}
	if (params_size != X_r.cols() + 1) {
		Rcpp::stop("params must have length ncol(X_r) + 1 (got %d, expected %d)", params_size, X_r.cols() + 1);
	}
	const double* row_weights = weights ? weights->data() : nullptr;
	const auto pos_idx = hurdle_poisson_positive_rows(y, X_r.rows(), row_weights);
	const auto positive = subset_hurdle_poisson_rows(X_r, y, group_id_r, pos_idx, row_weights);
	return HurdlePoissonGLMMData(positive.X, positive.y, positive.group_id, n_gh,
		weights ? &positive.weights : nullptr);
}

// Refs: v1.1.0-TODO-294 plan TODO-22
//' Cluster Sandwich Parts of the Hurdle-Poisson GLMM Positive Part (C++)
//'
//' The pieces of the cluster (CR0 / CR1) sandwich of the zero-truncated Poisson random-intercept
//' likelihood of \code{fast_hurdle_poisson_glmm_cpp()} (its positive-count rows, adaptive
//' Gauss-Hermite) at \code{params}: one score row per group that has a positive count (written by the
//' kernel's own gradient loop; the soft log-sigma barrier left out), the observed information and its
//' inverse. log sigma is held at its estimate when |log sigma| >= 5 or when the full information is not
//' positive definite.
//'
//' @param X_r,y_r,group_id_r,n_gh As in \code{fast_hurdle_poisson_glmm_cpp()} (all rows; the zero counts
//'   are dropped here as there).
//' @param params \code{c(beta, log_sigma)}.
//' @return A list as \code{fast_ordinal_clmm_sandwich_parts_cpp()} (\code{model =
//'   "hurdle_poisson_glmm"}); \code{cluster_ids} are the sorted ids of the groups with a positive count.
//' @keywords internal
//' @noRd
// [[Rcpp::export]]
List hurdle_poisson_glmm_cluster_sandwich_parts_cpp(const Eigen::Map<Eigen::MatrixXd>& X_r, SEXP y_r, const Eigen::Map<Eigen::VectorXi>& group_id_r, const Eigen::Map<Eigen::VectorXd>& params, int n_gh = 40) {
	NumericVector y_r_r_coerced(y_r); Eigen::Map<const Eigen::VectorXd> y_r_vec_coerced(y_r_r_coerced.begin(), y_r_r_coerced.size());
	const auto dat = make_hurdle_poisson_glmm_test_data(X_r, y_r_vec_coerced, group_id_r,
	                                                    nullptr, params.size(), n_gh);
	std::vector<int> pos_gid;
	for (int i = 0; i < X_r.rows(); ++i) if (y_r_vec_coerced[i] > 0.0) pos_gid.push_back(group_id_r[i]);
	HurdlePoissonGLMMObjective obj(dat);
	const Eigen::VectorXd par = params;
	Eigen::MatrixXd score_g;
	Eigen::VectorXd grad(params.size());
	obj.set_score_capture(&score_g);
	obj(par, grad);
	obj.set_score_capture(nullptr);
	const Eigen::MatrixXd H = obj.hessian(par);
	return edi::to_rcpp_list(glmm_sandwich::cluster_sandwich_parts("hurdle_poisson_glmm", score_g, H,
		glmm_sandwich::log_variance_at_boundary(par[X_r.cols()]),
		glmm_sandwich::sorted_unique_ids(pos_gid, (int)pos_gid.size())));
}

// [[Rcpp::export]]
Eigen::VectorXd get_hurdle_poisson_glmm_score_cpp(const Eigen::Map<Eigen::MatrixXd>& X_r, SEXP y_r, const Eigen::Map<Eigen::VectorXi>& group_id_r, const Eigen::Map<Eigen::VectorXd>& params, int n_gh = 40) {
	NumericVector y_r_r_coerced(y_r); Eigen::Map<const Eigen::VectorXd> y_r_vec_coerced(y_r_r_coerced.begin(), y_r_r_coerced.size());
	const auto dat = make_hurdle_poisson_glmm_test_data(X_r, y_r_vec_coerced, group_id_r,
	                                                    nullptr, params.size(), n_gh);
	HurdlePoissonGLMMObjective obj(dat);
	Eigen::VectorXd grad(params.size());
	obj(params, grad);
	grad[X_r.cols()] -= glmm::soft_barrier_grad(params[X_r.cols()]);
	return -grad;
}

// [[Rcpp::export]]
Eigen::VectorXd get_hurdle_poisson_glmm_weighted_score_cpp(const Eigen::Map<Eigen::MatrixXd>& X_r, SEXP y_r, const Eigen::Map<Eigen::VectorXi>& group_id_r, SEXP weights_r, const Eigen::Map<Eigen::VectorXd>& params, int n_gh = 40) {
	NumericVector weights_r_r_coerced(weights_r); Eigen::Map<const Eigen::VectorXd> weights_r_vec_coerced(weights_r_r_coerced.begin(), weights_r_r_coerced.size());
	NumericVector y_r_r_coerced(y_r); Eigen::Map<const Eigen::VectorXd> y_r_vec_coerced(y_r_r_coerced.begin(), y_r_r_coerced.size());
	const auto dat = make_hurdle_poisson_glmm_test_data(X_r, y_r_vec_coerced, group_id_r,
	                                                    &weights_r_vec_coerced, params.size(), n_gh);
	HurdlePoissonGLMMObjective obj(dat);
	Eigen::VectorXd grad(params.size());
	obj(params, grad);
	grad[X_r.cols()] -= glmm::soft_barrier_grad(params[X_r.cols()]);
	return -grad;
}

// [[Rcpp::export]]
Eigen::MatrixXd get_hurdle_poisson_glmm_hessian_cpp(const Eigen::Map<Eigen::MatrixXd>& X_r, SEXP y_r, const Eigen::Map<Eigen::VectorXi>& group_id_r, const Eigen::Map<Eigen::VectorXd>& params, int n_gh = 40) {
	NumericVector y_r_r_coerced(y_r); Eigen::Map<const Eigen::VectorXd> y_r_vec_coerced(y_r_r_coerced.begin(), y_r_r_coerced.size());
	const auto dat = make_hurdle_poisson_glmm_test_data(X_r, y_r_vec_coerced, group_id_r,
	                                                    nullptr, params.size(), n_gh);
	HurdlePoissonGLMMObjective obj(dat);
	Eigen::MatrixXd information = obj.hessian(params);
	information(X_r.cols(), X_r.cols()) -= glmm::soft_barrier_hessian(params[X_r.cols()]);
	return -information;
}

// [[Rcpp::export]]
Eigen::MatrixXd get_hurdle_poisson_glmm_weighted_hessian_cpp(const Eigen::Map<Eigen::MatrixXd>& X_r, SEXP y_r, const Eigen::Map<Eigen::VectorXi>& group_id_r, SEXP weights_r, const Eigen::Map<Eigen::VectorXd>& params, int n_gh = 40) {
	NumericVector weights_r_r_coerced(weights_r); Eigen::Map<const Eigen::VectorXd> weights_r_vec_coerced(weights_r_r_coerced.begin(), weights_r_r_coerced.size());
	NumericVector y_r_r_coerced(y_r); Eigen::Map<const Eigen::VectorXd> y_r_vec_coerced(y_r_r_coerced.begin(), y_r_r_coerced.size());
	const auto dat = make_hurdle_poisson_glmm_test_data(X_r, y_r_vec_coerced, group_id_r,
	                                                    &weights_r_vec_coerced, params.size(), n_gh);
	HurdlePoissonGLMMObjective obj(dat);
	Eigen::MatrixXd information = obj.hessian(params);
	information(X_r.cols(), X_r.cols()) -= glmm::soft_barrier_hessian(params[X_r.cols()]);
	return -information;
}

// [[Rcpp::export]]
double get_hurdle_poisson_glmm_neg_loglik_cpp(const Eigen::Map<Eigen::MatrixXd>& X_r, SEXP y_r, const Eigen::Map<Eigen::VectorXi>& group_id_r, const Eigen::Map<Eigen::VectorXd>& params, int n_gh = 40) {
	NumericVector y_r_r_coerced(y_r); Eigen::Map<const Eigen::VectorXd> y_r_vec_coerced(y_r_r_coerced.begin(), y_r_r_coerced.size());
	const auto dat = make_hurdle_poisson_glmm_test_data(X_r, y_r_vec_coerced, group_id_r,
	                                                    nullptr, params.size(), n_gh);
	HurdlePoissonGLMMObjective obj(dat);
	return likelihood_value(obj, params) - glmm::soft_barrier(params[X_r.cols()]);
}

// [[Rcpp::export]]
double get_hurdle_poisson_glmm_weighted_neg_loglik_cpp(const Eigen::Map<Eigen::MatrixXd>& X_r, SEXP y_r, const Eigen::Map<Eigen::VectorXi>& group_id_r, SEXP weights_r, const Eigen::Map<Eigen::VectorXd>& params, int n_gh = 40) {
	NumericVector weights_r_r_coerced(weights_r); Eigen::Map<const Eigen::VectorXd> weights_r_vec_coerced(weights_r_r_coerced.begin(), weights_r_r_coerced.size());
	NumericVector y_r_r_coerced(y_r); Eigen::Map<const Eigen::VectorXd> y_r_vec_coerced(y_r_r_coerced.begin(), y_r_r_coerced.size());
	const auto dat = make_hurdle_poisson_glmm_test_data(X_r, y_r_vec_coerced, group_id_r,
	                                                    &weights_r_vec_coerced, params.size(), n_gh);
	HurdlePoissonGLMMObjective obj(dat);
	return likelihood_value(obj, params) - glmm::soft_barrier(params[X_r.cols()]);
}

// [[Rcpp::export]]
List fast_hurdle_poisson_glmm_cpp( const Eigen::Map<Eigen::MatrixXd>& X_r,
		SEXP y_r,
		const Eigen::Map<Eigen::VectorXi>& group_id_r,
		int j_T,
		Nullable<NumericVector> warm_start_params = R_NilValue,
		bool smart_cold_start = true,
		bool estimate_only = false,
		int n_gh = 40,
		int maxit = 300,
		double eps_g = 1e-6,
		std::string optimization_alg = "lbfgs",
		Rcpp::Nullable<Rcpp::IntegerVector> fixed_idx = R_NilValue,
		Rcpp::Nullable<Rcpp::NumericVector> fixed_values = R_NilValue,
		Rcpp::Nullable<Rcpp::NumericMatrix> warm_start_fisher_info = R_NilValue,
		Rcpp::Nullable<Rcpp::NumericVector> row_weights = R_NilValue) {

	hpg_check_kernel_inputs(y_r, X_r.rows(), X_r.cols(), group_id_r.size(), j_T);
	// See fast_logistic_regression_with_var_cpp for why y_r is coerced here
	// rather than taken as a direct Eigen::Map.
	NumericVector y_vec(y_r);
	Eigen::Map<const Eigen::VectorXd> y(y_vec.begin(), y_vec.size());
	// v1.1.0-TODO-321: optional case weights (see fast_hurdle_poisson_glmm_weighted_internal).
	std::optional<Eigen::VectorXd> row_weights_opt = nullable_to_optional<Eigen::VectorXd>(row_weights);
	if (row_weights_opt.has_value() && row_weights_opt->size() != X_r.rows()) {
		Rcpp::stop("row_weights length (%d) must equal nrow(X) (%d)", (int)row_weights_opt->size(), (int)X_r.rows());
	}
	edi::ResultMap res;
	try {
		res = fast_hurdle_poisson_glmm_weighted_internal(
			X_r, y, group_id_r, j_T,
			nullable_to_optional<Eigen::VectorXd>(warm_start_params),
			smart_cold_start, estimate_only, n_gh, maxit, eps_g, optimization_alg,
			nullable_to_optional<Eigen::VectorXi>(fixed_idx),
			nullable_to_optional<Eigen::VectorXd>(fixed_values),
			nullable_to_optional<Eigen::MatrixXd>(warm_start_fisher_info),
			row_weights_opt.has_value() ? &(*row_weights_opt) : nullptr);
	} catch (const std::invalid_argument& e) {
		Rcpp::stop(e.what());
	}

	List out = edi::to_rcpp_list(res);
	if (res.get_if<std::monostate>("variance_boundary_hit") != nullptr) {
		out["variance_boundary_hit"] = NA_LOGICAL;
	}
	return out;
}
// [[Rcpp::export]]
List fast_kk_combined_hurdle_poisson_cpp(const Eigen::Map<Eigen::MatrixXd>& X_matched,
		SEXP y_matched,
		const Eigen::Map<Eigen::VectorXi>& group_id,
		const Eigen::Map<Eigen::MatrixXd>& X_reservoir,
		SEXP y_reservoir,
		int j_T,
		Rcpp::Nullable<Rcpp::NumericVector> weights_matched = R_NilValue,
		Rcpp::Nullable<Rcpp::NumericVector> weights_reservoir = R_NilValue,
		Rcpp::Nullable<Rcpp::NumericVector> start = R_NilValue,
		bool estimate_only = false,
		std::string optimization_alg = "lbfgs",
		int maxit = 300,
		double tol = 1e-8,
		Rcpp::Nullable<Rcpp::IntegerVector> fixed_idx = R_NilValue,
		Rcpp::Nullable<Rcpp::NumericVector> fixed_values = R_NilValue,
		int n_gh = 40) {
	NumericVector ym(y_matched), yr(y_reservoir);
	Eigen::Map<const Eigen::VectorXd> ym_e(ym.begin(), ym.size()), yr_e(yr.begin(), yr.size());
	Eigen::VectorXd wm = weights_matched.isNotNull() ? Rcpp::as<Eigen::VectorXd>(weights_matched.get()) : Eigen::VectorXd();
	Eigen::VectorXd wr = weights_reservoir.isNotNull() ? Rcpp::as<Eigen::VectorXd>(weights_reservoir.get()) : Eigen::VectorXd();
	edi::ResultMap res;
	try {
		res = fast_kk_combined_hurdle_poisson_internal(
			X_matched, ym_e, group_id, wm, X_reservoir, yr_e, wr, j_T,
			nullable_to_optional<Eigen::VectorXd>(start), estimate_only, optimization_alg, maxit, tol,
			nullable_to_optional<Eigen::VectorXi>(fixed_idx),
			nullable_to_optional<Eigen::VectorXd>(fixed_values), n_gh);
	} catch (const std::invalid_argument& e) {
		Rcpp::stop("fast_kk_combined_hurdle_poisson_cpp: %s", e.what());
	}
	List out = edi::to_rcpp_list(res);
	if (res.get_if<std::monostate>("variance_boundary_hit") != nullptr) {
		out["variance_boundary_hit"] = NA_LOGICAL;
	}
	return out;
}

#endif // EDI_CORE_ONLY
