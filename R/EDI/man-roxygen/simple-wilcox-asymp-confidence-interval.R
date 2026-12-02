#' @description Returns the Hodges-Lehmann confidence interval directly from
#'   \code{stats::wilcox.test(yT, yC, conf.int = TRUE, exact = FALSE,
#'   conf.level = 1 - alpha)} — the standard nonparametric interval
#'   associated with the Wilcoxon rank-sum test, based on inverting the
#'   rank-sum test statistic rather than a Wald normal-approximation
#'   interval around \code{$compute_estimate()}'s point estimate (though the
#'   two coincide asymptotically). On tied responses (ordinal, count, rounded
#'   data) the rank-sum statistic is a step function of the shift with large
#'   jumps on the lattice, and \code{stats::wilcox.test()}'s \code{uniroot()}
#'   search lands a hair on either side of them; there the class inverts the
#'   step function exactly, so the bounds are pairwise differences
#'   \eqn{y_{T,i} - y_{C,j}} and always bracket the Hodges-Lehmann estimate
#'   (v1.0.7-TODO-218). Untied responses get \code{stats::wilcox.test()}'s
#'   interval unchanged.
#' @param alpha Significance level. Default 0.05.
