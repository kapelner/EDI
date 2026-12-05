# Summary: observational designs (run 2026-12-05, EDI 1.0.5 as installed)

## Goal
I acted as an analyst handed a finished, non-randomized data set. The aim was to load it the way the docs describe for existing data, and to use the observational classes new since the last run: `ObservationalDesignBlocks` and `ObservationalDesignMatching` (changed help pages). A careful applied statistician would want four things. (1) An estimate that respects the matching or stratification. (2) A CI and p-value that do not rely on a randomization law EDI never ran. (3) Cross-checks against standard packages. (4) A clear account of which procedures the docs say are valid without randomization.

## Done (see analysis.R; every check printed "OK")
- **Matched pairs** (`ObservationalDesignMatching`). 118 pairs came from greedy 1:1 propensity-score matching done in base R. `get_matching_cluster_ids()` matched the pair ids. Results against references:
  - The mean difference equals the paired mean difference.
  - The pair jackknife SE equals a hand delete-one-pair jackknife (0.126187).
  - The pair-preserving bootstrap SD matched a hand pair bootstrap (0.126 vs 0.125). The bootstrap BCa interval was close to the paired t interval.
  - OLS matched `lm` (estimate, CI and p).
  - For a binary outcome, `InferenceIncidCMH` used the pairs: its p-value equals uncorrected McNemar to all digits. Logit matched `glm`.
  - The randomization test refuses with a clear message.
  - Edge cases: odd `n` rejected with a clear message; `n` ≠ `nrow(X)` rejected; `n` is required.
- **Strata/clusters** (`ObservationalDesignBlocks`), with 5 unequal hospitals, confounded treatment and a missing covariate:
  - OLS with hospital fixed effects (hospital as a factor covariate) matched `lm`.
  - Leave-one-block-out jackknife matched a hand jackknife. With 12 clusters it is consistent with `sandwich::vcovCL(type = "HC3")` × sqrt((G-1)/G).
  - The `observation_within_block` jackknife matched Wolter's formula by hand, with a t reference on Σ(n_h − 1) df.
  - The automatic unit was confirmed: "block" with ≥ 5 blocks and "observation_within_block" with 4. With 4 blocks, `unit = "block"` returns NA with a warning.
  - The bootstrap and Bayesian bootstrap give the same results as `DesignFixedBlocking` with the same `m`.
  - `m` validation: 0, negative, non-integer, character, factor and NA are all rejected cleanly. Non-contiguous ids and interleaved order work. A length mismatch with X is caught.
  - Singleton blocks work, but with all-singleton blocks the bootstrap CI is NA with a warning (degenerate).
  - `missingness_method` impute / drop_column / error behaved as documented; "error" fires at assignment, not at add. `include_is_missing_as_a_new_feature = FALSE` worked.
  - `design_formula` (`~ age + sm`, interaction, `log()`, `~ . - bmi`) matched the equivalent `lm` fits.
- **Count** (Poisson) on clusters: the estimate matched `glm`. The documented union of the model Wald CI and the jackknife CI checked exactly. Ordinal proportional odds matched `MASS::polr` to 4 digits.
- **Survival** (`survival::lung`, sex as an observational "treatment", 18 institutions as blocks): Cox matched `coxph(ties = "breslow")` exactly (estimate, CI, p).
- **`InferenceSuite`** on `ObservationalDesignMatching`: 124 rows, all status "ok", and no randomization rows attempted. CI-only bootstrap types show NA p-values when `compute_conf_intervals` is FALSE. I did not treat this as a finding.

## New findings (findings.md)
F1: the Bayesian bootstrap on `ObservationalDesignMatching` ignores the pairs, contrary to its help page. F2: pair-aware classes refuse `ObservationalDesignMatching`, so no paired asymptotic analysis is available, and StratCox does not warn that it ignores the pairs. F3: the KK OLS/Robust refusal message leaves out `DesignFixedBinaryMatch`. F4: the `weighting_unit_type` error names a nonexistent `bootstrap_type`. F5: the design `seed` does not affect the bootstrap, contrary to `?ObservationalDesign`. F6: the jackknife NA warning recommends a randomization test that observational designs refuse. F7: an inference object goes stale after `overwrite_all_subject_assignments()`, silently and undocumented.

## Not done / why
- `ObservationalDesignBlocks` with incidence/proportion outcomes and with interval-censored survival: not run, for lack of time.
- I did not run the full `InferenceSuite` on `ObservationalDesignBlocks`, to keep within the time budget.
- I did not test `html = TRUE` for the suite.

## Guesses
- **F2:** I took the class's "matched pairs" framing and `is_matching_design() == TRUE` as a promise that pair-aware analyses are available. The help page never says the KK/Bai classes accept it. That is why F2 is filed as an inconsistency, not a failed documented option.
- **F7:** I assumed users would expect inference objects to read the live design. No doc states either behaviour, hence "insufficient docs".
- `InferenceSurvivalLogRank$compute_asymp_two_sided_pval()` is a Wald test of the martingale-residual difference, as documented. It is not the log-rank chi-square, so I did not treat its difference from `survdiff` as a mismatch.

## Known findings re-checked
- `ds-observational-44883784401-f1` (closed): `n = NULL` now works on `ObservationalDesign`. No regression.
- `ds-observational-44883784401-f2` (filed): still reproduces. `InferenceContinOLS$capabilities()` on an `ObservationalDesign` lists `randomization_test`, `randomization_ci` and `randomization_bootstrap`, and `supports("randomization_test")` is TRUE.
- `ds-observational-44883784401-f12` (filed): now behaves differently. CMH on `ObservationalDesign` errors with a clear message ("This operation is not supported. Observational designs are not controlled designs based on randomized allocations.") instead of an internal error, but CMH is still listed as applicable. On `ObservationalDesignMatching` it works and equals McNemar.
- `ds-observational-44883784401-f5` (dismissed): now behaves differently. An all-zero `w` is rejected: "w_precomputed must assign at least one subject to each arm."
- `ds-observational-44883784401-f9` (filed): the same pattern exists on the new `ObservationalDesignMatching`. A `w` that treats both members of pair 1 and neither of pair 2 is accepted silently, and the pair jackknife runs on it. I did not report this again as new.
- I did not re-check f3, f4, f6, f7, f8, f10 or f11.

## Cross-check packages
`survival`, `MASS` and `sandwich` were available and used. Everything else was cross-checked with base R `lm` / `glm` / `t.test` / `mcnemar.test`.
