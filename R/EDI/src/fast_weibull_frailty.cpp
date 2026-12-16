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
#include <limits>
#include <vector>
#include <algorithm>
#include <numeric>
#include <optional>
#include <string>
#include <stdexcept>

#ifndef EDI_CORE_ONLY
using namespace Rcpp;
#endif

namespace {

inline double log_sum_exp_wf(const Eigen::VectorXd& x) {
	const double m = x.maxCoeff();
	if (!std::isfinite(m)) return m;
	return m + std::log((x.array() - m).exp().sum());
}

inline Eigen::ArrayXd clamp_weibull_wf(const Eigen::ArrayXd& w) {
	return w.min(700.0);
}

// Weibull AFT GLMM with log-Normal random intercept per cluster.
// params: [beta(p), log_sigma_eps(1), log_sigma_u(1)]
// log_sigma_eps: log of Weibull scale (error SD on log scale)
// log_sigma_u: log of random-intercept SD
//
// v1.1.0-TODO-324 / DECISION-v1.1.0-TODO-324a (2026-12-15): adaptive Gauss-Hermite quadrature, as in
// fast_hurdle_poisson_glmm.cpp. With the plain rule (nodes sqrt(2) sigma_u x_k, 20 by default before) the fit was not
// converged at a pair SD of 2 or more (treatment estimate ~0.15 SE off, its SE off by 60-100% against 200 plain
// nodes). Each cluster's integral int prod_i f(t_i | u) phi(u; 0, sigma_u^2) du now uses the rule centred at the
// cluster's conditional mode mu_g of u and scaled by s_g = (-h_g''(mu_g))^(-1/2), h_g(u) = sum_i log f + log phi:
//   u_gk = mu_g + sqrt(2) s_g x_k,   I_g ~ sum_k w_k exp(x_k^2) sqrt(2) s_g phi(u_gk; 0, sigma_u^2) prod_i f(t_i | u_gk),
// with relative-accuracy weights (glmm::gauss_hermite_rule_accurate()) and centres found from u = 0 at every
// evaluation (glmm::adaptive_gh_centre()). Per row, z = (log t - eta - u) / sigma_eps and
// log f = dead (z - log sigma_eps - log t) - exp(z), so in u: d1 = (exp(z) - dead) / sigma_eps,
// d2 = -exp(z) / sigma_eps^2 < 0 (h_g is strictly concave), d3 = exp(z) / sigma_eps^3. The gradient is the exact
// gradient of the quadrature, including the centre and scale terms (glmm::adaptive_gh_centre_derivatives()); the
// Hessian stays central differences of it (numerical_hessian()).
class WeibullFrailtyNormalLikelihood {
private:
	Eigen::VectorXd m_y;
	Eigen::VectorXd m_dead;
	Eigen::MatrixXd m_X;
	Eigen::VectorXd m_log_y;
	const int m_n;
	const int m_p;
	const glmm::GHRule m_gh;
	const double m_max_abs_log_sigma;

	std::vector<int> m_group_start;
	std::vector<int> m_group_end;
	Eigen::VectorXd m_group_dead_sum;
	Eigen::VectorXd m_group_dead_log_y_sum;
	int m_n_groups;
	int m_max_group_size;
	Eigen::VectorXd m_eta_all;
	Eigen::VectorXd m_base_wi;    // (log_y - eta) / sigma_eps per obs
	Eigen::VectorXd m_base_exp;   // exp(m_base_wi) per obs
	Eigen::VectorXd m_base_log_w; // log(w_k) + x_k^2, w_k the raw Gauss-Hermite weight
	Eigen::VectorXd m_b_vals;     // K: u_gk of the current cluster
	Eigen::VectorXd m_log_terms;  // K
	Eigen::VectorXd m_post;       // K
	Eigen::MatrixXd m_r_k;        // max_group x K: exp(z_ik)
	Eigen::MatrixXd m_z_k;        // max_group x K: z_ik
	Eigen::VectorXd m_hut, m_huut, m_dmu, m_ds;
	// v1.1.0-TODO-294 plan TODO-22: per-cluster scores, filled by operator() only when set (post-fit).
	glmm_sandwich::ClusterScoreCapture m_capture;

	void build_group_structure(const Eigen::Ref<const Eigen::VectorXi>& group_id) {
		std::vector<int> order(m_n);
		std::iota(order.begin(), order.end(), 0);
		std::stable_sort(order.begin(), order.end(), [&](int a, int b) {
			return group_id[a] < group_id[b];
		});

		Eigen::VectorXd y_s(m_n), dead_s(m_n), log_y_s(m_n);
		Eigen::MatrixXd X_s(m_n, m_p);
		for (int i = 0; i < m_n; ++i) {
			y_s[i]     = m_y[order[i]];
			dead_s[i]  = m_dead[order[i]];
			log_y_s[i] = m_log_y[order[i]];
			X_s.row(i) = m_X.row(order[i]);
		}
		m_y     = y_s;
		m_dead  = dead_s;
		m_log_y = log_y_s;
		m_X     = X_s;

		Eigen::VectorXi sorted_gid(m_n);
		for (int i = 0; i < m_n; ++i) sorted_gid[i] = group_id[order[i]];

		auto layout = build_contiguous_group_layout(m_n, [&](int i) { return sorted_gid[i]; });
		m_group_start = layout.start;
		m_group_end.resize(layout.G);
		for (int gi = 0; gi < layout.G; ++gi) {
			m_group_end[gi] = layout.start[gi] + layout.size[gi];
		}
		m_n_groups      = layout.G;
		m_max_group_size = layout.max_size;

		m_group_dead_sum.resize(m_n_groups);
		m_group_dead_log_y_sum.resize(m_n_groups);
		for (int g = 0; g < m_n_groups; ++g) {
			m_group_dead_sum[g]       = m_dead.segment(m_group_start[g], m_group_end[g] - m_group_start[g]).sum();
			m_group_dead_log_y_sum[g] = (m_dead.segment(m_group_start[g], m_group_end[g] - m_group_start[g]).array() *
			                            m_log_y.segment(m_group_start[g], m_group_end[g] - m_group_start[g]).array()).sum();
		}
	}

	// exp(z) for row idx at random intercept u: exp(base_wi - u / sigma_eps), overflow-guarded.
	inline double exp_z(int idx, double u, double inv_eps) const {
		double r = m_base_exp[idx] * std::exp(-u * inv_eps);
		if (!std::isfinite(r)) r = std::exp(std::min(m_base_wi[idx] - u * inv_eps, 700.0));
		return r;
	}

	// h_g(u) up to a constant, with its first two derivatives.
	inline void cluster_log_posterior(int start, int sz, double u, double inv_eps, double inv_su2,
	                                  double& h, double& d1, double& d2) const {
		h = -0.5 * u * u * inv_su2;
		d1 = -u * inv_su2;
		d2 = -inv_su2;
		for (int i = 0; i < sz; ++i) {
			const int idx = start + i;
			const double r = exp_z(idx, u, inv_eps);
			h += m_dead[idx] * (m_base_wi[idx] - u * inv_eps) - r;
			d1 += (r - m_dead[idx]) * inv_eps;
			d2 -= r * inv_eps * inv_eps;
		}
	}

public:
	WeibullFrailtyNormalLikelihood(const Eigen::Ref<const Eigen::VectorXd>& y,
							 const Eigen::Ref<const Eigen::VectorXd>& dead,
							 const Eigen::Ref<const Eigen::MatrixXd>& X,
							 const Eigen::Ref<const Eigen::VectorXi>& group_id,
							 int n_gh,
							 double max_abs_log_sigma) :
		m_y(y), m_dead(dead), m_X(X), m_log_y(y.array().log().matrix()),
		m_n(y.size()), m_p(X.cols()), m_gh(glmm::gauss_hermite_rule_accurate(n_gh)),
		m_max_abs_log_sigma(max_abs_log_sigma) {

		build_group_structure(group_id);

		const int K = (int)m_gh.nodes.size();
		const int q = m_p + 2;
		m_eta_all.resize(m_n);
		m_base_wi.resize(m_n);
		m_base_exp.resize(m_n);
		m_base_log_w = m_gh.log_norm_weights.array() + 0.5 * std::log(M_PI) + m_gh.nodes.array().square();
		m_b_vals.resize(K);
		m_log_terms.resize(K);
		m_post.resize(K);
		m_r_k.resize(std::max(1, m_max_group_size), K);
		m_z_k.resize(std::max(1, m_max_group_size), K);
		m_hut.resize(q);
		m_huut.resize(q);
		m_dmu.resize(q);
		m_ds.resize(q);
	}

	// G x (p + 2) matrix that operator() fills with each cluster's log-likelihood score; nullptr (every
	// optimizer call) turns it off.
	void set_score_capture(Eigen::MatrixXd* score_g) { m_capture.rows = score_g; }

	double operator()(const Eigen::VectorXd& params, Eigen::VectorXd& grad) {
		const Eigen::VectorXd beta = params.head(m_p);
		const double log_sigma_eps  = std::max(-m_max_abs_log_sigma, std::min(m_max_abs_log_sigma, params[m_p]));
		const double sigma_eps      = std::exp(log_sigma_eps);
		const double log_sigma_u    = std::max(-m_max_abs_log_sigma, std::min(m_max_abs_log_sigma, params[m_p + 1]));
		const double sigma_u        = std::exp(log_sigma_u);
		const double inv_eps        = 1.0 / sigma_eps;
		const double inv_su2        = 1.0 / (sigma_u * sigma_u);
		const int K = (int)m_gh.nodes.size();

		m_eta_all.noalias() = m_X * beta;
		m_base_wi  = (m_log_y - m_eta_all) * inv_eps;
		m_base_exp = m_base_wi.array().exp();

		// grad accumulates the gradient of the NEGATIVE log-likelihood
		// (matching the convention of the other likelihood functors, e.g.
		// fast_weibull_regression.cpp: return -loglik, grad = d(-loglik)/d params).
		double total_neg_ll = 0.0;
		grad.setZero(m_p + 2);
		m_capture.start(m_n_groups, m_p + 2);
		for (int g = 0; g < m_n_groups; ++g) {
			m_capture.begin(grad);
			const int start = m_group_start[g];
			const int sz    = m_group_end[g] - start;

			double mu_g = 0.0, scale_g = sigma_u;
			glmm::adaptive_gh_centre([&](double u, double& h, double& d1, double& d2) {
				cluster_log_posterior(start, sz, u, inv_eps, inv_su2, h, d1, d2);
			}, sigma_u, mu_g, scale_g);

			const double log_jac = std::log(std::sqrt(2.0) * scale_g) - 0.5 * std::log(2.0 * M_PI) - log_sigma_u;
			const double const_g = m_group_dead_sum[g] * (-log_sigma_eps) - m_group_dead_log_y_sum[g];
			for (int k = 0; k < K; ++k) {
				const double b = mu_g + std::sqrt(2.0) * scale_g * m_gh.nodes[k];
				m_b_vals[k] = b;
				double ll = m_base_log_w[k] + log_jac - 0.5 * b * b * inv_su2 + const_g;
				for (int i = 0; i < sz; ++i) {
					const int idx = start + i;
					const double z = m_base_wi[idx] - b * inv_eps;
					const double r = exp_z(idx, b, inv_eps);
					ll += m_dead[idx] * z - r;
					m_r_k(i, k) = r;
					m_z_k(i, k) = z;
				}
				m_log_terms[k] = ll;
			}
			const double ll_g = glmm::log_sum_exp_and_weights(m_log_terms, m_post);
			if (!std::isfinite(ll_g)) { grad.setZero(); return 1e100; }
			total_neg_ll -= ll_g;

			// Node terms with the centre held fixed, and A_k = d L_k / d u_gk for the centre terms.
			double S1 = 0.0, S2 = 0.0;
			for (int k = 0; k < K; ++k) {
				const double pw = m_post[k];
				if (pw < 1e-15) continue;
				double sum_s = 0.0;
				for (int i = 0; i < sz; ++i) {
					const int idx = start + i;
					const double r = m_r_k(i, k);
					const double d_log_f_d_eta = (r - m_dead[idx]) * inv_eps;
					sum_s += d_log_f_d_eta;
					grad.head(m_p).noalias() -= pw * d_log_f_d_eta * m_X.row(idx).transpose();
					const double z = m_z_k(i, k);
					grad[m_p] -= pw * (r * z - m_dead[idx] * (z + 1.0));
				}
				const double b = m_b_vals[k];
				grad[m_p + 1] -= pw * (b * b * inv_su2 - 1.0);
				const double A_k = sum_s - b * inv_su2;
				S1 += pw * A_k;
				S2 += pw * A_k * std::sqrt(2.0) * m_gh.nodes[k];
			}

			// Centre and scale terms: S1 dmu/dtheta + (S2 + 1/s_g) ds/dtheta (the 1/s_g from log(sqrt(2) s_g)).
			// At u = mu_g, per row: d h_u / d eta = d2, d h_uu / d eta = d3; d h_u / d log sigma_eps =
			// (dead - (z + 1) exp(z)) / sigma_eps, d h_uu / d log sigma_eps = (z + 2) exp(z) / sigma_eps^2.
			m_hut.setZero();
			m_huut.setZero();
			double sum_d2 = 0.0, sum_d3 = 0.0;
			for (int i = 0; i < sz; ++i) {
				const int idx = start + i;
				const double z = m_base_wi[idx] - mu_g * inv_eps;
				const double r = exp_z(idx, mu_g, inv_eps);
				const double d2 = -r * inv_eps * inv_eps;
				const double d3 = r * inv_eps * inv_eps * inv_eps;
				m_hut.head(m_p).noalias() += d2 * m_X.row(idx).transpose();
				m_huut.head(m_p).noalias() += d3 * m_X.row(idx).transpose();
				m_hut[m_p] += (m_dead[idx] - (z + 1.0) * r) * inv_eps;
				m_huut[m_p] += (z + 2.0) * r * inv_eps * inv_eps;
				sum_d2 += d2;
				sum_d3 += d3;
			}
			const double Hc = sum_d2 - inv_su2;
			if (std::isfinite(Hc) && Hc < 0.0) {
				m_hut[m_p + 1] = 2.0 * mu_g * inv_su2;
				m_huut[m_p + 1] = 2.0 * inv_su2;
				glmm::adaptive_gh_centre_derivatives(m_hut, m_huut, sum_d3, Hc, scale_g, m_dmu, m_ds);
				grad.noalias() -= S1 * m_dmu + (S2 + 1.0 / scale_g) * m_ds;
			}
			m_capture.end(g, grad);
		}

		return total_neg_ll;
	}

	Eigen::MatrixXd hessian(const Eigen::VectorXd& params) {
		return numerical_hessian(*this, params);
	}
};

} // namespace

#ifndef EDI_CORE_ONLY
// [[Rcpp::export]]
double get_weibull_frailty_neg_loglik_cpp(const Eigen::Map<Eigen::MatrixXd>& X, SEXP y, SEXP dead, const Eigen::Map<Eigen::VectorXi>& group_id, const Eigen::Map<Eigen::VectorXd>& params, int n_gh = 30, double max_abs_log_sigma = 8.0) {
	NumericVector dead_r_coerced(dead); Eigen::Map<const Eigen::VectorXd> dead_vec_coerced(dead_r_coerced.begin(), dead_r_coerced.size());
	NumericVector y_r_coerced(y); Eigen::Map<const Eigen::VectorXd> y_vec_coerced(y_r_coerced.begin(), y_r_coerced.size());


	

	

	

	

	

	WeibullFrailtyNormalLikelihood obj(y_vec_coerced, dead_vec_coerced, X, group_id, n_gh, max_abs_log_sigma);
	Eigen::VectorXd grad(params.size());
	return obj(params, grad);
}

// Refs: v1.1.0-TODO-294 plan TODO-22
//' Cluster Sandwich Parts of the Log-Normal-Frailty Weibull AFT (C++)
//'
//' The pieces of the cluster (CR0 / CR1) sandwich of the adaptive Gauss-Hermite marginal likelihood of
//' \code{fast_weibull_frailty_cpp()} at \code{params}: one score row per cluster (written by the kernel's
//' own gradient loop), the observed information (the kernel's numerical Hessian) and its inverse.
//' log sigma_u (the last parameter) is held at its estimate when |log sigma_u| >= 5 or when the full
//' information is not positive definite.
//'
//' @param X,y,dead,group_id,n_gh,max_abs_log_sigma As in \code{fast_weibull_frailty_cpp()}.
//' @param params \code{c(beta, log_sigma_eps, log_sigma_u)}.
//' @return A list as \code{fast_ordinal_clmm_sandwich_parts_cpp()} (\code{model = "weibull_frailty"}).
//' @keywords internal
//' @noRd
// [[Rcpp::export]]
List weibull_frailty_cluster_sandwich_parts_cpp(const Eigen::Map<Eigen::MatrixXd>& X, SEXP y, SEXP dead, const Eigen::Map<Eigen::VectorXi>& group_id, const Eigen::Map<Eigen::VectorXd>& params, int n_gh = 30, double max_abs_log_sigma = 8.0) {
	NumericVector dead_r_coerced(dead); Eigen::Map<const Eigen::VectorXd> dead_vec_coerced(dead_r_coerced.begin(), dead_r_coerced.size());
	NumericVector y_r_coerced(y); Eigen::Map<const Eigen::VectorXd> y_vec_coerced(y_r_coerced.begin(), y_r_coerced.size());
	if (y_vec_coerced.size() != X.rows() || dead_vec_coerced.size() != X.rows() || group_id.size() != X.rows())
		Rcpp::stop("X, y, dead and group_id must have one entry per row");
	if (params.size() != X.cols() + 2) Rcpp::stop("params must have length ncol(X) + 2");
	WeibullFrailtyNormalLikelihood obj(y_vec_coerced, dead_vec_coerced, X, group_id, n_gh, max_abs_log_sigma);
	const Eigen::VectorXd par = params;
	Eigen::MatrixXd score_g;
	Eigen::VectorXd grad(par.size());
	obj.set_score_capture(&score_g);
	obj(par, grad);
	obj.set_score_capture(nullptr);
	const Eigen::MatrixXd H = obj.hessian(par);
	return edi::to_rcpp_list(glmm_sandwich::cluster_sandwich_parts("weibull_frailty", score_g, H,
		glmm_sandwich::log_variance_at_boundary(par[X.cols() + 1]),
		glmm_sandwich::sorted_unique_ids(group_id, (int)group_id.size())));
}

// [[Rcpp::export]]
Eigen::VectorXd get_weibull_frailty_score_cpp(const Eigen::Map<Eigen::MatrixXd>& X, SEXP y, SEXP dead, const Eigen::Map<Eigen::VectorXi>& group_id, const Eigen::Map<Eigen::VectorXd>& params, int n_gh = 30, double max_abs_log_sigma = 8.0) {
	NumericVector dead_r_coerced(dead); Eigen::Map<const Eigen::VectorXd> dead_vec_coerced(dead_r_coerced.begin(), dead_r_coerced.size());
	NumericVector y_r_coerced(y); Eigen::Map<const Eigen::VectorXd> y_vec_coerced(y_r_coerced.begin(), y_r_coerced.size());


	

	

	

	

	

	WeibullFrailtyNormalLikelihood obj(y_vec_coerced, dead_vec_coerced, X, group_id, n_gh, max_abs_log_sigma);
	Eigen::VectorXd grad(params.size());
	obj(params, grad);
	return -grad;
}

// [[Rcpp::export]]
Eigen::MatrixXd get_weibull_frailty_hessian_cpp(const Eigen::Map<Eigen::MatrixXd>& X, SEXP y, SEXP dead, const Eigen::Map<Eigen::VectorXi>& group_id, const Eigen::Map<Eigen::VectorXd>& params, int n_gh = 30, double max_abs_log_sigma = 8.0) {
	NumericVector dead_r_coerced(dead); Eigen::Map<const Eigen::VectorXd> dead_vec_coerced(dead_r_coerced.begin(), dead_r_coerced.size());
	NumericVector y_r_coerced(y); Eigen::Map<const Eigen::VectorXd> y_vec_coerced(y_r_coerced.begin(), y_r_coerced.size());


	

	

	

	

	

	WeibullFrailtyNormalLikelihood obj(y_vec_coerced, dead_vec_coerced, X, group_id, n_gh, max_abs_log_sigma);
	return -obj.hessian(params);
}
#endif // EDI_CORE_ONLY

// Portable core for fast_weibull_frailty_cpp.
edi::ResultMap fast_weibull_frailty_internal(
	const Eigen::Ref<const Eigen::MatrixXd>& X,
	const Eigen::Ref<const Eigen::VectorXd>& y,
	const Eigen::Ref<const Eigen::VectorXd>& dead,
	const Eigen::Ref<const Eigen::VectorXi>& group_id,
	std::optional<Eigen::VectorXd> warm_start_params = std::nullopt,
	std::optional<Eigen::VectorXd> warm_start_beta = std::nullopt,
	bool estimate_only = false,
	int n_gh = 30,
	double max_abs_log_sigma = 8.0,
	int maxit = 300,
	double eps_g = 1e-6,
	std::optional<Eigen::VectorXi> fixed_idx = std::nullopt,
	std::optional<Eigen::VectorXd> fixed_values = std::nullopt,
	std::string optimization_alg = "lbfgs",
	std::optional<Eigen::MatrixXd> warm_start_fisher_info = std::nullopt
) {
	const int p     = (int)X.cols();
	const int n_par = p + 2;
	if (warm_start_beta.has_value() && warm_start_beta->size() != p && warm_start_beta->size() != n_par)
		throw std::invalid_argument("warm_start_beta must have length ncol(X) or ncol(X) + 2");

	WeibullFrailtyNormalLikelihood obj(y, dead, X, group_id, n_gh, max_abs_log_sigma);

	Eigen::VectorXd par(n_par);
	if (warm_start_params.has_value()) {
		if (warm_start_params->size() != n_par)
			throw std::invalid_argument("warm_start_params must have length ncol(X) + 2");
		if (!warm_start_params->allFinite())
			throw std::invalid_argument("warm_start_params must contain only finite values");
		par = *warm_start_params;
	} else if (warm_start_beta.has_value()) {
		const Eigen::VectorXd& sb = *warm_start_beta;
		if (sb.size() == n_par) {
			par = sb;
		} else if (sb.size() == p) {
			par.head(p) = sb;
			par[p] = 0.0;
			par[p+1] = -3.0;
		}
	} else {
		Eigen::VectorXd log_y = y.array().log().matrix();
		Eigen::ColPivHouseholderQR<Eigen::MatrixXd> qr(X);
		Eigen::VectorXd beta_init = qr.solve(log_y);
		par.head(p) = beta_init;
		Eigen::VectorXd resid = log_y - X * par.head(p);
		const double std_resid = std::sqrt(resid.squaredNorm() / std::max(1, (int)y.size() - p));
		par[p]     = std::log(std_resid * 0.7797);
		par[p + 1] = 0.0;
	}

	FixedParamSpec fixed_spec = make_fixed_param_spec(n_par, fixed_idx, fixed_values);

	Eigen::MatrixXd info_start;
	Eigen::MatrixXd* info_start_ptr = nullptr;
	if (warm_start_fisher_info.has_value()) {
		info_start = *warm_start_fisher_info;
		if (info_start.rows() != n_par || info_start.cols() != n_par)
			throw std::invalid_argument("warm_start_fisher_info must be square with ncol(X) + 2 rows");
		if (!info_start.allFinite())
			throw std::invalid_argument("warm_start_fisher_info must contain only finite values");
		info_start_ptr = &info_start;
	}

	double neg_ll  = std::numeric_limits<double>::quiet_NaN();
	bool converged = false;
	int niter = maxit;
	bool hit_iteration_cap = false;
	double gradient_norm = std::numeric_limits<double>::quiet_NaN();
	FixedParamSpec vcov_spec = fixed_spec;  // + log sigma_u when certified at its clamp
	bool at_variance_boundary = false;
	try {
		LikelihoodFitResult fit = optimize_fixed_likelihood(obj, par, fixed_spec, maxit, eps_g, optimization_alg, "lbfgs", 0, info_start_ptr);
		par       = fit.params;
		neg_ll    = fit.value;
		converged = std::isfinite(neg_ll) && fit.converged;
		hit_iteration_cap = std::isfinite(neg_ll) && fit.hit_iteration_cap;
		niter = fit.niter;
		gradient_norm = fit.gradient_norm;
		// DECISION-v1.1.0-TODO-324c: when the MLE is sigma_u = 0, log sigma_u runs to the -max_abs_log_sigma clamp,
		// where the information is singular and the shared rule gives no verdict; certify that boundary on the
		// remaining block (KKT in sigma_u^2 >= 0, certify_variance_lower_bound()).
		if (!converged && std::isfinite(neg_ll)) {
			const std::vector<EdiVarianceLowerBound> bounds{{p + 1, -max_abs_log_sigma}};
			EdiVarianceBoundaryCertification bc = certify_variance_lower_bound(obj, fit, fixed_spec, bounds, maxit, eps_g);
			if (bc.certified) {
				par = bc.fit.params;
				neg_ll = bc.fit.value;
				converged = true;
				hit_iteration_cap = false;
				niter = bc.fit.niter;
				gradient_norm = bc.fit.gradient_norm;
				vcov_spec = bc.spec;
				at_variance_boundary = true;
			}
		}
	} catch (...) {}
	// If neg_ll is still NA (optimizer threw or returned non-finite value), evaluate at last iterate
	if (!std::isfinite(neg_ll) && par.allFinite()) {
		Eigen::VectorXd grad_tmp(n_par);
		double val = obj(par, grad_tmp);
		if (std::isfinite(val)) neg_ll = val;
	}

	double ssq_b_T = std::numeric_limits<double>::quiet_NaN();
	Eigen::MatrixXd vcov = Eigen::MatrixXd::Constant(n_par, n_par, std::numeric_limits<double>::quiet_NaN());
	Eigen::VectorXd score = Eigen::VectorXd::Constant(n_par, std::numeric_limits<double>::quiet_NaN());
	Eigen::MatrixXd information = Eigen::MatrixXd::Constant(n_par, n_par, std::numeric_limits<double>::quiet_NaN());
	if (!estimate_only && converged) {
		Eigen::VectorXd grad(n_par);
		obj(par, grad);
		score = -grad;
		information = obj.hessian(par);
		// At a certified sigma_u = 0 boundary the covariance is the free block's (log sigma_u held at its clamp;
		// its own row and column stay NaN).
		Eigen::MatrixXd info_free = subset_matrix(information, vcov_spec.free_idx, vcov_spec.free_idx);
		Eigen::LDLT<Eigen::MatrixXd> ldlt(info_free);
		if (ldlt.info() == Eigen::Success) {
			Eigen::MatrixXd inv_free = ldlt.solve(Eigen::MatrixXd::Identity(info_free.rows(), info_free.cols()));
			vcov = expand_free_covariance(n_par, vcov_spec, inv_free, true);
			if (vcov.allFinite() || (at_variance_boundary && !fixed_spec.has_fixed && inv_free.allFinite()))
				ssq_b_T = vcov(0, 0);  // j_T = 0 usually
		}
	}

	Eigen::MatrixXd neg_information = -information;
	return edi::ResultMap()
		.set("params", par)
		.set("b", par.head(p))
		.set("log_sigma_eps", par[p])
		.set("log_sigma_u", par[p + 1])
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
		.set("gradient_norm", gradient_norm)
		.set("neg_loglik", neg_ll)
		.set("neg_ll", neg_ll)
		.set("loglik", std::isfinite(neg_ll) ? -neg_ll : std::numeric_limits<double>::quiet_NaN());
}

#ifndef EDI_CORE_ONLY
// [[Rcpp::export]]
List fast_weibull_frailty_cpp(const Eigen::Map<Eigen::MatrixXd>& X, SEXP y, SEXP dead, const Eigen::Map<Eigen::VectorXi>& group_id, Rcpp::Nullable<Rcpp::NumericVector> warm_start_params = R_NilValue, Rcpp::Nullable<Rcpp::NumericVector> warm_start_beta = R_NilValue, bool estimate_only = false, int n_gh = 30, double max_abs_log_sigma = 8.0, int maxit = 300, double eps_g = 1e-6, Rcpp::Nullable<Rcpp::IntegerVector> fixed_idx = R_NilValue, Rcpp::Nullable<Rcpp::NumericVector> fixed_values = R_NilValue, std::string optimization_alg = "lbfgs", Rcpp::Nullable<Rcpp::NumericMatrix> warm_start_fisher_info = R_NilValue) {
	NumericVector dead_r_coerced(dead); Eigen::Map<const Eigen::VectorXd> dead_vec_coerced(dead_r_coerced.begin(), dead_r_coerced.size());
	NumericVector y_r_coerced(y); Eigen::Map<const Eigen::VectorXd> y_vec_coerced(y_r_coerced.begin(), y_r_coerced.size());


	

	

	

	

	edi::ResultMap res = fast_weibull_frailty_internal(
		X, y_vec_coerced, dead_vec_coerced, group_id,
		nullable_to_optional<Eigen::VectorXd>(warm_start_params),
		nullable_to_optional<Eigen::VectorXd>(warm_start_beta),
		estimate_only, n_gh, max_abs_log_sigma, maxit, eps_g,
		nullable_to_optional<Eigen::VectorXi>(fixed_idx),
		nullable_to_optional<Eigen::VectorXd>(fixed_values),
		optimization_alg,
		nullable_to_optional<Eigen::MatrixXd>(warm_start_fisher_info));
	return edi::to_rcpp_list(res);
}
#endif // EDI_CORE_ONLY
