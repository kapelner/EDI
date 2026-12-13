# v1.1.0-TODO-298 part 3 / unified_procedure_api.md TODO-8 (section 7): the intercept and covariate (beta_j) rows
# of get_summary(procedure = ): Wald SEs from the fit's covariance matrix (the sandwich diagonal under
# edi_wald(se = <HC type>)), the corrected coefficient vector when an estimate type produced one, and never a
# randomization (or likelihood-test) result on a beta_j row.

bj_manual_hc = function(X, y, b, type, family) {
	# hat-matrix-free HC0 / HC3 sandwich for OLS and logistic fits, from the design, response and coefficients
	if (identical(family, "ols")) {
		e = as.numeric(y - X %*% b); w = rep(1, length(y))
	} else {
		p = stats::plogis(as.numeric(X %*% b)); e = as.numeric(y - p); w = p * (1 - p)
	}
	bread = solve(crossprod(X, X * w))
	h = rowSums((X %*% bread) * X * w)
	adj = switch(type, HC0 = 1, HC3 = 1 / (1 - h)^2)
	bread %*% crossprod(X, X * (e^2 * adj)) %*% bread
}

test_that("the beta_j rows of an OLS summary are the fit's coefficients with the covariance diagonal's Wald SEs", {
	skip_on_cran()
	ols = unified_api_fixture_object("InferenceContinOLS")$duplicate()
	tab = NULL
	capture.output(tab <- ols$get_summary(alpha = 0.1, procedure = edi_wald(se = "class_default")))
	cf = ols$get_coefficients()
	V = ols$get_vcov()
	expect_identical(rownames(tab), names(cf))
	expect_equal(unname(tab[["Estimate"]]), unname(cf))
	cov_rows = setdiff(names(cf), "treatment")
	expect_equal(tab[cov_rows, "Std. Error"], unname(sqrt(diag(V))[cov_rows]))
	df = as.numeric(ols$.__enclos_env__$private$cached_values$df)
	z = tab[cov_rows, "Estimate"] / tab[cov_rows, "Std. Error"]
	expect_equal(tab[cov_rows, "p-value"], unname(2 * stats::pt(-abs(z), df)))
	q = stats::qt(0.95, df)
	expect_equal(tab[cov_rows, "90% lower"], tab[cov_rows, "Estimate"] - q * tab[cov_rows, "Std. Error"])
	expect_equal(tab[cov_rows, "90% upper"], tab[cov_rows, "Estimate"] + q * tab[cov_rows, "Std. Error"])
	expect_true(all(tab[cov_rows, "procedure"] == "wald"))
	# the treatment row is still the verbs' (a row of the same table, not a different procedure)
	expect_equal(tab["treatment", "Std. Error"], as.numeric(ols$compute_se(procedure = edi_wald(se = "class_default"))))
	expect_length(attr(tab, "notes"), 0L)
})

test_that("OLS beta_j SEs under edi_wald(se = HC3) / HC0 match the sandwich diagonal", {
	skip_on_cran()
	ols = unified_api_fixture_object("InferenceContinOLS")$duplicate()
	ctx = {ols$compute_estimate(estimate_only = FALSE); ols$.__enclos_env__$private$cached_values$likelihood_test_context}
	y = as.numeric(ols$.__enclos_env__$private$y)
	b = ols$get_coefficients()
	for (type in c("HC0", "HC3")) {
		capture.output(tab <- ols$get_summary(procedure = edi_wald(se = type)))
		ref = sqrt(diag(bj_manual_hc(ctx$X, y, b, type, "ols")))
		expect_equal(unname(tab[names(b), "Std. Error"]), unname(ref), tolerance = 1e-8, info = type)
		# the CIs and p-values of the beta_j rows follow that SE and the treatment's reference distribution
		expect_true(all(grepl(type, tab[names(b), "procedure"])), info = type)
		cov_rows = setdiff(names(b), "treatment")
		expect_true(all(is.finite(tab[cov_rows, "p-value"])), info = type)
		# and the treatment row is the verb's own SE, which is the same sandwich diagonal
		expect_equal(unname(tab["treatment", "Std. Error"]), as.numeric(ols$compute_se(procedure = edi_wald(se = type))), tolerance = 1e-8, info = type)
	}
})

test_that("logistic beta_j SEs under edi_wald(se = HC0) match the sandwich diagonal (GLM engine)", {
	skip_on_cran()
	lg = unified_api_fixture_object("InferenceIncidLogRegr")$duplicate()
	lg$compute_estimate(estimate_only = FALSE)
	mod = lg$.__enclos_env__$private$cached_mod
	capture.output(tab <- lg$get_summary(procedure = edi_wald(se = "HC0")))
	ref = sqrt(diag(bj_manual_hc(mod$X, as.numeric(lg$.__enclos_env__$private$y), as.numeric(mod$b), "HC0", "logit")))
	expect_equal(unname(tab[names(lg$get_coefficients()), "Std. Error"]), unname(ref), tolerance = 1e-6)
	expect_equal(unname(tab["treatment", "Std. Error"]), as.numeric(lg$compute_se(procedure = edi_wald(se = "HC0"))), tolerance = 1e-8)
})

test_that("a randomization procedure fills only the treatment row; beta_j rows are the default Wald rows with a footnote", {
	skip_on_cran()
	for (cl in c("InferenceContinOLS", "InferenceIncidLogRegr")) {
		inf = unified_api_fixture_object(cl)$duplicate()
		capture.output(tab <- inf$get_summary(procedure = edi_randomization(r = 99, seed = 5L)))
		capture.output(wtab <- inf$get_summary(procedure = edi_wald()))
		cov_rows = setdiff(rownames(tab), "treatment")
		expect_gt(length(cov_rows), 0L)
		expect_match(tab["treatment", "procedure"], "randomization", info = cl)
		expect_false(any(grepl("randomization", tab[cov_rows, "procedure"])), info = cl)
		expect_true(all(grepl("^wald", tab[cov_rows, "procedure"])), info = cl)
		# the beta_j rows are exactly the default Wald rows (SE, p-value, CI), never a randomization result
		expect_equal(tab[cov_rows, 1:5], wtab[cov_rows, 1:5], info = cl)
		expect_true(all(is.finite(tab[cov_rows, "p-value"])), info = cl)
		expect_true(any(grepl("randomization procedure has no coefficient-level result", attr(tab, "notes"))), info = cl)
	}
})

test_that("likelihood-test procedures never reach a beta_j row: Wald is shown with a footnote", {
	skip_on_cran()
	lg = unified_api_fixture_object("InferenceIncidLogRegr")$duplicate()
	for (test in c("lik_ratio", "score")) {
		capture.output(tab <- lg$get_summary(procedure = edi_asymp(test = test)))
		cov_rows = setdiff(rownames(tab), "treatment")
		expect_true(all(grepl("^wald", tab[cov_rows, "procedure"])), info = test)
		expect_true(any(grepl("covariate rows: wald", attr(tab, "notes"))), info = test)
	}
})

test_that("a corrected coefficient vector replaces the Estimate of the beta_j rows and nothing else", {
	skip_on_cran()
	ols = unified_api_fixture_object("InferenceContinOLS")$duplicate()
	priv = ols$.__enclos_env__$private
	cf = ols$get_coefficients()
	corrected = cf + seq_along(cf) / 10
	cn = c("Estimate", "Std. Error", "p-value", "90% lower", "90% upper", "procedure")
	sp = procedure_used(ols$compute_ci(alpha = 0.1, procedure = edi_wald(se = "class_default")))
	res = EDI:::edi_summary_beta_rows(ols, priv, 0.1, sp, "firth", cn, corrected = corrected)
	expect_identical(rownames(res$rows), names(cf))
	expect_equal(res$rows$Estimate, unname(corrected))
	# the SEs are the uncorrected fit's covariance diagonal (the correction's own SE is the treatment's only)
	expect_equal(res$rows[["Std. Error"]], unname(sqrt(diag(ols$get_vcov()))))
	expect_length(res$notes, 0L)
	# a type that returned only the treatment estimate leaves the beta_j estimates raw and says so
	res2 = EDI:::edi_summary_beta_rows(ols, priv, 0.1, sp, "jackknife_bc", cn, corrected = NULL)
	expect_equal(res2$rows$Estimate, unname(cf))
	expect_match(res2$notes, "corrects the treatment estimate only")
})

test_that("jackknife_bc: the treatment row is the corrected estimate and the beta_j rows are the raw fit, footnoted", {
	skip_on_cran()
	ols = unified_api_fixture_object("InferenceContinOLS")$duplicate()
	capture.output(tab <- ols$get_summary(estimate_type = "jackknife_bc", procedure = edi_wald()))
	est = ols$compute_estimate(estimate_type = "jackknife_bc")
	expect_equal(unname(tab["treatment", "Estimate"]), as.numeric(est))
	expect_equal(unname(tab["x1", "Estimate"]), unname(ols$get_coefficients()["x1"]))
	expect_true(any(grepl("corrects the treatment estimate only", attr(tab, "notes"))))
})

test_that("a class without a full fit keeps the one-row table", {
	skip_on_cran()
	lr = unified_api_fixture_object("InferenceSurvivalLogRank")$duplicate()
	capture.output(tab <- lr$get_summary(procedure = "auto", alpha = 0.05))
	expect_identical(rownames(tab), "treatment")
	expect_identical(nrow(tab), 1L)
})

test_that("a G-computation class (coefficient table on another scale than its estimate) shows the treatment row only", {
	skip_on_cran()
	gc = unified_api_fixture_object("InferenceIncidKKGCompRiskDiff")$duplicate()
	capture.output(tab <- gc$get_summary(procedure = edi_wald()))
	expect_identical(rownames(tab), "treatment")
	expect_true(any(grepl("not on the scale of its treatment estimate", attr(tab, "notes"))))
})

test_that("a KK class: the beta_j rows are Wald rows of its own fit", {
	skip_on_cran()
	kk = unified_api_fixture_object("InferenceIncidKKModifiedPoisson")$duplicate()
	capture.output(tab <- kk$get_summary(procedure = edi_wald(se = "class_default")))
	cf = kk$get_coefficients(); V = kk$get_vcov()
	expect_identical(rownames(tab), names(cf))
	cov_rows = setdiff(names(cf), "treatment")
	expect_equal(tab[cov_rows, "Std. Error"], unname(sqrt(diag(V))[cov_rows]))
	expect_equal(tab[cov_rows, "Estimate"], unname(cf[cov_rows]))
	expect_equal(unname(tab["treatment", "Estimate"]), as.numeric(kk$compute_estimate()))
})
