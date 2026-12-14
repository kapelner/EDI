# v1.0.7-TODO-218 (part a): on heavily tied (ordinal / count) responses the
# InferenceAllSimpleWilcox asymptotic / Wald CI came straight from
# stats::wilcox.test(conf.int = TRUE, exact = FALSE), whose uniroot(tol = 1e-4)
# lands a hair on either side of the lattice jump of the rank-sum step function:
# [2.1e-05, 0.99997] around a Hodges-Lehmann estimate of 0, sometimes inverted.
# The class now inverts the step function exactly on tied data (bounds are order
# statistics of the pairwise differences), so every CI contains the HL estimate
# and has lower <= upper; untied results are unchanged.

simple_wilcox_tied_ci_fixture = function(seed, response_type, n = 200L){
	set.seed(seed)
	des = DesignFixedBernoulli$new(n = n, response_type = response_type, verbose = FALSE)
	X = data.frame(x1 = rnorm(n))
	des$add_all_subjects_to_experiment(X)
	des$assign_w_to_all_subjects()
	w = des$get_w()
	y = switch(response_type,
		ordinal = as.integer(cut(0.4 * w + X$x1 + rlogis(n), c(-Inf, -1, 0.5, 2, Inf))),
		count = stats::rpois(n, exp(0.3 + 0.3 * w + 0.3 * X$x1)),
		continuous = 0.7 * w + rnorm(n)
	)
	des$add_all_subject_responses(y)
	InferenceAllSimpleWilcox$new(des, verbose = FALSE)
}

test_that("Wilcox CI contains the HL estimate and is ordered on tied ordinal and count data", {
	for (response_type in c("ordinal", "count")) {
		for (seed in 1:25) {
			inf = simple_wilcox_tied_ci_fixture(seed, response_type)
			est = inf$compute_estimate()
			for (alpha in c(0.05, 0.1)) {
				ci = edi_result_strip(inf$compute_ci(alpha = alpha, procedure = edi_wald()))
				info = sprintf("%s seed %d alpha %.2f: est %g, CI [%g, %g]", response_type, seed, alpha, est, ci[1], ci[2])
				expect_true(all(is.finite(ci)), info = info)
				expect_lte(ci[1], ci[2])
				expect_lte(ci[1], est)
				expect_gte(ci[2], est)
			}
			expect_identical(edi_result_strip(inf$compute_ci(procedure = edi_wald())), edi_result_strip(inf$compute_ci(procedure = edi_wald())))
		}
	}
})

test_that("tied-data Wilcox CI bounds are pairwise differences on the same jump stats::wilcox.test finds", {
	# stats::wilcox.test's uniroot(tol = 1e-4) bound is within 1e-4 of the exact
	# jump; the exact bound is the pairwise difference at that jump (here an integer).
	for (seed in 1:10) {
		inf = simple_wilcox_tied_ci_fixture(seed, "ordinal")
		y = inf$.__enclos_env__$private$y
		w = inf$.__enclos_env__$private$w
		yT = y[w == 1]; yC = y[w == 0]
		ci = edi_result_strip(inf$compute_ci(procedure = edi_wald()))
		ref = suppressWarnings(stats::wilcox.test(yT, yC, conf.int = TRUE, exact = FALSE)$conf.int)
		expect_lt(max(abs(ci - as.numeric(ref))), 2e-4)
		expect_equal(ci, round(ci))
		expect_true(all(ci %in% as.numeric(outer(yT, yC, "-"))))
	}
})

test_that("exact step inversion agrees with brute-force order statistics and the large-N bisection path", {
	set.seed(218)
	x = sample(0:6, 2500, TRUE); y = sample(0:5, 2100, TRUE)
	k = c(1, 17, 2625000, 5249999, 5250000)
	expect_equal(EDI:::wilcox_pairwise_diff_order_stats(x, y, k), sort(as.numeric(outer(x, y, "-")))[k])
	x = rnorm(2500); y = rnorm(2100)
	expect_identical(EDI:::wilcox_pairwise_diff_order_stats(x, y, k), sort(as.numeric(outer(x, y, "-")))[k])
	# untied data: same interval as stats::wilcox.test up to its uniroot tolerance
	for (s in 1:20) {
		set.seed(s)
		x = rnorm(30, 0.4); y = rnorm(25)
		expect_lt(max(abs(EDI:::wilcox_rank_sum_step_ci(x, y, alpha = 0.1) -
			stats::wilcox.test(x, y, conf.int = TRUE, exact = FALSE, conf.level = 0.9)$conf.int)), 1e-4)
	}
})

test_that("untied continuous Wilcox results are unchanged by the tied-data fix", {
	# Values pinned on 2026-12-02 before the fix (stats::wilcox.test interval).
	pinned = list(
		`11` = c(0.022387005677, -0.443492684960, 0.574152600961, -0.366627722065, 0.447230734502, 0.968945817451),
		`22` = c(0.571948944557, -0.027618717723, 1.172131643516, 0.074773142769, 1.049034837346, 0.055784995251),
		`33` = c(0.675468666499, 0.068735182051, 1.177415550620, 0.139441593870, 1.071085068961, 0.022048211279)
	)
	for (s in names(pinned)) {
		set.seed(as.integer(s))
		n = 50L
		des = DesignFixedBernoulli$new(n = n, response_type = "continuous", verbose = FALSE)
		des$add_all_subjects_to_experiment(data.frame(x = rnorm(n)))
		des$assign_w_to_all_subjects()
		des$add_all_subject_responses(0.7 * des$get_w() + rnorm(n))
		inf = InferenceAllSimpleWilcox$new(des, verbose = FALSE)
		got = c(inf$compute_estimate(), edi_result_strip(inf$compute_ci(procedure = edi_wald())),
			edi_result_strip(inf$compute_ci(alpha = 0.1, procedure = edi_wald())), edi_result_strip(inf$compute_pval(procedure = edi_wald())))
		# v1.1.0-TODO-292 named the intervals ("2.5%"/"97.5%"); the pinned values are unchanged.
		# The interval endpoints come from a uniroot() inversion (tol ~1e-4), whose iteration path moves with the
		# compiler / BLAS: the CI legs land ~3e-5 off the values pinned here, so compare at that solver tolerance.
		expect_equal(unname(got), pinned[[s]], tolerance = 1e-4)
	}
})
