# v1.2.0-TODO-282: the Turnbull NPMLE (KMDiff / RestrictedMeanDiff under left-/interval-
# censoring) and the interval-censored score tests (LogRank / GehanWilcox) run on native
# routines ported from the 'interval' package (turnbull_npmle_cpp(), ictest_two_sample_cpp()).
# An installed EDI built before that port lacks them, so tests that reach those fits skip on
# the missing native routine -- probed by calling it on a tiny input -- not on the R wrapper.
turnbull_native_available = function() {
	E = asNamespace("EDI")
	f = tryCatch(get("turnbull_npmle_cpp", envir = E), error = function(e) NULL)
	g = tryCatch(get("ictest_two_sample_cpp", envir = E), error = function(e) NULL)
	if (!is.function(f) || !is.function(g)) return(FALSE)
	tryCatch({
		f(c(0, 1), c(1, 2), numeric(0))
		g(c(0, 1, 0.5), c(1, 2, 3), c(0L, 1L, 0L), "logrank1")
		TRUE
	}, error = function(e) FALSE)
}
skip_if_no_turnbull_native = function() {
	testthat::skip_if_not(turnbull_native_available(),
		"installed EDI lacks the native Turnbull NPMLE / interval-censored score test; rebuild EDI")
}
