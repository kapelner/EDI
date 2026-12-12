library(testthat)
library(EDI)

# v1.0.7-TODO-68: with objective = "mahal_dist" and a constant column kept by the design formula
# (~ x1 + I(x2^0)), the C++ cutoff path's Cholesky failed and it filtered by the abs_sum_diff
# criterion instead (accepting abs <= cutoff / 2, a far tighter set), while the R paths ridged S.
# Every path now takes the distance over the nonconstant, linearly independent columns
# (rerand_mahal_columns()), so the same cutoff accepts by the same criterion.

gen_mahal <- function(X, w) {
	d <- colMeans(X[w == 1, , drop = FALSE]) - colMeans(X[w == 0, , drop = FALSE])
	as.numeric(d %*% MASS::ginv(stats::var(X)) %*% d)
}

draw_constant_column <- function(n, cutoff = NULL, prop = NULL) {
	set.seed(1)
	df <- data.frame(x1 = stats::rnorm(40), x2 = stats::rnorm(40))[seq_len(n), ]
	args <- list(n = n, response_type = "continuous", design_formula = ~ x1 + I(x2^0), verbose = FALSE)
	if (!is.null(cutoff)) args$obj_val_cutoff <- cutoff
	if (!is.null(prop)) args$prop_acceptable <- prop
	des <- do.call(DesignFixedRerandomization$new, args)
	des$add_all_subjects_to_experiment(df)
	set.seed(7)
	W <- des$draw_ws_according_to_design(40L)
	apply(W, 2, function(w) gen_mahal(cbind(df$x1), w))
}

test_that("the C++ cutoff path (even n) and the R path (odd n) accept by the Mahalanobis criterion", {
	skip_if_not_installed("MASS")
	cutoff <- 0.05
	even <- draw_constant_column(40L, cutoff = cutoff)
	odd <- draw_constant_column(39L, cutoff = cutoff)
	for (m in list(even, odd)) {
		expect_true(all(m <= cutoff * (1 + 1e-8)))
		# the abs_sum_diff fallback accepted only abs <= cutoff / 2, whose Mahalanobis values stayed below 1e-3
		expect_gt(max(m), cutoff / 2)
	}
})

test_that("rerand_mahal_columns drops constant and collinear columns, keeping the original order", {
	set.seed(3)
	x1 <- stats::rnorm(30)
	x2 <- stats::rnorm(30)
	expect_identical(EDI:::rerand_mahal_columns(cbind(x1, 1, x2)), c(1L, 3L))
	expect_identical(EDI:::rerand_mahal_columns(cbind(x1, x2, x1 + 2 * x2)), c(1L, 2L))
	expect_identical(EDI:::rerand_mahal_columns(cbind(x1 * 1e6, x2)), c(1L, 2L))
})
