// R-facing wrapper of quantile_sandwich_parts.h (v1.1.0-TODO-294, plan TODO-23:
// new_feature_plans/v1_1_0/hc_sandwich_standard_errors_all_classes.md). The
// quantile-regression classes reach it through edi_quantile_regr_sandwich_parts()
// (R/helper_matching.R) on their cached fit; the cluster sandwich (plan TODO-12)
// feeds `scores` and `bread` to hc_meat_cpp().
#include "_helper_functions.h"
#include "quantile_sandwich_parts.h"
#include <cmath>
#include <string>

//' Quantile-regression sandwich pieces at given coefficients
//'
//' Kernel (Powell) density bread, Hall-Sheather / Bofinger bandwidth and
//' subgradient scores \eqn{x_i(\tau - 1\{r_i < 0\})} of a linear quantile
//' regression at \code{beta}; see \code{quantile_sandwich_parts.h} for every
//' element. \code{vcov_ker} equals \code{quantreg::summary.rq(fit, se = "ker",
//' hs = hs)$cov} when \code{beta} is that fit's coefficients.
//'
//' @param X n x p design matrix as fitted.
//' @param y Response as fitted.
//' @param beta Coefficients (length p).
//' @param tau Quantile level in (0, 1).
//' @param hs \code{TRUE}: Hall-Sheather bandwidth; \code{FALSE}: Bofinger.
//' @param kernel \code{"gaussian"} (the default; the kernel of
//'   \code{quantreg::summary.rq(se = "ker")}, Koenker 2005) or \code{"uniform"}
//'   (Powell 1991; the kernel of Stata's \code{qreg2}, Machado, Parente and
//'   Santos Silva, and of Parente and Santos Silva 2016). Default chosen by the
//'   owner on 2026-12-16 (DECISION-v1.1.0-TODO-294z), with Hall-Sheather and
//'   interpolated points scored tau.
//' @param weights Optional non-negative case weights (as \code{rq(weights = )}).
//' @param alpha Level in the Hall-Sheather bandwidth (quantreg default 0.05).
//' @param zero_tol Weighted residuals at or below this in absolute value count as zero.
//' @return A list; \code{available = FALSE} with a \code{reason} when the pieces cannot be formed.
//' @keywords internal
//' @noRd
// [[Rcpp::export]]
List quantile_regr_sandwich_parts_cpp(const Eigen::Map<Eigen::MatrixXd> X,
                                      const Eigen::Map<Eigen::VectorXd> y,
                                      const Eigen::Map<Eigen::VectorXd> beta,
                                      double tau,
                                      bool hs = true,
                                      std::string kernel = "gaussian",
                                      Rcpp::Nullable<Rcpp::NumericVector> weights = R_NilValue,
                                      double alpha = 0.05,
                                      double zero_tol = 1.4901161193847656e-08) {
	edi_quantile_sandwich::Kernel k;
	if (kernel == "gaussian") {
		k = edi_quantile_sandwich::Kernel::gaussian;
	} else if (kernel == "uniform") {
		k = edi_quantile_sandwich::Kernel::uniform;
	} else {
		Rcpp::stop("kernel must be \"gaussian\" or \"uniform\".");
	}
	if (!(alpha > 0.0 && alpha < 1.0)) Rcpp::stop("alpha must be in (0, 1).");
	if (!(zero_tol >= 0.0) || !std::isfinite(zero_tol)) Rcpp::stop("zero_tol must be finite and non-negative.");
	Eigen::VectorXd w;
	if (weights.isNotNull()) w = Rcpp::as<Eigen::VectorXd>(weights.get());
	const Eigen::MatrixXd Xm = X;
	const Eigen::VectorXd ym = y;
	const Eigen::VectorXd bm = beta;
	const edi_quantile_sandwich::QuantileSandwichParts r =
		edi_quantile_sandwich::compute_quantile_sandwich_parts(Xm, ym, bm, tau, hs, k, w, alpha, zero_tol);
	List out = List::create(
		Named("available") = r.available,
		Named("reason") = r.available ? Rcpp::CharacterVector::create(NA_STRING) : Rcpp::CharacterVector::create(r.reason),
		Named("tau") = tau,
		Named("hs") = hs,
		Named("kernel") = kernel,
		Named("weighted") = w.size() > 0,
		Named("bandwidth_tau") = r.bandwidth_tau,
		Named("bandwidth") = r.bandwidth,
		Named("scale") = r.scale,
		Named("n_zero_resid") = r.n_zero_resid
	);
	if (r.residuals.size() > 0) out["residuals"] = Rcpp::wrap(r.residuals);
	if (r.scores.size() > 0) out["scores"] = Rcpp::wrap(r.scores);
	if (r.density.size() > 0) out["density"] = Rcpp::wrap(r.density);
	if (r.information.size() > 0) out["information"] = Rcpp::wrap(r.information);
	if (r.bread.size() > 0) out["bread"] = Rcpp::wrap(r.bread);
	if (r.meat_iid.size() > 0) out["meat_iid"] = Rcpp::wrap(r.meat_iid);
	if (r.vcov_ker.size() > 0) out["vcov_ker"] = Rcpp::wrap(r.vcov_ker);
	return out;
}
