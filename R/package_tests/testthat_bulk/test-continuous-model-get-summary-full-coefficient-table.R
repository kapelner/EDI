# v1.0.7-TODO-86: get_summary() on the model-based continuous classes prints the
# full coefficient table (intercept, treatment, every covariate), not only the
# treatment row. OLS must match summary(lm()), robust regression summary(MASS::rlm())
# and quantile regression summary(quantreg::rq(se = "nid")).

summary_full_table_design = function(n = 60L, seed = 20261127L){
	old_seed = if (exists(".Random.seed", envir = globalenv())) get(".Random.seed", envir = globalenv()) else NULL
	on.exit(if (!is.null(old_seed)) assign(".Random.seed", old_seed, envir = globalenv()), add = TRUE)
	set.seed(seed)
	X = data.frame(x1 = rnorm(n), x2 = rnorm(n))
	des = DesignFixedBernoulli$new(n = n, response_type = "continuous", verbose = FALSE)
	des$add_all_subjects_to_experiment(X)
	des$assign_w_to_all_subjects()
	des$add_all_subject_responses(1 + 0.5 * des$get_w() + X$x1 - 0.5 * X$x2 + rnorm(n))
	des
}

summary_full_table_reference_data = function(des){
	X = des$get_X()
	data.frame(y = des$get_y(), treatment = des$get_w(), x1 = X[, "x1"], x2 = X[, "x2"])
}

quiet_summary = function(inf){
	tab = NULL
	invisible(utils::capture.output(tab <- suppressWarnings(inf$get_summary())))
	tab
}

test_that("InferenceContinOLS get_summary() shows every coefficient and matches summary(lm())", {
	des = summary_full_table_design()
	dat = summary_full_table_reference_data(des)
	ref = summary(stats::lm(y ~ treatment + x1 + x2, data = dat))$coefficients
	for (harden in c(TRUE, FALSE)) {
		inf = InferenceContinOLS$new(des, harden = harden)
		inf$compute_estimate()
		tab = quiet_summary(inf)
		expect_identical(rownames(tab), c("(Intercept)", "treatment", "x1", "x2"), info = paste("harden", harden))
		expect_equal(unname(tab), unname(ref), tolerance = 1e-8, info = paste("harden", harden))
		expect_equal(unname(tab["treatment", 2]), inf$.__enclos_env__$private$cached_values$s_beta_hat_T, tolerance = 1e-12)
	}
})

test_that("InferenceContinOLS get_summary() with no covariates shows intercept and treatment", {
	des = summary_full_table_design()
	inf = InferenceContinOLS$new(des, model_formula = ~ 1)
	tab = quiet_summary(inf)
	dat = summary_full_table_reference_data(des)
	ref = summary(stats::lm(y ~ treatment, data = dat))$coefficients
	expect_identical(rownames(tab), c("(Intercept)", "treatment"))
	expect_equal(unname(tab), unname(ref), tolerance = 1e-8)
})

test_that("InferenceContinLin get_summary() rows are named", {
	des = summary_full_table_design()
	tab = quiet_summary(InferenceContinLin$new(des))
	expect_identical(rownames(tab), c("(Intercept)", "treatment", "x1", "x2", "treatment:x1", "treatment:x2"))
})

test_that("InferenceContinRobustRegr get_summary() shows every coefficient and matches summary(MASS::rlm())", {
	skip_if_not_installed("MASS")
	des = summary_full_table_design()
	dat = summary_full_table_reference_data(des)
	Xm = cbind("(Intercept)" = 1, treatment = dat$treatment, x1 = dat$x1, x2 = dat$x2)
	# The C++ MM backend uses its own S-estimator start, so its MM coefficients are
	# not MASS's; compare it to MASS under method = "M" only.
	cases = list(list(use_rcpp = TRUE, method = "M"), list(use_rcpp = FALSE, method = "M"), list(use_rcpp = FALSE, method = "MM"))
	for (cs in cases) {
		info = paste("use_rcpp", cs$use_rcpp, "method", cs$method)
		inf = InferenceContinRobustRegr$new(des, use_rcpp = cs$use_rcpp, method = cs$method)
		inf$compute_pval(procedure = edi_wald())
		tab = quiet_summary(inf)
		expect_identical(rownames(tab), c("(Intercept)", "treatment", "x1", "x2"), info = info)
		ref = summary(MASS::rlm(x = Xm, y = dat$y, method = cs$method))$coefficients
		expect_equal(unname(tab[, 1]), unname(ref[, 1]), tolerance = 1e-4, info = info)
		expect_equal(unname(tab[, 2]), unname(ref[, 2]), tolerance = 1e-4, info = info)
		expect_equal(unname(tab["treatment", 2]), inf$.__enclos_env__$private$cached_values$s_beta_hat_T, tolerance = 1e-10, info = info)
	}
})

test_that("InferenceContinQuantileRegr get_summary() shows a standard error for every coefficient", {
	skip_if_not_installed("quantreg")
	des = summary_full_table_design()
	inf = InferenceContinQuantileRegr$new(des)
	inf$compute_pval(procedure = edi_wald())
	tab = quiet_summary(inf)
	expect_identical(rownames(tab), c("(Intercept)", "treatment", "x1", "x2"))
	expect_true(all(is.finite(tab[, 2]) & tab[, 2] > 0))
	expect_equal(unname(tab["treatment", 2]), inf$.__enclos_env__$private$cached_values$s_beta_hat_T, tolerance = 1e-12)
})
