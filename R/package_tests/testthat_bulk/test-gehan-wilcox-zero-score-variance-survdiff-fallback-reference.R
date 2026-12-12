# Untested-code audit, 2026-12-02: covers R/EDI/R/inference_survival_gehan_wilcox.R:210-212
# (compute_asymp_two_sided_pval; region unt-eb34e4ff823f).
# Reference: survival::survdiff(Surv(y, dead) ~ w, rho = 1)$pvalue computed directly on the same
# times, event indicators and arms (the survival package, not EDI's kernel).
# Verified on commit 5cf7c37ab791 under pkgload::load_all(compile = FALSE): passed; executed 3 of 3
# target lines (5.0 s).

library(testthat)
library(EDI)

test_that("Gehan-Wilcoxon p-value falls back to survdiff(rho = 1) when the score variance is zero", {
		n = 8L
		des = DesignSeqOneByOneBernoulli$new(n = n, response_type = "survival", verbose = FALSE)
		for (i in seq_len(n)) {
			des$add_one_subject_to_experiment_and_assign(data.frame(x1 = i / 10))
		}
		w = rep(c(0, 1), length.out = n)
		des$overwrite_all_subject_assignments(w)
		# Every control subject is censored (times 1-4) before the first treated death
		# (times 5-8), so only treated subjects are at risk at each event time: every
		# survdiff variance increment d * p * (1 - p) * (n - d) / (n - 1) has p = 1 and is 0.
		y = c(1, 5, 2, 6, 3, 7, 4, 8)
		dead = as.integer(w == 1)
		y_exact = ifelse(dead == 1, y, NA_real_)
		y_L = ifelse(dead == 1, NA_real_, y)
		y_R = ifelse(dead == 1, NA_real_, Inf)
		des$add_all_subject_responses(y_exact, y_L, y_R)
		inf = InferenceSurvivalGehanWilcox$new(des)
		pv = edi_result_strip(inf$compute_pval(procedure = edi_asymp(test = "native")))
		# The fused kernel reports the zero variance as NA, which selects the fallback.
		expect_true(is.na(inf$.__enclos_env__$private$cached_values$gw_var))
		# Reference: survival's own Peto-Prentice (rho = 1) test on the same data.
		ref = survival::survdiff(survival::Surv(y, dead) ~ w, rho = 1)$pvalue
		# Same survival computation on identical inputs: exact up to rounding.
		expect_equal(pv, ref, tolerance = 1e-12)
})
