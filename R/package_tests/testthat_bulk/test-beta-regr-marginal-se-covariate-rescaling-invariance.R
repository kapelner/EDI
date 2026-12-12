library(testthat)
library(EDI)

# The marginal estimate and its uncertainty depend on fitted means,
# so changing the units of a covariate should preserve both.

test_that("beta regression marginal_mean_diff SE is invariant to rescaling a covariate", {
	set.seed(11)
	n = 60L
	x1 = rnorm(n)
	make_inf = function(x_scale){
		des = DesignFixedBernoulli$new(n = n, response_type = "proportion", seed = 11L)
		des$add_all_subjects_to_experiment(data.frame(x1 = x1 * x_scale))
		des$assign_w_to_all_subjects()
		w = des$get_w()
		set.seed(12)
		mu = plogis(-0.3 + 0.8 * w + 0.4 * x1)
		y = rbeta(n, mu * 12, (1 - mu) * 12)
		y = pmin(pmax(y, 1e-6), 1 - 1e-6)
		des$add_all_subject_responses(y)
		inf = InferencePropBetaRegr$new(des)
		edi_test_set_estimand(inf, "marginal_mean_diff")
		inf
	}
	inf_unit = make_inf(1)
	pt_unit = inf_unit$compute_estimate()
	se_unit = inf_unit$.__enclos_env__$private$cached_values$s_beta_hat_T
	expect_true(is.finite(se_unit))

	inf_big = make_inf(2e4)
	pt_big = inf_big$compute_estimate()
	se_big = inf_big$.__enclos_env__$private$cached_values$s_beta_hat_T
	expect_equal(pt_big, pt_unit, tolerance = 1e-3)
	expect_true(is.finite(se_big) && se_big > 0)
	expect_equal(se_big, se_unit, tolerance = 1e-2)
	expect_equal(edi_test_removed_method(inf_big, "compute_asymp_confidence_interval")(),
		edi_test_removed_method(inf_unit, "compute_asymp_confidence_interval")(), tolerance = 1e-2)
	expect_true(is.finite(edi_test_removed_method(inf_big, "compute_asymp_two_sided_pval")()))
})
