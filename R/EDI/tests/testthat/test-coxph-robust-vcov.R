library(testthat)
library(EDI)

test_that("clustered Cox robust covariance matches survival::coxph", {
	skip_if_not_installed("survival")
	set.seed(30)
	n <- 240L
	p <- 3L
	X <- matrix(rnorm(n * p), nrow = n, ncol = p)
	colnames(X) <- paste0("x", seq_len(p))
	beta <- c(0.35, -0.2, 0.1)
	y <- round(rexp(n, rate = 0.1 * exp(drop(X %*% beta))), digits = 1L)
	y[y == 0] <- 0.1
	dead <- rbinom(n, 1L, 0.8)
	cluster <- sample(rep(seq_len(60L), each = 4L))

	res_cpp <- fast_coxph_regression_cpp(X, y, dead, cluster = cluster)
	res_r <- survival::coxph(
		survival::Surv(y, dead) ~ x1 + x2 + x3 + survival::cluster(cluster),
		data = data.frame(y, dead, cluster, X),
		ties = "breslow",
		robust = TRUE
	)

	expect_equal(
		as.numeric(res_cpp$coefficients),
		as.numeric(stats::coef(res_r)),
		tolerance = 1e-7
	)
	expect_equal(
		unname(res_cpp$vcov),
		unname(stats::vcov(res_r)),
		tolerance = 1e-7
	)
})

test_that("a dominant early Cox event leaves stable clustered standard errors", {
	skip_if_not_installed("survival")
	set.seed(948)
	n <- 80L
	x <- rnorm(n)
	z <- rbinom(n, 1L, 0.5)
	failure <- rexp(n, rate = exp(0.7 * x - 0.25 * z))
	censor <- rexp(n, rate = 0.25)
	d <- data.frame(time = pmin(failure, censor), event = as.numeric(failure <= censor),
		x = x, z = z, id = rep(seq_len(n / 2L), each = 2L))
	fit_r <- function(data) survival::coxph(survival::Surv(time, event) ~ x + z,
		data = data, cluster = id, ties = "breslow")
	fit_cpp <- function(data) fast_coxph_regression_cpp(as.matrix(data[, c("x", "z")]),
		data$time, data$event, cluster = data$id)
	add_outlier <- function(value) rbind(d, data.frame(time = min(d$time) / 2,
		event = 1, x = value, z = 0, id = 33L))

	moderate <- add_outlier(40)
	moderate_cpp <- fit_cpp(moderate)
	expect_true(moderate_cpp$converged)
	expect_lt(max(abs(sqrt(diag(moderate_cpp$vcov)) - sqrt(diag(vcov(fit_r(moderate)))))), 1e-6)

	# The earliest event is overwhelmingly likely and contributes essentially
	# zero score and information. Use the outlier-free reference because
	# survival::coxph's robust residuals also lose precision at this imbalance.
	extreme_cpp <- fit_cpp(add_outlier(80))
	ref <- fit_r(d)
	expect_true(extreme_cpp$converged)
	expect_equal(unname(extreme_cpp$coefficients), unname(coef(ref)), tolerance = 1e-6)
	expect_equal(unname(extreme_cpp$vcov), unname(vcov(ref)), tolerance = 1e-6)
})
