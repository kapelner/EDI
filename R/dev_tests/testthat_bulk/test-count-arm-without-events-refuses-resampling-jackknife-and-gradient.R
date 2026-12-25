library(testthat)
library(EDI)

# v1.0.7-TODO-290: with no events in one arm the log rate ratio's estimate is only where the fitter stopped (about +-21). Every
# resample keeps that arm empty, so bootstrap, Bayesian-bootstrap and jackknife-Wald p-values, and the gradient test, were below
# 0.05 on every null data set, without a warning.

quiet <- function(expr) suppressMessages(suppressWarnings(expr))
no_progress <- edi_control(show_progress = FALSE)
empty_arm_design <- function(arm = 1L, n = 40L, Design = DesignFixediBCRD, y = NULL) {
	set.seed(3)
	des <- Design$new(n = n, response_type = "count", verbose = FALSE)
	X <- data.frame(x1 = rnorm(n))
	if (inherits(des, "DesignFixed")) {
		des$add_all_subjects_to_experiment(X)
		des$assign_w_to_all_subjects()
	} else for (i in seq_len(n)) des$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
	if (is.null(y)) y <- rpois(n, 0.8)
	if (!is.null(arm)) y[des$get_w() == arm] <- 0
	des$add_all_subject_responses(y)
	des
}
boundary_classes <- c("InferenceCountPoisson", "InferenceCountQuasiPoisson", "InferenceCountRobustPoisson", "InferenceCountNegBin")
refused <- list(
	percentile = edi_bootstrap(B = 21, type = "percentile", seed = 1),
	bayesian = edi_bootstrap(B = 21, type = "percentile", weights = "bayesian", seed = 1),
	subsampling = edi_subsampling(B = 21, seed = 1),
	jackknife_wald = edi_wald(se = edi_jackknife()),
	class_wald = edi_wald(se = "class_default"))

test_that("p-values and intervals that read the boundary value are NA with the reason, in either empty arm", {
	for (cls in boundary_classes) for (arm in 0:1) {
		inf <- get(cls)$new(empty_arm_design(arm), model_formula = ~ 1, verbose = FALSE)
		inf$num_cores <- 1L
		for (name in setdiff(names(refused), if (cls == "InferenceCountNegBin") "jackknife_wald")) {   # NegBin offers no jackknife
			label <- paste(cls, "arm", arm, name)
			expect_warning(p <- inf$compute_pval(procedure = refused[[name]], control = no_progress), "count_arm_without_events")
			expect_true(is.na(as.numeric(p)), info = label)
			expect_identical(attr(p, "nonestimable_reason"), "count_arm_without_events", info = label)
			expect_warning(ci <- inf$compute_ci(procedure = refused[[name]], control = no_progress), "count_arm_without_events")
			expect_true(all(is.na(as.numeric(ci))) && length(ci) == 2L, info = label)
		}
		if (cls != "InferenceCountNegBin") expect_true(is.na(as.numeric(quiet(inf$compute_se(procedure = edi_jackknife())))), info = cls)
		expect_true(all(is.na(as.numeric(quiet(inf$compute_ci(procedure = edi_rand_bootstrap(B = 21, seed = 1), control = no_progress))))))
	}
	for (cls in c("InferenceCountPoisson", "InferenceCountNegBin")) {
		inf <- get(cls)$new(empty_arm_design(1L), model_formula = ~ 1, verbose = FALSE)
		expect_true(is.na(as.numeric(quiet(inf$compute_pval(procedure = edi_asymp(test = "gradient"))))), info = cls)
	}
})

test_that("the p-values computed under the null stay", {
	inf <- InferenceCountPoisson$new(empty_arm_design(1L), model_formula = ~ 1, verbose = FALSE)
	inf$num_cores <- 1L
	for (procedure in list(edi_asymp(test = "lik_ratio"), edi_asymp(test = "score"), edi_randomization(r = 99, seed = 1),
			edi_rand_bootstrap(B = 99, seed = 1))) {
		expect_true(is.finite(as.numeric(quiet(inf$compute_pval(procedure = procedure, control = no_progress)))))
	}
})

test_that("the estimate says once that it is a boundary value, and only then", {
	for (cls in boundary_classes) {
		inf <- get(cls)$new(empty_arm_design(1L), model_formula = ~ 1, verbose = FALSE)
		quiet(inf$compute_pval(procedure = edi_bootstrap(B = 21, type = "percentile", seed = 1), control = no_progress))   # does not use it up
		expect_warning(est <- inf$compute_estimate(), class = "edi_count_arm_without_events_warning")
		expect_lt(as.numeric(est), -15)
		expect_no_warning(inf$compute_estimate(), class = "edi_count_arm_without_events_warning")
		both <- get(cls)$new(empty_arm_design(NULL), model_formula = ~ 1, verbose = FALSE)
		expect_no_warning(both$compute_estimate(), class = "edi_count_arm_without_events_warning")
		p <- quiet(both$compute_pval(procedure = edi_bootstrap(B = 51, type = "percentile", seed = 1), control = no_progress))
		expect_true(is.finite(as.numeric(p)), info = cls)
	}
})

test_that("the matched-pair classes that report the boundary value follow the same rule", {
	des <- empty_arm_design(1L, Design = DesignSeqOneByOneKK14)
	for (cls in c("InferenceCountPoissonKKGEE", "InferenceCountKKCondPoissonOneLik")) {
		inf <- get(cls)$new(des, model_formula = ~ 1, verbose = FALSE)
		inf$num_cores <- 1L
		expect_warning(ci <- suppressWarnings(inf$compute_ci(procedure = edi_wald()), classes = "edi_count_arm_without_events_warning"),
			class = "edi_wald_unavailable_warning")
		expect_true(all(is.na(as.numeric(ci))), info = cls)
		p <- quiet(inf$compute_pval(procedure = edi_bootstrap(B = 21, weights = "bayesian", type = "percentile", seed = 1), control = no_progress))
		expect_true(is.na(as.numeric(p)), info = cls)
		expect_true(is.finite(as.numeric(quiet(inf$compute_pval(procedure = edi_randomization(r = 49, seed = 1), control = no_progress)))), info = cls)
	}
})

test_that("a difference in means is not affected", {
	inf <- InferenceAllSimpleAverageDiff$new(empty_arm_design(1L), verbose = FALSE)
	expect_true(all(is.finite(as.numeric(quiet(inf$compute_ci(procedure = edi_bootstrap(B = 51, type = "percentile", seed = 1), control = no_progress))))))
	expect_no_warning(inf$compute_estimate(), class = "edi_count_arm_without_events_warning")
})
