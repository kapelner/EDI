# v1.0.5 release cut (2026-12-06): finalize_comprehensive_study.R's rep-variation audit flagged 434 cells whose
# estimate is lattice-valued (Hodges-Lehmann on integer counts, risk differences on binary outcomes) although their
# p-values varied on every rep. The check now fingerprints each rep's deterministic results and fails a cell only when
# one fingerprint covers more than half of its reps; replayed data must still fail. Base R + data.table, no EDI.

find_cloud_finalize = function() {
	for (d in c(getwd(), dirname(getwd()), dirname(dirname(getwd())))) {
		top = tryCatch(suppressWarnings(system2("git", c("-C", shQuote(d), "rev-parse", "--show-toplevel"), stdout = TRUE, stderr = FALSE)), error = function(e) character())
		f = if (length(top)) file.path(top[1], "R", "package_tests", "cloud", "finalize_comprehensive_study.R") else ""
		if (nzchar(f) && file.exists(f)) return(f)
	}
	testthat::skip("finalize_comprehensive_study.R not found")
}

load_cloud_finalize = function() {
	env = new.env()
	suppressPackageStartupMessages(library(data.table))
	sys.source(find_cloud_finalize(), envir = env)
	env
}

# 20 reps of one cell: compute_estimate, an asymptotic p-value and a randomization p-value per rep.
toy_rows = function(estimate, pval, rand) data.table::data.table(
	response_type = "count", inference_class = "InferenceAllSimpleWilcox", dataset = "abalone", design = "Bernoulli",
	beta_T = "0", rep = rep(as.character(1:20), each = 3L), status = "ok",
	function_run = rep(c("compute_estimate", "compute_asymp_two_sided_pval", "compute_rand_two_sided_pval"), 20L),
	result_1 = as.character(c(rbind(estimate, pval, rand))), result_2 = NA_character_)

testthat::test_that("a constant lattice estimate passes when the rep's p-values vary", {
	fin = load_cloud_finalize()
	out = fin$rep_variation_check(toy_rows(estimate = rep(0, 20), pval = seq(0.05, 0.95, length.out = 20), rand = rep(1, 20)))
	testthat::expect_identical(nrow(out), 0L)
})

testthat::test_that("a small lattice of results passes when no value covers half the reps", {
	fin = load_cloud_finalize()
	lattice = rep(log(c(1, 2, 3, 1 / 2, 1 / 3)), 4L)
	testthat::expect_identical(nrow(fin$rep_variation_check(toy_rows(estimate = lattice, pval = exp(-abs(lattice)), rand = rep(1, 20)))), 0L)
})

testthat::test_that("data replayed on most reps fails", {
	fin = load_cloud_finalize()
	out = fin$rep_variation_check(toy_rows(estimate = c(rep(0.3, 11), seq(0.31, 0.39, by = 0.01)), pval = c(rep(0.2, 11), seq(0.21, 0.29, by = 0.01)), rand = rep(1, 20)))
	testthat::expect_identical(nrow(out), 1L)
	testthat::expect_identical(out$most_common, 11L)
})

testthat::test_that("replayed data fails even when the randomization p-value varies", {
	fin = load_cloud_finalize()
	out = fin$rep_variation_check(toy_rows(estimate = rep(0.3, 20), pval = rep(0.2, 20), rand = runif(20)))
	testthat::expect_identical(nrow(out), 1L)
	testthat::expect_identical(out$distinct, 1L)
})

testthat::test_that("cells with fewer than 10 reps holding a finite estimate are not judged", {
	fin = load_cloud_finalize()
	d = toy_rows(estimate = c(rep(0.3, 9), rep(NA, 11)), pval = rep(0.2, 20), rand = rep(1, 20))
	testthat::expect_identical(nrow(fin$rep_variation_check(d)), 0L)
})
