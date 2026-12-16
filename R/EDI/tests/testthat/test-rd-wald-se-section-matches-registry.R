# hc_sandwich_standard_errors_all_classes.md TODO-9: every inference class's help page carries a generated
# "Wald standard errors" section (rd_wald_se_section(), appended by rd_small_sample_section()): its robust-SE tier
# (the sandwich-SE plan's tiers 1-4, not the likelihood tier of the inference registry), the edi_wald(se = ) values
# it accepts and refuses, and what se = "auto" / df = "auto" resolve to. This test checks that the section agrees
# with the robust-SE registry (EDI_INFERENCE_ROBUST_SE_PROPERTIES) and the class-support table
# (EDI_UNIFIED_CLASS_SUPPORT) for one class per case, that it renders for every class page, and that the tier
# derivation still matches the registry.

rwss_facts = function(cl) EDI:::rd_wald_se_facts(cl)
rwss_entry = function(cl) EDI:::EDI_INFERENCE_ROBUST_SE_PROPERTIES[[cl]]
rwss_support = function(cl) EDI:::EDI_UNIFIED_CLASS_SUPPORT[[cl]]
rwss_text = function(cl) paste(EDI:::rd_wald_se_section(cl), collapse = "\n")

test_that("tier 1 (InferenceContinOLS): every sandwich type accepted, auto = the registry's ruled default", {
	cl = "InferenceContinOLS"; f = rwss_facts(cl); e = rwss_entry(cl)
	expect_identical(f$tier, "1")
	expect_identical(e$sandwich_fit, "ols")
	expect_setequal(f$accepted, rwss_support(cl)$wald_se_types)
	expect_true(all(c("classical", "HC0", "HC2", "HC5", "HC4m", "CR1", "CR2b") %in% f$accepted))
	expect_length(f$refused_pending, 0L)
	expect_true("bootstrap" %in% f$refused_other)
	expect_identical(f$auto_unit$se, e$se_type_default)
	expect_identical(f$auto_unit$df, e$df_type_default)
	expect_identical(f$auto_cluster$se, e$cr_type_default)
	expect_identical(f$auto_cluster$df, e$cr_df_type_default)
	expect_identical(unname(f$explicit_df["HC2"]), "bell_mccaffrey")
	expect_identical(unname(f$explicit_df["CR1"]), "clusters")
	txt = rwss_text(cl)
	expect_match(txt, "Robust-SE tier:} 1 (linear model", fixed = TRUE)
	expect_match(txt, sprintf("\\code{\"%s\"}, with \\code{df = \"auto\"} giving \\code{\"%s\"} on a design without clusters",
		e$se_type_default, e$df_type_default), fixed = TRUE)
	expect_match(txt, "\\link{edi_wald}", fixed = TRUE)
	expect_no_match(txt, "vignette", fixed = TRUE)
})

test_that("tier 2 (InferenceIncidLogRegr): GLM sandwich, auto HC2 with the registry's df", {
	cl = "InferenceIncidLogRegr"; f = rwss_facts(cl); e = rwss_entry(cl)
	expect_identical(f$tier, "2")
	expect_identical(e$sandwich_fit, "glm")
	expect_setequal(f$accepted, rwss_support(cl)$wald_se_types)
	expect_false("residual" %in% f$df_accepted)
	expect_identical(f$auto_unit$se, e$se_type_default)
	expect_identical(f$auto_unit$df, e$df_type_default)
	expect_identical(f$auto_cluster$se, e$cr_type_default)
	expect_match(rwss_text(cl), "Robust-SE tier:} 2 (GLM", fixed = TRUE)
})

test_that("InferenceAllSimpleMeanDiffPooledVar: pooled 'classical' + residual df, its own Wald on clusters (DECISION-v1.1.0-TODO-295)", {
	cl = "InferenceAllSimpleMeanDiffPooledVar"; f = rwss_facts(cl); e = rwss_entry(cl)
	expect_identical(f$tier, "1")
	expect_identical(f$own_se, "pooled")
	expect_identical(f$auto_unit, list(se = e$se_type_default, df = e$df_type_default))
	expect_identical(f$auto_unit, list(se = "classical", df = "residual"))
	# cr_type_default "pooled" is not an se value, so auto falls back to the class's own SE on cluster designs
	expect_false(e$cr_type_default %in% f$accepted)
	expect_identical(f$auto_cluster, list(se = "class_default", df = "class_default"))
	txt = rwss_text(cl)
	expect_match(txt, "the pooled two-sample variance", fixed = TRUE)
	expect_match(txt, "\\code{\"classical\"}, with \\code{df = \"auto\"} giving \\code{\"residual\"}", fixed = TRUE)
})

test_that("tier 3 (InferenceOrdinalPropOddsRegr): HC0 / HC1 and CR0 / CR1 accepted, no leverage types", {
	# v1.1.0-TODO-294 TODO-5: tier 3 shipped (sandwich_fit "likelihood")
	cl = "InferenceOrdinalPropOddsRegr"; f = rwss_facts(cl); e = rwss_entry(cl)
	expect_identical(f$tier, "3")
	expect_identical(e$sandwich_fit, "likelihood")
	expect_setequal(f$accepted, rwss_support(cl)$wald_se_types)
	expect_true(all(c("classical", "HC0", "HC1", "CR0a", "CR0b", "CR1") %in% f$accepted))
	expect_length(f$refused_pending, 0L)
	expect_true(all(c("HC2", "HC3", "CR2b") %in% f$refused_other))
	# the tier-3 flip (TODO-10's rollout): HC1 + normal, CR1 + t(G - 1) on cluster / KK-pair designs
	expect_identical(f$auto_unit, list(se = "HC1", df = "normal"))
	expect_identical(f$auto_cluster, list(se = "CR1", df = "clusters"))
	expect_identical(EDI:::rd_wald_se_tier(rwss_entry("InferenceContinRobustRegr")), "3")
	expect_false("classical" %in% rwss_facts("InferenceContinRobustRegr")$accepted)
})

test_that("the tier derivation matches the registry and the section renders for every class page", {
	props = EDI:::EDI_INFERENCE_ROBUST_SE_PROPERTIES
	# The only class whose tier is inferred from "all seven HC types apply" without a shipped sandwich_fit
	# (rd_wald_se_tier() calls it tier 1) must be least squares; a new unshipped GLM class would need a rule.
	all_hc_no_fit = names(Filter(function(e) is.na(e$sandwich_fit) && setequal(e$hc_types_applicable, EDI:::EDI_HC_SE_TYPES), props))
	expect_setequal(all_hc_no_fit, "InferenceContinKKOLSOneLik")
	# Every class that carries the generated help sections (the @eval rd_small_sample_section() tags).
	src = list.files(test_path("..", "..", "R"), pattern = "[.]R$", full.names = TRUE)
	skip_if(!length(src), "package R sources not available")
	tags = unlist(lapply(src, function(p) regmatches(readLines(p, warn = FALSE), regexpr("rd_small_sample_section\\(\"[A-Za-z0-9]+\"\\)", readLines(p, warn = FALSE)))))
	classes = setdiff(unique(sub("^.*\\(\"([A-Za-z0-9]+)\"\\)$", "\\1", tags)), "InferenceXxx")
	expect_gt(length(classes), 80L)
	for (cl in classes) {
		txt = expect_no_error(EDI:::rd_wald_se_section(cl))
		expect_identical(txt[1L], "@section Wald standard errors:", info = cl)
		f = rwss_facts(cl)
		expect_setequal(f$accepted, rwss_support(cl)$wald_se_types)
		expect_setequal(c(f$accepted, f$refused_pending, f$refused_other), EDI:::EDI_UNIFIED_SE_VALUES)
	}
})

test_that("the section is valid Rd", {
	skip_if_not_installed("roxygen2")
	for (cl in c("InferenceContinOLS", "InferenceOrdinalPropOddsRegr", "InferenceIncidNewcombeRiskDiff")) {
		block = paste0("#' Title\n#'\n#' Description.\n", paste0("#' ", EDI:::rd_wald_se_section(cl), collapse = "\n"), "\n#' @name rwss_probe\nNULL\n")
		rd = roxygen2::roc_proc_text(roxygen2::rd_roclet(), block)[["rwss_probe.Rd"]]
		f = tempfile(fileext = ".Rd"); on.exit(unlink(f), add = TRUE)
		writeLines(format(rd), f)
		chk = tools::checkRd(f)
		expect_length(chk, 0L)
	}
})
