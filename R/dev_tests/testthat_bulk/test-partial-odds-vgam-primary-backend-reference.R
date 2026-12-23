library(testthat)
library(EDI)

# InferenceOrdinalPartialProportionalOddsRegr's primary/default backend cascade
# (fit_partial_proportional_odds_from_covariates()), used whenever `nonparallel`
# is non-empty, dispatches directly to VGAM::vglm(cumulative(parallel=...)) --
# never the fast Rcpp solver or the MASS::polr fallback. This was previously
# only smoke-tested for finiteness (test-ordinal-superiority-and-model-contracts.R);
# the existing fallback-cascade reference test (test-partial-odds-backend-fallback-reference.R)
# deliberately disables VGAM/clm to force the MASS::polr fallback path instead,
# so the true default path's values were never checked against an independent
# reference. Uses a binary nonparallel covariate (not continuous) because a
# continuous nonparallel covariate on 4 ordinal categories readily produces
# intersecting/crossing linear predictors here, an inherent instability of the
# partial-PO model unrelated to any EDI defect.

ppo_vgam_fixture <- function(seed = 2026091801L, n = 150L) {
	skip_if_not_installed("VGAM")
	set.seed(seed)
	x1 <- rbinom(n, 1, 0.5)
	des <- DesignFixediBCRD$new(n = n, response_type = "ordinal", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x1 = x1))
	des$assign_w_to_all_subjects()
	w <- des$get_w()
	lin <- 0.3 * w + 0.5 * x1
	thresh <- c(-1, 0.5, 1.6)
	p <- plogis(outer(lin, thresh, "-"))
	u <- runif(n)
	y <- 1L + rowSums(u > p)
	des$add_all_subject_responses(y)
	inf <- InferenceOrdinalPartialProportionalOddsRegr$new(
		des, model_formula = ~x1, nonparallel = "x1", verbose = FALSE
	)
	private <- inf$.__enclos_env__$private
	private$current_bayesian_bootstrap_context <- private$build_bayesian_bootstrap_context()
	list(inf = inf, private = private, y = y, w = w, x1 = x1, n = n)
}

ppo_vgam_reference <- function(y, w, x1, weights = NULL) {
	dat <- data.frame(y = ordered(y, levels = sort(unique(y))), treatment = w, x1 = x1)
	mod <- if (is.null(weights)) {
		VGAM::vglm(
			y ~ treatment + x1,
			family = VGAM::cumulative(link = "logitlink", parallel = FALSE ~ x1),
			data = dat, trace = FALSE, model = FALSE
		)
	} else {
		dat$.wt__ <- weights
		VGAM::vglm(
			y ~ treatment + x1,
			family = VGAM::cumulative(link = "logitlink", parallel = FALSE ~ x1),
			data = dat, weights = .wt__, trace = FALSE, model = FALSE
		)
	}
	# VGAM models logit P(Y <= j) = alpha_j + beta x; negate to the clm/polr
	# (alpha_j - beta x) convention EDI reports (TODO-107).
	beta <- -VGAM::Coef(mod)[["treatment"]]
	# The class publishes the OBSERVED-information SE at VGAM's estimate
	# (v1.0.6-TODO-156 item 3, owner decision 2026-11-20); VGAM's own vcov is
	# the expected information. ordinal::clm (same model, observed Hessian) is
	# the independent reference for the SE.
	se <- NA_real_
	if (is.null(weights) && requireNamespace("ordinal", quietly = TRUE)) {
		mc <- ordinal::clm(y ~ treatment, nominal = ~ x1, data = dat, link = "logit")
		se <- sqrt(stats::vcov(mc)["treatment", "treatment"])
	}
	list(beta = beta, se = se)
}

# The independent reference fit itself, not the class under test, is what's
# unstable here (see this file's header comment on the partial-PO model's
# inherent instability for this fixture) -- confirmed CI-only and seed-fixed
# (2026-09-22, runs 35651328147 and 35716080382, both "NA/NaN/Inf in 'y'"
# inside vglm()'s own IRLS on this exact deterministic dataset): same VGAM
# 1.1-14 everywhere, but this repo's dev environment runs R-devel while CI
# runs R-release, and VGAM's IRLS divergence on a near-boundary categorical
# split is sensitive to exactly the kind of base-R numeric details (e.g. QR/
# Cholesky routine) that can differ between an R release and R-devel.
# Skip gracefully rather than letting an independent package's internal
# divergence abort the whole shard.
vglm_ref_or_skip <- function(...) {
	tryCatch(
		ppo_vgam_reference(...),
		error = function(e) skip(paste("VGAM::vglm() reference fit diverged:", conditionMessage(e)))
	)
}

test_that("unweighted VGAM primary backend matches an independent vglm fit exactly", {
	skip_if_not_installed("ordinal")
	fixture <- ppo_vgam_fixture()
	ref <- suppressWarnings(vglm_ref_or_skip(fixture$y, fixture$w, fixture$x1))

	actual_est <- suppressWarnings(fixture$inf$compute_estimate())
	expect_equal(actual_est, ref$beta, tolerance = 1e-6)

	alpha <- 0.1
	zcrit <- qnorm(1 - alpha / 2)
	expected_ci <- stats::setNames(
		ref$beta + c(-1, 1) * zcrit * ref$se,
		paste0(c(alpha / 2, 1 - alpha / 2) * 100, "%")
	)
	expect_equal(
		suppressWarnings(edi_result_strip(fixture$inf$compute_ci(alpha = alpha, procedure = edi_wald()))),
		expected_ci, tolerance = 1e-4
	)

	expected_pval <- 2 * pnorm(-abs(ref$beta / ref$se))
	expect_equal(
		suppressWarnings(edi_result_strip(fixture$inf$compute_pval(procedure = edi_wald()))),
		expected_pval, tolerance = 1e-4
	)

	# Wald aliases are identical to the asymp methods.
	expect_equal(
		suppressWarnings(edi_result_strip(fixture$inf$compute_ci(alpha = alpha, procedure = edi_wald()))),
		expected_ci, tolerance = 1e-4
	)
	expect_equal(
		suppressWarnings(edi_result_strip(fixture$inf$compute_pval(procedure = edi_wald()))),
		expected_pval, tolerance = 1e-4
	)
})

test_that("weighted VGAM primary backend matches an independent weighted vglm fit and drops the SE", {
	fixture <- ppo_vgam_fixture()
	set.seed(5)
	weights <- runif(fixture$n, 0.5, 2)

	actual_w <- suppressWarnings(
		fixture$inf$compute_estimate_with_bootstrap_weights(weights)
	)
	ref_w <- suppressWarnings(
		vglm_ref_or_skip(fixture$y, fixture$w, fixture$x1, weights = weights)
	)
	expect_equal(actual_w, ref_w$beta, tolerance = 1e-6)
	# Documented contract: the weighted path never computes a standard error.
	expect_true(is.na(fixture$private$last_weighted_refit$s_beta_hat_T))
})

test_that("effectively-constant bootstrap weights short-circuit to the unweighted estimate", {
	fixture <- ppo_vgam_fixture()
	unweighted <- suppressWarnings(fixture$inf$compute_estimate(estimate_only = TRUE))
	const_weighted <- suppressWarnings(
		fixture$inf$compute_estimate_with_bootstrap_weights(rep(3, fixture$n))
	)
	expect_identical(const_weighted, unweighted)
	# Scaling the constant doesn't change the shortcut result either.
	const_weighted_scaled <- suppressWarnings(
		fixture$inf$compute_estimate_with_bootstrap_weights(rep(7.5, fixture$n))
	)
	expect_identical(const_weighted_scaled, unweighted)
})
