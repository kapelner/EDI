## Covered
- EDI is now 1.0.5. Fresh-session save at t = 30 and resume to 50 for `DesignSeqOneByOneAtkinson`, with the article's `save_trial()` and `saveRDS(version = 2)`. Identical to an uninterrupted run; OLS/Lin match `lm` and `sandwich` HC2 exactly. Scripts: `analysis.R data|A|B|U|final`, `work/*.R`.
- KK21 incidence, count, proportion (with exact 0/1) and survival (right- and interval-censored before the save), with every `*_use_speedup` flag TRUE/FALSE, across a restore: w, block ids and iteration weights are all identical (`work/kk21.R A|B rc|ic survonly`).
- Fixed designs (iBCRD, Bernoulli, Greedy) saved after `assign_w_to_all_subjects()` and restored before responses.
- `InferenceSuite$run_all_inference()` on a restored design: identical to the uninterrupted design, except `fit_secs`.
- The randomization cache and effective seed (inference seed > design seed > global stream) across sessions; a restored inference object; `clear_randomization_cache()`.
- Covariate layout drift: reorder, rename, extra or missing column, factor to character, new factor level, integer to fractional, logical to numeric, 2-row data frame, list or vector input.
- Seed argument validation; `missingness_method` impute / drop_column / error with an NA covariate after a restore.
- Resuming under a different `RNGkind()` (only the uniform generator kind matters, F3). `DesignFixedOptimal(objective = "custom")` in both forms across a reload (F4).
- Re-checked: closed f2, f3 and f5 are fixed; f1 still reproduces and covers every non-Bernoulli sequential design.

## Not reached
- The major-version mismatch warning, and self-initialisation of `edi_version_created` (needs an object stamped by another EDI version).
- `pocock_simon_redraw_w_cpp` under a non-MT `RNGkind()`: the vignette says it errors, but a PocockSimon randomization p-value under L'Ecuyer-CMRG ran fine. Find out which documented call reaches it.
- Whether the KK21 randomization redraw should depend on y (it does not: `draw_ws_according_to_design()` was unchanged after overwriting 15 responses). Whether that is the intended KK21 reference distribution.
- Ordinal KK21 across a restore; `include_is_missing_as_a_new_feature = FALSE` with an NA after a restore; `n = NULL` Atkinson.
- A saved `SimulationFramework` cache with `restore_rng`.

## Workarounds
- F1: before each enrollment, `stopifnot(identical(names(x_new), names(des$get_X_raw())))`.
- F3: store `RNGkind()` in the trial file and call `RNGkind("default","default","default")` before resuming.
- F2: construct the inference object, then call `inf$set_seed()`; the constructor rejects `seed`.
- `DesignFixedOptimal` with a custom objective allows only `draw_ws_according_to_design(1)` (r > 1 errors by design), and randomization tests are fenced off.

## Confusing docs
- `?Inference` `$new()` lists `seed = NULL`, but concrete pages (e.g. `?InferenceContinOLS`) do not, and the constructor rejects it (F2).
- `?Design` "Known non-serializable case" promises that the source-string form recompiles itself after a reload; it does not (F4).
- `?Design` "Saving and loading" still says inference objects "must *never* be saveRDS()'d", yet the permutation cache they create lives on the design and travels inside a saved design file. That is useful, but nowhere is it framed as part of the save-load story.
- `vignette("reproducibility")` requires the default `RNGkind()` only for "Reproducing a documented example", while `?Design` and the article promise exact continuation "with no user code" (F3).
