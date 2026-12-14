library(testthat)
library(EDI)

# inference_mixin_kk_glmm_shared.R's DEFAULT compute_weighted_glmm_bootstrap_estimate(). Before
# v1.1.0-TODO-321 it refit the weighted GLMM with glmmTMB (a cascade over
# glmm_predictors_df_candidates() / fit_weighted_glmm_on_data() / .is_usable_glmm_fit()), reached by
# InferenceContinKKGLMM when its native weighted LMM failed. Those helpers are gone: the default is now
# nonestimable (NA with reason "kk_glmm_weighted_refit_unavailable") and never calls glmmTMB.

kk_glmm_contin_fixture <- function(seed, n = 30L) {
	set.seed(seed)
	des <- DesignSeqOneByOneKK14$new(n = n, response_type = "continuous", verbose = FALSE)
	for (i in seq_len(n)) des$add_one_subject_to_experiment_and_assign(data.frame(x1 = rnorm(1)))
	des$add_all_subject_responses(rnorm(n))
	inf <- InferenceContinKKGLMM$new(des, verbose = FALSE)
	inf$.__enclos_env__$private
}

test_that("the default weighted refit is nonestimable (bare NA or list(NA, NA)) with a reason, and never calls glmmTMB", {
	priv <- kk_glmm_contin_fixture(5L)
	glmm_calls <- 0L
	if (requireNamespace("glmmTMB", quietly = TRUE)) {
		suppressMessages(trace("glmmTMB", where = asNamespace("glmmTMB"), print = FALSE,
			tracer = quote(assign("glmm_calls", get("glmm_calls", envir = globalenv()) + 1L, envir = globalenv()))))
		assign("glmm_calls", 0L, envir = globalenv())
		on.exit({ suppressMessages(untrace("glmmTMB", where = asNamespace("glmmTMB"))); rm("glmm_calls", envir = globalenv()) }, add = TRUE)
	}
	res_e <- priv$compute_weighted_glmm_bootstrap_estimate(rep(1, priv$n), estimate_only = TRUE)
	expect_true(is.na(res_e))
	expect_identical(priv$cached_values$nonestimable_reason, "kk_glmm_weighted_refit_unavailable")
	res_f <- priv$compute_weighted_glmm_bootstrap_estimate(rep(1, priv$n), estimate_only = FALSE)
	expect_true(is.na(res_f$beta))
	expect_true(is.na(res_f$se))
	if (exists("glmm_calls", envir = globalenv())) expect_identical(get("glmm_calls", envir = globalenv()), 0L)
	for (gone in c("glmm_predictors_df_candidates", "fit_glmm_on_data", "fit_weighted_glmm_on_data", ".is_usable_glmm_fit")) {
		expect_false(exists(gone, envir = priv, inherits = FALSE), info = gone)
	}
})

test_that("ordinal KK GLMM weighted refits retain the random intercept", {
	skip_if_not_installed("ordinal")
	set.seed(712L)
	n <- 80L
	des <- DesignSeqOneByOneKK14$new(n = n, response_type = "ordinal", verbose = FALSE)
	X <- data.frame(x1 = rnorm(n))
	for (i in seq_len(n)) des$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
	w <- des$get_w()
	m <- des$.__enclos_env__$private$m[seq_len(n)]
	u <- ifelse(m > 0, rnorm(max(m), sd = 0.9)[pmax(m, 1L)], 0)
	y <- as.integer(cut(0.6 * w + 0.3 * X$x1 + u + rlogis(n), c(-Inf, -0.8, 0.7, Inf)))
	des$add_all_subject_responses(y)
	inf <- InferenceOrdinalKKGLMM$new(des, model_formula = ~ x1, verbose = FALSE)
	priv <- inf$.__enclos_env__$private
	context <- priv$build_bayesian_bootstrap_context()
	priv$current_bayesian_bootstrap_context <- context
	unit_weights <- seq(0.4, 1.6, length.out = context$n_units)
	row_weights <- priv$expand_subject_or_block_weights_to_row_weights(unit_weights)
	got <- inf$compute_estimate_with_bootstrap_weights(unit_weights, estimate_only = TRUE)
	pdf <- priv$glmm_predictors_df()
	g <- priv$glmm_group_id()
	dat <- data.frame(y = ordered(priv$y), pdf, grp = factor(g), wt = row_weights)
	ref <- suppressWarnings(ordinal::clmm(
		y ~ w + x1 + (1 | grp), link = "logit", nAGQ = 20L,
		weights = wt, data = dat, Hess = FALSE
	))
	expect_equal(got, unname(coef(ref)["w"]), tolerance = 1e-8)
	expect_gt(sqrt(as.numeric(ordinal::VarCorr(ref)$grp)), 0.1)
	fixed <- suppressWarnings(ordinal::clm(y ~ w + x1, weights = wt, data = dat, link = "logit"))
	expect_gt(abs(got - unname(coef(fixed)["w"])), 0.01)
})

# docs-claims audit, finding docs-claims-d78c189b0: rows with non-positive weight are dropped from the ordinal KK GLMM
# weighted refit; if none remain the estimate is NA (InferenceOrdinalKKGLMM$compute_estimate_with_bootstrap_weights()).
test_that("ordinal KK GLMM weighted refit drops zero-weight rows and is NA when every weight is zero", {
	skip_if_not_installed("ordinal")
	set.seed(712L)
	n <- 60L
	des <- DesignSeqOneByOneKK14$new(n = n, response_type = "ordinal", verbose = FALSE)
	X <- data.frame(x1 = rnorm(n))
	for (i in seq_len(n)) des$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
	w <- des$get_w()
	m <- des$.__enclos_env__$private$m[seq_len(n)]
	u <- ifelse(m > 0, rnorm(max(m), sd = 0.9)[pmax(m, 1L)], 0)
	y <- as.integer(cut(0.6 * w + 0.3 * X$x1 + u + rlogis(n), c(-Inf, -0.8, 0.7, Inf)))
	des$add_all_subject_responses(y)
	inf <- InferenceOrdinalKKGLMM$new(des, model_formula = ~ x1, verbose = FALSE)
	priv <- inf$.__enclos_env__$private
	context <- priv$build_bayesian_bootstrap_context()
	priv$current_bayesian_bootstrap_context <- context
	unit_weights <- seq(0.4, 1.6, length.out = context$n_units)
	unit_weights[1:5] <- 0
	row_weights <- priv$expand_subject_or_block_weights_to_row_weights(unit_weights)
	ok <- row_weights > 0
	expect_true(any(!ok))
	got <- inf$compute_estimate_with_bootstrap_weights(unit_weights, estimate_only = TRUE)
	pdf <- priv$glmm_predictors_df()
	dat <- data.frame(y = ordered(priv$y), pdf, grp = factor(priv$glmm_group_id()), wt = row_weights)[ok, ]
	dat$y <- droplevels(dat$y); dat$grp <- droplevels(dat$grp)
	ref <- suppressWarnings(ordinal::clmm(y ~ w + x1 + (1 | grp), link = "logit", nAGQ = 20L, weights = wt, data = dat, Hess = FALSE))
	expect_equal(got, unname(coef(ref)["w"]), tolerance = 1e-6)
	expect_true(is.na(inf$compute_estimate_with_bootstrap_weights(rep(0, context$n_units), estimate_only = TRUE)))
})
