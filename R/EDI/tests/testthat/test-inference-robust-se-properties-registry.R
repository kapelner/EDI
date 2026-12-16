# v1.1.0-TODO-294: static checks on the audited robust-SE properties in
# R/inference_class_registry.R (EDI_INFERENCE_ROBUST_SE_PROPERTIES): robust_se_current,
# hc_types_supported, hc_types_applicable, cr_types_applicable and hc_note. A new concrete
# class with no entry fails here; the fix is to audit its SE and add the entry, not to
# relax this test. Live checks pin the "current" SE of a few classes against lm/sandwich.

robust_se_concrete = function() {
	Filter(function(r) !isTRUE(r$abstract), EDI:::inference_class_registry_as_list())
}

test_that("every concrete inference class has a robust-SE entry, and no entry is stale", {
	props = EDI:::EDI_INFERENCE_ROBUST_SE_PROPERTIES
	concrete = vapply(robust_se_concrete(), function(r) r$name, character(1))
	missing = setdiff(concrete, names(props))
	expect(length(missing) == 0L, sprintf(
		"Concrete classes with no EDI_INFERENCE_ROBUST_SE_PROPERTIES entry: %s",
		paste(missing, collapse = ", ")
	))
	expect_identical(setdiff(names(props), concrete), character())
	expect_false(anyDuplicated(names(props)) > 0L)
})

test_that("robust-SE entries use the vocabularies and are carried into the registry", {
	for (nm in names(EDI:::EDI_INFERENCE_ROBUST_SE_PROPERTIES)) {
		e = EDI:::EDI_INFERENCE_ROBUST_SE_PROPERTIES[[nm]]
		expect_true(e$robust_se_current %in% EDI:::EDI_ROBUST_SE_CURRENT_KINDS, info = nm)
		expect_true(all(e$hc_types_supported %in% e$hc_types_applicable), info = nm)
		expect_true(all(e$hc_types_applicable %in% EDI:::EDI_HC_SE_TYPES), info = nm)
		expect_true(all(e$cr_types_applicable %in% EDI:::EDI_CR_SE_TYPES), info = nm)
		# v1.1.0-TODO-294 TODO-2: cr_types_supported is the cluster analogue of hc_types_supported, and a class
		# offers sandwich values only through a sandwich_fit
		expect_true(all(e$cr_types_supported %in% e$cr_types_applicable), info = nm)
		expect_true(length(e$sandwich_fit) == 1L && (is.na(e$sandwich_fit) || e$sandwich_fit %in% c("ols", "glm", "likelihood", "m_estimator", "cluster")), info = nm) # "glm": v1.1.0-TODO-294 TODO-4; "likelihood" / "m_estimator": TODO-5; "cluster": TODO-6
		if (length(e$cr_types_supported)) expect_false(is.na(e$sandwich_fit), info = nm)
		expect_true(is.character(e$hc_note) && length(e$hc_note) == 1L && nzchar(e$hc_note), info = nm)
		# HC2-HC5 need a hat matrix: a class offering any of them offers all seven.
		if (any(c("HC2", "HC3", "HC4", "HC4m", "HC5") %in% e$hc_types_applicable)) {
			expect_setequal(e$hc_types_applicable, EDI:::EDI_HC_SE_TYPES)
		}
		rec = EDI:::get_inference_class_metadata(nm)
		for (field in names(e)) expect_identical(rec[[field]], e[[field]], info = paste(nm, field))
	}
})

test_that("the recorded current SE matches the live SE for linear and GLM spot checks", {
	skip_if_not_installed("sandwich")
	set.seed(294)
	n = 60L
	x = rnorm(n)
	w = rep(c(1, 0), times = c(20L, 40L))
	fit_se = function(cls, rt, y) {
		des = DesignFixedTestFixture$new(n = n, response_type = rt, verbose = FALSE)
		des$add_all_subjects_to_experiment(data.frame(x = x))
		des$overwrite_all_subject_assignments(w)
		des$add_all_subject_responses(y)
		inf = get(cls)$new(des, verbose = FALSE)
		inf$compute_estimate()
		inf$.__enclos_env__$private$get_standard_error()
	}
	props = EDI:::EDI_INFERENCE_ROBUST_SE_PROPERTIES
	y = ifelse(w == 1, rnorm(n, 0, 3), rnorm(n))
	m = lm(y ~ w + x)
	expect_identical(props$InferenceContinOLS$robust_se_current, "classical")
	expect_equal(fit_se("InferenceContinOLS", "continuous", y), summary(m)$coefficients["w", 2], tolerance = 1e-8)
	yb = rbinom(n, 1, 0.4)
	expect_identical(props$InferenceIncidRiskDiff$robust_se_current, "HC0")
	expect_equal(fit_se("InferenceIncidRiskDiff", "incidence", yb),
		sqrt(sandwich::vcovHC(lm(yb ~ w + x), type = "HC0")["w", "w"]), tolerance = 1e-6)
	yc = rpois(n, 3)
	expect_identical(props$InferenceCountPoisson$robust_se_current, "classical")
	expect_equal(fit_se("InferenceCountPoisson", "count", yc),
		summary(glm(yc ~ w + x, family = poisson))$coefficients["w", 2], tolerance = 1e-6)
})
