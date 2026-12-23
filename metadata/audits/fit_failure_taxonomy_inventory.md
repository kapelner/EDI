# Fit-failure taxonomy inventory (v1.1.0-TODO-335, step 1)

Read-only inventory, 2026-12-16 (Claude). Nothing under `R/EDI` was changed, built or run. Method: an exhaustive grep of
every quoted snake_case string near a reason sink (`cache_nonestimable_estimate`, `cache_nonestimable_se`,
`edi_cache_nonestimable_estimate_and_warn`, `cache_procedure_failure`, `edi_record_procedure_failure`,
`edi_warn_procedure_na`, `solver_nonestimable_reason`, `generate_mod_nonestimable_reason`, `se_na_reason`, `na_reason`,
`*_reason =`, `paste0("prefix_", ...)`), and a per-family read of every class's fit path (continuous/count, incidence,
ordinal/proportion, survival), plus the C++ kernels' result lists. Line numbers are as of 2026-12-16 (HEAD bad34036 plus
the uncommitted working tree), under `R/EDI/R/` unless the path starts `src/`.

This is the input for the owner decisions
[DECISION-v1.1.0-TODO-335 and -335b](../future_release_plans/PENDING_DECISIONS.md#DECISION-v1.1.0-TODO-335).

## 1. Summary

### Counts

| | Classes |
|---|---|
| Exported inference classes | 104 |
| Concrete classes that optimize (native iterative kernel, GEE/GLMM, LP quantile regression, R-package optimizer) | **75** (continuous/count 20, incidence 15, ordinal 16, proportion 9, survival 15) |
| Main fit goes through the shared classifier (`edi_classify_fit` / `edi_assess_fit_usability`) | **4**: `IncidKKCondLogitOneLik`, `OrdinalStereotypeLogitRegr`, `OrdinalKKCondAdjCatLogitRegr`, `CountHurdleNegBin` (the last one's policy turns off the iteration-cap, gradient and information checks) |
| Only a weighted (bootstrap) refit goes through the classifier | **2**: `IncidKKCondLogitIVWC` (weighted halves), `OrdinalAdjCatLogitRegr` (weighted refit); both then collapse the classifier code into a class string |
| Class-local guards on the main fit | **68** |
| of which the main fit's `converged` flag is never read | **25**: IncidLogRegr, IncidProbitRegr, IncidKKModifiedPoisson, IncidGCompRiskDiff/RiskRatio, IncidKKGCompRiskDiff/RiskRatio (recorded, not gating), OrdinalCauchitRegr, OrdinalCloglogRegr, OrdinalAdjCatLogitRegr, OrdinalContRatioRegr, OrdinalKKGEE (triggers a cold refit only), PropBetaRegr, PropFractionalLogit, PropGCompMeanDiff, PropZeroOneInflatedBetaRegr, ContinRobustRegr, SurvivalKKLWACoxPHIVWC, the reservoir halves of both Weibull-frailty IVWC classes, and the six quantile-regression classes (quantreg has no convergence flag; "nonunique solution" warnings are suppressed) |
| Main fit unchecked (kernel output used as is) | **1**: `OrdinalGCompMeanDiff` (only non-NULL `b`/`alpha`) |
| Non-optimizing (closed form, rank, exact, KM) | 27 concrete classes, listed in section 6; the remaining exports are abstract bases, custom-extension classes and `InferenceSuite` |

`edi_classify_optim_result()` has **no caller**: no package code calls `stats::optim`, so its codes `simplex_degenerate` and
`optimizer_warning` are unreachable today. Outside the shared classifier, R-package optimizers are still used without
any convergence check: `MASS::polr` (the ordinal weighted-bootstrap surrogate, `globals.R:173`; PPO backend), `ordinal::clm`
and `VGAM::vglm` (PPO), and `quantreg::rq`.

No Python code exposes `EDI_SOLVER_DIAGNOSTIC_CODES` or a classifier. The bindings pass `converged`,
`hit_iteration_cap` and some `dispersion_at_poisson_boundary` through, but not `newton_decrement` or `decrement_plateau`.

### Biggest inconsistencies

1. **The specific reason is overwritten.** IncidLogRegr (`inference_incidence_logit.R:343,407`), IncidProbitRegr
   (`inference_incidence_probit.R:308`), IncidModifiedPoisson (`inference_incidence_modified_poisson.R:382`) and
   IncidLogBinomial (`inference_incidence_log_binomial.R:474,537`) call `cache_nonestimable_estimate("<specific>")` and
   then return NULL from `generate_mod()`. `standard_model_cache_shared()`
   (`inference_all_abstract_asymp_lik_std_mod_cache.R:288-293`) clears `generate_mod_nonestimable_reason` and caches
   `"model_fit_unavailable"` over it. The user never sees `logistic_regression_extreme_coefficients` and the other
   specific strings. Only reasons set through `generate_mod_nonestimable_reason` survive (e.g.
   `log_binomial_arm_without_events`). Verified by reading the code. This is a bug independent of the taxonomy.
2. **Separation has at least 20 names, 9 different ceilings, and stops at different stages.**
   - Ceilings: |b_T| 5 (Weibull, not enforced), 8 (clogit-GLMM bootstrap), 10 (probit on all coefficients; stereotype,
     cond-clogit, clogit OneLik and clogit-GLMM on the treatment), 20 (CoxPH), 25 (log-binomial, modified Poisson,
     g-computation), 50 (logit and clogit-GLMM, all coefficients), 100 (beta, fractional logit), 1e4 (KK GLMM, GEE,
     CLMM, adjacent-category, KK Cox, dep-cens), 1e6 on the SE (quantile).
   - No ceiling: Poisson, QuasiPoisson, RobustPoisson, NegBin, KKCondPoisson, KKHurdlePoissonOneLik, the cumulative
     links, ContRatio, ZOIB, both g-computation mean-difference classes, PPO, frailty IVWC.
   - Most ceilings apply to *all* coefficients, so nuisance separation is reported as a treatment failure.
   - Separation makes the estimate NA in some classes and only the SE NA in others.
3. **Boundary and limit signals are computed and then dropped.**
   - The Weibull frailty kernel certifies sigma_u = 0 (DECISION-v1.1.0-TODO-324c) but returns no flag
     (`src/fast_weibull_frailty.cpp:483`); clogit+GLMM is the same.
   - CLMM writes `clmm_variance_boundary` and nothing reads it (`inference_ordinal_KK_clmm_abstract.R:469`).
   - The ordinal GLMM keeps `variance_boundary_hit` in diagnostics only.
   - Clayton's `log_theta_at_upper_bound` and loggamma's `log_theta_null_floor_fallback` are never read.
   - The dep-cens rho clamp is accepted silently for estimate-only fits.
   - The ZOIB inflation intercept is pinned at -30 with no label.
   - `decrement_plateau` is returned by some kernels, dropped by beta and ZINB (computed, not returned), and read by no
     class or classifier.
4. **The classifier cannot see most outcome fields.** `edi_classify_fit_core_cpp` reads `converged`,
   `hit_iteration_cap`, `gradient_norm`, `num_iter`/`iterations`, `min_eigenvalue_information` and
   `variance_boundary_hit`. It never reads `newton_decrement` or `decrement_plateau` (the R wrapper only copies them
   into diagnostics), nor `dispersion_at_poisson_boundary`, `zero_inflation_at_boundary`, `reduced_model`, the ridge
   fields, `n_active_bounds`, `niter`/`numit`, or status/message strings. `variance_boundary_hit` is `|log sigma| >= 5`
   (`src/_glmm_engine.h:286`), so sigma -> 0 and sigma -> infinity share one flag. The classifier maps that flag to the
   warning category `variance_boundary` with `boundary_type = "variance_component"` hard-coded.
5. **Merged strings.** Most class strings fold `not_converged`, `iteration_cap_reached`, `coefficients_nonfinite`,
   `extreme_treatment_coefficient` and sometimes data degeneracy into one name (`kk_glmm_rcpp_failed`, `rlm_fit_unavailable`,
   `kk_cpoisson_onelik_fit_failed` (no data *or* fit failed), `beta_regression_coefficients_unusable`, `*_weighted_fit_failed`).
   Even the classifier-routed weighted refits collapse the classifier code (`adj_cat_weighted_fit_failed`,
   `stereotype_logit_weighted_fit_failed`, `kk_cond_adj_cat_weighted_fit_failed`); HurdleNegBin passes only
   `not_converged` through.
6. **Resampling refits mostly fail silently.**
   - Almost every randomization refit, weighted (Bayesian-bootstrap) refit, parametric-bootstrap refit and
     likelihood-test null refit returns NA or NULL with no reason.
   - Many of them skip the convergence check the main fit applies. Examples: the NegBin randomization refit
     (`inference_count_negbin.R:263-279`), while HurdleNegBin's rejects unconverged fits per DECISION-v1.1.0-TODO-321e;
     the KK GEE weighted refit; the LR null fits in StratCox, LWA-OneLik, KK-StratCox-OneLik and frailty-normal OneLik.
   - The shared null-refit gate `edi_null_refit_usable()` (`helper_robust_sandwich.R:141`) accepts any fit that is not
     explicitly `converged = FALSE`.
   - Likelihood-test failures are recorded as prose (`likelihood_test_failure_reason`), not codes.
7. **Rejected fits are used anyway.** `fit_with_hardened_qr_column_dropping()` (`inference_all_abstract.R:2066-2083`)
   returns the last attempt with `fit_accepted = FALSE`. SurvivalWeibullRegr (`inference_survival_weibull.R:440`) and
   SurvivalKKWeibullMarginal (`:245-262`) return `attempt$fit` without checking that flag, so their |b_T| > 5 / > 1e4
   rules only drive covariate dropping and never reject anything (Weibull verified by reading the code).
8. **Silent substitute estimators.**
   - KKRobustRegrIVWC falls back to a mean difference; KKQuantileRegrIVWC to an IQR SE and an intercept-only rq.
   - The ordinal bootstrap surrogate falls back to a weighted OLS slope when polr fails.
   - OrdinalKKGEE's weighted refit is an independence PO fit, not the LOR-GEE.
   - KKHurdlePoissonOneLik refits treatment-only; HurdlePoisson synthesizes `converged = TRUE` after a componentwise
     recovery with an absolute 1e-6 gradient test.
   - Several of these record a label (`treatment_only_fallback`, `full_fit_unusable`,
     `full_kk_hurdle_poisson_onelik_fit_failed_to_converge`, `independent_full_model_components`), and none of the
     labels has a category.
9. **Reason storage is not uniform.**
   - RobustPoisson uses `cached_values$estimate_na_reason`; the GEE weighted refit writes `nonestimable_reason` directly
     (`inference_mixin_kk_gee_shared.R:70-72`); ZA writes `zero_part_nonestimable_reason`.
   - The clogit-GLMM reason embeds numbers via sprintf (`inference_incidence_KK_cond_logit_glmm_abstract.R:338-341`).
   - An SE failure is an estimate-stage nonestimable in the ordinal GLMM
     (`kk_glmm_rcpp_variance_nonestimable`, `inference_ordinal_KK_combined.R:831`) but an SE-stage one in CLMM.

## 2. Reason string -> proposed code -> classes

Notation: `code` (existing, from `EDI_SOLVER_DIAGNOSTIC_CODES`), **code** (proposed in v1.1.0-TODO-335), ***code***
(new, proposed by this inventory, section 4). Where one string covers several outcomes, every code it covers is listed;
step 3 must split it. "KK GLMM" means the KK GLMM family, "ZA" `InferenceCountZeroAugmentedPoissonAbstract` and its
leaves (HurdlePoisson, ZIP, ZINB).

### 2a. Fit outcomes (main fit and model refits)

| Category / code | Reason strings that mean it today (file:line) | Classes |
|---|---|---|
| fit_unavailable / `fit_unavailable` | `model_fit_unavailable` (std_mod_cache.R:293); `kk_gee_fit_failed` (mixin_kk_gee_shared.R:320, also not_converged); `weighted_gee_estimate_unavailable` (mixin_kk_gee_shared.R:71); `kk_modified_poisson_fit_unavailable` (incidence_KK_marginal.R:225); `modified_poisson_fit_unavailable` (:382) / `_weighted_` (:96); `log_binomial_fit_unavailable` (:474,:537) / `log_binomial_weighted_fit_unavailable` (:89); `binomial_identity_weighted_fit_unavailable` (:83); `gcomp_outcome_model_fit_unavailable` (helper_gcomp.R:1056); `robust_regression_fit_unavailable` (continuous_robust_regr.R:326,:348); `robust_weighted_fit_failed` (:181); `kk_robust_weighted_fit_failed` (KK_robust_regr_one_lik.R:298); `quantile_fit_failed` (continuous_quantile_regr.R:33,:116); `quantile_regr_fit_unavailable` (all_KK_quantile_regr_one_lik_abstract.R:218); `robust_poisson_fit_failed` (count_robust_poisson.R:268); `sandwich_fit_unavailable` (:319; incidence_KK_marginal.R:184); `hurdle_negbin_fit_unavailable` (count_hurdle.R:919); `zinb_fit_unavailable` (ZA:1248, also not_converged); `zero_augmented_poisson_fit_unavailable` (ZA:1370); `kk_hurdle_poisson_ivwc_no_usable_component` (count_KK_cond_poisson.R:537,:662); `ppor_fit_unavailable` (ordinal_partial_proportional_odds.R:336,:340); `ordinal_kk_gee_fit_unavailable` (ordinal_KK_combined.R:312,:316); `ordinal_cond_clogit_fit_unavailable` (ordinal_KK_cond_logit_abstract.R:114, also too few discordant pairs); `ordinal_ridit_fit_unavailable` (ordinal_ridit.R:270, closed form); `coxph_fit_failed` (survival_coxph.R:798,:800, also not_converged); `strat_cox_fit_failed` / `strat_cox_stratified_fit_failed` (survival_strat_cox.R:644); `kk_lwa_cox_ivwc_no_usable_component` (:119) / `_weighted_` (:256); `kk_rank_regr_ivwc_no_usable_component` (:180) / `_weighted_` (:224); `kk_strat_cox_ivwc_both_failed` (:360) / `_weighted_` (:220); `kk_glmm_weighted_refit_unavailable` (mixin_kk_glmm_shared.R:102, default stub); `{logistic,poisson,quasipoisson,beta_regr,identity_binomial,zero_augmented_poisson,zoib}_marginal_fit_unavailable` (helper_marginal_estimand.R:147-149 template; ZA:555; ZOIB:526); `estimate_unavailable` (helper_robust_sandwich.R:1130, generic fallback) | nearly all |
| not_converged / `not_converged` | `hurdle_negbin_not_converged` (count_hurdle.R:693, from the classifier); `joint_likelihood_failed_to_converge` (incidence_KK_cond_logit_glmm_abstract.R:270,:665, also iteration_cap and non-stationary); `kk_glmm_fit_failed` (continuous_KK_glmm.R:340; count_KK_combined.R:295; count_KK_cond_poisson.R:703, also extreme coefficient and SE); `kk_glmm_rcpp_failed` (ordinal_KK_combined.R:783, also iteration_cap and gradient_norm_nonfinite); `kk_clmm_rcpp_failed` (ordinal_KK_clmm_abstract.R:280); `rlm_fit_unavailable` (KK_robust_regr_one_lik.R:196); `poisson_irls_fit_unusable` (count_poisson.R:797, also nonfinite); `quasipoisson_irls_fit_unusable` (count_quasipoisson.R:350); `robust_poisson_fit_not_converged` (count_robust_poisson.R:276, also nonfinite); `kk_cpoisson_onelik_combined_fit_failed` (count_KK_cond_poisson.R:2358); `kk_cpoisson_onelik_fit_failed` (:2067, also data_degenerate); `kk_cpoisson_weighted_fit_failed` (:2276); `kk_hurdle_poisson_onelik_fit_failed` (:1361) / `_weighted_` (:1432); `hurdle_negbin_weighted_fit_failed` (count_hurdle.R:550); `zero_augmented_poisson_weighted_fit_failed` (ZA:126); `kk_lmm_weighted_fit_failed` (continuous_KK_glmm.R:208); `kk_poisson_glmm_weighted_fit_failed` (count_KK_combined.R:244); `kk_glmm_weighted_fit_failed` (ordinal_KK_combined.R:695); `kk_clmm_weighted_fit_failed` (ordinal_KK_clmm_abstract.R:366); `kk_clmm_score_null_fit_unavailable` (:210); `beta_weighted_fit_failed` (proportion_beta.R:324); `zoib_weighted_beta_fit_failed` (proportion_zero_one_inflated_beta.R:308); `ordinal_cumulative_fit_unusable` (ordinal_ordered_probit.R:582, also nonfinite); `kk_weibull_frailty_combined_fit_failed` (survival_GLMM_weibull_frailty_normal.R:543, also separation); `kk_weibull_frailty_loggamma_fit_failed` (:847); `kk_lwa_cox_combined_fit_failed` (KK_lwa_cox_one_lik_abstract.R:353); `kk_strat_cox_combined_fit_failed` (KK_strat_cox.R:662); `kk_rank_regr_onelik_fit_failed` (:163, also information_not_positive_definite and separation); `kk_weibull_marginal_fit_failed` (:247); `rand_score_null_fit_unavailable` (all_abstract_rand.R:1871); `{prefix}_not_converged` via `solver_nonestimable_reason` (stereotype, clogit OneLik, cond-clogit) | most |
| not_converged / **`boundary_not_certified`** | `kk_clmm_rcpp_not_stationary` (ordinal_KK_clmm_abstract.R:280); log-binomial KKT prose "it is not a Kuhn-Tucker point" (incidence_log_binomial.R:1064); C++ ZINB ridge reasons `ridge_face_not_settled`, `ridge_face_not_certified`, `face_certified = FALSE`, `zero_part_ridge_certified = FALSE`; Turnbull "Kuhn-Tucker conditions not met" (src/survival_turnbull_npmle.h) | OrdinalKKCLMM*, IncidLogBinomial, ZINB, ZIP/HurdlePoisson, KMDiff/RMST (general censoring) |
| iteration_cap / `iteration_cap_reached` | no class string of its own: folded into `kk_glmm_rcpp_failed` and `joint_likelihood_failed_to_converge`. Kernel signals: `hit_iteration_cap`, Turnbull "maxit reached", Gehan "iteration cap reached" | (classifier-routed classes only) |
| nonfinite_estimate / `coefficients_nonfinite` | `model_treatment_estimate_unavailable` (std_mod_cache.R:300); `kk_gee_estimate_unavailable` (mixin_kk_gee_shared.R:328); `quantile_regr_nonfinite_coef` (:223); `zinb_treatment_missing` (ZA:1253); `zero_augmented_poisson_treatment_missing` (ZA:1375,:847); `linear_model_coefficients_unavailable` (continuous_lin.R:317, closed form); `gcomp_standardized_effects_unavailable` / `gcomp_standardized_effect_not_finite` (helper_gcomp.R:1058,:1062); `kk_clogit_combined_randomization_observed_statistic_unavailable` (incidence_KK_cond_logit.R:777); `weighted_refit_estimate_not_finite` (all_abstract.R:1151); `*_marginal_point_unavailable` (template); also inside every merged string above | most |
| separation / `extreme_treatment_coefficient` | `logistic_regression_extreme_coefficients` (incidence_logit.R:343,:407; overwritten, see 1.1) / `_weighted_` (:80); `probit_regression_extreme_coefficients` (:308) / `_weighted_` (:80); `joint_likelihood_extreme_treatment_coefficient` (incidence_KK_cond_logit_glmm_abstract.R:266,:295,:661,:675); `kk_clogit_combined_extreme_treatment_coefficient` (paste0, incidence_KK_cond_logit.R:364); `kk_clogit_ivwc_separation` (:917); `kk_gee_logistic_separation` (mixin_kk_gee_shared.R:317,:373); `modified_poisson_separation` (incidence_KK_marginal.R:326,:376; incidence_modified_poisson.R:396, SE only); `ordinal_kk_gee_separation` (ordinal_KK_combined.R:360, SE only); `ordinal_cumulative_separation` (ordinal_ordered_probit.R:611, SE only, data-LP test); `kk_clmm_rcpp_nonestimable` (:472, also nonfinite); `kk_glmm_rcpp_nonestimable` (ordinal_KK_combined.R:793, also nonfinite and sigma upper bound); `ordinal_adj_cat_logit_coefficient_unusable` (:173, also nonfinite); `beta_regression_coefficients_unusable` (proportion_beta.R:640, also nonfinite and fit_unavailable); `fractional_logit_coefficients_unusable` (:353); `coxph_extreme_coefficients` (survival_coxph.R:812); `coxph_weighted_extreme_coefficients` (:420, also not_converged); `coxph_icenreg_extreme_coefficients` (:905, also a length mismatch); `strat_cox_fit_unavailable` (survival_strat_cox.R:274, mislabelled: a |b| > 1e4 fit lands here); `kk_lwa_cox_ivwc_extreme_estimate` (:124); `kk_rank_regr_ivwc_extreme_estimate` (:185); `dep_cens_treatment_coefficient_unusable` (:392, also nonfinite); `exact_fisher_conditional_mle_infinite` (indicidence_exact_fisher.R:119,:135, conditional MLE); `param_bootstrap_estimate_refit_separated` (contracts_mixins.R:985,:1856); `jackknife_full_data_separation` (all_abstract_jackknife.R:186-234) | ~30 |
| separation / `loading_boundary_treatment_only` | `stereotype_logit_loading_boundary_treatment_only` (inference_ordinal_stereotype_logit.R:436) | OrdinalStereotypeLogitRegr. *Recommend moving it to **boundary_optimum** (a nuisance loading at its bound), not separation.* |
| information_unavailable / `information_unavailable` | `logistic_marginal_vcov_unavailable` and the other `*_marginal_vcov_unavailable` (template); `coxph_treatment_variance_information_unavailable` (survival_coxph.R:179,:184); `sandwich_parts_unavailable`, `sandwich_design_unavailable` (mixin_kk_gee_shared.R:284,:288); `sandwich_parts_unavailable_for_fit_backend` (ordinal_partial_proportional_odds.R:266) | logit, ZA, Cox, KK GEE, PPO |
| near_singular_information / `information_not_positive_definite`, `information_ill_conditioned` | `coxph_treatment_variance_not_positive` (:193) -> not PD; `coxph_treatment_variance_not_identified` (:194), `coxph_treatment_variance_unstable` (:196) -> ill-conditioned; log-binomial KKT prose "multipliers are not identified", "information on the binding face is singular" (incidence_log_binomial.R:1056,:1076); ZA `fit_degenerate = TRUE` (ZA:341,:432,:445; **no reason string**); beta vcov NULL when rcond < sqrt(eps) (proportion_beta.R:665; **no reason string**); NegBin `model_standard_error_unavailable` when `information_invertible = FALSE` (count_negbin.R:482) | Cox, log-binomial, ZA, beta, NegBin |
| standard_error_unavailable / `treatment_variance_unavailable` | `model_standard_error_unavailable` (std_mod_cache.R:325 and 9 other sites); `kk_gee_standard_error_unavailable` (:348); `joint_likelihood_standard_error_unavailable` (:312,:687; really an SE cap, see ***standard_error_above_ceiling***); `gcomp_standard_error_unavailable` (helper_gcomp.R:1060); `kk_clmm_standard_error_unavailable` (:485); `kk_glmm_rcpp_variance_nonestimable` (ordinal_KK_combined.R:831, estimate-stage); `ppor_standard_error_unavailable` (:334,:352,:371,:379); `strat_cox_standard_error_unavailable` (:285); `kk_lwa_cox_ivwc_standard_error_unavailable` (:130); `kk_rank_regr_ivwc_standard_error_unavailable` (:191); `kk_{lwa_cox,strat_cox,weibull_frailty}_combined_variance_unusable` (:346, :655, :536); `quantile_sandwich_standard_error_unavailable` (continuous_quantile_regr.R:153); `variance_cascade_exhausted` (proportion_gcomp.R:886); `linear_model_post_fit_unavailable` (lin.R:336); `wald_standard_error_unavailable` (helper_robust_sandwich.R:1067, generic); `*_marginal_se_unavailable` (template); `cmh_standard_error_unavailable`, `extended_robins_standard_error_unavailable` (closed form) | most |
| **boundary_optimum** / **`variance_component_at_zero`** | none as a reason today. Signals: GLMM `variance_boundary_hit` at the lower end (classifier category `variance_boundary`); CLMM `clmm_variance_boundary` (written, never read); `count_KK_cond_poisson.R:727` boundary refit (DECISION-v1.1.0-TODO-321d); ContinKKGLMM `log_sigma_b > -8` GLS gate (continuous_KK_glmm.R:300); Weibull frailty sigma_u = 0 certification (not returned); clogit+GLMM certification (not returned); loggamma `log_theta_null_floor_fallback` (log theta fixed at -12: Clayton theta is the gamma-frailty variance, so theta -> 0 is this code); the KK no-pairs structural fix of sigma_b (helper_ordinal_mixed_fit.R:50-73, imposed, not detected) | KK GLMM (contin, count, ordinal), CLMM, KK hurdle-Poisson IVWC, Weibull frailty normal/loggamma, clogit-GLMM |
| **boundary_optimum** / **`parameter_at_bound_kkt`** | `wald_mle_on_parameter_space_boundary` (incidence_log_binomial.R:412,:1194; incidence_binomial_identity.R:306,:779); `{score,gradient,lik_ratio,...}_ci_inversion_failed_at_boundary_mle` (log_binomial.R:1147, procedure on a boundary fit); `dep_cens_rho_at_clamp` (survival_dep_cens_transform.R:1025); log/identity-binomial KKT prose ("fitted probability 0/1", log_binomial.R:982; binomial_identity.R:821-831); `kkt_at_boundary` (information-provenance label, inference_class_registry.R:1756-1813, not a reason); `n_active_bounds > 0` (C++); `stereotype_logit_loading_boundary_treatment_only` (moved here); ZOIB inflation intercept fixed at -30 (proportion_zero_one_inflated_beta.R:602-610, unlabelled; or **zero_inflation_vanishes**) | log-binomial, binomial-identity, dep-cens, stereotype, ZOIB |
| **limit_model** / **`negbin_poisson_limit`** | no reason string. Signals: `dispersion_at_poisson_boundary` (NegBin, HurdleNegBin, ZINB; read at count_negbin.R:349,:509,:529; count_hurdle.R:725,:819,:1268); `observed_conditional_on_poisson_boundary` (covariance_type); ZINB ridge `poisson_limit` | NegBin, HurdleNegBin, ZINB |
| **limit_model** / **`zero_inflation_vanishes`** | `no_zero_inflation` (ZA:2661, `zero_part_nonestimable_reason`); `zero_inflation_at_boundary`; `reduced_model = "NegBinNoZI"`; `observed_conditional_on_zero_inflation_boundary`; `pseudo_inverse_zero_inflation_unidentified` | ZIP, ZINB (ZAP and ZOIB have no flag) |
| **limit_model** / **`zinb_zip_limit`** | `reduced_model = "ZIP"` (src/fast_zinb.cpp:847) | ZINB |
| **unbounded_likelihood** / **`variance_component_unbounded`** | `joint_likelihood_nonestimable` (clogit_glmm_abstract.R:343, when |log sigma| > 8 on the upper side; today it cannot tell the two sides apart); `kk_glmm_rcpp_nonestimable` / `kk_glmm_weighted_fit_failed` (log sigma >= 8 - 1e-4); Clayton `log_theta_at_upper_bound` (never read); GLMM `variance_boundary_hit` at the upper end | clogit-GLMM, ordinal KK GLMM, PropKKGLMM, loggamma frailty |
| **unbounded_likelihood** / **`likelihood_unbounded`** | `dep_cens_censoring_times_fit_exactly`, `dep_cens_event_times_fit_exactly` (survival_dep_cens_transform.R:161,:162,:407); `hurdle_count_mle_not_finite` (ZA:118,:1217,:2082), `hurdle_negbin_count_mle_not_finite` (count_hurdle.R:529,:886), `kk_hurdle_count_mle_not_finite` (count_KK_cond_poisson.R:421), all data-decided; log-binomial KKT prose "a subject with y = 0 is on it (log-likelihood -Inf)" | dep-cens, HurdlePoisson, HurdleNegBin, KK hurdle-Poisson |
| **nuisance_separation** / **`nuisance_block_separation`** | `zero_part_separated` (ZA:2661; HurdleNegBin via count_hurdle.R:962); `zero_part_separated_count_unidentified` (ZA:1300, SE NA); `count_block_zero_part_separated` (covariance_type); `zero_part_separation_ridge`; `coxph_diverged_nuisance_coefficient` (survival_coxph.R:437); `coxph_icenreg_nuisance_diverged` (:919,:930); `modified_poisson_separation` / `ordinal_cumulative_separation` / `ordinal_kk_gee_separation` when the separating direction does not involve treatment (today the tests cannot tell); `joint_likelihood_nonestimable` when a nuisance |b| > 50 | ZA, HurdleNegBin, CoxPH, modified Poisson, cumulative links, OrdinalKKGEE, clogit-GLMM |
| **rank_deficient** / **`design_rank_deficient`** | `aliased_on_positive_rows` (count_hurdle.R:877; count_KK_cond_poisson.R:693, notices); hardened QR column drops (warning `warn_hardened_column_drop`, no code); `hurdle_negbin_design_unusable` (:850), `hurdle_negbin_aux_design_unusable` (:859), `hurdle_negbin_weighted_design_unusable` (:515); `zero_augmented_poisson_design_unusable` (ZA:98,:1157,:1174), `zero_augmented_poisson_aux_design_unusable` (ZA:103,:1184,:1194); `kk_hurdle_poisson_onelik_design_unusable` (:1313) / `_weighted_` (:1390); `kk_cpoisson_weighted_design_unusable` (:2245); `robust_poisson_design_unusable` (count_robust_poisson.R:250); `quantile_design_unusable` (continuous_quantile_regr.R:101); `linear_model_design_unusable` (lin.R:309); log-binomial prose "the binding constraints fix every coefficient" (:1072); C++ `icsp` status 2, OLS/robust `rank` | count, quantile, OLS, Cox icen |
| **rank_deficient** / **`treatment_aliased`** | `hurdle_negbin_count_treatment_unidentified` (count_hurdle.R:523,:919); `zero_augmented_count_treatment_unidentified` (ZA:111,:1208); `kk_hurdle_count_treatment_unidentified` (count_KK_cond_poisson.R:409); `stereotype_treatment_only_fit_not_identified` (ordinal_stereotype_logit.R:507; better ***parameters_not_identified***) | hurdle and ZA, KK hurdle, stereotype |
| **data_degenerate** / **`response_constant`** | `ordinal_single_category` (ordinal_proportional_odds.R:122; ordinal_ridit.R:261); `kk_clmm_too_few_levels` (:435), `kk_clmm_weighted_too_few_levels` (:345), `kk_glmm_weighted_too_few_levels` (ordinal_KK_combined.R:657); `ordinal_cond_clogit_too_few_categories` (:63); `wilcox_ci_each_arm_constant` (all_simple_wilcox.R:129,:363); C++ quantile `zero_residual_spread`; ContinRobustRegr SE floor (`model_standard_error_unavailable` at :370 for a perfect fit) | ordinal, Wilcoxon, robust |
| **data_degenerate** / **`arm_empty`** | `gcomp_no_treatment_variation` (helper_gcomp.R:1033); `incidence_wald_empty_arm` (incid_wald.R:99); `newcombe_riskdiff_empty_arm` (:151); `miettinen_nurminen_fit_unavailable` (:167); `jt_empty_treatment_arm` (:204); `wilcox_empty_treatment_arm` (:315,:326) | g-comp and closed-form classes |
| **data_degenerate** / **`no_events_in_arm`** | `log_binomial_arm_without_events` (:422); `kk_weibull_frailty_no_events` (:475); `kk_weibull_marginal_no_events` (:212) / `_treatment_arm_no_events` (:46,:216); `kk_rank_regr_onelik_no_events` (:129) / `_treatment_arm_no_events` (:43,:133); `kk_strat_cox_ivwc_no_events` (:256) / `_weighted_no_events` (:190); `{log_rank,gehan_wilcox}_no_events`, `_one_arm_expected_events` (survival_log_rank.R:401,:405); C++ Gehan "no events" | log-binomial, KK survival, rank tests |
| **data_degenerate** / **`insufficient_observations`** | `no_data_for_clogit_plus_glmm` (:242), `no_data_for_clogit_plus_reservoir_logit` (:655); `joint_likelihood_nonestimable_high_dimensional_relative_to_discordant_pairs (n_disc_params=%d, ...)` (sprintf, :338-341); `kk_clogit_combined_no_informative_data` (:304) / `_weighted_` (:64); `no_usable_matched_or_reservoir_data` (helper_kk_stacked_linear.R:61; all_KK_quantile_regr_one_lik_abstract.R:195); `insufficient_data_for_quantile_regr` (:205); `quantile_design_no_residual_degrees_of_freedom` (:101); `no_residual_degrees_of_freedom` (helper_robust_sandwich.R:1146,:1191); `strat_cox_too_few_informative_rows` (:568); `kk_poisson_glmm_weighted_no_rows` (:208); `kk_cpoisson_weighted_no_positive_weights` (:2234); `kk_clogit_combined_weighted_no_positive_weights` (:84); `exact_binomial_no_matched_pairs`, `exact_binomial_no_discordant_pairs`, `ordinal_paired_sign_test_no_discordant_pairs`; `fewer_than_two_subjects_in_an_arm` (helper_robust_sandwich.R:1208); `no_outcome_variation_within_arms` (:1209; or response_constant); the cond-clogit fewer-than-p+5 discordant pairs case (helper_glm_fit.R:1811, reported as `ordinal_cond_clogit_fit_unavailable`); C++ hurdle NB "fewer positive observations than count-model parameters" | clogit, quantile, KK, exact, Cox |
| **rounding_plateau** / **`decrement_plateau`** | none. `decrement_plateau = TRUE` is copied into diagnostics by `edi_classify_fit()` but never sets a category | (all shared-rule kernels) |

### 2b. Procedure-level outcomes (resampling summaries, CI searches, likelihood tests)

These describe what a procedure made of many refits, or a root search. They are not single-fit outcomes. The TODO asks
for resampling refits to "use the same codes"; today a failed refit inside a procedure records **no per-replicate
reason at all**, and only these aggregate strings exist. See section 4, ***procedure codes***.

| Proposed procedure code (new) | Strings (file) |
|---|---|
| `resampling_original_estimate_unavailable` | `bootstrap_original_estimate_unavailable`, `bayesian_bootstrap_original_estimate_unavailable`, `jackknife_original_estimate_unavailable`, `m_out_of_n_original_estimate_unavailable`, `subsampling_original_estimate_unavailable`, `resampling_original_estimate_unavailable`, `jackknife_original_risk_ratio_unavailable`, `bootstrap_original_standard_error_unavailable`, `bayesian_bootstrap_original_standard_error_unavailable`, `rand_bootstrap_ci_estimate_unavailable`, `randomization_observed_statistic_unavailable`, `rand_bootstrap_observed_statistic_unavailable` (all_abstract_non_param_boot.R, _bayesian_bootstrap.R, _jackknife.R, _rand*.R, ext_m_out_of_n_bootstrap.R, ext_prw_subsampling.R, helper_gcomp.R) |
| `resampling_too_few_usable_replicates` | `*_too_few_finite_estimates` (bootstrap, bayesian_bootstrap, randomization, m_out_of_n, subsampling, resampling, jackknife_too_few_replicate_estimates), `*_too_few_valid_replicates_fraction`, `*_too_few_usable_draws_fraction`, `*_too_few_finite_standard_errors`, `*_high_replicate_failure_rate`, `rand_bootstrap_ci_too_few_finite_null_draws`, `lik_ratio_bootstrap_too_few_converged_samples`, `param_bootstrap_estimate_too_few_usable_replicates`, `jackknife_too_few_deletion_units`, `bootstrap_bca_jackknife_too_few_deletion_units`, `too_few_valid_fraction`, `nonfinite_draws`, `jackknife_nonfinite_replicate_estimates`, `bayesian_bootstrap_nonfinite_estimates`, `dep_cens_transform_bootstrap_ci_unstable` |
| `resampling_replicates_extreme` (a separation proxy) | `*_extreme_finite_estimates`, `*_extreme_confidence_interval`, `bootstrap_ci_estimates_extreme`, `bootstrap_confidence_interval_extreme`, `bootstrap_degenerate_confidence_interval`, `jackknife_extreme_summary`, `param_bootstrap_estimate_extreme*`, `param_bootstrap_confidence_interval_extreme`, `param_bootstrap_lr_extreme`, `lik_ratio_bootstrap_observed_lr_extreme`, `simulated_refit_extreme_estimate`, `extreme_lr` |
| `resampling_interval_unstable` | `*_unstable_studentized_interval`, `*_unstable_studentized_standard_errors`, `studentized_interval_scale_unstable`, `*_bca_unstable_bias_or_acceleration`, `unstable_bias_or_acceleration`, `*_bca_adjustment_on_boundary`, `adjustment_on_boundary`, `*_bca_jackknife_unavailable` |
| `resampling_unit_selection_failed` | `m_out_of_n_m_selection_failed`, `subsampling_b_selection_failed` |
| `param_bootstrap_refit_failed` (per replicate, already coded) | `simulated_data_failure`, `full_refit_failure`, `null_refit_failure`, `non_finite_lr`, `unknown_failure`, `simulated_refit_failure`, `param_bootstrap_estimate_raw_estimate_nonfinite`, `lik_ratio_bootstrap_observed_negloglik_nonfinite`, `lik_ratio_bootstrap_observed_lr_nonfinite`, `lik_ratio_bootstrap_observed_lr_invalid`, `lik_ratio_bootstrap_signed_root_unavailable`. This is the only procedure with per-replicate reasons (all_abstract_param_boot.R:1218); recommend mapping its levels onto fit codes |
| `ci_search_failed` | `rand_ci_bisection_failed`, `rand_ci_search_bounds_failed`, `rand_bootstrap_ci_bisection_failed`, `rand_bootstrap_ci_search_bounds_failed`, `bisection_max_iterations`, `gradient_ci_inversion_failed`, `score_confidence_interval_unavailable`, `gradient_confidence_interval_unavailable`, `lik_ratio_confidence_interval_unavailable`, `dep_cens_transform_lik_ratio_ci_unavailable`, `test_inversion_confidence_interval_unavailable`, `exact_ci_empty_acceptance_set`, C++ Brent `EDI_BRENT_NO_SIGN_CHANGE` / `MAXIT` (not surfaced) |
| `lik_test_unavailable` | `{testing_type}_test_unavailable` (incidence_KK_cond_logit.R:414), `gradient_test_unavailable`, `likelihood_test_spec_unavailable`, `lik_ratio_bootstrap_spec_unavailable`, `param_bootstrap_estimate_spec_unavailable`, `rand_score_null_fit_unavailable` (a null *fit*: better `not_converged`), `dep_cens_transform_score_pvalue_unstable` (a heuristic, score p < 0.01 with Wald p > 0.05), the prose `likelihood_test_failure_reason` |
| standard-error procedures | `jackknife_standard_error_unavailable`, `jackknife_log_risk_ratio_standard_error_unavailable`, `jackknife_log_risk_ratio_null_unavailable`, `kk_count_gee_jackknife_wald_calibration_unavailable` (mixin_kk_gee_shared.R:90,:101), `bootstrap_standard_error_ci_unavailable`, `bootstrap_pvalue_unavailable`, `bayesian_bootstrap_bca_pvalue_unavailable` |

## 3. Classes, one row each

Columns: kernel (main fit); routing (**C** classifier, **L** class-local, **U** unchecked; W = weighted refit, R =
randomization refit, P = parametric bootstrap / null refits); post-fit checks; reason strings it emits (codes in section
2). "conv" = `converged` read; "cap" = `hit_iteration_cap`; "ceil" = coefficient ceiling; "silent" = NA with no reason.

### Continuous and count

| Class (file) | Kernel | Routing | Post-fit checks | Reason strings |
|---|---|---|---|---|
| ContinKKGLMM (continuous_KK_glmm.R) | fast_gaussian_lmm_cpp, _gls_cpp | L; W own; R/P silent | conv, finite b_T, ceil 1e4 on b_T; SE ssq>0 silent | kk_glmm_fit_failed (:340 conv, :345 ceil), kk_lmm_weighted_fit_failed |
| ContinRobustRegr (continuous_robust_regr.R) | fast_robust_regression_cpp | L via hardened QR; **no conv** (main, W) | finite b_T, ssq>0, SE floor | robust_regression_fit_unavailable, robust_weighted_fit_failed, model_standard_error_unavailable; W nonfinite input silent (:152) |
| ContinKKRobustRegrOneLik | fast_robust_regression_cpp | L; W no conv (maxit 20) | conv, finite, ssq>0 | no_usable_matched_or_reservoir_data, rlm_fit_unavailable, kk_robust_weighted_fit_failed |
| ContinKKRobustRegrIVWC | fast_robust_regression_cpp | L | conv, finite, ssq>0 | **none**; failed matched half -> mean difference; both halves NA silent |
| ContinQuantileRegr / PropQuantileRegr | quantreg::rq | L (no flag) | non-NULL, finite b_T, SE in (0,1e6] | quantile_design_no_residual_degrees_of_freedom, quantile_design_unusable, quantile_fit_failed, quantile_sandwich_standard_error_unavailable; W silent |
| ContinKKQuantileRegrOneLik / PropKKQuantileRegrOneLik | quantreg::rq | L | non-NULL, finite, SE <= 1e6 | no_usable_matched_or_reservoir_data, insufficient_data_for_quantile_regr, quantile_regr_fit_unavailable, quantile_regr_nonfinite_coef; W silent |
| ContinKKQuantileRegrIVWC / PropKKQuantileRegrIVWC | quantreg::rq | L | finite | **none**; IQR SE and intercept-only substitutes; halves silent |
| CountPoisson (count_poisson.R) | fast_poisson_regression_*_cpp | L (harden path); harden=FALSE unchecked; W/R/P no conv | conv, finite b_T, ssq>0; **no ceil** (±20 accepted) | poisson_irls_fit_unusable, model_standard_error_unavailable, poisson_marginal_* |
| CountQuasiPoisson | fast_quasipoisson_regression_with_var_cpp | L; W/P no conv | conv, finite, ssq>eps | quasipoisson_irls_fit_unusable, model_standard_error_unavailable, quasipoisson_marginal_* |
| CountRobustPoisson | fast_poisson_regression_cpp + sandwich | L (estimate_na_reason); W/R no conv | conv, finite | robust_poisson_design_unusable, _fit_failed, _fit_not_converged, sandwich_fit_unavailable, treatment_only_fallback, full_fit_unusable |
| CountNegBin | fast_neg_bin_*_cpp | L; W conv silent; **R no conv** | conv, finite, ssq>0, information_invertible (harden=FALSE) | model_standard_error_unavailable; harden path unconverged -> silent; reads dispersion_at_poisson_boundary (no code) |
| CountHurdleNegBin (count_hurdle.R:404) | fast_hurdle_negbin_*_cpp, fast_truncated_negbin_count_cpp | **C** (policy: conv + finite b only); W L | + pre-fit MLE-infinite and identifiability guards, Poisson-limit information repair | hurdle_negbin_{weighted_design_unusable, count_treatment_unidentified, count_mle_not_finite, weighted_fit_failed, not_converged, design_unusable, aux_design_unusable, fit_unavailable}, aliased_on_positive_rows, zero_part_separated |
| CountHurdlePoisson, CountZeroInflatedPoisson, CountZeroInflatedNegBin (ZA abstract) | fast_zero_augmented_poisson_cpp, fast_zinb_cpp, fast_zinb_ridge_limit_cpp (guarded) | L | conv, finite b_T, vcov degeneracy (rcond<1e-10), zero-part separation flag, data guards | zero_augmented_poisson_{design_unusable, aux_design_unusable, weighted_fit_failed, fit_unavailable, treatment_missing, marginal_*}, zero_augmented_count_treatment_unidentified, hurdle_count_mle_not_finite, zinb_fit_unavailable, zinb_treatment_missing, zero_part_separated_count_unidentified, zero_part_separated, no_zero_inflation, model_standard_error_unavailable; ridge-limit statuses (ridge_limit_used, ridge_limit_fit_not_converged, not_on_ridge, zero_part_fixed_or_boundary, ridge_fit_params_unusable, ridge_limit_below_ridge_fit, ridge_limit_error); recovery labels plain_cold_start_retry, independent_full_model_components; fit_degenerate silent |
| CountKKGLMM (count_KK_combined.R) | fast_poisson_glmm_cpp | L | conv, finite, ceil 1e4 on b_T | kk_glmm_fit_failed (no warning, unlike Contin), kk_poisson_glmm_weighted_no_rows, kk_poisson_glmm_weighted_fit_failed |
| CountKKHurdlePoissonIVWC | fast_hurdle_poisson_glmm_cpp + Poisson reservoir | L | conv, variance_boundary_hit -> sigma^2 = 0 refit, ceil 1e4, SE in (0,1e4] | kk_hurdle_count_treatment_unidentified, kk_hurdle_count_mle_not_finite, kk_glmm_fit_failed, kk_hurdle_poisson_ivwc_no_usable_component, aliased_on_positive_rows; failed reservoir dropped silently |
| CountKKHurdlePoissonOneLik | fast_kk_combined_hurdle_poisson_cpp | L | conv, finite neg_loglik, SE in (0,1e4]; **no ceil**; treatment-only fallback | kk_hurdle_poisson_onelik_{design_unusable, fit_failed, weighted_design_unusable, weighted_fit_failed}, full_kk_hurdle_poisson_onelik_fit_failed_to_converge, guard reasons; cap/gradient/ME returned but not read |
| CountKKCondPoissonOneLik | fast_cpoisson_combined_with_var_cpp (+ pairs-only logistic, reservoir-only Poisson) | L; fallbacks no conv | conv, finite, ssq>0; no ceil | kk_cpoisson_onelik_fit_failed (data or fit), kk_cpoisson_onelik_combined_fit_failed, kk_cpoisson_weighted_{no_positive_weights, design_unusable, fit_failed} |
| CountPoissonKKGEE | gee_pairs_singletons_cpp | L (mixin); W no conv | conv, all |b| <= 1e4, SE in (0,1e4] | kk_gee_fit_failed, kk_gee_estimate_unavailable, kk_gee_standard_error_unavailable, weighted_gee_estimate_unavailable, kk_count_gee_jackknife_wald_calibration_unavailable |

### Incidence

| Class | Kernel | Routing | Post-fit checks | Reason strings |
|---|---|---|---|---|
| IncidLogRegr | fast_logistic_regression_*_cpp | L; **no conv** anywhere except the rand-score null fit | all b finite, ceil 50 on all b | logistic_regression_extreme_coefficients (overwritten), _weighted_, model_standard_error_unavailable, logistic_marginal_*; R/P silent |
| IncidProbitRegr | fast_probit_regression_*_cpp | L; no conv | ceil 10 on all b | probit_regression_extreme_coefficients (overwritten), _weighted_, model_standard_error_unavailable |
| IncidModifiedPoisson | fast_poisson_regression_*_cpp + R sandwich | L | conv (helper), ceil 25 on b and on eta, data separation check | modified_poisson_fit_unavailable (overwritten), _weighted_, modified_poisson_separation (SE) |
| IncidLogBinomial | fast_log_binomial_regression_*_cpp | L | conv, ceil 25, p <= 1, boundary count, KKT | log_binomial_arm_without_events, log_binomial_fit_unavailable (overwritten), _weighted_, wald_mle_on_parameter_space_boundary, score/gradient_confidence_interval_unavailable, *_ci_inversion_failed_at_boundary_mle, KKT prose |
| IncidBinomialIdentityRiskDiff | fast_identity_binomial_regression_*_cpp | L | conv, finite, mu in [0,1], boundary, KKT | model_fit_unavailable, binomial_identity_weighted_fit_unavailable, wald_mle_on_parameter_space_boundary, lik_ratio_confidence_interval_unavailable, identity_binomial_marginal_*, KKT prose |
| IncidGCompRiskDiff / RiskRatio | fast_logistic_regression_cpp + gcomp_logistic_post_fit_cpp | L; conv recorded only | ceil 25, covariate-drop ladder | gcomp_no_treatment_variation, gcomp_outcome_model_fit_unavailable, gcomp_standardized_effects_unavailable, gcomp_standard_error_unavailable, gcomp_standardized_effect_not_finite, RR resampling strings; W silent |
| IncidKKGCompRiskDiff / RiskRatio | + gcomp_logistic_cluster_post_fit_cpp | L | ceil 25 | as GComp; W silent |
| IncidKKModifiedPoisson | fast_poisson_regression_cpp + glm_cluster_sandwich_post_fit_cpp | L; **no conv**; W unchecked | ceil 25 on all b, mu>0 | kk_modified_poisson_fit_unavailable, modified_poisson_separation, sandwich_fit_unavailable |
| IncidKKCondLogitOneLik | fast_logistic_regression_*_cpp (stacked) | **C** (main, W, null, P) | full classifier, b_T ceil 10 | kk_clogit_combined_<code>, kk_clogit_combined_weighted_<code>, kk_clogit_combined_{no_informative_data, randomization_observed_statistic_unavailable}, {testing_type}_test_unavailable |
| IncidKKCondLogitIVWC | fast_logistic_regression_with_var_cpp | main L (conv only); **W C** | conv; post-hoc data separation | kk_clogit_ivwc_separation; both halves silent; W half dropped silently |
| IncidKKCondLogitGLMMIVWC / OneLik (abstract) | live: fast_logistic_regression_cpp + R Newton polish; fast_clogit_plus_glmm_cpp branch dead for both leaves | L | conv && !cap && stationary, ceil 50 all / 10 b_T, SE cap 10 (IVWC) / 1.25 (OneLik), |log sigma| <= 8 | no_data_for_clogit_plus_{glmm, reservoir_logit}, joint_likelihood_{extreme_treatment_coefficient, failed_to_converge, nonestimable, nonestimable_high_dimensional_... (sprintf), standard_error_unavailable}; W silent; reservoir null fit accepts finite neg_loglik |
| IncidKKGEE | gee_pairs_singletons_cpp | L; W no conv | conv, all |b| <= 1e4, SE in (0,1e4], separation | kk_gee_logistic_separation, kk_gee_fit_failed, kk_gee_estimate_unavailable, kk_gee_standard_error_unavailable, weighted_gee_estimate_unavailable |

### Ordinal

| Class | Kernel | Routing | Post-fit checks | Reason strings |
|---|---|---|---|---|
| OrdinalPropOddsRegr | fast_ordinal_regression_*_cpp | L; estimate-only branch drops `converged`; W conv silent | finite b_T, ssq>0, conv (SE path), cold retry, data-LP separation (SE) | ordinal_single_category, ordinal_cumulative_fit_unusable, ordinal_cumulative_separation, StandardModelCache strings |
| OrdinalCauchitRegr | fast_ordinal_cauchit_regression_*_cpp | L; **no conv**; W polr surrogate unchecked | finite, ssq>0 | as above |
| OrdinalCloglogRegr | fast_ordinal_cloglog_regression_*_cpp + R multistart | L; **no conv** | finite, ssq>0, lowest nll | as above |
| OrdinalOrderedProbitRegr | fast_ordinal_probit_regression_*_cpp | L | conv, finite, ssq>0 | as above |
| OrdinalAdjCatLogitRegr | fast_adjacent_category_logit_*_cpp | main L (**no conv**); **W C** | finite b_T, ceil 1e4, ssq>0 | ordinal_adj_cat_logit_coefficient_unusable, adj_cat_weighted_fit_failed (classifier code collapsed) |
| OrdinalStereotypeLogitRegr | fast_stereotype_logit_cpp + R multistart | **C** (main, W, P, null) | policy: b_T ceil 10, no cap or gradient check, correlation conditioning, flat-loading reduction | stereotype_logit_<code>, stereotype_treatment_only_fit_not_identified, stereotype_logit_weighted_fit_failed |
| OrdinalContRatioRegr | fast_continuation_ratio_regression_*_cpp | L; **no conv**, no ceil | finite, ssq>0 | StandardModelCache strings; W/R silent |
| OrdinalPartialProportionalOddsRegr | fast_ordinal_regression_* or VGAM::vglm -> ordinal::clm -> MASS::polr | L; clm/polr convergence ignored | fast path conv; VGAM finite logLik | ppor_fit_unavailable, ppor_standard_error_unavailable, sandwich_parts_unavailable_for_fit_backend; W silent |
| OrdinalGCompMeanDiff | fast_ordinal_regression_* + gcomp_ordinal_proportional_odds_post_fit_cpp | **U** | non-NULL only | **none** (generic wald_standard_error_unavailable) |
| OrdinalKKCLMM, ...Probit, ...Cauchit, ...Cloglog | fast_ordinal_clmm_cpp | L (`clmm_accept_fit`) | conv, gradient <= 1e-4 with Newton retry, ceil 1e4, SE in (0,1e4] | kk_clmm_{rcpp_failed, rcpp_not_stationary, rcpp_nonestimable, standard_error_unavailable, too_few_levels, weighted_too_few_levels, weighted_fit_failed, score_null_fit_unavailable}; clmm_variance_boundary never read |
| OrdinalKKGEE | ordinal_lor_gee_cpp | L; conv only triggers a cold refit; W is an independence PO fit, unchecked | robust vcov finite, min eigen>0, ceil 1e4, separation | ordinal_kk_gee_association_infinite, ordinal_kk_gee_fit_unavailable, ordinal_kk_gee_separation, sandwich_parts/design_unavailable |
| OrdinalKKGLMM | fast_ordinal_glmm_cpp | L | conv, !cap, finite gradient, ceil 1e4, log sigma < 8, SE in (0,1e4] | kk_glmm_{rcpp_failed, rcpp_nonestimable, rcpp_variance_nonestimable (estimate stage), weighted_too_few_levels, weighted_fit_failed}; variance_boundary_hit in diagnostics only |
| OrdinalKKCondAdjCatLogitRegr | clogit_helper (logistic kernel) | **C** (main, W) | b_T ceil 10, variance required, PD | ordinal_cond_clogit_<code>, ordinal_cond_clogit_fit_unavailable, ordinal_cond_clogit_too_few_categories, kk_cond_adj_cat_weighted_fit_failed |

### Proportion

| Class | Kernel | Routing | Post-fit checks | Reason strings |
|---|---|---|---|---|
| PropBetaRegr | fast_beta_regression_*_cpp | L; **no conv** (W conv) | finite b_T, ceil 100 all; vcov NULL if rcond<sqrt(eps) (silent) | beta_regression_coefficients_unusable, beta_weighted_fit_failed, beta_regr_marginal_* |
| PropFractionalLogit | fast_logistic_regression_*_cpp | L; **no conv** | finite, ceil 100, ssq>0 | fractional_logit_coefficients_unusable; W silent |
| PropGCompMeanDiff | fast_logistic_regression_* + gcomp_fractional_logit_* | L (weak); **no conv**, no ceil | finite b; drop / treatment-only fallbacks; bootstrap-sample pre-screen | set_failed_fit_cache silent (:216, :859), variance_cascade_exhausted |
| PropZeroOneInflatedBetaRegr | fast_zero_one_inflated_beta_cpp (+ R damped-Newton multinomial for W) | L; **no conv** | finite b_T; beta-block vcov fallback; inflation intercept fixed at -30 when no 0s/1s | model_standard_error_unavailable, zoib_weighted_beta_fit_failed, zoib_marginal_mean_diff_* |
| PropKKGEE | gee_pairs_singletons_cpp | L (mixin); W no conv | as IncidKKGEE (binary separation test applied to fractional y) | kk_gee_* strings |
| PropKKGLMM | inherits AbstractKKCondLogitGLMM (fast_clogit_plus_glmm_cpp) | L | ceil 1e4 all (abstract default 50), b_T 10, SE <= 10, |log sigma| <= 8 | joint_likelihood_* strings; W silent |

### Survival

| Class | Kernel | Routing | Post-fit checks | Reason strings |
|---|---|---|---|---|
| SurvivalCoxPHRegr | fast_coxph_regression_prebuilt_cpp; icen: icsp_ph_fit_cpp | L | conv (kept if b_T extreme), b_T ceil 20, generalized-inverse SE with stability tests; icen status == 0 | coxph_fit_failed, coxph_extreme_coefficients, coxph_weighted_extreme_coefficients, coxph_treatment_variance_{information_unavailable, not_positive, not_identified, unstable}, coxph_diverged_nuisance_coefficient, coxph_icenreg_extreme_coefficients, coxph_icenreg_nuisance_diverged; icen NULL silent |
| SurvivalStratCoxPHRegr | fast_stratified_coxph_regression_cpp + fallback ladder | L; LR null unchecked | conv, ceil 1e4, var>0 | strat_cox_fit_unavailable (also separation), strat_cox_standard_error_unavailable, strat_cox_too_few_informative_rows, strat_cox_(stratified_)fit_failed; W silent |
| SurvivalWeibullRegr | fast_weibull_regression(_general)_cpp + standardized polish | L; **`fit_accepted` ignored** (|b_T| > 5 not enforced) | conv, finite | StandardModelCache strings only; W silent |
| SurvivalDepCensTransformRegr | fast_dep_cens_transform_optim_cpp (8 starts) + dep_cens_unbounded_likelihood_code_cpp | L; R no conv, P skips unbounded check | unbounded pre-check, conv, ceil 1e4, SE>0; rho clamp accepted for estimate-only | dep_cens_{censoring,event}_times_fit_exactly, dep_cens_treatment_coefficient_unusable, dep_cens_rho_at_clamp, dep_cens_transform_{bootstrap_ci_unstable, score_pvalue_unstable, lik_ratio_ci_unavailable} |
| SurvivalGLMMWeibullFrailtyNormalOneLik | fast_weibull_frailty_cpp | L; LR null and P unchecked | conv, ceil 1e4, SE in (0,1e4]; sigma_u = 0 certified but unflagged | kk_weibull_frailty_no_events, _combined_variance_unusable, _combined_fit_failed; W silent |
| SurvivalGLMMWeibullFrailtyNormalIVWC | fast_weibull_frailty_cpp + fast_weibull_regression (reservoir) | L; **reservoir no conv** | matched conv, finite, ssq>0; no ceil | **none**; both halves silent |
| SurvivalGLMMWeibullFrailtyLoggammaOneLik | fast_clayton_weibull_aft_optim_cpp (3 theta starts) | L; null falls back to log theta = -12 or returns an unconverged fit | conv, finite, ssq>0; no ceil | kk_weibull_frailty_loggamma_fit_failed; log_theta_at_upper_bound, log_theta_null_floor_fallback never read |
| SurvivalGLMMWeibullFrailtyLoggammaIVWC | Clayton (matched), Weibull (reservoir, no conv) | L | no ceil | **none** |
| SurvivalKKLWACoxPHIVWC | fast_coxph_regression_cpp(cluster) | L; **no conv** | finite, ceil 1e4, SE in (0,1e4] | kk_lwa_cox_ivwc_{no_usable_component, extreme_estimate, standard_error_unavailable, weighted_no_usable_component} |
| SurvivalKKLWACoxPHOneLik | fast_coxph_regression_cpp(cluster) | L; R and LR null no conv | conv, ceil 1e4, SE <= 1e4 | kk_lwa_cox_combined_{variance_unusable, fit_failed}; W silent |
| SurvivalKKStratCoxPHIVWC | fast_stratified_coxph_regression_cpp + fast_coxph_regression_cpp | L | conv, ceil 1e4, var>0, SE <= 1e4 | kk_strat_cox_ivwc_{no_events, both_failed, weighted_no_events, weighted_both_failed} |
| SurvivalKKStratCoxPHOneLik | fast_stratified_coxph_regression_cpp(strata = pairs) | L; LR null unchecked | conv, ceil 1e4, SE <= 1e4 | kk_strat_cox_combined_{variance_unusable, fit_failed}; W silent |
| SurvivalKKRankRegrIVWC / OneLik | fast_gehan_aft_regression_cpp | L | conv, finite, **min_eigenvalue_information > 0**, ceil 1e4 | kk_rank_regr_ivwc_{no_usable_component, extreme_estimate, standard_error_unavailable, weighted_no_usable_component}, kk_rank_regr_onelik_{no_events, treatment_arm_no_events, fit_failed} |
| SurvivalKKWeibullMarginal | fast_weibull_regression_cpp + CR0a sandwich | L; **`fit_accepted` ignored** | conv, finite | kk_weibull_marginal_{no_events, treatment_arm_no_events, fit_failed}; W silent |
| (SurvivalKMDiff, SurvivalRestrictedMeanDiff, general censoring only) | turnbull_npmle_cpp | **U** (`converge` never read) | none | none |

## 4. UNMAPPED strings and proposed new codes

Each fits neither an existing code nor one proposed in v1.1.0-TODO-335.

| Suggested code | Category | Severity | Strings / signals | Why |
|---|---|---|---|---|
| `association_unbounded` | unbounded_likelihood | failure | `ordinal_kk_gee_association_infinite` (C++ `association_infinite`, src/fast_ordinal_lor_gee.cpp:397) | The GEE's working local odds ratio diverges (perfectly ordered pairs). It is a nuisance association, not a variance component or the likelihood. It could be folded into `likelihood_unbounded`, but the user advice differs (merge categories), so keep it apart. |
| `parameters_not_identified` | rank_deficient | failure | `stereotype_treatment_only_fit_not_identified` (ordinal_stereotype_logit.R:507) | K >= 3 with no covariate leaves the loadings unidentified: a model property, not aliasing of columns. |
| `data_separated` | separation | failure (treatment) / warning via nuisance_separation | pre-fit LP checks `edi_binary_data_separated`, `edi_ordinal_cumulative_data_separated` (helper_robust_sandwich.R:587,:638); `*_count_mle_not_finite` if the owner reads those as separation | Separation proven from the data before or instead of a fit. Today it is reported under fit-outcome names (modified_poisson_separation, kk_gee_logistic_separation). It is distinct from `extreme_treatment_coefficient`, which is inferred from |b| against a class-specific ceiling. |
| `standard_error_above_ceiling` | standard_error_unavailable | failure | `joint_likelihood_standard_error_unavailable` (SE cap 10 / 1.25), the 1e4 SE caps (KK GLMM, CLMM, GEE, Cox, frailty), the 1e6 quantile SE cap | A finite SE rejected as implausible. It is not "unavailable"; it is usually separation or a flat likelihood. The caps differ by class (1.25 to 1e6). |
| `fallback_model_used` | fallback_model (new category) | warning | `treatment_only_fallback`, `full_fit_unusable` (count_robust_poisson.R:472), `full_kk_hurdle_poisson_onelik_fit_failed_to_converge` (count_KK_cond_poisson.R:1211,:1355), `independent_full_model_components` / `plain_cold_start_retry` (ZA:1355,:1364), the IVWC mean-difference / IQR-SE / intercept-only substitutes, the dropped reservoir or failed IVWC half, the ordinal weighted-OLS surrogate, the g-computation covariate-drop ladder | The reported estimate comes from a different model than the one requested. The user should know. A covariate dropped beyond the QR rank is a related case already warned (`warn_hardened_column_drop`). |
| `nuisance_not_converged` (or a `block` field, see below) | not_converged | failure | C++ `hurdle_converged = FALSE` (fast_hurdle_negbin.cpp:781,:853); the hurdle-part fit of HurdlePoisson | The hurdle (zero) part failed while the count part converged; there is no code to say which block. |
| `root_not_bracketed` | procedure: ci_search_failed | failure | C++ Brent `EDI_BRENT_NO_SIGN_CHANGE` (_helper_functions_core.h:2345), `rand_*_ci_search_bounds_failed` | The CI root search found no sign change. Today the kernel returns NA and the cause is lost. |
| procedure codes (table 2b) | `resampling_*`, `ci_search_failed`, `lik_test_unavailable`, `param_bootstrap_refit_failed` | failure | about 120 strings in section 2b | These are aggregate outcomes of procedures, not of a fit. Recommendation: a second table, `EDI_PROCEDURE_DIAGNOSTIC_CODES`, with the same severity vocabulary, kept out of the fit taxonomy. Per-replicate refit failures should be counted by fit code (e.g. "37 of 1000 replicates `not_converged`, 5 `extreme_treatment_coefficient`"), not given new names. |

Data-degenerate additions that fit the proposed sub-codes (no new code needed, listed so the owner can confirm):
`ordinal_single_category` and the `*_too_few_levels` / `too_few_categories` strings -> `response_constant`; C++ quantile
`zero_residual_spread` -> `response_constant`; `no_outcome_variation_within_arms` -> `response_constant`;
`*_no_discordant_pairs`, `*_no_positive_weights`, `*_no_rows`, fewer than p+5 discordant pairs ->
`insufficient_observations`.

### Proposed codes that no class needs today (drop or keep?)

- `simplex_degenerate`, `optimizer_warning` (existing): only reachable through `edi_classify_optim_result()`, which has
  no caller. Either drop them, or route the R-package optimizers (`MASS::polr` uses `optim`; its `$convergence` is
  ignored today) through `edi_classify_optim_result()` and keep them. Recommendation: keep, and route polr, clm and VGAM
  through it.
- Every *proposed* code has at least one class that needs it (section 2a). `zinb_zip_limit` has exactly one (ZINB).
- `gradient_norm_nonfinite`: only the classifier sets it; no class string corresponds.

### Proposed codes to split or merge

- **Split the variance flag.** `variance_boundary_hit` (C++, `|log sigma| >= 5`) and every R-side `|log sigma| > 8`
  test must report which end was hit, so that `variance_component_at_zero` (warning) and `variance_component_unbounded`
  (failure) can be told apart. Today both ends get one flag, and the classifier calls it the warning category
  `variance_boundary`. That is wrong for the upper end (DECISION-v1.1.0-TODO-325d rules the upper end not converged).
- **Separation on all coefficients vs on the treatment.** Recommend one shared rule: `extreme_treatment_coefficient`
  applies only to b_T (already so in the classifier, DECISION-v1.1.0-TODO-325c (a)); divergence of any other
  coefficient is `nuisance_block_separation`. This changes verdicts in every class with a ceiling on all coefficients
  (logit 50, probit 10, the 25 / 100 / 1e4 classes).
- **Add a `block` attribute instead of more codes.** Several outcomes repeat by parameter block (treatment, nuisance
  coefficients, zero / hurdle part, variance component, dispersion, association). A `block` field in the diagnostics
  would cover `nuisance_not_converged`, nuisance vs treatment separation, and the zero-part cases without multiplying
  codes. Recommended alternative to adding `nuisance_not_converged`.
- **Merge.** `loading_boundary_treatment_only` moves from separation to boundary_optimum / `parameter_at_bound_kkt`.
  `kkt_at_boundary` stays an information-provenance label (inference_class_registry.R:1756-1813), not a reason code;
  the TODO lists it as replaced, but it is not emitted as a reason.
- **Severity.** `nuisance_block_separation` as `warning` matches DECISION-v1.1.0-TODO-326b for ZINB. But
  `zero_part_separated_count_unidentified` (ZA:1300) makes the *treatment* SE NA: under the proposal that case is a
  `failure` for the SE stage. Recommend that severity be recorded per stage (estimate, SE), as the
  `nonestimable_stage` field already does.

## 5. Kernel-side signals the classifier needs and kernels do not return

From the C++ read of `src/` (field line numbers in the C++ files named):

| Needed for | Missing or inconsistent today |
|---|---|
| `boundary_optimum` certified vs **`boundary_not_certified`** | `fast_weibull_frailty_cpp` computes `at_variance_boundary` (src/fast_weibull_frailty.cpp:460,:483) and does not return it. `fast_clogit_plus_glmm_cpp` certifies (:784) and does not say so. `certify_variance_lower_bound()` (_helper_functions_core.h:2268) returns `certified` / `at_bound` with no result-list field. NegBin `accept_negbin_poisson_boundary_convergence()` has two certification paths (decrement vs legacy gradient probe) the caller cannot tell apart. Log/identity binomial return `n_active_bounds`, but `kkt_converged == converged`, so there is no separate certified flag. GLMM `variance_boundary_hit` is barrier-based (|log sigma| >= 5) and never certified. `fast_gaussian_lmm_cpp` has no certification at all (sigma_b -> 0 ends `converged = FALSE`; a candidate for the 324c rule). ZOIB has no flag for an inflation probability at 0 or 1; dep-cens none for the log sigma / rho bounds. |
| `limit_model` | NegBin, HurdleNegBin and ZINB return `dispersion_at_poisson_boundary`; ZINB also returns `zero_inflation_at_boundary` and `reduced_model`. ZAP and ZOIB have no zero-inflation-vanishes flag. HurdleNegBin does not report a vanishing hurdle part. The ZINB ridge-limit kernel reports `poisson_limit` only through `dispersion_at_poisson_boundary`, and returns no `b` and no `hit_iteration_cap`. |
| `unbounded_likelihood` | Only dep-cens has a pre-check (a separate kernel returning an int code). The sigma -> infinity end is not covered (_helper_functions_core.h:2254, DECISION-v1.1.0-TODO-325d). GLMMs fold it into `variance_boundary_hit`; gaussian_lmm, frailty and clogit+GLMM report nothing. Clayton's theta upper bound is only `log_theta_at_upper_bound`; lor-GEE phi = infinity is the string `association_infinite`. |
| `nuisance_separation` | ZINB and ZAP report `zero_part_separation_ridge`. The ordinal kernels (cumulative, adjacent, continuation-ratio, stereotype, GLMM, CLMM), modified Poisson / GEE (eta clamped at ±20), the HurdleNegBin hurdle part and Cox (monotone likelihood; convergence is a change in log-likelihood, src/fast_coxph_regression.cpp:464) report nothing. Logistic and probit detect saturation internally (fast_logistic_regression.cpp:421-425, fast_probit_regression.cpp:292-312) and do not return it. |
| `rank_deficient` | Only OLS and robust regression (`rank`) and icsp (`status` 2) report it. No likelihood or GLMM kernel reports rank or aliasing; it shows up only as an information failure. |
| `rounding_plateau` | `decrement_plateau` is returned by the cumulative / fixed-link ordinal kernels, NegBin, ZAP and Weibull (always FALSE there). Beta regression (src/fast_beta_regression.cpp:410) and ZINB (src/fast_zinb.cpp:797-798) compute it and do not return it (the beta roxygen at :555 says it does: a bug). Adjacent-category, continuation-ratio, stereotype, Cox, ZOIB, hurdle NB, Clayton, dep-cens, gaussian_lmm, the GLMMs, clogit+GLMM, Weibull frailty and cpoisson use the shared rule and still return no `newton_decrement` / `decrement_plateau`. The legacy IRLS kernels (logistic, probit, Poisson, log-binomial, GEE, robust, Gehan) never compute it: they still use the relative glm()-style decrement (`newton_decrement_converged()`, _helper_functions_core.h:1532). |
| `iteration_cap` | No cap flag: icsp_ph_fit_cpp (maxIter 10000 silent), ordinal_lor_gee_cpp, turnbull (message only), fast_zinb_ridge_limit_cpp, lrt_ci_nr_cpp. |
| basic fields | No `converged`: icsp_ph_fit_cpp, lrt_ci_nr_cpp / pval_invert_ci_cpp (NA only). No `gradient_norm`: log/identity binomial, robust, lor-GEE, icsp, turnbull. No `min_eigenvalue_information`: GEE, gaussian_lmm, Weibull frailty, clogit+GLMM, Poisson/logistic/ordinal GLMMs, cpoisson, log-binomial, ZINB ridge, icsp. Iteration counts under names the classifier does not read: `niter` (gaussian_lmm, GEE, Clayton, dep-cens), `numit` (turnbull). Several kernels return `hessian` as minus the information (e.g. Weibull frailty); policies must never list `hessian` as an information field. |
| status strings | Free-text `message` / `error` / `failure_message` / `exception_message` (Gehan, Clayton, dep-cens, hurdle NB, ZAP, turnbull) and the ZINB ridge `reason`. These need fixed codes. |

Python: neither `EDI_SOLVER_DIAGNOSTIC_CODES` nor a classifier is exposed. Step 2 has to add both (the C++ core is
shared). The bindings do not pass `newton_decrement` / `decrement_plateau` today.

## 6. Non-numerical reasons (out of scope; for the owner to confirm the boundary)

- **Design / procedure unsupported:**
  - `*_jackknife_not_supported` (negbin, zero_augmented_poisson, hurdle_negbin, wilcox_hl, kk_wilcox_hl, dep_cens_transform), `jackknife_block_size_gt_one_unsupported`, `jackknife_always_nonestimable`, `jackknife_unavailable`
  - `count_likelihood_asymp_block_size_gt_one_not_supported`, `zero_augmented_poisson_bca_not_supported`, `dep_cens_transform_{bayesian_bootstrap,randomization}_not_supported`
  - `*_randomization_ci_scale_mismatch` (gehan_wilcox, log_rank, km_diff, rmst, strat_cox, log_hazard_ratio), `ordinal_model_coefficient_randomization_ci_not_supported`
  - `rand_score_*_requires_*` (fixed_pairs, right_censoring, median, conditional_estimand, delta_zero)
  - `sandwich_not_available_for_interval_censored_cox`, `sandwich_marginal_estimand_unsupported`, `sandwich_fit_differs_from_class_fit`
  - `wilcoxon_{incidence_response,censored_survival}_unsupported`, `pooled_var_mean_diff_censoring_unsupported`, `transform_responses_incidence_not_supported`, `stratified_fisher_nonzero_delta_not_supported`
  - `kk_clmm_too_many_levels` (K > 20)
  - `cmh_requires_*`, `extended_robins_requires_*`, `exact_*_requires_*_design`, `paired_sign_test_requires_matching_design`, `kk_design_required`, `requires_kk_matching_design`, `response_type_not_supported`, `estimate_type_not_supported`, `bartlett_not_supported`, `design_has_no_*`
- **Bookkeeping / internal:** `kk_clogit_combined_match_data_unavailable`, `kk_clogit_combined_weighted_match_data_unavailable`,
  `kk_clogit_combined_likelihood_test_spec_unavailable`, `kk_hurdle_poisson_onelik_weighted_length_mismatch`,
  `custom_estimate_unavailable`, `custom_standard_error_unavailable` (user-supplied functions),
  `wald_degrees_of_freedom_unavailable`, `ratio_estimate_not_positive`, `wald_standard_error_zero`, the debug draw-capture
  tags in dep-cens (`nonfinite_y_sim`, `nonfinite_event_sim`, `nonfinite_params_null`, `nonfinite_warm_start`,
  `nonfinite_warm_fisher`, `single_event_class`, `nonpositive_y_sim`, `nonbinary_event_sim`), and `time_limit` /
  `worker_killed` (suite and MILP).
- **Estimand-level, not a fit:** `km_median_not_reached`, `jackknife_median_unreliable`,
  `km_brookmeyer_crowley_bound_unavailable`, `{log_rank,gehan_wilcox}_null_variance_zero`,
  `rank_test_asymptotic_pvalue_unavailable`, `classical_variance_unavailable`, `classical_dispersion_unavailable`,
  `gcomp_dispersion_unavailable`.
- **Non-optimizing classes** (27): ContinOLS, ContinLin, ContinKKOLSIVWC, ContinKKOLSOneLik, BaiAdjustedTKK14/21,
  AllKKMeanDiffIVWC, AllSimpleMeanDiffPooledVar, AllSimpleAverageDiff, AllKKWilcoxIVWC, AllSimpleWilcox, IncidCMH,
  IncidExtendedRobins, IncidExactBinomial, IncidExactZhang, IncidExactFisher, IncidWald, IncidNewcombeRiskDiff,
  IncidMiettinenNurminenRiskDiff, IncidKKNewcombeRiskDiff, IncidRiskDiff, OrdinalJonckheereTerpstraTest,
  OrdinalPairedSignTest, OrdinalRidit, SurvivalGehanWilcox, SurvivalLogRank, SurvivalKMDiff and
  SurvivalRestrictedMeanDiff (both Turnbull EM under general censoring, see section 3), plus the custom / suite classes.
  Their data-degenerate strings (empty arm, no events, no discordant pairs) are in section 2a, because
  `data_degenerate` covers them.
