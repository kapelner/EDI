library(testthat)
library(EDI)

# DesignFixedRerandomization's private objective (compute_obj: Mahalanobis and
# absolute-sum-difference balance measures), the single-draw rejection sampler
# (generate_one_rerandomized_w), and the draw_ws_raw() paths: no covariates,
# prop_acceptable (best of each group of a larger seeded pool), the cutoff-based C++ search
# (balanced even n), and the pure-R fallback (unbalanced allocation). None had a
# direct test reference. Objectives are recomputed independently from the raw
# covariates.

rerand_design <- function(..., n = 20L, seed = 41L, prob_T = 0.5, X = NULL) {
	set.seed(4)
	if (is.null(X)) X <- data.frame(x1 = rnorm(n), x2 = rnorm(n))
	des <- DesignFixedRerandomization$new(response_type = "continuous", n = n, prob_T = prob_T, seed = seed, verbose = FALSE, ...)
	des$add_all_subjects_to_experiment(X)
	list(des = des, priv = des$.__enclos_env__$private, X = as.matrix(X))
}

ref_mahal <- function(X, w) {
	d <- colMeans(X[w == 1, , drop = FALSE]) - colMeans(X[w == 0, , drop = FALSE])
	as.numeric(t(d) %*% solve(var(X)) %*% d)
}
# abs_sum_diff is standardized by each covariate's SD on every path (v1.0.6-TODO-33).
ref_abs <- function(X, w) sum(abs(colMeans(X[w == 1, , drop = FALSE]) - colMeans(X[w == 0, , drop = FALSE])) / apply(X, 2, sd))

test_that("compute_obj matches the Mahalanobis and absolute-sum-difference definitions", {
	f <- rerand_design(prob_T = 0.4, obj_val_cutoff = 1e6)
	priv <- f$priv
	f$des$draw_ws_according_to_design(r = 2)          # populates S_inv on the pure-R path
	expect_equal(priv$S_inv, solve(var(f$X[1:20, ])), tolerance = 1e-8)
	set.seed(5)
	for (i in 1:3) {
		w <- sample(rep(0:1, 10))
		expect_equal(priv$compute_obj(f$X, w), ref_mahal(f$X, w), tolerance = 1e-8)
	}
	priv$objective <- "abs_sum_diff"
	w <- sample(rep(0:1, 10))
	expect_equal(priv$compute_obj(f$X, w), ref_abs(f$X, w), tolerance = 1e-10)
	priv$objective <- "bogus"
	expect_error(priv$compute_obj(f$X, w), "Unsupported objective")
})

test_that("generate_one_rerandomized_w returns a balanced allocation for prob_T = 0.5 and always meets the cutoff", {
	set.seed(6)
	X <- data.frame(x1 = rnorm(20), x2 = rnorm(20))
	pool <- vapply(1:400, function(i) ref_mahal(as.matrix(X), sample(rep(0:1, 10))), numeric(1))
	cutoff <- unname(quantile(pool, 0.3))
	f <- rerand_design(obj_val_cutoff = cutoff, X = X)
	# generate_one_rerandomized_w() reads private$X directly (not the X
	# argument compute_obj() takes); add_all_subjects_to_experiment() leaves
	# it NULL until something triggers the lazy impute-then-build-model-
	# matrix step (normally get_X(), or draw_ws_according_to_design() as in
	# the test above) -- do that explicitly before manually setting S_inv
	# and calling the private generator directly.
	f$des$get_X()
	f$priv$S_inv <- solve(var(f$X))
	set.seed(7)
	for (i in 1:15) {
		w <- f$priv$generate_one_rerandomized_w()
		expect_equal(sum(w), 10)
		expect_true(all(w %in% c(0, 1)))
		expect_lte(ref_mahal(f$X, w), cutoff + 1e-8)
	}
	# No cutoff: the first candidate is accepted.
	g <- rerand_design(obj_val_cutoff = Inf, X = X)
	g$des$get_X()
	g$priv$S_inv <- solve(var(g$X))
	expect_equal(sum(g$priv$generate_one_rerandomized_w()), 10)
})

test_that("cutoff-based search (balanced even n) returns balanced columns whose objective meets the user cutoff", {
	set.seed(8)
	X <- data.frame(x1 = rnorm(20), x2 = rnorm(20))
	pool <- vapply(1:400, function(i) ref_mahal(as.matrix(X), sample(rep(0:1, 10))), numeric(1))
	cutoff <- unname(quantile(pool, 0.3))
	f <- rerand_design(obj_val_cutoff = cutoff, X = X)
	W <- f$des$draw_ws_according_to_design(r = 25)
	expect_equal(dim(W), c(20L, 25L))
	expect_true(all(colSums(W) == 10))
	objs <- apply(W, 2, function(w) ref_mahal(f$X, w))
	expect_true(all(objs <= cutoff + 1e-6))
})

test_that("an impossible cutoff makes the search fail loudly", {
	f <- rerand_design(obj_val_cutoff = 1e-12)
	expect_error(f$des$draw_ws_according_to_design(r = 5), "could not find 5 acceptable allocation")
})

test_that("a cutoff one ulp below the objective selects the same first allocation", {
	X <- matrix(c(-1, 1), ncol = 1L)
	# For either allocation the native standardized mean imbalance is 1/sqrt(2).
	exact <- 1 / sqrt(2)
	below <- exact * (1 - .Machine$double.eps / 2)
	draw <- function(cutoff) {
		set.seed(51)
		EDI:::rerandomization_search_cpp(X, 1L, "abs_sum_diff", cutoff, 1L)
	}
	expect_identical(dim(draw(exact)), c(2L, 1L))
	expect_identical(draw(below), draw(exact))
	expect_identical(dim(draw(exact - 1e-5)), c(2L, 0L))
})

# v1.0.6-TODO-181: each draw is the best of its own group of round(1 / prop) consecutive pool
# draws (the realized allocation's rule), not the best r of the pooled r / prop draws.
test_that("prop_acceptable returns the best of each consecutive group of a seeded pool", {
	seed <- 41L; r <- 5L; prop <- 0.1; n <- 20L; k <- round(1 / prop)
	f <- rerand_design(prop_acceptable = prop, seed = seed)
	W <- f$des$draw_ws_according_to_design(r = r)
	expect_equal(dim(W), c(n, r))
	expect_true(all(colSums(W) == n / 2))

	pool <- EDI:::complete_randomization_forced_balanced_cpp(n, r * k, seed)
	objs <- apply(pool, 1, function(w) ref_mahal(f$X, w))
	best_rows <- vapply(seq_len(r), function(j) (j - 1L) * k + which.min(objs[(j - 1L) * k + seq_len(k)]), numeric(1))
	expect_equal(unname(W), unname(t(pool[best_rows, , drop = FALSE])))
})

test_that("unbalanced allocation uses the pure-R sampler and still respects the cutoff", {
	set.seed(9)
	X <- data.frame(x1 = rnorm(20), x2 = rnorm(20))
	pool <- vapply(1:400, function(i) ref_mahal(as.matrix(X), rbinom(20, 1, 0.4) |> (\(w) { w[1:2] <- 0:1; w })()), numeric(1))
	cutoff <- unname(quantile(pool, 0.5))
	f <- rerand_design(prob_T = 0.4, obj_val_cutoff = cutoff, X = X)
	W <- f$des$draw_ws_according_to_design(r = 12)
	expect_equal(dim(W), c(20L, 12L))
	expect_true(all(W %in% c(0, 1)))
	objs <- apply(W, 2, function(w) if (length(unique(w)) < 2) NA_real_ else ref_mahal(f$X, w))
	expect_true(all(objs[is.finite(objs)] <= cutoff + 1e-6))
})

test_that("with no usable covariates the design falls back to plain balanced complete randomization", {
	f <- rerand_design(obj_val_cutoff = 0.5)
	f$priv$X <- matrix(0, nrow = 20, ncol = 0)
	W <- f$des$draw_ws_according_to_design(r = 6)
	expect_equal(dim(W), c(20L, 6L))
	expect_true(all(colSums(W) == 10))
})

test_that("one base law on every path: exactly round(n * prob_T) treated at unequal prob_T (release_v1_1_0.md TODO-164)", {
	for (n in c(20L, 21L)) {
		n_T <- round(n * 0.3)
		cut <- rerand_design(n = n, prob_T = 0.3, obj_val_cutoff = 1e6)
		expect_true(all(colSums(cut$priv$draw_ws_raw(r = 50L)) == n_T), info = paste("cutoff n", n))
		prop <- rerand_design(n = n, prob_T = 0.3, prop_acceptable = 0.2)
		expect_true(all(colSums(prop$priv$draw_ws_raw(r = 50L)) == n_T), info = paste("prop_acceptable n", n))
		nox <- rerand_design(n = n, prob_T = 0.3, obj_val_cutoff = 1e6, X = data.frame(row.names = seq_len(n)))
		expect_true(all(colSums(nox$priv$draw_ws_raw(r = 50L)) == n_T), info = paste("no covariates n", n))
		expect_equal(sum(cut$priv$generate_one_rerandomized_w()), n_T)
		cut$des$assign_w_to_all_subjects()
		expect_equal(sum(cut$des$get_w()), n_T)
	}
})

test_that("a prob_T leaving an empty arm errors clearly instead of exhausting the sampler", {
	f <- rerand_design(n = 4L, prob_T = 0.1, obj_val_cutoff = 1e6)
	expect_error(f$priv$draw_ws_raw(r = 5L), "treated count of 0; need at least one treated and one control")
})
