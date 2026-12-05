## Covered
- `ObservationalDesignMatching`: `get_matching_cluster_ids()`. Odd `n`, `n` ≠ `nrow(X)` and missing `n` are rejected. Pair jackknife and pair bootstrap match hand versions. Bayesian bootstrap does not keep pairs (F1). CMH = McNemar. Logit = `glm`. `applicable_inference_class_names()` excludes every KK/Bai class (F2).
- `ObservationalDesignBlocks`: validation of `m` (0, negative, non-integer, character, factor, NA, non-contiguous, interleaved, singletons, one block). Automatic jackknife unit at 4 vs ≥ 5 blocks. `unit` = block / observation_within_block / observation / cluster / pair. Hand Wolter formula with t df. Bootstrap and BB match `DesignFixedBlocking(m)`. `missingness_method` all three, `include_is_missing_as_a_new_feature = FALSE`, `design_formula` variants, constructor `seed` (F5).
- Count Poisson union CI (model Wald ∪ jackknife) verified exactly. Ordinal PropOdds matches `polr`. Cox (Breslow) on `survival::lung` with institution blocks matches `coxph`.
- `InferenceSuite` on `ObservationalDesignMatching` (B = 199, r = 99, ~70 s).
- `overwrite_all_subject_assignments()` before and after assign, and after an inference object exists (F7).

## Not reached
- `ObservationalDesignBlocks` / `Matching` with incidence, proportion, ordinal and survival in the suite. Interval-censored survival.
- Full `InferenceSuite` on `ObservationalDesignBlocks`, and `InferenceSuite` with `html = TRUE`.
- BCa / Bayesian-bootstrap BCa on `ObservationalDesignBlocks` with < 5 blocks.
- `estimand` options (e.g. `marginal_mean_diff`) on observational classes.
- Whether `Inference$duplicate()` refreshes after a design change.

## Workarounds
- Paired asymptotic CI for observational pairs: load the same data into `DesignFixedBinaryMatch(m = pid)` and use `InferenceBaiAdjustedTKK14`, ignoring its randomization procedures. Or use the pair jackknife or pair bootstrap on `ObservationalDesignMatching`.
- Blocks do not enter regression models on `ObservationalDesignBlocks`. Add the block as a factor column in X to adjust for it. `model_formula = ~ factor(hosp)` fails unless `hosp` is a covariate.
- Seed resampling with `inf$set_seed()`, not the design's `seed`.
- Build a new inference object after any change to the design.

## Confusing docs
- `?ObservationalDesignMatching` is mostly implementation detail (`private$matching_capable`, `draw_matching_bootstrap_sample_cpp`). It never says which inference classes accept the design or that paired estimators are unavailable.
- `?InferenceBayesianBootstrap` `weighting_unit_type` lists four blocking designs. It is unclear whether the observational block or matching classes count as "blocking-style" (they report `is_blocking_design() == TRUE`, but are rejected).
- `?ObservationalDesignBlocks` does not say that regression classes ignore the blocks (the article says this only for `DesignFixedBlocking`).
- `design_formula = ~ . - bmi` still keeps `bmi_is_missing`. Not stated anywhere.
- `InferenceSuite` rows for CI-only bootstrap types show `pval = NA` with status "ok" when CIs are not requested.
