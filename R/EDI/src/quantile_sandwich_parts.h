#ifndef EDI_QUANTILE_SANDWICH_PARTS_H
#define EDI_QUANTILE_SANDWICH_PARTS_H

// `sandwich_parts` of a linear quantile-regression fit (v1.1.0-TODO-294, plan TODO-23:
// new_feature_plans/v1_1_0/hc_sandwich_standard_errors_all_classes.md, "Common C++
// contract"). Evaluated at given coefficients beta (EDI's quantreg fit), for the
// check loss sum_i w_i rho_tau(y_i - x_i' beta):
//
//   residuals    r_i = y_i - x_i' beta (unweighted scale)
//   scores       n x p subgradient scores s_i = w_i x_i psi_tau(r_i),
//                psi_tau(r) = tau - 1{r < 0}; a residual with |w_i r_i| <= zero_tol
//                (an interpolated basic observation of the simplex fit, nominally 0)
//                counts as not negative, so psi = tau there (quantreg's `pz`
//                convention, eps = sqrt(.Machine$double.eps), applied to the
//                weighted residual exactly as summary.rq does)
//   density      f_i = K(u_i / h) / h at the weighted residual u_i = w_i r_i:
//                K = standard normal ("gaussian", quantreg::summary.rq(se = "ker"))
//                or K(z) = 1{|z| <= 1} / 2 ("uniform", Powell 1991; the kernel of
//                Parente & Santos Silva 2016's Stata qreg2)
//   bandwidth_tau the Hall-Sheather (hs = true) or Bofinger (hs = false) bandwidth
//                on the probability scale, quantreg::bandwidth.rq(tau, n, hs, alpha),
//                halved until (tau - h, tau + h) lies in (0, 1)
//   bandwidth    h on the residual scale: (qnorm(tau + h_tau) - qnorm(tau - h_tau)) *
//                min(sd(u), IQR(u) / 1.34), IQR from type-7 quantiles (summary.rq)
//   information  A = sum_i f_i x~_i x~_i', x~_i = w_i x_i (Powell's kernel estimate of
//                n times the density-weighted Gram matrix)
//   bread        A^-1 (LLT of A; NaN with available = false when A is not positive
//                definite, e.g. every |u_i| > h under the uniform kernel)
//   meat_iid     tau (1 - tau) X~' X~: the meat summary.rq(se = "ker") uses, so
//   vcov_ker     bread meat_iid bread equals summary.rq(fit, se = "ker", hs = hs)$cov
//                when beta is that fit's coefficients
//
// The unit-level score sandwich is bread (scores' scores) bread, and the cluster
// sandwich of Parente & Santos Silva (2016) is bread (sum_g S_g S_g') bread with
// S_g = sum_{i in g} s_i: the shared engine (robust_sandwich_engine.h) forms both
// from `scores` and `bread` (HC0 / CR0a). Header-only and Rcpp-free.

#include <Eigen/Dense>
#include <cmath>
#include <limits>
#include <string>
#include <vector>
#include "edi_distributions.h"
#include "edi_stats_routines.h"
#include "edi_summary_stats.h"

namespace edi_quantile_sandwich {

enum class Kernel { gaussian, uniform };

struct QuantileSandwichParts {
	bool available = false;
	std::string reason;
	Eigen::VectorXd residuals;
	Eigen::MatrixXd scores;
	Eigen::VectorXd density;
	Eigen::MatrixXd information;
	Eigen::MatrixXd bread;
	Eigen::MatrixXd meat_iid;
	Eigen::MatrixXd vcov_ker;
	double bandwidth_tau = std::numeric_limits<double>::quiet_NaN();
	double bandwidth = std::numeric_limits<double>::quiet_NaN();
	double scale = std::numeric_limits<double>::quiet_NaN();  // min(sd(u), IQR(u) / 1.34)
	int n_zero_resid = 0;
};

// quantreg::bandwidth.rq(p, n, hs, alpha).
inline double quantile_bandwidth_rq(double p, double n, bool hs, double alpha) {
	const double x0 = edi_qnorm(p);
	const double f0 = edi_dnorm(x0);
	if (hs) {
		return std::pow(n, -1.0 / 3.0) * std::pow(edi_qnorm(1.0 - alpha / 2.0), 2.0 / 3.0) *
		       std::pow((1.5 * f0 * f0) / (2.0 * x0 * x0 + 1.0), 1.0 / 3.0);
	}
	const double d = 2.0 * x0 * x0 + 1.0;
	return std::pow(n, -0.2) * std::pow((4.5 * f0 * f0 * f0 * f0) / (d * d), 0.2);
}

// weights: empty = unweighted; else length n, finite and >= 0 (quantreg's case weights).
inline QuantileSandwichParts compute_quantile_sandwich_parts(const Eigen::MatrixXd& X,
                                                             const Eigen::VectorXd& y,
                                                             const Eigen::VectorXd& beta,
                                                             double tau,
                                                             bool hs,
                                                             Kernel kernel,
                                                             const Eigen::VectorXd& weights,
                                                             double alpha,
                                                             double zero_tol) {
	QuantileSandwichParts out;
	const int n = static_cast<int>(X.rows());
	const int p = static_cast<int>(X.cols());
	if (n == 0 || p == 0 || y.size() != n || beta.size() != p) {
		out.reason = "dimension_mismatch";
		return out;
	}
	if (!(tau > 0.0 && tau < 1.0)) {
		out.reason = "tau_outside_unit_interval";
		return out;
	}
	if (!X.allFinite() || !y.allFinite() || !beta.allFinite()) {
		out.reason = "nonfinite_input";
		return out;
	}
	const bool weighted = weights.size() > 0;
	if (weighted) {
		if (weights.size() != n || !weights.allFinite() || (weights.array() < 0.0).any()) {
			out.reason = "invalid_weights";
			return out;
		}
	}
	if (n <= p) {
		out.reason = "no_residual_degrees_of_freedom";
		return out;
	}

	// Weighted rows exactly as summary.rq: x~ = w x, u = w r.
	Eigen::MatrixXd Xt = X;
	if (weighted) Xt = weights.asDiagonal() * X;
	out.residuals = y - X * beta;
	Eigen::VectorXd u = out.residuals;
	if (weighted) u = u.cwiseProduct(weights);

	out.scores.resize(n, p);
	for (int i = 0; i < n; ++i) {
		const bool zero = std::abs(u[i]) <= zero_tol;
		if (zero) ++out.n_zero_resid;
		const double psi = (!zero && out.residuals[i] < 0.0) ? (tau - 1.0) : tau;
		out.scores.row(i) = psi * Xt.row(i);
	}

	double h = quantile_bandwidth_rq(tau, static_cast<double>(n), hs, alpha);
	while ((tau - h < 0.0) || (tau + h > 1.0)) h /= 2.0;
	out.bandwidth_tau = h;

	const double sd_u = std::sqrt(edi_stats::sumstats::var(u.data(), static_cast<std::size_t>(n), false));
	const double probs[2] = {0.25, 0.75};
	double q[2];
	edi_stats::quantile(u.data(), static_cast<std::size_t>(n), probs, 2, 7, false, q);
	out.scale = std::min(sd_u, (q[1] - q[0]) / 1.34);
	out.bandwidth = (edi_qnorm(tau + h) - edi_qnorm(tau - h)) * out.scale;
	if (!(std::isfinite(out.bandwidth) && out.bandwidth > 0.0)) {
		out.reason = "zero_residual_spread";
		return out;
	}

	const double bw = out.bandwidth;
	out.density.resize(n);
	for (int i = 0; i < n; ++i) {
		const double z = u[i] / bw;
		out.density[i] = (kernel == Kernel::gaussian) ? edi_dnorm(z) / bw
		                                              : ((std::abs(z) <= 1.0) ? 0.5 / bw : 0.0);
	}

	out.information = Xt.transpose() * out.density.asDiagonal() * Xt;
	out.information = 0.5 * (out.information + out.information.transpose());
	out.meat_iid = tau * (1.0 - tau) * (Xt.transpose() * Xt);

	Eigen::LLT<Eigen::MatrixXd> llt(out.information);
	if (llt.info() != Eigen::Success) {
		const double nan = std::numeric_limits<double>::quiet_NaN();
		out.bread = Eigen::MatrixXd::Constant(p, p, nan);
		out.vcov_ker = Eigen::MatrixXd::Constant(p, p, nan);
		out.reason = "kernel_information_not_positive_definite";
		return out;
	}
	out.bread = llt.solve(Eigen::MatrixXd::Identity(p, p));
	out.bread = 0.5 * (out.bread + out.bread.transpose());
	out.vcov_ker = out.bread * out.meat_iid * out.bread;
	out.vcov_ker = 0.5 * (out.vcov_ker + out.vcov_ker.transpose());
	out.available = true;
	return out;
}

}  // namespace edi_quantile_sandwich

#endif
