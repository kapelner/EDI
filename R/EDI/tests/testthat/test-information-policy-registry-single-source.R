# v1.1.0-TODO-313 (a), (b): one source of truth for the information matrix. Which matrix each procedure uses is
# registry data (EDI_INFORMATION_POLICY), what each class's hooks return is registry data
# (EDI_INFERENCE_INFORMATION_PROVENANCE), and what a class offers is derived from the provenance
# (edi_information_offers_fisher(), edi_information_offered()). These checks are static (over R/*.R) plus a few
# live consistency checks; the numerical label test is test-information-provenance-labels.R.

info_policy_r_dir = function() {
	d = test_path("..", "..", "R")
	if (!dir.exists(d)) skip("package R/ sources not available (installed-package test run)")
	d
}

# code lines of every R source, with roxygen and comment lines (and trailing comments) dropped
info_policy_code_lines = function() {
	files = list.files(info_policy_r_dir(), pattern = "\\.R$", full.names = TRUE)
	files = files[basename(files) != "RcppExports.R"]
	out = list()
	for (f in files) {
		x = readLines(f, warn = FALSE)
		keep = !grepl("^\\s*#", x)
		code = sub("\\s#[^\"']*$", "", x)
		out[[basename(f)]] = data.frame(line = which(keep), text = code[keep], stringsAsFactors = FALSE)
	}
	out
}

info_policy_hits = function(pattern, exclude_files = character(), allow = character()) {
	cl = info_policy_code_lines()
	hits = character()
	for (f in setdiff(names(cl), exclude_files)) {
		d = cl[[f]]
		m = grepl(pattern, d$text, perl = TRUE)
		if (length(allow)) m = m & !Reduce(`|`, lapply(allow, function(a) grepl(a, d$text, fixed = TRUE)), init = FALSE)
		if (any(m)) hits = c(hits, sprintf("%s:%d: %s", f, d$line[m], trimws(d$text[m])))
	}
	hits
}

test_that("no literal information choice is passed to the information machinery outside the registry", {
	# a literal source handed to get_information_matrix() / evaluate_information_at() (the Wald SE used to pass "observed")
	expect_identical(info_policy_hits("(preference|source)\\s*=\\s*\"(fisher|observed|legacy)\"",
		exclude_files = "inference_class_registry.R"), character())
	# a hard-wired default source ("auto" -> "fisher" / "observed" now comes from edi_information_class_default())
	expect_identical(info_policy_hits("return\\(\\s*\"(fisher|observed|legacy)\"\\s*\\)",
		exclude_files = "inference_class_registry.R"), character())
	# a hard-wired list of offered preferences (the class-support `information` fields and the KK pass-through)
	expect_identical(info_policy_hits("c\\(\\s*\"auto\",\\s*(\"fisher\",\\s*)?\"observed\"\\s*\\)",
		exclude_files = "inference_class_registry.R"), character())
	# a direct call of a class's information hook: only get_information_matrix() resolves hooks (the KK OLS
	# get_likelihood_components() reports the Hessian itself, which is the observed information by definition)
	expect_identical(info_policy_hits("spec\\$(fisher_information|observed_information|information)\\(",
		exclude_files = "inference_ext_information_matrix.R",
		allow = "hessian = -spec$observed_information(spec$full_fit)"), character())
})

test_that("supports_fisher_information() is derived from the registry, never overridden per class", {
	defs = info_policy_hits("supports_fisher_information\\s*=\\s*function")
	expect_length(defs, 1L)
	expect_match(defs, "^inference_all_abstract_asymp_lik\\.R:")
	expect_identical(info_policy_hits("get_score_test_information_matrix\\s*=\\s*function"),
		grep("inference_ext_information_matrix", info_policy_hits("get_score_test_information_matrix\\s*=\\s*function"), value = TRUE))
})

test_that("every class-support `information` field is read from the provenance", {
	x = readLines(file.path(info_policy_r_dir(), "unified_api_class_support.R"), warn = FALSE)
	info = grep("^\\tinformation(_by_estimand)? = ", x, value = TRUE)
	literal = info[!grepl("edi_information_offered", info) & !grepl("^\\tinformation = \"auto\",$", info)]
	expect_identical(literal, character())
	sup = EDI:::EDI_UNIFIED_CLASS_SUPPORT
	for (cl in names(EDI:::EDI_INFERENCE_INFORMATION_PROVENANCE)) {
		if (is.null(sup[[cl]]) || identical(sup[[cl]]$information, "auto")) next
		expect_identical(sup[[cl]]$information, EDI:::edi_information_offered(cl), label = cl)
		expect_identical("fisher" %in% sup[[cl]]$information, EDI:::edi_information_offers_fisher(cl), label = cl)
	}
})

test_that("the policy table states the information rules (DECISION-v1.0.6-TODO-215a as amended by -313b)", {
	pol = EDI:::EDI_INFORMATION_POLICY
	# DECISION-v1.1.0-TODO-313b: observed by default, the Fisher hook at the MLE on request
	for (p in c("wald_se", "wald_test", "wald_ci")) {
		expect_identical(pol[[p]]$matrix, "observed")
		expect_identical(pol[[p]]$evaluated_at, "mle")
		expect_true(pol[[p]]$user_choice)
	}
	expect_identical(pol$score_test$matrix, "class_default")
	expect_identical(pol$score_test$evaluated_at, "null_fit")
	expect_identical(pol$score_ci$evaluated_at, "null_fit_per_delta")
	expect_true(pol$score_test$user_choice)
	for (p in names(pol)) expect_true(pol[[p]]$evaluated_at %in% EDI:::EDI_INFORMATION_EVALUATION_POINTS, label = p)
	expect_identical(EDI:::edi_information_source_for("wald_se"), "observed")
	expect_null(EDI:::edi_information_source_for("score_test"))
	expect_identical(EDI:::edi_information_class_default(TRUE, TRUE), "fisher")
	expect_identical(EDI:::edi_information_class_default(FALSE, TRUE), "observed")
	expect_identical(EDI:::edi_information_class_default(FALSE, FALSE), "legacy")
})

test_that("the provenance decides what a class offers, and only expected / everywhere-equal Fisher hooks qualify", {
	prov = EDI:::EDI_INFERENCE_INFORMATION_PROVENANCE
	for (cl in names(prov)) {
		p = prov[[cl]]
		qualifies = p$fisher == "expected" || (p$fisher == "equal_by_theory" && identical(p$equal_where, "everywhere"))
		expect_identical(EDI:::edi_information_offers_fisher(cl), qualifies && is.na(p$fisher_offer_withheld), label = cl)
		# a class whose observed and expected agree only at the MLE is not treated as having expected information
		if (identical(p$equal_where, "at_mle_only") && p$fisher == "equal_by_theory") expect_false(EDI:::edi_information_offers_fisher(cl), label = cl)
	}
	# the registry record carries the provenance, and a user subclass inherits its parent's
	expect_identical(EDI:::get_inference_class_metadata("InferenceCountPoisson")$information_provenance, prov$InferenceCountPoisson)
	expect_true(EDI:::edi_information_offers_fisher(c("MyPoissonSubclass", "InferenceCountPoisson", "Inference")))
	expect_false(EDI:::edi_information_offers_fisher(c("InferenceSurvivalCoxPHRegr")))
	# the live method agrees with the registry
	skip_on_cran()
	for (cl in c("InferenceCountPoisson", "InferencePropBetaRegr", "InferenceCountNegBin", "InferenceContinOLS")) {
		inf = unified_api_fixture_object(cl)
		expect_identical(inf$.__enclos_env__$private$supports_fisher_information(), EDI:::edi_information_offers_fisher(cl), label = cl)
	}
})

test_that("equal-by-theory classes accept fisher and observed with identical results and say so (DECISION-v1.1.0-TODO-313a)", {
	skip_on_cran()
	seven = c("InferenceContinOLS", "InferenceContinLin", "InferenceContinKKOLSOneLik", "InferenceIncidKKCondLogitOneLik",
		"InferenceIncidKKCondLogitGLMMIVWC", "InferenceIncidKKCondLogitGLMMOneLik", "InferenceOrdinalAdjCatLogitRegr")
	for (cl in c(seven, "InferenceCountPoisson", "InferenceIncidLogRegr")) {
		expect_true("fisher" %in% EDI:::EDI_UNIFIED_CLASS_SUPPORT[[cl]]$information, label = cl)
		expect_true(EDI:::edi_information_offers_fisher(cl), label = cl)
		inf = unified_api_fixture_object(cl)
		pf = suppressWarnings(inf$compute_pval(delta = 0.1, procedure = edi_asymp(test = "score", information = "fisher")))
		po = suppressWarnings(inf$compute_pval(delta = 0.1, procedure = edi_asymp(test = "score", information = "observed")))
		expect_equal(as.numeric(pf), as.numeric(po), tolerance = 1e-12, label = cl)
		expect_identical(attr(pf, "diagnostics")$information_note, "fisher (equal to the observed information by theory for this class)", label = cl)
		expect_identical(attr(po, "diagnostics")$information_note, "observed (equal to the Fisher information by theory for this class)", label = cl)
		expect_identical(attr(procedure_used(pf), "information_note"), attr(pf, "diagnostics")$information_note, label = cl)
		expect_true(any(grepl("^information: fisher \\(equal to the observed", format(pf))), label = cl)
	}
	inf = unified_api_fixture_object("InferenceContinOLS")
	sp = edi_asymp(test = "score", information = "fisher")
	expect_equal(as.numeric(suppressWarnings(inf$compute_ci(procedure = sp))),
		as.numeric(suppressWarnings(inf$compute_ci(procedure = edi_asymp(test = "score", information = "observed")))), tolerance = 1e-10)
	utils::capture.output(tab <- suppressWarnings(inf$get_summary(procedure = sp)))
	expect_true(any(grepl("^information: fisher \\(equal to the observed information", attr(tab, "notes"))))
	# a class whose two matrices differ carries no note, whichever it used
	beta = unified_api_fixture_object("InferencePropBetaRegr")
	for (i in c("fisher", "observed")) {
		r = suppressWarnings(beta$compute_pval(procedure = edi_asymp(test = "score", information = i)))
		expect_identical(attr(r, "diagnostics")$information_source_used, i)
		expect_null(attr(r, "diagnostics")$information_note)
		expect_null(attr(procedure_used(r), "information_note"))
	}
	expect_null(EDI:::edi_information_equality_note("InferencePropBetaRegr", "fisher"))
	expect_null(EDI:::edi_information_equality_note("InferenceCountPoisson", "legacy"))
})

test_that("every provenance records what its expected information conditions on (owner request 2026-12-12)", {
	prov = EDI:::EDI_INFERENCE_INFORMATION_PROVENANCE
	for (cl in names(prov)) {
		p = prov[[cl]]
		expect_true(p$expected_conditioning %in% EDI:::EDI_INFORMATION_EXPECTED_CONDITIONING, label = cl)
		has_expected = any(c(p$fisher, p$observed, p$legacy) %in% c("expected", "equal_by_theory"))
		expect_identical(p$expected_conditioning, if (has_expected) "covariates" else "not_applicable", label = cl)
	}
	# reserved for the Weibull expected information (v1.4.0-TODO-23)
	expect_false(any(vapply(prov, function(p) identical(p$expected_conditioning, "covariates_and_censoring"), logical(1))))
	bad = utils::modifyList(prov$InferenceCountPoisson, list(expected_conditioning = "not_applicable"))
	expect_error(EDI:::validate_information_provenance(bad, "X"), "expected_conditioning")
	bad$expected_conditioning = NULL
	expect_error(EDI:::validate_information_provenance(bad, "X"), "expected_conditioning")
	expect_error(EDI:::validate_information_provenance(utils::modifyList(prov$InferenceCountNegBin, list(expected_conditioning = "covariates")), "X"),
		"expected_conditioning")
})
