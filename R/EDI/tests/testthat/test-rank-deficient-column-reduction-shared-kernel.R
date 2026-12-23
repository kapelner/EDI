library(testthat)
library(EDI)

# v1.0.7-TODO-251, owner request 2026-11-29: every inference path that drops design-matrix
# columns for exact or numerical rank deficiency goes through the shared kernel
# qr_reduce_preserve_cols_cpp() (via edi_reduce_preserve_cols()), keeping the intercept and
# treatment. This file (1) runs each migrated site on rank-deficient input with the kernel
# mocked to count calls, checks the treatment survives and beta_T matches the full-matrix
# least-squares fit, and (2) scans the R sources so a new ad-hoc qr()$pivot reduction
# cannot appear outside the allowlist below. Owner ruling 2026-11-29
# (DECISION-v1.0.7-TODO-254): every site keeps columns in design order, and a treatment
# that is not identified from the covariates (xw = w + x1) warns once per object.

ns = asNamespace("EDI")

rank_fixture_matrices = function() {
	set.seed(3)
	n = 60
	w = rep(0:1, n / 2)
	x1 = rnorm(n)
	x2 = rnorm(n)
	d = rbinom(n, 1, 0.5)
	list(
		duplicate = cbind(1, w, x1, x2, x1),
		lincomb = cbind(1, w, x1, x2, x1 - 2 * x2),
		constant = cbind(1, w, x1, 5, x2),
		dummies = cbind(1, w, x1, d, 1 - d),
		treatment_collinear = cbind(1, w, x1, w + x1)
	)
}

rank_fixture_y = function(M) {
	set.seed(4)
	as.numeric(1 + 0.5 * M[, 2] + M[, 3] + rnorm(nrow(M)))
}

# beta_T of the least-squares fit on the full (rank-deficient) matrix: lm() drops aliased
# columns itself, and the treatment coefficient does not depend on which ones.
full_matrix_beta_T = function(M, y, j = 2L) {
	unname(stats::lm.fit(M, y)$coefficients[j])
}

with_counted_kernel = function(code) {
	calls = 0L
	real = get("qr_reduce_preserve_cols_cpp", envir = ns)
	local_mocked_bindings(
		qr_reduce_preserve_cols_cpp = function(X, required_cols, ...) {
			calls <<- calls + 1L
			real(X, required_cols, ...)
		},
		.package = "EDI"
	)
	value = force(code)
	list(value = value, calls = calls)
}

test_that("edi_reduce_preserve_cols keeps the required columns, reaches full rank and leaves full-rank input alone", {
	for (nm in names(rank_fixture_matrices())) {
		M = rank_fixture_matrices()[[nm]]
		res = with_counted_kernel(ns$edi_reduce_preserve_cols(M, c(1L, 2L)))
		expect_identical(res$calls, 1L, info = nm)
		expect_true(all(c(1L, 2L) %in% res$value$keep), info = nm)
		expect_identical(ncol(res$value$X), qr(M)$rank, info = nm)
		y = rank_fixture_y(M)
		expect_equal(full_matrix_beta_T(res$value$X, y), full_matrix_beta_T(M, y), tolerance = 1e-10, info = nm)
	}
	M_full = rank_fixture_matrices()$duplicate[, 1:4]
	res = with_counted_kernel(ns$edi_reduce_preserve_cols(M_full, c(1L, 2L)))
	expect_identical(res$calls, 0L)
	expect_false(res$value$rank_deficient)
	expect_identical(res$value$X, M_full)
})

test_that("a valid keep hint is reused without rerunning the kernel, and an invalid one is ignored", {
	M = rank_fixture_matrices()$lincomb
	first = ns$edi_reduce_preserve_cols(M, c(1L, 2L))
	again = with_counted_kernel(ns$edi_reduce_preserve_cols(M, c(1L, 2L), keep_hint = first$keep))
	expect_identical(again$calls, 0L)
	expect_identical(again$value$keep, first$keep)
	bad = with_counted_kernel(ns$edi_reduce_preserve_cols(M, c(1L, 2L), keep_hint = 1:5))
	expect_identical(bad$calls, 1L)
	expect_identical(ncol(bad$value$X), qr(M)$rank)
})

test_that("the implicit intercept drops a column set aliased with it", {
	M = rank_fixture_matrices()$dummies[, -1]   # w, x1, d, 1 - d: full rank without the intercept
	res = with_counted_kernel(ns$edi_reduce_preserve_cols(M, 1L, implicit_intercept = TRUE))
	expect_identical(res$calls, 1L)
	expect_true(1L %in% res$value$keep)
	expect_identical(ncol(res$value$X), 3L)
})

test_that("a near-collinear column the kernel's stricter threshold keeps is still dropped at tol = 1e-7", {
	set.seed(5)
	M = rank_fixture_matrices()$duplicate[, 1:4]
	M = cbind(M, M[, 3] + 1e-10 * rnorm(nrow(M)))
	res = ns$edi_reduce_preserve_cols(M, c(1L, 2L))
	expect_identical(ncol(res$X), 4L)
	expect_true(all(c(1L, 2L) %in% res$keep))
})

# v1.0.7-TODO-253: the kernel takes the tolerance itself, with the rule of R's qr(, tol)
test_that("the kernel's tol argument keeps the columns R's qr() keeps, in priority order", {
	kernel = ns$qr_reduce_preserve_cols_cpp
	set.seed(6)
	n = 60
	w = rep(0:1, n / 2)
	x1 = rnorm(n)
	x2 = rnorm(n)
	e = rnorm(n)
	for (delta in c(0, 1e-10, 1e-9, 1e-5, 1e-3)) {
		M = ns$edi_rank_test_scaled_copy(cbind(1, w, x1, x2, x1 + delta * e))
		for (priority in list(1:5, c(1L, 2L, 5L, 3L, 4L))) {
			ref = qr(M[, priority], tol = 1e-7)
			ref_keep = sort(priority[ref$pivot[seq_len(ref$rank)]])
			expect_length(ref_keep, if (delta < 1e-7) 4L else 5L)
			expect_identical(kernel(M, priority, tol = 1e-7)$keep, ref_keep, info = paste(delta, priority[3L]))
		}
	}
	# without a tolerance the machine-precision rule still keeps the near-collinear column
	M = ns$edi_rank_test_scaled_copy(cbind(1, w, x1, x2, x1 + 1e-10 * e))
	expect_identical(kernel(M, 1:5)$keep, 1:5)
	expect_error(kernel(M, 1:5, tol = NaN), "tol")
})

test_that("the kernel's tol is relative to each column's own norm, in the required and the remaining columns", {
	kernel = ns$qr_reduce_preserve_cols_cpp
	set.seed(7)
	X = cbind(1, rnorm(50), 1e-12 * rnorm(50), 1e9 * rnorm(50))
	expect_identical(kernel(X, 1:4, tol = 1e-7)$keep, 1:4)
	expect_identical(kernel(X, 1L, tol = 1e-7)$keep, 1:4)
	X_dup = cbind(X, 1e6 * X[, 3])
	expect_identical(kernel(X_dup, 1:5, tol = 1e-7)$keep, 1:4)
	expect_length(kernel(X_dup, 1L, tol = 1e-7)$keep, 4L)
})

# Registry of the migrated sites: each entry runs the site on one rank-deficient fixture and
# returns list(X = reduced matrix, j = treatment column in it, M = the full matrix it came
# from, jM = treatment column there). Rows are checked for a kernel call, a kept treatment
# and an unchanged least-squares beta_T.
rank_site_registry = list(
	drop_linearly_dependent_cols = function(M) {
		list(X = ns$drop_linearly_dependent_cols(M, required_cols = c(1L, 2L))$M, j = 2L, M = M, jM = 2L)
	},
	kk_strat_cox_within_strata = function(M) {
		strata = rep(seq_len(nrow(M) / 6), each = 6)
		S = stats::model.matrix(~ factor(strata))
		X = ns$kk_strat_cox_drop_within_strata_aliased_cols(M[, -1, drop = FALSE], strata)
		list(X = cbind(S, X), j = ncol(S) + 1L, M = cbind(S, M[, -1, drop = FALSE]), jM = ncol(S) + 1L)
	},
	zero_augmented_aliased_count_cols = function(M) {
		list(X = ns$zero_augmented_drop_aliased_count_cols(M, rep(1, nrow(M)))$X, j = 2L, M = M, jM = 2L)
	},
	cox_partial_likelihood_covariates = function(M) {
		X_cov = ns$cox_partial_likelihood_reduce_covariates(M[, 2], seq_len(nrow(M)), M[, -(1:2), drop = FALSE])
		list(X = cbind(1, M[, 2], X_cov), j = 2L, M = M, jM = 2L)
	},
	passthrough_compound_reduce_once = function(M) {
		priv = new.env()
		priv$cached_values = list()
		f = ns$InferenceMixinKKPassThroughCompound$private$reduce_design_matrix_once
		environment(f) = list2env(list(self = NULL, private = priv), parent = ns)
		r = f(M, 2L, cache_key = "k")
		list(X = r$X, j = r$j_treat, M = M, jM = 2L)
	}
)

test_that("every registered rank-reduction site routes through the shared kernel and keeps beta_T", {
	for (site in names(rank_site_registry)) {
		for (nm in c("duplicate", "lincomb", "dummies", "treatment_collinear")) {
			M = rank_fixture_matrices()[[nm]]
			res = with_counted_kernel(suppressWarnings(rank_site_registry[[site]](M), classes = "edi_treatment_not_identified_warning"))
			info = paste(site, nm)
			expect_gte(res$calls, 1L)
			r = res$value
			expect_identical(qr(r$X)$rank, ncol(r$X), info = info)
			y = rank_fixture_y(r$M)
			expect_equal(full_matrix_beta_T(r$X, y, r$j), full_matrix_beta_T(r$M, y, r$jM), tolerance = 1e-10, info = info)
		}
	}
})

test_that("the hardened QR column dropper uses the shared kernel, then reuses its keep set", {
	set.seed(1)
	n = 60
	X = data.frame(x1 = rnorm(n), x2 = rnorm(n))
	w = rep(0:1, n / 2)
	des = DesignFixedBernoulli$new(n = n, response_type = "continuous", verbose = FALSE)
	des$add_all_subjects_to_experiment(X)
	des$overwrite_all_subject_assignments(w)
	des$add_all_subject_responses(rnorm(n) + w)
	priv = InferenceContinOLS$new(des, verbose = FALSE)$.__enclos_env__$private
	M = rank_fixture_matrices()$lincomb
	colnames(M) = c("(Intercept)", "treatment", "x1", "x2", "x3")
	y = rank_fixture_y(M)
	run = function() priv$fit_with_hardened_qr_column_dropping(
		X_full = M, required_cols = c(1L, 2L),
		fit_fun = function(X_fit) stats::lm.fit(X_fit, y),
		fit_ok = function(mod, X_fit, keep) TRUE
	)
	first = with_counted_kernel(run())
	expect_identical(first$calls, 1L)
	expect_true(all(1:2 %in% first$value$keep))
	expect_identical(length(first$value$keep), qr(M)$rank)
	expect_equal(unname(first$value$fit$coefficients[2]), full_matrix_beta_T(M, y), tolerance = 1e-10)
	second = with_counted_kernel(run())
	expect_identical(second$calls, 0L)
	expect_identical(second$value$keep, first$value$keep)
})

test_that("the design matrix of an Inference object is reduced by the shared kernel", {
	set.seed(2)
	n = 80
	w = rep(0:1, n / 2)
	X = data.frame(x1 = rnorm(n), x2 = rnorm(n))
	X$xw = w + X$x1
	y = 1 + 0.5 * w + X$x1 + rnorm(n)
	des = DesignFixedBernoulli$new(n = n, response_type = "continuous", verbose = FALSE)
	des$add_all_subjects_to_experiment(X)
	des$overwrite_all_subject_assignments(w)
	des$add_all_subject_responses(y)
	res = with_counted_kernel({
		inf = InferenceContinOLS$new(des, verbose = FALSE)
		suppressWarnings(inf$compute_estimate())
	})
	expect_gte(res$calls, 1L)
	expect_equal(res$value, unname(stats::coef(stats::lm(y ~ w + X$x1 + X$x2))[2]), tolerance = 1e-8)
})

test_that("the negative-binomial wrappers drop covariates aliased with the intercept or treatment", {
	M = rank_fixture_matrices()$treatment_collinear
	set.seed(6)
	y = stats::rpois(nrow(M), exp(0.2 + 0.3 * M[, 2] + 0.3 * M[, 3]))
	res = with_counted_kernel(suppressWarnings(fast_negbin_regression(M, y)))
	expect_gte(res$calls, 1L)
	expect_length(res$value$b, 3L)
	ref = suppressWarnings(fast_negbin_regression(M[, 1:3], y))
	expect_equal(res$value$b, ref$b, tolerance = 1e-8)
})

test_that("Cox rank reduction preserves covariates across scale and stratum offsets", {
	strata = rep(1:2, each = 4L)
	w = rep(c(0, 0, 1, 1), 2L)
	x = rep(c(-1, 1), 4L) + strata
	X = cbind(w, x, 3 * x, level = strata)
	ref = c(1L, 2L)
	expect_identical(cox_surrogate_estimable_columns(X, strata), ref)
	X[, 2L] = X[, 2L] * 1000 + 1e5 * strata
	expect_identical(cox_surrogate_estimable_columns(X, strata), ref)
	expect_null(cox_surrogate_estimable_columns(cbind(strata, X), strata))
})

# Source scan: R-level code that picks columns from a QR pivot is a rank reduction and must
# go through edi_reduce_preserve_cols(). Each allowlisted file says why it may keep one.
rank_pivot_allowlist = c(
	"helper_model_matrix.R" = "the design-side covariate model-matrix reduction (no intercept or treatment column to keep)",
	"helper_glm_fit.R" = "negative-binomial non-convergence walk: drop order only, after the kernel's rank reduction (v1.1.0-TODO-277 topic)",
	"helper_robust_regression.R" = "port of MASS summary.rlm: reads coefficients in pivot order, drops nothing",
	"helper_optimal_shared.R" = "optimal-design projection: undoes the pivot of R, drops nothing",
	"inference_incidence_KK_cond_logit.R" = "locates the treatment coefficient in a glm's pivoted QR for its variance, drops nothing",
	"inference_ext_prw_subsampling.R" = "a subsampling pivot statistic, not a QR",
	"inference_ext_m_out_of_n_bootstrap.R" = "a bootstrap pivot statistic, not a QR",
	"design_seq_one_by_one_KK21_stepwise.R" = "reads the first estimable covariate's t-statistic in the design's existing least-squares fallback",
	# added with 4afef59c (rerand_mahal_columns()); flagged for owner review in the 2026-12-11 full-suite run
	"design_fixed_rerandomization.R" = "rerandomization Mahalanobis columns: design-side covariates only (no treatment or intercept to keep), and the pseudo-inverse distance is the same whichever of a collinear set is kept"
)

test_that("no R source outside the allowlist picks columns from a QR pivot, and only the shared helper calls the kernels", {
	src_dir = testthat::test_path("..", "..", "R")
	skip_if_not(dir.exists(src_dir), "R source tree not available (installed-package run)")
	offenders = character()
	for (f in list.files(src_dir, pattern = "\\.R$", full.names = TRUE)) {
		if (basename(f) == "RcppExports.R") next
		lines = readLines(f, warn = FALSE)
		code = sub("#.*$", "", lines)
		hits = grep("\\$pivot|qr_reduce_full_rank_cpp\\(", code)
		if (basename(f) != "helper_model_matrix.R") hits = union(hits, grep("qr_reduce_preserve_cols_cpp\\(", code))
		if (length(hits) && !(basename(f) %in% names(rank_pivot_allowlist))) {
			offenders = c(offenders, paste0(basename(f), ":", hits, ": ", trimws(lines[hits])))
		}
	}
	expect_identical(offenders, character(), info = paste(offenders, collapse = "\n"))
})

# --- design order and the non-identified-treatment warning (DECISION-v1.0.7-TODO-254) ---

rank_fixture_design = function(kind, n = 80L) {
	set.seed(11)
	w = rep(0:1, n / 2)
	X = data.frame(x1 = rnorm(n), x2 = rnorm(n))
	if (kind == "treatment_collinear") X$xw = w + X$x1
	if (kind == "duplicate") X$x1b = X$x1
	if (kind == "dummies") { d = rbinom(n, 1, 0.5); X$d1 = d; X$d2 = 1 - d }
	if (kind == "constant") X$cst = 2
	if (kind == "absent_level") { f = sample(c("a", "b", "c"), n, TRUE); f[w == 0 & f == "c"] = "a"; X$f = factor(f) }
	y = 1 + 0.5 * w + X$x1 + rnorm(n)
	des = DesignFixedBernoulli$new(n = n, response_type = "continuous", verbose = FALSE)
	des$add_all_subjects_to_experiment(X)
	des$overwrite_all_subject_assignments(w)
	des$add_all_subject_responses(y)
	des
}

count_not_identified_warnings = function(expr) {
	n = 0L
	value = withCallingHandlers(expr, warning = function(cnd) {
		if (inherits(cnd, "edi_treatment_not_identified_warning")) n <<- n + 1L
		invokeRestart("muffleWarning")
	})
	list(value = value, n = n)
}

test_that("the helper flags a treatment aliased with the covariates and nothing else", {
	for (nm in names(rank_fixture_matrices())) {
		res = ns$edi_reduce_preserve_cols(rank_fixture_matrices()[[nm]], c(1L, 2L), treatment_col = 2L)
		expect_identical(res$treatment_not_identified, nm == "treatment_collinear", info = nm)
	}
	full = ns$edi_reduce_preserve_cols(rank_fixture_matrices()$duplicate[, 1:4], c(1L, 2L), treatment_col = 2L)
	expect_false(full$treatment_not_identified)
})

test_that("a covariate equal to treatment plus a covariate warns once, names the dropped column and keeps the estimate", {
	res = count_not_identified_warnings(InferenceContinOLS$new(rank_fixture_design("treatment_collinear"), verbose = FALSE)$compute_estimate())
	expect_identical(res$n, 1L)
	expect_true(is.finite(res$value))
	msg = tryCatch(InferenceContinOLS$new(rank_fixture_design("treatment_collinear"), verbose = FALSE)$compute_estimate(),
		edi_treatment_not_identified_warning = function(w) conditionMessage(w))
	expect_match(msg, "InferenceContinOLS")
	expect_match(msg, "xw")
	expect_match(msg, "not identified")
})

test_that("duplicate, dummy-pair, constant and absent-level covariates do not warn", {
	for (kind in c("duplicate", "dummies", "constant", "absent_level")) {
		res = count_not_identified_warnings(InferenceContinOLS$new(rank_fixture_design(kind), verbose = FALSE)$compute_estimate())
		expect_identical(res$n, 0L, info = kind)
		expect_true(is.finite(res$value), info = kind)
	}
})

test_that("the warning fires once per call, not once per bootstrap or randomization draw", {
	skip_on_cran()
	set.seed(12)
	inf = InferenceContinOLS$new(rank_fixture_design("treatment_collinear"), verbose = FALSE)
	res = count_not_identified_warnings({
		inf$compute_estimate()
		inf$compute_ci(procedure = edi_bootstrap(B = 25), control = edi_control(show_progress = FALSE))
		edi_result_strip(inf$compute_pval(procedure = edi_randomization(r = 25), control = edi_control(show_progress = FALSE)))
	})
	# DECISION-v1.1.0-TODO-299af (a) (the "covariate-dropped" warning is one of the once-per-object warnings it lists):
	# a resampling verb call runs on an isolated work object and warns once per call, never once per draw; so the
	# estimate, the bootstrap CI and the randomization p-value warn once each.
	expect_identical(res$n, 3L)
	set.seed(13)
	inf2 = InferenceContinLin$new(rank_fixture_design("treatment_collinear"), verbose = FALSE)
	res2 = count_not_identified_warnings(edi_result_strip(inf2$compute_ci(procedure = edi_bootstrap(B = 25), control = edi_control(show_progress = FALSE))))
	expect_identical(res2$n, 1L)
})

test_that("the older kernel callers now keep columns in design order", {
	set.seed(14)
	n = 60
	w = rep(0:1, n / 2)
	x1 = rnorm(n)
	x2 = rnorm(n)
	# xw has the larger residual norm, so a residual-norm rule would keep it and drop x1
	M = cbind("(Intercept)" = 1, treatment = w, x1 = x1, x2 = x2, xw = w + 3 * x1)
	real = get("qr_reduce_preserve_cols_cpp", envir = ns)
	expect_true(5L %in% real(M, c(1L, 2L))$keep)
	des = rank_fixture_design("duplicate")
	priv = InferenceContinLin$new(des, verbose = FALSE)$.__enclos_env__$private
	red = suppressWarnings(priv$reduce_design_matrix_preserving_treatment(M))
	expect_identical(red$keep, 1:4)
	priv$reduced_design_keep_cache = NULL
	priv$fixed_covariate_keep_cache = NULL
	red_fixed = suppressWarnings(priv$reduce_design_matrix_preserving_treatment_fixed_covariates(M))
	expect_identical(red_fixed$keep, 1:4)
})
