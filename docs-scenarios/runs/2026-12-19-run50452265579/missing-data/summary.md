# Summary: missing covariates and missing responses (EDI 1.0.6)

## What I set out to do
I simulated a 60-farm field trial with three baseline covariates (soil pH, rainfall, herd size; 27/180 = 15% of cells `NA`; 21 farms miss one value, 3 miss two) and two farms with no outcome (both control). A careful applied statistician would want four things here:
1. A covariate-balanced randomization that still works when covariates have gaps.
2. A clear account of what is imputed, dropped or refused.
3. A covariate-adjusted ATE estimate (OLS and Lin) next to the unadjusted one, with CIs, p-values and randomization inference.
4. An honest treatment of the two missing outcomes: complete case plus a sensitivity bound, with missingness reported by arm.

## What I finished (`analysis.R`)
- **Design.** `DesignFixedRerandomization` with `obj_val_cutoff` from the documented chi-square formula (k = 6: 3 imputed covariates and 3 `*_is_missing` indicators). The realized allocation's Mahalanobis M(w), recomputed on `get_X()`, is 0.192, below a = 0.205. So the acceptance criterion uses the imputed matrix including the indicators. I also checked `prob_T = 0.4` (the pure-R path) and `objective = "abs_sum_diff"`: the acceptance rule holds on the imputed matrix in all four combinations.
- **Missing outcomes.** `add_all_subject_responses()` and `add_one_subject_response()` refuse `NA`, `NA_real_` and `NaN` with the documented message. Leaving subjects unrecorded gives "This experiment is incomplete...". The refusal also holds for count, proportion and incidence responses.
- **Complete-case analysis (58 farms)**, using `DesignFixediBCRD(prob_T = mean(w[cc]), w_precomputed = w[cc])` as the article advises:
  - OLS: 2.658 (HC2 SE 0.650), 95% CI [1.348, 3.968], p = 1.9e-4.
  - Lin: 2.675, CI [1.219, 4.131], p = 6.7e-4.
  - Welch difference in means: 3.239, CI [1.301, 5.176], p = 0.0015.
  - Pooled-variance t: CI [1.285, 5.192], p = 0.0016.
  - Randomization (r = 499): OLS p = 0.004, CI [1.347, 3.962]; difference in means p = 0.004.
- **Cross-checks, all agreeing to every printed digit:**
  - OLS against `lm` + `sandwich::vcovHC(type = "HC2")` and against `clubSandwich` CR2 with Satterthwaite df (df 42.8).
  - Lin against `lm` with centered interactions + HC2.
  - The unadjusted classes against `t.test` (Welch and pooled).
  - Factor and character covariates with `NA`, `design_formula` with factors and indicators, `model_formula` with an indicator interaction, and Lin with a covariate subset, all against `lm`/HC2.
  - The cluster design's OLS against `clubSandwich` CR2.
- **Imputation internals.** The design's imputation equals `edi_missranger(cbind(X, indicators), seed = 1)` exactly when the design has no seed, and `edi_missranger(X, seed = 1)` when `include_is_missing_as_a_new_feature = FALSE`. The design seed changes the imputation and therefore the estimate (2.658 with seed 11, 2.650 with the default). Other checks:
  - `edi_missranger` / `edi_missranger_predict`: results do not depend on the thread count, `.Random.seed` is untouched, observed values are preserved, argument checks work, and an all-`NA` column is left `NA` (as documented).
  - Imputation does not change the RNG or the assignments in 5 sequential designs (Efron, Bernoulli, iBCRD, Urn, RandomBlockSize) or in fixed iBCRD and Bernoulli, with and without a seed.
- **Other missingness options.**
  - `"drop_column"` removes all three covariates, and OLS and Lin silently become the difference in means (F1).
  - `"error"` refuses at `add_all_subjects_to_experiment()`, not at inference as the article says (F2). The state left behind gives a cryptic message on response entry (F3).
  - With `NA` in `cluster_col`: "Cluster IDs cannot be missing." (documented).
  - With `NA` in a `DesignFixedBlockedCluster` stratum: a misleading nesting error (F4).
  - `w_precomputed` with `NA` is refused. `w_precomputed` with the wrong treated count is silently accepted (F5).
- **Sensitivity.** Filling the two missing control outcomes with the observed min or max gives an OLS estimate of 3.04 or 1.83, and both CIs exclude 0.

## What I could not do, and why
- I did not run randomization inference on the original 60-farm rerandomization design with the two farms missing, because EDI requires every outcome. For the full-outcome variant I used simulated `y` (part9.R).
- `DesignSeqOneByOneSPBR` needs `strata_cols`, and I ran out of time to set it up.
- An ordinal response could not be built with `DesignFixediBCRD$new(ordinal_levels = )` ("unused argument"), although `?Design` `$new()` lists `ordinal_levels`. This is outside the area, so I did not pursue it and it is not logged.
- I did not test multiple imputation of the outcome with `mice` (the article's suggestion), because EDI leaves the combining to the user and it was out of scope for the time.

## Places I had to guess
- How many columns count as "k" in the rerandomization cutoff formula when indicators are added. I used 6, and M(w) on the 6-column `get_X()` confirmed it.
- The design's "fixed seed" for imputation is not documented. I found by comparison that it equals `seed = 1`.
- Randomization two-sided p-values bottom out at 2/(r+1) (0.004 at r = 499, 0.01 at r = 199). I took this as the doubled one-sided convention. `?edi_randomization` does not state the Monte Carlo formula, so I did not report it.
- For the complete-case design I followed the article (iBCRD with the observed proportion treated), not a rerandomization design on 58 farms.

## Known findings re-checked
- `ds-missing-data-44358267779-f1` (closed): still fixed. `model_formula` naming an all-`NA` covariate now errors with "model_formula references covariates missing for every subject and excluded from analysis after imputation: x3."
- `ds-missing-data-44358267779-f2` (closed): still fixed. KK14 and Efron under `"error"` refuse subject 1 immediately.
- `ds-missing-data-44358267779-f3` (closed): still fixed. After the refusal `get_t()` stays 0.
- `ds-missing-data-44358267779-f4` (closed): still fixed. An `Inf` covariate gets a clear message at enrollment.
- `ds-missing-data-44358267779-f5` (closed): still fixed. Rerandomization, Greedy and Atkinson warn "Missingness method "drop_column" removed all covariates used for assignment...". The inference-side analogue is new finding F1.
- `ds-missing-data-44358267779-f7` (closed): still fixed. KK14 with an `NA` in subject 1 keeps the column order.
- `ds-missing-data-44358267779-f8` (closed): still fixed. `get_summary()` prints the full coefficient table.
- `ds-missing-data-46127655814-f1` (open): now behaves differently. `DesignFixedBlocking` with an `NA` stratum under `"error"` now refuses ("Missing values detected in covariates for subject 3 (region)..."). Under `"impute"`, `DesignFixedBlockedCluster` still makes NA a block of its own (see F4).
- `ds-missing-data-46127655814-f2` (open): still reproduces. `"error"` with `design_formula = ~ x1 + x3` refuses an `NA` in the unused `x2`.

## Cross-check packages
`sandwich`, `clubSandwich`, `lmtest` and `coin` are installed. `coin` was not needed.
