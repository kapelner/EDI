# Proportion-response sanitizer shared by the proportion inference classes.

.sanitize_proportion_response = function(y, interior = FALSE){
	if (should_run_asserts()) {
		assertNumeric(y, any.missing = FALSE, finite = TRUE)
	}
	y = as.numeric(y)
	if (length(y) == 0L) return(y)
	if (isTRUE(interior)) {
		eps = .Machine$double.eps
		return(pmin(1 - eps, pmax(eps, y)))
	}
	pmin(1, pmax(0, y))
}

# v1.0.7-TODO-151: said once, when a quantile-regression object for a proportion response is built. The logit of an
# exact 0 or 1 is infinite, so the fit uses the clamp of logit() / .sanitize_proportion_response() instead. Changes no
# result; what the classes should do with such responses is DECISION-v1.0.6-TODO-367. `y` is the recorded response,
# before any clamp.
.warn_quantile_logit_exact_zero_one = function(y, tau, alternatives){
	n_zero = sum(y == 0, na.rm = TRUE)
	n_one = sum(y == 1, na.rm = TRUE)
	if (n_zero + n_one == 0L) return(invisible(FALSE))
	warning(sprintf(paste0("Quantile regression on the logit scale found %d exact 0 and %d exact 1 responses, whose ",
		"log-odds are infinite; they enter the fit as about -36 and +36. If the tau = %s quantile lies at or near them, ",
		"the estimate, standard error, p-value and interval depend on those stand-in values. ",
		"Consider %s, which fit exact 0 and 1 responses as they are (for a different treatment effect)."),
		n_zero, n_one, format(tau), alternatives), call. = FALSE)
	invisible(TRUE)
}
