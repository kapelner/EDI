#' @return A named numeric vector of length 2, the lower and upper bounds of the
#'   \eqn{1 - \alpha} confidence interval for the treatment effect on this class's
#'   estimand scale (names are the percentiles, e.g. \code{"2.5\%"} and \code{"97.5\%"}).
#'   The bounds are \code{NA} when the standard error cannot be computed; they keep the
#'   same names then. Names round \code{100 * alpha / 2} to 4 significant digits (e.g.
#'   \code{"1.667\%"} and \code{"98.333\%"} at \code{alpha = 0.1 / 3}); \code{ci[1]} and
#'   \code{ci[2]} work at any \code{alpha}.
