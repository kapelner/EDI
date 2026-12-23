library(testthat)
library(EDI)

# v1.1.0-TODO-330: Inference$new() no longer re-runs the design's covariate pipeline, rebuilds its
# model_formula matrix or reruns the perfect-predictor check when the design has not changed; the
# design caches all three. These tests check that every kind of design mutation invalidates the
# caches: a new subject, a response, an assignment overwrite, a covariate change (direct field
# write and in-place write plus data_version bump), a bootstrap rebuild from resampled Ximp rows
# and duplicate(). Each result is compared with the same computation with the caches turned off.

ns = asNamespace("EDI")
priv = function(obj) obj$.__enclos_env__$private

# Runs expr with the three caches disabled: the pre-cache code paths, the reference here.
uncached = function(expr) {
	local_mocked_bindings(
		edi_covariate_pipeline_is_current = function(self, private) FALSE,
		edi_inference_model_matrix_cache_key = function(des_priv, model_formula) NULL,
		edi_perfect_predictor_cache_get = function(des_priv, key) NULL,
		.package = "EDI"
	)
	force(expr)
}

make_X = function(n, seed = 1L, missing = FALSE) {
	set.seed(seed)
	X = data.frame(x1 = rnorm(n), x2 = rnorm(n), g = factor(sample(c("a", "b", "c"), n, TRUE)))
	if (missing) { X$x1[sample(n, max(2L, n %/% 8L))] = NA; X$g[sample(n, max(2L, n %/% 10L))] = NA }
	X
}

fixed_design = function(X, y_fun = function(w) rnorm(length(w)) + w, ...) {
	d = DesignFixedBernoulli$new(n = nrow(X), response_type = "continuous", ...)
	d$add_all_subjects_to_experiment(X)
	d$assign_w_to_all_subjects()
	d$add_all_subject_responses(y_fun(d$get_w()))
	d
}

inf_X = function(d, f = ~ ., cls = InferenceContinOLS) suppressWarnings(priv(cls$new(d, model_formula = f))$X)

test_that("objects built on an unchanged design share the cached matrix and pipeline run", {
	d = fixed_design(make_X(60L))
	o1 = InferenceContinOLS$new(d, model_formula = ~ .)
	dp = priv(d)
	snap = dp$covariate_pipeline_snapshot
	expect_false(is.null(snap))
	X_des = dp$X
	o2 = InferenceContinOLS$new(d, model_formula = ~ .)
	expect_true(identical(dp$X, X_des))                      # pipeline returned early: same matrix object
	expect_identical(priv(o1)$X, priv(o2)$X)
	expect_length(dp$inference_model_matrix_cache, 1L)
	expect_identical(priv(o2)$X, uncached(inf_X(d)))
	expect_identical(o2$compute_estimate(), uncached(InferenceContinOLS$new(d, model_formula = ~ .)$compute_estimate()))
	# A second formula gets its own entry.
	X12 = inf_X(d, ~ x1 + x2)
	expect_identical(colnames(X12), c("x1", "x2"))
	expect_length(dp$inference_model_matrix_cache, 2L)
})

test_that("a new subject on a sequential design invalidates the caches", {
	X = make_X(40L, seed = 2L)
	d = DesignSeqOneByOneBernoulli$new(response_type = "continuous", seed = 3L)  # open-ended: complete at every t
	for (i in 1:30) { d$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE]); d$add_one_subject_response(i, rnorm(1)) }
	X30 = inf_X(d)
	expect_identical(nrow(X30), 30L)
	v0 = priv(d)$data_version
	for (i in 31:40) { d$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE]); d$add_one_subject_response(i, rnorm(1)) }
	expect_gt(priv(d)$data_version, v0)
	X40 = inf_X(d)
	expect_identical(nrow(X40), 40L)
	expect_identical(X40, uncached(inf_X(d)))
	expect_identical(unname(X40[1:30, ]), unname(X30))
	o = InferenceContinOLS$new(d, model_formula = ~ .)
	expect_identical(o$compute_estimate(), uncached(InferenceContinOLS$new(d, model_formula = ~ .)$compute_estimate()))
})

test_that("a changed response or assignment invalidates the perfect-predictor cache", {
	set.seed(4)
	n = 50L
	X = make_X(n, seed = 4L)
	d = DesignFixedBernoulli$new(n = n, response_type = "continuous")
	d$add_all_subjects_to_experiment(X)
	d$assign_w_to_all_subjects()
	w0 = d$get_w()
	y = 1 + 2 * w0 + rnorm(n)
	X$leak = y - 2 * w0                                      # exact given treatment: leakage
	d = DesignFixedBernoulli$new(n = n, response_type = "continuous")
	d$add_all_subjects_to_experiment(X)
	d$assign_w_to_all_subjects(w_precomputed = w0)
	d$add_all_subject_responses(y)
	expect_warning(o1 <- InferenceContinOLS$new(d, model_formula = ~ .), class = "edi_perfect_predictor_warning")
	expect_identical(priv(o1)$perfect_predictor_dropped, "leak")
	# The cached result still warns on every object.
	expect_warning(o2 <- InferenceContinOLS$new(d, model_formula = ~ .), class = "edi_perfect_predictor_warning")
	expect_identical(priv(o2)$perfect_predictor_dropped, "leak")
	# A new assignment: leak is no longer y - 2 w exactly, nothing is dropped.
	set.seed(41)
	w1 = sample(w0)
	d$overwrite_all_subject_assignments(w1)
	expect_silent(o3 <- InferenceContinOLS$new(d, model_formula = ~ .))
	expect_length(priv(o3)$perfect_predictor_dropped, 0L)
	# New responses: y2 - 2 w1 is again exactly leak, so leak is dropped again.
	d$add_all_subject_responses(X$leak + 2 * w1)
	expect_warning(o4 <- InferenceContinOLS$new(d, model_formula = ~ .), class = "edi_perfect_predictor_warning")
	expect_identical(priv(o4)$perfect_predictor_dropped, "leak")
	# One response changed through add_one_subject_response().
	suppressWarnings(d$add_one_subject_response(1L, X$leak[1] + 2 * w1[1] + 5))  # warns: overwriting a response
	o5 = suppressWarnings(InferenceContinOLS$new(d, model_formula = ~ .))
	o5_ref = uncached(suppressWarnings(InferenceContinOLS$new(d, model_formula = ~ .)))
	expect_false("leak" %in% priv(o5)$perfect_predictor_dropped)
	expect_identical(priv(o5)$perfect_predictor_dropped, priv(o5_ref)$perfect_predictor_dropped)
	expect_identical(priv(o5)$X, priv(o5_ref)$X)
})

test_that("a covariate change (field write, or in-place write plus version bump) re-runs the pipeline", {
	d = fixed_design(make_X(60L, seed = 5L))
	dp = priv(d)
	X_before = inf_X(d)
	# Direct field write, as bootstrap workers and the simulation framework do.
	Xraw2 = data.table::copy(dp$Xraw)
	Xraw2$x1 = Xraw2$x1 * 10
	dp$Xraw = Xraw2
	X_after = inf_X(d)
	expect_equal(unname(X_after[, "x1"]), unname(X_before[, "x1"]) * 10)
	expect_identical(X_after, uncached(inf_X(d)))
	expect_equal(unname(d$get_X()[, "x1"]), unname(X_before[, "x1"]) * 10)
	# In-place data.table write: invisible to identical(), caught by the data_version bump.
	data.table::set(dp$Xraw, j = "x2", value = dp$Xraw$x2 + 100)
	dp$bump_data_version()
	X_inplace = inf_X(d)
	expect_equal(unname(X_inplace[, "x2"]), unname(X_before[, "x2"]) + 100)
	expect_identical(X_inplace, uncached(inf_X(d)))
})

test_that("a bootstrap rebuild from resampled Ximp rows rebuilds the matrices", {
	d = fixed_design(make_X(60L, seed = 6L, missing = TRUE), seed = 7L)
	dp = priv(d)
	X_full = inf_X(d)
	set.seed(8)
	idx = sample(60L, 60L, replace = TRUE)
	w = d$duplicate()
	wp = priv(w)
	wp$Ximp = data.table::copy(dp$Ximp)[idx]
	wp$Xraw = dp$Xraw[idx]
	wp$w = dp$w[idx]; wp$y = dp$y[idx]; wp$y_L = dp$y_L[idx]; wp$y_R = dp$y_R[idx]
	wp$rebuild_model_matrix_from_ximp = TRUE
	wp$model_matrix_stale = TRUE
	Xb = inf_X(w)
	expect_identical(unname(Xb), unname(X_full[idx, , drop = FALSE]))
	expect_identical(Xb, uncached(inf_X(w)))
	# The source design's cache is untouched.
	expect_identical(inf_X(d), X_full)
	# A real bootstrap on a model_formula object gives the uncached result.
	run = function() {
		o = InferenceContinOLS$new(d, model_formula = ~ x1 + x2)
		set.seed(11)
		o$compute_ci(procedure = edi_bootstrap(B = 49L, type = "percentile"), control = edi_control(show_progress = FALSE))
	}
	expect_identical(run(), uncached(run()))
})

test_that("duplicate() re-runs the pipeline where the clone differs (seed) and does not share mutations", {
	d = fixed_design(make_X(70L, seed = 9L, missing = TRUE), missingness_method = "impute", seed = 12L)
	X_d = inf_X(d)
	d2 = d$duplicate()                                      # duplicate() drops the seed: imputation reseeds
	X_d2 = inf_X(d2)
	expect_identical(X_d2, uncached(inf_X(d$duplicate())))
	expect_identical(inf_X(d), X_d)
	# Mutating the clone leaves the original's cached results alone.
	d2$overwrite_all_subject_assignments(1 - d2$get_w())
	expect_identical(InferenceContinOLS$new(d, model_formula = ~ .)$compute_estimate(),
		uncached(InferenceContinOLS$new(d, model_formula = ~ .)$compute_estimate()))
	expect_identical(InferenceContinOLS$new(d2, model_formula = ~ .)$compute_estimate(),
		uncached(InferenceContinOLS$new(d2, model_formula = ~ .)$compute_estimate()))
})

test_that("an incremental sequential imputation is never treated as current", {
	X = make_X(60L, seed = 13L, missing = TRUE)
	d = DesignSeqOneByOneKK21$new(n = 60L, response_type = "continuous", seed = 14L, sequential_imputation = "incremental", imputation_refit_proportion = 5)
	for (i in seq_len(60L)) { d$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE]); d$add_one_subject_response(i, rnorm(1)) }
	st = priv(d)$seq_imputation_state
	expect_lt(st$t_fit, st$t)                                # the last arrivals were imputed incrementally
	expect_null(priv(d)$covariate_pipeline_snapshot)         # so the next call must refit, as before the caches
	X1 = inf_X(d)
	expect_identical(priv(d)$seq_imputation_state$t_fit, 60L)
	X2 = inf_X(d)
	expect_identical(X1, X2)
	expect_identical(X2, uncached(inf_X(d)))
	expect_identical(InferenceContinKKOLSOneLik$new(d, model_formula = ~ .)$compute_estimate(),
		uncached(InferenceContinKKOLSOneLik$new(d, model_formula = ~ .)$compute_estimate()))
})

test_that("a formula variable outside the covariates is never cached", {
	d = fixed_design(make_X(40L, seed = 15L))
	invisible(inf_X(d))
	dp = priv(d)
	z = rnorm(40L)
	f = ~ x1 + z
	expect_null(ns$edi_inference_model_matrix_cache_key(dp, f))
	expect_false(is.null(ns$edi_inference_model_matrix_cache_key(dp, ~ x1 + log(abs(x2)))))
})
