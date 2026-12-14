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
