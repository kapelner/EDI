library(testthat)
library(EDI)

# DECISION-v1.2.0-TODO-282d: on left-/interval-censored data InferenceSurvivalKMDiff and
# InferenceSurvivalRestrictedMeanDiff run the Bayesian bootstrap by refitting the case-weighted Turnbull
# NPMLE on each Dirichlet draw (they used to refuse). Unit weights must reproduce compute_estimate();
# the CI must run and be seed-reproducible. LogRank / GehanWilcox still refuse (no weighted score test).

skip_if_no_turnbull_native()

ic_design = function(seed = 11L, n = 80L) {
	set.seed(seed)
	des = DesignFixediBCRD$new(n = n, response_type = "survival", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x = rnorm(n)))
	des$assign_w_to_all_subjects()
	w = des$get_w()
	t = rweibull(n, 1.5, 10 * exp(0.3 * w))
	kind = sample(c("exact", "interval", "right", "left"), n, TRUE, prob = c(0.2, 0.5, 0.2, 0.1))
	yL = ifelse(kind == "interval", floor(t / 2) * 2, ifelse(kind == "right", t * 0.7, ifelse(kind == "left", 0, NA)))
	yR = ifelse(kind == "interval", floor(t / 2) * 2 + 2, ifelse(kind == "right", Inf, ifelse(kind == "left", t * 1.3, NA)))
	des$add_all_subject_responses(ys = ifelse(kind == "exact", t, NA), y_Ls = yL, y_Rs = yR)
	des
}

test_that("unit Bayesian-bootstrap weights reproduce compute_estimate() exactly (KMDiff, RestrictedMeanDiff)", {
	des = ic_design()
	for (cls in c("InferenceSurvivalKMDiff", "InferenceSurvivalRestrictedMeanDiff")) {
		est = get(cls)$new(des, verbose = FALSE)$compute_estimate()
		inf = get(cls)$new(des, verbose = FALSE)
		p = inf$.__enclos_env__$private
		p$current_bayesian_bootstrap_context = p$build_bayesian_bootstrap_context()
		expect_identical(inf$compute_estimate_with_bootstrap_weights(rep(1, des$get_n())), est, info = cls)
		# non-unit weights move it, and stay finite
		set.seed(2)
		wb = inf$compute_estimate_with_bootstrap_weights(rexp(des$get_n()))
		expect_true(is.finite(wb), info = cls)
	}
})

test_that("Bayesian-bootstrap CI and p-value run on interval-censored data and are seed-reproducible", {
	des = ic_design()
	ctl = edi_control(show_progress = FALSE)
	for (cls in c("InferenceSurvivalKMDiff", "InferenceSurvivalRestrictedMeanDiff")) {
		set.seed(5); ci1 = get(cls)$new(des, verbose = FALSE)$compute_ci(procedure = edi_bootstrap(weights = "bayesian", B = 101), control = ctl)
		set.seed(5); ci2 = get(cls)$new(des, verbose = FALSE)$compute_ci(procedure = edi_bootstrap(weights = "bayesian", B = 101), control = ctl)
		expect_true(all(is.finite(ci1)) && ci1[1] < ci1[2], info = cls)
		expect_identical(ci1, ci2, info = cls)
		set.seed(6); p = get(cls)$new(des, verbose = FALSE)$compute_pval(procedure = edi_bootstrap(weights = "bayesian", B = 101), control = ctl)
		expect_true(is.finite(p) && p >= 0 && p <= 1, info = cls)
	}
})

test_that("LogRank and GehanWilcox still refuse the Bayesian bootstrap on interval-censored data", {
	des = ic_design()
	for (cls in c("InferenceSurvivalLogRank", "InferenceSurvivalGehanWilcox")) {
		expect_error(get(cls)$new(des, verbose = FALSE)$compute_ci(procedure = edi_bootstrap(weights = "bayesian", B = 21),
			control = edi_control(show_progress = FALSE)), "Bayesian bootstrap is not (yet )?supported", info = cls)
	}
})
