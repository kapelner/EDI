library(testthat)
library(EDI)

# v1.0.6-TODO-151 follow-up (owner 2026-11-19): run_all_inference(r = , B = ) pass the draw count
# to every randomization procedure (r) and every bootstrap procedure (B) under each method's own
# argument name; NULL (default) leaves every call exactly as before.

# v1.1.0-TODO-299: the counts are filled into each sentinel's procedure spec
# (run_all_inference_task_spec()): edi_randomization(r = ), edi_rand_bootstrap(B = r),
# edi_bootstrap(B = ) (ordinary and Bayesian), edi_param_bootstrap(B = ).
expected_210 = list(
	rand = list(arg = "r", count = "r"),
	rand_bootstrap = list(arg = "B", count = "r"),
	bootstrap = list(arg = "B", count = "B"),
	bayes_boot = list(arg = "B", count = "B"),
	param_boot = list(arg = "B", count = "B"),
	param_boot_direct = list(arg = "B", count = "B")
)

test_that("r reaches the randomization specs and B the bootstrap specs", {
	task_spec = getFromNamespace("run_all_inference_task_spec", "EDI")
	inf = new.env()   # no class-support entry: the sentinel's plain spec
	counts = list(r = 37L, B = 41L)
	for (m in names(expected_210)) {
		ex = expected_210[[m]]
		spec = task_spec(inf, m, resample_counts = counts)
		expect_identical(spec$args[[ex$arg]], counts[[ex$count]], info = m)
	}
	# The counts never touch a non-resampling sentinel.
	expect_identical(task_spec(inf, "wald", resample_counts = counts)$family, "wald")
})

test_that("NULL counts (the default) leave each spec's count at \"auto\", and a spec's own count wins", {
	task_spec = getFromNamespace("run_all_inference_task_spec", "EDI")
	inf = new.env()
	for (m in names(expected_210)) {
		ex = expected_210[[m]]
		for (counts in list(NULL, list(r = NULL, B = NULL))) {
			expect_identical(task_spec(inf, m, resample_counts = counts)$args[[ex$arg]], "auto", info = m)
		}
	}
	own = task_spec(inf, "bootstrap", resample_counts = list(r = 5L, B = 5L), procedure = edi_bootstrap(B = 99L))
	expect_identical(own$args$B, 99L)
	# The task seed fills seed = "auto" only.
	expect_identical(task_spec(inf, "bootstrap", seed = 123L)$args$seed, 123L)
	expect_identical(task_spec(inf, "bootstrap", seed = 123L, procedure = edi_bootstrap(seed = 7L))$args$seed, 7L)
})

suite_design_210 = function(n = 24L){
	set.seed(20261119)
	des = DesignFixedBernoulli$new(n = n, response_type = "continuous", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x1 = rnorm(n)))
	des$assign_w_to_all_subjects()
	des$add_all_subject_responses(1 + 0.5 * des$get_w() + rnorm(n))
	des
}

test_that("run_all_inference threads r and B to the calls (sequential and fork-dispatch paths) and records them", {
	seen = list()
	# Every p-value / CI call builds its spec through run_all_inference_task_spec().
	orig_ts = getFromNamespace("run_all_inference_task_spec", "EDI")
	local_mocked_bindings(run_all_inference_task_spec = function(inf_obj, method, type = NA_character_, resample_counts = NULL, ...){
		seen[[length(seen) + 1L]] <<- list(method = method, counts = resample_counts)
		orig_ts(inf_obj, method, type, resample_counts, ...)
	}, .package = "EDI")
	withr::local_envvar(EDI_TESTING_DISABLE_FORK_CLUSTER = "true")
	for (cores in c(1L, 2L)) {
		seen = list()
		suite = InferenceSuite$new(suite_design_210())
		res = NULL
		utils::capture.output(res <- suppressWarnings(suppressMessages(suite$run_all_inference(
			screen = TRUE, html = FALSE, plots = FALSE, output_dir = tempdir(), num_cores = cores,
			classes = "InferenceAllSimpleAverageDiff", procedures = list(edi_randomization(), edi_bootstrap()), r = 23L, B = 29L,
			quantities = c("estimate", "se", "pval")))))
		expect_identical(res$resample_counts, list(r = 23L, B = 29L), info = paste("cores", cores))
		expect_setequal(vapply(seen, `[[`, "", "method"), c("rand", "bootstrap"))
		for (s in seen) expect_identical(s$counts, list(r = 23L, B = 29L), info = paste("cores", cores))
		long = res$results
		rand_pv = long$request == "rand" & long$quantity == "pval"
		rand_p = long$value[rand_pv]
		expect_true(all(is.finite(rand_p)), info = paste("cores", cores))
		expect_true(all(rand_p >= 2 / 23 - 1e-12), info = paste("cores", cores))   # floor 2 / r with r = 23
		# The resolved spec records the count.
		expect_match(long$procedure[rand_pv], "r = 23", fixed = TRUE)
	}
	suite = InferenceSuite$new(suite_design_210())
	utils::capture.output(res <- suppressWarnings(suppressMessages(suite$run_all_inference(
		screen = TRUE, html = FALSE, plots = FALSE, output_dir = tempdir(),
		classes = "InferenceAllSimpleAverageDiff", procedures = list(edi_wald())))))
	expect_identical(res$resample_counts, list(r = NULL, B = NULL))
})

test_that("r and B must be positive integers or NULL", {
	suite = InferenceSuite$new(suite_design_210())
	expect_error(suite$run_all_inference(screen = TRUE, plots = FALSE, procedures = list(edi_wald()), r = 0L), "r")
	expect_error(suite$run_all_inference(screen = TRUE, plots = FALSE, procedures = list(edi_wald()), B = 2.5), "B")
	expect_error(suite$run_all_inference(screen = TRUE, plots = FALSE, procedures = list(edi_wald()), B = c(10L, 20L)), "B")
})
