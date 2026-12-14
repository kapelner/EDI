# v1.2.0-TODO-282: InferenceSurvivalCoxPHRegr fits left-/interval-censored data with
# icsp_ph_fit_cpp(), EDI's C++ port of icenReg::ic_sp(model = "ph"). An installed EDI built
# before that port has no such native routine (its RcppExports lack it), so tests that reach
# the fit skip on the missing native routine -- probed by calling it on a two-row input --
# rather than on the R wrapper, which always exists.
icsp_native_available = function() {
	f = tryCatch(get("icsp_ph_fit_cpp", envir = asNamespace("EDI")), error = function(e) NULL)
	if (!is.function(f)) return(FALSE)
	tryCatch({
		f(c(0, 1), c(1, 2), matrix(c(0, 1), 2, 1), matrix(0L, 0L, 0L), 0L, 0, 1L)
		TRUE
	}, error = function(e) FALSE)
}
skip_if_no_icsp_native = function() {
	testthat::skip_if_not(icsp_native_available(), "installed EDI lacks the native interval-censored Cox fit (icsp_ph_fit_cpp); rebuild EDI")
}
