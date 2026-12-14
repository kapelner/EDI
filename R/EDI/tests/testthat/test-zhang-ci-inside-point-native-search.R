# The Zhang exact CI's endpoint bisections start from a point the combined exact test accepts
# (zhang_ci_inside_point()). When none of the candidate estimates is accepted it falls back to
# maximising the combined p-value over the search range, then to a 2001-point grid with local
# searches around the best grid points. Those searches used to be stats::optimize() on an R
# closure; they now run in zhang_ci_inside_point_search_cpp() (the same combined p-value from the
# same scalar kernels, and the same Brent local search), so the point found, and the CI started
# from it, must be bit-identical; the reported largest p-value of an empty acceptance set may
# move in the last bits (EDI's own distribution functions; owner decision 2026-12-14).
# The reference below is the R implementation it replaced.

zhang_native_search_available = function() {
	# Skips (rather than fails) until the package is rebuilt with the new native routine.
	f = get0("zhang_ci_inside_point_search_cpp", envir = asNamespace("EDI"))
	is.function(f) && !is.null(tryCatch(f(0L, 0L, 0L, 5L, 5L, 2L, 3L, 3L, 2L, 0L, -1, 1, 0.05, 0, 11L, 1L),
		error = function(e) NULL))
}

zhang_reference_inside_point = function(p_fn, exact_stats, lo_bound, hi_bound, alpha) {
	p_at = function(delta) {
		p = tryCatch(p_fn(delta), error = function(e) NA_real_)
		if (is.na(p) || !is.finite(p)) 0 else p
	}
	est_R = EDI:::zhang_incid_treatment_estimate(exact_stats)
	var_R = 1/(exact_stats$n11 + 0.5) + 1/(exact_stats$n10 + 0.5) + 1/(exact_stats$n01 + 0.5) + 1/(exact_stats$n00 + 0.5)
	has_R = exact_stats$nRT > 0L && exact_stats$nRC > 0L
	k = exact_stats$d_plus + exact_stats$d_minus
	cands = if (has_R) est_R else numeric(0)
	if (exact_stats$m > 0L && k > 0L) {
		est_M = log((exact_stats$d_plus + 0.5) / (exact_stats$d_minus + 0.5))
		var_M = 1/(exact_stats$d_plus + 0.5) + 1/(exact_stats$d_minus + 0.5)
		cands = c(cands, est_M)
		if (has_R) cands = c(cands, (est_R / var_R + est_M / var_M) / (1 / var_R + 1 / var_M))
	}
	if (length(cands) == 0L) cands = est_R
	p_c = vapply(cands, p_at, numeric(1))
	if (max(p_c) > alpha) return(list(point = cands[which.max(p_c)], fallback = FALSE))
	rng = range(c(lo_bound, hi_bound, cands))
	opt = stats::optimize(function(d) -p_at(d), interval = rng)
	if (-opt$objective > alpha) return(list(point = opt$minimum, fallback = TRUE))
	p_best = max(-opt$objective, p_c)
	g_rng = range(c(rng, opt$minimum)) + c(-1, 1)
	grid = seq(g_rng[1L], g_rng[2L], length.out = 2001L)
	p_grid = vapply(grid, p_at, numeric(1))
	i_max = which.max(p_grid)
	if (p_grid[i_max] > alpha) return(list(point = grid[i_max], fallback = TRUE))
	p_best = max(p_best, p_grid[i_max])
	step = grid[2L] - grid[1L]
	for (i in utils::head(order(p_grid, decreasing = TRUE), 5L)) {
		opt = stats::optimize(function(d) -p_at(d), interval = grid[i] + c(-1, 1) * step)
		if (-opt$objective > alpha) return(list(point = opt$minimum, fallback = TRUE))
		p_best = max(p_best, -opt$objective)
	}
	list(point = structure(NA_real_, max_pval = p_best), fallback = TRUE)
}

zhang_search_stats = function(m, d_plus, d_minus, n11, n10, n01, n00) {
	list(m = as.integer(m), nRT = as.integer(n11 + n10), nRC = as.integer(n01 + n00),
		d_plus = as.integer(d_plus), d_minus = as.integer(d_minus),
		n11 = as.integer(n11), n10 = as.integer(n10), n01 = as.integer(n01), n00 = as.integer(n00))
}

# p_fn of zhang_ci_exact_combined(), for a bare exact_stats list.
zhang_search_p_fn = function(es, method) function(delta_0) {
	p_M = if (es$m > 0 && es$d_plus + es$d_minus > 0) EDI:::zhang_exact_binom_pval_cpp(es$d_plus, es$d_minus, delta_0) else NA_real_
	p_R = if (es$nRT > 0 && es$nRC > 0 && es$n11 + es$n01 > 0 && es$n10 + es$n00 > 0)
		EDI:::zhang_exact_fisher_pval_cpp(es$n11, es$n10, es$n01, es$n00, delta_0) else NA_real_
	EDI:::zhang_combine_exact_pvals(p_M, p_R, es$m, es$nRT, es$nRC, method)
}

# Matched pairs and reservoir pointing in opposite directions, so no candidate is accepted.
zhang_search_fixtures = function() list(
	zhang_search_stats(30, 25, 2, 2, 20, 20, 2),
	zhang_search_stats(50, 40, 5, 5, 40, 40, 5),
	zhang_search_stats(10, 9, 0, 0, 15, 15, 0),
	zhang_search_stats(20, 1, 15, 30, 2, 2, 30),
	zhang_search_stats(40, 30, 3, 3, 3, 3, 3),
	zhang_search_stats(5, 5, 0, 0, 3, 3, 0),
	zhang_search_stats(0, 0, 0, 0, 30, 30, 1)
)

test_that("native inside-point search returns exactly the point stats::optimize found", {
	skip_if_not(zhang_native_search_available(), "EDI not yet rebuilt with zhang_ci_inside_point_search_cpp")
	n_fallback = 0L
	for (es in zhang_search_fixtures()) for (method in c("Fisher", "Stouffer", "min_p")) for (alpha in c(0.05, 0.5)) {
		p_fn = zhang_search_p_fn(es, method)
		mle = EDI:::zhang_incid_mle_ci(es, alpha * 2)
		lo = mle[1] - 0.5 * (mle[2] - mle[1])
		hi = mle[2] + 0.5 * (mle[2] - mle[1])
		if (!all(is.finite(c(lo, hi)))) { lo = -5; hi = 5 }
		ref = zhang_reference_inside_point(p_fn, es, lo, hi, alpha)
		n_fallback = n_fallback + ref$fallback
		local({
			testthat::local_mocked_bindings(optimize = function(...) stop("stats::optimize called"), .package = "stats")
			got = EDI:::zhang_ci_inside_point(p_fn, es, lo, hi, alpha, method)
			expect_identical(as.numeric(got), as.numeric(ref$point))
			# Owner decision 2026-12-14: the native search combines the components with EDI's own
			# pchisq/qnorm/pnorm, not R's, so the largest p-value of an empty acceptance set may differ
			# from the R reference in the last bits (seen: <= 6.1e-16 absolute, Fisher only). The start
			# point, and so the CI, was identical on all fixtures.
			expect_equal(attr(got, "max_pval"), attr(ref$point, "max_pval"), tolerance = 1e-12)
		})
	}
	# The fixtures do exercise the fallback, including empty acceptance sets.
	expect_gt(n_fallback, 20L)
})

test_that("an empty acceptance set still reports NA with the largest p-value seen", {
	skip_if_not(zhang_native_search_available(), "EDI not yet rebuilt with zhang_ci_inside_point_search_cpp")
	es = zhang_search_stats(10, 9, 0, 0, 15, 15, 0)
	got = EDI:::zhang_ci_inside_point(zhang_search_p_fn(es, "min_p"), es, -5, 5, 0.5, "min_p")
	expect_true(is.na(got))
	expect_gt(attr(got, "max_pval"), 0)
	expect_lte(attr(got, "max_pval"), 0.5)
})
