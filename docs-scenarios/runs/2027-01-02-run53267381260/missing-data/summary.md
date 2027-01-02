# Summary: missing-data (run 2027-01-02, EDI 1.0.7)

## What I set out to do
A careful applied statistician analyzing a 60-farm trial would want the following:
- a design that balances on the baseline covariates (soil pH, farm area in m², region);
- the missing covariates (14.4% of cells: 39 farms complete, 16 missing one, 5 missing two; `NA` in a numeric column, in a large-scale numeric column and in a factor) handled without using the outcome or the assignment;
- an honest treatment of the two farms that never report an outcome;
- the covariate-adjusted (OLS, Lin) and unadjusted estimate, CI and p-value, each cross-checked against standard packages;
- a sensitivity analysis for the missing outcomes.

## What I finished (`analysis.R`, output in `analysis_output.txt`)
- **Design.** `DesignFixedRerandomization(prop_acceptable = 0.05, seed = 11, n = NULL)` on the 60 farms, with the `NA`s passed in as `NA`. The model matrix holds imputed covariates plus three `*_is_missing` indicators. The allocation was 30/30.
- **Missing outcomes.** `add_all_subject_responses()` with `NA` is refused with the documented message. Skipping the two farms with `add_one_subject_response()` gives "This experiment is incomplete ..." at inference. Both behave as the article says. The missing outcomes were one treated farm and one control farm.
- **Complete-case analysis (58 farms).** I declared `DesignFixediBCRD(n = 58, prob_T = mean(w[cc]))` with `w_precomputed`, as the article advises. Results:
  - OLS: 0.688, HC2 with Bell-McCaffrey df CI [0.270, 1.107], p 0.0018.
  - OLS randomization: CI [0.260, 1.072], p 0.006.
  - Unadjusted: 0.640, CI [0.184, 1.096], p 0.0068.
  - Lin: 0.657. The default HC2 gives NA with a clear `leverage_one` warning, because only one treated farm in the complete-case set has a missing region. I followed the warning: `edi_bootstrap()` gives CI [0.189, 1.076], p 0.010, and HC1 gives [0.282, 1.032].
  - Lin without indicators: 0.716, CI [0.307, 1.124].
  - Every CI contains its estimate. The oracle estimate (no missing data) is 0.801.
- **Cross-checks, all exact to the printed digits:**
  - `lm`: estimate and classical CI.
  - `sandwich::vcovHC(HC2)`: SE 0.2074209.
  - `clubSandwich` CR2 with Satterthwaite df: df 43.5, p 0.00183.
  - `t.test`: CI and p.
  - `estimatr::lm_lin`: estimate, HC2 SE 0.2026644 and HC1 SE 0.1859098. `lm_lin` gives the same NA HC2 SE, with the same leverage explanation.
- **`model_formula` on imputed covariates.** 11 formulas all match `lm` (estimate and classical SE): factor×numeric interaction, `log()`, `poly()`, `I()`, `. - x`, `. + a:b`, indicator main effects and interactions, `factor(indicator)`.
- **Missing-outcome methods.**
  - Multiple imputation of the 2 outcomes (`mice` is not installed, so I used proper Bayesian normal-linear draws by hand, with the assignment and covariates in the imputation model, M = 20). I fit EDI OLS on each completed 60-farm rerandomization design and combined with Rubin's rules: 0.748, CI [0.366, 1.130].
  - A delta-adjustment sensitivity analysis (arm mean ±3) keeps p below 0.02 throughout.
  - The seeded rerandomization design reproduces the same allocation every time (checked with `identical`).
- **New option `sequential_imputation` / `imputation_refit_proportion` (Atkinson, Efron, SPBR).**
  - The refit schedule follows 25% growth as documented.
  - `"full"` equals a one-shot `edi_missranger()` at every t.
  - With complete covariates the two settings assign identically.
  - Bad values are refused with clear messages.
  - The final analysis uses stale incremental imputations (F2).
- **Rank reduction after the changed `helper_model_matrix.R`.** Rescaled duplicates (`2x + 3`) are dropped silently, as documented. A large-offset column is kept as documented, but the OLS fit then loses accuracy (F1).
- **Stratified designs.** SPBR and Pocock-Simon with an `NA` stratum: `"impute"` makes `NA` its own stratum, and `"error"` now stops at the first subject with an `NA`.
- **`edi_missranger_predict()`.** An unseen factor level is refused ("New factor levels seen in variable to impute: region"). A character column where the fit had a factor is refused ("Inconsistency between 'newdata' and original data in variable region"). Rows that are all `NA` are imputed.

## New findings
- **F1** (reference mismatch): a large-offset covariate is kept by the centred rank test, but OLS on the uncentred matrix is then wrong from about the 3rd digit (offset/sd ≥ 1e8). From 1e9 on it silently equals the fit without that column.
- **F2** (insufficient docs): under `sequential_imputation = "incremental"`, the final inference reuses the arrival-time imputations. For identical w and y, the estimate depends on `imputation_refit_proportion`.

## What I could not do, and why
- `mice` is not installed, so MI was done by hand rather than cross-checked against `mice::pool`.
- KK14 and KK21 with `sequential_imputation` were not exercised (time); only Atkinson, Efron and SPBR were.
- I did not check F1 on non-OLS classes (GLM, Cox), nor whether `InferenceContinLin`'s centring avoids it.

## Places I had to guess
- What "more subjects than covariates plus two" means for p: whether it counts raw columns or model-matrix columns. I observed imputed values already present at t = 1 to 4 (for example, the single observed area copied into the other rows), before the documented start of imputation.
- For the complete-case design I used iBCRD, as the article advises, not the original rerandomization law. Randomization p-values on the 58 farms are therefore approximate.
- That the final inference matrix of a sequential design is `get_X_imp()` (confirmed by matching `lm` on it, not by the docs).
- MI imputation model: normal linear model on w plus EDI's imputed covariates and indicators.

## Known findings re-checked
- `ds-missing-data-44358267779-f1` (closed): fixed. It now gives a clear error: "model_formula references covariates missing for every subject and excluded from analysis after imputation: lab."
- `ds-missing-data-44358267779-f2` (closed): fixed. KK14 under `"error"` refuses the first subject with `NA`, and `t` stays 0.
- `ds-missing-data-44358267779-f3` (closed): fixed. A refused `add_one_subject_to_experiment_and_assign()` leaves `get_t()` at 0.
- `ds-missing-data-44358267779-f4` (closed): fixed. `Inf` is refused at enrollment with a clear message naming the subject and column.
- `ds-missing-data-44358267779-f5` (closed): fixed. Rerandomization warns "Missingness method "drop_column" removed all covariates used for assignment ...".
- `ds-missing-data-44358267779-f7` (closed): fixed. Column order is kept when the first subject has `NA`.
- `ds-missing-data-44358267779-f8` (closed): fixed. `get_summary()` prints the full coefficient table, and its HC2 rows match `sandwich`.
- `ds-missing-data-46127655814-f1` (open): now behaves differently (fixed). `DesignFixedBlocking`, `DesignSeqOneByOnePocockSimon` and `DesignSeqOneByOneSPBR` under `"error"` refuse an `NA` stratum ("Missing values detected in covariates for subject 16 (region)...").
- `ds-missing-data-46127655814-f2` (open): still reproduces. `"error"` with `design_formula = ~ x_ok` refuses the incomplete columns the formula leaves out.
- `ds-missing-data-50452265579-f1` (open): still reproduces. OLS under `"drop_column"` with every covariate dropped equals the difference in means (0.5531002), with no warning at inference. Covariate-using designs now warn at assignment.
- `ds-missing-data-50452265579-f2` (open): still reproduces. `"error"` stops at `add_all_subjects_to_experiment()`, not at inference as the article says.
- `ds-missing-data-50452265579-f3` (open): still reproduces: "Assertion on 'ys' failed: Must have length 0, but has length 10."
- `ds-missing-data-50452265579-f4` (open): still reproduces: "Clusters must be nested within blocks (a cluster spans more than one block)."
- `ds-missing-data-50452265579-f5` (open): still reproduces. `w_precomputed` with 27 of 58 treated is accepted at `prob_T = 0.5`.
- `ds-missing-data-44358267779-f6` (dismissed): not re-argued. The version is now 1.0.7.
