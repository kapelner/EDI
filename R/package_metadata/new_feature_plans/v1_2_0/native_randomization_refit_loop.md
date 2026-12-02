# Native randomization refit loop (speedup ranking #4, near-term)

Date: 2026-12-02. Owner request: split speedup-ranking rank 4 ("randomization executor for families without a native
distribution kernel") into ordered sub-TODOs that can ship before the v4.0.0 shared backend.

Release: v1.2.0 ([v1.2.0-TODO-270](../../future_release_plans/release_v1_2_0.md)).
Long-term home: `../v4_0_0/migrate_EDI_into_shared_cpp_backend.md → CPPABI-404` (this plan is its prototype).

## Why

The randomization p-value (r = 501 redraws, each a refit) is 77% of the CPU time of calibration campaign
2026-11-15-e36c7710 (514 of 670 CPU-days). Rank 4 measured a native loop at 8–11× (n = 200) and 5–6× (n = 1000) on
`InferenceCountPoisson`. Hurdle and zero-inflated count classes alone are ~25% of the campaign at 2–8 ms per redraw,
nearly flat in n: per-redraw R orchestration, which a native loop removes.

## What exists

- **Hook.** `approximate_randomization_distribution_beta_hat_T()` (`R/EDI/R/inference_all_abstract_rand.R` ~L392)
  calls a class's private `compute_fast_randomization_distr(y, permutations, delta, transform_responses, ...)` when it
  exists; returning `NULL` falls back to the generic R worker. A family can therefore support only the easy cases.
- **Native precedents.** `InferenceContinOLS` (`compute_ols_distr_parallel_cpp`, `src/ols_distr_parallel.cpp`,
  210 lines: covariates, y, the assignment matrix, delta, threads → one statistic per redraw; returns `NULL` in R for
  transformed outcomes and per-redraw pair matrices) and `InferenceAllSimpleWilcox`
  (`compute_wilcox_hl_distr_parallel_cpp`). About 13 of the 17 classes with the hook just call the R reusable worker
  (`compute_fast_randomization_distr_via_reused_worker`).
- **R-free fit cores.** Every family below already has an `EDI_CORE_ONLY` split core (Poisson, logistic, NB, hurdle
  NB, zero-augmented Poisson, ordinal, CLMM, Poisson / ordinal GLMM, stereotype, beta, Weibull, Cox), so a threaded C++
  loop can call them with no R objects inside the threads.

## Rules for every sub-TODO

- Follow forward-compatibility rule 1 of `../v4_0_0/migrate_EDI_into_shared_cpp_backend.md` § "Measured speedup
  ranking": the loop and every family adapter are `EDI_CORE_ONLY` R-free cores with thin Rcpp wrappers, so
  `CPPABI-404` reuses them unchanged.
- **Hybrid, never a second definition of the statistic.** The native loop returns a statistic and a status per redraw.
  Redraws it cannot settle (non-convergence, a fallback the R class would take, covariate drop, out-of-range
  coefficient) come back flagged and rerun through the existing R worker, so the R class stays the definition.
- **Parity test per family:** on the same supplied redraws, native and R-worker statistics agree within the tolerance
  set by TODO-2, and the p-value is unchanged at that tolerance. Name test files for the behaviour, no TODO number.
- **Thread-count reproducibility:** no RNG inside the loop; redraws come in as a matrix; every redraw warm-starts from
  the same full-data fit (TODO-1), so results are identical for 1 and
  N threads.
- **Build rules (repo `CLAUDE.md`):** agents verify each new kernel by targeted compile / `sourceCpp` swap under
  `load_all(compile = FALSE)`, never a full build or a relink of the unity `EDI.so`; a family lands after one of the
  owner's own builds. Unit tests of the loop itself may go in `cpp_tests/` (whitelisted, `-j2`, own build dir).
- Start each family with `delta = 0` and untransformed outcomes (what the p-value uses); return `NULL` otherwise until
  TODO-15.

## Sub-TODOs (in order)

Effort is a planning range for one engineer.

- [ ] TODO-1: **Copy the R worker's warm-start rule exactly** (1–2 days, no decision needed). Since v1.0.6-TODO-25 the R
  worker never chains warm starts: every redraw starts from the worker's base warm start, the full-data fit
  (`compute_randomization_distr_via_reused_worker_states()`, `inference_all_abstract_rand.R` ~L932-939; chaining was
  removed because it made results depend on `set_num_cores()`). The native loop does the same, with the same warm-start
  type and Fisher information (`load_randomization_perm_into_worker()` ~L1577-1579 sets `fit_warm_start`,
  `fit_warm_start_type`, `fit_warm_start_fisher` from `base_fit_warm_start*`), so it is thread-count independent like
  the R path and p-values should match it within fit tolerance. Write down per family which of those fields its
  kernel takes. Known trap to carry over, not fix here: a full-data start on a ridge can trap redraws (zero-inflated
  Poisson, v1.0.6-TODO-30); the parity tests compare native against the R worker, and the R worker against fresh fits
  where that bug applied. (Corrected 2026-12-02: the first draft said the R worker chains warm starts; it does not.)
- [ ] TODO-2: **Baseline and tolerance** (2–3 days). Per class: R-worker seconds per redraw at n = 50 / 200 / 1000
  (from the campaign's `fit_secs`, spot-checked locally), the share of time inside the fit core, and the redraw
  fallback rate. Fix the parity tolerance (statistic and p-value) and record the table here; it confirms the family
  order below.
- [ ] TODO-3: **Shared C++ redraw loop** (1–2 weeks). A header-level template over a family adapter: copy X once, swap
  the treatment column per redraw, warm-start from the observed fit, return statistic + status per redraw, OpenMP over
  redraws with per-thread workspaces, deterministic output order. Catch2 unit tests in `cpp_tests/` (a toy family,
  status propagation, 1 vs N threads).
- [ ] TODO-4: **R side of the hybrid** (3–5 days). One shared private helper the class hooks call: builds X / y once,
  calls the family kernel, reruns flagged redraws through the R worker, and returns `NULL` for unsupported cases
  (transforms, `delta != 0`, per-redraw pair matrices `permutations$m_mat`). Test that flagged redraws reach the R
  worker and that `NULL` falls back cleanly.
- [ ] TODO-5: **Poisson, the reference family** (2–4 days). `InferenceCountPoisson`, then `InferenceCountQuasiPoisson`
  and `InferenceCountRobustPoisson` (same randomization statistic and data). Check the speedup against rank 4's
  measured 8–11× / 5–6×; if it falls well short, stop and re-plan before more families.
- [ ] TODO-6: **Logistic / binary family** (3–5 days). `InferenceIncidLogRegr`, `InferenceIncidProbitRegr`, and the
  other incidence GLM classes whose statistic is a single treatment coefficient (log-binomial, binomial identity,
  modified Poisson: check each one's statistic first). Its core is also the zero part of TODO-8 / TODO-9.
- [ ] TODO-7: **Negative binomial** (2–4 days). `InferenceCountNegBin`; its core is the count part of hurdle NB.
- [ ] TODO-8: **Hurdle Poisson / hurdle NB** (1–2 weeks). Two-part fit per redraw; the treatment statistic exactly as
  the class defines it. ~12.5% of the campaign.
- [ ] TODO-9: **Zero-inflated Poisson / NB** (1–2 weeks). Through `InferenceCountZeroAugmentedPoissonAbstract`'s native
  path. ~12.4% of the campaign.
- [ ] TODO-10: **Ordinal cumulative-link family** (1 week). Proportional odds, ordered probit, cloglog, cauchit, partial
  PO. Cauchit's likelihood is non-concave (registry `EDI_INFERENCE_CLASSES_NONCONCAVE_LIKELIHOOD`): keep its
  multistart, or flag redraws whose warm-started fit is not the global optimum.
- [ ] TODO-11: **Stereotype and adjacent-category ordinal** (1–2 weeks). Stereotype's multistart in C++ (~4% of the
  campaign).
- [ ] TODO-12: **Proportion family** (1 week). Beta regression, fractional logit, zero-one-inflated beta.
- [ ] TODO-13: **Survival family** (1–2 weeks). Weibull (incl. interval-censored) and Cox PH; stratified Cox after.
- [ ] TODO-14: **KK designs with per-redraw pairs** (1–2 weeks). Accept `permutations$m_mat` (the matched-pair
  structure changes per redraw) in the loop, then enable it for the KK compound classes family by family.
- [ ] TODO-15: **`delta != 0` and transformed outcomes** (1–2 weeks). The null shift and transforms per family, so
  randomization CIs (rank 5) can use the loop.
- [ ] TODO-16: **GLMM / CLMM** (1–2 weeks). Only after [v1.2.0-TODO-269](../../future_release_plans/release_v1_2_0.md)
  has cut the per-fit cost; until then the fit, not the orchestration, dominates (1.4 s per redraw for KK CLMM at
  n = 1000).
- [ ] TODO-17: **Re-measure and hand over** (2–3 days). Re-measure the calibration cost table
  (`R/package_tests/calibration/calibration_study_costs.csv`) and the rank-4 row; note in `CPPABI-404` which adapters
  exist.

Total: ~3–4 weeks to TODO-9 (hurdle and zero-inflated, the main calibration payoff); ~2–4 months to TODO-17.

## Expected payoff (calibration campaign CPU)

Estimates from campaign 2026-11-15-e36c7710 timings and the measured rank-4 / rank-25 / rank-36 factors; TODO-2
replaces them with measurements.

| Through | Campaign speedup |
|---|---|
| TODO-9 (Poisson, logistic, NB, hurdle, zero-inflated) | ~1.3–1.4× |
| TODO-13 (plus ordinal, stereotype, proportion, survival) | ~1.6–1.8× |
| TODO-16 with v1.2.0-TODO-269 | ~2.1–2.9× |
