# v1.0.7-TODO-74: an InferenceCustomRand subclass whose fit() calls a helper
# defined in the global environment returned NA p-values and CIs, silently, with
# 2 cores: the persistent fork workers' global environment predates the helper,
# every worker fit errored and the errors were swallowed. par_lapply() now ships
# the user methods' global dependencies to the workers, and a randomization
# distribution whose every draw errored warns with the first error message.
library(testthat)

# A user's helper defined at top level encloses the global environment. Helpers made inside
# test_that() enclose the test environment instead, which may sit under the package namespace,
# so give them a global enclosure to match the scenario.
as_global_fn = function(f) { environment(f) = globalenv(); f }

make_custom_rand_design = function(){
	set.seed(42); n = 50; X = data.frame(x1 = rnorm(n))
	des = DesignFixedBernoulli$new(n = n, response_type = "continuous", verbose = FALSE)
	des$add_all_subjects_to_experiment(X); des$assign_w_to_all_subjects()
	w = des$get_w(); y = 1 + X$x1 + w + rt(n, df = 3); des$add_all_subject_responses(y)
	des
}

test_that("collect_user_global_dependencies finds global helpers of user methods, recursively", {
	collect = getFromNamespace("collect_user_global_dependencies", "EDI")
	gl = globalenv()
	assign(".edi_cr_inner", as_global_fn(function(y, w) mean(y[w == 1]) - mean(y[w == 0])), envir = gl)
	assign(".edi_cr_outer", as_global_fn(function(y, w) .edi_cr_inner(y, w)), envir = gl)
	on.exit(rm(list = c(".edi_cr_inner", ".edi_cr_outer"), envir = gl), add = TRUE)
	TR = R6::R6Class("TR", inherit = EDI:::InferenceCustomRand, lock_objects = FALSE, parent_env = gl,
		public = list(fit = function(estimate_only = FALSE) {
			d = self$get_analysis_data(); list(estimate = .edi_cr_outer(d$y, d$w))
		}))
	inf = TR$new(make_custom_rand_design())
	deps = collect(inf)
	expect_true(all(c(".edi_cr_outer", ".edi_cr_inner") %in% names(deps)))
	expect_identical(deps$.edi_cr_inner, get(".edi_cr_inner", envir = gl))
	# A package class has no user-written methods, so nothing is shipped.
	expect_length(collect(InferenceAllSimpleMeanDiffPooledVar$new(make_custom_rand_design())), 0L)
})

test_that("a custom fit() calling a global helper gives the 1-core p-value with 2 cores", {
	skip_on_cran()
	skip_on_ci()
	skip_if_prepush_no_parallel()
	skip_if(identical(Sys.getenv("R_COVR"), "true"), "no real fork cluster under covr")
	skip_on_os("windows")
	des = make_custom_rand_design()
	gl = globalenv()
	on.exit(set_num_cores(1L), add = TRUE)
	# The workers start before the helpers exist, as in the finding's repro.
	set_num_cores(2L, force_mirai = isTRUE(EDI:::edi_env$mirai_has_been_used))
	assign(".edi_cr_tm", as_global_fn(function(y, w) {
		Sys.sleep(0.005) # makes the warm-up guard choose the parallel path
		mean(y[w == 1], trim = .2) - mean(y[w == 0], trim = .2)
	}), envir = gl)
	# v1.1.0-TODO-299: the verbs fit the observed data first, so the helper fails only on a redrawn
	# assignment (every randomization draw), not on the observed one.
	assign(".edi_cr_wobs", as.numeric(des$get_w()), envir = gl)
	assign(".edi_cr_boom", as_global_fn(function(y, w) {
		Sys.sleep(0.005)
		if (!identical(as.numeric(w), .edi_cr_wobs)) stop("edi_cr_boom: helper failed")
		mean(y[w == 1]) - mean(y[w == 0])
	}), envir = gl)
	on.exit(rm(list = c(".edi_cr_tm", ".edi_cr_boom", ".edi_cr_wobs"), envir = gl), add = TRUE)
	TR = R6::R6Class("TR", inherit = EDI:::InferenceCustomRand, lock_objects = FALSE, parent_env = gl,
		public = list(fit = function(estimate_only = FALSE) {
			d = self$get_analysis_data(); list(estimate = .edi_cr_tm(d$y, d$w))
		}))
	r = 60
	ir = TR$new(des); ir$set_seed(1)
	p2 = edi_result_strip(ir$compute_pval(procedure = edi_randomization(r = r, seed = 1L), control = edi_control(show_progress = FALSE)))
	expect_true(is.finite(p2))

	set_num_cores(1L)
	ir1 = TR$new(des); ir1$set_seed(1)
	p1 = edi_result_strip(ir1$compute_pval(procedure = edi_randomization(r = r, seed = 1L), control = edi_control(show_progress = FALSE)))
	expect_equal(p2, p1)

	# A fit() that errors on every draw warns with its message, at 2 cores too.
	set_num_cores(2L, force_mirai = isTRUE(EDI:::edi_env$mirai_has_been_used))
	TB = R6::R6Class("TB", inherit = EDI:::InferenceCustomRand, lock_objects = FALSE, parent_env = gl,
		public = list(fit = function(estimate_only = FALSE) {
			d = self$get_analysis_data(); list(estimate = .edi_cr_boom(d$y, d$w))
		}))
	ib = TB$new(des); ib$set_seed(1)
	expect_warning(
		suppressWarnings(
			resampled_draws(ib$compute_pval(procedure = edi_randomization(r = 20, seed = 1L), control = edi_control(show_progress = FALSE))),
			classes = "edi_procedure_na_warning"
		),
		"all 20 randomization draws failed.*edi_cr_boom: helper failed"
	)
})
