# v1.1.0-TODO-298 part 3 / unified_procedure_api.md TODO-8 (section 7): under edi_bootstrap() the beta_j rows are
# percentile intervals of the replicate coefficient vectors from the SAME resamples (B, seed, resampling scheme)
# as the treatment's, so the treatment column of those replicates is exactly the treatment's own draws.

test_that("OLS: the beta_j percentile CIs come from the treatment's own replicates", {
	skip_on_cran()
	ols = unified_api_fixture_object("InferenceContinOLS")$duplicate()
	sp = edi_bootstrap(B = 99, seed = 3L, type = "percentile")
	ci = ols$compute_ci(procedure = sp)
	draws = resampled_draws(ci)
	capture.output(tab <- ols$get_summary(procedure = sp))
	cf = ols$get_coefficients()
	reps = EDI:::edi_summary_bootstrap_coefficients(ols, ols$.__enclos_env__$private, procedure_used(ci), names(cf))
	# the treatment column of the kept vectors IS the treatment's draws
	expect_equal(unname(reps[, "treatment"]), as.numeric(draws), tolerance = 1e-10)
	# so the treatment row's percentile CI is that column's percentile interval
	expect_equal(unname(quantile(reps[, "treatment"], c(0.025, 0.975), type = 8)), as.numeric(ci), tolerance = 1e-10)
	cov_rows = setdiff(names(cf), "treatment")
	for (nm in cov_rows) {
		expect_equal(unname(tab[nm, "95% lower"]), unname(quantile(reps[, nm], 0.025, type = 8)), info = nm)
		expect_equal(unname(tab[nm, "95% upper"]), unname(quantile(reps[, nm], 0.975, type = 8)), info = nm)
		expect_equal(unname(tab[nm, "Std. Error"]), stats::sd(reps[, nm]), info = nm)
		expect_equal(unname(tab[nm, "Estimate"]), unname(cf[nm]), info = nm)
		expect_true(is.na(tab[nm, "p-value"]), info = nm)
		expect_identical(tab[nm, "procedure"], "bootstrap(type = percentile)", info = nm)
	}
	expect_true(any(grepl("percentile intervals from the 99 usable replicates", attr(tab, "notes"))))
})

test_that("OLS: the replicate pass is reproducible and leaves the object and the session RNG untouched", {
	skip_on_cran()
	ols = unified_api_fixture_object("InferenceContinOLS")$duplicate()
	sp = edi_bootstrap(B = 49, seed = 11L, type = "percentile")
	ci = ols$compute_ci(procedure = sp)
	set.seed(99); rng0 = .Random.seed
	capture.output(t1 <- ols$get_summary(procedure = sp))
	expect_identical(.Random.seed, rng0)
	capture.output(t2 <- ols$get_summary(procedure = sp))
	expect_equal(t1[, 1:5], t2[, 1:5])
	expect_equal(as.numeric(ols$compute_ci(procedure = sp)), as.numeric(ci))
})

test_that("logistic: the beta_j percentile CIs come from the treatment's own replicates", {
	skip_on_cran()
	lg = unified_api_fixture_object("InferenceIncidLogRegr")$duplicate()
	sp = edi_bootstrap(B = 49, seed = 2L, type = "percentile")
	ci = lg$compute_ci(procedure = sp)
	capture.output(tab <- lg$get_summary(procedure = sp))
	cf = lg$get_coefficients()
	reps = EDI:::edi_summary_bootstrap_coefficients(lg, lg$.__enclos_env__$private, procedure_used(ci), names(cf))
	ok = stats::complete.cases(reps)
	expect_equal(unname(reps[ok, "treatment"]), as.numeric(resampled_draws(ci)), tolerance = 1e-6)
	for (nm in setdiff(names(cf), "treatment")) {
		expect_equal(unname(tab[nm, "95% lower"]), unname(quantile(reps[ok, nm], 0.025, type = 8)), info = nm)
		expect_equal(unname(tab[nm, "95% upper"]), unname(quantile(reps[ok, nm], 0.975, type = 8)), info = nm)
	}
})

test_that("Weibull and a KK class: the replicate pass keeps the treatment's draws", {
	skip_on_cran()
	checked = character()
	for (cl in c("InferenceSurvivalWeibullRegr", "InferenceIncidKKModifiedPoisson")) {
		inf = unified_api_fixture_object(cl)$duplicate()
		sp = edi_bootstrap(B = 29, seed = 4L, type = "percentile")
		ci = tryCatch(inf$compute_ci(procedure = sp), error = function(e) NULL)
		if (is.null(ci) || is.null(resampled_draws(ci))) next  # a class whose bootstrap records no draws here has nothing to compare
		checked = c(checked, cl)
		cf = inf$get_coefficients()
		reps = EDI:::edi_summary_bootstrap_coefficients(inf, inf$.__enclos_env__$private, procedure_used(ci), names(cf))
		ok = stats::complete.cases(reps)
		expect_equal(unname(reps[ok, "treatment"]), as.numeric(resampled_draws(ci)), tolerance = 1e-5, info = cl)
	}
	expect_true("InferenceSurvivalWeibullRegr" %in% checked)
})

test_that("get_summary() refuses the Bayesian and m-out-of-n bootstraps on a class with a full fit (beta_j rows planned for v1.4.0-TODO-24)", {
	skip_on_cran()
	ols = unified_api_fixture_object("InferenceContinOLS")$duplicate()
	expect_error(ols$get_summary(procedure = edi_bootstrap(B = 49, seed = 3L, weights = "bayesian", type = "percentile")),
		class = "edi_unsupported_procedure", regexp = "Bayesian bootstrap.*planned for EDI v1\\.4\\.0")
	expect_error(ols$get_summary(procedure = edi_bootstrap(B = 49, seed = 3L, m = 20L, type = "percentile")),
		class = "edi_unsupported_procedure", regexp = "m-out-of-n bootstrap.*planned for EDI v1\\.4\\.0")
	# the verbs still answer, and the ordinary bootstrap still gets its rows
	expect_s3_class(ols$compute_se(procedure = edi_bootstrap(B = 49, seed = 3L, weights = "bayesian")), "edi_result")
	capture.output(tab <- ols$get_summary(procedure = edi_bootstrap(B = 49, seed = 3L, type = "percentile")))
	expect_true(all(grepl("^bootstrap", tab[setdiff(rownames(tab), "treatment"), "procedure"])))
})
