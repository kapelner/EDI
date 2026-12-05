# Summary: count outcomes (EDI 1.0.5 as installed)

## Goal
An asthma-program trial (n = 200, DesignFixedBernoulli prob_T = 0.4, so 120 control and 80 treated) counting ED visits per child, with heavy zeros (115/200), a long tail (max 25) and unequal follow-up (0.25 to 1 year). Data: base R, seed 2026, ZINB-like (NB size 0.8 plus 25% structural zeros), true log RR = -0.5 (`s1.R` makes `data.rds`). A careful analyst would want: the rate ratio adjusted for follow-up (an offset), a model that handles overdispersion and excess zeros, robust SEs, and agreement with glm / MASS / pscl.

## What I finished
- Offset: EDI still has no offset (cookbook says so). `offset()` in any formula is now rejected (known F4 fixed). I used `log_fu` as an ordinary covariate, which the cookbook suggests. `stats::offset()` gets past the check (F1).
- All 8 fixed-design classes with `~ age + prior + log_fu`, cross-checked to at least 4 digits:
  - Poisson vs glm: estimate and summary SE.
  - QuasiPoisson vs glm quasipoisson. The CI and p use a normal reference, not glm's t (diff 1e-3). That matches the docs' "normal reference".
  - RobustPoisson vs sandwich::vcovHC HC0 (to 1e-8; not HC1).
  - NegBin vs glm.nb. The LR p is equal; the Wald SE differs in the 3rd digit (observed information, known).
  - ZIP vs pscl with the sandwich SE; LR p exact.
  - ZINB and hurdle NB vs pscl with the model vcov (diff < 1e-4).
  - Hurdle Poisson vs pscl with the sandwich SE.
- Primary result: NegBin, LR test, RR = 0.517 (95% CI 0.306 to 0.878), p = 0.0153. Two-part models give a conditional count-part RR of about 0.34 to 0.41.
- Bartlett approx (Poisson, NegBin, design-conservative type): CIs invert their own p-values exactly (p = 0.0500 at both bounds). Bartlett exact gives NA with a misleading warning (F3).
- Parametric bootstrap estimate / CI / p, LR-bootstrap p (the B >= 2/alpha - 1 rule errors as documented; the p floor is 2/(B+1)), Bayesian bootstrap, nonparametric bootstrap, randomization p.
- QuasiPoisson marginal_mean_diff vs a manual delta method on the glm quasipoisson vcov (to 1e-7). marginal_ratio equals conditional, as documented.
- DesignFixedBlocking (4 unequal clinic strata, equal_block_sizes = FALSE): the auto / observation_within_block jackknife matched my manual stratified JKn (SE, bias-corrected centre, t df = sum(n_h - 1)) to 7 digits. The "observation" and "block" units give NA, with a misleading message (F4).
- Missing covariates: impute, impute + missingness indicator, drop_column (matches glm without age; ZINB matches pscl), error (clear message). F7: the message when you name a dropped column.
- KK14 + InferenceCountKKCondPoissonOneLik (changed file): the estimate matches a hand-coded conditional-binomial + reservoir-Poisson joint likelihood (diff 6e-6). The reported SE is the design-conservative one (0.190 vs model 0.153), as documented.
- Documented edge cases all behaved as documented: ZIP/ZINB with no zeros (clear error), hurdle Poisson/NB with every positive count = 1 in one arm (NA + specific warning), hurdle with no zeros (separation warning). Small-n (30) null: all 8 classes, bootstrap CIs NA with a documented "stability cap" warning, and estimates matching glm / glm.nb / pscl.

## Not done / why
- Bartlett exact: not available on any count class I tried.
- KK hurdle classes and KKGLMM vs glmer: no time (KKGLMM was checked only for known F6).
- InferenceSuite: not rerun (an earlier run covered it).

## Guesses / decisions
- I used `overwrite_all_subject_assignments(w)` to rebuild designs from the saved data in each script. I checked that `get_w()` equals the saved w.
- Primary model: NegBin with the LR test, because the data are overdispersed (theta about 0.46). It is a reasonable choice, not one the docs prescribe.
- `stats::offset` (F1): I treated it as a bug because the new guard clearly aims to catch offsets. The owner may consider namespaced calls out of scope.
- F5 (no delta default) is documented in the Usage section; I reported it as an API inconsistency, not false docs.

## Cross-check packages
MASS, pscl, sandwich and numDeriv were all available. countreg is not installed (not needed).

## Known findings re-checked
- `ds-count-44883784401-f1` (closed): the docs now say `~ 1` means intercept + treatment. ZIP and hurdle Poisson with `~ 1` match pscl `| w` exactly. Consistent with the docs; no regression.
- `ds-count-44883784401-f2` (filed): still reproduces. The ZIP `get_summary()` shows SE 0.1843 for conditional:w, but the Wald CI uses the sandwich SE 0.2428.
- `ds-count-44883784401-f3` (filed): still reproduces. The HurdleNegBin `get_summary()` has every SE / z / p as NA and no hurdle rows.
- `ds-count-44883784401-f4` (closed): fixed. `offset()` in model_formula / model_formula_zero / model_formula_hurdle is now an error in all 8 classes. Two new gaps: `stats::offset()` bypasses the check (F1), and the HurdlePoisson message names the wrong argument (F2).
- `ds-count-44883784401-f5` (filed): not re-checked.
- `ds-count-44883784401-f6` (filed): changed. `lik_ratio_bartlett_approx` on KKGLMM now runs, but its CI does not invert its p-value (new F6).
- `ds-count-44883784401-f7` (closed): fixed. With an all-zero control arm, the rand p is 0.01 / 0.005 / 1 for two.sided / greater / less (no longer 1 for every alternative).
