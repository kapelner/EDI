# v1.1.0-TODO-302: on a response with one value (e.g. an incidence outcome with no events, which the calibration
# stress study hit at KK14, n = 30) the C++ GEE fit fails to converge, as it should, and the estimate is NA. The
# geepack engine whose solver could loop forever on such data was removed (DECISION-v1.1.0-TODO-302 / -321).

library(testthat)
library(EDI)

kk_gee_constant_response_design = function(response_type, y_value, n = 20L) {
	set.seed(302L)
	des = DesignSeqOneByOneKK14$new(n = n, response_type = response_type, verbose = FALSE)
	for (i in seq_len(n)) {
		des$add_one_subject_to_experiment_and_assign(data.frame(x1 = rnorm(1), x2 = rnorm(1)))
	}
	des$add_all_subject_responses(rep(y_value, n))
	des
}

test_that("KK GEE returns NA, without hanging, when the response has a single value", {
	# Incidence with no events / all events: the C++ fit fails, so the estimate is NA.
	for (y in c(0, 1)) {
		inf = InferenceIncidKKGEE$new(kk_gee_constant_response_design("incidence", y), verbose = FALSE)
		expect_true(is.na(suppressWarnings(inf$compute_estimate())), info = sprintf("incidence, y = %g", y))
	}
	# All-zero counts: whatever the C++ fit returns (today it converges to a treatment coefficient of ~0, a
	# separate question noted in v1.1.0-TODO-302), it returns.
	inf = InferenceCountPoissonKKGEE$new(kk_gee_constant_response_design("count", 0), verbose = FALSE)
	expect_no_error(suppressWarnings(inf$compute_estimate()))
})
