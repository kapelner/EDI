test_that("modified Poisson inference uses the Bernoulli robust sandwich variance", {
	set.seed(20261007L)
	n <- 80L
	w <- rep(c(0L, 1L), n / 2L)
	x <- seq(-1, 1, length.out = n)
	y <- stats::rbinom(n, 1, stats::plogis(-0.7 + 0.35 * w + 0.25 * x))

	des <- DesignFixedBernoulli$new(n = n, response_type = "incidence", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x = x))
	des$overwrite_all_subject_assignments(w)
	des$add_all_subject_responses(y)
	inf <- InferenceIncidModifiedPoisson$new(des, model_formula = ~ x, verbose = FALSE)

	expect_true(is.finite(inf$compute_estimate(estimate_only = FALSE)))
	priv <- inf$.__enclos_env__$private
	mod <- priv$cached_mod
	X <- cbind(`(Intercept)` = 1, treatment = w, x = x)
	bread <- solve(mod$fisher_information)
	resid <- y - as.numeric(mod$mu)
	expected <- (bread %*% crossprod(X * resid) %*% bread)[2L, 2L]

	expect_equal(mod$ssq_b_j, expected, tolerance = 1e-12)
	expect_equal(mod$ssq_b_2, expected, tolerance = 1e-12)
	expect_equal(priv$cached_values$s_beta_hat_T^2, expected, tolerance = 1e-12)
	expect_gt(abs(expected - bread[2L, 2L]), 1e-8)
})

test_that("zero treated events make modified Poisson and KK conditional-logit Wald inference unavailable", {
	set.seed(2026)
	n = 150L
	x = data.frame(age = round(rnorm(n, 45, 12)), female = rbinom(n, 1, 0.5))
	for (matched in c(FALSE, TRUE)) {
		des = if (matched) DesignFixedBinaryMatch$new(n = n, response_type = "incidence", seed = 5) else
			DesignFixediBCRD$new(n = n, response_type = "incidence", prob_T = 0.5, seed = 1)
		des$add_all_subjects_to_experiment(x)
		des$assign_w_to_all_subjects()
		w = des$get_w()
		set.seed(12)
		y = rbinom(n, 1, plogis(-1.3 - 1.2 * w + 0.04 * (x$age - 45)))
		y[w == 1] = 0L
		des$add_all_subject_responses(y)
		classes = if (matched) list(InferenceIncidKKModifiedPoisson, InferenceIncidKKCondLogitIVWC) else
			list(InferenceIncidModifiedPoisson)
		for (gen in classes) {
			inf = gen$new(des, model_formula = ~1)
			warnings = character()
			withCallingHandlers({
				expect_true(is.finite(inf$compute_estimate()))
				expect_true(all(is.na(inf$compute_ci(procedure = edi_wald()))))
				expect_true(is.na(inf$compute_pval(procedure = edi_wald())))
			}, warning = function(w) {
				warnings <<- c(warnings, class(w)[1L])
				invokeRestart("muffleWarning")
			})
			expect_equal(sum(warnings == "edi_logistic_separation_warning"), 1L)
		}
	}
})
