# v1.1.0-TODO-303 (DECISION-v1.0.7-TODO-64 / 64b): InferenceIncidKKNewcombeRiskDiff uses real Newcombe
# Method 10 intervals for its two parts (paired for the matched pairs, independent for the reservoir),
# joined by MOVER with weights from the variances backed out of the 95% intervals, and a Wald p-value
# that inverts the interval. Checks the C++ kernels against R reimplementations and the class against
# the kernels, the p-value / interval duality and the single-part fallbacks.

# The native symbol, not the R wrapper: RcppExports.R can be newer than the loaded EDI.so.
skip_if_not(exists("_EDI_kk_newcombe_mover_cpp", envir = asNamespace("EDI"), inherits = FALSE),
	"the loaded EDI library predates the KK Newcombe MOVER kernels (needs a rebuild)")

kk_nc_wilson = function(x, n, z) {
	p = x / n
	h = z * sqrt(z^2 + 4 * n * p * (1 - p))
	c(max(0, (2 * n * p + z^2 - h) / (2 * (n + z^2))), min(1, (2 * n * p + z^2 + h) / (2 * (n + z^2))))
}

kk_nc_paired_r = function(a, b, c, d, alpha) {
	z = stats::qnorm(1 - alpha / 2); n = a + b + c + d
	p1 = (a + b) / n; p2 = (a + c) / n
	w1 = kk_nc_wilson(a + b, n, z); w2 = kk_nc_wilson(a + c, n, z)
	den = (a + b) * (c + d) * (a + c) * (b + d)
	phi = if (den > 0) (a * d - b * c) / sqrt(den) else 0
	dl1 = p1 - w1[1]; du1 = w1[2] - p1; dl2 = p2 - w2[1]; du2 = w2[2] - p2
	c(max(-1, p1 - p2 - sqrt(max(0, dl1^2 - 2 * phi * dl1 * du2 + du2^2))),
		min(1, p1 - p2 + sqrt(max(0, dl2^2 - 2 * phi * dl2 * du1 + du1^2))))
}

kk_nc_design = function(seed, n = 60, p = 0.4) {
	set.seed(seed)
	des = DesignSeqOneByOneKK14$new(n = n, response_type = "incidence", verbose = FALSE)
	for (i in seq_len(n)) des$add_one_subject_to_experiment_and_assign(data.frame(x1 = rnorm(1), x2 = rnorm(1)))
	des$add_all_subject_responses(rbinom(n, 1, p))
	des
}

test_that("paired Method 10 kernel matches an R reimplementation", {
	set.seed(3)
	for (k in 1:200) {
		t4 = as.numeric(stats::rmultinom(1, sample(5:80, 1), stats::runif(4)))
		expect_equal(EDI:::newcombe_paired_ci_cpp(t4[1], t4[2], t4[3], t4[4], 0.05),
			kk_nc_paired_r(t4[1], t4[2], t4[3], t4[4], 0.05), tolerance = 1e-8)
	}
})

test_that("MOVER kernel matches a hand computation and reduces to one part when the other is empty", {
	z = stats::qnorm(0.975)
	pm = kk_nc_paired_r(12, 7, 4, 17, 0.05)
	pr = EDI:::newcombe_independent_ci_cpp(3, 5, 1, 4, 0.05)
	tm = (7 - 4) / 40; tr = 3 / 5 - 1 / 4
	vm = ((pm[2] - pm[1]) / (2 * z))^2; vr = ((pr[2] - pr[1]) / (2 * z))^2
	w = (1 / vm) / (1 / vm + 1 / vr); est = w * tm + (1 - w) * tr
	res = EDI:::kk_newcombe_mover_cpp(12, 7, 4, 17, 3, 5, 1, 4, 0.05)
	expect_equal(res$estimate, est, tolerance = 1e-8)
	expect_equal(res$se, sqrt(vm * vr / (vm + vr)), tolerance = 1e-8)
	expect_equal(c(res$lower, res$upper),
		c(est - sqrt(w^2 * (tm - pm[1])^2 + (1 - w)^2 * (tr - pr[1])^2),
			est + sqrt(w^2 * (pm[2] - tm)^2 + (1 - w)^2 * (pr[2] - tr)^2)), tolerance = 1e-8)
	only_m = EDI:::kk_newcombe_mover_cpp(5, 4, 2, 9, 0, 0, 0, 0, 0.05)
	expect_equal(c(only_m$lower, only_m$upper), EDI:::newcombe_paired_ci_cpp(5, 4, 2, 9, 0.05))
	only_r = EDI:::kk_newcombe_mover_cpp(0, 0, 0, 0, 3, 6, 1, 5, 0.05)
	expect_equal(c(only_r$lower, only_r$upper), EDI:::newcombe_independent_ci_cpp(3, 6, 1, 5, 0.05))
})

test_that("the class's Wald CI and p-value are the MOVER interval and its inversion", {
	inf = InferenceIncidKKNewcombeRiskDiff$new(kk_nc_design(1))
	est = inf$compute_estimate()
	cnt = environment(inf$compute_estimate)$private$cached_values$newcombe_counts
	kern = EDI:::kk_newcombe_mover_cpp(cnt$a, cnt$b, cnt$c, cnt$d, cnt$xT, cnt$nT, cnt$xC, cnt$nC, 0.05)
	expect_equal(est, kern$estimate)
	expect_equal(as.numeric(inf$compute_ci(procedure = edi_wald())), c(kern$lower, kern$upper))
	expect_equal(as.numeric(inf$compute_se(procedure = edi_wald())), kern$se)
	for (alpha in c(0.05, 0.1)) {
		ci = as.numeric(inf$compute_ci(procedure = edi_wald(), alpha = alpha))
		for (b in ci) expect_equal(as.numeric(inf$compute_pval(procedure = edi_wald(), delta = b)), alpha, tolerance = 1e-8)
	}
	p2 = as.numeric(inf$compute_pval(procedure = edi_wald()))
	pg = as.numeric(inf$compute_pval(procedure = edi_wald(), alternative = "greater"))
	pl = as.numeric(inf$compute_pval(procedure = edi_wald(), alternative = "less"))
	expect_equal(if (est > 0) pg else pl, p2 / 2, tolerance = 1e-10)
	expect_equal(pg + pl, 1, tolerance = 1e-10)
})

test_that("an outcome with no events gives a finite interval around 0 and p-value 1", {
	inf = InferenceIncidKKNewcombeRiskDiff$new(kk_nc_design(6, n = 40, p = 0))
	expect_equal(inf$compute_estimate(), 0)
	ci = as.numeric(inf$compute_ci(procedure = edi_wald()))
	expect_true(all(is.finite(ci)) && ci[1] < 0 && ci[2] > 0)
	expect_equal(as.numeric(inf$compute_pval(procedure = edi_wald())), 1)
})
