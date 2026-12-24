library(testthat)
library(EDI)

# v1.0.7-TODO-187: with covariates that are collinear with the intercept (a full set of group indicators), the full
# Weibull fit drops a column, but the weighted (Bayesian bootstrap) refit used every column. Most weighted fits were then
# singular and gave no draw, so the default p-value was NA and one with na.rm = TRUE rested on the few that did converge.

collinear_weibull_design <- function(n = 120L, seed = 11L, design = DesignFixediBCRD) {
	set.seed(seed)
	g <- sample(c("a", "b", "c"), n, replace = TRUE)
	x <- rnorm(n)
	X <- data.frame(a = factor(ifelse(g == "a", "yes", "no")), b = factor(ifelse(g == "b", "yes", "no")),
		c = factor(ifelse(g == "c", "yes", "no")), x = x)
	des <- design$new(n = n, response_type = "survival", verbose = FALSE)
	des$add_all_subjects_to_experiment(X)
	des$assign_w_to_all_subjects()
	time <- exp(0.3 * x + 0.2 * (g == "b")) * rexp(n)^(1 / 1.4)
	dead <- as.integer(runif(n) > 0.2)
	for (i in seq_len(n)) {
		if (dead[i] == 1L) des$add_one_subject_response(i, y = time[i]) else des$add_one_subject_response(i, y_L = time[i], y_R = Inf)
	}
	list(des = des, time = time, dead = dead, w = des$get_w(), g = g, x = x)
}

weibull_bootstrap_cases <- list(
	list(InferenceSurvivalWeibullRegr, DesignFixediBCRD),
	list(InferenceSurvivalKKWeibullMarginal, DesignFixedBinaryMatch),
	list(InferenceSurvivalGLMMWeibullFrailtyNormalOneLik, DesignFixedBinaryMatch)
)

test_that("the weighted refit equals a weighted survreg fit when the covariates are collinear with the intercept", {
	skip_if_not_installed("survival")
	for (case in weibull_bootstrap_cases) {
		label <- case[[1L]]$classname
		f <- collinear_weibull_design(design = case[[2L]])
		inf <- case[[1L]]$new(f$des, model_formula = ~., verbose = FALSE)
		priv <- inf$.__enclos_env__$private
		X_full <- cbind(1, priv$get_X())
		expect_lt(qr(X_full)$rank, ncol(X_full))
		expect_true(is.finite(suppressWarnings(inf$compute_estimate())), info = label)
		priv$current_bayesian_bootstrap_context <- priv$build_bayesian_bootstrap_context()
		row_ids <- priv$expand_subject_or_block_weights_to_row_weights
		n_units <- if (identical(case[[2L]], DesignFixediBCRD)) length(f$time) else length(f$time) / 2L
		set.seed(5)
		for (i in 1:5) {
			wt <- rexp(n_units)
			wt <- wt / mean(wt)
			f$wt <- row_ids(wt)
			est <- inf$compute_estimate_with_bootstrap_weights(wt)
			ref <- survival::survreg(survival::Surv(time, dead) ~ w + g + x, data = f[c("time", "dead", "w", "g", "x", "wt")], weights = wt)
			expect_equal(as.numeric(est), unname(coef(ref)["w"]), tolerance = 1e-5, info = label)
		}
	}
})

test_that("every Bayesian bootstrap draw is usable there", {
	for (case in weibull_bootstrap_cases) {
		label <- case[[1L]]$classname
		f <- collinear_weibull_design(seed = 12L, design = case[[2L]])
		inf <- case[[1L]]$new(f$des, model_formula = ~., verbose = FALSE)
		p <- suppressWarnings(inf$compute_pval(procedure = edi_bootstrap(weights = "bayesian", type = "percentile", B = 51L, seed = 3L),
			control = edi_control(show_progress = FALSE)))
		expect_true(is.finite(as.numeric(p)), info = label)
		draws <- as.numeric(resampled_draws(p))
		expect_length(draws, 51L)
		expect_true(all(is.finite(draws)), info = label)
		expect_gt(length(unique(draws)), 45L)
	}
})
