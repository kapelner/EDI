# v1.0.7-TODO-156: the quantile-regression classes offered a delete-1 jackknife that came back
# NA on clean interior data, and the warning blamed separation. The delete-1 jackknife is
# inconsistent for sample quantiles (Efron 1982, ch. 3), so the six quantile classes no longer
# compose the Jackknife component. BCa still works: its acceleration comes from the
# NonparametricBootstrap jackknife helper, which is not the public jackknife procedure. The
# generic "extreme summary" text now names separation as one possible cause, not the cause.

quantile_jk_classes = c(
	"InferenceContinQuantileRegr", "InferencePropQuantileRegr",
	"InferenceContinKKQuantileRegrIVWC", "InferenceContinKKQuantileRegrOneLik",
	"InferencePropKKQuantileRegrIVWC", "InferencePropKKQuantileRegrOneLik"
)

quantile_jk_public_methods = c(
	"compute_jackknife_estimate", "compute_jackknife_std_error", "compute_jackknife_bias_estimate",
	"compute_jackknife_wald_confidence_interval", "compute_jackknife_wald_two_sided_pval",
	"approximate_jackknife_distribution_beta_hat_T"
)

quantile_jk_design = function(response_type, kk = FALSE, n = 40L, seed = 1L) {
	set.seed(seed)
	des = if (kk) DesignSeqOneByOneKK14$new(n = n, response_type = response_type, verbose = FALSE)
		else DesignSeqOneByOneBernoulli$new(n = n, response_type = response_type)
	for (i in seq_len(n)) {
		w = des$add_one_subject_to_experiment_and_assign(data.frame(x1 = rnorm(1)))
		eta = 0.3 * w + rnorm(1)
		des$add_one_subject_response(i, if (response_type == "continuous") eta else plogis(eta))
	}
	des
}

test_that("no quantile class declares the jackknife capability or composes the Jackknife component", {
	for (nm in quantile_jk_classes) {
		expect_false("jackknife" %in% get_effective_capabilities(nm), info = nm)
		expect_false("Jackknife" %in% get_effective_components(nm), info = nm)
		# BCa's acceleration jackknife lives in NonparametricBootstrap and must stay.
		expect_true("NonparametricBootstrap" %in% get_effective_components(nm), info = nm)
	}
})

test_that("the docs-scenarios repro (interior proportion data) no longer offers the jackknife", {
	skip_if_not_installed("quantreg")
	for (nm in quantile_jk_classes) {
		rt = if (grepl("^InferenceProp", nm)) "proportion" else "continuous"
		inf = get(nm)$new(quantile_jk_design(rt, kk = grepl("KK", nm)), verbose = FALSE)
		expect_false(inf$supports("jackknife"), info = nm)
		expect_length(intersect(quantile_jk_public_methods, edi_test_procedure_method_names(inf)), 0L)
		expect_true(is.function(inf$.__enclos_env__$private$approximate_jackknife_distribution_beta_hat_T_private),
			info = nm)
		expect_true(is.finite(inf$compute_estimate()), info = nm)
	}
})

test_that("the design-aware capability check omits the jackknife for a quantile class", {
	expect_false("jackknife" %in% get_effective_capabilities("InferencePropQuantileRegr",
		des_obj = quantile_jk_design("proportion")))
})

test_that("the extreme-summary jackknife warning names separation as one possible cause only", {
	des = quantile_jk_design("continuous")
	inf = InferenceContinOLS$new(des)
	priv = inf$.__enclos_env__$private
	w = tryCatch(edi_warn_jackknife_na(inf, priv, "compute_jackknife_estimate()", reason = "jackknife_extreme_summary"),
		edi_procedure_na_warning = function(w) w)
	expect_s3_class(w, "edi_procedure_na_warning")
	msg = conditionMessage(w)
	expect_match(msg, "jackknife_extreme_summary", fixed = TRUE)
	expect_match(msg, "Possible causes", fixed = TRUE)
	expect_match(msg, "not smooth enough for the delete-1 jackknife", fixed = TRUE)
	expect_false(grepl("typical when the full-data fit is at or near separation", msg, fixed = TRUE))
})
