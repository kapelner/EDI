library(testthat)
library(EDI)

# InferenceSurvivalStratCoxPHRegr used to default optimization_alg to "lbfgs" (so get_optimization_alg()
# reported "lbfgs") while every native Cox fit hard-coded Newton-Raphson, and the optimization dispatch policy
# entry for the class never applied. The constructor now defaults to NULL (the policy picks Newton-Raphson) and
# every native Cox fit on the class's paths receives the stored optimizer.

strat_cox_optim_design <- function(seed, n = 60L, stratified = TRUE) {
	set.seed(seed)
	des <- DesignFixedBernoulli$new(n = n, response_type = "survival", verbose = FALSE)
	X <- if (stratified) data.frame(g = sample(1:3, n, TRUE), x = rnorm(n)) else data.frame(x = rnorm(n), z = rnorm(n))
	des$add_all_subjects_to_experiment(X)
	des$assign_w_to_all_subjects()
	y <- rexp(n, exp(0.3 * des$get_w() + 0.5 * X[[2]]))
	dead <- rbinom(n, 1, 0.8)
	des$add_all_subject_responses(
		ys = ifelse(dead == 1, y, NA), y_Ls = ifelse(dead == 1, NA, y), y_Rs = ifelse(dead == 1, NA, Inf)
	)
	des
}

# Estimates recorded with the pre-change code (hard-coded Newton-Raphson fits) on the fixtures above.
strat_cox_optim_reference <- list(
	list(seed = 1, stratified = TRUE,  est = 0.14867911339441922),
	list(seed = 1, stratified = FALSE, est = 0.57076123259677114),
	list(seed = 2, stratified = TRUE,  est = -0.24202804131891778),
	list(seed = 2, stratified = FALSE, est = -0.04481451573090111)
)

test_that("the default optimizer is the policy's Newton-Raphson and default estimates are unchanged", {
	for (ref in strat_cox_optim_reference) {
		inf <- InferenceSurvivalStratCoxPHRegr$new(strat_cox_optim_design(ref$seed, stratified = ref$stratified), verbose = FALSE)
		expect_identical(inf$get_optimization_alg(), "newton_raphson")
		expect_identical(as.numeric(inf$compute_estimate()), ref$est)
		if (ref$stratified) {
			# the fixture really takes the stratified branch
			expect_false(is.null(inf$.__enclos_env__$private$strat_cox_strata_sub_cache))
		}
	}
})

test_that("optimization_alg = 'lbfgs' reaches the prebuilt native Cox kernel and agrees with Newton-Raphson", {
	orig_prebuilt <- get("fast_coxph_regression_prebuilt_cpp", envir = asNamespace("EDI"))
	seen <- new.env(parent = emptyenv())
	seen$algs <- character()
	local_mocked_bindings(
		fast_coxph_regression_prebuilt_cpp = function(...) {
			seen$algs <- c(seen$algs, list(...)$optimization_alg)
			orig_prebuilt(...)
		},
		.package = "EDI"
	)
	for (stratified in c(TRUE, FALSE)) {
		des <- strat_cox_optim_design(1, stratified = stratified)
		seen$algs <- character()
		inf_lbfgs <- InferenceSurvivalStratCoxPHRegr$new(des, optimization_alg = "lbfgs", verbose = FALSE)
		expect_identical(inf_lbfgs$get_optimization_alg(), "lbfgs")
		est_lbfgs <- inf_lbfgs$compute_estimate()
		expect_true(length(seen$algs) >= 1L)
		expect_true(all(seen$algs == "lbfgs"))

		seen$algs <- character()
		inf_nr <- InferenceSurvivalStratCoxPHRegr$new(des, verbose = FALSE)
		est_nr <- inf_nr$compute_estimate()
		expect_true(all(seen$algs == "newton_raphson"))
		expect_equal(est_lbfgs, est_nr, tolerance = 1e-6)
	}
})

test_that("the per-call native fallbacks receive the stored optimizer when the prebuilt fit fails", {
	orig_strat <- get("fast_stratified_coxph_regression_cpp", envir = asNamespace("EDI"))
	orig_unstrat <- get("fast_coxph_regression_cpp", envir = asNamespace("EDI"))
	seen <- new.env(parent = emptyenv())
	seen$algs <- character()
	local_mocked_bindings(
		fast_coxph_regression_prebuilt_cpp = function(...) stop("prebuilt fit forced to fail"),
		fast_stratified_coxph_regression_cpp = function(...) {
			seen$algs <- c(seen$algs, strat = list(...)$optimization_alg)
			orig_strat(...)
		},
		fast_coxph_regression_cpp = function(...) {
			seen$algs <- c(seen$algs, unstrat = list(...)$optimization_alg)
			orig_unstrat(...)
		},
		.package = "EDI"
	)
	for (stratified in c(TRUE, FALSE)) {
		seen$algs <- character()
		inf <- InferenceSurvivalStratCoxPHRegr$new(strat_cox_optim_design(2, stratified = stratified),
			optimization_alg = "lbfgs", verbose = FALSE)
		expect_true(is.finite(inf$compute_estimate()))
		expect_true(length(seen$algs) >= 1L)
		expect_true(all(seen$algs == "lbfgs"))
	}
})

test_that("an invalid optimization_alg is rejected at construction", {
	des <- strat_cox_optim_design(1)
	expect_error(InferenceSurvivalStratCoxPHRegr$new(des, optimization_alg = "irls", verbose = FALSE), "should be one of")
	expect_error(InferenceSurvivalStratCoxPHRegr$new(des, optimization_alg = "bfgs_typo", verbose = FALSE), "should be one of")
})
