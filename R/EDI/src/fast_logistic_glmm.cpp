// Logistic GLMM for KK designs via Gauss-Hermite quadrature.
//
// Model:  logit P(Y_ij = 1 | u_i) = X_ij' beta + u_i
//   u_i ~ N(0, sigma^2)    (random intercept per matched pair / singleton)
//   y_ij in [0,1]          (binary 0/1 or continuous proportion)
//   X includes an intercept column
//
// Parameter vector: par = [beta_0, beta_1(treatment), ..., beta_{p-1}, log_sigma]
//   Total length: p + 1
//
// log_sigma is parameterized with a soft-barrier penalty rather than a hard cut.
// This avoids the infinite-gradient issue at the boundary.

#ifdef EDI_CORE_ONLY
#include "_helper_functions_core.h"
#include "result_map.h"
#else
#include "_helper_functions.h"
#include "result_map_rcpp.h"
#include <RcppEigen.h>
#endif
#include "_glmm_engine.h"
#include "glmm_cluster_sandwich_parts.h"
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

// GHRule is now the canonical glmm::GHRule from _glmm_engine.h (included
// above) -- see fast_clogit_plus_glmm.cpp's identical comment for why.
using GHRule = glmm::GHRule;

inline double log_sum_exp_v(const Eigen::Ref<const Eigen::VectorXd>& x) {
	const double m = x.maxCoeff();
	if (!std::isfinite(m)) return m;
	return m + std::log((x.array() - m).exp().sum());
}


// Soft barrier: adds a smooth penalty when |log_sigma| is large,
// avoiding the hard-wall numerical catastrophe.
// penalty(t) = 0 when |t| <= center, smoothly increases beyond.
// kLogSigmaPenaltyCenter is also the variance-component boundary threshold
// used to flag a fit as having landed near/at the barrier (see
// Named("variance_boundary_hit") below) -- named once here so the diagnostic
// can never silently drift out of sync with the penalty it's describing.
constexpr double kLogSigmaPenaltyCenter = 5.0;
constexpr double kLogSigmaPenaltyScale = 10.0;

inline double log_sigma_penalty(double log_sigma, double center = kLogSigmaPenaltyCenter, double scale = kLogSigmaPenaltyScale) {
	const double d = std::abs(log_sigma) - center;
	if (d <= 0.0) return 0.0;
	return scale * d * d;
}

inline double log_sigma_penalty_grad(double log_sigma, double center = kLogSigmaPenaltyCenter, double scale = kLogSigmaPenaltyScale) {
	const double d = std::abs(log_sigma) - center;
	if (d <= 0.0) return 0.0;
	return 2.0 * scale * d * (log_sigma > 0 ? 1.0 : -1.0);
}

inline double log_sigma_penalty_hessian(double log_sigma, double center = kLogSigmaPenaltyCenter, double scale = kLogSigmaPenaltyScale) {
	const double d = std::abs(log_sigma) - center;
	if (d <= 0.0) return 0.0;
	return 2.0 * scale;
}

struct LogisticGLMMData {
	Eigen::MatrixXd X_s;        // n x p (includes intercept)
	std::vector<double> y_s;    // responses in [0,1], length n
	std::vector<int> grp_start; // start row index of each group
	std::vector<int> grp_size;  // size of each group
	Eigen::VectorXd grp_y_sum;  // sum of responses in each group
	int n, p, G, max_group_size;
	GHRule gh;

	LogisticGLMMData(
		const Eigen::Ref<const Eigen::MatrixXd>& X,
		const Eigen::Ref<const Eigen::VectorXd>& y,
		const std::vector<int>& group_id,
		int n_gh
	) : n((int)X.rows()), p((int)X.cols()), gh(glmm::gauss_hermite_rule_accurate(n_gh)) {

		// Sort by group_id for contiguous group access
		std::vector<int> ord(n);
		std::iota(ord.begin(), ord.end(), 0);
		std::stable_sort(ord.begin(), ord.end(),
			[&](int a, int b){ return group_id[a] < group_id[b]; });

		X_s.resize(n, p);
		y_s.resize(n);
		for (int i = 0; i < n; ++i) {
			X_s.row(i) = X.row(ord[i]);
			y_s[i] = y[ord[i]];
		}

		auto layout = build_contiguous_group_layout(n, [&](int i) { return group_id[ord[i]]; });
		grp_start = layout.start;
		grp_size = layout.size;
		G = layout.G;
		max_group_size = layout.max_size;
		grp_y_sum.resize(G);
		for (int gi = 0; gi < G; ++gi) {
			double sum_y = 0.0;
			for (int r = 0; r < grp_size[gi]; ++r) sum_y += y_s[grp_start[gi] + r];
			grp_y_sum[gi] = sum_y;
		}
	}
};

// v1.0.7-TODO-177 (DECISION-v1.0.7-TODO-177, 2026-12-18): adaptive Gauss-Hermite quadrature, as the Poisson and
// hurdle-Poisson GLMM kernels (v1.1.0-TODO-324). The plain rule (nodes sqrt(2) sigma x_k) drifted on groups larger
// than a pair at large sigma (colon, groups of 6: NLL 198.44 by the 80-node plain rule vs 200.80 by independent
// integration at glmer's optimum). Each group's integral I_g = int prod_i f(y_gi | u) phi(u; 0, sigma^2) du uses the
// rule centred at the group's conditional mode mu_g and scaled by s_g = (-h_g''(mu_g))^(-1/2):
//   u_gk = mu_g + sqrt(2) s_g x_k,   I_g ~ sum_k w_k exp(x_k^2) sqrt(2) s_g phi(u_gk; 0, sigma^2) prod_i f(y_gi | u_gk),
// with relative-accuracy weights (glmm::gauss_hermite_rule_accurate()). Every evaluation recentres from u = 0
// (glmm::adaptive_gh_centre()), so results do not depend on the evaluation history. The gradient is the exact
// gradient of this quadrature, including the centre and scale terms (glmm::adaptive_gh_centre_derivatives(); for the
// Bernoulli log density y eta - log(1 + e^eta) the eta-derivatives are y - mu, -mu (1 - mu) and
// -mu (1 - mu) (1 - 2 mu)). The Hessian is central differences of that gradient, as in the Poisson kernel.
class LogisticGLMMObjective {
	const LogisticGLMMData& dat;
	const int m_n_nodes;
	const int m_total;    // p + 1
	const int m_max_grp;
	Eigen::VectorXd m_base_log_w;   // log(w_k) + x_k^2, w_k the raw Gauss-Hermite weight
	Eigen::VectorXd m_eta0;         // max_grp: X_g beta
	Eigen::MatrixXd m_mu_k;         // max_grp x K: plogis(eta0_i + u_gk)
	Eigen::VectorXd m_b_vals, m_log_terms, m_post, m_res_w;
	Eigen::VectorXd m_hut, m_huut, m_dmu, m_ds;
	// v1.1.0-TODO-294 plan TODO-22: per-group scores, filled by operator() only when set (post-fit).
	glmm_sandwich::ClusterScoreCapture m_capture;

	static inline double softplus(double eta) { return eta > 0.0 ? eta + std::log1p(std::exp(-eta)) : std::log1p(std::exp(eta)); }
	static inline double plogis_s(double eta) { return eta >= 0.0 ? 1.0 / (1.0 + std::exp(-eta)) : std::exp(eta) / (1.0 + std::exp(eta)); }

	// h_g(u) up to a constant, with its first two derivatives.
	inline void group_log_posterior(int s, int sz, double u, double inv_s2, double& h, double& d1, double& d2) const {
		h = -0.5 * u * u * inv_s2;
		d1 = -u * inv_s2;
		d2 = -inv_s2;
		for (int i = 0; i < sz; ++i) {
			const double eta = m_eta0[i] + u;
			const double mu = plogis_s(eta);
			const double y = dat.y_s[s + i];
			h += y * eta - softplus(eta);
			d1 += y - mu;
			d2 -= mu * (1.0 - mu);
		}
	}

public:
	// Matrix that operator() fills with each group's log-likelihood score (the soft log-sigma penalty
	// excluded); nullptr (every optimizer call) turns it off.
	void set_score_capture(Eigen::MatrixXd* score_g) { m_capture.rows = score_g; }

	explicit LogisticGLMMObjective(const LogisticGLMMData& d)
		: dat(d),
		  m_n_nodes((int)d.gh.nodes.size()),
		  m_total(d.p + 1),
		  m_max_grp(std::max(1, d.max_group_size)) {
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

	double operator()(const Eigen::Ref<const Eigen::VectorXd>& par, Eigen::Ref<VectorXd> grad) {
		const int p = dat.p;
		const int K = m_n_nodes;
		const double log_sigma = par[p];
		const double sigma = std::exp(log_sigma);
		const double inv_s2 = 1.0 / (sigma * sigma);
		const Eigen::VectorXd beta = par.head(p);

		grad.setZero();
		double total_nll = log_sigma_penalty(log_sigma);
		grad[p] += log_sigma_penalty_grad(log_sigma);
		m_capture.start(dat.G, m_total);

		for (int gi = 0; gi < dat.G; ++gi) {
			m_capture.begin(grad);
			const int s = dat.grp_start[gi];
			const int sz = dat.grp_size[gi];
			const auto Xg = dat.X_s.middleRows(s, sz);
			m_eta0.head(sz).noalias() = Xg * beta;

			double mu_g = 0.0, scale_g = sigma;
			glmm::adaptive_gh_centre([&](double u, double& h, double& d1, double& d2) {
				group_log_posterior(s, sz, u, inv_s2, h, d1, d2);
			}, sigma, mu_g, scale_g);

			const double log_jac = std::log(std::sqrt(2.0) * scale_g) - 0.5 * std::log(2.0 * M_PI) - log_sigma;
			for (int k = 0; k < K; ++k) {
				const double b = mu_g + std::sqrt(2.0) * scale_g * dat.gh.nodes[k];
				m_b_vals[k] = b;
				double ll = m_base_log_w[k] + log_jac - 0.5 * b * b * inv_s2;
				for (int i = 0; i < sz; ++i) {
					const double eta = m_eta0[i] + b;
					m_mu_k(i, k) = plogis_s(eta);
					ll += dat.y_s[s + i] * eta - softplus(eta);
				}
				m_log_terms[k] = ll;
			}
			const double ll_g = glmm::log_sum_exp_and_weights(m_log_terms, m_post);
			if (!std::isfinite(ll_g)) { grad.setZero(); return 1e100; }
			total_nll -= ll_g;

			// Node terms with the centre held fixed, and A_k = d L_k / d u_gk for the centre terms.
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
			grad.head(p).noalias() -= Xg.transpose() * m_res_w.head(sz);
			grad[p] -= w_sigma;

			// Centre and scale terms: S1 dmu/dtheta + (S2 + 1/s_g) ds/dtheta.
			m_hut.setZero();
			m_huut.setZero();
			double sum_d2 = 0.0, sum_d3 = 0.0;
			for (int i = 0; i < sz; ++i) {
				const double mu = plogis_s(m_eta0[i] + mu_g);
				const double d2 = -mu * (1.0 - mu);
				const double d3 = d2 * (1.0 - 2.0 * mu);
				m_hut.head(p).noalias() += d2 * Xg.row(i).transpose();
				m_huut.head(p).noalias() += d3 * Xg.row(i).transpose();
				sum_d2 += d2;
				sum_d3 += d3;
			}
			const double Hc = sum_d2 - inv_s2;
			if (std::isfinite(Hc) && Hc < 0.0) {
				m_hut[p] = 2.0 * mu_g * inv_s2;
				m_huut[p] = 2.0 * inv_s2;
				glmm::adaptive_gh_centre_derivatives(m_hut, m_huut, sum_d3, Hc, scale_g, m_dmu, m_ds);
				grad.noalias() -= S1 * m_dmu + (S2 + 1.0 / scale_g) * m_ds;
			}
			m_capture.end(gi, grad);
		}
		return total_nll;
	}

	// Hessian of the penalized negative log-likelihood: central differences of the exact gradient above (step
	// 6e-6 max(1, |par_j|), symmetrized; the penalty's second derivative, which jumps at |log_sigma| = 5, is
	// differenced out and added back analytically). NaN when a perturbed evaluation fails.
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
			g_plus[p] -= log_sigma_penalty_grad(x[p] + (j == p ? h : 0.0));
			g_minus[p] -= log_sigma_penalty_grad(x[p] - (j == p ? h : 0.0));
			H.col(j) = (g_plus - g_minus) / (2.0 * h);
		}
		H = 0.5 * (H + H.transpose());
		H(p, p) += log_sigma_penalty_hessian(par[p]);
		return H;
	}
};

} // namespace

#ifndef EDI_CORE_ONLY
static LogisticGLMMData make_logistic_glmm_test_data(const Eigen::Map<Eigen::MatrixXd>& X_r,
                                                     SEXP y_r,
                                                     const Eigen::Map<Eigen::VectorXi>& group_id_r,
                                                     Eigen::Index params_size, int n_gh) {
	NumericVector y_r_r_coerced(y_r); Eigen::Map<const Eigen::VectorXd> y_r_vec_coerced(y_r_r_coerced.begin(), y_r_r_coerced.size());
	if (X_r.rows() != y_r_vec_coerced.size() || X_r.rows() != group_id_r.size()) {
		Rcpp::stop("Dimension mismatch: X has %d rows, y has %d elements, group_id has %d elements",
		           X_r.rows(), y_r_vec_coerced.size(), group_id_r.size());
	}
	if (params_size != X_r.cols() + 1) {
		Rcpp::stop("params must have length ncol(X) + 1 (got %d, expected %d)", params_size, X_r.cols() + 1);
	}
	std::vector<int> gid_v(group_id_r.data(), group_id_r.data() + group_id_r.size());
	return LogisticGLMMData(X_r, y_r_vec_coerced, gid_v, n_gh);
}

// [[Rcpp::export]]
Eigen::VectorXd get_logistic_glmm_score_cpp(const Eigen::Map<Eigen::MatrixXd>& X_r, SEXP y_r, const Eigen::Map<Eigen::VectorXi>& group_id_r, const Eigen::Map<Eigen::VectorXd>& params, int n_gh = 20) {
	const auto dat = make_logistic_glmm_test_data(X_r, y_r, group_id_r, params.size(), n_gh);
	LogisticGLMMObjective obj(dat);

	Eigen::VectorXd grad(params.size());
	obj(params, grad);
	grad[X_r.cols()] -= log_sigma_penalty_grad(params[X_r.cols()]);
	return -grad;
}

// [[Rcpp::export]]
Eigen::MatrixXd get_logistic_glmm_hessian_cpp(const Eigen::Map<Eigen::MatrixXd>& X_r, SEXP y_r, const Eigen::Map<Eigen::VectorXi>& group_id_r, const Eigen::Map<Eigen::VectorXd>& params, int n_gh = 20) {
	const auto dat = make_logistic_glmm_test_data(X_r, y_r, group_id_r, params.size(), n_gh);
	LogisticGLMMObjective obj(dat);

	Eigen::MatrixXd information = obj.hessian(params);
	information(X_r.cols(), X_r.cols()) -= log_sigma_penalty_hessian(params[X_r.cols()]);
	return -information;
}

// Refs: v1.1.0-TODO-294 plan TODO-22
//' Cluster Sandwich Parts of a Random-Intercept Logistic GLMM (C++)
//'
//' The pieces of the cluster (CR0 / CR1) sandwich of the adaptive Gauss-Hermite marginal likelihood of
//' \code{fast_logistic_glmm_cpp()} at \code{params}: one score row per group (written by the kernel's
//' own gradient loop; the soft log-sigma penalty left out), the observed information (the kernel's
//' analytic Hessian, penalty-free) and its inverse. log sigma is held at its estimate when
//' |log sigma| >= 5 or when the full information is not positive definite.
//'
//' @param X_r,y_r,group_id_r,params,n_gh As in \code{get_logistic_glmm_score_cpp()}.
//' @return A list as \code{fast_ordinal_clmm_sandwich_parts_cpp()} (\code{model = "logistic_glmm"}).
//' @keywords internal
//' @noRd
// [[Rcpp::export]]
List logistic_glmm_cluster_sandwich_parts_cpp(const Eigen::Map<Eigen::MatrixXd>& X_r, SEXP y_r, const Eigen::Map<Eigen::VectorXi>& group_id_r, const Eigen::Map<Eigen::VectorXd>& params, int n_gh = 20) {
	const auto dat = make_logistic_glmm_test_data(X_r, y_r, group_id_r, params.size(), n_gh);
	LogisticGLMMObjective obj(dat);
	const int p = (int)X_r.cols();
	Eigen::MatrixXd score_g;
	Eigen::VectorXd grad(params.size());
	obj.set_score_capture(&score_g);
	obj(params, grad);
	obj.set_score_capture(nullptr);
	Eigen::MatrixXd H = obj.hessian(params);
	H(p, p) -= log_sigma_penalty_hessian(params[p]);
	return edi::to_rcpp_list(glmm_sandwich::cluster_sandwich_parts("logistic_glmm", score_g, H,
		glmm_sandwich::log_variance_at_boundary(params[p]),
		glmm_sandwich::sorted_unique_ids(group_id_r, (int)group_id_r.size())));
}

// [[Rcpp::export]]
double get_logistic_glmm_neg_loglik_cpp(const Eigen::Map<Eigen::MatrixXd>& X_r, SEXP y_r, const Eigen::Map<Eigen::VectorXi>& group_id_r, const Eigen::Map<Eigen::VectorXd>& params, int n_gh = 20) {
	const auto dat = make_logistic_glmm_test_data(X_r, y_r, group_id_r, params.size(), n_gh);
	LogisticGLMMObjective obj(dat);
	return likelihood_value(obj, params) - log_sigma_penalty(params[X_r.cols()]);
}
#endif // EDI_CORE_ONLY

// Portable core.
edi::ResultMap fast_logistic_glmm_internal(
	const Eigen::Ref<const Eigen::MatrixXd>& X,
	const Eigen::Ref<const Eigen::VectorXd>& y,
	const Eigen::Ref<const Eigen::VectorXi>& group_id,
	int j_T,
	std::optional<Eigen::VectorXd> warm_start_params = std::nullopt,
	bool smart_cold_start = true,
	bool estimate_only = false,
	int n_gh = 20,
	int maxit = 300,
	double eps_g = 1e-6,
	std::string optimization_alg = "lbfgs",
	std::optional<Eigen::VectorXi> fixed_idx = std::nullopt,
	std::optional<Eigen::VectorXd> fixed_values = std::nullopt,
	std::optional<Eigen::MatrixXd> warm_start_fisher_info = std::nullopt
) {
	const int n = (int)X.rows();
	const int p = (int)X.cols();
	const int total = p + 1; // betas + log_sigma

	std::vector<int> gid_v(group_id.data(), group_id.data() + n);

	LogisticGLMMData dat(X, y, gid_v, n_gh);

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
	} else if (smart_cold_start) {
		par.head(p) = ols_smart_cold_start_beta(X, y);
	}

	LogisticGLMMObjective obj(dat);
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
	int niter = maxit;
	bool converged = false;
	bool hit_iteration_cap = false;
	double gradient_norm = std::numeric_limits<double>::quiet_NaN();
	try {
		bool log_sigma_is_fixed = false;
		for (int ii = 0; ii < fixed_spec.fixed_idx.size(); ++ii)
			if (fixed_spec.fixed_idx[ii] == total - 1) log_sigma_is_fixed = true;
		std::vector<Eigen::VectorXd> starts{apply_fixed_values(par, fixed_spec)};
		if (!log_sigma_is_fixed && !(warm_start_params.has_value() &&
				glmm::warm_start_at_interior_optimum(obj, starts.front(), fixed_spec, eps_g))) {
			for (double z : std::vector<double>{-1.0, 0.0, 1.0, -kLogSigmaPenaltyCenter}) {
				bool duplicate = false;
				for (const auto& existing : starts)
					if (std::abs(existing[total - 1] - z) < 1e-12) duplicate = true;
				if (!duplicate) {
					Eigen::VectorXd candidate = par;
					candidate[total - 1] = z;
					starts.push_back(apply_fixed_values(candidate, fixed_spec));
				}
			}
		}

		LikelihoodFitResult best_fit = glmm::best_multistart_fit(
		    obj, starts, fixed_spec, maxit, eps_g, optimization_alg, info_start_ptr,
		    "logistic GLMM produced no finite multistart fit");
		par = best_fit.params;
		neg_ll = best_fit.value;
		niter = best_fit.niter;
		converged = std::isfinite(neg_ll) && best_fit.converged;
		// hit_iteration_cap follows the same isfinite(neg_ll) gate as
		// converged above: a non-finite objective is a distinct failure,
		// not "ran out of iterations" (optimizer_diagnostics_report.md
		// TODO-4).
		hit_iteration_cap = std::isfinite(neg_ll) && best_fit.hit_iteration_cap;
		gradient_norm = best_fit.gradient_norm;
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
	// The fitted random-effect log-variance landed at or beyond the same
	// boundary where the soft barrier above starts penalizing it -- a
	// distinct pathology from separation (a collapsing/diverging variance
	// component, not a diverging fixed-effect coefficient).
	const bool variance_boundary_hit = std::isfinite(par[total - 1]) &&
		std::abs(par[total - 1]) >= kLogSigmaPenaltyCenter;

	// Remove soft-barrier penalty from neg_ll so it reflects the true neg log-likelihood
	double true_neg_ll = neg_ll;
	if (estimate_only) {
		const double pen = log_sigma_penalty(par[total - 1]);
		true_neg_ll = neg_ll - pen;
		return edi::ResultMap()
			.set("params", par)
			.set("b", par.head(p))
			.set("log_sigma", par[total - 1])
			.set("ssq_b_T", std::numeric_limits<double>::quiet_NaN())
			.set("vcov", std::monostate{})
			.set("score", std::monostate{})
			.set("observed_information", std::monostate{})
			.set("information", std::monostate{})
			.set("information_type", std::string("observed"))
			.set("hessian", std::monostate{})
			.set("converged", converged)
			.set("num_iter", niter)
			.set("hit_iteration_cap", hit_iteration_cap)
			.set("neg_loglik", true_neg_ll)
			.set("neg_ll", true_neg_ll)
			.set("loglik", std::isfinite(true_neg_ll) ? -true_neg_ll : std::numeric_limits<double>::quiet_NaN())
			.set("fisher_information", std::monostate{})
			.set("gradient_norm", gradient_norm)
			.set("variance_boundary_hit", variance_boundary_hit);
	}

	Eigen::VectorXd score = Eigen::VectorXd::Constant(total, std::numeric_limits<double>::quiet_NaN());
	Eigen::MatrixXd information = Eigen::MatrixXd::Constant(total, total, std::numeric_limits<double>::quiet_NaN());
	try {
		const double pen = log_sigma_penalty(par[total - 1]);
		true_neg_ll = neg_ll - pen;
		obj(par, score);
		score[total - 1] -= log_sigma_penalty_grad(par[total - 1]);
		score = -score;
		information = obj.hessian(par);
		information(total - 1, total - 1) -= log_sigma_penalty_hessian(par[total - 1]);
	} catch (...) {
		converged = false;
		hit_iteration_cap = false;
	}

	double ssq_b_T = std::numeric_limits<double>::quiet_NaN();
	Eigen::MatrixXd vcov = Eigen::MatrixXd::Constant(total, total, std::numeric_limits<double>::quiet_NaN());
	if (converged) {
		Eigen::MatrixXd information_free = subset_matrix(information, fixed_spec.free_idx, fixed_spec.free_idx);
		Eigen::MatrixXd cov_free = covariance_from_information(information_free);
		vcov = expand_free_covariance(total, fixed_spec, cov_free, true);
		if (j_T < p) {
			ssq_b_T = vcov(j_T, j_T);
		}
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

#ifndef EDI_CORE_ONLY
// X_r: n x p, includes intercept; treatment at col j_T (0-based)
// y_r: responses in [0,1], length n
// group_id_r: group IDs, sorted internally
// j_T: 0-based treatment column index in X
// [[Rcpp::export]]
List fast_logistic_glmm_cpp(const Eigen::Map<Eigen::MatrixXd>& X_r, SEXP y_r, const Eigen::Map<Eigen::VectorXi>& group_id_r, int j_T, Nullable<NumericVector> warm_start_params = R_NilValue, bool smart_cold_start = true, bool estimate_only = false, int n_gh = 20, int maxit = 300, double eps_g = 1e-6, std::string optimization_alg = "lbfgs", Rcpp::Nullable<Rcpp::IntegerVector> fixed_idx = R_NilValue, Rcpp::Nullable<Rcpp::NumericVector> fixed_values = R_NilValue, Rcpp::Nullable<Rcpp::NumericMatrix> warm_start_fisher_info = R_NilValue) {
	NumericVector y_r_r_coerced(y_r); Eigen::Map<const Eigen::VectorXd> y_r_vec_coerced(y_r_r_coerced.begin(), y_r_r_coerced.size());


	edi::ResultMap res = fast_logistic_glmm_internal(
		X_r, y_r_vec_coerced, group_id_r, j_T,
		nullable_to_optional<Eigen::VectorXd>(warm_start_params),
		smart_cold_start, estimate_only, n_gh, maxit, eps_g, optimization_alg,
		nullable_to_optional<Eigen::VectorXi>(fixed_idx),
		nullable_to_optional<Eigen::VectorXd>(fixed_values),
		nullable_to_optional<Eigen::MatrixXd>(warm_start_fisher_info));

	List out = edi::to_rcpp_list(res);
	// Catch-block path: variance_boundary_hit is std::monostate there
	// (unrepresentable as R's NA_LOGICAL via ResultMap) -- translate back to
	// NA_LOGICAL only for that one field, matching this function's original
	// R-facing contract exactly.
	if (res.get_if<std::monostate>("variance_boundary_hit")) {
		out["variance_boundary_hit"] = NA_LOGICAL;
	}
	return out;
}
#endif // EDI_CORE_ONLY
