library(testthat)
library(EDI)

# docs-claims audit, finding docs-claims-d334f1c8f (InferenceIncidKKGEE): initialize validates the
# matched/reservoir design and the incidence response; the Rcpp GEE solver is the only engine, and
# (since v1.1.0-TODO-302) a failed fit is NA.

make_kk_gee_design <- function(seed, n = 40L) {
	set.seed(seed)
	des <- DesignSeqOneByOneKK14$new(n = n, response_type = "incidence", verbose = FALSE)
	for (i in seq_len(n)) des$add_one_subject_to_experiment_and_assign(data.frame(x1 = rnorm(1), x2 = rnorm(1)))
	des$add_all_subject_responses(rbinom(n, 1, 0.5))
	des
}

test_that("InferenceIncidKKGEE initialize rejects a non-KK design and a non-incidence KK design", {
	set.seed(1)
	bern <- DesignSeqOneByOneBernoulli$new(n = 10L, response_type = "incidence")
	for (i in 1:10) bern$add_one_subject_to_experiment_and_assign(data.frame(x1 = rnorm(1)))
	bern$add_all_subject_responses(rbinom(10, 1, 0.5))
	expect_error(InferenceIncidKKGEE$new(bern), "requires a KK matching")

	kk_cont <- DesignSeqOneByOneKK14$new(n = 10L, response_type = "continuous")
	for (i in 1:10) kk_cont$add_one_subject_to_experiment_and_assign(data.frame(x1 = rnorm(1)))
	kk_cont$add_all_subject_responses(rnorm(10))
	expect_error(InferenceIncidKKGEE$new(kk_cont), "does not support response type 'continuous'")
})

test_that("InferenceIncidKKGEE matches geepack::geeglm (golden) and returns NA when the Rcpp solver fails", {
	des <- make_kk_gee_design(21L)
	inf_default <- InferenceIncidKKGEE$new(des, verbose = FALSE)
	expect_error(InferenceIncidKKGEE$new(des, use_rcpp = FALSE), "unused argument")
	est_native <- inf_default$compute_estimate()
	expect_true(is.finite(est_native))

	# Golden: an independent geepack fit on the class's own sorted fit data (skipped without geepack).
	if (requireNamespace("geepack", quietly = TRUE)) {
		fd <- inf_default$.__enclos_env__$private$build_gee_fit_data()
		ref <- suppressWarnings(geepack::geeglm(y ~ ., family = binomial(), data = data.frame(y = fd$y_sorted, fd$dat),
			id = fd$id_sorted, corstr = "exchangeable"))
		# Two GEE implementations whose exchangeable-alpha moment estimators differ (EDI subtracts p): close, not equal.
		expect_equal(est_native, unname(coef(ref)["w"]), tolerance = 2e-2)
	}

	calls <- 0L
	local_mocked_bindings(
		gee_pairs_singletons_cpp = function(...) { calls <<- calls + 1L; list(converged = FALSE, beta = NA_real_) },
		.package = "EDI"
	)
	# v1.1.0-TODO-302 (DECISION-v1.1.0-TODO-302): no fallback engine; a failed C++ fit is NA.
	inf_fb <- InferenceIncidKKGEE$new(des, verbose = FALSE)
	est_fb <- suppressWarnings(inf_fb$compute_estimate())
	expect_gt(calls, 0L)
	expect_true(is.na(est_fb))
})
