# v1.1.0-TODO-294, hc_sandwich_standard_errors_all_classes.md TODO-17: the per-unit score contributions of the
# zero-inflated / hurdle Poisson log-likelihood moved from R (zero_augmented_poisson_score_contributions(), deleted)
# to C++ (zero_augmented_poisson_score_contributions_cpp(), src/fast_zero_augmented_poisson.cpp). Its callers (the
# zero-augmented sandwich vcov / SE and the robust likelihood tests' score_contributions hook) now use the C++
# version, so it must reproduce the R version, guards included: lambda = exp(min(eta, 700)), the hurdle's
# 1 - exp(-lambda) and the ZIP's P(y = 0) floored at 1e-15. The R version is kept below, verbatim, as the reference.

edi_ns = asNamespace("EDI")
K = function(name) get(name, envir = edi_ns, inherits = FALSE)

zap_score_contributions_r_reference = function(params, X, Xzi, y, is_hurdle = FALSE) {
	p = ncol(X)
	q = ncol(Xzi)
	lambda = exp(pmin(as.numeric(X %*% params[seq_len(p)]), 700))
	pi = stats::plogis(as.numeric(Xzi %*% params[p + seq_len(q)]))
	score = matrix(0, nrow = nrow(X), ncol = p + q)
	is_zero = y == 0
	if (isTRUE(is_hurdle)) {
		if (any(is_zero)) {
			score[is_zero, p + seq_len(q)] = (1 - pi[is_zero]) * Xzi[is_zero, , drop = FALSE]
		}
		if (any(!is_zero)) {
			lambda_pos = lambda[!is_zero]
			denom = pmax(1 - exp(-lambda_pos), 1e-15)
			score[!is_zero, seq_len(p)] = (y[!is_zero] - lambda_pos / denom) * X[!is_zero, , drop = FALSE]
			score[!is_zero, p + seq_len(q)] = -pi[!is_zero] * Xzi[!is_zero, , drop = FALSE]
		}
	} else {
		if (any(is_zero)) {
			e0 = exp(-lambda[is_zero])
			A = pmax(pi[is_zero] + (1 - pi[is_zero]) * e0, 1e-15)
			score[is_zero, seq_len(p)] = -((1 - pi[is_zero]) * e0 * lambda[is_zero] / A) * X[is_zero, , drop = FALSE]
			score[is_zero, p + seq_len(q)] = (pi[is_zero] * (1 - pi[is_zero]) * (1 - e0) / A) * Xzi[is_zero, , drop = FALSE]
		}
		if (any(!is_zero)) {
			score[!is_zero, seq_len(p)] = (y[!is_zero] - lambda[!is_zero]) * X[!is_zero, , drop = FALSE]
			score[!is_zero, p + seq_len(q)] = -pi[!is_zero] * Xzi[!is_zero, , drop = FALSE]
		}
	}
	score
}

port_cases = local({
	set.seed(6007)
	n = 60
	X = cbind(1, rbinom(n, 1, 0.5), rnorm(n))
	Xzi = cbind(1, rnorm(n))
	y = ifelse(runif(n) < 0.3, 0, rpois(n, 2))
	list(
		ordinary = list(X = X, Xzi = Xzi, y = y, params = c(0.7, 0.3, -0.2, -0.6, 0.4)),
		# eta_count far below 0: lambda ~ 0, so the hurdle's 1 - exp(-lambda) hits its 1e-15 floor.
		tiny_lambda = list(X = X, Xzi = Xzi, y = y, params = c(-40, 0.3, 0, -0.6, 0.4)),
		# eta_count above 700 for some rows (the exp cap) and a zero part pushed to pi ~ 0 / 1.
		huge_eta = list(X = cbind(1, c(rep(800, 5), rep(0, n - 5))), Xzi = Xzi, y = y, params = c(0.5, 1, 40, 0)),
		saturated_zero = list(X = X, Xzi = Xzi, y = y, params = c(0.7, 0.3, -0.2, -60, 0)),
		all_zero = list(X = X, Xzi = Xzi, y = rep(0, n), params = c(0.7, 0.3, -0.2, -0.6, 0.4)),
		no_zero = list(X = X, Xzi = Xzi, y = y + 1, params = c(0.7, 0.3, -0.2, -0.6, 0.4))
	)
})

test_that("the C++ zero-augmented Poisson score contributions reproduce the former R implementation", {
	for (nm in names(port_cases)) {
		cs = port_cases[[nm]]
		for (is_hurdle in c(FALSE, TRUE)) {
			ref = suppressWarnings(zap_score_contributions_r_reference(cs$params, cs$X, cs$Xzi, cs$y, is_hurdle = is_hurdle))
			got = suppressWarnings(K("zero_augmented_poisson_score_contributions_cpp")(cs$params, cs$X, cs$Xzi, cs$y, is_hurdle))
			lab = paste(nm, if (is_hurdle) "hurdle" else "zip")
			expect_identical(dim(got), dim(ref), label = lab)
			expect_identical(is.finite(got), is.finite(ref), label = lab)
			fin = is.finite(ref)
			expect_equal(got[fin], ref[fin], tolerance = 1e-14, label = lab)
		}
	}
})

test_that("the C++ score contributions: integer y and the default is_hurdle, weights scale rows, bad input errors", {
	cs = port_cases$ordinary
	ref = zap_score_contributions_r_reference(cs$params, cs$X, cs$Xzi, cs$y)
	expect_equal(K("zero_augmented_poisson_score_contributions_cpp")(cs$params, cs$X, cs$Xzi, as.integer(cs$y)), ref, tolerance = 1e-14)
	w = rep(c(0, 1, 2.5), length.out = length(cs$y))
	expect_equal(K("zero_augmented_poisson_score_contributions_cpp")(cs$params, cs$X, cs$Xzi, cs$y, TRUE, weights = w),
		w * zap_score_contributions_r_reference(cs$params, cs$X, cs$Xzi, cs$y, TRUE), tolerance = 1e-14)
	expect_error(K("zero_augmented_poisson_score_contributions_cpp")(cs$params[-1], cs$X, cs$Xzi, cs$y), "params must have length")
	expect_error(K("zero_augmented_poisson_score_contributions_cpp")(cs$params, cs$X, cs$Xzi, cs$y[-1]), "y has")
	expect_error(K("zero_augmented_poisson_score_contributions_cpp")(cs$params, cs$X, cs$Xzi, cs$y, weights = 1:3), "weights must have")
})

test_that("the C++ score contributions are the per-unit gradients (numDeriv) and sum to the exported total score", {
	skip_if_not_installed("numDeriv")
	cs = port_cases$ordinary
	ll_i = function(par, is_hurdle) {
		lambda = exp(as.numeric(cs$X %*% par[1:3]))
		pz = plogis(as.numeric(cs$Xzi %*% par[4:5]))
		if (is_hurdle) ifelse(cs$y == 0, log(pz), log(1 - pz) + dpois(cs$y, lambda, log = TRUE) - log1p(-exp(-lambda)))
		else ifelse(cs$y == 0, log(pz + (1 - pz) * exp(-lambda)), log(1 - pz) + dpois(cs$y, lambda, log = TRUE))
	}
	for (is_hurdle in c(FALSE, TRUE)) {
		S = K("zero_augmented_poisson_score_contributions_cpp")(cs$params, cs$X, cs$Xzi, cs$y, is_hurdle)
		expect_equal(S, numDeriv::jacobian(function(par) ll_i(par, is_hurdle), cs$params), tolerance = 1e-7)
		expect_equal(colSums(S), as.numeric(K("get_zero_augmented_poisson_score_cpp")(cs$X, cs$y, cs$Xzi, cs$params, is_hurdle)),
			tolerance = 1e-8)
	}
})

test_that("the R implementation is gone and the zero-augmented callers use the C++ one", {
	expect_false(exists("zero_augmented_poisson_score_contributions", envir = edi_ns, inherits = FALSE))
	src = deparse(K("zero_augmented_hurdle_count_block_sandwich_se"))
	expect_true(any(grepl("zero_augmented_poisson_score_contributions_cpp", src, fixed = TRUE)))
})
