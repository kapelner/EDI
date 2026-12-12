# Release Scope: v1.3.0 — Design Extensions and Model Diagnostics

> **Depends on:** `release_v1_2_0.md` (the merged greedy engine with
> general `prob_T`); the diagnostics half also on `release_v1_1_0.md → TODO-3`
> (`SolverDiagnostics`, the shared report surface). Release index over plans in `../new_feature_plans/` and `../bug_fix_plans/`.
> (Global ordering: see `../new_feature_plans/_master.md`.)

Written 2026-08-27 (thematic 1.x split); **amended the same day (user
decision): the theoretical-design backlog — every plan commissioned from
`missing_theoretical_design_classes_literature_audit.md` — moves to
`release_v2_0_0.md`.** What remains here are the design extensions
commissioned from the *practice* audit
(`missing_design_classes_literature_audit.md`) plus the already-approved
many-by-many family: all two-arm, one assignment per subject, on the
existing design factory.

**Retitled 2026-10-20 (user decision).** v1.3.0 now has two themes: the design
extensions above, and the `ModelDiagnostics` declaration contract plus a single pilot
family, the Incidence GLM battery (`model_diagnostics_framework.md`; moved here
from v1.1.0 `TODO-17z` via v1.2.0 `TODO-35`; **cut to Incidence-only on 2026-10-22**,
user decision, with the other eight pilot families moving to v2.0.0). The two halves are independent.

## In scope (by plan)

### Cluster-level and allocation-ratio generalizations (practice audit)
- `cluster_level_covariate_balancing_designs.md` — `cluster_col =` on
  every fixed balancing design (constrained cluster randomization,
  pair-matched clusters, matched cluster quadruplets),
  `DesignFixedClusterSaturation`, graph-cluster documentation. Design
  audit #2 (rank 1), #4, #8.
- `unequal_allocation_matching_greedy_minimization.md` — `prob_T ≠ 0.5`
  on matched / greedy designs (k-tuples or reservoir), `target_ratio` on
  sequential coins, `neyman_prob_T()` helper, per-stratum `prob_T`. Design
  audit #1. Note: the allocation-ratio-*preserving* coin rules
  (Kuznetsova-Tymofyeyev) live in the 2.0.0 classical-completions plan;
  ship the plain `target_ratio` here and the ARP variants there.

### New timing family
- `design_seq_many_by_many.md` — `DesignSeqManyByMany` + `Bernoulli` /
  `CRD` / `Blocking` / `Rerandomization` (Zhou et al. 2018) / `Atkinson`;
  TODO-1 decision batch taken in the 1.1.0 Phase 0 sitting.
  `../new_research_ideas/design_seq_many_by_many_greedy_pair_switch.md`
  follows if wanted.

### Shared visualization theme (added 2026-11-26, from v3.0.0)
- `edi_visualization_theme.md → TODO-1..4` — `theme_edi()` / `edi_palette()` and the
  `InferenceSuite` plot retrofit, pulled forward from v3.0.0 so every later plotting
  system is built on it (DECISION-v3.0.0-TODO-7; `TODO-8` below).

### Model diagnostics (added 2026-10-20)
- `model_diagnostics_framework.md → TODO-1..6` — registry-declared assumption
  checks returning typed results with pre-specified gate thresholds, one shared
  report with `SolverDiagnostics`, then the Incidence GLM pilot (6 classes).
  The other eight pilot families, the four new families (all 60 remaining
  classes) and the visualization layer are v2.0.0 (`release_v2_0_0.md → TODO-6i`).

## Implementation TODOs (dependency order)

- [ ] TODO-1: **Unequal allocation**
  `unequal_allocation_matching_greedy_minimization.md → TODO-1..5` (its
  TODO-1 route decision depends on the 1.2.0 greedy merge's `pair_mode`
  finding; ARP coins deferred to 2.0.0).
- [ ] TODO-2: **Cluster-level balancing designs**
  `cluster_level_covariate_balancing_designs.md → TODO-1..5`.
- [ ] TODO-3: **Many-by-many family** `design_seq_many_by_many.md →
  TODO-2..10` (TODO-2's shared-ingestion extraction is behavior-
  preserving under golden test).
- [ ] TODO-4: Registry / capability metadata sweep (`supports("cluster")`,
  `prob_T` capability, new `timing_family`) and the design-side vignette
  update.
- [ ] TODO-5 (moved 2026-10-20, user decision, from v1.1.0 `TODO-17z` via v1.2.0 `TODO-35`): **`ModelDiagnostics` — contract** (`model_diagnostics_framework.md → TODO-1, 2, 4, 5, 6`). Small and first; every family item below depends on it.
  - Decided 2026-11-27 (owner): hybrid registry, typed result row, Incidence GLM pilot approved, SolverDiagnostics' severity scale, every threshold user-settable; see [DECISION-v1.3.0-TODO-5](COMPLETED_DECISIONS.md#DECISION-v1.3.0-TODO-5).
  - Decided 2026-11-27 (owner): thresholds passed only as the diagnostics run's `thresholds` argument, no global option; see [DECISION-v1.3.0-TODO-5a](COMPLETED_DECISIONS.md#DECISION-v1.3.0-TODO-5a).
  - Decided 2026-11-29 (owner): Holm within each (class × formula cell) for the p-value checks; see [DECISION-v1.3.0-TODO-5b](COMPLETED_DECISIONS.md#DECISION-v1.3.0-TODO-5b).
  - Decided 2026-11-29 (owner): a p-value check fails only when its effect statistic also reaches `min_effect`; see [DECISION-v1.3.0-TODO-5c](COMPLETED_DECISIONS.md#DECISION-v1.3.0-TODO-5c).
  - Decided 2026-11-29 (owner): bootstrap and Bartlett outputs are gated with the asymptotic ones, exact tests with randomization; see [DECISION-v1.3.0-TODO-5d](COMPLETED_DECISIONS.md#DECISION-v1.3.0-TODO-5d).
  - Decided 2026-11-29 (owner): a check that errors: computability counts as a failure, assumption gates nothing; see [DECISION-v1.3.0-TODO-5f](COMPLETED_DECISIONS.md#DECISION-v1.3.0-TODO-5f).
  - Decided 2026-11-29 (owner): no Python port of `ModelDiagnostics`; see [DECISION-v1.3.0-TODO-5g](COMPLETED_DECISIONS.md#DECISION-v1.3.0-TODO-5g).
  - Decided 2026-11-29 (owner): small-n "underpowered" warning; `variance_component` warns at the zero boundary; `dependence_sensitivity` in SE units; see [DECISION-v1.3.0-TODO-5h](COMPLETED_DECISIONS.md#DECISION-v1.3.0-TODO-5h).
  - Decided 2026-11-29 (owner): computability checks read the actual randomization run, no screening redraws; see [DECISION-v1.3.0-TODO-5i](COMPLETED_DECISIONS.md#DECISION-v1.3.0-TODO-5i).
  - Owner decision pending: [DECISION-v1.3.0-TODO-5j](PENDING_DECISIONS.md#DECISION-v1.3.0-TODO-5j) (no C++ change in v1.3.0: computability checks read the R-side redraw cache, no per-redraw failure reasons?).
  - Owner decision pending: [DECISION-v1.3.0-TODO-5e](PENDING_DECISIONS.md#DECISION-v1.3.0-TODO-5e) (confirm §2B's effect statistics and default `min_effect` values).
  - **Declaration contract** (plan TODO-2): an `assumption_checks` registry field naming each check, its applicability, its implementation and its **declared gate-threshold constant** (so a selection pipeline is a pure, pre-specified function). `ModelDiagnostics$new(des_obj)` discovers applicable classes as `InferenceSuite` does; every one of the 103 classes has a declared battery (a class without one fails the completeness test; checks not yet implemented return `not_implemented`); assumption checks gate only the model-based outputs (asymptotic, Bartlett, bootstrap), computability checks gate all outputs (randomization and exact tests included); p-value checks are Holm-adjusted within each (class × formula cell) and also need a practically significant effect (`min_effect`). Results are typed (statistic, p-value or flag, severity, optional plot), never free text.
  - **Formula-grid wiring** (plan TODO-4): checks run across `~w`, `~w + .`, `~w * .` and splines, shown per cell.
  - **Shared report surface** (plan TODO-2, with `public_diagnostics_api_spec.md`): one table with `SolverDiagnostics`' rows, so a user sees "converged fine, PH violated" as one row; minimal assumption table and plain HTML (plan TODO-5; the plot layer is v2.0.0).
  - **Documentation** (plan TODO-6): vignette fronting the report-alongside-prespecified-analysis workflow, roxygen.
  - **Gate:** a toy class declares one check end to end; the report renders it with a `SolverDiagnostics` row; `no_declared_checks` and the none-tier rule are tested. **Because only one real family ships here, also test the contract against two contrasting toy-class shapes** (test-only, no shipped battery): a residual-based check that returns a plot object (the Schoenfeld shape) and a per-component check with one result per cutpoint (the Brant shape). This is what keeps the v2.0.0 families from forcing a contract redesign.
  - **Depends on:** `release_v1_1_0.md → TODO-3` (`SolverDiagnostics`). `release_v1_1_0.md → TODO-17y`'s optional assumption gate consumes these results.
- *Moved to v2.0.0 on 2026-10-22 (user decision, pilot cut to Incidence only):* the Cox, Poisson / quasi-Poisson / robust-Poisson, NB / ZINB / hurdle, ordinal, OLS / robust, Beta / ZOIB / fractional logit, GEE and GLMM batteries (previously TODO-6..8 and 10..14). Their class lists and checks are kept in `model_diagnostics_framework.md §3B` and `release_v2_0_0.md → TODO-6i`.
- [ ] TODO-6 (added 2026-10-20, user decision; sole pilot family since 2026-10-22): **Pilot battery: Incidence GLM family (logit / probit / log / identity / modified-Poisson links)** (`model_diagnostics_framework.md → TODO-3`, the only pilot family; 6 classes).
  - **Classes:** `InferenceIncidLogRegr`, `InferenceIncidProbitRegr`, `InferenceIncidLogBinomial`, `InferenceIncidModifiedPoisson`, `InferenceIncidKKModifiedPoisson`, `InferenceIncidBinomialIdentityRiskDiff`.
  - **Checks:** separation (surfacing the existing internal `EDI_SEPARATION_THRESHOLD` / `is_separated_coefficient_magnitude()` machinery as a user-visible diagnostic); calibration (Hosmer–Lemeshow-style plus calibration plots); link linearity. Log- and identity-link members additionally need a boundary check, since fitted probabilities can leave [0, 1] under those links.
  - **Known-violation recovery test:** completely separated data and a nonlinear-link truth must be flagged; for log/identity links a fit with out-of-range fitted probabilities must be flagged. Each check also gets a no-violation test at the nominal false-flag rate.
  - **Depends on:** `TODO-5` (contract).
- [ ] TODO-8 (added 2026-11-26, owner decision DECISION-v3.0.0-TODO-7; pulled forward from v3.0.0): **Shared
  visualization theme `theme_edi()` / `edi_palette()`** (`../new_feature_plans/v1_3_0/edi_visualization_theme.md →
  TODO-1..4`).
  - Build both as exported functions: `theme_edi(base_size, base_family)` on `ggplot2::theme_minimal()` (what
    `InferenceSuite` already uses, so nothing changes visually) and `edi_palette(n, type = c("arm", "sequential",
    "flag"))` with a colorblind-safe arm / flag palette (Okabe-Ito; cite it).
  - Retrofit the existing plots in the same change: `InferenceSuite`'s CI forest plot and box plot
    (`R/EDI/R/inference_suite.R` ~L3076-3210, which hard-code `scale_color_manual()` and `theme_minimal()`), and any
    other `ggplot2` call in `R/EDI/R`.
  - Add a test (or a lint in the pre-push hook) that fails when package plotting code hard-codes colors or themes
    instead of using `edi_palette()` / `theme_edi()`, so later plots cannot drift.
  - Land it before or with any new plotting code in this release (the `ModelDiagnostics` pilot, TODO-5/6), so new
    plots are built on it.
  - Docs: roxygen for both functions and a short "house style" section in the reporting vignette.
  - Done when: both functions are exported and documented, the `InferenceSuite` plots use them (visual output
    unchanged apart from the palette), and the no-hard-coded-colors check runs in CI.
- [ ] TODO-7: **Release mechanics** per `release.md`.

## Standing constraints

As 1.1.0/1.2.0: additive (the diagnostics are opt-in new objects; no existing class's results change), defaults preserved under the
numerical-equivalence rule (`cross_platform_reproducibility.md` D2; every new `cluster_col` /
`prob_T` argument defaults to today's behaviour), `define_design_class()`
for every class, kernel conventions, targeted compile only.
