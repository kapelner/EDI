# Learnings: missing-data

Appended by each weekly docs-only scenario run.

## Run 2026-11-18 (run 44358267779, 4ce2b712, ok)

## Covered
- All three `missingness_method` values on `DesignFixediBCRD`, `DesignFixedRerandomization` (`prop_acceptable`), `DesignFixedGreedy`, and sequentially on `DesignSeqOneByOneKK14`, Atkinson, Efron and Bernoulli.
- `include_is_missing_as_a_new_feature` set to TRUE and to FALSE.
- `model_formula` on imputed covariates: a subset of covariates, a transform, an `*_is_missing` indicator, `~ 1`, an unknown name, a dropped column, and an all-`NA` column.
- Covariate edge cases: an all-`NA` column, a column with a single observed value, a row with every covariate `NA`, `NaN`, `Inf`, and factor/character columns with `NA`.
- Outcome edge cases: `NA`, `NaN`, `Inf`, a short vector, a character vector, one-at-a-time entry with skipped subjects, incidence `NA`, and survival `NA` without bounds.
- Imputation independent of y, seeded (no seed is the same as `seed = 1`), RNG untouched (fixed designs), observed values preserved.
- Cross-checks against `lm`, `sandwich` HC2 and `t.test` all agree (Lin's CI uses t quantiles with the residual df).
- Complete-case route on 58 of 60 farms, with randomization CIs and p-values (r = 501).

## Not reached
- The missRanger to missForest fallback.
- `DesignSeqOneByOnePocockSimon` (needs `strata_cols`) and KK21 with missing covariates.
- Non-continuous responses (count, ordinal, proportion) with missing covariates.
- `InferenceSuite` on a design with imputed covariates.
- Blocking designs where the blocking column itself has `NA`.
- `DesignFixedGreedyDOptimal` and `DesignFixedOptimal` with imputed covariates.
- Bootstrap CIs (do resamples re-impute or reuse the imputed matrix?).
- `get_X_imp()` changing for earlier subjects as sequential subjects arrive, and whether that alters past assignments' reproducibility.

## Workarounds
- Missing outcomes: drop those subjects and build a new `DesignFixediBCRD(n = n_cc, prob_T = mean(w[cc]))` with `w_precomputed = w[cc]`.
- To see covariate coefficients (`get_summary()` shows only the treatment row): run `lm(y ~ w + ., data = as.data.frame(des$get_X_imp()))`. This reproduces EDI's OLS exactly.
- Wrap sequential `add_one_subject_to_experiment_and_assign()` with your own `anyNA()` check: a failed call still enrolls the subject (F3).

## Confusing docs
- The article and NEWS refer to "EDI 1.0.4 and earlier" as buggy, but the installed dev build reports 1.0.4.
- `?Design` `$new()` shows `include_is_missing_as_a_new_feature = FALSE`, while every concrete design defaults to `TRUE`. The article states the subclass default correctly.
- `?Inference` `get_covariates()` / `get_analysis_data()` return all covariates (including indicators) even when `model_formula` selects a subset. The docs do not say whether extension classes should honor the formula themselves.
- Repeated identical indicator columns (two covariates missing on exactly the same rows) are de-duplicated without a message: only `a_is_missing` remains. This is probably deliberate, but it is undocumented.
- Under `"error"`, sequential designs check only once the covariate model kicks in (after a burn-in of about p + 3 subjects); `?Design` says "as soon as any missing value is detected".

## Run 2026-11-28 (run 46127655814, 4adb1f1d, ok)

## Covered
- `DesignFixedBlocking` with `NA` in the blocking column (factor and continuous). `NA` forms its own block under all three `missingness_method` values, even `"error"` (F1). A continuous stratum column with `NA` gives the bins plus one NA block. With `strata_cols = NULL`, the NA block makes `equal_block_sizes = TRUE` fail, with a clear message.
- `DesignSeqOneByOnePocockSimon` with an `NA` stratum: assignments are identical under impute, drop_column and error. `NA` is a level distinct from a literal `"NA"`, as documented (checked with `p_best = 1`). A numeric strata column is refused.
- Fixed `DesignFixedGreedyDOptimal`, `DesignFixedOptimal`, `DesignFixedMatchingGreedyPairSwitching` and `DesignFixedBinaryMatch` under all three methods: `"error"` refuses at assignment.
- KK21 under all three methods: `"error"` reproduces known f2. `get_X_imp()` values for an early subject drift as later subjects arrive.
- Bootstrap CIs, randomization p-values and randomization CIs reuse the single imputation: results are identical to a design given the pre-imputed matrix.
- `InferenceSuite$run_all_inference(formulas = ..., methods = c("wald","rand"))` on a blocked, imputed, complete-case design matches `lm` row by row.
- `design_formula`: a transform of an imputed column (imputed first, then transformed), an interaction, and indicators named in the formula. `"error"` with an excluded incomplete column refuses (F2).
- Count (Poisson), incidence (logit), ordinal (proportional odds) and survival (Cox with right-censoring) responses on imputed covariates match glm, polr and coxph.
- Survival missing outcomes: a subject with `ys`, `y_Ls` and `y_Rs` all `NA` is refused ("Subject 2 has no response..."), and a half-specified bound is refused.
- Complete-case route on a blocking design via `DesignFixedBlocking(m = blk[cc], ...)`.

## Not reached
- The missRanger → missForest fallback (I found no documented way to trigger it).
- `DesignFixedBlockedCluster` or `DesignFixedCluster` with `NA` in the cluster or strata columns.
- `InferenceIncidCMH` and `InferenceIncidExtendedRobins` on a blocking design whose blocks come from an `NA` stratum.
- `summarize_blocks()` semantics for an NA block (it shows `NaN` percentages; the method is undocumented on `?DesignFixedBlocking`).
- `InferenceSuite` with the default `methods` on an imputed design (too slow for a 5-minute call with 3 classes × 4 formulas).
- Sequential `DesignSeqOneByOneEfron` or `iBCRD` with `design_formula` excluding an incomplete column under `"error"`.

## Workarounds
- Complete-case analysis on a blocking design: pass the original `get_block_ids()[cc]` as `m =`, with `n = length(cc)` and `w_precomputed = w[cc]`. Deriving the blocks again from `strata_cols` gives the same blocks here.
- For `"error"` with unused incomplete columns, pass only the modeled columns to `add_all_subjects_to_experiment()`.
- Concrete inference classes (for example `InferenceContinOLS`) take no `seed` argument, although `?Inference` `$new()` lists one: use `inf$set_seed()` or `set.seed()`.
- `run_all_inference()` needs `screen = TRUE` or `html = TRUE`; wrap it in `capture.output()` to keep logs short.

## Confusing docs
- `?DesignFixedBlocking`: nothing says what an `NA` in a `strata_cols` column does. (It becomes its own block, built from the raw data, not the imputed matrix.) The Pocock–Simon page does document this.
- With an explicit `design_formula`, the `*_is_missing` indicators enter only if you name them, even with `include_is_missing_as_a_new_feature = TRUE`. With `~ .` they are added automatically. Neither `?Design` nor the article says so.
- `?InferenceCountPoisson`: `compute_asymp_confidence_interval()` is the union with the jackknife-Wald interval, so it is asymmetric around the estimate and wider than `glm`'s Wald. This is documented, but easy to mistake for a mismatch.

## Run 2026-12-19 (run 50452265579, e2de5c19, ok)

## Covered
- `DesignFixedRerandomization` with `obj_val_cutoff` (not `prop_acceptable`) on imputed covariates, on both paths (`prob_T = 0.5` C++ and `prob_T = 0.4` pure R), with both objectives. M(w) recomputed on `get_X()`, indicators included, is at or below the cutoff.
- The design's imputation is identical to `edi_missranger(cbind(X, <name>_is_missing indicators), seed = 1)` when the design has no seed; with `include_is_missing_as_a_new_feature = FALSE` it equals `edi_missranger(X, seed = 1)`.
- `edi_missranger()` / `edi_missranger_predict()`: results do not depend on the thread count, `.Random.seed` is untouched, observed values are kept, argument assertions work, an all-`NA` column stays `NA`, and a matrix input is refused. `pred_errors` has one row per sweep, including the last, worse one.
- RNG untouched and assignments unchanged by imputation in sequential Efron, Bernoulli, iBCRD, Urn and RandomBlockSize, and in fixed iBCRD and Bernoulli (with and without a seed).
- `"error"` now refuses at `add_all_subjects_to_experiment()` for fixed designs (iBCRD, Rerandomization, Blocking) and for the first sequential subject.
- `DesignFixedCluster` with `NA` in `cluster_col` ("Cluster IDs cannot be missing.", all three methods). `DesignFixedBlockedCluster` with an `NA` stratum (F4). The cluster OLS matches `clubSandwich` CR2.
- A `NA` response is refused for continuous, count, proportion and incidence with the same message. `NaN` is refused too.
- `w_precomputed` with `NA` (refused), `overwrite_all_subject_assignments()` with `NA` (refused, w unchanged), and `w_precomputed` with the wrong treated count (accepted, F5).
- An outcome sensitivity analysis (missing control outcomes set to the observed min or max) done by hand.

## Not reached
- `DesignSeqOneByOneSPBR` (needs `strata_cols`) with an `NA` stratum.
- An ordinal response with missing covariates: `DesignFixediBCRD$new(ordinal_levels = )` gives "unused argument". I did not find how to declare ordinal levels on concrete designs.
- Multiple imputation of the outcome (`mice`) followed by Rubin's rules over EDI fits.
- `edi_missranger_predict(iter = , seed = )` variations, and factor `newdata` with unseen levels.
- Randomization inference on `DesignFixedBlockedCluster` with an NA block.

## Workarounds
- To see what the design imputed without building a design, call `edi_missranger(cbind(X, ind), seed = 1)`, where `ind` holds the 0/1 `<col>_is_missing` columns for the incomplete columns only.
- Do not `print()` the return value of `add_all_subjects_to_experiment()`: it returns the design, and printing it dumps the whole R6 object, private fields included.
- For complete-case designs, always set `prob_T = mean(w[cc])`. EDI does not check that `w_precomputed` has `round(n * prob_T)` treated (F5).

## Confusing docs
- `?edi_missranger`: "repeated until the mean OOB error stops improving". On the farm data (every column incomplete, weak correlations) only one sweep ran and `pred_errors` had one row even with `maxiter = 2`. The rule for the first sweep (compared against what?) is not stated. In sweep 1 the first variable has no predictors, so its imputation is a random draw from observed values (error 1).
- The article's `"error"` example still "works" only because `make_design("error")` fails inside the `tryCatch` (F2).
- `?edi_randomization` does not give the Monte Carlo p-value formula. The two-sided minimum observed is 2/(r+1).
- `?Design` `$new()` lists `ordinal_levels`, but `DesignFixediBCRD$new()` rejects it.

## Run 2027-01-02 (run 53267381260, 43174cd4, ok)

## Covered
- `sequential_imputation = "incremental"` vs `"full"` and `imputation_refit_proportion` (0.1, 0.25, 0.5, 1, 100, plus the bad values 0, -1, NA, "a", a length-2 vector, Inf, and "bogus") on Atkinson, Efron and SPBR:
  - The refit points follow 25% growth (t = 5, 7, 9, 12, 15, 20, 25, 32, 40, 50), with an extra refit when a new indicator column appears (t = 16).
  - `"full"` equals a one-shot `edi_missranger(cbind(X, ind), seed = design seed)` at every t.
  - Efron ends with the one-shot imputation whatever the setting.
  - With complete covariates both settings assign identically.
- The final inference matrix of an incremental sequential design is its stale arrival-time imputation (F2).
- The centred rank test in `create_model_matrix_from_features` (changed `helper_model_matrix.R`): `2x + 3` duplicates are dropped silently, a rescaled column with NAs on the same rows is imputed independently (so both are kept), and a large-offset column loses OLS accuracy (F1).
- 11 `model_formula` variants on imputed covariates match `lm`: `poly`, `I()`, `log`, factor×numeric, `. - x`, `. + a:b`, indicator interactions, `factor(indicator)`.
- The Lin estimator with sparse missingness indicators: HC2 is NA (`leverage_one`, with a clear warning). `edi_bootstrap()` (as the warning suggests) and HC1 work. `estimatr::lm_lin` agrees exactly, including the NA.
- OLS default `compute_se()` is HC2 with Bell-McCaffrey df. It matches `clubSandwich` CR2 with Satterthwaite df and singleton clusters (df 43.53).
- Multiple imputation of the outcome by hand (no `mice`), with EDI OLS per completed data set and Rubin's rules. Delta-adjustment tipping analysis.
- SPBR and Pocock-Simon with an `NA` stratum under impute and error. `edi_missranger_predict()` with an unseen factor level, a character column instead of a factor, and rows that are all `NA`.

## Not reached
- KK14 and KK21 with `sequential_imputation = "full"` vs `"incremental"`: whether KK matching changes, and the cost.
- Whether F1 (large-offset covariate) also hits GLM, Cox or `InferenceContinLin` fits, and covariate-balancing designs (Mahalanobis on a large-offset column).
- Early arrivals (t ≤ p + 2) already get imputed values (for example the single observed value copied into the other rows) before the documented start of imputation. Worth testing whether this affects Atkinson's first assignments.
- Randomization inference on an incremental sequential design: do redraws re-impute or reuse the stale matrix?

## Workarounds
- For a final covariate-adjusted analysis of a sequential trial, use `sequential_imputation = "full"` (about 4 s vs 1 s for n = 60), or refit with `lm` on `edi_missranger()` of all n rows.
- For MI of outcomes, re-create the seeded fixed design once per completed data set. A seeded `DesignFixedRerandomization` reproduces the same `w`, checked with `identical`.
- When comparing Lin with and without indicators against `estimatr`, use each design's own `get_X_imp()`. The imputation itself changes when `include_is_missing_as_a_new_feature` changes, because the indicators are predictors in the forest.

## Confusing docs
- `?InferenceContinOLS` Description says the SEs are "the closed-form OLS variance under homoskedastic errors (unlike InferenceContinLin's HC2)", but the default `compute_se()` / `compute_ci()` is HC2 with Bell-McCaffrey df (the "Wald standard errors" section says so, and `get_summary()`'s header says so too).
- `?DesignSeqOneByOne` says imputation starts "once there are more subjects than covariates plus two", but `get_X_imp()` already has no `NA` from t = 1. It does not say how those early values are filled, or whether "covariates" means raw columns or model-matrix columns.
- `?edi_missranger_predict`: feeding a character column where the fit had a factor gives "Inconsistency between 'newdata' and original data in variable region". The message does not name the class mismatch.
