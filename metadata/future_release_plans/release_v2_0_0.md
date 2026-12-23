# Release Scope: v2.0.0

> **Depends on:** `release_v1_4_0.md` (the last 1.x release; ships
> first). Release index over plans in `../new_feature_plans/` and `../bug_fix_plans/`; not new work
> of its own. (Global ordering: see `../new_feature_plans/_master.md`.)

Written 2026-08-27 (user decision: thematic split of the open backlog into
1.1.0 inference quality / 1.2.0 performance & engines / 1.3.0 design
theory / 1.4.0 response & data extensions / 2.0.0 architecture). **2.0.0
is the release for genuinely new functionality
that requires large refactorings or new architecture** — anything that
changes a core contract every class depends on (the binary `w`, the
scalar-`y`-per-subject response shape, the single-look inference
contract, the CPU-only kernel backend), or that adds a whole new response
shape. Because these change public contracts frozen at 1.0.0, 2.0.0 is
also where the deferred **breaking** changes land (public-class deletions
that 1.1.0 only soft-deprecates).

## In scope (by plan)

### Multi-arm (K > 2) designs and inference — the binary-`w` contract change

- `multi_arm_designs.md → TODO-1b..5` — integer `w` storage, `K` /
  `prob_T_vec` on `Design`, K-arm C++ kernels for every fixed and
  sequential design, lifting `DesignFixedFactorial`'s 2-cell stopgap,
  `arm_treated` / `arm_control` on `Inference$initialize()`,
  `MultiArmInference` orchestration (Bonferroni/Holm/Dunnett), demand-gated
  native K-arm inference on a parallel root, and the open research
  question of K-arm KK matching. Every class touches `w`; §7 of the plan
  notes that randomization-test validity for a two-arm contrast inside a
  K-arm mechanism is new statistical work. (TODO-1a and TODO-6 already
  shipped in 1.0.0.)
- Rides on it: factorial contrasts as named estimands (inference audit
  #13); 2^K factorial and multi-arm rerandomization (theoretical audit
  #47); K-arm Atkinson / ARM / online balancing walk / bandits (#48,
  now owned by `response_adaptive_randomization.md`'s K-arm-generalization
  sections, amended 2026-09-16 — see its TODO-7..10); rank-based k-sample
  tests (inference audit 4C #24).

### New response shapes — the scalar-`y` contract change

Each needs its own `Design$y` storage project, generator semantics in
`SimulationFramework`, and an estimand decision; the 1.1.0 Phase 0
decision batch still records the yes/no for each.

- `longitudinal_repeated_measures_response_type_report.md` — new
  `longitudinal` type (ragged `(subject, wave, y)`), `InferenceLongitudinalGEE`
  / `GLMM`. **Also the substrate for the entire deferred multi-period
  design tier** — crossover, within-subject counterbalancing,
  stepped-wedge, switchback, SMART, MRT, N-of-1/SCED (design audit Part 4D)
  — which together dominate HCI, special education, digital health, PK
  trials and marketplace experimentation. The plan's deferred
  treatment×time / unstructured-covariance (MMRM) items should be promoted
  to its first wave (inference audit #7).
- `multivariate_response_type_report.md` — K endpoints per subject;
  `InferenceMultiEndpointComposite` (per-outcome CCT via `InferenceSuite`;
  Holm/max-IUT/CCT across outcomes — "which"/"all"/"any," reported
  separately),
  extended with Romano-Wolf, Anderson q-values and summary indices
  (inference audit #8); hierarchical win ratio, cost-effectiveness ICER,
  and the nominal joint-K-vector test all ride here. **Architecture
  updated 2026-09-20:** one `Design` holds several named responses
  (`response_name_to_types`; legacy `response_type` is stored as `"default"`;
  `Inference` binds one `response_name`), so the composite runs over
  response names of one `Design`, not K `Design` objects. Stage 0 (the
  `Design` refactor) is the riskiest step and must land first.
- `multivariate_response_modeling.md` (added 2026-09-21) — **joint**
  multivariate inference: Level 1 marginal models plus a joint sandwich
  covariance (global Wald, O'Brien, max-T adjusted p-values and simultaneous
  CIs; needs per-subject influence functions from `Inference` classes) and
  Level 2 randomization-based joint inference (same `w` draw across all
  responses; Westfall-Young step-down, global joint test), plus vector-`betaT`
  simulation support. Level 3 (fully parametric joint models) is in v4.0.0.
  Builds on the multivariate report's Stages 0-2.
- `compositional_response_type_report.md` — `compositional` (n×K simplex),
  ILR → OLS wrapper, ILR-Hotelling/permutation.
- `rank_choice_response_type_report.md` — discrete choice on nominal
  machinery + conditional-logit kernel; new `ranking` shape (Plackett-Luce
  / Mallows). Conjoint / factorial-vignette / list-experiment designs
  (design audit #31, inference audit #23) are this paradigm.
- `nominal_response_type_report.md` — rewritten 2026-08-27; its recorded
  recommendation for its own TODO-1 is **no / defer indefinitely** (18 of
  20 published nominal-outcome RCTs use one-vs-rest binaries EDI already
  supports; the joint test belongs to the multivariate plan). Listed here
  only so the decision has a home; if "no", it moves to
  `../finished_features/` as a closed scoping report with the
  one-vs-rest vignette section as its sole deliverable. **That
  deliverable is not a 2.0.0 item** — ownership resolved 2026-09-06 (user
  decision) to `_master.md`'s thematic-release-split summary: it ships
  in v1.1.0, immediately alongside this TODO-1 decision
  (`release_v1_1_0.md → TODO-17d`), not here.
- `response_types_landscape_report.md → TODO-1/2/9` — landscape refresh
  after the above ship; recurrent events (Andersen-Gill / LWYY — needs a
  counting-process response; inference audit 4D #10) and functional /
  network outcomes remain unplanned even here.

### Sequential inference — the single-look contract change

- `sequential_inference.md` — `SequentialMonitor` (alpha-spending
  O'Brien-Fleming/Pocock, Bayesian monitoring via the Bayesian bootstrap,
  anytime-valid confidence sequences, sequential randomization tests) and
  the design-side analysis ledger (`record_analysis_event()`, `interim =
  TRUE` bypass of `assert_all_subjects_arrived()`). Every `Inference*`
  class today assumes the trial is over; interim looks with error-rate
  guarantees across looks are a new inference paradigm. Its 1.1.0 scoping
  (former TODO-13) still runs; implementation is 2.0.0. Group-sequential
  designs are "very common" in medicine and tech (design audit #18) — this
  is the highest-value 2.0.0 item after multi-arm.
- `streaming_inference.md` (added 2026-10-25, user decision) — a fast
  streaming estimation layer **separate from the `Inference*` classes**, with
  an estimate-only path and an estimate+stderr path; per-family capability
  tiers (`exact` / `warm_start` / `none`), batch-vs-streamed equivalence and
  speed benchmarks, and the rule that randomization and bootstrap inference
  are recomputed by the inference classes rather than streamed. It shares its state object with `SequentialMonitor` above,
  and its retained state must be serializable for `release_v4_0_0.md`'s
  shared backend. Pairs with `release_v1_1_0.md → TODO-158` (the
  `SeqOneByOneObservationalDesign` split).
- Rides on it: two-arm **response-adaptive randomization** (Thompson /
  DBCD / ERADE / CARA; design audit #5, theoretical audit 2D), which needs
  the same response-dependent replay and a new inference contract
  (adaptively-weighted AIPW / batched OLS).

### Cluster-level model-based inference — generalizing the KK-pair machinery

- `cluster_robust_inference_glmm_gee.md` (`_master.md` Phase 5Y) — a
  `ClusterRobust` SE component (CR0–CR3, Satterthwaite / Bell-McCaffrey
  df, wild cluster bootstrap) plus random-cluster-intercept GLMM and GEE
  classes for arbitrary clusters. Requires generalizing the `KKGEE` /
  `KKGLMM` components away from pair structure — the longitudinal plan's
  Stage 1 does exactly that extraction, so this lands with it. The
  design-side half (`cluster_level_covariate_balancing_designs.md`) is
  1.3.0. Medicine: GLMM 52% / GEE 16% of cluster trials; education:
  near-universal.

### Mediation — a post-treatment variable on the design

- `mediation_analysis.md` (`_master.md` Phase 5Z) — mediator column on
  `Design`, `InferenceContinMediationProduct` (product-of-coefficients
  with bootstrap / Sobel; `"indirect"` / `"direct"` / `"total"`
  estimands), later counterfactual NDE/NIE with sensitivity `ρ` and
  moderated mediation. A third stored per-subject variable class (after
  `y` and the 1.4.0 `treatment_received`) — largest gap for psychology /
  marketing users.

### Two-arm response-adaptive randomization

- `response_adaptive_randomization.md` (`_master.md` Phase 5AA`) — DBCD /
  ERADE, tempered Thompson / exploration sampling, urn RAR, CARA second
  wave, with the replay-contract extension (replay may see responses) and
  an `AdaptiveWeighting` inference component (AW-AIPW, batched OLS).
  Rides the sequential-inference implementation.

### Theoretical-design backlog (moved from 1.3.0, user decision 2026-08-27)

Every plan commissioned from
`missing_theoretical_design_classes_literature_audit.md`. These are the
designs the methodological literature benchmarks against and that EDI —
as the home of the KAK / BRT / KK lineage — should implement and compare
against; they are additive on the design factory but are treated as a
2.0.0 "modern designs" theme rather than 1.x improvements.

- `modern_covariate_balancing_designs.md` (`_master.md` Phase 5S) —
  `DesignFixedGramSchmidtWalk` (Harshaw-Sävje-Spielman-Zhang 2024, with
  the balance–robustness dial `φ` and covariance-bound accessor),
  `DesignSeqOneByOneBalancingWalk` (Arbour et al. 2022),
  `DesignSeqOneByOneARM` / `PSR` (Qin-Li-Ma-Hu),
  `DesignSeqOneByOneOnlineMIO` (Bertsimas-Korolko-Weinstein 2019, added
  2026-09-10), plus the two simulation studies (GSW vs KAK/harmonized; ARM
  vs KK14).
- `optimal_design_objective_extensions.md` (Phase 5R) — kernel-MMD
  objective (Kallus 2018), per-unit propensity / entropy-floor constraints
  (BRT / Nordin-Schultzberg / Kallus §6), `interest = "cate"` I-optimality,
  pilot-index pairing (Bai 2022) + Bai-Romano-Shaikh variance, matched
  k-tuples (Cytrynbaum), energy objective, and pilot-data tree
  stratification (Tabord-Meehan 2023, added 2026-09-10).
- `rerandomization_criterion_variants.md` (Phase 5Q) — generalized
  quadratic-form `w'Aw` (Mahalanobis / ridge / PCA / Bayesian / kernel /
  energy / user), tiers (Morgan-Rubin 2015), p-value acceptance (Zhao-Ding
  2024), min–max |t| with retained-set size `K`, pair-switching (Zhu-Liu
  2023) and MCMC samplers, Grundy-Healy concurrence diagnostic,
  `DesignFixedHadamard` (Bailey-Nelson), inference-side LDR CI / Li-Ding
  variance / studentized-FRT checks.
- `sequential_design_classical_completions.md` (Phase 5P) — tolerance
  rules (big stick, Chen, Berger maximal, block urn, Ehrenfest, ABCD),
  Smith's coin, Hu & Hu stratum weights on Pocock-Simon, allocation-
  ratio-preserving coins, `DesignFixedPermutedBlocks`, optional
  continuous-covariate minimization.
- K-arm versions of all of the above ride the multi-arm track (TODO-3);
  2^K factorial and multi-arm rerandomization (Branson-Dasgupta-Rubin
  2016) likewise.
- `../new_research_ideas/quantum_greedy_design.md` (`DesignFixedGibbs`,
  Boltzmann-sampled π(w) ∝ exp(−β f(w))) stays a research idea gated on
  simulations; if it graduates, it joins this theme — its
  randomization-test and tilted-Gaussian asymptotics are genuinely open.

### New compute backends

Moved to v4.0.0 on 2026-11-27 (owner request): `gpu_optimizations.md`,
`quantum_upgrade.md` and `npu_ai_engine_optimizations.md`, now in
`../new_feature_plans/v4_0_0/` (`release_v4_0_0.md → TODO-5`). The research idea
`../new_research_ideas/quantum_greedy_design.md` (`DesignFixedGibbs`) stays gated on
its own simulations.

### New heterogeneous-effect inference architecture

- `causal_forest_inference.md` — honest causal forests plus BART/BCF adapters,
  CATE and scalar ATE contracts, design-aware propensity/replay handling,
  frequentist forest intervals, Fisher randomization tests, bootstrap modes,
  and Bayesian posterior diagnostics. This is new statistical functionality,
  not a replacement for the existing scalar coefficient classes.

### Incidence randomization CI (risk-difference estimand family)

- `rand_ci_for_incidence.md` — implement Rigdon & Hudgens (2015)'s
  attributable-effects Bonferroni construction for the risk-difference-scale
  incidence classes, replacing the hard `stop()` stopgap
  (`incidence_randomization_cis.md`) with a real, exact, assumption-light
  randomization CI for that estimand family; other incidence estimand
  families (log-odds-ratio, risk-ratio) remain owned by
  `incidence_randomization_cis.md → TODO-17k`. Not architectural like the
  rest of this release's scope (user decision, 2026-09-16, slated here
  anyway) — no core contract changes, purely additive.

### Censored ordinal responses (bounds on the `ordinal` type)

- `censored_ordinal_response_models.md` — right-, left-, and
  interval-censored ordinal responses ("at least `moderate`", "`mild` or
  `moderate`") through the shipped `y`/`y_L`/`y_R` bounds schema, with a
  closed-interval convention on level codes. First wave is the shared
  fixed-link cumulative kernel (proportional odds, probit, cauchit, cloglog)
  plus continuation-ratio right-censoring; G-computation, partial
  proportional odds, adjacent-category/stereotype, the rank-based classes,
  the paired sign test, and KK CLMM/GLMM follow; KK GEE and KK conditional
  adjacent-category keep refusing. Changes every ordinal kernel's row
  contract from one level to a level range, but no core `Design` contract
  (user decision, 2026-10-03, slated here). Follows 1.4.0's censoring track,
  which opens the `Design` gate to non-survival types first, and must land
  after or with TODO-4's multivariate Stage 0 storage refactor.

### Shared inference backend and language boundaries — MOVED to v4.0.0

Moved out of this release 2026-09-19 (user decision: the full C++ migration,
including the native design protocol, "is not a priority whatsoever").
`migrate_EDI_into_shared_cpp_backend.md` and `more_language_bindings.md` now
live in `release_v4_0_0.md`. Nothing else in this release depends on them.

### Higher-order likelihood inference: the modified signed root r*

- v2.0.0-TODO-11 (added 2026-12-04, owner): Barndorff-Nielsen's r* for the treatment
  coefficient, the proper one-sided (and higher-order two-sided) likelihood test that
  v1.1.0-TODO-299's one-sided p-values refuse for the Bartlett variants
  (DECISION-v1.1.0-TODO-299a). New statistical machinery, not a reorganization.

### Deferred breaking changes

- `design_fixed_greedy_pair_switch_merge.md` — **deletion** of the public
  `DesignFixedGreedy` and `DesignFixedGreedyDOptimal` classes. Per the
  1.1.0 note, 1.1.0 ships `DesignFixedGreedyPairSwitch` with the
  general-`prob_T` rederivation and soft-deprecates the two old names
  (warnings, aliases); the hard deletion is a 2.0.0 item.
- `custom_rand_stat_batched_cpp_loop.md` — **Eigen-only C++ source strings**
  for `InferenceRandCustom`'s `custom_randomization_statistic_cpp` (added
  2026-10-13, user decision; option (c) of that plan's D1, see `TODO-7b`).
  v1.1.0 accepts both the legacy Rcpp-typed signature and the Eigen-typed
  `user_compiled_fns.h` signature. 2.0.0 drops the Rcpp-typed one, so every
  source string reaches the batched C++ loop.
- Any other public-contract break surfaced by the multi-arm `w` storage
  change or the response-shape work lands here, never in 1.x.

## Implementation TODOs (dependency order)

- [x] TODO-1: **Decision batch** for every gated 2.0.0 track (all eight gates ruled 2026-11-27; the compute-backend gates moved to v4.0.0); recorded in
  owning plans.
  - Split 2026-11-27 (owner request) into one pending decision per gated plan (the GPU / quantum / NPU gates moved with the compute-backends track to v4.0.0: `release_v4_0_0.md → TODO-5`):
    - Decided 2026-11-27 (owner): go: implement the multivariate response type (one `Design`, several named responses), Stages 0-3, then multivariate Levels 1-2; see [DECISION-v2.0.0-TODO-1a](COMPLETED_DECISIONS.md#DECISION-v2.0.0-TODO-1a).
    - Decided 2026-11-27 (owner): go: implement the longitudinal / repeated-measures response type (substrate for cluster-robust GLMM / GEE and the multi-period designs); see [DECISION-v2.0.0-TODO-1b](COMPLETED_DECISIONS.md#DECISION-v2.0.0-TODO-1b).
    - Decided 2026-11-27 (owner): go on the multi-arm track (`multi_arm_designs.md → TODO-1b, 1c, 2..5`); the K-arm KK matching question stays a research item, settled by simulating both K-way non-bipartite and recursive pairwise matching before its implementation; see [DECISION-v2.0.0-TODO-1c](COMPLETED_DECISIONS.md#DECISION-v2.0.0-TODO-1c).
    - Decided 2026-11-27 (owner): go, with the plan's recommended answers: closed-interval bounds on level codes (as `rms::Ocens`); its canonical-form rules; native kernels with `rms::orm` / `tram::Polr` as test oracles only; first wave Tier 1 plus TODO-12 and TODO-17; refuse the parametric bootstrap under censoring; see [DECISION-v2.0.0-TODO-1d](COMPLETED_DECISIONS.md#DECISION-v2.0.0-TODO-1d).
    - Decided 2026-11-27 (owner): first wave = DBCD / ERADE (plan TODO-2) and Thompson / exploration sampling with burn-in and caps (TODO-3); replay may see responses (the contract change); after sequential inference; see [DECISION-v2.0.0-TODO-1e](COMPLETED_DECISIONS.md#DECISION-v2.0.0-TODO-1e).
    - Decided 2026-11-27 (owner): defer until the multivariate, longitudinal and censored-ordinal response types ship; the log-ratio-transform route is the starting point if pursued; see [DECISION-v2.0.0-TODO-1f](COMPLETED_DECISIONS.md#DECISION-v2.0.0-TODO-1f).
    - Decided 2026-11-27 (owner): defer until the multivariate, longitudinal and censored-ordinal response types ship; see [DECISION-v2.0.0-TODO-1g](COMPLETED_DECISIONS.md#DECISION-v2.0.0-TODO-1g).
    - Decided 2026-11-27 (owner): no: nominal is not implemented as a response type; do its TODO-1b instead (a one-vs-rest recode vignette section); see [DECISION-v2.0.0-TODO-1h](COMPLETED_DECISIONS.md#DECISION-v2.0.0-TODO-1h). Amended the same day: a true multinomial response type goes to v4.0.0 (`release_v4_0_0.md → TODO-6`).
- [ ] TODO-2: **Audit-commissioned 2.0.0 plans** (owning plans written
  2026-08-27; each TODO-1 is a decision):
  - [ ] TODO-2a: `cluster_robust_inference_glmm_gee.md → TODO-1..5` —
    after TODO-4's longitudinal Stage 1 extraction.
  - [ ] TODO-2b: `mediation_analysis.md → TODO-1..5` — after 1.4.0's
    `treatment_received` plumbing pattern.
  - [ ] TODO-2c: `response_adaptive_randomization.md → TODO-1..10` — after
    TODO-5 (sequential inference); TODO-4 there is the replay-contract
    change. TODO-7..10 (added 2026-09-16) are the K-arm generalization —
    fulfilling theoretical-audit item #48 — and additionally depend on
    TODO-3's multi-arm track (specifically `multi_arm_designs.md →
    TODO-1c, 2`).
- [ ] TODO-3: **Multi-arm track** `multi_arm_designs.md → TODO-1b, 1c, 2,
  3, 4, 5` in that order.
- [ ] TODO-4: **Longitudinal response type** (first, because it is the
  substrate for cluster GLMM/GEE and the multi-period design tier), then
  **multivariate** (`multivariate_response_type_report.md` Stages 0-3, then
  `multivariate_response_modeling.md` Levels 1-2 → TODO-2..4), then
  **compositional**, then **rank/choice**; nominal only if its TODO-1
  overturns the recorded recommendation.
- [ ] TODO-5: **Sequential inference** implementation from the 1.1.0
  scoping output; then two-arm RAR on top.
- [ ] TODO-5b: **Theoretical-design backlog** (two-arm; K-arm variants
  after TODO-3), in this order:
  - [ ] TODO-5b-i: `sequential_design_classical_completions.md → TODO-1..7`
    (ARP coins together with 1.3.0's `target_ratio`).
  - [ ] TODO-5b-ii: `rerandomization_criterion_variants.md → TODO-1..6`.
  - [ ] TODO-5b-iii: `optimal_design_objective_extensions.md → TODO-1..7`
    (shares the kernel with 5b-ii; k-tuples jointly with 1.3.0's
    unequal-allocation route; TODO-7 is the 2026-09-10 stratification-tree
    addition).
  - [ ] TODO-5b-iv: `modern_covariate_balancing_designs.md → TODO-1..6`
    incl. the two simulation studies (TODO-6 is the 2026-09-10 online-MIO
    addition).
- ~~TODO-6: Compute backends~~ — **moved to v4.0.0 (`release_v4_0_0.md → TODO-5`) on 2026-11-27**, owner
  request, with its three go/no-go gates (DECISION-v4.0.0-TODO-5a/5b/5c); the plans moved to
  `../new_feature_plans/v4_0_0/`.
- [ ] TODO-6b: **Causal forest and Bayesian tree inference**
  `causal_forest_inference.md → Phase 0..6` — stabilize the HTE estimand and
  capability contract, ship the randomized-design forest path, then add
  design-aware randomization/bootstrap modes and BART/BCF posterior adapters.
- ~~TODO-6c: Shared C++ inference backend~~ — **moved to v4.0.0**
  (2026-09-19); see `release_v4_0_0.md`.
- ~~TODO-6d: Additional language bindings~~ — **moved to v4.0.0**
  (2026-09-19); see `release_v4_0_0.md`.
- [ ] TODO-6e: **Sample-splitting / data-carving model selection for
  `InferenceSuite`** (added 2026-08-30): `sample_splitting_model_selection.md
  → TODO-1..6` — an honest-by-construction alternative to the
  `combined_evidence$pval`/Wilkinson/model-averaging/Holm-BH summaries (all
  1.x): split enrolled subjects into a selection set and a confirmation set,
  pick the winning model on the selection set only, then test only that
  winner on the confirmation set at full, uncorrected alpha. No combination
  formula needed, at the real cost of confirmatory power (less data) and a
  genuinely new two-phase fitting workflow. Needs real `Design`-level
  splitting support, particularly thorny for sequential matching-on-the-fly
  designs (a post-hoc row filter can break their own within-half balance
  guarantees) — this is why it's 2.0.0 scope rather than an additive v1.x
  item like its sibling plans. Stage 1 (plain splitting) is the tractable
  first cut; Stage 2 (data carving, Fithian/Sun/Taylor 2014) is gated on
  Stage 1's measured power cost.
- [ ] TODO-6f: **SHELVED**: `e_value_safe_testing.md`. Nothing remains here; the plan doc is
  kept as a record, not an active item.
  - Decided 2026-09-09 (owner): shelved (plan TODO-1 answered "no"); see [DECISION-v2.0.0-TODO-6f](COMPLETED_DECISIONS.md#DECISION-v2.0.0-TODO-6f).
- [ ] TODO-6g: **MOVED to v1.1.0 → `TODO-17z`**; see TODO-6i below for the
  per-class rollout ledger that stays in v2.0.0.
  - Decided 2026-09-05 (owner): checks are in-sample, so the contract and pilots ship in 1.x (v1.1.0-TODO-17z); see [DECISION-v2.0.0-TODO-6g](COMPLETED_DECISIONS.md#DECISION-v2.0.0-TODO-6g).
- [ ] TODO-6i (added 2026-09-10, user decision): **`ModelDiagnostics`
  full-roster rollout + visualization** — `model_diagnostics_framework.md
  → TODO-7..8`. The pilot is the
  Incidence GLM family (v1.3.0), so this item also owns the other eight
  pilot families, each with its own known-violation recovery test: Cox,
  Poisson / quasi-Poisson / robust-Poisson, NB / ZINB / hurdle, ordinal
  (Brant exempt for continuation-ratio), OLS / robust, Beta / ZOIB /
  fractional logit, GEE, GLMM (54 classes), plus the four new families (6
  classes). TODO-7 extends the pilot to the remaining 60 of the 66
  `likelihood_tier != "none"` classes (verified against
  `public_api_inventory.csv`; four new families beyond the pilot: Weibull
  parametric survival, dependent-censoring transform, conditional logistic
  matched-set, quantile regression joint-likelihood), plus documents the
  36 `likelihood_tier = "none"` classes that correctly get no battery.
  TODO-8 is the visualization layer the pilot's own TODO-5 never detailed:
  one `ggplot2` diagnostic plot per check type, HTML embedding in the
  shared report row, optional `plotly`/`DT` interactivity. Depends on the
  declaration contract (`release_v1_3_0.md → TODO-5`) and the Incidence pilot
  actually landing first.
  - Decided 2026-10-22 (owner): pilot cut to the Incidence GLM family (v1.3.0); the other eight families are here; see [DECISION-v2.0.0-TODO-6i](COMPLETED_DECISIONS.md#DECISION-v2.0.0-TODO-6i).
- [ ] TODO-6j (added 2026-09-10, user decision): **`DesignDiagnostics`
  (new)** — `design_diagnostics_framework.md → TODO-1..7`. The design-side
  sibling `model_diagnostics_framework.md` itself flagged as out of scope:
  a registry-declared, per-design-family battery (baseline "Table 1" with
  a hard no-significance-testing rule; SMD/Love plots; eCDF balance
  overlays; the randomization/permutation distribution visualized via the
  existing `draw_ws_according_to_design()` replay contract; propensity
  overlap for `DesignObservational*` only; match/cluster structure
  diagnostics visualizing the existing Grundy-Healy concurrence statistic,
  theoretical audit item #43; sequential accrual-balance-over-time), with
  the same ggplot2/HTML/plotly/DT reporting layer as TODO-6i, reused not
  duplicated. Meant to become one combined pre-analysis report with
  `ModelDiagnostics` (design realized as expected → models trust
  themselves → here's what they estimate). No structural dependency on
  TODO-6i beyond sharing that reporting layer.
- [ ] TODO-6k (added 2026-09-10, user decision; corrected same day from
  an initial v1.2.0 target since that release's own theme is explicitly
  "no new statistical functionality" and this is reporting/UX, but it
  fits better alongside its two diagnostics siblings here): **`InferenceSuite`
  interactive reporting** — `inference_suite_interactive_reporting.md →
  TODO-1..6`. `DT::datatable()` for the existing (often 40+ row) HTML
  results table, sortable/filterable, same data
  `run_all_inference_format_html_table()` already builds;
  `plotly::ggplotly()` wrapping the existing CI forest plot and
  box-and-whisker panel for hover-to-inspect. Both `Suggests`-gated,
  `interactive = FALSE` default reproduces today's exact static output
  bit-for-bit. This is the retrofit TODO-6i/6j's own plans already
  cross-referenced ("the natural place to retrofit the same interactivity
  onto `InferenceSuite`'s existing static HTML tables") — formally scoped
  here rather than left as an aspirational note.
- ~~TODO-6h: `ModelSelection` Phase B — response-type coverage only~~ — **moved to v1.4.0
  (`release_v1_4_0.md → TODO-21`) on 2026-11-27**, owner decision; see
  [DECISION-v2.0.0-TODO-6h](COMPLETED_DECISIONS.md#DECISION-v2.0.0-TODO-6h).
- [ ] TODO-6l (added 2026-09-16, user decision): **Incidence randomization
  CI, risk-difference estimand family** — `rand_ci_for_incidence.md →
  TODO-1..7`. Independent of every other TODO in this list; additive, no
  ordering dependency.
- [ ] TODO-6m (added 2026-10-03, user decision): **Censored ordinal
  responses** — `censored_ordinal_response_models.md → TODO-1..22`.
  Decision-gated: its TODO-1 (go/no-go, the closed-interval bounds
  convention, native kernels vs delegation, first-wave membership) joins
  TODO-1's batch. Its TODO-3 (explicit censoring refusals on the ordinal
  classes that have none) must merge before its TODO-2 opens the `Design`
  gate. Depends on 1.4.0's censoring track (`release_v1_4_0.md`, "Censoring
  on the other scalar types") and on TODO-4's multivariate Stage 0 storage
  refactor; otherwise independent of this list.
- [ ] TODO-7: **Breaking changes** — greedy-class deletion; any contract
  breaks accumulated from TODO-3/4, each with a documented deprecation
  path from 1.x.
- [ ] TODO-7b (added 2026-10-13, user decision): **Eigen-only source strings
  for the custom randomization statistic** — option (c) of
  `custom_rand_stat_batched_cpp_loop.md`'s D1. Drop the Rcpp-typed
  `(NumericVector y, IntegerVector w[, IntegerVector dead])` source-string
  signature of `custom_randomization_statistic_cpp`. Every source string
  then uses the `user_compiled_fns.h` Eigen convention and the batched
  C++ loop. Pre-compiled Rcpp functions and R functions stay supported on
  the R loop.
  - **Deprecation path (last 1.x release):** a warning on Rcpp-typed sources
    that shows the equivalent Eigen signature, plus a migration-guide entry
    (`TODO-9`).
  - **Depends on:** `release_v1_2_0.md → TODO-31`, which ships the Eigen
    source form and the batched kernel.
  - Then delete the legacy branch of the signature detection in
    `install_stat_cpp()` and update the roxygen `@param`.
- [ ] TODO-8: **Landscape refresh** `response_types_landscape_report.md`
  after TODO-4.
- [ ] TODO-9: **Release mechanics** per `release.md`, including a
  migration guide for every 1.x → 2.0.0 break.

## Standing constraints

`define_inference_class()` / `define_design_class()` for every class;
kernel conventions per `sexp_removal_rcppeigen_conversion_spec.md`;
targeted compile only. Unlike 1.x, default reproduction of the prior
release (the numerical-equivalence rule, `cross_platform_reproducibility.md` D2) is **not** required where a
contract deliberately changes —
but every such change must ship with a deprecation shim in the last 1.x
release and a migration note.

- [ ] TODO-10 (added 2026-11-10, owner): **Native C++ tests for this release's core additions.**
  - Plan: `../new_feature_plans/v2_0_0/native_cpp_tests_v2_0_0.md`, the follow-on to `release_v1_0_7.md` TODO-12.
  - Every C++ addition to the `EDI_CORE_ONLY` core in this release lands with its `cpp_tests/` target in the same
    change.
  - Each target builds from a minimal source subset (the CLAUDE.md whitelist).

- [ ] TODO-11 (added 2026-12-04, owner; from DECISION-v1.1.0-TODO-299a): **Barndorff-Nielsen's modified signed
  likelihood root r* for the treatment effect: one-sided p-values, two-sided p-values and CIs with higher-order
  accuracy.**
  - Why: v1.1.0-TODO-299 (`../new_feature_plans/v1_1_0/unified_procedure_api.md` §4b) offers one-sided p-values from
    the signed root r = sign(β̂ − δ) √LR, whose one-sided error is O(n^-1/2), and refuses them for the
    Bartlett-corrected LR variants: a Bartlett factor fixes the χ² mean of LR (two-sided error O(n^-2)) but not the
    O(n^-1/2) mean bias of the signed root, so a signed Bartlett root is no better one-sided than r. The one-sided
    analogue is r* = r + (1/r) log(u / r), standard normal to relative error O(n^-3/2) in the moderate-deviation range
    (Barndorff-Nielsen 1986, 1991).
  - Scope:
    - The nuisance-parameter (covariates, intercept, dispersion) version for a scalar interest parameter β_T, with u
      from Skovgaard's (1996) approximation, which needs only the observed and expected information and score
      covariances at the full and constrained fits, so it fits EDI's existing likelihood-test machinery (the
      constrained null fits of the LR CI search); Fraser–Reid tangent-exponential u where Skovgaard's is unavailable
      (continuous responses only).
    - First wave: the GLM-family likelihood classes that already have LR and score tests (OLS, logistic, Poisson,
      negative binomial, beta, Weibull), then Cox (partial likelihood: whether r* applies is to be checked; refuse
      until shown).
    - Discrete responses: r* is approximate there (lattice effects); document, and compare with the exact tests where
      they exist.
    - Delivered as a spec value, `edi_asymp(test = "r_star")`, through the v1.1.0-TODO-299 verbs: one-sided and
      two-sided p-values and CIs by inversion, registered per class in the §4c class-support table; the r* `"auto"`
      default is a later owner question.
    - Refused where the likelihood is not the model for the data dependence (KK matched designs, clustered designs
      with independence likelihoods), under the same guards the LR test uses.
  - Numerics in C++ (owner rule, 2026-12-02); R only validates and dispatches.
  - Tests and oracles: `likelihoodAsy::rstar()` / `rstar.ci()` (Pierce & Bellio) and the `hoa` bundle (`cond`,
    `marg`) as test-only references; textbook examples from Brazzale, Davison & Reid (2007); a calibration-study check
    of one-sided size at small n against r and the Wald test.
  - Rd, REFERENCES.md (Barndorff-Nielsen 1986, 1991; Skovgaard 1996; Fraser, Reid & Wu 1999; Brazzale, Davison & Reid
    2007), NEWS.
  - Needs: a plan file (`../new_feature_plans/v2_0_0/`) before building; v1.1.0-TODO-299 (the spec API) first.
