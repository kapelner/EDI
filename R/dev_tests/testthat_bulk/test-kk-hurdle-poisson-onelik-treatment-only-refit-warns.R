library(testthat)
library(EDI)

# v1.0.7-TODO-185: when the covariate-adjusted fit of InferenceCountKKHurdlePoissonOneLik fails, the class
# refits with the treatment only. It did so silently, or with a warning that named only the aliased covariates.

make_design <- function(n = 60L, aliased = FALSE) {
	set.seed(18510)
	X <- data.frame(x1 = rnorm(n), x2 = rnorm(n))
	y <- rpois(n, exp(0.6 + 0.3 * X$x1))
	if (aliased) X$x3 <- as.numeric(y == 0) * rnorm(n)
	des <- DesignFixedBinaryMatch$new(n = n, response_type = "count", seed = 3L, verbose = FALSE)
	des$add_all_subjects_to_experiment(X)
	des$assign_w_to_all_subjects()
	des$add_all_subject_responses(as.numeric(y))
	des
}
new_inf <- function(des, fail_adjusted) {
	inf <- InferenceCountKKHurdlePoissonOneLik$new(des, model_formula = ~., verbose = FALSE)
	p <- inf$.__enclos_env__$private
	if (fail_adjusted) {
		real <- p$fit_combined_hurdle
		unlockBinding("fit_combined_hurdle", p)
		p$fit_combined_hurdle <- function(dat, ...) if (dat$j_treat < length(real(dat, ...)$b)) NULL else real(dat, ...)
	}
	inf
}
catch_drop <- function(expr) {
	seen <- list()
	withCallingHandlers(expr, edi_covariate_dropped_warning = function(w) {
		seen[[length(seen) + 1L]] <<- w
		invokeRestart("muffleWarning")
	})
	seen
}

test_that("the treatment-only refit warns once and names every covariate left out", {
	for (aliased in c(FALSE, TRUE)) {
		des <- make_design(aliased = aliased)
		inf <- new_inf(des, TRUE)
		seen <- catch_drop({ est <- as.numeric(inf$compute_estimate()); inf$compute_estimate() })
		expect_length(seen, 1L)
		expect_identical(seen[[1L]]$reason, "treatment_only_fallback")
		expect_setequal(seen[[1L]]$dropped, if (aliased) c("x1", "x2", "x3") else c("x1", "x2"))
		univ <- InferenceCountKKHurdlePoissonOneLik$new(des, model_formula = ~1, verbose = FALSE)
		expect_equal(est, as.numeric(univ$compute_estimate()), tolerance = 1e-6)
	}
})

test_that("without that refit only the aliased covariates are reported", {
	expect_length(catch_drop(new_inf(make_design(), FALSE)$compute_estimate()), 0L)
	seen <- catch_drop(new_inf(make_design(aliased = TRUE), FALSE)$compute_estimate())
	expect_length(seen, 1L)
	expect_identical(seen[[1L]]$reason, "aliased_on_positive_rows")
	expect_identical(seen[[1L]]$dropped, "x3")
})
