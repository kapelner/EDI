# v1.1.0-TODO-272, DECISION-v1.1.0-TODO-272d (b′); unified verbs of v1.1.0-TODO-299: a missing, zero or
# non-finite standard error gives an NA edi_result whose attr(, "nonestimable_reason") says why, never an
# error, on every Wald-type path behind compute_se() / compute_pval() / compute_ci(). Argument checks and
# refusals still raise.

missing_se_ols_class = function(forced_se) {
	R6::R6Class("InferenceContinOLSForcedSE", inherit = InferenceContinOLS, lock_objects = FALSE,
		public = list(
			compute_estimate = function(estimate_only = FALSE) {
				est = super$compute_estimate(estimate_only = estimate_only)
				private$cached_values$s_beta_hat_T = forced_se
				est
			}
		))
}

missing_se_design = function(seed = 7L, n = 40L, response_type = "continuous") {
	set.seed(seed)
	des = DesignFixedBernoulli$new(n = n, response_type = response_type, verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x1 = rnorm(n)))
	des$assign_w_to_all_subjects()
	y = if (identical(response_type, "incidence")) rbinom(n, 1, 0.4) else 1 + des$get_w() + rnorm(n)
	des$add_all_subject_responses(y)
	des
}

missing_se_fixture = function(forced_se) {
	inf = missing_se_ols_class(forced_se)$new(missing_se_design(), verbose = FALSE)
	inf$num_cores = 1L
	inf
}

quietly_na = function(expr) suppressWarnings(expr, classes = "edi_procedure_na_warning")

expect_na_with_reason = function(res, pattern, n = 1L) {
	expect_s3_class(res, "edi_result")
	expect_length(as.numeric(res), n)
	expect_true(all(is.na(as.numeric(res))))
	reason = attr(res, "nonestimable_reason", exact = TRUE)
	expect_true(is.character(reason) && length(reason) == 1L)
	expect_match(reason, pattern)
}

# the class's own SE (forced by the fixture): edi_wald(se = "class_default"); the default edi_wald() is HC2 since
# hc_sandwich_standard_errors_all_classes.md TODO-10
test_that("a zero class SE gives NA with \"standard error is zero\" for compute_se, compute_pval and compute_ci", {
	inf = missing_se_fixture(0)
	expect_na_with_reason(quietly_na(inf$compute_se(procedure = edi_wald(se = "class_default"))), "^standard error is zero")
	expect_na_with_reason(quietly_na(inf$compute_pval(procedure = edi_wald(se = "class_default"))), "^standard error is zero")
	expect_na_with_reason(quietly_na(inf$compute_ci(procedure = edi_wald(se = "class_default"))), "^standard error is zero", n = 2L)
	# the default (HC2 on this OLS subclass since hc_sandwich_standard_errors_all_classes.md TODO-10) does not use the
	# class's own SE, so the forced zero does not reach it
	expect_true(all(is.finite(as.numeric(quietly_na(inf$compute_ci())))))
})

test_that("a non-finite class SE gives NA with \"standard error is not finite\"", {
	inf = missing_se_fixture(Inf)
	expect_na_with_reason(quietly_na(inf$compute_se(procedure = edi_wald(se = "class_default"))), "^standard error is not finite")
	expect_na_with_reason(quietly_na(inf$compute_pval(procedure = edi_wald(se = "class_default"))), "^standard error is not finite")
	expect_na_with_reason(quietly_na(inf$compute_ci(procedure = edi_wald(se = "class_default"), alpha = 0.1)), "^standard error is not finite", n = 2L)
})

test_that("a missing class SE gives NA with \"standard error is unavailable\", not the get_standard_error() error", {
	inf = missing_se_fixture(NA_real_)
	expect_na_with_reason(quietly_na(inf$compute_se(procedure = edi_wald(se = "class_default"))), "^standard error is unavailable")
	expect_na_with_reason(quietly_na(inf$compute_pval(procedure = edi_wald(se = "class_default"))), "^standard error is unavailable")
	expect_na_with_reason(quietly_na(inf$compute_ci(procedure = edi_wald(se = "class_default"))), "^standard error is unavailable", n = 2L)
	# a one-sided Wald p-value too
	expect_na_with_reason(quietly_na(inf$compute_pval(procedure = edi_wald(se = "class_default"), alternative = "greater")), "^standard error is unavailable")
	# the estimate itself is unaffected
	expect_true(is.finite(as.numeric(inf$compute_estimate(estimate_type = "raw"))))
})

test_that("a usable SE leaves the result and its reason untouched", {
	inf = InferenceContinOLS$new(missing_se_design(), verbose = FALSE)
	inf$num_cores = 1L
	for (res in list(inf$compute_se(procedure = edi_wald(se = "class_default")), inf$compute_pval(procedure = edi_wald(se = "class_default")), inf$compute_ci(procedure = edi_wald(se = "class_default")))) {
		expect_true(all(is.finite(as.numeric(res))))
		expect_null(attr(res, "nonestimable_reason", exact = TRUE))
	}
})

test_that("a class with no Wald standard error at all is refused by the validator, not NA (DECISION-v1.1.0-TODO-299al)", {
	# The NA-with-reason rule is for an SE that is missing on these data; a class that never has one
	# (asymptotic_inference without wald, DECISION-v1.1.0-TODO-299am: InferenceIncidNewcombeRiskDiff) refuses edi_wald() up front.
	# test-newcombe-edi-wald-refused-names-native-test.R has the full contract.
	des = missing_se_design(seed = 3L, response_type = "incidence")
	inf = InferenceIncidNewcombeRiskDiff$new(des, verbose = FALSE)
	inf$num_cores = 1L
	for (verb in c("pval", "ci", "se")) {
		err = tryCatch(inf[[paste0("compute_", verb)]](procedure = edi_wald()), error = function(e) e)
		expect_s3_class(err, "edi_unsupported_procedure")
		expect_identical(err$reason, "wald_no_standard_error_use_native")
	}
	# its own (score-type) asymptotic interval is unaffected
	ci = inf$compute_ci(procedure = edi_asymp(test = "native"))
	expect_true(all(is.finite(as.numeric(ci))))
})

test_that("the jackknife SE follows the same rule (edi_wald(se = edi_jackknife()) and edi_jackknife())", {
	set.seed(1)
	n = 40L
	des = DesignFixedBernoulli$new(n = n, response_type = "continuous", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x1 = rnorm(n)))
	des$assign_w_to_all_subjects()
	des$add_all_subject_responses(ifelse(des$get_w() == 1, 2, 1))
	inf = InferenceContinOLS$new(des, verbose = FALSE)
	inf$num_cores = 1L
	expect_na_with_reason(quietly_na(inf$compute_se(procedure = edi_jackknife())), "^standard error is")
	expect_na_with_reason(quietly_na(inf$compute_ci(procedure = edi_wald(se = edi_jackknife()))), "^standard error is", n = 2L)
	expect_na_with_reason(quietly_na(inf$compute_pval(procedure = edi_wald(se = edi_jackknife()))), "^standard error is")
})

test_that("argument errors and refusals still raise on a missing SE", {
	inf = missing_se_fixture(NA_real_)
	expect_error(inf$compute_pval(procedure = edi_wald(), delta = "a"), class = "edi_invalid_argument")
	expect_error(inf$compute_ci(procedure = edi_wald(), alpha = 2), class = "edi_invalid_argument")
	expect_error(inf$compute_se(procedure = edi_asymp()))
})
