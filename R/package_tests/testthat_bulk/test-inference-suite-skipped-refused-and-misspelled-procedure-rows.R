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
	tbl <- run_suite_quiet(des, classes = "InferenceAllSimpleAverageDiff",
		methods = list(bootstrap = NULL), B = 30, compute_conf_intervals = FALSE)
	probe <- InferenceAllSimpleAverageDiff$new(des)
	pval_types <- probe$get_supported_bootstrap_pval_types()
	ci_only <- setdiff(probe$get_supported_bootstrap_ci_types(), pval_types)
	expect_gt(length(ci_only), 0L)
	expect_setequal(tbl$type, pval_types)
	expect_false(any(tbl$type %in% ci_only))
	expect_true(all(is.na(tbl$ci_method)))
	expect_true(all(tbl$pval_method == "bootstrap"))
})

test_that("compute_conf_intervals = FALSE with only CI-only types requested builds no bootstrap row", {
	des <- suite_bernoulli_contin()
	tbl <- run_suite_quiet(des, classes = "InferenceAllSimpleAverageDiff",
		methods = list(wald = NULL, bootstrap = c("basic", "calibrated")), B = 30, compute_conf_intervals = FALSE)
	expect_identical(tbl$method, "wald")
})

test_that("with CIs on, a CI-only type keeps an NA p-value method and says why", {
	des <- suite_bernoulli_contin()
	tbl <- run_suite_quiet(des, classes = "InferenceAllSimpleAverageDiff",
		methods = list(bootstrap = c("percentile", "basic")), B = 30, compute_conf_intervals = TRUE)
	basic <- tbl[tbl$type == "basic", ]
	expect_equal(nrow(basic), 1L)
	expect_identical(basic$ci_method, "bootstrap")
	expect_true(is.na(basic$pval_method))
	expect_true(is.na(basic$pval))
	expect_match(basic$message, "p-value (bootstrap) not run: type 'basic' has no p-value", fixed = TRUE)
	pct <- tbl[tbl$type == "percentile", ]
	expect_identical(c(pct$ci_method, pct$pval_method), c("bootstrap", "bootstrap"))
})

test_that("a misspelled type errors and names the valid types", {
	des <- suite_bernoulli_contin()
	expect_error(
		run_suite_quiet(des, classes = "InferenceAllSimpleAverageDiff", methods = list(bootstrap = "percentil"), B = 30),
		"unknown `type` value\\(s\\) for sentinel 'bootstrap': percentil.*Valid 'bootstrap' types:.*percentile"
	)
	expect_error(
		run_suite_quiet(des, classes = "InferenceAllSimpleAverageDiff", methods = list(rand_bootstrap = c("percentile", "bca"))),
		"sentinel 'rand_bootstrap': bca"
	)
	known <- EDI:::run_all_inference_known_types("bootstrap")
	expect_true(all(c("percentile", "basic", "symmetric", "calibrated") %in% known))
	expect_silent(EDI:::run_all_inference_check_known_types(list(bootstrap = c("percentile", "symmetric"), wald = NULL)))
})

test_that("a requested type the class lacks gets no row instead of a type = NA default run", {
	des <- suite_bernoulli_contin()
	gen_types <- EDI:::run_all_inference_known_types("bayes_boot")
	probe <- InferenceAllSimpleAverageDiff$new(des)
	cls_types <- union(probe$get_supported_bayesian_bootstrap_ci_types(), probe$get_supported_bayesian_bootstrap_pval_types())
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
	tbl <- run_suite_quiet(dc, classes = "InferenceCountQuasiPoisson", methods = "rand", r = 29,
		compute_conf_intervals = TRUE)
	expect_equal(nrow(tbl), 1L)
	expect_identical(tbl$status, "ok")
	expect_true(is.na(tbl$ci_method))
	expect_identical(tbl$pval_method, "rand")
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
	expect_identical(row$ci_method, "wald")
	expect_identical(row$pval_method, "wald")
})

test_that("a row with no applicable procedure says so", {
	des <- suite_bernoulli_contin()
	row <- EDI:::run_all_inference_one_class("InferenceAllSimpleAverageDiff", des, list(), 0.05, "iid", "continuous",
		method = NA_character_, compute_conf_intervals = TRUE)
	expect_identical(row$status, "ok")
	expect_true(is.na(row$ci_method) && is.na(row$pval_method))
	expect_match(row$message, "no requested procedure applies to this class", fixed = TRUE)
})
