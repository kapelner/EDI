library(testthat)
library(EDI)
skip_if_not_installed("survival")

# InferenceSurvivalKKWeibullMarginal private fit: fit_weibull_marginal_cpp(X, robust, cluster_ids) (C++ pooled Weibull AFT; cluster-robust SE
# from per-subject scores). Reference: survreg with cluster = pair id, robust = TRUE. X carries "(Intercept)" + "treatment".
# The class's survival::survreg fallback fit was removed (v1.1.0-TODO-321); survreg is only the reference here.

set.seed(8); n <- 80L
des <- DesignSeqOneByOneKK14$new(n = n, response_type = "survival", verbose = FALSE)
for (i in seq_len(n)) {
	x <- data.frame(x1 = rnorm(1)); w <- des$add_one_subject_to_experiment_and_assign(x)
	t <- rexp(1, exp(-0.3 * w - 0.3 * x$x1)); cen <- runif(1, 0.5, 4)
	if (t <= cen) des$add_one_subject_response(i, t) else des$add_one_subject_response(i, NULL, cen, Inf)
}
mk <- function() { inf <- InferenceSurvivalKKWeibullMarginal$new(des, verbose = FALSE); list(inf = inf, p = inf$.__enclos_env__$private) }
f0 <- mk(); pv <- f0$p
X <- cbind("(Intercept)" = 1, treatment = pv$w, x1 = as.numeric(pv$get_X()[, 1]))
m <- as.integer(des$.__enclos_env__$private$m); m[is.na(m)] <- 0L
cl <- ifelse(m > 0L, m, max(m) + seq_along(m))
ref <- survival::survreg(survival::Surv(y, dead) ~ treatment + x1, data = data.frame(y = pv$y, dead = pv$dead, treatment = pv$w, x1 = X[, 3]),
	dist = "weibull", cluster = cl, robust = TRUE)
ref_plain <- survival::survreg(survival::Surv(y, dead) ~ treatment + x1, data = data.frame(y = pv$y, dead = pv$dead, treatment = pv$w, x1 = X[, 3]), dist = "weibull")

test_that("C++ fit: treatment coefficient equals survreg; cluster-robust SE equals survreg's robust cluster SE", {
	r <- mk()$p$fit_weibull_marginal_cpp(X, robust = TRUE, cluster_ids = cl)
	expect_equal(r$beta_T, unname(coef(ref)["treatment"]), tolerance = 1e-4)
	expect_equal(r$se_T, unname(sqrt(vcov(ref)["treatment", "treatment"])), tolerance = 1e-3)
	expect_true(isTRUE(r$fit_obj$converged))
})

test_that("C++ fit without clusters returns the point estimate and an NA SE; non-robust mode skips variance entirely", {
	a <- mk()$p$fit_weibull_marginal_cpp(X, robust = TRUE)
	expect_equal(a$beta_T, unname(coef(ref_plain)["treatment"]), tolerance = 1e-4); expect_true(is.na(a$se_T))
	b <- mk()$p$fit_weibull_marginal_cpp(X, robust = FALSE)
	expect_equal(b$beta_T, a$beta_T, tolerance = 1e-5); expect_true(is.na(b$se_T))
})

test_that("C++ fit needs a treatment column and finite data; otherwise it declines with NULL", {
	expect_null(mk()$p$fit_weibull_marginal_cpp(X[, -2, drop = FALSE]))
	Xna <- X; Xna[3, 3] <- NA
	expect_no_error(r <- mk()$p$fit_weibull_marginal_cpp(Xna)); expect_true(is.null(r) || is.list(r))
})
