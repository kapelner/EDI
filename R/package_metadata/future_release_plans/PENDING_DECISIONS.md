# Pending owner decisions

Every open owner decision in the release TODOs lives here in full: the question, the context, the options with
their consequences, the evidence and any recommendation. Each has a stable id, `DECISION-v<version>-TODO-<n>`
(`DECISION-v1.0.6-TODO-294`), named after the TODO that raised it; a TODO with two independent decisions uses
`...-TODO-<n>a` / `...-TODO-<n>b`. The TODO entry keeps only a pointer line:

`  - Owner decision pending: [DECISION-v1.0.6-TODO-294](PENDING_DECISIONS.md#DECISION-v1.0.6-TODO-294) (<one-line question>).`

To resolve one: the owner decides; the section moves to [COMPLETED_DECISIONS.md](COMPLETED_DECISIONS.md) with the
ruling, the reasons and the date added; the TODO's pointer line becomes `  - Decided <date> (<who>): <option>; see
[DECISION-...](COMPLETED_DECISIONS.md#DECISION-...).`; the section and its table row are deleted here. Order: releases
newest first, and within a release, TODO numbers highest first (table and sections alike). Rule: see "Owner decisions: `PENDING_DECISIONS.md`,
`COMPLETED_DECISIONS.md` and `DISMISSED_DECISIONS.md`" in the repo's `CLAUDE.md`.

Last updated 2026-12-07.

## Summary

| Decision | TODO | Question |
|---|---|---|
| [DECISION-v4.0.0-TODO-5c](#DECISION-v4.0.0-TODO-5c) | [v4.0.0-TODO-5](release_v4_0_0.md) | NPU / AI-engine runtime adapter: pursue? |
| [DECISION-v4.0.0-TODO-5b](#DECISION-v4.0.0-TODO-5b) | [v4.0.0-TODO-5](release_v4_0_0.md) | Quantum optimization hook: implement at all? |
| [DECISION-v4.0.0-TODO-5a](#DECISION-v4.0.0-TODO-5a) | [v4.0.0-TODO-5](release_v4_0_0.md) | GPU backends: implement at all? |
| [DECISION-v1.4.0-TODO-14c](#DECISION-v1.4.0-TODO-14c) | [v1.4.0-TODO-14](release_v1_4_0.md) | Extend exact (analytic) Bartlett beyond `InferenceContinKKOLSOneLik`? |
| [DECISION-v1.4.0-TODO-14b](#DECISION-v1.4.0-TODO-14b) | [v1.4.0-TODO-14](release_v1_4_0.md) | Implement the Cox-Snell / Cordeiro-McCullagh bias corrections at all? |
| [DECISION-v1.4.0-TODO-14a](#DECISION-v1.4.0-TODO-14a) | [v1.4.0-TODO-14](release_v1_4_0.md) | Implement Firth at all? |
| [DECISION-v1.3.0-TODO-5j](#DECISION-v1.3.0-TODO-5j) | [v1.3.0-TODO-5](release_v1_3_0.md) | `ModelDiagnostics`: confirm no C++ change in v1.3.0 (computability checks use the R-side redraw cache; no per-redraw failure reasons)? |
| [DECISION-v1.3.0-TODO-5e](#DECISION-v1.3.0-TODO-5e) | [v1.3.0-TODO-5](release_v1_3_0.md) | `ModelDiagnostics`: confirm the effect statistics and default `min_effect` values of the p-value checks (plan §2B) |
| [DECISION-v1.1.0-TODO-307](#DECISION-v1.1.0-TODO-307) | [v1.1.0-TODO-307](release_v1_1_0.md) | `InferenceSurvivalKMDiff` native test: fix the doc only, or make the native p-value dual to the native CI at every alpha (results move)? |
| [DECISION-v1.1.0-TODO-306](#DECISION-v1.1.0-TODO-306) | [v1.1.0-TODO-306](release_v1_1_0.md) | `InferencePropBetaRegr` (and ZOIB) score test: use the expected (Fisher) information as the score-test default, or keep the observed information? |
| [DECISION-v1.1.0-TODO-299am](#DECISION-v1.1.0-TODO-299am) | [v1.1.0-TODO-299](release_v1_1_0.md) | `InferenceIncidNewcombeRiskDiff` after DECISION-v1.1.0-TODO-299al: keep the jackknife-Wald and `supports("wald")` TRUE (as built), or refuse every `edi_wald()` and drop the `wald` capability? |
| [DECISION-v1.1.0-TODO-294s](#DECISION-v1.1.0-TODO-294s) | [v1.1.0-TODO-294](release_v1_1_0.md) | Log-binomial at a boundary MLE: withhold the Wald fallback for the LR interval only (as built), or for every likelihood CI (score, gradient, Bartlett)? |
| [DECISION-v1.1.0-TODO-294r](#DECISION-v1.1.0-TODO-294r) | [v1.1.0-TODO-294](release_v1_1_0.md) | G-computation proportion class with no φ̂ in the post-fit (an older build): skip the model-based fallback entries (as built), or use them unscaled? |
| [DECISION-v1.1.0-TODO-294q](#DECISION-v1.1.0-TODO-294q) | [v1.1.0-TODO-294](release_v1_1_0.md) | Identity-binomial own Wald NA at a boundary MLE: apply it to the marginal estimand too (as built)? |
| [DECISION-v1.1.0-TODO-294p](#DECISION-v1.1.0-TODO-294p) | [v1.1.0-TODO-294](release_v1_1_0.md) | Unadjusted identity-binomial fit with a 0% / 100% arm: exempt from the boundary NA for the class's own Wald only (as built), for every SE type, or for none? |
| [DECISION-v1.1.0-TODO-290j](#DECISION-v1.1.0-TODO-290j) | [v1.1.0-TODO-290](release_v1_1_0.md) | `InferenceAdvisor`: selection settings inside `advisor_rule()` or top-level? |
| [DECISION-v1.1.0-TODO-290i](#DECISION-v1.1.0-TODO-290i) | [v1.1.0-TODO-290](release_v1_1_0.md) | `InferenceAdvisor`: how many replicates for the power and coverage runs? |
| [DECISION-v1.1.0-TODO-290h](#DECISION-v1.1.0-TODO-290h) | [v1.1.0-TODO-290](release_v1_1_0.md) | `InferenceAdvisor`: in what form does the user give the target effect(s)? |
| [DECISION-v1.1.0-TODO-288d](#DECISION-v1.1.0-TODO-288d) | [v1.1.0-TODO-288](release_v1_1_0.md) | Stress campaign after the fallback removal (~300,000 core-hours at 10,000 reps): tier now (sequential 1,000 then 10,000), or first finish v1.1.0-TODO-304 (Weibull frailty, ordinal KK rand)? |
| [DECISION-v1.1.0-TODO-272b](#DECISION-v1.1.0-TODO-272b) | [v1.1.0-TODO-272](release_v1_1_0.md) | Class-architecture audit: keep the provisional thresholds, or retune before the first scheduled run? |
| [DECISION-v1.1.0-TODO-271d](#DECISION-v1.1.0-TODO-271d) | [v1.1.0-TODO-271](release_v1_1_0.md) | Real-data null exactness check: does a conservative randomization test (size below the binomial band) pass? |
| [DECISION-v1.1.0-TODO-271c](#DECISION-v1.1.0-TODO-271c) | [v1.1.0-TODO-271](release_v1_1_0.md) | Real-data null wave: 500 screening replicates per (outcome, class), gated like the simulated cells? |
| [DECISION-v1.1.0-TODO-271b](#DECISION-v1.1.0-TODO-271b) | [v1.1.0-TODO-271](release_v1_1_0.md) | Real-data null wave: leave out outcomes with fewer than 30 complete cases? |
| [DECISION-v1.1.0-TODO-271a](#DECISION-v1.1.0-TODO-271a) | [v1.1.0-TODO-271](release_v1_1_0.md) | Real-data null wave: which trials and outcomes (step 1's six, `hnp::cbb` replacing `polyps`)? |
| [DECISION-v1.1.0-TODO-264](#DECISION-v1.1.0-TODO-264) | [v1.1.0-TODO-264](release_v1_1_0.md) | `InferenceOrdinalKKCLMM` n = 1000 null bias re-measured at -0.05..-0.01 SD on complete replicates: tick on this targeted evidence, or wait for the next campaign? |
| [DECISION-v1.1.0-TODO-263](#DECISION-v1.1.0-TODO-263) | [v1.1.0-TODO-263](release_v1_1_0.md) | `InferenceSurvivalRestrictedMeanDiff`: the default horizon (smaller arm's largest time) is null-biased under unequal allocation; document only, or change the default horizon rule? |
| [DECISION-v1.1.0-TODO-262](#DECISION-v1.1.0-TODO-262) | [v1.1.0-TODO-262](release_v1_1_0.md) | `InferenceSurvivalKKStratCoxPHOneLik` gradient test 0.12 at n = 50 `~.` (confirmed, not a bug): accept as small-sample with an accepted row, or document / restrict the test? |
| [DECISION-v1.1.0-TODO-218](#DECISION-v1.1.0-TODO-218) | [v1.1.0-TODO-218](release_v1_1_0.md) | Should the stratified delete-1 jackknife replace leave-one-stratum-out for every `"block"` unit? |
| [DECISION-v1.1.0-TODO-1](#DECISION-v1.1.0-TODO-1) | [v1.1.0-TODO-1](release_v1_1_0.md) | The v1.1.0 Phase 0 decision batch (ten cascading plan decisions) |
| [DECISION-v1.0.7-TODO-233](#DECISION-v1.0.7-TODO-233) | [v1.0.7-TODO-233](release_v1_0_7.md#todo-233) | ZIP with no count above 1 is not identified: refuse the estimate with a classed warning (as the hurdle classes do), or keep it? |
| [DECISION-v1.0.7-TODO-232](#DECISION-v1.0.7-TODO-232) | [v1.0.7-TODO-232](release_v1_0_7.md#todo-232) | KK CLMM Bayesian bootstrap too slow on Cauchit / Cloglog: add weights to the native CLMM kernel, or refuse it for these links? |
| [DECISION-v1.0.7-TODO-229](#DECISION-v1.0.7-TODO-229) | [v1.0.7-TODO-229](release_v1_0_7.md#todo-229) | KK21 replay pairs are explained (random cutoff, not w): revisit DECISION-v1.1.0-TODO-300e and allow pair-free score randomization on KK21 replay designs? |
| [DECISION-v1.0.7-TODO-219](#DECISION-v1.0.7-TODO-219) | [v1.0.7-TODO-219](release_v1_0_7.md#todo-219) | Calibration study: should low-yield cells (results finite in under half the replicates) fail the gate, and at what floor? |
| [DECISION-v1.0.7-TODO-218](#DECISION-v1.0.7-TODO-218) | [v1.0.7-TODO-218](release_v1_0_7.md#todo-218) | Wilcox (Hodges-Lehmann) on count / ordinal responses: how should the calibration study treat its lattice-valued truth? |
| [DECISION-v1.0.7-TODO-253](#DECISION-v1.0.7-TODO-253) | [v1.0.7-TODO-253](release_v1_0_7.md#todo-253) | Add native tolerance for inference QR first, or change the rank policy of the two design kernels in the same change? |
| [DECISION-v1.0.7-TODO-244](#DECISION-v1.0.7-TODO-244) | [v1.0.7-TODO-244](release_v1_0_7.md#todo-244) | Extend the count mixed-model max(model, jackknife) Wald SE rule to ordinal, including missing-SE cases? |
| [DECISION-v1.0.7-TODO-177](#DECISION-v1.0.7-TODO-177) | [v1.0.7-TODO-177](release_v1_0_7.md#todo-177) | Preserve support for mixed-model groups above two rows with adaptive quadrature, or restrict those fits? |
| [DECISION-v1.0.7-TODO-159](#DECISION-v1.0.7-TODO-159) | [v1.0.7-TODO-159](release_v1_0_7.md#todo-159) | Weibull `~1` model-based tests oversized from omitted covariates: accept the rows as interim until the v1.1.0 robust defaults (DECISION-v1.1.0-TODO-294d) land? |
| [DECISION-v1.0.7-TODO-148c](#DECISION-v1.0.7-TODO-148c) | [v1.0.7-TODO-148](release_v1_0_7.md#todo-148) | Confirm the two test expectations changed with the ordinal L-BFGS tolerance (polr reference now `y ~ w + x`; pass-through test at the ordinal tolerance)? |
| [DECISION-v1.0.7-TODO-64b](#DECISION-v1.0.7-TODO-64b) | [v1.1.0-TODO-303](release_v1_1_0.md#todo-303) | Real Newcombe intervals for the KK risk difference: which combination method, and does DECISION-v1.0.7-TODO-22 wait for it? |
| [DECISION-v1.0.7-TODO-55](#DECISION-v1.0.7-TODO-55) | [v1.0.7-TODO-55](release_v1_0_7.md#todo-55) | `betareg` calls: drop `start` (as built) or pass a complete start; and may the fallbacks' `b` drop `(phi)` (as built)? |
| [DECISION-v1.0.7-TODO-41](#DECISION-v1.0.7-TODO-41) | [v1.0.7-TODO-41](release_v1_0_7.md#todo-41) | Option matrix: three strong-effect cells fail for fixture reasons (separation, 10 clusters): change the fixture, skip on separated fits, or accept? |
| [DECISION-v1.0.7-TODO-40b](#DECISION-v1.0.7-TODO-40b) | [v1.0.7-TODO-40](release_v1_0_7.md#todo-40) | Which Python result keys should be standardized, and how should distinct matrices be named? |
| [DECISION-v1.0.7-TODO-40a](#DECISION-v1.0.7-TODO-40a) | [v1.0.7-TODO-40](release_v1_0_7.md#todo-40) | How should Python callers explicitly opt into zero-based indices during the migration release? |
| [DECISION-v1.0.7-TODO-32](#DECISION-v1.0.7-TODO-32) | [v1.0.7-TODO-32](release_v1_0_7.md#todo-32) | KK mixed-model Bayesian bootstrap: weight observations inside the random-effect integral, or weight the integrated pair likelihood? |
| [DECISION-v1.0.7-TODO-22](#DECISION-v1.0.7-TODO-22) | [v1.0.7-TODO-22](release_v1_0_7.md#todo-22) | KK risk-difference IVWC Wald test oversized at n = 50 on all KK designs: adjust the component variances, or accept the rows? |
| [DECISION-v1.0.7-TODO-21](#DECISION-v1.0.7-TODO-21) | [v1.0.7-TODO-21](release_v1_0_7.md#todo-21) | Calibration fixes confirmed on fresh seeds by targeted runs (v1.0.7-TODO-21 / 23 / 169 / 220): prune v1.0.7-TODO-21's 4 accepted rows and tick the TODOs now, or wait for the next campaign? |
| [DECISION-v1.0.7-TODO-16](#DECISION-v1.0.7-TODO-16) | [v1.0.7-TODO-16](release_v1_0_7.md#todo-16) | Measured calibration next to the expected rate: which campaign n and formula a `run_all_inference()` row shows, and the help pages' summary form (agent judgment calls to confirm) |
| [DECISION-v1.0.7-TODO-13](#DECISION-v1.0.7-TODO-13) | [v1.0.7-TODO-13](release_v1_0_7.md#todo-13) | ZIP / ZINB tests oversized at n = 50 from zero-part separation and theta-at-cap fits: accept the rows as small-sample (move to v1.1.0), or refuse tests on those fits? |
| [DECISION-v1.0.7-TODO-11b](#DECISION-v1.0.7-TODO-11b) | [v1.0.7-TODO-11](release_v1_0_7.md#todo-11) | Where should the R dataset download and build scripts live after moving the catalogs? |
| [DECISION-v1.0.7-TODO-11a](#DECISION-v1.0.7-TODO-11a) | [v1.0.7-TODO-11](release_v1_0_7.md#todo-11) | Rename `R/package_tests/` to `R/dev_tests/` or `R/extended_tests/`, or keep its name? |
| [DECISION-v1.0.6-TODO-409a](#DECISION-v1.0.6-TODO-409a) | [v1.0.6-TODO-227](release_v1_0_6.md#todo-227) | Calibration planner: keep halving a dead unit's shards below 4 replicates, or rely on the 180-minute timeout alone? |
| [DECISION-v1.0.6-TODO-409b](#DECISION-v1.0.6-TODO-409b) | [v1.0.6-TODO-227](release_v1_0_6.md#todo-227) | Calibration planner: after three dead 1-replicate shards, abandon the whole unit or only those replicates? |
| [DECISION-v1.0.6-TODO-403](#DECISION-v1.0.6-TODO-403) | [v1.0.7-TODO-100](release_v1_0_7.md#todo-100) | Objects saved under another EDI version keep their old method code: document only, warn on load, or rebind methods? |
| [DECISION-v1.0.6-TODO-402](#DECISION-v1.0.6-TODO-402) | [v1.0.7-TODO-99](release_v1_0_7.md#todo-99) | How should audit-written bug tests skipped without a TODO be surfaced? |
| [DECISION-v1.0.6-TODO-367](#DECISION-v1.0.6-TODO-367) | [v1.0.7-TODO-151](release_v1_0_7.md#todo-151) | `InferencePropQuantileRegr` on exact 0/1: Smithson-Verkuilen squeeze, or warn / error (results change)? |
| [DECISION-v1.0.6-TODO-342](#DECISION-v1.0.6-TODO-342) | [v1.0.7-TODO-134](release_v1_0_7.md#todo-134) | `InferenceSuite`: down-weight or exclude rows that raised a separation / boundary warning? |
| [DECISION-v1.0.6-TODO-340](#DECISION-v1.0.6-TODO-340) | [v1.0.7-TODO-132](release_v1_0_7.md#todo-132) | Retag the GLM / count-part coefficients `log_rate_ratio_conditional`? |
| [DECISION-v1.0.6-TODO-317](#DECISION-v1.0.6-TODO-317) | [v1.0.7-TODO-83](release_v1_0_7.md#todo-83) | `Inf` in a numeric covariate: refuse at entry, or treat as missing under `"impute"`? |
| [DECISION-v1.0.6-TODO-308](#DECISION-v1.0.6-TODO-308) | [v1.0.7-TODO-78](release_v1_0_7.md#todo-78) | Exact event time 0: refuse at data entry, or only in the parametric classes? |
| [DECISION-v1.0.6-TODO-305](#DECISION-v1.0.6-TODO-305) | [v1.0.6-TODO-190](release_v1_0_6.md#todo-190) | Confirm that a one-level factor next to a two-level one (`list(dose = 1, arm = 2)`) now errors |
| [DECISION-v1.0.6-TODO-304](#DECISION-v1.0.6-TODO-304) | [v1.0.7-TODO-77](release_v1_0_7.md#todo-77) | BCa on 2-block blocking designs: within-block jackknife acceleration, or percentile / BC fallback? |
| [DECISION-v1.0.6-TODO-291](#DECISION-v1.0.6-TODO-291) | [v1.0.6-TODO-178](release_v1_0_6.md#todo-178) | `InferenceContinKKGLMM` Wald SE near sigma_b = 0: fix the kernel's `vcov`, or accept? |
| [DECISION-v1.0.6-TODO-290](#DECISION-v1.0.6-TODO-290) | [v1.0.6-TODO-177](release_v1_0_6.md#todo-177) | Confirm KK `lambda` and `t_0_pct` allowed in the closed [0, 1] |
| [DECISION-v1.0.6-TODO-270](#DECISION-v1.0.6-TODO-270) | [v1.0.7-TODO-122](release_v1_0_7.md#todo-122) | SPBR jackknife-Wald at 0.062: accept, raise the permuted-block threshold, or investigate? |
| [DECISION-v1.0.6-TODO-197](#DECISION-v1.0.6-TODO-197) | [v1.0.7-TODO-55](release_v1_0_7.md#todo-55) | Delete or fix the unused ZOIB wrapper `.fit_zero_one_inflated_beta` (`helper_zoib.R`)? |
| [DECISION-v1.0.6-TODO-158](#DECISION-v1.0.6-TODO-158) | [v1.0.6-TODO-108](release_v1_0_6.md#todo-108) | Confirm the perfect-predictor detection's three judgment calls |
| [DECISION-v1.0.6-TODO-106](#DECISION-v1.0.6-TODO-106) | [v1.0.6-TODO-60](release_v1_0_6.md#todo-60) | Add `# checkmate-loose` opt-outs and put the explicit-defaults check in the pre-push hook? |
| [DECISION-v1.0.6-TODO-95](#DECISION-v1.0.6-TODO-95) | [v1.0.6-TODO-54](release_v1_0_6.md#todo-54) | Should declared non-estimable results without a warning remain report-only? |
| [DECISION-v1.0.6-TODO-74](#DECISION-v1.0.6-TODO-74) | [v1.0.7-TODO-37](release_v1_0_7.md#todo-37) | Jackknife on `DesignFixedBlockedCluster`: implement a stratified delete-one-cluster jackknife, fix the advice, or both? |
| [DECISION-v1.0.6-TODO-43](#DECISION-v1.0.6-TODO-43) | [v1.0.7-TODO-34](release_v1_0_7.md#todo-34) | Delete the exported dead kernel `compute_coxph_rand_bootstrap_cpp`, or deprecate it first? |
| [DECISION-v1.0.6-TODO-17](#DECISION-v1.0.6-TODO-17) | [v1.0.7-TODO-14](release_v1_0_7.md#todo-14) | Calibration early stopping of clearly passing null units: settle the five design questions |


## v4.0.0

<a id="DECISION-v4.0.0-TODO-5c"></a>
### DECISION-v4.0.0-TODO-5c: NPU / AI-engine runtime adapter: pursue?

- **TODO:** [v4.0.0-TODO-5](release_v4_0_0.md) (compute backends; moved from v2.0.0-TODO-6 on 2026-11-27, owner request); plan gate `npu_ai_engine_optimizations.md → (no go/no-go TODO; its TODO-1 is instrumentation)` ([plan](../new_feature_plans/v4_0_0/npu_ai_engine_optimizations.md)).
- **Context:** v2.0.0-TODO-6 lists it as an optional third backend after GPU and quantum. The plan starts by measuring real prediction shapes (TODO-1..4) before any adapter.
- **Options:** (a) defer together with GPU; (b) go; (c) no-go.
- **Recommendation (agent, 2026-11-27):** (a).
- **Raised:** release file scoping, 2026-08-27 (as part of DECISION-v2.0.0-TODO-1); split out 2026-11-27 as DECISION-v2.0.0-TODO-1k, then moved with the compute-backends track to v4.0.0 the same day (owner request).

<a id="DECISION-v4.0.0-TODO-5b"></a>
### DECISION-v4.0.0-TODO-5b: Quantum optimization hook: implement at all?

- **TODO:** [v4.0.0-TODO-5](release_v4_0_0.md) (compute backends; moved from v2.0.0-TODO-6 on 2026-11-27, owner request); plan gate `quantum_upgrade.md → TODO-1` ([plan](../new_feature_plans/v4_0_0/quantum_upgrade.md)).
- **Context:** v4.0.0-TODO-5 (formerly v2.0.0-TODO-6; quantum hook second). The plan recommends not pursuing it until its benchmark step (A1) has produced a benchmark.
- **Options:** (a) no-go; (b) go; (c) defer until a benchmark exists.
- **Recommendation (agent, 2026-11-27):** (a).
- **Raised:** release file scoping, 2026-08-27 (as part of DECISION-v2.0.0-TODO-1); split out 2026-11-27 as DECISION-v2.0.0-TODO-1j, then moved with the compute-backends track to v4.0.0 the same day (owner request).

<a id="DECISION-v4.0.0-TODO-5a"></a>
### DECISION-v4.0.0-TODO-5a: GPU backends: implement at all?

- **TODO:** [v4.0.0-TODO-5](release_v4_0_0.md) (compute backends; moved from v2.0.0-TODO-6 on 2026-11-27, owner request); plan gate `gpu_optimizations.md → TODO-1` ([plan](../new_feature_plans/v4_0_0/gpu_optimizations.md)).
- **Context:** v4.0.0-TODO-5 (formerly v2.0.0-TODO-6; GPU dispatch architecture first). The plan itself recommends trying algorithmic pruning or candidate-set restriction first and revisiting GPU only if real workloads have large n, many simulations and still need the full scan.
- **Options:** (a) no-go for now, revisit when a benchmarked workload needs it; (b) go; (c) defer.
- **Recommendation (agent, 2026-11-27):** (a).
- **Raised:** release file scoping, 2026-08-27 (as part of DECISION-v2.0.0-TODO-1); split out 2026-11-27 as DECISION-v2.0.0-TODO-1i, then moved with the compute-backends track to v4.0.0 the same day (owner request).

## v1.4.0

<a id="DECISION-v1.4.0-TODO-14c"></a>
### DECISION-v1.4.0-TODO-14c: Extend exact (analytic) Bartlett beyond `InferenceContinKKOLSOneLik`?

- **TODO:** [v1.4.0-TODO-14](release_v1_4_0.md) step 3 (corrections track); plan
  `../new_feature_plans/v1_4_0/likrat_correction_bartlett.md` TODO-1.
- **Context:** formerly step 6 of the v1.1.0 Phase 0 batch ([DECISION-v1.1.0-TODO-1](#DECISION-v1.1.0-TODO-1)); moved
  with the plan to v1.4.0 on 2026-12-06 (owner). The approximate Bartlett correction is package-wide; the exact one
  exists only for `InferenceContinKKOLSOneLik`. The Phase-2 targets (logit, probit, Poisson, modified Poisson,
  log-binomial, identity-binomial) each need a Cordeiro-style derivation; Phase 3 (ordinal, Cox, negative binomial,
  Weibull) after. It shares cumulant machinery with the score (Cordeiro-Ferrari) and gradient (Lemonte) corrections,
  built once in step 3. Model-based only (plan TODO-8, owner 2026-12-04).
- **Options:** (a) yes, Phase 2 tier, then Phase 3; (b) Phase 2 only; (c) no: keep exact Bartlett on the KK OLS class
  and rely on the approximate correction elsewhere.
- **Recommendation:** none yet; decide when v1.4.0 is scoped.
- **Raised:** 2026-08-14 (plan TODO-1); filed here 2026-12-06 by Claude when the plan moved.

<a id="DECISION-v1.4.0-TODO-14b"></a>
### DECISION-v1.4.0-TODO-14b: Implement the Cox-Snell / Cordeiro-McCullagh bias corrections at all?

- **TODO:** [v1.4.0-TODO-14](release_v1_4_0.md) step 2; plans `../new_feature_plans/v1_4_0/bias_correction_cox_snell.md`
  TODO-1 and `../new_feature_plans/v1_4_0/cordeiro_mccullagh_bias_correction_report.md` TODO-1 (one project).
- **Context:** formerly step 4 of the v1.1.0 Phase 0 batch; moved to v1.4.0 on 2026-12-06 (owner). Its API shape is
  settled: a new `estimate_type` value `"cox_snell"` (DECISION-v1.1.0-TODO-5a / 5h), built on a shared `X'WX` helper,
  Easy-tier GLMs first.
- **Options:** (a) go, Easy tier first; (b) no (the jackknife and parametric-bootstrap bias corrections already exist
  as `estimate_type` values).
- **Recommendation:** none yet.
- **Raised:** 2026-08-14 (plans' TODO-1); filed here 2026-12-06 by Claude when the plans moved.

<a id="DECISION-v1.4.0-TODO-14a"></a>
### DECISION-v1.4.0-TODO-14a: Implement Firth at all?

- **TODO:** [v1.4.0-TODO-14](release_v1_4_0.md) step 4; plan `../new_feature_plans/v1_4_0/firth_penalties_report.md` TODO-1.
- **Context:** formerly part of step 2 of the v1.1.0 Phase 0 batch; moved to v1.4.0 on 2026-12-06 (owner). Its API is
  settled: `fit = edi_firth()` on the verbs (DECISION-v1.1.0-TODO-5i), read by every family, with penalized LR /
  profile-penalized CIs (Heinze & Schemper 2002). Needs `SolverDiagnostics` (v1.1.0-TODO-3). Median bias reduction
  (step 6) is meant to follow Firth.
- **Options:** (a) go (plan Strategy 1: per-family analytic Firth score + information + constrained null fits);
  (b) no.
- **Recommendation:** none yet.
- **Raised:** 2026-08-14 (plan TODO-1); filed here 2026-12-06 by Claude when the plan moved.

## v1.3.0

<a id="DECISION-v1.3.0-TODO-5j"></a>
### DECISION-v1.3.0-TODO-5j: `ModelDiagnostics`: keep v1.3.0 free of C++ changes, leaving out per-redraw failure reasons?

- **TODO:** [v1.3.0-TODO-5](release_v1_3_0.md): **`ModelDiagnostics` — contract** (`model_diagnostics_framework.md` §2,
  "Implementation note").
- **Context:** [DECISION-v1.3.0-TODO-5i](COMPLETED_DECISIONS.md#DECISION-v1.3.0-TODO-5i) takes the computability data from
  the actual randomization run. The owner asked whether that needs C++ changes. Claude checked
  `R/EDI/R/inference_all_abstract_rand.R`: the run caches every redraw's statistic in R (`rand_distr_cache`,
  `:1164-1192`) with failures kept as non-finite values, and its assignment vectors are reproducible from the draw seed,
  so the NA count and the 5-redraw determinism check need only an R accessor.
- **Options:**
  - (a) **Recommended (Claude):** no C++ in v1.3.0. The rows report whether redraws were NA, not why. Per-redraw failure
    reasons, if wanted later, go with `SolverDiagnostics` (`public_diagnostics_api_spec.md`).
  - (b) Add a per-redraw status code (non-convergence / separation / singular / iteration cap) to every kernel's
    return in v1.3.0, so the report can say why redraws failed.
- **Consequences:** (a) costs one R accessor and keeps the pilot small; a user seeing "12 NA redraws" must
  investigate the cause themselves. (b) changes the return type of the kernels across the 100+ `.cpp` files and every
  R caller that unpacks them; memory is trivial (about 40 KB at B = 10,000), the cost is engineering and review.
- **Raised:** 2026-11-29 by Claude, answering the owner's question; owner asked for it to be recorded.

<a id="DECISION-v1.3.0-TODO-5e"></a>
### DECISION-v1.3.0-TODO-5e: `ModelDiagnostics`: which effect statistic and default `min_effect` for each p-value check?

- **TODO:** [v1.3.0-TODO-5](release_v1_3_0.md): **`ModelDiagnostics` — contract** (`model_diagnostics_framework.md` §2B).
- **Context:** [DECISION-v1.3.0-TODO-5c](COMPLETED_DECISIONS.md#DECISION-v1.3.0-TODO-5c) (owner, 2026-11-29) requires
  every p-value check to reach a practically significant effect before it can warn or fail. Each check needs a
  declared effect statistic and default `min_effect`; the values change which rows fail at every n.
- **Proposal (Claude, 2026-11-29):** the §2B table, e.g. calibration error 0.05 (probability), dispersion ratio 1.5,
  SE ratio (robust over model-based, treatment coefficient) 1.2 for heteroskedasticity / working correlation /
  precision, Brant cutpoint deviation 0.25 log-odds, early/late HR ratio 1.25 for PH, I² 0.50 for IVWC component
  heterogeneity, SMD 0.10 for within-set balance, censoring-share gap 0.10. `transform_gof` left TBD.
- **Already ruled from this section:** the small-n warning and the `variance_component` / `dependence_sensitivity`
  rows, [DECISION-v1.3.0-TODO-5h](COMPLETED_DECISIONS.md#DECISION-v1.3.0-TODO-5h) (owner, 2026-11-29). What is left is
  the effect statistic and default `min_effect` of each p-value check (§2B table) and `transform_gof`'s, still TBD.
- **Raised:** 2026-11-29 by Claude while writing up DECISION-v1.3.0-TODO-5c.

## v1.1.0

<a id="DECISION-v1.1.0-TODO-307"></a>
### DECISION-v1.1.0-TODO-307: `InferenceSurvivalKMDiff` native test: fix the doc only, or make the native p-value dual to the native CI at every alpha?

- **TODO:** [v1.1.0-TODO-307](release_v1_1_0.md) (KMDiff native p-value dual only at alpha = 0.05).
- **Raised:** 2026-12-07 by Claude (investigation after the Phase 4 independent review).
- **Context:** the native CI is MOVER over each arm's Brookmeyer–Crowley median interval at level 1 − alpha; the native
  p-value is a z test with an SE fixed from the 95% MOVER half-widths. So p at the CI bounds is 0.05 at alpha = 0.05
  but 0.58 / 0.74 at alpha = 0.10 on the survival fixture (~24 per arm). Same code in 1.0.x.
- **Options:**
  - (a) Doc only: state that the p-value is anchored at 95% and is not the inverse of the CI at other levels. No
    result moves.
  - (b) Make it dual: p(delta) = the alpha at which a MOVER bound equals delta (bisection over alpha with
    `km_median_arm_bounds`). p-values move; slower (several survfit calls per p-value); p is a step function of delta
    on sparse tails.
  - (c) Make the CI follow the p-value (fixed 95% SE, per-side z bounds at any alpha): the CI at alpha ≠ 0.05 moves;
    drops Brookmeyer–Crowley's level-specific limits.
- **Recommendation (Claude):** (a) now; (b) only if a calibration check shows the anchored p-value is off at other
  levels in practice.

<a id="DECISION-v1.1.0-TODO-306"></a>
### DECISION-v1.1.0-TODO-306: `InferencePropBetaRegr` (and ZOIB) score test: expected (Fisher) information as the default, or keep the observed?

- **TODO:** [v1.1.0-TODO-306](release_v1_1_0.md) (beta-regression score test over-rejects).
- **Raised:** 2026-12-07 by Claude (investigation after the Phase 4 independent review); reopens the choice
  v1.0.7-TODO-59 left as "a later, result-moving change".
- **Context:** the C++ fit returns the observed Hessian as `fisher_information`, so the score test uses observed
  information at the null fit. On the n = 48 fixture S = 69.97 (p 6e-17) vs 18.39 with the expected information
  (p 1.8e-5) and LR 23.45. Null size at 0.05 (n = 48): observed-information score 0.069 (the verb over design draws
  0.087), expected-information score 0.043, LR 0.052, Wald 0.059. DECISION-v1.0.6-TODO-215a made "fisher" the
  score-test default package-wide because it calibrates better; this class never got it. The expected information is
  already computed in C++ (`BetaRegression::expected_hessian()`), used only for convergence.
- **Options:**
  - (a) Export the expected information as a new field (Wald SE / `vcov` unchanged), make it the score test's "auto"
    information, and offer `information = "fisher"` in the registry; same for `InferencePropZeroOneInflatedBetaRegr`
    if it shows the same effect. Score p-values and CIs move (NEWS, golden refresh); C++ change with a targeted compile.
  - (b) Keep the observed information; document the over-rejection.
- **Recommendation (Claude):** (a); it matches DECISION-v1.0.6-TODO-215a and the size evidence.

<a id="DECISION-v1.1.0-TODO-299am"></a>
### DECISION-v1.1.0-TODO-299am: `InferenceIncidNewcombeRiskDiff` after DECISION-v1.1.0-TODO-299al: keep the jackknife-Wald and `supports("wald")` TRUE (as built), or refuse every `edi_wald()` and drop the `wald` capability?

- **TODO:** [v1.1.0-TODO-299](release_v1_1_0.md) (unified procedure API). Follows
  [DECISION-v1.1.0-TODO-299al](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-299al).
- **Raised:** 2026-12-07 by Claude (the agent implementing 299al), as two judgment calls made while building it.
- **Context:** 299al: `edi_wald()` on `InferenceIncidNewcombeRiskDiff` is refused by the validator, naming
  `edi_asymp(test = "native")`, and `supports("wald")` and `get_supported_values()` agree. As built, the Wald family's
  `pre_validate` refuses `edi_wald()` with the class's own SE (`se = "auto"` / `"class_default"`, every df, every
  verb) on a class that declares `wald_unavailable = TRUE` (only this class; the field was declared but unread),
  reason `wald_no_standard_error_use_native`. Two things were left as they were:
  1. `edi_wald(se = edi_jackknife())` (the jackknife-Wald) still works: it has a real SE (the jackknife SE, which is
     also what `compute_se()` with `"auto"` returns, `default_se_procedure = "jackknife"`).
     `get_supported_values("wald", "se", <verb>)` is `"jackknife"` for every verb.
  2. `supports("wald")` stays TRUE. The registry capability `wald` ("asymptotic (Wald) inference") is also the
     capability `edi_asymp(test = "native")` and `"log_rank"` validate against (asymp family `capability` hook), so
     removing it would refuse the class's own Newcombe interval, which is its default procedure.
- **Options:**
  - (a) As built: jackknife-Wald kept; `supports("wald")` TRUE, read as "asymptotic inference is offered"; the refusal
    and `get_supported_values("wald", "se")` say which `edi_wald()` calls are offered.
  - (b) Refuse the jackknife-Wald too (any `edi_wald()` on the class). `compute_se(edi_jackknife())` and `"auto"`
    still give the jackknife SE; the jackknife-Wald interval / p-value are gone (1.0.x had
    `compute_jackknife_wald_*()` on this class, so this removes a working 1.0.x procedure).
  - (c) (b) plus `supports("wald")` FALSE: exclude the `wald` capability for the class and give the native / log-rank
    tests their own capability (a registry vocabulary change; capability tables, the frozen class-support fixture
    and Rd capability sections move).
- **Recommendation (Claude):** (a). The ruling's concern was an `edi_wald()` that can never return a value; the
  jackknife-Wald always can.

<a id="DECISION-v1.1.0-TODO-294s"></a>
### DECISION-v1.1.0-TODO-294s: Log-binomial at a boundary MLE: withhold the Wald fallback for the LR interval only (as built), or for every likelihood CI (score, gradient, Bartlett)?

- **TODO:** [v1.1.0-TODO-294](release_v1_1_0.md): **HC0–HC5 sandwich SEs for every applicable class.** Plan:
  `../new_feature_plans/v1_1_0/hc_sandwich_standard_errors_all_classes.md` TODO-26.
- **Context:** [DECISION-v1.0.7-TODO-7a](COMPLETED_DECISIONS.md#DECISION-v1.0.7-TODO-7a) ruled on the LR interval.
  The new hook `edi_log_binomial_lr_ci_wald_fallback_withheld()` (`inference_ext_ci_inversion.R`
  `finalize_inverted_ci()`) fires for `lik_ratio` only, so score, gradient and Bartlett intervals on a boundary fit can
  still return the warned Wald fallback.
- **Options:** (a) as built, `lik_ratio` only; (b) every inverted likelihood CI label (one-line change in the hook).
- **Recommendation (agent, Claude agrees):** (b): the same reasoning as 7a applies to every label.
- **Raised:** 2026-12-06 by the hc_sandwich_standard_errors_all_classes.md TODO-26 implementation agent (Claude).

<a id="DECISION-v1.1.0-TODO-294r"></a>
### DECISION-v1.1.0-TODO-294r: G-computation proportion class with no φ̂ in the post-fit (an older build): skip the model-based fallback entries (as built), or use them unscaled?

- **TODO:** [v1.1.0-TODO-294](release_v1_1_0.md): **HC0–HC5 sandwich SEs for every applicable class.** Plan:
  `../new_feature_plans/v1_1_0/hc_sandwich_standard_errors_all_classes.md` TODO-26.
- **Context:** with a compiled build whose fractional G-computation post-fit lacks `sandwich_parts$dispersion`, the
  model-based entries of `variance_fallback_methods` on `InferencePropGCompMeanDiff` are skipped (as
  `edi_wald(se = "classical")` is NA there) rather than computed with the unscaled Bernoulli information.
- **Options:** (a) as built, skip; (b) fall back to the unscaled covariance with a warning.
- **Recommendation (agent):** (a): never return the SE the ruling called wrong. Only affects stale builds.
- **Raised:** 2026-12-06 by the hc_sandwich_standard_errors_all_classes.md TODO-26 implementation agent (Claude).

<a id="DECISION-v1.1.0-TODO-294q"></a>
### DECISION-v1.1.0-TODO-294q: Identity-binomial own Wald NA at a boundary MLE: apply it to the marginal estimand too (as built)?

- **TODO:** [v1.1.0-TODO-294](release_v1_1_0.md): **HC0–HC5 sandwich SEs for every applicable class.** Plan:
  `../new_feature_plans/v1_1_0/hc_sandwich_standard_errors_all_classes.md` TODO-26.
- **Context:** [DECISION-v1.0.7-TODO-7b](COMPLETED_DECISIONS.md#DECISION-v1.0.7-TODO-7b) speaks of the adjusted Wald.
  `InferenceIncidBinomialIdentityRiskDiff`'s marginal estimand uses a delta-method SE on the same boundary
  information with an identical estimate, so the agent applied the NA there too.
- **Options:** (a) as built, NA on both estimands; (b) conditional estimand only.
- **Recommendation (agent):** (a).
- **Raised:** 2026-12-06 by the hc_sandwich_standard_errors_all_classes.md TODO-26 implementation agent (Claude).

<a id="DECISION-v1.1.0-TODO-294p"></a>
### DECISION-v1.1.0-TODO-294p: Unadjusted identity-binomial fit with a 0% / 100% arm: exempt from the boundary NA for the class's own Wald only (as built), for every SE type, or for none?

- **TODO:** [v1.1.0-TODO-294](release_v1_1_0.md): **HC0–HC5 sandwich SEs for every applicable class.** Plan:
  `../new_feature_plans/v1_1_0/hc_sandwich_standard_errors_all_classes.md` TODO-26.
- **Context:** 7b says "adjusted Wald" and leaves the unadjusted exact-zero / exact-one arm rule as is, so the own Wald
  skips the NA rule when the fitted design has only intercept and treatment columns (the 0%-arm case keeps its
  numbers). But [DECISION-v1.1.0-TODO-294l](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-294l)'s `wald_glm_parts()`
  makes every `edi_wald(se = <classical, HC, CR>)` value NA there, so on an unadjusted 0% arm `class_default` gives
  numbers and `"classical"` gives NA.
- **Options:** (a) as built (inconsistent); (b) give the 294l SE types the same unadjusted exemption; (c) drop the
  exemption (NA everywhere at a boundary, including the unadjusted 0% arm).
- **Recommendation (agent):** (b): one rule for every SE.
- **Raised:** 2026-12-06 by the hc_sandwich_standard_errors_all_classes.md TODO-26 implementation agent (Claude).

<a id="DECISION-v1.1.0-TODO-290j"></a>
### DECISION-v1.1.0-TODO-290j: `InferenceAdvisor`: selection settings inside `advisor_rule()` or as top-level constructor arguments?

- **TODO:** [v1.1.0-TODO-290](release_v1_1_0.md): **`InferenceAdvisor`.** Plan:
  `../new_feature_plans/v1_1_0/inference_advisor.md` (§2 constructor).
- **Context:** `alpha`, `candidates`, `size_target`, `size_power`, `coverage_target`, `ranking`, `summary_map`,
  `auc_levels`, `fallback` and `Nrep_power` decide the recommendation; the rest of the constructor says what data and
  design to use.
- **Options:**
  - (a) a separate `advisor_rule()` object (hashed into the provenance record as one unit; reusable across runs and
    printable on its own);
  - (b) all top-level arguments of `InferenceAdvisor$new()` (one call, no helper; the provenance hashes the arguments).
- **Recommendation (agent):** (a): it keeps the constructor short and makes "which rule chose this" one object in the
  output.
- **Raised:** 2026-12-01 by Claude while writing the canonical constructor.

<a id="DECISION-v1.1.0-TODO-290i"></a>
### DECISION-v1.1.0-TODO-290i: `InferenceAdvisor`: how many replicates for the power and coverage runs?

- **TODO:** [v1.1.0-TODO-290](release_v1_1_0.md): **`InferenceAdvisor`.** Plan:
  `../new_feature_plans/v1_1_0/inference_advisor.md` (§2 constructor).
- **Context:** size redraws are derived from the 0.07 / 80% target (DECISION-v1.1.0-TODO-290d), and the coverage gate
  uses the mirror target (coverage 0.93), so the coverage runs need about the same counts (~2,000 at K_ci = 30).
  Power has no gate; its precision only matters for ranking: the standard error of a power estimate is at most
  0.5 / sqrt(N) (0.016 at N = 1,000).
- **Options:**
  - (a) one count for power and coverage, derived from the coverage target (~2,000 at K_ci = 30);
  - (b) derive coverage as in (a), and a smaller fixed default for power-only cells (e.g. 1,000), user-settable;
  - (c) a single user-set `Nrep_power` with a warning when it cannot resolve the coverage target.
- **Recommendation (agent):** (a): the coverage runs and the power runs are the same simulated datasets (coverage reuses
  the power runs), so deriving one count from the coverage target costs nothing extra and gives power a standard error
  of about 0.011.
- **Raised:** 2026-12-01 by Claude while writing the canonical constructor.

<a id="DECISION-v1.1.0-TODO-290h"></a>
### DECISION-v1.1.0-TODO-290h: `InferenceAdvisor`: in what form does the user give the target effect(s)?

- **TODO:** [v1.1.0-TODO-290](release_v1_1_0.md): **`InferenceAdvisor`.** Plan:
  `../new_feature_plans/v1_1_0/inference_advisor.md` (§2 constructor).
- **Context:** power and coverage are computed at target effects; each class has its own parameter `delta_c`, converted
  from the generator's `betaT` by the potential-outcome-table fit (plan §5), and cross-class comparison uses a common
  marginal axis.
- **Options:**
  - (a) marginal axis only: risk difference (incidence), mean difference (continuous, count, proportion), RMST or
    median difference (survival), a common shift on the latent scale (ordinal);
  - (b) (a), or alternatively a class-scale value tied to one class (e.g. `effects = list(class = "InferenceIncidLogit",
    value = log(1.5))`), converted to the marginal axis and then to every other class's `delta_c`;
  - (c) the generator's `betaT` directly (simplest to implement, least interpretable).
- **Recommendation (agent):** (b): practitioners plan in either "10-point risk difference" or "odds ratio 1.5", and the
  conversion already exists for both directions.
- **Raised:** 2026-12-01 by Claude while writing the canonical constructor.

<a id="DECISION-v1.1.0-TODO-288d"></a>
### DECISION-v1.1.0-TODO-288d: Calibration stress campaign after the fallback removal: tier the replicates now, or finish v1.1.0-TODO-304 first?

- **TODO:** [v1.1.0-TODO-288](release_v1_1_0.md) (Calibration stress study). Follows
  [DECISION-v1.1.0-TODO-288c](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-288c) (d): cut the cost, re-measure, then tier.
- **Raised** 2026-12-06 by Claude, from the re-measure.
- **Context:** the geepack / glmmTMB fallbacks are removed (DECISION-v1.1.0-TODO-302 / -304, uncommitted source). The
  pilot cells they can change (10 KK GEE / GLMM classes on `DesignFixedBinaryMatch` and `DesignSeqOneByOneKK14`, 140
  units, 3 reps, same seeds) were rerun on 2026-12-06 against the edited source (`stress_step1_measure.R --edi-source
  R/EDI --only-classes ...`; output `$TMPDIR/stress_nofallback`).
- **Evidence:**
  - Those cells: 5,021 to 3,376 s per replicate (-33%). Timeouts 18 to 1. `InferenceCountPoissonKKGEE` 1,539 to 185
    s (14 timeouts to 0), `InferenceContinKKGLMM` 319 to 57, `InferenceIncidKKGEE` 109 to 3. `InferenceOrdinalKKGEE`
    (~1,850 s, 1 timeout: base BinaryMatch n10 rep2) and `InferenceCountKKGLMM` (~525 s) are unchanged: their rand
    cost is in the C++ refits, not a fallback.
  - Whole pilot, campaign class set (four hurdle / zero-inflated classes out, six suspend artifacts out, timeouts at 300
    s): 19,082 to 17,437 s per replicate (-9%). Scaled as in DECISION-v1.1.0-TODO-288c (450,000 core-hours for 26,200
    s): ~330,000 to ~300,000 core-hours at 10,000 reps. (The 16,000 s / 275,000 figure noted on 2026-12-06 used a
    different trim; this one is recomputed from the rows.)
  - Where the rest goes: `rand` 79%. By class: `InferenceSurvivalGLMMWeibullFrailtyLoggammaOneLik` 13%,
    `InferenceOrdinalKKGEE` 11%, ordinal KK CLMM family (logit / cloglog / cauchit / probit) 24%,
    `InferenceOrdinalStereotypeLogitRegr` 4%, `InferenceCountKKGLMM` 3%, `InferenceOrdinalKKGLMM` 3%. About half the
    remaining cost is the slow per-draw refits v1.1.0-TODO-304 still covers (Weibull frailty, ordinal KK).
  - Side effect on yield: `InferenceIncidKKGEE` NA estimates 10% to 30% of Wald rows; 27 of the 33 newly NA had a
    geepack estimate of |beta| > 30 (separation, now named), 4 had ~0 on degenerate data, 2 had |beta| 7-8.
- **Options:**
  - (a) Tier now with DECISION-v1.1.0-TODO-288c's (c): every cell at 1,000 reps, escalate to 10,000 only when the
    1,000-rep interval touches or excludes 0.05. Roughly 30,000 core-hours plus escalations (~60,000 if a tenth of
    cells escalate). Fix v1.1.0-TODO-304 in parallel; it lowers the bill whenever it lands.
  - (b) Tier now with 288c's (b): 10,000 reps on finite-sample cells, 1,000 on asymptotic ones. Saves little, since
    rand is 79% of the time: ~245,000 core-hours.
  - (c) Finish v1.1.0-TODO-304 first (bounded, warm-started per-draw refits for Weibull frailty and the ordinal KK
    classes), re-measure, then choose between (a) and (b). Up to roughly half of the remaining cost; delays the campaign.
  - (d) Shrink the grid (designs or scenarios) instead, per 288c's revisit-if.
- **Recommendation (Claude):** (a). Even after v1.1.0-TODO-304 the flat 10,000-rep campaign stays above ~150,000
  core-hours; only the sequential rule brings it into budget, and it does not need to wait for the speedups.

<a id="DECISION-v1.1.0-TODO-272b"></a>
### DECISION-v1.1.0-TODO-272b: Class-architecture audit: keep the provisional thresholds, or retune before the first scheduled run?

- **TODO:** [v1.1.0-TODO-272](release_v1_1_0.md): **Weekly class-architecture audit: inheritance, components, mixins
  and overrides.** Plan: `../new_feature_plans/v1_1_0/class_architecture_audit.md` ("As built").
- **Context:** the plan's Phase 0 said the owner picks the thresholds before the Claude stage is wired. The audit was
  implemented in one go on 2026-11-26 with provisional thresholds in
  `R/package_metadata/audits/class_architecture_rules.json`, so the first scheduled run (Saturday 07:07 UTC) sends
  every candidate they produce to Sonnet, at most 64 a run.
- **Evidence (2026-11-26, agent; installed EDI 1.0.5, 167 classes):** 75 candidates: 33 pull-up (same body of >= 6
  lines on >= 2 classes under an intermediate ancestor, or >= 3 under the root), 12 no-op `initialize` overrides, 9
  defeat-parent (>= 90% of >= 3 direct children override), 7 redundant-override, 7 large-class (> 40 own methods; >
  150 for a root), 3 component-set (>= 4 classes, >= 2 components), 2 thin-abstract, 1 deep-chain (> 5 levels), 1
  stop-override, 0 mined-pair (>= 5 classes, >= 90%). The backlog clears in two weekly runs. Five mechanical
  mixin-contract findings are not affected by thresholds.
- **Update 2026-11-26 (agent, owner-requested local run):** after the run, three check filters were added (spliced
  pull-ups, abstract `stop()` stubs, documented `initialize`): 75 -> 27 candidates; see the plan's "As built". The
  numeric thresholds below are unchanged.
- **Options:** (a) keep the provisional thresholds; review the verdict mix at Phase 4 (after four runs) and retune
  then. (b) retune now: e.g. `pull_up_min_lines` 6 -> 10 (33 -> 24 pull-ups, measured), drop `noop-override` for
  `initialize` (12 candidates, often kept for roxygen signatures), `large_class_own_methods` 40 -> 60 (7 -> 2
  large classes, measured). (c) run the first
  scheduled pass with `scope: none` (detection only, no Claude) and decide from the issue it posts.
- **Recommendation (agent):** (a). The cost is bounded (8 Sonnet batches and 1 Opus batch a run), the backlog clears
  in two runs, and an `intentional` verdict is recorded once and never asked again.
- **Raised:** 2026-11-26, by the agent that implemented the audit, at the owner's request.

<a id="DECISION-v1.1.0-TODO-271d"></a>
### DECISION-v1.1.0-TODO-271d: Real-data null exactness check: does a conservative randomization test (size below the binomial band) pass?

- **TODO:** [v1.1.0-TODO-271](release_v1_1_0.md): **Type I error on real outcomes by re-randomization: a real-data null
  wave, run first in every monthly calibration campaign.** Step 2 was approved by the owner on 2026-12-06 and built that day
  (`R/package_tests/calibration/README_real_null.md`). The agent adopted step 1's recommendations and records each one
  here to confirm.
- **Context:** a randomization test (`rand`, `rand_score`) whose draws come from the same design as the wave's w is exact
  by construction, so the TODO makes its cells a built-in harness check: "one outside [the band] is a harness bug, not a
  finding". Step 1 found one cell below the band: `strep_tb` `InferenceAllSimpleWilcox` rejected 0 of 200 (two-sided
  binomial p = 7e-5). The likely cause is heavy ties in a 6-level ordinal outcome at n = 107: a discrete randomization
  distribution counted with >= ties. This is unverified.
- **As built:** `CAL_REAL_NULL_EXACT_RULE` in `R/package_tests/calibration/calibration_study_plan_common.R`. Each
  randomization cell of a complete unit gets two one-sided exact binomial tests of its size against 0.05, at 0.01 / (cells
  checked). The verdict is the `exact_check` column of `summary/real_null_summary.csv`. An anticonservative cell always
  fails (`fail_exact`, counted in `gate_failures.txt`).
- **Options:**
  - (a) `"anticonservative"` (as built): a conservative cell is reported (`conservative`) and passes. Discreteness is a
    known property of exact tests, not an error, and the test still controls size. A harness bug that makes a test
    conservative goes unflagged.
  - (b) `"two_sided"`: a conservative cell also fails. That catches every departure, but `strep_tb` Wilcox would fail
    every campaign until someone writes an accepted row or changes the tie handling.
- **Recommendation (agent):** (a). The check exists to catch a broken redraw, which inflates size; a too-conservative
  test is a power question, and the size table reports it anyway.
- **Raised:** 2026-12-06, by the agent implementing v1.1.0-TODO-271 step 2.

<a id="DECISION-v1.1.0-TODO-271c"></a>
### DECISION-v1.1.0-TODO-271c: Real-data null wave: 500 screening replicates per (outcome, class), gated like the simulated cells?

- **TODO:** [v1.1.0-TODO-271](release_v1_1_0.md): **Type I error on real outcomes by re-randomization: a real-data null
  wave, run first in every monthly calibration campaign.** Step 2 was approved by the owner on 2026-12-06 and built that day
  (`R/package_tests/calibration/README_real_null.md`). The agent adopted step 1's recommendations and records each one
  here to confirm.
- **Context:** step 1 used 200 redraws per unit. At 200 the Monte Carlo SD of a size of 0.05 is 0.015, enough to tell
  0.05 from 0.10 but not to gate like the simulated cells, which use 1,000 null replicates and 5,000 for confirmation.
- **As built:** `CAL_REAL_NULL_REPS` = 500 (`calibration_study_plan_common.R`), the planner's `--real-null-reps` default.
  Real-data cells are in the same Benjamini-Hochberg screen and confirmation as every other test (confirmation 5,000
  replicates, or 1,000 for the slow classes).
- **Evidence (2026-12-06, agent smoke run, one core, installed EDI 1.0.5):** with `rand` for every class, which step 1
  did not time, a replicate costs far more than step 1's analytic-only 46 s over all six datasets. `lalonde.exp`, 4 model
  classes: 45 s per replicate, 80% of it `rand` (Lin 17 s, QuantileRegr 10 s). `hnp::cbb`, 8 count model classes: 363 s
  per replicate (HurdleNegBin 137 s, ZeroInflatedNegBin 104 s). At 500 replicates `hnp::cbb` alone is about 50 core-hours,
  and the whole wave is probably 100-250 core-hours, about 1-2% of a campaign's ~11,000.
- **Update 2026-12-06 (agent, re-timed on the owner's 19:03 build with the score randomization statistic for the count
  classes; v1.1.0-TODO-271 has the per-class table):** `hnp::cbb` (11 classes, one core, median of 4 replicates) costs
  71.5 s per replicate as the wave runs today (refit `rand`; the smoke's 363 s did not reproduce on this build) and
  14.4 s with `rand_score` for the 8 count classes. At 500 replicates that is about 9.9 core-hours now and 2.0 with
  `rand_score`, against the 50 assumed above. The other five units were not re-timed. `hnp::cbb` was the most
  expensive unit and drove the 100-250 estimate, so the wave is probably well under that, at either setting.
  Wiring `rand_score` into the wave is plan TODO-10 (gated on v1.1.0-TODO-299 Phase 3).
- **Options:**
  - (a) 500 (as built): MC SD 0.0097 at 0.05, so the screen catches a size of about 0.08.
  - (b) 1,000, as for the simulated null: twice the cost, catches about 0.07.
  - (c) 200, as in step 1: the cheapest, but the screen catches only about 0.10.
- **Recommendation (agent):** (a), step 1's recommendation. Revisit after the first campaign, whose statistics give each
  real-data unit's measured cost.
- **Raised:** 2026-12-06, by the agent implementing v1.1.0-TODO-271 step 2.

<a id="DECISION-v1.1.0-TODO-271b"></a>
### DECISION-v1.1.0-TODO-271b: Real-data null wave: leave out outcomes with fewer than 30 complete cases?

- **TODO:** [v1.1.0-TODO-271](release_v1_1_0.md): **Type I error on real outcomes by re-randomization: a real-data null
  wave, run first in every monthly calibration campaign.** Step 2 was approved by the owner on 2026-12-06 and built that day
  (`R/package_tests/calibration/README_real_null.md`). The agent adopted step 1's recommendations and records each one
  here to confirm.
- **Context:** in step 1, `polyps` (count, n = 22, very overdispersed) produced most of the 33 cells above size 0.10
  (e.g. `InferenceCountHurdlePoisson` Wald 0.94, NegBin 0.27-0.38). At that n almost every asymptotic test is expected to
  fail, which says little beyond what the n = 50 simulated cells already say.
- **As built:** `CAL_REAL_NULL_MIN_N` = 30 (`calibration_study_plan_common.R`). The roster builder leaves out a unit with
  fewer complete cases, with a message. Verified: a `polyps` row is dropped ("n = 22 < 30").
- **Options:**
  - (a) 30 (as built).
  - (b) 50, the simulated study's smallest n. `PowderyMildew` (n = 60) still passes; nothing in the current list
    changes.
  - (c) No guard: keep `polyps`. Its failures would need accepted rows citing v1.1.0-TODO-293 (HurdlePoisson at very
    small n) and similar TODOs.
- **Recommendation (agent):** (a), step 1's recommendation.
- **Raised:** 2026-12-06, by the agent implementing v1.1.0-TODO-271 step 2.

<a id="DECISION-v1.1.0-TODO-271a"></a>
### DECISION-v1.1.0-TODO-271a: Real-data null wave: which trials and outcomes (step 1's six, `hnp::cbb` replacing `polyps`)?

- **TODO:** [v1.1.0-TODO-271](release_v1_1_0.md): **Type I error on real outcomes by re-randomization: a real-data null
  wave, run first in every monthly calibration campaign.** Step 2 was approved by the owner on 2026-12-06 and built that day
  (`R/package_tests/calibration/README_real_null.md`). The agent adopted step 1's recommendations and records each one
  here to confirm.
- **Context:** the TODO asks for CRAN-hosted catalog rows with Redistribution `yes` covering all six response types.
  Step 1 measured six (`Sleuth2::case1301` was skipped because its treatment cell names two columns, so `PowderyMildew`
  stood in for proportion). Its count dataset `polyps` (n = 22) falls under the 30-subject guard
  (DECISION-v1.1.0-TODO-271b).
- **As built:** `R/package_tests/calibration/calibration_real_null_units.csv`, one row per (trial, outcome), with one
  outcome per trial:

  | unit | response | n | redraw design | classes |
  |---|---|---|---|---|
  | `lalonde.exp` `re78` | continuous | 445 | Bernoulli 0.42 | 7 |
  | `indo_rct` `outcome` | incidence | 602 | Bernoulli | 14 |
  | `hnp::cbb` `count` | count | 192 | Bernoulli | 11 |
  | `PowderyMildew` `sev` | proportion | 60 | Bernoulli | 8 |
  | `cgd` `tstop/status` | survival | 128 | blocking on `center` | 9 |
  | `strep_tb` `rad_num` | ordinal | 107 | Bernoulli | 14 |

  That is 63 (outcome, class) units and 639 size / coverage tests added to a campaign's plan.
- **The substitute for `polyps`:** of the catalog's count outcomes that resolve to a two-arm comparison with n >= 30
  (scan of 2026-12-06), `hnp::cbb` (coffee-berry-borer counts, a documented completely randomized trial, n = 192 after
  dropping the third trap arm, mean 41, variance 4,585, 6% zeros) is the closest to `polyps`'s heavy overdispersion.
  Others: `laryngoscope` `failures` (n = 99, 90% zeros, 16 covariates), `rqlm::mch` (n = 500, underdispersed), `bladder1`
  `recur` (n = 213, but a cluster design), `lmPerm::Federer276` (n = 48), `cofad` (n = 40, no covariates).
- **Options:**
  - (a) The six above (as built).
  - (b) Add a second count outcome (`laryngoscope` `failures`, excess zeros) and the trials' other catalogued outcomes
    (e.g. `strep_tb` `improved`, incidence). That adds units at about the same cost per redraw as their trial.
  - (c) Another substitute for `polyps`.
- **Recommendation (agent):** (a) for the first campaign, then widen it in a later one once the wave's cost is measured.
- **Raised:** 2026-12-06, by the agent implementing v1.1.0-TODO-271 step 2.

<a id="DECISION-v1.1.0-TODO-264"></a>
### DECISION-v1.1.0-TODO-264: `InferenceOrdinalKKCLMM` n = 1000 null bias re-measured at -0.05..-0.01 SD on complete replicates: tick on this targeted evidence, or wait for the next campaign?

- **TODO:** [v1.1.0-TODO-264](release_v1_1_0.md): **`InferenceOrdinalKKCLMM`: null bias 0.217 SD at n = 1000 on KK14
  (reported, not gated).**
- **Context:** the campaign's 0.217 came from units it abandoned after shard timeouts, so it rested on the replicates
  that happened to finish. The Done-when asks for a re-measure on complete replicates and an explanation, fix or
  documentation. Null bias is reported, never gated, and no accepted row cites this TODO.
- **Evidence (2026-12-02, agent):** `run_calibration_study.R`, Wald only, working tree, fresh reps 8001:9000, all 1,000
  finished on SeqOneByOneKK14 and on SeqOneByOneKK21stepwise. Bias / SD: KK14 -0.036 (`~.`) / -0.050 (`~1`),
  KK21stepwise -0.013 / -0.018 (MC SE about 0.032); `InferenceOrdinalPropOddsRegr` on the same data sets -0.036 /
  -0.049 / -0.014 / -0.025. Wald size 0.045-0.052, coverage 0.948-0.955. Table in the TODO's 2026-12-02 status.
- **Options:**
  - (a) Tick v1.1.0-TODO-264 now: the bias was an artefact of the incomplete units, and the estimator matches the
    non-mixed control. The next campaign's `null-bias.md` still reports the cells; a real bias would reappear there.
  - (b) Keep it open until the next campaign's `null-bias.md` shows these units complete and under 0.1 SD (what the
    2026-11-23 status planned). Costs only an open TODO.
- **Recommendation (agent):** (a). The Done-when is met by complete-replicate evidence with a same-data control, and
  null bias is not gated, so nothing is hidden by closing it. Same question as DECISION-v1.0.7-TODO-21 for other TODOs.
- **Raised:** 2026-12-02, by the agent working v1.1.0-TODO-264.

<a id="DECISION-v1.1.0-TODO-263"></a>
### DECISION-v1.1.0-TODO-263: `InferenceSurvivalRestrictedMeanDiff`: the default horizon (smaller arm's largest time) is null-biased under unequal allocation; document only, or change the default horizon rule?

- **TODO:** [v1.1.0-TODO-263](release_v1_1_0.md): **Null bias above 0.1 SD at n = 1000 in 17 class x procedure groups
  (reported, not gated).**
- **Context:** with no user `tau`, the class integrates both KM curves to tau = the smaller of the two arms' largest
  observed times (`rmst_default_horizon()`, `R/EDI/R/inference_survival_rmst.R` ~L365). At prob_T = 0.2 that is almost
  always the treated arm's own maximum, so the horizon depends on the treated arm's data.
- **Evidence (2026-12-01, agent):**
  - Campaign `2026-11-15-e36c7710` (wave 61): null bias / SD for this class at prob_T 0.2 averages 0.31 / 0.20 / 0.145
    at n = 50 / 200 / 1000 over 24 design cells each (mean z 10.9 / 6.3 / 4.6). It is -0.01 to 0.00 at prob_T 0.5 on
    42 cells.
  - Fresh simulation on the study's DGP, Bernoulli@0.2, installed EDI. The default tau gives 0.221 SD at n = 200
    (1,500 reps, z 8.6) and 0.171 at n = 1000 (600 reps). With tau fixed inside both arms' support, the bias is 0.023
    (tau = 1.5, n = 200, z 0.9) and 0.011 (tau = 2, n = 1000). At prob_T 0.5 the default tau gives 0.019.
  - So the estimator is unbiased at any fixed horizon. The bias comes from choosing the horizon from the data.
  - A fixed tau = 3 at n = 200 still showed 0.124. That is a selection artefact: the class refuses a tau beyond the
    smaller arm's maximum, so 9% of reps were dropped.
  - The same bias is what keeps v1.0.7-TODO-215's prob_T 0.2 non-null coverage at 0.91-0.93 after its truth fix.
- **Options:**
  - (a) Document only: add a sentence to the class's roxygen (and the "Small samples" note) that the default horizon
    biases the estimate toward the smaller arm when allocation is unequal, and recommend a prespecified `tau`. The
    calibration study keeps reporting it as null bias (never gated) and its accepted rows cite this TODO.
  - (b) Change the default horizon to one that does not hinge on one arm's last observation, e.g. the smaller arm's
    largest event time, or a pooled-sample quantile of follow-up. This is a release-rule default change (NEWS; every
    default-tau estimate moves). It needs its own size and coverage check, and v1.0.7-TODO-215's horizon truths must be
    regenerated under the new rule.
  - (c) Keep the default but warn when the arms are unequal and no `tau` was given.
- **Recommendation (agent):** (a) now, which matches the class docs' existing advice to prespecify `tau`. Consider
  (b) in v1.1.0 only with a literature check of standard default horizons (Tian et al.; the `survRM2` default is also
  the smaller arm's largest time).
- **Raised:** 2026-12-01, by the v1.1.0-TODO-263 agent (calibration batch).

<a id="DECISION-v1.1.0-TODO-262"></a>
### DECISION-v1.1.0-TODO-262: `InferenceSurvivalKKStratCoxPHOneLik` gradient test 0.12 at n = 50 `~.` (confirmed, not a bug): accept as small-sample with an accepted row, or document / restrict the test?

- **TODO:** [v1.1.0-TODO-262](release_v1_1_0.md): **`InferenceSurvivalKKStratCoxPHOneLik`: gradient test oversized at
  n = 50 on KK21stepwise.**
- **Context:** the campaign flagged SeqOneByOneKK21stepwise `~.` n = 50 gradient at 0.146 (cap 0.10). With `~.` the
  combined partial likelihood has 6 coefficients, about 34 events and about 20 two-subject pair strata. The TODO's
  Done-when: fixed, or accepted as small-sample with rows citing it.
- **Evidence (2026-12-02, agent):** fresh-seed confirmation, 5,000 replicates: gradient 0.122 (MC SE 0.005), LR 0.102,
  score 0.087, Wald 0.039, rand 0.048 (1,000); `~1` all 0.041-0.057. The analyzer fails the gradient cell (0.1195 on
  its 2,000 replicates, p = 0.0025) and passes the rest. An independent `survival::coxph` computation on 300 replicates
  reproduces the class's LR p-values (max |diff| 2.4e-7) and gradient p-values (4e-5), so the statistic is computed
  correctly. Gradient > LR > score > Wald holds on every KK design at n = 50 in the campaign (0.116-0.146), and all
  are nominal at n = 200 and 1000.
- **Options:**
  - (a) Accept as small-sample: add accepted rows (survival, SeqOneByOneKK21stepwise, StratCoxPHOneLik, gradient, `~.`,
    n = 50, null, size) citing v1.1.0-TODO-262, level = the worse of screening and confirmation + 3 SE (0.146 + 3 x
    about 0.016, so about 0.19, or 0.14 from this confirmation alone), and tick the TODO. The other KK designs' n = 50
    gradient cells (0.116-0.126) sit just under the cap and may need rows too if a later campaign flags them.
  - (b) Document: say in the class's small-sample note that at n = 50 with several covariates the gradient and LR tests
    run above level (0.12 / 0.10 at alpha 0.05) and recommend the Wald, score or randomization test; combine with (a).
  - (c) Restrict: refuse the gradient (and LR) test, or fall back to a parametric-bootstrap reference, below an
    events-per-parameter threshold. A default change that needs its own calibration and touches every partial-likelihood
    class, not just this one.
  - (d) Leave the cell failing until a small-sample correction exists (none is planned for Cox gradient tests).
- **Recommendation (agent):** (a) + (b): it is the documented behaviour of the gradient statistic with few events per
  parameter, the class computes it correctly, and the Wald / score / randomization tests are nominal on the same cell.
- **Raised:** 2026-12-02, by the agent working v1.1.0-TODO-262.

<a id="DECISION-v1.1.0-TODO-218"></a>
### DECISION-v1.1.0-TODO-218: Should the stratified delete-1 jackknife replace leave-one-stratum-out for every `"block"` unit?

- **TODO:** [v1.1.0-TODO-218](release_v1_1_0.md): **`InferenceCountPoisson` `~1`: every model-based test oversized
  on the blocking designs** (fix accepted by the owner 2026-11-19).
- **Context:** the fix uses the stratified delete-1 jackknife only below 5 blocks. With 5 or more large strata,
  leave-one-stratum-out still treats fixed strata as sampled units.
- **Question:** should the stratified delete-1 jackknife replace it for every `"block"` unit, not only below 5 blocks?
- **Raised:** 2026-11-19, by the investigating agent.

<a id="DECISION-v1.1.0-TODO-1"></a>
### DECISION-v1.1.0-TODO-1: The v1.1.0 Phase 0 decision batch (ten cascading plan decisions)

- **TODO:** [v1.1.0-TODO-1](release_v1_1_0.md): **Phase 0 decision batch** (ask the user, no code; one sitting).
- **Context:** this is `_master.md` Phase 0 verbatim, minus `marginal_estimand_report.md → TODO-1` (moved to v1.0.0
  and decided yes there, 2026-08-18), plus `expanded_estimate_report.md → TODO-1` (moved back the same day). Take them
  in this order, because the decisions cascade:
  1. `expanded_estimate_report.md → TODO-1` (`estimate_type` design; blocks the API shape of steps 3 and 5 below);
     split out 2026-12-02 as [DECISION-v1.1.0-TODO-5a](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-5a) (ruled 2026-12-02: (b), stateless dispatcher), with its follow-ups 5b and 5c;
  2. `firth_penalties_report.md → TODO-1` + `l1_l2_penalties_all_likelihood_paths_report.md → TODO-1` (joint
     penalized-fitting inference semantics);
  3. `median_bias_correction_likelihood_paths_report.md → TODO-1` (after Firth);
  4. `bias_correction_cox_snell.md → TODO-1` + `cordeiro_mccullagh_bias_correction_report.md → TODO-1` (one project);
  5. `modified_profile_likelihood_report.md → TODO-1`;
  6. `likrat_correction_bartlett.md → TODO-1` (incl. ordering vs. score / gradient corrections);
  7. `bootstrap_calibrated_lr_report.md → TODO-2` (Difficult tier yes/no);
  8. the response-type decisions in one pass: `nominal_… → TODO-1`, `rank_choice_… → TODO-1`,
     `semi_continuous_… → TODO-1`, `multivariate_… → TODO-1`, `compositional_… → TODO-1`,
     `longitudinal_repeated_measures_… → TODO-1`;
  9. `gpu_optimizations.md → TODO-1` and `→ TODO-7` (backend / build story);
  9b. `quantum_upgrade.md → TODO-1` (added 2026-08-23: vignette+hook only / nothing / full A1+A3; taken right after
      step 9 so it reuses the backend / dispatch answer; a "yes" of either kind also commits to its hardware-detection
      + classical-fallback spec, §I.7 there);
  10. `interval_censored_survival_response_type_report.md → TODO-1` (second-wave semiparametric yes/no).
- **Also joins this sitting:** the decision batches the v1.1.0 file defers to Phase 0 (v1.1.0-TODO-20, -21; the
  v1.3.0 many-by-many TODO-1), [DECISION-v1.4.0-TODO-1](COMPLETED_DECISIONS.md#DECISION-v1.4.0-TODO-1) (ruled
  2026-11-27: go on all five) and [DECISION-v2.0.0-TODO-1](release_v2_0_0.md) (split and ruled 2026-11-27 as
  DECISION-v2.0.0-TODO-1a..1h; its GPU / quantum / NPU gates moved to v4.0.0 as DECISION-v4.0.0-TODO-5a..5c).
- **Already ruled elsewhere (2026-11-27):** step 9b (`quantum_upgrade.md → TODO-1`) is now
  [DECISION-v4.0.0-TODO-5b](#DECISION-v4.0.0-TODO-5b) (pending, v4.0.0); step 10 (the interval-censored second wave)
  was ruled "go" in [DECISION-v1.4.0-TODO-1](COMPLETED_DECISIONS.md#DECISION-v1.4.0-TODO-1).
- **Update 2026-12-06 (Claude):** step 1 was ruled (a′) stateful, not "(b), stateless" as above (DECISION-v1.1.0-TODO-5a
  revised 2026-12-03, then 5h). The owner moved the correction plans to v1.4.0 the same day, so their go / no-go
  questions left this batch: Firth (step 2's first half) is [DECISION-v1.4.0-TODO-14a](#DECISION-v1.4.0-TODO-14a),
  step 4 is [DECISION-v1.4.0-TODO-14b](#DECISION-v1.4.0-TODO-14b), step 6 is
  [DECISION-v1.4.0-TODO-14c](#DECISION-v1.4.0-TODO-14c). Step 8 (response types) and step 10 are ruled; steps 9 / 9b are
  DECISION-v4.0.0-TODO-5a / 5b. Still here: steps 2 (L1/L2 half), 3, 5, 7, all v1.4.0 plans.
- **Raised:** release file scoping, 2026-08-18.

## v1.0.7

<a id="DECISION-v1.0.7-TODO-233"></a>
### DECISION-v1.0.7-TODO-233: Zero-inflated Poisson with no count above 1 is not identified: refuse the estimate (as the hurdle classes do), or keep returning it?

- **TODO:** [v1.0.7-TODO-233](release_v1_0_7.md#todo-233): **ZIP and HurdlePoisson `~1` randomization CI excludes the point
  estimate on abalone.**
- **Context:** the harness's abalone count response is `round(LongestShell - min)`, which is 0 or 1 only (130 zeros, 18
  ones at n = 148). With no count above 1, the zero-inflated Poisson likelihood identifies only P(y = 1): the
  zero-inflation probability and the Poisson rate trade off along a ridge, so the treatment coefficient on the rate is
  arbitrary. `InferenceCountZeroInflatedPoisson` (`~1`) still returns a finite estimate with no warning, and its
  randomization CI is not centred on it. `InferenceCountHurdlePoisson` already refuses the same data: NA with
  `edi_hurdle_count_mle_not_finite_warning` (v1.0.6-TODO-140, "every positive count is 1").
- **Options:** (a) refuse: ZIP (and ZINB, which has the same ridge) returns NA with a classed warning and a recorded
  reason when no positive count exceeds 1 (overall, or within an arm), matching the hurdle rule; results change only
  where the estimate was arbitrary (NEWS under "Changes that alter results"); (b) keep the estimate and refuse only the
  randomization CI there; (c) leave it, and exclude 0/1-only count data from the harness's count grid instead.
- **Evidence (agent, 2026-12-07; dev-1.0.6 tree, `load_all(compile = FALSE)`; abalone as the harness builds it,
  DesignFixedBernoulli, `~1`, 12 seeds, r = 99):** ZIP estimates -0.75 to 0.53, no warning; in 3 of 12 seeds the
  estimate lies above the CI's upper bound (about 0.41), and the lower bound wanders from -0.40 to about -13. Hurdle
  Poisson: NA with the classed warning in all 12.
- **Recommendation (agent):** (a): an unidentified coefficient should not be reported as an estimate, and the hurdle
  classes already set the precedent.
- **Raised:** 2026-12-07, by the agent working v1.0.7-TODO-233.

<a id="DECISION-v1.0.7-TODO-232"></a>
### DECISION-v1.0.7-TODO-232: KK CLMM Bayesian bootstrap is too slow (Cauchit / Cloglog time out): add weights to the native CLMM kernel, or refuse it for these links?

- **TODO:** [v1.0.7-TODO-232](release_v1_0_7.md#todo-232): **Ordinal KK CLMM: Bayesian-bootstrap rows mostly time out or are
  missing; silent NA estimates on Cauchit.** (The silent-NA half is fixed; this is the bootstrap half.)
- **Context:** the unweighted KK CLMM fit runs in the native kernel (`fast_ordinal_clmm_cpp`), which takes no row
  weights, so each Bayesian-bootstrap replicate refits through `weighted_ordinal_random_intercept_fit()` (the
  `ordinal` package's CLMM in R, 20-point adaptive quadrature). Measured (agent, 2026-12-07; dev-1.0.6 tree, n = 100,
  2 covariates, BinaryMatch, B = 49): Cauchit 0.46 s per replicate (B = 501 about 229 s) and its replicates come back
  non-finite, so the p-value is NA (with `edi_bootstrap_nonfinite_na_warning`); Cloglog 0.15 s (about 74 s); logit 0.09 s
  (about 47 s). The release grid (n = 148, up to 24 columns, 120 s per call) times out on Cauchit and often on Cloglog.
- **Options:** (a) add row weights to `fast_ordinal_clmm_cpp` (C++; the likelihood is a weighted sum, so the change is
  local) and use it for the weighted refits, keeping `ordinal` as the fallback; (b) refuse the Bayesian bootstrap (and
  other weighted refits) for the Cauchit and Cloglog links with a classed warning naming the alternatives (the
  nonparametric bootstrap, randomization); (c) (b) now and (a) later; (d) use fewer quadrature nodes in the weighted
  refits (faster, but a different likelihood from the point estimate's).
- **Evidence:** the timings above; the Cauchit replicates' non-finite results.
- **Recommendation (agent):** (c): refuse now so the grid gets clean rows, then add native weights.
- **Raised:** 2026-12-07, by the agent working v1.0.7-TODO-232.

<a id="DECISION-v1.0.7-TODO-229"></a>
### DECISION-v1.0.7-TODO-229: KK21 replay pairs are now explained: revisit DECISION-v1.1.0-TODO-300e (score randomization refused on KK21 replay designs)?

- **TODO:** [v1.0.7-TODO-229](release_v1_0_7.md#todo-229): **KK21 exact-replay draws do not reproduce the observed
  pairs, though at no effect they should.**
- **Context:** [DECISION-v1.1.0-TODO-300e](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-300e) (2026-12-06) refuses the
  score randomization statistic on `DesignSeqOneByOneKK21` and `KK21stepwise` replay designs for every class. It was
  first ruled "allow KK21", then revised to refuse on the evidence that KK21 replays reproduced the observed pairs in
  only 15-55% of draws ("15-55% is too low"), with the cause recorded as not yet explained. v1.0.7-TODO-229 explains
  it: each replay redraws the bootstrapped matching cutoff (`num_boot` random pairs); the pairs never depend on the
  assignment. With the cutoff made deterministic, every replay at delta = 0 reproduced the observed pairs, though its
  assignments differed (20/20 on 3 seeds and both response timings). So for KK21 the low reproduction rate is the
  design's own randomization, not an approximation. KK21stepwise is different: its weights regress on w, so its
  pairs do depend on the assignment.
- **Options:** (a) keep 300e as ruled (refuse on both replay designs); (b) revisit for KK21 only: allow pair-free
  classes (score residuals that read y and X only, e.g. `InferenceContinOLS`) on KK21 replay designs, where
  `T(w) = sum w_i r_i` is a fixed function of w and the replay test is exact; keep refusing pair-reading classes and
  KK21stepwise (300e's option (b), restricted to KK21); (c) revisit with 300e's option (c) for KK21 (refit the null per
  distinct pairing).
- **Evidence:** `testthat_bulk/test-kk21-replay-pairs-depend-only-on-responses-and-cutoff.R` (67 pass); the
  deterministic-cutoff probe above. No code changed for 300e.
- **Recommendation (agent):** (b): the reason for the revision no longer holds for KK21.
- **Raised:** 2026-12-07, by the agent working v1.0.7-TODO-229.

<a id="DECISION-v1.0.7-TODO-219"></a>
### DECISION-v1.0.7-TODO-219: Calibration study: should low-yield cells (results finite in under half the replicates) fail the gate, and at what floor?

- **TODO:** [v1.0.7-TODO-219](release_v1_0_7.md#todo-219): **The calibration gate does not track yield: cells whose p-value
  or CI is NA in every replicate are silently untested, and the roster plans procedures some classes never support.**
- **Context:** the gate tests a cell only on its finite results (at least 30), so a cell whose p-values or CIs are mostly NA
  drops out unseen. v1.0.7-TODO-219 (2026-12-02, agent, uncommitted) stopped planning the tasks classes declare never
  estimable and added a low-yield report: a cell with at least 30 replicates whose finite p-value share, or (null cells of a
  procedure with a CI) finite CI share, is below 0.5 is listed in `low_yield_summary.csv`, the summary's "Low yield"
  section and the README's `low-yield.md`. It is reported only; `analyze_calibration_study.R --gate-yield` also counts
  these cells in `gate_failures.txt` (the number the workflow's Gate verdict fails on), and `--min-yield` sets the floor.
  The workflow passes neither flag today.
- **Options:**
  (a) Report only (current default). The campaign's verdict is unchanged; low yield is visible on its own README page and
  in the summary line, but a class that silently stops producing results does not turn the campaign red.
  (b) Gate at 0.5: add `--gate-yield` to the workflow's analyze step. A low-yield cell fails like a size / coverage
  failure. Needs a way to exempt the by-design low-yield cells first (a yield exemption list, not built yet, or roster
  skips), or the campaign is red for known reasons: e.g. KMDiff's small-arm Wald and LogBinomial's boundary NAs.
  (c) Gate with a lower floor (e.g. 0.2, `--min-yield 0.2 --gate-yield`), so only near-total loss fails, and report the
  0.2-0.5 band.
  (d) Gate only cells that fall from adequate yield in the previous campaign (a regression check). Needs a comparison
  against the previous campaign's statistics; not built.
- **Evidence:** re-analysis of campaign 2026-11-15-e36c7710 with the new code: 1,499 low-yield cells at floor 0.5, of which
  1,254 belong to tasks the new roster no longer plans. The remaining 245 would fail under (b): LogBinomial Wald `~.` 101
  (NA at boundary MLEs by design, v1.0.7-TODO-7), BetaRegr rand `~1` 62 (fixed since that campaign's pin), KMDiff Wald 44
  (small treated arm, by design since v1.0.6-TODO-225), KKCondAdjCat 26 (bug, v1.0.7-TODO-220), CMH Wald 6 (design no
  longer planned), KKCondLogitGLMMOneLik 6 (v1.0.7-TODO-21). Size / coverage gate unchanged (177 failing cells before and
  after, same accepted file).
- **Recommendation (agent):** (a) for the next campaign, then (b) once that campaign's low-yield list contains only cells
  with an open TODO or a documented by-design reason (each then needs an exemption or a roster skip).
- **Raised:** 2026-12-02, by the agent implementing v1.0.7-TODO-219.

<a id="DECISION-v1.0.7-TODO-218"></a>
### DECISION-v1.0.7-TODO-218: Wilcox (Hodges-Lehmann) on count / ordinal responses: how should the calibration study treat its lattice-valued truth?

- **TODO:** [v1.0.7-TODO-218](release_v1_0_7.md#todo-218): **`InferenceAllSimpleWilcox` on discrete responses: the Wald CI
  often excludes its own Hodges-Lehmann estimate, and the study's truth is a lattice value, so 474 non-null coverage cells
  fail.**
- **Context:** the CI bug (part (a): 62.5% of ordinal CIs exclude the estimate, 2.5% inverted) is a package fix either
  way. Part (b) is a choice: on count / ordinal data the HL shift is an integer-valued step function, so the n = 20000
  "truth" is exactly 0 or 1 while finite-n estimates average 0.12-1.43. Even a correct CI is then held to a degenerate
  target, and the study cannot say whether the class is calibrated away from the null.
- **Options:**
  (a) Stop gating non-null coverage of `InferenceAllSimpleWilcox` on count and ordinal responses (keep the null cells,
  which pass); report the cells only. Simplest; the HL estimand on lattice data is left untested.
  (b) Give the study a smooth target for discrete y: e.g. the HL shift of the jittered / mid-rank-interpolated outcome,
  computed in `calibrate_study_truths.R`, and make the class report the matching interpolated estimate. Changes the
  class's estimate on tied data (a documented default change).
  (c) Keep the lattice truth, fix only the CI, and accept whatever coverage results as a documented property of HL on
  tied data (rows keep citing v1.0.7-TODO-218 with an "inherent" reason).
- **Evidence:** campaign 2026-11-15-e36c7710 `nonnull_bias_summary.csv` (truth 0 / 1, mean estimates above); local check
  2026-12-01 in the TODO (ordinal, Fixed:Bernoulli n = 200 power80, 40 reps: estimate 0 in 37, coverage 0.375).
  After the part (a) CI fix (2026-12-02, agent, uncommitted), the same cell gives coverage 1.00 of the truth 0, with
  30% of the 80 intervals degenerate `[0, 0]`: on lattice data the fixed interval over-covers a lattice truth rather
  than under-covering it, so option (c) would now pass this cell for a reason that says little about the class.
- **Recommendation (agent):** fix the CI first, then (a) unless the owner wants the interpolated estimator for its own
  sake; (c) would accept coverage that says nothing about the class.
- **Raised:** 2026-12-01, by the agent triaging campaign 2026-11-15-e36c7710.

<a id="DECISION-v1.0.7-TODO-159"></a>
### DECISION-v1.0.7-TODO-253: Scope of the native QR tolerance change

The common R path now checks rank on a centred and scaled copy. The native inference selector
still uses the machine-precision cutoff plus an R prune to enforce the inference tolerance.
The two design-side selectors use their own tolerances and selection orders. Modifying them could
change designs and regenerated randomization assignments on near-collinear inputs.

- **A. Change the inference selector first.** Add an explicit relative residual tolerance,
  preserving the required/design order, then remove the R prune after validating old and new
  rank-deficient fixtures. Keep the design-side rank policies for independent benchmarking.
- **B. Standardize the design-side selectors at the same time.** Baseline the affected design and
  permutation matrices and confirm which changed assignments are intended.

Recommendation: A. The inference and design-side changes have different compatibility consequences.

### DECISION-v1.0.7-TODO-244: Standard errors for KK mixed models

Count uses the larger finite model and delete-pair jackknife SE for Wald inference. If only the
model or jackknife SE is usable, count uses that SE when it has a finite treatment estimate.
Ordinal uses model information and exposes a separate jackknife Wald procedure. Its native path
can discard the estimate when the variance is unavailable.

On eight n = 50 null fixtures per outcome, jackknife SE was larger for 3 count and 7 ordinal fits.
The largest increases were 20.2% and 14.0%, respectively. These are SE comparisons; size and
coverage need their own study. Applying the rule to ordinal Wald also adds one refit per pair.

- **A. Keep the current defaults.** Continue documenting each Wald target, including the
  separate ordinal jackknife.
- **B. Use the count rule for both.** A valid point estimate plus either positive finite SE suffices.
  If neither SE is usable, retain a valid point estimate and report Wald as unavailable.
  A failed or separated point fit would still be refused.

Recommendation: A for v1.0.7. Qualify option B on a matched-design calibration before changing the
ordinal result and runtime.

### DECISION-v1.0.7-TODO-177: Larger groups in the mixed-model kernels

The R and Python kernels accept arbitrary group IDs. Comparisons for groups of 3–6 give the expected
likelihood at moderate random-effect SD. With the colon groups of six, 80 fixed nodes understate the
negative log-likelihood by 8.207 at the EDI fit, which makes an inferior parameter vector look better
than the adaptive reference. Poisson also needs substantially more than its default fixed node count
on some ordinary fits. The group layout and accumulation survive row reordering.

- **A. Preserve larger-group support.** Use adaptive quadrature on groups larger than two rows, and
  validate objective, score and Hessian against independent integration. Existing package and direct
  kernel callers retain the same input domain. This changes fit results and needs native verification.
- **B. Restrict the affected kernels to singleton/pair inputs.** Reject unsupported cluster sizes
  explicitly, and update the R and Python contract and existing tests that use larger groups.

Recommendation: A. The reference checks show that the likelihoods are well defined and can be
evaluated for these inputs, which the existing tests exercise. Keep the pair/singleton path and its
existing cost while qualifying the adaptive path.

### DECISION-v1.0.7-TODO-159: Weibull `~1` model-based tests oversized from omitted covariates: accept the rows as inherent, or add robust tests?

- **TODO:** [v1.0.7-TODO-159](release_v1_0_7.md#todo-159): **`InferenceSurvivalWeibullRegr`: Wald / LR / gradient oversized at n = 1000 with `~1`, and score oversized at every n.**
- **Context:** unlike v1.0.7-TODO-23 / -169, the study's survival data ARE the class's model (Weibull AFT in the five
  covariates, `cal_gen_y()`), so `CAL_DGP_BY_CLASS` is not the lever: `~.` is nominal. The excess comes from `~1`
  itself: dropping prognostic covariates turns the times into a Weibull mixture (fitted shape 1.12 vs 1.5), and the
  Weibull AFT, not being a canonical GLM, then has a model-based variance for beta_T that is too small even under the
  sharp null with randomized treatment. The class matches `survival::survreg` rejection for rejection. Precedents:
  HurdlePoisson `~1` got robust tests by default ([DECISION-v1.1.0-TODO-174](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-174));
  Weibull-frailty `~1` on matched designs was ruled inherent ([DECISION-v1.1.0-TODO-184](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-184)).
- **Options:**
  (a) Rule the `~1` cells inherent misspecification: the confirmed `~1` rows go into `calibration_study_accepted.csv`
  citing v1.0.7-TODO-159, with a "Covariates omitted" paragraph in the class roxygen. No result changes.
  (b) Add robust likelihood tests to `InferenceSurvivalWeibullRegr` through the v1.1.0-TODO-174 machinery
  (`score_contributions` in `get_likelihood_test_spec()` plus `supports_robust_likelihood_tests()`; the
  right-censored per-subject scores are closed form, interval-censored ones need the general kernel) and a sandwich
  Wald SE. Opt-in leaves the default rows failing (then also (a)); as the default it changes results for every
  Weibull user, `~.` included (robust 0.045-0.068 there, no worse than model-based).
  (c) Both: (a) now, (b) as a v1.1.0 item covering the Weibull family (WeibullRegr and the frailty classes).
- **Evidence (2026-11-27, agent; table in the TODO):** FixedBernoulli n = 1000 `~1`, all four tests 0.088 (campaign
  seeds, 400 reps) / 0.074 (fresh seeds, 500 reps); hand-coded sandwich score 0.065 / 0.056, `survreg(robust = TRUE)`
  Wald 0.060 / 0.050. `~.`: 0.045 / 0.062. Rerandomization@0.2 n = 1000 `~1`: 0.047-0.050 (balance masks it).
- **Recommendation (agent):** (c). The `~1` excess is the model, not the code, and a 0.07-0.09 size is within what
  DECISION-v1.1.0-TODO-184 accepted; robust tests are worth having but are a feature, not a 1.0.7 fix.
- **Raised:** 2026-11-27, by the agent investigating v1.0.7-TODO-159 / -160 / -161.
- **Update 2026-12-04 (owner ruling elsewhere):** the default half is decided by
  [DECISION-v1.1.0-TODO-294d](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-294d): robust by default wherever the
  class can compute it. For the Weibull family that means (1) the default Wald SE becomes the tier-3 robust SE
  (HC1; DECISION-v1.1.0-TODO-294 / -299f, built by the HC plan's TODO-5 and TODO-20), and (2) `edi_asymp(variance =
  "auto")` becomes `"robust"` once the Weibull per-unit scores exist and the robust tests pass the n = 50 check (HC
  plan TODO-25). What is left here is the v1.0.7 interim: accept the confirmed `~1` rows citing v1.0.7-TODO-159
  until the v1.1.0 robust defaults land, then prune them (option (c)'s first half), or leave them failing until then.
  **Recommendation (Claude, 2026-12-04):** accept them as interim, with that pruning condition in the reason text.

<a id="DECISION-v1.0.7-TODO-148c"></a>
### DECISION-v1.0.7-TODO-148c: Confirm the two test expectations changed with the ordinal L-BFGS tolerance

- **TODO:** [v1.0.7-TODO-148](release_v1_0_7.md#todo-148): **Cumulative-link R6 classes stop short of the MLE, and the PPO
  breakdown benchmark refits and overwrites the cache.**
- **Context:** `ordinal_fit_scaled()` now runs L-BFGS at `tol = 1e-14` (DECISION-v1.0.7-TODO-148a), and two existing
  tests failed; the agent changed them:
  (1) `testthat_bulk/test-ordinal-classes-treatment-estimates-match-polr-and-share-a-sign-convention-reference.R` compared
  the classes (default formula, which keeps covariate `x`) with `MASS::polr(y ~ w)`; it now uses `polr(y ~ w + x)`.
  (2) `testthat_bulk/test-ordinal-adjcat-contratio-uncentred-covariates-reference.R` "well-scaled data are passed through
  bit-identically" now compares with the kernel called at the ordinal tolerance (`ORDINAL_LBFGS_TOL`,
  `ORDINAL_LBFGS_MAXIT`) instead of its default one. (A third change, to the continuation-ratio multistart mock, was
  needed only for the Newton polish and was reverted with it.)
- **Options:** (a) keep both changes; (b) revert some and change the code instead (e.g. exempt pass-through fits from
  the tight tolerance, which keeps (2) as it was but leaves those fits short of the MLE).
- **Evidence:** (1) on the test's fixture the MLE of the model the class fits is `clm(y ~ w + x)` = 0.8265462;
  `polr(y ~ w)` is 0.8315814; the old EDI value 0.8266124 was within the test's 5e-3 tolerance of the wrong reference
  by chance. (2) test mechanics, not results. Both pass with the changes.
- **Recommendation (agent):** (a).
- **Raised:** 2026-12-07, by the agent implementing v1.0.7-TODO-148.

<a id="DECISION-v1.0.7-TODO-64b"></a>
### DECISION-v1.0.7-TODO-64b: Real Newcombe intervals for the KK risk difference: which combination method, and does DECISION-v1.0.7-TODO-22 wait for it?

- **TODO:** [v1.1.0-TODO-303](release_v1_1_0.md#todo-303): **The KK "Newcombe" risk-difference class uses Wald variances.**
- **Context:** the TODO was v1.0.7-TODO-64 until 2026-12-04. [DECISION-v1.0.7-TODO-64](COMPLETED_DECISIONS.md#DECISION-v1.0.7-TODO-64) (2026-12-04) ruled to implement
  real Newcombe intervals and keep the name. Plan:
  [`kk_newcombe_risk_diff_intervals.md`](../new_feature_plans/v1_1_0/kk_newcombe_risk_diff_intervals.md). Paired
  Method 10 (pairs) and independent Method 10 (reservoir) each give an asymmetric interval, and there is no standard
  inverse-variance combination of the two.
- **Release:** ruled 2026-12-04 (owner): v1.1.0, recorded with [DECISION-v1.0.7-TODO-64](COMPLETED_DECISIONS.md#DECISION-v1.0.7-TODO-64).
- **Choice 2, combination.** (a) Symmetric variance backed out of each interval's half-width, then today's Wald IVWC
  (simplest; loses the asymmetry). (b) MOVER (Zou and Donner 2008) with weights from those backed-out variances, and
  a p-value from inverting the interval (keeps the asymmetry; closed form; the same device Newcombe's independent
  Method 10 uses). (c) Invert a stratified score test over the two parts (principled, consistent test and CI, but not
  Newcombe and more work). (d) MOVER with weights by part size (no weight noise; less efficient).
- **Choice 3.** Should [DECISION-v1.0.7-TODO-22](#DECISION-v1.0.7-TODO-22) (n = 50 Wald oversize; Agresti-Caffo vs
  accept) wait for this plan's calibration step, which may supersede it?
- **Recommendation (Claude):** Choice 2 (b), with (a) and (d) as
  comparison rows in the calibration step and (c) as the fallback; Choice 3 yes.
- **Raised:** 2026-12-04, by Claude, writing the plan at the owner's request.

<a id="DECISION-v1.0.7-TODO-55"></a>
### DECISION-v1.0.7-TODO-55: `betareg` calls: how to start, and what the fallbacks return

- **TODO:** [v1.0.7-TODO-55](release_v1_0_7.md#todo-55): **Every `betareg` call in EDI fails, so the beta fits silently
  fall back to OLS on logit(y).**
- **Context:** the TODO offered "drop `start`, or pass a complete start". The agent dropped `start` at all three
  call sites (`betareg` then uses its own default start). It also found that the two `helper_glm_fit.R` fallbacks
  returned `b = coef(fit)`, which includes `(phi)`, so `b` had one entry more than `ncol(X)`; `b` is now the mean
  coefficients only (`phi` was already returned separately). The existing test
  `test-fast-beta-regression-cpp-fallback-chain-reference.R` was changed to expect that.
- **Options:** (a) keep as built; (b) pass a complete start (mean coefficients from the logit-OLS fit, then `phi`) so
  the EDI start value `start_phi` still has an effect in the fallback; (c) keep `(phi)` in `b` as before (the old
  test asserted it, but the path never ran, because every call failed).
- **Evidence:** on betareg 3.2.6 a bare `start = list(phi = 10)` stops with "initial value in 'vmmin' is not finite";
  without `start` the fits match a direct `betareg` call (new test, 10 pass). `DESCRIPTION` requires betareg >= 3.2-6.
  The `start_phi` argument of `fast_beta_regression()` / `fast_beta_regression_with_var()` now reaches the C++ fit only,
  not the fallback.
- **Recommendation (agent):** (a).
- **Raised:** 2026-12-07, by the agent fixing v1.0.7-TODO-55.

<a id="DECISION-v1.0.7-TODO-41"></a>
### DECISION-v1.0.7-TODO-41: Option matrix: three strong-effect cells fail for fixture reasons, not wrong output: change the fixture, skip the check on separated fits, or accept?

- **TODO:** [v1.0.7-TODO-41](release_v1_0_7.md#todo-41): **Option-matrix (data-shape) tests.** Its last step before the
  nightly matrix step can gate is triaging four `strong_effect_detected` cells (a finite p-value not below 0.05 on the
  "strong" fixture).
- **Context (triage 2026-12-07, current tree, `load_all(compile = FALSE)`):** one cell is a defect, filed as
  v1.0.7-TODO-258 and listed as a known issue (`InferenceCountKKCondPoissonOneLik`, KK21, randomization: diverged
  draw fits). The other three give a correct answer for their data:
  (1) `InferenceIncidLogRegr`, `fixed_blocking` incidence, default (Wald) p = 0.998: the fixture is quasi-completely
  separated (20 of 40 fitted probabilities 0 or 1, estimate 30.7; the class warns that Wald is not meaningful).
  Randomization p = 0.002 and bootstrap p = 0.004 on the same data. Hauck-Donner.
  (2) `InferenceOrdinalPropOddsRegr`, `fixed_blocked_cluster` ordinal, randomization p = 0.31 (r = 101) / 0.19
  (r = 999): the observed fit is separated (estimate 34.5), so the statistic diverges.
  (3) `InferenceContinLin`, `fixed_cluster` continuous, randomization p = 0.078 / 0.056: the estimate is right (3.01,
  true 3), but the design has only 10 clusters (5 treated, 252 assignments, smallest p about 0.01) and the exact
  cluster test is underpowered.
- **Options:** (a) change the fixture: a "strong" effect that does not separate (e.g. incidence 0.8 / 0.2 instead of
  0.9 / 0.1, ordinal shift 2 instead of 3) and more clusters for the cluster designs (e.g. 16); results of every
  strong cell move; (b) skip `strong_effect_detected` when the fit warned about separation (cells 1-2), and allowlist
  cell 3 as a power limit; (c) accept all three with known-issue rows (each needs an open TODO under the
  calibration-acceptance rule, so a new "accepted limitation" TODO or this decision); (d) a mix, e.g. (a) for the
  separation cells and (c) for the cluster cell.
- **Evidence:** the per-cell numbers above; `run_public_argument_data_shape_matrix.R` reruns of the four cells (all
  reproduce); KK21 cell draws in v1.0.7-TODO-258.
- **Recommendation (agent):** (a): the check exists to catch real power loss, which these cells do not show; a
  fixture that separates or has 10 clusters makes the check fail for the wrong reason.
- **Raised:** 2026-12-07, by the agent triaging v1.0.7-TODO-41.

<a id="DECISION-v1.0.7-TODO-40b"></a>
### DECISION-v1.0.7-TODO-40b: Which Python result keys should be standardized?

- **TODO:** [v1.0.7-TODO-40](release_v1_0_7.md#todo-40).
- **Context:** `b` and `coefficients` can name the same coefficient vector. `XtWX`, `fisher_information` and
  `vcov` can describe different quantities. In particular OLS returns the raw crossproduct and a separate residual-
  variance estimate, while Cox returns a covariance matrix and can also return information.
- **Options:** (a) Adopt `coefficients` and `covariance` where those quantities are present. Use `information` only for
  genuine information matrices and retain a distinct `design_crossproduct` for an unscaled normal-equation matrix.
  Preserve component-specific vectors and other diagnostics. (b) Standardize coefficient naming only and continue
  to document each kernel's matrix keys.
- **Recommendation:** (a), with per-kernel mapping tests that assert numeric identity and keep coefficient dimensions,
  information and covariance distinct. Legacy key access lasts through the transition release.
- **Raised:** 2026-12-03, during the Python public API inventory.

<a id="DECISION-v1.0.7-TODO-40a"></a>
### DECISION-v1.0.7-TODO-40a: How should Python callers opt into zero-based indices?

- **TODO:** [v1.0.7-TODO-40](release_v1_0_7.md#todo-40).
- **Evidence:** 40 of the 64 public stub functions have a positional index currently interpreted as one-based.
  This includes 39 signatures with `fixed_idx`, four with `j`, and one with `j_treat`, with overlap. Five GLMM
  functions already take zero-based `j_T`. The Clayton kernel also takes zero-based `pair_idx` and `singleton_rows`.
  An input such as `fixed_idx=[1]` is valid in both bases and names different parameters, so callers must identify
  the base explicitly during the transition.
- **Options:** (a) Add one keyword-only opt-in to the new schema on affected public functions, keep legacy calls valid
  with deprecation warnings for one release, and switch the default at the next minor release. (b) Expose the new
  conventions through a separately named Python namespace and deprecate calls through the legacy namespace before
  replacing it at the minor release.
- **Recommendation:** (a), with the conversion at Python's public binding boundary before validation and variance
  post-processing. Leave existing zero-based arguments in their current units. Keep legacy positional index meanings
  during the warning release. Confirm the minor version before switching defaults.
- **Raised:** 2026-12-03, during the Python public API inventory.

<a id="DECISION-v1.0.7-TODO-32"></a>
### DECISION-v1.0.7-TODO-32: How should the KK mixed-model Bayesian bootstrap apply pair weights?

- **TODO:** [v1.0.7-TODO-32](release_v1_0_7.md#todo-32).
- **Context:** Applying the same weight to both observations in a pair inside the random-effect integral generally
  gives a different objective from applying that weight to the pair's integrated log-likelihood.
- **Options:**
  - (a) Keep observation weights inside the integral and document that objective.
  - (b) Weight each pair's integrated log-likelihood. Add group weights to the native GLMM and ordinal GLMM
    objectives, switch the affected callers, and compare interval coverage and refit time with `ordinal::clmm`.
    This can change Bayesian-bootstrap results.
- **Evidence:** In 200 paired ordinal-logit draws at each sample size, 195 fits at n = 50 and 199 at n = 200
  were usable under both objectives. Switching to group weighting changed the treatment coefficient by a median
  absolute 0.179 at n = 50 and 0.056 at n = 200. The investigation measured differences between objectives,
  with interval coverage still to be checked if the backend changes.
- **Raised:** 2026-12-03, during the TODO-32 investigation.

<a id="DECISION-v1.0.7-TODO-22"></a>
### DECISION-v1.0.7-TODO-22: KK risk-difference IVWC Wald test oversized at n = 50 (all KK designs): adjust the component variances, or accept the rows?

- **TODO:** [v1.0.7-TODO-22](release_v1_0_7.md#todo-22): **`InferenceIncidKKNewcombeRiskDiff`: Wald size 0.159,
  coverage 0.841 at n = 50 on `DesignSeqOneByOneKK21stepwise`.**
- **Context:** not a bug and not specific to KK21stepwise. At n = 50 every KK design leaves a reservoir of about 10
  subjects (~5 per arm; mean 11.9 on KK14, 9.9 on KK21, 10.2 on KK21stepwise). The reservoir component's plug-in
  binomial variance pT(1-pT)/nRT + pC(1-pC)/nRC is biased low (factor (n-1)/n) and correlated with the estimate, so
  that component alone rejects 16-22% of the time under the null; inverse-variance weighting with the estimated
  variances then hands it extra weight exactly when its variance is underestimated, and V1 V2 / (V1 + V2) ignores the
  weights' noise. The combined SE is about 20% too small (mean SE 0.126 vs SD of the estimate 0.149-0.159). The
  matched component alone is close to nominal (0.055-0.088). KK21 and KK21stepwise are hit slightly harder than KK14
  only because their reservoirs are smaller. The method choice overlaps v1.1.0-TODO-303 (was v1.0.7-TODO-64) (implement real Newcombe
  intervals for the components, or rename the class).
- **Options:**
  (a) Agresti-Caffo-type adjustment in `shared_combined()` / `compute_weighted_estimate_ivwc()`: reservoir
  (y+1)/(n+2) per arm, matched (d+0.5)/(m+1) per discordant cell, Wald variances at the adjusted proportions. Size
  0.040-0.058 at n = 50; changes the point estimate slightly (shrinks toward 0) and every Wald / bootstrap result of
  this class, so NEWS and a recalibration are needed. Coverage under alternatives not yet checked.
  (b) Weights and SE from null-type variances (McNemar (p10 + p01)/m, pooled-p reservoir variance): size
  0.035-0.048, point estimate unchanged when weights are equal, but the CI is then a null-variance Wald interval, less
  natural away from 0.
  (c) Unbiased (n-1) variances only: size 0.083-0.093, still above the 0.10/0.05 band edge on some designs; not
  enough on its own.
  (d) Implement the real Newcombe components (v1.1.0-TODO-303): fixes the name too, but there is no closed-form IVWC
  of two Wilson intervals; needs a design choice (e.g. MOVER-style combination) and its own calibration.
  (e) Accept the n = 50 Wald rows on all three KK designs citing v1.0.7-TODO-22 (KK14 and KK21 rows would need
  adding) and document the small-reservoir behavior in the roxygen.
- **Evidence (2026-11-27, 400 replicates per design, campaign seeds `cal_study_seed("incidence", 50, 1:400)`, null,
  `~1`, `load_all(compile = FALSE)`; scripts in the agent's scratchpad `repro.R`, `alt.R`):** current Wald size KK14
  0.105, KK21 0.1225, KK21stepwise 0.1225 (MCSE ~0.016); reservoir-only 0.163 / 0.223 / 0.183; matched-only 0.088 /
  0.063 / 0.055; option (a) 0.058 / 0.040 / 0.040; (b) 0.048 / 0.035 / 0.038; (c) 0.093 / 0.088 / 0.083. The
  campaign's 0.159 on KK21stepwise is higher than this reproduction's 0.1225 (installed vs checkout EDI, or confirm
  seeds); the campaign not flagging KK21 / KK14 at n = 50 looks like sampling near the cap, not a design difference.
  n = 200 (150 replicates, MCSE ~0.018): current Wald size 0.047 / 0.067 / 0.067 with ~93 pairs and ~14 reservoir
  subjects, so the excess is a small-reservoir, small-n effect that fades once the matched part dominates.
- **Recommendation (agent):** (a), decided together with v1.1.0-TODO-303 (it is a standard small-sample correction,
  keeps the Wald/IVWC structure and moves size into 0.04-0.06); (e) if the owner wants no method change before
  v1.1.0-TODO-303 is settled.
- **Raised:** 2026-11-27, by the agent investigating v1.0.7-TODO-22.

<a id="DECISION-v1.0.7-TODO-21"></a>
### DECISION-v1.0.7-TODO-21: Calibration fixes confirmed on fresh seeds by targeted runs (v1.0.7-TODO-21 / 23 / 169 / 220): prune v1.0.7-TODO-21's 4 accepted rows and tick the TODOs now, or wait for the next campaign?

- **TODO:** [v1.0.7-TODO-21](release_v1_0_7.md#todo-21): **`InferenceIncidKKCondLogitGLMMOneLik`: likelihood-ratio and
  score tests oversized at n = 50 on matched designs** (bug fixed 2026-11-27). Also covers
  [v1.0.7-TODO-23](release_v1_0_7.md#todo-23) (log-binomial given log-link data),
  [v1.0.7-TODO-169](release_v1_0_7.md#todo-169) (cauchit classes given latent-Cauchy data) and
  [v1.0.7-TODO-220](release_v1_0_7.md#todo-220) (KKCondAdjCat `~1` fix), each of which points here.
- **Context:** all four fixes landed after campaign 2026-11-15-e36c7710 and each TODO waits for the next campaign to
  confirm its cells. v1.0.7-TODO-21's "Still open" keeps its 4 accepted rows (`calibration_study_accepted.csv`,
  LR on FixedBinaryMatch / KK21 / KK21stepwise and score on FixedBinaryMatch, n = 50 `~.`, levels 0.225-0.36) until a
  campaign confirms. No accepted row cites v1.0.7-TODO-23, -169 or -220. Accepted rows that stay hide a regression: a
  0.36 level would let the score test fail at 0.30 unseen.
- **Evidence (2026-12-02, agent):** targeted runs of `run_calibration_study.R` on the working tree
  (`load_all(compile = FALSE)`), null, independent seeds (reps 6001:8000, never drawn by the campaign or the earlier
  checks), 2,000 replicates per cell (500-1,000 for KKCondAdjCat), levels from `analyze_calibration_study.R`. Tables in
  each TODO's 2026-12-02 status.
  - v1.0.7-TODO-21: the 4 accepted cells measure 0.031-0.089 (MCSE <= 0.007) against the 0.10 cap, p >= 0.59; coverage
    0.94-0.98. Not covered: KK21stepwise `~.` gradient 0.114 (p = 0.052).
  - v1.0.7-TODO-23: FixedBlocking@0.2, SeqOneByOneBernoulli, SeqOneByOneiBCRD@0.2 at n = 1000: all four tests 0.047-0.055
    against 0.0525, p >= 0.32. Two of the campaign's four flagged n = 1000 designs, and n = 200, not run.
  - v1.0.7-TODO-169: n = 200 / 1000 cauchit cells (FixediBCRD@0.2, RandomBlockSize@0.2 at n = 1000, FixedBinaryMatch
    at n = 200; KKCLMMCauchit Wald on BinaryMatch n = 200) all pass (worst 0.0675 vs 0.0625, p = 0.19). n = 50
    FixedGreedy@0.2 `~.` LR / gradient 0.113 / 0.117 stay over the cap (p = 0.03 / 0.007): the small-sample case the
    TODO leaves to v1.1.0-TODO-181, with no accepted row yet.
  - v1.0.7-TODO-220: KK21 / BinaryMatch n = 50 and KK21 n = 200: `~1` finite in 82-100% (was 0%), Wald and rand pass
    (n = 50 Wald very conservative, <= 0.009). Side bug opened as v1.0.7-TODO-222.
- **Options:**
  (a) Prune v1.0.7-TODO-21's 4 accepted rows now and tick v1.0.7-TODO-21 / 23 / 169 / 220 on the targeted evidence.
  The next campaign then gates those cells at the schedule's levels; a regression fails visibly. Risk: designs not
  sampled here (e.g. LogBinomial FixedRerandomization@0.2 n = 1000, KKCondAdjCat on KK14) are confirmed only by that
  campaign, after the TODOs are closed.
  (b) Prune the 4 rows now (they can only hide failures; the fixed cells pass with a wide margin), but keep the four
  TODOs open until the next campaign confirms, as their Done-when texts say.
  (c) Change nothing until the next campaign (current plan). The 4 stale rows stay in force for that campaign, so it
  cannot show whether the LR / score cells regressed past 0.10 but below 0.225-0.36.
  Separately, for v1.0.7-TODO-169: add accepted rows for the n = 50 FixedGreedy@0.2 cauchit LR / gradient cells citing
  v1.1.0-TODO-181 (level = observed + 3 SE, about 0.135 / 0.14), or let the campaign flag them first.
- **Recommendation (agent):** (b): drop the 4 rows before the next campaign, keep the TODOs open for its confirmation,
  and let the campaign flag the n = 50 cauchit cells before adding v1.1.0-TODO-181 rows (sampled at one design only).
- **Raised:** 2026-12-02, by the agent running the targeted confirmations.

<a id="DECISION-v1.0.7-TODO-16"></a>
### DECISION-v1.0.7-TODO-16: Measured calibration next to the expected rate: which campaign n and formula a `run_all_inference()` row shows, and the help pages' summary form

- **TODO:** [v1.0.7-TODO-16](release_v1_0_7.md#todo-16): **Ship the measured size / coverage / bias from the latest
  complete campaign inside the package and surface it next to the expected rate.** Item 3 (display) was implemented
  2026-12-06 with the three judgment calls below, which the owner should confirm.
- **Context:** the shipped table (`R/EDI/inst/extdata/calibration_measured.csv.gz`, campaign `2026-11-15-e36c7710`,
  EDI commit e36c7710) has cells at n = 50, 200 and 1000 subjects, formulas `~1` and `~.`, per design key (class name,
  plus `@prob_T=0.2`). `run_all_inference()` now has `measured_*` columns after `n_eff`; each class's "Small-sample
  behaviour" help section has a measured table.
- **Choice 1: which campaign n a `run_all_inference()` row shows.**
  (a) *Implemented:* the largest campaign n at or below the design's number of subjects with a response (the smallest,
  50, when there are fewer). The campaign's n counts subjects, and the design key already carries the allocation and
  matching, so a 300-subject matched design maps to the n = 200 cell.
  (b) The largest campaign n at or below `n_eff` (pairs, smaller arm, events, ...), the rule
  `get_inference_procedure_validity()`'s `closest_n` uses since 2026-12-03. That compares pairs or arm sizes with a
  subject count: a 300-subject design with 150 pairs would map to n = 50.
  Consequence: today the two surfaces can mark different rows for the same object. **Recommendation (agent):** (a),
  and change `closest_n` in `edi_procedure_validity_measured()` to the subject count as well (a one-line change to
  `edi_procedure_validity_build()`, plus its test).
- **Choice 2: formula.** The campaign ran only `~1` and `~.`. *Implemented:* a task formula with no covariates (or a
  class that does not adjust) shows the `~1` cell; any formula with at least one covariate shows the `~.` cell, even a
  subset of the covariates. Alternative: `NA` unless the formula uses every covariate. **Recommendation (agent):** keep;
  `measured_campaign` and the help text say these are campaign cells, not this exact model.
- **Choice 3: help-page form and the print table.** *Implemented:* per procedure, the median and range over the
  campaign's design x formula x response-type cells of the null size and coverage at the smallest and largest campaign
  n (n = 50 and 1000), with campaign id, EDI commit and replicate counts, pointing to
  `get_inference_procedure_validity(design, class)$measured` for per-design cells with exact intervals. 88 Rd files,
  about 13 lines each. Rejected: per-design tables (33 designs x 2 formulas x 3 n per procedure: hundreds of rows per
  page). The printed (screen) table of `run_all_inference()` is unchanged; the measured values are columns of
  `$results` / `$get_results(wide = TRUE)`, as `regime` and `n_eff` are. Alternatives: add n = 200 to the help table; add
  a measured-size column to the printed table.
  **Recommendation (agent):** keep as implemented.
- **Raised:** 2026-12-06, by the agent implementing v1.0.7-TODO-16 item 3.

<a id="DECISION-v1.0.7-TODO-13"></a>
### DECISION-v1.0.7-TODO-13: ZIP / ZINB Wald and likelihood tests oversized at n = 50: accept as small-sample boundary behaviour, or refuse the tests on boundary fits?

- **TODO:** [v1.0.7-TODO-13](release_v1_0_7.md#todo-13): **`InferenceCountZeroInflatedNegBin` /
  `InferenceCountZeroInflatedPoisson`: likelihood and Wald tests oversized at n = 50.**
- **Context:** no numerical bug found. The excess sits in the fits whose MLE is on a boundary: the zero-inflation
  part is separated (an arm's fitted zero-inflation probability goes to 0, its coefficient to -Inf; EDI already reports
  the zero-part coefficients as NA with an `edi_zero_part_separation_warning`) or, for ZINB, theta is at its upper cap
  (log theta 9.21, the NB part collapsing to Poisson). On a checked separated ZIP fit EDI matches `pscl::zeroinfl`
  (count treatment -1.1617 vs -1.1613, SE 0.273 vs 0.275). The regularity the Wald / score / LR / gradient tests need
  fails there: the treated arm's zeros are all absorbed by the count part, the estimate is pulled away from 0 and its
  SE is too small. The share of such fits falls fast with n, so the cells pass by n = 200 except for two known effects
  (below). The robust likelihood-test variance does not help (ZIP robust score 0.004 on the same separated fit; ZINB
  has no robust option).
- **Evidence (2026-12-02, current tree, `load_all(compile = FALSE)`, the fast tier's own data and seeds:
  `count_zip` / `count_zinb` DGP, Fixed:Bernoulli, null, 1000 replicates per cell, alpha 0.05, MCSE ~0.007):**
  - Size at n = 50 / 100 / 200, worst of the four tests: ZINB `~.` prob_T 0.5: 0.140 / 0.082 / 0.071; ZINB `~.` 0.2:
    0.115 / 0.088 / 0.075; ZIP `~.` 0.2: 0.125 / 0.084 / 0.058; ZIP `~1` 0.2: 0.111 / 0.080 / 0.058.
  - Share of boundary fits (separated zero part; ZINB also theta at cap) at n = 50 / 100 / 200: ZINB `~.` 0.5: 0.35 +
    0.16 / 0.19 + 0.04 / 0.07 + 0.00; ZIP `~.` 0.2: 0.38 / 0.11 / 0.01.
  - n = 50, rejection rate (Wald / score / LR / gradient) by fit type, e.g. ZINB `~.` prob_T 0.5: interior (49%)
    0.099 / 0.105 / 0.068 / 0.051, theta at cap (16%) 0.136 / 0.136 / 0.130 / 0.142, separated (35%) 0.196 / 0.134 /
    0.213 / 0.091. ZIP `~.` 0.2: interior (62%) 0.096 / 0.046 / 0.039 / 0.036, separated (38%) 0.180 / 0.166 / 0.171 /
    0.174. ZIP `~1` 0.2: interior 0.082 / 0.049 / 0.049 / 0.047, separated (12%) 0.32-0.37.
  - The "suspicious" ZINB Wald `~.` prob_T 0.5 cell is 0.140 now (0.137 in the 2026-11-09 nightly): interior fits
    0.099 (mean SE 0.388 vs SD of the estimate 0.446), boundary fits 0.14-0.20; 0.072 at n = 100, 0.066 at n = 200.
  - Not boundary: (i) ZIP `~1` prob_T 0.5 LR / gradient 0.071 / 0.072 at n = 200 is the known `~1` omitted-covariate
    overdispersion (DECISION-v1.1.0-TODO-216, DECISION-v1.1.0-TODO-174b); (ii) ZINB score runs 0.056-0.075 at
    n = 200 in every cell, also in interior fits (0.071 / 0.072 `~.`), while its Wald / LR / gradient are 0.046-0.066:
    a mild ZINB-score excess worth its own look (information choice for theta), not a boundary effect.
- **Options:**
  - (a) Accept: the `v1.0.7 TODO-13` rows stay, their reason rewritten to "small-sample boundary fits (separated
    zero part / theta at cap), passes by n = 200"; add the "Small samples" roxygen note to both classes; move the item to
    v1.1.0's corrections track (penalized / Firth-type zero part, or bootstrap-calibrated tests), per the TODO's entry
    rule 3. No result changes.
  - (b) Refuse on boundary fits: return NA (with the existing separation warning's reason) for the Wald and
    likelihood tests when the zero part is separated or theta is at its cap, as InferenceIncidLogBinomial's Wald does
    at boundary MLEs (v1.0.7-TODO-7). Removes most of the excess from the gated cells, but at n = 50 30-50% of fits
    would give no test (a low-yield cell under v1.0.7-TODO-219), and it changes results users get today.
  - (c) Fix now: a penalized zero part (e.g. Firth or a weak normal prior on the zero-inflation coefficients) so the MLE
    always exists. A method change with its own calibration; too large for v1.0.7.
- **Recommendation (agent, 2026-12-02):** (a), with (c) as the v1.1.0 item, and a separate small v1.1.0 look at the
  ZINB score excess (evidence (ii)).
- **Raised:** 2026-12-02, by the agent investigating v1.0.7-TODO-13.

<a id="DECISION-v1.0.7-TODO-11b"></a>
### DECISION-v1.0.7-TODO-11b: Where should the R dataset download and build scripts live?

- **TODO:** [v1.0.7-TODO-11](release_v1_0_7.md#todo-11).
- **Options:** (a) Move the R scripts to `R/metadata/` and update their catalog paths. (b) Keep
  them beside the catalogs in root `metadata/` so the inputs and update scripts are colocated.
- **Raised:** In the layout plan, recorded here 2026-12-03.

<a id="DECISION-v1.0.7-TODO-11a"></a>
### DECISION-v1.0.7-TODO-11a: What should the extended R test directory be called?

- **TODO:** [v1.0.7-TODO-11](release_v1_0_7.md#todo-11).
- **Options:** (a) `R/dev_tests/`. (b) `R/extended_tests/`. (c) Keep `R/package_tests/`.
  The directory holds 1,706 tracked files at the December 3 checkout. Retaining the name
  keeps references to that directory valid during the metadata move.
- **Raised:** In the layout plan, recorded here 2026-12-03.

## v1.0.6

<a id="DECISION-v1.0.6-TODO-409a"></a>
### DECISION-v1.0.6-TODO-409a: Calibration planner: keep halving a dead unit's shards below 4 replicates, or rely on the 180-minute timeout alone?

- **TODO:** [v1.0.6-TODO-227](release_v1_0_6.md#todo-227): **Calibration planner: shards of slow units time out and the units get abandoned.**
- **Context:** owner decision 2026-11-22 took both fixes: halve a unit's shard after each timeout (down to 1 replicate)
  and give units that lost a shard a 180-minute job timeout (75 otherwise). A shard runs its replicates in parallel on 4
  cores and the first round is never cut by the 25-minute deadline, so a shard of 4 or fewer replicates lasts about as
  long as its slowest replicate (4-replicate `InferenceOrdinalKKCLMM` n = 1000 shards took up to ~66 min).
- **Options:** (a) keep the halving as built: going from 4 to 2 replicates only lowers the odds of drawing a slow
  replicate, and roughly doubles the number of jobs and their setup time; (b) stop halving at 4 replicates (one round on
  4 cores) and rely on the 180-minute timeout; (c) drop the halving entirely, timeout only.
- **Evidence:** dry run of the planner on the campaign 2026-11-15-e36c7710 files: 3 abandoned units return with 2-3
  replicates per shard (262 extra shards, all theirs); every other shard unchanged.
- **Recommendation (coordinator):** (b): the timeout does the work, and fewer jobs keep the waves faster.
- **Raised:** 2026-11-23, by the planner agent working on v1.0.6-TODO-227.

<a id="DECISION-v1.0.6-TODO-409b"></a>
### DECISION-v1.0.6-TODO-409b: Calibration planner: after three dead 1-replicate shards, abandon the whole unit or only those replicates?

- **TODO:** [v1.0.6-TODO-227](release_v1_0_6.md#todo-227): **Calibration planner: shards of slow units time out and the units get abandoned.**
- **Context:** under the new rule only dead 1-replicate shards count toward `--max-dead 3`. Three of them still abandon
  the whole unit, even if hundreds of its other 1-replicate shards finish.
- **Options:** (a) keep it: three single replicates that cannot finish in 180 minutes mean the unit is not
  calibratable at this cost; (b) abandon only the replicates that died (the cell is reported with fewer replicates,
  and its gate uses the replicates it has).
- **Evidence:** none yet; no unit has reached 1-replicate shards. (b) risks a biased replicate set if the slow fits
  are systematically different (compare v1.1.0-TODO-264, a bias measured on an abandoned unit's finished replicates).
- **Recommendation (coordinator):** (a) for now; revisit if a unit actually reaches it.
- **Raised:** 2026-11-23, by the planner agent working on v1.0.6-TODO-227.

<a id="DECISION-v1.0.6-TODO-403"></a>
### DECISION-v1.0.6-TODO-403: Objects saved under another EDI version keep their old method code: document only, warn on load, or rebind methods?

- **TODO:** [v1.0.7-TODO-100](release_v1_0_7.md#todo-100): **A saved design or inference object carries its own method code.**
- **Context:** R6 objects serialize their method closures. A design saved with `saveRDS()` under EDI 1.0.4 and
  restored under a later EDI runs the 1.0.4 methods, while new objects run the new ones; nothing tells the user.
  Saved designs already carry a version stamp (`get_edi_version_created()`), and `check_version_compat` exists.
- **Options:** (a) document it in `?Design` and the reproducibility vignette (saved objects reproduce the version
  that saved them; refit with a new object to use the new code); (b) (a) plus a warning on first use when the stamp
  differs from the installed version; (c) rebind methods to the installed class on load (objects then follow the new
  code, which breaks exact reproduction of the old allocations), with (a).
- **Evidence:** reported by the save-load docs-scenario agent as something it could not determine from the docs.
- **Raised:** 2026-11-22, coordinator, from the audit free-text sweep.

<a id="DECISION-v1.0.6-TODO-402"></a>
### DECISION-v1.0.6-TODO-402: How should audit-written bug tests skipped without a TODO be surfaced?

- **TODO:** [v1.0.7-TODO-99](release_v1_0_7.md#todo-99): **Audit-written bug tests that are skipped without a TODO never
  reach any issue.**
- **Context:** numerical-robustness merges bug tests behind `skip("open a release TODO for this")`; test-suite-health
  sees them as `unconditional-skip` in `mechanical.json`, but `audit_decisions.py` and issue #56 never list them, so
  17 sat untracked (now v1.0.7-TODO-87 / v1.0.7-TODO-88 / v1.0.7-TODO-89 / v1.0.7-TODO-90 / v1.0.6-TODO-197 / v1.0.7-TODO-91 / v1.0.7-TODO-92 / v1.0.7-TODO-93 / v1.0.6-TODO-198 / v1.0.6-TODO-199 / v1.0.6-TODO-200 / v1.0.6-TODO-201 / v1.0.7-TODO-94 / v1.0.7-TODO-95 / v1.0.7-TODO-96 / v1.0.7-TODO-97 / v1.0.7-TODO-98).
- **Options:** (a) have `audit_decisions.py` read test-suite-health's `unconditional-skip` findings as open mechanical
  findings, cleared when the skip names a release TODO; (b) a pre-push / CI gate that fails on any
  `skip("open a release TODO for this")`; (c) have the numerical-robustness audit file the TODO itself in its PR
  instead of the placeholder skip; (d) leave as is and rely on periodic sweeps.
- **Raised:** 2026-11-22, coordinator, from the audit free-text sweep.

<a id="DECISION-v1.0.6-TODO-367"></a>
### DECISION-v1.0.6-TODO-367: `InferencePropQuantileRegr` on exact 0/1: Smithson-Verkuilen squeeze, or warn / error (results change)?

- **TODO:** [v1.0.7-TODO-151](release_v1_0_7.md#todo-151): **Exact 0s and 1s in proportion outcomes: Beta's silent squeeze,
  QuantileRegr's eps clamp, and the cookbook's open-interval claim.**
- **Context:** `InferencePropQuantileRegr` clamps to `.Machine$double.eps` before the logit
  (`inference_continuous_quantile_regr.R:139`, `helper_math.R:26`), giving a "log-odds shift" of about +/-34 with
  p ~ 1e-117 at low / high tau, no warning. Same clamp in the rand kernel's `zero_one_logit_clamp`. Precedent:
  v1.0.6-TODO-24.
- **Options (results change; owner OK and NEWS needed):** (a) apply the Smithson-Verkuilen squeeze, as
  `sanitize_beta_response()` does for Beta; (b) warn on exact 0/1; (c) error on exact 0/1.
- **Raised:** 2026-11-21, docs-scenarios run 44883784401 (ds-proportion-44883784401-f2).

<a id="DECISION-v1.0.6-TODO-342"></a>
### DECISION-v1.0.6-TODO-342: `InferenceSuite`: down-weight or exclude rows that raised a separation / boundary warning?

- **TODO:** [v1.0.7-TODO-134](release_v1_0_7.md#todo-134): **The suite drops a valid exact p-value and CI when only the
  estimate is non-estimable, and keeps separated fits at full weight.**
- **Context:** on the incidence F9 repro, GComp RR (p = 0, CI 2.7e-10 to 7.6e-10) with its own separation warning
  stays `ok` at full weight in Combined Evidence (`inference_suite.R:1759-1771`).
- **Options:** (a) down-weight rows that raised a separation / boundary warning; (b) exclude them from the
  combination. The other half of the fix (keep the p / CI cells a class still returns when only the estimate stage is
  non-estimable) needs no decision.
- **Raised:** 2026-11-21, docs-scenarios run 44883784401 (ds-incidence-44883784401-f9).

<a id="DECISION-v1.0.6-TODO-340"></a>
### DECISION-v1.0.6-TODO-340: Retag the GLM / count-part coefficients `log_rate_ratio_conditional`?

- **TODO:** [v1.0.7-TODO-132](release_v1_0_7.md#todo-132): **Count estimand tags and the QuasiPoisson/RobustPoisson
  randomization-CI scale.**
- **Context:** `EDI_INFERENCE_ESTIMAND_TAGS` (`inference_class_registry.R:1621-1634`) tags Poisson, Quasi, Robust,
  NegBin, ZIP and HurdlePoisson `log_rate_ratio_marginal` but HurdleNegBin and ZINB `log_rate_ratio_conditional`,
  while every object reports `get_estimand() == "conditional"`; Combined Evidence groups by these tags.
- **Options:** (a) retag GLM / count-part coefficients `log_rate_ratio_conditional`, keeping `marginal` for true
  marginal estimands (e.g. PoissonKKGEE); (b) keep the current tags. The rest of the fix (treat Quasi / Robust as
  model-scale, drop the internal path from the message) needs no decision.
- **Raised:** 2026-11-21, docs-scenarios run 44883784401 (ds-inference-suite-44883784401-f2, -f8).

<a id="DECISION-v1.0.6-TODO-317"></a>
### DECISION-v1.0.6-TODO-317: `Inf` in a numeric covariate: refuse at entry, or treat as missing under `"impute"`?

- **TODO:** [v1.0.7-TODO-83](release_v1_0_7.md#todo-83): **An `Inf` covariate is accepted at enrollment, and inference later
  fails with `qr.default` "NA/NaN/Inf in foreign function call".**
- **Options:** (a) refuse `Inf` / `-Inf` in numeric covariates in `add_one_subject()` and
  `add_all_subjects_to_experiment()` with a message naming column and rows (the entry's fix); (b) treat them as
  missing under `"impute"` (as NaN already is). Either way, say so in a message.
- **Recommendation (entry):** (a), noting the owner may prefer (b).
- **Raised:** 2026-11-20, docs-scenario audit (ds-missing-data-44358267779-f4), filed by the coordinator.

<a id="DECISION-v1.0.6-TODO-308"></a>
### DECISION-v1.0.6-TODO-308: Exact event time 0: refuse at data entry, or only in the parametric classes?

- **TODO:** [v1.0.7-TODO-78](release_v1_0_7.md#todo-78): **An exact event time of 0 is accepted, and
  `InferenceSurvivalWeibullRegr` then returns NA estimate, CI and p-value with no warning.**
- **Options:** (a) refuse an exact time of 0 at entry (require y > 0; a time-0 event is left-censored, `y_L = 0,
  y_R = <first assessment>`, which the message should say): one check in `assert_y()`, but it changes what every
  survival class accepts (Cox, log-rank and RMST give finite results on such data today); (b) keep accepting it and
  have the parametric classes (Weibull, other AFT / frailty models) refuse with a reason naming the zero times: keeps
  those working, needs a reason string in each AFT / frailty class.
- **Recommendation (agent, 2026-11-21):** (b) is the less disruptive.
- **Raised:** 2026-11-20, docs-scenario audit (ds-survival-censoring-44358267779-f3); investigated 2026-11-21 (agent).

<a id="DECISION-v1.0.6-TODO-305"></a>
### DECISION-v1.0.6-TODO-305: Confirm that a one-level factor next to a two-level one (`list(dose = 1, arm = 2)`) now errors

- **TODO:** [v1.0.6-TODO-190](release_v1_0_6.md#todo-190) (ticked): **`DesignFixedFactorial` accepts a non-integer number of
  levels.**
- **Context:** the fix requires every factor to be a whole number >= 2. A single-level factor next to a two-level one
  was accepted before and pinned as accepted by
  `test-factorial-design-two-arm-mapping-balance-and-factor-validation-reference.R`; per the entry's "1 errors" it now
  errors, and that assertion was changed to expect the error.
- **Options:** (a) confirm (one-level factors error); (b) allow one-level factors again.
- **Raised:** 2026-11-21, by the agent that fixed the TODO (judgment call beyond the finding).

<a id="DECISION-v1.0.6-TODO-304"></a>
### DECISION-v1.0.6-TODO-304: BCa on 2-block blocking designs: within-block jackknife acceleration, or percentile / BC fallback?

- **TODO:** [v1.0.7-TODO-77](release_v1_0_7.md#todo-77): **On the 2 x 2 main-effect design the default BCa bootstrap CI and
  p-value and every jackknife unit return NA.**
- **Options (part (1) of the fix; both change the default BCa result on blocking designs):** (a) compute the BCa
  acceleration from a leave-one-subject-out jackknife within blocks (the jackknife currently refuses this on blocking
  designs with blocks of size > 1, `jackknife_block_size_gt_one_unsupported()`, the same refusal as v1.0.7-TODO-37);
  (b) fall back to the percentile / BC interval with a warning that says so.
- **Context:** parts (2)-(3) (the messages) depend on the advice chosen for
  [DECISION-v1.0.6-TODO-74](#DECISION-v1.0.6-TODO-74) and [DECISION-v1.0.6-TODO-303](COMPLETED_DECISIONS.md#DECISION-v1.0.6-TODO-303) (which
  procedures run for incidence on these designs), so they are best done together after those rulings.
- **Raised:** 2026-11-20, docs-scenario audit (ds-factorial-44358267779-f3); investigated 2026-11-21 (agent).

<a id="DECISION-v1.0.6-TODO-291"></a>
### DECISION-v1.0.6-TODO-291: `InferenceContinKKGLMM` Wald SE near sigma_b = 0: fix the kernel's `vcov`, or accept?

- **TODO:** [v1.0.6-TODO-178](release_v1_0_6.md#todo-178) (ticked; the parametric-bootstrap fix is done).
- **Context:** on the F4 repro the Wald CI is [0.585, 1.056] (SE 0.120) against lmer's 0.233. The kernel's `vcov`
  (inverse full observed information) at log_sigma_b = -4.0 has a negative diagonal for log_sigma_b and a w SE of
  0.120, so the Wald SE looks wrong when sigma_b is near 0. The finding's run (older build) had Wald SE 0.230. The
  TODO's "within 25% of the Wald SE" test was written against the OLS SE instead.
- **Options:** (a) fix the Wald SE near the sigma_b = 0 boundary (new TODO); (b) accept and document.
- **Raised:** 2026-11-21, by the agent that fixed the TODO ("found, not changed (owner decision)").

<a id="DECISION-v1.0.6-TODO-290"></a>
### DECISION-v1.0.6-TODO-290: Confirm KK `lambda` and `t_0_pct` allowed in the closed [0, 1]

- **TODO:** [v1.0.6-TODO-177](release_v1_0_6.md#todo-177) (ticked): **KK14/KK21 constructors accept `lambda` and `t_0_pct`
  outside [0, 1].**
- **Context:** the entry asked for 0 < lambda < 1; the fix keeps the endpoints legal: `lambda = 0` (never match) is
  used by `test-kk14-design-matching-threshold-early-phase-and-pair-invariants-reference.R`, and `lambda = 1` runs
  (matches whenever the reservoir is non-empty, 15 pairs of 30).
- **Options:** (a) confirm the closed [0, 1]; (b) tighten to (0, 1) and change the test.
- **Raised:** 2026-11-21, by the agent that fixed the TODO (judgment call against the entry's text).

<a id="DECISION-v1.0.6-TODO-270"></a>
### DECISION-v1.0.6-TODO-270: SPBR jackknife-Wald at 0.062: accept, raise the permuted-block threshold, or investigate?

- **TODO:** [v1.0.7-TODO-122](release_v1_0_7.md#todo-122): **Permuted-block jackknife with few units per stratum is
  oversized.**
- **Context:** the implemented rule (switch to `"observation_within_block"` below
  `EDI_JACKKNIFE_MIN_PERMUTED_BLOCKS_PER_STRATUM` = 5) makes the RandomBlockSize cell nominal, but the SPBR cell stays
  at ~0.062 (8-9 blocks per stratum, so the switch never fires there): reps 1001-2000 0.062 [0.048, 0.079]; the
  2000-rep pool ~0.062 [0.052, 0.074]; `observation_within_block` there 0.055 [0.042, 0.071].
- **Options:** (a) accept SPBR at 0.062 (open a TODO per the calibration rule); (b) raise the threshold (e.g. 10
  would switch SPBR here too: `observation_within_block` 0.055); (c) investigate SPBR separately.
- **Raised:** 2026-11-20, by the implementing agent.

<a id="DECISION-v1.0.6-TODO-197"></a>
### DECISION-v1.0.6-TODO-197: Delete or fix the unused ZOIB wrapper `.fit_zero_one_inflated_beta` (`helper_zoib.R`)?

- **TODO:** [v1.0.7-TODO-55](release_v1_0_7.md#todo-55): **Every `betareg` call in EDI fails, so the beta fits silently fall
  back to OLS on logit(y).**
- **Context:** the 2026-11-17 verdict re-review (`new_feature_plans/v1_0_5/algorithm_choice_audit.md`, section
  "2026-11-17: verdict re-review") put the ZOIB wrapper on hold. Unverified suspicion there: `helper_zoib.R:135,143`
  reads `fit$coefficients`, which `fast_zero_one_inflated_beta_cpp` never returns (it returns `params`), so the wrapper
  would return NULL on real data; it has no callers and the bulk tests mock the kernel.
- **Options:** (a) delete the wrapper; (b) fix it.
- **Raised:** 2026-11-17 (verdict re-review); cited as an open owner decision in v1.0.7-TODO-55 (2026-11-19).

<a id="DECISION-v1.0.6-TODO-158"></a>
### DECISION-v1.0.6-TODO-158: Confirm the perfect-predictor detection's three judgment calls

- **TODO:** [v1.0.6-TODO-108](release_v1_0_6.md#todo-108) (ticked): **Detect perfect predictors in the inference covariates,
  drop them and warn.**
- **Judgment calls made by the implementing agent, for the owner to confirm or change:**
  1. ties drop the union (e.g. `y = 3z + 0.4 x1 + 1.5 w` drops z and x1), vs a deterministic single pick;
  2. the lazy re-run tracks the object's own `y`, not the design;
  3. covariate-ignoring classes skip the check (no warning there).
- **Context:** factor-dummy leaks in the component-formula filter are untested (kept in the TODO).
- **Raised:** 2026-11-18, by the implementing agent.

<a id="DECISION-v1.0.6-TODO-106"></a>
### DECISION-v1.0.6-TODO-106: Add `# checkmate-loose` opt-outs and put the explicit-defaults check in the pre-push hook?

- **TODO:** [v1.0.6-TODO-60](release_v1_0_6.md#todo-60) (ticked): **Audit every other checkmate assertion in `R/EDI/R/`.**
- **Context:** the static check `R/package_tests/check_checkmate_explicit_defaults.R` flags 16 sites today, all
  loose but fine. It would need `# checkmate-loose: <why>` opt-outs at those sites before it can join the pre-push
  hook.
- **Options:** (a) add the opt-outs and gate pre-push on the check; (b) keep it a manual check.
- **Raised:** 2026-11-18, by the implementing agent.

<a id="DECISION-v1.0.6-TODO-95"></a>
### DECISION-v1.0.6-TODO-95: Should declared non-estimable results without a warning remain report-only?

- **TODO:** [v1.0.6-TODO-54](release_v1_0_6.md#todo-54) tracks the comprehensive NA audit.
- **Context.** The comprehensive gate reports explicit non-estimability separately from silent NAs. The public argument gate already counts a saved reason without a warning as silent. The current comprehensive digest records 199,045 declared rows.
- **Options.** (a) Keep the current report-only category for explicit comprehensive non-estimability. (b) Require a user-visible warning or a valid open TODO for these rows as well. Under (b), rerun the warning-capture suite to distinguish valid documented refusals from silent failures before gating on the refreshed digest.
- **Evidence.** The synthetic NA gate test passes under the current policy. The historical digest also has 591,100 rows with unknown warning status, which need independent regeneration.

<a id="DECISION-v1.0.6-TODO-74"></a>
### DECISION-v1.0.6-TODO-74: Jackknife on `DesignFixedBlockedCluster`: implement a stratified delete-one-cluster jackknife, fix the advice, or both?

- **TODO:** [v1.0.7-TODO-37](release_v1_0_7.md#todo-37): **The jackknife silently returns `c(NA, NA)` on
  `DesignFixedBlockedCluster`.**
- **Context:** on a blocking design `jackknife_block_size_gt_one_unsupported()` (`inference_all_abstract_non_param_boot.R`
  ~L1332) refuses every unit except block / permuted_block / observation_within_block / pair / matched_set, so
  `unit = "cluster"` (and `"auto"`) is refused before any layout is built. Needs a new statistical method.
- **Options:**
  - (a) implement a stratified delete-one-cluster jackknife (clusters as deletion units, blocks as strata, the existing
    `jackknife_stratified_layout()` machinery): the natural estimator, but needs a validity check and calibration;
  - (b) keep the refusal and change the advice: the cluster-independence warning on a blocked-cluster design should
    name `unit = "block"` only when there are enough blocks, and otherwise a cluster bootstrap / CR2 SE, never the
    model-based SE;
  - (c) both.
- **Agent's note (2026-11-21):** (b) is a small message change; (a) is the real fix.
- **Raised:** 2026-11-17 (cluster-and-factorial article agent); investigated 2026-11-21 (agent).

<a id="DECISION-v1.0.6-TODO-43"></a>
### DECISION-v1.0.6-TODO-43: Delete the exported dead kernel `compute_coxph_rand_bootstrap_cpp`, or deprecate it first?

- **TODO:** [v1.0.7-TODO-34](release_v1_0_7.md#todo-34): **Remove three dead C++ code paths.**
- **Context:** `compute_coxph_rand_bootstrap_cpp` (`src/fast_coxph_regression.cpp` ~L1135) has no caller in R or C++;
  only a reference test calls it. It is exported (`NAMESPACE` L147) but documented `@keywords internal`.
- **Options:** (a) delete it, its export, Rd page and test case, with a NEWS line (an exported internal kernel is
  removed): the entry's default; (b) deprecate it first, as v1.0.7-TODO-30 does for `robust_negbinreg`.
- **Raised:** 2026-11-17, by the agent that filed the TODO ("if the owner prefers").

<a id="DECISION-v1.0.6-TODO-17"></a>
### DECISION-v1.0.6-TODO-17: Calibration early stopping of clearly passing null units: settle the five design questions

- **TODO:** [v1.0.7-TODO-14](release_v1_0_7.md#todo-14): **Stop clearly passing null cells early in calibration campaigns.**
- **Context:** two looks per null unit (e.g. at 500 and 1000 replicates); a unit stops at the first look if every test
  in it is clearly inside its bound. Rough saving 30-50% of null work. These questions are to be settled before any
  code.
- **Questions:**
  1. Stopping only for "clearly passing" is non-binding futility stopping: it cannot add false flags, but it lowers the
     power to flag a mildly miscalibrated cell (for example a true size of 0.06). Choose the first-look margin from the
     power that must be kept, and check it by simulation of the planner with known true sizes.
  2. Multiple testing: the campaign runs Benjamini-Hochberg over every test in the plan with unrun tests as p = 1, so
     interim flags are never withdrawn. Define the p-value of a stopped unit (its first-look p-value is valid under
     non-binding futility) and show that this keeps `m_total` and the monotonicity argument intact.
  3. Precision and the convergence analysis: stopped units have wider intervals; the |error| vs n_eff slopes and the
     per-class pages must weight by replicates actually run, and the README must say which units stopped.
  4. Estimates after a sequential stop are slightly biased; say whether the published size / coverage use them as
     they are.
  5. Confirmation replicates (5,000 at 0.01 / m_total) are unchanged.
- **Evidence (2026-12-01, agent):** from campaign `2026-11-15-e36c7710`'s screening stats (`stats/tests.csv.gz` on `origin/calibration-results`, wave 61). Null cells account for 77% of the screening fit time (11,127 core-hours in all). Of 6,631 null units (class x design x prob_T x n) with at least 900 replicates in, every test in the unit ends with size <= 0.06 and coverage >= 0.94 in 61% of them (59% of null fit time), <= 0.065 / >= 0.935 in 72% (71%), and <= 0.07 / >= 0.93 in 78% (80%). These are 1000-replicate figures, so the share that would pass a first look at 500 is lower. Stopping that share at 500 would save at most about half their cost, roughly 20-30% of screening time, not the 30-50% guessed above. The power simulation in question 1 still has to be done.
- **Raised:** 2026-11-11, owner (the entry is an owner exception to the v1.0.6 entry rule).

