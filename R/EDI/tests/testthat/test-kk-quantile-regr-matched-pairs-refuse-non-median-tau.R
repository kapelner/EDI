# v1.0.7-TODO-286 (DECISION-v1.0.7-TODO-286 (a)): KK quantile regression fits matched pairs as treated-minus-control
# differences, which are symmetric about 0 under no effect, so away from tau = 0.5 the coefficient is not a treatment
# effect (the classes rejected "no effect" in up to 40 of 40 null datasets). With matched pairs the constructor refuses
# tau != 0.5, which covers every procedure; a design with every subject in the reservoir works at any tau.

skip_if_not_installed("quantreg")

kkq_classes = c(InferenceContinKKQuantileRegrOneLik = "continuous", InferencePropKKQuantileRegrOneLik = "proportion",
	InferenceContinKKQuantileRegrIVWC = "continuous", InferencePropKKQuantileRegrIVWC = "proportion")

# lambda = NULL: the default matching rule (pairs form); a tiny lambda forms none.
kkq_kk14 = function(response_type, lambda = NULL, n = 40L, seed = 5L) {
	set.seed(seed)
	X = data.frame(x = rnorm(n))
	z = 0.7 * X$x + rnorm(n)
	d = DesignSeqOneByOneKK14$new(response_type = response_type, n = n, lambda = lambda, seed = seed, verbose = FALSE)
	for (i in seq_len(n)) d$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
	d$add_all_subject_responses(if (response_type == "proportion") plogis(z) else z)
	d
}

kkq_binary_match = function(response_type, n = 40L, seed = 5L) {
	set.seed(seed)
	X = data.frame(x = rnorm(n))
	z = 0.7 * X$x + rnorm(n)
	d = DesignFixedBinaryMatch$new(response_type = response_type, n = n, seed = seed, verbose = FALSE)
	d$add_all_subjects_to_experiment(X)
	d$assign_w_to_all_subjects()
	d$add_all_subject_responses(if (response_type == "proportion") plogis(z) else z)
	d
}

kkq_pairs = function(d) {
	m = d$.__enclos_env__$private$m
	length(unique(m[!is.na(m) & m > 0L]))
}

kkq_expect_refusal = function(err, cls, tau, info) {
	expect_s3_class(err, "edi_unsupported_procedure_error")
	expect_identical(err$reason, "kk_quantile_pairs_require_median", info = info)
	expect_identical(err$inference_class, cls, info = info)
	msg = conditionMessage(err)
	expect_match(msg, paste0("tau = ", tau, " on a design with matched pairs"), fixed = TRUE, info = info)
	expect_match(msg, "Use tau = 0.5, or ", fixed = TRUE, info = info)
	unpaired = if (kkq_classes[[cls]] == "proportion") "InferencePropQuantileRegr" else "InferenceContinQuantileRegr"
	expect_match(msg, paste0(unpaired, " with this tau"), fixed = TRUE, info = info)
}

test_that("with matched pairs every procedure of every KK quantile class is refused at tau != 0.5", {
	calls = list(
		estimate = function(inf) inf$compute_estimate(),
		wald_se = function(inf) inf$compute_se(procedure = edi_wald()),
		wald_pval = function(inf) inf$compute_pval(procedure = edi_wald()),
		wald_ci = function(inf) inf$compute_ci(procedure = edi_wald()),
		randomization_pval = function(inf) inf$compute_pval(procedure = edi_randomization(r = 19L)),
		randomization_score_pval = function(inf) inf$compute_pval(procedure = edi_randomization(r = 19L, statistic = "score")),
		randomization_ci = function(inf) inf$compute_ci(procedure = edi_randomization(r = 19L)),
		rand_bootstrap_pval = function(inf) inf$compute_pval(procedure = edi_rand_bootstrap(B = 19L)),
		rand_bootstrap_ci = function(inf) inf$compute_ci(procedure = edi_rand_bootstrap(B = 19L)),
		bootstrap_pval = function(inf) inf$compute_pval(procedure = edi_bootstrap(B = 19L)),
		bootstrap_ci = function(inf) inf$compute_ci(procedure = edi_bootstrap(B = 19L)),
		subsampling_ci = function(inf) inf$compute_ci(procedure = edi_subsampling(B = 19L)))
	for (cls in names(kkq_classes)) {
		for (build in list(kkq_kk14, kkq_binary_match)) {
			d = build(kkq_classes[[cls]])
			expect_gt(kkq_pairs(d), 0L)
			for (tau in c(0.1, 0.9)) for (nm in names(calls)) {
				err = tryCatch({
					calls[[nm]](get(cls)$new(d, tau = tau, verbose = FALSE))
					NULL
				}, error = function(e) e)
				kkq_expect_refusal(err, cls, tau, paste(cls, class(d)[1L], tau, nm))
			}
		}
	}
})

test_that("the refusal does not depend on assertions being on", {
	d = kkq_kk14("continuous")
	was_on = EDI:::should_run_asserts()
	on.exit(EDI:::toggle_asserts(was_on), add = TRUE)
	EDI:::toggle_asserts(FALSE)
	expect_error(InferenceContinKKQuantileRegrOneLik$new(d, tau = 0.25, verbose = FALSE), class = "edi_unsupported_procedure_error")
})

test_that("without matched pairs any tau works and the estimate equals quantreg::rq() on the reservoir", {
	for (cls in names(kkq_classes)) {
		d = kkq_kk14(kkq_classes[[cls]], lambda = 1e-6)
		expect_identical(kkq_pairs(d), 0L)
		y = d$get_y()
		if (kkq_classes[[cls]] == "proportion") y = qlogis(y)
		dat = data.frame(y = y, w = d$get_w(), x = d$get_X_raw()$x)
		for (tau in c(0.25, 0.9)) {
			inf = get(cls)$new(d, tau = tau, verbose = FALSE)
			ref = suppressWarnings(quantreg::rq(y ~ w + x, tau = tau, data = dat))
			expect_equal(as.numeric(inf$compute_estimate()), unname(coef(ref)[["w"]]), tolerance = 1e-8, info = paste(cls, tau))
			expect_true(is.finite(as.numeric(inf$compute_pval(procedure = edi_wald()))), info = paste(cls, tau))
		}
	}
})

test_that("duplicates and resampling workers of a reservoir-only fit keep working at tau = 0.25", {
	d = kkq_kk14("continuous", lambda = 1e-6)
	inf = InferenceContinKKQuantileRegrOneLik$new(d, tau = 0.25, verbose = FALSE)
	expect_identical(as.numeric(inf$duplicate()$compute_estimate()), as.numeric(inf$compute_estimate()))
	p = as.numeric(suppressWarnings(inf$compute_pval(procedure = edi_randomization(r = 19L))))
	expect_true(is.finite(p) && p > 0 && p <= 1)
})

test_that("tau = 0.5 with matched pairs still fits, and the class the message names fits at another tau", {
	for (cls in names(kkq_classes)) {
		inf = get(cls)$new(kkq_kk14(kkq_classes[[cls]]), tau = 0.5, verbose = FALSE)
		expect_true(is.finite(as.numeric(inf$compute_estimate())), info = cls)
	}
	for (rt in c("continuous", "proportion")) {
		gen = if (rt == "proportion") InferencePropQuantileRegr else InferenceContinQuantileRegr
		p = gen$new(kkq_kk14(rt), tau = 0.25, verbose = FALSE)$compute_pval(procedure = edi_wald())
		expect_true(is.finite(as.numeric(p)), info = rt)
		expect_identical(procedure_used(p)$args$se, "CR1", info = rt)
		expect_identical(procedure_used(p)$args$df, "clusters", info = rt)
	}
})
