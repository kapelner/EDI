library(testthat)
library(EDI)

# inference_incidence_KK_gcomp_abstract.R's risk-ratio-specific resampling
# machinery (compute_rr_bootstrap_basic_confidence_interval,
# compute_rr_bayesian_bootstrap_log_confidence_interval,
# compute_rr_jackknife_log_se/wald_*, compute_rr_resampling_pivot and the
# compute_rr_subsampling_*/compute_rr_m_out_of_n_bootstrap_* dispatch it
# feeds) was previously only checked for existence by name
# (test-marginal-gcomp-helper-contracts.R), never actually invoked. This
# mirrors the identically-structured, already-tested non-KK sibling
# (test-incidence-gcomp-sandwich-asymptotic-inference.R) but for the real
# exported InferenceIncidKKGCompRiskRatio/RiskDiff classes and their KK
# matched-pair/reservoir cluster structure.

kk_gcomp_rr_fixture <- function(generator, seed) {
	withr::local_seed(seed, .local_envir = parent.frame())
	n <- 40L
	x <- rnorm(n)
	des <- DesignFixedBinaryMatch$new(n = n, response_type = "incidence", m = rep(seq_len(n / 2L), each = 2L), verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x = x))
	w <- rep(c(0, 1), n / 2L)
	des$overwrite_all_subject_assignments(w)
	y <- rbinom(n, 1, plogis(-0.5 + 1.0 * w + 0.4 * x))
	des$add_all_subject_responses(y)
	generator$new(des, model_formula = ~ x, verbose = FALSE)
}

test_that("RR jackknife-Wald pval/CI match an independently derived log-scale jackknife reference", {
	inf <- kk_gcomp_rr_fixture(InferenceIncidKKGCompRiskRatio, 2026)
	est <- as.numeric(inf$compute_estimate(estimate_only = TRUE))[1L]
	priv <- inf$.__enclos_env__$private
	jack <- as.numeric(priv$approximate_jackknife_distribution_beta_hat_T_private(unit = "auto"))
	jack_pos <- jack[is.finite(jack) & jack > 0]
	n_units <- length(jack_pos)
	expect_gt(n_units, 1L)
	log_jack <- log(jack_pos)
	var_j <- ((n_units - 1) / n_units) * sum((log_jack - mean(log_jack))^2)
	se_log <- sqrt(var_j)
	z <- qnorm(0.975)
	expected_pval <- 2 * pnorm(-abs(log(est) / se_log))
	expected_ci <- exp(log(est) + c(-1, 1) * z * se_log)

	jk <- edi_wald(se = edi_jackknife())
	expect_equal(edi_result_strip(inf$compute_pval(procedure = jk)), expected_pval, tolerance = 1e-8)
	expect_equal(unname(edi_result_strip(inf$compute_ci(procedure = jk))), expected_ci, tolerance = 1e-8)

	# v1.1.0-TODO-299 / DECISION-v1.1.0-TODO-299l: 1.0.x returned NA for a nonpositive ratio-scale null; under the
	# verbs delta is a real-line shift (delta = 0 is RR = 1) and a nonzero delta on the RR estimand is refused.
	err <- expect_error(inf$compute_pval(delta = -1, procedure = jk), class = "edi_unsupported_procedure_error")
	expect_identical(err$reason, "delta_not_a_real_line_shift")
})

test_that("KK risk-ratio p-values reject a missing null value", {
	# v1.1.0-TODO-299 Phase 4: the removed compute_asymp_/compute_wald_two_sided_pval() are the verb calls below; the
	# shared delta guard (edi_guard_inference_test_arguments()) words the refusal.
	procedures <- list(asymp = edi_asymp(), wald = edi_wald())
	for (nm in names(procedures)) {
		inf <- kk_gcomp_rr_fixture(InferenceIncidKKGCompRiskRatio, 2026)
		# v1.1.0-TODO-299 Phase 4 review fix (5): the verbs no longer get the NA guard; the validator refuses
		# delta = NA with the classed edi_invalid_argument.
		expect_error(inf$compute_pval(delta = NA_real_, procedure = procedures[[nm]]), "invalid `delta` = NA",
			fixed = TRUE, class = "edi_invalid_argument", info = nm)
	}
})

test_that("RR basic-bootstrap and Bayesian-bootstrap CIs reproduce the log-scale reflection formula", {
	fixture_seed <- 4041
	inf_est <- kk_gcomp_rr_fixture(InferenceIncidKKGCompRiskRatio, fixture_seed)
	est <- as.numeric(inf_est$compute_estimate(estimate_only = TRUE))[1L]

	# v1.1.0-TODO-299 (DECISION-v1.1.0-TODO-299ac): through the verbs, with the same bootstrap seed on two
	# fresh objects; the multinomial bootstrap runs on this fixed matched design.
	ctl <- edi_control(show_progress = FALSE)
	inf_boot <- kk_gcomp_rr_fixture(InferenceIncidKKGCompRiskRatio, fixture_seed)
	boot <- as.numeric(resampled_draws(inf_boot$compute_se(procedure = edi_bootstrap(B = 15, seed = 777L), control = ctl)))
	q <- stats::quantile(log(boot), probs = c(0.975, 0.025), names = FALSE, type = 8)
	expected_basic_ci <- exp(2 * log(est) - q)

	inf_actual <- kk_gcomp_rr_fixture(InferenceIncidKKGCompRiskRatio, fixture_seed)
	actual_ci <- edi_result_strip(inf_actual$compute_ci(alpha = 0.05, procedure = edi_bootstrap(B = 15, type = "basic", seed = 777L), control = ctl))
	expect_equal(unname(actual_ci), expected_basic_ci, tolerance = 1e-8)

	inf_bboot <- kk_gcomp_rr_fixture(InferenceIncidKKGCompRiskRatio, fixture_seed)
	bboot <- as.numeric(resampled_draws(inf_bboot$compute_se(procedure = edi_bootstrap(weights = "bayesian", B = 15, seed = 555L), control = ctl)))
	log_bboot <- log(bboot)
	z <- qnorm(0.975)

	se_log_b <- stats::sd(log_bboot)
	expected_wald_ci <- exp(log(est) + c(-1, 1) * z * se_log_b)
	inf_wald <- kk_gcomp_rr_fixture(InferenceIncidKKGCompRiskRatio, fixture_seed)
	actual_wald_ci <- edi_result_strip(inf_wald$compute_ci(alpha = 0.05, procedure = edi_bootstrap(weights = "bayesian", B = 15, type = "wald", seed = 555L), control = ctl))
	expect_equal(unname(actual_wald_ci), expected_wald_ci, tolerance = 1e-8)

	qb <- stats::quantile(log_bboot, probs = c(0.975, 0.025), names = FALSE, type = 8)
	expected_basic_bb_ci <- exp(2 * log(est) - qb)
	inf_basic <- kk_gcomp_rr_fixture(InferenceIncidKKGCompRiskRatio, fixture_seed)
	actual_basic_bb_ci <- edi_result_strip(inf_basic$compute_ci(alpha = 0.05, procedure = edi_bootstrap(weights = "bayesian", B = 15, type = "basic", seed = 555L), control = ctl))
	expect_equal(unname(actual_basic_bb_ci), expected_basic_bb_ci, tolerance = 1e-8)
})

test_that("RR subsampling and m-out-of-n bootstrap dispatch run and validate their null like the jackknife path", {
	# v1.1.0-TODO-299 (DECISION-v1.1.0-TODO-299ac): through the verbs on this fixed matched design.
	inf <- kk_gcomp_rr_fixture(InferenceIncidKKGCompRiskRatio, 909)
	ctl <- edi_control(show_progress = FALSE)
	sub <- edi_subsampling(B = 15); mn <- edi_bootstrap(m = "auto", B = 15)
	sub_pval <- edi_result_strip(inf$compute_pval(procedure = sub, control = ctl))
	sub_ci <- inf$compute_ci(procedure = sub, control = ctl)
	expect_true(is.na(sub_pval) || (sub_pval >= 0 && sub_pval <= 1))
	expect_length(sub_ci, 2L)

	mn_pval <- edi_result_strip(inf$compute_pval(procedure = mn, control = ctl))
	mn_ci <- inf$compute_ci(procedure = mn, control = ctl)
	expect_true(is.na(mn_pval) || (mn_pval >= 0 && mn_pval <= 1))
	expect_length(mn_ci, 2L)

	# The null on the ratio scale (DECISION-v1.1.0-TODO-299l): the verbs' delta = 0 is no effect (RR = 1,
	# the 1.0.x default null), and a nonzero delta is refused for both resampling families (it is not a
	# shift on the real line); 1.0.x took the RR null itself and returned NA for one <= 0.
	expect_equal(edi_result_strip(inf$compute_pval(delta = 0, procedure = sub, control = ctl)), sub_pval)
	expect_error(inf$compute_pval(delta = -1, procedure = sub, control = ctl), class = "edi_unsupported_procedure_error")
	expect_error(inf$compute_pval(delta = -1, procedure = mn, control = ctl), class = "edi_unsupported_procedure_error")
})

test_that("RD sibling ignores the RR-only overrides and uses the shared base-class jackknife/resampling path", {
	inf <- kk_gcomp_rr_fixture(InferenceIncidKKGCompRiskDiff, 2026)
	ci <- inf$compute_ci(procedure = edi_wald(se = edi_jackknife()))
	expect_length(ci, 2L)
	expect_true(all(is.finite(ci)))
	# RD accepts a delta of zero (invalid for RR), confirming it never reaches the RR-only guard.
	expect_true(is.finite(inf$compute_pval(delta = 0, procedure = edi_wald(se = edi_jackknife()))))

	sub_ci <- inf$compute_ci(procedure = edi_subsampling(B = 15), control = edi_control(show_progress = FALSE))
	expect_length(sub_ci, 2L)
})
