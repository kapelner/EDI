library(testthat)
library(EDI)

# InferenceIncidGCompRiskRatio's RR-specific subsampling / m-out-of-n
# bootstrap delegation (compute_rr_resampling_pivot() and the four
# compute_rr_* methods reached from the public compute_subsampling_* /
# compute_m_out_of_n_bootstrap_* entry points). The sibling
# test-gcomp-risk-ratio-resampling-coverage.R covers bootstrap/jackknife only.
# The reference recentres on log(estimate) exactly as documented and is built
# from the same seeded resampling distribution.
# v1.0.6-TODO-137: degenerate draws come back NaN and the methods return NA when more than 5%
# of the B draws are unusable; at B = 40, m = b = 15 that cap trips, so the arithmetic checks
# pass min_fraction_usable_samples = 0 (the reference already keeps only the finite draws).

rr_fixture <- function(y_fun = NULL, n = 60L, seed = 4L) {
	set.seed(seed)
	x <- rnorm(n)
	des <- DesignFixediBCRD$new(n = n, response_type = "incidence", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x = x))
	des$assign_w_to_all_subjects()
	w <- des$get_w()
	y <- if (is.null(y_fun)) rbinom(n, 1, plogis(-0.5 + 0.9 * w + 0.3 * x)) else y_fun(w, x)
	des$add_all_subject_responses(y)
	inf <- InferenceIncidGCompRiskRatio$new(des, verbose = FALSE)
	inf$num_cores <- 1L
	priv <- inf$.__enclos_env__$private
	priv$seed <- 11L
	list(inf = inf, priv = priv, n = n)
}

ref_rr_ci <- function(draws, est, size, n_units, alpha) {
	fin <- draws[is.finite(draws) & draws > 0]
	cs <- sqrt(size) * (log(fin) - log(est))
	q <- quantile(cs, c(alpha / 2, 1 - alpha / 2), names = FALSE, type = 8)
	exp(log(est) - c(q[2], q[1]) / sqrt(n_units))
}

ref_rr_pval <- function(draws, est, size, n_units, delta) {
	fin <- draws[is.finite(draws) & draws > 0]
	cs <- sqrt(size) * (log(fin) - log(est))
	tobs <- sqrt(n_units) * (log(est) - log(delta))
	# v1.0.6-TODO-164: symmetric centered p-value for the ratio pivot.
	min(1, max(1 / length(cs), mean(abs(cs) >= abs(tobs))))
}

test_that("m-out-of-n RR interval and p-value match the log-centered reference built from the same draws", {
	f <- rr_fixture()
	# v1.0.6-TODO-121: at B = 40, m = 15 the interval ([7.8e-5, 3.5]) is over the log(RR)
	# stability cap; this test checks the pivot arithmetic, so it reads the unhardened interval.
	f$priv$harden <- FALSE
	est <- f$inf$compute_estimate()
	expect_true(is.finite(est) && est > 0)
	ctl <- edi_control(show_progress = FALSE, min_fraction_usable_samples = 0)
	d <- resampled_draws(f$inf$compute_pval(procedure = edi_bootstrap(m = 15, B = 40), control = edi_control(show_progress = FALSE)))
	ci <- f$inf$compute_ci(procedure = edi_bootstrap(m = 15, B = 40), control = ctl)
	expect_equal(as.numeric(ci), ref_rr_ci(d, est, 15, f$n, 0.05), tolerance = 1e-8)
	expect_equal(names(ci), c("2.5%", "97.5%"))
	# v1.1.0-TODO-299 / DECISION-v1.1.0-TODO-299l: the RR null (old delta = 1, also the old default) is the
	# verb's delta = 0; ratio-scale nulls such as 2 or 0.5 are not real-line shifts and are refused.
	pv <- edi_result_strip(f$inf$compute_pval(delta = 0, procedure = edi_bootstrap(m = 15, B = 40), control = ctl))
	expect_equal(pv, ref_rr_pval(d, est, 15, f$n, 1), tolerance = 1e-10)
	expect_equal(edi_result_strip(f$inf$compute_pval(procedure = edi_bootstrap(m = 15, B = 40), control = ctl)),
		ref_rr_pval(d, est, 15, f$n, 1), tolerance = 1e-10)
	for (delta in c(2, 0.5)) {
		err <- expect_error(f$inf$compute_pval(delta = delta, procedure = edi_bootstrap(m = 15, B = 40), control = ctl),
			class = "edi_unsupported_procedure_error")
		expect_identical(err$reason, "delta_not_a_real_line_shift", info = format(delta))
	}
})

test_that("subsampling RR interval and p-value match the same log-centered reference", {
	f <- rr_fixture()
	f$priv$harden <- FALSE  # v1.0.6-TODO-121: [0.002, 2.7] is over the log(RR) cap; arithmetic check
	est <- f$inf$compute_estimate()
	d <- resampled_draws(f$inf$compute_pval(procedure = edi_subsampling(B = 40, b = 15), control = edi_control(show_progress = FALSE)))
	ci <- f$inf$compute_ci(procedure = edi_subsampling(B = 40, b = 15), control = edi_control(show_progress = FALSE, min_fraction_usable_samples = 0))
	expect_equal(as.numeric(ci), ref_rr_ci(d, est, 15, f$n, 0.05), tolerance = 1e-8)
	ci90 <- f$inf$compute_ci(alpha = 0.1, procedure = edi_subsampling(B = 40, b = 15), control = edi_control(show_progress = FALSE, min_fraction_usable_samples = 0))
	expect_equal(as.numeric(ci90), ref_rr_ci(d, est, 15, f$n, 0.1), tolerance = 1e-8)
	# A 90% interval is nested inside the 95% interval.
	expect_gte(ci90[1], ci[1] - 1e-12)
	expect_lte(ci90[2], ci[2] + 1e-12)
	pv <- edi_result_strip(f$inf$compute_pval(procedure = edi_subsampling(B = 40, b = 15), control = edi_control(show_progress = FALSE, min_fraction_usable_samples = 0)))
	expect_equal(pv, ref_rr_pval(d, est, 15, f$n, 1), tolerance = 1e-10)
})

test_that("nonpositive nulls, too few usable draws and an unusable original estimate give NA with a cached reason", {
	# TODO-116 (1.0.x): a nonpositive ratio null gave NA with a procedure-owned reason. v1.1.0-TODO-299 /
	# DECISION-v1.1.0-TODO-299l: under the verbs delta is a real-line shift, so a nonzero delta on the RR
	# estimand is refused before any resampling (and delta = 0 is the no-effect null RR = 1); the fit is untouched.
	f <- rr_fixture()
	err <- expect_error(f$inf$compute_pval(delta = -1, procedure = edi_bootstrap(m = 15, B = 40), control = edi_control(show_progress = FALSE)),
		class = "edi_unsupported_procedure_error")
	expect_identical(err$reason, "delta_not_a_real_line_shift")
	expect_false(f$inf$is_nonestimable("estimate"))

	f2 <- rr_fixture()
	few <- edi_control(show_progress = FALSE, min_number_usable_samples = 1000L)
	ci <- f2$inf$compute_ci(procedure = edi_bootstrap(m = 15, B = 40), control = few)
	expect_true(all(is.na(ci)))
	expect_true(is.na(f2$inf$compute_pval(procedure = edi_bootstrap(m = 15, B = 40), control = few)))
	ci_s <- f2$inf$compute_ci(procedure = edi_subsampling(B = 40, b = 15), control = few)
	expect_true(all(is.na(ci_s)))

	# An unusable (nonpositive or non-finite) original estimate makes the log pivot unavailable.
	for (bad in list(0, -1, NA_real_)) {
		f3 <- rr_fixture()
		unlockBinding("compute_estimate", f3$inf)
		f3$inf$compute_estimate <- function(estimate_only = FALSE) bad
		ci3 <- f3$inf$compute_ci(procedure = edi_bootstrap(m = 15, B = 40), control = edi_control(show_progress = FALSE))
		expect_true(all(is.na(ci3)), info = format(bad))
		pv3 <- f3$inf$compute_pval(procedure = edi_subsampling(B = 40, b = 15), control = edi_control(show_progress = FALSE))
		expect_true(is.na(pv3), info = format(bad))
		# the verbs run on a work object, so the reason travels on the result, not the caller's object
		expect_identical(attr(ci3, "nonestimable_reason"), "resampling_original_estimate_unavailable", info = format(bad))
		expect_identical(attr(pv3, "nonestimable_reason"), "resampling_original_estimate_unavailable", info = format(bad))
	}
})

# docs-claims audit, finding docs-claims-df0598ae7: the null treatment effect
# defaults to 1 for the risk ratio in the bootstrap and Bayesian-bootstrap
# p-value methods too.
test_that("RR bootstrap and Bayesian-bootstrap p-values with delta omitted equal delta = 1 under the same seed", {
	# v1.1.0-TODO-299 Phase 4: the removed compute_bootstrap_two_sided_pval() / compute_bayesian_bootstrap_two_sided_pval()
	# are reached through compute_pval(procedure = edi_bootstrap(weights = ...))
	run <- function(method, ...) {
		f <- rr_fixture()
		set.seed(99)
		edi_result_strip(f$inf$compute_pval(..., procedure = edi_bootstrap(B = 39, weights = method),
			control = edi_control(show_progress = FALSE)))
	}
	for (method in c("multinomial", "bayesian")) {
		# DECISION-v1.1.0-TODO-299l: the RR null (old delta = 1) is the verb's delta = 0, and the default
		p_default <- run(method)
		p_one <- run(method, delta = 0)
		expect_true(is.finite(p_default), info = method)
		expect_identical(p_default, p_one, info = method)
		# a ratio-scale null other than RR = 1 is not a real-line shift and is refused
		err <- expect_error(run(method, delta = 3), class = "edi_unsupported_procedure_error")
		expect_identical(err$reason, "delta_not_a_real_line_shift", info = method)
	}
})
