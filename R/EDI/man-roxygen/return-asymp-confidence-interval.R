#' @return A named numeric vector of length 2, the lower and upper bounds of the
#'   \eqn{1 - \alpha} confidence interval for the treatment effect on this class's
#'   estimand scale (names are the percentiles, e.g. \code{"2.5\%"} and \code{"97.5\%"}).
#'   The bounds are \code{NA} when the standard error cannot be computed.
