# Native AFT helper for the KK21 / KK21stepwise survival covariate weights, and a lean summary.glm() replacement.

# Wald |z| of the first covariate of an exact/right-censored location-scale AFT fit
# (dist = "weibull", "lognormal" or "loglogistic"), for the per-covariate survival
# weights of DesignSeqOneByOneKK21 / DesignSeqOneByOneKK21stepwise. The fit is EDI's
# native kernel fast_location_scale_aft_regression_cpp() (survival::survreg's
# parameterization, vcov = inverse observed information). The design is screened as
# the survreg-based helper it replaced did: drop_highly_correlated_cols(), then
# edi_reduce_preserve_cols() with the intercept implicit, then an intercept column is
# prepended. The weight is |coef / SE| of the design's second parameter, the [2, 3]
# entry of survreg's summary table (when the covariate was screened out that is the
# log(scale) entry; such a covariate is constant, so its weight has no effect on the
# matching distance). Returns NULL for a failed fit (no event, no more rows than location
# parameters, kernel error, no convergence,
# non-finite estimates or a NaN in the coefficient table), which the callers treat
# as the old helper's NULL fit / NaN summary table.
kk21_aft_first_covariate_abs_z = function(y, dead, cov_matrix_or_vector, dist){
	X_mat = as.matrix(cov_matrix_or_vector)
	X_mat = drop_highly_correlated_cols(X_mat)$M
	X_mat = edi_reduce_preserve_cols(X_mat, implicit_intercept = TRUE)$X
	# No event (no finite MLE) or no more rows than location parameters: no fit (survreg errored here).
	if (!any(as.numeric(dead) > 0.5) || length(y) <= ncol(X_mat) + 1L){
		return(NULL)
	}
	fit = tryCatch(
		fast_location_scale_aft_regression_cpp(cbind(1, X_mat), as.numeric(y), as.numeric(dead), dist = dist),
		error = function(e) NULL
	)
	if (is.null(fit) || !isTRUE(fit$converged) || !all(is.finite(fit$params))){
		return(NULL)
	}
	se = suppressWarnings(sqrt(diag(as.matrix(fit$vcov))))
	z = fit$params / se
	if (any(is.nan(c(fit$params, se, z)))){
		return(NULL)
	}
	abs(z[2L])
}

#' Lean GLM Summary (Skips Deviance Residual Quantiles)
#'
#' A drop-in replacement for \code{\link[stats]{summary.glm}} that produces the
#' identical coefficient table, dispersion estimate, and (optionally)
#' correlation matrix, but \strong{omits the five-number summary of the
#' deviance residuals} (\code{summary(object$deviance.resid)}) that
#' \code{summary.glm()} always computes and stores in its \code{deviance.resid}
#' component. That residual summary is cheap for a single fit but adds up when
#' summarizing thousands of GLM fits in a resampling loop (e.g. bootstrap or
#' randomization replicates elsewhere in this package), so this function skips
#' it entirely; the returned object's \code{deviance.resid} component is simply
#' absent rather than populated, which will matter to code that calls
#' \code{print.summary.glm()} on the result or otherwise inspects that field.
#' Every other computation — dispersion estimation (Pearson \eqn{X^2/\mathrm{df}}
#' for Gaussian/Gamma/inverse-Gaussian families, fixed at 1 for
#' Poisson/binomial, unless \code{dispersion} is supplied explicitly), the
#' coefficient table (Wald \code{z} tests when dispersion is fixed/known,
#' \code{t} tests with \code{df.residual} degrees of freedom when dispersion is
#' estimated), and the optional \code{correlation}/\code{symbolic.cor} outputs,
#' is identical to \code{\link[stats]{summary.glm}}.
#'
#' @param  object  	A fitted \code{\link[stats]{glm}} object.
#' @param  dispersion  The dispersion parameter for the fitting family; if \code{NULL}
#'   (default), estimated as in \code{\link[stats]{summary.glm}} (fixed at 1 for
#'   \code{poisson}/\code{binomial}, else the Pearson-residual-based moment estimate).
#' @param  correlation  Logical; if \code{TRUE}, the estimated correlation matrix of the
#'   coefficients is returned and printed. Default \code{FALSE}.
#' @param  symbolic.cor  Logical; if \code{TRUE} and \code{correlation = TRUE}, the correlation
#'   matrix is printed in symbolic form (see \code{\link[stats]{symnum}}) rather than as
#'   numbers. Default \code{FALSE}.
#' @param  ...  		Currently unused; present only for signature compatibility with
#'   \code{\link[stats]{summary.glm}}.
#' @return  An object of class \code{c("summary.glm")} with the same components as
#'   \code{\link[stats]{summary.glm}}'s return value \strong{except} \code{deviance.resid},
#'   which is not computed and is absent from the result.
#' @seealso \code{\link[stats]{summary.glm}}, of which this is a residual-summary-skipping variant.
#' @examples
#' fit = glm(rbinom(10, 1, 0.5) ~ rnorm(10), family = binomial)
#' summary_glm_lean(fit)
#' @export
summary_glm_lean = function (object, dispersion = NULL, correlation = FALSE, symbolic.cor = FALSE, ...){
	est.disp <- FALSE
	df.r <- object$df.residual
	if (is.null(dispersion)) {
		fam <- object$family
		dispersion <- if (!is.null(fam$dispersion) && !is.na(fam$dispersion))
					fam$dispersion
				else if (fam$family %in% c("poisson", "binomial"))
					1
				else if (df.r > 0) {
					est.disp <- TRUE
					if (any(object$weights == 0))
						warning("observations with zero weight not used for calculating dispersion")
					sum((object$weights * object$residuals^2)[object$weights >
											0])/df.r
				}
				else {
					est.disp <- TRUE
					NaN
				}
	}
	aliased <- is.na(stats::coef(object))
	p <- object$rank
	if (p > 0) {
		p1 <- 1L:p
		Qr <- object$qr
		coef.p <- object$coefficients[Qr$pivot[p1]]
		covmat.unscaled <- chol2inv(Qr$qr[p1, p1, drop = FALSE])
		dimnames(covmat.unscaled) <- list(names(coef.p), names(coef.p))
		covmat <- dispersion * covmat.unscaled
		var.cf <- diag(covmat)
		s.err <- sqrt(var.cf)
		tvalue <- coef.p/s.err
		dn <- c("Estimate", "Std. Error")
		if (!est.disp) {
			pvalue <- 2 * stats::pnorm(-abs(tvalue))
			coef.table <- cbind(coef.p, s.err, tvalue, pvalue)
			dimnames(coef.table) <- list(names(coef.p), c(dn,
							"z value", "Pr(>|z|)"))
		}
		else if (df.r > 0) {
			pvalue <- 2 * stats::pt(-abs(tvalue), df.r)
			coef.table <- cbind(coef.p, s.err, tvalue, pvalue)
			dimnames(coef.table) <- list(names(coef.p), c(dn,
							"t value", "Pr(>|t|)"))
		}
		else {
			coef.table <- cbind(coef.p, NaN, NaN, NaN)
			dimnames(coef.table) <- list(names(coef.p), c(dn,
							"t value", "Pr(>|t|)"))
		}
		df.f <- NCOL(Qr$qr)
	}
	else {
		coef.table <- matrix( 0L, 4L)
		dimnames(coef.table) <- list(NULL, c("Estimate", "Std. Error",
						"t value", "Pr(>|t|)"))
		covmat.unscaled <- covmat <- matrix( 0L, 0L)
		df.f <- length(aliased)
	}
	keep <- match(c("call", "terms", "family", "deviance", "aic",
					"contrasts", "df.residual", "null.deviance", "df.null",
					"iter", "na.action"), names(object), 0L)
	ans <- c(object[keep], list(
					coefficients = coef.table,
					aliased = aliased,
					dispersion = dispersion,
					df = c(object$rank, df.r, df.f),
					cov.unscaled = covmat.unscaled,
					cov.scaled = covmat
				)
			)
	if (correlation && p > 0) {
		dd <- sqrt(diag(covmat.unscaled))
		ans$correlation <- covmat.unscaled/outer(dd, dd)
		ans$symbolic.cor <- symbolic.cor
	}
	class(ans) <- "summary.glm"
	return(ans)
}

