# Summary: save-load (EDI 1.0.7)

## Goal
A careful applied statistician running a sequential trial across machines wants three things. A trial file
restored in a new session must continue with exactly the assignments an uninterrupted run would make. The final
analysis on a restored design must give the same estimate, CI and p-value (asymptotic and randomization) as
the uninterrupted design. Saved inference objects, and designs saved after responses or inference, must behave
as the docs say.

## Done
- `analysis.R`: data simulated with base R (n = 50, 3 covariates, outcome lags of 2 to 6 enrollments, true effect 0.6,
  optional NA covariates). Mode A enrolls 1..30, records the outcomes due so far, and saves with the article's
  temp-file-plus-rename `save_trial()`. Mode B runs as a fresh `Rscript` with a different global RNG state,
  restores, enrolls 31..50, records the remaining outcomes, and analyzes. Mode U is the uninterrupted run.
  - KK14 (seed), KK21 (seed), Efron (`seed = NULL` + saved `.Random.seed`): w, imputed X, estimate and
    randomization p-value all identical between B and U.
  - With NA covariates before and after the save, and `sequential_imputation = "incremental"`/`"full"`
    (KK14, KK21, Atkinson; KK14 unseeded): all identical, including `get_X_imp()`.
- Final analysis cross-check (restored KK14, `InferenceContinOLS`, whose default SE is CR2 with matched pairs as
  clusters and Bell-McCaffrey df): est 1.103816, SE 0.233872, CI [0.62417, 1.58347], p 6.331e-05. These match
  `lm` + `clubSandwich::vcovCR(type = "CR2")` + `coef_test(test = "Satterthwaite")` to all printed digits.
  `InferenceContinKKOLSOneLik`: est 1.19430, CI [0.70842, 1.68018], p 2.93e-05. No standard package fits that model.
- One `Rscript` process per event for the 44 events after t = 30 (KK21, delayed outcomes, the article's
  `enroll()`/`record_outcome()` pattern): w, y, iteration weights and the estimate are identical to the uninterrupted run.
- Saved inference objects (`work/inf_save.R`): restored results are identical and come from the memo (0.02 s).
  `clear_cache()` + `clear_randomization_cache()` recompute the same numbers. An inference object
  saved together with its design is a frozen snapshot: overwriting a response on the restored design does not
  change it, even after `clear_cache()`. A fresh inference object sees the change. This matches `?Design`.
- The stored session seed on an unseeded design: inference objects built earlier or later, after `readRDS()`, after
  `duplicate()` and after `clear_randomization_cache()` all give the same randomization p-value whatever
  `set.seed()` came before, as `?Inference` `set_seed()` says. Inference objects saved before the seed was drawn
  draw their own seed after the restore. As expected, the two saved together share it.
- Article claims checked after a restore: text "1.7" is converted to numeric; "1.7a" is refused with
  an error naming the column and the design is left unchanged; subject n + 1 is refused; a second
  response warns "Overwriting previous response for t = 1".
- Also identical across a restore: ordinal KK21 (with iteration weights); `n = NULL` Atkinson and Urn; KK14 with
  `include_is_missing_as_a_new_feature` TRUE/FALSE when the first NA arrives after the save (OLS = `lm`);
  KK14 with `design_formula = ~ age_z * severity + I(age_z^2)` (OLS est = `lm`); iBCRD with `prob_T = 0.3`
  (15 of 50 treated); KK21 survival with left-censored (`y_L = 0`) and right-censored responses before the save.
  Randomization p and CI are the same with `num_cores` 1 and 2.
- New findings: F1 (`cache_size()` returns 3 values, documented as 2) and F2 (`get_y()` on an `n = NULL`
  design is shorter than `get_t()`).

## Not done / guesses
- The major-version mismatch warning and the self-initialising version stamp: both need an object made by
  another EDI version. I could not make one without internals.
- `SimulationFramework` cache with `restore_rng`: not reached (time).
- Guess: I read the article's "The design does not stop enrollment for you, but it refuses subject n + 1" as
  "you decide when to stop, but n + 1 is an error", and that is what happens.
- I judged the inference snapshot behaviour against `?Design` "Saving and loading"; I did not re-argue it.

## Known findings re-checked
- `ds-save-load-44883784401-f1` (closed): bootstrap on KK14 now stops with a clear, accurate message
  ("... DesignSeqOneByOneBernoulli is the only exception. Use asymptotic or randomization inference ...").
- `ds-save-load-44883784401-f2` (closed): `clone(deep = TRUE)` of SPBR mid-trial no longer affects the original. No regression.
- `ds-save-load-44883784401-f3` (closed): a text covariate "1.7a" after a restore is now refused with a clear error. "1.7" is converted. No regression.
- `ds-save-load-44883784401-f5` (closed): subject n + 1 is now refused with an error. No regression.
- `ds-save-load-47501632286-f1` (open): still reproduces. A renamed column after a restore silently adds a new covariate (`names: age_z severity site sev`).
- `ds-save-load-47501632286-f2` (open): still reproduces: `InferenceContinOLS$new(des, seed = 2)` gives "unused argument (seed = 2)".
- `ds-save-load-47501632286-f3` (open): still reproduces. Resuming under `RNGkind("L'Ecuyer-CMRG")` gives different w than the uninterrupted run, with no warning.
- `ds-save-load-47501632286-f4` (open): now behaves as documented. The source-string `custom_objective` recompiles after `readRDS()`
  in a new session and gives the same w. The raw `cppXPtr()` form gives a clear error explaining the reload.

## Cross-check packages
clubSandwich, sandwich, survival, coin and RcppXPtrUtils are installed. Only clubSandwich and base `lm` were used for cross-checks.
