# DECISION-v1.0.7-TODO-234 (owner ruling 2026-11-29, option (a)): every public call that returns an NA
# estimate, CI, p-value or SE because a procedure is unavailable or failed warns on that call, every
# time. No per-object "already warned" flag may silence the second call (v1.0.7-TODO-234 found 29 real
# survival outcomes whose NA was silent only because of such a flag). One call still raises a given
# warning at most once, and resampling draws (bootstrap, randomization, jackknife inner fits) never warn.
#
# Registry-driven: every concrete exported inference class (IVWC legacy, custom randomization and
# KK- / blocking-only classes left out, as in the worker-count sweep) is fitted on a deliberately
# degenerate trial of its response type, and compute_estimate(), compute_asymp_confidence_interval() and
# compute_asymp_two_sided_pval() are each called twice on the same object.
#
# v1.0.7-TODO-235: an NA from any of them must be explained on the first call too. The sweep used to
# skip a first call that returned a silent NA, so the classes that never warned (SimpleAverageDiff /
# SimpleMeanDiffPooledVar on incidence, count and ordinal, HurdleNegBin, the hurdle / zero-inflated
# estimates, GCompRiskDiff / GCompRiskRatio, IncidRiskDiff, IncidWald, OrdinalRidit, PropQuantileRegr)
# went unnoticed; every registry class now has to explain its NA, with no hand list of classes.

na_every_call_design = function(response_type) {
	n = 12L
	X = data.frame(x1 = c(-1.2, 0.3, 0.8, -0.5, 1.1, -0.9, 0.2, 1.6, -1.4, 0.6, -0.1, 0.9),
		block = factor(rep(1:6, each = 2L)))
	w = rep(c(0, 1), length.out = n)
	des = DesignFixedBernoulli$new(n = n, response_type = response_type, verbose = FALSE)
	des$add_all_subjects_to_experiment(X)
	des$assign_w_to_all_subjects(w_precomputed = w)
	if (response_type == "survival") {
		# the treated arm is all censored: its median is never reached and the Cox / Weibull treatment
		# coefficient diverges
		y = c(3, 9, 4, 10, 2, 11, 5, 12, 1, 9.5, 6, 10.5)
		dead = ifelse(w == 1, 0, 1)
		des$add_all_subject_responses(ys = ifelse(dead == 1, y, NA_real_),
			y_Ls = ifelse(dead == 1, NA_real_, y), y_Rs = ifelse(dead == 1, NA_real_, Inf))
		return(des)
	}
	y = switch(response_type,
		# 2 + 2 * 6 columns for Lin's interacted model on 12 rows: saturated
		continuous = c(7.6, 7.9, 8.1, 7.4, 8.4, 7.3, 7.7, 8.0, 7.5, 7.8, 8.2, 7.1),
		incidence = w,                                                     # complete separation
		count = ifelse(w == 1, 1, c(0, 2, 0, 3, 0, 1, 0, 4, 0, 2, 0, 5)), # every treated count equals 1
		proportion = ifelse(w == 1, 0.9, 0.1) + c(0.01, -0.01, 0.02, -0.02, 0, 0.03, -0.03, 0.01, 0, -0.01, 0.02, 0),
		ordinal = w + 1L                                                   # separation
	)
	des$add_all_subject_responses(ys = y)
	des
}

# Warnings that are not about an NA result keep their once-per-object flags (DECISION-v1.0.7-TODO-254's
# treatment-not-identified warning, data diagnostics, Wald substitutions), so they are not compared.
na_every_call_not_na_warning_classes = c(
	"edi_treatment_not_identified_warning", "edi_logistic_separation_warning", "edi_zero_part_separation_warning",
	"edi_binomial_mle_boundary_warning", "edi_covariate_dropped_warning", "edi_cluster_independence_warning",
	"edi_lik_test_wald_fallback", "edi_lik_ci_wald_fallback", "edi_lik_ci_lik_ratio_fallback"
)

# The classes of the warnings a call raises (all muffled) and its value, or the error.
na_every_call_run = function(f) {
	cls = character()
	val = tryCatch(withCallingHandlers(suppressMessages(f()), warning = function(cnd) {
		cls <<- c(cls, class(cnd)[1L])
		invokeRestart("muffleWarning")
	}), error = function(e) structure(conditionMessage(e), class = "na_every_call_error"))
	list(value = val, classes = cls, na_classes = setdiff(cls, na_every_call_not_na_warning_classes))
}

na_every_call_methods = c(
	estimate = "compute_estimate",
	asymp_ci = "compute_asymp_confidence_interval",
	asymp_pval = "compute_asymp_two_sided_pval"
)

na_every_call_registry_cases = function() {
	registry = EDI:::inference_class_registry_as_list()
	concrete = Filter(function(e) !isTRUE(e$abstract) && isTRUE(e$exported), registry)
	cases = list()
	for (entry in concrete) {
		if (grepl("IVWC$", entry$name) || identical(entry$name, "InferenceRandCustom")) next
		if (isTRUE(entry$requires_kk_matching_design) || isTRUE(entry$requires_blocking_design)) next
		if (grepl("KK", entry$name)) next
		if (length(entry$required_packages) &&
			!all(vapply(entry$required_packages, requireNamespace, logical(1), quietly = TRUE))) next
		for (rt in intersect(entry$response_types, c("continuous", "incidence", "count", "proportion", "survival", "ordinal"))) {
			cases[[length(cases) + 1L]] = list(class = entry$name, response_type = rt)
		}
	}
	cases
}

test_that("every registry class explains an NA result on the first call and again on a second call, once per call", {
	n_explained = 0L
	explained_classes = character()
	for (case in na_every_call_registry_cases()) {
		klass = get(case$class, envir = asNamespace("EDI"))
		for (m in names(na_every_call_methods)) {
			inf = tryCatch(suppressWarnings(suppressMessages(klass$new(na_every_call_design(case$response_type), verbose = FALSE))),
				error = function(e) NULL)
			if (is.null(inf) || !is.function(tryCatch(edi_test_removed_method(inf, na_every_call_methods[[m]]), error = function(e) NULL))) next
			call_it = function() edi_test_removed_method(inf, na_every_call_methods[[m]])()
			first = na_every_call_run(call_it)
			if (inherits(first$value, "na_every_call_error") || !any(is.na(first$value))) next
			second = na_every_call_run(call_it)
			info = paste(case$class, case$response_type, m, "| first:", paste(first$classes, collapse = ","),
				"| second:", paste(second$classes, collapse = ","))
			n_explained = n_explained + 1L
			explained_classes = union(explained_classes, case$class)
			# the first call explains its NA (v1.0.7-TODO-235: no silent NA) ...
			expect_gt(length(first$na_classes), 0L, label = info)
			expect_true(all(is.na(second$value)), info = info)
			# ... the second call explains its NA too ...
			expect_gt(length(second$na_classes), 0L, label = info)
			# ... and neither call repeats a warning
			expect_false(anyDuplicated(first$classes) > 0L, info = info)
			expect_false(anyDuplicated(second$classes) > 0L, info = info)
		}
	}
	# the degenerate trials must keep exercising the rule (31 explained NA cases when v1.0.7-TODO-234 was
	# written; 63 after v1.0.7-TODO-235 also required the first call to explain)
	expect_gte(n_explained, 50L)
	# and must keep reaching the classes that v1.0.7-TODO-235 found silent, so a fixture change that stops
	# them returning NA is noticed (this checks the fixtures, not which classes warn)
	expect_true(all(c("InferenceAllSimpleAverageDiff", "InferenceAllSimpleMeanDiffPooledVar", "InferenceCountHurdleNegBin",
		"InferenceCountHurdlePoisson", "InferenceCountZeroInflatedPoisson", "InferenceCountZeroInflatedNegBin",
		"InferenceIncidGCompRiskDiff", "InferenceIncidGCompRiskRatio", "InferenceIncidRiskDiff", "InferenceIncidWald",
		"InferenceOrdinalRidit", "InferencePropQuantileRegr") %in% explained_classes),
		info = paste(explained_classes, collapse = ", "))
})

test_that("the NAs v1.0.7-TODO-235 found silent name their cause", {
	reason_of = function(expr) {
		reason = NA_character_
		withCallingHandlers(suppressMessages(expr), warning = function(cnd) {
			if (inherits(cnd, "edi_procedure_na_warning") && is.na(reason)) reason <<- cnd$reason
			invokeRestart("muffleWarning")
		})
		reason
	}
	# no variation within either arm: every variance-based standard error is zero
	for (rt in c("incidence", "count", "ordinal")) {
		inf = InferenceAllSimpleAverageDiff$new(na_every_call_design(rt), verbose = FALSE)
		# the class's own Wald names the cause; the default (HC2 since hc_sandwich_standard_errors_all_classes.md TODO-10)
		# is NA with the sandwich's reason
		expect_identical(reason_of(edi_result_strip(inf$compute_ci(procedure = edi_wald(se = "class_default")))), "no_outcome_variation_within_arms", info = rt)
		expect_false(is.na(reason_of(edi_result_strip(inf$compute_ci()))), info = rt)
	}
	expect_identical(reason_of(edi_result_strip(InferenceIncidWald$new(na_every_call_design("incidence"), verbose = FALSE)$compute_pval(procedure = "auto"))),
		"no_outcome_variation_within_arms")
	# every control count is 0, so the positive counts do not identify the count-part treatment effect
	expect_identical(reason_of(InferenceCountHurdleNegBin$new(na_every_call_design("count"), verbose = FALSE)$compute_estimate()),
		"hurdle_negbin_count_treatment_unidentified")
	expect_identical(reason_of(InferenceCountHurdlePoisson$new(na_every_call_design("count"), verbose = FALSE)$compute_estimate()),
		"zero_augmented_count_treatment_unidentified")
	# complete separation: the outcome logistic model has no finite fit
	expect_identical(reason_of(InferenceIncidGCompRiskDiff$new(na_every_call_design("incidence"), verbose = FALSE)$compute_estimate()),
		"gcomp_outcome_model_fit_unavailable")
	# fewer than two subjects in an arm
	des = DesignFixedBernoulli$new(n = 6L, response_type = "continuous", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x1 = 1:6))
	des$assign_w_to_all_subjects(w_precomputed = c(1, 0, 0, 0, 0, 0))
	des$add_all_subject_responses(ys = c(2.1, 1.3, 0.4, 1.9, 1.1, 0.7))
	# the class's own Wald; its default since hc_sandwich_standard_errors_all_classes.md TODO-10, "classical" (the pooled
	# OLS SE, DECISION-v1.1.0-TODO-295), is defined with a single treated subject
	expect_identical(reason_of(edi_result_strip(InferenceAllSimpleMeanDiffPooledVar$new(des, verbose = FALSE)$compute_pval(procedure = edi_wald(se = "class_default")))),
		"fewer_than_two_subjects_in_an_arm")
})

test_that("finite Wald results stay silent", {
	set.seed(7)
	n = 30L
	des = DesignFixedBernoulli$new(n = n, response_type = "continuous", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x1 = rnorm(n)))
	des$assign_w_to_all_subjects(w_precomputed = rep(c(0, 1), length.out = n))
	des$add_all_subject_responses(ys = rnorm(n))
	for (klass in list(InferenceAllSimpleAverageDiff, InferenceAllSimpleMeanDiffPooledVar)) {
		inf = klass$new(des, verbose = FALSE)
		expect_no_warning(ci <- inf$compute_ci(procedure = edi_wald()))
		expect_true(all(is.finite(ci)))
		expect_no_warning(p <- inf$compute_pval(procedure = edi_wald()))
		expect_true(is.finite(p))
	}
})

test_that("the Wald, estimate and nonestimable NA warnings fire on every call in any order", {
	inf = InferenceContinLin$new(na_every_call_design("continuous"), verbose = FALSE)
	for (k in 1:3) {
		expect_warning(inf$compute_ci(procedure = edi_wald()), class = "edi_wald_unavailable_warning")
		expect_warning(inf$compute_pval(procedure = edi_wald()), class = "edi_wald_unavailable_warning")
		expect_warning(inf$compute_estimate(), class = "edi_estimate_unavailable_warning")
	}
	# a cached non-estimable fit (shared() short-circuits) still says why on every call
	inf = InferenceIncidLogBinomial$new(na_every_call_design("incidence"), verbose = FALSE)
	for (k in 1:3) {
		expect_warning(est <- inf$compute_estimate(), class = "edi_nonestimable_estimate_warning")
		expect_true(is.na(est))
	}
	expect_warning(inf$compute_ci(procedure = edi_wald()), class = "edi_nonestimable_estimate_warning")
	expect_warning(inf$compute_pval(procedure = edi_wald()), class = "edi_nonestimable_estimate_warning")
})

test_that("a bootstrap or randomization call on an NA fit warns at most once per warning, never per draw, and again on the next call", {
	cases = list(
		list(class = "InferenceContinLin", response_type = "continuous"),
		list(class = "InferenceIncidLogBinomial", response_type = "incidence"),
		list(class = "InferenceSurvivalKMDiff", response_type = "survival"),
		list(class = "InferenceOrdinalStereotypeLogitRegr", response_type = "ordinal")
	)
	for (case in cases) {
		inf = suppressWarnings(get(case$class)$new(na_every_call_design(case$response_type), verbose = FALSE))
		inf$num_cores = 1L
		inf$set_seed(1)
		# rand_pval pins the refit statistic: the score statistic (the default since DECISION-v1.1.0-TODO-300w (c))
		# needs only the null fit, so it stays finite on these NA full fits
		calls = list(
			boot_ci = function() edi_result_strip(inf$compute_ci(procedure = edi_bootstrap(B = 31), control = edi_control(show_progress = FALSE))),
			boot_pval = function() edi_result_strip(inf$compute_pval(procedure = edi_bootstrap(B = 31), control = edi_control(show_progress = FALSE))),
			rand_pval = function() edi_result_strip(inf$compute_pval(procedure = edi_randomization(r = 31, statistic = "estimate"), control = edi_control(show_progress = FALSE)))
		)
		for (nm in names(calls)) {
			for (k in 1:2) {
				r = na_every_call_run(calls[[nm]])
				info = paste(case$class, nm, "call", k, "|", paste(r$classes, collapse = ","))
				expect_false(inherits(r$value, "na_every_call_error"), info = info)
				expect_true(all(is.na(r$value)), info = info)
				# at most once per warning class: 31 draws never produce 31 warnings
				expect_false(anyDuplicated(r$classes) > 0L, info = info)
				expect_lte(length(r$classes), 3L)
				expect_gt(length(r$na_classes), 0L, label = info)
			}
		}
	}
})

test_that("the NA warnings stay silent inside a resampling operation", {
	inf = InferenceContinLin$new(na_every_call_design("continuous"), verbose = FALSE)
	inf$.__enclos_env__$private$active_resampling_operation = "non_param_boot"
	r = na_every_call_run(function() {
		inf$compute_estimate()
		inf$compute_ci(procedure = "auto")
		edi_result_strip(inf$compute_pval(procedure = "auto"))
	})
	expect_length(r$na_classes, 0L)
})

test_that("the call-scoped guard dedups within one call and resets between calls", {
	inf = InferenceContinLin$new(na_every_call_design("continuous"), verbose = FALSE)
	# with no method of the object on the stack the guard always lets the warning through
	expect_true(edi_na_warning_first_in_call(inf, "k"))
	expect_true(edi_na_warning_first_in_call(inf, "k"))
	# inside one call of a method of the object (any function whose enclosure is the object's), the same
	# key passes once; the next call starts afresh
	probe = function() c(edi_na_warning_first_in_call(self, "k"), edi_na_warning_first_in_call(self, "k"),
		edi_na_warning_first_in_call(self, "other"))
	environment(probe) = inf$.__enclos_env__
	expect_identical(probe(), c(TRUE, FALSE, TRUE))
	expect_identical(probe(), c(TRUE, FALSE, TRUE))
})
