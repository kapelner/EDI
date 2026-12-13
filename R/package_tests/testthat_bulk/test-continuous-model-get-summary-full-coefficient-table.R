# v1.0.7-TODO-86: get_summary() on the model-based continuous classes prints the
# full coefficient table (intercept, treatment, every covariate), not only the
# treatment row.
# Updated 2026-12-12 for DECISION-v1.1.0-TODO-294u and v1.1.0-TODO-298 part 1: the no-argument table
# has six columns (Estimate, Std. Error, statistic, p-value, 95% lower, 95% upper), and on the tier-1/2
# classes (hc_sandwich_standard_errors_all_classes.md TODO-10) every row's SE is the default
# edi_wald() sandwich: HC2 on a unit design (sandwich::vcovHC(lm, "HC2")), CR2 on a cluster design
# (clubSandwich::vcovCR(lm, type = "CR2")), on the treatment's Bell-McCaffrey t reference, with a header
# line naming both. OLS still matches summary(lm()) under get_summary(procedure = edi_wald(se =
# "class_default")). Classes whose default is their own SE are unchanged: robust regression matches
# summary(MASS::rlm()) and quantile regression has a finite SE on every row.

summary_full_table_design = function(n = 60L, seed = 20261127L){
	old_seed = if (exists(".Random.seed", envir = globalenv())) get(".Random.seed", envir = globalenv()) else NULL
	on.exit(if (!is.null(old_seed)) assign(".Random.seed", old_seed, envir = globalenv()), add = TRUE)
	set.seed(seed)
	X = data.frame(x1 = rnorm(n), x2 = rnorm(n))
	des = DesignFixedBernoulli$new(n = n, response_type = "continuous", verbose = FALSE)
	des$add_all_subjects_to_experiment(X)
	des$assign_w_to_all_subjects()
	des$add_all_subject_responses(1 + 0.5 * des$get_w() + X$x1 - 0.5 * X$x2 + rnorm(n))
	des
}

summary_full_table_reference_data = function(des){
	X = des$get_X()
	data.frame(y = des$get_y(), treatment = des$get_w(), x1 = X[, "x1"], x2 = X[, "x2"])
}

quiet_summary = function(inf){
	tab = NULL
	out = utils::capture.output(tab <- suppressWarnings(inf$get_summary()))
	attr(tab, "printed") = out
	tab
}

# The treatment coefficient's Bell-McCaffrey (Satterthwaite) df: clubSandwich's CR2 test, with one
# cluster per subject on a unit design (where CR2 is HC2).
summary_full_table_bm_df = function(fit, cluster, coef_name = "treatment"){
	ct = clubSandwich::coef_test(fit, vcov = "CR2", cluster = cluster, test = "Satterthwaite")
	ct$df_Satt[match(coef_name, ct$Coef)]
}

# Every row of a six-column table: SE as given, statistic = Estimate / SE, two-sided p-value and
# 95% interval on t(df). The treatment row's interval is the default compute_ci() itself.
# The no-argument table uses the treatment contrast's df on every row (edi_summary_default_robust_table();
# see DECISION-v1.1.0-TODO-298b, pending: if each row gets its own df, pass a df vector here).
expect_summary_rows_consistent = function(tab, se_ref, df, info = NULL){
	expect_identical(ncol(tab), 6L, info = info)
	expect_identical(colnames(tab)[5:6], c("95% lower", "95% upper"), info = info)
	est = unname(tab[, 1])
	expect_equal(unname(tab[, 2]), unname(se_ref), tolerance = 1e-8, info = info)
	expect_equal(unname(tab[, 3]), est / unname(se_ref), tolerance = 1e-8, info = info)
	expect_equal(unname(tab[, 4]), 2 * stats::pt(-abs(est / unname(se_ref)), df), tolerance = 1e-6, info = info)
	q = stats::qt(0.975, df)
	expect_equal(unname(tab[, 5]), est - q * unname(se_ref), tolerance = 1e-6, info = info)
	expect_equal(unname(tab[, 6]), est + q * unname(se_ref), tolerance = 1e-6, info = info)
}

test_that("InferenceContinOLS get_summary() shows every coefficient with the HC2 sandwich on every row", {
	skip_if_not_installed("sandwich")
	skip_if_not_installed("clubSandwich")
	des = summary_full_table_design()
	dat = summary_full_table_reference_data(des)
	fit = stats::lm(y ~ treatment + x1 + x2, data = dat)
	se_hc2 = sqrt(diag(sandwich::vcovHC(fit, type = "HC2")))
	df_bm = summary_full_table_bm_df(fit, seq_len(nrow(dat)))
	for (harden in c(TRUE, FALSE)) {
		info = paste("harden", harden)
		inf = InferenceContinOLS$new(des, harden = harden)
		inf$compute_estimate()
		tab = quiet_summary(inf)
		expect_identical(rownames(tab), c("(Intercept)", "treatment", "x1", "x2"), info = info)
		expect_equal(unname(tab[, 1]), unname(stats::coef(fit)), tolerance = 1e-8, info = info)
		expect_match(attr(tab, "se_header"), "HC2 sandwich on every row", fixed = TRUE, info = info)
		expect_match(attr(tab, "se_header"), "bell_mccaffrey", fixed = TRUE, info = info)
		expect_identical(attr(tab, "printed")[1], attr(tab, "se_header"), info = info)
		expect_summary_rows_consistent(tab, se_hc2, df_bm, info = info)
		# the treatment row is the default verbs, which equal the explicit HC2 call
		expect_equal(unname(tab["treatment", 2]), as.numeric(inf$compute_se(procedure = edi_wald(se = "HC2"))), tolerance = 1e-12, info = info)
		expect_equal(unname(tab["treatment", 5:6]), as.numeric(inf$compute_ci(procedure = edi_wald(se = "HC2"))), tolerance = 1e-12, info = info)
	}
})

test_that("InferenceContinOLS get_summary(procedure = edi_wald(se = \"class_default\")) still matches summary(lm())", {
	des = summary_full_table_design()
	dat = summary_full_table_reference_data(des)
	ref = summary(stats::lm(y ~ treatment + x1 + x2, data = dat))$coefficients
	inf = InferenceContinOLS$new(des)
	tab = NULL
	invisible(utils::capture.output(tab <- suppressWarnings(inf$get_summary(procedure = edi_wald(se = "class_default")))))
	expect_identical(rownames(tab), c("(Intercept)", "treatment", "x1", "x2"))
	expect_equal(unname(tab[, "Estimate"]), unname(ref[, 1]), tolerance = 1e-8)
	expect_equal(unname(tab[, "Std. Error"]), unname(ref[, 2]), tolerance = 1e-8)
	expect_equal(unname(tab[, "p-value"]), unname(ref[, 4]), tolerance = 1e-8)
	expect_equal(unname(tab["treatment", "Std. Error"]), inf$.__enclos_env__$private$cached_values$s_beta_hat_T, tolerance = 1e-12)
})

test_that("InferenceContinOLS get_summary() with no covariates shows intercept and treatment, HC2 on both rows", {
	skip_if_not_installed("sandwich")
	skip_if_not_installed("clubSandwich")
	des = summary_full_table_design()
	inf = InferenceContinOLS$new(des, model_formula = ~ 1)
	tab = quiet_summary(inf)
	dat = summary_full_table_reference_data(des)
	fit = stats::lm(y ~ treatment, data = dat)
	expect_identical(rownames(tab), c("(Intercept)", "treatment"))
	expect_equal(unname(tab[, 1]), unname(stats::coef(fit)), tolerance = 1e-8)
	expect_match(attr(tab, "se_header"), "HC2 sandwich on every row", fixed = TRUE)
	expect_summary_rows_consistent(tab, sqrt(diag(sandwich::vcovHC(fit, type = "HC2"))), summary_full_table_bm_df(fit, seq_len(nrow(dat))))
})

test_that("InferenceContinOLS get_summary() on a cluster design uses CR2 on every row with the clusters' Bell-McCaffrey df", {
	skip_if_not_installed("clubSandwich")
	old_seed = if (exists(".Random.seed", envir = globalenv())) get(".Random.seed", envir = globalenv()) else NULL
	on.exit(if (!is.null(old_seed)) assign(".Random.seed", old_seed, envir = globalenv()), add = TRUE)
	set.seed(1L)
	G = 20L; m = 10L; n = G * m
	cl = rep(seq_len(G), each = m)
	u = rnorm(G, sd = 2)[cl]
	X = data.frame(pretest = rnorm(n) + u / 2, school = factor(cl))
	des = DesignFixedCluster$new(n = n, response_type = "continuous", cluster_col = "school", verbose = FALSE)
	des$add_all_subjects_to_experiment(X)
	des$assign_w_to_all_subjects()
	w = des$get_w()
	des$add_all_subject_responses(0.5 * X$pretest + u + w + rnorm(n))
	inf = InferenceContinOLS$new(des)
	tab = quiet_summary(inf)
	fit = stats::lm(y ~ treatment + pretest, data = data.frame(y = des$get_y(), treatment = w, pretest = X$pretest))
	expect_identical(rownames(tab), c("(Intercept)", "treatment", "pretest"))
	expect_equal(unname(tab[, 1]), unname(stats::coef(fit)), tolerance = 1e-8)
	expect_match(attr(tab, "se_header"), "CR2b sandwich on every row", fixed = TRUE)
	expect_match(attr(tab, "se_header"), "20 clusters", fixed = TRUE)
	se_cr2 = sqrt(diag(as.matrix(clubSandwich::vcovCR(fit, cluster = cl, type = "CR2"))))
	expect_summary_rows_consistent(tab, se_cr2, summary_full_table_bm_df(fit, cl))
	expect_equal(unname(tab["treatment", 5:6]), as.numeric(inf$compute_ci(procedure = edi_wald(se = "CR2b"))), tolerance = 1e-12)
})

test_that("InferenceContinLin get_summary() rows are named and use the HC2 sandwich", {
	skip_if_not_installed("sandwich")
	skip_if_not_installed("clubSandwich")
	des = summary_full_table_design()
	tab = quiet_summary(InferenceContinLin$new(des))
	expect_identical(rownames(tab), c("(Intercept)", "treatment", "x1", "x2", "treatment:x1", "treatment:x2"))
	# Lin (2013): treatment fully interacted with the covariates centered at their sample means
	dat = summary_full_table_reference_data(des)
	dat$x1 = dat$x1 - mean(dat$x1)
	dat$x2 = dat$x2 - mean(dat$x2)
	fit = stats::lm(y ~ treatment + x1 + x2 + treatment:x1 + treatment:x2, data = dat)
	expect_equal(unname(tab[, 1]), unname(stats::coef(fit)), tolerance = 1e-8)
	expect_match(attr(tab, "se_header"), "HC2 sandwich on every row", fixed = TRUE)
	expect_summary_rows_consistent(tab, sqrt(diag(sandwich::vcovHC(fit, type = "HC2"))), summary_full_table_bm_df(fit, seq_len(nrow(dat))))
})

test_that("InferenceContinRobustRegr get_summary() shows every coefficient and matches summary(MASS::rlm())", {
	skip_if_not_installed("MASS")
	des = summary_full_table_design()
	dat = summary_full_table_reference_data(des)
	Xm = cbind("(Intercept)" = 1, treatment = dat$treatment, x1 = dat$x1, x2 = dat$x2)
	# The C++ MM backend uses its own S-estimator start, so its MM coefficients are
	# not MASS's; compare it to MASS under method = "M" only.
	cases = list(list(use_rcpp = TRUE, method = "M"), list(use_rcpp = FALSE, method = "M"), list(use_rcpp = FALSE, method = "MM"))
	for (cs in cases) {
		info = paste("use_rcpp", cs$use_rcpp, "method", cs$method)
		inf = InferenceContinRobustRegr$new(des, use_rcpp = cs$use_rcpp, method = cs$method)
		inf$compute_pval(procedure = edi_wald())
		tab = quiet_summary(inf)
		expect_identical(rownames(tab), c("(Intercept)", "treatment", "x1", "x2"), info = info)
		ref = summary(MASS::rlm(x = Xm, y = dat$y, method = cs$method))$coefficients
		expect_equal(unname(tab[, 1]), unname(ref[, 1]), tolerance = 1e-4, info = info)
		expect_equal(unname(tab[, 2]), unname(ref[, 2]), tolerance = 1e-4, info = info)
		expect_equal(unname(tab["treatment", 2]), inf$.__enclos_env__$private$cached_values$s_beta_hat_T, tolerance = 1e-10, info = info)
		# its default Wald SE is its own (tier 3 not yet on the sandwich default): no SE header, and the
		# interval columns are Wald on t(n - p), the treatment row the class's own compute_ci()
		expect_null(attr(tab, "se_header"), info = info)
		expect_summary_rows_consistent(tab, tab[, 2], nrow(dat) - ncol(Xm), info = info)
		expect_equal(unname(tab["treatment", 2]), as.numeric(inf$compute_se(procedure = edi_wald(se = "class_default"))), tolerance = 1e-10, info = info)
	}
})

test_that("InferenceContinQuantileRegr get_summary() shows a standard error for every coefficient", {
	skip_if_not_installed("quantreg")
	des = summary_full_table_design()
	inf = InferenceContinQuantileRegr$new(des)
	inf$compute_pval(procedure = edi_wald())
	tab = quiet_summary(inf)
	expect_identical(rownames(tab), c("(Intercept)", "treatment", "x1", "x2"))
	expect_true(all(is.finite(tab[, 2]) & tab[, 2] > 0))
	expect_equal(unname(tab["treatment", 2]), inf$.__enclos_env__$private$cached_values$s_beta_hat_T, tolerance = 1e-12)
	# own (nid) SE on a unit design: no SE header; Wald interval columns on t(n - p)
	expect_null(attr(tab, "se_header"))
	expect_summary_rows_consistent(tab, tab[, 2], des$get_n() - 4L)
})
