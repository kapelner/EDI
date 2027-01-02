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
