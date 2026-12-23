# v1.0.7-TODO-131 (with v1.0.7-TODO-115): InferenceSuite rows for skipped, refused or
# misspelled procedure types must not look like successes. A quantity turned off makes no
# call row, a misspelled type errors naming the valid types, and a call the class refuses
# is a `status = "refused"` row with the reason in `message` (DECISION-v1.1.0-TODO-299y:
# long results, one row per call).

suite_bernoulli_contin <- function(n = 30L, seed = 1) {
	set.seed(seed)
	des <- DesignSeqOneByOneBernoulli$new(n = n, response_type = "continuous", verbose = FALSE)
	for (i in seq_len(n)) des$add_one_subject_to_experiment_and_assign(data.frame(x = rnorm(1)))
	des$add_all_subject_responses(rnorm(n))
	des
}

run_suite_quiet <- function(des, ...) {
	res <- NULL
	utils::capture.output(res <- InferenceSuite$new(des)$run_all_inference(screen = TRUE, plots = FALSE, ...))
	res$results
}

no_ci <- c("estimate", "se", "pval")

test_that("without the CI quantity the default set builds no tasks for CI-only bootstrap types", {
	des <- suite_bernoulli_contin()
	# The default fan-out over the bootstrap kind's types (v1.1.0-TODO-299: types from the registry).
	tasks <- EDI:::run_all_inference_build_tasks("InferenceAllSimpleAverageDiff", NULL, "bootstrap", des, compute_conf_intervals = FALSE)
	support <- EDI:::run_all_inference_object_support(InferenceAllSimpleAverageDiff$new(des))
	pval_types <- support$bootstrap_pval_types
	ci_only <- setdiff(support$bootstrap_ci_types, pval_types)
	expect_gt(length(ci_only), 0L)
	types <- vapply(tasks, `[[`, character(1L), "type")
	expect_setequal(types, pval_types)
	expect_false(any(types %in% ci_only))
	# The same through `quantities` (DECISION-v1.1.0-TODO-299aa (b)).
	tasks2 <- EDI:::run_all_inference_build_tasks("InferenceAllSimpleAverageDiff", NULL, "bootstrap", des,
		quantities_for = EDI:::run_all_inference_normalize_quantities(no_ci))
	expect_setequal(vapply(tasks2, `[[`, character(1L), "type"), pval_types)
	# Explicit requests: the CI-only type is a refused p-value row; the p-value one runs its spec; no CI rows.
	long <- run_suite_quiet(des, classes = "InferenceAllSimpleAverageDiff",
		procedures = list(edi_bootstrap(type = "percentile"), edi_bootstrap(type = ci_only[1L])), B = 30, quantities = no_ci)
	expect_false(any(long$quantity == "ci"))
	pct <- long[long$request == "bootstrap_percentile" & long$quantity == "pval", ]
	expect_identical(pct$status, "ok")
	expect_true(startsWith(pct$procedure, "edi_bootstrap(type = \"percentile\""))
	other <- long[long$request == paste0("bootstrap_", ci_only[1L]) & long$quantity == "pval", ]
	expect_identical(other$status, "refused")
	expect_true(is.na(other$value))
	expect_match(other$message, sprintf("type '%s' has no p-value", ci_only[1L]), fixed = TRUE)
})

test_that("without the CI quantity, requests of CI-only types are refused rows, never successes", {
	des <- suite_bernoulli_contin()
	long <- run_suite_quiet(des, classes = "InferenceAllSimpleAverageDiff",
		procedures = list(edi_wald(), edi_bootstrap(type = "basic"), edi_bootstrap(type = "calibrated")), B = 30, quantities = no_ci)
	pv <- long[long$quantity == "pval", ]
	expect_identical(pv$status[pv$request == "wald"], "ok")
	expect_true(all(pv$status[pv$request != "wald"] == "refused"))
	expect_false(any(long$quantity == "ci"))
})

test_that("with CIs on, a CI-only type has a refused p-value row that says why", {
	des <- suite_bernoulli_contin()
	long <- run_suite_quiet(des, classes = "InferenceAllSimpleAverageDiff",
		procedures = list(edi_bootstrap(type = "percentile"), edi_bootstrap(type = "basic")), B = 30)
	basic <- long[long$request == "bootstrap_basic", ]
	expect_identical(basic$quantity, c("estimate", "se", "pval", "ci"))
	ci <- basic[basic$quantity == "ci", ]
	expect_true(startsWith(ci$procedure, "edi_bootstrap(type = \"basic\""))
	pv <- basic[basic$quantity == "pval", ]
	expect_identical(pv$status, "refused")
	expect_true(is.na(pv$procedure))
	expect_true(is.na(pv$value))
	expect_match(pv$message, "type 'basic' has no p-value", fixed = TRUE)
	pct <- long[long$request == "bootstrap_percentile" & long$quantity %in% c("pval", "ci"), ]
	expect_true(all(startsWith(pct$procedure, "edi_bootstrap(type = \"percentile\"")))
})

test_that("a misspelled type errors and names the valid types", {
	# v1.1.0-TODO-299: the spec constructor checks the type against the family schema.
	expect_error(edi_bootstrap(type = "percentil"), class = "edi_invalid_argument")
	expect_error(edi_rand_bootstrap(type = "bca"), class = "edi_invalid_argument")
	expect_error(
		EDI:::run_all_inference_check_known_types(list(bootstrap = "percentil")),
		"unknown `type` value\\(s\\) for sentinel 'bootstrap': percentil.*Valid 'bootstrap' types:.*percentile"
	)
	known <- EDI:::run_all_inference_known_types("bootstrap")
	expect_true(all(c("percentile", "basic", "symmetric", "calibrated") %in% known))
	expect_silent(EDI:::run_all_inference_check_known_types(list(bootstrap = c("percentile", "symmetric"), wald = NULL)))
})

test_that("a requested type the class lacks gets no row instead of a type = NA default run", {
	des <- suite_bernoulli_contin()
	gen_types <- EDI:::run_all_inference_known_types("bayes_boot")
	support <- EDI:::run_all_inference_object_support(InferenceAllSimpleAverageDiff$new(des))
	cls_types <- union(support$bayesian_bootstrap_ci_types, support$bayesian_bootstrap_pval_types)
	missing_here <- setdiff(gen_types, cls_types)
	skip_if(length(missing_here) == 0L, "every known bayes_boot type is supported by this class")
	tasks <- EDI:::run_all_inference_build_tasks("InferenceAllSimpleAverageDiff", NULL, c("wald", "bayes_boot"), des,
		type_requests = list(wald = NULL, bayes_boot = missing_here[1L]))
	expect_identical(vapply(tasks, `[[`, character(1L), "method"), "wald")
})

test_that("a refused randomization CI is a refused row with the refusal reason", {
	set.seed(2)
	dc <- DesignSeqOneByOneBernoulli$new(n = 30L, response_type = "count", verbose = FALSE)
	for (i in 1:30) dc$add_one_subject_to_experiment_and_assign(data.frame(x = rnorm(1)))
	dc$add_all_subject_responses(rpois(30, 3))
	probe <- InferenceCountQuasiPoisson$new(dc)
	skip_if("randomization_ci" %in% probe$capabilities(), "QuasiPoisson randomization CI is no longer refused on count")
	long <- run_suite_quiet(dc, classes = "InferenceCountQuasiPoisson", procedures = list(edi_randomization()), r = 29)
	expect_equal(nrow(EDI:::run_all_inference_wide(long)), 1L)
	expect_identical(long$status[long$quantity == "estimate"], "ok")
	ci <- long[long$quantity == "ci", ]
	expect_identical(ci$status, "refused")
	expect_true(is.na(ci$procedure))
	expect_match(ci$message, "randomization_ci is refused for this design (count response)", fixed = TRUE)
	pv <- long[long$quantity == "pval", ]
	expect_identical(pv$status, "ok")
	expect_true(startsWith(pv$procedure, "edi_randomization(r = 29"))
})

test_that("an error row still names the procedure that was attempted", {
	des <- suite_bernoulli_contin()
	# An invalid control (only for the suite's own p-value / CI calls, which pass show_progress = FALSE)
	# makes the verb call itself fail (an error, not a refusal).
	real_control <- EDI::edi_control
	rows <- with_mocked_bindings(
		EDI:::run_all_inference_one_class("InferenceAllSimpleAverageDiff", des, list(), 0.05, "iid", "continuous",
			method = "wald", compute_conf_intervals = TRUE),
		edi_control = function(...) if (identical(list(...)$show_progress, FALSE)) "not a control" else real_control(...),
		.package = "EDI"
	)
	sides <- rows$quantity %in% c("pval", "ci")
	expect_identical(rows$status[sides], c("error", "error"))
	# The requested spec (the call never returned a resolved one).
	expect_identical(rows$procedure[sides], rep(format(edi_wald()), 2L))
	expect_true(all(!is.na(rows$message[sides])))
	expect_identical(rows$status[rows$quantity == "estimate"], "ok")
})

test_that("a task with no applicable procedure says so", {
	des <- suite_bernoulli_contin()
	rows <- EDI:::run_all_inference_one_class("InferenceAllSimpleAverageDiff", des, list(), 0.05, "iid", "continuous",
		method = NA_character_, compute_conf_intervals = TRUE)
	expect_identical(rows$quantity, c("estimate", "se"))
	expect_identical(rows$status[1L], "ok")
	expect_true(all(is.na(rows$procedure[1L])))
	expect_match(rows$message[1L], "no requested procedure applies to this class", fixed = TRUE)
})
