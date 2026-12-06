# v1.0.7-TODO-131 (with v1.0.7-TODO-115): InferenceSuite rows for skipped, refused or
# misspelled procedure types must not look like successes. A side turned off gets no
# task, a misspelled type errors naming the valid types, and a side the class refuses
# keeps an NA method with the reason in `message`.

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
	res$results_table
}

test_that("compute_conf_intervals = FALSE builds no rows for CI-only bootstrap types", {
	des <- suite_bernoulli_contin()
	# The default fan-out over the bootstrap sentinel's types (v1.1.0-TODO-299: types from the registry).
	tasks <- EDI:::run_all_inference_build_tasks("InferenceAllSimpleAverageDiff", NULL, "bootstrap", des, compute_conf_intervals = FALSE)
	support <- EDI:::run_all_inference_object_support(InferenceAllSimpleAverageDiff$new(des))
	pval_types <- support$bootstrap_pval_types
	ci_only <- setdiff(support$bootstrap_ci_types, pval_types)
	expect_gt(length(ci_only), 0L)
	types <- vapply(tasks, `[[`, character(1L), "type")
	expect_setequal(types, pval_types)
	expect_false(any(types %in% ci_only))
	# A run of specs: the CI-only type gets no row; the p-value one runs its spec.
	tbl <- run_suite_quiet(des, classes = "InferenceAllSimpleAverageDiff",
		procedures = list(edi_bootstrap(type = "percentile"), edi_bootstrap(type = ci_only[1L])), B = 30, compute_conf_intervals = FALSE)
	expect_identical(tbl$type, "percentile")
	expect_true(all(is.na(tbl$ci_procedure)))
	expect_true(startsWith(tbl$pval_procedure, "edi_bootstrap(type = \"percentile\""))
})

test_that("compute_conf_intervals = FALSE with only CI-only types requested builds no bootstrap row", {
	des <- suite_bernoulli_contin()
	tbl <- run_suite_quiet(des, classes = "InferenceAllSimpleAverageDiff",
		procedures = list(edi_wald(), edi_bootstrap(type = "basic"), edi_bootstrap(type = "calibrated")), B = 30, compute_conf_intervals = FALSE)
	expect_identical(tbl$method, "wald")
})

test_that("with CIs on, a CI-only type keeps an NA p-value procedure and says why", {
	des <- suite_bernoulli_contin()
	tbl <- run_suite_quiet(des, classes = "InferenceAllSimpleAverageDiff",
		procedures = list(edi_bootstrap(type = "percentile"), edi_bootstrap(type = "basic")), B = 30, compute_conf_intervals = TRUE)
	basic <- tbl[tbl$type == "basic", ]
	expect_equal(nrow(basic), 1L)
	expect_true(startsWith(basic$ci_procedure, "edi_bootstrap(type = \"basic\""))
	expect_true(is.na(basic$pval_procedure))
	expect_true(is.na(basic$pval))
	expect_match(basic$message, "p-value (bootstrap) not run: type 'basic' has no p-value", fixed = TRUE)
	pct <- tbl[tbl$type == "percentile", ]
	expect_true(all(startsWith(c(pct$ci_procedure, pct$pval_procedure), "edi_bootstrap(type = \"percentile\"")))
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

test_that("a refused randomization CI reports an NA CI method with the refusal reason", {
	set.seed(2)
	dc <- DesignSeqOneByOneBernoulli$new(n = 30L, response_type = "count", verbose = FALSE)
	for (i in 1:30) dc$add_one_subject_to_experiment_and_assign(data.frame(x = rnorm(1)))
	dc$add_all_subject_responses(rpois(30, 3))
	probe <- InferenceCountQuasiPoisson$new(dc)
	skip_if("randomization_ci" %in% probe$capabilities(), "QuasiPoisson randomization CI is no longer refused on count")
	tbl <- run_suite_quiet(dc, classes = "InferenceCountQuasiPoisson", procedures = list(edi_randomization()), r = 29,
		compute_conf_intervals = TRUE)
	expect_equal(nrow(tbl), 1L)
	expect_identical(tbl$status, "ok")
	expect_true(is.na(tbl$ci_procedure))
	expect_true(startsWith(tbl$pval_procedure, "edi_randomization(r = 29"))
	expect_match(tbl$message, "CI (rand) not run: randomization_ci is refused for this design (count response)", fixed = TRUE)
})

test_that("an error row still names the sentinel that was attempted", {
	des <- suite_bernoulli_contin()
	row <- with_mocked_bindings(
		EDI:::run_all_inference_one_class("InferenceAllSimpleAverageDiff", des, list(), 0.05, "iid", "continuous",
			method = "wald", compute_conf_intervals = TRUE),
		run_all_inference_call_ci_for_method = function(...) stop("boom"),
		.package = "EDI"
	)
	expect_identical(row$status, "error")
	# The requested spec of the sentinel (the call never returned a resolved one).
	expect_identical(row$ci_procedure, format(edi_wald()))
	expect_identical(row$pval_procedure, format(edi_wald()))
})

test_that("a row with no applicable procedure says so", {
	des <- suite_bernoulli_contin()
	row <- EDI:::run_all_inference_one_class("InferenceAllSimpleAverageDiff", des, list(), 0.05, "iid", "continuous",
		method = NA_character_, compute_conf_intervals = TRUE)
	expect_identical(row$status, "ok")
	expect_true(is.na(row$ci_procedure) && is.na(row$pval_procedure))
	expect_match(row$message, "no requested procedure applies to this class", fixed = TRUE)
})
