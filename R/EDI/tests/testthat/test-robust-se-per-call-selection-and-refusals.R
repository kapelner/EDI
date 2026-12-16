# v1.1.0-TODO-294 (hc_sandwich_standard_errors_all_classes.md) TODO-2 / TODO-3, tests 3 and 7 for tier 1: the
# SE and df are per-call arguments of edi_wald() checked against the registry (class support generated from
# the robust-SE registry, the cluster_design predicate, the se / df pair rule), memoized on the resolved spec;
# unsupported values are refused with the registry's reason and leave the object as it was.

rse_engine_counter = function(code) {
	ns = asNamespace("EDI")
	orig = get("hc_meat_cpp", envir = ns)
	calls = 0L
	counting = function(...) { calls <<- calls + 1L; orig(...) }
	unlockBinding("hc_meat_cpp", ns); assign("hc_meat_cpp", counting, envir = ns); lockBinding("hc_meat_cpp", ns)
	on.exit({ unlockBinding("hc_meat_cpp", ns); assign("hc_meat_cpp", orig, envir = ns); lockBinding("hc_meat_cpp", ns) })
	force(code)
	calls
}

test_that("the class support lists the sandwich values from the registry, and only for classes whose tier shipped", {
	for (cl in names(RSE_LIN_CLASSES)) {
		sup = EDI:::EDI_UNIFIED_CLASS_SUPPORT[[cl]]
		e = EDI:::EDI_INFERENCE_ROBUST_SE_PROPERTIES[[cl]]
		expect_identical(e$sandwich_fit, "ols", info = cl)
		expect_setequal(e$hc_types_supported, EDI:::EDI_HC_SE_TYPES)
		expect_setequal(e$cr_types_supported, EDI:::EDI_CR_SE_TYPES)
		expect_true(all(c("class_default", "classical", EDI:::EDI_HC_SE_TYPES, "CR0a", "CR0b", "CR1", "CR2a", "CR2b", "CR3") %in% sup$wald_se_types), info = cl)
		expect_setequal(sup$wald_df_types, c("class_default", "bell_mccaffrey", "imbens_kolesar", "clusters", "residual", "normal"))
		# the generated table and the live rule agree
		live = EDI:::edi_unified_wald_registry_support(cl, sup$capabilities)
		expect_identical(sup$wald_se_types, live$wald_se_types, info = cl)
		expect_identical(sup$wald_df_types, live$wald_df_types, info = cl)
	}
	# every other class still lists only its own SE (and the jackknife)
	# (tier 2, v1.1.0-TODO-294 TODO-4: RSE_GLM_CLASSES, checked in test-robust-se-glm-per-call-selection-and-refusals.R)
	# (tier 4, v1.1.0-TODO-294 TODO-6: the sandwich_fit "cluster" classes, checked in test-robust-se-df-parity-cluster-tier.R)
	tier4 = names(Filter(function(e) identical(e$sandwich_fit, "cluster"), EDI:::EDI_INFERENCE_ROBUST_SE_PROPERTIES))
	# (tier 3, v1.1.0-TODO-294 TODO-5: EDI_ROBUST_SE_TIER3_CLASSES, checked in test-robust-se-df-parity-likelihood-tier.R)
	for (cl in setdiff(names(EDI:::EDI_UNIFIED_CLASS_SUPPORT), c(names(RSE_LIN_CLASSES), names(RSE_GLM_CLASSES), "InferenceCountNegBin", tier4, EDI:::EDI_ROBUST_SE_TIER3_CLASSES))) {
		sup = EDI:::EDI_UNIFIED_CLASS_SUPPORT[[cl]]
		expect_true(all(sup$wald_se_types %in% c("class_default", "jackknife")), info = cl)
		expect_identical(sup$wald_df_types, "class_default", info = cl)
	}
	# the studentized resampling specs take the same values (v1.1.0-TODO-294 TODO-7;
	# test-studentized-resampling-se-per-replicate-sandwich.R)
	expect_identical(EDI:::edi_unified_studentized_se_types(EDI:::EDI_UNIFIED_CLASS_SUPPORT$InferenceContinOLS), EDI:::EDI_UNIFIED_CLASS_SUPPORT$InferenceContinOLS$wald_se_types)
})

test_that("every accepted (se, df) pair runs and records its resolved se and df; df = \"auto\" follows se", {
	skip_on_cran()
	expect_auto_df = c(classical = "residual", HC0 = "residual", HC1 = "residual", HC2 = "bell_mccaffrey", HC3 = "residual",
		HC4 = "residual", HC4m = "residual", HC5 = "residual", CR0a = "clusters", CR0b = "clusters", CR1 = "clusters",
		CR2a = "bell_mccaffrey", CR2b = "bell_mccaffrey", CR3 = "clusters", class_default = "class_default")
	for (dk in c("unit", "kk14")) {
		des = if (identical(dk, "unit")) rse_lin_unit_design("continuous") else unified_api_fixture_design("continuous", "kk14")
		inf = rse_lin_new("InferenceContinOLS", des)
		ses = if (identical(dk, "unit")) c("classical", EDI:::EDI_HC_SE_TYPES, "class_default") else
			c("classical", "HC0", "HC1", "HC2", "HC3", "CR0a", "CR0b", "CR1", "CR2a", "CR2b", "CR3", "class_default")
		for (se in ses) {
			p = inf$compute_pval(procedure = edi_wald(se = se))
			expect_identical(procedure_used(p)$args$se, se, info = paste(dk, se))
			expect_identical(procedure_used(p)$args$df, expect_auto_df[[se]], info = paste(dk, se))
			expect_true(is.finite(as.numeric(p)), info = paste(dk, se))
			dfs = if (identical(se, "class_default")) "class_default" else c(
				"normal", "residual", 7.5, Inf,
				if (se %in% c("HC2", "CR2a", "CR2b")) c("bell_mccaffrey", "imbens_kolesar"),
				if (startsWith(se, "CR")) "clusters")
			for (df in dfs) {
				dfv = suppressWarnings(as.numeric(df)); if (!is.na(dfv)) df = dfv
				sp = edi_wald(se = se, df = df)
				ci = inf$compute_ci(procedure = sp)
				s = inf$compute_se(procedure = sp)
				pv = inf$compute_pval(procedure = sp)
				expect_identical(procedure_used(ci)$args$df, df, info = paste(dk, se, df))
				expect_identical(procedure_used(s)$args$se, se, info = paste(dk, se, df))
				expect_true(all(is.finite(as.numeric(ci))) && is.finite(as.numeric(s)) && is.finite(as.numeric(pv)), info = paste(dk, se, df))
				if (is.numeric(df)) expect_equal(test_statistic(pv)$df, df, info = paste(dk, se, df))
				if (identical(df, "normal")) expect_identical(test_statistic(pv)$name, "z")
				# the interval is est -/+ q * SE with the recorded df
				q = if (is.finite(test_statistic(pv)$df)) stats::qt(0.975, test_statistic(pv)$df) else stats::qnorm(0.975)
				if (!identical(se, "class_default")) expect_equal(diff(as.numeric(ci)), 2 * q * as.numeric(s), tolerance = 1e-12, info = paste(dk, se, df))
			}
		}
	}
})

test_that("edi_wald() with no arguments is the ruled default since v1.1.0-TODO-294 TODO-10; se = \"class_default\" is the class's own SE", {
	skip_on_cran()
	for (cl in names(RSE_LIN_CLASSES)) {
		inf = rse_lin_new(cl, rse_lin_unit_design(RSE_LIN_CLASSES[[cl]]))
		r = inf$compute_ci()
		# DECISION-v1.1.0-TODO-294 (tier 1: HC2 + Bell-McCaffrey df) and -295 (the pooled-variance class keeps "classical")
		# and -294t (c): InferenceAllSimpleAverageDiff keeps its own Welch interval on a design without clusters
		want = if (identical(cl, "InferenceAllSimpleMeanDiffPooledVar")) c("classical", "residual") else
			if (identical(cl, "InferenceAllSimpleAverageDiff")) c("class_default", "class_default") else c("HC2", "bell_mccaffrey")
		expect_identical(procedure_used(r)$args$se, want[1L], info = cl)
		expect_identical(procedure_used(r)$args$df, want[2L], info = cl)
		expect_equal(as.numeric(r), as.numeric(inf$compute_ci(procedure = edi_wald(se = want[1L], df = want[2L]))), info = cl)
		own = inf$compute_ci(procedure = edi_wald(se = "class_default"))
		expect_identical(procedure_used(own)$args$df, "class_default", info = cl)
	}
	# DECISION-v1.1.0-TODO-295: the pooled-variance class's "classical" SE is its own (pooled) SE
	pv = rse_lin_new("InferenceAllSimpleMeanDiffPooledVar", rse_lin_unit_design("continuous"))
	expect_equal(as.numeric(pv$compute_se(procedure = edi_wald(se = "classical"))), as.numeric(pv$compute_se()), tolerance = 1e-12)
	expect_equal(as.numeric(pv$compute_ci(procedure = edi_wald(se = "classical"))), as.numeric(pv$compute_ci()), tolerance = 1e-12)
	# its default numbers are the 1.0.x ones
	expect_equal(as.numeric(pv$compute_ci()), as.numeric(pv$compute_ci(procedure = edi_wald(se = "class_default"))), tolerance = 1e-10)
	expect_equal(as.numeric(pv$compute_pval()), as.numeric(pv$compute_pval(procedure = edi_wald(se = "class_default"))), tolerance = 1e-10)
})

test_that("calls alternating SE types are bit-identical; the estimate and other procedures are shared; a df-only change reuses the sandwich", {
	skip_on_cran()
	inf = rse_lin_new("InferenceContinOLS", rse_lin_cluster_design("continuous"))
	a1 = inf$compute_ci(procedure = edi_wald(se = "HC3"))
	b1 = inf$compute_ci(procedure = edi_wald(se = "CR1"))
	a2 = inf$compute_ci(procedure = edi_wald(se = "HC3"))
	b2 = inf$compute_ci(procedure = edi_wald(se = "CR1"))
	expect_identical(as.numeric(a1), as.numeric(a2))
	expect_identical(as.numeric(b1), as.numeric(b2))
	expect_false(isTRUE(all.equal(as.numeric(a1), as.numeric(b1))))
	# the point estimate and the likelihood-ratio p-value do not read se
	est = as.numeric(inf$compute_estimate())
	expect_equal(mean(as.numeric(a1)), est, tolerance = 1e-12)
	expect_equal(mean(as.numeric(b1)), est, tolerance = 1e-12)
	lr = function() suppressWarnings(as.numeric(inf$compute_pval(procedure = edi_asymp(test = "lik_ratio"))), classes = "edi_cluster_independence_warning")
	lr1 = lr()
	invisible(inf$compute_se(procedure = edi_wald(se = "CR3")))
	expect_identical(lr(), lr1)
	# a df-only change: the CR2b sandwich is computed once, then reused for every df rule
	fresh = rse_lin_new("InferenceContinOLS", rse_lin_cluster_design("continuous"))
	n_engine = rse_engine_counter({
		for (df in list("bell_mccaffrey", "imbens_kolesar", "clusters", "normal", "residual", 4)) fresh$compute_pval(procedure = edi_wald(se = "CR2b", df = df))
	})
	expect_identical(n_engine, 1L)
	expect_identical(names(fresh$.__enclos_env__$private$cached_values$wald_sandwich), "CR2b")
})

test_that("refusals: unsupported se, CR off a cluster design, HC4/HC4m/HC5 on one, illegal pairs; the object is left as it was", {
	skip_on_cran()
	unit = rse_lin_new("InferenceContinOLS", rse_lin_unit_design("continuous"))
	before = as.numeric(unit$compute_ci(procedure = edi_wald(se = "HC1")))
	err = tryCatch(unit$compute_ci(procedure = edi_wald(se = "CR1")), error = function(e) e)
	expect_s3_class(err, "edi_unsupported_procedure")
	expect_identical(err$reason, "cluster_design_not_met")
	clus = rse_lin_new("InferenceContinOLS", rse_lin_cluster_design("continuous"))
	for (se in c("HC4", "HC4m", "HC5")) {
		err = tryCatch(clus$compute_se(procedure = edi_wald(se = se)), error = function(e) e)
		expect_s3_class(err, "edi_unsupported_procedure")
		expect_identical(err$reason, "no_cluster_design_not_met")
	}
	pairs = list(c("CR1", "bell_mccaffrey"), c("HC0", "clusters"), c("HC3", "imbens_kolesar"), c("HC2", "class_default"),
		c("class_default", "residual"), c("class_default", "bell_mccaffrey"), c("classical", "bell_mccaffrey"))
	for (pr in pairs) {
		obj = if (startsWith(pr[1], "CR")) clus else unit
		err = tryCatch(obj$compute_pval(procedure = edi_wald(se = pr[1], df = pr[2])), error = function(e) e)
		expect_s3_class(err, "edi_unsupported_procedure")
		expect_identical(err$reason, "wald_se_df_pair_not_supported", info = paste(pr, collapse = " / "))
		expect_match(conditionMessage(err), pr[1], fixed = TRUE)
		expect_match(conditionMessage(err), pr[2], fixed = TRUE)
	}
	# DECISION-v1.1.0-TODO-294g: a number or "normal" goes with the class's own SE and the jackknife (plain Wald,
	# test-wald-explicit-df-with-class-or-jackknife-se.R); a named df rule does not
	err = tryCatch(unit$compute_pval(procedure = edi_wald(se = "jackknife", df = "clusters")), error = function(e) e)
	expect_identical(err$reason, "wald_se_df_pair_not_supported")
	expect_true(is.finite(as.numeric(unit$compute_pval(procedure = edi_wald(se = "class_default", df = 5)))))
	err = tryCatch(unit$compute_pval(procedure = edi_wald(se = "HC2", df = 0)), error = function(e) e)
	expect_identical(err$reason, "wald_se_df_pair_not_supported")
	err = tryCatch(unit$compute_pval(procedure = edi_wald(se = "HC2", information = "observed")), error = function(e) e)
	expect_identical(err$reason, "wald_information_not_applicable")
	expect_error(unit$compute_ci(procedure = edi_wald(se = "HC2"), estimate_type = "jackknife_bc"), class = "edi_estimate_type_wald_unsupported")
	# the schema-level values stay edi_invalid_argument
	expect_error(edi_wald(se = "HC9"), class = "edi_invalid_argument")
	expect_error(edi_wald(df = "satterthwaite"), class = "edi_invalid_argument")
	expect_identical(as.numeric(unit$compute_ci(procedure = edi_wald(se = "HC1"))), before)
	# a type the class's tier does not offer: refused with the registry's tier note (tier 3 shipped HC0 / HC1 only,
	# v1.1.0-TODO-294 TODO-5)
	lik_fit = unified_api_fixture_object("InferencePropBetaRegr")
	err = tryCatch(lik_fit$compute_se(procedure = edi_wald(se = "HC2")), error = function(e) e)
	expect_s3_class(err, "edi_unsupported_procedure")
	expect_identical(err$reason, "wald_se_not_supported")
	expect_no_match(conditionMessage(err), "has not shipped it yet", fixed = TRUE)
	expect_match(conditionMessage(err), "no hat matrix", fixed = TRUE)
	# a type that applies but has not shipped (the KK OLS OneLik class's HC types): "not shipped yet"
	kkols = unified_api_fixture_object("InferenceContinKKOLSOneLik")
	err = tryCatch(kkols$compute_se(procedure = edi_wald(se = "HC0")), error = function(e) e)
	expect_s3_class(err, "edi_unsupported_procedure")
	expect_match(conditionMessage(err), "has not shipped it yet", fixed = TRUE)
	nonapp = unified_api_fixture_object("InferenceAllSimpleWilcox")
	err = tryCatch(nonapp$compute_se(procedure = edi_wald(se = "HC0")), error = function(e) e)
	expect_s3_class(err, "edi_unsupported_procedure")
	expect_match(conditionMessage(err), "Not applicable", fixed = TRUE)
	# a design without a bootstrap refuses the studentized bootstrap whatever its se (the se values themselves:
	# test-studentized-resampling-se-per-replicate-sandwich.R, v1.1.0-TODO-294 TODO-7)
	expect_error(unit$compute_ci(procedure = edi_bootstrap(type = "studentized", se = "HC2", B = 19)), class = "edi_unsupported_procedure")
})

test_that("leverage one: HC2-HC5 are NA with the Wald NA warning (reason leverage_one); HC0 / HC1 stay finite", {
	skip_on_cran()
	d = rse_lin_unit_data()
	des = DesignFixedTestFixture$new(n = nrow(d), response_type = "continuous", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x = d$x, only1 = as.numeric(seq_len(nrow(d)) == 3L)))
	des$overwrite_all_subject_assignments(d$w)
	des$add_all_subject_responses(d$y)
	inf = rse_lin_new("InferenceContinOLS", des)
	expect_true(is.finite(as.numeric(inf$compute_se(procedure = edi_wald(se = "HC0")))))
	expect_true(is.finite(as.numeric(inf$compute_se(procedure = edi_wald(se = "HC1")))))
	for (se in c("HC2", "HC3", "HC4", "HC4m", "HC5")) {
		expect_warning(v <- inf$compute_ci(procedure = edi_wald(se = se)), class = "edi_wald_unavailable_warning")
		expect_true(all(is.na(as.numeric(v))), info = se)
		w = tryCatch(inf$compute_se(procedure = edi_wald(se = se)), warning = function(w) w)
		expect_match(conditionMessage(w), "leverage_one", fixed = TRUE)
	}
})
