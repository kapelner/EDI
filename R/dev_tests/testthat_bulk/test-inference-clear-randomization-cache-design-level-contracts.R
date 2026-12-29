# Untested-code audit, 2026-12-29: covers R/EDI/R/inference_all_abstract.R:869-870
# (clear_randomization_cache; region unt-6c5837ad6e0f).
# Reference: The documented contract of clear_randomization_cache() (roxygen at
# R/EDI/R/inference_all_abstract.R:864-867): it empties the design-level cache shared by every
# inference object on the design, returns self invisibly, and the next randomization p-value redraws
# its permutations (the same ones under the design seed, as documented for set_seed()).
# Verified on commit 7a9736e7064e under pkgload::load_all(compile = FALSE): passed; executed 2 of 2
# target lines (5.9 s).

library(testthat)
library(EDI)

test_that("clear_randomization_cache empties the design-level permutation cache shared across inference objects and returns self invisibly", {
	set.seed(42)
	n = 30L
	X = data.frame(x1 = rnorm(n))
	y0 = rnorm(n) + 0.3
	d = DesignFixediBCRD$new(response_type = "continuous", n = n, seed = 5L, verbose = FALSE)
	d$add_all_subjects_to_experiment(X)
	d$assign_w_to_all_subjects()
	d$add_all_subject_responses(y0 + 0.5 * d$get_w())
	cache = function() d$.__enclos_env__$private$permutations_cache
	ctrl = edi_control(show_progress = FALSE)
	rand_p = function(inf) edi_result_strip(inf$compute_pval(procedure = edi_randomization(r = 99), control = ctrl))

	inf_a = InferenceContinOLS$new(d)
	p1 = rand_p(inf_a)
	expect_true(is.numeric(p1) && length(p1) == 1L && p1 >= 0 && p1 <= 1)
	expect_gt(length(cache()), 0L)

	# documented contract: the cache lives on the design, so clearing it through a
	# different Inference object on the same design empties it for all of them
	inf_b = InferenceContinOLS$new(d)
	vis = withVisible(inf_b$clear_randomization_cache())
	expect_false(vis$visible)
	expect_identical(vis$value, inf_b)
	expect_identical(cache(), list())

	# the next randomization p-value redraws its permutations; seed = "auto" resolves
	# to the design seed, so the redraw gives the same draws and p-value
	inf_c = InferenceContinOLS$new(d)
	p3 = rand_p(inf_c)
	expect_gt(length(cache()), 0L)
	expect_identical(p3, p1)
})
