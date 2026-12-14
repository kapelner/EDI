context("KK robust regression classes match MASS::rlm (golden)")

make_kk_robust_design <- function(n_pairs = 40L, n_single = 20L, seed = 20260729) {
	set.seed(seed)
	n <- 2L * n_pairs + n_single
	des <- DesignSeqOneByOneKK14$new(n = n, response_type = "continuous", verbose = FALSE)
	for (i in seq_len(n)) {
		des$add_one_subject_to_experiment_and_assign(data.frame(x1 = rnorm(1), x2 = rnorm(1)))
	}
	des$.__enclos_env__$private$m <- c(rep(seq_len(n_pairs), each = 2L), rep(0L, n_single))
	priv <- des$.__enclos_env__$private
	# A KK match is always one treated and one control subject. The forced m
	# above ignores the assignments, so put each pair's second member in the
	# opposite arm; a same-arm pair has no within-pair difference (NA), which
	# made the OneLik fit nonestimable and the IVWC fit reservoir-only, so the
	# comparisons tested less than they claimed (v1.0.6-TODO-15).
	priv$w[seq(2L, 2L * n_pairs, 2L)] <- 1 - priv$w[seq(1L, 2L * n_pairs, 2L)]
	w <- priv$w
	X <- as.data.frame(priv$X)
	eta <- 0.4 - 0.5 * w + 0.3 * X[[1]] - 0.2 * X[[2]]
	y <- eta + rt(n, df = 4) * 0.5
	# a few outliers to actually exercise robust weighting
	y[1:3] <- y[1:3] + 15
	des$add_all_subject_responses(y)
	des
}

# DECISION-v1.1.0-TODO-321 removed the classes' own MASS::rlm engine; the golden reference is MASS::rlm
# called directly with the settings that engine used (Huber psi, OLS start, maxit 100, acc 1e-4).
ref_rlm_M <- function(X, y, j) {
	start <- as.numeric(stats::coef(stats::lm.fit(x = X, y = y)))
	mod <- MASS::rlm(x = X, y = y, method = "M", psi = MASS::psi.huber, maxit = 100L, acc = 1e-4,
		init = list(coef = start))
	ct <- summary(mod)$coefficients
	c(beta = unname(ct[j, "Value"]), se = unname(ct[j, "Std. Error"]))
}

test_that("InferenceContinKKRobustRegrOneLik: the native M fit matches MASS::rlm", {
	skip_if_not_installed("MASS")
	des <- make_kk_robust_design()
	inf <- InferenceContinKKRobustRegrOneLik$new(des, method = "M", verbose = FALSE)
	expect_true(is.finite(inf$compute_estimate()))
	p <- inf$.__enclos_env__$private
	p$compute_basic_match_data()
	KK <- p$cached_values$KKstats
	Xr <- cbind(1, KK$w_reservoir, as.matrix(KK$X_reservoir))
	fit <- p$fit_rlm(Xr, KK$y_reservoir, 2L)
	ref <- ref_rlm_M(Xr, KK$y_reservoir, 2L)
	expect_equal(fit$beta, ref[["beta"]], tolerance = 1e-4)
	expect_equal(fit$se, ref[["se"]], tolerance = 1e-3)
})

test_that("InferenceContinKKRobustRegrIVWC: the native M component fits match MASS::rlm", {
	skip_if_not_installed("MASS")
	des <- make_kk_robust_design()
	inf <- InferenceContinKKRobustRegrIVWC$new(des, method = "M", verbose = FALSE)
	expect_true(is.finite(inf$compute_estimate()))
	p <- inf$.__enclos_env__$private
	p$compute_basic_match_data()
	KK <- p$cached_values$KKstats
	Xm <- cbind(1, as.matrix(KK$X_matched_diffs))
	fit <- p$fit_rlm_with_treatment(Xm, KK$y_matched_diffs, 1L)
	ref <- ref_rlm_M(Xm, KK$y_matched_diffs, 1L)
	expect_equal(fit$beta, ref[["beta"]], tolerance = 1e-4)
})

test_that("InferenceContinKKRobustRegrOneLik: the bootstrap-weighted native estimate matches a weighted MASS::rlm fit", {
	skip_if_not_installed("MASS")
	des <- make_kk_robust_design()
	n <- des$get_n()
	inf <- InferenceContinKKRobustRegrOneLik$new(des, method = "M", verbose = FALSE)
	boot_ctx <- list(row_to_unit = seq_len(n), unit_group_id = rep(1L, n), n_units = n)
	inf$.__enclos_env__$private$current_bayesian_bootstrap_context <- boot_ctx
	set.seed(1)
	# Dirichlet-type weights with a few zeros (dropped rows)
	weights <- stats::rexp(n)
	weights[c(5L, 17L, 90L)] <- 0
	seen <- new.env()
	real <- get("fast_robust_regression_cpp", asNamespace("EDI"))
	est_fast <- testthat::with_mocked_bindings(
		inf$compute_estimate_with_bootstrap_weights(weights, estimate_only = TRUE),
		fast_robust_regression_cpp = function(X, y, ...) { seen$X <- X; seen$y <- y; real(X, y, ...) },
		.package = "EDI"
	)
	expect_true(is.finite(est_fast))
	# The stacked design: pair rows have (0, 1, ...) in their first two columns and reservoir rows
	# (1, w, ...), so sqrt(weight) is the first nonzero of the two transformed columns.
	sw <- ifelse(seen$X[, 1] != 0, seen$X[, 1], seen$X[, 2])
	X_comb <- seen$X / sw
	y_comb <- seen$y / sw
	ref <- suppressWarnings(MASS::rlm(x = X_comb, y = y_comb, weights = sw^2, method = "M", maxit = 20L, acc = 1e-4))
	# Same estimator (MASS::rlm's wt.method = "inv.var" is the sqrt(weight) transform); the two stop at
	# different points of the same 1e-4 relative tolerance.
	expect_equal(est_fast, unname(stats::coef(ref)[2L]), tolerance = 1e-3)
})

test_that("InferenceContinRobustRegr (non-KK): the bootstrap-weighted estimate matches a weighted MASS::rlm fit", {
	skip_if_not_installed("MASS")
	set.seed(20260729)
	n <- 80L
	x1 <- rnorm(n)
	w <- rep(c(0, 1), length.out = n)
	eta <- 0.3 - 0.4 * w + 0.2 * x1
	y <- eta + rt(n, df = 4) * 0.5

	des <- DesignSeqOneByOneBernoulli$new(n = n, response_type = "continuous", verbose = FALSE)
	for (i in seq_len(n)) {
		des$add_one_subject_to_experiment_and_assign(data.frame(x1 = x1[i]))
	}
	des$overwrite_all_subject_assignments(w)
	des$add_all_subject_responses(y)

	inf <- InferenceContinRobustRegr$new(des, method = "M", verbose = FALSE)
	boot_ctx <- list(row_to_unit = seq_len(n), unit_group_id = rep(1L, n), n_units = n)
	inf$.__enclos_env__$private$current_bayesian_bootstrap_context <- boot_ctx

	weights <- runif(n, 0.5, 1.5)
	est_fast <- inf$compute_estimate_with_bootstrap_weights(weights)
	ref <- suppressWarnings(MASS::rlm(x = cbind(1, w, x1), y = y, weights = weights, method = "M"))
	expect_true(is.finite(est_fast))
	expect_equal(est_fast, unname(stats::coef(ref)[2]), tolerance = 1e-3)
})
