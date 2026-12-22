# v1.1.0-TODO-294 (hc_sandwich_standard_errors_all_classes.md) TODO-4, tests 3 and 7 for tier 2: the GLM and
# G-computation classes take every HC / CR type through edi_wald(se = , df = ), checked against the registry (class
# support generated from the robust-SE registry, the cluster_design predicate, the se / df pair rule); df = "auto"
# follows se (the normal for every HC type and "classical", Bell-McCaffrey for CR2a / CR2b, G - 1 for the other CR
# types); the OLS-only df rules are refused; the sandwich is memoized per se.

test_that("the tier-2 class support lists every HC / CR type and the GLM df rules, generated from the registry", {
	for (cl in names(RSE_GLM_CLASSES)) {
		sup = EDI:::EDI_UNIFIED_CLASS_SUPPORT[[cl]]
		e = EDI:::EDI_INFERENCE_ROBUST_SE_PROPERTIES[[cl]]
		expect_identical(e$sandwich_fit, "glm", info = cl)
		expect_setequal(e$hc_types_supported, EDI:::EDI_HC_SE_TYPES)
		expect_setequal(e$cr_types_supported, EDI:::EDI_CR_SE_TYPES)
		expect_true(all(c("class_default", "classical", EDI:::EDI_HC_SE_TYPES, "CR0a", "CR0b", "CR1", "CR2a", "CR2b", "CR3") %in% sup$wald_se_types), info = cl)
		expect_true(all(c("class_default", "bell_mccaffrey", "clusters", "normal") %in% sup$wald_df_types), info = cl)
		expect_false(any(c("residual", "imbens_kolesar") %in% sup$wald_df_types), info = cl)
		live = EDI:::edi_unified_wald_registry_support(cl, sup$capabilities)
		expect_identical(sup$wald_se_types, live$wald_se_types, info = cl)
		expect_identical(sup$wald_df_types, live$wald_df_types, info = cl)
	}
	# NegBin, theta held at its estimate (DECISION-v1.1.0-TODO-294f)
	expect_identical(EDI:::EDI_INFERENCE_ROBUST_SE_PROPERTIES$InferenceCountNegBin$sandwich_fit, "glm")
	expect_true(all(c("classical", "HC3", "CR2b") %in% EDI:::EDI_UNIFIED_CLASS_SUPPORT$InferenceCountNegBin$wald_se_types))
})

test_that("every accepted se runs and records its resolved se and df; df = \"auto\" follows se", {
	skip_on_cran()
	skip_without_glm_sandwich_parts()
	auto_df = c(classical = "normal", HC0 = "normal", HC1 = "normal", HC2 = "normal", HC3 = "normal", HC4 = "normal",
		HC4m = "normal", HC5 = "normal", CR0a = "clusters", CR0b = "clusters", CR1 = "clusters", CR2a = "bell_mccaffrey",
		CR2b = "bell_mccaffrey", CR3 = "clusters")
	for (cl in c("InferenceIncidLogRegr", "InferenceIncidGCompRiskRatio")) for (dk in c("unit", "cluster")) {
		inf = rse_glm_new(cl, rse_glm_design(cl, dk))
		ses = if (identical(dk, "unit")) c("classical", EDI:::EDI_HC_SE_TYPES) else c("classical", "HC0", "HC1", "HC2", "HC3", "CR0a", "CR0b", "CR1", "CR2a", "CR2b", "CR3")
		for (se in ses) {
			info = paste(cl, dk, se)
			p = inf$compute_pval(procedure = edi_wald(se = se))
			expect_identical(procedure_used(p)$args$se, se, info = info)
			expect_identical(procedure_used(p)$args$df, auto_df[[se]], info = info)
			expect_true(is.finite(as.numeric(p)), info = info)
			expect_true(all(is.finite(as.numeric(inf$compute_ci(procedure = edi_wald(se = se, df = 12))))), info = info)
		}
		# HC2 with an explicit Bell-McCaffrey df (working-independence, every unit its own cluster)
		p = inf$compute_pval(procedure = edi_wald(se = "HC2", df = "bell_mccaffrey"))
		expect_true(is.finite(test_statistic(p)$df), info = paste(cl, dk))
	}
})

test_that("unsupported values are refused with the tier / pair reason", {
	skip_on_cran()
	unit = rse_glm_new("InferenceIncidLogRegr", rse_glm_unit_design("InferenceIncidLogRegr"))
	clus = rse_glm_new("InferenceIncidLogRegr", rse_glm_cluster_design("InferenceIncidLogRegr"))
	# CR types need a cluster design; HC4 / HC4m / HC5 a design without clusters
	expect_error(unit$compute_se(procedure = edi_wald(se = "CR1")), class = "edi_unsupported_procedure")
	for (se in c("HC4", "HC4m", "HC5")) expect_error(clus$compute_se(procedure = edi_wald(se = se)), class = "edi_unsupported_procedure")
	# the OLS-only df rules
	expect_error(unit$compute_pval(procedure = edi_wald(se = "HC0", df = "residual")), class = "edi_unsupported_procedure")
	expect_error(clus$compute_pval(procedure = edi_wald(se = "CR2", df = "imbens_kolesar")), class = "edi_unsupported_procedure")
	# illegal pairs
	expect_error(unit$compute_pval(procedure = edi_wald(se = "HC0", df = "bell_mccaffrey")), class = "edi_unsupported_procedure")
	expect_error(clus$compute_pval(procedure = edi_wald(se = "HC1", df = "clusters")), class = "edi_unsupported_procedure")
	# beta regression (tier 3) has shipped: HC0 is available, HC2 (which needs a hat matrix) is not
	d = rse_glm_unit_data()
	des = DesignFixedTestFixture$new(n = nrow(d), response_type = "proportion", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x = d$x)); des$overwrite_all_subject_assignments(d$w); des$add_all_subject_responses(d$yp)
	br = rse_glm_new("InferencePropBetaRegr", des)
	expect_true(is.finite(as.numeric(br$compute_se(procedure = edi_wald(se = "HC0")))))
	expect_error(br$compute_se(procedure = edi_wald(se = "HC2")), class = "edi_unsupported_procedure")
})

test_that("a log-binomial MLE on the boundary gives NA for every sandwich type, with the class's reason", {
	skip_on_cran()
	skip_without_glm_sandwich_parts()
	inf = rse_glm_new("InferenceIncidLogBinomial", rse_glm_pair_design("InferenceIncidLogBinomial"))
	for (se in c("classical", "HC0", "HC3", "CR2b")) {
		v = suppressWarnings(as.numeric(inf$compute_se(procedure = edi_wald(se = se))))
		expect_true(is.na(v), info = se)
		expect_warning(inf$compute_ci(procedure = edi_wald(se = se)), "wald_mle_on_parameter_space_boundary")
	}
})

test_that("the sandwich is memoized per se: a df-only change reuses it", {
	skip_on_cran()
	skip_without_glm_sandwich_parts()
	inf = rse_glm_new("InferenceCountPoisson", rse_glm_cluster_design("InferenceCountPoisson"))
	ns = asNamespace("EDI")
	orig = get("hc_meat_cpp", envir = ns)
	calls = 0L
	counting = function(...) { calls <<- calls + 1L; orig(...) }
	unlockBinding("hc_meat_cpp", ns); assign("hc_meat_cpp", counting, envir = ns); lockBinding("hc_meat_cpp", ns)
	on.exit({ unlockBinding("hc_meat_cpp", ns); assign("hc_meat_cpp", orig, envir = ns); lockBinding("hc_meat_cpp", ns) })
	a = as.numeric(inf$compute_ci(procedure = edi_wald(se = "CR2")))
	n1 = calls
	b = as.numeric(inf$compute_ci(procedure = edi_wald(se = "CR2", df = "clusters")))
	c2 = as.numeric(inf$compute_ci(procedure = edi_wald(se = "CR2")))
	expect_identical(calls, n1)
	expect_identical(a, c2)
	expect_false(identical(a, b))
	inf$compute_se(procedure = edi_wald(se = "HC3"))
	expect_identical(calls, n1 + 1L)
})
