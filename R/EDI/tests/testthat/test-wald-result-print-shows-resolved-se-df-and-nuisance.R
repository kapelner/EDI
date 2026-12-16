# hc_sandwich_standard_errors_all_classes.md TODO-9 (v1.1.0-TODO-294): "every result prints its resolved se / df".
# print() of an edi_wald() result names the se and df the call actually used, never "auto": the printed spec is
# procedure_used(), so the printed se is whatever "auto" resolved to (the robust-SE registry's default after plan
# TODO-10), checked here against procedure_used() and the recorded diagnostics rather than hard-coded. A df given as
# a rule (bell_mccaffrey, residual, clusters, class_default) also prints the reference that rule gave, t(<df>) or
# normal, from the recorded diagnostics (or the test statistic). nuisance is hidden at its default "held_fixed" and
# shown when "estimated" (DECISION-v1.1.0-TODO-294m).

wrp_proc_line = function(r) {
	out = capture.output(print(r))
	line = grep("^procedure: ", out, value = TRUE)
	expect_length(line, 1L)
	line
}

wrp_se_text = function(sp) {
	se = sp$args$se
	if (inherits(se, "edi_spec")) format(se) else paste0("\"", se, "\"")
}

# The printed line shows the resolved se and df of procedure_used(r), not "auto"; the reference distribution when df
# is a rule; and se / df agree with the diagnostics where the computation recorded them.
wrp_expect_resolved = function(r, info) {
	line = wrp_proc_line(r)
	sp = procedure_used(r)
	expect_false(grepl("\"auto\"", line, fixed = TRUE), info = info)
	expect_false(identical(sp$args$se, "auto"), info = info)
	expect_false(identical(sp$args$df, "auto"), info = info)
	expect_true(grepl(paste0("se = ", wrp_se_text(sp)), line, fixed = TRUE), info = paste(info, line))
	dfa = sp$args$df
	expect_true(grepl(paste0("df = ", if (is.character(dfa)) paste0("\"", dfa, "\"") else format(dfa)), line, fixed = TRUE), info = paste(info, line))
	d = attr(r, "diagnostics")
	if (!is.null(d$se_type)) expect_identical(d$se_type, if (inherits(sp$args$se, "edi_spec")) "jackknife" else sp$args$se, info = info)
	if (!is.null(d$df_type)) expect_identical(d$df_type, if (is.character(dfa)) dfa else "number", info = info)
	dfv = d$df %||% test_statistic(r)$df
	if (is.character(dfa) && !(dfa %in% c("normal", "not_applicable")) && is.numeric(dfv) && length(dfv) == 1L && !is.na(dfv)) {
		ref = if (is.infinite(dfv)) "reference: normal" else sprintf("reference: t(%s)", format(signif(dfv, 4L)))
		expect_true(grepl(ref, line, fixed = TRUE), info = paste(info, line))
	} else {
		expect_false(grepl("reference: ", line, fixed = TRUE), info = paste(info, line))
	}
	invisible(line)
}

wrp_expect_all_verbs = function(inf, label, procedure = edi_wald()) {
	se = inf$compute_se(procedure = procedure)
	line = wrp_expect_resolved(se, paste(label, "se"))
	# compute_se() has no reference distribution
	expect_true(grepl("df = \"not_applicable\"", line, fixed = TRUE), info = label)
	pv = inf$compute_pval(procedure = procedure)
	ci = inf$compute_ci(procedure = procedure)
	wrp_expect_resolved(pv, paste(label, "pval"))
	wrp_expect_resolved(ci, paste(label, "ci"))
	# the three verbs resolve "auto" to the same se
	expect_identical(procedure_used(se)$args$se, procedure_used(ci)$args$se, info = label)
	expect_identical(procedure_used(pv)$args$se, procedure_used(ci)$args$se, info = label)
	expect_identical(procedure_used(pv)$args$df, procedure_used(ci)$args$df, info = label)
	invisible(list(se = se, pval = pv, ci = ci))
}

test_that("tier 1: InferenceContinOLS on a unit and a cluster design prints the resolved se / df and the df's reference", {
	skip_on_cran()
	inf = InferenceContinOLS$new(rse_lin_unit_design("continuous"), verbose = FALSE)
	r = wrp_expect_all_verbs(inf, "OLS unit")
	if (identical(procedure_used(r$ci)$args$df, "bell_mccaffrey")) {
		expect_match(wrp_proc_line(r$ci), "reference: t\\([0-9.]+\\)")
	}
	# explicit choices print as given (a rule df also prints its reference; a numeric df prints no reference)
	wrp_expect_all_verbs(inf, "OLS HC1 residual", edi_wald(se = "HC1", df = "residual"))
	expect_match(wrp_proc_line(inf$compute_ci(procedure = edi_wald(se = "HC1", df = "residual"))), "reference: t(37)", fixed = TRUE)
	wrp_expect_resolved(inf$compute_ci(procedure = edi_wald(se = "HC3", df = 12)), "OLS HC3 df 12")
	infc = InferenceContinOLS$new(rse_lin_cluster_design("continuous"), verbose = FALSE)
	rc = wrp_expect_all_verbs(infc, "OLS cluster")
	wrp_expect_all_verbs(infc, "OLS cluster CR1 clusters", edi_wald(se = "CR1", df = "clusters"))
	expect_match(wrp_proc_line(infc$compute_ci(procedure = edi_wald(se = "CR1", df = "clusters"))), "reference: t(7)", fixed = TRUE)
})

test_that("tier 2: InferenceIncidLogRegr prints the resolved se / df; a normal df prints no extra reference", {
	skip_on_cran()
	skip_without_glm_sandwich_parts()
	inf = rse_glm_new("InferenceIncidLogRegr", rse_glm_unit_design("InferenceIncidLogRegr"))
	wrp_expect_all_verbs(inf, "LogRegr")
	wrp_expect_all_verbs(inf, "LogRegr HC0", edi_wald(se = "HC0"))
})

test_that("InferenceCountNegBin: nuisance is hidden at \"held_fixed\" and printed when \"estimated\"", {
	skip_on_cran()
	skip_without_glm_sandwich_parts()
	d = rse_glm_data("unit")
	des = DesignFixedTestFixture$new(n = nrow(d), response_type = "count", verbose = FALSE)
	rse_glm_fill(des, data.frame(x = d$x), d$w, d$yc)
	inf = rse_glm_new("InferenceCountNegBin", des)
	r = wrp_expect_all_verbs(inf, "NegBin")
	for (q in r) {
		expect_identical(procedure_used(q)$args$nuisance, "held_fixed")
		expect_false(grepl("nuisance", wrp_proc_line(q), fixed = TRUE))
	}
	held = inf$compute_ci(procedure = edi_wald(se = "HC1", nuisance = "held_fixed"))
	expect_false(grepl("nuisance", wrp_proc_line(held), fixed = TRUE))
	for (se in c("HC0", "HC1")) {
		p = edi_wald(se = se, nuisance = "estimated")
		est = wrp_expect_all_verbs(inf, paste("NegBin estimated", se), p)
		for (q in est) {
			expect_identical(procedure_used(q)$args$nuisance, "estimated")
			expect_true(grepl("nuisance = \"estimated\"", wrp_proc_line(q), fixed = TRUE))
			expect_identical(attr(q, "diagnostics")$nuisance, "estimated")
		}
	}
})

test_that("InferenceAllSimpleMeanDiffPooledVar prints its resolved se / df (classical + residual per DECISION-v1.1.0-TODO-295 once TODO-10 applies)", {
	skip_on_cran()
	inf = InferenceAllSimpleMeanDiffPooledVar$new(rse_lin_unit_design("continuous"), verbose = FALSE)
	r = wrp_expect_all_verbs(inf, "PooledVar")
	if (identical(procedure_used(r$ci)$args$df, "residual")) {
		expect_match(wrp_proc_line(r$ci), "reference: t(38)", fixed = TRUE)
	}
})

test_that("the class's own SE: se = \"class_default\" prints as such, on OLS and on a class with no sandwich type", {
	skip_on_cran()
	inf = InferenceContinOLS$new(rse_lin_unit_design("continuous"), verbose = FALSE)
	r = wrp_expect_all_verbs(inf, "OLS class_default", edi_wald(se = "class_default"))
	expect_true(grepl("se = \"class_default\", df = \"class_default\"", wrp_proc_line(r$ci), fixed = TRUE))
	# the p-value's test statistic carries the class's own reference, which prints (t(n - p) = t(37) here)
	expect_match(wrp_proc_line(r$pval), "reference: t(37)", fixed = TRUE)
	# a class whose "auto" is its own SE (no sandwich type in the registry for it)
	d = rse_lin_unit_data()
	des = DesignFixedTestFixture$new(n = nrow(d), response_type = "ordinal", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x = d$x))
	des$overwrite_all_subject_assignments(d$w)
	des$add_all_subject_responses(as.integer(cut(d$y, stats::quantile(d$y, c(0, 1 / 3, 2 / 3, 1)), include.lowest = TRUE)))
	# (InferenceOrdinalPropOddsRegr shipped with tier 3, v1.1.0-TODO-294 TODO-5; the ridit class has no sandwich type)
	ord = suppressWarnings(InferenceOrdinalRidit$new(des, verbose = FALSE))
	ro = wrp_expect_all_verbs(ord, "Ridit")
	expect_identical(procedure_used(ro$ci)$args$se, "class_default")
	expect_true(grepl("se = \"class_default\"", wrp_proc_line(ro$ci), fixed = TRUE))
})

test_that("get_summary(procedure = edi_wald()) shows the resolved spec and the treatment's numeric reference df", {
	skip_on_cran()
	inf = InferenceContinOLS$new(rse_lin_unit_design("continuous"), verbose = FALSE)
	out = capture.output(tab <- inf$get_summary(procedure = edi_wald()))
	ci = inf$compute_ci(procedure = edi_wald())
	sp = procedure_used(ci)
	expect_identical(tab["treatment", "procedure"], format(sp))
	expect_false(grepl("\"auto\"", tab["treatment", "procedure"], fixed = TRUE))
	if (is.character(sp$args$df) && !(sp$args$df %in% c("normal", "class_default"))) {
		# the note names the df rule and the treatment's number (its wording is the summary's own)
		num = sprintf("%.3g", attr(ci, "diagnostics")$df)
		expect_true(any(grepl(sp$args$df, out, fixed = TRUE) & grepl(num, out, fixed = TRUE)), info = paste(out, collapse = "\n"))
	}
})

# DECISION-v1.1.0-TODO-294w (b): the class's own Wald and the jackknife-Wald record the reference they used, so the
# interval prints the same reference as the p-value; an interval with no single t / normal reference records nothing.
wrp_reference = function(r) {
	m = regmatches(wrp_proc_line(r), regexpr("reference: [^,]+$", wrp_proc_line(r)))
	if (length(m)) m else NA_character_
}

test_that("the class's own Wald: the interval prints the same reference as the p-value, or none where it has no single one", {
	skip_on_cran()
	p = edi_wald(se = "class_default")
	ols = InferenceContinOLS$new(rse_lin_unit_design("continuous"), verbose = FALSE)
	ci = ols$compute_ci(procedure = p); pv = ols$compute_pval(procedure = p)
	expect_identical(wrp_reference(ci), "reference: t(37)")
	expect_identical(wrp_reference(ci), wrp_reference(pv))
	expect_identical(attr(ci, "diagnostics")$df_type, "class_default")
	expect_identical(attr(ci, "diagnostics")$df, 37)
	# the jackknife-Wald: interval and p-value agree
	jp = edi_wald(se = "jackknife")
	expect_identical(wrp_reference(ols$compute_ci(procedure = jp)), wrp_reference(ols$compute_pval(procedure = jp)))
	expect_false(is.na(wrp_reference(ols$compute_ci(procedure = jp))))
	skip_without_glm_sandwich_parts()
	# a normal-reference class
	lr = rse_glm_new("InferenceIncidLogRegr", rse_glm_unit_design("InferenceIncidLogRegr"))
	ci = lr$compute_ci(procedure = p)
	expect_identical(wrp_reference(ci), "reference: normal")
	expect_identical(wrp_reference(ci), wrp_reference(lr$compute_pval(procedure = p)))
	expect_identical(attr(ci, "diagnostics")$df, Inf)
	# no single reference: Poisson's design-conservative union and the log-scale risk ratio print as before
	for (cl in c("InferenceCountPoisson", "InferenceIncidGCompRiskRatio")) {
		inf = rse_glm_new(cl, rse_glm_unit_design(cl))
		ci = inf$compute_ci(procedure = p)
		expect_true(is.na(wrp_reference(ci)), info = cl)
		expect_true(is.na(wrp_reference(inf$compute_pval(procedure = p))), info = cl)
		expect_null(attr(ci, "diagnostics")$df, info = cl)
	}
})
