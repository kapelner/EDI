# DECISION-v1.1.0-TODO-294u (d) (hc_sandwich_standard_errors_all_classes.md TODO-10): the no-argument get_summary()
# table uses, for every coefficient row, the same sandwich covariance as the default Wald (HC2 on a design without
# clusters, CR2 on cluster / KK-pair designs, on the tier-1 / tier-2 classes), with a header line naming the SE type
# and df. Classes whose default is still their own SE print their table as before.

gsr_summary = function(inf) {
	out = utils::capture.output(tab <- suppressWarnings(inf$get_summary()))
	list(tab = tab, out = out)
}

test_that("InferenceContinOLS: every row's SE is sandwich::vcovHC(lm, \"HC2\") on a unit design, with a header", {
	skip_on_cran()
	skip_if_not_installed("sandwich")
	d = rse_lin_unit_data()
	m = stats::lm(y ~ w + x, data = d)
	inf = rse_lin_new("InferenceContinOLS", rse_lin_unit_design("continuous"))
	s = gsr_summary(inf)
	expect_true(any(grepl("Standard errors: HC2 sandwich on every row", s$out, fixed = TRUE)))
	expect_true(any(grepl("bell_mccaffrey", s$out, fixed = TRUE)))
	expect_equal(nrow(s$tab), 3L)
	expect_equal(unname(s$tab[, 1L]), unname(stats::coef(m)), tolerance = 1e-8)
	expect_equal(unname(s$tab[, 2L]), unname(sqrt(diag(sandwich::vcovHC(m, type = "HC2")))), tolerance = 1e-8)
	# the treatment row is the default verbs'
	expect_equal(unname(s$tab[2L, 2L]), as.numeric(inf$compute_se()), tolerance = 1e-10)
	expect_equal(unname(s$tab[2L, 4L]), as.numeric(inf$compute_pval()), tolerance = 1e-10)
	expect_equal(unname(s$tab[2L, 5:6]), as.numeric(inf$compute_ci()), tolerance = 1e-10)
})

test_that("InferenceContinOLS: every row's SE is clubSandwich CR2 on a cluster design", {
	skip_on_cran()
	skip_if_not_installed("clubSandwich")
	d = rse_lin_cluster_data()
	m = stats::lm(y ~ w + x + z, data = d)
	inf = rse_lin_new("InferenceContinOLS", rse_lin_cluster_design("continuous"))
	s = gsr_summary(inf)
	expect_true(any(grepl("Standard errors: CR2b sandwich on every row", s$out, fixed = TRUE)))
	V = as.matrix(clubSandwich::vcovCR(m, cluster = d$cl, type = "CR2"))
	expect_equal(unname(s$tab[, 2L]), unname(sqrt(diag(V))), tolerance = 1e-8)
})

test_that("a GLM (InferenceIncidLogRegr): every row's SE is sandwich::vcovHC(glm, \"HC2\")", {
	skip_on_cran()
	skip_if_not_installed("sandwich")
	skip_without_glm_sandwich_parts()
	d = rse_glm_unit_data()
	m = stats::glm(yb ~ w + x, data = d, family = stats::binomial())
	inf = rse_glm_new("InferenceIncidLogRegr", rse_glm_unit_design("InferenceIncidLogRegr"))
	s = gsr_summary(inf)
	expect_true(any(grepl("Standard errors: HC2 sandwich on every row", s$out, fixed = TRUE)))
	expect_true(any(grepl("reference distribution: normal", s$out, fixed = TRUE)))
	expect_equal(unname(s$tab[, 2L]), unname(sqrt(diag(sandwich::vcovHC(m, type = "HC2")))), tolerance = 1e-6)
	expect_identical(colnames(s$tab)[3:4], c("z value", "Pr(>|z|)"))
})

test_that("classes whose default is their own SE print their table as before", {
	skip_on_cran()
	# InferenceAllSimpleMeanDiffPooledVar (DECISION-v1.1.0-TODO-295) and InferenceAllSimpleAverageDiff on a design
	# without clusters (DECISION-v1.1.0-TODO-294t (c))
	for (cl in c("InferenceAllSimpleMeanDiffPooledVar", "InferenceAllSimpleAverageDiff")) {
		inf = rse_lin_new(cl, rse_lin_unit_design("continuous"))
		s = gsr_summary(inf)
		expect_false(any(grepl("Standard errors:", s$out, fixed = TRUE)), info = cl)
		expect_null(attr(s$tab, "se_header"), info = cl)
	}
	# a tier-3 class (v1.1.0-TODO-294 TODO-5): its default is HC1, over (beta, log phi); the coefficient rows are the
	# beta block of that sandwich (the full matrix is get_vcov()'s)
	inf = suppressWarnings(suppressMessages(InferencePropBetaRegr$new(unified_api_fixture_design("proportion"), verbose = FALSE)))
	s = gsr_summary(inf)
	expect_true(any(grepl("Standard errors: HC1 sandwich on every row", s$out, fixed = TRUE)))
	expect_equal(unname(s$tab["treatment", 2L]), as.numeric(suppressWarnings(inf$compute_se())), tolerance = 1e-12)
	V = inf$get_vcov()
	expect_equal(unname(s$tab[rownames(V), 2L]), unname(sqrt(diag(V))), tolerance = 1e-10)
	# InferenceAllSimpleAverageDiff on a cluster design: CR2 (DECISION-v1.1.0-TODO-294t (c))
	inf = rse_lin_new("InferenceAllSimpleAverageDiff", rse_lin_cluster_design("continuous"))
	s = gsr_summary(inf)
	expect_true(any(grepl("Standard errors: CR2b sandwich on every row", s$out, fixed = TRUE)))
	i = match("treatment", rownames(s$tab)); if (is.na(i)) i = nrow(s$tab)
	expect_equal(unname(s$tab[i, 2L]), as.numeric(inf$compute_se(procedure = edi_wald(se = "CR2b"))), tolerance = 1e-10)
})
