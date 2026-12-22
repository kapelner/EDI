# v1.1.0-TODO-291: ten compute_asymp_two_sided_pval() paths refused a nonzero delta: an error (five of them with
# the literal message "TO-DO") when assertions were on, a bare NA when they were off. The Wald statistic is
# (beta_hat_T - delta) / s_beta_hat_T for any delta, so each now tests it, the same way with assertions on or off.

wald_delta_kk_design = function(response_type, n = 60L, seed = 291L) {
	set.seed(seed)
	X = data.frame(x1 = rnorm(n), x2 = rnorm(n))
	d = DesignSeqOneByOneKK14$new(n = n, response_type = response_type, verbose = FALSE)
	for (i in seq_len(n)) d$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
	w = d$get_w()
	y = switch(response_type,
		continuous = 0.5 * w + rnorm(n),
		incidence = rbinom(n, 1, plogis(-0.2 + 0.6 * w)),
		count = rpois(n, exp(0.5 + 0.3 * w)),
		proportion = plogis(-0.2 + 0.5 * w + rnorm(n, 0, 0.5)),
		ordinal = as.integer(cut(0.6 * w + rnorm(n), c(-Inf, -0.5, 0.3, 1, Inf))),
		survival = rexp(n, exp(-0.4 * w)))
	for (i in seq_len(n)) d$add_one_subject_response(i, y[i])
	d
}

wald_delta_bern_design = function(response_type, n = 60L, seed = 291L) {
	set.seed(seed)
	d = DesignFixedBernoulli$new(n = n, response_type = response_type, verbose = FALSE)
	d$add_all_subjects_to_experiment(data.frame(x1 = rnorm(n)))
	d$assign_w_to_all_subjects()
	d$add_all_subject_responses(rexp(n, exp(-0.4 * d$get_w())))
	d
}

# The two-sided Wald p-value from the object's own cached estimate, SE and df.
wald_delta_expected = function(inf, delta) {
	cv = inf$.__enclos_env__$private$cached_values
	z = (cv$beta_hat_T - delta) / cv$s_beta_hat_T
	df = cv$df
	if (is.null(df) || !is.finite(df)) 2 * stats::pnorm(-abs(z)) else 2 * stats::pt(-abs(z), df = df)
}

test_that("Wald p-values test a nonzero delta, the same way with assertions on or off", {
	cases = list(
		InferenceCountPoissonKKGEE = function() InferenceCountPoissonKKGEE$new(wald_delta_kk_design("count")),
		InferenceIncidKKGEE = function() InferenceIncidKKGEE$new(wald_delta_kk_design("incidence")),
		InferencePropKKGEE = function() InferencePropKKGEE$new(wald_delta_kk_design("proportion")),
		InferenceOrdinalKKGEE = function() InferenceOrdinalKKGEE$new(wald_delta_kk_design("ordinal")),
		InferenceOrdinalKKCLMM = function() InferenceOrdinalKKCLMM$new(wald_delta_kk_design("ordinal")),
		InferenceCountKKHurdlePoissonIVWC = function() InferenceCountKKHurdlePoissonIVWC$new(wald_delta_kk_design("count")),
		InferenceSurvivalKKStratCoxPHIVWC = function() InferenceSurvivalKKStratCoxPHIVWC$new(wald_delta_kk_design("survival")),
		InferenceSurvivalKKLWACoxPHIVWC = function() InferenceSurvivalKKLWACoxPHIVWC$new(wald_delta_kk_design("survival")),
		InferenceSurvivalKKRankRegrIVWC = function() InferenceSurvivalKKRankRegrIVWC$new(wald_delta_kk_design("survival")),
		InferenceSurvivalKKRankRegrOneLik = function() InferenceSurvivalKKRankRegrOneLik$new(wald_delta_kk_design("survival")),
		InferenceContinKKOLSIVWC = function() InferenceContinKKOLSIVWC$new(wald_delta_kk_design("continuous")),
		InferenceAllKKWilcoxIVWC = function() InferenceAllKKWilcoxIVWC$new(wald_delta_kk_design("continuous")),
		InferenceSurvivalRestrictedMeanDiff = function() InferenceSurvivalRestrictedMeanDiff$new(wald_delta_bern_design("survival"))
	)
	# The class's own SE: the statistic is rebuilt below from the cached estimate, SE and df, which the robust
	# default of edi_wald() (DECISION-v1.1.0-TODO-294) does not store there.
	own = edi_wald(se = "class_default")
	for (nm in names(cases)) {
		# The rank-regression classes need the native Gehan kernel (helper-gehan-aft-native-kernel.R).
		if (grepl("KKRankRegr", nm, fixed = TRUE) &&
			!gehan_aft_kernel_available()) next
		inf = suppressWarnings(cases[[nm]]())
		p0 = suppressWarnings(inf$compute_pval(delta = 0, procedure = own))
		skip_case = !is.finite(p0)
		expect_false(skip_case, info = paste(nm, "delta = 0 p-value is not finite on the test data"))
		if (skip_case) next
		delta = 0.3
		p_on = suppressWarnings(edi_result_strip(inf$compute_pval(delta = delta, procedure = own)))
		old = options(edi.run_asserts = FALSE)
		p_off = suppressWarnings(edi_result_strip(inf$compute_pval(delta = delta, procedure = own)))
		options(old)
		expect_true(is.finite(p_on) && p_on >= 0 && p_on <= 1, info = nm)
		expect_identical(p_on, p_off, info = nm)
		# The KK GEE classes that use jackknife-Wald calibration take their own p-value path, which already
		# handled delta; only the plain Wald formula is checked here.
		priv = inf$.__enclos_env__$private
		if (is.function(priv$use_kk_gee_jackknife_wald_calibration) && isTRUE(priv$use_kk_gee_jackknife_wald_calibration())) next
		if (!identical(nm, "InferenceSurvivalRestrictedMeanDiff")) {
			expect_equal(p_on, wald_delta_expected(inf, delta), tolerance = 1e-12, info = nm)
		} else {
			cv = inf$.__enclos_env__$private$cached_values
			expect_equal(p_on, 2 * stats::pnorm(-abs((cv$beta_hat_T - delta) / cv$s_beta_hat_T)), tolerance = 1e-12, info = nm)
		}
		# testing at the estimate itself gives p = 1
		est = inf$.__enclos_env__$private$cached_values$beta_hat_T
		expect_equal(suppressWarnings(edi_result_strip(inf$compute_pval(delta = est, procedure = own))), 1, tolerance = 1e-12, info = nm)
	}
})

test_that("no stop(\"TO-DO\") placeholder is left in the package source", {
	candidates = c(file.path("..", "..", "R"), file.path("R", "EDI", "R"), "R")
	r_dir = candidates[dir.exists(candidates) & file.exists(file.path(candidates, "inference_survival_rmst.R"))]
	skip_if(!length(r_dir), "R/ source directory not reachable from the test working directory")
	hits = character()
	for (f in list.files(r_dir[[1L]], pattern = "\\.R$", full.names = TRUE)) {
		lines = readLines(f, warn = FALSE)
		k = grep('stop("TO-DO")', lines, fixed = TRUE)
		if (length(k)) hits = c(hits, paste0(basename(f), ":", k))
	}
	expect(length(hits) == 0L, paste0("stop(\"TO-DO\") placeholders:\n", paste0("  ", hits, collapse = "\n")))
})
