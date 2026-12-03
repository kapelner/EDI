#' @description Compute the KK Wilcoxon compound two-sided p-value testing
#'   \eqn{H_0: \beta_T = \code{delta}}, from the same asymptotically-normal
#'   compound estimate/variance (\eqn{z = (\hat\beta_T -
#'   \code{delta})/\widehat{\mathrm{SE}}(\hat\beta_T)}) that
#'   \code{$compute_asymp_confidence_interval()} inverts to form its
#'   interval — see that method's documentation, and
#'   \code{$compute_estimate()}, for the compound Hodges-Lehmann estimator's
#'   full formula. Any finite \code{delta} is tested (the same Wald statistic the
#'   interval inverts). See related
#'   simple Wilcoxon behavior in
#'   \code{\link[EDI:InferenceAllSimpleWilcox]{InferenceAllSimpleWilcox}}.
#' @param delta The null difference to test against. For any
#'   treatment effect at all this is set to zero (the default).
