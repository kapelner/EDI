# v1.1.0-TODO-17w (brent_ci_inversion.md): pval_invert_ci_cpp() polishes its bracket with Brent's method by default
# (score / gradient / exact-Bartlett-LR intervals); method = "bisection" keeps the earlier bisection loop as an escape
# hatch. Brent must land within tol (1e-6) of bisection, use fewer p-value evaluations, and keep the
# DECISION-v1.1.0-TODO-311h NA handling; method = "bisection" must reproduce the earlier loop bit for bit.
# These tests need the C++ from this change (the owner's rebuild: pval_invert_ci_cpp gained the `method` argument).

tight = EDI:::edi_ci_inversion_crossing_tol("score", 0.05)
pnorm_pval = function(est = 0, scale = 0.1) function(d) 2 * stats::pnorm(-abs(d - est) / scale)
# an asymmetric smooth p (a skewed profile, like a count or survival model's), root positions known in closed form
skewed_pval = function(d) stats::pchisq((exp(d) - 1)^2 / 0.04, df = 1, lower.tail = FALSE)
skewed_roots = log(1 + c(-1, 1) * sqrt(stats::qchisq(0.95, 1) * 0.04))
counting = function(f) { n = 0L; list(fn = function(d) { n <<- n + 1L; f(d) }, n = function() n) }
invert = function(f, method, est = 0, step = 0.15, lower_seed = NA_real_, upper_seed = NA_real_, p_cross_tol = tight, ...)
	as.numeric(pval_invert_ci_cpp(f, est = est, alpha = 0.05, step = step, lower_seed = lower_seed, upper_seed = upper_seed,
		p_cross_tol = p_cross_tol, ..., method = method))

# The bisection loop pval_invert_ci_cpp() ran before v1.1.0-TODO-17w, transcribed to R with the same floating-point
# operations, so method = "bisection" can be checked against it with identical().
reference_bisection = function(pval_fn, est, alpha, step, lower_seed, upper_seed, p_cross_tol, max_bracket = 60L, max_bisect = 60L, tol = 1e-6) {
	ci = c(NA_real_, NA_real_)
	ev = function(d) { p = tryCatch(pval_fn(d), error = function(e) NA_real_); if (is.null(p)) NA_real_ else as.numeric(p) }
	p_est = ev(est)
	if (!is.finite(p_est)) return(ci)
	if (p_est < alpha) return(c(est, est))
	fractions = c(0.25, 0.75, 0.125, 0.875, 0.375, 0.625, 0.0625, 0.9375)
	for (dir_idx in 1:2) {
		direction = if (dir_idx == 1L) -1 else 1
		seed = if (dir_idx == 1L) lower_seed else upper_seed
		a = est; b = NA_real_
		if (is.finite(seed) && ((direction < 0 && seed < est) || (direction > 0 && seed > est))) {
			p_seed = ev(seed); if (is.finite(p_seed) && p_seed <= alpha) b = seed
		}
		if (!is.finite(b)) for (i in seq_len(max_bracket) - 1L) {
			d = est + direction * step * 2^i; p_d = ev(d)
			if (is.finite(p_d) && p_d <= alpha) { b = d; break }
		}
		if (!is.finite(b)) next
		p_a = p_est; p_b = ev(b); collapsed = FALSE; stuck = FALSE
		for (k in seq_len(max_bisect)) {
			lo = min(a, b); hi = max(a, b)
			if (hi - lo < tol) { collapsed = TRUE; break }
			mid = (lo + hi) / 2; p_mid = ev(mid)
			if (!is.finite(p_mid)) {
				for (f in fractions) { cand = lo + f * (hi - lo); p_cand = ev(cand); if (is.finite(p_cand)) { mid = cand; p_mid = p_cand; break } }
				if (!is.finite(p_mid)) { stuck = TRUE; break }
			}
			if (p_mid > alpha) { a = mid; p_a = p_mid } else { b = mid; p_b = p_mid }
		}
		if (!collapsed && !stuck && abs(a - b) < tol) collapsed = TRUE
		crosses = collapsed && is.finite(p_a) && is.finite(p_b) && (alpha - p_b) <= p_cross_tol
		ci[dir_idx] = if (crosses) b else NA_real_
	}
	ci
}

fixtures = list(
	normal_no_seed = list(f = pnorm_pval(), est = 0, step = 0.15, lower_seed = NA_real_, upper_seed = NA_real_, roots = c(-1, 1) * stats::qnorm(0.975) * 0.1),
	normal_wald_seed = list(f = pnorm_pval(1, 0.5), est = 1, step = 0.25, lower_seed = 0.1, upper_seed = 1.9, roots = 1 + c(-1, 1) * stats::qnorm(0.975) * 0.5),
	skewed = list(f = skewed_pval, est = 0, step = 0.1, lower_seed = -0.5, upper_seed = 0.5, roots = skewed_roots)
)

test_that("Brent (and ITP) give the same bound as bisection within tol, at the known roots", {
	for (nm in names(fixtures)) for (m in c("brent", "itp")) {
		fx = fixtures[[nm]]
		brt = invert(fx$f, m, est = fx$est, step = fx$step, lower_seed = fx$lower_seed, upper_seed = fx$upper_seed)
		bis = invert(fx$f, "bisection", est = fx$est, step = fx$step, lower_seed = fx$lower_seed, upper_seed = fx$upper_seed)
		expect_true(all(abs(brt - bis) <= 1e-6), info = paste(nm, m))
		expect_true(all(abs(brt - fx$roots) <= 1e-6), info = paste(nm, m))
		# both return the conservative end of the collapsed bracket, where p <= alpha
		expect_true(all(vapply(brt, fx$f, numeric(1)) <= 0.05), info = paste(nm, m))
	}
	# the default method is Brent
	expect_identical(as.numeric(pval_invert_ci_cpp(pnorm_pval(), est = 0, alpha = 0.05, step = 0.15, lower_seed = NA_real_,
		upper_seed = NA_real_, p_cross_tol = tight)), invert(pnorm_pval(), "brent"))
})

test_that("Brent uses far fewer p-value evaluations than bisection", {
	for (nm in names(fixtures)) {
		fx = fixtures[[nm]]
		cb = counting(fx$f); cr = counting(fx$f)
		invert(cb$fn, "bisection", est = fx$est, step = fx$step, lower_seed = fx$lower_seed, upper_seed = fx$upper_seed)
		invert(cr$fn, "brent", est = fx$est, step = fx$step, lower_seed = fx$lower_seed, upper_seed = fx$upper_seed)
		expect_lt(cr$n(), cb$n() / 2)
	}
})

test_that("method = 'bisection' reproduces the earlier bisection loop bit for bit", {
	na_gap = function(d) if (d > 0.14 && d < 0.16) NA_real_ else pnorm_pval()(d)
	na_wide = function(d) if (d > 0.15 && d < 0.3) NA_real_ else pnorm_pval()(d)
	jump = function(d) if (abs(d) < 0.25) 0.3 else 1e-7
	cases = c(lapply(fixtures, function(fx) fx[c("f", "est", "step", "lower_seed", "upper_seed")]), list(
		na_gap = list(f = na_gap, est = 0, step = 0.15, lower_seed = NA_real_, upper_seed = NA_real_),
		na_wide = list(f = na_wide, est = 0, step = 0.15, lower_seed = NA_real_, upper_seed = NA_real_),
		jump = list(f = jump, est = 0, step = 0.15, lower_seed = NA_real_, upper_seed = NA_real_),
		rejects_at_est = list(f = function(d) 0.01, est = 1, step = 0.25, lower_seed = NA_real_, upper_seed = NA_real_)))
	for (nm in names(cases)) {
		cs = cases[[nm]]
		expect_identical(
			invert(cs$f, "bisection", est = cs$est, step = cs$step, lower_seed = cs$lower_seed, upper_seed = cs$upper_seed),
			reference_bisection(cs$f, cs$est, 0.05, cs$step, cs$lower_seed, cs$upper_seed, tight),
			info = nm)
	}
})

test_that("an NA p-value inside the bracket follows the probing rule under Brent", {
	root = stats::qnorm(0.975) * 0.1
	base = pnorm_pval()
	# NA beyond the root, where Brent's first interpolation step from the bracket [0, 0.3] lands (0.286): the bracket
	# is probed, Brent restarts on the narrowed bracket and still finds the root
	near_root = function(d) if (abs(d) > root + 0.02 && abs(d) < root + 0.095) NA_real_ else base(d)
	expect_equal(invert(near_root, "brent"), c(-root, root), tolerance = 1e-5)
	expect_equal(invert(near_root, "brent"), invert(near_root, "bisection"), tolerance = 1e-6)
	# the first bisection midpoint and its neighbourhood are NA
	na_gap = function(d) if (d > 0.14 && d < 0.16) NA_real_ else base(d)
	expect_equal(invert(na_gap, "brent"), c(-root, root), tolerance = 1e-5)
	# no crossing of alpha can be located (every delta between 0.15 and the bracket end is NA): NA, not the bracket end
	na_wide = function(d) if (d > 0.15 && d < 0.3) NA_real_ else base(d)
	ci = invert(na_wide, "brent")
	expect_true(is.finite(ci[1L]))
	expect_true(is.na(ci[2L]))
	# a jump of p across alpha that is not a crossing gives NA under both methods
	jump = function(d) if (abs(d) < 0.25) 0.3 else 1e-7
	expect_true(all(is.na(invert(jump, "brent"))))
	# an R error in pval_fn counts as NA, never escapes
	err = function(d) if (d > 0.14 && d < 0.16) stop("refit failed") else base(d)
	expect_equal(invert(err, "brent"), c(-root, root), tolerance = 1e-5)
})

test_that("degenerate branches are the same under both methods; an unknown method is refused", {
	for (m in c("brent", "itp", "bisection")) {
		expect_identical(invert(function(d) NA_real_, m, est = 1, step = 0.25), c(NA_real_, NA_real_))
		expect_identical(invert(function(d) 0.01, m, est = 1, step = 0.25), c(1, 1))
		# no bracket found on one side (p never reaches alpha going up)
		half = function(d) if (d > 0) 0.5 else pnorm_pval()(d)
		ci = invert(half, m, max_bracket = 5L)
		expect_true(is.finite(ci[1L])); expect_true(is.na(ci[2L]))
	}
	expect_error(invert(pnorm_pval(), "secant"), "method must be")
})

test_that("score and gradient intervals through the class stack agree between Brent and bisection", {
	skip_on_cran()
	des = suppressWarnings(unified_api_fixture_design("incidence", "ibcrd"))
	kernel = pval_invert_ci_cpp
	ci_with = function(method, test) {
		testthat::local_mocked_bindings(pval_invert_ci_cpp = function(...) kernel(..., method = method), .package = "EDI")
		as.numeric(edi_result_strip(suppressWarnings(InferenceIncidLogRegr$new(des)$compute_ci(alpha = 0.05, procedure = edi_asymp(test = test)))))
	}
	for (test in c("score", "gradient")) {
		brt = ci_with("brent", test)
		bis = ci_with("bisection", test)
		expect_true(all(is.finite(brt)), info = test)
		expect_true(all(abs(brt - bis) <= 1e-6), info = test)
	}
})
