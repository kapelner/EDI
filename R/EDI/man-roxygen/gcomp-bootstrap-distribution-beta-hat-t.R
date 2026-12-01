#' @description Uses the shared nonparametric bootstrap distribution contract; see
#'   \code{\link[EDI:InferenceNonParamBootstrap]{InferenceNonParamBootstrap}}.
#' @param B  					Number of bootstrap samples.
#' @param show_progress Whether to show a progress bar.
#' @param debug         Whether to return diagnostics.
#' @param bootstrap_type Optional resampling scheme.
#' @param reimpute_missing_vals_each_resample Missing covariate values in the resamples: \code{FALSE}
#'   (default) keeps the design's original imputation in every resample, \code{TRUE} re-runs it per
#'   resample. See \code{InferenceNonParamBootstrap$compute_bootstrap_confidence_interval}.
#' @return When \code{debug = FALSE} (default), a numeric vector of length \code{B} with one bootstrap
#'   estimate of the risk difference per replicate (\code{NA} for a failed replicate). When
#'   \code{debug = TRUE}, a list of the values with per-replicate diagnostics (errors and
#'   warnings).
