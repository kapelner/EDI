# Learnings: observational

Appended by each weekly docs-only scenario run.

## Run 2026-11-21 (run 44883784401, 8d8c5f78, ok)

## Covered
- `ObservationalDesign` (continuous and incidence): OLS, Lin, mean diff, logit (Wald and LR) matched `lm` / `glm` / `t.test` / `sandwich` HC2. Jackknife matched a hand delete-1 jackknife. Bootstrap and Bayesian bootstrap ran. Randomization test and CI refuse cleanly.
- `get_procedure_validity()`, `applicable_inference_class_names()`, `incompatible_inference_classes_due_to_design_structure()`, `supports_randomization_draw()` / `supports_resampling()` / `supports_resampling_replay()`, `capabilities()`, all on an observational design.
- `DesignFixedBlocking` with unequal strata: `equal_block_sizes` TRUE and FALSE, explicit `m` with no stratum column, numeric site codes. Randomization p-value checked against a hand within-block permutation test.
- `DesignFixedBinaryMatch(m = )` with an existing pairing: randomization p-value vs exact sign-flip enumeration; `InferenceContinKKOLSOneLik` vs `lm` with pair fixed effects.
- `DesignFixedBernoulli` randomization p-value vs a hand Bernoulli re-randomization; `DesignFixediBCRD` with the wrong `prob_T`.
- Bad `w_precomputed` inputs: 1/2, factor, logical, character, 0.5, NA, wrong length, all-zero.
- `missingness_method` `"error"` and `"drop_column"` on `ObservationalDesign`.
- `InferenceSuite` on `ObservationalDesign`: `methods = NULL`, a methods list with types, `num_cores` 1 vs 2, `B`, `r`.

## Not reached
- Survival (Cox, censoring) and ordinal/count outcomes on `ObservationalDesign`.
- `DesignFixedCluster` / `DesignFixedBlockedCluster` with an existing assignment and cluster IDs.
- `overwrite_all_subject_assignments()` used after `assign_w_to_all_subjects()` and before responses: does it reset caches and blocks?
- Blocking with different allocation ratios per stratum (e.g. 2:1 at one site), and `B_target` / `exact_num_blocks` with existing data.
- `model_formula` with a factor stratum on a blocked existing trial vs `lm` with fixed effects; `set_estimand()` on observational data.
- An all-one `w`, and `w` with a single treated subject.

## Workarounds
- Always pass `n = nrow(X)`: `n = NULL` fails at `add_all_subjects_to_experiment()`.
- Validate `w` yourself before loading: integer 0/1, no NA, right length, both arms present, one treated per pair for matched designs. EDI does not do this.
- `InferenceSuite$run_all_inference()` needs `screen = TRUE` or `html = TRUE`; wrap it in `capture.output()` to keep it quiet. Use `num_cores = 1L` when `set_num_cores(2)` is on (F3).
- `html = TRUE` with `output_dir = tempdir()` in `Rscript` produces "xdg-open: file ... does not exist", because the temp dir is gone before the browser opens.
- Wrong bootstrap type names (e.g. `"basic"` for p-values) error with the list of valid types; use `get_supported_bootstrap_pval_types()`.

## Confusing docs
- `?Design` / `?ObservationalDesign`: long paragraphs about internal migrations (`fix_design_hierarchy.md`, TODO numbers, `draw_ws_raw()` stubs) bury the user-relevant rule of which procedures are valid without a randomization law.
- The article's BCa paragraph (needs ≥ 5 sites) conflicts with `?InferenceJackknife` (auto unit on `DesignFixedBlocking` = subject).
- `equal_block_sizes` error timing: the help says at add time, the article says at the first use including inference fits; in practice it fires at bootstrap/randomization only.
- `missingness_method = "error"`: the article says it "stops so that nothing is changed silently", but the stop comes at `get_X()` or inference, not when the data are added.
- Installed version reports 1.0.4 while the help text refers to 1.0.5 / 1.0.6 changes.

## Run 2026-12-05 (run 47501632286, 50b927ec, ok)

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
