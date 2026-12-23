library(testthat)
library(EDI)

# v1.0.7-TODO-51: fast_weibull_regression_cpp hit maxit = 100 (lbfgs and newton) on unscaled
# survival::colon covariates. The kernel now standardizes badly scaled columns internally and maps
# the result back (make_weibull_column_scaling(), v1.0.6-TODO-112). Right-censored and
# interval-censored fits on the raw, x1000 and +1e5 age variants match survreg.

colon_fixture <- function() {
	skip_if_not_installed("survival")
	d <- subset(survival::colon, etype == 2 & rx %in% c("Obs", "Lev+5FU"))
	d <- d[stats::complete.cases(d), ]
	X <- cbind(1, as.numeric(d$rx == "Lev+5FU"), d$age, d$sex, d$obstruct, d$perfor, d$adhere, d$nodes, d$differ, d$extent, d$surg)
	list(d = d, X = X)
}

test_that("right-censored unscaled colon fits converge and match survreg (raw, age x 1000, age + 1e5)", {
	f <- colon_fixture()
	for (v in list(f$X, { Z <- f$X; Z[, 3] <- Z[, 3] * 1000; Z }, { Z <- f$X; Z[, 3] <- Z[, 3] + 1e5; Z })) {
		rf <- survival::survreg(survival::Surv(f$d$time, f$d$status) ~ v[, -1], dist = "weibull")
		for (alg in c("lbfgs", "newton")) {
			r <- EDI:::fast_weibull_regression_cpp(v, f$d$time, f$d$status, optimization_alg = alg)
			expect_true(r$converged, info = alg)
			expect_lt(r$num_iter, 100)
			expect_equal(unname(r$params[1:11]), unname(coef(rf)), tolerance = 1e-6, info = alg)
			expect_equal(r$params[12], log(rf$scale), tolerance = 1e-6, info = alg)
		}
	}
})

test_that("interval-censored unscaled colon fits converge and match survreg interval2", {
	f <- colon_fixture()
	d <- f$d
	set.seed(3)
	n <- nrow(d)
	typ <- ifelse(d$status == 0, "R", sample(c("E", "I", "L"), n, TRUE, prob = c(0.5, 0.4, 0.1)))
	y <- ifelse(typ == "E", d$time, NA)
	yL <- ifelse(typ == "R", d$time, ifelse(typ == "I", 0.8 * d$time, ifelse(typ == "L", 0, NA)))
	yR <- ifelse(typ == "R", Inf, ifelse(typ == "I", 1.2 * d$time, ifelse(typ == "L", d$time, NA)))
	lo <- ifelse(typ == "E", d$time, ifelse(typ == "L", NA, yL))
	hi <- ifelse(typ == "E", d$time, ifelse(typ == "R", NA, yR))
	for (shift in c(0, 1e5)) {
		Z <- f$X
		Z[, 3] <- Z[, 3] + shift
		rf <- survival::survreg(survival::Surv(lo, hi, type = "interval2") ~ Z[, -1], dist = "weibull")
		r <- EDI:::fast_weibull_regression_general_cpp(Z, y, yL, yR)
		expect_true(r$converged)
		expect_equal(unname(r$params[1:11]), unname(coef(rf)), tolerance = 1e-6)
		expect_equal(r$loglik, rf$loglik[2], tolerance = 1e-8)
	}
})
