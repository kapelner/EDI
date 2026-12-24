// Poisson GLMM for KK designs via adaptive Gauss-Hermite quadrature (DECISION-v1.1.0-TODO-324a).
//
// Model:  log E[Y_ij | u_i] = X_ij' beta + u_i
//   u_i ~ N(0, sigma^2)    (random intercept per matched pair / singleton)
//   y_ij in {0, 1, 2, ...} count responses
//   X includes an intercept column
//
// Parameter vector: par = [beta_0, beta_1(treatment), ..., beta_{p-1}, log_sigma]
//   Total length: p + 1

// EDI_CORE_ONLY (defined by the Python/pybind11 build, see
// metadata/finished_features/v1_0_0/python_bindings_package_spec.md): this file has no
// separate *_internal function historically -- the fit logic lived directly
// inside the [[Rcpp::export]] wrapper below. It has been split so
// fast_poisson_glmm_internal is portable (Eigen/std::optional in, a plain
// edi::ResultMap out) and callable from a Python binding with zero R/Rcpp
// dependency; the exported wrapper is now a thin SEXP-conversion shim over
// it, guarded out entirely under EDI_CORE_ONLY since pybind11 calls the
// internal function directly instead.
#ifdef EDI_CORE_ONLY
#include "_helper_functions_core.h"
#include "result_map.h"
#else
#include "_helper_functions.h"
#include "result_map_rcpp.h"
#include <RcppEigen.h>
#endif
#include "internal_fn_decls.h"
#include "_glmm_engine.h"
#include <cmath>
#include <vector>
#include <algorithm>
#include <numeric>
#include <limits>
#include <stdexcept>

#ifndef EDI_CORE_ONLY
using namespace Rcpp;
#endif

namespace {

// The Gauss-Hermite rule and the soft log_sigma barrier are the shared
// glmm:: versions from _glmm_engine.h (v1.0.7-TODO-54).
using GHRuleP = glmm::GHRule;

inline double log_sum_exp_p(const Eigen::VectorXd& x) {
	const double m = x.maxCoeff();
	if (!std::isfinite(m)) return m;
	return m + std::log((x.array() - m).exp().sum());
}

inline Eigen::ArrayXd clamp_eta_pg(const Eigen::ArrayXd& eta) {
	return eta.min(700.0);
}

struct PoissonGLMMData {
	Eigen::MatrixXd X_s;
	Eigen::VectorXd y_s;
	Eigen::VectorXd log_fact_y;  // precomputed log(y!) = lgamma(y+1)
	// Case weights (DECISION-v1.1.0-TODO-321c): each group's integrated log-likelihood is multiplied by
	// its group weight grp_w[g] (outside the integral; glmm::cluster_case_weights(): the mean of the
	// group's row weights, the caller having dropped zero-weight rows). w_s is grp_w expanded to the
	// group's rows, used only by terms linear in the per-row derivatives. All 1.0 when unweighted.
	Eigen::VectorXd w_s;
	std::vector<double> grp_w;
	std::vector<int> grp_start;
	std::vector<int> grp_size;
	int n, p, G;
	GHRuleP gh;

	PoissonGLMMData(
		const Eigen::Ref<const Eigen::MatrixXd>& X,
		const Eigen::Ref<const Eigen::VectorXd>& y,
		const std::vector<int>& group_id,
		int n_gh,
		const Eigen::VectorXd* row_weights = nullptr
	) : n(X.rows()), p(X.cols()), gh(glmm::gauss_hermite_rule_accurate(n_gh)) {

		std::vector<int> ord(n);
		std::iota(ord.begin(), ord.end(), 0);
		std::stable_sort(ord.begin(), ord.end(),
			[&](int a, int b){ return group_id[a] < group_id[b]; });

		X_s.resize(n, p);
		y_s.resize(n);
		log_fact_y.resize(n);
		w_s.resize(n);
		for (int i = 0; i < n; ++i) {
			X_s.row(i) = X.row(ord[i]);
			y_s[i] = y[ord[i]];
			log_fact_y[i] = std::lgamma(y_s[i] + 1.0);
		}

		int prev = -1;
		for (int i = 0; i < n; ++i) {
			int g = group_id[ord[i]];
			if (g != prev) {
				grp_start.push_back(i);
				grp_size.push_back(1);
				prev = g;
			} else {
				grp_size.back()++;
			}
		}
		G = (int)grp_start.size();
		if (row_weights) {
			std::vector<double> w_sorted(n);
			for (int i = 0; i < n; ++i) w_sorted[i] = (*row_weights)[ord[i]];
			grp_w = glmm::cluster_case_weights(w_sorted.data(), grp_start, grp_size);
		} else {
			grp_w.assign(G, 1.0);
		}
		for (int g = 0; g < G; ++g) w_s.segment(grp_start[g], grp_size[g]).setConstant(grp_w[g]);
	}
};

// v1.1.0-TODO-324 / DECISION-v1.1.0-TODO-324a (2026-12-15): adaptive Gauss-Hermite quadrature, as in
// fast_hurdle_poisson_glmm.cpp. The plain rule (nodes sqrt(2) sigma x_k, 60 nodes by default before) did not converge
// on matched pairs once the pair SD reached ~1: counts make each pair's posterior for u far narrower than its
// N(0, sigma^2) prior, and at pair SD 3 the treatment estimate was more than 10 SEs from the converged value. Each
// group's integral I_g = int prod_i f(y_gi | u) phi(u; 0, sigma^2) du now uses the rule centred at the group's
// conditional mode mu_g and scaled by s_g = (-h_g''(mu_g))^(-1/2), h_g(u) = sum_i log f(y_gi | u) + log phi(u):
//   u_gk = mu_g + sqrt(2) s_g x_k,   I_g ~ sum_k w_k exp(x_k^2) sqrt(2) s_g phi(u_gk; 0, sigma^2) prod_i f(y_gi | u_gk),
// with relative-accuracy weights (glmm::gauss_hermite_rule_accurate()). Every evaluation recentres from u = 0
// (glmm::adaptive_gh_centre()), so results do not depend on the evaluation history. The gradient is the exact
// gradient of this quadrature, including the centre and scale terms (glmm::adaptive_gh_centre_derivatives(); for the
// Poisson log density the second and third eta-derivatives are both -mu). The Hessian is central differences of that
// gradient (the Louis identity used before holds the centres fixed and is not the derivative of the score). See
// fast_hurdle_poisson_glmm.cpp for the two cheaper schemes that failed (centres fixed per optimizer run; recentring
// without the centre terms). The centres do not depend on the case weights, which multiply each group's integrated
// log-likelihood (DECISION-v1.1.0-TODO-321c).
class PoissonGLMMObjective {
	const PoissonGLMMData& dat;
	const int m_n_nodes;
	const int m_total;    // p + 1
	const int m_max_grp;  // max group size for per-group scratch buffers

	Eigen::VectorXd m_base_log_w;   // log(w_k) + x_k^2, w_k the raw Gauss-Hermite weight
	Eigen::VectorXd m_eta0;         // max_grp: X_g beta
	Eigen::MatrixXd m_mu_k;         // max_grp x K: exp(eta0_i + u_gk)
	Eigen::VectorXd m_b_vals;       // K: u_gk
	Eigen::VectorXd m_log_terms;    // K
	Eigen::VectorXd m_post;         // K
	Eigen::VectorXd m_res_w;        // max_grp: posterior mean of y_i - mu_ik
	Eigen::VectorXd m_hut, m_huut, m_dmu, m_ds;
	// v1.1.0-TODO-294 plan TODO-22: per-group scores, filled by operator() only when set (post-fit).
	glmm_sandwich::ClusterScoreCapture m_capture;

	// h_g(u) up to a constant, with its first two derivatives.
	inline void group_log_posterior(int s, int sz, double u, double inv_s2, double& h, double& d1, double& d2) const {
		h = -0.5 * u * u * inv_s2;
		d1 = -u * inv_s2;
		d2 = -inv_s2;
		for (int i = 0; i < sz; ++i) {
			const double eta = m_eta0[i] + u;
			const double mu = std::exp(std::min(eta, 700.0));
			const double y = dat.y_s[s + i];
			h += y * eta - mu;
			d1 += y - mu;
			d2 -= mu;
		}
	}

public:
	explicit PoissonGLMMObjective(const PoissonGLMMData& d)
		: dat(d),
		  m_n_nodes((int)d.gh.nodes.size()),
		  m_total(d.p + 1),
		  m_max_grp(d.grp_size.empty() ? 1 : *std::max_element(d.grp_size.begin(), d.grp_size.end())) {
		const int K = m_n_nodes;
		m_base_log_w = d.gh.log_norm_weights.array() + 0.5 * std::log(M_PI) + d.gh.nodes.array().square();
		m_eta0.resize(m_max_grp);
		m_mu_k.resize(m_max_grp, K);
		m_b_vals.resize(K);
		m_log_terms.resize(K);
		m_post.resize(K);
		m_res_w.resize(m_max_grp);
		m_hut.resize(m_total);
		m_huut.resize(m_total);
		m_dmu.resize(m_total);
		m_ds.resize(m_total);
	}

	// G x (p + 1) matrix that operator() fills with each group's weighted log-likelihood score (barrier
	// excluded); nullptr (the default, and every optimizer call) turns it off.
	void set_score_capture(Eigen::MatrixXd* score_g) { m_capture.rows = score_g; }

	double operator()(const Eigen::Ref<const Eigen::VectorXd>& par, Eigen::VectorXd& grad) {
		const int p = dat.p;
		const int K = m_n_nodes;
		const double log_sigma = par[p];
		const double sigma     = std::exp(log_sigma);
		const double inv_s2    = 1.0 / (sigma * sigma);
		const Eigen::VectorXd beta = par.head(p);

		grad.setZero(m_total);
		double total_nll = glmm::soft_barrier(log_sigma);
		grad[p] += glmm::soft_barrier_grad(log_sigma);
		m_capture.start(dat.G, m_total);

		for (int gi = 0; gi < dat.G; ++gi) {
			m_capture.begin(grad);
			const double wg = dat.grp_w[gi];
			const int s  = dat.grp_start[gi];
			const int sz = dat.grp_size[gi];
			const auto Xg = dat.X_s.middleRows(s, sz);
			m_eta0.head(sz).noalias() = Xg * beta;

			double mu_g = 0.0, scale_g = sigma;
			glmm::adaptive_gh_centre([&](double u, double& h, double& d1, double& d2) {
				group_log_posterior(s, sz, u, inv_s2, h, d1, d2);
			}, sigma, mu_g, scale_g);

			const double log_jac = std::log(std::sqrt(2.0) * scale_g) - 0.5 * std::log(2.0 * M_PI) - log_sigma;
			double lfy_sum = 0.0;
			for (int i = 0; i < sz; ++i) lfy_sum += dat.log_fact_y[s + i];
			for (int k = 0; k < K; ++k) {
				const double b = mu_g + std::sqrt(2.0) * scale_g * dat.gh.nodes[k];
				m_b_vals[k] = b;
				double ll = m_base_log_w[k] + log_jac - 0.5 * b * b * inv_s2 - lfy_sum;
				for (int i = 0; i < sz; ++i) {
					const double eta = m_eta0[i] + b;
					const double mu = std::exp(std::min(eta, 700.0));
					m_mu_k(i, k) = mu;
					ll += dat.y_s[s + i] * eta - mu;
				}
				m_log_terms[k] = ll;
			}
			const double ll_g = glmm::log_sum_exp_and_weights(m_log_terms, m_post);
			if (!std::isfinite(ll_g)) { grad.setZero(m_total); return 1e100; }
			total_nll -= wg * ll_g;

			// Node terms with the centre held fixed: E[d L_k / d beta] = X_g' E[y - mu_k],
			// E[d L_k / d log sigma] = E[u_gk^2 / sigma^2 - 1]; A_k = d L_k / d u_gk for the centre terms.
			m_res_w.head(sz).setZero();
			double w_sigma = 0.0, S1 = 0.0, S2 = 0.0;
			for (int k = 0; k < K; ++k) {
				const double pk = m_post[k];
				if (pk < 1e-15) continue;
				double res_sum = 0.0;
				for (int i = 0; i < sz; ++i) {
					const double r = dat.y_s[s + i] - m_mu_k(i, k);
					m_res_w[i] += pk * r;
					res_sum += r;
				}
				const double b = m_b_vals[k];
				w_sigma += pk * (b * b * inv_s2 - 1.0);
				const double A_k = res_sum - b * inv_s2;
				S1 += pk * A_k;
				S2 += pk * A_k * std::sqrt(2.0) * dat.gh.nodes[k];
			}
			grad.head(p).noalias() -= wg * (Xg.transpose() * m_res_w.head(sz));
			grad[p] -= wg * w_sigma;

			// Centre and scale terms: S1 dmu/dtheta + (S2 + 1/s_g) ds/dtheta (the 1/s_g from log(sqrt(2) s_g)).
			// For the Poisson log density d2 = d3 = -mu at u = mu_g.
			m_hut.setZero();
			double sum_d2 = 0.0;
			for (int i = 0; i < sz; ++i) {
				const double mu = std::exp(std::min(m_eta0[i] + mu_g, 700.0));
				m_hut.head(p).noalias() -= mu * Xg.row(i).transpose();
				sum_d2 -= mu;
			}
			const double Hc = sum_d2 - inv_s2;
			if (std::isfinite(Hc) && Hc < 0.0) {
				m_huut.head(p) = m_hut.head(p);
				m_hut[p] = 2.0 * mu_g * inv_s2;
				m_huut[p] = 2.0 * inv_s2;
				glmm::adaptive_gh_centre_derivatives(m_hut, m_huut, sum_d2, Hc, scale_g, m_dmu, m_ds);
				grad.noalias() -= wg * (S1 * m_dmu + (S2 + 1.0 / scale_g) * m_ds);
			}
			m_capture.end(gi, grad);
		}
		return total_nll;
	}

	// Hessian of the (penalized) negative log-likelihood: central differences of the exact gradient above, as
	// HurdlePoissonGLMMObjective::hessian() (step 6e-6 max(1, |par_j|), symmetrized; the barrier's second derivative,
	// which jumps at |log_sigma| = 5, is differenced out and added back analytically). NaN when a perturbed
	// evaluation fails.
	Eigen::MatrixXd hessian(const Eigen::Ref<const Eigen::VectorXd>& par) {
		const int total = m_total;
		const int p = dat.p;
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
			g_plus[p] -= glmm::soft_barrier_grad(x[p] + (j == p ? h : 0.0));
			g_minus[p] -= glmm::soft_barrier_grad(x[p] - (j == p ? h : 0.0));
			H.col(j) = (g_plus - g_minus) / (2.0 * h);
		}
		H = 0.5 * (H + H.transpose());
		H(p, p) += glmm::soft_barrier_hessian(par[p]);
		return H;
	}
};

// The parameter maps include log sigma as an unchanged final coordinate.
// Centering a fixed slope is safe if its scale stays one and the intercept is free.
void scale_poisson_glmm_design(const Eigen::Ref<const Eigen::MatrixXd>& X,
                              const FixedParamSpec& fixed, Eigen::MatrixXd& design,
                              Eigen::MatrixXd& to_original, Eigen::MatrixXd& to_fit) {
	const int p = X.cols();
	if (X.rows() < 2 || !X.allFinite()) return;
	std::vector<bool> held(p + 1, false);
	for (int i = 0; i < fixed.fixed_idx.size(); ++i) held[fixed.fixed_idx[i]] = true;
	int intercept = -1;
	for (int k = 0; k < p && intercept < 0; ++k) {
		const double first = X(0, k);
		if (first != 0.0 && (X.col(k).array() == first).all()) intercept = k;
	}
	const bool can_center = intercept >= 0 && !held[intercept];
	for (int k = 0; k < p; ++k) {
		if (k == intercept || (held[k] && !can_center)) continue;
		const auto column = X.col(k).array();
		const double mean = column.mean();
		const double sd = (column - mean).matrix().stableNorm() / std::sqrt(X.rows() - 1.0);
		if (!std::isfinite(sd) || sd <= 1e-12 * std::max(1.0, std::abs(mean))) continue;
		const bool off_center = std::abs(mean) > 100.0 * std::max(1.0, sd);
		if (!off_center && (held[k] || (sd >= 0.01 && sd <= 100.0))) continue;
		if (design.size() == 0) {
			design = X;
			to_original = Eigen::MatrixXd::Identity(p + 1, p + 1);
			to_fit = to_original;
		}
		const double center = can_center ? mean : 0.0;
		const double scale = held[k] ? 1.0 : (can_center ? sd : std::hypot(sd, mean));
		design.col(k).array() = (column - center) / scale;
		to_original(k, k) = 1.0 / scale;
		to_fit(k, k) = scale;
		if (can_center) {
			const double shift = center / X(0, intercept);
			to_original(intercept, k) = -shift / scale;
			to_fit(intercept, k) = shift;
		}
	}
}

} // namespace

// Portable core: no Rcpp/R dependency, callable directly from a Python
// pybind11 binding as well as from the [[Rcpp::export]] wrapper below.
edi::ResultMap fast_poisson_glmm_internal(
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
	std::optional<Eigen::VectorXi> fixed_idx = std::nullopt,
	std::optional<Eigen::VectorXd> fixed_values = std::nullopt,
	std::string optimization_alg = "lbfgs",
	std::optional<Eigen::MatrixXd> warm_start_fisher_info = std::nullopt,
	std::optional<Eigen::VectorXd> row_weights = std::nullopt
) {
	if (X.rows() != y.size() || X.rows() != group_id.size()) {
		throw std::invalid_argument("Dimension mismatch between X, y, and group_id in fast_poisson_glmm_internal");
	}
	// Case weights (DECISION-v1.1.0-TODO-321c): rows of weight 0 leave the fit; each group's integrated
	// log-likelihood is then multiplied by the mean weight of its rows (PoissonGLMMData::grp_w), so integer
	// group weights equal replicating whole groups. Unweighted calls take the original path unchanged.
	if (row_weights.has_value()) {
		if (row_weights->size() != X.rows())
			throw std::invalid_argument("row_weights length must equal nrow(X) in fast_poisson_glmm_internal");
		if (!row_weights->allFinite() || (row_weights->array() < 0.0).any() || !(row_weights->sum() > 0.0))
			throw std::invalid_argument("row_weights must be finite, nonnegative and have a positive sum");
		if ((row_weights->array() <= 0.0).any()) {
			std::vector<int> keep;
			for (Eigen::Index i = 0; i < X.rows(); ++i) if ((*row_weights)[i] > 0.0) keep.push_back((int)i);
			const Eigen::Index nk = (Eigen::Index)keep.size();
			Eigen::MatrixXd Xk(nk, X.cols());
			Eigen::VectorXd yk(nk), wk(nk);
			Eigen::VectorXi gk(nk);
			for (Eigen::Index k = 0; k < nk; ++k) {
				Xk.row(k) = X.row(keep[k]); yk[k] = y[keep[k]]; gk[k] = group_id[keep[k]]; wk[k] = (*row_weights)[keep[k]];
			}
			return fast_poisson_glmm_internal(Xk, yk, gk, j_T, std::move(warm_start_params), smart_cold_start,
				estimate_only, n_gh, maxit, eps_g, std::move(fixed_idx), std::move(fixed_values), optimization_alg,
				std::move(warm_start_fisher_info), std::optional<Eigen::VectorXd>(wk));
		}
	}

	const int n = X.rows();
	const int p = X.cols();
	const int total = p + 1;

	std::vector<int> gid_v(n);
	for (int i = 0; i < n; ++i) gid_v[i] = group_id[i];

	Eigen::VectorXd rw_vec;
	const Eigen::VectorXd* rw_ptr = nullptr;
	if (row_weights.has_value()) {
		rw_vec = *row_weights;
		rw_ptr = &rw_vec;
	}

	const FixedParamSpec fixed_spec = make_fixed_param_spec(total, fixed_idx, fixed_values);
	Eigen::MatrixXd scaled, to_original, to_fit;
	scale_poisson_glmm_design(X, fixed_spec, scaled, to_original, to_fit);
	const bool rescaled = scaled.size() != 0;
	const Eigen::Ref<const Eigen::MatrixXd> X_fit = rescaled
		? Eigen::Ref<const Eigen::MatrixXd>(scaled) : X;
	PoissonGLMMData dat(X_fit, y, gid_v, n_gh, rw_ptr);

	// Initialize
	Eigen::VectorXd par(total);
	par.setZero();
	par[total - 1] = -3.0;
	if (warm_start_params.has_value()) {
		const Eigen::VectorXd& sp = *warm_start_params;
		if (sp.size() != total)
			throw std::invalid_argument("warm_start_params must have length ncol(X) + 1");
		if (!sp.allFinite())
			throw std::invalid_argument("warm_start_params must contain only finite values");
		par = sp;
		if (rescaled) par = (to_fit * apply_fixed_values(par, fixed_spec)).eval();
	} else if (smart_cold_start) {
		// Init: beta via OLS on log(y+0.5), log_sigma = -3
		Eigen::VectorXd log_y_safe = (y.array() + 0.5).log().matrix();
		Eigen::ColPivHouseholderQR<Eigen::MatrixXd> qr(X_fit);
		Eigen::VectorXd beta_init = qr.solve(log_y_safe);
		par.head(p) = beta_init;
	}

	PoissonGLMMObjective obj(dat);
	auto coefficients = [&]() -> Eigen::VectorXd {
		if (!rescaled) return par.head(p);
		return to_original.topLeftCorner(p, p) * par.head(p);
	};

	Eigen::MatrixXd info_start;
	Eigen::MatrixXd* info_start_ptr = nullptr;
	if (warm_start_fisher_info.has_value()) {
		info_start = *warm_start_fisher_info;
		if (info_start.rows() != total || info_start.cols() != total)
			throw std::invalid_argument("warm_start_fisher_info must be square with ncol(X) + 1 rows");
		if (!info_start.allFinite())
			throw std::invalid_argument("warm_start_fisher_info must contain only finite values");
		if (rescaled) info_start = (to_original.transpose() * info_start * to_original).eval();
		info_start_ptr = &info_start;
	}

	double neg_ll = std::numeric_limits<double>::quiet_NaN();
	bool converged = false;
	int niter = maxit;
	bool hit_iteration_cap = false;
	double gradient_norm = std::numeric_limits<double>::quiet_NaN();
	try {
		bool log_sigma_is_fixed = false;
		for (int ii = 0; ii < fixed_spec.fixed_idx.size(); ++ii)
			if (fixed_spec.fixed_idx[ii] == total - 1) log_sigma_is_fixed = true;
		std::vector<Eigen::VectorXd> beta_starts{par};
		if (!warm_start_params.has_value() && smart_cold_start) {
			// The log(y + 0.5) start can land in a worse basin. Add the ordinary
			// fixed-effects Poisson fit as another beta start; keep the existing
			// cold start and log-sigma candidates, then select by the GLMM objective.
			ModelResult glm_fit = fast_poisson_regression_internal(
				X_fit, y, rw_vec, std::nullopt, true, maxit, eps_g,
				std::nullopt, std::nullopt, "irls", std::nullopt,
				std::nullopt, true);
			if (glm_fit.converged && glm_fit.b.size() == p && glm_fit.b.allFinite()) {
				Eigen::VectorXd glm_start = par;
				glm_start.head(p) = glm_fit.b;
				beta_starts.push_back(glm_start);
			}
		}

		std::vector<Eigen::VectorXd> starts;
		for (const auto& beta_start : beta_starts) {
			Eigen::VectorXd initial = apply_fixed_values(beta_start, fixed_spec);
			bool duplicate_initial = false;
			for (const auto& existing : starts)
				if ((existing - initial).cwiseAbs().maxCoeff() < 1e-12) duplicate_initial = true;
			if (!duplicate_initial) starts.push_back(initial);
			if (!log_sigma_is_fixed && !(warm_start_params.has_value() &&
					glmm::warm_start_at_interior_optimum(obj, initial, fixed_spec, eps_g))) {
				for (double z : std::vector<double>{-1.0, 0.0, 1.0, -5.0}) {
					Eigen::VectorXd candidate = beta_start;
					candidate[total - 1] = z;
					candidate = apply_fixed_values(candidate, fixed_spec);
					bool duplicate = false;
					for (const auto& existing : starts)
						if ((existing - candidate).cwiseAbs().maxCoeff() < 1e-12) duplicate = true;
					if (!duplicate) starts.push_back(candidate);
				}
			}
		}

		LikelihoodFitResult best_fit = glmm::best_multistart_fit(
		    obj, starts, fixed_spec, maxit, eps_g, optimization_alg, info_start_ptr,
		    "Poisson GLMM produced no finite multistart fit");
		par = best_fit.params;
		neg_ll = best_fit.value;
		converged = std::isfinite(neg_ll) && best_fit.converged;
		hit_iteration_cap = std::isfinite(neg_ll) && best_fit.hit_iteration_cap;
		niter = best_fit.niter;
		gradient_norm = best_fit.gradient_norm;
	} catch (...) {
		return edi::ResultMap()
			.set("b", coefficients())
			.set("log_sigma", par[total - 1])
			.set("ssq_b_T", std::numeric_limits<double>::quiet_NaN())
			.set("converged", false)
			.set("hit_iteration_cap", false)
			.set("neg_loglik", std::numeric_limits<double>::quiet_NaN());
	}

	const double pen = glmm::soft_barrier(par[total - 1]);
	const double true_neg_ll = neg_ll - pen;
	if (estimate_only) {
		return edi::ResultMap()
			.set("b", coefficients())
			.set("log_sigma", par[total - 1])
			.set("ssq_b_T", std::numeric_limits<double>::quiet_NaN())
			.set("vcov", std::monostate{})
			.set("converged", converged)
			.set("num_iter", niter)
			.set("hit_iteration_cap", hit_iteration_cap)
			.set("gradient_norm", gradient_norm)
			.set("neg_loglik", true_neg_ll)
			.set("fisher_information", std::monostate{});
	}

	Eigen::MatrixXd information = obj.hessian(par);
	information(total - 1, total - 1) -= glmm::soft_barrier_hessian(par[total - 1]);

	double ssq_b_T = std::numeric_limits<double>::quiet_NaN();
	Eigen::MatrixXd vcov = Eigen::MatrixXd::Constant(total, total, std::numeric_limits<double>::quiet_NaN());
	if (converged) {
		Eigen::MatrixXd H_free = subset_matrix(information, fixed_spec.free_idx, fixed_spec.free_idx);
		Eigen::LDLT<Eigen::MatrixXd> ldlt(H_free);
		if (ldlt.info() == Eigen::Success) {
			Eigen::MatrixXd inv_free = ldlt.solve(Eigen::MatrixXd::Identity(H_free.rows(), H_free.cols()));
			if (rescaled) {
				// Back-transform the free block before padding fixed coordinates with NaN.
				const auto& free = fixed_spec.free_idx;
				const Eigen::MatrixXd map = subset_matrix(to_original, free, free);
				inv_free = (map * inv_free * map.transpose()).eval();
			}
			vcov = expand_free_covariance(total, fixed_spec, inv_free, true);
			if (vcov.allFinite() && j_T >= 0 && j_T < p) ssq_b_T = vcov(j_T, j_T);
		}
	}
	if (rescaled) information = (to_fit.transpose() * information * to_fit).eval();

	return edi::ResultMap()
		.set("b", coefficients())
		.set("log_sigma", par[total - 1])
		.set("ssq_b_T", ssq_b_T)
		.set("vcov", vcov)
		.set("converged", converged)
		.set("num_iter", niter)
		.set("hit_iteration_cap", hit_iteration_cap)
		.set("gradient_norm", gradient_norm)
		.set("neg_loglik", true_neg_ll)
		.set("fisher_information", information);
}

#ifndef EDI_CORE_ONLY
// [[Rcpp::export]]
List fast_poisson_glmm_cpp(
	const NumericMatrix& X_r,
	const NumericVector& y_r,
	const IntegerVector& group_id_r,
	int j_T,
	Nullable<NumericVector> warm_start_params = R_NilValue,
	bool smart_cold_start = true,
	bool estimate_only = false,
	int n_gh = 40,
	int maxit = 300,
	double eps_g = 1e-6,
	Rcpp::Nullable<Rcpp::IntegerVector> fixed_idx = R_NilValue,
	Rcpp::Nullable<Rcpp::NumericVector> fixed_values = R_NilValue,
	std::string optimization_alg = "lbfgs",
	Rcpp::Nullable<Rcpp::NumericMatrix> warm_start_fisher_info = R_NilValue,
	Rcpp::Nullable<Rcpp::NumericVector> row_weights = R_NilValue
) {
	Eigen::Map<const Eigen::MatrixXd> X(X_r.begin(), X_r.rows(), X_r.cols());
	Eigen::Map<const Eigen::VectorXd> y(y_r.begin(), y_r.size());
	Eigen::Map<const Eigen::VectorXi> group_id(group_id_r.begin(), group_id_r.size());

	if (X_r.rows() != y_r.size() || X_r.rows() != group_id_r.size()) {
		Rcpp::stop("Dimension mismatch: X_r has %d rows, y_r has %d elements, group_id_r has %d elements",
		           X_r.rows(), y_r.size(), group_id_r.size());
	}

	std::optional<Eigen::VectorXd> row_weights_opt = nullable_to_optional<Eigen::VectorXd>(row_weights);
	if (row_weights_opt.has_value() && row_weights_opt->size() != X_r.rows()) {
		Rcpp::stop("row_weights length (%d) must equal nrow(X) (%d)", row_weights_opt->size(), X_r.rows());
	}

	return edi::to_rcpp_list(fast_poisson_glmm_internal(
		X, y, group_id, j_T,
		nullable_to_optional<Eigen::VectorXd>(warm_start_params),
		smart_cold_start, estimate_only, n_gh, maxit, eps_g,
		nullable_to_optional<Eigen::VectorXi>(fixed_idx),
		nullable_to_optional<Eigen::VectorXd>(fixed_values),
		optimization_alg,
		nullable_to_optional<Eigen::MatrixXd>(warm_start_fisher_info),
		row_weights_opt));
}

// ── R-exported: score (gradient of log_lik) at arbitrary par ─────────────────
// [[Rcpp::export]]
Eigen::VectorXd get_poisson_glmm_score_cpp(
	const NumericMatrix& X_r,
	const NumericVector& y_r,
	const IntegerVector& group_id_r,
	const NumericVector& par_r,
	int n_gh = 40
) {
	if (X_r.rows() != y_r.size() || X_r.rows() != group_id_r.size()) {
		Rcpp::stop("Dimension mismatch: X_r has %d rows, y_r has %d elements, group_id_r has %d elements",
		           X_r.rows(), y_r.size(), group_id_r.size());
	}
	if (par_r.size() != X_r.cols() + 1) {
		Rcpp::stop("par must have length ncol(X_r) + 1 (got %d, expected %d)", par_r.size(), X_r.cols() + 1);
	}
	Eigen::Map<const Eigen::MatrixXd> X(X_r.begin(), X_r.rows(), X_r.cols());
	Eigen::Map<const Eigen::VectorXd> y(y_r.begin(), y_r.size());
	Eigen::Map<const Eigen::VectorXi> group_id(group_id_r.begin(), group_id_r.size());
	Eigen::Map<const Eigen::VectorXd> par(par_r.begin(), par_r.size());

	std::vector<int> gid_v(group_id.size());
	for (int i = 0; i < group_id.size(); ++i) gid_v[i] = group_id[i];
	PoissonGLMMData dat(X, y, gid_v, n_gh);
	PoissonGLMMObjective obj(dat);
	Eigen::VectorXd grad;
	obj(par, grad);
	return -grad;
}

// ── R-exported: Hessian of the LOG-LIKELIHOOD at par ────────────────────────
// TODO-121: this returns -obj.hessian(par) = -Hess(neg_ll) = Hess(log-lik), i.e.
// the NEGATIVE of the observed information (the old comment said "Hessian of
// neg_ll", which is the opposite sign). Comment-only change: the returned sign
// is deliberately unchanged because R already negates it
// (inference_count_KK_combined.R).
// [[Rcpp::export]]
Eigen::MatrixXd get_poisson_glmm_hessian_cpp(
	const NumericMatrix& X_r,
	const NumericVector& y_r,
	const IntegerVector& group_id_r,
	const NumericVector& par_r,
	int n_gh = 40
) {
	if (X_r.rows() != y_r.size() || X_r.rows() != group_id_r.size()) {
		Rcpp::stop("Dimension mismatch: X_r has %d rows, y_r has %d elements, group_id_r has %d elements",
		           X_r.rows(), y_r.size(), group_id_r.size());
	}
	if (par_r.size() != X_r.cols() + 1) {
		Rcpp::stop("par must have length ncol(X_r) + 1 (got %d, expected %d)", par_r.size(), X_r.cols() + 1);
	}
	Eigen::Map<const Eigen::MatrixXd> X(X_r.begin(), X_r.rows(), X_r.cols());
	Eigen::Map<const Eigen::VectorXd> y(y_r.begin(), y_r.size());
	Eigen::Map<const Eigen::VectorXi> group_id(group_id_r.begin(), group_id_r.size());
	Eigen::Map<const Eigen::VectorXd> par(par_r.begin(), par_r.size());

	std::vector<int> gid_v(group_id.size());
	for (int i = 0; i < group_id.size(); ++i) gid_v[i] = group_id[i];
	PoissonGLMMData dat(X, y, gid_v, n_gh);
	PoissonGLMMObjective obj(dat);
	return -obj.hessian(par);
}

// Refs: v1.1.0-TODO-294 plan TODO-22
//' Cluster Sandwich Parts of a Random-Intercept Poisson GLMM (C++)
//'
//' The pieces of the cluster (CR0 / CR1) sandwich of the adaptive Gauss-Hermite marginal likelihood of
//' \code{fast_poisson_glmm_cpp()} at \code{par}: one score row per group (written by the kernel's own
//' gradient loop; the soft log-sigma barrier left out), the observed information (the kernel's Hessian,
//' barrier-free away from the boundary) and its inverse. log sigma is held at its estimate (dropped from
//' \code{param_idx}) when |log sigma| >= 5 or when the full information is not positive definite.
//'
//' @param X_r,y_r,group_id_r,n_gh As in \code{fast_poisson_glmm_cpp()} (unweighted).
//' @param par_r \code{c(beta, log_sigma)} on the scale of \code{X_r}.
//' @return A list as \code{fast_ordinal_clmm_sandwich_parts_cpp()} (\code{model = "poisson_glmm"}).
//' @keywords internal
//' @noRd
// [[Rcpp::export]]
List poisson_glmm_cluster_sandwich_parts_cpp(
	const NumericMatrix& X_r,
	const NumericVector& y_r,
	const IntegerVector& group_id_r,
	const NumericVector& par_r,
	int n_gh = 40
) {
	if (X_r.rows() != y_r.size() || X_r.rows() != group_id_r.size())
		Rcpp::stop("Dimension mismatch between X_r, y_r and group_id_r");
	if (par_r.size() != X_r.cols() + 1) Rcpp::stop("par must have length ncol(X_r) + 1");
	Eigen::Map<const Eigen::MatrixXd> X(X_r.begin(), X_r.rows(), X_r.cols());
	Eigen::Map<const Eigen::VectorXd> y(y_r.begin(), y_r.size());
	const Eigen::VectorXd par = Eigen::Map<const Eigen::VectorXd>(par_r.begin(), par_r.size());
	std::vector<int> gid_v(group_id_r.begin(), group_id_r.end());
	PoissonGLMMData dat(X, y, gid_v, n_gh);
	PoissonGLMMObjective obj(dat);
	Eigen::MatrixXd score_g;
	Eigen::VectorXd grad;
	obj.set_score_capture(&score_g);
	obj(par, grad);
	obj.set_score_capture(nullptr);
	const Eigen::MatrixXd H = obj.hessian(par);
	return edi::to_rcpp_list(glmm_sandwich::cluster_sandwich_parts("poisson_glmm", score_g, H,
		glmm_sandwich::log_variance_at_boundary(par[X_r.cols()]),
		glmm_sandwich::sorted_unique_ids(gid_v, (int)gid_v.size())));
}
#endif // EDI_CORE_ONLY
