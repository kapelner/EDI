# v1.0.7-TODO-281 / DECISION-v1.0.7-TODO-281a: the NegBin and hurdle NegBin (zero-truncated NB) likelihood kernels past
# theta = 1e4. The direct formulas subtract terms of order theta * log(theta); the kernels now use rearranged forms
# there, and every converged fit with a free theta past 1e4 is reported at the Poisson limit
# (dispersion_at_poisson_boundary = TRUE, log(theta) left out of the covariance). A fixed theta is never flagged.

# Log-density of the NB2 distribution, written as Poisson plus a correction in which nothing large cancels.
nb_log_density <- function(y, mu, theta) {
	sum_log1p <- vapply(y, function(k) if (k > 1) sum(log1p(seq_len(k - 1) / theta)) else 0, numeric(1))
	x <- mu / theta
	x_minus_log1p <- ifelse(x < 1e-4, x^2 / 2 - x^3 / 3 + x^4 / 4, x - log1p(x))
	dpois(y, mu, log = TRUE) + sum_log1p - y * log1p(x) + theta * x_minus_log1p
}
nb_log_p0 <- function(mu, theta) -theta * log1p(mu / theta)

# Free theta, no overdispersion: the dispersion MLE is the Poisson limit.
limit_data <- function(seed, n = 120L) {
	set.seed(seed)
	x <- rnorm(n)
	w <- rep(0:1, n / 2L)
	list(X = cbind(1, w, x), y = rbinom(n, 8L, plogis(-0.6 + 0.4 * x + 0.1 * w)))
}
ztp_nll <- function(X, y, wt = rep(1, length(y)), offset = 0) function(b) {
	eta <- drop(X %*% b) + offset
	-sum(wt * (y * eta - exp(eta) - lgamma(y + 1) - log(-expm1(-exp(eta)))))
}
ztp_fit <- function(...) stats::optim(c(1, 0, 0), ztp_nll(...), method = "BFGS", hessian = TRUE, control = list(reltol = 1e-15))

test_that("the log-likelihoods stay accurate from theta = 1e5 to 1e15", {
	mu <- c(0.05, 0.4, 1, 3, 8, 40, 300)
	X <- cbind(log(mu), 0)
	y <- c(0L, 1L, 2L, 5L, 7L, 45L, 290L)
	y_pos <- pmax(y, 1L)
	for (theta in 10^(5:15)) {
		held <- list(warm_start_params = c(1, 0, log(theta)), fixed_idx = c(1L, 3L), fixed_values = c(1, log(theta)), estimate_only = TRUE)
		nb <- do.call(EDI:::fast_neg_bin_cpp, c(list(X, y), held))
		expect_lt(abs(nb$logLik - sum(nb_log_density(y, mu, theta))), 1e-10)
		tr <- do.call(EDI:::fast_truncated_negbin_count_cpp, c(list(X, y_pos), held))
		expect_lt(abs(-tr$neg_ll - sum(nb_log_density(y_pos, mu, theta) - log(-expm1(nb_log_p0(mu, theta))))), 1e-10)
	}
})

test_that("score and information at large theta match their closed forms and join the ordinary formulas at theta = 1e4", {
	mu <- c(0.4, 3, 40)
	X <- cbind(log(mu))
	y <- c(1L, 5L, 38L)
	log_theta_score <- function(theta) {
		d1 <- vapply(y, function(k) -sum(seq_len(k - 1) / (theta + seq_len(k - 1))), numeric(1))
		d1[y < 2] <- 0
		x <- mu / theta
		sum(d1 + theta * ifelse(x < 1e-3, -x^2 / 2 + 2 * x^3 / 3 - 3 * x^4 / 4, x / (1 + x) - log1p(x)) + y * mu / (theta + mu))
	}
	for (theta in 10^c(5, 8, 12, 15)) {
		s <- EDI:::get_negbin_regression_score_cpp(X, y, c(1, log(theta)))
		expect_equal(s[1], sum(X[, 1] * theta * (y - mu) / (theta + mu)), tolerance = 1e-10)
		expect_equal(s[2] * theta, log_theta_score(theta) * theta, tolerance = 1e-7)
		E <- EDI:::get_negbin_regression_expected_hessian_cpp(X, y, c(1, log(theta)))
		# The information about log(theta) is about sum(mu^2) / (2 theta^2): positive, never rounding noise
		expect_equal(E[2, 2] * theta^2, sum(mu^2) / 2, tolerance = 10 * max(mu) / theta + 1e-6)
	}
	below <- c(1, log(1e4) - 1e-9)
	above <- c(1, log(1e4) + 1e-9)
	expect_equal(EDI:::get_negbin_regression_score_cpp(X, y, below), EDI:::get_negbin_regression_score_cpp(X, y, above), tolerance = 1e-6)
	expect_equal(EDI:::get_hurdle_negbin_count_score_cpp(X, y, below), EDI:::get_hurdle_negbin_count_score_cpp(X, y, above), tolerance = 1e-6)
})

test_that("every converged NegBin fit past theta = 1e4 is flagged, with the Poisson estimate and standard error", {
	for (seed in 1:8) for (alg in c("lbfgs", "newton_raphson")) {
		d <- limit_data(seed)
		fit <- EDI:::fast_neg_bin_with_var_cpp(d$X, d$y, smart_cold_start = TRUE, optimization_alg = alg)
		ref <- glm(d$y ~ d$X - 1, family = poisson(), control = list(epsilon = 1e-14))
		expect_true(fit$converged)
		expect_gt(fit$theta_hat, 1e4)
		expect_true(fit$dispersion_at_poisson_boundary)
		expect_equal(fit$b, unname(coef(ref)), tolerance = 1e-5)
		expect_equal(fit$logLik, as.numeric(logLik(ref)), tolerance = 1e-6)
		expect_equal(unname(fit$vcov[1:3, 1:3]), unname(vcov(ref)), tolerance = 1e-3)
		# log(theta) is not in the covariance
		expect_false(any(is.finite(fit$vcov[4, 1:3]) & fit$vcov[4, 1:3] != 0))
	}
})

test_that("weighted and null-restricted NegBin fits are flagged by the same rule", {
	d <- limit_data(3)
	wt <- rep(c(1, 2, 1, 0.5), length.out = length(d$y))
	weighted <- EDI:::fast_neg_bin_weighted_cpp(d$X, d$y, weights = wt)
	expect_true(weighted$converged)
	expect_true(weighted$dispersion_at_poisson_boundary)
	ref <- suppressWarnings(glm(d$y ~ d$X - 1, family = poisson(), weights = wt))
	expect_equal(weighted$b, unname(coef(ref)), tolerance = 1e-4)
	null <- EDI:::fast_neg_bin_cpp(d$X, d$y, fixed_idx = 2L, fixed_values = 0)
	expect_true(null$converged)
	expect_true(null$dispersion_at_poisson_boundary)
	expect_equal(null$b[-2], unname(coef(glm(d$y ~ d$X[, -2] - 1, family = poisson()))), tolerance = 1e-4)
})

test_that("every converged truncated NB fit past theta = 1e4 is flagged, weighted and restricted fits too", {
	for (seed in 1:8) {
		d <- limit_data(seed)
		pos <- d$y > 0
		X <- d$X[pos, ]
		y <- d$y[pos]
		ref <- ztp_fit(X, y)
		for (alg in c("lbfgs", "newton_raphson")) {
			fit <- EDI:::fast_truncated_negbin_count_cpp(X, y, optimization_alg = alg)
			expect_true(fit$converged)
			expect_true(fit$dispersion_at_poisson_boundary)
			expect_equal(fit$b, ref$par, tolerance = 1e-4)
			expect_equal(fit$neg_ll, ref$value, tolerance = 1e-6)
			hurdle <- EDI:::fast_hurdle_negbin_with_var_cpp(d$X, d$y, X_hurdle = d$X[, 1, drop = FALSE], j = 2L, optimization_alg = alg)
			expect_true(hurdle$converged)
			expect_true(hurdle$dispersion_at_poisson_boundary)
			expect_equal(hurdle$ssq_b_j, solve(ref$hessian)[2, 2], tolerance = 1e-3)
		}
		null <- EDI:::fast_truncated_negbin_count_cpp(X, y, fixed_idx = 2L, fixed_values = 0)
		expect_true(null$converged)
		expect_true(null$dispersion_at_poisson_boundary)
	}
})

test_that("a fixed theta and an ordinary theta are not flagged", {
	d <- limit_data(4)
	pos <- d$y > 0
	held <- list(fixed_idx = 4L, fixed_values = 14, warm_start_params = c(0.5, 0, 0, 14))
	nb <- do.call(EDI:::fast_neg_bin_cpp, c(list(d$X, d$y), held))
	tr <- do.call(EDI:::fast_truncated_negbin_count_cpp, c(list(d$X[pos, ], d$y[pos]), held))
	expect_true(nb$converged)
	expect_true(tr$converged)
	expect_false(nb$dispersion_at_poisson_boundary)
	expect_false(tr$dispersion_at_poisson_boundary)
	set.seed(9)
	y <- rnbinom(400L, mu = 4, size = 2)
	X <- cbind(1, rep(0:1, 200L))
	nb <- EDI:::fast_neg_bin_cpp(X, y)
	tr <- EDI:::fast_truncated_negbin_count_cpp(X[y > 0, ], y[y > 0])
	expect_true(nb$converged)
	expect_true(tr$converged)
	expect_false(nb$dispersion_at_poisson_boundary)
	expect_false(tr$dispersion_at_poisson_boundary)
})

test_that("the hurdle count part refits from its own Poisson-limit fit, and the class's likelihood tests stay available", {
	for (seed in c(2L, 8L, 10L)) {
		n <- 60L
		set.seed(seed * 1000L + n)
		x <- rnorm(n)
		w <- sample(rep(0:1, n / 2L))
		y <- rpois(n, exp(0.9 + 0.3 * w + 0.3 * x))
		y <- ifelse(runif(n) < 0.25, 0, y)
		X <- cbind(1, w, x)
		pos <- y > 0
		fit <- EDI:::fast_truncated_negbin_count_cpp(X[pos, ], y[pos])
		expect_true(fit$dispersion_at_poisson_boundary)
		refit <- EDI:::fast_truncated_negbin_count_cpp(X[pos, ], y[pos], warm_start_params = fit$params)
		expect_true(refit$converged)
		expect_equal(refit$neg_ll, fit$neg_ll, tolerance = 1e-8)
		des <- DesignFixedBernoulli$new(n = n, response_type = "count", verbose = FALSE)
		des$add_all_subjects_to_experiment(data.frame(x = x))
		des$overwrite_all_subject_assignments(w)
		des$add_all_subject_responses(y)
		inf <- InferenceCountHurdleNegBin$new(des, model_formula = ~ ., verbose = FALSE)
		for (test in c("score", "lik_ratio", "gradient")) {
			p <- as.numeric(suppressWarnings(inf$compute_pval(procedure = edi_asymp(test = test, variance = "model"))))
			expect_true(is.finite(p) && p > 0 && p < 1, info = paste(seed, test))
		}
	}
})

test_that("the hurdle expected information stays accurate at large theta", {
	# E[(score in eta)(score in log theta)'] over the zero-truncated distribution, summed directly
	mu <- 3
	X <- cbind(c(1, 1, 1, 1))
	y <- c(1L, 2L, 4L, 6L)
	for (theta in 10^c(5, 7, 8, 12)) {
		E <- EDI:::fast_truncated_negbin_count_cpp(cbind(X, c(0, 1, 0, 1)), y, warm_start_params = c(log(mu), 0, log(theta)),
			fixed_idx = c(1L, 3L), fixed_values = c(log(mu), log(theta)))
		m <- exp(log(mu) + c(0, 1) * E$params[2])
		info <- 0
		for (mu_k in m) {
			k <- 1:80
			prob <- exp(nb_log_density(k, mu_k, theta)) / -expm1(nb_log_p0(mu_k, theta))
			odds0 <- exp(nb_log_p0(mu_k, theta)) / -expm1(nb_log_p0(mu_k, theta))
			sum_j <- vapply(k, function(v) if (v > 1) sum(seq_len(v - 1) / (theta + seq_len(v - 1))) else 0, numeric(1))
			r <- mu_k / theta
			l1 <- theta * (-r^2 / 2 + 2 * r^3 / 3)
			score <- -sum_j + l1 * (1 + odds0) + k * mu_k / (theta + mu_k)
			info <- info + 2 * sum(prob * score^2)
		}
		expect_equal(E$expected_information[3, 3] * theta^2, info * theta^2, tolerance = 1e-5)
	}
})
