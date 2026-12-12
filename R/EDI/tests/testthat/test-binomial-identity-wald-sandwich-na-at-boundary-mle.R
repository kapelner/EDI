# DECISION-v1.1.0-TODO-294l (v1.1.0-TODO-294, hc_sandwich_standard_errors_all_classes.md TODO-4): at a constrained
# binomial MLE on the boundary of the parameter space (some fitted probability within 1e-6 of a bound, the
# edi_binomial_mle_n_on_boundary() rule behind the classes' boundary warning), every
# edi_wald(se = <"classical", HC, CR>) value is NA with reason "wald_mle_on_parameter_space_boundary" on both
# InferenceIncidBinomialIdentityRiskDiff and InferenceIncidLogBinomial. Since DECISION-v1.0.7-TODO-7b
# (hc_sandwich_standard_errors_all_classes.md TODO-26) the identity-binomial class's own Wald (se = "class_default")
# is NA there too, with the same reason (test-binomial-identity-own-wald-na-at-boundary-mle.R; the log-binomial
# class's own NA rule is test-log-binomial-wald-na-at-boundary-mle.R). On the pair fixture both fits are on the
# boundary (1 and 2 units); on the unit fixture neither is.

bi_collect = function(expr) {
	cls = character(); msg = character()
	value = withCallingHandlers(force(expr), warning = function(w) {
		cls <<- c(cls, class(w)[1L]); msg <<- c(msg, conditionMessage(w))
		invokeRestart("muffleWarning")
	})
	list(value = value, classes = cls, messages = msg)
}

test_that("identity-binomial at a boundary MLE: every sandwich / classical se is NA with the boundary reason", {
	skip_on_cran()
	skip_without_glm_sandwich_parts()
	cl = "InferenceIncidBinomialIdentityRiskDiff"
	inf = rse_glm_new(cl, rse_glm_pair_design(cl))
	priv = inf$.__enclos_env__$private
	suppressWarnings(inf$compute_estimate(), classes = "edi_binomial_mle_boundary_warning")
	mod = priv$cached_mod
	expect_gte(EDI:::edi_binomial_mle_n_on_boundary(mod$X, mod$b, "identity"), 1L)
	for (se in c("classical", "HC0", "HC1", "HC2", "HC3", "CR0a", "CR1", "CR2a", "CR2b", "CR3")) {
		for (verb in c("se", "pval", "ci")) {
			f = switch(verb, se = inf$compute_se, pval = inf$compute_pval, ci = inf$compute_ci)
			r = bi_collect(f(procedure = edi_wald(se = se)))
			expect_true(all(is.na(as.numeric(r$value))), info = paste(se, verb))
			if (!identical(verb, "se")) {
				expect_true("edi_wald_unavailable_warning" %in% r$classes, info = paste(se, verb))
				expect_true(any(grepl("wald_mle_on_parameter_space_boundary", r$messages, fixed = TRUE)), info = paste(se, verb))
			}
		}
	}
	expect_identical(EDI:::edi_unified_wald_glm_sandwich_fit(inf, priv, "HC0")$na_reason, "wald_mle_on_parameter_space_boundary")
})

test_that("identity-binomial at a boundary MLE: se = \"class_default\" CI is NA with the boundary reason; its SE is kept", {
	skip_on_cran()
	cl = "InferenceIncidBinomialIdentityRiskDiff"
	inf = rse_glm_new(cl, rse_glm_pair_design(cl))
	r = bi_collect(inf$compute_ci(procedure = edi_wald(se = "class_default")))
	# DECISION-v1.0.7-TODO-7b: was finite numbers with only the boundary warning
	expect_true(all(is.na(as.numeric(r$value))))
	expect_true("edi_binomial_mle_boundary_warning" %in% r$classes)
	expect_true("edi_wald_mle_boundary_unavailable" %in% r$classes)
	expect_identical(inf$.__enclos_env__$private$cached_values$procedure_failure_reason[["wald"]], "wald_mle_on_parameter_space_boundary")
	expect_true(is.finite(as.numeric(suppressWarnings(inf$compute_se(procedure = edi_wald(se = "class_default"))))))
})

test_that("both constrained binomials agree at a boundary MLE; off the boundary the identity-binomial sandwich runs", {
	skip_on_cran()
	skip_without_glm_sandwich_parts()
	for (cl in c("InferenceIncidBinomialIdentityRiskDiff", "InferenceIncidLogBinomial")) {
		inf = rse_glm_new(cl, rse_glm_pair_design(cl))
		for (se in c("classical", "HC0", "CR2b")) {
			r = bi_collect(inf$compute_ci(procedure = edi_wald(se = se)))
			expect_true(all(is.na(as.numeric(r$value))), info = paste(cl, se))
			expect_true(any(grepl("wald_mle_on_parameter_space_boundary", r$messages, fixed = TRUE)), info = paste(cl, se))
		}
	}
	cl = "InferenceIncidBinomialIdentityRiskDiff"
	unit = rse_glm_new(cl, rse_glm_unit_design(cl))
	mod = { suppressWarnings(unit$compute_estimate()); unit$.__enclos_env__$private$cached_mod }
	expect_identical(EDI:::edi_binomial_mle_n_on_boundary(mod$X, mod$b, "identity"), 0L)
	for (se in c("classical", "HC0", "HC3")) expect_true(is.finite(as.numeric(unit$compute_se(procedure = edi_wald(se = se)))), info = se)
})
