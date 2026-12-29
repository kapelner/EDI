library(testthat)
library(EDI)

# DesignFixedOptimalBlocks(method = "K-way") honors dist: "mahal" (default) clusters whitened covariates, "euclidean" the
# covariates as supplied. It used to ignore dist and always cluster the covariates as supplied.

kway_blocks = function(X, B, ...) {
	des = DesignFixedOptimalBlocks$new(B = B, response_type = "continuous", n = nrow(X), ...)
	des$add_all_subjects_to_experiment(as.data.frame(X))
	invisible(des$draw_ws_according_to_design(1L))
	as.integer(factor(des$get_block_ids()))
}
same_partition = function(a, b) all(outer(a, a, "==") == outer(b, b, "=="))
within_mahal = function(X, b) {
	S_inv = solve(cov(X))
	sum(vapply(split(seq_len(nrow(X)), b), function(i) {
		Z = sweep(X[i, , drop = FALSE], 2, colMeans(X[i, , drop = FALSE])); sum((Z %*% S_inv) * Z)
	}, 1))
}
unequal_scales = function(n, seed) { set.seed(seed); cbind(age = round(rnorm(n, 26, 6)), prior = rbinom(n, 1, 0.3), z = rnorm(n)) }

test_that("the whitened covariates reproduce the Mahalanobis distance", {
	X = unequal_scales(40L, 1L)
	W = EDI:::optimal_blocks_whiten(X)
	D = EDI:::optimal_blocks_distance_matrix_cpp(X, dist_code = 3L)
	expect_equal(as.numeric(as.matrix(dist(W))^2), as.numeric(D), tolerance = 1e-4)
	expect_identical(ncol(EDI:::optimal_blocks_whiten(cbind(X, constant = 1, copy = 2 * X[, 1]))), 3L)
	expect_identical(EDI:::optimal_blocks_whiten(X[, 1, drop = FALSE]), X[, 1, drop = FALSE])
})

test_that("the default is Mahalanobis: invariant to covariate scale and better on that objective", {
	for (n in c(48L, 50L)) for (seed in 1:5) {
		X = unequal_scales(n, seed)
		b = kway_blocks(X, 8L)
		expect_true(same_partition(b, kway_blocks(X, 8L, dist = "mahal")))
		expect_true(same_partition(b, kway_blocks(sweep(X, 2, c(1024, 1 / 64, 8), "*"), 8L)))
		expect_lt(within_mahal(X, b), within_mahal(X, kway_blocks(X, 8L, dist = "euclidean")))
		expect_lte(diff(range(tabulate(b))), if (n %% 8L == 0L) 0L else n %% 8L)
	}
})

test_that("euclidean keeps the earlier blocks, and one covariate gives the same blocks either way", {
	X = unequal_scales(48L, 1L)
	expect_true(same_partition(kway_blocks(X, 8L, dist = "euclidean"), EDI:::optimal_blocks_balanced_clustering_cpp(X, 8L)))
	x = X[, "z", drop = FALSE]
	expect_identical(kway_blocks(x, 8L), kway_blocks(x, 8L, dist = "euclidean"))
})

test_that("K-way refuses distances it cannot use instead of ignoring them", {
	for (bad in list("sum_abs_diff", "typo", 123, function(x, y) 0))
		expect_error(DesignFixedOptimalBlocks$new(B = 2, dist = bad, response_type = "continuous", n = 8), "dist")
})
