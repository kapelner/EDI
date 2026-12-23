# v1.0.7-TODO-222: fit_with_hardened_qr_column_dropping() returned a treatment-only
# fit (no droppable column, or harden = FALSE) without consulting fit_ok, so a bound
# that lives only in fit_ok never ran on that path. InferenceOrdinalKKCondAdjCatLogitRegr's
# |beta_T| <= 10 quasi-separation guard is such a bound: `~ 1` (and a `~ .` fit whose
# every column subset failed) reported beta_T = +-20.54 with SE ~1e4 instead of NA.
# The walk now reports fit_ok's verdict as `fit_accepted` on every path that consults
# it, and the conditional-logit driver refuses a fit with fit_accepted = FALSE.
library(testthat)
library(EDI)

walk_priv <- function(harden = TRUE, seed = 2L, n = 40L) {
	set.seed(seed)
	des <- DesignFixediBCRD$new(n = n, response_type = "incidence", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x = rnorm(n)))
	des$assign_w_to_all_subjects()
	des$add_all_subject_responses(rbinom(n, 1, 0.4))
	InferenceIncidLogRegr$new(des, harden = harden, verbose = FALSE)$.__enclos_env__$private
}

walk_X <- function(n = 30L, seed = 8L) {
	set.seed(seed)
	cbind(`(Intercept)` = 1, treatment = rep(0:1, length.out = n), a = rnorm(n), b = rnorm(n))
}

test_that("the walk consults fit_ok on the no-droppable-column path and reports its verdict", {
	priv <- walk_priv()
	X <- walk_X()[, 1:2]
	n_ok <- 0L
	ok_fun <- function(verdict) function(mod, X_fit, keep) { n_ok <<- n_ok + 1L; verdict }
	acc <- priv$fit_with_hardened_qr_column_dropping(X, function(X_fit) list(b = 1), ok_fun(TRUE), required_cols = 1:2)
	expect_identical(acc$fit_accepted, TRUE)
	expect_equal(n_ok, 1L)
	rej <- priv$fit_with_hardened_qr_column_dropping(X, function(X_fit) list(b = 1), ok_fun(FALSE), required_cols = 1:2)
	# The rejected fit still comes back (the caller decides), flagged.
	expect_equal(rej$fit$b, 1)
	expect_equal(rej$keep, 1:2)
	expect_identical(rej$fit_accepted, FALSE)
	# An error inside fit_ok counts as not accepted and does not escape.
	err <- priv$fit_with_hardened_qr_column_dropping(X, function(X_fit) list(b = 1),
		function(mod, X_fit, keep) stop("fit_ok broke"), required_cols = 1:2)
	expect_identical(err$fit_accepted, FALSE)
})

test_that("harden = FALSE also reports fit_ok's verdict", {
	priv <- walk_priv(harden = FALSE)
	X <- walk_X()
	out <- priv$fit_with_hardened_qr_column_dropping(X, function(X_fit) list(p = ncol(X_fit)),
		function(mod, X_fit, keep) FALSE, required_cols = 1:2)
	expect_equal(out$fit$p, 4L)
	expect_identical(out$fit_accepted, FALSE)
})

test_that("the column-dropping walk flags an accepted subset TRUE and an all-rejected walk FALSE", {
	priv <- walk_priv()
	X <- walk_X()
	first <- priv$fit_with_hardened_qr_column_dropping(X, function(X_fit) list(p = ncol(X_fit)),
		function(mod, X_fit, keep) TRUE, required_cols = 1:2)
	expect_identical(first$fit_accepted, TRUE)
	expect_equal(first$keep, 1:4)
	dropped <- suppressWarnings(priv$fit_with_hardened_qr_column_dropping(X, function(X_fit) list(p = ncol(X_fit)),
		function(mod, X_fit, keep) mod$p <= 3L, required_cols = 1:2))
	expect_identical(dropped$fit_accepted, TRUE)
	expect_equal(dropped$keep, 1:3)
	none <- priv$fit_with_hardened_qr_column_dropping(X, function(X_fit) list(p = ncol(X_fit)),
		function(mod, X_fit, keep) FALSE, required_cols = 1:2)
	expect_identical(none$fit_accepted, FALSE)
	expect_equal(none$keep, 1:2)
})

# A KK14 ordinal fixture whose stacked adjacent-category conditional logit is
# quasi-separated in the treatment column: the clogit MLE stops at beta_T = -20.54,
# SE ~1.3e4 (found by search over seeds; before the fix both formulas reported it).
separated_kk_fixture <- function(seed = 4L, n = 24L) {
	set.seed(seed)
	des <- DesignSeqOneByOneKK14$new(n = n, response_type = "ordinal", verbose = FALSE)
	X <- data.frame(x1 = round(rnorm(n), 2))
	for (i in seq_len(n)) des$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
	des$add_all_subject_responses(as.integer(sample(1:3, n, replace = TRUE)))
	des
}

test_that("a quasi-separated treatment-only conditional-logit fit is NA with a reason, for ~ 1 and ~ .", {
	des <- separated_kk_fixture()
	for (f in list(~ 1, NULL)) {
		lbl <- if (is.null(f)) "~ ." else "~ 1"
		inf <- InferenceOrdinalKKCondAdjCatLogitRegr$new(des, verbose = FALSE, model_formula = f)
		for (i in 1:2) {
			expect_warning(est <- inf$compute_estimate(), "ordinal_cond_clogit_extreme_treatment_coefficient",
				class = "edi_estimate_unavailable_warning")
			expect_identical(as.numeric(est), NA_real_, info = lbl)
		}
		priv <- inf$.__enclos_env__$private
		# DECISION-v1.1.0-TODO-3a: the reason names the classifier code (was "..._fit_unavailable").
		expect_equal(priv$cached_values$nonestimable_reason, "ordinal_cond_clogit_extreme_treatment_coefficient", info = lbl)
		expect_identical(inf$get_last_fit_diagnostics()$fit$diagnostic_category, "separation", info = lbl)
		expect_true(all(is.na(suppressWarnings(inf$compute_ci(alpha = 0.05, procedure = edi_wald())))), info = lbl)
	}
	# The underlying clogit fit on the treatment column alone is the diverged one.
	inf <- InferenceOrdinalKKCondAdjCatLogitRegr$new(des, verbose = FALSE, model_formula = ~ 1)
	priv <- inf$.__enclos_env__$private
	captured <- NULL
	real_walk <- priv$fit_with_hardened_qr_column_dropping
	unlockBinding("fit_with_hardened_qr_column_dropping", priv)
	priv$fit_with_hardened_qr_column_dropping <- function(...) { captured <<- real_walk(...); captured }
	suppressWarnings(inf$compute_estimate())
	expect_false(is.null(captured))
	expect_equal(ncol(captured$X), 1L)
	expect_gt(abs(captured$fit$b[1]), 10)
	expect_identical(captured$fit_accepted, FALSE)
})

test_that("an ordinary KK ordinal fit is unchanged: finite, accepted, |beta_T| <= 10", {
	set.seed(21L)
	n <- 60L
	des <- DesignSeqOneByOneKK14$new(n = n, response_type = "ordinal", verbose = FALSE)
	X <- data.frame(x1 = rnorm(n))
	for (i in seq_len(n)) des$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
	w <- des$get_w()
	des$add_all_subject_responses(as.integer(cut(0.5 * w + 0.4 * X$x1 + rlogis(n), c(-Inf, -0.6, 0.6, Inf), labels = FALSE)))
	for (f in list(~ 1, NULL)) {
		inf <- InferenceOrdinalKKCondAdjCatLogitRegr$new(des, verbose = FALSE, model_formula = f)
		est <- inf$compute_estimate()
		expect_true(is.finite(est) && abs(est) <= 10)
		expect_true(all(is.finite(inf$compute_ci(alpha = 0.05, procedure = edi_wald()))))
	}
})
