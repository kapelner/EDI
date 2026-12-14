# v1.1.0-TODO-321: InferenceSurvivalDepCensTransformRegr's unbounded-likelihood pre-check
# (DECISION-v1.0.7-TODO-252 (b)) and its OLS start run natively. The verdicts below were produced by the
# former R implementation (svd() + stats::optim BFGS on the squared hinge, stats::lm.fit for the start) and
# must not change: the native check fires on exactly the same designs, including feasibility systems on
# the tolerance boundary, and no fit path calls stats::optim or stats::lm.fit.

.dc_native_symbols_available = function(){
	all(vapply(c("_EDI_dep_cens_unbounded_likelihood_code_cpp", "_EDI_dep_cens_log_time_ols_start_cpp"),
		function(sym) tryCatch({ getNativeSymbolInfo(sym, PACKAGE = "EDI"); TRUE }, error = function(e) FALSE),
		logical(1)))
}

.dc_verdict = function(X, log_time, dead){
	code = EDI:::dep_cens_unbounded_likelihood_code_cpp(X, exp(log_time), as.numeric(dead))
	c("none", "censoring", "event")[code + 1L]
}

.dc_stop_if_called = function(name) function(...) stop(name, " must not be called by the dep-cens fit")

.dc_design = function(time, dead, w){
	des = DesignFixedBernoulli$new(n = length(time), response_type = "survival", prob_T = 0.5, verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(row.names = seq_along(time)))
	des$assign_w_to_all_subjects(w_precomputed = as.numeric(w))
	des$add_all_subject_responses(ys = ifelse(dead == 1, time, NA),
		y_Ls = ifelse(dead == 1, NA, time), y_Rs = ifelse(dead == 1, NA, Inf))
	des
}

# Sleuth3::ex0431 (Sleuth3 1.0-6, GPL (>= 2)); same data as test-dep-cens-transform-no-covariate-tied-censoring.R.
.dc_ex0431_native = list(
	time = c(2, 6, 8, 10, 12, 12, 14, 14, 14, 16, 16, 16, 18, 18, 18, 20, 22, 22, 26, 34, 36, 38, 40, 48,
		2, 2, 4, 4, 4, 6, 6, 8, 10, 10, 12, 14, 16, 16, 16, 18, 20, 22, 32, 36, 46, 46, 48, 48, 58, 58,
		66, 72, 72, 82, 122, 122, 122, 122),
	w = rep(c(0L, 1L), c(24L, 34L)),
	dead = rep(c(1L, 0L), c(55L, 3L))
)

test_that("native unbounded-likelihood check keeps the former verdicts (r < p feasibility solve)", {
	skip_if_not(.dc_native_symbols_available(), "installed EDI lacks the native dep-cens pre-check")
	local_mocked_bindings(optim = .dc_stop_if_called("stats::optim"), .package = "stats")
	d = .dc_ex0431_native
	X = cbind(1, d$w)
	expect_identical(.dc_verdict(X, log(d$time), d$dead), "censoring")
	# A treated death after 122: the censoring line cannot sit above it.
	t2 = d$time; t2[54] = 130
	expect_identical(.dc_verdict(X, log(t2), d$dead), "none")
	# With a covariate column the censored rows still fit exactly (rank 1 < p = 3), and the system stays feasible.
	x3 = seq(-1, 1, length.out = 58)
	expect_identical(.dc_verdict(cbind(X, x3), log(d$time), d$dead), "censoring")
	# Event model: the only deaths are two subjects that [1, w] fits exactly, every censored time below its line.
	dead_e = rep(0, 10); dead_e[c(1, 6)] = 1
	w_e = rep(0:1, each = 5)
	lt_e = c(3, 1, 2, 0.5, 2.9, 4, 3.9, 1, 2, 3)
	expect_identical(.dc_verdict(cbind(1, w_e), lt_e, dead_e), "event")
	lt_e[2] = 3.5
	expect_identical(.dc_verdict(cbind(1, w_e), lt_e, dead_e), "none")
})

test_that("native unbounded-likelihood check keeps the former verdicts (r = p) and tolerance boundary", {
	skip_if_not(.dc_native_symbols_available(), "installed EDI lacks the native dep-cens pre-check")
	local_mocked_bindings(optim = .dc_stop_if_called("stats::optim"), .package = "stats")
	# r = p: three censored rows fit exactly by three columns; the dead rows sit below the line by 0.5 + |N(0,1)|.
	Xp = cbind(1, rep(c(0, 1), 10), seq(-2, 2, length.out = 20))
	beta = c(log(200), 0.1, 0.2)
	dead = c(0, 0, 0, rep(1, 17))
	line = drop(Xp %*% beta)
	lt = line - c(0, 0, 0, 0.5 + abs(sin(4:20)))
	expect_identical(.dc_verdict(Xp, lt, dead), "censoring")
	tol = 1e-7 * max(abs(lt[-(1:3)]))
	for (case in list(list(gap = 0.01, v = "none"), list(gap = 0.5 * tol, v = "censoring"), list(gap = 10 * tol, v = "none"))) {
		lt2 = lt; lt2[10] = line[10] + case$gap
		expect_identical(.dc_verdict(Xp, lt2, dead), case$v)
	}
	# r < p, the feasible set shrinks to one point: one censored row at x = 0 and dead rows at x = -1, 1 pin the
	# slope from both sides. eps > 0 pushes the right one above every line through the censored point by eps / 2
	# at best; tol = 1e-7 * max(1, |b|). Past the boundary the event model fires instead: its two rows are fit
	# exactly (r = p) with intercept eps / 2 >= the censored log-time 0.
	Xb = rbind(c(1, 0), c(1, -1), c(1, 1))
	expected = c(`0` = "censoring", `1e-09` = "censoring", `1e-07` = "censoring", `1.9e-07` = "censoring",
		`2.1e-07` = "event", `1e-06` = "event", `-1e-06` = "censoring")
	for (eps in as.numeric(names(expected))) {
		expect_identical(.dc_verdict(Xb, c(0, -1, 1 + eps), c(0, 1, 1)), expected[[as.character(eps)]], info = format(eps))
	}
})

test_that("the class reports the same reason and fits without stats::optim or stats::lm.fit", {
	skip_if_not(.dc_native_symbols_available(), "installed EDI lacks the native dep-cens pre-check")
	local_mocked_bindings(optim = .dc_stop_if_called("stats::optim"), lm.fit = .dc_stop_if_called("stats::lm.fit"),
		.package = "stats")
	d = .dc_ex0431_native
	inf = InferenceSurvivalDepCensTransformRegr$new(.dc_design(d$time, d$dead, d$w), verbose = FALSE)
	est = suppressWarnings(inf$compute_estimate(), classes = "edi_nonestimable_estimate_warning")
	expect_true(is.na(est))
	expect_identical(inf$get_nonestimable_reason(), "dep_cens_censoring_times_fit_exactly")

	# An ordinary design reaches the multistart (whose OLS starts are native) and gives a finite estimate.
	set.seed(11)
	w = rep(0:1, 20)
	time = round(exp(rnorm(40, 3 + 0.3 * w, 0.8)), 2)
	dead = rbinom(40, 1, 0.7)
	inf2 = InferenceSurvivalDepCensTransformRegr$new(.dc_design(time, dead, w), verbose = FALSE)
	expect_true(is.finite(inf2$compute_estimate()))
})

test_that("native OLS start matches stats::lm.fit and returns NA where lm.fit aliases a column", {
	skip_if_not(.dc_native_symbols_available(), "installed EDI lacks the native dep-cens pre-check")
	set.seed(3)
	X = cbind(1, rbinom(50, 1, 0.5), rnorm(50, 50, 10), rnorm(50, 1000, 30))
	y = rexp(50) * 10
	expect_equal(as.numeric(EDI:::dep_cens_log_time_ols_start_cpp(X, y)),
		as.numeric(stats::lm.fit(X, log(y))$coefficients), tolerance = 1e-12)
	expect_true(all(is.na(EDI:::dep_cens_log_time_ols_start_cpp(cbind(X, 2 * X[, 3]), y))))
	expect_true(all(is.na(EDI:::dep_cens_log_time_ols_start_cpp(cbind(X, 0), y))))
	y0 = y; y0[1] = 0
	expect_true(all(is.na(EDI:::dep_cens_log_time_ols_start_cpp(X, y0))))
})
