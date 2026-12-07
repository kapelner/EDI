library(testthat)
library(EDI)

# v1.0.7-TODO-221: InferenceIncidModifiedPoisson and InferencePropFractionalLogit are Wald-only
# (get_supported_testing_types() is "wald") but compose the likelihood-test component. Their
# public compute_score_* / compute_lik_ratio_* / compute_gradient_* methods computed anyway
# (ModifiedPoisson: tests of the Poisson working model with its model-based variance, not the
# sandwich variance the class reports; FractionalLogit: an NA p-value next to a "score" CI equal
# to the Wald one), and InferenceSuite$run_all_inference() reported those rows. Direct calls now
# return NA with an edi_unsupported_procedure warning, and the suite plans no such task.
# v1.1.0-TODO-299: through the verbs; the class registry lists the supported tests.

wald_only_design <- function(response_type, n = 50L, seed = 1L) {
	set.seed(seed)
	des <- DesignFixedBernoulli$new(n = n, response_type = response_type, verbose = FALSE)
	X <- data.frame(x1 = rnorm(n), x2 = rnorm(n))
	des$add_all_subjects_to_experiment(X)
	des$assign_w_to_all_subjects()
	w <- des$get_w()
	y <- if (identical(response_type, "incidence")) rbinom(n, 1, plogis(-0.3 + 0.6 * w + 0.4 * X$x1)) else
		pmin(pmax(rbeta(n, 2 + w, 3), 0.01), 0.99)
	des$add_all_subject_responses(y)
	des
}

wald_only_cases <- list(
	list(cls = "InferenceIncidModifiedPoisson", response_type = "incidence", control = "InferenceIncidLogRegr"),
	list(cls = "InferencePropFractionalLogit", response_type = "proportion", control = "InferencePropBetaRegr")
)

# Owner ruling 2026-12-03: a testing type the class never offers is an error (edi_unsupported_procedure_error),
# no longer a warning and NA.
test_that("direct score / lik_ratio / gradient calls on a Wald-only class raise edi_unsupported_procedure_error", {
	for (case in wald_only_cases) {
		des <- wald_only_design(case$response_type)
		inf <- get(case$cls)$new(des, verbose = FALSE)
		expect_identical(EDI:::run_all_inference_object_tests(inf), "wald", info = case$cls)
		expect_true(is.finite(inf$compute_pval(procedure = edi_wald())), info = case$cls)
		for (tt in c("score", "lik_ratio", "gradient")) {
			expect_error(inf$compute_pval(procedure = edi_asymp(test = tt)), class = "edi_unsupported_procedure",
				info = paste(case$cls, tt))
			expect_error(inf$compute_ci(procedure = edi_asymp(test = tt)), class = "edi_unsupported_procedure",
				info = paste(case$cls, tt))
		}
		# The fit is untouched: the Wald results are what they were.
		expect_true(is.finite(inf$compute_estimate()), info = case$cls)
		expect_true(all(is.finite(inf$compute_ci(procedure = edi_wald()))), info = case$cls)
	}
})

test_that("a class that supports the likelihood tests still computes them directly", {
	des <- wald_only_design("incidence")
	inf <- InferenceIncidLogRegr$new(des, verbose = FALSE)
	expect_no_warning(p <- inf$compute_pval(procedure = edi_asymp(test = "score")))
	expect_true(is.finite(p))
})

test_that("run_all_inference() plans no score / lik_ratio / gradient row for a Wald-only class", {
	for (case in wald_only_cases) {
		des <- wald_only_design(case$response_type)
		tasks <- EDI:::run_all_inference_build_tasks(c(case$cls, case$control), list(~ .),
			c("wald", "score", "lik_ratio", "gradient"), des_obj = des)
		methods_of <- function(cls) vapply(Filter(function(t) identical(t$cls_name, cls), tasks), `[[`, "", "method")
		expect_setequal(methods_of(case$cls), "wald")
		expect_setequal(methods_of(case$control), c("wald", "score", "lik_ratio", "gradient"))

		suite <- InferenceSuite$new(des)
		res <- suppressMessages(utils::capture.output(out <- suite$run_all_inference(
			screen = TRUE, plots = FALSE, classes = c(case$cls, case$control),
			procedures = list(edi_wald(), edi_asymp(test = "score"), edi_asymp(test = "lik_ratio"), edi_asymp(test = "gradient")),
			output_dir = tempdir())))
		# DECISION-v1.1.0-TODO-299y: explicit requests the Wald-only class lacks are refused rows, never run.
		tab <- suite$get_results(wide = TRUE)
		mine <- tab[tab$inference_class == case$cls, ]
		expect_setequal(mine$request, c("wald", "score", "lik_ratio", "gradient"))
		expect_identical(mine$pval_status[mine$request == "wald"], "ok", info = case$cls)
		refused <- mine[mine$request != "wald", ]
		expect_true(all(refused$pval_status == "refused" & refused$ci_status == "refused"), info = case$cls)
		long <- out$results
		msgs <- long$message[long$inference_class == case$cls & long$request != "wald" & long$quantity == "pval"]
		# v1.1.0-TODO-299 Phase 4: the class no longer advertises likelihood_tests, so the refusal names the capability
		expect_true(length(msgs) > 0L && all(grepl("this class does not offer likelihood_tests", msgs, fixed = TRUE)), info = case$cls)
		ctl <- tab[tab$inference_class == case$control, ]
		expect_setequal(ctl$request, c("wald", "score", "lik_ratio", "gradient"))
		expect_false(any(ctl$pval_status == "refused"))
	}
})

test_that("the suite's call-time check skips a testing type the instance does not support", {
	# v1.1.0-TODO-299 Phase 4: InferenceIncidModifiedPoisson no longer advertises likelihood_tests; the skip names that
	des <- wald_only_design("incidence")
	inf <- InferenceIncidModifiedPoisson$new(des, verbose = FALSE)
	for (tt in c("score", "lik_ratio", "gradient")) {
		ci <- expect_no_warning(EDI:::run_all_inference_call_ci_for_method(inf, 0.05, tt))
		expect_true(is.na(ci$lower) && is.na(ci$upper) && is.na(ci$method))
		expect_match(ci$skipped, "this class does not offer likelihood_tests", fixed = TRUE)
		pv <- expect_no_warning(EDI:::run_all_inference_call_pval_for_method(inf, tt))
		expect_true(is.na(pv$pval) && is.na(pv$method))
		expect_match(pv$skipped, "this class does not offer likelihood_tests", fixed = TRUE)
	}
})
