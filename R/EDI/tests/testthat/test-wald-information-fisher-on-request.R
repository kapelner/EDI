# v1.1.0-TODO-313, DECISION-v1.1.0-TODO-313b (amending DECISION-v1.0.6-TODO-215a): edi_wald(information = ) is a
# real choice. "auto" / "observed" keep the class's own Wald SE (unchanged); "fisher" gives the SE, CI and p-value
# from the Fisher hook at the MLE on classes whose Fisher hook is the expected information (registry provenance);
# on equal-by-theory classes both values give the class's numbers and the result says so; refused where the class
# offers no Fisher information, with a sandwich SE, and on a marginal estimand.

skip_on_cran()

wf_offering = function() names(Filter(isTRUE, sapply(names(EDI:::EDI_INFERENCE_INFORMATION_PROVENANCE), EDI:::edi_information_offers_fisher)))

test_that("information = \"fisher\" gives the Wald SE, CI and p-value from the Fisher hook at the MLE", {
	z = stats::qnorm(0.975)
	for (cl in wf_offering()) {
		inf = unified_api_fixture_object(cl)
		priv = inf$.__enclos_env__$private
		prov = EDI:::edi_information_provenance(cl)
		se_f = suppressWarnings(inf$compute_se(procedure = edi_wald(information = "fisher")))
		se_o = suppressWarnings(inf$compute_se(procedure = edi_wald(information = "observed")))
		se_c = suppressWarnings(inf$compute_se(procedure = edi_wald(se = "class_default")))
		# "observed" is the class's own SE (unchanged)
		expect_identical(as.numeric(se_o), as.numeric(se_c), label = cl)
		ci_f = suppressWarnings(inf$compute_ci(procedure = edi_wald(information = "fisher")))
		ci_o = suppressWarnings(inf$compute_ci(procedure = edi_wald(information = "observed")))
		p_f = suppressWarnings(inf$compute_pval(delta = 0.1, procedure = edi_wald(information = "fisher")))
		p_o = suppressWarnings(inf$compute_pval(delta = 0.1, procedure = edi_wald(information = "observed")))
		expect_identical(attr(ci_f, "diagnostics")$information_source_used, "fisher", label = cl)
		if (identical(prov$fisher, "expected")) {
			spec = priv$get_likelihood_test_spec()
			info = priv$get_information_matrix(spec = spec, preference = "fisher")
			ref = sqrt(solve(as.matrix(info))[spec$j, spec$j])
			est = as.numeric(inf$compute_estimate())
			expect_equal(as.numeric(se_f), ref, tolerance = 1e-8, label = cl)
			expect_equal(diff(as.numeric(ci_f)) / 2, z * ref, tolerance = 1e-8, label = cl)
			expect_equal(mean(as.numeric(ci_f)), est, tolerance = 1e-8, label = cl)
			expect_equal(as.numeric(p_f), 2 * stats::pnorm(-abs(est - 0.1) / ref), tolerance = 1e-8, label = cl)
			# an explicit df: the t reference with the same SE
			p_t = suppressWarnings(inf$compute_pval(delta = 0.1, procedure = edi_wald(information = "fisher", df = 20)))
			expect_equal(as.numeric(p_t), 2 * stats::pt(-abs(est - 0.1) / ref, df = 20), tolerance = 1e-8, label = cl)
			expect_null(attr(ci_f, "diagnostics")$information_note)
		} else {
			# equal by theory: the same numbers as "observed", and the result says so
			expect_identical(as.numeric(se_f), as.numeric(se_o), label = cl)
			expect_identical(as.numeric(ci_f), as.numeric(ci_o), label = cl)
			expect_identical(as.numeric(p_f), as.numeric(p_o), label = cl)
			expect_match(attr(ci_f, "diagnostics")$information_note, "^fisher \\(equal to the observed information by theory", label = cl)
		}
	}
})

test_that("where the Fisher and observed information differ, so do the two Wald SEs", {
	for (cl in c("InferencePropBetaRegr", "InferenceOrdinalCloglogRegr", "InferenceOrdinalCauchitRegr", "InferenceIncidProbitRegr")) {
		inf = unified_api_fixture_object(cl)
		se_f = as.numeric(suppressWarnings(inf$compute_se(procedure = edi_wald(information = "fisher"))))
		se_o = as.numeric(suppressWarnings(inf$compute_se(procedure = edi_wald(information = "observed"))))
		expect_gt(abs(se_f - se_o) / se_o, 1e-4, label = cl)
	}
	inf = unified_api_fixture_object("InferencePropBetaRegr")
	expect_equal(as.numeric(suppressWarnings(inf$compute_se(procedure = edi_wald(information = "fisher")))), 0.1043224, tolerance = 1e-6)
	expect_equal(as.numeric(suppressWarnings(inf$compute_se(procedure = edi_wald(information = "observed")))), 0.1042009, tolerance = 1e-6)
	inf = unified_api_fixture_object("InferenceOrdinalCloglogRegr")
	expect_equal(as.numeric(suppressWarnings(inf$compute_se(procedure = edi_wald(information = "fisher")))), 0.3960804, tolerance = 1e-6)
})

test_that("information = \"fisher\" on edi_wald() is refused where it does not apply", {
	inf = unified_api_fixture_object("InferenceCountNegBin")
	expect_error(inf$compute_se(procedure = edi_wald(information = "fisher")), "does not support this Wald procedure")
	inf = unified_api_fixture_object("InferencePropBetaRegr")
	expect_error(inf$compute_ci(estimand = "marginal_mean_diff", procedure = edi_wald(information = "fisher")),
		"delta-method SE")
	expect_true(all(is.finite(as.numeric(suppressWarnings(inf$compute_ci(estimand = "marginal_mean_diff", procedure = edi_wald(information = "observed")))))))
	ols = unified_api_fixture_object("InferenceContinOLS")
	expect_error(ols$compute_se(procedure = edi_wald(se = "HC1", information = "fisher")), "does not support this Wald procedure")
})
