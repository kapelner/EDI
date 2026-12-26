## Covered
- EDI 1.0.7. Fresh-`Rscript` save at t = 30 and resume to 50 with NA covariates before and after the save and `sequential_imputation = "incremental"`/`"full"` (KK14, KK21, Atkinson, unseeded KK14): `get_X_imp()` and w are identical (`analysis.R A|B|U|cmp <Class> <seed|NULL> [na] [incremental|full]`).
- One process per event after t = 30 for KK21 with delayed outcomes (`work/perevent.R`): identical.
- Restored inference object: its memo travels (`cache_size()` entries survive, results returned in 0.02 s); a bundle `list(design, inf)` is a frozen snapshot even after `clear_cache()`.
- Unseeded design's stored session seed: shared across inference objects built before or after, `readRDS()`, `duplicate()`, `clear_randomization_cache()` (`work/sessionseed.R`).
- Ordinal KK21; `n = NULL` Atkinson and Urn; `include_is_missing_as_a_new_feature` TRUE/FALSE with the first NA after the save; non-default `design_formula` on KK14; iBCRD `prob_T = 0.3`; KK21 survival with `y_L = 0` before the save; randomization p/CI with num_cores 1 vs 2.
- `InferenceContinOLS` on KK14 (CR2, pairs as clusters, reservoir subjects as singletons, Bell-McCaffrey df) matches `clubSandwich` CR2 + Satterthwaite exactly (`work/xcheck.R`).
- The article's covariate-conversion claims ("1.7" converted, "1.7a" refused with the design unchanged) and the n + 1 refusal, all after a restore (`work/edge.R`).

## Not reached
- `SimulationFramework` cache with `restore_rng` (third run without it).
- Whether `compute_estimate()` is memoized at all: `cache_size()` entries stay 0 after it (F1).
- Seen once but not written up: on an `n = NULL` survival design (t = 6, a response for subject 3 only), `get_y()`, `get_y_L()` and `get_y_R()` all had length 3, the same as F2. Find out what else on an `n = NULL` design is sized by the highest response index (inference construction errors, `any_censoring()`).
- PocockSimon redraw under non-MT `RNGkind()`; the KK21 redraw's dependence on y.

## Workarounds
- F2: `y = des$get_y(); length(y) = des$get_t()` before looking for pending outcomes on an `n = NULL` design.
- Read `cache_size()` by name, not by position.

## Confusing docs
- Article "Running a Sequential Trial": "The design does not stop enrollment for you, but it refuses subject n + 1 with an error" reads as self-contradictory; the behaviour is the refusal.
- `?InferenceContinOLS` on a KK design defaults to a CR2 pair-clustered SE, not classical OLS; a plain `lm` + `confint` cross-check gives a different CI. Use `clubSandwich`.
