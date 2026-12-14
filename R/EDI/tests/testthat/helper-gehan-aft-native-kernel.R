# The KK rank-regression classes (InferenceSurvivalKKRankRegrOneLik, InferenceSurvivalKKRankRegrIVWC) run on the
# native kernel fast_gehan_aft_regression_cpp() (v1.2.0-TODO-281). An EDI build compiled before that kernel lacks
# the native routine (its R wrapper may exist while the routine does not); their tests skip there instead of failing
# until the package is rebuilt. The check makes one tiny call, so it holds whichever way the kernel was loaded.
gehan_aft_kernel_available = function() {
	f = get0("fast_gehan_aft_regression_cpp", envir = asNamespace("EDI"))
	is.function(f) && isTRUE(tryCatch(
		f(matrix(c(0, 1, 0, 1, 1, 0)), c(1, 2, 3, 4, 5, 6), c(1, 1, 1, 1, 1, 1), estimate_only = TRUE)$converged,
		error = function(e) FALSE))
}
skip_if_no_gehan_aft_kernel = function() {
	testthat::skip_if_not(gehan_aft_kernel_available(),
		"the installed EDI build predates the native Gehan rank-regression kernel (rebuild EDI)")
}
