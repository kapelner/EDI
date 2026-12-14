library(testthat)
library(EDI)

# v1.1.0 (DECISION-v1.1.0-TODO-321): InferenceCountKKHurdlePoissonIVWC and InferenceCountKKHurdlePoissonOneLik
# fit natively; their glmmTMB engine (use_rcpp = FALSE) and its construction-time glmmTMB guard were removed.
# Construction never needs glmmTMB (only the IVWC class's weighted matched-pair refit still uses it), and
# passing use_rcpp is an unused-argument error.

mk_des <- function(seed, n = 20L) {
	set.seed(seed)
	des <- DesignSeqOneByOneKK14$new(n = n, response_type = "count", verbose = FALSE)
	X <- data.frame(x1 = rnorm(n))
	for (i in seq_len(n)) des$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
	w <- des$get_w()
	des$add_all_subject_responses(rpois(n, exp(0.3 * w)))
	des
}

test_that("construction never needs glmmTMB, even when it is mocked unavailable", {
	des <- mk_des(3L)
	with_mocked_bindings(
		check_package_installed = function(pkg) FALSE,
		.package = "EDI",
		code = {
			expect_silent(InferenceCountKKHurdlePoissonIVWC$new(des, verbose = FALSE))
			expect_silent(InferenceCountKKHurdlePoissonOneLik$new(des, verbose = FALSE))
		}
	)
})

test_that("use_rcpp is no longer an argument", {
	des <- mk_des(4L)
	expect_error(InferenceCountKKHurdlePoissonIVWC$new(des, use_rcpp = FALSE, verbose = FALSE), "unused argument")
	expect_error(InferenceCountKKHurdlePoissonOneLik$new(des, use_rcpp = FALSE, verbose = FALSE), "unused argument")
})
