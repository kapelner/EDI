#ifndef EDI_LIKELIHOOD_SANDWICH_PARTS_H
#define EDI_LIKELIHOOD_SANDWICH_PARTS_H

// `sandwich_parts` of the tier-3 likelihood fits (v1.1.0-TODO-294, plan TODO-17:
// new_feature_plans/v1_1_0/hc_sandwich_standard_errors_all_classes.md, "Common C++
// contract"): beta regression, zero-one-inflated beta, hurdle negative binomial,
// zero-inflated negative binomial, and zero-inflated / hurdle Poisson. The pieces the
// shared sandwich engine (robust_sandwich_engine.h, hc_meat_cpp) takes for HC0 / HC1
// (and CR0 / CR1), evaluated at the returned estimate:
//
//   model        which likelihood ("beta", "zoib", "hurdle_negbin", "zinb",
//                "zip", "hurdle_poisson")
//   available    TRUE; FALSE (with `reason` and no other parts) when the fit has no
//                usable sandwich pieces (failed fit, unusable information)
//   param_idx    1-based positions, in the fit's full parameter vector, of the
//                parameters the scores and bread cover (the free ones the fit's
//                vcov covers; fixed parameters and parameters at a boundary the
//                vcov conditions on are left out)
//   scores       n x k per-unit scores d log f_i / d theta over param_idx (times the
//                case weight when the fit is weighted), so colSums(scores) is the
//                total score
//   information  k x k observed information over param_idx
//   bread        k x k inverse of `information` (the free block of the fit's vcov),
//                so the HC0 sandwich is bread (scores' scores) bread
//
// Header-only and Rcpp-free.

#include <Eigen/Dense>
#include <string>
#include "result_map.h"

namespace edi_lik_sandwich {

inline Eigen::VectorXd one_based(const Eigen::VectorXi& idx) {
	Eigen::VectorXd out(idx.size());
	for (int k = 0; k < idx.size(); ++k) out[k] = static_cast<double>(idx[k] + 1);
	return out;
}

inline Eigen::MatrixXd columns(const Eigen::Ref<const Eigen::MatrixXd>& S, const Eigen::VectorXi& cols) {
	Eigen::MatrixXd out(S.rows(), cols.size());
	for (int k = 0; k < cols.size(); ++k) out.col(k) = S.col(cols[k]);
	return out;
}

inline Eigen::MatrixXd block(const Eigen::Ref<const Eigen::MatrixXd>& M, const Eigen::VectorXi& idx) {
	Eigen::MatrixXd out(idx.size(), idx.size());
	for (int a = 0; a < idx.size(); ++a)
		for (int b = 0; b < idx.size(); ++b) out(a, b) = M(idx[a], idx[b]);
	return out;
}

// scores_all: n x P per-unit scores over the full parameter vector; free_idx: the
// 0-based parameters covered; information / bread: already restricted to free_idx.
inline edi::ResultMap likelihood_sandwich_parts(const std::string& model,
                                               const Eigen::Ref<const Eigen::MatrixXd>& scores_all,
                                               const Eigen::VectorXi& free_idx,
                                               const Eigen::MatrixXd& information,
                                               const Eigen::MatrixXd& bread) {
	return edi::ResultMap()
		.set("model", model)
		.set("available", true)
		.set("param_idx", one_based(free_idx))
		.set("scores", columns(scores_all, free_idx))
		.set("information", information)
		.set("bread", bread);
}

// The parts are not available (e.g. a fit that failed, or whose covariance is not
// the inverse observed information); `reason` says why.
inline edi::ResultMap likelihood_sandwich_parts_unavailable(const std::string& model, const std::string& reason) {
	return edi::ResultMap()
		.set("model", model)
		.set("available", false)
		.set("reason", reason);
}

} // namespace edi_lik_sandwich

#endif // EDI_LIKELIHOOD_SANDWICH_PARTS_H
