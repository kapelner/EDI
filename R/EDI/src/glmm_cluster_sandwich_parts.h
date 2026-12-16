#ifndef EDI_GLMM_CLUSTER_SANDWICH_PARTS_H
#define EDI_GLMM_CLUSTER_SANDWICH_PARTS_H

// Refs: v1.1.0-TODO-294 plan TODO-22 (new_feature_plans/v1_1_0/hc_sandwich_standard_errors_all_classes.md).
//
// `sandwich_parts` of the random-effect marginal-likelihood fits: the GH-quadrature GLMMs (Poisson,
// logistic, ordinal, clogit + GLMM, hurdle-Poisson, CLMM), the Weibull frailty models (log-normal by
// quadrature, log-gamma as the Clayton-copula Weibull AFT) and the Gaussian LMM. Each fit's marginal
// log-likelihood is a sum over clusters (KK pairs, reservoir subjects as singletons), so cluster g has
// its own score U_g = d log L_g / d theta at the estimate, and the cluster sandwich is
// B (sum_g U_g U_g') B with B the inverse observed information (Wang & Merkle 2018; merDeriv).
//
// Each family's objective computes the U_g rows inside its own operator() when a capture matrix is set
// (a post-fit evaluation at the estimate; the optimizer never sets it), so the rows are the very terms
// the fit's gradient sums. The soft log-sigma penalty / clamp penalty of a kernel is not a cluster term
// and is left out of the rows.
//
// The variance-component row (always the LAST parameter: log sigma, log sigma_u, log sigma_b or the
// Clayton log theta) is dropped, i.e. held at its estimate, when the estimate is at its boundary
// (`vc_at_boundary`, decided by the caller) or when the full information is not positive definite;
// the fit is then the fixed-effects model and the sandwich reduces to CR0 / CR1 on it.
//
// Fields (an edi::ResultMap):
//   model               which likelihood
//   available           TRUE; FALSE with `reason` when no positive-definite information is left
//   score_g             G x k cluster scores over param_idx (times the cluster case weight, if any)
//   cluster_ids         length-G ids of the rows of score_g (the fit's group ids, in the fit's order)
//   information         k x k observed information over param_idx (the penalty-free Hessian of the
//                       negative log-likelihood, or the one the caller supplies)
//   bread               k x k inverse of `information`
//   param_idx           1-based positions in the fit's parameter vector covered by score_g / bread
//   sigma_fixed         TRUE when the variance-component row was dropped
//   sigma_fixed_reason  "boundary" or "information_not_positive_definite" ("" when not dropped)
//   score_g_full        G x P cluster scores over every parameter (before any drop)
//   total_score         colSums(score_g_full): minus the penalty-free gradient of the fit's objective
//
// Header-only and Rcpp-free.

#ifdef EDI_CORE_ONLY
#include <Eigen/Dense>
#else
#include <RcppEigen.h>
#endif
#include <algorithm>
#include <cmath>
#include <string>
#include <vector>
#include "result_map.h"

namespace glmm_sandwich {

// |log sigma| at or beyond this is the variance-component boundary (the GH kernels' soft-penalty centre,
// glmm::kSigmaPenaltyCenter, where their `variance_boundary_hit` flag turns on).
constexpr double kVarianceComponentBoundary = 5.0;

inline bool log_variance_at_boundary(double log_sigma) {
	return !std::isfinite(log_sigma) || std::abs(log_sigma) >= kVarianceComponentBoundary;
}

inline bool symmetric_pd_inverse(const Eigen::MatrixXd& I, Eigen::MatrixXd& inv) {
	if (I.rows() == 0 || !I.allFinite()) return false;
	Eigen::LDLT<Eigen::MatrixXd> ldlt(I);
	if (ldlt.info() != Eigen::Success || !ldlt.isPositive() || !(ldlt.vectorD().minCoeff() > 0.0)) return false;
	inv = ldlt.solve(Eigen::MatrixXd::Identity(I.rows(), I.cols()));
	inv = 0.5 * (inv + inv.transpose());
	return inv.allFinite();
}

inline Eigen::MatrixXd sub_block(const Eigen::MatrixXd& M, const std::vector<int>& idx) {
	const int k = (int)idx.size();
	Eigen::MatrixXd out(k, k);
	for (int a = 0; a < k; ++a)
		for (int b = 0; b < k; ++b) out(a, b) = 0.5 * (M(idx[a], idx[b]) + M(idx[b], idx[a]));
	return out;
}

// score_g_full: G x P cluster scores (log-likelihood, penalty excluded); nll_hessian: P x P Hessian of
// the negative log-likelihood at the same point (its variance-component penalty, if any, is zero away
// from the boundary and drops out with the row at it); cluster_ids: length G; has_variance_component: FALSE when the last parameter is not a variance
// component (a clogit + GLMM fit with no concordant part), which is then never dropped.
inline edi::ResultMap cluster_sandwich_parts(const std::string& model, const Eigen::MatrixXd& score_g_full,
                                             const Eigen::MatrixXd& nll_hessian, bool vc_at_boundary,
                                             const Eigen::VectorXd& cluster_ids,
                                             bool has_variance_component = true) {
	const int P = (int)score_g_full.cols();
	const Eigen::VectorXd total_score = score_g_full.colwise().sum().transpose();
	edi::ResultMap out;
	out.set("model", model);
	std::vector<int> idx(P);
	for (int a = 0; a < P; ++a) idx[a] = a;
	bool sigma_fixed = false;
	std::string sigma_reason;
	if (has_variance_component && vc_at_boundary && P > 1) {
		idx.pop_back();
		sigma_fixed = true;
		sigma_reason = "boundary";
	}
	Eigen::MatrixXd information, bread;
	bool ok = nll_hessian.rows() == P && nll_hessian.cols() == P;
	if (ok) {
		information = sub_block(nll_hessian, idx);
		ok = symmetric_pd_inverse(information, bread);
		if (!ok && has_variance_component && !sigma_fixed && P > 1) {
			idx.pop_back();
			sigma_fixed = true;
			sigma_reason = "information_not_positive_definite";
			information = sub_block(nll_hessian, idx);
			ok = symmetric_pd_inverse(information, bread);
		}
	}
	const bool scores_finite = score_g_full.allFinite();
	const bool available = ok && scores_finite;
	out.set("available", available);
	if (!available)
		out.set("reason", std::string(!ok ? "information_not_positive_definite" : "scores_not_finite"));
	const int k = (int)idx.size();
	Eigen::MatrixXd score_g(score_g_full.rows(), k);
	Eigen::VectorXd param_idx(k);
	for (int a = 0; a < k; ++a) {
		score_g.col(a) = score_g_full.col(idx[a]);
		param_idx[a] = idx[a] + 1.0;
	}
	out.set("score_g", score_g)
	   .set("cluster_ids", cluster_ids)
	   .set("param_idx", param_idx)
	   .set("sigma_fixed", sigma_fixed)
	   .set("sigma_fixed_reason", sigma_reason);
	if (ok) out.set("information", information).set("bread", bread);
	out.set("score_g_full", score_g_full)
	   .set("total_score", total_score);
	return out;
}

// Per-cluster score capture for an objective's operator() (plan TODO-22). `rows` is null on every
// optimizer call, so the hot path pays two pointer tests per cluster and its arithmetic is unchanged.
// When `rows` is set (a post-fit evaluation), begin() parks the running gradient and zeroes it, the
// cluster's own terms then accumulate alone, and end() stores minus them (the cluster's log-likelihood
// score) as row g and adds the parked gradient back. Terms added before the first cluster (a penalty)
// are carried in the parked gradient and never enter a row.
struct ClusterScoreCapture {
	Eigen::MatrixXd* rows = nullptr;
	Eigen::VectorXd acc;
	inline void start(int G, int P) { if (rows) rows->setZero(G, P); }
	template <typename Grad>
	inline void begin(Grad& grad) {
		if (rows) { acc = grad; grad.setZero(); }
	}
	template <typename Grad>
	inline void end(int g, Grad& grad) {
		if (rows) { rows->row(g) = -grad.transpose(); grad += acc; }
	}
};

// The sorted distinct group ids (the cluster order of every kernel that stable-sorts its rows by id).
template <typename IdVec>
inline Eigen::VectorXd sorted_unique_ids(const IdVec& gid, int n) {
	std::vector<int> ids(n);
	for (int i = 0; i < n; ++i) ids[i] = (int)gid[i];
	std::sort(ids.begin(), ids.end());
	ids.erase(std::unique(ids.begin(), ids.end()), ids.end());
	Eigen::VectorXd out((Eigen::Index)ids.size());
	for (std::size_t g = 0; g < ids.size(); ++g) out[(Eigen::Index)g] = ids[g];
	return out;
}

} // namespace glmm_sandwich

#endif // EDI_GLMM_CLUSTER_SANDWICH_PARTS_H
