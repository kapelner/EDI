library(testthat)
library(EDI)

# InferenceContinKKRobustRegrOneLik private helpers: resolve_rlm_control(X) (maxit default 100 for any column count, acc
# default by the OLS-start flag, user overrides win, integer/double coercion; the p-dependent maxit caps of 10-25 were
# dropped in v1.0.6-TODO-15 because they stopped MASS::rlm before convergence). Hand-listed default table as the
# reference. (The MASS::rlm warning predicate went with the class's MASS engine, DECISION-v1.1.0-TODO-321.)

mk <- function() {
	set.seed(108); n <- 40L
	des <- DesignSeqOneByOneKK14$new(n = n, response_type = "continuous", verbose = FALSE)
	for (i in seq_len(n)) {
		x <- data.frame(x1 = rnorm(1), x2 = rnorm(1)); w <- des$add_one_subject_to_experiment_and_assign(x)
		des$add_one_subject_response(i, 0.4 * w + rnorm(1))
	}
	inf <- InferenceContinKKRobustRegrOneLik$new(des, verbose = FALSE)
	inf$.__enclos_env__$private
}
p <- mk()
X <- function(k) matrix(0, 5, k)

test_that("OLS-start defaults: maxit 100 for every p, acc 1e-4", {
	p$rlm_start_with_ols <- TRUE; p$rlm_maxit <- NULL; p$rlm_acc <- NULL
	for (cs in list(c(1, 100L), c(3, 100L), c(4, 100L), c(10, 100L), c(11, 100L), c(30, 100L))) {
		ctrl <- p$resolve_rlm_control(X(cs[1]))
		expect_identical(ctrl$maxit, as.integer(cs[2]), info = paste("p =", cs[1])); expect_identical(ctrl$acc, 1e-4)
	}
})

test_that("cold-start defaults (no OLS start): maxit 100 for every p, acc 1e-3", {
	p$rlm_start_with_ols <- FALSE; p$rlm_maxit <- NULL; p$rlm_acc <- NULL
	for (cs in list(c(2, 100L), c(3, 100L), c(4, 100L), c(10, 100L), c(11, 100L))) {
		ctrl <- p$resolve_rlm_control(X(cs[1]))
		expect_identical(ctrl$maxit, as.integer(cs[2]), info = paste("p =", cs[1])); expect_identical(ctrl$acc, 1e-3)
	}
})

test_that("user-supplied maxit and acc override the defaults independently and are coerced to integer / numeric", {
	p$rlm_start_with_ols <- TRUE
	p$rlm_maxit <- 7; p$rlm_acc <- NULL
	ctrl <- p$resolve_rlm_control(X(30)); expect_identical(ctrl$maxit, 7L); expect_identical(ctrl$acc, 1e-4)
	p$rlm_maxit <- NULL; p$rlm_acc <- 5e-6
	ctrl <- p$resolve_rlm_control(X(30)); expect_identical(ctrl$maxit, 100L); expect_identical(ctrl$acc, 5e-6)
	p$rlm_maxit <- 12L; p$rlm_acc <- 2L
	ctrl <- p$resolve_rlm_control(X(1)); expect_identical(ctrl$maxit, 12L); expect_identical(ctrl$acc, 2)
	expect_type(ctrl$maxit, "integer"); expect_type(ctrl$acc, "double")
	p$rlm_maxit <- NULL; p$rlm_acc <- NULL; p$rlm_start_with_ols <- TRUE
})

test_that("a NULL start flag behaves as not OLS-start (isTRUE semantics)", {
	p$rlm_start_with_ols <- NULL; p$rlm_maxit <- NULL; p$rlm_acc <- NULL
	ctrl <- p$resolve_rlm_control(X(2)); expect_identical(ctrl$maxit, 100L); expect_identical(ctrl$acc, 1e-3)
	p$rlm_start_with_ols <- TRUE
})
