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

Last updated 2026-12-06.

## Summary

| Decision | TODO | Question |
|---|---|---|
| [DECISION-v4.0.0-TODO-5c](#DECISION-v4.0.0-TODO-5c) | [v4.0.0-TODO-5](release_v4_0_0.md) | NPU / AI-engine runtime adapter: pursue? |
| [DECISION-v4.0.0-TODO-5b](#DECISION-v4.0.0-TODO-5b) | [v4.0.0-TODO-5](release_v4_0_0.md) | Quantum optimization hook: implement at all? |
| [DECISION-v4.0.0-TODO-5a](#DECISION-v4.0.0-TODO-5a) | [v4.0.0-TODO-5](release_v4_0_0.md) | GPU backends: implement at all? |
| [DECISION-v1.3.0-TODO-5j](#DECISION-v1.3.0-TODO-5j) | [v1.3.0-TODO-5](release_v1_3_0.md) | `ModelDiagnostics`: confirm no C++ change in v1.3.0 (computability checks use the R-side redraw cache; no per-redraw failure reasons)? |
| [DECISION-v1.3.0-TODO-5e](#DECISION-v1.3.0-TODO-5e) | [v1.3.0-TODO-5](release_v1_3_0.md) | `ModelDiagnostics`: confirm the effect statistics and default `min_effect` values of the p-value checks (plan §2B) |
| [DECISION-v1.1.0-TODO-302](#DECISION-v1.1.0-TODO-302) | [v1.1.0-TODO-302](release_v1_1_0.md) | KK GEE: geepack fallback hangs on near-separated randomization draws; how to stop it reaching geepack? |
| [DECISION-v1.1.0-TODO-299aa](#DECISION-v1.1.0-TODO-299aa) | [v1.1.0-TODO-299](release_v1_1_0.md) | InferenceSuite / SimulationFramework: confirm the remaining provisional choices (per-class estimate_type / estimand, one quantities setting, per-task seeds, subsampling / m-out-of-n refused)? |
| [DECISION-v1.1.0-TODO-299x](#DECISION-v1.1.0-TODO-299x) | [v1.1.0-TODO-299](release_v1_1_0.md) | RMST / KM difference on interval-censored data (no analytic SE): should "auto" fall back to the bootstrap (as built) or to the jackknife (plan §5 generic rule)? |
| [DECISION-v1.1.0-TODO-299w](#DECISION-v1.1.0-TODO-299w) | [v1.1.0-TODO-299](release_v1_1_0.md) | Public-argument-combination / checkmate-contract harness after the old methods go: rebuild its contracts from the spec schema, or restrict it to non-inference methods? |
| [DECISION-v1.1.0-TODO-299v](#DECISION-v1.1.0-TODO-299v) | [v1.1.0-TODO-299](release_v1_1_0.md) | `InferencePropGCompMeanDiff`: add block resampling (`edi_bootstrap(resample = ...)`) to its screened bootstrap sampler, or keep refusing `resample`? |
| [DECISION-v1.1.0-TODO-299u](#DECISION-v1.1.0-TODO-299u) | [v1.1.0-TODO-299](release_v1_1_0.md) | One-sided p-values on `InferenceCountPoisson` (larger of the model p-value and the design jackknife-Wald p-value): refuse, halve, or combine one-sided tails? |
| [DECISION-v1.1.0-TODO-299t](#DECISION-v1.1.0-TODO-299t) | [v1.1.0-TODO-299](release_v1_1_0.md) | Randomization CIs: accept only the auto `shift`, or let a CI use another shift? |
| [DECISION-v1.1.0-TODO-299r](#DECISION-v1.1.0-TODO-299r) | [v1.1.0-TODO-299](release_v1_1_0.md) | Randomization CI fallback returns a Wald interval at level 1 − 2α: fix the level, or document it? |
| [DECISION-v1.1.0-TODO-290j](#DECISION-v1.1.0-TODO-290j) | [v1.1.0-TODO-290](release_v1_1_0.md) | `InferenceAdvisor`: selection settings inside `advisor_rule()` or top-level? |
| [DECISION-v1.1.0-TODO-290i](#DECISION-v1.1.0-TODO-290i) | [v1.1.0-TODO-290](release_v1_1_0.md) | `InferenceAdvisor`: how many replicates for the power and coverage runs? |
| [DECISION-v1.1.0-TODO-290h](#DECISION-v1.1.0-TODO-290h) | [v1.1.0-TODO-290](release_v1_1_0.md) | `InferenceAdvisor`: in what form does the user give the target effect(s)? |
| [DECISION-v1.1.0-TODO-272e](#DECISION-v1.1.0-TODO-272e) | [v1.1.0-TODO-272](release_v1_1_0.md) | Move `InferenceNonParamBootstrap`'s 9 public m-out-of-n / subsampling wrappers into the Ext lists, though it reorders the class's help page? (Likely moot: v1.1.0-TODO-299 removes them; new option (e) close.) |
| [DECISION-v1.1.0-TODO-272d](#DECISION-v1.1.0-TODO-272d) | [v1.1.0-TODO-272](release_v1_1_0.md) | Make the InferenceAsymp CI default return NA (instead of erroring) on a missing SE, so 14 duplicate `compute_asymp_confidence_interval` overrides can be deleted? (Reframed 2026-12-04: under v1.1.0-TODO-299, NA `edi_result` with a reason vs error, for every family.) |
| [DECISION-v1.1.0-TODO-272b](#DECISION-v1.1.0-TODO-272b) | [v1.1.0-TODO-272](release_v1_1_0.md) | Class-architecture audit: keep the provisional thresholds, or retune before the first scheduled run? |
| [DECISION-v1.1.0-TODO-264](#DECISION-v1.1.0-TODO-264) | [v1.1.0-TODO-264](release_v1_1_0.md) | `InferenceOrdinalKKCLMM` n = 1000 null bias re-measured at -0.05..-0.01 SD on complete replicates: tick on this targeted evidence, or wait for the next campaign? |
| [DECISION-v1.1.0-TODO-263](#DECISION-v1.1.0-TODO-263) | [v1.1.0-TODO-263](release_v1_1_0.md) | `InferenceSurvivalRestrictedMeanDiff`: the default horizon (smaller arm's largest time) is null-biased under unequal allocation; document only, or change the default horizon rule? |
| [DECISION-v1.1.0-TODO-262](#DECISION-v1.1.0-TODO-262) | [v1.1.0-TODO-262](release_v1_1_0.md) | `InferenceSurvivalKKStratCoxPHOneLik` gradient test 0.12 at n = 50 `~.` (confirmed, not a bug): accept as small-sample with an accepted row, or document / restrict the test? |
| [DECISION-v1.1.0-TODO-218](#DECISION-v1.1.0-TODO-218) | [v1.1.0-TODO-218](release_v1_1_0.md) | Should the stratified delete-1 jackknife replace leave-one-stratum-out for every `"block"` unit? |
| [DECISION-v1.1.0-TODO-5i](#DECISION-v1.1.0-TODO-5i) | [v1.1.0-TODO-5](release_v1_1_0.md) | Under the unified API, where does Firth live: an `estimate_type` value, a model specification chosen at construction, or a new per-call fitting argument? |
| [DECISION-v1.1.0-TODO-1](#DECISION-v1.1.0-TODO-1) | [v1.1.0-TODO-1](release_v1_1_0.md) | The v1.1.0 Phase 0 decision batch (ten cascading plan decisions) |
| [DECISION-v1.0.7-TODO-219](#DECISION-v1.0.7-TODO-219) | [v1.0.7-TODO-219](release_v1_0_7.md#todo-219) | Calibration study: should low-yield cells (results finite in under half the replicates) fail the gate, and at what floor? |
| [DECISION-v1.0.7-TODO-218](#DECISION-v1.0.7-TODO-218) | [v1.0.7-TODO-218](release_v1_0_7.md#todo-218) | Wilcox (Hodges-Lehmann) on count / ordinal responses: how should the calibration study treat its lattice-valued truth? |
| [DECISION-v1.0.7-TODO-202](#DECISION-v1.0.7-TODO-202) | [v1.0.7-TODO-202](release_v1_0_7.md#todo-202) | Add native tolerance for inference QR first, or change the rank policy of the two design kernels in the same change? |
| [DECISION-v1.0.7-TODO-192](#DECISION-v1.0.7-TODO-192) | [v1.0.7-TODO-192](release_v1_0_7.md#todo-192) | Extend the count mixed-model max(model, jackknife) Wald SE rule to ordinal, including missing-SE cases? |
| [DECISION-v1.0.7-TODO-177](#DECISION-v1.0.7-TODO-177) | [v1.0.7-TODO-177](release_v1_0_7.md#todo-177) | Preserve support for mixed-model groups above two rows with adaptive quadrature, or restrict those fits? |
| [DECISION-v1.0.7-TODO-159](#DECISION-v1.0.7-TODO-159) | [v1.0.7-TODO-159](release_v1_0_7.md#todo-159) | Weibull `~1` model-based tests oversized from omitted covariates: accept the rows as interim until the v1.1.0 robust defaults (DECISION-v1.1.0-TODO-294d) land? |
| [DECISION-v1.0.7-TODO-64b](#DECISION-v1.0.7-TODO-64b) | [v1.1.0-TODO-303](release_v1_1_0.md#todo-303) | Real Newcombe intervals for the KK risk difference: which combination method, and does DECISION-v1.0.7-TODO-22 wait for it? |
| [DECISION-v1.0.7-TODO-40b](#DECISION-v1.0.7-TODO-40b) | [v1.0.7-TODO-40](release_v1_0_7.md#todo-40) | Which Python result keys should be standardized, and how should distinct matrices be named? |
| [DECISION-v1.0.7-TODO-40a](#DECISION-v1.0.7-TODO-40a) | [v1.0.7-TODO-40](release_v1_0_7.md#todo-40) | How should Python callers explicitly opt into zero-based indices during the migration release? |
| [DECISION-v1.0.7-TODO-32](#DECISION-v1.0.7-TODO-32) | [v1.0.7-TODO-32](release_v1_0_7.md#todo-32) | KK mixed-model Bayesian bootstrap: weight observations inside the random-effect integral, or weight the integrated pair likelihood? |
| [DECISION-v1.0.7-TODO-22](#DECISION-v1.0.7-TODO-22) | [v1.0.7-TODO-22](release_v1_0_7.md#todo-22) | KK risk-difference IVWC Wald test oversized at n = 50 on all KK designs: adjust the component variances, or accept the rows? |
| [DECISION-v1.0.7-TODO-21](#DECISION-v1.0.7-TODO-21) | [v1.0.7-TODO-21](release_v1_0_7.md#todo-21) | Calibration fixes confirmed on fresh seeds by targeted runs (v1.0.7-TODO-21 / 23 / 169 / 220): prune v1.0.7-TODO-21's 4 accepted rows and tick the TODOs now, or wait for the next campaign? |
| [DECISION-v1.0.7-TODO-13](#DECISION-v1.0.7-TODO-13) | [v1.0.7-TODO-13](release_v1_0_7.md#todo-13) | ZIP / ZINB tests oversized at n = 50 from zero-part separation and theta-at-cap fits: accept the rows as small-sample (move to v1.1.0), or refuse tests on those fits? |
| [DECISION-v1.0.7-TODO-11b](#DECISION-v1.0.7-TODO-11b) | [v1.0.7-TODO-11](release_v1_0_7.md#todo-11) | Where should the R dataset download and build scripts live after moving the catalogs? |
| [DECISION-v1.0.7-TODO-11a](#DECISION-v1.0.7-TODO-11a) | [v1.0.7-TODO-11](release_v1_0_7.md#todo-11) | Rename `R/package_tests/` to `R/dev_tests/` or `R/extended_tests/`, or keep its name? |
| [DECISION-v1.0.7-TODO-7b](#DECISION-v1.0.7-TODO-7b) | [v1.0.7-TODO-7](release_v1_0_7.md#todo-7) | Identity-binomial Wald at a boundary MLE: keep the warning and result, or return NA? |
| [DECISION-v1.0.7-TODO-7a](#DECISION-v1.0.7-TODO-7a) | [v1.0.7-TODO-7](release_v1_0_7.md#todo-7) | Log-binomial boundary MLE: may a failed LR interval still fall back to the Wald interval? |
| [DECISION-v1.0.6-TODO-409a](#DECISION-v1.0.6-TODO-409a) | [v1.0.6-TODO-227](release_v1_0_6.md#todo-227) | Calibration planner: keep halving a dead unit's shards below 4 replicates, or rely on the 180-minute timeout alone? |
| [DECISION-v1.0.6-TODO-409b](#DECISION-v1.0.6-TODO-409b) | [v1.0.6-TODO-227](release_v1_0_6.md#todo-227) | Calibration planner: after three dead 1-replicate shards, abandon the whole unit or only those replicates? |
| [DECISION-v1.0.6-TODO-403](#DECISION-v1.0.6-TODO-403) | [v1.0.7-TODO-100](release_v1_0_7.md#todo-100) | Objects saved under another EDI version keep their old method code: document only, warn on load, or rebind methods? |
| [DECISION-v1.0.6-TODO-402](#DECISION-v1.0.6-TODO-402) | [v1.0.7-TODO-99](release_v1_0_7.md#todo-99) | How should audit-written bug tests skipped without a TODO be surfaced? |
| [DECISION-v1.0.6-TODO-371](#DECISION-v1.0.6-TODO-371) | [v1.0.7-TODO-155](release_v1_0_7.md#todo-155) | OK to scale the `InferencePropGCompMeanDiff` model-based variance by the Pearson dispersion (results change)? |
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
| [DECISION-v1.0.6-TODO-74](#DECISION-v1.0.6-TODO-74) | [v1.0.7-TODO-37](release_v1_0_7.md#todo-37) | Jackknife on `DesignFixedBlockedCluster`: implement a stratified delete-one-cluster jackknife, fix the advice, or both? |
| [DECISION-v1.0.6-TODO-43](#DECISION-v1.0.6-TODO-43) | [v1.0.7-TODO-34](release_v1_0_7.md#todo-34) | Delete the exported dead kernel `compute_coxph_rand_bootstrap_cpp`, or deprecate it first? |
| [DECISION-v1.0.6-TODO-17](#DECISION-v1.0.6-TODO-17) | [v1.0.7-TODO-14](release_v1_0_7.md#todo-14) | Calibration early stopping of clearly passing null units: settle the five design questions |
| [DECISION-v1.0.5-TODO-204](#DECISION-v1.0.5-TODO-204) | [v1.0.5-TODO-204](release_v1_0_5.md) | Regeneration: skip a class/method/dataset/design after K = 3 timeouts, counted across the wave, with no row for skipped calls? |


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

<a id="DECISION-v1.1.0-TODO-302"></a>
### DECISION-v1.1.0-TODO-302: KK GEE: geepack fallback hangs on near-separated randomization draws; how to stop it reaching geepack?

- TODO: [v1.1.0-TODO-302](release_v1_1_0.md) (KK GEE classes hang on sparse matched data).
- Raised 2026-12-06 by Claude, while fixing the TODO.
- Context: every KK GEE fit tries EDI's C++ GEE first; when it does not converge, `fit_gee_on_data()` /
  `fit_weighted_gee_on_data()` (`R/EDI/R/inference_mixin_kk_gee_shared.R`) fall back to `geepack::geeglm`.
  geepack 1.3.13 can loop forever inside its compiled solver: on the captured data its iterations run away
  (intercept -6.9 at iteration 6, -65.5 at 10) and from about iteration 11 it never returns, with `maxit = 25` too
  (only `maxit <= 10` returns). R cannot interrupt it, so the whole R process hangs.
  - Fixed already (no decision needed): a response with one value (incidence with no events, the stress cell
    rare_events_02 / KK14 / n = 30) now skips geepack and returns NA; those calls used to hang, so no earlier result
    changes. Test: `test-kk-gee-constant-response-skips-geepack.R`.
  - Open: `InferenceCountPoissonKKGEE`, overdispersed / KK14 / n = 30 / rep 2 (seed 390024289), hangs inside a
    randomization draw: under one permuted assignment the control arm has 1 nonzero count of 13 (sum 2) against 52
    in the treated arm; with 5 covariates, the C++ fit stops unconverged at moderate coefficients (intercept -1.06,
    not diverging), then geepack hangs. So "skip when the C++ fit diverged" would not catch it.
- Options:
  - (a) Skip the geepack fallback inside resampling refits (randomization, bootstrap, jackknife draws); a draw whose
    C++ fit fails is a degenerate draw (NA, counted by the existing degenerate-draw machinery). Keep the fallback
    for the fit on the observed data. Changes a p-value only where some draws used to be rescued by geepack.
  - (b) Call geepack with `control = geese.control(maxit = 10)`. Returns on this case, but nothing proves the hang
    cannot start earlier on other data, and it changes any fit that needed 11-25 iterations.
  - (c) Drop the geepack fallback everywhere (C++ only). Simplest and hang-proof; changes every result where the
    C++ fit fails and geepack used to succeed, observed fit included.
  - (d) Keep the fallback, but run it in a forked child with a time limit (as the stress runner does). Hang-proof
    on Linux / macOS; no fork on Windows; adds process overhead to every fallback call.
- Evidence still to collect before ruling (cheap): how often geepack rescues a fit after the C++ fit fails, on the
  observed data and in draws (count over the stress pilot's KK GEE cells); if almost never, (a) or (c) change
  essentially nothing.
- Recommendation (Claude): (a), after measuring the rescue rate. Hangs seen so far are all in draws or on
  degenerate data; (a) bounds every draw, needs no platform-specific code, and leaves the observed-data fit as it is.
  Report the hang upstream to geepack either way.

<a id="DECISION-v1.1.0-TODO-299aa"></a>
### DECISION-v1.1.0-TODO-299aa: InferenceSuite / SimulationFramework: confirm the remaining provisional choices (per-class estimate_type / estimand, one quantities setting, per-task seeds, subsampling / m-out-of-n refused)?

- TODO: [v1.1.0-TODO-299](release_v1_1_0.md) (unified procedure API; plan `../new_feature_plans/v1_1_0/unified_procedure_api.md` §14 Phase 3 agent A; plan TODO-9).
- Raised 2026-12-06 by Claude (Phase 3 agent A report); split from DECISION-v1.1.0-TODO-299y when the owner ruled its
  choices 1 and 2 (results storage) on 2026-12-06.

**The four choices (each built provisionally; recommendation: confirm as built).**
1. *Per-class `estimate_type` / `estimand`.* One value, or a vector named by class; an unsupported value records a
   refusal for that class.
2. *Simulation quantities.* One `inference_quantities` setting for every procedure (a mixed set needs two runs).
   Alternative: a per-procedure override.
3. *Seeds.* The Suite gives each task's resampling its own seed (master + hash), so a resampling CI and p-value share
   draws; the simulation uses each object's seed. Changes resampling numbers only.
4. *Subsampling and m-out-of-n* stay refused by the Suite (never Suite procedures in 1.0.x).

**Recommendation (Claude, agent A):** confirm all four as built.

<a id="DECISION-v1.1.0-TODO-299x"></a>
### DECISION-v1.1.0-TODO-299x: RMST / KM difference on interval-censored data (no analytic SE): should "auto" fall back to the bootstrap (as built) or to the jackknife (plan §5 generic rule)?

- TODO: [v1.1.0-TODO-299](release_v1_1_0.md) (unified procedure API; plan `../new_feature_plans/v1_1_0/unified_procedure_api.md` §5, §14 Phase 3).
- Raised 2026-12-06 by Claude (Phase 3 follow-up agent F; coordinator brief asked for the bootstrap).

**Context.** On left- or interval-censored data `InferenceSurvivalRestrictedMeanDiff` and `InferenceSurvivalKMDiff`
have no analytic SE; their 1.0.x `compute_asymp_confidence_interval()` / `compute_asymp_two_sided_pval()` silently
returned the nonparametric bootstrap interval / p-value. Phase 3 made "auto" on these data resolve to `edi_bootstrap()`
(RMST: BCa, KMDiff: percentile, B = 501; `procedure_used()` says bootstrap) for `compute_ci`, `compute_pval` and
`compute_se`, which reproduces the 1.0.x CI and p-value exactly with the same seed; an explicit `edi_wald()` (or
`edi_asymp(test = "native")`) is refused with `edi_unsupported_procedure` naming `edi_bootstrap()` and
`edi_wald(se = edi_jackknife())`. Right-censored data are unchanged. Plan §5 says an SE "auto" without a Wald SE falls
back to `edi_jackknife()`; 1.0.x gave no SE here, so there is no old number to match for `compute_se`.

**Options.**
- (a) Keep the bootstrap for all three verbs on these data (as built): one procedure for se / ci / pval, the class's
  documented variance strategy (interval_censored_survival_response.md TODO-8); CI and p-value match 1.0.x.
- (b) Bootstrap for ci / pval (1.0.x numbers), jackknife for `compute_se` (plan §5 rule). The KMDiff median's jackknife
  SE can be NA.
- (c) Jackknife-Wald for all three: follows §5 literally, but changes the 1.0.x CI and p-value.

**Recommendation (Claude, agent F):** (a).

<a id="DECISION-v1.1.0-TODO-299w"></a>
### DECISION-v1.1.0-TODO-299w: Public-argument-combination / checkmate-contract harness after the old methods go: rebuild its contracts from the spec schema, or restrict it to non-inference methods?

- TODO: [v1.1.0-TODO-299](release_v1_1_0.md) (unified procedure API; plan `../new_feature_plans/v1_1_0/unified_procedure_api.md` §14 Phase 3 / 4).
- Raised 2026-12-06 by Claude (Phase 3 agent B report).

**Context.** The harness in `R/package_tests/` (`public_argument_contract_registry.R`, `public_argument_combination_fixtures.R`,
`extract_checkmate_argument_contracts.R`, `generate_public_argument_combinations.R`, their smoke tests and CSVs) keys on
public methods and harvests each argument's domain from the method's checkmate asserts. The verbs validate through the
registry (`edi_validate_call()`, `EDI_UNIFIED_FAMILY_SCHEMA`), not checkmate, so once Phase 4 removes the old methods
the harness has almost nothing inference-related to harvest and `validate_registry()` fails (fewer than 5
high-priority methods). Phase 3 left its inventory keys on the old names on purpose; its data-shape cases already use
the verbs.

**Options.**
- (a) Rebuild its argument contracts from `EDI_UNIFIED_FAMILY_SCHEMA`: spec arguments (and verb arguments) become the
  domains, so argument-combination coverage carries over to the new API. More work (a schema-to-contract adapter, new
  fixtures, regenerated CSVs).
- (b) Restrict it to non-inference public methods (designs, etc.) and rely on the comprehensive harness and the
  data-shape matrix for the verbs. Cheaper; loses per-argument combination coverage of the specs.

**Recommendation (Claude, agent B):** (a); the registry schema already has every domain, so the adapter is small
compared with what the old checkmate harvest did.

<a id="DECISION-v1.1.0-TODO-299v"></a>
### DECISION-v1.1.0-TODO-299v: `InferencePropGCompMeanDiff`: add block resampling (`edi_bootstrap(resample = ...)`) to its screened bootstrap sampler, or keep refusing `resample`?

- TODO: [v1.1.0-TODO-299](release_v1_1_0.md) (unified procedure API; plan `../new_feature_plans/v1_1_0/unified_procedure_api.md` §14 Phase 3, family (b) item C).
- Raised 2026-12-06 by Claude (Phase 3 class-override passthrough agent report).

**Context.** Phase 3 threaded `alternative` and `bootstrap_type` (spec `resample`) through the bootstrap overrides of
12 classes. `InferencePropGCompMeanDiff` now takes `alternative`, but its bootstrap uses its own screened sampler,
which resamples subjects only, so `edi_bootstrap(resample = "resample_blocks")` (and the other block schemes) stays
refused with a classed error for this class. Every other class with a bootstrap now supports the `resample` choices
its design allows. The 1.0.x method never supported block resampling either, so nothing regresses.

**Options.**
- (a) Keep refusing `resample` for this class in v1.1.0 (no change; the refusal names the class and the supported value).
- (b) Add block resampling to the screened sampler (new sampler work and its calibration check; a new TODO).

**Recommendation (Claude):** (a) for v1.1.0; open a TODO only if block designs with proportion g-computation come up.

<a id="DECISION-v1.1.0-TODO-299u"></a>
### DECISION-v1.1.0-TODO-299u: One-sided p-values on `InferenceCountPoisson` (larger of the model p-value and the design jackknife-Wald p-value): refuse, halve, or combine one-sided tails?

- TODO: [v1.1.0-TODO-299](release_v1_1_0.md) (unified procedure API; plan `../new_feature_plans/v1_1_0/unified_procedure_api.md` §4b).
- Raised 2026-12-04 by Claude (Phase 2 family (a) agent report).

**Context.** `InferenceCountPoisson` reports the larger of its model-based and design-based (jackknife-Wald) p-values. A one-sided version has no single signed statistic. Family (a) refuses it today with `one_sided_not_supported`.

**Options.**
- (a) Refuse (current).
- (b) Halve the combined two-sided p-value using the model estimate's sign: exact when the two estimates agree in sign, slightly anti-conservative when they disagree (only near p ≈ 0.5).
- (c) Take the larger of the two one-sided p-values, each with its own estimate's sign (needs work in the class file).

**Recommendation (Claude, family (a) agent):** (a) for v1.1.0, (c) later.

<a id="DECISION-v1.1.0-TODO-299t"></a>
### DECISION-v1.1.0-TODO-299t: Randomization CIs: accept only the auto `shift`, or let a CI use another shift?

- TODO: [v1.1.0-TODO-299](release_v1_1_0.md) (unified procedure API; plan `../new_feature_plans/v1_1_0/unified_procedure_api.md` §14 Phase 2).
- Raised 2026-12-04 by Claude (Phase 2 family (c) agent report).

**Context.** Both randomization CI paths fix the shift per response type, so the interval is on the estimand's scale (v1.0.7-TODO-119 estimand-scale checks). A CI under a different shift (e.g. additive on a count response) would report bounds on another scale than `compute_estimate()`. P-values accept every legal shift.

**Options.**
- (a) CIs accept only `shift = "auto"`; other values refused with `edi_unsupported_procedure` (implemented).
- (b) Allow any shift on CIs, with the result stating the scale of its bounds.

**Recommendation (Claude, family (c) agent):** (a).

<a id="DECISION-v1.1.0-TODO-299r"></a>
### DECISION-v1.1.0-TODO-299r: Randomization CI fallback returns a Wald interval at level 1 − 2α: fix the level, or document it?

- TODO: [v1.1.0-TODO-299](release_v1_1_0.md) (unified procedure API; plan `../new_feature_plans/v1_1_0/unified_procedure_api.md` §14 Phase 2).
- Raised 2026-12-04 by Claude (Phase 2 family (c) agent report).

**Context.** Confirmed 1.0.x bug found by family (c): when the randomization CI search fails and `on_search_failure = "fallback"` (the default, DECISION-v1.1.0-TODO-299o), the returned interval is the search's seed interval, computed with `alpha * 2`. A "95%" call therefore returns a 90% Wald interval. The result's diagnostic note now states the true level.

**Options.**
- (a) Compute the fallback interval at `alpha` (values change only where the fallback fires; NEWS entry).
- (b) Keep it and document it.

**Recommendation (Claude, family (c) agent):** (a).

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

<a id="DECISION-v1.1.0-TODO-272e"></a>
### DECISION-v1.1.0-TODO-272e: Move `InferenceNonParamBootstrap`'s 9 public m-out-of-n / subsampling wrappers into the Ext lists, though it reorders the class's help page?

- **TODO:** [v1.1.0-TODO-272](release_v1_1_0.md): **Weekly class-architecture audit.**
- **Context:** the audit's large-class check flagged `InferenceNonParamBootstrap`
  (`R/EDI/R/inference_all_abstract_non_param_boot.R`, about 2,950 lines) and its reviewer proposed moving the m-out-of-n
  and subsampling methods into `InferenceExtMOutOfNBootstrap` / `InferenceExtPRWSubsampling`. The private `*_impl`
  methods already live there; what remains in the class (lines ~186-630) is 9 thin public wrappers
  (`approximate_m_out_of_n_bootstrap_distribution_beta_hat_T`, `compute_m_out_of_n_bootstrap_two_sided_pval`,
  `compute_m_out_of_n_bootstrap_confidence_interval`, `select_optimal_m_out_of_n_bootstrap`,
  `approximate_subsampling_distribution_beta_hat_T`, `compute_subsampling_two_sided_pval`,
  `compute_subsampling_confidence_interval`, `select_optimal_b_subsampling`, `compute_subsampling_sensitivity`), each
  mostly user-facing roxygen. Both Ext lists are spliced into this class only; `InferenceIncidGComp` overrides one wrapper.
- **Why it is not a pure refactor:** roxygen (pinned 8.0.0.9000) drops inline `#'` docs on methods inside an Ext
  list (it attaches them to the list's `@noRd` block; precedent: `InferenceExtQuantileRandCI`'s
  `compute_rand_confidence_interval` is missing from `man/InferenceAbstractQuantileRandCI.Rd`). Keeping the docs
  needs external `@R6method InferenceNonParamBootstrap$<m>` blocks, and `r6_extract_methods` orders methods by
  file and line, so the 9 would move from positions 3-11 to just before `clone()` in
  `man/InferenceNonParamBootstrap.Rd`. Runtime behaviour is unchanged in every option.
- **Options:**
  - (a) leave them; the audit drops the candidate. No change; the class stays large mostly because of documentation.
  - (b) move the bodies and turn their docs into `@R6method` blocks in the Ext files. Same methods, bodies and text;
    the help page's method index and section order change; docs sit apart from bodies; needs a pinned-roxygen
    regen of `man/InferenceNonParamBootstrap.Rd` and a drift check.
  - (c) move bodies with inline docs, as is: since 2026-11-28 `R/fast_roxygenize.R` renders an Ext list's inline
    method docs on its host's page, so the 9 sections survive byte-identical (measured in a throwaway regen). But
    roxygen treats `@details` and `@references` as class-level, so the 8 `@details` paragraphs (55 lines now in the
    class description) and the Bickel 1997 / Bickel-Sakov 2008 / Politis-Romano-Wolf 1999 references would be
    dropped, and `get_supported_bootstrap_{pval,ci}_types` move from index positions 1-2 to 10-11.
  - (d) as (c), but lift those `@details` / `@references` lines into `InferenceNonParamBootstrap`'s class header
    (where they render today), and splice the two Ext lists after the `get_supported_*` accessors. Expected Rd diff:
    none or the two accessors reordered; one file per feature; those paragraphs sit apart from their methods.
    Needs a pinned-roxygen regen and a drift check.
- **Recommendation (agent, updated 2026-11-28):** (d) if one file per feature matters, else (a), which costs nothing.
- **Update 2026-12-04 (Claude, unified API):** DECISION-v1.1.0-TODO-299b removes every public per-procedure method in
  v1.1.0, including 8 of these 9 wrappers (they become `compute_pval()` / `compute_ci()` with `edi_bootstrap(m = )` or
  `edi_subsampling()`, and `resampled_draws()` replaces the two `approximate_*_distribution_*` methods);
  `compute_subsampling_sensitivity()` survives as `get_subsampling_sensitivity()` taking an `edi_subsampling()` spec.
  `select_optimal_m_out_of_n_bootstrap()` / `select_optimal_b_subsampling()` become the `m = "auto"` / `b = "auto"`
  resolution. So the move is moot: (e) close this decision as overtaken by v1.1.0-TODO-299, and let the weekly audit
  re-judge `InferenceNonParamBootstrap`'s size after the unified plan's Phase 4 removal. **Recommendation (Claude,
  2026-12-04):** (e).
- **Raised:** 2026-11-27, by the refactor agent for the audit's large-class verdict on `InferenceNonParamBootstrap`.

<a id="DECISION-v1.1.0-TODO-272d"></a>
### DECISION-v1.1.0-TODO-272d: Make the InferenceAsymp CI default return NA (instead of erroring) on a missing SE, so 14 duplicate `compute_asymp_confidence_interval` overrides can be deleted?

- **TODO:** [v1.1.0-TODO-272](release_v1_1_0.md): **Weekly class-architecture audit.**
- **Context:** about 14 classes carry a byte-identical `compute_asymp_confidence_interval` (assert alpha,
  `private$shared()`, `private$compute_z_or_t_ci_from_s_and_df(alpha)`), which returns `c(NA, NA)` when the SE is
  missing. It cannot move up: the `InferenceAsymp` default (`compute_wald_confidence_interval_impl`) calls the base
  `get_standard_error()`, which `stop()`s on a missing, zero or non-finite SE (`R/EDI/R/inference_all_abstract_asymp.R`
  ~114-117), and the Wald component is built from `InferenceAsymp`. A behaviour-preserving shared helper for the
  copies is in progress separately (no decision needed for that).
- **Options:** (a) keep the default as it is; the copies stay (as one-line helper calls). (b) change the `InferenceAsymp`
  default to return NA instead of erroring, then delete the 14 overrides: a behaviour change for every Wald class that
  relies on the default today (an error becomes `c(NA, NA)`), NEWS entry needed.
- **Recommendation (agent):** (a) for now; (b) only together with a package-wide review of what a missing SE should
  do (error vs NA), since some callers may rely on the error.
- **Update 2026-12-04 (Claude, unified API):** the 14 public `compute_asymp_confidence_interval` overrides are
  removed with every per-procedure method in the unified plan's Phase 4 (DECISION-v1.1.0-TODO-299b), so the
  duplication goes away whatever is ruled here. What is left is the behaviour question, for the private Wald
  implementation behind `compute_ci(procedure = edi_wald())` and `compute_se()`: on a missing, zero or non-finite SE,
  (a′) raise an error, as the `InferenceAsymp` default does today, or (b′) return an NA `edi_result` whose
  `nonestimable_reason` attribute says why (the unified plan §6 already defines that attribute), as the 14 overrides
  do today. Either way, every family should follow the same rule. **Recommendation (Claude, 2026-12-04):** (b′):
  one consistent NA-with-reason result, which suites and simulations can tabulate without `tryCatch`; NEWS entry for
  the classes that errored before.
- **Raised:** 2026-11-27, by the refactor agent for the audit's asymptotic-CI pull-up candidate.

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

<a id="DECISION-v1.1.0-TODO-5i"></a>
### DECISION-v1.1.0-TODO-5i: Under the unified API, where does Firth live: an `estimate_type` value, a model specification chosen at construction, or a new per-call fitting argument?

- **TODO:** [v1.1.0-TODO-5](release_v1_1_0.md) (corrections track; `../new_feature_plans/v1_1_0/expanded_estimate_report.md`
  TODO-5, done 2026-12-02: "keep Firth off the `estimate_type` axis"), and `../new_feature_plans/v1_1_0/firth_penalties_report.md`
  (the Firth implementation, `release_v1_1_0.md` TODO-5 step 4).
- **Context:** `expanded_estimate_report.md` TODO-5 kept Firth off the `estimate_type` axis because Firth changes the
  estimating equation (score + penalty = 0), so a stored, per-mode-cached switch on a live object would never refit
  and could return a wrong answer silently; `compute_typed_estimate("firth")` errors today, pinned by a test. The
  unified API (DECISION-v1.1.0-TODO-5h (d), `unified_procedure_api.md` §3) lists a later `"firth"` estimate type, and
  DECISION-v1.1.0-TODO-299c made `estimate_type = "auto"` always `"raw"` with Firth opt-in. The original objection
  was about stored state, which the unified API removes: `estimate_type` is now per call and the memo key includes
  it, so a Firth refit would be cached under its own key. A second problem remains: Firth also changes the
  likelihood tests (penalized LR and profile-penalized CIs, Heinze & Schemper 2002), while the unified plan says the
  likelihood tests ignore `estimate_type` (the 5a rule).
- **Options:**
  - (a) `estimate_type = "firth"`, per call. The verbs already carry the argument; the Firth refit is memoized. The
    5a rule gets an exception: `edi_asymp()` reads `estimate_type` when it is `"firth"` and runs the penalized tests,
    and `edi_wald()` uses the penalized fit's information. Reverses `expanded_estimate_report.md` TODO-5 (its test
    pin changes). Mixing calls is easy (a raw Wald CI next to a Firth LR CI on the same object).
  - (b) A model specification chosen at construction (e.g. `penalty = "firth"` on the likelihood classes that
    compose a Firth component), like the formula or the class: the whole object is a Firth fit and every procedure
    reads the penalized likelihood. Keeps TODO-5 as done. Needs a ruling that a construction-time model choice is not
    a "stored setting" in the sense of DECISION-v1.1.0-TODO-299b (it fixes the model, not the procedure). Comparing
    Firth with the raw fit takes two objects.
  - (c) A fourth per-call axis on every verb (e.g. `fit = "ml" | "firth"`), read by every family (Wald, likelihood
    tests, bootstrap and randomization statistics). Keeps TODO-5 and stays per call, but widens the verb signature
    and the memo key, and the registry needs per-family support for the new axis.
- **Recommendation (Claude, 2026-12-04):** (b). Firth is a different model fit, not a correction of the ML estimate,
  so it belongs with the model choice; it keeps every procedure consistent with one likelihood, needs no exception
  to the 5a rule, and leaves the verb signature alone. If (b), `unified_procedure_api.md` §3 drops `"firth"` from the
  `estimate_type` list.
- **Raised:** 2026-12-04, by Claude at the owner's request (conflict flagged by the plan-update agent between
  `expanded_estimate_report.md` TODO-5 and `unified_procedure_api.md` §3).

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
- **Raised:** release file scoping, 2026-08-18.

## v1.0.7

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
### DECISION-v1.0.7-TODO-202: Scope of the native QR tolerance change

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

### DECISION-v1.0.7-TODO-192: Standard errors for KK mixed models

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

<a id="DECISION-v1.0.7-TODO-7b"></a>
### DECISION-v1.0.7-TODO-7b: Should identity-binomial Wald inference return NA at a boundary MLE?

- **TODO:** [v1.0.7-TODO-7](release_v1_0_7.md#todo-7), part (c).
- **Evidence:** In a five-covariate Bernoulli null study, using the existing boundary warning margin
  at either probability endpoint, adjusted Wald rejected in 49/358 boundary fits at n = 50
  (13.7%, exact 95% interval 10.3–17.7%) and 23/321 at n = 200 (7.2%, 4.6–10.6%).
  Interior rates were 3/42 and 2/79. The unadjusted sample had no boundary fits.
- **Options:** (a) Keep the boundary warning and Wald result, documenting the size limitation.
  (b) Withhold the adjusted Wald result at either boundary, with a reason and guidance to try a
  supported alternative. Set the unadjusted exact-zero or exact-one arm rule separately.
- **Raised:** 2026-12-03, after the first focused identity-binomial study for this TODO.

<a id="DECISION-v1.0.7-TODO-7a"></a>
### DECISION-v1.0.7-TODO-7a: May a failed log-binomial LR interval fall back to Wald at a boundary MLE?

- **TODO:** [v1.0.7-TODO-7](release_v1_0_7.md#todo-7), part (b).
- **Context:** The public Wald methods refuse inference at a boundary MLE. LR inversion uses the internal
  Wald interval for its search seeds and can return that same interval with a fallback warning if inversion
  fails. In the null study, this happened in 64/321 boundary fits at n = 50 and 3/270 at n = 200.
- **Options:** (a) Keep the current, warned fallback. (b) Keep Wald seeds for the search, but withhold an LR
  interval that could only be returned as a Wald fallback on a boundary fit.
- **Raised:** 2026-12-03, after confirming both behaviors on the installed build.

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

<a id="DECISION-v1.0.6-TODO-371"></a>
### DECISION-v1.0.6-TODO-371: OK to scale the `InferencePropGCompMeanDiff` model-based variance by the Pearson dispersion (results change)?

- **TODO:** [v1.0.7-TODO-155](release_v1_0_7.md#todo-155): **`InferencePropGCompMeanDiff`'s `"model_based"` variance fallback
  uses the unscaled Bernoulli information for a fractional response.**
- **Context:** `resolve_effect_variance()` / `model_based_covariance_matrix()` (`inference_proportion_gcomp.R`
  ~L786-840, docs :92-110) use the binomial Fisher information, which `?InferencePropFractionalLogit` (:12-20) calls
  wrong for a fractional y; on the repro it is 2.5 x the sandwich SE.
- **Proposed fix (needs the owner's OK; results change, NEWS):** scale by the Pearson dispersion and document it;
  `model_based` SE on the repro about 0.0507 (quasi-binomial delta method).
- **Raised:** 2026-11-21, docs-scenarios run 44883784401 (ds-proportion-44883784401-f7).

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

## v1.0.5

<a id="DECISION-v1.0.5-TODO-204"></a>
### DECISION-v1.0.5-TODO-204: Regeneration: skip a class/method/dataset/design after K = 3 timeouts, counted across the wave, with no row for skipped calls?

- **TODO:** [v1.0.5-TODO-204](release_v1_0_5.md): **Comprehensive regeneration: harness fixes before the re-freeze.**
- **Context:** release-cut wave 1 at 912c61aa hit the 120 s per-call limit about 6,600 times in 12 h. The hits sit in a
  few class x method x dataset x design combinations that time out on nearly every rep (InferenceIncidLogRegr
  `compute_lik_ratio_bootstrap_confidence_interval` on cancer / FixediBCRD: 308 hits; lik-ratio bootstrap and
  Bartlett CIs for InferenceOrdinalStereotypeLogitRegr on diamonds and InferenceCountNegBin on abalone; Bayesian
  bootstrap CIs for InferenceIncidBinomialIdentityRiskDiff on cancer / SPBR). Each hit costs up to 135 s plus a worker
  restart; ordinal calls ran 21x and count calls 5x the planner's estimates, putting wave 1 at 1-2.5 weeks. On
  2026-11-25 the owner chose to skip a combination once it has timed out K times rather than add classes to
  `is_skipped_inference_label()` (which would drop every method of a class on every dataset).
- **What was implemented (agent, 2026-11-25, for the owner to confirm):**
  - K = 3 (`run_comprehensive_shard.R --skip-after-timeouts 3`; `COMPREHENSIVE_SKIP_REPEAT_AFTER_TIMEOUT=K`;
    0 turns it off, 1 is the old skip-after-one behavior).
  - The combination key is dataset, response type, design, inference label (class plus its model formula) and
    method; each timeout counts once per full result key (rep, beta_T, prob_T).
  - Counts are shared by every call of a wave (`<wave dir>/timeout_counts/`), so the one-rep shard calls of a slow
    combination stop paying it too. Which later reps get skipped then depends on the order the parallel calls run
    in; the rows that do run are unchanged (fork=FALSE restores the RNG state around every call). Counts reset at
    each wave.
  - A skipped call writes no result row; the attempt manifest records it as `skipped_confirmed_timeout`. Those
    combinations therefore have fewer than 50 reps in the results tables (they had timeout rows, with no estimate,
    for those reps before).
- **Options:**
  1. Keep it as implemented. Consequence: wave 1 should come close to the planner's estimate; the step 3d audit
     must report skipped reps per combination so the tables don't silently show fewer than 50 reps.
  2. As implemented, but write a timeout-like row for each skipped call ("Skipped after K timeouts"). Consequence:
     every combination keeps 50 rows; the attempt-manifest and provenance checks must accept a row for a skipped
     attempt (they do not today), so more harness change before the re-freeze.
  3. Change K (larger K keeps more reps of methods that time out only sometimes, at more cost).
  4. Count per call instead of per wave (deterministic, but the one-rep calls never reach K, so InferenceIncidLogRegr
     on cancer keeps paying every timeout).
- **Evidence:** a harness run on cancer / Bernoulli / InferenceIncidLogRegr, Bayesian bootstrap family, 4 reps, 1 s
  limit, K = 2 (2026-11-25): 201 calls, 41 timeouts and 140 skips; 20 combinations stopped at exactly 2 timeouts and 1
  timed out once, with no duplicate keys in the count files.
- **Recommendation (agent):** option 1.
- **Raised:** 2026-11-25, agent (Claude), at the owner's request.
