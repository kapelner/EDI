library(testthat)
library(EDI)

# InferenceIncidExtendedRobins(block_variance_divisor = ): "h" (default) is the published estimator;
# "h-1" divides each block's two binomial variance terms by h - 1 (h = subjects per arm).

robins_divisor_design = function(n, block_size, seed, p = 0.4) {
	set.seed(seed)
	des = DesignFixedBlocking$new(n = n, response_type = "incidence",
		m = rep(seq_len(n / block_size), each = block_size), verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x = rnorm(n)))
	des$assign_w_to_all_subjects()
	des$add_all_subject_responses(rbinom(n, 1, p))
	des
}

robins_se_by_hand = function(des, divisor) {
	y = des$get_y(); w = des$get_w(); m = des$get_block_ids(); n = length(y)
	V = mean(vapply(split(seq_len(n), m), function(i) {
		h = length(i) / 2; p = c(sum(y[i] * w[i]), sum(y[i] * (1 - w[i]))) / h
		m1 = max(p); m0 = min(p); k = if (divisor == "h") h else h - 1
		(m1 * (1 - m1) + m0 * (1 - m0)) / k + ((2 * m0 - m1) * (1 - m1) - m0 * (1 - m0)) / (2 * h)
	}, 1)) / length(unique(m))
	q = c(mean(y[w == 1]), mean(y[w == 0]))
	sqrt(V + sum(q * (1 - q)) / n)
}
robins_se = function(inf) inf$.__enclos_env__$private$get_standard_error()

test_that("the default is the published estimator and h-1 matches the formula computed by hand", {
	for (block_size in c(4L, 8L, 20L)) for (seed in 1:5) {
		des = robins_divisor_design(40L, block_size, seed)
		default = robins_se(InferenceIncidExtendedRobins$new(des))
		expect_identical(default, robins_se(InferenceIncidExtendedRobins$new(des, block_variance_divisor = "h")))
		expect_equal(default, robins_se_by_hand(des, "h"), tolerance = 1e-12)
		corrected = robins_se(InferenceIncidExtendedRobins$new(des, block_variance_divisor = "h-1"))
		expect_equal(corrected, robins_se_by_hand(des, "h-1"), tolerance = 1e-12)
		expect_gte(corrected, default)
	}
})

test_that("the Wald interval and p-value use the h-1 standard error", {
	des = robins_divisor_design(40L, 4L, 1L)
	inf = InferenceIncidExtendedRobins$new(des, block_variance_divisor = "h-1")
	est = inf$compute_estimate(); se = robins_se(inf)
	expect_equal(as.numeric(edi_result_strip(inf$compute_ci(procedure = edi_wald()))), est + c(-1, 1) * qnorm(0.975) * se, tolerance = 1e-10)
	expect_equal(as.numeric(edi_result_strip(inf$compute_pval(procedure = edi_wald()))), 2 * pnorm(-abs(est / se)), tolerance = 1e-10)
})

test_that("h-1 is refused on matched pairs, the default is not, and unknown values error", {
	pairs = robins_divisor_design(20L, 2L, 3L)
	expect_error(InferenceIncidExtendedRobins$new(pairs, block_variance_divisor = "h-1"), "at least 4 subjects")
	expect_true(is.finite(robins_se(InferenceIncidExtendedRobins$new(pairs))))
	des = robins_divisor_design(40L, 4L, 1L)
	for (bad in list("n", "h-", NULL, NA_character_, 1, c("h", "h-1")))
		expect_error(InferenceIncidExtendedRobins$new(des, block_variance_divisor = bad), "block_variance_divisor")
})
