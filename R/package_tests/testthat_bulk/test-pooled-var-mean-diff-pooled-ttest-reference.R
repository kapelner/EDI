library(testthat)
library(EDI)
# edi_wald(se = "class_default") pins the class's own Wald SE here: since hc_sandwich_standard_errors_all_classes.md TODO-10 the default
# edi_wald() is the ruled robust type (HC2 / CR2) on the tier-1 / tier-2 classes (DECISION-v1.1.0-TODO-294).

# InferenceAllSimpleMeanDiffPooledVar's compute_asymp_confidence_interval()/
# compute_asymp_two_sided_pval() implement the classical pooled-equal-variance
# Student's t-test (distinct from InferenceAllSimpleAverageDiff's Welch
# unequal-variance version, already covered elsewhere), but existing coverage
# (migration-golden/baseline tests) only checks legacy-vs-migrated equivalence
# and finiteness, never an independent statistical reference. This file
# verifies the full pooled-t formula against stats::t.test(var.equal = TRUE).

make_pooled_design <- function(n, seed) {
	set.seed(seed)
	des <- DesignSeqOneByOneBernoulli$new(n = n, response_type = "continuous")
	for (i in seq_len(n)) {
		des$add_one_subject_to_experiment_and_assign(data.frame(x1 = rnorm(1)))
	}
	des$add_all_subject_responses(rnorm(n))
	des
}

test_that("Pooled-variance mean-difference estimate, CI and p-value match an independent t.test(var.equal=TRUE) reference", {
	for (seed in c(5, 21, 88)) {
		des <- make_pooled_design(40L, seed)
		inf <- InferenceAllSimpleMeanDiffPooledVar$new(des, verbose = FALSE)
		w <- des$get_w()
		y <- des$get_y()
		ref <- stats::t.test(y[w == 1], y[w == 0], var.equal = TRUE)

		expect_equal(inf$compute_estimate(), unname(ref$estimate[["mean of x"]] - ref$estimate[["mean of y"]]), tolerance = 1e-10)
		expect_equal(edi_result_strip(inf$compute_pval(procedure = edi_wald(se = "class_default"))), ref$p.value, tolerance = 1e-10)
		ci_pkg <- edi_result_strip(inf$compute_ci(alpha = 0.05, procedure = edi_wald(se = "class_default")))
		expect_equal(unname(ci_pkg), as.numeric(ref$conf.int), tolerance = 1e-10)

		for (delta in c(-0.3, 0.4)) {
			t_ref <- stats::t.test(y[w == 1], y[w == 0], var.equal = TRUE, mu = delta)
			expect_equal(edi_result_strip(inf$compute_pval(delta = delta, procedure = edi_wald(se = "class_default"))), t_ref$p.value, tolerance = 1e-10)
		}
	}
})

test_that("Pooled-variance mean-difference CI/p-value are unavailable with fewer than 2 observations in an arm", {
	des <- DesignSeqOneByOneBernoulli$new(n = 6L, response_type = "continuous")
	set.seed(1)
	for (i in seq_len(6L)) {
		des$add_one_subject_to_experiment_and_assign(data.frame(x1 = rnorm(1)))
	}
	des$overwrite_all_subject_assignments(c(1, 0, 0, 0, 0, 0))
	des$add_all_subject_responses(rnorm(6L))
	inf <- InferenceAllSimpleMeanDiffPooledVar$new(des, verbose = FALSE)
	expect_true(all(is.na(inf$compute_ci(procedure = edi_wald(se = "class_default")))))
	expect_true(is.na(inf$compute_pval(procedure = edi_wald(se = "class_default"))))
})

# v1.0.6-TODO-180 (docs-scenarios fixed-designs F1): after a randomization p-value the asymptotic
# p-value and CI came back NA, because the randomization path cached beta_hat_T without the per-arm
# responses that the pooled-t components read.
test_that("Pooled-variance asymptotic p-value and CI do not depend on which procedure ran first", {
	set.seed(1)
	n = 20
	X = data.frame(x1 = rnorm(n), x2 = rnorm(n))
	y = X$x1 + rnorm(n)
	des = DesignFixediBCRD$new(response_type = "continuous", n = n, seed = 1, verbose = FALSE)
	des$add_all_subjects_to_experiment(X)
	des$assign_w_to_all_subjects()
	des$add_all_subject_responses(y)
	w = des$get_w()
	ref = stats::t.test(y[w == 1], y[w == 0], var.equal = TRUE)
	fresh = InferenceAllSimpleMeanDiffPooledVar$new(des, verbose = FALSE)
	p0 = edi_result_strip(fresh$compute_pval(procedure = edi_wald(se = "class_default")))
	ci0 = edi_result_strip(fresh$compute_ci(procedure = edi_wald(se = "class_default")))
	expect_equal(p0, ref$p.value, tolerance = 1e-10)
	expect_equal(unname(ci0), as.numeric(ref$conf.int), tolerance = 1e-10)
	before = list(
		rand_pval = function(inf) edi_result_strip(inf$compute_pval(procedure = edi_randomization(r = 101), control = edi_control(show_progress = FALSE))),
		rand_ci = function(inf) edi_result_strip(inf$compute_ci(procedure = edi_randomization(r = 101), control = edi_control(show_progress = FALSE))),
		bootstrap = function(inf) edi_result_strip(inf$compute_ci(procedure = edi_bootstrap(B = 51), control = edi_control(show_progress = FALSE)))
	)
	for (nm in names(before)) {
		inf = InferenceAllSimpleMeanDiffPooledVar$new(des, verbose = FALSE)
		inf$set_seed(3)
		suppressWarnings(before[[nm]](inf))
		expect_equal(edi_result_strip(inf$compute_pval(procedure = edi_wald(se = "class_default"))), p0, tolerance = 1e-10, info = nm)
		expect_equal(edi_result_strip(inf$compute_ci(procedure = edi_wald(se = "class_default"))), ci0, tolerance = 1e-10, info = nm)
		# and the reverse order: asymptotic first, then the resampling procedure, then asymptotic again
		inf2 = InferenceAllSimpleMeanDiffPooledVar$new(des, verbose = FALSE)
		inf2$set_seed(3)
		expect_equal(edi_result_strip(inf2$compute_pval(procedure = edi_wald(se = "class_default"))), p0, tolerance = 1e-10, info = nm)
		suppressWarnings(before[[nm]](inf2))
		expect_equal(edi_result_strip(inf2$compute_pval(procedure = edi_wald(se = "class_default"))), p0, tolerance = 1e-10, info = nm)
		expect_equal(edi_result_strip(inf2$compute_ci(procedure = edi_wald(se = "class_default"))), ci0, tolerance = 1e-10, info = nm)
	}
})
