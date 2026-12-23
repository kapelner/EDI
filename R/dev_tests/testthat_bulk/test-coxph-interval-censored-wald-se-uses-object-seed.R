library(testthat)
library(EDI)

# v1.0.6-TODO-195 (docs-scenarios survival-censoring F9): on interval-censored data
# InferenceSurvivalCoxPHRegr's Wald SE comes from icenReg::ic_sp()'s bootstrap, which drew from the
# session RNG, so the CI and p-value changed with the global seed even after set_seed().

coxph_ic_design = function() {
	set.seed(7); n = 120
	X = data.frame(age = round(rnorm(n, 60, 10)))
	des = DesignFixediBCRD$new(n = n, response_type = "survival", verbose = FALSE)
	des$add_all_subjects_to_experiment(X); des$assign_w_to_all_subjects(); w = des$get_w()
	t_event = rweibull(n, shape = 1.5, scale = 12 * exp(0.4 * w - 0.02 * (X$age - 60)))
	visits = seq(3, 24, by = 3)
	y_L = sapply(t_event, function(t) max(c(0, visits[visits < t])))
	y_R = sapply(t_event, function(t) if (t > max(visits)) Inf else min(visits[visits >= t]))
	des$add_all_subject_responses(y_Ls = y_L, y_Rs = y_R)
	des
}

test_that("interval-censored Cox Wald results depend on the object seed, not the global RNG state", {
	skip_if_no_icsp_native()
	des = coxph_ic_design()
	run = function(object_seed, global_seed) {
		inf = InferenceSurvivalCoxPHRegr$new(des, verbose = FALSE)
		inf$set_seed(object_seed)
		set.seed(global_seed)
		c(suppressWarnings(edi_result_strip(inf$compute_ci(procedure = edi_wald()))), suppressWarnings(edi_result_strip(inf$compute_pval(procedure = edi_wald()))))
	}
	a = run(123, 1); b = run(123, 2)
	expect_true(all(is.finite(a)))
	expect_identical(a, b)
	expect_false(identical(a, run(456, 1)))
	# the session stream is restored: the global draw after the fit is the same as without it
	set.seed(99); u0 = runif(1)
	inf = InferenceSurvivalCoxPHRegr$new(des, verbose = FALSE); inf$set_seed(123)
	set.seed(99); invisible(suppressWarnings(inf$compute_pval(procedure = edi_wald()))); u1 = runif(1)
	expect_identical(u1, u0)
})

# DECISION-v1.2.0-TODO-282b: an unseeded object takes one session-RNG draw at construction as the
# base seed of its interval-censored bootstrap, so set.seed() before construction fixes its Wald SE;
# seeded objects take no draw.
coxph_ic_se = function(inf) suppressWarnings(inf$.__enclos_env__$private$generate_mod_icen()$ssq_b_2)

test_that("unseeded interval-censored Cox: set.seed() before construction reproduces the SE", {
	skip_if_no_icsp_native()
	des = coxph_ic_design()
	des$.__enclos_env__$private$seed = NULL
	set.seed(1); a = InferenceSurvivalCoxPHRegr$new(des, verbose = FALSE)
	set.seed(1); b = InferenceSurvivalCoxPHRegr$new(des, verbose = FALSE)
	set.seed(2); c2 = InferenceSurvivalCoxPHRegr$new(des, verbose = FALSE)
	se_a = coxph_ic_se(a)
	expect_true(is.finite(se_a))
	expect_identical(coxph_ic_se(b), se_a)
	expect_false(identical(coxph_ic_se(c2), se_a))
	# the base seed is fixed at construction: later global draws do not change the SE,
	# and the bootstrap itself does not touch the session stream
	set.seed(77); s0 = .Random.seed
	expect_identical(coxph_ic_se(a), se_a)
	expect_identical(.Random.seed, s0)
})

test_that("seeded objects and right-censored data take no session-RNG draw at construction", {
	des = coxph_ic_design()
	des$.__enclos_env__$private$seed = 5L
	set.seed(3); s0 = .Random.seed
	inf = InferenceSurvivalCoxPHRegr$new(des, verbose = FALSE)
	expect_identical(.Random.seed, s0)
	expect_null(inf$.__enclos_env__$private$icen_unseeded_base_seed)

	set.seed(4); n = 30
	des_r = DesignFixediBCRD$new(n = n, response_type = "survival", verbose = FALSE)
	des_r$add_all_subjects_to_experiment(data.frame(x = rnorm(n))); des_r$assign_w_to_all_subjects()
	y = rexp(n); dead = rbinom(n, 1, 0.7)
	des_r$add_all_subject_responses(ys = ifelse(dead == 1, y, NA), y_Ls = ifelse(dead == 1, NA, y), y_Rs = ifelse(dead == 1, NA, Inf))
	expect_false(des_r$has_general_censoring())
	des_r$.__enclos_env__$private$seed = NULL
	set.seed(3); s0 = .Random.seed
	inf_r = InferenceSurvivalCoxPHRegr$new(des_r, verbose = FALSE)
	expect_identical(.Random.seed, s0)
})
