# Release Scope: v1.4.0 — Response and Data Extensions

> **Depends on:** `release_v1_3_0.md`. Last 1.x release before 2.0.0.
> Release index over plans in `../new_feature_plans/`. (Global ordering:
> see `../new_feature_plans/_master.md`.)

Written 2026-08-27 (thematic 1.x split). **Theme.** Everything that adds
information *to the data a design carries* or extends an existing
response type's semantics without introducing a new response shape:
censoring bounds on continuous / count / proportion outcomes, a cause code
and cure fraction on survival outcomes, a treatment-received column
(encouragement designs), a moderator role for a covariate, missing
outcomes, and the survival quantile-regression estimator. Also the
one hard field-name break already decided by the user (`dead →
uncensored`), placed here so it ships in the same sweep as the new
`event_type` column, and the sequential-inference scoping that prepares
2.0.0.

## In scope (by plan)

`wilcox_hl_kernel_hoisting.md` (added 2026-08-30; `→ TODO-1..6`; see
`TODO-11e` below) — exact, bit-identical hoisting inside the live Wilcoxon–HL
randomization kernel.

`ridit_kernel_level_slots.md` (added 2026-08-30; `→ TODO-1..5`; see
`TODO-11f` below) — bit-identical level-slot precomputation in the ridit
randomization and bootstrap kernels.

`kk_signed_rank_hoisting.md` (added 2026-08-30; `→ TODO-1..5`; see
`TODO-11g` below) — bit-identical rank hoisting in the KK matched-pair
signed-rank randomization kernel.

`rerandomization_objective_vals_gemm.md` (added 2026-08-30; `→ TODO-1..5`;
see `TODO-11h` below) — GEMM accumulation and whitened Mahalanobis scoring in
the rerandomization objective kernel (tolerance-equal; ranking caveat).

`small_kernel_hoists_batch.md` (added 2026-08-30; `→ A..D, TODO-E`; see
`TODO-11i` below) — four small independent kernel hoists (greedy Gram
matrix, ordinal `y_slot`, Cox bootstrap ordering, shared GH rule).

### Survival-model extensions (one plumbing sweep)
- `../finished_features/v1_0_0/interval_censored_survival_response.md → TODO-29`
  — the **`dead → uncensored` rename** (R, C++, Python binding; hard break,
  user decision 2026-08-19). Do it in the same sweep as:
- `competing_risks_response.md` — `event_type` cause code on `survival`;
  cause-specific Cox / log-rank recode wrappers; Aalen-Johansen CIF
  difference, Gray's test, RMTL; Fine-Gray via `cmprsk` delegation (native
  counting-process Cox kernel deferred to a later kernel spec). Decision-
  gated; v1 = exact/right-censored only.
- `cure_fraction_survival_inference.md` — `InferenceSurvivalMixtureCureWeibull`
  (+ optional promotion-time variant) via the `estimand` axis;
  `flexsurvcure` delegation first, native kernel second. Decision-gated.
- `interval_censored_survival_response_type_report.md → second wave` (if
  decided yes) — NPMLE/Turnbull Cox-analogue, stratified `icenReg`,
  current-status estimator (new implementation plan; do not reopen the
  finished one).
- `survival_quantile_regression.md` — custom self-consistent EM censored
  QR + KK IVWC/OneLik; approved design with three recorded open risks,
  each to be closed by a test before export.
- `full_glmm_for_weibull_frailty.md` — Weibull-frailty classes generalized
  from pairs to k-strata; `allow_k_wise_groups` opt-in (depends on the
  rename).

### Censoring on the other scalar types
- `censored_continuous_response.md` — generalizes the `y_L`/`y_R` bounds
  schema to `continuous`; Tobit kernel inside OLS; Lin / `crq` / robust /
  KK variants.
- `censored_count_response.md` — censored Poisson/NB; binned counts.
- `betaregscale_duplication.md` — interval-censored beta regression with
  variable dispersion.
- `semi_continuous_response_type_report.md` (if decided yes) — hurdle
  log-normal / gamma on the `continuous` type (no new enum).

### New per-subject data roles
- `encouragement_design_cace.md` — `treatment_received` column;
  `InferenceAllCACEWald`, `InferenceContin2SLS` / `Incid2SLS` (uses the
  1.1.0 HC-robust helper).
- `treatment_covariate_moderation.md` — `moderator =` with
  `"interaction"` / `"subgroup"` estimands and the forest-plot table.
- `missing_outcome_handling.md` — missing-outcome representation, Lee /
  Manski bounds, multiple-imputation wrapper with Rubin's rules, IPW for
  attrition, tipping-point sensitivity.

### Preparation for 2.0.0
- `sequential_inference.md → TODO-1..5` — the **scoping** (design-side
  ledger audit, public-accessor targeting, decision on 2.0.0 vs later);
  implementation is `release_v2_0_0.md → TODO-5`.
- `nominal_response_type_report.md → TODO-1b` (the one-vs-rest recode
  vignette section) is **not** a v1.4.0 item — ownership was resolved
  2026-09-06 (user decision) to `_master.md`'s thematic-release-split
  summary, which places it in v1.1.0 alongside the TODO-1 decision that
  gates it (`release_v1_1_0.md → TODO-17d`). Removed from this file's
  scope; a prior draft of this bullet was one of three files independently
  claiming it.

### Moved in from v1.1.0, 2026-09-06 (lighten-1.1.0 pass, user decision)

Off-theme for v1.1.0's inference-quality-plus-CPU-performance release;
each is a new estimand, a new estimator family, or a corrections-track
item beyond the shared-machinery core that gates nothing else there.

- `l1_l2_penalties_all_likelihood_paths_report.md → TODO-2, TODO-4`,
  `median_bias_correction_likelihood_paths_report.md → TODO-3..4`,
  `modified_profile_likelihood_report.md → TODO-2..4`, and
  `bootstrap_calibrated_lr_report.md → Difficult-tier work` (if its
  TODO-1.7 said yes) — the corrections track's tail beyond Firth; see
  `TODO-14` below. Joined 2026-12-06 (owner) by `release_v1_1_0.md → TODO-5`'s
  steps 2–4 (bias corrections, the shared-cumulant score/gradient/Bartlett
  batch, Firth), now TODO-14 steps 2–4; only the `estimate_type` step stays
  in v1.1.0.
- `kk_beta_regression_one_lik_derivation.md → TODO-1..10` — see `TODO-15`
  below.
- `small_estimand_additions.md → TODO-1..7` — see `TODO-16` below.
- `marginal_estimand_report.md → TODO-10` (NegBin mixture marginal
  estimand) — see `TODO-17` below.
- `wilkinson_combined_pval.md → TODO-1 (gate), TODO-3..4` (the formal
  r-th-order-statistic test; Stage 1's `vote_fraction` field stayed in
  v1.1.0 as `TODO-17n`) — see `TODO-18` below.

## Implementation TODOs (dependency order)

- [x] TODO-1: **Phase 0 decisions** for this release's gated items (done 2026-11-27).
  - Decided 2026-11-27 (owner): go on all five (competing risks, cure fraction, the interval-censored second wave, semi-continuous first wave, Weibull frailty beyond pairs via a `DesignFixedBinaryMatch` opt-in); see [DECISION-v1.4.0-TODO-1](COMPLETED_DECISIONS.md#DECISION-v1.4.0-TODO-1).
- [ ] TODO-2: **Survival plumbing sweep** — the `dead → uncensored` rename
  and `competing_risks_response.md → TODO-2` (Wave 0: `event_type`
  storage, replay, save/load) in one pass over the 31 `Surv()` sites and
  `get_effective_dead()`; golden bit-for-bit for every existing survival
  class with `event_type = 1`.
- [ ] TODO-3: **Competing risks Waves 1–3a** `competing_risks_response.md
  → TODO-3..5`; Wave 3b kernel and `SimulationFramework` (`→ TODO-6..8`)
  may trail into 2.0.0.
- [ ] TODO-4: **Cure fraction** `cure_fraction_survival_inference.md →
  TODO-2..6`.
- [ ] TODO-5: **Weibull-frailty k-strata** `full_glmm_for_weibull_frailty.md
  → TODO-1..40`.
- [ ] TODO-6: **Interval-censored second wave** (decided yes 2026-11-27, DECISION-v1.4.0-TODO-1) — new
  implementation plan, then execute.
  - [ ] Route `InferenceSurvivalCoxPHRegr`'s left- / interval-censored path through the new engine (added
    2026-11-30, owner request). Once the native semiparametric interval-censored PH engine of
    `interval_censored_survival_response_type_report.md` section 3 exists, `generate_mod_icen()` fits with it instead of
    `icenReg::ic_sp(model = "ph")`, and `icenReg` is removed from that path. Gains: an SE from the engine's own
    information matrix instead of `ic_sp`'s 200 internal bootstrap refits (slow, with RNG draws of its own; see
    `new_feature_plans/v1_0_5/algorithm_choice_audit_catalog.md`), and with it the generalized-inverse SE check of
    [DECISION-v1.0.7-TODO-240](COMPLETED_DECISIONS.md#DECISION-v1.0.7-TODO-240), so the treatment-only divergence rule
    can apply on this path too (until then the path follows
    [DECISION-v1.0.7-TODO-240b](COMPLETED_DECISIONS.md#DECISION-v1.0.7-TODO-240b): estimate kept, SE NA). Done when: CoxPH on left- /
    interval-censored data calls no `icenReg` function, its estimates match `ic_sp` on the existing interval-censored
    reference tests within tolerance, and `test-coxph-icen-extreme-coefficients-guard-reference.R` is updated to the
    ruled divergence rule.
- [ ] TODO-7: **Survival quantile regression** — implementation plan
  (writing-plans step), then execute with the three risk-closing tests.
- [ ] TODO-8: **Censoring track** `censored_continuous_response.md →
  TODO-1..12` → `censored_count_response.md → TODO-1..14` →
  `betaregscale_duplication.md → TODO-2..12`; then `semi_continuous →
  TODO-2..6` (decided yes 2026-11-27, DECISION-v1.4.0-TODO-1).
- [ ] TODO-9: **Encouragement / CACE** `encouragement_design_cace.md →
  TODO-1..4`.
- [ ] TODO-10: **Moderation** `treatment_covariate_moderation.md → TODO-1..5`.
- [ ] TODO-11: **Missing outcomes** `missing_outcome_handling.md → TODO-1..5`.
  When this ships, follow up on the CRAN Task View MissingData proposal
  (#6 in `marketing_plans/cran_task_view_proposals.md`). That issue was to
  be filed before this release, with the missing-outcomes limitation stated
  up front (owner, 2026-10-07). Post a short comment on it saying what
  outcome handling shipped and in which version. Posting is outward-facing,
  so get the owner's go-ahead first.
- [ ] TODO-11b: **Model-averaged point estimate/CI for `InferenceSuite`**
  (added 2026-08-30, moved here from v1.1.0 by user decision):
  `model_averaged_estimand_report.md → TODO-1..5` — a model-averaged point
  estimate/CI across `InferenceSuite`'s applicable models (Buckland, Burnham
  & Augustin 1997 variance formula, Akaike or inverse-variance weights),
  complementing the existing Cauchy combination-test `combined_evidence$pval`
  and `wilkinson_combined_pval.md`'s vote-count/order-statistic work (both
  v1.1.0) with an actual reportable number instead of another existence
  test. Stage 1 (within one estimand group) is additive with no new
  dependency; Stage 2 (across estimand groups, e.g. different link
  functions) depends on the already-shipped `set_estimand("marginal_*")`
  machinery. Independent of every other item in this release.
- [ ] TODO-11c: **Multiplicity-adjusted `results_table`** (added
  2026-08-30): `multiplicity_adjusted_results_table.md → TODO-1..5` — Holm
  (FWER, valid under arbitrary dependence, no calibration audit needed) and
  Benjamini-Hochberg (FDR, gated on a PRDS calibration check under this
  package's actual dependence structure) adjustment applied directly to
  `results_table`'s raw p-values, estimand-grouped by default. Answers a
  different question from `combined_evidence$pval`/TODO-17n's vote-count and
  IUT work (both v1.1.0) and this release's TODO-11b model-averaging: not
  "is there evidence anywhere/most/everywhere" or "what's the best single
  estimate," but "which *specific* rows survive correction." Thin wrapper
  over `stats::p.adjust()` — no new statistical machinery for the Holm half;
  independent of every other item in this release.
- [ ] TODO-11d: **Selective (post-selection) inference for
  `InferenceSuite`** (added 2026-08-30): `selective_inference_post_selection.md
  → TODO-1..6`, scoped to Phase 0 + a single pilot class
  (`InferenceContinOLS`) — the technically strongest honest answer to "I
  looked at k models and picked the best one," deriving p-values/CIs
  already valid conditional on the selection event (PoSI, Berk et al. 2013,
  or data carving, Fithian/Sun/Taylor 2014) without sacrificing data to a
  split, unlike TODO-6e in `release_v2_0_0.md`. Substantially heavier lift
  than TODO-11b/c (per-model-class derivation, not a generic wrapper);
  deliberately scoped narrow here (one pilot class) so the real
  implementation cost is known before deciding whether broader rollout
  stays v1.4.0-tractable or moves to 2.0.0 alongside TODO-6e's data-carving
  stage. Coordinate Stage 0's selection-statistic decision with TODO-6e's
  (same underlying question). **Update (2026-09-05):** the design-based
  route in this plan — the rejection-sampled conditional randomization
  test (`→ TODO-7`) — is unblocked by `ModelSelection` Phase A moving to
  v1.1.0 (`release_v1_1_0.md → TODO-17y`) and ships as that item's
  stretch sub-item (f) if Phase A lands with margin, else here with the
  polyhedral pilot. Stage 0 should reuse Phase A's provenance object as
  the selection record rather than defining its own.
- [ ] TODO-11e: **Wilcoxon–HL randomization kernel hoisting** (added
  2026-08-30, user decision): `wilcox_hl_kernel_hoisting.md → TODO-1..6`.
  The live `compute_wilcox_hl_distr_parallel_cpp` (`src/fast_wilcox_hl.cpp`)
  re-sorts `y_t`/`y_c` every replicate although `y` is fixed (sort the
  index order once; partitioning in that order yields sorted groups, and
  the δ-shift is monotone so this holds for `δ ≠ 0` too), mallocs two
  vectors per replicate inside the `omp for` (hoist per-thread as
  `ridit_distr_parallel.cpp:132` does), and bisects the HL median to
  floating-point exhaustion (~53 O(n) counting passes) when stopping once
  the bracket holds a single realised difference (~10–14 passes) and
  warm-seeding from the previous replicate (~6–10) give the identical
  snapped answer. All four changes are exact — the test contract is
  `identical()`, not a tolerance. Expected 3–4× on the Wilcoxon
  randomization distribution at `n = 500`. No dependencies.
- [ ] TODO-11f: **Ridit randomization kernel level slots** (added
  2026-08-30, user decision): `ridit_kernel_level_slots.md → TODO-1..5`.
  `compute_ridit_distr_parallel_cpp` (`src/ridit_distr_parallel.cpp`) has a
  hoisted fast path only for `reference = "pooled"`; the default
  `"control"` rebuilds the reference ridit map from scratch every
  replicate (`:94` — partition, copy, sort, unique, n binary searches).
  Precompute the sorted level set and each subject's level slot once; per
  replicate count the reference arm in O(n) (or by subtraction from the
  fixed total), build present-level scores with the identical cumulative
  loop, fill absent levels by the existing interpolation rule in O(K), and
  accumulate the treated mean in subject order so the result is
  bit-identical (`identical()` test contract). Same for the bootstrap
  sibling. Expected ~8–10× at `n = 500`. No dependencies.
- [ ] TODO-11g: **KK signed-rank kernel rank hoisting** (added 2026-08-30,
  user decision): `kk_signed_rank_hoisting.md → TODO-1..5`. The
  fixed-matching fast path of `compute_matching_wilcox_distr_parallel_cpp`
  (`src/fast_kk_wilcox_parallel.cpp:151-183`) re-sorts the pairs by `|diff|`
  and reassigns average ranks every replicate, plus three mallocs inside
  the `omp for`; at `δ = 0` the absolute pair differences, ties, ranks, and
  `all_zero` flag are permutation-invariant — only the signs flip with
  which member is treated. Hoist them once exactly as the file already does
  for the reservoir (`:129-142`); per replicate one O(m) pass. Bit-identical
  (ranks are multiples of 0.5, so the sum is exact in any order;
  `identical()` test contract). Expected ~4–5× on the pair component. No
  dependencies.
- [ ] TODO-11h: **Rerandomization objective scoring via GEMM + whitening**
  (added 2026-08-30, user decision):
  `rerandomization_objective_vals_gemm.md → TODO-1..5`.
  `compute_objective_vals_cpp` (`src/rerandomization_helpers.cpp`)
  accumulates the treated-arm covariate sums for `r` draws in a scalar
  O(r·n·p) triple loop with a branch per (subject, draw) — really one GEMM
  `indicTs · X` — and then evaluates the Mahalanobis form unwhitened with
  bounds-checked `Rcpp` indexing, O(p²) per draw, while its sibling
  `rerandomization_search_cpp` in the same file already whitens once and
  uses `squaredNorm()`. Replace with an Eigen GEMM, Cholesky-whiten `X`
  once (the sibling's balanced-`n/2` form cannot be reused verbatim since
  this function takes arbitrary `n_T` per draw), O(p) per draw. Expected
  5–15×. **Tolerance-equal, not bit-identical**, and the values are ranked
  to select allocations — a documented reproducibility change at exact
  objective ties; tests compare values to 1e-10 and selected allocations on
  well-separated fixtures. No dependencies.
- [ ] TODO-11i: **Small kernel hoists batch** (added 2026-08-30, user
  decision): `small_kernel_hoists_batch.md → A1..A3, B1..B2, C1..C3,
  D1..D2, TODO-E`. Four independent items: (A) `design_fixed_greedy.cpp`
  exhaustive Mahalanobis mode — hoist `G = MᵀM` and `g = Mᵀd` so each pair
  scores in O(1) instead of O(p), behind an `n²·8 ≤ 64 MB` guard
  (tolerance-equal; final `w` tested on separated fixtures); (B)
  `ordinal_fixed_link_helpers.h:163` — cache `y_slot` at construction
  instead of an O(K) scan per observation per L-BFGS iteration, as
  `fast_negbin_regression.cpp:71` already does (bit-identical); (C)
  `fast_coxph_regression.cpp:1129` — order each bootstrap draw by a
  counting pass over the parent's rank permutation instead of a
  comparison sort (tolerance-equal: risk-set summation order within tie
  groups may change); (D) unify the four duplicated Gauss–Hermite rule
  constructions on `_glmm_engine.h`'s and cache by `n_gh` — ~1 % of a GLMM
  fit, done for deduplication not speed (bit-identical once the copies
  are confirmed identical). No dependencies.
  - See also (research triage, 2026-11-19): Eigenvalues-only GH nodes plus recurrence log-weights, in the shared cached GH rule (`gauss-hermite-nodes#43925959437.1`).
- [ ] TODO-12: **Sequential-inference scoping** `sequential_inference.md →
  TODO-1..5`. (The nominal vignette section that used to be bundled here
  is not v1.4.0 scope — see the In-scope note above; owned by
  `release_v1_1_0.md → TODO-17d`.)
- [ ] TODO-13: **Release mechanics** per `release.md`, including the
  rename's migration note (the only 1.x-era break).

- [ ] TODO-14: **Corrections track** (steps 5–8 moved from
  `release_v1_1_0.md → TODO-5` on 2026-09-06, lighten-1.1.0 pass, user
  decision; steps 2–4 followed on 2026-12-06, owner: "move Firth, Cox-Snell
  and Cordeiro-McCullagh, exact Bartlett ... to a later place", with the
  score and gradient corrections that share Bartlett's cumulant machinery).
  Builds on v1.1.0's `estimate_type` axis and the verbs' `fit` argument
  (DECISION-v1.1.0-TODO-5i), and on `SolverDiagnostics`
  (`release_v1_1_0.md` TODO-3) for Firth. Plans in `../new_feature_plans/v1_4_0/`.
  1. (stays in v1.1.0: the `estimate_type` axis, built.)
  2. `bias_correction_cox_snell.md → TODO-2..5` +
     `cordeiro_mccullagh_bias_correction_report.md → TODO-2..4` (one
     project: shared `X'WX` helper, Easy-tier GLMs first; a new
     `estimate_type` value `"cox_snell"`). Gate: each plan's TODO-1
     ([DECISION-v1.4.0-TODO-14b](PENDING_DECISIONS.md#DECISION-v1.4.0-TODO-14b)).
  3. the higher-order test-correction batch in order:
     `score_correction_cordeiro_ferrari.md → Phase 0..5` (anchor), then
     `gradient_correction_lemonte.md → Phase 0..4`, then
     `likrat_correction_bartlett.md → exact-rollout TODO-2` (shared
     cumulant machinery built exactly once). Gate for the exact-Bartlett
     rollout: [DECISION-v1.4.0-TODO-14c](PENDING_DECISIONS.md#DECISION-v1.4.0-TODO-14c).
  4. `firth_penalties_report.md → TODO-2..5` as `fit = edi_firth()` +
     `l1_l2_penalties_all_likelihood_paths_report.md → TODO-3` (joint
     semantics recorded once in both plans). Gate:
     [DECISION-v1.4.0-TODO-14a](PENDING_DECISIONS.md#DECISION-v1.4.0-TODO-14a).
  Then —
  5. `l1_l2_penalties_all_likelihood_paths_report.md → TODO-2` then
     `→ TODO-4` (the L1/L2 path itself, after step 4's joint-semantics
     note with Firth),
  6. `median_bias_correction_likelihood_paths_report.md → TODO-3..4`
     (only after Firth shipped),
  7. `modified_profile_likelihood_report.md → TODO-2..4`,
  8. `bootstrap_calibrated_lr_report.md → Difficult-tier work` (if
     TODO-1.7 said yes).
  None of these gate anything else; they are additional corrections
  beyond the shared-machinery core.
  - Owner decision pending: [DECISION-v1.4.0-TODO-14a](PENDING_DECISIONS.md#DECISION-v1.4.0-TODO-14a) (implement Firth at all?).
  - Owner decision pending: [DECISION-v1.4.0-TODO-14b](PENDING_DECISIONS.md#DECISION-v1.4.0-TODO-14b) (implement the Cox-Snell / Cordeiro-McCullagh bias corrections at all?).
  - Owner decision pending: [DECISION-v1.4.0-TODO-14c](PENDING_DECISIONS.md#DECISION-v1.4.0-TODO-14c) (extend exact Bartlett beyond `InferenceContinKKOLSOneLik`?).
- [ ] TODO-15: **KK one-stage Beta-regression estimator** (moved from
  `release_v1_1_0.md → TODO-15b` on 2026-09-06):
  `kk_beta_regression_one_lik_derivation.md → TODO-1..10` — TODO-1
  (prototype validation) first; TODO-2/TODO-3 (glmmTMB-reuse cheap path +
  its golden tests) ship before TODO-4/TODO-5 (the from-scratch
  Gauss-Hermite backend and its `OneLik` class), mirroring
  `InferenceContinKKGLMM`'s own `use_rcpp` history. Additive; may run in
  parallel with every other track once its own KK-migration dependency
  (see the plan's `Depends on` header) is met.
- [ ] TODO-16: **Small estimand additions** (moved from
  `release_v1_1_0.md → TODO-17c` on 2026-09-06):
  `small_estimand_additions.md → TODO-1..7` — Hedges' g, win odds /
  Brunner-Munzel across all six types, Mantel-Haenszel OR/RD,
  non-inferiority / equivalence conveniences, unconditional QTE, log-link
  QMLE / Gamma-log for continuous non-negative `y` (inference audit #6,
  #11, #17–#20). Each sub-item independent.
- [ ] TODO-17: **NegBin mixture marginal estimand** (moved from
  `release_v1_1_0.md → TODO-17f` on 2026-09-06):
  `marginal_estimand_report.md → TODO-10` — extend
  `set_estimand("marginal_mean_diff"/"marginal_ratio")` to
  `InferenceCountZeroInflatedNegBin` and `InferenceCountHurdleNegBin`.
  Needs a rederived truncated-NegBin mean formula (the Poisson shortcut
  does not generalize) and confirmation of the NegBin
  joint-information-matrix shape before the same
  `define_inference_class(components = "MarginalEstimand")` conversion
  the Poisson concretes already used. Independent of other items;
  schedule alongside TODO-16 if convenient.
  Added 2026-11-19 (owner, from v1.0.6-TODO-149 item (4)): plain
  `InferenceCountNegBin` has no `set_estimand` either; extend the same
  marginal estimands to it (its marginal mean is the ordinary log-link
  mean, so it can follow the Poisson g-computation helper once the NegBin
  information-matrix shape is confirmed). Until then, all three NegBin
  classes stop with the classed `edi_estimand_not_supported` error from
  the `Inference` root's `set_estimand()`.
- [ ] TODO-18: **Wilkinson r-out-of-k combined-evidence test, Stage 2**
  (moved from `release_v1_1_0.md → TODO-17n` on 2026-09-06):
  `wilkinson_combined_pval.md → TODO-1 (gate), TODO-3..4` — the formal
  r-th-order-statistic test, gated on deciding whether its
  bootstrap/permutation null-calibration cost (no closed-form result
  exists under arbitrary dependence, unlike CCT) is worth it. Stage 1's
  `vote_fraction` field already shipped in v1.1.0.

- [ ] TODO-21 (moved 2026-11-27 from `release_v2_0_0.md → TODO-6h`, owner decision
  [DECISION-v2.0.0-TODO-6h](COMPLETED_DECISIONS.md#DECISION-v2.0.0-TODO-6h)): **`ModelSelection` Phase B —
  response-type coverage** (`model_selection_framework.md → TODO-9`). Roll `ModelSelection` and the
  selection-inclusive randomization test out to the response types the v1.1.0 pilot did not reach (count,
  proportion, survival, ordinal): wire its grid / criteria / reporting layer to the per-tier criteria and per-type
  g-computation / scoring rules that already exist, using Phase A's fold machinery (`resolve_resampling_unit()`)
  and randomization-test machinery. Nothing design-specific is left to build (design coverage is Phase A).
  - **Depends on:** `release_v1_1_0.md → TODO-17y` (Phase A) shipping first.
  - Suggestion (not part of the ruling): build the survival part with or after this release's survival data
    changes (`dead` -> `uncensored`, the `event_type` column), so it is not built twice.
  - History (from the v2.0.0 entry): narrowed 2026-09-05 when Phase A moved to v1.1.0, and again 2026-09-06 when
    the design-family extension moved into v1.1.0-TODO-17y; the selection-inclusive test never needed `Design`-level
    fold / split substrate, and this plan's CV-fold need (no leakage across linked units in a realized dataset) was
    never the same problem as sample splitting's (`release_v2_0_0.md → TODO-6e`).

- [ ] TODO-24 (added 2026-12-12, owner ruling): **`get_summary()` intercept and covariate (beta_j) rows under the Bayesian
  and m-out-of-n bootstraps.**
  - What: `get_summary(procedure = edi_bootstrap(weights = "bayesian"))` and `edi_bootstrap(m = )` raise
    `edi_unsupported_procedure` (reason `beta_j_bootstrap_bayesian_not_built` / `beta_j_bootstrap_m_out_of_n_not_built`)
    on a class with a full coefficient fit, until this TODO. The verbs (`compute_se()`, `compute_ci()`) still work.
    v1.1.0-TODO-298 built the ordinary bootstrap's beta_j rows only.
  - How: replay the call's weight / subsample draws (the same B, seed and scheme as the treatment's) on a copy of the
    object and keep each replicate's whole coefficient vector, as `edi_summary_bootstrap_coefficients()` does for the
    multinomial resamples; or, if [DECISION-v1.1.0-TODO-298a](PENDING_DECISIONS.md#DECISION-v1.1.0-TODO-298a) is ruled
    (b), the coefficient vector comes from the shared worker hook.
  - Done when: both schemes give percentile beta_j rows whose treatment column equals `resampled_draws()`, and the
    refusal test `test-unified-api-summary-beta-rows-bootstrap-same-resamples.R` is replaced by the same-resamples checks.

- [x] TODO-25 (added 2026-12-15, owner; moved from `../new_feature_plans/v1_1_0/unified_procedure_api.md` TODO-12,
  v1.1.0-TODO-299; closed 2026-12-15, done in v1.1.0, DECISION-v1.1.0-TODO-299as as amended): **Remove the unified-API
  defunct stubs and defunct-argument errors.** Both halves were done early, in v1.1.0: the method stubs
  (`edi_defunct_procedure_method`) and then the `edi_defunct_argument` errors (owner: "those argument errors also go in
  v1.1.0"). A removed argument is now an ordinary unknown-argument error; the migration map and the NEWS migration
  table still name every replacement. See
  [DECISION-v1.1.0-TODO-299as](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-299as).

## Standing constraints

As the other 1.x releases, with one exception recorded here: the `dead →
uncensored` rename is a deliberate break with a migration note; every
other default reproduces 1.3.0 under the numerical-equivalence rule
(`../new_feature_plans/v1_1_0/cross_platform_reproducibility.md → Release-to-release
equivalence`).

- [ ] TODO-19 (added 2026-11-10, owner): **Native C++ tests for this release's core additions.**
  - Plan: `../new_feature_plans/v1_4_0/native_cpp_tests_v1_4_0.md`, the follow-on to `release_v1_0_7.md` TODO-12.
  - Every C++ addition to the `EDI_CORE_ONLY` core in this release lands with its `cpp_tests/` target in the same
    change.
  - Each target builds from a minimal source subset (the CLAUDE.md whitelist).

- [ ] TODO-20 (added 2026-11-19, owner): **Cheap bootstrap CI type (Lam 2022).**
  - A new opt-in bootstrap interval, ψ̂ ± t_{B,1−α/2}·S with S² = (1/B) Σ_b (ψ*_b − ψ̂)², valid with very few
    resamples (B ≈ 5–10, even B = 1). It is a different interval from the existing percentile, BCa and
    bootstrap-t intervals (wider at small B), not a faster way to compute them, so existing defaults are unchanged.
  - Target users: classes whose refits are expensive (GLMM, survival, ordinal), where B = 501 is impractical.
  - Also cover the subsampling / m-out-of-n variant (Lam's cheap subsampling), and track the Studentized Cheap
    Bootstrap (He, Lam & Yan, arXiv 2606.25968, 2026) as the companion to the (θ*, se*) studentized path.
  - Validate coverage against the B = 501 percentile, BCa and bootstrap-t intervals in the A/B harness before
    shipping.
  - Refs: Lam (2022), "A cheap bootstrap method for fast inference", arXiv 2202.00090; Lam & Liu (ICML 2023)
    finite-sample coverage bounds.
  - Source: algorithm research run 43925959437, findings `nonparametric-bootstrap-distribution#43925959437.1`
    and `subsampling-m-out-of-n#43925959437.1` (both triaged as "not a speedup"; the owner kept the idea as a
    feature).

- [ ] TODO-22 (added 2026-12-11, Claude, owner request; companion to the corrections track, v1.4.0-TODO-14): **Two more
  information choices for the score test: the outer product of the scores, and the information at the full MLE.**
  - What: `edi_asymp(information = )` offers "fisher" (expected), "observed" and "adaptive" (Fisher if the class
    exposes it, else observed); `edi_asymp(variance = "robust")` gives the Kent (1982) / Boos (1992) sandwich score
    test on the classes that support it. Not offered:
    - `information = "opg"`: the empirical (outer-product, BHHH) information, the sum over units of each unit's score
      times its transpose at the null fit. Needs only first derivatives, so it is available wherever the per-unit C++
      scores of v1.1.0-TODO-294 are; usually the noisiest in small samples, so it should not become a default.
    - Evaluation point: the information at the full (unrestricted) MLE instead of the null fit (a "hybrid" score
      statistic). The score stays at the null fit; only the scaling moves.
  - With nuisance parameters every choice enters through the partial information of the treatment coefficient
    (I_bb - I_be I_ee^-1 I_eb), as the existing choices do.
  - How: new schema values (`information = "opg"`; an evaluation-point argument such as `information_at = c("null",
    "full")` on `edi_asymp()` for the score test and score CI), registry-declared per class, numerical machinery in C++
    next to the existing information extraction; the defaults do not change (DECISION-v1.0.6-TODO-215a: "fisher" for the
    score test).
  - Depends on: v1.1.0-TODO-299 (unified API, done), v1.1.0-TODO-294 (per-unit C++ scores), v1.1.0-TODO-306 (expected
    information exported where it was mislabelled).
  - Done when: both choices are offered on every class with per-unit scores / an information matrix, refused cleanly
    elsewhere, with a size / power comparison against "fisher" and "observed" on a few small-n classes recorded in the
    docs.

- [ ] TODO-23 (added 2026-12-11, Claude, owner ruling [DECISION-v1.1.0-TODO-311c](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-311c)):
  **Expected information for the Weibull AFT score test.**
  - What: `InferenceSurvivalWeibullRegr`, `InferenceSurvivalGLMMWeibullFrailtyNormalOneLik` and
    `InferenceSurvivalGLMMWeibullFrailtyLoggammaOneLik` run the score test on the observed information and over-reject
    at small n (n = 50, ~20% censoring: 0.127 / 0.083 / 0.087 vs LR 0.080 / 0.053 / 0.073; v1.1.0-TODO-311 audit,
    `../new_feature_plans/v1_1_0/score_test_information_audit.md`). v1.1.0 documents this and points to LR.
  - How: derive the expected information conditional on the observed censoring times (Type-I-censoring Fisher
    information, an incomplete-gamma term per subject) in C++, export it as the spec's `fisher_information`, offer
    `"fisher"` and make it the default if a size check confirms it; check whether it carries over to the two frailty
    classes (the frailty integral may block a closed form).
  - Registry (v1.1.0-TODO-313, owner request 2026-12-12): the new expected information sets the class's
    `expected_conditioning = "covariates_and_censoring"` in `EDI_INFERENCE_INFORMATION_PROVENANCE`
    (`inference_class_registry.R`; reserved for it, no class uses it yet) with `fisher = "expected"`, which is what
    makes `"fisher"` offered.
  - Done when: the Weibull score test's null size at n = 50 is within MC error of nominal, or the attempt and why it
    failed are recorded; the v1.1.0 doc caveat is updated to match.
