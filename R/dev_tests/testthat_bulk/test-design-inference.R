# edi_wald(se = "class_default") pins the class's own Wald SE here: since hc_sandwich_standard_errors_all_classes.md TODO-10 the default
# edi_wald() is the ruled robust type (HC2 / CR2) on the tier-1 / tier-2 classes (DECISION-v1.1.0-TODO-294).
test_that("Inference works for continuous", {
	n <- 10
	des <- DesignSeqOneByOneBernoulli$new(n = n, response_type = "continuous", verbose = FALSE)
	set.seed(1)
	for (i in 1:n) {
	des$add_one_subject_to_experiment_and_assign(data.frame(x = rnorm(1)))
	}
	add_all_subject_responses_seq(des, rnorm(n))

	# Simple Mean Diff
	inf <- InferenceAllSimpleAverageDiff$new(des, verbose = FALSE)
	est <- inf$compute_estimate()
	expect_true(is.numeric(est))

	# OLS
	inf_ols <- InferenceContinOLS$new(des, verbose = FALSE)
	est_ols <- inf_ols$compute_estimate()
	expect_true(is.numeric(est_ols))
})

test_that("Inference works for incidence", {
	n <- 30
	des <- DesignSeqOneByOneBernoulli$new(n = n, response_type = "incidence", verbose = FALSE)
	set.seed(1)
	for (i in 1:n) {
	des$add_one_subject_to_experiment_and_assign(data.frame(x = rnorm(1)))
	}
	add_all_subject_responses_seq(des, rbinom(n, 1, 0.5))

	inf <- InferenceIncidLogRegr$new(des, verbose = FALSE)
	est <- inf$compute_estimate()
	expect_true(is.numeric(est))
})

test_that("Simple incidence proportion difference uses pooled-variance t inference", {
	des <- DesignFixedTestFixture$new(n = 10, response_type = "incidence", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x = 1:10))
	des$overwrite_all_subject_assignments(c(1, 1, 1, 1, 1, 0, 0, 0, 0, 0))
	des$add_all_subject_responses(c(1, 1, 0, 1, 0, 0, 1, 0, 0, 0))

	inf <- InferenceAllSimpleMeanDiffPooledVar$new(des, verbose = FALSE)
	est <- inf$compute_estimate()
	ci <- edi_result_strip(inf$compute_ci(alpha = 0.05, procedure = edi_wald(se = "class_default")))
	pval <- edi_result_strip(inf$compute_pval(procedure = edi_wald(se = "class_default")))

	y_t <- c(1, 1, 0, 1, 0)
	y_c <- c(0, 1, 0, 0, 0)
	p_t <- mean(y_t)
	p_c <- mean(y_c)
	s2_t <- stats::var(y_t)
	s2_c <- stats::var(y_c)
	df <- length(y_t) + length(y_c) - 2
	s2_pooled <- ((length(y_t) - 1) * s2_t + (length(y_c) - 1) * s2_c) / df
	se <- sqrt(s2_pooled * (1 / length(y_t) + 1 / length(y_c)))
	crit <- stats::qt(0.975, df = df)
	expected_est <- p_t - p_c
	expected_ci <- c(expected_est - crit * se, expected_est + crit * se)
	expected_pval <- 2 * stats::pt(-abs(expected_est / se), df = df)

	expect_equal(est, expected_est, tolerance = 1e-12)
	expect_equal(unname(ci), expected_ci, tolerance = 1e-12)
	expect_equal(pval, expected_pval, tolerance = 1e-12)

	# Test with continuous
	des_cont <- DesignSeqOneByOneBernoulli$new(n = 10, response_type = "continuous", verbose = FALSE)
	set.seed(1)
	for (i in 1:10) {
		des_cont$add_one_subject_to_experiment_and_assign(data.frame(x = i))
	}
	y_cont = rnorm(10)
	add_all_subject_responses_seq(des_cont, y_cont)
	
	inf_cont <- InferenceAllSimpleMeanDiffPooledVar$new(des_cont, verbose = FALSE)
	est_cont <- inf_cont$compute_estimate()
	expect_true(is.numeric(est_cont))
	expect_true(is.finite(inf_cont$compute_pval(procedure = edi_wald(se = "class_default"))))
})

test_that("Simple mean difference pooled-variance inference matches pooled t.test", {
	des <- DesignFixedTestFixture$new(n = 9, response_type = "continuous", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x = 1:9))
	w <- c(1, 1, 1, 1, 0, 0, 0, 0, 0)
	y <- c(2.2, 2.6, 1.8, 3.1, 0.9, 1.0, 1.4, 0.8, 1.2)
	des$overwrite_all_subject_assignments(w)
	des$add_all_subject_responses(y)

	inf <- InferenceAllSimpleMeanDiffPooledVar$new(des, verbose = FALSE)
	tt <- stats::t.test(y[w == 1], y[w == 0], var.equal = TRUE)

	expect_equal(edi_result_strip(inf$compute_pval(procedure = edi_wald(se = "class_default"))), tt$p.value, tolerance = 1e-12)
	expect_equal(as.numeric(inf$compute_ci(procedure = edi_wald(se = "class_default"))), as.numeric(tt$conf.int), tolerance = 1e-12)
})

test_that("CMH inference is gated to blocked incidence designs", {
	des <- DesignFixedBlocking$new(
		strata_cols = "stratum",
		n = 8,
		response_type = "incidence",
		verbose = FALSE
	)
	des$add_all_subjects_to_experiment(data.frame(stratum = c("A", "A", "A", "A", "B", "B", "B", "B")))
	des$overwrite_all_subject_assignments(c(1, 0, 1, 0, 1, 0, 1, 0))
	des$add_all_subject_responses(c(1, 0, 1, 0, 1, 1, 0, 0))

	inf <- InferenceIncidCMH$new(des, verbose = FALSE)
	est <- inf$compute_estimate()
	ci <- edi_result_strip(inf$compute_ci(procedure = edi_wald(se = "class_default")))
	pval <- inf$compute_pval(procedure = edi_wald(se = "class_default"))

	y <- c(1, 0, 1, 0, 1, 1, 0, 0)
	w <- c(1, 0, 1, 0, 1, 0, 1, 0)
	m <- c(1, 1, 1, 1, 2, 2, 2, 2)
	expected_est <- mean(y[w == 1]) - mean(y[w == 0])
	var_cmh <- 0
	for (m_j in unique(m)) {
		i_m <- m == m_j
		y_m <- y[i_m]
		n_m <- sum(i_m)
		Sigma_m <- matrix(-1 / (n_m - 1), nrow = n_m, ncol = n_m)
		diag(Sigma_m) <- 1
		var_cmh <- var_cmh + as.numeric(t(y_m) %*% Sigma_m %*% y_m)
	}
	expected_ci <- c(-0.300151946059218, 1.300151946059218)
	expected_pval <- 0.2206713619198468

	expect_equal(est, expected_est, tolerance = 1e-12)
	expect_equal(unname(ci), expected_ci, tolerance = 1e-12)
	expect_equal(as.numeric(pval), expected_pval, tolerance = 1e-8)

	des_nonblock <- DesignSeqOneByOneBernoulli$new(n = 8, response_type = "incidence", verbose = FALSE)
	for (i in 1:8) {
		des_nonblock$add_one_subject_to_experiment_and_assign(data.frame(x = i))
	}
	add_all_subject_responses_seq(des_nonblock, c(1, 0, 1, 0, 1, 0, 1, 0))
	inf_nonblock <- InferenceIncidCMH$new(des_nonblock, verbose = FALSE)
	expect_true(is.finite(inf_nonblock$compute_estimate()))
})

test_that("CMH inference requires even treatment allocation", {
	des <- DesignFixedBlocking$new(
		strata_cols = "stratum",
		n = 8,
		response_type = "incidence",
		prob_T = 0.25,
		verbose = FALSE
	)
	des$add_all_subjects_to_experiment(data.frame(stratum = c("A", "A", "A", "A", "B", "B", "B", "B")))
	des$overwrite_all_subject_assignments(c(1, 0, 1, 0, 1, 0, 1, 0))
	des$add_all_subject_responses(c(1, 0, 1, 0, 1, 1, 0, 0))

	expect_error(
		InferenceIncidCMH$new(des, verbose = FALSE),
		"even treatment allocation"
	)
})

test_that("CMH inference requires equal block sizes", {
	des <- DesignFixedBlocking$new(
		strata_cols = "stratum",
		n = 8,
		response_type = "incidence",
		verbose = FALSE
	)
	des$add_all_subjects_to_experiment(data.frame(stratum = c(rep("A", 3), rep("B", 5))))
	des$overwrite_all_subject_assignments(c(1, 0, 1, 0, 1, 0, 1, 0))
	des$add_all_subject_responses(c(1, 0, 1, 0, 1, 1, 0, 0))

	expect_error(
		InferenceIncidCMH$new(des, verbose = FALSE),
		"requires equal block sizes"  # message reworded in v1.0.6-TODO-36
	)
})

test_that("CMH and Extended Robins standard errors match a fixed blocked simulation", {
	set.seed(20260405)
	expected <- matrix(
		c(
			0.3818813079129866, 0.3644344934278313,
			0.3535533905932738, 0.3061862178478972,
			0.2886751345948129, 0.3307189138830738,
			0.2500000000000000, 0.2651650429449553,
			0.3818813079129866, 0.3644344934278313
		),
		ncol = 2, byrow = TRUE,
		dimnames = list(
			NULL,
			c("cmh", "robins")
		)
	)

	ys <- replicate(5, rbinom(8, 1, 0.5), simplify = FALSE)
	se_pairs <- t(vapply(ys, function(y) {
		des <- DesignFixedBlocking$new(
			strata_cols = "stratum",
			n = 8,
			response_type = "incidence",
			verbose = FALSE
		)
		des$add_all_subjects_to_experiment(data.frame(stratum = c(rep("A", 4), rep("B", 4))))
		des$overwrite_all_subject_assignments(c(1, 0, 1, 0, 1, 0, 1, 0))
		des$add_all_subject_responses(y)

		inf_cmh <- InferenceIncidCMH$new(des, verbose = FALSE)
		inf_robins <- InferenceIncidExtendedRobins$new(des, verbose = FALSE)
		c(
			cmh = inf_cmh$.__enclos_env__$private$get_standard_error(),
			robins = inf_robins$.__enclos_env__$private$get_standard_error()
		)
	}, numeric(2)))

	expect_equal(se_pairs, expected, tolerance = 1e-12)
})

test_that("CMH get_standard_error block and non-block paths agree when D = 3 and R = n - 1", {
	# Mathematical basis: when y has exactly 3 ones (3 discordant pairs, rest all-zero),
	# E[(y^T w_r)^2] = 3 for BOTH paired and Bernoulli randomization, and with
	# se_est_num_vectors = n - 1 the formula reduces to 2/n * sqrt(3) = SE_block.
	set.seed(42)
	n <- 50L
	n_pairs <- n / 2L
	y <- c(1, 0, 1, 0, 1, 0, rep(0L, n - 6L))

	# block path: paired blocking design, 3 discordant + 22 concordant (0,0) pairs
	des_block <- DesignFixedBlocking$new(
		strata_cols = "s",
		n = n,
		B_target = n_pairs,
		response_type = "incidence",
		verbose = FALSE
	)
	des_block$add_all_subjects_to_experiment(
		data.frame(s = rep(as.character(seq_len(n_pairs)), each = 2L))
	)
	des_block$overwrite_all_subject_assignments(rep(c(1L, 0L), n_pairs))
	des_block$add_all_subject_responses(y)
	inf_block <- InferenceIncidCMH$new(des_block, verbose = FALSE)
	se_block <- inf_block$.__enclos_env__$private$get_standard_error()
	expect_equal(se_block, 2 / n * sqrt(3), tolerance = 1e-12)

	# non-block path: Bernoulli design, same y, se_est_num_vectors = n - 1
	des_nonblock <- DesignSeqOneByOneBernoulli$new(n = n, response_type = "incidence", verbose = FALSE)
	for (i in seq_len(n)) {
		des_nonblock$add_one_subject_to_experiment_and_assign(data.frame(x = i))
	}
	add_all_subject_responses_seq(des_nonblock, y)
	# Bernoulli randomization only guarantees balance in expectation, so the
	# realized allocation may be imbalanced; InferenceIncidCMH warns about
	# this by design (see inference_incidence_cmh.R). The tolerance below
	# already accounts for the resulting SE miscalibration, so suppress it.
	inf_nonblock <- suppressWarnings(
		InferenceIncidCMH$new(des_nonblock, se_est_num_vectors = n - 1L, verbose = FALSE)
	)
	se_nonblock <- inf_nonblock$.__enclos_env__$private$get_standard_error()
	expect_equal(se_block, se_nonblock, tolerance = 0.15)
})

test_that("CMH get_standard_error block and non-block paths agree for many D with n = 100", {
	# For n = 100, n_pairs = 50 pairs, y with exactly D ones (D discordant pairs),
	# SE_block = 2/100 * sqrt(D) exactly.
	# SE_nonblock with R = 4*(n-1)/(D+1) vectors satisfies E[SE_nonblock^2] = SE_block^2,
	# so both paths agree in expectation for each case below.
	n <- 100L
	n_pairs <- n / 2L
	cases <- list(
		list(D = 1L, R = 198L),
		list(D = 2L, R = 132L),
		list(D = 3L, R = 99L),
		list(D = 5L, R = 66L),
		list(D = 8L, R = 44L)
	)
	for (k in seq_along(cases)) {
		D <- cases[[k]]$D
		R <- cases[[k]]$R
		y <- c(rep(c(1L, 0L), D), rep(0L, n - 2L * D))

		# block path
		des_block <- DesignFixedBlocking$new(
			strata_cols = "s",
			n = n,
			B_target = n_pairs,
			response_type = "incidence",
			verbose = FALSE
		)
		des_block$add_all_subjects_to_experiment(
			data.frame(s = rep(as.character(seq_len(n_pairs)), each = 2L))
		)
		des_block$overwrite_all_subject_assignments(rep(c(1L, 0L), n_pairs))
		des_block$add_all_subject_responses(y)
		inf_block <- InferenceIncidCMH$new(des_block, verbose = FALSE)
		se_block <- inf_block$.__enclos_env__$private$get_standard_error()
		expect_equal(se_block, 2 / n * sqrt(D), tolerance = 1e-12,
			label = sprintf("block SE exact for D=%d", D))

		# non-block path
		set.seed(k * 7L)
		des_nonblock <- DesignSeqOneByOneBernoulli$new(n = n, response_type = "incidence", verbose = FALSE)
		for (i in seq_len(n)) {
			des_nonblock$add_one_subject_to_experiment_and_assign(data.frame(x = i))
		}
		add_all_subject_responses_seq(des_nonblock, y)
		# See the tolerance note above the first non-block InferenceIncidCMH
		# construction in this file: Bernoulli allocation imbalance triggers
		# an intentional warning already accounted for by this test's tolerance.
		inf_nonblock <- suppressWarnings(
			InferenceIncidCMH$new(des_nonblock, se_est_num_vectors = R, verbose = FALSE)
		)
		se_nonblock <- inf_nonblock$.__enclos_env__$private$get_standard_error()
		expect_equal(se_block, se_nonblock, tolerance = 0.25,
			label = sprintf("non-block SE ≈ block SE for D=%d, R=%d", D, R))
	}
})

test_that("CMH and Extended Robins confidence intervals use normal critical values", {
	des <- DesignFixedBlocking$new(
		strata_cols = "stratum",
		n = 8,
		response_type = "incidence",
		verbose = FALSE
	)
	des$add_all_subjects_to_experiment(data.frame(stratum = c(rep("A", 4), rep("B", 4))))
	des$overwrite_all_subject_assignments(c(1, 0, 1, 0, 1, 0, 1, 0))
	des$add_all_subject_responses(c(1, 0, 1, 0, 1, 1, 0, 0))

	for (inf in list(
		InferenceIncidCMH$new(des, verbose = FALSE),
		InferenceIncidExtendedRobins$new(des, verbose = FALSE)
	)) {
		est <- inf$compute_estimate()
		se <- inf$.__enclos_env__$private$get_standard_error()
		ci <- edi_result_strip(inf$compute_ci(alpha = 0.05, procedure = "auto"))
		expect_equal(unname(ci), est + c(-1, 1) * qnorm(0.975) * se, tolerance = 1e-12)
	}
})

test_that("Extended Robins standard error matches the blockwise formula", {
	des <- DesignFixedBlocking$new(
		strata_cols = "stratum",
		n = 8,
		response_type = "incidence",
		verbose = FALSE
	)
	des$add_all_subjects_to_experiment(data.frame(stratum = c(rep("A", 4), rep("B", 4))))
	des$overwrite_all_subject_assignments(c(1, 0, 1, 0, 1, 0, 1, 0))
	des$add_all_subject_responses(c(1, 0, 1, 0, 1, 1, 0, 0))

	inf <- InferenceIncidExtendedRobins$new(des, verbose = FALSE)
	se_cpp <- inf$.__enclos_env__$private$get_standard_error()

	m <- des$get_block_ids()
	B <- length(unique(m))
	n_B <- sum(m == 1L)
	n_B_over_two <- n_B / 2
	variance_tot <- 0
	for (b in 1:B) {
		y_b <- des$get_y()[m == b]
		w_b <- des$get_w()[m == b]
		p_hat_T_b <- sum(y_b[w_b == 1]) / n_B_over_two
		p_hat_C_b <- sum(y_b[w_b == 0]) / n_B_over_two
		m_1_b <- max(p_hat_T_b, p_hat_C_b)
		m_0_b <- min(p_hat_T_b, p_hat_C_b)
		variance_tot <- variance_tot +
			m_1_b * (1 - m_1_b) / n_B_over_two +
			m_0_b * (1 - m_0_b) / n_B_over_two +
			((2 * m_0_b - m_1_b) * (1 - m_1_b) - m_0_b * (1 - m_0_b)) / n_B
	}
	p_hat_T <- mean(des$get_y()[des$get_w() == 1])
	p_hat_C <- mean(des$get_y()[des$get_w() == 0])
	var_robbins_ext <- 1 / des$get_n() * (
		p_hat_T * (1 - p_hat_T) + p_hat_C * (1 - p_hat_C)
	)
	se_r <- sqrt(variance_tot / (B * B) + var_robbins_ext)

	expect_equal(se_cpp, se_r, tolerance = 1e-12)
})

# docs-claims audit, finding docs-claims-dc16c3b9a: on matched pairs (block size
# 2) the per-block term of the extended Robins variance is identically zero, so the
# SE is the pooled (Jensen) term alone.
test_that("Extended Robins SE on blocks of size 2 is the pooled term alone (per-block term is zero)", {
	for (seed in 1:3) {
		set.seed(seed)
		n <- 12L
		des <- DesignFixedBlocking$new(n = n, response_type = "incidence", m = rep(1:6, each = 2), verbose = FALSE)
		des$add_all_subjects_to_experiment(data.frame(x = rnorm(n)))
		des$assign_w_to_all_subjects()
		des$add_all_subject_responses(rbinom(n, 1, 0.5))
		inf <- InferenceIncidExtendedRobins$new(des, verbose = FALSE)
		se_cpp <- inf$.__enclos_env__$private$get_standard_error()

		m <- des$get_block_ids(); y <- des$get_y(); w <- des$get_w()
		per_block <- vapply(sort(unique(m)), function(b) {
			p_t <- sum(y[m == b & w == 1]) / 1
			p_c <- sum(y[m == b & w == 0]) / 1
			m1 <- max(p_t, p_c); m0 <- min(p_t, p_c)
			m1 * (1 - m1) + m0 * (1 - m0) + ((2 * m0 - m1) * (1 - m1) - m0 * (1 - m0)) / 2
		}, numeric(1))
		expect_identical(sum(abs(per_block)), 0, info = paste("seed", seed))
		p_hat_T <- mean(y[w == 1]); p_hat_C <- mean(y[w == 0])
		pooled <- sqrt((p_hat_T * (1 - p_hat_T) + p_hat_C * (1 - p_hat_C)) / n)
		expect_true(is.finite(se_cpp))
		expect_equal(se_cpp, pooled, tolerance = 1e-12, info = paste("seed", seed))
	}
})

test_that("G-computation risk-ratio intervals error when log-scale bounds overflow", {
	des <- DesignFixediBCRD$new(n = 4, response_type = "incidence", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x = 1:4))
	des$overwrite_all_subject_assignments(c(1, 0, 1, 0))
	des$add_all_subject_responses(c(1, 0, 1, 0))

	inf <- InferenceIncidGCompRiskRatio$new(des, verbose = FALSE)
	priv <- inf$.__enclos_env__$private
	priv$cached_values$rr <- 1
	priv$cached_values$s_beta_hat_T <- 1
	priv$cached_values$log_rr <- 1000
	priv$cached_values$se_log_rr <- 100
	priv$cached_values$gcomp_standardized_effects_inference_ready <- TRUE

	expect_error(
		inf$compute_ci(procedure = edi_wald(se = "class_default")),
		"could not compute a finite delta-method confidence interval"
	)
})

test_that("Inference works for count", {
	n <- 20
	des <- DesignSeqOneByOneBernoulli$new(n = n, response_type = "count", verbose = FALSE)
	set.seed(1)
	for (i in 1:n) {
	des$add_one_subject_to_experiment_and_assign(data.frame(x = rnorm(1)))
	}
	add_all_subject_responses_seq(des, rpois(n, 5))

	inf <- InferenceCountNegBin$new(des, verbose = FALSE)
	est <- inf$compute_estimate()
	expect_true(is.numeric(est))

	inf_robust_pois <- InferenceCountRobustPoisson$new(des, verbose = FALSE)
	est_robust_pois <- inf_robust_pois$compute_estimate()
	expect_true(is.numeric(est_robust_pois))

	inf_quasi_pois <- InferenceCountQuasiPoisson$new(des, verbose = FALSE)
	est_quasi_pois <- inf_quasi_pois$compute_estimate()
	expect_true(is.numeric(est_quasi_pois))

	if (requireNamespace("glmmTMB", quietly = TRUE)) {
		# rpois(n, 5) here has no zeros: the zero-inflated model refuses such
		# data (2026-11-04); fit it on a copy with zeros instead.
		expect_error(InferenceCountZeroInflatedNegBin$new(des, verbose = FALSE), "no zeros")
		des_zeros <- DesignSeqOneByOneBernoulli$new(n = n, response_type = "count", verbose = FALSE)
		set.seed(1)
		for (i in 1:n) {
		des_zeros$add_one_subject_to_experiment_and_assign(data.frame(x = rnorm(1)))
		}
		add_all_subject_responses_seq(des_zeros, replace(rpois(n, 5), c(2L, 7L, 13L), 0L))
		inf_zinb <- InferenceCountZeroInflatedNegBin$new(des_zeros, verbose = FALSE)
		est_zinb <- inf_zinb$compute_estimate()
		expect_true(is.numeric(est_zinb))
	}

	inf_hurdle_nb <- InferenceCountHurdleNegBin$new(des, verbose = FALSE)
	est_hurdle_nb <- inf_hurdle_nb$compute_estimate()
	expect_true(is.numeric(est_hurdle_nb))

	est_hurdle_nb_fast <- inf_hurdle_nb$compute_estimate(estimate_only = TRUE)
	expect_true(is.numeric(est_hurdle_nb_fast))
	expect_equal(est_hurdle_nb_fast, est_hurdle_nb, tolerance = 1e-8)
})

test_that("KK count combined-likelihood multi inference handles full-width covariates", {
	skip_if_not_installed("MASS")
	skip_if_not_installed("dplyr")

	set.seed(1)
	cars_subset <- MASS::Cars93 |>
		stats::na.omit() |>
		dplyr::slice_sample(n = 48, replace = TRUE) |>
		dplyr::select(-Make, -Model)
	X <- model.matrix(Price ~ 0 + ., data = cars_subset)
	X <- apply(X, 2, scale)
	X <- X / ncol(X)
	X <- as.data.frame(X)
	X <- dplyr::select(X, dplyr::where(~ !any(is.na(.))))
	y <- round(cars_subset$Price - min(cars_subset$Price))

	des <- DesignSeqOneByOneKK14$new(n = nrow(X), response_type = "count", verbose = FALSE)
	for (i in seq_len(nrow(X))) {
		w_i <- des$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
		y_i <- round(y[i] * exp(rnorm(1, mean = 0, sd = 0.1) * w_i))
		des$add_one_subject_response(i, y_i)
	}

	inf <- InferenceCountKKCondPoissonOneLik$new(des, verbose = FALSE)
	est <- inf$compute_estimate()

	expect_true(is.numeric(est))
	expect_length(est, 1L)
	expect_true(is.finite(est))
})

test_that("Inference works for proportion", {
	n <- 10
	des <- DesignSeqOneByOneBernoulli$new(n = n, response_type = "proportion", verbose = FALSE)
	set.seed(1)
	for (i in 1:n) {
	des$add_one_subject_to_experiment_and_assign(data.frame(x = rnorm(1)))
	}
	add_all_subject_responses_seq(des, runif(n))

	inf <- InferencePropBetaRegr$new(des, verbose = FALSE)
	est <- inf$compute_estimate()
	expect_true(is.numeric(est))
})

test_that("Inference works for survival", {
	n <- 20
	des <- DesignSeqOneByOneBernoulli$new(n = n, response_type = "survival")
	set.seed(1)
	for (i in 1:n) {
	des$add_one_subject_to_experiment_and_assign(data.frame(x = rnorm(1)))
	}
	add_all_subject_responses_seq(des, rexp(n), deads = rbinom(n, 1, 0.8))

	# KM Diff
	inf <- InferenceSurvivalKMDiff$new(des, verbose = FALSE)
	est <- inf$compute_estimate()
	expect_true(is.numeric(est))

	# Log-rank
	inf_logrank <- InferenceSurvivalLogRank$new(des, verbose = FALSE)
	est_logrank <- inf_logrank$compute_estimate()
	expect_true(is.numeric(est_logrank))

	# Cox PH
	inf_cox <- InferenceSurvivalCoxPHRegr$new(des, verbose = FALSE)
	est_cox <- inf_cox$compute_estimate()
	expect_true(is.numeric(est_cox))

	# Stratified Cox PH
	inf_strat_cox <- InferenceSurvivalStratCoxPHRegr$new(des, verbose = FALSE)
	est_strat_cox <- inf_strat_cox$compute_estimate()
	expect_true(is.numeric(est_strat_cox))
})

test_that("Inference works for ordinal partial proportional odds", {
	n <- 20
	des <- DesignSeqOneByOneBernoulli$new(n = n, response_type = "ordinal")
	set.seed(10)
	for (i in 1:n) {
		des$add_one_subject_to_experiment_and_assign(data.frame(x = rnorm(1)))
	}
	y_levels <- sample(1:4, n, replace = TRUE)
	add_all_subject_responses_seq(des, y_levels)

	inf_ppod <- InferenceOrdinalPartialProportionalOddsRegr$new(des, nonparallel = c("x"), verbose = FALSE)
	est_ppod <- inf_ppod$compute_estimate()
	expect_true(is.numeric(est_ppod))
	pval_ppod <- inf_ppod$compute_pval(procedure = edi_wald(se = "class_default"))
	expect_true(is.numeric(pval_ppod))
	expect_false(inherits(inf_ppod, "InferenceOrdinalPartialProportionalOddsAbstract"))
})

test_that("Inference works for incidence KK Newcombe IVWC", {
	n <- 20
	set.seed(1)
	x_dat <- data.frame(x1 = rnorm(n), x2 = rbinom(n, 1, 0.5))
	y <- rbinom(n, 1, 0.5)

	seq_des <- DesignSeqOneByOneKK14$new(n = n, response_type = "incidence", verbose = FALSE)
	for (i in 1:n) {
		seq_des$add_one_subject_to_experiment_and_assign(x_dat[i, , drop = FALSE])
	}
	add_all_subject_responses_seq(seq_des, y)

	inf <- InferenceIncidKKNewcombeRiskDiff$new(seq_des, verbose = FALSE)
	est <- inf$compute_estimate()
	expect_true(is.numeric(est))
	
	ci <- inf$compute_ci(procedure = edi_wald(se = "class_default"))
	expect_true(is.numeric(ci))
	expect_length(ci, 2)
	
	pval <- inf$compute_pval(procedure = edi_wald(se = "class_default"))
	expect_true(is.numeric(pval))
})

test_that("ordinal hardening drops QR-ranked covariates only when enabled", {
	build_cars93_ordinal_design <- function(design_ctor) {
		dat <- stats::na.omit(MASS::Cars93)
		y_num <- dat$Price
		qs <- stats::quantile(y_num, probs = c(0.25, 0.5, 0.75))
		y_ord <- as.integer(cut(y_num, breaks = c(-Inf, qs, Inf), labels = FALSE))
		x_dat <- subset(dat, select = -Price)
		for (j in seq_len(ncol(x_dat))) {
			if (is.numeric(x_dat[[j]])) {
				x_dat[[j]] <- ifelse(
					x_dat[[j]] <= stats::median(x_dat[[j]], na.rm = TRUE),
					"low",
					"high"
				)
			}
		}

		des <- design_ctor(n = nrow(x_dat), response_type = "ordinal", verbose = FALSE)
		for (i in seq_len(nrow(x_dat))) {
			des$add_one_subject_to_experiment_and_assign(x_dat[i, , drop = FALSE])
		}
		add_all_subject_responses_seq(des, y_ord)
		des
	}

	# KK14 assigns treatment at random per subject; unseeded, the raw (unhardened)
	# fit below lands on a different arbitrary point of the unidentified model on
	# every run.
	set.seed(20260921)
	kk_des <- build_cars93_ordinal_design(DesignSeqOneByOneKK14$new)

	adj_hardened <- InferenceOrdinalAdjCatLogitRegr$new(kk_des, verbose = FALSE, harden = TRUE)
	adj_raw <- InferenceOrdinalAdjCatLogitRegr$new(kk_des, verbose = FALSE, harden = FALSE)
	expect_true(is.finite(adj_hardened$compute_estimate()))
	expect_true(is.finite(adj_hardened$compute_pval(procedure = edi_wald(se = "class_default"))))
	expect_true(all(is.finite(adj_hardened$compute_ci(procedure = edi_wald(se = "class_default")))))
	# The unhardened fit keeps the QR-rank-deficient columns, so its coefficients are
	# not identified and whether its SE/p-value/CI come out finite is arbitrary. Only
	# assert that it runs and returns well-formed scalars; hardening is what
	# guarantees finiteness (asserted above).
	expect_true(is.numeric(adj_raw$compute_pval(procedure = edi_wald(se = "class_default"))) && length(adj_raw$compute_pval(procedure = edi_wald(se = "class_default"))) == 1L)
	expect_length(adj_raw$compute_ci(procedure = edi_wald(se = "class_default")), 2L)

	# InferenceOrdinalKKCondAdjCatLogitRegr derives all of its information from
	# within-stratum (matched-pair) discordance, so it needs a design that
	# guarantees every subject is actually paired. DesignSeqOneByOneKK14's
	# greedy sequential matching on this covariate set leaves most subjects
	# unmatched in the reservoir (each an uninformative singleton stratum),
	# starving the conditional likelihood regardless of hardening.
	# DesignFixedBinaryMatch instead solves an optimal non-bipartite matching
	# over all subjects at once, so with n even every subject is paired --
	# it still satisfies init_kk_passthrough()'s is_a_kk_matching_capable()
	# requirement, but with guaranteed full pairing instead of greedy-sequential
	# leftovers.
	dat <- stats::na.omit(MASS::Cars93)
	y_num <- dat$Price
	qs <- stats::quantile(y_num, probs = c(0.25, 0.5, 0.75))
	y_ord <- as.integer(cut(y_num, breaks = c(-Inf, qs, Inf), labels = FALSE))
	x_dat <- subset(dat, select = -Price)
	for (j in seq_len(ncol(x_dat))) {
		if (is.numeric(x_dat[[j]])) {
			x_dat[[j]] <- ifelse(
				x_dat[[j]] <= stats::median(x_dat[[j]], na.rm = TRUE),
				"low",
				"high"
			)
		}
	}
	n_bm <- nrow(x_dat)
	if (n_bm %% 2 == 1) {
		x_dat <- x_dat[-n_bm, , drop = FALSE]
		y_ord <- y_ord[-n_bm]
		n_bm <- n_bm - 1L
	}
	bm_des <- DesignFixedBinaryMatch$new(n = n_bm, response_type = "ordinal", verbose = FALSE)
	bm_des$add_all_subjects_to_experiment(x_dat)
	bm_des$assign_w_to_all_subjects()
	add_all_subject_responses_seq(bm_des, y_ord)

	kk_adj_hardened <- InferenceOrdinalKKCondAdjCatLogitRegr$new(bm_des, verbose = FALSE, harden = TRUE)
	kk_adj_raw <- InferenceOrdinalKKCondAdjCatLogitRegr$new(bm_des, verbose = FALSE, harden = FALSE)
	expect_true(is.finite(kk_adj_hardened$compute_estimate()))
	expect_true(is.finite(kk_adj_hardened$compute_pval(procedure = edi_wald(se = "class_default"))))
	expect_true(all(is.finite(kk_adj_hardened$compute_ci(procedure = edi_wald(se = "class_default")))))
	expect_false(is.finite(kk_adj_raw$compute_estimate()))
	expect_false(is.finite(kk_adj_raw$compute_pval(procedure = edi_wald(se = "class_default"))))
	expect_false(all(is.finite(kk_adj_raw$compute_ci(procedure = edi_wald(se = "class_default")))))
})

test_that("bootstrap is rejected (not hung/miscomputed) for sequential count designs still on the exclusion list", {
	# SPBR and KK21 remain on EDI_INFERENCE_DESIGN_EXCLUDED_CAPABILITIES's
	# nonparametric_bootstrap blocklist (unlike DesignSeqOneByOneBernoulli,
	# ungated once audited -- see inference_class_registry.R). This test used
	# to exercise approximate_bootstrap_distribution_beta_hat_T(debug = TRUE)'s
	# per-iteration record-keeping on these designs; that's no longer reachable,
	# so it now just pins the rejection itself.
	dat <- stats::na.omit(MASS::Cars93)
	x_dat <- as.data.frame(subset(dat, select = -Price))
	y_count <- as.integer(round(dat$Price))

	strata_cols_to_use <- names(x_dat)[1:min(2, ncol(x_dat))]
	x_spbr <- x_dat
	for (col in strata_cols_to_use) {
		if (is.numeric(x_spbr[[col]])) {
			med <- stats::median(x_spbr[[col]], na.rm = TRUE)
			x_spbr[[col]] <- factor(ifelse(x_spbr[[col]] <= med, "low", "high"))
		}
	}

	des_spbr <- DesignSeqOneByOneSPBR$new(
		strata_cols = strata_cols_to_use,
		block_size = 4,
		response_type = "count",
		n = nrow(x_spbr)
	)
	for (i in seq_len(nrow(x_spbr))) {
		des_spbr$add_one_subject_to_experiment_and_assign(x_spbr[i, , drop = FALSE])
	}
	add_all_subject_responses_seq(des_spbr, y_count)

	inf_spbr <- InferenceAllSimpleAverageDiff$new(des_spbr, verbose = FALSE)
	expect_false(unname(inf_spbr$supports("nonparametric_bootstrap")))
	expect_error(
		edi_test_removed_method(inf_spbr, "approximate_bootstrap_distribution_beta_hat_T")(B = 12, show_progress = FALSE, debug = TRUE),
		"This method is not supported"
	)

	des_kk21 <- DesignSeqOneByOneKK21$new(response_type = "count", n = nrow(x_dat))
	for (i in seq_len(nrow(x_dat))) {
		des_kk21$add_one_subject_to_experiment_and_assign(x_dat[i, , drop = FALSE])
	}
	add_all_subject_responses_seq(des_kk21, y_count)

	inf_kk21 <- InferenceCountNegBin$new(des_kk21, verbose = FALSE)
	expect_false(unname(inf_kk21$supports("nonparametric_bootstrap")))
	expect_error(
		edi_test_removed_method(inf_kk21, "approximate_bootstrap_distribution_beta_hat_T")(B = 8, show_progress = FALSE, debug = TRUE),
		"This method is not supported"
	)
})

test_that("bootstrap is rejected (not hung/miscomputed) for sequential proportion designs still on the exclusion list", {
	# PocockSimon and Urn remain on the nonparametric_bootstrap exclusion list
	# -- see the sibling test_that above for why this now pins rejection
	# rather than the old mutable-screening-state behavior.
	dat <- stats::na.omit(MASS::Cars93)
	x_dat <- as.data.frame(subset(dat, select = -Price))
	y_prop <- pmin(0.99, pmax(0.01, dat$Price / max(dat$Price)))

	strata_cols_to_use <- names(x_dat)[1:min(2, ncol(x_dat))]
	x_pocock <- x_dat
	for (col in strata_cols_to_use) {
		if (is.numeric(x_pocock[[col]])) {
			med <- stats::median(x_pocock[[col]], na.rm = TRUE)
			x_pocock[[col]] <- factor(ifelse(x_pocock[[col]] <= med, "low", "high"))
		}
	}

	des_pocock <- DesignSeqOneByOnePocockSimon$new(
		strata_cols = strata_cols_to_use,
		response_type = "proportion",
		n = nrow(x_pocock)
	)
	for (i in seq_len(nrow(x_pocock))) {
		des_pocock$add_one_subject_to_experiment_and_assign(x_pocock[i, , drop = FALSE])
	}
	add_all_subject_responses_seq(des_pocock, y_prop)

	inf_pocock <- InferencePropGCompMeanDiff$new(des_pocock, verbose = FALSE)
	expect_false(unname(inf_pocock$supports("nonparametric_bootstrap")))
	expect_error(
		edi_test_removed_method(inf_pocock, "approximate_bootstrap_distribution_beta_hat_T")(B = 20, show_progress = FALSE, debug = TRUE),
		"This method is not supported"
	)
	expect_error(
		inf_pocock$compute_ci(procedure = edi_bootstrap(B = 20), control = edi_control(show_progress = FALSE)),
		"This method is not supported"
	)

	des_urn <- DesignSeqOneByOneUrn$new(
		response_type = "proportion",
		n = nrow(x_dat)
	)
	for (i in seq_len(nrow(x_dat))) {
		des_urn$add_one_subject_to_experiment_and_assign(x_dat[i, , drop = FALSE])
	}
	add_all_subject_responses_seq(des_urn, y_prop)

	inf_urn <- InferencePropGCompMeanDiff$new(des_urn, verbose = FALSE)
	expect_false(unname(inf_urn$supports("nonparametric_bootstrap")))
	expect_error(
		edi_test_removed_method(inf_urn, "approximate_bootstrap_distribution_beta_hat_T")(B = 12, show_progress = FALSE, debug = TRUE),
		"This method is not supported"
	)
	expect_error(
		inf_urn$compute_ci(procedure = edi_bootstrap(B = 12), control = edi_control(show_progress = FALSE)),
		"This method is not supported"
	)
})
