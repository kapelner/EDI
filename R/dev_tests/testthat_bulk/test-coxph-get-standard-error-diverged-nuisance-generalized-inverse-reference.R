# Untested-code audit, 2026-12-16: covers R/EDI/R/inference_survival_coxph.R:567-572
# (get_standard_error; region unt-e9fc837b109e).
# Reference: survival::coxph(ties = "breslow") Wald SE and coefficient for the treatment (independent
# package); the NA return and recorded nonestimable reason/stage are the documented contract of
# cache_nonestimable_se() (inference_all_abstract.R:1522-1530) and of the method's comment
# (v1.1.0-TODO-305).
# Verified on commit 32bcaef6b578 under pkgload::load_all(compile = FALSE): passed; executed 5 of 5
# target lines (4.9 s).

library(testthat)
library(EDI)

test_that("Cox private get_standard_error with a diverged nuisance coefficient returns the generalized-inverse SE, or NA with the fit's reason", {
		# x_rare = 1 only for censored subjects: the level has no events, so the partial likelihood is
		# monotone in its coefficient (it diverges) while the treatment coefficient stays well defined.
		fixture = function() {
			set.seed(20261126)
			n = 80L
			w = rep(c(0, 1), each = n / 2L)
			x1 = rnorm(n)
			dead = rbinom(n, 1, 0.7)
			x_rare = as.numeric(dead == 0 & runif(n) < 0.5)
			y = rexp(n, rate = exp(0.3 * w + 0.2 * x1))
			des = DesignFixedBernoulli$new(n = n, response_type = "survival")
			des$add_all_subjects_to_experiment(data.frame(x1 = x1, x_rare = x_rare))
			des$assign_w_to_all_subjects(w_precomputed = w)
			des$add_all_subject_responses(
				ys = ifelse(dead == 1, y, NA),
				y_Ls = ifelse(dead == 1, NA, y),
				y_Rs = ifelse(dead == 1, NA, Inf)
			)
			list(des = des, data = data.frame(y = y, dead = dead, w = w, x1 = x1, x_rare = x_rare))
		}
		f = fixture()
		ref = suppressWarnings(survival::coxph(survival::Surv(y, dead) ~ w + x1 + x_rare, data = f$data, ties = "breslow"))
		se_ref = sqrt(vcov(ref)["w", "w"])
		b_ref = unname(coef(ref)["w"])

		# 1) Stable generalized inverse (no SE reason): the method returns the fit's cached SE, which
		#    equals survival::coxph's Wald SE. Tolerance 1e-6: both are Newton fits to tolerance ~1e-9.
		inf = InferenceSurvivalCoxPHRegr$new(f$des)
		priv = inf$.__enclos_env__$private
		se = suppressWarnings(priv$get_standard_error())
		expect_identical(names(priv$cached_values$coxph_diverged_nuisance), "x_rare")
		expect_null(priv$cached_values$coxph_nuisance_se_reason)
		expect_equal(se, se_ref, tolerance = 1e-6)

		# 2) Unstable treatment variance: NA, with the fit's reason recorded as the nonestimable SE reason;
		#    the treatment estimate is kept (it still equals survival's).
		local_mocked_bindings(
			cox_partial_likelihood_treatment_variance_generalized = function(...)
				list(var = NA_real_, reason = "coxph_treatment_variance_unstable"),
			.package = "EDI"
		)
		inf2 = InferenceSurvivalCoxPHRegr$new(f$des)
		priv2 = inf2$.__enclos_env__$private
		se2 = suppressWarnings(priv2$get_standard_error())
		expect_identical(se2, NA_real_)
		expect_identical(priv2$cached_values$coxph_nuisance_se_reason, "coxph_treatment_variance_unstable")
		expect_identical(priv2$cached_values$nonestimable_reason, "coxph_treatment_variance_unstable")
		expect_identical(priv2$cached_values$nonestimable_stage, "se")
		expect_true(is.na(priv2$cached_values$s_beta_hat_T))
		expect_equal(as.numeric(priv2$cached_values$beta_hat_T), b_ref, tolerance = 1e-6)
})
