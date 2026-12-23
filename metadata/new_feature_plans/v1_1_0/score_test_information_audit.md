# Score-test information audit (v1.1.0-TODO-311)

Audit, 2026-12-11 (Claude), of what information matrix every likelihood class's score (Rao) test uses under
`information = "auto"`, whether a matrix the class calls "Fisher" really is the expected information, and whether the
score test holds its size. Follow-up to v1.1.0-TODO-306 / [DECISION-v1.1.0-TODO-306](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-306)
(beta regression returned the observed Hessian as `fisher_information`).

## How "auto" resolves

`get_default_information_source()` (`inference_all_abstract_asymp_lik.R` ~L640) returns `"fisher"` when the class's
`supports_fisher_information()` is TRUE, else `"observed"`. `get_information_matrix()`
(`inference_ext_information_matrix.R`) then reads the likelihood-test spec's `fisher_information(fit)` or
`observed_information(fit)` hook (falling back to the fit's field of that name). The resolved source is the one asked
for: an observed-only class never reaches a `fisher_information` field, so a mislabelled Fisher field there is latent
(it would bite only if the class were switched to `supports_fisher_information() = TRUE`). No class in the registry
reaches the `"legacy"` branch.

Scope: the 39 classes whose registry entry (`EDI_UNIFIED_CLASS_SUPPORT`) offers asymptotic test `"score"`: 11 with
`information = c("auto", "fisher", "observed")` (9 before v1.1.0-TODO-306, plus `InferencePropBetaRegr` and
`InferencePropZeroOneInflatedBetaRegr`, which the 306 fix is adding) and 28 with `c("auto", "observed")`.

## Method

- **Source trace.** Each class's `get_likelihood_test_spec()` hooks were followed into the C++ (`-hessian(params)` of
  the objective, a y-free weight matrix, or a closed form in R).
- **Numeric checks** (golden fixtures, n = 48, `pkgload::load_all(compile = FALSE)`): the matrix used at the null fit
  against a numDeriv Hessian of the negative log-likelihood (observed) and against a closed-form expected information
  (binary GLMs, NB beta block); canonical links checked as used = numDeriv Hessian; for adjacent-category and
  continuation-ratio, whether the C++ Hessian changes when y is resampled (no change = observed equals expected).
- **Null size**, 300 draws per class, n = 50, alpha 0.05, no treatment effect; iBCRD (KK14 for KK / frailty classes,
  stratified blocking for `InferenceSurvivalStratCoxPHRegr`); covariates x1 ~ N(0,1), x2 binary; responses as in the
  golden fixtures with the treatment coefficient set to 0 (NB-family classes: NB(size = 2) counts). Columns: score
  under "auto", each information the class offers, LR and Wald, all through `compute_pval(delta = 0, ...)`. Monte Carlo
  SE at 0.05 is 0.013 (95% band 0.027-0.075).
- **Expected-information experiments** where the observed-information score over-rejected and the expected
  information is computable: the same draws, score statistic recomputed from the class's own null fit and score with
  (i) the zero-truncated NB expected information, enumerated exactly over y (hurdle NB count part), (ii) the
  closed-form binomial expected information X'WX, W = (dmu/deta)^2 / (mu(1 - mu)) (log and identity links; interior
  null fits only, since boundary fits use the KKT information).

Harness scripts (not committed) were in `$TMPDIR/a311/` (`size.R`, `numcheck*.R`, `hnb_expected.R`,
`binom_expected.R`).

## Classification counts

| Classification | Classes |
|---|---|
| expected (true Fisher, used under "auto") | 5 |
| observed = expected by theory (canonical link, or beta block with sigma^2 plugged in) | 9 |
| observed (Hessian of the log-likelihood) | 18 |
| observed, Cox partial likelihood (no expected analogue in use) | 4 |
| hybrid (observed Hessian with the beta-variance cross block zeroed) | 1 |
| observed under the Fisher name (the 306 defect) | 2 (beta, ZOIB; fix in progress under v1.1.0-TODO-306) |
| legacy | 0 |

No class other than the two beta-regression classes returns the observed information under the Fisher name to a
score test, so there was no further straightforward 306 instance to fix. Size problems of the score test that the
information choice explains: `InferenceCountHurdleNegBin`, `InferenceIncidLogBinomial` (and mildly
`InferenceIncidBinomialIdentityRiskDiff`), the Weibull family (`InferenceSurvivalWeibullRegr` and the two Weibull
frailty classes). Owner decisions filed: DECISION-v1.1.0-TODO-311a-d.

## Table

Size columns: score under "auto" / score with `information = "observed"` / with `"fisher"` (when offered) / LR / Wald.
"=" means the same matrix as "auto".

| Class | Family / link | Matrix used under "auto" | Classification | Evidence | Null size (auto / obs / fisher / LR / Wald) | Verdict |
|---|---|---|---|---|---|---|
| InferenceCountPoisson | Poisson / log | spec `fisher_information`: `-get_poisson_regression_hessian_cpp(X, b)` (no y) | expected; = observed by theory (canonical) | used vs numDeriv observed Hessian 1.1e-6 | not run (equal by theory) | OK |
| InferenceIncidLogRegr | binomial / logit | `-get_logistic_regression_hessian_cpp(X, b)` (no y) | expected; = observed (canonical) | used vs numDeriv 7.7e-7 | not run (equal by theory) | OK |
| InferenceIncidProbitRegr | binomial / probit | `-get_probit_regression_hessian_cpp(X, b)`: weights phi^2 / (Phi(1 - Phi)), no y | expected (correctly labelled Fisher) | used vs closed-form expected 3e-16; vs numDeriv observed 3.9e-2. The spec's **`observed_information` hook returns the same expected matrix** | 0.047 / 0.047 (= expected) / 0.047 / 0.050 / 0.050 | Score OK. Reverse mislabel: "observed" is the expected information, so the Wald SE (always "observed", v1.0.6-TODO-156) and `information = "observed"` use expected. DECISION-v1.1.0-TODO-311d |
| InferenceOrdinalPropOddsRegr | cumulative / logit | `ordinal_cumlink_expected_information(..., "logit")` | expected | verified exactly in v1.0.6-TODO-142; fisher vs observed differ 4.2e-2 here | 0.053 / 0.060 / 0.053 / 0.060 / 0.057 | OK |
| InferenceOrdinalCloglogRegr | cumulative / cloglog | `ordinal_cumlink_expected_information(..., eta_sign = 1)` | expected | v1.0.6-TODO-142; differ 1.5e-1 | 0.063 / 0.077 / 0.063 / 0.073 / 0.067 | OK; expected better than observed |
| InferenceOrdinalCauchitRegr | cumulative / cauchit | `ordinal_cumlink_expected_information(..., "cauchit")` | expected | v1.0.6-TODO-142; differ 1.1e-1 | 0.063 / 0.090 / 0.063 / 0.090 / 0.043 | OK; expected clearly better (observed 0.090) |
| InferenceOrdinalOrderedProbitRegr | cumulative / probit | `ordinal_cumlink_expected_information(..., "probit")` | expected | v1.0.6-TODO-142; differ 4.7e-2 | 0.053 / 0.057 / 0.053 / 0.057 / 0.057 | OK |
| InferencePropBetaRegr | beta / logit + log phi | was the C++ `fisher_information` = observed (`fit.XtWX`); 306 fix adds `expected_information` and points the spec's `fisher_information` at it | observed under Fisher name -> expected (in progress) | DECISION-v1.1.0-TODO-306 (size 0.069 observed vs 0.043 expected, n = 48) | in progress (v1.1.0-TODO-306); not re-run here (kernel not rebuilt) | in progress (v1.1.0-TODO-306) |
| InferencePropZeroOneInflatedBetaRegr | ZOIB | C++ `fisher_information` = `observed_information`; 306 fix adds `expected_information` | observed under Fisher name -> expected (in progress) | `fast_zero_one_inflated_beta.cpp` ~L563-567 | in progress (v1.1.0-TODO-306) | in progress (v1.1.0-TODO-306) |
| InferenceContinOLS | Gaussian / identity | `X'X / sigma2_hat` (full-model sigma^2 fixed) | = observed by theory (beta block, sigma^2 plugged in) | spec closed form | not run | OK (score = Wald = LR algebraically) |
| InferenceContinLin | Gaussian / identity (Lin interactions) | `X'X / sigma2`, sigma^2 = full RSS / (n - p) | = observed by theory | `linear_likelihood_test_spec()` | not run | OK |
| InferenceContinKKOLSOneLik | Gaussian / identity, KK stacked | `X'X / sigma2` (overrides `get_score_test_information_matrix` to the Fisher hook) | = observed by theory | spec closed form | not run | OK |
| InferenceIncidKKCondLogitOneLik | conditional logit + reservoir logit (stacked logistic) | `-get_logistic_regression_hessian_cpp(X, b)` | = observed by theory (canonical) | y-free weights mu(1 - mu) | 0.061 / = / - / 0.075 / 0.033 | OK |
| InferenceIncidKKCondLogitGLMMOneLik | clogit + reservoir logit (`uses_reservoir_logit() = TRUE`) | `clogit_reservoir_logit_information()`: Z'diag(wt mu(1 - mu))Z | = observed by theory (canonical) | spec closed form | 0.058 / = / - / 0.068 / 0.035 | OK |
| InferenceIncidKKCondLogitGLMMIVWC | as above (legacy IVWC class) | as above | = observed by theory | as above | 0.038 / = / - / 0.059 / 0.010 | OK (score slightly conservative) |
| InferenceOrdinalAdjCatLogitRegr | adjacent-category logit | `-get_adjacent_category_logit_hessian_cpp(X, y, params)` | = observed by theory (canonical multinomial) | Hessian unchanged when y is resampled (0.0) | 0.053 / = / - / 0.057 / 0.037 | OK |
| InferenceCountNegBin | NB2 / log, (beta, log theta) | `-get_negbin_regression_hessian_cpp(X, y, ...)` | observed | used vs numDeriv Hessian 5.6e-7 (5 x 5) | 0.060 / = / - / 0.053 / 0.057 (NB(2) data) | OK |
| InferenceCountHurdleNegBin | logit hurdle + zero-truncated NB count part; test on the count part | C++ `observed_information` = `fun.hessian()` of the truncated NB (its `fisher_information` field is the same observed matrix, latent mislabel) | observed | `fast_hurdle_negbin.cpp` ~L744-759 | **0.135** / = / - / 0.071 / 0.083. Enumerated expected information on the same draws: **0.054** | **Size problem.** DECISION-v1.1.0-TODO-311a |
| InferenceCountHurdlePoisson | logit hurdle + truncated Poisson | observed Hessian (zero-augmented kernel; `fisher_information` field = observed, latent) | observed | `fast_zero_augmented_poisson.cpp` ~L633-651 | 0.047 / = / - / 0.047 / 0.083 | OK |
| InferenceCountZeroInflatedPoisson | ZIP | observed Hessian (`get_zero_augmented_poisson_hessian_cpp`) | observed | as above | 0.033 / = / - / 0.033 / 0.063 (Wald NA 31%) | Score OK; ZIP calibration is v1.1.0-TODO-308 |
| InferenceCountZeroInflatedNegBin | ZINB | observed Hessian (`get_zinb_hessian_cpp`) | observed | `fast_zinb.cpp` ~L862 | 0.097 / = / - / 0.110 / 0.112 | All tests liberal (no zero inflation in the data, boundary fits); not information-driven; v1.1.0-TODO-308 |
| InferenceIncidBinomialIdentityRiskDiff | binomial / identity | `-get_identity_binomial_regression_hessian_cpp(X, y, b)` (FD), KKT information at a boundary fit | observed | used vs numDeriv 9e-4; vs expected 0.32 | 0.060 / = / - / 0.054 / 0.049. Interior null fits: observed 0.068, closed-form expected 0.045 (222 of 298) | Mild; folded into DECISION-v1.1.0-TODO-311b |
| InferenceIncidLogBinomial | binomial / log | `-get_log_binomial_regression_hessian_cpp(X, y, b)` (FD), KKT information at a boundary fit | observed | used vs numDeriv 4.9e-5; vs expected 0.39 | **0.084** / = / - / 0.043 / 0.053. Interior null fits: observed **0.100**, closed-form expected **0.035** (201 of 299) | **Size problem.** DECISION-v1.1.0-TODO-311b |
| InferenceOrdinalContRatioRegr | continuation-ratio logit | `-get_continuation_ratio_regression_hessian_cpp(X, y, params)` | observed (y sets the risk sets, so observed differs from expected) | Hessian changes 0.21 when y is resampled | 0.070 / = / - / 0.067 / 0.067 | OK (matches LR) |
| InferenceOrdinalStereotypeLogitRegr | stereotype logit | `-get_stereotype_logit_hessian_cpp(X, y, params)` | observed | source | 0.130 / = / - / 0.110 / 0.103 | All tests liberal at n = 50 (known multimodal / weakly identified likelihood); score 0.02 above LR, within 2 MC SE. No information change proposed |
| InferenceSurvivalWeibullRegr | Weibull AFT, right-censored | `-weibull_kernel_hessian(X, y, dead, params)` | observed | source (y-dependent) | **0.127** / = / - / 0.080 / 0.090 | **Size problem.** DECISION-v1.1.0-TODO-311c |
| InferenceSurvivalDepCensTransformRegr | dependent-censoring transformation model | `-get_dep_cens_transform_hessian_cpp(X, y, dead, b)` | observed | source (`fast_survival_models_optim.cpp`; its `fisher_information` field = observed, latent) | 0.077 / = / - / 0.070 / 0.067 | OK (matches LR) |
| InferenceSurvivalGLMMWeibullFrailtyLoggammaOneLik | Weibull AFT + log-gamma (Clayton) frailty, KK pairs | fit `observed_information` (objective Hessian) | observed | `fast_survival_models_optim.cpp` ~L784-795 | 0.087 / = / - / 0.073 / 0.077 | Mild excess; part of DECISION-v1.1.0-TODO-311c |
| InferenceSurvivalGLMMWeibullFrailtyNormalOneLik | Weibull AFT + normal frailty, KK pairs | fit `observed_information` (`fast_weibull_frailty.cpp` `obj.hessian`) | observed | source | 0.083 / = / - / 0.053 / 0.067 | Mild excess (vs LR 0.053); part of DECISION-v1.1.0-TODO-311c |
| InferenceCountKKGLMM | Poisson GLMM (KK pairs) | `-get_poisson_glmm_hessian_cpp(X, y, group, params)` (GH quadrature) | observed | source | 0.057 / = / - / 0.057 / 0.043 | OK |
| InferenceOrdinalKKGLMM | cumulative-logit GLMM | spec "observed" hook reads the fit's `fisher_information`, which `fast_ordinal_glmm.cpp` (~L548) fills with `obj.hessian()` | observed (C++ field named Fisher, read through the observed slot) | source | 0.070 / = / - / 0.070 / 0.067 | OK; the field name is a latent mislabel |
| InferencePropKKGLMM | clogit + logistic GLMM on proportions | `get_clogit_plus_glmm_hessian_cpp()` | observed | source | 0.000 / = / - / 0.000 / 0.000 (p-values 0.53-1.00) | Every test is extremely conservative: a binomial likelihood on continuous proportions has no dispersion. A model-level issue, not an information one; reported to the owner |
| InferenceCountKKCondPoissonOneLik | conditional Poisson + reservoir Poisson | fit `observed_information` (`fast_cpoisson_combined.cpp` ~L401; `fisher_information` field = same, latent) | observed | source | 0.040 / = / - / 0.040 / 0.040 | OK |
| InferenceCountKKHurdlePoissonOneLik | combined hurdle Poisson | fit `observed_information` / `combined_hurdle_hessian()` | observed | source (`fast_hurdle_poisson_glmm.cpp` ~L586-596) | 0.027 / = / - / 0.030 / 0.027 | OK (all slightly conservative) |
| InferenceSurvivalCoxPHRegr | Cox PH | `-get_coxph_hessian_cpp(X, y, dead, b)` | observed, partial likelihood | source | 0.070 / = / - / 0.070 / 0.070 | OK (matches LR) |
| InferenceSurvivalStratCoxPHRegr | stratified Cox PH | `-get_stratified_coxph_hessian_cpp()` | observed, partial likelihood | source | 0.073 / = / - / 0.073 / 0.070 | OK |
| InferenceSurvivalKKLWACoxPHOneLik | Cox PH (LWA, KK) | `-get_coxph_hessian_cpp()` | observed, partial likelihood | source | 0.070 / = / - / 0.070 / 0.067 | OK |
| InferenceSurvivalKKStratCoxPHOneLik | pair-stratified Cox PH | `-get_stratified_coxph_hessian_cpp()` | observed, partial likelihood | source | 0.053 / = / - / 0.063 / 0.040 | OK |
| InferenceContinKKGLMM | Gaussian LMM (KK pairs) | `get_gaussian_lmm_fisher_cpp()` (a finite-difference **observed** Hessian despite its name) with the beta-variance cross block set to 0 | hybrid (observed blocks, expected-style block diagonal) | source; cross block exactly 0 at the null fit | 0.087 / = / - / 0.100 / 0.137 | All tests liberal at n = 50 (ML variance components, about 12 pairs); score is the best of the three. Not information-driven |

## Latent field mislabels (no current effect on the score test)

These C++ fits return a field named `fisher_information` that holds the observed Hessian. Each class is observed-only,
so "auto" never reads it, and `"fisher"` is not offered. The 306 defect would come back if one of them were switched to
`supports_fisher_information() = TRUE` without exporting a real expected information:
`fast_hurdle_negbin.cpp` (~L759, L909), `fast_zero_augmented_poisson.cpp` (~L355, L585, L651), `fast_survival_models_optim.cpp`
(~L704, L795), `fast_cpoisson_combined.cpp` (~L402), `fast_ordinal_glmm.cpp` (~L548), `fast_hurdle_poisson_glmm.cpp`
(~L596), `fast_logistic_glmm.cpp` (~L604), `fast_stereotype_logit.cpp`, `fast_continuation_ratio_regression.cpp`,
`fast_adjacent_category_logit.cpp` (equal by theory there), `fast_gaussian_lmm.cpp` (~L520,
`get_gaussian_lmm_fisher_cpp`). Renaming them is a no-result-change cleanup; no decision filed.

## Outcome

- No code changed under v1.1.0-TODO-311: the only observed-under-Fisher-name classes are the two beta classes that
  v1.1.0-TODO-306 is fixing.
- Owner decisions filed in `PENDING_DECISIONS.md`: DECISION-v1.1.0-TODO-311a (hurdle NB), -311b (log / identity
  binomial), -311c (Weibull family), -311d (probit "observed" hook holds the expected information).
