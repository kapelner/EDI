library(testthat)
library(EDI)

# v1.1.0-TODO-329: the exhaustive Greedy swap search (greedy_pairwise_swap_engine.h) used to scan every
# (treated, control) pair twice in a round with a near tie: once for the minimum, once more for the lowest
# subject pair inside the tie window (v1.0.7-TODO-26). It now keeps the pairs that can still fall in the window
# during the one scan. That must not change a single draw. These digests were taken from the two-scan build
# (2026-12-15) on fixtures with heavily tied covariates, where most rounds have a near tie, at both arm sizes
# and both objectives; the one-scan build reproduced all of them.

greedy_near_tie_X = function(n, discrete) {
	set.seed(20261215)
	if (discrete) {
		data.frame(w = round(stats::rnorm(n, 25, 3), 0), a = sample(6:9, n, replace = TRUE), s = stats::rbinom(n, 1, 0.5))
	} else {
		data.frame(x1 = stats::rnorm(n), x2 = stats::rnorm(n), x3 = stats::rbinom(n, 1, 0.5))
	}
}

greedy_near_tie_digest = function(n, discrete, prob_T, objective) {
	des = DesignFixedGreedy$new(response_type = "continuous", n = n, prob_T = prob_T, objective = objective,
		seed = 11L, verbose = FALSE)
	des$add_all_subjects_to_experiment(greedy_near_tie_X(n, discrete))
	W = des$draw_ws_according_to_design(30L)
	digest::digest(paste(as.integer(W), collapse = ""), algo = "sha256", serialize = FALSE)
}

GREEDY_NEAR_TIE_DIGESTS = list(
	list(n = 60L, discrete = TRUE, prob_T = 0.5, objective = "mahal_dist",
		digest = "14c08c6aec0a71c111b4396d754e671315cbe0800fa27ae47b7d4c76769f360f"),  # 94 search rounds over the 30 draws, 48 with a near tie
	list(n = 60L, discrete = TRUE, prob_T = 0.5, objective = "abs_sum_diff",
		digest = "2f95f8e47d02822289badc6fea5255bda606f15a22d5cf004459345c924c1bd9"),  # 91 search rounds over the 30 draws, 50 with a near tie
	list(n = 60L, discrete = TRUE, prob_T = 0.3, objective = "mahal_dist",
		digest = "8bd39d9a2fce7208df3591f78037c432fe7b17bbacfe1279d1c3b3ee8a4627a3"),  # 93 search rounds over the 30 draws, 51 with a near tie
	list(n = 60L, discrete = TRUE, prob_T = 0.3, objective = "abs_sum_diff",
		digest = "4ba8e9d974cda204930e7fa76714afa04acad429cbbdc31b8dda995ff69f2633"),  # 92 search rounds over the 30 draws, 47 with a near tie
	list(n = 60L, discrete = FALSE, prob_T = 0.5, objective = "mahal_dist",
		digest = "df06d0b7987a4ae509244249735fb7beb0c2ec9be97453188457a15322fba2ad"),  # 114 search rounds over the 30 draws, 0 with a near tie
	list(n = 60L, discrete = FALSE, prob_T = 0.5, objective = "abs_sum_diff",
		digest = "3d63286a4062f83eb167b8821ff6024daca367ac749ea6b0da392736fe8bc4d8"),  # 122 search rounds over the 30 draws, 0 with a near tie
	list(n = 120L, discrete = TRUE, prob_T = 0.5, objective = "mahal_dist",
		digest = "5773396f167f33e9f429fd0986d6f51b6241399089a44bb9a88a7ee6abbaca00"),  # 125 search rounds over the 30 draws, 65 with a near tie
	list(n = 120L, discrete = TRUE, prob_T = 0.5, objective = "abs_sum_diff",
		digest = "7543217ec867726f8478107e56c179b25dcf579abac7ba36b6d0318233bc8a68")  # 125 search rounds over the 30 draws, 69 with a near tie
)

test_that("exhaustive Greedy draws with near-tied swaps match the two-scan digests", {
	skip_on_cran()
	skip_if_not_installed("digest")
	for (case in GREEDY_NEAR_TIE_DIGESTS) {
		got = greedy_near_tie_digest(case$n, case$discrete, case$prob_T, case$objective)
		expect_identical(got, case$digest,
			label = sprintf("n = %d, discrete = %s, prob_T = %g, %s", case$n, case$discrete, case$prob_T, case$objective))
	}
})
