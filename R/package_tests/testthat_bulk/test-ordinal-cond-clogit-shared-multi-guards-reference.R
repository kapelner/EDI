library(testthat)
library(EDI)
suppressPackageStartupMessages(library(survival))

# ordinal_cond_clogit_shared_multi() (inference_ordinal_KK_cond_logit_abstract.R):
# the adjacent-category stacked conditional-logit driver behind
# InferenceOrdinalKKCondAdjCatLogitRegr. It is a plain function taking a
# private-env, so it is driven here with a mock env: that exposes the stacked
# design it builds (checked against survival::clogit on the same expanded data),
# the |beta| <= 10 / positive-variance fit_ok guard, the too-few-categories and
# fit-unavailable nonestimable branches, and the no-op finite-SE assertion.

adj_cat_trials <- function(y_i, n_alpha) {
	trials <- integer(0)
	if (y_i <= n_alpha) trials <- c(trials, y_i)
	if (y_i > 1) trials <- c(trials, y_i - 1L)
	sort(unique(trials))
}

adj_cat_fixture <- function(seed = 21L, n = 60L) {
	set.seed(seed)
	des <- DesignSeqOneByOneKK14$new(n = n, response_type = "ordinal", verbose = FALSE)
	X <- data.frame(x1 = rnorm(n))
	for (i in seq_len(n)) des$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
	w <- des$get_w()
	y <- as.integer(cut(0.5 * w + 0.4 * X$x1 + rlogis(n), c(-Inf, -0.6, 0.6, Inf), labels = FALSE))
	des$add_all_subject_responses(y)
	inf <- InferenceOrdinalKKCondAdjCatLogitRegr$new(des, verbose = FALSE)
	list(inf = inf, priv = inf$.__enclos_env__$private, n = n)
}

make_mock_env <- function(priv, y = priv$y, mod_override = NULL) {
	e <- new.env()
	e$m <- priv$m
	e$n <- priv$n
	e$y <- y
	e$w <- priv$w
	e$cached_values <- list()
	e$reason <- NULL
	e$captured_X <- NULL
	e$fit_ok_result <- NA
	e$get_X <- function() priv$get_X()
	e$cache_nonestimable_estimate <- function(reason) e$reason <- reason
	e$fit_with_hardened_qr_column_dropping <- function(X_full, required_cols, fit_fun, fit_ok) {
		e$captured_X <- X_full
		e$required_cols <- required_cols
		mod <- if (is.null(mod_override)) fit_fun(X_full) else mod_override
		e$fit_ok_result <- fit_ok(mod, X_full, seq_len(ncol(X_full)))
		# The real walk reports fit_ok's verdict as fit_accepted (v1.0.7-TODO-222).
		list(fit = mod, X = X_full, keep = seq_len(ncol(X_full)), fit_accepted = isTRUE(e$fit_ok_result))
	}
	e
}

run_shared_multi <- function(e) {
	EDI:::ordinal_cond_clogit_shared_multi(e, EDI:::expand_adjacent_category_data_cpp, adj_cat_trials)
}

test_that("shared_multi stacks adjacent-category rows and reproduces an independent survival::clogit fit", {
	f <- adj_cat_fixture()
	e <- make_mock_env(f$priv)
	run_shared_multi(e)

	setup <- EDI:::ordinal_cond_clogit_compute_setup(f$priv)
	K <- setup$K
	expect_equal(K, 3L)
	expected_rows <- sum(ifelse(setup$y_ord == 1L | setup$y_ord == K, 1L, 2L))
	expect_equal(nrow(e$captured_X), expected_rows)
	expect_equal(colnames(e$captured_X)[1], "treatment")
	expect_equal(e$required_cols, 1L)
	expect_true(isTRUE(e$fit_ok_result))

	ex <- EDI:::expand_adjacent_category_data_cpp(
		as.integer(setup$y_ord), as.integer(f$priv$w), as.integer(setup$strata_ids), as.integer(K)
	)
	df <- data.frame(y = ex$y, tr = ex$w, x1 = e$captured_X[, 2], st = ex$strata)
	ref <- survival::clogit(y ~ tr + x1 + strata(st), data = df)
	expect_equal(e$cached_values$beta_hat_T, unname(coef(ref)["tr"]), tolerance = 1e-3)
	expect_equal(e$cached_values$s_beta_hat_T, unname(sqrt(vcov(ref)["tr", "tr"])), tolerance = 1e-3)

	# The real class caches the same estimate and SE.
	expect_equal(f$inf$compute_estimate(), e$cached_values$beta_hat_T, tolerance = 1e-8)
	expect_equal(f$priv$cached_values$s_beta_hat_T, e$cached_values$s_beta_hat_T, tolerance = 1e-8)
})

test_that("a single response category is nonestimable before any fit is attempted", {
	f <- adj_cat_fixture()
	e <- make_mock_env(f$priv, y = rep(2L, f$n))
	expect_null(run_shared_multi(e))
	expect_equal(e$reason, "ordinal_cond_clogit_too_few_categories")
	expect_length(e$cached_values, 0L)
	expect_null(e$captured_X)
})

test_that("an existing cached estimate short-circuits the fit", {
	f <- adj_cat_fixture()
	e <- make_mock_env(f$priv)
	e$cached_values$beta_hat_T <- 0.5
	run_shared_multi(e)
	expect_null(e$captured_X)
	expect_equal(e$cached_values$beta_hat_T, 0.5)
})

# A mock fit shaped like fast_logistic_regression_with_var_fit()'s result: the classifier
# (edi_assess_fit_usability) reads converged, hit_iteration_cap, gradient_norm and the information.
kernel_fit <- function(b, ssq_b_j, converged = TRUE, hit_iteration_cap = FALSE, gradient_norm = 1e-9,
		fisher_information = diag(length(b))) {
	list(b = b, ssq_b_j = ssq_b_j, converged = converged, hit_iteration_cap = hit_iteration_cap,
		gradient_norm = gradient_norm, fisher_information = fisher_information)
}

test_that("fit_ok rejects divergent, non-finite, zero-variance, unconverged and near-singular fits and the driver names the code", {
	f <- adj_cat_fixture()
	cases <- list(
		usable = list(mod = kernel_fit(c(1.5, 0.2), 0.3), ok = TRUE, estimable = TRUE),
		at_ceiling = list(mod = kernel_fit(c(10, 0), 1), ok = TRUE, estimable = TRUE),
		# v1.0.7-TODO-222: a fit fit_ok rejects for |beta| > 10 is now refused by the driver too.
		divergent = list(mod = kernel_fit(c(10.5, 0), 1), ok = FALSE, estimable = FALSE, reason = "extreme_treatment_coefficient"),
		zero_var = list(mod = kernel_fit(c(1, 0), 0), ok = FALSE, estimable = FALSE, reason = "treatment_variance_unavailable"),
		na_var = list(mod = kernel_fit(c(1, 0), NA_real_), ok = FALSE, estimable = FALSE, reason = "treatment_variance_unavailable"),
		na_beta = list(mod = kernel_fit(c(NA_real_, 0), 1), ok = FALSE, estimable = FALSE, reason = "coefficients_nonfinite"),
		# optimizer_diagnostics_report.md TODO-2 (v1.1.0-TODO-3): the shared classifier's gates.
		no_diagnostics = list(mod = list(b = c(1.5, 0.2), ssq_b_j = 0.3), ok = FALSE, estimable = FALSE, reason = "not_converged"),
		not_converged = list(mod = kernel_fit(c(1.5, 0.2), 0.3, converged = FALSE), ok = FALSE, estimable = FALSE, reason = "not_converged"),
		iteration_cap = list(mod = kernel_fit(c(1.5, 0.2), 0.3, hit_iteration_cap = TRUE), ok = FALSE, estimable = FALSE, reason = "iteration_cap_reached"),
		nonfinite_gradient = list(mod = kernel_fit(c(1.5, 0.2), 0.3, gradient_norm = NaN), ok = FALSE, estimable = FALSE, reason = "gradient_norm_nonfinite"),
		# Moderate estimate, huge finite SE: the |beta| <= 10 bound alone accepted this.
		ill_conditioned = list(mod = kernel_fit(c(1.5, 0.2), 1e12, fisher_information = diag(c(1e-12, 1))),
			ok = FALSE, estimable = FALSE, reason = "information_ill_conditioned"),
		not_pd = list(mod = kernel_fit(c(1.5, 0.2), 0.3, fisher_information = diag(c(1, -1))), ok = FALSE, estimable = FALSE, reason = "information_not_positive_definite")
	)
	for (nm in names(cases)) {
		e <- make_mock_env(f$priv, mod_override = cases[[nm]]$mod)
		run_shared_multi(e)
		expect_identical(isTRUE(e$fit_ok_result), cases[[nm]]$ok, info = nm)
		if (cases[[nm]]$estimable) {
			expect_equal(e$cached_values$beta_hat_T, cases[[nm]]$mod$b[1], info = nm)
			expect_null(e$reason)
		} else {
			# DECISION-v1.1.0-TODO-3a: "ordinal_cond_clogit_<code>" (was always "..._fit_unavailable").
			expect_equal(e$reason, paste0("ordinal_cond_clogit_", cases[[nm]]$reason), info = nm)
			expect_length(e$cached_values, 0L)
		}
	}
})

# docs-claims audit, finding docs-claims-d95cc5759: the Wald CI and p-value use the conditional-logit model's SE.
test_that("the public Wald CI and p-value equal beta +/- z * SE and the Wald p-value of the survival::clogit fit", {
	f <- adj_cat_fixture()
	e <- make_mock_env(f$priv)
	run_shared_multi(e)
	setup <- EDI:::ordinal_cond_clogit_compute_setup(f$priv)
	ex <- EDI:::expand_adjacent_category_data_cpp(
		as.integer(setup$y_ord), as.integer(f$priv$w), as.integer(setup$strata_ids), as.integer(setup$K)
	)
	df <- data.frame(y = ex$y, tr = ex$w, x1 = e$captured_X[, 2], st = ex$strata)
	ref <- survival::clogit(y ~ tr + x1 + strata(st), data = df)
	b <- unname(coef(ref)["tr"]); se <- unname(sqrt(vcov(ref)["tr", "tr"]))
	expect_equal(unname(edi_result_strip(f$inf$compute_ci(alpha = 0.1, procedure = edi_wald()))), b + c(-1, 1) * qnorm(0.95) * se, tolerance = 1e-3)
	expect_equal(edi_result_strip(f$inf$compute_pval(delta = 0, procedure = edi_wald())), unname(summary(ref)$coefficients["tr", "Pr(>|z|)"]), tolerance = 1e-3)
	expect_equal(edi_result_strip(f$inf$compute_pval(delta = 0.2, procedure = edi_wald())), 2 * pnorm(-abs((b - 0.2) / se)), tolerance = 1e-3)
})
