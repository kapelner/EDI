#ifdef EDI_CORE_ONLY
#include "_helper_functions_core.h"
#include <vector>
#include "result_map.h"
#else
#include "_helper_functions.h"
#include "result_map_rcpp.h"
#include <RcppEigen.h>
#endif
#include "_glmm_engine.h"
#include <cmath>
#include <limits>
#include <optional>
#include <string>
#include <stdexcept>

#ifndef EDI_CORE_ONLY
using namespace Rcpp;
#endif

namespace {


inline double log_sum_exp_cpp(const Eigen::Ref<const Eigen::VectorXd>& x) {
	const double m = x.maxCoeff();
	if (!std::isfinite(m)) return m;
	return m + std::log((x.array() - m).exp().sum());
}

// GHRule is now the canonical glmm::GHRule from _glmm_engine.h (included
// above) -- this file's own copy of the struct was byte-identical and a
// hard redefinition error if this file and fast_logistic_glmm.cpp (which
// had its own identical copy) were ever merged into one unity translation
// unit (see unity_build_collision_audit.md). gauss_hermite_rule itself is
// left as this file's own function (not deduplicated against
// glmm::gauss_hermite_rule, which computes the same values) since only the
// struct actually collided; consolidating the near-duplicate functions is a
// separate, out-of-scope cleanup.
using GHRule = glmm::GHRule;

GHRule gauss_hermite_rule(int n) {
	Eigen::MatrixXd J = Eigen::MatrixXd::Zero(n, n);
	for (int i = 0; i < n - 1; ++i) {
		const double v = std::sqrt((i + 1.0) / 2.0);
		J(i, i + 1) = v;
		J(i + 1, i) = v;
	}
	Eigen::SelfAdjointEigenSolver<Eigen::MatrixXd> es(J);
	Eigen::VectorXd nodes = es.eigenvalues();
	Eigen::VectorXd weights = std::sqrt(M_PI) * es.eigenvectors().row(0).array().square().matrix();
	GHRule rule;
	rule.nodes = nodes;
	rule.log_norm_weights = weights.array().log() - 0.5 * std::log(M_PI);
	return rule;
}

class ClogitPlusGLMMObjective {
private:
	const Eigen::Map<const Eigen::MatrixXd> X_disc;
	const Eigen::Map<const Eigen::VectorXd> y_disc;
	const Eigen::Map<const Eigen::MatrixXd> X_conc;
	const Eigen::Map<const Eigen::VectorXd> y_conc;
	const Eigen::Map<const Eigen::VectorXi> group_conc;
	const Eigen::Map<const Eigen::VectorXd> weights_disc;
	const Eigen::Map<const Eigen::VectorXd> weights_conc;
	const int q;
	const bool has_discordant;
	const bool has_concordant;
	const GHRule gh;
	// v1.0.7-TODO-177: relative-accuracy rule for the adaptive integral of concordant groups larger than 2.
	const GHRule gh_acc;
	const double max_abs_log_sigma;
	const std::vector<int> m_grp_start_conc;
	const std::vector<int> m_grp_size_conc;
	const int m_G_conc;
	const int m_max_group_size_conc;
	// Case weights on the GLMM part (DECISION-v1.1.0-TODO-321c): each concordant pair's / reservoir
	// unit's integrated log-likelihood is multiplied by its group weight (outside the integral) =
	// the mean of its rows' weights_conc (glmm::cluster_case_weights()); m_w_row_conc is that group
	// weight expanded to the group's rows, used by the terms linear in the per-row derivatives.
	const std::vector<double> m_grp_w_conc;
	const Eigen::VectorXd m_w_row_conc;
	const Eigen::VectorXd m_grp_y_sum_conc;
	mutable Eigen::VectorXd m_eta_conc_all;
	mutable Eigen::VectorXd m_grp_y_eta0_conc;
	Eigen::VectorXd m_ll_g_vec;
	mutable Eigen::MatrixXd m_log_terms_mat;
	Eigen::MatrixXd m_mu_conc_all_k_mat;
	Eigen::VectorXd m_weighted_res;
	mutable Eigen::ArrayXd m_eta_k_g;    // per-group scratch — eliminates per-call inner-loop allocs
	Eigen::VectorXd m_grad_beta_conc;    // beta gradient accumulator — eliminates per-call alloc
	// hessian() scratch — promoted from per-call locals
	mutable Eigen::MatrixXd m_w_conc_all_k_mat;  // n_conc × n_gh
	mutable Eigen::MatrixXd m_mu_group_sum_mat;  // G × n_gh
	mutable Eigen::MatrixXd m_w_group_sum_mat;   // G × n_gh
	mutable Eigen::MatrixXd m_res_group_sum_mat; // G × n_gh
	mutable Eigen::VectorXd m_hess_pk_vec;       // G
	mutable Eigen::VectorXd m_hess_d2L;          // n_beta
	mutable Eigen::VectorXd m_hess_beta_avg;     // n_beta
	mutable Eigen::MatrixXd m_hess_beta_beta;    // n_beta × n_beta
	mutable Eigen::VectorXd m_hess_beta_sigma;   // n_beta
	mutable Eigen::VectorXd m_hess_g_beta;       // n_beta
	// v1.1.0-TODO-294 plan TODO-22: per-cluster scores, filled by operator() only when set (post-fit):
	// first one row per discordant pair (row of X_disc), then one per concordant group.
	Eigen::MatrixXd* m_score_g = nullptr;

	static ContiguousGroupLayout build_concordant_layout(const Eigen::Ref<const Eigen::VectorXi>& group_conc_) {
		return build_contiguous_group_layout(group_conc_.size(), [&](int idx) { return group_conc_[idx]; });
	}

	static Eigen::VectorXd build_group_y_sum(const Eigen::Ref<const Eigen::VectorXd>& y_conc_,
	                                         const std::vector<int>& grp_start,
	                                         const std::vector<int>& grp_size) {
		Eigen::VectorXd out(grp_start.size());
		for (int gi = 0; gi < static_cast<int>(grp_start.size()); ++gi) {
			out[gi] = y_conc_.segment(grp_start[gi], grp_size[gi]).sum();
		}
		return out;
	}

	static Eigen::VectorXd expand_group_weights(const std::vector<double>& grp_w, const std::vector<int>& grp_start,
	                                            const std::vector<int>& grp_size, Eigen::Index n) {
		Eigen::VectorXd out = Eigen::VectorXd::Ones(n);
		for (int gi = 0; gi < static_cast<int>(grp_start.size()); ++gi)
			out.segment(grp_start[gi], grp_size[gi]).setConstant(grp_w[gi]);
		return out;
	}

public:
	ClogitPlusGLMMObjective(
		const Eigen::Map<const Eigen::MatrixXd>& X_disc_,
		const Eigen::Map<const Eigen::VectorXd>& y_disc_,
		const Eigen::Map<const Eigen::MatrixXd>& X_conc_,
		const Eigen::Map<const Eigen::VectorXd>& y_conc_,
		const Eigen::Map<const Eigen::VectorXi>& group_conc_,
		const Eigen::Map<const Eigen::VectorXd>& weights_disc_,
		const Eigen::Map<const Eigen::VectorXd>& weights_conc_,
		const bool has_discordant_,
		const bool has_concordant_,
		const int n_gh = 20,
		const double max_abs_log_sigma_ = 8.0
	) :
		X_disc(X_disc_), y_disc(y_disc_), X_conc(X_conc_), y_conc(y_conc_),
		group_conc(group_conc_), weights_disc(weights_disc_), weights_conc(weights_conc_),
		q(has_discordant_ ? (int)X_disc_.cols() : (int)X_conc_.cols()), has_discordant(has_discordant_),
		has_concordant(has_concordant_), gh(gauss_hermite_rule(n_gh)), gh_acc(glmm::gauss_hermite_rule_accurate(n_gh)),
		max_abs_log_sigma(max_abs_log_sigma_),
			m_grp_start_conc(build_concordant_layout(group_conc_).start),
		m_grp_size_conc(build_concordant_layout(group_conc_).size),
		m_G_conc(static_cast<int>(m_grp_start_conc.size())),
		m_max_group_size_conc(build_concordant_layout(group_conc_).max_size),
		m_grp_w_conc(glmm::cluster_case_weights(weights_conc_.data(), m_grp_start_conc, m_grp_size_conc)),
		m_w_row_conc(expand_group_weights(m_grp_w_conc, m_grp_start_conc, m_grp_size_conc, X_conc_.rows())),
		m_grp_y_sum_conc(build_group_y_sum(y_conc_, m_grp_start_conc, m_grp_size_conc)),
		m_eta_conc_all(std::max(1, static_cast<int>(X_conc_.rows()))),
		m_grp_y_eta0_conc(std::max(1, static_cast<int>(m_grp_start_conc.size()))),
		m_ll_g_vec(std::max(1, static_cast<int>(m_grp_start_conc.size()))),
		m_log_terms_mat(std::max(1, static_cast<int>(m_grp_start_conc.size())), n_gh),
		m_mu_conc_all_k_mat(std::max(1, static_cast<int>(X_conc_.rows())), n_gh),
		m_weighted_res(std::max(1, build_concordant_layout(group_conc_).max_size)),
		m_eta_k_g(std::max(1, m_max_group_size_conc)),
		m_grad_beta_conc(std::max(1, static_cast<int>(X_conc_.cols()))),
		m_w_conc_all_k_mat(std::max(1, static_cast<int>(X_conc_.rows())), n_gh),
		m_mu_group_sum_mat(std::max(1, static_cast<int>(m_grp_start_conc.size())), n_gh),
		m_w_group_sum_mat(std::max(1, static_cast<int>(m_grp_start_conc.size())), n_gh),
		m_res_group_sum_mat(std::max(1, static_cast<int>(m_grp_start_conc.size())), n_gh),
		m_hess_pk_vec(std::max(1, static_cast<int>(m_grp_start_conc.size()))),
		m_hess_d2L(std::max(1, static_cast<int>(X_conc_.cols()))),
		m_hess_beta_avg(std::max(1, static_cast<int>(X_conc_.cols()))),
		m_hess_beta_beta(std::max(1, static_cast<int>(X_conc_.cols())),
		                 std::max(1, static_cast<int>(X_conc_.cols()))),
		m_hess_beta_sigma(std::max(1, static_cast<int>(X_conc_.cols()))),
		m_hess_g_beta(std::max(1, static_cast<int>(X_conc_.cols()))) {}

	double neg_clogit(const Eigen::Ref<const Eigen::VectorXd>& beta_no_intercept) const {
		if (!has_discordant) return 0.0;
		const Eigen::ArrayXd eta = (X_disc * beta_no_intercept).array();
		const Eigen::ArrayXd ll = y_disc.array() * eta - log1pexp_array_safe(eta);  // vectorized softplus
		if (!ll.allFinite()) return 1e100;
		return -(weights_disc.array() * ll).sum();
	}

	// v1.0.7-TODO-177 (DECISION-v1.0.7-TODO-177): a concordant group larger than 2 is integrated by adaptive
	// Gauss-Hermite quadrature (centred at the group's conditional mode, scaled by (-h'')^(-1/2), recentred from u = 0
	// on every evaluation), as fast_logistic_glmm.cpp. KK designs form only pairs and singletons, which keep the
	// plain rule below, so their fits are unchanged. Returns w_g log I_g; with `g_ll` (length P) it adds the exact
	// gradient of w_g log I_g (centre and scale terms included). hessian() differences that gradient for these groups.
	double adaptive_group_ll(const Eigen::Ref<const Eigen::VectorXd>& par_full, int gi, Eigen::VectorXd* g_ll) const {
		const int P = (int)par_full.size(), nb = P - 1;
		const double log_sigma = par_full[P - 1];
		const double sigma = std::exp(log_sigma), inv_s2 = 1.0 / (sigma * sigma);
		const int s = m_grp_start_conc[gi], sz = m_grp_size_conc[gi];
		const auto Xg = X_conc.middleRows(s, sz);
		const Eigen::VectorXd eta0 = Xg * par_full.head(nb);
		auto plg = [](double e) { return e >= 0.0 ? 1.0 / (1.0 + std::exp(-e)) : std::exp(e) / (1.0 + std::exp(e)); };
		double mu_g = 0.0, s_g = sigma;
		glmm::adaptive_gh_centre([&](double u, double& h, double& d1, double& d2) {
			h = -0.5 * u * u * inv_s2; d1 = -u * inv_s2; d2 = -inv_s2;
			for (int i = 0; i < sz; ++i) {
				const double e = eta0[i] + u, m = plg(e);
				h += y_conc[s + i] * e - log1pexp_safe(e); d1 += y_conc[s + i] - m; d2 -= m * (1.0 - m);
			}
		}, sigma, mu_g, s_g);
		const Eigen::VectorXd& x = gh_acc.nodes;
		const int K = (int)x.size();
		const double log_jac = std::log(std::sqrt(2.0) * s_g) - 0.5 * std::log(2.0 * M_PI) - log_sigma;
		Eigen::VectorXd lt(K), post(K), Ak(K);
		Eigen::MatrixXd res(sz, K);
		for (int k = 0; k < K; ++k) {
			const double b = mu_g + std::sqrt(2.0) * s_g * x[k];
			double ll = gh_acc.log_norm_weights[k] + 0.5 * std::log(M_PI) + x[k] * x[k] + log_jac - 0.5 * b * b * inv_s2;
			double a = -b * inv_s2;
			for (int i = 0; i < sz; ++i) {
				const double e = eta0[i] + b;
				ll += y_conc[s + i] * e - log1pexp_safe(e);
				res(i, k) = y_conc[s + i] - plg(e);
				a += res(i, k);
			}
			lt[k] = ll; Ak[k] = a;
		}
		const double ll_g = glmm::log_sum_exp_and_weights(lt, post);
		const double wg = m_grp_w_conc[gi];
		if (!g_ll || !std::isfinite(ll_g)) return wg * ll_g;
		Eigen::VectorXd g = Eigen::VectorXd::Zero(P);
		g.head(nb) = Xg.transpose() * (res * post);
		double S1 = 0.0, S2 = 0.0, w_sigma = 0.0;
		for (int k = 0; k < K; ++k) {
			const double b = mu_g + std::sqrt(2.0) * s_g * x[k];
			w_sigma += post[k] * (b * b * inv_s2 - 1.0);
			S1 += post[k] * Ak[k];
			S2 += post[k] * Ak[k] * std::sqrt(2.0) * x[k];
		}
		g[P - 1] = w_sigma;
		Eigen::VectorXd hut = Eigen::VectorXd::Zero(P), huut = Eigen::VectorXd::Zero(P);
		double sum_d2 = 0.0, sum_d3 = 0.0;
		for (int i = 0; i < sz; ++i) {
			const double m = plg(eta0[i] + mu_g), d2 = -m * (1.0 - m), d3 = d2 * (1.0 - 2.0 * m);
			hut.head(nb) += d2 * Xg.row(i).transpose();
			huut.head(nb) += d3 * Xg.row(i).transpose();
			sum_d2 += d2; sum_d3 += d3;
		}
		const double Hc = sum_d2 - inv_s2;
		if (std::isfinite(Hc) && Hc < 0.0) {
			hut[P - 1] = 2.0 * mu_g * inv_s2; huut[P - 1] = 2.0 * inv_s2;
			Eigen::VectorXd dmu(P), ds(P);
			glmm::adaptive_gh_centre_derivatives(hut, huut, sum_d3, Hc, s_g, dmu, ds);
			g += S1 * dmu + (S2 + 1.0 / s_g) * ds;
		}
		*g_ll += wg * g;
		return wg * ll_g;
	}

	double neg_glmm(const Eigen::Ref<const Eigen::VectorXd>& par_full) const {
		if (!has_concordant) return 0.0;
		const int p_full = par_full.size();
		const double log_sigma = par_full[p_full - 1];
		if (!std::isfinite(log_sigma) || std::abs(log_sigma) > max_abs_log_sigma) return 1e100;
		const double sigma = std::exp(log_sigma);
		const Eigen::VectorXd b_vals = std::sqrt(2.0) * sigma * gh.nodes;
		const int n_nodes = (int)b_vals.size();

		m_eta_conc_all.noalias() = X_conc * par_full.head(p_full - 1);
		for (int gi = 0; gi < m_G_conc; ++gi) {
			const int warm_start_params = m_grp_start_conc[gi];
			const int sz = m_grp_size_conc[gi];
			m_grp_y_eta0_conc[gi] = y_conc.segment(warm_start_params, sz).dot(m_eta_conc_all.segment(warm_start_params, sz));
		}
		for (int k = 0; k < n_nodes; ++k) {
			for (int gi = 0; gi < m_G_conc; ++gi) {
				const int warm_start_params = m_grp_start_conc[gi];
				const int sz = m_grp_size_conc[gi];
				m_eta_k_g.head(sz) = m_eta_conc_all.segment(warm_start_params, sz).array() + b_vals[k];
				double lse_sum = 0.0;
				for (int j = 0; j < sz; ++j) lse_sum += log1pexp_safe(m_eta_k_g[j]);
				m_log_terms_mat(gi, k) = gh.log_norm_weights[k]
				                         + m_grp_y_eta0_conc[gi]
				                         + b_vals[k] * m_grp_y_sum_conc[gi]
				                         - lse_sum;
			}
		}
		double total_ll = 0.0;
		for (int gi = 0; gi < m_G_conc; ++gi) {
			if (m_grp_size_conc[gi] > 2) {
				const double c = adaptive_group_ll(par_full, gi, nullptr);
				if (!std::isfinite(c)) return 1e100;
				total_ll += c;
				continue;
			}
			const double ll_g = log_sum_exp_cpp(m_log_terms_mat.row(gi));
			if (!std::isfinite(ll_g)) return 1e100;
			total_ll += m_grp_w_conc[gi] * ll_g;
		}
		return -total_ll;
	}

	double value(const Eigen::Ref<const Eigen::VectorXd>& par) const {
		double out = 0.0;
		if (has_discordant) {
			const Eigen::VectorXd beta_no_intercept =
				has_concordant ? par.segment(1, q) : par.head(q);
			out += neg_clogit(beta_no_intercept);
		}
		if (has_concordant) out += neg_glmm(par);
		if (!std::isfinite(out)) return 1e100;
		return out;
	}

	// (n_disc + G_conc) x P matrix that operator() fills with each cluster's (weighted) log-likelihood
	// score: rows 1..n_disc are the discordant pairs (X_disc rows; none when !has_discordant), the rest
	// the concordant groups in run order (none when !has_concordant). nullptr turns it off.
	void set_score_capture(Eigen::MatrixXd* score_g) { m_score_g = score_g; }
	int n_concordant_groups() const { return m_G_conc; }

	double operator()(const Eigen::Ref<const Eigen::VectorXd>& par, Eigen::VectorXd& grad) {
		const int p_full = par.size();
		grad.setZero(p_full);
		double total_nll = 0.0;
		const int n_disc_rows = has_discordant ? (int)X_disc.rows() : 0;
		if (m_score_g) m_score_g->setZero(n_disc_rows + (has_concordant ? m_G_conc : 0), p_full);

		// 1. Conditional Logistic component
		if (has_discordant) {
			const Eigen::VectorXd beta_no_intercept =
				has_concordant ? par.segment(1, q) : par.head(q);
			
			const Eigen::VectorXd eta_d = X_disc * beta_no_intercept;
			const Eigen::VectorXd mu_d = plogis_array_safe(eta_d.array()).matrix();
			total_nll += (weights_disc.array() * (log1pexp_array_safe(eta_d.array()) - y_disc.array() * eta_d.array())).sum();

			Eigen::VectorXd grad_clogit = X_disc.transpose() * (weights_disc.array() * (mu_d - y_disc).array()).matrix();
			if (has_concordant) {
				grad.segment(1, q) += grad_clogit;
			} else {
				grad.head(q) += grad_clogit;
			}
			if (m_score_g) {
				const int off = has_concordant ? 1 : 0;
				for (int i = 0; i < n_disc_rows; ++i)
					m_score_g->row(i).segment(off, q) = (weights_disc[i] * (y_disc[i] - mu_d[i])) * X_disc.row(i);
			}
		}

		// 2. GLMM component
		if (has_concordant) {
			const double log_sigma = par[p_full - 1];
			const double sigma = std::exp(log_sigma);
			const Eigen::VectorXd beta = par.head(p_full - 1);
			const Eigen::VectorXd b_vals = std::sqrt(2.0) * sigma * gh.nodes;
			const int n_nodes = (int)b_vals.size();

			m_eta_conc_all.noalias() = X_conc * beta;
			for (int gi = 0; gi < m_G_conc; ++gi) {
				const int warm_start_params = m_grp_start_conc[gi];
				const int sz = m_grp_size_conc[gi];
				m_grp_y_eta0_conc[gi] = y_conc.segment(warm_start_params, sz).dot(m_eta_conc_all.segment(warm_start_params, sz));
			}

			for (int k = 0; k < n_nodes; ++k) {
				for (int gi = 0; gi < m_G_conc; ++gi) {
					const int warm_start_params = m_grp_start_conc[gi];
					const int sz = m_grp_size_conc[gi];
					m_eta_k_g.head(sz) = m_eta_conc_all.segment(warm_start_params, sz).array() + b_vals[k];
					m_mu_conc_all_k_mat.col(k).segment(warm_start_params, sz) =
						(1.0 / (1.0 + (-m_eta_k_g.head(sz)).exp())).matrix();
					double lse_sum = 0.0;
					for (int j = 0; j < sz; ++j) lse_sum += log1pexp_safe(m_eta_k_g[j]);
					m_log_terms_mat(gi, k) = gh.log_norm_weights[k] +
					                       m_grp_y_eta0_conc[gi] +
					                       b_vals[k] * m_grp_y_sum_conc[gi] -
					                       lse_sum;
				}
			}

			for (int gi = 0; gi < m_G_conc; ++gi) {
				if (m_grp_size_conc[gi] > 2) {
					Eigen::VectorXd g_ll = Eigen::VectorXd::Zero(p_full);
					total_nll -= adaptive_group_ll(par, gi, &g_ll);
					grad -= g_ll;
					if (m_score_g) m_score_g->row(n_disc_rows + gi) = g_ll.transpose();
					continue;
				}
				m_ll_g_vec[gi] = log_sum_exp_cpp(m_log_terms_mat.row(gi));
				total_nll -= m_grp_w_conc[gi] * m_ll_g_vec[gi];
			}

			m_grad_beta_conc.setZero();
			double grad_log_sigma_conc = 0.0;

			for (int gi = 0; gi < m_G_conc; ++gi) {
				const int warm_start_params = m_grp_start_conc[gi];
				const int sz = m_grp_size_conc[gi];
				if (sz > 2) continue;  // adaptive group: gradient added above
				m_weighted_res.head(sz).setZero();
				double grad_log_sigma_gi = 0.0;

				for (int k = 0; k < n_nodes; ++k) {
					const double pk = std::exp(m_log_terms_mat(gi, k) - m_ll_g_vec[gi]);
					if (pk < 1e-15) continue;
					m_weighted_res.head(sz).array() += pk * m_w_row_conc.segment(warm_start_params, sz).array() * (
						y_conc.segment(warm_start_params, sz).array() -
						m_mu_conc_all_k_mat.block(warm_start_params, k, sz, 1).array()
					);
					const double res_sum = m_grp_w_conc[gi] * (m_grp_y_sum_conc[gi] -
						m_mu_conc_all_k_mat.block(warm_start_params, k, sz, 1).array().sum());
					grad_log_sigma_gi += pk * res_sum * b_vals[k];
				}

				m_grad_beta_conc.noalias() -= X_conc.middleRows(warm_start_params, sz).transpose() * m_weighted_res.head(sz);
				grad_log_sigma_conc -= grad_log_sigma_gi;
				if (m_score_g) {
					m_score_g->row(n_disc_rows + gi).head(p_full - 1) =
						(X_conc.middleRows(warm_start_params, sz).transpose() * m_weighted_res.head(sz)).transpose();
					(*m_score_g)(n_disc_rows + gi, p_full - 1) = grad_log_sigma_gi;
				}
			}
			grad.head(p_full - 1) += m_grad_beta_conc;
			grad[p_full - 1] += grad_log_sigma_conc;
		}

		return total_nll;
	}

	Eigen::MatrixXd hessian(const Eigen::Ref<const Eigen::VectorXd>& par) {
		const int p_full = par.size();
		Eigen::MatrixXd H = Eigen::MatrixXd::Zero(p_full, p_full);

		// 1. Conditional Logistic component
		if (has_discordant) {
			const Eigen::VectorXd beta_no_intercept =
				has_concordant ? par.segment(1, q) : par.head(q);
			const Eigen::VectorXd eta_d = X_disc * beta_no_intercept;
			const Eigen::VectorXd mu_d = plogis_array_safe(eta_d.array()).matrix();
			Eigen::VectorXd w_d = (weights_disc.array() * mu_d.array() * (1.0 - mu_d.array())).matrix();
			const Eigen::MatrixXd H_clogit = weighted_crossprod(X_disc, w_d);
			if (has_concordant) {
				H.block(1, 1, q, q).noalias() += H_clogit;
			} else {
				H.topLeftCorner(q, q).noalias() += H_clogit;
			}
		}

		// 2. GLMM component
		if (has_concordant) {
			const double log_sigma = par[p_full - 1];
			if (!std::isfinite(log_sigma) || std::abs(log_sigma) > max_abs_log_sigma) {
				H.setConstant(std::numeric_limits<double>::quiet_NaN());
				return H;
			}

			const double sigma = std::exp(log_sigma);
			const Eigen::VectorXd beta = par.head(p_full - 1);
			const Eigen::VectorXd b_vals = std::sqrt(2.0) * sigma * gh.nodes;
			const int n_nodes = (int)b_vals.size();
			const int n_beta = p_full - 1;

			// Reuse mutable members (all already sized in constructor)
			m_eta_conc_all.noalias() = X_conc * beta;
			for (int gi = 0; gi < m_G_conc; ++gi) {
				const int s = m_grp_start_conc[gi];
				const int sz = m_grp_size_conc[gi];
				m_grp_y_eta0_conc[gi] = y_conc.segment(s, sz).dot(m_eta_conc_all.segment(s, sz));
			}

			for (int k = 0; k < n_nodes; ++k) {
				// mu and w for all observations at node k — no per-k temporaries
				m_mu_conc_all_k_mat.col(k) =
					(1.0 / (1.0 + (-(m_eta_conc_all.array() + b_vals[k])).exp())).matrix();
				m_w_conc_all_k_mat.col(k) =
					(m_mu_conc_all_k_mat.col(k).array() *
					 (1.0 - m_mu_conc_all_k_mat.col(k).array())).matrix();
				for (int gi = 0; gi < m_G_conc; ++gi) {
					const int s = m_grp_start_conc[gi];
					const int sz = m_grp_size_conc[gi];
					m_eta_k_g.head(sz) = m_eta_conc_all.segment(s, sz).array() + b_vals[k];
					double lse_sum = 0.0;
					for (int j = 0; j < sz; ++j) lse_sum += log1pexp_safe(m_eta_k_g[j]);
					const double mu_sum = m_mu_conc_all_k_mat.col(k).segment(s, sz).array().sum();
					m_mu_group_sum_mat(gi, k) = mu_sum;
					m_w_group_sum_mat(gi, k) = m_w_conc_all_k_mat.col(k).segment(s, sz).sum();
					m_res_group_sum_mat(gi, k) = m_grp_y_sum_conc[gi] - mu_sum;
					m_log_terms_mat(gi, k) = gh.log_norm_weights[k]
					                         + m_grp_y_eta0_conc[gi]
					                         + b_vals[k] * m_grp_y_sum_conc[gi]
					                         - lse_sum;
				}
			}

			for (int gi = 0; gi < m_G_conc; ++gi)
				m_ll_g_vec[gi] = log_sum_exp_cpp(m_log_terms_mat.row(gi));

			Eigen::MatrixXd E_Hik_sum = Eigen::MatrixXd::Zero(p_full, p_full);
			Eigen::MatrixXd E_GiGiT_sum = Eigen::MatrixXd::Zero(p_full, p_full);
			Eigen::MatrixXd G_avg_outer_sum = Eigen::MatrixXd::Zero(p_full, p_full);

			for (int k = 0; k < n_nodes; k++) {
				for (int gi = 0; gi < m_G_conc; gi++)
					m_hess_pk_vec[gi] = std::exp(m_log_terms_mat(gi, k) - m_ll_g_vec[gi]);

				for (int gi = 0; gi < m_G_conc; gi++) {
					if (m_grp_size_conc[gi] > 2) continue;  // adaptive group: differenced below
					if (m_hess_pk_vec[gi] < 1e-15) continue;
					// Unweighted per-node terms; the group weight scales the group's whole block.
					const double pk = m_grp_w_conc[gi] * m_hess_pk_vec[gi];
					const int s = m_grp_start_conc[gi];
					const int sz = m_grp_size_conc[gi];
					// X_conc.middleRows() is MatrixBase<Derived> — no copy needed
					const auto w_seg = m_w_conc_all_k_mat.col(k).segment(s, sz);
					const double b = b_vals[k];
					E_Hik_sum.topLeftCorner(n_beta, n_beta).noalias() -=
						pk * weighted_crossprod(X_conc.middleRows(s, sz), w_seg);
					E_Hik_sum(p_full - 1, p_full - 1) +=
						pk * (b * m_res_group_sum_mat(gi, k) - b * b * m_w_group_sum_mat(gi, k));
					m_hess_d2L.noalias() = -b * (X_conc.middleRows(s, sz).transpose() * w_seg);
					E_Hik_sum.block(0, p_full - 1, n_beta, 1).noalias() += pk * m_hess_d2L;
				}
			}

			for (int gi = 0; gi < m_G_conc; gi++) {
				if (m_grp_size_conc[gi] > 2) continue;  // adaptive group: differenced below
				m_hess_beta_avg.setZero();
				double sigma_avg_gi = 0.0;
				m_hess_beta_beta.setZero();
				m_hess_beta_sigma.setZero();
				double sigma_sigma_gi = 0.0;
				const int s = m_grp_start_conc[gi];
				const int sz = m_grp_size_conc[gi];

				for (int k = 0; k < n_nodes; k++) {
					const double pk = std::exp(m_log_terms_mat(gi, k) - m_ll_g_vec[gi]);
					if (pk < 1e-15) continue;
					// g_beta: p-vector, computed directly into preallocated buffer
					m_hess_g_beta.noalias() = X_conc.middleRows(s, sz).transpose() *
						(y_conc.segment(s, sz).array() - m_mu_conc_all_k_mat.col(k).segment(s, sz).array()).matrix();
					const double g_sigma = m_res_group_sum_mat(gi, k) * b_vals[k];

					m_hess_beta_avg.noalias() += pk * m_hess_g_beta;
					sigma_avg_gi += pk * g_sigma;
					m_hess_beta_beta.noalias() += pk * (m_hess_g_beta * m_hess_g_beta.transpose());
					m_hess_beta_sigma.noalias() += pk * (m_hess_g_beta * g_sigma);
					sigma_sigma_gi += pk * g_sigma * g_sigma;
				}
				const double wg = m_grp_w_conc[gi];
				if (wg == 1.0) {
					// Unit weight: the unweighted expressions, so unweighted fits stay bit-identical (Eigen
					// evaluates a scalar-scaled outer product through a different kernel).
					E_GiGiT_sum.topLeftCorner(n_beta, n_beta).noalias() += m_hess_beta_beta;
					E_GiGiT_sum.block(0, p_full - 1, n_beta, 1).noalias() += m_hess_beta_sigma;
					E_GiGiT_sum.block(p_full - 1, 0, 1, n_beta).noalias() += m_hess_beta_sigma.transpose();
					E_GiGiT_sum(p_full - 1, p_full - 1) += sigma_sigma_gi;
					G_avg_outer_sum.topLeftCorner(n_beta, n_beta).noalias() +=
						m_hess_beta_avg * m_hess_beta_avg.transpose();
					G_avg_outer_sum.block(0, p_full - 1, n_beta, 1).noalias() +=
						m_hess_beta_avg * sigma_avg_gi;
					G_avg_outer_sum.block(p_full - 1, 0, 1, n_beta).noalias() +=
						(m_hess_beta_avg * sigma_avg_gi).transpose();
					G_avg_outer_sum(p_full - 1, p_full - 1) += sigma_avg_gi * sigma_avg_gi;
				} else {
					E_GiGiT_sum.topLeftCorner(n_beta, n_beta).noalias() += wg * m_hess_beta_beta;
					E_GiGiT_sum.block(0, p_full - 1, n_beta, 1).noalias() += wg * m_hess_beta_sigma;
					E_GiGiT_sum.block(p_full - 1, 0, 1, n_beta).noalias() += wg * m_hess_beta_sigma.transpose();
					E_GiGiT_sum(p_full - 1, p_full - 1) += wg * sigma_sigma_gi;
					G_avg_outer_sum.topLeftCorner(n_beta, n_beta).noalias() +=
						wg * (m_hess_beta_avg * m_hess_beta_avg.transpose());
					G_avg_outer_sum.block(0, p_full - 1, n_beta, 1).noalias() +=
						wg * (m_hess_beta_avg * sigma_avg_gi);
					G_avg_outer_sum.block(p_full - 1, 0, 1, n_beta).noalias() +=
						wg * (m_hess_beta_avg * sigma_avg_gi).transpose();
					G_avg_outer_sum(p_full - 1, p_full - 1) += wg * (sigma_avg_gi * sigma_avg_gi);
				}
			}

			for (int r = 0; r < n_beta; r++) for (int c = 0; c < r; c++) E_Hik_sum(r, c) = E_Hik_sum(c, r);
			E_Hik_sum.block(p_full - 1, 0, 1, n_beta) = E_Hik_sum.block(0, p_full - 1, n_beta, 1).transpose();

			H.noalias() -= (E_Hik_sum + E_GiGiT_sum - G_avg_outer_sum);
			// Adaptive groups: central differences of their exact gradient (step 6e-6 max(1, |par_j|)).
			for (int gi = 0; gi < m_G_conc; gi++) {
				if (m_grp_size_conc[gi] <= 2) continue;
				Eigen::VectorXd xp = par;
				for (int j = 0; j < p_full; ++j) {
					const double h = 6e-6 * std::max(1.0, std::abs(par[j]));
					Eigen::VectorXd gp = Eigen::VectorXd::Zero(p_full), gm = Eigen::VectorXd::Zero(p_full);
					xp[j] = par[j] + h; adaptive_group_ll(xp, gi, &gp);
					xp[j] = par[j] - h; adaptive_group_ll(xp, gi, &gm);
					xp[j] = par[j];
					H.col(j) -= (gp - gm) / (2.0 * h);
				}
			}
		}

		return 0.5 * (H + H.transpose());
	}
};

} // namespace

#ifndef EDI_CORE_ONLY
// [[Rcpp::export]]
Eigen::VectorXd get_clogit_plus_glmm_score_cpp(
	const NumericMatrix& X_disc_r,
	const NumericVector& y_disc_r,
	const NumericMatrix& X_conc_r,
	const NumericVector& y_conc_r,
	const IntegerVector& group_conc_r,
	const NumericVector& params_r,
	bool has_discordant,
	bool has_concordant,
	double max_abs_log_sigma = 8.0
) {
	Eigen::Map<const Eigen::MatrixXd> X_disc(X_disc_r.begin(), X_disc_r.rows(), X_disc_r.cols());
	Eigen::Map<const Eigen::VectorXd> y_disc(y_disc_r.begin(), y_disc_r.size());
	Eigen::Map<const Eigen::MatrixXd> X_conc(X_conc_r.begin(), X_conc_r.rows(), X_conc_r.cols());
	Eigen::Map<const Eigen::VectorXd> y_conc(y_conc_r.begin(), y_conc_r.size());
	Eigen::Map<const Eigen::VectorXi> group_conc(group_conc_r.begin(), group_conc_r.size());
	Eigen::Map<const Eigen::VectorXd> params(params_r.begin(), params_r.size());
	Eigen::VectorXd weights_disc = Eigen::VectorXd::Ones(y_disc.size());
	Eigen::VectorXd weights_conc = Eigen::VectorXd::Ones(y_conc.size());
	Eigen::Map<const Eigen::VectorXd> weights_disc_map(weights_disc.data(), weights_disc.size());
	Eigen::Map<const Eigen::VectorXd> weights_conc_map(weights_conc.data(), weights_conc.size());

	ClogitPlusGLMMObjective obj(
		X_disc, y_disc, X_conc, y_conc, group_conc,
		weights_disc_map, weights_conc_map,
		has_discordant, has_concordant, 20, max_abs_log_sigma
	);
	Eigen::VectorXd grad(params.size());
	obj(params, grad);
	return -grad;
}

// Refs: v1.1.0-TODO-294 plan TODO-22
//' Cluster Sandwich Parts of the Conditional-Logit + GLMM Likelihood (C++)
//'
//' The pieces of the cluster (CR0 / CR1) sandwich of the likelihood of \code{fast_clogit_plus_glmm_cpp()}
//' at \code{params}: one score row per cluster, written by the kernel's own gradient code. A discordant
//' pair contributes its conditional-logit row x_i (y_i - p_i); a concordant group (pair or reservoir
//' subject) its integrated random-intercept logistic log-likelihood score. The observed information is
//' the kernel's (as the fit uses) and the bread its inverse. log sigma is held at its estimate when
//' |log sigma| >= 5 or when the full information is not positive definite.
//'
//' @param X_disc_r,y_disc_r,X_conc_r,y_conc_r,group_conc_r,params_r,has_discordant,has_concordant,max_abs_log_sigma
//'   As in \code{get_clogit_plus_glmm_score_cpp()}.
//' @param n_gh Gauss-Hermite nodes (the fit's default 20).
//' @return A list as \code{fast_ordinal_clmm_sandwich_parts_cpp()} (\code{model = "clogit_plus_glmm"}),
//'   plus \code{cluster_source} (1 = discordant pair, 2 = concordant group, per row of \code{score_g});
//'   \code{cluster_ids} is the 1-based X_disc row for a discordant pair and the group_conc id for a
//'   concordant group. When there is no concordant part there is no log sigma row to drop.
//' @keywords internal
//' @noRd
// [[Rcpp::export]]
List clogit_plus_glmm_cluster_sandwich_parts_cpp(
	const NumericMatrix& X_disc_r,
	const NumericVector& y_disc_r,
	const NumericMatrix& X_conc_r,
	const NumericVector& y_conc_r,
	const IntegerVector& group_conc_r,
	const NumericVector& params_r,
	bool has_discordant,
	bool has_concordant,
	double max_abs_log_sigma = 8.0,
	int n_gh = 20
) {
	Eigen::Map<const Eigen::MatrixXd> X_disc(X_disc_r.begin(), X_disc_r.rows(), X_disc_r.cols());
	Eigen::Map<const Eigen::VectorXd> y_disc(y_disc_r.begin(), y_disc_r.size());
	Eigen::Map<const Eigen::MatrixXd> X_conc(X_conc_r.begin(), X_conc_r.rows(), X_conc_r.cols());
	Eigen::Map<const Eigen::VectorXd> y_conc(y_conc_r.begin(), y_conc_r.size());
	Eigen::Map<const Eigen::VectorXi> group_conc(group_conc_r.begin(), group_conc_r.size());
	const Eigen::VectorXd params = Eigen::Map<const Eigen::VectorXd>(params_r.begin(), params_r.size());
	Eigen::VectorXd weights_disc = Eigen::VectorXd::Ones(y_disc.size());
	Eigen::VectorXd weights_conc = Eigen::VectorXd::Ones(y_conc.size());
	Eigen::Map<const Eigen::VectorXd> weights_disc_map(weights_disc.data(), weights_disc.size());
	Eigen::Map<const Eigen::VectorXd> weights_conc_map(weights_conc.data(), weights_conc.size());
	ClogitPlusGLMMObjective obj(
		X_disc, y_disc, X_conc, y_conc, group_conc,
		weights_disc_map, weights_conc_map,
		has_discordant, has_concordant, n_gh, max_abs_log_sigma
	);
	Eigen::MatrixXd score_g;
	Eigen::VectorXd grad(params.size());
	obj.set_score_capture(&score_g);
	obj(params, grad);
	obj.set_score_capture(nullptr);
	const Eigen::MatrixXd H = obj.hessian(params);
	const int n_disc_rows = has_discordant ? (int)X_disc.rows() : 0;
	const int G_conc = has_concordant ? obj.n_concordant_groups() : 0;
	Eigen::VectorXd ids(n_disc_rows + G_conc), source(n_disc_rows + G_conc);
	for (int i = 0; i < n_disc_rows; ++i) { ids[i] = i + 1.0; source[i] = 1.0; }
	if (has_concordant) {
		const ContiguousGroupLayout lay = build_contiguous_group_layout(group_conc.size(),
			[&](int idx) { return group_conc[idx]; });
		for (int g = 0; g < G_conc; ++g) { ids[n_disc_rows + g] = group_conc[lay.start[g]]; source[n_disc_rows + g] = 2.0; }
	}
	const bool at_boundary = has_concordant && glmm_sandwich::log_variance_at_boundary(params[params.size() - 1]);
	edi::ResultMap res = glmm_sandwich::cluster_sandwich_parts("clogit_plus_glmm", score_g, H, at_boundary, ids,
		has_concordant);
	res.set("cluster_source", source);
	return edi::to_rcpp_list(res);
}

// [[Rcpp::export]]
Eigen::MatrixXd get_clogit_plus_glmm_hessian_cpp(
	const NumericMatrix& X_disc_r,
	const NumericVector& y_disc_r,
	const NumericMatrix& X_conc_r,
	const NumericVector& y_conc_r,
	const IntegerVector& group_conc_r,
	const NumericVector& params_r,
	bool has_discordant,
	bool has_concordant,
	double max_abs_log_sigma = 8.0
) {
	Eigen::Map<const Eigen::MatrixXd> X_disc(X_disc_r.begin(), X_disc_r.rows(), X_disc_r.cols());
	Eigen::Map<const Eigen::VectorXd> y_disc(y_disc_r.begin(), y_disc_r.size());
	Eigen::Map<const Eigen::MatrixXd> X_conc(X_conc_r.begin(), X_conc_r.rows(), X_conc_r.cols());
	Eigen::Map<const Eigen::VectorXd> y_conc(y_conc_r.begin(), y_conc_r.size());
	Eigen::Map<const Eigen::VectorXi> group_conc(group_conc_r.begin(), group_conc_r.size());
	Eigen::Map<const Eigen::VectorXd> params(params_r.begin(), params_r.size());
	Eigen::VectorXd weights_disc = Eigen::VectorXd::Ones(y_disc.size());
	Eigen::VectorXd weights_conc = Eigen::VectorXd::Ones(y_conc.size());
	Eigen::Map<const Eigen::VectorXd> weights_disc_map(weights_disc.data(), weights_disc.size());
	Eigen::Map<const Eigen::VectorXd> weights_conc_map(weights_conc.data(), weights_conc.size());

	ClogitPlusGLMMObjective obj(
		X_disc, y_disc, X_conc, y_conc, group_conc,
		weights_disc_map, weights_conc_map,
		has_discordant, has_concordant, 20, max_abs_log_sigma
	);
	// obj.hessian() already returns the POSITIVE information matrix, not
	// the raw (negative-definite) log-likelihood Hessian -- see its use at
	// `Eigen::MatrixXd info = obj.hessian(par);` further down in this file,
	// where `info` is inverted directly via LDLT to get vcov (only
	// `neg_info = -info` is separately exposed under the "hessian" field).
	// This exported wrapper's extra negation here previously returned a
	// negative-definite matrix to every R-side score-test consumer
	// (InferencePropKKGLMM, InferenceIncidKKCondLogitGLMMIVWC/OneLik), whose
	// observed_information()/fisher_information()/information() closures
	// use this getter directly with no R-side negation. The score-test C++
	// helper requires a positive-definite information matrix and silently
	// returns NA otherwise, reproducing the ~100% score-test NA rate for
	// those classes.
	return obj.hessian(params);
}
#endif // EDI_CORE_ONLY

// Portable core for fast_clogit_plus_glmm_cpp.
edi::ResultMap fast_clogit_plus_glmm_internal(
	const Eigen::Ref<const Eigen::MatrixXd>& X_disc,
	const Eigen::Ref<const Eigen::VectorXd>& y_disc,
	const Eigen::Ref<const Eigen::MatrixXd>& X_conc,
	const Eigen::Ref<const Eigen::VectorXd>& y_conc,
	const Eigen::Ref<const Eigen::VectorXi>& group_conc,
	bool has_discordant,
	bool has_concordant,
	std::optional<Eigen::VectorXd> warm_start_params = std::nullopt,
	std::optional<Eigen::VectorXd> warm_start_beta = std::nullopt,
	bool estimate_only = false,
	double max_abs_log_sigma = 8.0,
	int maxit = 200,
	double eps_g = 1e-5,
	std::optional<Eigen::VectorXi> fixed_idx = std::nullopt,
	std::optional<Eigen::VectorXd> fixed_values = std::nullopt,
	std::string optimization_alg = "lbfgs",
	std::optional<Eigen::MatrixXd> warm_start_fisher_info = std::nullopt,
	std::optional<Eigen::VectorXd> weights_disc = std::nullopt,
	std::optional<Eigen::VectorXd> weights_conc = std::nullopt,
	int n_gh = 20
) {
	Eigen::Map<const Eigen::MatrixXd> X_disc_m(X_disc.data(), X_disc.rows(), X_disc.cols());
	Eigen::Map<const Eigen::VectorXd> y_disc_m(y_disc.data(), y_disc.size());
	Eigen::Map<const Eigen::MatrixXd> X_conc_m(X_conc.data(), X_conc.rows(), X_conc.cols());
	Eigen::Map<const Eigen::VectorXd> y_conc_m(y_conc.data(), y_conc.size());
	Eigen::Map<const Eigen::VectorXi> group_conc_m(group_conc.data(), group_conc.size());
	Eigen::VectorXd weights_disc_resolved = weights_disc.value_or(Eigen::VectorXd::Ones(y_disc.size()));
	Eigen::VectorXd weights_conc_resolved = weights_conc.value_or(Eigen::VectorXd::Ones(y_conc.size()));
	if (weights_disc_resolved.size() != y_disc.size() || weights_conc_resolved.size() != y_conc.size() ||
		!weights_disc_resolved.allFinite() || !weights_conc_resolved.allFinite() ||
		(weights_disc_resolved.array() <= 0.0).any() || (weights_conc_resolved.array() <= 0.0).any()) {
		throw std::invalid_argument("bootstrap weights must be finite, positive, and match their likelihood rows");
	}
	Eigen::Map<const Eigen::VectorXd> weights_disc_m(weights_disc_resolved.data(), weights_disc_resolved.size());
	Eigen::Map<const Eigen::VectorXd> weights_conc_m(weights_conc_resolved.data(), weights_conc_resolved.size());
	int p_disc = has_discordant ? (int)X_disc.cols() : 0;
	int p_conc = has_concordant ? (int)X_conc.cols() : 0;
	int n_par = (has_discordant && has_concordant) ? p_conc + 1 : (has_concordant ? p_conc + 1 : p_disc);
	int n_beta = has_concordant ? p_conc : p_disc;
	if (warm_start_beta.has_value() && warm_start_beta->size() != n_beta && warm_start_beta->size() != n_par)
		throw std::invalid_argument("warm_start_beta must have length equal to beta coefficients or model parameters");
	require_square_matrix(warm_start_fisher_info, n_par, "warm_start_fisher_info");

	ClogitPlusGLMMObjective obj(
		X_disc_m, y_disc_m, X_conc_m, y_conc_m, group_conc_m,
		weights_disc_m, weights_conc_m,
		has_discordant, has_concordant, n_gh, max_abs_log_sigma
	);

	Eigen::VectorXd par = Eigen::VectorXd::Zero(n_par);

	if (warm_start_params.has_value()) {
		par = *warm_start_params;
		if (par.size() != n_par) throw std::invalid_argument("warm_start_params size mismatch");
	} else if (warm_start_beta.has_value()) {
		const Eigen::VectorXd& sb = *warm_start_beta;
		if (sb.size() == n_par) {
			par = sb;
		} else {
			// Try to fill beta part
			if (sb.size() == n_beta) {
				par.head(n_beta) = sb;
			}
		}
	}

	FixedParamSpec fixed_spec = make_fixed_param_spec(par.size(), fixed_idx, fixed_values);

	Eigen::MatrixXd info_start;
	Eigen::MatrixXd* info_start_ptr = nullptr;
	if (warm_start_fisher_info.has_value()) {
		info_start = *warm_start_fisher_info;
		info_start_ptr = &info_start;
	}

	const double NaN = std::numeric_limits<double>::quiet_NaN();
	double neg_ll = NaN;
	bool converged = false;
	int niter = maxit;
	bool hit_iteration_cap = false;
	double gradient_norm = NaN;
	try {
		LikelihoodFitResult fit = optimize_fixed_likelihood(obj, par, fixed_spec, maxit, eps_g, optimization_alg, "lbfgs", 0, info_start_ptr);
		par = fit.params;
		neg_ll = fit.value;
		converged = std::isfinite(neg_ll) && fit.converged;
		// Same isfinite(neg_ll) gate as converged: a non-finite objective is
		// a distinct failure, not "ran out of iterations"
		// (optimizer_diagnostics_report.md TODO-4).
		hit_iteration_cap = std::isfinite(neg_ll) && fit.hit_iteration_cap;
		niter = fit.niter;
		gradient_norm = fit.gradient_norm;
		// L-BFGS's relative-decrease stop (delta = eps_g) can fire on the way to a log sigma boundary, where the
		// profile in log sigma is nearly flat, short of the cap and at a point where the information is not
		// positive definite, so the shared rule gives no verdict and the Newton finish cannot run (concordant-only
		// singleton groups: L-BFGS stopped at log sigma 0.03 with gradient norm 0.011, beta_T 0.22 from the
		// sigma -> 0 fit it was heading to; the pre-DECISION-v1.1.0-TODO-325 rule called
		// that point converged). Resume L-BFGS from there with a tight relative-decrease tolerance and
		// keep the result if it does not raise the objective: an interior optimum is then judged by the shared rule,
		// and a run that reaches the cap is certified by the boundary block below.
		if (!converged && std::isfinite(neg_ll) && has_concordant && n_par >= 2 && par.allFinite() &&
			std::abs(par[n_par - 1]) < max_abs_log_sigma - 1.0 &&
			normalize_optimizer_algorithm(optimization_alg, "lbfgs", false) == "lbfgs") {
			LikelihoodFitResult rf = optimize_fixed_likelihood(obj, par, fixed_spec, maxit, std::min(eps_g, 1e-9),
				"lbfgs", "lbfgs");
			if (std::isfinite(rf.value) && rf.params.allFinite() && rf.value <= neg_ll) {
				par = rf.params;
				neg_ll = rf.value;
				converged = rf.converged;
				hit_iteration_cap = rf.hit_iteration_cap;
				niter += rf.niter;
				gradient_norm = rf.gradient_norm;
			}
		}
		// DECISION-v1.1.0-TODO-325: the shared optimizers judge a fit by the Newton decrement over all free
		// parameters and give no verdict where the information is not positive definite. In KK matched data the
		// GLMM part's log sigma runs to the max_abs_log_sigma cap (concordant pairs), where the intercept and log
		// sigma are not identified and the information is singular, so such fits were no longer converged. Certify
		// that boundary on the identified block: hold the intercept and log sigma at their values, finish the
		// remaining free coefficients (the conditional-logit block that carries the treatment effect) with Newton,
		// and accept when that block's decrement passes and the objective did not rise.
		// L-BFGS uses operator(), which has no wall, so log sigma can end past the cap (e.g. -8.4 at sigma -> 0, a
		// pair-free fit equal to the plain logistic MLE); there hessian() is NaN and the block Newton cannot run. The
		// block is therefore certified with log sigma clamped to the cap. At the lower cap sigma^2 = exp(-16), so the
		// clamp moves the objective by O(1e-7) (3.4e-7 on a 26-pair fit), below rounding of the 1e-9 relative check;
		// it is accepted when it costs at most 1e-6 (relative) of log-likelihood, far below any test's resolution, and
		// the block fit must then not rise above the clamped point.
		// DECISION-v1.1.0-TODO-324c: the sigma -> 0 end now goes through the shared boundary rule
		// (certify_variance_lower_bound(): log sigma held at the lower cap, every other free parameter refitted to
		// lambda <= convergence_tol, KKT in sigma^2), the same rule as the other random-effect kernels; the block
		// below is kept for the upper cap and as the fallback when that rule does not certify.
		if (!converged && std::isfinite(neg_ll) && has_concordant && n_par >= 3 && par.allFinite() &&
			par[n_par - 1] <= -max_abs_log_sigma + 1.0) {
			LikelihoodFitResult cur;
			cur.params = par;
			cur.value = neg_ll;
			cur.niter = niter;
			const std::vector<EdiVarianceLowerBound> bounds{{n_par - 1, -max_abs_log_sigma}};
			EdiVarianceBoundaryCertification bc = certify_variance_lower_bound(obj, cur, fixed_spec, bounds, maxit, eps_g,
				kEdiDefaultConvergenceTol, 1.0);
			if (bc.certified) {
				par = bc.fit.params;
				neg_ll = bc.fit.value;
				converged = true;
				hit_iteration_cap = false;
				niter = bc.fit.niter;
				gradient_norm = bc.fit.gradient_norm;
			}
		}
		if (!converged && std::isfinite(neg_ll) && has_concordant && n_par >= 3 && par.allFinite() &&
			std::abs(par[n_par - 1]) >= max_abs_log_sigma - 1.0) {
			Eigen::VectorXd par_c = par;
			par_c[n_par - 1] = std::max(-max_abs_log_sigma, std::min(max_abs_log_sigma, par[n_par - 1]));
			Eigen::VectorXd grad_c(n_par);
			const double neg_ll_c = obj(par_c, grad_c);
			const double tol_clamp = 1e-6 * std::max(1.0, std::abs(neg_ll));
			const double tol_c = 1e-9 * std::max(1.0, std::abs(neg_ll_c));
			std::vector<int> fix_list;
			std::vector<double> fix_vals;
			for (int k = 0; k < n_par; ++k) {
				bool is_free = false;
				for (int i = 0; i < fixed_spec.free_idx.size(); ++i) if (fixed_spec.free_idx[i] == k) { is_free = true; break; }
				// make_fixed_param_spec() takes one-based indices (as from R); a zero-based k made it throw, and the
				// catch below then discarded the whole fit.
				if (!is_free || k == 0 || k == n_par - 1) { fix_list.push_back(k + 1); fix_vals.push_back(par_c[k]); }
			}
			if ((int)fix_list.size() < n_par && std::isfinite(neg_ll_c) && neg_ll_c <= neg_ll + tol_clamp) {
				Eigen::VectorXi fidx = Eigen::Map<const Eigen::VectorXi>(fix_list.data(), (Eigen::Index)fix_list.size());
				Eigen::VectorXd fval = Eigen::Map<const Eigen::VectorXd>(fix_vals.data(), (Eigen::Index)fix_vals.size());
				FixedParamSpec block_spec = make_fixed_param_spec(n_par, fidx, fval);
				LikelihoodFitResult bf = optimize_fixed_likelihood(obj, par_c, block_spec, maxit, eps_g, "newton_raphson", "lbfgs");
				if (bf.converged && std::isfinite(bf.value) && bf.params.allFinite() && bf.value <= neg_ll_c + tol_c) {
					par = bf.params;
					neg_ll = bf.value;
					converged = true;
					hit_iteration_cap = false;
					niter += bf.niter;
					gradient_norm = bf.gradient_norm;
				}
			}
		}
	} catch (...) {
		return edi::ResultMap()
			.set("params", par)
			.set("b", par)
			.set("beta_T", NaN)
			.set("se_beta_T", NaN)
			.set("ssq_b_j", NaN)
			.set("converged", false)
			.set("hit_iteration_cap", false)
			.set("neg_loglik", NaN);
	}

	const int j_beta_T = has_concordant ? 1 : 0; // 0-based
	double ssq_b_j = NaN;
	if (estimate_only) {
		return edi::ResultMap()
			.set("params", par)
			.set("b", par)
			.set("beta_T", par[j_beta_T])
			.set("se_beta_T", NaN)
			.set("ssq_b_j", NaN)
			.set("vcov", std::monostate{})
			.set("score", std::monostate{})
			.set("observed_information", std::monostate{})
			.set("information", std::monostate{})
			.set("information_type", std::string("observed"))
			.set("hessian", std::monostate{})
			.set("converged", converged)
			.set("num_iter", niter)
			.set("hit_iteration_cap", hit_iteration_cap)
			.set("gradient_norm", gradient_norm)
			.set("neg_loglik", neg_ll)
			.set("neg_ll", neg_ll)
			.set("loglik", std::isfinite(neg_ll) ? -neg_ll : NaN);
	}

	Eigen::MatrixXd info = obj.hessian(par);
	Eigen::VectorXd score(par.size());
	obj(par, score);
	score = -score;
	Eigen::MatrixXd vcov = Eigen::MatrixXd::Constant(par.size(), par.size(), NaN);
	if (converged) {
		Eigen::MatrixXd info_free = subset_matrix(info, fixed_spec.free_idx, fixed_spec.free_idx);
		Eigen::LDLT<Eigen::MatrixXd> ldlt(info_free);
		if (ldlt.info() == Eigen::Success) {
			Eigen::MatrixXd inv_free = ldlt.solve(Eigen::MatrixXd::Identity(info_free.rows(), info_free.cols()));
			vcov = expand_free_covariance(par.size(), fixed_spec, inv_free, true);
			if (vcov.allFinite()) ssq_b_j = vcov(j_beta_T, j_beta_T);
		}
	}
	double se_beta_T = (std::isfinite(ssq_b_j) && ssq_b_j > 0.0) ? std::sqrt(ssq_b_j) : NaN;

	Eigen::MatrixXd neg_info = -info;
	return edi::ResultMap()
		.set("params", par)
		.set("b", par)
		.set("beta_T", par[j_beta_T])
		.set("se_beta_T", se_beta_T)
		.set("ssq_b_j", ssq_b_j)
		.set("vcov", vcov)
		.set("score", score)
		.set("observed_information", info)
		.set("information", info)
		.set("information_type", std::string("observed"))
		.set("hessian", neg_info)
		.set("converged", converged)
		.set("num_iter", niter)
		.set("hit_iteration_cap", hit_iteration_cap)
		.set("gradient_norm", gradient_norm)
		.set("neg_loglik", neg_ll)
		.set("neg_ll", neg_ll)
		.set("loglik", std::isfinite(neg_ll) ? -neg_ll : NaN)
		.set("fisher_information", info);
}

#ifndef EDI_CORE_ONLY
// [[Rcpp::export]]
List fast_clogit_plus_glmm_cpp(
	const NumericMatrix& X_disc_r,
	const NumericVector& y_disc_r,
	const NumericMatrix& X_conc_r,
	const NumericVector& y_conc_r,
	const IntegerVector& group_conc_r,
	bool has_discordant,
	bool has_concordant,
	Rcpp::Nullable<Rcpp::NumericVector> warm_start_params = R_NilValue,
	Rcpp::Nullable<Rcpp::NumericVector> warm_start_beta = R_NilValue,
	bool estimate_only = false,
	double max_abs_log_sigma = 8.0,
	int maxit = 200,
	double eps_g = 1e-5,
	Rcpp::Nullable<Rcpp::IntegerVector> fixed_idx = R_NilValue,
	Rcpp::Nullable<Rcpp::NumericVector> fixed_values = R_NilValue,
	std::string optimization_alg = "lbfgs",
	Rcpp::Nullable<Rcpp::NumericMatrix> warm_start_fisher_info = R_NilValue,
	Rcpp::Nullable<Rcpp::NumericVector> weights_disc = R_NilValue,
	Rcpp::Nullable<Rcpp::NumericVector> weights_conc = R_NilValue
) {
	Eigen::Map<const Eigen::MatrixXd> X_disc(X_disc_r.begin(), X_disc_r.rows(), X_disc_r.cols());
	Eigen::Map<const Eigen::VectorXd> y_disc(y_disc_r.begin(), y_disc_r.size());
	Eigen::Map<const Eigen::MatrixXd> X_conc(X_conc_r.begin(), X_conc_r.rows(), X_conc_r.cols());
	Eigen::Map<const Eigen::VectorXd> y_conc(y_conc_r.begin(), y_conc_r.size());
	Eigen::Map<const Eigen::VectorXi> group_conc(group_conc_r.begin(), group_conc_r.size());

	edi::ResultMap res = fast_clogit_plus_glmm_internal(
		X_disc, y_disc, X_conc, y_conc, group_conc,
		has_discordant, has_concordant,
		nullable_to_optional<Eigen::VectorXd>(warm_start_params),
		nullable_to_optional<Eigen::VectorXd>(warm_start_beta),
		estimate_only, max_abs_log_sigma, maxit, eps_g,
		nullable_to_optional<Eigen::VectorXi>(fixed_idx),
		nullable_to_optional<Eigen::VectorXd>(fixed_values),
		optimization_alg,
		nullable_to_optional<Eigen::MatrixXd>(warm_start_fisher_info),
		nullable_to_optional<Eigen::VectorXd>(weights_disc),
		nullable_to_optional<Eigen::VectorXd>(weights_conc),
		20);
	return edi::to_rcpp_list(res);
}
#endif // EDI_CORE_ONLY
