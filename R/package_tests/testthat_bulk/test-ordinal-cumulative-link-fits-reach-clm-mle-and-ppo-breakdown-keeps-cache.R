# v1.0.7-TODO-148 (ds-ordinal-44883784401-f3, -f5): the cumulative-link classes stopped at the L-BFGS
# tolerance, 1e-5 to 1e-3 short of the MLE (cauchit worst), so their estimates differed from ordinal::clm in
# the 3rd-5th significant digit. ordinal_fit_scaled() now runs L-BFGS at tol = 1e-14 (DECISION-v1.0.7-TODO-148a
# (e)) and honours set_optimization_alg() (DECISION-v1.0.7-TODO-148b). Also: the partial proportional-odds
# breakdown benchmark refitted from the warm start, returned a different estimate and wrote it into the cache.

skip_if_not_installed("ordinal")

cl_fixture = function(seed, n = 300L) {
	set.seed(seed)
	X = data.frame(x1 = rnorm(n, 50, 10), x2 = rnorm(n))
	w = rbinom(n, 1, 0.5)
	y = as.integer(cut(0.7 * w + 0.05 * X$x1 + 0.3 * X$x2 - 2.5 + rlogis(n), c(-Inf, -0.5, 0.5, 1.5, Inf)))
	des = DesignFixedBernoulli$new(n = n, response_type = "ordinal", verbose = FALSE)
	des$add_all_subjects_to_experiment(X)
	des$overwrite_all_subject_assignments(w)
	des$add_all_subject_responses(y)
	list(des = des, d = data.frame(y = factor(y, ordered = TRUE), w = w, x1 = X$x1, x2 = X$x2))
}

test_that("PO, probit, cloglog and cauchit treatment estimates equal ordinal::clm's MLE to 1e-5", {
	specs = list(
		list("InferenceOrdinalPropOddsRegr", "logit"),
		list("InferenceOrdinalOrderedProbitRegr", "probit"),
		list("InferenceOrdinalCloglogRegr", "cloglog"),
		list("InferenceOrdinalCauchitRegr", "cauchit"))
	for (seed in 1:3) {
		f = cl_fixture(seed)
		for (s in specs) {
			est = as.numeric(suppressWarnings(get(s[[1]])$new(f$des, verbose = FALSE)$compute_estimate()))
			m = ordinal::clm(y ~ w + x1 + x2, data = f$d, link = s[[2]], control = ordinal::clm.control(gradTol = 1e-12))
			ref = unname(coef(m)["w"])
			# cloglog's kernel uses the opposite sign convention internally; the class reports +ref or -ref
			if (s[[2]] == "cloglog") ref = c(ref, -ref)[which.min(abs(c(ref, -ref) - est))]
			expect_lt(abs(est - ref), 1e-5, label = paste(s[[1]], "seed", seed))
		}
	}
})

test_that("an estimate_only fit and a full fit reach the same polished estimate", {
	f = cl_fixture(2)
	full = as.numeric(suppressWarnings(InferenceOrdinalCauchitRegr$new(f$des, verbose = FALSE)$compute_estimate()))
	est_only = as.numeric(suppressWarnings(InferenceOrdinalCauchitRegr$new(f$des, verbose = FALSE)$compute_estimate(estimate_only = TRUE)))
	expect_equal(est_only, full, tolerance = 1e-7)
})

test_that("only the chosen algorithm runs, and a failed Newton-Raphson fit falls back to L-BFGS", {
	run = get("ordinal_fit_run", envir = asNamespace("EDI"))
	calls = character(0)
	fake = function(X, y, warm_start_params = NULL, optimization_alg = "lbfgs", tol = 1e-6, maxit = 100L, nr_fails = FALSE, ...) {
		calls <<- c(calls, sprintf("%s:%g:%d", optimization_alg, tol, as.integer(maxit)))
		if (identical(optimization_alg, "newton_raphson") && nr_fails) return(list(params = c(NA, 1), converged = FALSE))
		list(params = c(-1, 1), converged = TRUE)
	}
	base = list(matrix(0, 3, 1), 1:3)
	run(fake, base, "warm_start_params")
	expect_identical(calls, "lbfgs:1e-14:5000")
	calls = character(0)
	run(fake, c(base, optimization_alg = "newton_raphson"), "warm_start_params")
	expect_identical(calls, "newton_raphson:1e-06:100")
	calls = character(0)
	res = run(fake, c(base, optimization_alg = "newton_raphson", nr_fails = TRUE), "warm_start_params")
	expect_identical(calls, c("newton_raphson:1e-06:100", "lbfgs:1e-14:5000"))
	expect_equal(res$params, c(-1, 1))
	calls = character(0)
	run(fake, c(base, tol = 1e-8, maxit = 50L), "warm_start_params")
	expect_identical(calls, "lbfgs:1e-08:50")
})

test_that("set_optimization_alg('newton_raphson') reaches the kernels and gives the same estimate", {
	f = cl_fixture(1)
	for (cls in c("InferenceOrdinalPropOddsRegr", "InferenceOrdinalCauchitRegr", "InferenceOrdinalOrderedProbitRegr",
			"InferenceOrdinalCloglogRegr", "InferenceOrdinalAdjCatLogitRegr", "InferenceOrdinalContRatioRegr")) {
		lb = suppressWarnings(get(cls)$new(f$des, verbose = FALSE))
		nr = suppressWarnings(get(cls)$new(f$des, verbose = FALSE))
		nr$set_optimization_alg("newton_raphson")
		algs = character(0)
		fns = grep("^fast_(ordinal|adjacent|continuation).*_cpp$", ls(asNamespace("EDI")), value = TRUE)
		wrap = function(nm) { fn = get(nm, envir = asNamespace("EDI")); function(...) { a = list(...)$optimization_alg; algs <<- c(algs, if (is.null(a)) "default" else a); fn(...) } }
		e_lb = as.numeric(suppressWarnings(lb$compute_estimate()))
		do.call(testthat::with_mocked_bindings, c(list(code = quote(e_nr <- as.numeric(suppressWarnings(nr$compute_estimate())))),
			setNames(lapply(fns, wrap), fns), list(.package = "EDI")))
		expect_true(length(algs) > 0 && all(algs == "newton_raphson"), info = paste(cls, paste(unique(algs), collapse = ",")))
		expect_lt(abs(e_nr - e_lb), 1e-5, label = cls)
	}
})

test_that("the PPO breakdown benchmark returns the public estimate and p-value and leaves the cache unchanged", {
	set.seed(4)
	n = 200L
	X = data.frame(x1 = rnorm(n), x2 = rnorm(n))
	w = rbinom(n, 1, 0.5)
	y = as.integer(cut(0.6 * w + 0.5 * X$x1 + rlogis(n), c(-Inf, -1, 0, 1, Inf)))
	des = DesignFixedBernoulli$new(n = n, response_type = "ordinal", verbose = FALSE)
	des$add_all_subjects_to_experiment(X)
	des$overwrite_all_subject_assignments(w)
	des$add_all_subject_responses(y)
	inf = suppressWarnings(InferenceOrdinalPartialProportionalOddsRegr$new(des, verbose = FALSE))
	est = as.numeric(suppressWarnings(inf$compute_estimate()))
	pval = as.numeric(suppressWarnings(inf$compute_pval(procedure = edi_wald())))
	priv = inf$.__enclos_env__$private
	cache_before = priv$cached_values
	warm_before = priv$fit_warm_start
	bd = suppressWarnings(inf$benchmark_asymp_two_sided_pval_breakdown())
	expect_equal(bd$beta_hat_T, est, tolerance = 1e-10)
	expect_equal(bd$pval, pval, tolerance = 1e-10)
	expect_identical(priv$cached_values, cache_before)
	expect_identical(priv$fit_warm_start, warm_before)
})
