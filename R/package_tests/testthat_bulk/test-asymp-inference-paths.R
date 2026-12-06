library(testthat)
library(EDI)

# Helper to run all 4 asymp paths for a given inference object
test_all_asymp_paths <- function(inf, label = "") {
	supported <- inf$get_supported_testing_types()
	
	for (tt in c("wald", "score", "gradient", "lik_ratio")) {
		if (tt %in% supported) {
			test_that(sprintf("%s: %s paths work", label, tt), {
				
				# Test p-value
				pval <- inf$compute_pval(delta = 0, procedure = tt)
				expect_true(is.numeric(pval))
				expect_true(is.na(pval) || (pval >= 0 && pval <= 1))

				# Test CI
				ci <- inf$compute_ci(alpha = 0.05, procedure = tt)
				expect_true(is.numeric(ci))
				expect_length(ci, 2)
				expect_true(!all(is.finite(ci)) || (ci[1] <= ci[2]))
			})
		}
	}
}

test_that("Logistic Asymp paths", {
	set.seed(1)
	n <- 100
	X <- data.frame(x1 = rnorm(n))
	y <- rbinom(n, 1, plogis(0.5 + X$x1))
	des <- DesignFixedBernoulli$new(n = n, response_type = "incidence", verbose = FALSE)
	des$add_all_subjects_to_experiment(X)
	des$assign_w_to_all_subjects()
	des$assign_w_to_all_subjects()
	des$add_all_subject_responses(y)
	
	inf <- InferenceIncidLogRegr$new(des)
	test_all_asymp_paths(inf, "Logistic")
})

test_that("Poisson Asymp paths", {
	set.seed(2)
	n <- 100
	X <- data.frame(x1 = rnorm(n))
	y <- rpois(n, exp(0.5 + X$x1))
	des <- DesignFixedBernoulli$new(n = n, response_type = "count", verbose = FALSE)
	des$add_all_subjects_to_experiment(X)
	des$assign_w_to_all_subjects()
	des$add_all_subject_responses(y)
	
	inf <- InferenceCountPoisson$new(des)
	test_all_asymp_paths(inf, "Poisson")
})

test_that("NegBin Asymp paths", {
	set.seed(3)
	n <- 100
	X <- data.frame(x1 = rnorm(n))
	y <- rnbinom(n, size = 2, mu = exp(0.5 + X$x1))
	des <- DesignFixedBernoulli$new(n = n, response_type = "count", verbose = FALSE)
	des$add_all_subjects_to_experiment(X)
	des$assign_w_to_all_subjects()
	des$add_all_subject_responses(y)
	
	inf <- InferenceCountNegBin$new(des)
	test_all_asymp_paths(inf, "NegBin")
})

test_that("Cox Asymp paths", {
	skip_if_not_installed("survival")
	set.seed(4)
	n <- 100
	X <- data.frame(x1 = rnorm(n))
	y <- rexp(n, 0.1 * exp(X$x1))
	dead <- rbinom(n, 1, 0.8)
	des <- DesignFixedBernoulli$new(n = n, response_type = "survival", verbose = FALSE)
	des$add_all_subjects_to_experiment(X)
	des$assign_w_to_all_subjects()
	# (y, dead) positional convention was removed in the y/y_L/y_R migration
	# (interval_censored_survival_response.md TODO-15).
	y_exact <- ifelse(dead == 1, y, NA_real_)
	y_L <- ifelse(dead == 1, NA_real_, y)
	y_R <- ifelse(dead == 1, NA_real_, Inf)
	des$add_all_subject_responses(y_exact, y_L, y_R)

	inf <- InferenceSurvivalCoxPHRegr$new(des)
	test_all_asymp_paths(inf, "Cox")
})

test_that("Ordinal Asymp paths", {
	set.seed(5)
	n <- 150
	X <- data.frame(x1 = rnorm(n))
	y_cont <- 0.5 * X$x1 + rnorm(n)
	y <- as.numeric(cut(y_cont, breaks = c(-Inf, -0.5, 0.5, Inf), labels = FALSE))
	des <- DesignFixedBernoulli$new(n = n, response_type = "ordinal", verbose = FALSE)
	des$add_all_subjects_to_experiment(X)
	des$assign_w_to_all_subjects()
	des$add_all_subject_responses(y)
	
	inf <- InferenceOrdinalPropOddsRegr$new(des)
	test_all_asymp_paths(inf, "Ordinal")
})

test_that("Jonckheere-Terpstra asymptotic p-value matches clinfun normal approximation", {
	skip_if_not_installed("clinfun")
	set.seed(105)
	n <- 140
	X <- data.frame(x1 = rnorm(n))
	des <- DesignFixedBernoulli$new(n = n, response_type = "ordinal", verbose = FALSE)
	des$add_all_subjects_to_experiment(X)
	des$assign_w_to_all_subjects()
	y_latent <- 0.6 * des$get_w() + 0.35 * X$x1 + rnorm(n)
	y <- as.integer(cut(y_latent, breaks = c(-Inf, -0.8, -0.1, 0.5, Inf), labels = FALSE))
	des$add_all_subject_responses(y)

	inf <- InferenceOrdinalJonckheereTerpstraTest$new(des, verbose = FALSE)
	p_pkg <- edi_result_strip(inf$compute_pval(delta = 0, procedure = edi_wald()))
	p_ref <- suppressWarnings(clinfun::jonckheere.test(y, des$get_w(), alternative = "two.sided")$p.value)
	ci <- inf$compute_ci(alpha = 0.05, procedure = edi_wald())

	expect_true(is.finite(p_pkg))
	expect_equal(p_pkg, p_ref, tolerance = 1e-12)
	expect_length(ci, 2L)
	expect_true(all(is.finite(ci)))
	expect_true(ci[1] <= inf$compute_estimate())
	expect_true(inf$compute_estimate() <= ci[2])
})

test_that("Beta Asymp paths", {
	set.seed(6)
	n <- 100
	X <- data.frame(x1 = rnorm(n))
	mu <- plogis(0.5 + X$x1)
	phi <- 10
	y <- rbeta(n, mu * phi, (1 - mu) * phi)
	y <- pmax(pmin(y, 1 - 1e-6), 1e-6)
	des <- DesignFixedBernoulli$new(n = n, response_type = "proportion", verbose = FALSE)
	des$add_all_subjects_to_experiment(X)
	des$assign_w_to_all_subjects()
	des$add_all_subject_responses(y)
	
	inf <- InferencePropBetaRegr$new(des)
	test_all_asymp_paths(inf, "Beta")
})

test_that("Ordinal (additional) Asymp paths", {
	set.seed(7)
	n <- 150
	X <- data.frame(x1 = rnorm(n))
	y_cont <- 0.5 * X$x1 + rnorm(n)
	y <- as.numeric(cut(y_cont, breaks = c(-Inf, -0.5, 0.5, Inf), labels = FALSE))
	des <- DesignFixedBernoulli$new(n = n, response_type = "ordinal", verbose = FALSE)
	des$add_all_subjects_to_experiment(X)
	des$assign_w_to_all_subjects()
	des$add_all_subject_responses(y)
	
	for (cls in list(InferenceOrdinalCloglogRegr, InferenceOrdinalOrderedProbitRegr, InferenceOrdinalCauchitRegr)) {
		inf <- cls$new(des)
		test_all_asymp_paths(inf, cls$classname)
	}
})

test_that("KK Design Asymp paths", {
	set.seed(8)
	n <- 60
	X <- data.frame(x1 = rnorm(n))
	y_cont <- 0.5 * X$x1 + rnorm(n)
	
	des <- DesignSeqOneByOneKK14$new(n = n, response_type = "continuous", verbose = FALSE)
	for (i in seq_len(n)) {
		w_i <- des$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
		y_i <- 0.5 * w_i + y_cont[i]
		des$add_one_subject_response(i, y_i)
	}
	
	inf <- InferenceContinKKOLSOneLik$new(des)
	test_all_asymp_paths(inf, "KK OLS OneLik")
})

test_that("KK Bai-adjusted inference only advertises Wald support", {
	set.seed(108)
	n <- 40
	des <- DesignSeqOneByOneKK14$new(n = n, response_type = "continuous", verbose = FALSE)
	for (i in seq_len(n)) {
		x_row <- data.frame(x1 = rnorm(1), x2 = rnorm(1))
		w_i <- des$add_one_subject_to_experiment_and_assign(x_row)
		y_i <- 0.4 * w_i + 0.2 * x_row$x1 + rnorm(1)
		des$add_one_subject_response(i, y_i)
	}

	inf <- InferenceBaiAdjustedTKK21$new(des, verbose = FALSE)
	expect_identical(inf$get_supported_testing_types(), "wald")
	expect_true(is.finite(inf$compute_pval(procedure = edi_wald())))
	expect_error(
		inf$set_testing_type("score"),
		"does not support testing_type"
	)
})

test_that("KK Design continuous GLMM Asymp paths", {
	set.seed(10)
	n <- 60
	X <- data.frame(x1 = rnorm(n))
	
	des <- DesignSeqOneByOneKK14$new(n = n, response_type = "continuous", verbose = FALSE)
	for (i in seq_len(n)) {
		w_i <- des$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
		y_i <- 0.5 * w_i + 0.25 * X$x1[i] + rnorm(1)
		des$add_one_subject_response(i, y_i)
	}
	
	inf <- InferenceContinKKGLMM$new(des)
	test_all_asymp_paths(inf, "KK Continuous GLMM")
})

test_that("KK Design count GLMM Asymp paths", {
	set.seed(11)
	n <- 80
	X <- data.frame(x1 = rnorm(n))
	
	des <- DesignSeqOneByOneKK14$new(n = n, response_type = "count", verbose = FALSE)
	for (i in seq_len(n)) {
		w_i <- des$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
		mu_i <- exp(0.25 + 0.35 * w_i + 0.2 * X$x1[i])
		y_i <- rpois(1, mu_i)
		des$add_one_subject_response(i, y_i)
	}
	
	inf <- InferenceCountKKGLMM$new(des)
	test_all_asymp_paths(inf, "KK Count GLMM")
})

test_that("KK Design Incidence Asymp paths", {
	set.seed(9)
	n <- 100
	X <- data.frame(x1 = rnorm(n))
	
	des <- DesignSeqOneByOneKK14$new(n = n, response_type = "incidence", verbose = FALSE)
	for (i in seq_len(n)) {
		w_i <- des$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
		p_i <- plogis(0.5 * w_i + 0.5 * X$x1[i])
		y_i <- rbinom(1, 1, p_i)
		des$add_one_subject_response(i, y_i)
	}
	
	inf <- InferenceIncidKKCondLogitOneLik$new(des)
	test_all_asymp_paths(inf, "KK CondLogit OneLik")
})

# docs-claims audit, finding docs-claims-dc3c2bc0e: InferenceIncidKKCondLogitOneLik offers gradient
# inference alongside Wald/score/LR. The gradient p-value must be finite, differ from Wald, and equal a
# hand-computed gradient statistic U_T(restricted fit) * beta_hat_T on the class's stacked
# conditional-logit + reservoir-logistic design (refit with stats::glm.fit).
test_that("KK CondLogit OneLik gradient p-value matches a hand-computed gradient statistic", {
	set.seed(31)
	n <- 80
	des <- DesignSeqOneByOneKK14$new(n = n, response_type = "incidence", verbose = FALSE)
	X <- data.frame(x1 = rnorm(n), x2 = rnorm(n))
	for (i in seq_len(n)) des$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
	w <- des$get_w()
	des$add_all_subject_responses(rbinom(n, 1, plogis(-0.2 + 0.7 * w + 0.5 * X$x1)))
	inf <- InferenceIncidKKCondLogitOneLik$new(des, verbose = FALSE)
	expect_true("gradient" %in% inf$get_supported_testing_types())
	est <- inf$compute_estimate()
	p_wald <- edi_result_strip(inf$compute_pval(procedure = edi_wald()))
	inf$set_testing_type("gradient")
	p_grad <- edi_result_strip(inf$compute_pval(procedure = edi_asymp(test = "gradient")))
	expect_true(is.finite(p_grad))
	expect_false(isTRUE(all.equal(p_grad, p_wald)))

	p <- inf$.__enclos_env__$private
	d <- EDI:::conditional_logit_prepare_combined_design(p, p$cached_values$KKstats)
	j <- d$j_beta_T
	ctrl <- glm.control(epsilon = 1e-14, maxit = 100)
	g0 <- glm.fit(d$X[, -j, drop = FALSE], d$y, family = binomial(), control = ctrl)
	p0 <- plogis(drop(d$X[, -j, drop = FALSE] %*% g0$coefficients))
	U_T <- sum(d$X[, j] * (d$y - p0))
	G <- U_T * est
	expect_equal(p_grad, pchisq(G, df = 1, lower.tail = FALSE), tolerance = 1e-4)
})
