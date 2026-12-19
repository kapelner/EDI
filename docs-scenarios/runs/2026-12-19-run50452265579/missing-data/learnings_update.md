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
