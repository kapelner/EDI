#ifndef EDI_GLM_SANDWICH_PARTS_H
#define EDI_GLM_SANDWICH_PARTS_H

// `sandwich_parts` of the GLM, NegBin and logistic G-computation fits
// (v1.1.0-TODO-294, plan TODO-14 to TODO-16:
// new_feature_plans/v1_1_0/hc_sandwich_standard_errors_all_classes.md,
// "Common C++ contract"). The pieces the shared sandwich engine
// (robust_sandwich_engine.h, edi_sandwich::SandwichInput) takes, evaluated at
// the returned estimate:
//
//   X               n x p, the design exactly as fitted (all columns)
//   param_idx       1-based columns of X (or parameters) the scores / bread cover
//   mu              fitted mean
//   variance        V(mu) (prior weight 1): SandwichInput::theta for CR2b
//   working_weights w_i = mu'(eta_i)^2 / V(mu_i), the IRLS weights
//   resid_working   (y_i - mu_i) / mu'(eta_i), the working residual
//                   (residuals(glm, "working"))
//   resid_whitened  sqrt(w_i) * resid_working_i: SandwichInput::resid
//   Xw              W^1/2 X[, param_idx]: SandwichInput::Xw
//   scores          n x k per-unit scores, x_i (y_i - mu_i) mu'(eta_i) / V(mu_i)
//                   (= x_i w_i resid_working_i, sandwich::estfun.glm); for a
//                   non-canonical link this is not x_i (y_i - mu_i)
//   XtWX            X' W X over param_idx (expected information, dispersion 1)
//   bread           XtWX^-1 (covariance_from_information: LDLT, pseudo-inverse
//                   when singular)
//
// Everything is recomputed here from the returned coefficients, so the pieces
// are mutually consistent at that point (the fitters' own XtWX may come from
// the last IRLS iterate). Header-only and Rcpp-free.

#include <Eigen/Dense>
#include <cmath>
#include <limits>
#include <string>
#include "_helper_functions_core.h"
#include "result_map.h"

namespace edi_glm_sandwich {

// Per-unit quantities at the estimate. score_resid g_i = (y_i - mu_i) mu'(eta_i) / V(mu_i),
// so unit i's score is x_i g_i and resid_working_i = g_i / w_i.
struct GlmUnitTerms {
	Eigen::VectorXd mu;
	Eigen::VectorXd variance;
	Eigen::VectorXd working_weights;
	Eigen::VectorXd score_resid;
};

inline Eigen::VectorXd one_based_index(const Eigen::VectorXi& idx) {
	Eigen::VectorXd out(idx.size());
	for (int k = 0; k < idx.size(); ++k) out[k] = static_cast<double>(idx[k] + 1);
	return out;
}

// Columns `cols` (0-based) of X.
inline Eigen::MatrixXd select_columns(const Eigen::Ref<const Eigen::MatrixXd>& X, const Eigen::VectorXi& cols) {
	Eigen::MatrixXd out(X.rows(), cols.size());
	for (int k = 0; k < cols.size(); ++k) out.col(k) = X.col(cols[k]);
	return out;
}

// free_idx: 0-based columns the scores / bread cover (the free parameters of a
// fit with fixed_idx; all columns otherwise).
inline edi::ResultMap glm_sandwich_parts(const Eigen::Ref<const Eigen::MatrixXd>& X,
                                         const GlmUnitTerms& t,
                                         const Eigen::VectorXi& free_idx,
                                         const std::string& family,
                                         const std::string& link) {
	const int n = static_cast<int>(X.rows());
	const Eigen::MatrixXd X_free = select_columns(X, free_idx);
	Eigen::VectorXd sqrt_w(n), resid_working(n), resid_whitened(n);
	for (int i = 0; i < n; ++i) {
		const double wi = t.working_weights[i];
		if (wi > 0.0 && std::isfinite(wi)) {
			sqrt_w[i] = std::sqrt(wi);
			resid_working[i] = t.score_resid[i] / wi;
			resid_whitened[i] = t.score_resid[i] / sqrt_w[i];
		} else {
			// A unit with zero working weight carries no information: it adds
			// nothing to X'WX, Xw or the whitened residuals.
			sqrt_w[i] = (wi == 0.0) ? 0.0 : std::numeric_limits<double>::quiet_NaN();
			resid_working[i] = (wi == 0.0) ? 0.0 : std::numeric_limits<double>::quiet_NaN();
			resid_whitened[i] = resid_working[i];
		}
	}
	const Eigen::MatrixXd Xw = sqrt_w.asDiagonal() * X_free;
	const Eigen::MatrixXd scores = t.score_resid.asDiagonal() * X_free;
	const Eigen::MatrixXd XtWX = Xw.transpose() * Xw;
	const Eigen::MatrixXd bread = covariance_from_information(XtWX);
	return edi::ResultMap()
		.set("family", family)
		.set("link", link)
		.set("X", Eigen::MatrixXd(X))
		.set("param_idx", one_based_index(free_idx))
		.set("mu", t.mu)
		.set("variance", t.variance)
		.set("working_weights", t.working_weights)
		.set("resid_working", resid_working)
		.set("resid_whitened", resid_whitened)
		.set("Xw", Xw)
		.set("scores", scores)
		.set("XtWX", XtWX)
		.set("bread", bread);
}

// Canonical-link terms: logistic (binomial / logit) and Poisson (log).
inline GlmUnitTerms logistic_unit_terms(const Eigen::Ref<const Eigen::MatrixXd>& X,
                                        const Eigen::Ref<const Eigen::VectorXd>& y,
                                        const Eigen::Ref<const Eigen::VectorXd>& b) {
	const Eigen::VectorXd eta = X * b;
	const int n = static_cast<int>(eta.size());
	GlmUnitTerms t;
	t.mu.resize(n);
	t.variance.resize(n);
	for (int i = 0; i < n; ++i) {
		const double e = eta[i];
		// Stable plogis and 1 - plogis.
		const double z = std::exp(-std::fabs(e));
		const double p_hi = 1.0 / (1.0 + z);
		const double p_lo = z / (1.0 + z);
		const double mu = (e >= 0.0) ? p_hi : p_lo;
		const double one_minus_mu = (e >= 0.0) ? p_lo : p_hi;
		t.mu[i] = mu;
		t.variance[i] = mu * one_minus_mu;
	}
	t.working_weights = t.variance;
	t.score_resid = y - t.mu;
	return t;
}

inline GlmUnitTerms poisson_unit_terms(const Eigen::Ref<const Eigen::MatrixXd>& X,
                                       const Eigen::Ref<const Eigen::VectorXd>& y,
                                       const Eigen::Ref<const Eigen::VectorXd>& b) {
	GlmUnitTerms t;
	t.mu = (X * b).array().exp().matrix();
	t.variance = t.mu;
	t.working_weights = t.mu;
	t.score_resid = y - t.mu;
	return t;
}

// Log- and identity-link binomial (non-canonical): mu'(eta) = mu (log) or 1
// (identity), V = mu (1 - mu). mu is the fitter's own (bound-clamped) fitted mean.
inline GlmUnitTerms constrained_binomial_unit_terms(const Eigen::Ref<const Eigen::VectorXd>& y,
                                                    const Eigen::Ref<const Eigen::VectorXd>& mu,
                                                    bool log_link) {
	const int n = static_cast<int>(mu.size());
	GlmUnitTerms t;
	t.mu = mu;
	t.variance.resize(n);
	t.working_weights.resize(n);
	t.score_resid.resize(n);
	for (int i = 0; i < n; ++i) {
		const double m = mu[i];
		const double v = m * (1.0 - m);
		const double dmu = log_link ? m : 1.0;
		t.variance[i] = v;
		t.working_weights[i] = dmu * dmu / v;
		t.score_resid[i] = (y[i] - m) * dmu / v;
	}
	return t;
}

// NegBin (log link, theta = size): V = mu + mu^2 / theta, w = mu / (1 + mu / theta),
// g = theta (y - mu) / (theta + mu). The beta block with theta held at its estimate.
inline GlmUnitTerms negbin_unit_terms(const Eigen::Ref<const Eigen::MatrixXd>& X,
                                      const Eigen::Ref<const Eigen::VectorXd>& y,
                                      const Eigen::Ref<const Eigen::VectorXd>& b,
                                      double theta) {
	GlmUnitTerms t;
	t.mu = (X * b).array().exp().matrix();
	const int n = static_cast<int>(t.mu.size());
	t.variance.resize(n);
	t.working_weights.resize(n);
	t.score_resid.resize(n);
	if (!std::isfinite(theta)) {
		// theta = Inf: the Poisson limit.
		t.variance = t.mu;
		t.working_weights = t.mu;
		t.score_resid = y - t.mu;
		return t;
	}
	for (int i = 0; i < n; ++i) {
		const double m = t.mu[i];
		t.variance[i] = m + m * m / theta;
		t.working_weights[i] = m * theta / (theta + m);
		t.score_resid[i] = theta * (y[i] - m) / (theta + m);
	}
	return t;
}

} // namespace edi_glm_sandwich

#endif
