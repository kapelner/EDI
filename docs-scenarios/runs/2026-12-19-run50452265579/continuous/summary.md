# Summary: continuous outcomes, run 2026-12-19 (EDI 1.0.6)

## Goal
A careful applied statistician analysing a two-arm trial (n = 70, unequal arms 32/38, covariates age, sbp and smoker, 3 gross outliers, true effect 3) wants:
- the mean difference, the OLS/ANCOVA and Lin estimates, and the robust and median-regression estimates;
- each with a valid 95% CI and p-value from the asymptotic, bootstrap and randomization families;
- the model-based numbers cross-checked against `lm` + `sandwich`, `quantreg` and `MASS`;
- the same analysis repeated under a KK21 matching-on-the-fly design with the KK matched-pair estimators.

Data: simulated with base R, `set.seed(2026)` (saved in `trial.csv`); KK outcomes use `set.seed(77)`. No EDI data generation.

## Big change since the last run
The API has moved to unified verbs: `compute_se/ci/pval(procedure = edi_wald()/edi_asymp()/edi_bootstrap()/edi_randomization()/...)`, with `procedure_used()` reporting the resolved procedure. The old `compute_asymp_confidence_interval()` family and `use_rcpp` are gone. I used only the new API.

## Finished
- **Fixed Bernoulli design, Wald.** `InferenceContinOLS` (every `se`: classical, HC0–HC5, HC4m, class_default; df rules residual, Bell-McCaffrey, Imbens-Kolesar, Inf), `InferenceContinLin` (classical, HC0–HC3), `InferenceContinQuantileRegr` (tau 0.25/0.5/0.9) and `InferenceContinRobustRegr` (MM and M; class_default, HC0, HC1). All agree with lm/vcovHC/rq(nid)/t.test exactly. Robust M HC0/HC1 agree with `sandwich(rlm)` to 4 digits; robust MM agrees with `MASS::rlm` to 3 significant digits (2.8377 vs 2.8385).
- **Likelihood tests.** score, gradient, LR, Bartlett-approx and Bartlett for OLS/Lin/KK OLS OneLik; one-sided; `information` values. This is where F2 and F3 come from.
- **Randomization.** Estimate and score statistics, delta ≠ 0, one-sided, supplied draws (matrix and `list(w_mat=)`), the exact score CI, the r < 40 guard (F4), seed reproducibility and the untouched `.Random.seed` (both confirmed). With identical supplied draws, the estimate and score p-values match my manual computation exactly once I used the convention two-sided p = 2·min of the one-sided (1+b)/(1+r).
- **Bootstrap.** All 10 CI types and 5 p-value types on OLS (nested types also on Lin at B ≤ 49), robust, quantile and simple mean difference; Bayesian bootstrap; bootstrap SE; jackknife SE; subsampling; m-out-of-n; randomization bootstrap; parametric bootstrap (LR and estimate). Every interval contains its estimate and every p-value is in [0, 1]. Default bootstrap type check (BCa on OLS, percentile on Lin/QR).
- **Missing data.** Missing covariate with `include_is_missing_as_a_new_feature` TRUE/FALSE (adds `sbp_is_missing`); an NA response is rejected with a clear message.
- **KK21 design** (n = 70, `lambda = 0.2`, `t_0_pct = 0.25`; 33 pairs and 4 reservoir subjects). Classes: KKMeanDiffIVWC, KKOLS IVWC/OneLik, KKRobust IVWC/OneLik, KKQuantile IVWC/OneLik, KKGLMM, BaiAdjustedTKK21, each with Wald plus randomization p. Manual checks: the KK OLS OneLik estimate equals the stacked lm exactly; its SE equals HC2 with the leverage-1 reservoir row given zero weight (sandwich returns NaN there).

## Not done / why
- KK14, `n = NULL` KK and `morrison` were not run again: covered last run, or documented as not implemented.
- The randomization CI on every KK class was not run, for time; only KK quantile IVWC with `~ 1`.
- Nested bootstrap types on Lin at B = 299 did not finish within 9 minutes, so I stopped there (F5).
- No blocking or cluster design, so the CR types were not exercised on a cluster-randomized design.

## Guesses / decisions
- I treated the help-page sentence "Standard errors are the closed-form OLS variance under homoskedastic errors" as a claim about the default (F1).
- F2: I judged the OLS score/LR/gradient tests against the standard sigma²-profiled Gaussian statistics. EDI appears to hold sigma² fixed at s². That makes the three tests the Wald t² referred to χ², which contradicts the `?edi_wald` statement that nuisance parameters are re-estimated at the null fit.
- F6: I treated the IVWC estimate as wrong because it lies outside the range of its pair component and of every sibling estimator. I cannot see EDI's reservoir-component estimate directly (`get_coefficients()` returns NULL).
- Two-sided randomization p convention (2 × min of the one-sided p): inferred from matching the numbers, and not a finding.

## Cross-check packages
sandwich, quantreg, MASS: all installed and used. coin, lmtest and boot are installed but were not needed.

## Known findings re-checked
- `ds-continuous-46127655814-f1`: behaves differently. `use_rcpp` no longer exists. The default MM now gives 2.837713 vs `MASS::rlm` MM 2.838475 (agree to 3 significant digits), and the help page now says they "agree up to that search, not to rounding".
- `ds-continuous-46127655814-f2`: not reproduced in this run. KK quantile IVWC randomization CI with `model_formula = ~ 1` gave a finite interval [2.14, 7.24]. Not tried with covariates.
- `ds-continuous-46127655814-f3`: not re-checked (KK mean-diff variance formula).
- `ds-continuous-46127655814-f4`: still reproduces in new form. `type = "auto"` is documented only as "the class's 1.0.x default". `procedure_used()` now shows it resolves to "bca" for OLS but "percentile" for Lin and quantile.
- `ds-continuous-46127655814-f5`: fixed. `tau = 1` now gives "tau must be strictly between 0 and 1 (got 1)."
- `ds-continuous-46127655814-f6`: fixed. `compute_ci(alpha = 1.2)` on OLS is refused: "invalid `alpha` = 1.2 ... Legal values: a number in [2.225074e-308, 1]".
- `ds-continuous-46127655814-f7`: behaves differently. The quantile jackknife is now refused up front ("InferenceContinQuantileRegr does not support the jackknife ..."), so the separation warning no longer appears.
- `ds-continuous-46127655814-f8`: behaves differently. A bare matrix is now accepted as `permutations` and gives the same p as `list(w_mat = )`. Printing that result, though, dumps all n × r entries of the matrix inside the procedure spec.
- `ds-continuous-46127655814-f9`: fixed. All four KK OLS/robust pages now have `$new()` usage and arguments.
