# v1.1.0-TODO-314 (follow-up to v1.1.0-TODO-294, hc_sandwich_standard_errors_all_classes.md TODO-10): an explicit
# sandwich se (edi_wald(se = "classical" / HC* / CR*)) under a non-"conditional" estimand must describe the call's
# estimand, never the fitted treatment coefficient. Before the fix, InferenceCountPoisson's
# compute_ci(estimand = "marginal_mean_diff", procedure = edi_wald(se = "HC2")) reported the g-computation mean
# difference (1.73) with the HC2 interval of the log-rate coefficient ([0.36, 1.31]).
#
# Per class x estimand (every class with a sandwich_fit and more than one estimand):
#   * InferenceIncidLogRegr, "marginal_mean_diff" / "marginal_ratio": the sandwich of the g-computation risk
#     difference / log risk ratio by the delta method on the logistic fit (the G-computation classes' path); checked
#     against sandwich::vcovHC / vcovCL / clubSandwich with the analytic gradient (the tier-2 reference helper).
#   * InferenceCountPoisson / InferenceCountQuasiPoisson, "marginal_ratio", and
#     InferenceIncidBinomialIdentityRiskDiff, "marginal_mean_diff": the estimand equals the treatment coefficient
#     exactly (log link without interactions; identity link), so the coefficient's sandwich is the estimand's.
#   * InferenceCountPoisson / InferenceCountQuasiPoisson, "marginal_mean_diff": the sandwich of the g-computation mean
#     difference by the delta method on the log-link fit, the gradient from the C++ kernel
#     gcomp_log_link_marginal_mean_diff_cpp() (DECISION-v1.1.0-TODO-314: compute, not refuse); checked against
#     sandwich / clubSandwich on glm(poisson / quasipoisson) with the analytic gradient.
# se = "auto" keeps resolving to "class_default" under every non-"conditional" estimand.

# TRUE when the loaded EDI has the log-link marginal kernel (an EDI.so built before DECISION-v1.1.0-TODO-314 lacks it).
rse_log_link_marginal_kernel_available = function() {
	f = get0("gcomp_log_link_marginal_mean_diff_cpp", envir = asNamespace("EDI"))
	!is.null(f) && !is.null(tryCatch(f(cbind(1, c(0, 1, 0, 1)), c(0.1, 0.2), 2L), error = function(e) NULL))
}
skip_without_log_link_marginal_kernel = function() {
	if (!rse_log_link_marginal_kernel_available()) testthat::skip("the loaded EDI.so lacks gcomp_log_link_marginal_mean_diff_cpp() (needs the rebuild with DECISION-v1.1.0-TODO-314)")
}

rse_me_sandwich_se = function(design) {
	if (identical(design, "unit")) c("classical", "HC0", "HC1", "HC2", "HC3", "HC4") else c("classical", "HC0", "HC3", "CR0a", "CR1", "CR2a", "CR2b", "CR3")
}

test_that("the reproduction: an explicit sandwich se never pairs the marginal estimate with the coefficient's interval", {
	skip_on_cran()
	skip_without_glm_sandwich_parts()
	skip_without_log_link_marginal_kernel()
	for (cl in c("InferenceCountPoisson", "InferenceCountQuasiPoisson", "InferenceIncidLogRegr", "InferenceIncidBinomialIdentityRiskDiff")) {
		for (dk in c("unit", "cluster")) {
			inf = rse_glm_new(cl, rse_glm_design(cl, dk))
			for (e in setdiff(inf$get_supported_estimands(), "conditional")) for (se in rse_me_sandwich_se(dk)) {
				info = paste(cl, dk, e, se)
				# every sandwich se is offered under every estimand of these classes (none is refused)
				ci = suppressWarnings(inf$compute_ci(estimand = e, procedure = edi_wald(se = se)))
				expect_identical(procedure_used(ci)$args$se, se, info = info)
				est = as.numeric(suppressWarnings(inf$compute_estimate(estimand = e)))
				s = as.numeric(suppressWarnings(inf$compute_se(estimand = e, procedure = edi_wald(se = se))))
				ci = as.numeric(ci)
				expect_true(all(is.finite(c(est, s, ci))), info = info)
				# a plain Wald interval on the estimand's scale: centred on the estimate, half-width q * SE
				expect_equal(mean(ci), est, tolerance = 1e-8, info = info)
				expect_true(ci[1L] < est && est < ci[2L], info = info)
			}
		}
	}
})

test_that("InferenceIncidLogRegr: the marginal sandwich is the delta method on the logistic fit, matching sandwich / clubSandwich", {
	skip_on_cran()
	skip_without_glm_sandwich_parts()
	skip_if_not_installed("sandwich")
	skip_if_not_installed("clubSandwich")
	for (dk in c("unit", "cluster")) {
		inf = rse_glm_new("InferenceIncidLogRegr", rse_glm_design("InferenceIncidLogRegr", dk))
		ref_rd = rse_glm_reference_case("InferenceIncidGCompRiskDiff", dk)
		ref_rr = rse_glm_reference_case("InferenceIncidGCompRiskRatio", dk)
		for (i in seq_len(nrow(ref_rd))) {
			se = ref_rd$se_type[i]; df = ref_rd$df_type[i]
			info = paste(dk, se, df)
			spec = edi_wald(se = se, df = df)
			# marginal_mean_diff: the g-computation risk difference
			expect_equal(as.numeric(inf$compute_estimate(estimand = "marginal_mean_diff")), ref_rd$estimate[i], tolerance = 1e-7, info = info)
			expect_equal(as.numeric(inf$compute_se(estimand = "marginal_mean_diff", procedure = edi_wald(se = se))), ref_rd$se[i], tolerance = 1e-6, info = info)
			expect_equal(as.numeric(inf$compute_ci(estimand = "marginal_mean_diff", procedure = spec)), c(ref_rd$ci_lo[i], ref_rd$ci_hi[i]), tolerance = 1e-6, info = info)
			expect_equal(as.numeric(inf$compute_pval(estimand = "marginal_mean_diff", procedure = spec)), ref_rd$pval[i], tolerance = 1e-6, info = info)
			# marginal_ratio: the log risk ratio (the class reports it on the log scale)
			j = which(ref_rr$se_type == se & ref_rr$df_type == df)
			s_log = ref_rr$se[j] / ref_rr$estimate[j]
			expect_equal(as.numeric(inf$compute_estimate(estimand = "marginal_ratio")), log(ref_rr$estimate[j]), tolerance = 1e-7, info = info)
			expect_equal(as.numeric(inf$compute_se(estimand = "marginal_ratio", procedure = edi_wald(se = se))), s_log, tolerance = 1e-6, info = info)
			expect_equal(as.numeric(inf$compute_ci(estimand = "marginal_ratio", procedure = spec)), log(c(ref_rr$ci_lo[j], ref_rr$ci_hi[j])), tolerance = 1e-6, info = info)
			expect_equal(as.numeric(inf$compute_pval(estimand = "marginal_ratio", procedure = spec)), ref_rr$pval[j], tolerance = 1e-6, info = info)
		}
		# "classical" is the delta method on the model-based covariance: the class's own marginal SE
		for (e in c("marginal_mean_diff", "marginal_ratio")) {
			expect_equal(as.numeric(inf$compute_se(estimand = e, procedure = edi_wald(se = "classical"))),
				as.numeric(inf$compute_se(estimand = e, procedure = edi_wald(se = "class_default"))), tolerance = 1e-5, info = paste(dk, e))
		}
		# the conditional sandwich is untouched by a marginal call before or after it
		cond = as.numeric(inf$compute_se(procedure = edi_wald(se = "HC3")))
		invisible(inf$compute_se(estimand = "marginal_mean_diff", procedure = edi_wald(se = "HC3")))
		expect_equal(as.numeric(inf$compute_se(procedure = edi_wald(se = "HC3"))), cond, info = dk)
		expect_false(isTRUE(all.equal(cond, as.numeric(inf$compute_se(estimand = "marginal_mean_diff", procedure = edi_wald(se = "HC3"))))), info = dk)
	}
})

test_that("an estimand equal to the treatment coefficient keeps the coefficient's sandwich", {
	skip_on_cran()
	skip_without_glm_sandwich_parts()
	cases = list(c("InferenceCountPoisson", "marginal_ratio"), c("InferenceCountQuasiPoisson", "marginal_ratio"),
		c("InferenceIncidBinomialIdentityRiskDiff", "marginal_mean_diff"))
	for (cs in cases) for (dk in c("unit", "cluster")) {
		inf = rse_glm_new(cs[1L], rse_glm_design(cs[1L], dk))
		expect_equal(as.numeric(inf$compute_estimate(estimand = cs[2L])), as.numeric(inf$compute_estimate()), tolerance = 1e-10, info = paste(cs, dk))
		for (se in rse_me_sandwich_se(dk)) {
			info = paste(cs[1L], cs[2L], dk, se)
			expect_equal(as.numeric(suppressWarnings(inf$compute_ci(estimand = cs[2L], procedure = edi_wald(se = se)))),
				as.numeric(suppressWarnings(inf$compute_ci(procedure = edi_wald(se = se)))), tolerance = 1e-8, info = info)
			expect_identical(procedure_used(suppressWarnings(inf$compute_se(estimand = cs[2L], procedure = edi_wald(se = se))))$args$se, se, info = info)
		}
	}
})

test_that("the Poisson-family marginal mean difference: the delta-method sandwich matches sandwich / clubSandwich on glm()", {
	skip_on_cran()
	skip_without_glm_sandwich_parts()
	skip_without_log_link_marginal_kernel()
	skip_if_not_installed("sandwich")
	skip_if_not_installed("clubSandwich")
	for (cl in c("InferenceCountPoisson", "InferenceCountQuasiPoisson")) for (dk in c("unit", "cluster")) {
		inf = rse_glm_new(cl, rse_glm_design(cl, dk))
		ref = rse_glm_reference_case(cl, dk, effect = "md_log")
		for (i in seq_len(nrow(ref))) {
			se = ref$se_type[i]; df = ref$df_type[i]
			info = paste(cl, dk, se, df)
			spec = edi_wald(se = se, df = df)
			expect_equal(as.numeric(inf$compute_estimate(estimand = "marginal_mean_diff")), ref$estimate[i], tolerance = 1e-7, info = info)
			expect_equal(as.numeric(inf$compute_se(estimand = "marginal_mean_diff", procedure = edi_wald(se = se))), ref$se[i], tolerance = 1e-6, info = info)
			ci = as.numeric(inf$compute_ci(estimand = "marginal_mean_diff", procedure = spec))
			expect_equal(ci, c(ref$ci_lo[i], ref$ci_hi[i]), tolerance = 1e-6, info = info)
			expect_equal(mean(ci), ref$estimate[i], tolerance = 1e-7, info = info)
			expect_equal(as.numeric(inf$compute_pval(estimand = "marginal_mean_diff", procedure = spec)), ref$pval[i], tolerance = 1e-6, info = info)
		}
		# "classical" is the delta method on the model-based covariance (quasi-Poisson: phi x (X'WX)^-1): the class's own marginal SE
		expect_equal(as.numeric(inf$compute_se(estimand = "marginal_mean_diff", procedure = edi_wald(se = "classical"))),
			as.numeric(inf$compute_se(estimand = "marginal_mean_diff", procedure = edi_wald(se = "class_default"))), tolerance = 1e-5, info = paste(cl, dk))
		# the conditional sandwich is untouched by a marginal call before or after it
		cond = as.numeric(inf$compute_se(procedure = edi_wald(se = "HC2")))
		invisible(inf$compute_se(estimand = "marginal_mean_diff", procedure = edi_wald(se = "HC2")))
		expect_equal(as.numeric(inf$compute_se(procedure = edi_wald(se = "HC2"))), cond, info = paste(cl, dk))
	}
})

# Tier 3 gave these classes sandwich SEs for the treatment coefficient only; their marginal estimands keep the
# class's own SE, and an explicit HC type is refused with a reason.
marginal_sandwich_refused = c(
	"InferenceCountHurdlePoisson marginal_mean_diff", "InferenceCountHurdlePoisson marginal_ratio",
	"InferenceCountZeroInflatedPoisson marginal_mean_diff", "InferenceCountZeroInflatedPoisson marginal_ratio",
	"InferencePropBetaRegr marginal_mean_diff", "InferencePropZeroOneInflatedBetaRegr marginal_mean_diff")

test_that("every class x estimand with a sandwich_fit has a sandwich rule, except the listed marginal estimands", {
	refused = character()
	for (cl in names(EDI:::EDI_UNIFIED_CLASS_SUPPORT)) {
		sup = EDI:::EDI_UNIFIED_CLASS_SUPPORT[[cl]]
		if (is.na(EDI:::edi_unified_wald_sandwich_kind(cl))) next
		for (e in sup$estimands %||% "conditional") {
			if (is.na(EDI:::edi_unified_wald_sandwich_estimand_rule(cl, e))) refused = c(refused, paste(cl, e))
		}
	}
	expect_setequal(refused, marginal_sandwich_refused)
	inf = unified_api_fixture_object("InferencePropBetaRegr")
	expect_error(inf$compute_se(estimand = "marginal_mean_diff", procedure = edi_wald(se = "HC1")), class = "edi_unsupported_procedure")
	expect_identical(procedure_used(inf$compute_ci(estimand = "marginal_mean_diff"))$args$se, "class_default")
	expect_identical(EDI:::edi_unified_wald_sandwich_estimand_rule("InferenceCountPoisson", "marginal_mean_diff"), "delta")
	expect_identical(EDI:::edi_unified_wald_sandwich_estimand_rule("InferenceCountQuasiPoisson", "marginal_mean_diff"), "delta")
})

test_that("se = \"auto\" still resolves to the class's own SE under every non-conditional estimand", {
	skip_on_cran()
	for (cl in c("InferenceCountPoisson", "InferenceCountQuasiPoisson", "InferenceIncidLogRegr", "InferenceIncidBinomialIdentityRiskDiff")) {
		inf = rse_glm_new(cl, rse_glm_design(cl, "unit"))
		for (e in setdiff(inf$get_supported_estimands(), "conditional")) {
			r = suppressWarnings(inf$compute_ci(estimand = e))
			expect_identical(procedure_used(r)$args$se, "class_default", info = paste(cl, e))
			expect_equal(as.numeric(r), as.numeric(suppressWarnings(inf$compute_ci(estimand = e, procedure = edi_wald(se = "class_default")))), info = paste(cl, e))
		}
	}
})
