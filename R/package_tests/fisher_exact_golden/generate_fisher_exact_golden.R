# Freezes stats::fisher.test() / stats::mantelhaen.test(exact = TRUE) outputs for a fixed set of 2x2 and 2x2xK
# tables, so EDI's native exact conditional test (src/edi_fisher_exact.h) can be checked without R's stats
# functions (e.g. by the Python core). Run from the repository root:
#   Rscript R/package_tests/fisher_exact_golden/generate_fisher_exact_golden.R
# Columns: case, stratified (0/1), a, b, c, d (cells [1,1], [1,2], [2,1], [2,2]; ";"-separated over strata), or
# (null odds ratio), alternative, conf_level, p_value, estimate, conf_low, conf_high (%.17g), r_version.
# Estimate and limits are uniroot() roots at tol = .Machine$double.eps^0.25; compare them at 1e-10 relative, or
# within 2 * that tol on the scale t = min(psi, 1/psi) (see the test files for why).
out = file.path("R", "package_tests", "fisher_exact_golden", "fisher_exact_golden.csv")
set.seed(20261214)
alts = c("two.sided", "less", "greater"); levels = c(0.8, 0.9, 0.95, 0.99)
cases = list()
add = function(x, or, alt, cl) cases[[length(cases) + 1L]] <<- list(x = x, or = or, alt = alt, cl = cl)
fixed = list(c(3, 1, 1, 3), c(0, 5, 4, 2), c(10, 0, 0, 10), c(1, 30, 40, 0), c(0, 0, 3, 4), c(12, 5, 7, 19),
	c(1369, 298, 273, 60), c(150, 850, 120, 880), c(2, 2, 2, 2))
for (v in fixed) for (alt in alts) add(matrix(v, 2, byrow = TRUE), sample(c(1, 1, 0.25, 4), 1), alt, sample(levels, 1))
for (i in 1:30) {
	N = sample(c(15, 80, 400, 1500), 1); x = matrix(stats::rmultinom(1, N, runif(4)), 2)
	add(x, if (i %% 3 == 0) 10^runif(1, -3, 3) else 1, sample(alts, 1), sample(levels, 1))
}
for (i in 1:24) {
	K = sample(2:20, 1); arr = array(0, c(2L, 2L, K))
	for (k in seq_len(K)) { sz = sample(c(2, 2, 4, 9, 30), 1); arr[, , k] = stats::rmultinom(1, sz, runif(4)) }
	add(arr, 1, sample(alts, 1), sample(levels, 1))
}
fmt = function(v) sprintf("%.17g", v)
rows = lapply(seq_along(cases), function(i) {
	cs = cases[[i]]; x = cs$x; strat = length(dim(x)) == 3L
	r = if (strat) stats::mantelhaen.test(x, exact = TRUE, alternative = cs$alt, conf.level = cs$cl)
		else stats::fisher.test(x, or = cs$or, alternative = cs$alt, conf.level = cs$cl)
	cell = function(i, j) paste(if (strat) x[i, j, ] else x[i, j], collapse = ";")
	data.frame(case = i, stratified = as.integer(strat), a = cell(1, 1), b = cell(1, 2), c = cell(2, 1), d = cell(2, 2),
		or = fmt(cs$or), alternative = cs$alt, conf_level = fmt(cs$cl), p_value = fmt(r$p.value),
		estimate = fmt(unname(r$estimate)), conf_low = fmt(r$conf.int[1]), conf_high = fmt(r$conf.int[2]),
		r_version = R.version.string)
})
utils::write.csv(do.call(rbind, rows), out, row.names = FALSE)
cat("wrote", length(rows), "cases to", out, "\n")
