# DECISION-v1.1.0-TODO-299al (owner 2026-12-07; v1.1.0-TODO-299, unified procedure API): InferenceIncidNewcombeRiskDiff
# has no standard error (its interval is Newcombe's hybrid score interval, not estimate +/- q * SE). edi_wald() with
# the class's own SE is refused by the validator (edi_unsupported_procedure, reason
# "wald_no_standard_error_use_native", naming edi_asymp(test = "native")) for compute_ci(), compute_pval() and
# compute_se(), instead of returning NA with "standard error is unavailable". get_supported_values() agrees, and
# "auto" resolves to the class's own Newcombe interval / test (as the 1.0.x compute_asymp_*() returned) and to the
# jackknife SE. The jackknife-Wald, which has a standard error, is unaffected.
# DECISION-v1.1.0-TODO-299am (owner 2026-12-11): the class declares the `asymptotic_inference` capability but not
# `wald` (a Wald standard error), so supports("wald") is FALSE and supports("asymptotic_inference") TRUE.

newcombe_refusal_fixture = function() {
	set.seed(20261207L)
	n = 40L
	des = DesignFixedBernoulli$new(n = n, response_type = "incidence", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x1 = rnorm(n)))
	des$assign_w_to_all_subjects()
	des$add_all_subject_responses(rbinom(n, 1, 0.4))
	inf = InferenceIncidNewcombeRiskDiff$new(des, verbose = FALSE)
	inf$num_cores = 1L
	inf
}

expect_newcombe_wald_refused = function(expr, verb) {
	na_warned = FALSE
	err = tryCatch(withCallingHandlers(expr, edi_procedure_na_warning = function(w) {
		na_warned <<- TRUE
		invokeRestart("muffleWarning")
	}), error = function(e) e)
	expect_s3_class(err, "edi_unsupported_procedure_error")
	expect_identical(err$reason, "wald_no_standard_error_use_native")
	expect_identical(err$procedure, "wald")
	expect_identical(err$inference_class, "InferenceIncidNewcombeRiskDiff")
	expect_match(conditionMessage(err), "edi_asymp(test = \"native\")", fixed = TRUE)
	expect_match(conditionMessage(err), paste0("compute_", verb, "()"), fixed = TRUE)
	# refused up front: nothing was computed, so no procedure-NA warning
	expect_false(na_warned)
	invisible(err)
}

test_that("the class declares no Wald SE and the native test as its default procedure", {
	sup = EDI:::EDI_UNIFIED_CLASS_SUPPORT[["InferenceIncidNewcombeRiskDiff"]]
	expect_false("wald" %in% sup$capabilities)
	expect_true("asymptotic_inference" %in% sup$capabilities)
	expect_null(sup$wald_unavailable)
	expect_true(isTRUE(sup$asymp_native_test))
	expect_identical(sup$default_procedure, "asymp:native")
	expect_identical(sup$default_se_procedure, "jackknife")
})

test_that("edi_wald() with the class SE is refused for compute_ci(), compute_pval() and compute_se()", {
	inf = newcombe_refusal_fixture()
	for (sp in list(edi_wald(), edi_wald(se = "class_default"))) {
		expect_newcombe_wald_refused(inf$compute_ci(procedure = sp), "ci")
		expect_newcombe_wald_refused(inf$compute_ci(procedure = sp, alpha = 0.1), "ci")
		expect_newcombe_wald_refused(inf$compute_pval(procedure = sp), "pval")
		expect_newcombe_wald_refused(inf$compute_pval(procedure = sp, delta = 0.25), "pval")
		expect_newcombe_wald_refused(inf$compute_pval(procedure = sp, alternative = "greater"), "pval")
		expect_newcombe_wald_refused(inf$compute_se(procedure = sp), "se")
	}
	# an explicit df does not make a Wald interval out of a missing SE
	expect_newcombe_wald_refused(inf$compute_ci(procedure = edi_wald(df = 10)), "ci")
	expect_newcombe_wald_refused(inf$compute_pval(procedure = edi_wald(df = "normal")), "pval")
	# compute_se() names the jackknife SE as the alternative
	err = expect_newcombe_wald_refused(inf$compute_se(procedure = edi_wald()), "se")
	expect_match(conditionMessage(err), "compute_se(procedure = edi_jackknife())", fixed = TRUE)
})

test_that("supports(): asymptotic inference and the jackknife, no Wald SE (DECISION-v1.1.0-TODO-299am)", {
	inf = newcombe_refusal_fixture()
	expect_identical(inf$supports(c("wald", "asymptotic_inference", "jackknife")),
		c(wald = FALSE, asymptotic_inference = TRUE, jackknife = TRUE))
	expect_false("wald" %in% EDI:::get_effective_capabilities("InferenceIncidNewcombeRiskDiff"))
	expect_true("asymptotic_inference" %in% EDI:::get_effective_capabilities("InferenceIncidNewcombeRiskDiff"))
})

test_that("get_supported_values() agrees with the refusal: the jackknife SE only", {
	inf = newcombe_refusal_fixture()
	for (verb in c("ci", "pval", "se")) {
		expect_identical(inf$get_supported_values("wald", "se", verb), "jackknife", info = verb)
	}
	expect_identical(inf$get_supported_values("asymp", "test", "ci"), "native")
	expect_identical(inf$get_supported_values("asymp", "test", "pval"), "native")
})

test_that("\"auto\" resolves to the Newcombe interval / test and to the jackknife SE", {
	inf = newcombe_refusal_fixture()
	ci = inf$compute_ci()
	expect_identical(attr(ci, "spec")$family, "asymp")
	expect_identical(attr(ci, "spec")$args$test, "native")
	native_ci = inf$compute_ci(procedure = edi_asymp(test = "native"))
	expect_equal(as.numeric(ci), as.numeric(native_ci))
	counts = inf$.__enclos_env__$private$cached_values$counts
	expect_equal(unname(as.numeric(ci)), newcombe_independent_ci_cpp(counts$x_t, counts$n_t, counts$x_c, counts$n_c, 0.05))
	p = inf$compute_pval()
	expect_identical(attr(p, "spec")$args$test, "native")
	expect_equal(as.numeric(p), as.numeric(inf$compute_pval(procedure = edi_asymp(test = "native"))))
	expect_true(as.numeric(p) >= 0 && as.numeric(p) <= 1)
	se = inf$compute_se()
	expect_identical(attr(se, "spec")$family, "jackknife")
	expect_true(is.finite(as.numeric(se)) && as.numeric(se) > 0)
	expect_equal(as.numeric(se), as.numeric(inf$compute_se(procedure = edi_jackknife())))
})

test_that("the jackknife-Wald still has a standard error and is not refused", {
	inf = newcombe_refusal_fixture()
	jk = edi_wald(se = edi_jackknife())
	ci = inf$compute_ci(procedure = jk)
	expect_true(all(is.finite(as.numeric(ci))))
	expect_true(is.finite(as.numeric(inf$compute_pval(procedure = jk))))
	expect_equal(as.numeric(inf$compute_se(procedure = jk)), as.numeric(inf$compute_se(procedure = edi_jackknife())))
})

test_that("InferenceIncidKKNewcombeRiskDiff, which has a Wald SE, keeps edi_wald()", {
	skip_on_cran()
	inf = unified_api_fixture_object("InferenceIncidKKNewcombeRiskDiff", "incidence")
	skip_if(is.null(inf), "no KK Newcombe fixture")
	expect_true(all(c("wald", "asymptotic_inference") %in% EDI:::EDI_UNIFIED_CLASS_SUPPORT[["InferenceIncidKKNewcombeRiskDiff"]]$capabilities))
	expect_true(all(inf$supports(c("wald", "asymptotic_inference"))))
	se = inf$compute_se(procedure = edi_wald())
	expect_true(is.finite(as.numeric(se)) && as.numeric(se) > 0)
	expect_true(all(is.finite(as.numeric(inf$compute_ci(procedure = edi_wald())))))
})
