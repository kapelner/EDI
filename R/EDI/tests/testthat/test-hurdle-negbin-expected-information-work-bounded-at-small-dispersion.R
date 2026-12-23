# v1.1.0-TODO-344: the expected information of the zero-truncated negative-binomial count part was an enumeration over
# y whose length grows like 1 + mu / theta (up to 1e6 terms per row). Null fits far from the estimate have their maximum
# at theta -> 0, so one interval of InferenceCountHurdleNegBin summed 1e8 terms. Long rows now use closed forms and one
# fixed-step quadrature. The work is counted by the kernel (`expected_information_terms`), so these tests do not
# depend on the machine. The likelihood itself is also checked there: floors on mu and on P(y > 0) made it forget the
# tested effect, so null fits stopped unconverged at an impossibly high likelihood. They need the C++ of this change and skip on an older build.

hnb_small_theta_data = function() {
	# positive counts of a calibration data set (n = 50, null, ~ 1) on which the gradient interval took 1.3e8 terms;
	# keep the row order, which decides (through rounding) how far theta runs
	list(
		y = c(2, 1, 5, 1, 1, 3, 4, 8, 3, 2, 1, 1, 1, 2, 3, 3, 1, 1, 2, 2, 4, 1, 4, 1, 2, 2, 3, 1, 1, 11, 4, 1, 1, 1, 3, 2, 1, 1, 2, 1, 3, 2, 5, 3),
		w = c(1, 0, 1, 0, 1, 1, 1, 1, 0, 1, 1, 1, 1, 1, 0, 1, 1, 0, 1, 0, 0, 0, 1, 1, 1, 0, 1, 1, 1, 1, 0, 1, 0, 0, 1, 1, 0, 0, 0, 0, 1, 0, 0, 0)
	)
}

hnb_unadjusted_inference = function(y, w) {
	des = DesignFixedBernoulli$new(n = length(y), response_type = "count", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x1 = seq_along(y)))
	des$overwrite_all_subject_assignments(w)
	des$add_all_subject_responses(y)
	suppressWarnings(InferenceCountHurdleNegBin$new(des, model_formula = ~ 1, verbose = FALSE))
}

hnb_skip_without_term_count = function(fit) {
	skip_if(is.null(fit$expected_information_terms), "installed EDI predates the expected-information work count")
}

test_that("null fits that run to theta -> 0 do a bounded amount of expected-information work", {
	d = hnb_small_theta_data()
	X = cbind(1, d$w)
	for (delta in c(-3, -1.45, 0, 2.5, 3.5, 4.5)) {
		fit = suppressWarnings(EDI:::fast_truncated_negbin_count_cpp(X, d$y, fixed_idx = 2L, fixed_values = delta))
		hnb_skip_without_term_count(fit)
		expect_gt(fit$expected_information_terms, 0)
		# the old enumeration took 5.8e6 (-3), 4.6e7 (3.5) and 3.4e7 (4.5); now about 8e3
		expect_lt(fit$expected_information_terms, 5e5)
	}
	# With theta held, the path does not matter: a few hundred terms per row and evaluation, whatever theta is.
	for (log_theta in log(c(1e-2, 1e-4, 1e-8))) {
		fit = suppressWarnings(EDI:::fast_truncated_negbin_count_cpp(X, d$y, warm_start_params = c(3, 0.2, log_theta),
			fixed_idx = c(1L, 3L), fixed_values = c(3, log_theta)))
		expect_equal(as.numeric(fit$params)[c(1L, 3L)], c(3, log_theta))
		expect_lt(fit$expected_information_terms, 1e6)
	}
})

test_that("the expected information at a small theta equals the full enumeration over y", {
	d = hnb_small_theta_data()
	X = cbind(1, d$w)
	for (theta in c(0.01, 0.003)) {
		fit = suppressWarnings(EDI:::fast_truncated_negbin_count_cpp(X, d$y, warm_start_params = c(3, 0.2, log(theta)),
			fixed_idx = c(1L, 3L), fixed_values = c(3, log(theta))))
		hnb_skip_without_term_count(fit)
		p = as.numeric(fit$params)
		expect_equal(p[c(1L, 3L)], c(3, log(theta)))
		info = matrix(0, 3L, 3L)
		for (arm in 0:1) {
			mu = exp(p[1L] + arm * p[2L])
			ys = seq_len(ceiling(40 * (1 + mu / theta)))
			pr = stats::dnbinom(ys, size = theta, mu = mu)
			pr = pr / -expm1(-theta * log1p(mu / theta))
			expect_equal(sum(pr), 1, tolerance = 1e-9)
			# E[-d^2 log f] = Var(score): scores of the truncated density in (eta, log theta), written from the density
			lt = log1p(mu / theta)
			odds0 = exp(-theta * lt) / -expm1(-theta * lt)
			s_eta = ys - mu * (ys + theta) / (theta + mu) - odds0 * theta * mu / (theta + mu)
			s_lt = theta * (digamma(ys + theta) - digamma(theta) - lt + 1 - (ys + theta) / (theta + mu) +
				odds0 * (mu / (theta + mu) - lt))
			S = cbind(s_eta, arm * s_eta, s_lt)
			info = info + sum(d$w == arm) * crossprod(S, S * pr)
		}
		expect_equal(unname(fit$expected_information), unname(info), tolerance = 1e-7)
	}
})

test_that("null fits at theta -> 0 converge to the log-series limit of the likelihood", {
	d = hnb_small_theta_data()
	for (delta in c(-6.1, -3, -1.45, 2.5, 4.5)) {
		fit = suppressWarnings(EDI:::fast_truncated_negbin_count_cpp(cbind(1, d$w), d$y, fixed_idx = 2L, fixed_values = delta))
		hnb_skip_without_term_count(fit)
		# theta -> 0 with phi = mu / theta fixed: f(y) = (phi / (1 + phi))^y / (y log(1 + phi)); here the constrained maximum
		nll = function(a) {
			phi = exp(a + delta * d$w)
			-sum(d$y * (log(phi) - log1p(phi)) - log(d$y) - log(log1p(phi)))
		}
		limit = stats::optimize(nll, c(-20, 25), tol = 1e-10)$objective
		expect_true(fit$converged, info = paste("delta", delta))
		expect_equal(fit$neg_ll, limit, tolerance = 1e-7, info = paste("delta", delta))
	}
})

test_that("the gradient interval on that data set matches an independent likelihood", {
	skip_on_cran()
	d = hnb_small_theta_data()
	hnb_skip_without_term_count(EDI:::fast_truncated_negbin_count_cpp(cbind(1, d$w), d$y))
	inf = hnb_unadjusted_inference(c(d$y, rep(0, 6)), c(d$w, 0, 0, 0, 1, 1, 1))
	ci = suppressWarnings(as.numeric(edi_result_strip(inf$compute_ci(procedure = edi_asymp(test = "gradient")))))
	# Reference: base-R truncated NB likelihood (lgamma), nuisance parameters profiled by multistart Nelder-Mead,
	# numerical treatment score, p(delta) = 0.05 solved with uniroot.
	expect_equal(ci, c(-0.450799, 1.533013), tolerance = 1e-4)
})

test_that("likelihood tests are available when the full fit itself is at theta -> 0", {
	skip_on_cran()
	y = c(rep(1, 14), 2, 3, 9, 40, rep(1, 11), 2, 2, 5, 22, 90)
	w = rep(0:1, c(18, 16))
	fit = suppressWarnings(EDI:::fast_truncated_negbin_count_cpp(cbind(1, w), y))
	hnb_skip_without_term_count(fit)
	expect_true(fit$converged)
	expect_lt(fit$params[3L], -15)
	for (test in c("score", "lik_ratio", "gradient")) {
		inf = hnb_unadjusted_inference(c(y, rep(0, 6)), c(w, 0, 0, 0, 1, 1, 1))
		p = suppressWarnings(as.numeric(edi_result_strip(inf$compute_pval(procedure = edi_asymp(test = test)))))
		expect_true(is.finite(p) && p > 0 && p < 1, info = test)
	}
})
