library(testthat)
library(EDI)

# v1.0.7-TODO-186: with covariates that are collinear with the intercept (the cutpoints play its role), the full
# proportional-odds fit drops a column, but the weighted (Bayesian bootstrap) refit used every column. Each weighted fit
# was then singular: no usable draw, or draws that never left the warm start and an interval without width.

collinear_design <- function(n = 120L, seed = 11L) {
	set.seed(seed)
	g <- sample(c("a", "b", "c"), n, replace = TRUE)
	x <- rnorm(n)
	X <- data.frame(a = factor(ifelse(g == "a", "yes", "no")), b = factor(ifelse(g == "b", "yes", "no")),
		c = factor(ifelse(g == "c", "yes", "no")), x = x)
	des <- DesignFixediBCRD$new(n = n, response_type = "ordinal", verbose = FALSE)
	des$add_all_subjects_to_experiment(X)
	des$assign_w_to_all_subjects()
	w <- des$get_w()
	y <- 1L + rowSums(runif(n) > plogis(outer(-0.4 * x - 0.3 * (g == "b"), c(-1, 0.2, 1.3), "+")))
	des$add_all_subject_responses(y)
	list(des = des, y = y, w = w, g = g, x = x)
}

test_that("the weighted refit equals a weighted MASS::polr fit when the covariates are collinear with the cutpoints", {
	skip_if_not_installed("MASS")
	f <- collinear_design()
	inf <- InferenceOrdinalPropOddsRegr$new(f$des, model_formula = ~., verbose = FALSE)
	priv <- inf$.__enclos_env__$private
	X_full <- priv$build_design_matrix()
	expect_lt(qr(cbind(1, X_full))$rank, ncol(X_full) + 1L)
	expect_true(is.finite(suppressWarnings(inf$compute_estimate())))
	priv$current_bayesian_bootstrap_context <- priv$build_bayesian_bootstrap_context()
	wt <- runif(length(f$y), 0.5, 1.5)
	est <- inf$compute_estimate_with_bootstrap_weights(wt)
	ref <- suppressWarnings(MASS::polr(ordered(y) ~ w + g + x, data = f[c("y", "w", "g", "x")], weights = wt))
	expect_equal(as.numeric(est), unname(coef(ref)["w"]), tolerance = 1e-3)
})

test_that("the Bayesian bootstrap gives distinct draws and an interval with width there", {
	f <- collinear_design(seed = 12L)
	inf <- InferenceOrdinalPropOddsRegr$new(f$des, model_formula = ~., verbose = FALSE)
	set.seed(1)
	for (type in c("percentile", "basic", "wald", "studentized")) {
		ci <- as.numeric(inf$compute_ci(procedure = edi_bootstrap(weights = "bayesian", type = type, B = 99L),
			control = edi_control(show_progress = FALSE)))
		expect_true(all(is.finite(ci)), info = type)
		expect_gt(ci[2L] - ci[1L], 0.3)
	}
})
