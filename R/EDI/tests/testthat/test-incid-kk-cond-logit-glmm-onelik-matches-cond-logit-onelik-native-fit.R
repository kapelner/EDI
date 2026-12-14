# v1.1.0-TODO-200: InferenceIncidKKCondLogitGLMMOneLik fits the same stacked likelihood as
# InferenceIncidKKCondLogitOneLik (conditional logit on the discordant matched pairs plus logistic
# regression on the reservoir, shared coefficients) and now fits it with the same native logistic
# kernel (fast_logistic_regression_cpp / _weighted_cpp) instead of stats::glm.fit. On ordinary data
# (reservoir with both arms and varying outcomes, no separation) the two classes must agree, and the
# class's optimization_alg must reach the kernel.
library(testthat)
library(EDI)

make_kk_incidence_design = function(design_class, n, seed, p = 2L) {
	set.seed(seed)
	des = design_class$new(n = n, response_type = "incidence", verbose = FALSE)
	X = as.data.frame(matrix(rnorm(n * p), n))
	names(X) = paste0("x", seq_len(p))
	for (i in seq_len(n)) des$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
	w = des$get_w()
	des$add_all_subject_responses(rbinom(n, 1, plogis(-0.2 + 0.5 * w + 0.5 * X$x1)))
	des
}

kk_clogit_summary = function(cls, des, model_formula = NULL) {
	inf = cls$new(des, model_formula = model_formula, verbose = FALSE)
	c(
		est = as.numeric(inf$compute_estimate()),
		se = inf$.__enclos_env__$private$get_standard_error(),
		p_lr = suppressWarnings(edi_result_strip(inf$compute_pval(procedure = "lik_ratio"))),
		p_score = suppressWarnings(edi_result_strip(inf$compute_pval(procedure = "score")))
	)
}

test_that("the GLMM OneLik class gives InferenceIncidKKCondLogitOneLik's estimate, SE and LR / score p-values", {
	fixtures = list(
		kk14_n50 = list(des = make_kk_incidence_design(DesignSeqOneByOneKK14, 50L, 152L), formula = NULL),
		kk14_n50_no_covariates = list(des = make_kk_incidence_design(DesignSeqOneByOneKK14, 50L, 251L), formula = ~ 1),
		kk14_n200 = list(des = make_kk_incidence_design(DesignSeqOneByOneKK14, 200L, 302L), formula = NULL),
		kk21_n200 = list(des = make_kk_incidence_design(DesignSeqOneByOneKK21, 200L, 402L), formula = NULL)
	)
	for (nm in names(fixtures)) {
		f = fixtures[[nm]]
		a = kk_clogit_summary(InferenceIncidKKCondLogitGLMMOneLik, f$des, f$formula)
		b = kk_clogit_summary(InferenceIncidKKCondLogitOneLik, f$des, f$formula)
		expect_true(all(is.finite(a)), info = nm)
		# Both use L-BFGS by default, which stops on a relative decrease of the objective; the GLMM
		# class finishes with Newton steps, InferenceIncidKKCondLogitOneLik does not, so they agree
		# to L-BFGS's precision (about 1e-5), not to machine precision.
		expect_equal(a, b, tolerance = 1e-4, info = nm)
	}
})

test_that("optimization_alg reaches the native kernel in the point fit, null refits and weighted refits", {
	des = make_kk_incidence_design(DesignSeqOneByOneKK14, 60L, 77L)
	seen = character()
	real_unweighted = EDI:::fast_logistic_regression_cpp
	real_weighted = EDI:::fast_logistic_regression_weighted_cpp
	local_mocked_bindings(
		fast_logistic_regression_cpp = function(..., optimization_alg = "irls") {
			seen <<- c(seen, paste0("unweighted:", optimization_alg))
			real_unweighted(..., optimization_alg = optimization_alg)
		},
		fast_logistic_regression_weighted_cpp = function(..., optimization_alg = "irls") {
			seen <<- c(seen, paste0("weighted:", optimization_alg))
			real_weighted(..., optimization_alg = optimization_alg)
		},
		.package = "EDI"
	)
	for (alg in c("lbfgs", "newton_raphson")) {
		seen = character()
		inf = InferenceIncidKKCondLogitGLMMOneLik$new(des, verbose = FALSE, optimization_alg = alg)
		expect_true(is.finite(inf$compute_estimate()), info = alg)
		expect_true(is.finite(suppressWarnings(edi_result_strip(inf$compute_pval(procedure = "lik_ratio")))), info = alg)
		set.seed(1)
		suppressWarnings(inf$compute_ci(procedure = edi_bootstrap(weights = "bayesian", B = 20),
			control = edi_control(show_progress = FALSE)))
		expect_true(length(seen) >= 3L, info = alg)
		expect_setequal(unique(seen), paste0(c("unweighted:", "weighted:"), alg))
	}
})
