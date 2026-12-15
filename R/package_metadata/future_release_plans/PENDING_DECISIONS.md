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

Last updated 2026-12-15.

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
| [DECISION-v1.2.0-TODO-286](#DECISION-v1.2.0-TODO-286) | [v1.2.0-TODO-286](release_v1_2_0.md) | K-way hold-out in `DesignFixedOptimalBlocks`: exact native Ward (identical blocks), or drop the Ward step for the centroid heuristic (blocks change when n mod B != 0)? |
| [DECISION-v1.1.0-TODO-326b](#DECISION-v1.1.0-TODO-326b) | [v1.1.0-TODO-326](release_v1_1_0.md) | ZINB multistart: keep a higher-likelihood fit whose zero part sits on a separation ridge (pi -> 0 in one arm or a step in a covariate), which pscl / glmmTMB miss, or prefer the best non-ridge fit? |
| [DECISION-v1.1.0-TODO-326a](#DECISION-v1.1.0-TODO-326a) | [v1.1.0-TODO-326](release_v1_1_0.md) | ZINB multistart: accept its cost (about 4.4x per fit on average, 3x median, only for fits at or near a boundary), run it for every fit, or make it cheaper / opt-in? |
| [DECISION-v1.1.0-TODO-325](#DECISION-v1.1.0-TODO-325) | [v1.1.0-TODO-325](release_v1_1_0.md) | Shared optimizers' stopping rule: replace the relative Newton-decrement test `lambda^2 <= tol (2\|f\| + 0.1)` by a scale-free `lambda <= 1e-6` (SE units), lower per-kernel tolerances, or leave it? |
| [DECISION-v1.1.0-TODO-324b](#DECISION-v1.1.0-TODO-324b) | [v1.1.0-TODO-324](release_v1_1_0.md) | KK hurdle-Poisson randomization score statistic: keep its plain 7-node null fit (built), or port it to the class's adaptive rule? |
| [DECISION-v1.1.0-TODO-324a](#DECISION-v1.1.0-TODO-324a) | [v1.1.0-TODO-324](release_v1_1_0.md) | Other GLMM kernels' plain Gauss-Hermite defaults: move the Poisson GLMM and Weibull frailty to adaptive quadrature, raise the defaults, or leave them? |
| [DECISION-v1.1.0-TODO-323e](#DECISION-v1.1.0-TODO-323e) | [v1.1.0-TODO-323](release_v1_1_0.md) | Calibration follow-ups: block the monthly campaign while one runs and keep their gate report-only (built), or otherwise? |
| [DECISION-v1.1.0-TODO-323d](#DECISION-v1.1.0-TODO-323d) | [v1.1.0-TODO-323](release_v1_1_0.md) | Calibration follow-up: replicate rule, core-hour budget and cell priority (significance-first, 2,000 core-hours, as built)? |
| [DECISION-v1.1.0-TODO-323c](#DECISION-v1.1.0-TODO-323c) | [v1.1.0-TODO-323](release_v1_1_0.md) | Gate bias at the power effects too, or keep it reported only (built)? |
| [DECISION-v1.1.0-TODO-323b](#DECISION-v1.1.0-TODO-323b) | [v1.1.0-TODO-323](release_v1_1_0.md) | Bias gate tolerance: derived from the size level (built), a fixed 0.1 SD, or the rate check alone? |
| [DECISION-v1.1.0-TODO-323a](#DECISION-v1.1.0-TODO-323a) | [v1.1.0-TODO-323](release_v1_1_0.md) | Gate the MSE and SE-ratio convergence verdicts, or keep them reported only (built)? |
| [DECISION-v1.1.0-TODO-321o](#DECISION-v1.1.0-TODO-321o) | [v1.1.0-TODO-321](release_v1_1_0.md) | `compute_diagonal_inverse_entry()` on structurally singular PSD information (an exact zero LDLT pivot): keep the LDLT generalized inverse (built), or send it to the LU like indefinite information? |
| [DECISION-v1.1.0-TODO-319](#DECISION-v1.1.0-TODO-319) | [v1.1.0-TODO-319](release_v1_1_0.md) | `optimization_alg` on the classes that ignore it: wire it up, reject it, warn, or document? |
| [DECISION-v1.1.0-TODO-318c](#DECISION-v1.1.0-TODO-318c) | [v1.1.0-TODO-318](release_v1_1_0.md) | KK hurdle-Poisson: what should `use_rcpp = FALSE` do? |
| [DECISION-v1.1.0-TODO-318b](#DECISION-v1.1.0-TODO-318b) | [v1.1.0-TODO-318](release_v1_1_0.md) | KK hurdle-Poisson: add a guard for separated / flat matched likelihoods that the count guards miss? |
| [DECISION-v1.1.0-TODO-318a](#DECISION-v1.1.0-TODO-318a) | [v1.1.0-TODO-318](release_v1_1_0.md) | KK hurdle-Poisson native kernel: keep the shared log-sigma barrier at the sigma -> 0 boundary, or fit the sigma = 0 limit exactly? |
| [DECISION-v1.1.0-TODO-317](#DECISION-v1.1.0-TODO-317) | [v1.1.0-TODO-317](release_v1_1_0.md) | MM robust regression: should every resampling draw run the full S-estimator search? |
| [DECISION-v1.1.0-TODO-298d](#DECISION-v1.1.0-TODO-298d) | [v1.1.0-TODO-298](release_v1_1_0.md) | `get_vcov()`: keep the model-based covariance (documented), make it return the covariance behind the no-argument `get_summary()` table (the default Wald sandwich on tiers 1-2), or give it a `procedure = edi_wald(se = )` argument? |
| [DECISION-v1.1.0-TODO-298c](#DECISION-v1.1.0-TODO-298c) | [v1.1.0-TODO-298](release_v1_1_0.md) | `get_summary()` beta_j rows under a procedure with no coefficient-level version (randomization, exact, likelihood tests, jackknife, ...): the default Wald procedure (HC2 / CR2 on tiers 1-2), or the class's own model-based Wald? |
| [DECISION-v1.1.0-TODO-298a](#DECISION-v1.1.0-TODO-298a) | [v1.1.0-TODO-298](release_v1_1_0.md) | beta_j percentile bootstrap CIs: a dedicated same-draws replicate pass (built), or keep the coefficient vector inside every bootstrap path? |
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
| [DECISION-v1.1.0-TODO-200b](#DECISION-v1.1.0-TODO-200b) | [v1.1.0-TODO-200](release_v1_1_0.md) | Keep the Newton polish after the native L-BFGS logistic fit, and where should it live? |
| [DECISION-v1.1.0-TODO-200a](#DECISION-v1.1.0-TODO-200a) | [v1.1.0-TODO-200](release_v1_1_0.md) | Which reservoir rule is right for the two KK conditional-logit OneLik classes? |
| [DECISION-v1.1.0-TODO-3d](#DECISION-v1.1.0-TODO-3d) | [v1.1.0-TODO-3](release_v1_1_0.md) | Remaining direct `stats::optim()` calls: classify their stops, and should an iteration-cap or degenerate-simplex stop make the fit nonestimable? |
| [DECISION-v1.1.0-TODO-1](#DECISION-v1.1.0-TODO-1) | [v1.1.0-TODO-1](release_v1_1_0.md) | The v1.1.0 Phase 0 decision batch (ten cascading plan decisions) |
| [DECISION-v1.0.7-TODO-272](#DECISION-v1.0.7-TODO-272) | [v1.0.7-TODO-272](release_v1_0_7.md#todo-272) | Identity-binomial `~.` likelihood tests oversized at n = 1000 because the study feeds it logistic data: give it identity-link data (as for log-binomial), or accept the rows? |
| [DECISION-v1.0.7-TODO-233](#DECISION-v1.0.7-TODO-233) | [v1.0.7-TODO-233](release_v1_0_7.md#todo-233) | ZIP with no count above 1 is not identified: refuse the estimate with a classed warning (as the hurdle classes do), or keep it? |
| [DECISION-v1.0.7-TODO-232](#DECISION-v1.0.7-TODO-232) | [v1.0.7-TODO-232](release_v1_0_7.md#todo-232) | KK CLMM Bayesian bootstrap too slow on Cauchit / Cloglog: add weights to the native CLMM kernel, or refuse it for these links? |
| [DECISION-v1.0.7-TODO-219](#DECISION-v1.0.7-TODO-219) | [v1.0.7-TODO-219](release_v1_0_7.md#todo-219) | Calibration study: should low-yield cells (results finite in under half the replicates) fail the gate, and at what floor? |
| [DECISION-v1.0.7-TODO-218](#DECISION-v1.0.7-TODO-218) | [v1.0.7-TODO-218](release_v1_0_7.md#todo-218) | Wilcox (Hodges-Lehmann) on count / ordinal responses: how should the calibration study treat its lattice-valued truth? |
| [DECISION-v1.0.7-TODO-253](#DECISION-v1.0.7-TODO-253) | [v1.0.7-TODO-253](release_v1_0_7.md#todo-253) | Add native tolerance for inference QR first, or change the rank policy of the two design kernels in the same change? |
| [DECISION-v1.0.7-TODO-244](#DECISION-v1.0.7-TODO-244) | [v1.0.7-TODO-244](release_v1_0_7.md#todo-244) | Add a model-plus-jackknife floor to ordinal Wald, including missing-SE cases? |
| [DECISION-v1.0.7-TODO-148c](#DECISION-v1.0.7-TODO-148c) | [v1.0.7-TODO-148](release_v1_0_7.md#todo-148) | Confirm the two test expectations changed with the ordinal L-BFGS tolerance (polr reference now `y ~ w + x`; pass-through test at the ordinal tolerance)? |
| [DECISION-v1.0.7-TODO-55](#DECISION-v1.0.7-TODO-55) | [v1.0.7-TODO-55](release_v1_0_7.md#todo-55) | `betareg` calls: drop `start` (as built) or pass a complete start; and may the fallbacks' `b` drop `(phi)` (as built)? |
| [DECISION-v1.0.7-TODO-41](#DECISION-v1.0.7-TODO-41) | [v1.0.7-TODO-41](release_v1_0_7.md#todo-41) | Option matrix: three strong-effect cells fail for fixture reasons (separation, 10 clusters): change the fixture, skip on separated fits, or accept? |
| [DECISION-v1.0.7-TODO-40b](#DECISION-v1.0.7-TODO-40b) | [v1.0.7-TODO-40](release_v1_0_7.md#todo-40) | Which Python result keys should be standardized, and how should distinct matrices be named? |
| [DECISION-v1.0.7-TODO-40a](#DECISION-v1.0.7-TODO-40a) | [v1.0.7-TODO-40](release_v1_0_7.md#todo-40) | How should Python callers explicitly opt into zero-based indices during the migration release? |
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
| [DECISION-v1.0.6-TODO-305](#DECISION-v1.0.6-TODO-305) | [v1.0.6-TODO-190](release_v1_0_6.md#todo-190) | Confirm that a one-level factor next to a two-level one (`list(dose = 1, arm = 2)`) now errors |
| [DECISION-v1.0.6-TODO-291](#DECISION-v1.0.6-TODO-291) | [v1.0.6-TODO-178](release_v1_0_6.md#todo-178) | `InferenceContinKKGLMM` Wald SE near sigma_b = 0: fix the kernel's `vcov`, or accept? |
| [DECISION-v1.0.6-TODO-290](#DECISION-v1.0.6-TODO-290) | [v1.0.6-TODO-177](release_v1_0_6.md#todo-177) | Confirm KK `lambda` and `t_0_pct` allowed in the closed [0, 1] |
| [DECISION-v1.0.6-TODO-240](#DECISION-v1.0.6-TODO-240) | [v1.0.6-TODO-240](release_v1_0_6.md#todo-240) | `InferenceCountZeroInflatedNegBin` score / LR / gradient on a separated zero part (no MLE, jagged profile): refuse them (NA), compute the ridge-limit fit, or accept and document? |
| [DECISION-v1.0.6-TODO-238](#DECISION-v1.0.6-TODO-238) | [v1.0.6-TODO-238](release_v1_0_6.md#todo-238) | Ordinal KK CLMM / GLMM with no matched pair: keep the BB-only fix (sigma held at the observed fit), or also fix the point estimate (sigma = 0) or refuse? |
| [DECISION-v1.0.6-TODO-158](#DECISION-v1.0.6-TODO-158) | [v1.0.6-TODO-108](release_v1_0_6.md#todo-108) | Confirm the perfect-predictor detection's three judgment calls |
| [DECISION-v1.0.6-TODO-106](#DECISION-v1.0.6-TODO-106) | [v1.0.6-TODO-60](release_v1_0_6.md#todo-60) | Add `# checkmate-loose` opt-outs and put the explicit-defaults check in the pre-push hook? |
| [DECISION-v1.0.6-TODO-74](#DECISION-v1.0.6-TODO-74) | [v1.0.7-TODO-37](release_v1_0_7.md#todo-37) | Jackknife on `DesignFixedBlockedCluster`: implement a stratified delete-one-cluster jackknife, fix the advice, or both? |
| [DECISION-v1.0.6-TODO-43](#DECISION-v1.0.6-TODO-43) | [v1.0.7-TODO-34](release_v1_0_7.md#todo-34) | Delete the exported dead kernel `compute_coxph_rand_bootstrap_cpp`, or deprecate it first? |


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

## v1.2.0

<a id="DECISION-v1.2.0-TODO-286"></a>
### DECISION-v1.2.0-TODO-286: K-way hold-out in `DesignFixedOptimalBlocks`: exact native Ward (identical blocks), or drop the Ward step for the centroid heuristic (blocks change when n mod B != 0)?

- **TODO:** [v1.2.0-TODO-286](release_v1_2_0.md): **Remove `stats::hclust` / `cutree` from the K-way hold-out**
- **Context:** when n is not divisible by B, `solve_kway_blocks` holds out r = n mod B units before balanced
  clustering. It picks them with a Ward clustering (`hclust(dist(X), "ward.D2")`, `cutree(k = B)`), taking the units
  farthest from their Ward cluster's centroid. This is the only remaining R clustering dependency of the default
  K-way blocks.
- **Options:**
  - (a) Exact: a native Ward. Either a nearest-neighbour-chain implementation (Lance-Williams update, O(n^2) time and
    memory) or vendored fastcluster (Muellner, BSD-2 C++ core), merging ties in hclust's order. Held-out units and
    blocks are identical to today's. More code to own.
  - (b) Simpler: drop the Ward step. Pick the r held-out units with the same centroid heuristic as balanced clustering
    (e.g. the r units farthest from the overall centroid, or the leftovers of the greedy pass). No clustering code
    needed, but K-way blocks change whenever n mod B != 0, so seeded designs and pinned results move.
- **Recommendation (Claude):** (a). The default design's blocks then stay reproducible across EDI versions. The Ward
  step runs once per design build, so the extra code costs nothing at run time.
- **Raised:** 2026-12-14 by Claude (owner question on replacing anticlust / blockTools / hclust).

## v1.1.0







<a id="DECISION-v1.1.0-TODO-326b"></a>
### DECISION-v1.1.0-TODO-326b: ZINB multistart: keep a higher-likelihood fit whose zero part sits on a separation ridge (pi -> 0 in one arm or a step in a covariate), which pscl / glmmTMB miss, or prefer the best non-ridge fit?

- **TODO:** [v1.1.0-TODO-326](release_v1_1_0.md): **ZINB: a general multistart; 9% of stress fits end at a worse optimum.**
- **Context:** The multistart keeps the highest likelihood. Most of the gaps it closes are "split" suprema: the
  zero intercept goes to -infinity and a zero-part slope to +infinity, so pi -> 0 in one arm (or on one side of a
  covariate) and stays positive elsewhere. pscl and glmmTMB reach these in the stress (Xz = (1, w)), but on two
  existing goldens with a continuous zero-part covariate the native fit now goes beyond both packages:
  - `test-count-classes-estimates-match-glm-nb-and-pscl-and-zinb-kernel-reference.R`, no excess zeros (NB(3) data,
    n = 200): neg_ll 366.7646 vs pscl 367.4735 / glmmTMB 367.4732, zero part (-17.0, w +13.6, x -1.38). The class
    treatment estimate moves 0.3837 -> 0.46345, and its asymptotic CI is [0.159, 0.725].
  - `test-zinb-zip-limit-fit-also-tries-full-zinb-start.R` (weighted, n = 40): neg_ll 30.3435 vs glmmTMB 30.6103,
    zero part (323, -1184, 1378), a step in x1. The information is then singular, so the covariance is the
    pseudo-inverse on the identified coordinates. Treatment estimate -0.3388 -> -0.3127.
  Both goldens were re-pinned to the native values per DECISION-v1.1.0-TODO-321h (pscl / glmmTMB kept as a
  likelihood lower bound). Precedent: the ZIP guard (`fast_zero_augmented_poisson_cpp_guarded()`, v1.0.6-TODO-6)
  also keeps the higher likelihood when the supremum is on the ridge.
- **Options:**
  - (a) **Keep the highest likelihood (as built)**: it is the MLE by definition, and the count-part estimates stay
    finite. Treatment estimates can differ from pscl / glmmTMB, and the zero part may be unidentified (pseudo-inverse
    SEs).
  - (b) **Prefer the best non-ridge fit**: reject a candidate whose zero-part |eta| exceeds a bound (e.g. 10) for some
    row when the incumbent does not. Results match the packages more often, but the fit is then not the MLE, and part
    of the stress gap comes back.
  - (c) **Split starts only for binary zero-part columns**: avoids steps in continuous covariates; arm-level splits
    remain. Not measured yet.
- **Recommendation (Claude):** (a), with (c) worth measuring if continuous-covariate ridge fits worry the owner.
- **Raised:** 2026-12-15, Claude (ZINB multistart agent).

<a id="DECISION-v1.1.0-TODO-326a"></a>
### DECISION-v1.1.0-TODO-326a: ZINB multistart: accept its cost (about 4.4x per fit on average, 3x median, only for fits at or near a boundary), run it for every fit, or make it cheaper / opt-in?

- **TODO:** [v1.1.0-TODO-326](release_v1_1_0.md): **ZINB: a general multistart; 9% of stress fits end at a worse optimum.**
- **Context:** `fit_zinb()` (`R/EDI/src/fast_zinb.cpp`) now runs extra starts when its first fit is suspect: it ended
  at a boundary (NegBinNoZI, ZIP limit), a fitted zero probability is outside [0.0067, 0.9933] (|eta_z| > 5) for some
  row, or it did not converge. The starts are an EM-style start plus two "split" starts per zero-part column (up to 3
  columns). Each runs through the usual pipeline, and the lowest negative log-likelihood is kept; ties keep the
  first fit. Built as a judgment call (Claude, 2026-12-15): the task asked for a cheap trigger if it keeps the gap
  rate near zero, otherwise an always-on multistart.
- **Evidence (2026-12-15, the 1,016-fit stress of DECISION-v1.1.0-TODO-321f; n 20/40/100; ZIP, ZINB and NB truths;
  unweighted and Dirichlet-weighted; gaps against the better of pscl and glmmTMB, NegBinNoZI fits evaluated at pi = 0):**
  - Before: 43 fits more than 1e-4 below the reference, worst 1.02. Triggered multistart: 1, worst 0.0019 (a ZIP-limit
    fit). Always-on: the same 1. Running the starts for every fit improved no fit.
  - 55 fits changed, 51 by more than 1e-6 in likelihood, none worse. Treatment coefficients move by up to about 0.2.
  - The trigger fires on about 70% of these small-sample fits (ZIP-limit and NegBinNoZI fits are common at n <= 100).
  - Cost (bench, 200 fits, median of 15 runs): 0.84 ms -> 3.68 ms per fit on average (x4.4; median ratio 3.0, 90th
    percentile 9, worst 66). Always-on: 4.09 ms (x4.9). Interior fits away from every boundary cost the same as
    before. Explicit NegBinNoZI / ZIP refits from the first fit were also tried as candidates; they never won, cost
    about a third of the extra time, and were dropped.
  - The R-side guard `fast_zinb_cpp_guarded()` (v1.0.6-TODO-163) still refits suspect fits on top of this. It was
    not changed.
- **Options:**
  - (a) **Keep the triggered multistart as built**: about 4x on small-sample fits near a boundary, unchanged on
    interior fits. Bootstrap and randomization loops over ZINB slow down by about that factor on such data.
  - (b) **Always run the multistart**: no accuracy gain in the stress, about 10% more time than (a). It is simpler to
    describe and does not depend on a calibrated threshold.
  - (c) **Cheaper (a)**: fewer starts or a lower iteration cap (now 100 per start). In the explore runs, the EM start
    alone left 17 of 201 sampled fits short; it needs the split starts to reach 1 of 1,016.
  - (d) **Opt-in**: keep the single fit as the default and add a flag. Leaves the 4% of wrong optima in place by default.
  - Separately (any option): drop or narrow `fast_zinb_cpp_guarded()`'s extra refits, now largely redundant, once
    the rebuilt kernel is in.
- **Recommendation (Claude):** (a). It reaches the stated "near zero" gap rate, and the extra cost falls only on the
  fits that were at risk.
- **Raised:** 2026-12-15, Claude (ZINB multistart agent).

<a id="DECISION-v1.1.0-TODO-325"></a>
### DECISION-v1.1.0-TODO-325: Shared optimizers' stopping rule: replace the relative Newton-decrement test `lambda^2 <= tol (2|f| + 0.1)` by a scale-free `lambda <= 1e-6` (SE units), lower per-kernel tolerances, or leave it?

- **TODO:** [v1.1.0-TODO-325](release_v1_1_0.md#todo-325): **Audit the shared optimizers' stopping rule: fits are reported converged short of the maximum.**
- **Context:** `optimize_fixed_likelihood()` / `optimize_likelihood()` (`R/EDI/src/_helper_functions_core.h`) accept a
  point when the squared Newton decrement lambda^2 = g' H^-1 g satisfies `lambda^2 <= tol (2|f| + 0.1)`, i.e. a
  distance from the MLE of up to sqrt(2 tol |f|) standard errors. |f| grows with n and with the data's scale, so the
  accepted error grows like sqrt(n). On L-BFGS (the default of about 25 kernels and most of their classes), LBFGSpp's
  relative-decrease stop fires first and `lbfgs_finish_with_newton_decrement()` then accepts without taking the Newton
  step it has already computed. Newton fits are exact when Newton converges; their errors come from the L-BFGS
  fallback. Full analysis: [../audits/shared_optimizer_stopping_rule_audit.md](../audits/shared_optimizer_stopping_rule_audit.md).
- **Evidence (2026-12-15, 768 fits, 33 kernels, n = 50 / 500 / 5000 and a 20,000-50,000-row large-scale cell; distance to
  an R-level Newton refit with each kernel's own score and Hessian):** all fits report `converged = TRUE`. Worst
  max |theta - theta_hat| / SE at the class default (L-BFGS): <= 0.01 at n = 50, <= 0.025 at n = 500, 0.085 at
  n = 5000 (Gaussian LMM; proportional odds 0.058, Weibull frailty 0.066, cond. logit GLMM 0.056), and in the
  large-scale cell 0.25 (Gaussian LMM, response x1000), 0.13 (hurdle Poisson), 0.097 (ZIP), 0.082 (Poisson L-BFGS
  branch). Gradient norms at "convergence" up to 15-210. Kernels with their own tight finish (beta's lambda <= 1e-6
  polish, ordinal GLMM/CLMM, the Newton-only kernels) are at 1e-8 SE or better. Lowering L-BFGS `tol` to 1e-12 still
  leaves 1e-4 to 3e-4 SE and costs up to 4x (logistic GLMM). Every measured point reached lambda <= 1e-6 within 2 full
  Newton steps.
- **Options:**
  - (a) **Scale-free rule in the shared driver**: accept iff lambda <= 1e-6 (decoupled from the kernel's `tol`), letting
    the existing damped-Newton finish take the 1-2 missing steps; a lambda plateau above 1e-6 is accepted only up to
    1e-4 and flagged; the absolute `||g|| < tol` shortcut also requires lambda <= 1e-6; when H is not positive
    definite, no "converged" from the 5%-of-|f| gradient fallback (kernels certify boundary optima themselves).
    Consequences: L-BFGS estimates move to the MLE by the amounts above; cost <= 2 Hessians per L-BFGS fit (+1% to
    +35% fit time in most kernels, ~+65% for the Weibull frailty at n = 20,000); Wald z and score statistics shift by
    up to the same SE amounts, LR statistics by lambda^2 (< 0.01 at n = 5000); frozen fixtures and EDI-pinned golden
    values of every L-BFGS-default class need re-pinning (DECISION-v1.1.0-TODO-321h) in the same change; comparisons
    with external engines get closer; 17 small-n boundary / non-identified fits that are now "converged" would need
    their kernel's own boundary handling or be reported non-converged.
  - (b) Shared Newton polish after L-BFGS only (the beta fix generalised), keeping the relative rule for Newton's
    stalled / singular exits. Same numbers for L-BFGS fits; leaves the scale-dependent rule in place elsewhere.
  - (c) Lower per-kernel tolerances (e.g. 1e-10 / 1e-12). Not scale free, does not reach 1e-6 SE, up to 4x slower on
    the logistic GLMM.
  - (d) Leave the rule; document that L-BFGS estimates are accurate to about sqrt(2 tol |f|) SE.
- **Recommendation (Claude):** (a), with tol_se = 1e-6 (the beta precedent; 1e-8 is also attainable but buys nothing),
  landed as one change with the fixture re-pinning and a per-class timing check of the resampling paths.
- **Raised:** 2026-12-15 by Claude (audit for v1.1.0-TODO-325, owner request).
- **User control (added 2026-12-15, owner asked how users could set this):** any option above can be made
  user-settable, following the two existing optimizer controls (the package-wide
  `set_optimization_dispatch_policy()` and the per-object `optimization_alg` constructor argument /
  `set_optimization_alg()`):
  - Package-wide: a `convergence_tol` entry (gradient in SE units, `sqrt(g' I^-1 g)`, default 1e-6), set by
    `set_optimization_dispatch_policy(list(convergence_tol = 1e-8))`. A per-family override (e.g. only the ordinal kernels)
    would sit in the same policy list.
  - Per object: a `convergence_tol` constructor argument and `set_convergence_tol()`, as `optimization_alg` has. The
    value must enter `edi_unified_state_key()` (as `optimization_alg` does, `unified_api_verbs.R` ~L241) so that results
    computed under another tolerance are not reused, and must invalidate the object's cached fits and warm starts.
  - The same value is used by every refit the object runs (null refits, bootstrap / randomization replicates, CI
    inversion), so one setting covers the whole analysis.
  - Plumbing: one new trailing argument on each kernel family that uses the shared optimizers (about 25; signature
    change, compileAttributes + rebuild), passed to `optimize_fixed_likelihood()`. A global C++ setting would avoid the
    signature changes, but a per-object override would then need set/restore around every fit and is unsafe with
    parallel fits, so the argument is the cleaner design.
  - Validation: 1e-12 <= convergence_tol <= 1e-2; values above about 1e-4 should warn that estimates may sit a
    noticeable fraction of an SE from the MLE. `SolverDiagnostics` reports the achieved value per fit.
  - Optional: `convergence_rule = "relative"` to reproduce pre-v1.1.0 results exactly. Recommendation (Claude): no;
    `convergence_tol` covers the use cases, and the old rule's results depended on |f|.
  - Recommendation (Claude): (a) with the package-wide and per-object `convergence_tol`, default 1e-6.

<a id="DECISION-v1.1.0-TODO-324b"></a>
### DECISION-v1.1.0-TODO-324b: KK hurdle-Poisson randomization score statistic: keep its plain 7-node null fit (built), or port it to the class's adaptive rule?

- **TODO:** [v1.1.0-TODO-324](release_v1_1_0.md): **Hurdle-Poisson GLMM: the default Gauss-Hermite rule is too coarse
  and moves the point estimate**
- **Raised:** 2026-12-15, Claude (TODO-324 agent). A judgment call made while moving the class's kernel to adaptive
  quadrature.
- **Context:** `edi_randomization(statistic = "score")` on `InferenceCountKKHurdlePoissonOneLik` fits the null model
  (beta_T = 0) in `rand_score_kk_mixed.cpp` (`kk_glmm_null_unit_scores_cpp(family = "ztpoisson", n_gh = 7L)`), with
  its own plain 7-node Gauss-Hermite rule, and uses the per-unit scores of that fit as the statistic. Until now that
  was the class's own rule, so the statistic was the class likelihood's treatment score. The class's kernel is now
  40-node adaptive; the statistic was left on the plain rule.
- **Options on the table:**
  - (a) Keep it (built). The test stays exact: the null fit and the statistic use one rule, and the randomization
    distribution is computed with the same rule. Only how closely the statistic tracks the class's likelihood depends
    on it; where the plain rule is poor (large pair SD, large counts) the statistic is a cruder approximation of the
    class's score and may lose power. No results move.
  - (b) Port the `ztpoisson` family in `rand_score_kk_mixed.cpp` to the adaptive rule (the helpers in `_glmm_engine.h`
    and the exact-gradient scheme of `fast_hurdle_poisson_glmm.cpp`). The statistic becomes the class likelihood's
    score again; randomization p-values for this class move; cost per null fit rises about 4-6x (one null fit per
    test, not per draw).
- **Evidence:** `test-randomization-score-statistic-kk-mixed.R` now checks the statistic against the plain-rule
  likelihood instead of `get_hurdle_poisson_glmm_score_cpp()`; it matched the kernel's score only while both used
  7 plain nodes.
- **Recommendation (Claude):** (b), for consistency with the class's estimate; (a) is safe in the meantime.

<a id="DECISION-v1.1.0-TODO-324a"></a>
### DECISION-v1.1.0-TODO-324a: Other GLMM kernels' plain Gauss-Hermite defaults: move the Poisson GLMM and Weibull frailty to adaptive quadrature, raise the defaults, or leave them?

- **TODO:** [v1.1.0-TODO-324](release_v1_1_0.md): **Hurdle-Poisson GLMM: the default Gauss-Hermite rule is too coarse
  and moves the point estimate**
- **Raised:** 2026-12-15, Claude (TODO-324 agent), while moving the hurdle-Poisson kernel to adaptive quadrature.
- **Context:** The other random-intercept kernels still use the plain rule (nodes `sqrt(2) sigma x_k`). A quick check
  compared each at its default against the same kernel at 200 plain nodes, on KK-style matched pairs (50 and 150
  pairs; pair SD 0.5, 1, 2, 3; 3 seeds each; linear predictor 0.4 w + 0.3 x + u). The table gives the worst
  |treatment-estimate gap| / SE, the worst relative SE gap and the worst |log sigma gap|. The 200-node rule is itself
  not converged at large SDs (the hurdle check showed the plain rule still misses by about 2 SE at 200 nodes there), so
  these are lower bounds on the error at the large SDs.

  | Kernel (default) | SD 0.5 | SD 1 | SD 2 | SD 3 |
  |---|---|---|---|---|
  | Poisson GLMM (60) | 1.7e-4 SE | 0.05 SE, SE 1.1% | 1.3 SE, SE 8.6%, log sigma 0.58 | 17.5 SE, log sigma 0.47 |
  | Weibull frailty (20) | 0.014 SE | 2.4e-3 SE | 0.15 SE, SE 100% | 0.18 SE, SE 62% |
  | Ordinal CLMM / GLMM (20) | 1e-5 SE | 8e-5 SE | 0.010 SE, log sigma 0.021 | 0.13 SE, log sigma 0.22 |
  | Logistic GLMM (20) | 4e-4 SE | 1.8e-3 SE | 2.6e-3 SE | 0.021 SE |

  - Converged at the default for SD up to 1: all four. Logistic GLMM is converged up to SD 2 (binary responses carry
    little information per pair, so the posterior stays close to the prior).
  - Not converged: Poisson GLMM from SD 1 (counts make the pair posterior narrow); Weibull frailty at SD 2 and above
    (the SE is off by 60-100%); ordinal CLMM / GLMM at SD 3.
  - The clogit + GLMM kernel hard-codes 20 plain nodes for its concordant-pair logistic GLMM (no `n_gh` argument);
    like the logistic GLMM it should be converged up to SD 2. Not measured directly.
- **Options on the table:**
  - (a) Move the Poisson GLMM and Weibull frailty kernels (and optionally ordinal) to adaptive quadrature, as done for
    the hurdle-Poisson kernel (exact gradient with the centre terms; shared helpers in `_glmm_engine.h`). Results move
    where those kernels are not converged now; their reference tests need re-pinning (DECISION-v1.1.0-TODO-321h).
  - (b) Raise the plain defaults. Cheap to do, but at large SDs the plain rule does not converge even at 200 nodes and
    becomes numerically unstable past about 60 (eigenvector weights), so this only helps moderate SDs.
  - (c) Leave them; document the SD range where each default is converged.
- **Recommendation (Claude):** (a) for the Poisson GLMM and Weibull frailty, (c) for logistic and ordinal.

<a id="DECISION-v1.1.0-TODO-323e"></a>
### DECISION-v1.1.0-TODO-323e: Calibration follow-ups: block the monthly campaign while one runs and keep their gate report-only (built), or otherwise?

- **TODO:** [v1.1.0-TODO-323](release_v1_1_0.md#todo-323): **Calibration study convergence audit: gate the bias rate, fit MSE and SE-ratio, and re-run the `slower` cells at more sample sizes.**
- **Context:** a follow-up (`calibration-study.yml` input `followup_of`) is a campaign directory of its own, a chain of
  waves in the `calibration-study` concurrency group. Two chains in one group can cancel each other's pending dispatch
  (GitHub keeps one pending run per group), so a follow-up and a campaign must not run at the same time.
- **Built (2026-12-15, Claude):** the follow-up id `<date>-fu-<parent sha8>` sorts as the newest campaign, so (1) it is
  not started while the newest campaign is `running` unless `force_new`; (2) while it runs, the 18th-of-month cron
  campaign is skipped by the one-campaign guard (and starts on the next manual or monthly dispatch after it ends; a
  skipped cron is not retried); (3) nightly's `resume-calibration` resumes a broken follow-up chain. A follow-up of an
  older campaign is allowed. Its gate is re-run on the combined statistics but never fails the run (no `Gate verdict`
  step): it has no confirmation stage, so a new flag at n = 2000-5000 would be "confirmation could not run". It never
  starts the comprehensive study.
- **Options:**
  - (a) As built.
  - (b) Let the cron campaign preempt: the follow-up is marked abandoned when a campaign starts. Keeps the monthly
    cadence; a long follow-up may never finish.
  - (c) Give follow-ups a confirmation stage (5,000 fresh replicates per flagged test at its size) so their gate is a
    verdict. Costly at n = 5000 (per-replicate cost 5-25x that at n = 1000).
- **Recommendation (Claude):** (a); revisit (c) once one follow-up has shown how many flags it raises.
- **Raised:** 2026-12-15 by Claude (owner request 2026-12-15).

<a id="DECISION-v1.1.0-TODO-323d"></a>
### DECISION-v1.1.0-TODO-323d: Calibration follow-up: replicate rule, core-hour budget and cell priority (significance-first, 2,000 core-hours, as built)?

- **TODO:** [v1.1.0-TODO-323](release_v1_1_0.md#todo-323): **Calibration study convergence audit: gate the bias rate, fit MSE and SE-ratio, and re-run the `slower` cells at more sample sizes.**
- **Context:** campaign 2026-11-15-e36c7710 has 6,918 `slower` cell-metrics (size 1,948, coverage 4,731, bias 239);
  3,996 are null cells of size / coverage / bias (power cells have no true estimand at new sizes). Re-running all 697
  (class x design) units at n = 100, 400, 2000, 5000 is estimated at 15,200 single-core hours (about 4,560 shard-hours,
  roughly 12 days of the 16 free runner slots) with significance-first replicate counts.
- **Built (2026-12-15, Claude):** replicates per (unit, n) = (z_0.975 + z_0.8)^2 var / gap^2, where gap is the difference
  at n between the unit's top cell's fitted slower curve and the registry's order (both anchored at its fitted error at
  the smallest n), clamped to [1,000, 5,000]; sizes above 300 single-core seconds per replicate dropped; units by priority
  until 2,000 core-hours (`--budget-core-hours`). Default priority `significance` (smallest LR p first): on e36c7710 it
  takes 224 units / 885 unit-sizes / 909,170 replicates, 2,000 core-hours = about 600 shard-hours (1,592 planned shards,
  about 2-2.5 days), but those cells mostly have an error that does not shrink at all (a_hat near 0), so they get the
  1,000-replicate minimum and more points mainly confirm a known failure.
- **Options:**
  - (a) As built (significance-first, 2,000 core-hours).
  - (b) `--priority borderline` (largest LR p first, the verdicts most likely to change): 67 units, 268 unit-sizes,
    972,619 replicates (median 3,700 per size) for the same 2,000 core-hours.
  - (c) No budget: every unit (about 15,000-18,000 core-hours).
  - (d) Different clamps (e.g. up to 9,999 replicates, the screening range).
- **Recommendation (Claude):** (b) for the first follow-up: the measurement problem is in the close calls, not in the
  cells that fail by a mile.
- **Raised:** 2026-12-15 by Claude (owner request 2026-12-15).

<a id="DECISION-v1.1.0-TODO-323c"></a>
### DECISION-v1.1.0-TODO-323c: Gate bias at the power effects too, or keep it reported only (built)?

- **TODO:** [v1.1.0-TODO-323](release_v1_1_0.md#todo-323): **Calibration study convergence audit: gate the bias rate, fit MSE and SE-ratio, and re-run the `slower` cells at more sample sizes.**
- **Context:** power-effect bias is measured against `estimand_true` from `calibrate_study_truths.R`, a Monte Carlo
  estimate (mc_sd about 0.016 in the truth table) that is larger than an O(1/n) bias at n = 1000, and KK classes have no
  truth at all. A gate there would partly test the truth's own error.
- **Options:** (a) report only, `bias_sd_large_n` flag (built); (b) gate with the same tolerance, after recomputing the
  truths with mc_sd well below the n = 1000 tolerance (about 0.15 SD of the estimate); (c) gate now.
- **Recommendation (Claude):** (a) until the truths are tightened, then (b).
- **Raised:** 2026-12-15 by Claude (owner request 2026-12-15).

<a id="DECISION-v1.1.0-TODO-323b"></a>
### DECISION-v1.1.0-TODO-323b: Bias gate tolerance: derived from the size level (built), a fixed 0.1 SD, or the rate check alone?

- **TODO:** [v1.1.0-TODO-323](release_v1_1_0.md#todo-323): **Calibration study convergence audit: gate the bias rate, fit MSE and SE-ratio, and re-run the `slower` cells at more sample sizes.**
- **Context:** the owner asked for a rate-derived tolerance on |bias| consistent with the size / coverage levels.
- **Built (2026-12-15, Claude):** tolerance on |bias| / SD = the standardized bias that alone pushes a two-sided 5% Wald
  test to the cell's size level, with size order 2b - 1 for bias order b (a bias O(n^-b) is O(n^(1/2 - b)) in SD units and
  its size excess is about z phi(z) delta^2). For b = 1: 0.65 SD at n_eff <= 50, 0.33 at 200, 0.15 at 1000; 0 for an
  estimator unbiased by construction; 0 at the largest n for a `slower` bias verdict. Looser than the existing report-only
  flag (0.1 SD at the largest n).
- **Options:**
  - (a) As built.
  - (b) A fixed 0.1 SD at every n (stricter at small n: would fail many n = 50 MLE cells whose bias is expected).
  - (c) Gate only through the rate check (tolerance 0 at the largest n for `slower` cells; no test elsewhere).
- **Evidence:** e36c7710 re-gated with each rule: see the Amendment in `calibration_convergence_slopes.md`.
- **Recommendation (Claude):** (a): one rule for size and bias, and the bias it allows costs at most the size slack
  already allowed.
- **Raised:** 2026-12-15 by Claude (owner request 2026-12-15).

<a id="DECISION-v1.1.0-TODO-323a"></a>
### DECISION-v1.1.0-TODO-323a: Gate the MSE and SE-ratio convergence verdicts, or keep them reported only (built)?

- **TODO:** [v1.1.0-TODO-323](release_v1_1_0.md#todo-323): **Calibration study convergence audit: gate the bias rate, fit MSE and SE-ratio, and re-run the `slower` cells at more sample sizes.**
- **Context:** the owner asked for the MSE and SE-ratio fits and their expected orders; gating them was not asked.
  Every MSE / SE-ratio expectation is "assumed_default" except the quantile-regression (2/3) and design-mismatch (0)
  SE-ratio overrides and the unknowns. MSE is measured very precisely (relative SE about 4.5% at 1,000 replicates), so its
  power-law fit also picks up second-order terms (MSE = s^2/n (1 + c/n)): a `slower` MSE verdict may mean the
  higher-order term, not a defect. The SE-ratio has no data until a campaign with the new shard columns runs.
- **Options:** (a) report only (built); (b) gate the SE-ratio through a rate check (a `slower` verdict with a significant
  excess at the largest n fails); (c) gate both.
- **Recommendation (Claude):** (a) for now; reconsider (b) after the first campaign with SE columns.
- **Raised:** 2026-12-15 by Claude (owner request 2026-12-15).

<a id="DECISION-v1.1.0-TODO-321o"></a>
### DECISION-v1.1.0-TODO-321o: `compute_diagonal_inverse_entry()` on structurally singular PSD information (an exact zero LDLT pivot): keep the LDLT generalized inverse (built), or send it to the LU like indefinite information?

- **TODO:** [v1.1.0-TODO-321](release_v1_1_0.md): **Remove the silent R / external-package fallbacks**
- **Context:** Implementing [DECISION-v1.1.0-TODO-321n](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-321n) (LU branch
  for indefinite information). The first draft used the LDLT only when every D > 0 and the LU otherwise, which also
  moved positive semidefinite matrices with an exact zero pivot (an exactly duplicated or all-zero column). For those
  the old LDLT solve zeroes the null component: a generalized inverse, whose diagonal entry is the true variance of
  any coefficient that is still estimable. The LU instead gave NaN or a different arbitrary value. The ruling's own
  framing was "results change only in indefinite cases".
- **Options:**
  - (a) Built: LDLT when it succeeds with no negative D (PD or structurally singular PSD: unchanged); LU only when a
    D is negative or the LDLT reports a zero pivot with a nonzero column (indefinite). Consequence: estimable
    coefficients next to an aliased column keep their variance; a coefficient that is itself aliased keeps the old
    value 0 (a zero variance), which most callers reject through their `> 0` guard (exception: the KK conditional
    Poisson R guard `ssq_b_j >= 0` in `inference_count_KK_cond_poisson.R` ~L2068 accepts 0 and would give SE 0;
    that was already so before this change).
  - (b) LU for every non-PD matrix. Consequence: aliased coefficients become NaN (good), but estimable ones next
    to an aliased column also become NaN or a different value.
- **Evidence (2026-12-15, Claude, instrumented kernel swap of the logistic, ordinal cloglog and KK21 TUs over 236
  test files):** under (b), 20 of 917 calls in the suite took the LU branch and 16 results changed, in 5 files
  (KK21 stepwise collinearity / dispatcher tests, `test-glm-fitters-sandwich-parts.R`, `test-kk21-beta-std-lgamma.R`,
  `test-kk21-negbin-fast-digamma.R`); one test then failed:
  `test-kk21-negbin-fast-digamma.R` "KK21 negative-binomial weights preserve edge and stepwise invariants" (the
  stepwise candidate design has a constant assignment column, an exact duplicate of the intercept; weights went from
  (2.35, 0.94, 1.28) to (2.35, NA, 1.63)). Under (a) that test passes with bit-identical weights.
- **Recommendation (Claude):** (a).
- **Raised:** 2026-12-15 by Claude (compute_diagonal_inverse_entry LU-branch agent).

<a id="DECISION-v1.1.0-TODO-319"></a>
### DECISION-v1.1.0-TODO-319: `optimization_alg` on the classes that ignore it: wire it up, reject it, warn, or document?

- **TODO:** [v1.1.0-TODO-319](release_v1_1_0.md): **Make `optimization_alg` mean what it says on every class**
- **Context:** The 2026-12-14 optimizer audit (`../audits/inference_optimizer_audit.md`) found the option takes effect on only 24 of the 59 iterative
  classes, and on 3 more only on some paths. The 28 others accept and store it through the public
  `$set_optimization_alg()` setter (several also in the constructor), then ignore it. The setter still clears the
  cache and changes the unified-API state key, so results look recomputed when nothing changed. About 12 entries in
  `get_optimization_dispatch_policy()` (`R/EDI/R/globals.R`) never take effect: the five `irls` entries (Poisson,
  QuasiPoisson, RobustPoisson, FractionalLogit, PropGComp), IncidModifiedPoisson, KKCondPoissonOneLik, and the six
  ordinal `lbfgs` entries, which only match the kernel default by coincidence. So the `tune_EDI_for_this_machine`
  optimizer axis measures nothing on those classes. Also, `"newton_raphson"` means IRLS in the logistic and probit
  kernels, and Newton with an L-BFGS fallback in `optimize_fixed_likelihood()`.
  Already fixed: `InferenceSurvivalStratCoxPHRegr` (it reported L-BFGS while running Newton) and
  `InferenceCountKKGLMM` (it accepted `"irls"`, which its kernel rejects, so every fit was NA).
- **Options:**
  - (a) Wire it through wherever the kernel supports both algorithms (e.g. the ordinal KKCLMM classes, stereotype,
    KKCondAdjCat, CoxPH, DepCens, KKWeibullMarginal, ZOIB, HurdleNegBin point fit, Loggamma point fit), and make
    the setter error on classes whose solver has no choice (IRLS-only Poisson/logit kernels, GEE, Newton-only
    KKCondPoisson).
  - (b) Error on any non-default value on classes that ignore it; no new wiring.
  - (c) Warn instead of error.
  - (d) Document per class which values have an effect; change nothing.
  In every option, delete the dead policy entries, or make the base constructor apply the policy so they take effect.
- **Recommendation (Claude):** (a): an option that is accepted and then ignored is a silent bug.
- **Raised:** 2026-12-14 by Claude (optimizer audit).

<a id="DECISION-v1.1.0-TODO-318c"></a>
### DECISION-v1.1.0-TODO-318c: KK hurdle-Poisson: what should `use_rcpp = FALSE` do?

- **TODO:** [v1.1.0-TODO-318](release_v1_1_0.md): **Native C++ kernel for the `InferenceCountKKHurdlePoissonOneLik` fit**
- **Context:** The argument is documented as "use glmmTMB", but it only checks that glmmTMB is installed; every fit
  uses the same EDI likelihood either way. This predates the port. The combined likelihood (truncated-Poisson GLMM
  on pairs plus Poisson on the reservoir) is not one standard glmmTMB model.
- **Options:**
  - (a) Implement a glmmTMB path (separate fits, or a custom joint fit), as the other KK GLMM classes have.
  - (b) Document that the argument has no effect on this class and deprecate it here.
  - (c) Remove it from this class's constructor (a breaking change for callers who pass it).
- **Recommendation (Claude):** (b): there is no glmmTMB model for this likelihood, so (a) would fit a different
  model.
- **Raised:** 2026-12-14 by Claude (the port agent's report).

<a id="DECISION-v1.1.0-TODO-318b"></a>
### DECISION-v1.1.0-TODO-318b: KK hurdle-Poisson: add a guard for separated / flat matched likelihoods that the count guards miss?

- **TODO:** [v1.1.0-TODO-318](release_v1_1_0.md): **Native C++ kernel for the `InferenceCountKKHurdlePoissonOneLik` fit**
- **Context:** On KK21, n = 50, sparse counts with covariates (seed 1), there are 7 positive matched counts and
  p = 4, and the likelihood is flat in 2 directions. The class's existing guards don't catch it: the old `optim` fit
  gave -19.7 and the new one -84 or -44 (L-BFGS / Newton). This predates the port. The new kernel's
  `min_eigenvalue_information` is about 1e-14 there.
- **Options:**
  - (a) Compose `SolverDiagnostics` on this class (v1.1.0-TODO-3 rollout) with a policy that rejects a near-singular
    information matrix and a treatment-coefficient cap; the fit becomes nonestimable with a `<prefix>_<code>`
    reason. Note that the information is (p+1)x(p+1) while `b` has p entries, so the policy needs
    `check_information_dimension = FALSE` or a `reduce_information` hook.
  - (b) An ad hoc guard in the class (minimum positive matched counts per parameter, or a coefficient cap).
  - (c) Leave as is.
- **Recommendation (Claude):** (a); it is the planned rollout and needs no class-specific rule.
- **Raised:** 2026-12-14 by Claude (the port agent's report).

<a id="DECISION-v1.1.0-TODO-318a"></a>
### DECISION-v1.1.0-TODO-318a: KK hurdle-Poisson native kernel: keep the shared log-sigma barrier at the sigma -> 0 boundary, or fit the sigma = 0 limit exactly?

- **TODO:** [v1.1.0-TODO-318](release_v1_1_0.md): **Native C++ kernel for the `InferenceCountKKHurdlePoissonOneLik` fit**
- **Context:** The new kernel `fast_kk_combined_hurdle_poisson_cpp` (`R/EDI/src/fast_hurdle_poisson_glmm.cpp`) uses
  the soft log-sigma barrier of the sibling GLMM kernels while optimizing. The barrier is removed from the reported
  likelihood, score and information. When the random-intercept variance goes to 0, the fit stops at the barrier
  (log sigma about -5), while an unbarriered `optim` drifts to about -8.
- **Evidence:** On 32 boundary fixtures, against a tightly converged `optim` (reltol 1e-15): coefficients within
  4.4e-5, negative log-likelihood at most 4.8e-4 higher. Against the old default `optim`: p-values within 6e-4.
- **Options:**
  - (a) Keep the shared barrier (as built). Consistent with the sibling GLMM kernels; leaves a small likelihood gap
    on boundary fits.
  - (b) Treat the boundary specially: detect sigma -> 0 and refit the sigma = 0 limit (the plain combined
    truncated-Poisson + Poisson model) exactly.
- **Recommendation (Claude):** (a) for now: the gap is far below the sampling error. Revisit if the classifier
  (v1.1.0-TODO-3) starts flagging boundary fits on this class.
- **Raised:** 2026-12-14 by Claude (the port agent's report).

<a id="DECISION-v1.1.0-TODO-317"></a>
### DECISION-v1.1.0-TODO-317: MM robust regression: should every resampling draw run the full S-estimator search?

- **TODO:** [v1.1.0-TODO-317](release_v1_1_0.md): **C++ `method = "MM"` robust regression is now a real MM-estimator**
- **Context:** The C++ `"MM"` in `fast_robust_regression_cpp` used to be bisquare IRLS started from least squares, with the
  scale fixed at the MAD of the starting residuals. It had no S-estimator start, so it was not high-breakdown, and it
  gave a different estimator from `MASS::rlm(method = "MM")`, the `use_rcpp = FALSE` path. It now runs a
  deterministic fast-S search (Salibian-Barrera & Yohai 2006): bisquare rho, breakdown 0.5, 500 elemental starts from
  a fixed internal splitmix64 stream (R's RNG is untouched and results don't depend on thread count), and 2 refinement
  steps each. The 5 best are fully refined, then bisquare IRLS runs at c = 4.685 with the S scale fixed. This is in
  commit f0bc7378. `"MM"` is the default `method` of `InferenceContinRobustRegr` and
  `InferenceContinKKRobustRegrOneLik`.
- **Evidence:** Coefficients match `MASS::rlm(method = "MM")` within 2e-7 to 3e-5 in 17 of 18 fixtures. In the 18th
  (clean data, n = 50, p = 10) EDI found the lower S minimum. Scale matches to 3e-5, SE to 1e-6. With 30% bad
  leverage points (true slope 2), the old path gave -1.94 and the new one 2.014 (rlm: 2.014). Cost of one cold fit:
  0.014-0.24 ms before, 1.3-38 ms now; rlm takes 5-60 ms. The 400-draw rand-bootstrap kernel (n = 200, p = 4)
  went from 0.025 s to 3.1 s, and a CI inversion repeats those draws for each delta.
- **Options:**
  - (a) Keep it exact (as built): every draw runs the full search, so every draw computes the MM-estimator.
  - (b) Use fewer starts on resampling draws (e.g. 50, always including the warm start). Cheaper, but agreement with
    the full search has to be measured first.
  - (c) Let warm-started draws skip the search and refine only from the warm start. About 20x faster, but in a
    bootstrap test (n = 200, 20% leverage points) about 5% of draws stopped at a different local minimum. Their
    treatment estimates were off by up to 0.5 against a draw sd of 0.33, so this changes the estimator.
- **Recommendation (Claude):** (a). The old path was fast only because it skipped the step that makes it MM, and the
  new one is still faster than `MASS::rlm`.
- **Raised:** 2026-12-14 by Claude (the MM fix agent's report).

<a id="DECISION-v1.1.0-TODO-298d"></a>
### DECISION-v1.1.0-TODO-298d: `get_vcov()`: keep the model-based covariance (documented), make it return the covariance behind the no-argument `get_summary()` table (the default Wald sandwich on tiers 1-2), or give it a `procedure = edi_wald(se = )` argument?

- **TODO:** [v1.1.0-TODO-298](release_v1_1_0.md): **`get_summary()`: confidence intervals, public coefficient /
  vcov accessors, and a treatment row that follows the stored switches.** Plan:
  `../new_feature_plans/v1_1_0/unified_procedure_api.md` section 7 (TODO-8).
- **Context:** `get_vcov()` (no arguments; `edi_unified_get_vcov()` -> `edi_full_fit_pieces()`) returns the fit's
  model-based covariance (`full_vcov` / the fit list's `vcov`); on `InferenceContinOLS` its square-root diagonal is
  `summary(lm())`'s SEs. It was documented as "the covariance the Std. Error column of the `get_summary()` table is
  the square-root diagonal of". Since [DECISION-v1.1.0-TODO-294u](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-294u)
  (owner 2026-12-12) that column is the default `edi_wald()` sandwich (HC2, CR2 on cluster / KK-pair designs) on the
  tier-1/2 classes, so the two differ there (OLS fixture, n = 60: treatment SE 0.2544 model-based vs 0.2515 HC2).
  The roxygen was corrected on 2026-12-12 to say what `get_vcov()` returns (model-based, never a sandwich) and to
  point to `get_summary(procedure = edi_wald(se = "class_default"))` / `edi_wald(se = "HC3")`; no code changed. The
  plan's section 5 table (`unified_procedure_api.md` ~L118) says the accessors take "the same `estimate_type` /
  `edi_wald(se = )` arguments", which was not built. The sandwich matrix itself has no public accessor today.
- **Options:**
  - (a) Keep as is: `get_vcov()` is the model-based covariance, documented as such. No code change; on tiers 1-2
    `sqrt(diag(get_vcov()))` does not match the printed table, and a user who wants the robust matrix has no accessor.
  - (b) No argument, but return the covariance behind the no-argument table: the default Wald sandwich on tiers 1-2
    (`edi_unified_wald_sandwich_fit()` aligned by `edi_summary_align_vcov()`, as `edi_summary_default_robust_table()`
    already builds it), the model-based one elsewhere. Matches the table; changes `get_vcov()` on tiers 1-2, and the
    model-based matrix is then not reachable. `test-unified-api-summary-beta-rows-wald-sandwich-and-corrected.R`
    (uses `get_vcov()` as the model-based reference) needs its reference changed.
  - (c) Add `procedure = "auto"` (an `edi_wald()` spec; `"auto"` resolves as the verbs do), as the plan's section 5
    says: `get_vcov()` then matches the no-argument table by default, `get_vcov(edi_wald(se = "class_default"))` is
    the model-based matrix and `get_vcov(edi_wald(se = "HC3"))` any supported sandwich, refused with the tier's reason
    where the class does not offer it. Same test change as (b), plus refusal tests. `get_coefficients()` would take
    `estimate_type` the same way once an estimate type returns a vector.
  - (d) As (c), but with `procedure` defaulting to `edi_wald(se = "class_default")`, so today's return value is kept
    and the sandwich is opt-in; the default then still differs from the printed table on tiers 1-2.
- **Recommendation (agent, 2026-12-12):** (c): one variance estimate per object by default, the reason for 294u (b),
  and it is what the plan specified. Not implemented.
- **Raised:** 2026-12-12 by the agent updating the get_summary tests for 294u (no code change; roxygen corrected).

<a id="DECISION-v1.1.0-TODO-298c"></a>
### DECISION-v1.1.0-TODO-298c: `get_summary()` beta_j rows under a procedure with no coefficient-level version (randomization, exact, likelihood tests, jackknife, ...): the default Wald procedure (HC2 / CR2 on tiers 1-2), or the class's own model-based Wald?

- **TODO:** [v1.1.0-TODO-298](release_v1_1_0.md): **`get_summary()`: confidence intervals, public coefficient /
  vcov accessors, and a treatment row that follows the stored switches.** Plan:
  `../new_feature_plans/v1_1_0/unified_procedure_api.md` section 7 (TODO-8).
- **Context:** section 7 says a randomization procedure fills only the treatment row and the beta_j rows "fall back to
  Wald, with a footnote", and that LR / score / gradient / Bartlett are shown as Wald. It does not say which Wald. Since
  v1.1.0-TODO-294 TODO-10 the default `edi_wald()` is HC2 (CR2 on cluster / KK-pair designs) on the 18 tier-1 / tier-2
  classes, while the class's own SE is model-based. The no-argument `get_summary()` (no procedure) was the
  model-based table; since [DECISION-v1.1.0-TODO-294u](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-294u) (owner
  2026-12-12) every row of it uses the default Wald sandwich (HC2 / CR2), so (a) below matches it row for row.
- **Options:**
  - (a) The default Wald procedure, `edi_wald()` as the verbs resolve it (as built): a beta_j row under, say,
    `edi_randomization()` has the same SE / CI / p-value as the same row of `get_summary(procedure = edi_wald())`, so
    the covariate rows never depend on which procedure the treatment row used. Footnote names the Wald type.
  - (b) The class's own model-based Wald (the fit's covariance diagonal), whatever the default Wald is. Matches the
    no-argument table row for row, but a covariate row is then model-based next to an HC2 treatment row on tiers 1-2.
- **Recommendation (agent, 2026-12-12):** (a), for the same reason as 294u (b): one variance estimate per table.
  Switching is one line (`default_wald()` in `edi_summary_beta_rows()`, `R/unified_api_verbs.R`).
- **Raised:** 2026-12-12 by the agent building plan TODO-8; (a) implemented.

<a id="DECISION-v1.1.0-TODO-298a"></a>
### DECISION-v1.1.0-TODO-298a: beta_j percentile bootstrap CIs: a dedicated same-draws replicate pass (built), or keep the coefficient vector inside every bootstrap path?

- **TODO:** [v1.1.0-TODO-298](release_v1_1_0.md): **`get_summary()`: confidence intervals, public coefficient /
  vcov accessors, and a treatment row that follows the stored switches.** Plan:
  `../new_feature_plans/v1_1_0/unified_procedure_api.md` section 7 (TODO-8): "Bootstrap: percentile CIs only, from
  the same replicates (vector kept per replicate)."
- **Context:** the bootstrap worker hooks (`compute_bootstrap_worker_estimate()`, about 127 overrides, plus the
  batch kernels and the parallel chunking) return one number per replicate, so keeping the vector per replicate in the
  shared path means changing the return contract of every hook. The built alternative replays the call's own draw
  generator (same B, seed and resampling scheme: `bootstrap_sample_indices()` after `set.seed(seed)`) on a copy of the
  object and refits each resample keeping the whole coefficient vector. The treatment column of those vectors equals
  the treatment's own draws exactly (tests `test-unified-api-summary-beta-rows-bootstrap-same-resamples.R`, OLS to
  1e-10, logistic / Weibull to 1e-5), so the beta_j intervals are from the same resamples. Cost: the resamples are
  fitted a second time (serially) when `get_summary()` runs with a bootstrap procedure. Covered: the ordinary
  (multinomial) bootstrap with the raw estimate; a corrected `estimate_type` and `reimpute_missing_vals_each_resample = TRUE` fall back to Wald rows with a
  footnote. The Bayesian and m-out-of-n schemes are refused by `get_summary()` until [v1.4.0-TODO-24](release_v1_4_0.md)
  (owner, 2026-12-12), so this decision no longer decides their coverage.
- **Options:**
  - (a) Keep the dedicated pass (as built): no change to any class or to the bootstrap contract.
  - (b) Capture the vector in the shared path (the hook returns the coefficient vector with the treatment first, the
    capture environment keeps the matrix): one fit per resample, also covers the Bayesian scheme; a contract change
    over about 127 hooks, the batch kernels and the parallel chunks, tested class by class.
- **Recommendation (agent, 2026-12-12):** (a) now; (b) only if the double fitting cost matters or the Bayesian
  scheme's beta_j rows are wanted.
- **Raised:** 2026-12-12 by the agent building plan TODO-8; (a) implemented.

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

<a id="DECISION-v1.1.0-TODO-200b"></a>
### DECISION-v1.1.0-TODO-200b: Keep the Newton polish after the native L-BFGS logistic fit, and where should it live?

- **TODO:** [v1.1.0-TODO-200](release_v1_1_0.md): **Clogit reservoir logit: native kernel instead of glm.fit**
- **Context:** L-BFGS in `fast_logistic_regression_cpp` stops about 1e-5 short of the maximum, so results depend on
  the warm start. That broke `test-rand-warm-start-anchoring-nonconcave.R` (randomization draws vs fresh fits differed
  by 3e-5) and the reference tests at 1e-6. `polish_clogit_reservoir_logit()` in
  `inference_incidence_KK_cond_logit_glmm_abstract.R` adds up to 5 Newton steps, each kept only while it lowers the
  negative log-likelihood. With it, results match the old glm.fit to 1e-9. `InferenceIncidKKCondLogitOneLik` and the
  ordinal KK conditional-logit driver have the same ~1e-5 warm-start dependence.
- **Options:**
  - (a) Keep the R polish in the GLMM abstract only (as built).
  - (b) Move the polish into the C++ logistic kernel (an option, or the default after L-BFGS), so every caller gets
    warm-start-independent results.
  - (c) Tighten the L-BFGS tolerance instead of polishing.
  - (d) Drop the polish and loosen the affected tests.
- **Recommendation (Claude):** (b): numerical machinery belongs in C++, and the other callers have the same
  problem.
- **Raised:** 2026-12-14 by Claude (the v1.1.0-TODO-200 agent's report).

<a id="DECISION-v1.1.0-TODO-200a"></a>
### DECISION-v1.1.0-TODO-200a: Which reservoir rule is right for the two KK conditional-logit OneLik classes?

- **TODO:** [v1.1.0-TODO-200](release_v1_1_0.md): **Clogit reservoir logit: native kernel instead of glm.fit**
- **Context:** `InferenceIncidKKCondLogitGLMMOneLik` and `InferenceIncidKKCondLogitOneLik` maximise the same stacked
  likelihood (discordant-pair conditional logit plus reservoir logistic), and agree to about 1e-5 on ordinary data.
  Seeded KK14 runs at n = 30 found four edge-case differences:
  1. Reservoir with only one arm but varying y: the GLMM class keeps it, CondLogit drops it (seed 97: -0.118 vs
     0.884).
  2. Reservoir with constant y: the GLMM class drops it, which is correct because the MLE doesn't exist. CondLogit
     keeps it, and its intercept drifts to about +-20 to 128.
  3. When a fit fails its checks: CondLogit drops covariates and refits, with a warning; the GLMM class reports
     nonestimable.
  4. Guards: CondLogit has no cap on non-treatment coefficients (it reported -95) and no SE cap; the GLMM class has
     coefficient cap 50 and SE cap 1.25.
  So only the solver is shared; each class assembles its own data.
- **Options:**
  - (a) Align CondLogit to the GLMM class's rules (drop a constant-y reservoir, keep a one-arm reservoir, add the
    coefficient and SE caps). Keep CondLogit's covariate-dropping walk or switch it to nonestimable (sub-choice).
  - (b) Align the GLMM class to CondLogit.
  - (c) Keep both and document the differences.
- **Recommendation (Claude):** (a). CondLogit keeps a reservoir whose MLE doesn't exist, which is a bug; aligned, the
  two classes could share one fitting pipeline.
- **Raised:** 2026-12-14 by Claude (the v1.1.0-TODO-200 agent's report).

<a id="DECISION-v1.1.0-TODO-3d"></a>
### DECISION-v1.1.0-TODO-3d: Remaining direct `stats::optim()` calls: classify their stops, and should an iteration-cap or degenerate-simplex stop make the fit nonestimable?

- **TODO:** [v1.1.0-TODO-3](release_v1_1_0.md): **Diagnostics chain (`optimizer_diagnostics_report.md -> TODO-3`, the `SolverDiagnostics` component)**
- **Context:** Plan step (2) of `optimizer_diagnostics_report.md -> TODO-3` routes the direct `stats::optim()`
  calls through `edi_classify_optim_result()` (codes 0 / 1 / 10 / 51 / 52). After the 2026-12-14 ports, these remain:
  - `dep_cens_unbounded_likelihood_reason()`: BFGS on a feasibility problem for `InferenceSurvivalDepCensTransformRegr`;
    not the estimate.
  - `.fit_clayton_weibull_aft()`: BFGS, then Nelder-Mead, as fallbacks when no C++ start converges for
    `InferenceSurvivalGLMMWeibullFrailtyLoggammaOneLik`.
  - The Bayesian-bootstrap weighted fit of `InferenceCountKKCondPoissonOneLik`: BFGS (see also
    DECISION-v1.1.0-TODO-320).
  - `.fit_dep_cens_transform_model()` (`helper_survival_fits.R`): no callers, dead code.
  The KK hurdle-Poisson BFGS fit is gone (v1.1.0-TODO-318).
- **Options:**
  - (a) Classify and record every stop; make an iteration-cap (code 1) or degenerate-simplex (code 10) stop
    nonestimable only when that fit is the one reported.
  - (b) Classify and record only; never change estimability.
  - (c) Port the remaining calls to C++ first (Loggamma fallback, KKCondPoisson weighted fit), delete the dead
    helper, and classify the C++ results instead.
- **Recommendation (Claude):** (c) for the two live estimation paths, plus deleting the dead helper. Then nothing is
  left to route, apart from the feasibility check, which needs no verdict.
- **Raised:** 2026-12-13 by Claude (plan step 2; owner question noted then, restated 2026-12-14).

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

<a id="DECISION-v1.0.7-TODO-272"></a>
### DECISION-v1.0.7-TODO-272: Identity-binomial `~.` likelihood tests oversized because the study feeds it logistic data: give it identity-link data, or accept the rows?

- **TODO:** [v1.0.7-TODO-272](release_v1_0_7.md#todo-272): **`InferenceIncidBinomialIdentityRiskDiff`: covariate-adjusted
  score / LR / gradient oversized at n = 1000.**
- **Context:** campaign 2026-12-14-b0c41456 flags 45 `~.` cells at n = 1000 (score / LR / gradient size 0.09-0.16, was
  about 0.05 in 2026-11-15-e36c7710). The study draws incidence from a logistic model, so the identity-link `~.` model
  is misspecified, and with five covariates its constrained MLE sits on 0 <= X b <= 1 in about 98% of n = 1000 fits.
  That is the situation DECISION-v1.0.7-TODO-23 ruled on for `InferenceIncidLogBinomial`; the identity class was left
  out of that ruling ("would need its own identity-link dgp"). The fits are correct (they match `constrOptim`). The
  old campaign looked nominal because its kernel failed on the full model and the hardened refit silently dropped
  covariates; today's kernel reaches the full constrained MLE.
- **Options:**
  - (a) Give the class identity-link calibration data through a new `CAL_DGP_BY_CLASS` entry (for example
    `incidence_identity`: P(y = 1) = 0.5 + 0.1 eta, capped inside (0, 1); null probabilities about 0.1-0.95 on the
    study's covariates), with an effect scale and recomputed truths for the class. No package change. Same fix as
    DECISION-v1.0.7-TODO-23 / DECISION-v1.0.7-TODO-169. Consequence: the class is calibrated on data its model can
    describe, and the next campaign's rows for it are not comparable with earlier campaigns.
  - (b) Keep the logistic data and accept the n = 1000 `~.` score / LR / gradient rows (about 45 size rows, plus their
    coverage rows), citing v1.0.7-TODO-272. Consequence: the study keeps showing how the class behaves when the
    additive-risk model is wrong; the rows grow with n, so the accepted levels need refreshing per campaign.
  - (c) (a), plus a sentence in the class's documentation that with covariates on data whose risk is not linear in
    them, the boundary MLE makes the score, likelihood-ratio and gradient tests anti-conservative, worse as n grows.
- **Evidence (agent, 2026-12-15; installed EDI built from the working tree; campaign seeds; null size at 0.05):**
  FixedBernoulli@0.5, n = 1000, `~.`, 300 reps: logistic data 0.117 / 0.107 / 0.087 (score / LR / gradient), MLE on
  the boundary in 98%; identity-link data (P = 0.5 + 0.1 eta) 0.033 / 0.033 / 0.033, boundary 4%. FixedBlocking@0.2,
  n = 1000, 150 reps: logistic 0.140 / 0.113 / 0.113; identity-link 0.020 / 0.027 / 0.020. The e36c7710 kernel swapped
  in on the logistic data gives 0.050 / 0.037 / 0.037, but keeps all five covariates in only 2 of 300 reps. Details
  in the TODO.
- **Recommendation (agent):** (c): the same reasoning as DECISION-v1.0.7-TODO-23 applies, and the documentation
  sentence tells users what the study found on misspecified data.
- **Raised:** 2026-12-15, by the agent working v1.0.7-TODO-272.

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
- **Local validation (2026-12-12).** Replayed wave 63 of `2026-11-15-e36c7710` (results commit `d31748b2`) using
  `analyze_calibration_study.R --final --min-yield 0.8`, the archived `stats/`, `plan.csv` and
  `summary/convergence_summary.csv`, and the checkout's accepted ledger. The comparison uses the screening yield shares
  from the null and power summaries and counts cells already failing size or coverage only once. The 3,807 archived
  cells matching today's procedure exclusions are treatment-only stereotype (1,467), dependent-censoring transform
  randomization (558), and fractional-logit score, LR or gradient (1,782).

  | Yield floor | Archived cells below floor | After those procedure exclusions | Extra gate failures on the unfiltered archive |
  |---|---:|---:|---:|
  | 10% | 4,152 | 345 | 4,147 |
  | 20% | 4,208 | 401 | 4,203 |
  | 50% | 4,540 | 733 | 4,533 |
  | 80% | 4,709 | 902 | 4,700 |

  The report-only replay had 822 failing cells. Rerunning with `--min-yield 0.2 --gate-yield` produced 5,025,
  matching the 4,203 additional cells in the table. Even at 10%, 100 archived Kaplan–Meier median-difference
  Wald cells fall below the floor. At 20%, all 148 flagged cells for that procedure have nominal n = 50.
  These counts describe the archived fits and roster. The focused synthetic and roster tests passed locally.
- **Recommendation (agent).** Use the 50% report-only default for the next campaign. Review that campaign's report
  for unexpected low yield and quantify the cells with documented data-dependent behavior before adopting a gate.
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

<a id="DECISION-v1.0.7-TODO-253"></a>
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

<a id="DECISION-v1.0.7-TODO-244"></a>
### DECISION-v1.0.7-TODO-244: Standard errors for KK mixed models

The native count GLMM uses the larger finite model and pair-clustered CR3 SE for Wald inference.
The delete-unit jackknife is still separately selectable. Ordinal uses model information and exposes
a separate jackknife Wald procedure. Its native path can discard the estimate when the variance is
unavailable.

On eight n = 50 null fixtures per outcome, jackknife SE was larger for 3 count and 7 ordinal fits.
The largest increases were 20.2% and 14.0%, respectively. These are SE comparisons; size and
coverage need their own study. Applying the rule to ordinal Wald also adds one refit per pair.

- **A. Keep the current defaults.** Continue documenting each Wald target, including the
  separate ordinal jackknife.
- **B. Add a delete-unit jackknife floor to ordinal Wald.** A valid point estimate plus either positive
  finite model or jackknife SE suffices.
  If neither SE is usable, retain a valid point estimate and report Wald as unavailable.
  A failed or separated point fit would still be refused.

Recommendation: A for v1.0.7. In the local n = 50 study (400 trials per design), the ordinal
floor reduced null rejection from 18/400 to 8/400 in the fully paired design and from 27/399 to
10/399 on KK14. Ordinal Wald availability was identical under both rules. The study observed no case
where a usable jackknife SE could rescue a missing model SE. See the [simulation results](release_v1_0_7.md#todo-244).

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

<a id="DECISION-v1.0.6-TODO-240"></a>
### DECISION-v1.0.6-TODO-240: `InferenceCountZeroInflatedNegBin` score / LR / gradient on a separated zero part (no MLE, jagged profile): refuse them (NA), compute the ridge-limit fit, or accept and document?

- **TODO:** [v1.0.6-TODO-240](release_v1_0_6.md#todo-240) (open): **ZINB `~.` LR / score / gradient CIs are not the inversion of
  their own tests.**
- **Context:** the suite's ZINB `~.` rows are almost all on data whose zero part is separated (diamonds: 25 zero-part
  columns, the zeros are a function of the covariates; every simulated replicate is flagged `zero_part_separated`). The
  zero-part MLE does not exist; full and null fits stop at arbitrary points on the ridge. The 2026-12-15 fix (the test's
  null refit also starts from the full fit, raw kernel) removed the main cause (a cold null refit far below the ridge:
  LR rejection at beta = 0 25% -> 6%, LR disagreement 22% -> 3% on the same 67 replicates). What is left is the
  ridge itself: a null refit at some delta can beat the full fit (LR p = 1 at delta = 0 while the interval, found by a
  root search that crosses alpha nearer the estimate, excludes 0), and fresh tests at the interval's bounds need not
  give p = alpha (small separated example: p 0.17 and 1.0 at the bounds, a refit at delta = 0.375 lies 2.0 below the
  full fit's negative log-likelihood). After the fix, 107 diamonds-type replicates: disagreement LR 4.7%, score 4.7%,
  gradient 0.9%; coverage LR 0.89, score 0.87, gradient 0.91. Matching starts cannot fix this: dropping the CI's
  chained warm start left the same rows disagreeing.
- **Options:**
  - (a) refuse score / LR / gradient (and their CIs) when the fit is flagged `zero_part_separated`: NA with a
    recorded reason and the usual warning, as the zero-part coefficients already are. Most suite ZINB `~.` likelihood
    rows become NA.
  - (b) compute the ridge-limit (extended) fit in C++: find the separating direction of the zero part, fix those
    subjects' zero probabilities at 0 / 1 and maximize the rest, for the full and every null fit. A smooth profile,
    real work; the same issue exists for ZIP `~.` (v1.0.6-TODO-166) and the hurdle zero part.
  - (c) accept: document that these tests and intervals are unreliable under zero-part separation (the class
    already warns that Wald may be) and record the suite rows as known failures.
- **Recommendation (agent):** (a) for v1.0.6 (cheap, honest, consistent with the NA zero-part coefficients), (b)
  as a later TODO if the owner wants these tests on separated data.
- **Raised:** 2026-12-15, by the agent working v1.0.6-TODO-240.

<a id="DECISION-v1.0.6-TODO-238"></a>
### DECISION-v1.0.6-TODO-238: Ordinal KK CLMM / GLMM with no matched pair: keep the Bayesian-bootstrap fix only (sigma held at the observed fit), or also fix the point estimate (sigma = 0, or refuse)?

- **TODO:** [v1.0.6-TODO-238](release_v1_0_6.md#todo-238): **Ordinal KK random-effects Bayesian bootstrap CI excludes
  the point estimate in the `~1` / `~1` KK21stepwise cell.**
- **Context:** a KK design whose design formula has no covariate (the harness's `[design_formula=~1]` on KK21stepwise;
  KK14 and KK21 behave the same) forms no pair, so every random-intercept group is a singleton. The random-intercept
  variance is then not identified by within-pair correlation: for probit not at all
  (P(Y <= k) = Phi((alpha_k - eta) / sqrt(1 + sigma^2)) is a flat ridge in sigma), for logit / cloglog only through the
  link's shape. The weighted refits slid along that ridge (BB draws out to |beta_T| 25-90 on n = 80 fixtures), which put
  the percentile CI off the estimate. Built (2026-12-15): when every group is a singleton the weighted refit holds
  log sigma at the observed fit's own value (`kk_ordinal_unpaired_observed_log_sigma()`, `helper_ordinal_mixed_fit.R`);
  the point estimate, Wald, likelihood, randomization and parametric-bootstrap paths are unchanged. The point estimate
  itself is still not well defined there: on 12 seeded n = 80 no-pair fixtures the logit fit sat at the sigma -> 0
  boundary in 9, and at interior sigma in 3 with estimates 0.55, -1.14 and 17.0 (fixed-effects fit about 0.3); probit
  landed at a different point of the ridge each time (log sigma -1.02 to 0.11); KKGLMM was NA once and 2.73 once.
  In the harness rerun of the cell (KK21stepwise / diamonds / beta 0.5 / reps 1-3) the estimates were KKGLMM NA,
  9.86 and 18.4, logit NA once and cloglog 9.25 once, so 51 of 120 Bayesian-bootstrap rows stayed NA even with the fix.
- **Options:** (a) keep what is built: the BB is centred on whatever the estimate is, and ignores sigma uncertainty in
  this case only; (b) also make the no-pair point estimate the sigma = 0 (fixed-effects cumulative-link) fit, with
  log sigma fixed at the lower boundary in every path (estimate, Wald, LR/score, randomization, parametric bootstrap,
  BB); changes this cell's estimates where the fit was interior (results change, only with no pairs); (c) refuse with
  no pair (nonestimable reason, NA), since the class's conditional-on-pair estimand does not exist there.
- **Evidence:** fixture comparison in the TODO's 2026-12-15 status bullet; regression test
  `test-ordinal-kk-mixed-bayesian-bootstrap-no-pairs-holds-sigma.R`.
- **Recommendation (agent):** (b): it is the model the boundary MLE already reports in most no-pair fits, removes the
  unstable interior estimates, and keeps one model across all procedures.
- **Raised:** 2026-12-15, by the agent working on v1.0.6-TODO-238.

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

