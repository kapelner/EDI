// Pair-clustered CR3-type sandwich standard error for the KK count classes
// (v1.2.0-TODO-269 step 1a; DECISION-v1.2.0-TODO-269b, owner 2026-12-03).
//
// InferenceCountKKGLMM, InferenceCountKKHurdlePoissonOneLik and
// InferenceCountKKCondPoissonOneLik floor their Wald SE at a cluster-robust SE
// (.inflate_kk_onelik_standard_error_with_jackknife, inference_count_KK_cond_poisson.R).
// That robust SE used to be the delete-one-unit jackknife (one refit per KK pair
// and per reservoir subject, each with the variance multistart). It is now the
// one-step linearization of the same jackknife, computed here from per-unit score
// vectors s_g and Hessian blocks H_g of the log-likelihood at the MLE:
//
//   theta_(-g) - theta_hat ~= (H - H_g)^{-1} s_g,      H = sum_g H_g,
//   var_CR3 = (G - 1) / G * sum_g (d_g - mean(d))^2,  d_g = [(H - H_g)^{-1} s_g]_T.
//
// Units are the jackknife deletion units of compute_jackknife_summary(unit = "auto")
// on a KK design ("matched_set"): one per matched pair, one per reservoir subject.
// A unit with no rows in the likelihood (a hurdle pair with both counts 0, a
// conditional-Poisson pair with n_k = 0) has s_g = 0 and H_g = 0 but still counts
// in G, as it does in the jackknife.
//
// Sigma-fixed fallback (DECISION-v1.2.0-TODO-269b): for the GLMM likelihoods, when
// the full information -H, or any leave-one-unit-out information -(H - H_g), is not
// positive definite (log_sigma at the soft barrier), the bread and the one-step
// drop log_sigma (it is held at its estimate). The GLM likelihoods have no log_sigma;
// there a non-positive-definite information gives NA.
//
// EDI_CORE_ONLY: everything in namespace kk_cluster_sandwich is R-free (Eigen and
// std only); the [[Rcpp::export]] shims at the bottom only convert SEXP <-> Eigen.

#ifdef EDI_CORE_ONLY
#include <Eigen/Dense>
#else
#include "_helper_functions.h"
#include <RcppEigen.h>
#endif
#include "_glmm_engine.h"
#include <cmath>
#include <vector>
#include <map>
#include <limits>
#include <algorithm>
#include <stdexcept>
#include <string>

namespace kk_cluster_sandwich {

enum Family { POISSON = 0, ZERO_TRUNC_POISSON = 1 };

struct ClusterScores {
	Eigen::MatrixXd S;               // G x q, row g = s_g'
	std::vector<Eigen::MatrixXd> H;  // G blocks, q x q
	Eigen::VectorXd ll;              // G, log-likelihood contribution
};

inline ClusterScores make_empty(int G, int q) {
	ClusterScores out;
	out.S = Eigen::MatrixXd::Zero(G, q);
	out.H.assign(G, Eigen::MatrixXd::Zero(q, q));
	out.ll = Eigen::VectorXd::Zero(G);
	return out;
}

// Maps arbitrary integer unit ids to 0..G-1 (first-seen order); G = n_units, and #distinct must be <= n_units.
class UnitIndex {
	std::map<int, int> m_map;
public:
	int index(int id) {
		auto it = m_map.find(id);
		if (it != m_map.end()) return it->second;
		const int k = (int)m_map.size();
		m_map.emplace(id, k);
		return k;
	}
	int size() const { return (int)m_map.size(); }
};

// Per observation: log density, d/deta and d2/deta2, with the branches of
// fast_poisson_glmm.cpp (Poisson) and fast_hurdle_poisson_glmm.cpp (zero-truncated Poisson).
inline void count_obs_terms(int family, double y, double eta, double& ll, double& res, double& d2) {
	const double lfy = std::lgamma(y + 1.0);
	if (family == POISSON) {
		const double mu = std::exp(std::min(eta, 700.0));
		ll = y * eta - mu - lfy;
		res = y - mu;
		d2 = -mu;
		return;
	}
	const double lam = std::exp(std::min(eta, 700.0));
	const double eneg = std::exp(-lam);
	const double lne = (lam < 1e-10) ? eta : ((eneg < 1e-7) ? -eneg : std::log1p(-eneg));
	ll = y * eta - lam - lfy - lne;
	if (lam > 30.0) {
		res = y - lam; d2 = -lam;
	} else if (lam < 1e-8) {
		res = y - 1.0; d2 = -lam / 2.0;
	} else {
		const double om = 1.0 - eneg;
		res = y - lam / om;
		d2 = -lam * (om - lam * eneg) / (om * om);
	}
}

// Random-intercept GLMM by Gauss-Hermite quadrature, par = [beta (p), log_sigma]: the adaptive rule centred
// at each group's conditional mode, as fast_poisson_glmm.cpp (Poisson family; DECISION-v1.1.0-TODO-324a) and
// fast_hurdle_poisson_glmm.cpp (zero-truncated Poisson family; v1.1.0-TODO-324), so the scores sum to zero at
// that kernel's MLE. (The plain-rule branch, nodes sqrt(2) sigma x_k, is kept for `adaptive = false` but no
// family uses it now.)
// unit_idx: 0-based unit per row. Every random-intercept group must lie inside one unit.
// One pass at `par`: scores, log-likelihoods and the Louis-identity Hessian blocks (the adaptive families'
// blocks are replaced by add_glmm_clusters() below).
inline void add_glmm_clusters_pass(ClusterScores& out,
	const Eigen::Ref<const Eigen::MatrixXd>& X, const Eigen::Ref<const Eigen::VectorXd>& y,
	const std::vector<int>& re_group, const std::vector<int>& unit_idx,
	const Eigen::Ref<const Eigen::VectorXd>& par, int n_gh, int family) {
	const int n = (int)X.rows();
	const int p = (int)X.cols();
	const int q = p + 1;
	if (n == 0) return;
	if ((int)par.size() != q) throw std::invalid_argument("par must have length ncol(X) + 1");
	const bool adaptive = family == ZERO_TRUNC_POISSON || family == POISSON;
	const glmm::GHRule gh = adaptive ? glmm::gauss_hermite_rule_accurate(n_gh) : glmm::gauss_hermite_rule(n_gh);
	const int K = (int)gh.nodes.size();
	const double sigma = std::exp(par[p]);
	const Eigen::VectorXd beta = par.head(p);

	std::vector<int> ord(n);
	for (int i = 0; i < n; ++i) ord[i] = i;
	std::stable_sort(ord.begin(), ord.end(), [&](int a, int b) { return re_group[a] < re_group[b]; });

	Eigen::VectorXd log_terms(K), post(K), Gk(q), s_g(q);
	Eigen::MatrixXd Hk(q, q), EH(q, q), EGG(q, q);
	std::vector<double> res_ik, d2_ik;
	int start = 0;
	while (start < n) {
		int end = start + 1;
		while (end < n && re_group[ord[end]] == re_group[ord[start]]) ++end;
		const int sz = end - start;
		const int u = unit_idx[ord[start]];
		for (int t = start; t < end; ++t)
			if (unit_idx[ord[t]] != u) throw std::invalid_argument("a random-intercept group spans two deletion units");

		res_ik.assign((size_t)sz * K, 0.0);
		d2_ik.assign((size_t)sz * K, 0.0);
		double mu_g = 0.0, scale_g = sigma;
		if (adaptive) {
			const double inv_s2 = 1.0 / (sigma * sigma);
			glmm::adaptive_gh_centre([&](double uu, double& h, double& d1, double& d2) {
				h = -0.5 * uu * uu * inv_s2; d1 = -uu * inv_s2; d2 = -inv_s2;
				for (int t = 0; t < sz; ++t) {
					const int i = ord[start + t];
					double l, r, d;
					count_obs_terms(family, y[i], X.row(i).dot(beta) + uu, l, r, d);
					h += l; d1 += r; d2 += d;
				}
			}, sigma, mu_g, scale_g);
		}
		for (int k = 0; k < K; ++k) {
			const double bk = adaptive ? mu_g + std::sqrt(2.0) * scale_g * gh.nodes[k]
			                           : std::sqrt(2.0) * sigma * gh.nodes[k];
			double acc = gh.log_norm_weights[k];
			if (adaptive) {
				// log(w_k exp(x_k^2) sqrt(2) s_g phi(b_k; 0, sigma^2)) - log(w_k / sqrt(pi))
				acc += 0.5 * std::log(M_PI) + gh.nodes[k] * gh.nodes[k] + std::log(std::sqrt(2.0) * scale_g)
				     - 0.5 * std::log(2.0 * M_PI) - par[p] - 0.5 * bk * bk / (sigma * sigma);
			}
			for (int t = 0; t < sz; ++t) {
				const int i = ord[start + t];
				double l, r, d;
				count_obs_terms(family, y[i], X.row(i).dot(beta) + bk, l, r, d);
				res_ik[t + k * sz] = r; d2_ik[t + k * sz] = d;
				acc += l;
			}
			log_terms[k] = acc;
		}
		const double m = log_terms.maxCoeff();
		const double ll_g = m + std::log((log_terms.array() - m).exp().sum());
		post = (log_terms.array() - ll_g).exp().matrix();

		s_g.setZero(); EH.setZero(); EGG.setZero();
		double S1 = 0.0, S2 = 0.0;  // adaptive: E[A_k], E[A_k sqrt(2) x_k], A_k = d l_k / d b_k
		for (int k = 0; k < K; ++k) {
			const double pk = post[k];
			if (pk < 1e-300) continue;
			const double nf = std::sqrt(2.0) * gh.nodes[k];
			const double bk = adaptive ? mu_g + std::sqrt(2.0) * scale_g * gh.nodes[k] : 0.0;
			Gk.setZero(); Hk.setZero();
			double sum_res = 0.0, sum_d2 = 0.0;
			for (int t = 0; t < sz; ++t) {
				const int i = ord[start + t];
				const double r = res_ik[t + k * sz], d = d2_ik[t + k * sz];
				Gk.head(p).noalias() += r * X.row(i).transpose();
				Hk.topLeftCorner(p, p).noalias() += d * X.row(i).transpose() * X.row(i);
				if (!adaptive) Hk.block(0, p, p, 1).noalias() += (d * nf * sigma) * X.row(i).transpose();
				sum_res += r; sum_d2 += d;
			}
			if (adaptive) {
				// log_sigma enters the node term only through log phi(b_k; 0, sigma^2)
				Gk[p] = bk * bk / (sigma * sigma) - 1.0;
				Hk(p, p) = -2.0 * bk * bk / (sigma * sigma);
				const double A_k = sum_res - bk / (sigma * sigma);
				S1 += pk * A_k;
				S2 += pk * A_k * nf;
			} else {
				Gk[p] = sum_res * nf * sigma;
				Hk(p, p) = (sum_d2 * nf * nf * sigma + sum_res * nf) * sigma;
			}
			Hk.block(p, 0, 1, p) = Hk.block(0, p, p, 1).transpose();
			s_g.noalias() += pk * Gk;
			EH.noalias() += pk * Hk;
			EGG.noalias() += pk * (Gk * Gk.transpose());
		}
		// Hessian of log sum_k w_k exp(l_k): E[H_k] + E[G_k G_k'] - E[G_k] E[G_k]'.
		out.H[u] += EH + EGG - s_g * s_g.transpose();
		if (adaptive) {
			// The centre and scale depend on the parameters: the exact score of the adaptive quadrature adds
			// S1 dmu/dtheta + (S2 + 1/s) ds/dtheta, as in fast_hurdle_poisson_glmm.cpp and fast_poisson_glmm.cpp, so
			// the unit scores sum
			// to that kernel's score (zero at its MLE). The Louis Hessian blocks computed here hold the centres
			// fixed; add_glmm_clusters() replaces them by central differences of these scores.
			Eigen::VectorXd h_ut = Eigen::VectorXd::Zero(q), h_uut = Eigen::VectorXd::Zero(q), dmu(q), ds(q);
			double sum_d2 = 0.0, sum_d3 = 0.0;
			for (int t = 0; t < sz; ++t) {
				const int i = ord[start + t];
				double l, r, d;
				const double eta = X.row(i).dot(beta) + mu_g;
				count_obs_terms(family, y[i], eta, l, r, d);
				// third eta-derivative of log f: -mu for the Poisson, glmm::ztpoisson_d3() for the zero-truncated
				const double d3 = family == POISSON ? d : glmm::ztpoisson_d3(std::exp(std::min(eta, 700.0)));
				h_ut.head(p).noalias() += d * X.row(i).transpose();
				h_uut.head(p).noalias() += d3 * X.row(i).transpose();
				sum_d2 += d; sum_d3 += d3;
			}
			const double Hc = sum_d2 - 1.0 / (sigma * sigma);
			if (std::isfinite(Hc) && Hc < 0.0) {
				h_ut[p] = 2.0 * mu_g / (sigma * sigma);
				h_uut[p] = 2.0 / (sigma * sigma);
				glmm::adaptive_gh_centre_derivatives(h_ut, h_uut, sum_d3, Hc, scale_g, dmu, ds);
				s_g.noalias() += S1 * dmu + (S2 + 1.0 / scale_g) * ds;
			}
		}
		out.S.row(u) += s_g.transpose();
		out.ll[u] += ll_g;
		start = end;
	}
}

// Both families are adaptive now (the Poisson family since DECISION-v1.1.0-TODO-324a): scores and
// log-likelihoods from the pass at `par`, and each unit's Hessian block by central differences of its exact
// score, with the steps of HurdlePoissonGLMMObjective::hessian() and PoissonGLMMObjective::hessian()
// (6e-6 max(1, |par_j|)), so the blocks sum to that kernel's Hessian (v1.1.0-TODO-324). The Louis blocks hold the adaptive centres fixed and are not the
// derivative of the score.
inline void add_glmm_clusters(ClusterScores& out,
	const Eigen::Ref<const Eigen::MatrixXd>& X, const Eigen::Ref<const Eigen::VectorXd>& y,
	const std::vector<int>& re_group, const std::vector<int>& unit_idx,
	const Eigen::Ref<const Eigen::VectorXd>& par, int n_gh, int family) {
	if ((family != ZERO_TRUNC_POISSON && family != POISSON) || X.rows() == 0) {
		add_glmm_clusters_pass(out, X, y, re_group, unit_idx, par, n_gh, family);
		return;
	}
	const int G = (int)out.S.rows();
	const int q = (int)par.size();
	ClusterScores base = make_empty(G, q);
	add_glmm_clusters_pass(base, X, y, re_group, unit_idx, par, n_gh, family);
	std::vector<Eigen::MatrixXd> H_fd(G, Eigen::MatrixXd::Zero(q, q));
	Eigen::VectorXd x = par;
	for (int j = 0; j < q; ++j) {
		const double h = 6e-6 * std::max(1.0, std::abs(par[j]));
		ClusterScores plus = make_empty(G, q), minus = make_empty(G, q);
		x[j] = par[j] + h;
		add_glmm_clusters_pass(plus, X, y, re_group, unit_idx, x, n_gh, family);
		x[j] = par[j] - h;
		add_glmm_clusters_pass(minus, X, y, re_group, unit_idx, x, n_gh, family);
		x[j] = par[j];
		for (int g = 0; g < G; ++g) H_fd[g].col(j) = (plus.S.row(g) - minus.S.row(g)).transpose() / (2.0 * h);
	}
	out.S += base.S;
	out.ll += base.ll;
	for (int g = 0; g < G; ++g) out.H[g] += 0.5 * (H_fd[g] + H_fd[g].transpose());
}

// Fixed-effect GLM rows with linear predictor Z beta (first p = ncol(Z) parameters):
// binomial[i] true = binomial-logit with `size[i]` trials (y = successes), else Poisson.
inline void add_glm_rows(ClusterScores& out,
	const Eigen::Ref<const Eigen::MatrixXd>& Z, const Eigen::Ref<const Eigen::VectorXd>& y,
	const Eigen::Ref<const Eigen::VectorXd>& size, const std::vector<int>& binomial,
	const std::vector<int>& unit_idx, const Eigen::Ref<const Eigen::VectorXd>& beta) {
	const int p = (int)Z.cols();
	for (int i = 0; i < (int)Z.rows(); ++i) {
		const int u = unit_idx[i];
		const double eta = Z.row(i).dot(beta);
		double l, r, d;
		if (binomial[i]) {
			const double pr = 1.0 / (1.0 + std::exp(-eta));
			const double l1pe = eta > 0 ? eta + std::log1p(std::exp(-eta)) : std::log1p(std::exp(eta));
			l = y[i] * eta - size[i] * l1pe;
			r = y[i] - size[i] * pr;
			d = -size[i] * pr * (1.0 - pr);
		} else {
			count_obs_terms(POISSON, y[i], eta, l, r, d);
		}
		out.S.row(u).head(p) += r * Z.row(i);
		out.H[u].topLeftCorner(p, p).noalias() += d * Z.row(i).transpose() * Z.row(i);
		out.ll[u] += l;
	}
}

struct CR3Result {
	double se = std::numeric_limits<double>::quiet_NaN();
	double var_cr3 = std::numeric_limits<double>::quiet_NaN();
	double var_model = std::numeric_limits<double>::quiet_NaN();
	bool ok = false;
	int n_bad_leave_out = 0;  // units whose leave-one-out information is not positive definite
};

// CR3-type one-step delete-one-unit jackknife variance of component j (0-based) over the
// parameters in `free_idx`. ok = false when -H or any -(H - H_g) is not positive definite.
inline CR3Result cr3_variance(const ClusterScores& cs, int j, const std::vector<int>& free_idx) {
	CR3Result res;
	const int G = (int)cs.S.rows();
	const int f = (int)free_idx.size();
	int jf = -1;
	for (int a = 0; a < f; ++a) if (free_idx[a] == j) jf = a;
	if (jf < 0 || G < 2) return res;
	std::vector<Eigen::MatrixXd> Hg(G);
	Eigen::MatrixXd H = Eigen::MatrixXd::Zero(f, f);
	for (int g = 0; g < G; ++g) {
		Hg[g].resize(f, f);
		for (int a = 0; a < f; ++a) for (int b = 0; b < f; ++b) Hg[g](a, b) = 0.5 * (cs.H[g](free_idx[a], free_idx[b]) + cs.H[g](free_idx[b], free_idx[a]));
		H += Hg[g];
	}
	const Eigen::MatrixXd I = -H;
	Eigen::LDLT<Eigen::MatrixXd> ldlt(I);
	if (ldlt.info() != Eigen::Success || !ldlt.isPositive() || ldlt.vectorD().minCoeff() <= 0.0) return res;
	res.var_model = ldlt.solve(Eigen::VectorXd::Unit(f, jf))[jf];
	Eigen::VectorXd delta(G), s(f);
	for (int g = 0; g < G; ++g) {
		for (int a = 0; a < f; ++a) s[a] = cs.S(g, free_idx[a]);
		if (s.isZero(0.0) && Hg[g].isZero(0.0)) { delta[g] = 0.0; continue; }
		// (H - H_g)^{-1} s_g = -(I + H_g)^{-1} s_g, I + H_g = information without unit g.
		Eigen::LDLT<Eigen::MatrixXd> l2(I + Hg[g]);
		if (l2.info() != Eigen::Success || !l2.isPositive() || l2.vectorD().minCoeff() <= 0.0) {
			res.n_bad_leave_out++;
			continue;
		}
		delta[g] = -l2.solve(s)[jf];
	}
	if (res.n_bad_leave_out > 0) return res;
	const double dbar = delta.mean();
	res.var_cr3 = (G - 1.0) / G * (delta.array() - dbar).square().sum();
	if (!std::isfinite(res.var_cr3) || res.var_cr3 < 0.0) return res;
	res.se = std::sqrt(res.var_cr3);
	res.ok = true;
	return res;
}

struct FloorResult {
	CR3Result cr3;
	bool sigma_fixed = false;
	int n_units = 0;
};

// Full parameters first; for a GLMM (has_log_sigma, last parameter) fall back to log_sigma fixed.
inline FloorResult cr3_with_fallback(const ClusterScores& cs, int j, bool has_log_sigma, int min_units) {
	FloorResult out;
	const int q = (int)cs.S.cols();
	out.n_units = (int)cs.S.rows();
	if (out.n_units < min_units) return out;
	std::vector<int> free_idx(q);
	for (int a = 0; a < q; ++a) free_idx[a] = a;
	out.cr3 = cr3_variance(cs, j, free_idx);
	if (!out.cr3.ok && has_log_sigma && j != q - 1) {
		free_idx.pop_back();
		out.cr3 = cr3_variance(cs, j, free_idx);
		out.sigma_fixed = true;
	}
	return out;
}

inline std::vector<int> index_units(UnitIndex& idx, const std::vector<int>& ids) {
	std::vector<int> out(ids.size());
	for (size_t i = 0; i < ids.size(); ++i) out[i] = idx.index(ids[i]);
	return out;
}

// Per-unit scores and Hessians of a GLMM part plus optional fixed-effect Poisson rows
// (the hurdle class's reservoir). Unit ids are arbitrary integers; n_units >= #distinct.
inline ClusterScores glmm_cluster_scores(
	const Eigen::Ref<const Eigen::MatrixXd>& X, const Eigen::Ref<const Eigen::VectorXd>& y,
	const std::vector<int>& re_group, const std::vector<int>& unit,
	const Eigen::Ref<const Eigen::VectorXd>& par, int n_gh, int family, int n_units,
	const Eigen::Ref<const Eigen::MatrixXd>& X_fe, const Eigen::Ref<const Eigen::VectorXd>& y_fe,
	const std::vector<int>& unit_fe) {
	if ((int)re_group.size() != X.rows() || (int)unit.size() != X.rows() || y.size() != X.rows())
		throw std::invalid_argument("X, y, re_group and unit must have one entry per row");
	if ((int)unit_fe.size() != X_fe.rows() || y_fe.size() != X_fe.rows())
		throw std::invalid_argument("X_fe, y_fe and unit_fe must have one entry per row");
	if (X_fe.rows() > 0 && X_fe.cols() > (int)par.size() - 1)
		throw std::invalid_argument("X_fe has more columns than there are fixed effects");
	UnitIndex idx;
	const std::vector<int> u = index_units(idx, unit);
	const std::vector<int> u_fe = index_units(idx, unit_fe);
	if (idx.size() > n_units) throw std::invalid_argument("more distinct unit ids than n_units");
	ClusterScores cs = make_empty(n_units, (int)par.size());
	add_glmm_clusters(cs, X, y, re_group, u, par, n_gh, family);
	if (X_fe.rows() > 0) {
		const Eigen::VectorXd ones = Eigen::VectorXd::Ones(X_fe.rows());
		const std::vector<int> pois(X_fe.rows(), 0);
		add_glm_rows(cs, X_fe, y_fe, ones, pois, u_fe, par.head(X_fe.cols()));
	}
	return cs;
}

inline ClusterScores glm_cluster_scores(
	const Eigen::Ref<const Eigen::MatrixXd>& Z, const Eigen::Ref<const Eigen::VectorXd>& y,
	const Eigen::Ref<const Eigen::VectorXd>& size, const std::vector<int>& binomial,
	const std::vector<int>& unit, const Eigen::Ref<const Eigen::VectorXd>& beta, int n_units) {
	if (y.size() != Z.rows() || size.size() != Z.rows() || (int)binomial.size() != Z.rows() || (int)unit.size() != Z.rows())
		throw std::invalid_argument("Z, y, size, binomial and unit must have one entry per row");
	if (beta.size() != Z.cols()) throw std::invalid_argument("beta must have length ncol(Z)");
	UnitIndex idx;
	const std::vector<int> u = index_units(idx, unit);
	if (idx.size() > n_units) throw std::invalid_argument("more distinct unit ids than n_units");
	ClusterScores cs = make_empty(n_units, (int)beta.size());
	add_glm_rows(cs, Z, y, size, binomial, u, beta);
	return cs;
}

// v1.1.0-TODO-294 plan TODO-6: the CR0 / CR1 sandwich pieces of a per-unit likelihood: the unit scores
// (rows of S) over the free parameters, the observed information -sum_g H_g over them and its inverse (the
// bread). For a GLMM (has_log_sigma, last parameter) log_sigma is held at its estimate (its row and column
// dropped) when the full information is not positive definite, as cr3_with_fallback() does; `available`
// is false (with `reason`) when no positive-definite information is left.
struct SandwichParts {
	Eigen::MatrixXd scores;
	Eigen::MatrixXd information;
	Eigen::MatrixXd bread;
	std::vector<int> free_idx;  // 0-based
	bool sigma_fixed = false;
	bool available = false;
	std::string reason;
};

inline bool information_on(const ClusterScores& cs, const std::vector<int>& free_idx, Eigen::MatrixXd& I) {
	const int f = (int)free_idx.size();
	I = Eigen::MatrixXd::Zero(f, f);
	for (size_t g = 0; g < cs.H.size(); ++g)
		for (int a = 0; a < f; ++a) for (int b = 0; b < f; ++b)
			I(a, b) -= 0.5 * (cs.H[g](free_idx[a], free_idx[b]) + cs.H[g](free_idx[b], free_idx[a]));
	Eigen::LDLT<Eigen::MatrixXd> ldlt(I);
	return I.allFinite() && ldlt.info() == Eigen::Success && ldlt.isPositive() && ldlt.vectorD().minCoeff() > 0.0;
}

inline SandwichParts sandwich_parts_from_scores(const ClusterScores& cs, bool has_log_sigma) {
	SandwichParts out;
	const int q = (int)cs.S.cols();
	std::vector<int> free_idx(q);
	for (int a = 0; a < q; ++a) free_idx[a] = a;
	Eigen::MatrixXd I;
	bool ok = information_on(cs, free_idx, I);
	if (!ok && has_log_sigma && q > 1) {
		free_idx.pop_back();
		ok = information_on(cs, free_idx, I);
		out.sigma_fixed = ok;
	}
	if (!ok) {
		out.reason = "information_not_positive_definite";
		return out;
	}
	const int f = (int)free_idx.size();
	out.free_idx = free_idx;
	out.information = I;
	out.bread = I.ldlt().solve(Eigen::MatrixXd::Identity(f, f));
	out.bread = 0.5 * (out.bread + out.bread.transpose());
	out.scores.resize(cs.S.rows(), f);
	for (int a = 0; a < f; ++a) out.scores.col(a) = cs.S.col(free_idx[a]);
	out.available = out.bread.allFinite() && out.scores.allFinite();
	if (!out.available) out.reason = "sandwich_parts_not_finite";
	return out;
}

}  // namespace kk_cluster_sandwich

#ifndef EDI_CORE_ONLY
using namespace Rcpp;

namespace {

std::vector<int> kkcs_ivec(const IntegerVector& v) { return std::vector<int>(v.begin(), v.end()); }

List kkcs_parts_list(const kk_cluster_sandwich::SandwichParts& sp, int n_units) {
	IntegerVector param_idx((int)sp.free_idx.size());
	for (size_t a = 0; a < sp.free_idx.size(); ++a) param_idx[(int)a] = sp.free_idx[a] + 1;
	IntegerVector unit_index(n_units);
	for (int g = 0; g < n_units; ++g) unit_index[g] = g + 1;
	return List::create(
		_["available"] = sp.available,
		_["reason"] = sp.reason.empty() ? CharacterVector::create(NA_STRING) : CharacterVector::create(sp.reason),
		_["scores"] = wrap(sp.scores),
		_["information"] = wrap(sp.information),
		_["bread"] = wrap(sp.bread),
		_["param_idx"] = param_idx,
		_["sigma_fixed"] = sp.sigma_fixed,
		_["cluster_ids"] = unit_index);
}

List kkcs_floor_list(const kk_cluster_sandwich::FloorResult& r) {
	return List::create(
		_["se"] = r.cr3.se,
		_["var_cr3"] = r.cr3.var_cr3,
		_["var_model"] = r.cr3.var_model,
		_["sigma_fixed"] = r.sigma_fixed,
		_["n_units"] = r.n_units,
		_["n_bad_leave_out"] = r.cr3.n_bad_leave_out);
}

}  // namespace

//' Per-Unit Scores and Hessians of a KK Count GLMM Likelihood (C++)
//'
//' Score vectors and Hessian blocks of the log-likelihood, one per deletion unit, for a
//' random-intercept count GLMM by Gauss-Hermite quadrature (\code{family} 0 Poisson,
//' 1 zero-truncated Poisson), plus optional fixed-effect Poisson rows. Used to check
//' \code{kk_glmm_cluster_cr3_se_cpp()}.
//'
//' @param X,y,re_group,unit GLMM rows: design, response, random-intercept group, deletion unit.
//' @param par \code{c(beta, log_sigma)}.
//' @param n_gh Gauss-Hermite nodes.
//' @param family 0 Poisson, 1 zero-truncated Poisson.
//' @param n_units Number of deletion units (at least the number of distinct ids).
//' @param X_fe,y_fe,unit_fe Fixed-effect Poisson rows (zero rows to skip).
//' @return A list: \code{S} (units x parameters), \code{H} (units x parameters^2, column-major
//'   blocks) and \code{ll} (per-unit log-likelihood), units in first-seen order of the ids.
//' @keywords internal
//' @noRd
// [[Rcpp::export]]
List kk_glmm_cluster_scores_cpp(const Eigen::Map<Eigen::MatrixXd> X, const Eigen::Map<Eigen::VectorXd> y,
	const IntegerVector re_group, const IntegerVector unit, const Eigen::Map<Eigen::VectorXd> par,
	int n_gh, int family, int n_units,
	const Eigen::Map<Eigen::MatrixXd> X_fe, const Eigen::Map<Eigen::VectorXd> y_fe, const IntegerVector unit_fe) {
	kk_cluster_sandwich::ClusterScores cs;
	try {
		cs = kk_cluster_sandwich::glmm_cluster_scores(X, y, kkcs_ivec(re_group), kkcs_ivec(unit), par, n_gh, family,
			n_units, X_fe, y_fe, kkcs_ivec(unit_fe));
	} catch (const std::exception& e) {
		Rcpp::stop(e.what());
	}
	const int G = (int)cs.S.rows(), q = (int)cs.S.cols();
	NumericMatrix Hflat(G, q * q);
	for (int g = 0; g < G; ++g)
		for (int c = 0; c < q; ++c) for (int r = 0; r < q; ++r) Hflat(g, r + c * q) = cs.H[g](r, c);
	return List::create(_["S"] = wrap(cs.S), _["H"] = Hflat, _["ll"] = wrap(cs.ll));
}

//' Pair-Clustered CR3 Standard Error of a KK Count GLMM Likelihood (C++)
//'
//' The CR3-type one-step delete-one-unit jackknife SE of parameter \code{j} (1-based) at the
//' MLE \code{par}, with the sigma-fixed fallback (see the file header).
//'
//' @inheritParams kk_glmm_cluster_scores_cpp
//' @param j 1-based index of the treatment coefficient in \code{par}.
//' @param min_units Fewest deletion units for which an SE is returned.
//' @return A list: \code{se} (NA when unavailable), \code{var_cr3}, \code{var_model},
//'   \code{sigma_fixed}, \code{n_units}, \code{n_bad_leave_out}.
//' @keywords internal
//' @noRd
// [[Rcpp::export]]
List kk_glmm_cluster_cr3_se_cpp(const Eigen::Map<Eigen::MatrixXd> X, const Eigen::Map<Eigen::VectorXd> y,
	const IntegerVector re_group, const IntegerVector unit, const Eigen::Map<Eigen::VectorXd> par, int j,
	int n_gh, int family, int n_units,
	const Eigen::Map<Eigen::MatrixXd> X_fe, const Eigen::Map<Eigen::VectorXd> y_fe, const IntegerVector unit_fe,
	int min_units = 5) {
	if (j < 1 || j > par.size()) Rcpp::stop("j must be between 1 and length(par)");
	kk_cluster_sandwich::FloorResult r;
	try {
		const kk_cluster_sandwich::ClusterScores cs = kk_cluster_sandwich::glmm_cluster_scores(X, y,
			kkcs_ivec(re_group), kkcs_ivec(unit), par, n_gh, family, n_units, X_fe, y_fe, kkcs_ivec(unit_fe));
		r = kk_cluster_sandwich::cr3_with_fallback(cs, j - 1, true, min_units);
	} catch (const std::exception& e) {
		Rcpp::stop(e.what());
	}
	return kkcs_floor_list(r);
}

//' Pair-Clustered CR3 Standard Error of a KK Count GLM Likelihood (C++)
//'
//' The CR3-type one-step delete-one-unit jackknife SE of coefficient \code{j} (1-based) for a
//' likelihood made of independent binomial-logit (\code{binomial = TRUE}, \code{size} trials)
//' and Poisson rows with linear predictor \code{Z beta}: the KK conditional-Poisson combined
//' likelihood and its pairs-only / reservoir-only fallbacks.
//'
//' @param Z,y,size,binomial,unit Rows: design, response, trials (binomial rows), family flag, deletion unit.
//' @param beta Coefficients at the MLE.
//' @param j 1-based index of the treatment coefficient.
//' @param n_units Number of deletion units (at least the number of distinct ids).
//' @param min_units Fewest deletion units for which an SE is returned.
//' @return As \code{kk_glmm_cluster_cr3_se_cpp()} (\code{sigma_fixed} always FALSE).
//' @keywords internal
//' @noRd
// [[Rcpp::export]]
List kk_glm_cluster_cr3_se_cpp(const Eigen::Map<Eigen::MatrixXd> Z, const Eigen::Map<Eigen::VectorXd> y,
	const Eigen::Map<Eigen::VectorXd> size, const LogicalVector binomial, const IntegerVector unit,
	const Eigen::Map<Eigen::VectorXd> beta, int j, int n_units, int min_units = 5) {
	if (j < 1 || j > beta.size()) Rcpp::stop("j must be between 1 and length(beta)");
	kk_cluster_sandwich::FloorResult r;
	try {
		std::vector<int> bin(binomial.size());
		for (int i = 0; i < binomial.size(); ++i) bin[i] = (binomial[i] == TRUE) ? 1 : 0;
		const kk_cluster_sandwich::ClusterScores cs = kk_cluster_sandwich::glm_cluster_scores(Z, y, size, bin,
			kkcs_ivec(unit), beta, n_units);
		r = kk_cluster_sandwich::cr3_with_fallback(cs, j - 1, false, min_units);
	} catch (const std::exception& e) {
		Rcpp::stop(e.what());
	}
	return kkcs_floor_list(r);
}
// Refs: v1.1.0-TODO-294 plan TODO-6 / TODO-21
//' Per-Unit Score Sandwich Pieces of a KK Count GLMM Likelihood (C++)
//'
//' The pieces of the pair-clustered CR0 / CR1 sandwich of the likelihood
//' \code{kk_glmm_cluster_scores_cpp()} describes (a random-intercept count GLMM by adaptive Gauss-Hermite
//' quadrature plus optional fixed-effect Poisson rows): one score row per deletion unit (a KK pair or a
//' reservoir subject), the observed information and its inverse. When the full information is not positive
//' definite (log_sigma at its soft barrier), log_sigma is held at its estimate (dropped from
//' \code{param_idx}, \code{sigma_fixed = TRUE}).
//'
//' @inheritParams kk_glmm_cluster_scores_cpp
//' @return A list: \code{available}, \code{reason}, \code{scores} (units x free parameters),
//'   \code{information}, \code{bread}, \code{param_idx} (1-based into \code{par}), \code{sigma_fixed},
//'   \code{cluster_ids} (1..units, units in first-seen order of the ids).
//' @keywords internal
//' @noRd
// [[Rcpp::export]]
List kk_glmm_cluster_sandwich_parts_cpp(const Eigen::Map<Eigen::MatrixXd> X, const Eigen::Map<Eigen::VectorXd> y,
	const IntegerVector re_group, const IntegerVector unit, const Eigen::Map<Eigen::VectorXd> par,
	int n_gh, int family, int n_units,
	const Eigen::Map<Eigen::MatrixXd> X_fe, const Eigen::Map<Eigen::VectorXd> y_fe, const IntegerVector unit_fe) {
	kk_cluster_sandwich::SandwichParts sp;
	int G = 0;
	try {
		const kk_cluster_sandwich::ClusterScores cs = kk_cluster_sandwich::glmm_cluster_scores(X, y, kkcs_ivec(re_group),
			kkcs_ivec(unit), par, n_gh, family, n_units, X_fe, y_fe, kkcs_ivec(unit_fe));
		G = (int)cs.S.rows();
		sp = kk_cluster_sandwich::sandwich_parts_from_scores(cs, true);
	} catch (const std::exception& e) {
		Rcpp::stop(e.what());
	}
	return kkcs_parts_list(sp, G);
}

// Refs: v1.1.0-TODO-294 plan TODO-6 / TODO-21
//' Per-Unit Score Sandwich Pieces of a KK Count GLM Likelihood (C++)
//'
//' The pieces of the pair-clustered CR0 / CR1 sandwich of a likelihood of independent binomial-logit and
//' Poisson rows with linear predictor \code{Z beta} (the KK conditional-Poisson combined likelihood and its
//' pairs-only / reservoir-only fallbacks, as \code{kk_glm_cluster_cr3_se_cpp()}): the per-unit scores
//' (row g = the sum of unit g's row scores z_i (y_i - n_i p_i) / z_i (y_i - mu_i)), the observed information
//' and its inverse.
//'
//' @inheritParams kk_glm_cluster_cr3_se_cpp
//' @return As \code{kk_glmm_cluster_sandwich_parts_cpp()} (\code{sigma_fixed} always FALSE).
//' @keywords internal
//' @noRd
// [[Rcpp::export]]
List kk_glm_cluster_sandwich_parts_cpp(const Eigen::Map<Eigen::MatrixXd> Z, const Eigen::Map<Eigen::VectorXd> y,
	const Eigen::Map<Eigen::VectorXd> size, const LogicalVector binomial, const IntegerVector unit,
	const Eigen::Map<Eigen::VectorXd> beta, int n_units) {
	kk_cluster_sandwich::SandwichParts sp;
	int G = 0;
	try {
		std::vector<int> bin(binomial.size());
		for (int i = 0; i < binomial.size(); ++i) bin[i] = (binomial[i] == TRUE) ? 1 : 0;
		const kk_cluster_sandwich::ClusterScores cs = kk_cluster_sandwich::glm_cluster_scores(Z, y, size, bin,
			kkcs_ivec(unit), beta, n_units);
		G = (int)cs.S.rows();
		sp = kk_cluster_sandwich::sandwich_parts_from_scores(cs, false);
	} catch (const std::exception& e) {
		Rcpp::stop(e.what());
	}
	return kkcs_parts_list(sp, G);
}
#endif  // EDI_CORE_ONLY
