library(testthat)
library(EDI)

# Owner decision 2026-12-14: a right-censored two-arm rank test (log-rank in InferenceSurvivalKMDiff and
# InferenceSurvivalLogRank, G(1) in InferenceSurvivalGehanWilcox) that is undefined on the data returns NA
# with a reason and an edi_rank_test_unavailable_warning, two-sided and one-sided. Three cases:
#   only one arm has expected events (survdiff() reports chi-square 0 on 0 df, p = 1) -> "<test>_one_arm_expected_events";
#   no events at all (survdiff() gives NaN)                                           -> "<test>_no_events";
#   every event time takes everyone at risk (survdiff() stops: singular variance)       -> "<test>_null_variance_zero".

mk_design <- function(y, dead, w) {
	n <- length(y)
	des <- DesignSeqOneByOneBernoulli$new(n = n, response_type = "survival", verbose = FALSE)
	for (i in seq_len(n)) des$add_one_subject_to_experiment_and_assign(data.frame(x1 = i / 10))
	des$overwrite_all_subject_assignments(w)
	des$add_all_subject_responses(ifelse(dead == 1, y, NA_real_), ifelse(dead == 1, NA_real_, y), ifelse(dead == 1, NA_real_, Inf))
	des
}
w8 <- rep(c(0, 1), length.out = 8L)
datasets <- list(
	# controls censored at 1-4 before the treated deaths at 5-8: only the treated arm expects events
	one_arm_expected_events = list(y = c(1, 5, 2, 6, 3, 7, 4, 8), dead = as.integer(w8 == 1), w = w8,
		why = "Only one arm had expected events"),
	no_events = list(y = c(1, 5, 2, 6, 3, 7, 4, 8), dead = rep(0L, 8L), w = w8, why = "no events"),
	# everyone dies at one time: both arms expect events, hypergeometric variance d (N - d) / (N - 1) = 0
	null_variance_zero = list(y = rep(3, 8L), dead = rep(1L, 8L), w = w8, why = "null variance is 0")
)

expect_undefined_na <- function(expr, reason, why) {
	w <- NULL
	val <- withCallingHandlers(expr, edi_rank_test_unavailable_warning = function(cond) { w <<- cond; invokeRestart("muffleWarning") })
	expect_s3_class(w, "edi_rank_test_unavailable_warning")
	expect_identical(w$reason, reason)
	expect_match(conditionMessage(w), why, fixed = TRUE)
	val
}

for (case in names(datasets)) {
	d <- datasets[[case]]
	test_that(paste0("undefined rank tests are NA with a reason: ", case), {
		# InferenceSurvivalLogRank (two-sided and one-sided log-rank)
		inf <- suppressWarnings(InferenceSurvivalLogRank$new(mk_design(d$y, d$dead, d$w), verbose = FALSE))
		priv <- inf$.__enclos_env__$private
		r <- paste0("log_rank_", case)
		expect_true(is.na(expect_undefined_na(priv$compute_asymp_log_rank_two_sided_pval_for_treatment_effect_private(0), r, d$why)))
		expect_identical(priv$cached_values$procedure_failure_reason$rank_test, r)
		expect_true(is.na(expect_undefined_na(priv$unified_one_sided_pval("log_rank", 0, "greater"), r, d$why)$value))
		# InferenceSurvivalKMDiff (log-rank convenience p-value and one-sided log-rank)
		inf <- suppressWarnings(InferenceSurvivalKMDiff$new(mk_design(d$y, d$dead, d$w), verbose = FALSE))
		priv <- inf$.__enclos_env__$private
		expect_true(is.na(expect_undefined_na(priv$compute_asymp_log_rank_two_sided_pval_for_treatment_effect_private(0), r, d$why)))
		expect_true(is.na(expect_undefined_na(priv$unified_one_sided_pval("log_rank", 0, "less"), r, d$why)$value))
		# InferenceSurvivalGehanWilcox (two-sided G(1) and the one-sided native score test)
		inf <- suppressWarnings(InferenceSurvivalGehanWilcox$new(mk_design(d$y, d$dead, d$w), verbose = FALSE))
		priv <- inf$.__enclos_env__$private
		r <- paste0("gehan_wilcox_", case)
		expect_true(is.na(expect_undefined_na(priv$compute_asymp_two_sided_pval_private(0), r, d$why)))
		expect_true(is.na(expect_undefined_na(priv$unified_one_sided_pval("native", 0, "greater"), r, d$why)$value))
	})
}

test_that("the native survdiff kernel keeps survdiff()'s quantities in the one-arm case (chisq 0 on 0 df)", {
	skip_if_not_installed("survival")
	d <- datasets$one_arm_expected_events
	for (rho in c(0, 1)) {
		nv <- edi_survdiff_two_group(d$y, d$dead, d$w, rho = rho)
		sd <- survival::survdiff(survival::Surv(d$y, d$dead) ~ d$w, rho = rho)
		expect_identical(nv$df, 0L)
		expect_equal(nv$chisq, sd$chisq)
		expect_equal(nv$pvalue, sd$pvalue)
	}
})
