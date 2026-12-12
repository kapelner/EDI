library(testthat)
library(EDI)

# InferenceAllRand private generate_permutations(r): draws r assignment vectors from a duplicate of the design, stores
# them as a numeric n x r matrix inside list(w_mat, m_mat = NULL), and caches per (r, design signature) on the DESIGN's
# private env so every inference object on that design shares them; the numeric storage is what keeps the cache-key
# signature of the permutation matrix informative (see the collision characterisation for integer matrices).

mk <- function(seed = 1L, n = 24L) {
	set.seed(seed)
	d <- DesignFixedBernoulli$new(response_type = "continuous", n = n, seed = seed, verbose = FALSE)
	d$add_all_subjects_to_experiment(data.frame(x = rnorm(n))); d$assign_w_to_all_subjects(); d$add_all_subject_responses(rnorm(n))
	list(des = d, inf = InferenceContinOLS$new(d, verbose = FALSE), n = n)
}
f <- mk()
pr <- function(x, r) x$inf$.__enclos_env__$private$generate_permutations(r)

test_that("shape, storage mode, and assignment values", {
	perms <- pr(f, 40L)
	# fc14c6d9 (KK21 replay, v1.0.7-TODO-226) added the draw_seeds slot; it is NULL for a non-replay design.
	expect_named(perms, c("w_mat", "m_mat", "draw_seeds"))
	expect_null(perms$m_mat)
	expect_null(perms$draw_seeds)
	expect_identical(dim(perms$w_mat), c(f$n, 40L))
	expect_identical(storage.mode(perms$w_mat), "double")
	expect_true(all(perms$w_mat %in% c(0, 1)))
})

test_that("second call with the same r returns the cached object unchanged (no redraw)", {
	set.seed(1); a <- pr(f, 30L); set.seed(999); b <- pr(f, 30L)
	expect_identical(a, b)
	# 2026-10-22 (TODO-112): draws are now seeded from the design seed (seed = 1L here) inside a
	# .Random.seed save/restore, so a different r is still a separate cache entry / draw but it
	# restarts the same seeded stream: its first 30 columns reproduce the r = 30 draw exactly.
	# (Before TODO-112 the draw used the global RNG state, so the prefixes differed.)
	a31 <- pr(f, 31L)
	expect_identical(dim(a31$w_mat), c(f$n, 31L))                     # a different r is a separate draw
	expect_identical(a$w_mat, a31$w_mat[, 1:30])                      # ... from the same seeded stream
})

test_that("the cache lives on the design: other inference objects on the same design see the same permutations; another design does not", {
	other_inf <- InferenceContinOLS$new(f$des, verbose = FALSE)
	expect_identical(pr(f, 17L), other_inf$.__enclos_env__$private$generate_permutations(17L))
	g <- mk(seed = 2L)
	expect_false(identical(pr(f, 17L)$w_mat, pr(g, 17L)$w_mat))
	expect_true(any(grepl("^17\\|", names(f$des$.__enclos_env__$private$permutations_cache))))
})

test_that("invalid r is rejected by the count assertion", {
	expect_error(pr(f, 0L)); expect_error(pr(f, -3)); expect_error(pr(f, 2.5))
})

test_that("Bernoulli(0.5) permutations have an overall mean near one half", {
	perms <- pr(mk(seed = 5L, n = 60L), 400L)
	expect_lt(abs(mean(perms$w_mat) - 0.5), 0.03)
})
