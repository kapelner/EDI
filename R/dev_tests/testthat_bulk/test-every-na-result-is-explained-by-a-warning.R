# v1.0.7-TODO-230, DECISION-v1.0.7-TODO-234 (a): a public call that returns NA warns, every time, whatever the class.
# Two shared checks catch what a class forgot: the end of compute_pval() / compute_ci() / compute_se(), and the installed
# compute_estimate(). Before them score / likelihood-ratio / gradient p-values were silent NAs whenever the estimate was
# not estimable, and 26 classes had a silent NA estimate on degenerate data.

na_warnings = function(expr) {
	classes = list()
	reasons = character()
	value = withCallingHandlers(expr, warning = function(w) {
		classes[[length(classes) + 1L]] <<- class(w)
		reasons <<- c(reasons, w$reason %||% "")
		invokeRestart("muffleWarning")
	})
	list(value = as.numeric(value), classes = classes, reasons = reasons)
}

make_design = function(response_type, matched = FALSE, y = NULL) {
	set.seed(9)
	n = 40L
	des = (if (matched) DesignFixedBinaryMatch else DesignFixediBCRD)$new(response_type = response_type, n = n, verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x = rnorm(n)))
	des$assign_w_to_all_subjects()
	des$add_all_subject_responses(y(des$get_w(), n))
	des
}

test_that("score, likelihood-ratio and gradient p-values of a count fit without an estimate warn with its reason", {
	des = make_design("count", y = function(w, n) ifelse(w == 1, 0, rpois(n, 3)))
	for (generator in list(InferenceCountHurdlePoisson, InferenceCountZeroInflatedNegBin, InferenceCountHurdleNegBin)) {
		inf = generator$new(des, model_formula = ~1, verbose = FALSE)
		for (test in c("score", "lik_ratio", "gradient")) for (call in 1:2) { # the second call reads the memo
			res = na_warnings(inf$compute_pval(procedure = edi_asymp(test = test)))
			info = paste(class(inf)[1L], test, "call", call)
			expect_true(is.na(res$value), info = info)
			expect_length(res$classes, 1L)
			expect_true("edi_procedure_na_warning" %in% res$classes[[1L]], info = info)
			expect_match(res$reasons, "treatment_unidentified", info = info)
		}
	}
})

test_that("an NA estimate warns on every plain compute_estimate() call, once per call", {
	cases = list(
		list(InferenceContinKKOLSOneLik, "continuous", function(w, n) rep(1, n), "ols_fit_unavailable"),
		list(InferenceAllKKWilcoxIVWC, "continuous", function(w, n) rep(1, n), "estimate_unavailable"),
		list(InferenceOrdinalKKGEE, "ordinal", function(w, n) as.integer(1 + w), "ordinal_kk_gee_fit_unavailable"),
		list(InferenceOrdinalPartialProportionalOddsRegr, "ordinal", function(w, n) rep(2L, n), "ppor_fit_unavailable")
	)
	for (case in cases) {
		inf = case[[1L]]$new(make_design(case[[2L]], matched = TRUE, y = case[[3L]]), model_formula = ~1, verbose = FALSE)
		for (call in 1:3) { # the first may go through the stub that loads the method
			res = na_warnings(inf$compute_estimate())
			info = paste(class(inf)[1L], "call", call)
			expect_true(is.na(res$value), info = info)
			expect_length(res$classes, 1L)
			expect_true("edi_procedure_na_warning" %in% res$classes[[1L]], info = info)
			expect_identical(res$reasons, case[[4L]], info = info)
		}
	}
})

test_that("the checks add nothing to a finite result, to an explained NA, or inside resampling", {
	des = make_design("count", y = function(w, n) rpois(n, 3))
	inf = InferenceCountPoisson$new(des, model_formula = ~1, verbose = FALSE)
	expect_no_warning(inf$compute_estimate())
	for (test in c("score", "lik_ratio", "gradient")) expect_no_warning(inf$compute_pval(procedure = edi_asymp(test = test)))

	arm_without_events = make_design("count", y = function(w, n) ifelse(w == 1, 0, rpois(n, 3)))
	inf = InferenceCountZeroInflatedNegBin$new(arm_without_events, model_formula = ~1, verbose = FALSE)
	res = na_warnings(inf$compute_pval(procedure = edi_wald()))
	expect_length(res$classes, 1L)
	expect_identical(res$classes[[1L]][1L], "edi_wald_unavailable_warning")
	res = na_warnings(inf$compute_estimate())
	expect_length(res$classes, 1L)

	inf = InferenceContinKKOLSOneLik$new(make_design("continuous", matched = TRUE, y = function(w, n) rep(1, n)), model_formula = ~1, verbose = FALSE)
	inf$.__enclos_env__$private$active_resampling_operation = "bootstrap"
	expect_length(na_warnings(inf$compute_estimate())$classes, 0L)
})

test_that("every NA cell of an InferenceSuite run carries its warning", {
	des = make_design("count", y = function(w, n) ifelse(w == 1, 0, rpois(n, 3)))
	invisible(capture.output(run <- suppressWarnings(suppressMessages(InferenceSuite$new(des)$run_all_inference(
		classes = c("InferenceCountHurdlePoisson", "InferenceCountPoisson"), formulas = list(~1),
		procedures = list(score = edi_asymp(test = "score"), lr = edi_asymp(test = "lik_ratio")), num_cores = 1L)))))
	cells = run$results
	na_cells = cells[cells$status == "nonest", ]
	expect_gte(nrow(na_cells), 8L)
	expect_true(all(grepl("returned NA (reason: ", na_cells$warnings, fixed = TRUE)))
	expect_match(na_cells$warnings[na_cells$quantity == "pval"], "treatment_unidentified")
})
