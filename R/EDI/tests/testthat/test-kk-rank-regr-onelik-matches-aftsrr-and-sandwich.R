# v1.2.0-TODO-281: InferenceSurvivalKKRankRegrOneLik fits one induced-smoothed Gehan estimating equation over
# every subject of a KK design, the pairs as clusters. Its estimate is aftgee::aftsrr()'s with the pair cluster ids
# (frozen below: aftgee 1.2.1, control = list(tol = 1e-12), data sorted by cluster id); its SE is the kernel's
# closed-form pair-cluster sandwich; the Wald CI and p-value use the normal reference.

kk_rank_onelik_design = function(n, seed, beta_T = 0.5, cens = 0.3, p = 2L) {
	set.seed(seed)
	des = DesignSeqOneByOneKK14$new(n = n, response_type = "survival", verbose = FALSE)
	X = as.data.frame(matrix(rnorm(n * p), n, p))
	names(X) = paste0("x", seq_len(p))
	for (i in seq_len(n)) des$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
	w = des$get_w()
	t = exp(beta_T * w + 0.5 * X$x1 + rnorm(n))
	c = if (cens > 0) rexp(n, cens) * 3 else rep(Inf, n)
	y = pmin(t, c)
	dead = as.integer(t <= c)
	des$add_all_subject_responses(ys = ifelse(dead == 1, y, NA), y_Ls = ifelse(dead == 1, NA, y), y_Rs = ifelse(dead == 1, NA, Inf))
	des
}

# aftsrr(Surv(y, dead) ~ w + x1 + x2, id = <pair cluster ids>, se = "ISMB", B = 2000, control = list(tol = 1e-12))
# on kk_rank_onelik_design(n, seed, cens = cens): the estimate, and the ISMB SE for reference.
kk_rank_onelik_aftsrr_golden = list(
	list(n = 60L, seed = 1L, cens = 0.3, beta = 0.762800192384824, ismb_se = 0.23932597938762),
	list(n = 100L, seed = 2L, cens = 0.3, beta = 0.695846259887045, ismb_se = 0.199073382142641),
	list(n = 200L, seed = 3L, cens = 0.5, beta = 0.544966512230187, ismb_se = 0.156717773326085),
	list(n = 100L, seed = 4L, cens = 0, beta = 0.554514681166633, ismb_se = 0.223565237815394)
)

test_that("the OneLik estimate equals aftsrr's with the pairs as clusters, and the Wald surface is the kernel sandwich", {
	skip_if_no_gehan_aft_kernel()
	for (g in kk_rank_onelik_aftsrr_golden) {
		info = sprintf("n=%d seed=%d", g$n, g$seed)
		des = kk_rank_onelik_design(g$n, g$seed, cens = g$cens)
		inf = InferenceSurvivalKKRankRegrOneLik$new(des, verbose = FALSE)
		est = inf$compute_estimate()
		expect_lt(abs(est - g$beta), 1e-6)
		se = as.numeric(edi_result_strip(inf$compute_se()))
		# the closed-form SE sits within 10% of a B = 2000 ISMB at these n (Monte Carlo SD 1.6% plus the
		# O(1/n) second-order term ISMB carries)
		expect_lt(abs(se / g$ismb_se - 1), 0.10)
		p = inf$.__enclos_env__$private
		X_fit = cbind(treatment = p$w, as.matrix(p$get_X()))
		direct = get0("fast_gehan_aft_regression_cpp", envir = asNamespace("EDI"))(X_fit, p$y, p$dead, cluster = p$get_cluster_ids())
		expect_equal(est, direct$b[1], tolerance = 1e-10)
		expect_equal(se, sqrt(direct$vcov[1, 1]), tolerance = 1e-10)
		ci = as.numeric(edi_result_strip(inf$compute_ci()))
		expect_equal(ci, est + c(-1, 1) * stats::qnorm(0.975) * se, tolerance = 1e-10)
		pv = as.numeric(edi_result_strip(inf$compute_pval()))
		expect_equal(pv, 2 * stats::pnorm(-abs(est / se)), tolerance = 1e-10)
	}
})

test_that("the OneLik fit does not depend on the core count and leaves R's RNG alone", {
	skip_if_no_gehan_aft_kernel()
	des = kk_rank_onelik_design(100L, 2L)
	run = function(cores) {
		inf = InferenceSurvivalKKRankRegrOneLik$new(des, verbose = FALSE)
		inf$num_cores = cores
		on.exit(if (cores > 1L) unset_num_cores(), add = TRUE)
		set.seed(11)
		before = .Random.seed
		out = list(est = inf$compute_estimate(), se = as.numeric(edi_result_strip(inf$compute_se())))
		out$untouched = identical(.Random.seed, before)
		out
	}
	a = run(1L)
	expect_true(a$untouched)
	skip_if_prepush_no_parallel()
	b = run(2L)
	expect_identical(a, b)
})

test_that("the OneLik randomization p-value and Bayesian bootstrap reproduce under a seed", {
	skip_if_no_gehan_aft_kernel()
	skip_on_cran()
	des = kk_rank_onelik_design(60L, 1L)
	run = function() {
		inf = InferenceSurvivalKKRankRegrOneLik$new(des, verbose = FALSE)
		inf$num_cores = 1L
		inf$set_seed(7L)
		list(
			rand = as.numeric(edi_result_strip(suppressWarnings(inf$compute_pval(procedure = edi_randomization(r = 25),
				control = edi_control(show_progress = FALSE))))),
			bb = as.numeric(edi_result_strip(suppressWarnings(inf$compute_ci(procedure = edi_bootstrap(weights = "bayesian", B = 25,
				type = "percentile"), control = edi_control(show_progress = FALSE)))))
		)
	}
	a = run()
	b = run()
	expect_identical(a, b)
	expect_true(is.finite(a$rand) && a$rand > 0 && a$rand <= 1)
	expect_true(all(is.finite(a$bb)))
})

test_that("a Bayesian-bootstrap replicate at near-uniform weights is the point estimate", {
	skip_if_no_gehan_aft_kernel()
	des = kk_rank_onelik_design(80L, 5L)
	inf = InferenceSurvivalKKRankRegrOneLik$new(des, verbose = FALSE)
	est = inf$compute_estimate()
	p = inf$.__enclos_env__$private
	ctx = p$build_bayesian_bootstrap_context()
	p$current_bayesian_bootstrap_context = ctx
	set.seed(9)
	wts = 1 + 1e-7 * stats::runif(ctx$n_units)
	expect_equal(inf$compute_estimate_with_bootstrap_weights(wts, estimate_only = TRUE), est, tolerance = 1e-5)
	wts2 = stats::rexp(ctx$n_units)
	rep_est = inf$compute_estimate_with_bootstrap_weights(wts2, estimate_only = FALSE)
	expect_true(is.finite(rep_est))
	expect_false(isTRUE(all.equal(rep_est, est)))
})

test_that("OneLik reports no events and a treatment arm without events as not estimable", {
	skip_if_no_gehan_aft_kernel()
	set.seed(3)
	n = 30L
	des = DesignSeqOneByOneKK14$new(n = n, response_type = "survival", verbose = FALSE)
	for (i in seq_len(n)) des$add_one_subject_to_experiment_and_assign(data.frame(x1 = rnorm(1)))
	w = des$get_w()
	y = rexp(n)
	dead = as.integer(w == 0)
	des$add_all_subject_responses(ys = ifelse(dead == 1, y, NA), y_Ls = ifelse(dead == 1, NA, y), y_Rs = ifelse(dead == 1, NA, Inf))
	inf = InferenceSurvivalKKRankRegrOneLik$new(des, verbose = FALSE)
	expect_true(is.na(suppressWarnings(inf$compute_estimate())))
	expect_identical(inf$get_nonestimable_reason(), "kk_rank_regr_onelik_treatment_arm_no_events")
})

test_that("the class registry describes the OneLik class as a KK survival estimating-equation class", {
	md = EDI:::get_inference_class_metadata("InferenceSurvivalKKRankRegrOneLik")
	expect_identical(md$likelihood_tier, "none")
	expect_identical(EDI:::EDI_UNIFIED_CLASS_SUPPORT$InferenceSurvivalKKRankRegrOneLik$testing_types, "wald")
	expect_identical(EDI:::EDI_INFERENCE_ESTIMAND_TAGS$InferenceSurvivalKKRankRegrOneLik, "log_time_ratio")
	expect_identical(EDI:::EDI_INFERENCE_ROBUST_SE_PROPERTIES$InferenceSurvivalKKRankRegrOneLik$robust_se_current, "CR0")
	expect_null(EDI:::EDI_INFERENCE_REQUIRED_PACKAGES$InferenceSurvivalKKRankRegrOneLik)
	expect_true(EDI:::infer_inference_adjusts_for_covariates("InferenceSurvivalKKRankRegrOneLik"))
	expect_true("InferenceSurvivalKKRankRegrOneLik" %in% getNamespaceExports("EDI"))
})
