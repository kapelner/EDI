# v1.0.7-TODO-124: in the four cumulative-link ordinal classes the shared model
# cache (standard_model_cache_shared()) used to overwrite the full warm start that
# generate_mod() stored (all cutpoints plus all slopes, with the information
# matrix) by b = c(0, beta_T) of type "beta" and no information matrix. Later
# "params" refits (bootstrap, randomization, CI inversion) then never found a
# usable start. The stored start must stay full length after compute_estimate().

cumlink_full_warm_start_design = function() {
	set.seed(20261127)
	n = 120L
	x1 = rnorm(n)
	x2 = rnorm(n)
	w = rep(0:1, each = n / 2L)
	y = cut(0.6 * w + 0.5 * x1 - 0.3 * x2 + rlogis(n), c(-Inf, -0.7, 0.3, 1.2, Inf), labels = FALSE)
	des = DesignFixedBernoulli$new(n = n, response_type = "ordinal", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x1 = x1, x2 = x2))
	des$overwrite_all_subject_assignments(w)
	des$add_all_subject_responses(y)
	des
}

cumlink_full_warm_start_classes = c(
	"InferenceOrdinalPropOddsRegr",
	"InferenceOrdinalOrderedProbitRegr",
	"InferenceOrdinalCauchitRegr",
	"InferenceOrdinalCloglogRegr"
)

expect_full_cumlink_warm_start = function(inf, expect_fisher) {
	priv = inf$.__enclos_env__$private
	n_params = 3L + 3L # 4 response levels give 3 cutpoints; treatment, x1, x2
	expect_identical(priv$fit_warm_start_type, "params")
	expect_length(priv$fit_warm_start, n_params)
	expect_true(all(is.finite(priv$fit_warm_start)))
	expect_false(is.null(priv$get_fit_warm_start_for_length("params", n_params)))
	if (expect_fisher) {
		fisher = priv$get_fit_warm_start_fisher(n_params)
		expect_false(is.null(fisher))
		expect_equal(dim(fisher), c(n_params, n_params))
	}
}

test_that("cumulative-link ordinal classes keep the full warm start after compute_estimate()", {
	des = cumlink_full_warm_start_design()
	for (cls in cumlink_full_warm_start_classes) {
		inf = get(cls)$new(des, model_formula = ~ x1 + x2, verbose = FALSE)
		est = inf$compute_estimate()
		expect_true(is.finite(est), info = cls)
		expect_full_cumlink_warm_start(inf, expect_fisher = TRUE)
	}
})

test_that("cumulative-link ordinal classes keep the full warm start after an estimate-only fit", {
	des = cumlink_full_warm_start_design()
	for (cls in cumlink_full_warm_start_classes) {
		inf = get(cls)$new(des, model_formula = ~ x1 + x2, verbose = FALSE)
		est = inf$compute_estimate(estimate_only = TRUE)
		expect_true(is.finite(est), info = cls)
		# an estimate-only fit computes no information matrix of its own
		expect_full_cumlink_warm_start(inf, expect_fisher = FALSE)
	}
})

test_that("a full start on a separation boundary is not handed on to null refits", {
	# Quasi-separated n = 32 fixture (the top category occurs only under
	# treatment): the full fits run off to large coefficients. Warm-started from
	# those, the probit and cloglog null refits stopped at neg_loglik 387 and the
	# logit one at NaN, against about 24 from a cold start.
	des = inference_migration_complete_design("ordinal", n = 32L, seed = 20260817L)
	for (cls in cumlink_full_warm_start_classes) {
		inf = get(cls)$new(des, verbose = FALSE)
		inf$compute_estimate()
		priv = inf$.__enclos_env__$private
		spec = priv$get_likelihood_test_spec()
		warm = spec$fit_null(0)
		priv$clear_fit_warm_start()
		cold = spec$fit_null(0)
		expect_true(is.finite(warm$neg_loglik), info = cls)
		expect_equal(warm$neg_loglik, cold$neg_loglik, tolerance = 1e-4, info = cls)
	}
	ctx_fun = EDI:::ordinal_cumlink_start_on_boundary
	inf = InferenceOrdinalPropOddsRegr$new(des, verbose = FALSE)
	inf$compute_estimate()
	ctx = inf$.__enclos_env__$private$cached_values$likelihood_test_context
	expect_true(ctx_fun(ctx$full_params, ctx$X, des$get_y(), link = "logit", linpred_sign = -1))
})

test_that("cauchit uses the common dimensional limit for backend Fisher warm starts", {
	inf = InferenceOrdinalCauchitRegr$new(cumlink_full_warm_start_design(), verbose = FALSE)
	priv = inf$.__enclos_env__$private
	for (n_params in c(6L, 51L)) {
		start = seq_len(n_params) / 10
		fisher = diag(n_params)
		priv$set_fit_warm_start(start, "params", fisher = fisher, force_pd = TRUE)
		args = priv$get_backend_warm_start_args(n_params)
		expect_identical(args$start_params, start)
		if (n_params <= 50L) expect_identical(args$warm_start_fisher_info, fisher)
		else expect_null(args$warm_start_fisher_info)
	}
})
