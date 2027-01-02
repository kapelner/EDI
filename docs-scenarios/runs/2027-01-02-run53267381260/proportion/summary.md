# Summary: proportion outcomes with exact 0s and 1s (run 2027-01-02)

## What I set out to do
A trial measuring the share of each participant's day spent active (n = 90, 36 treated / 54 control, covariates age and female, 5 exact 0s and 5 exact 1s; simulated with base R, seed 2027). A careful applied statistician would want: a treatment effect with a CI and p-value from a model that handles the boundary values properly, a marginal (risk-difference-like) effect on the 0–1 scale, robust SEs, a design-based check (randomization), and to know exactly what each class does to the 0s and 1s. The earlier runs covered the old verb names in depth, so this run focused on the **new unified verbs** (`compute_se/ci/pval(procedure = edi_wald(se = ), edi_asymp(variance = ), edi_randomization(statistic = "score"), ...)`), which are new since the last run, along with the changed help pages.

## What I finished
- All five classes end to end (`analysis.R`), with default and explicit procedures. Every default CI contains its estimate and every p-value is in [0, 1], on the main data, small n (24, strong effect, zeros and no ones), a null effect (n = 120), interior-only data, and a cluster design.
- Cross-checks (all agree to 6 or more digits):
  - Fractional logit against `glm(quasibinomial)`: estimate, classical SE, and every HC type (HC0–HC5, HC4m) against `sandwich::vcovHC`.
  - On a `DesignFixedCluster` (18 unequal clusters): CR0/CR1 against `sandwich::vcovCL`, and CR2/CR3 plus the Bell-McCaffrey df (10.4) against `clubSandwich::coef_test`.
  - Beta against `betareg` on the documented squeeze `(y(n-1)+0.5)/n`: estimate, observed-information SE, and the LR p against `lmtest::lrtest` (0.6523256).
  - Beta HC0/HC1: they equal the full (beta, log phi) M-estimator sandwich, which led to F1.
  - ZOIB: its beta part equals `betareg` on the 80 interior responses, in both the estimate and the HC0.
  - Quantile against `rq(method = "fn")` + `summary(se = "nid")` on logit(y) with 0/1 clamped to ±36.04 (estimate, SE, t(n-p) CI and p all exact).
  - GComp against a hand g-computation + delta method on `glm(quasibinomial)`: HC0–HC3 and classical.
- What each class does with exact 0/1:
  - Beta squeezes all responses and warns (new warning).
  - Quantile clamps to ±36 and warns with the counts (new warning).
  - Fractional logit and GComp fit them as they are.
  - ZOIB models them in separate parts; the conditional effect comes from the interior responses only.
  - The randomization CI and score tests at delta ≠ 0 are refused on all five classes when 0/1 are present; delta = 0 p-values work.
- Score randomization p-values (delta = 0) on all classes; score and estimate randomization CIs on interior-only data. One-sided Wald p-values (p_greater + p_less = 1). `edi_asymp` score/LR/gradient/Bartlett with `variance = "model"/"robust"` on beta. Percentile and BCa bootstrap. Marginal-mean-difference estimand on beta and ZOIB.

## New findings (findings.md)
- F1: The beta (and ZOIB) HC0/HC1 is the full M-estimator sandwich, with an HC1 factor that counts phi (or all 13 ZOIB parameters). But the spec says `nuisance = "held_fixed"`, and `nuisance = "estimated"` is refused with the claim that the class has no estimated nuisance parameter.
- F2: GComp `get_summary()` treatment row mixes the logit coefficient (Value) with the mean-difference SE/p/CI. Its z = 7.9 sits next to p = 0.055.
- F3: GComp default `compute_se()` is HC2 (CR2b on clusters), but the default `compute_ci()`/`compute_pval()` are `edi_asymp(native)` with an iid HC0 SE. On a cluster design the default CI excludes 0 only because it ignores clustering.
- F4: GComp `variance_fallback_methods = character(0)` also makes every explicit `edi_wald(se = )` type NA, although the docs say those types skip the fallbacks.
- F5: GComp help calls `se = "classical"` "dispersion-1"; it is Pearson-dispersion-scaled, as the same page says elsewhere.
- F6: With 0/1, the randomization p at delta ≠ 0 is refused for `statistic = "score"` (with a message about *confidence intervals*, suggesting a score CI the class does not have) but returned silently for the default/estimate statistic.
- F7: GComp score randomization CI lacks the documented `rand_score_logit_shift_ci` attribute.

## Could not do / not reached
- `InferenceSuite` rerun, the KK classes, and the ZOIB marginal estimand cross-check against `gamlss` (the earlier run did it). I ran out of time budget for these.
- The robust LR (Kent) and robust score (Boos) p-values of beta could not be reproduced by hand in the time I had. They are close to each other (0.7099 vs 0.7093) and to the HC-based Wald p (0.7085), but they are not verified to 3 digits.
- The quantile-regression CR0 claim ("on a design where every subject is its own cluster CR0 is `summary.rq(se = "ker")`'s covariance") was not tested. I did not try whether `DesignFixedCluster` accepts singleton clusters.
- All cross-check packages (betareg, quantreg, sandwich, clubSandwich, lmtest, gamlss) were installed.

## Places I had to guess
- I used `des$overwrite_all_subject_assignments(w)` after `assign_w_to_all_subjects()` to fix the arms (a workaround from learnings.md).
- For F1, "held fixed" means the bread and meat are restricted to the mean coefficients with phi at its MLE, by analogy with the `sandwich::vcovHC(MASS::glm.nb)` example the docs give.
- `compute_estimate()` has no `estimand` argument. For the beta/ZOIB marginal estimand I passed `estimand =` to `compute_se()`/`compute_ci()` only.

## Known findings re-checked
- `ds-proportion-44883784401-f1` (filed): still squeezes every response, but the constructor now warns ("Beta regression found 5 exact 0 responses and 5 exact 1 responses. The Smithson-Verkuilen adjustment moves all responses ...") and the help page documents the rule. It behaves differently (now warned and documented).
- `ds-proportion-44883784401-f2` (filed): the clamp to ±36 remains. The constructor now warns with the counts and the help page documents it. It behaves differently (warned).
- `ds-proportion-44883784401-f5` (closed): empty fallback now gives the finite estimate 0.08798 and an NA SE with a classed warning. Fixed, no regression (but see new F4).
- `ds-proportion-44883784401-f7` (closed): the `"model_based"` fallback now equals the Pearson-scaled quasi-binomial SE (0.04537). Fixed.
- `ds-proportion-44883784401-f9` (closed): the quantile jackknife is now refused clearly ("does not support the jackknife"), consistent with the help page. Fixed.
- `ds-proportion-47619556342-f3` (open): still reproduces. `compute_estimate_with_bootstrap_weights(rep(1, 90))` errors "No Bayesian-bootstrap context is installed on this inference object."
- `ds-proportion-47619556342-f4` (open): behaves differently. `capabilities()` now lists `"wald"`, but the default `compute_ci()` still resolves to `edi_asymp(native)` (new F3). The suite was not rerun.
- `ds-proportion-47619556342-f6` (open): still reproduces. Beta `compute_ci(estimand = "marginal_mean_diff", procedure = edi_param_bootstrap(B = 99))` gives (-0.4035, NA) plus a warning. That is log-odds scale, while the marginal Wald CI is (-0.081, 0.129).
- `ds-proportion-47619556342-f7` (open): behaves differently. Beta `lik_ratio_bartlett_exact` is now refused with a clear error ("this class has no exact (closed-form) Bartlett correction factor").
- `ds-proportion-47619556342-f8` (open): still reproduces. GComp `edi_rand_bootstrap(B = 199)` CI is (0.0102, 0.9632) for a mean difference of 0.088.
- `ds-proportion-47619556342-f10` (open): behaves differently. `alpha` = 0, 1.5 and -0.2 are now rejected on fractional logit and beta ("invalid `alpha` = 1.5. Element 1 is not <= 1 Legal values: a number in [2.225074e-308, 1].").
- `ds-proportion-47619556342-f12` (open): behaves differently. The beta default bootstrap CI is still BCa, but `B = "auto"` now picks 1999 and the CI is finite (-0.402, 0.607). `type = "auto"` is still described only as "the class's 1.0.x default".
