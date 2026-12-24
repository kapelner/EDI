# Release Scope: v1.1.0

> **CRAN (2026-09-24, user decision):** the first CRAN submission is **v1.0.2**,
> not v1.1.0; 1.0.0 and 1.0.1 were GitHub-only. This release follows the CRAN
> submission. `R/EDI/cran-comments.md` describes 1.0.2.

> **Depends on:** `release_v1_0_0.md` (the contract freeze ships first; every
> plan below is additive on top of the frozen substrate), plus the in-scope
> plans listed below — like the 1.0.0 file, this document is the release
> index that batches them, not new work of its own. (Global ordering: see
> `_master.md`; this file draws the next release line across it.)

Written 2026-08-17, user decision. **v1.1.0 is defined as "everything
currently open in `new_feature_plans/` that is not inside the v1.0.0 release
line"** — the entire additive backlog in one release, superseding
`release_v1_0_0.md → TODO-5`'s earlier guess that 1.1.0 would be only a small
first wave (estimate/estimand + the Easy-tier bias corrections).

Amended 2026-08-23 (user decision): `performance_profiling_and_upgrades.md`
— the native-kernel performance record, moved from
`audits/perf_experiments.md` on 2026-08-22 and extended with a forward-looking
audit plan (§8, TODO-132..179: measurement infrastructure, generated-code and
assembly-level audits, vectorization/compiler levers, allocator/layout,
OpenMP/BLAS/fork parallelism, algorithmic work such as adaptive quadrature,
R-layer and end-to-end profiling, a bare-metal/AWS session) — is written into
the v1.1.0 scope as a second kernel/perf lane, `TODO-4b` below.

> **Amended 2026-08-27 (user decision): thematic release split.** The
> "everything open goes into 1.1.0" rule below is **superseded**. The open
> backlog is split across **five** release files by one rule — **1.x =
> improvements on the current codebase plus simple additions on the
> existing architecture and the six scalar response types; 2.0.0 =
> genuinely new functionality requiring large refactorings or new
> architecture** — and the 1.x releases are grouped by theme:
>
> | Release | Theme | File |
> |---|---|---|
> | **1.0.5** | **Bug fixes and hardening, no new capability** — split out of v1.1.0 on 2026-09-23 (user decision) so audit-found correctness bugs and pre-existing-feature fixes ship without waiting on v1.1.0's Phase 0 decisions: the pre-1.1.0-audit-wave randomization-CI/kernel fixes (affine reuse, dead-kernel wiring, information-inverse guards, the Cox-scale CI audit, the Weibull-frailty optimizer stability fix, the reusable-bootstrap-worker fix), and every `comprehensive_tests`-CSV-audit-found bug from 2026-09-17 on (`KKQuantileRegrOneLik` rand CI, stereotype-logit multimodality, stale worker-cache resampling, MC coverage-truth covariate mismatch, the Cox Bartlett-approx investigation, `InferencePropGCompMeanDiff`/`InferenceSurvivalGLMMWeibullFrailtyLoggammaIVWC` all-NA bugs, `InferenceContinLin` and ordinal-cumulative-link parametric-bootstrap Type-I inflation) | `release_v1_0_5.md` |
> | **1.0.6** | **Bug fixes found during v1.0.5 work, no new capability** — added 2026-11-10 (owner decision): the v1.0.5-born bugs that had been parked here (call-history dependence, wrong or NA output, false convergence, the GLMM/CLMM warm-start regression) moved to v1.0.6, with a triage of the accepted calibration rows. Entry rule, gates and the per-TODO placement are in that file. | `release_v1_0_6.md` |
> | **1.1.0** (this file) | **Inference quality + CPU performance core** — the unified procedure API (`compute_*` verbs), the `estimate_type` axis, the diagnostics chain, honest inference after model selection (Phase A), the randomization-CI speed/correctness core (Brent's method for CI inversion; the affine-shift reuse/kernel-wiring/inverse-guard fixes moved to v1.0.5), Phase 0 decisions for every gated track | `release_v1_1_0.md` |
> | 1.2.0 | **Performance & engines** — kernel/perf lanes (the full profiling program, SIMD, fixed-size Eigen, LTO, memory layout), the algorithm-choice A/B harness and its two Prototype items, ordinal Bayesian-bootstrap backends, count quantile regression, serialization, test-coverage triage, cold starts, greedy-engine merge (soft-deprecation) | `release_v1_2_0.md` |
> | 1.3.0 | **Design extensions from practice** — cluster-level balancing designs + saturation, unequal allocation + Neyman helper, many-by-many sequential family *(the theoretical-design backlog — classical completions, rerandomization criteria/samplers/diagnostics, optimal-objective extensions, GSW / balancing walk / ARM-PSR — moved to 2.0.0, user decision)* | `release_v1_3_0.md` |
> | 1.4.0 | **Response & data extensions** — censoring on continuous/count/proportion, competing risks + `dead → uncensored` rename (one sweep), cure fraction, interval-censored second wave, survival QR, semi-continuous, frailty k-strata, encouragement/CACE, moderation, missing outcomes, sequential-inference scoping | `release_v1_4_0.md` |
> | 2.0.0 | **Architecture + modern designs** — multi-arm, new response shapes, sequential-inference implementation + RAR, cluster GLMM/GEE, mediation, the theoretical-design backlog (GSW, ARM/PSR, rerandomization criteria, objective extensions, classical completions), compute backends, deferred breaking changes | `release_v2_0_0.md` |
>
> **Moved out of this file** (TODO bullets below retained verbatim for
> history, each prefixed with its new home): → 1.2.0: TODO-4,
> TODO-11 (merge half). → 1.3.0: TODO-15. → 1.4.0: TODO-7, TODO-12,
> TODO-13 (scoping), TODO-15c, TODO-15d, TODO-15f, TODO-15g,
> `semi_continuous_…` from TODO-6, `full_glmm_for_weibull_frailty.md`.
> → 2.0.0: TODO-6 (remaining response-type reports), TODO-8, TODO-9,
> TODO-9b (backend; vignette-only option may stay 1.x), TODO-14, TODO-11
> (deletion half).
>
> **Lighten-1.1.0 pass (2026-09-06, user decision) moved further items
> out**, each a verbatim "moved" stub below with its new TODO number: →
> 1.2.0: TODO-4b (remainder), TODO-4c, TODO-4d, TODO-4e, TODO-4f, TODO-15e,
> TODO-17g, TODO-17h, TODO-17i, TODO-17m, TODO-17r, TODO-17s (remainder),
> TODO-17t (the A/B harness half), TODO-17u, TODO-17v. → 1.4.0: TODO-5
> (steps 5–8; steps 2–4 followed on 2026-12-06, owner), TODO-15b, TODO-17c, TODO-17f, TODO-17n (Stage 2). TODO-17d
> (nominal one-vs-rest vignette) is **not** on this list — its ownership
> conflict across three files was separately resolved the same day (user
> decision) in `_master.md`'s favor, and it stays a v1.1.0 item; see
> `TODO-17d`'s own entry below. The rule applied to everything else: keep
> only what the new v1.1.0 theme — inference quality
> plus the CPU/correctness core of randomization inference, plus the
> no-substrate half of honest-inference-after-model-selection (TODO-17y/z,
> moved in from 2.0.0 the day before) — actually needs; exploratory/
> measurement-first work, new estimator families, and items whose
> consumer moved (ordinal Bayesian-bootstrap depends on the v1.2.0 GEE
> kernel; the A/B harness's two Prototype items are "win uncertain")
> follow their consumer or theme instead.
>
> **Second lighten pass (2026-10-20, user decision):** TODO-40, -41, -42, -43, -44, -45, -46, -49, -51, -53, -54 and TODO-17z moved to `release_v1_2_0.md → TODO-24..35` (stubs below). The stay-list in the next paragraph already excludes TODO-17z.
>
> **Stays / added here (1.1.0):** TODO-1, TODO-3, TODO-5 (step 1 only since 2026-12-06), TODO-16,
> TODO-17y, TODO-17d (nominal vignette — ownership resolved to
> `_master.md`, see that entry), plus **TODO-17a/17b** below — the audit
> backlog's smallest inference-side items, each now with an owning plan:
> `count_exposure_offset.md`, `heteroskedasticity_robust_standard_errors.md`
> (`small_estimand_additions.md`, TODO-17c, moved out per the lighten
> pass above — the vignette did not move).
> (The audit backlog's *design-side* items —
> `sequential_design_classical_completions.md`,
> `rerandomization_criterion_variants.md`, and the rest of the theoretical
> backlog — live in 2.0.0 by user decision.) Also here:
> `ordinal_model_coefficient_randomization_confidence_intervals.md` and
> `randomization_ci_search_precision.md` (its three Bayesian-bootstrap
> siblings moved to 1.2.0, see above).
> **Added 2026-08-27:** `../finished_features/v1_0_5/reusable_bootstrap.md` (**TODO-17e** below) —
> a small fix to already-shipped `tune_EDI_for_this_machine()` functionality
> (`local_machine_optimization.md`, closed in the v1.0.0 line), not new
> scope of its own.
> **Added 2026-08-29 (user decision):** `full_test_coverage.md` — a
> triage-and-test-writing plan to take Codecov's line coverage from
> 64.79% (first successful upload after the `test-coverage-R.yaml`
> pipeline fixes, 2026-08-28) into the high 90s. Pure test-writing/CI-
> plumbing, no source-behavior change, independent of every item in every
> release — which is exactly why it **moved 2026-09-06 to
> `release_v1_2_0.md → TODO-18`** rather than gating this release.
> **Added 2026-08-30 (user decision):** `wilkinson_combined_pval.md` — a
> Wilkinson r-out-of-k order-statistic combination test for
> `InferenceSuite`, complementing the existing Cauchy combination-test-
> based `combined_evidence$pval` ("does at least one procedure detect a
> signal") with a "do most procedures agree" question the Cauchy statistic
> cannot answer. Staged: the cheap descriptive vote-count field ships here
> (**TODO-17n**); the formal order-statistic test — gated on deciding
> whether its dependence-robust null-calibration cost is worth it — **moved
> 2026-09-06 to `release_v1_4_0.md → TODO-18`**.
> (`model_averaged_estimand_report.md`, the complementary model-averaged
> point-estimate/CI plan, was also added 2026-08-30 alongside this one but
> moved to `release_v1_4_0.md → TODO-11b` the same day, user decision.)
>
> **Bug-fix/feature split (2026-09-23, user decision):** every item in this
> file that fixes something already shipped in v1.0.0 behaving wrongly —
> a bug, a dead/misfiring performance path, an unguarded numerical edge
> case — moved to a new sixth release file, `release_v1_0_5.md`, so those
> fixes aren't gated on this release's Phase 0 decisions or diagnostics-
> chain prerequisite. Moved: TODO-17e, TODO-17o, TODO-17p, TODO-17q,
> TODO-17x, TODO-22, TODO-25, TODO-30..38 (see each item's own "moved"
> stub below for detail). Everything that stays here adds new
> inference-quality machinery, not a fix to existing behavior.

## Scope rule (historical — superseded by the 2026-08-27 split above)

A plan (or plan fragment) is in scope for v1.1.0 if and only if it lives in
`new_feature_plans/` and is **not** named in `release_v1_0_0.md`'s "In scope"
list or its amendments. Concretely, the exclusions are:

- `fix_inference_hierarchy.md` (all remaining Phase 1D work — 1.0.0 item 1;
  closed 2026-08-23 and moved to `../finished_features/`),
- `extending-edi-r6.md` (1.0.0 item 6; closed 2026-08-23 — now shipped as
  `R/EDI/vignettes/extending-edi.Rmd`, md retired to `../finished_features/`),
- `fix_documentation.md` (1.0.0 item 7 — including the Python docstring
  TODOs, which ride the same-commit-family `edi_kernels` 1.0.0 wheel, and
  the folded-in `marginal_estimand_report.md → TODO-2` roxygen sharpening),
- `marginal_estimand_report.md` in full (1.0.0 item 14, amended 2026-08-18
  — the package-wide `estimand` concept `inference_suite_inspect.md`'s
  Combined Evidence Metric default weighting policy needs; its TODO-1
  decided **yes** 2026-08-18) — **amended again 2026-08-27: the plan was
  reopened with a new TODO-10 (NegBin mixture classes) and moved back to
  `new_feature_plans/`; TODO-10 itself is in v1.1.0 scope, tracked at
  `TODO-17f` below, even though TODO-1..9 remain excluded here as already
  shipped in v1.0.0**. `expanded_estimate_report.md` was
  initially excluded alongside it, then **moved back into v1.1.0 scope
  the same day** (user decision) — see "In scope" and `TODO-1`/`TODO-5`
  below.
- `fix_roxygenize_lazy_component_srcrefs.md → R CMD check TODO` (1.0.0
  item 9),
- the already-closed fragments: `multi_arm_designs.md → TODO-6`,
  `optimizer_diagnostics_report.md → TODO-4`,
  `bootstrap_calibrated_lr_report.md → TODO-1`,
- everything already in `../finished_features/`.

Decision-gated tracks below (Firth, GPU, response types, etc.) are in scope
**conditional on their Phase 0 decision being "yes"** — a "no" removes that
track from this release without replacement; it does not block the release.

## In scope (by plan)

Reproducibility *(added 2026-10-11, user decision; from
`marketing_plans/agent_proofing.md` W6)*: `cross_platform_reproducibility.md`
(`TODO-48`). It states the package's reproducibility guarantee (revised
2026-10-15, decision D3): RNG-only random draws are exactly identical across
platforms, thread counts and worker counts; one installed build is
bit-identical across runs, thread counts and worker counts for every output;
optimizer-chosen allocations match across platforms except at documented
near-ties; floating-point outputs agree across platforms within a
documented tolerance. It adds a
reproducibility record to every result, makes thread- and worker-count
independence a package-wide invariant with a static ban, fixes p-value tie
counting if verification confirms the problem, and enforces all of it with
golden digests on every CI platform leg. Each of its seven TODOs ships with
required tests. It builds on `release_v1_0_5.md → TODO-91, -93, -95`.

Weak-null randomization inference *(added 2026-12-01, agent, owner request)*:
`studentized_randomization_test_weak_null.md` (`TODO-289`). An opt-in studentized statistic (Wu & Ding 2021) for
the randomization test and CI: exact under the sharp null, asymptotically conservative under the weak null whatever
the effect heterogeneity. Default for in-scope classes from v1.1.0 (owner ruling 2026-12-01, an exception to the
1.x default rule); `statistic = "estimate"` restores the old numbers.

Score randomization statistic *(added 2026-12-02 for v1.2.0, agent, owner request; moved to v1.1.0 2026-12-03,
owner)*: `randomization_score_statistic_all_classes.md` (`TODO-300`, was v1.2.0-TODO-271). An opt-in statistic
T(w) = sum_i w_i r_i from per-unit scores of one null fit, generalizing the KK CLMM score type (`TODO-267`) to every
class: exact under the sharp null, no refit per redraw. p-values at delta = 0; a randomization CI only for additive
(continuous) families (plan TODO-13, required).

Procedure choice before unblinding *(added 2026-12-01, agent, owner request)*:
`inference_advisor.md` (`TODO-290`). `InferenceAdvisor`, a new class on top of `SimulationFramework`: measures size,
power, coverage and CI width of every applicable procedure on the user's design and X (and pooled y, never the
assignment) and recommends one by a written rule; validity comes from never passing the assignment. Uses the studentized statistic of `TODO-289` as a
default candidate once it ships.

Algorithm choice *(added 2026-10-15, user decision)*:
`algorithm_choice_audit.md`'s items that are faster **and** at least as
accurate, with no new user options (`TODO-50`). The speed-only items and the
items that need the A/B harness are in `release_v1_2_0.md → TODO-22, -23`.

InferenceSuite performance **[moved to `release_v1_2_0.md → TODO-32` on 2026-10-20]** *(added 2026-10-15, user decision; from
`../audits/further_optimizations.md` section 3)*:
`inference_suite_worker_pool.md` (`TODO-51`). `run_all_inference()` moves
from one forked child per task to a pool of long-lived workers, about
halving its CPU, with per-task seeding so results no longer depend on
worker count.

Repository hygiene *(maintenance, added 2026-09-16, user decision)*:
`implement_a_lintr.md` (a `.lintr` codifying EDI's actual `=`/tab house
style, correctness linters on, content-gated hook + CI step — `TODO-23`)
and `spellcheck.md` (`spelling` + `inst/WORDLIST` + `tests/spelling.R` —
`TODO-24`). Both depend on nothing and can land at any point in the
release; neither changes runtime behavior.

Resampling performance *(added 2026-10-07, user decision)*:
`bayesian_bootstrap_performance.md` (`TODO-39`) **moved to v1.0.5 the same
day** (user decision) as `release_v1_0_5.md → TODO-57`, with its owning plan
now in `../bug_fix_plans/`. It fixes a misfiring performance path that already
shipped, so it falls under the 2026-09-23 split rule.

Exact and closed-form randomization inference **[TODO-40..42 moved to `release_v1_2_0.md → TODO-24..26` on 2026-10-20]** *(added 2026-10-07, user
decision; from the `coin` comparison in the 2026-10-07 benchmark
investigation)*: `exact_randomization_nulls_closed_form.md` (`TODO-40`:
hypergeometric / binomial / convolution PMFs and Strasser–Weber exact
moments as `type = "exact_null"` / `"asymptotic_null"`) and
`exact_rank_tests_shift_algorithm.md` (`TODO-41`: Streitberg–Röhmel shift
algorithm for exact Wilcoxon-family p-values and CIs with ties; depends on
`TODO-40`'s hook). Both additive and opt-in; each has one decision-gated
default switch (standing constraints below). Alongside them,
`../bug_fix_plans/v1_1_0/permutation_signature_once.md` (`TODO-42`) stops
re-hashing and re-copying the cached permutation set on every call; kept
in this release by user decision although the 2026-09-23 split rule would
place it in v1.0.5.

Canonical parity for the resampling rows **[TODO-43..46 moved to `release_v1_2_0.md → TODO-27..30` on 2026-10-20]** *(added 2026-10-07, user
decision)*: `canonical_parity_resampling_rows.md` (`TODO-43..46`) profiles
both sides of the five procedure-table rows EDI loses (mean-difference
randomization test vs `coin`; OLS / logistic / Cox percentile bootstrap vs
`boot`; Zhang exact CI vs `fisher.test`), records what is borrowable under
each package's license (nothing from GPL-2 `coin`; `boot`'s `norm.inter`;
`fisher.test`'s log-density precompute), sets the parity gates on top of
the v1.0.5 mechanical fixes, and adds the cross-cutting finding that R6's
environment rebinding discards bytecode so every instance is recompiled by
the JIT on first use.

The corrections family — **`estimate_type` step only** (`expanded_estimate_report.md`, built 2026-12-02/03).
**Moved 2026-12-06 (owner) to `release_v1_4_0.md` TODO-14 steps 2–4**: `bias_correction_cox_snell.md`,
`cordeiro_mccullagh_bias_correction_report.md`, `score_correction_cordeiro_ferrari.md`,
`gradient_correction_lemonte.md`, `likrat_correction_bartlett.md`, `firth_penalties_report.md` (plans now in
`../new_feature_plans/v1_4_0/`). Earlier moves to v1.4.0 (2026-09-06): `l1_l2_penalties_all_likelihood_paths_report.md`,
`median_bias_correction_likelihood_paths_report.md`, `modified_profile_likelihood_report.md`,
`bootstrap_calibrated_lr_report.md` (its remaining Difficult-tier work); `marginal_estimand_report.md` went to v1.0.0
(2026-08-18). What v1.1.0 keeps for the moved fits: the `fit` argument on every verb, with only `edi_ml()`
(DECISION-v1.1.0-TODO-5i; v1.1.0-TODO-299).

The diagnostics family: `optimizer_diagnostics_report.md` (TODO-1, 2, 3, 5),
`public_diagnostics_api_spec.md`, `prw_subsampling_implementation_spec.md`
(its remaining TODO-14..17 splice and TODO-20).

The ordinal inference-quality family: `ordinal_model_coefficient_randomization_confidence_intervals.md`
stays here (see `TODO-17j` below) — it's a randomization-CI guard on the
existing regression classes, no kernel dependency. Its three Bayesian-
bootstrap siblings, `ordinal_kk_gee_bayesian_bootstrap.md`,
`ordinal_stereotype_logit_bayesian_bootstrap.md`, and
`ordinal_adjacent_category_logit_bayesian_bootstrap.md`, moved to
`release_v1_2_0.md → TODO-17` on 2026-09-06 (lighten-1.1.0 pass, user
decision) — their native weighted refits should share machinery with
v1.2.0's ordinal GEE C++ kernel rather than ship a release ahead of it.

The incidence randomization-CI correction:
`incidence_randomization_cis.md` — per-estimand-scale Zhang intervals,
following the temporary hard-disable and independent of the generic CI-search
precision plan.

The negative-binomial convergence correction:
`../bug_fix_plans/v1_1_0/negbin_dispersion_convergence.md` — the selected eventual Option 1
reparameterization of the dispersion coordinate, with the completed boundary
acceptance mitigation retained as a compatibility bridge.

The kernel/perf family — **note (2026-09-06): the whole build-tuning
sub-lane below moved to `release_v1_2_0.md` to lighten this release; only
`performance_profiling_and_upgrades.md`'s measurement-infrastructure
TODOs (`TODO-132..135, 175`) stay here, since `TODO-17o`/`17p`/`17w` need
a trustworthy benchmark noise floor**: `robust_regression_perf_optimization_spec.md`,
`quantile_regression_cpp_kernel_spec.md`, `ordinal_gee_cpp_kernel_spec.md`,
`cold_starts.md`, `gpu_optimizations.md` (decision-gated),
`quantum_upgrade.md` (decision-gated; added 2026-08-22, its TODO-1 sits
behind `gpu_optimizations.md → TODO-7` in the Phase 0 batch) are v1.2.0/
v2.0.0 items, unaffected by this move (they were never v1.1.0 scope).
`performance_profiling_and_upgrades.md` (§8 "Phase 8", TODO-132..179;
added 2026-08-23, user decision — not decision-gated, measurement-first)
is **narrowed to TODO-132..135, 175 here; TODO-136..172, 174, 176..179
moved to `release_v1_2_0.md → TODO-11`** (see `TODO-4b`).
`quantum_upgrade.md`'s implementable Part I items — `→ TODO-2..6`
plus the hardware-detection / classical-fallback work `→ TODO-9..12` (§I.7,
added 2026-08-23, user request) — are indexed as `TODO-9b` below, gated on
its `→ TODO-1` decision (Phase 0 step 9b).
(`local_machine_optimization.md` moved to v1.0.0 — see
`release_v1_0_0.md`'s item 15 — 2026-08-20, user decision.)
Three further kernel/perf plans added 2026-08-30 (user decision), all
measurement-first and **moved 2026-09-06 to `release_v1_2_0.md →
TODO-12..15`** alongside the profiling lane they consume:
`more_simd_optimization.md`, `fixed_size_eigen_small_p.md` (compile-time-`p`
Eigen dispatch), `lto_reevaluation.md` (re-measure the `-fno-lto` default
on triggers, flip rule written down), and `memory_layout_row_major_irls.md`
(cache threshold for column-major `X` under row-wise IRLS; policy for
kernel authors).

`../finished_features/v1_0_5/guard_unguarded_information_inverse.md` (added 2026-08-30; `→ TODO-1..5`;
see `TODO-17q` below) — hardening: five `with_var` kernels get the same
`isInvertible()` guard their siblings already have; bit-for-bit on
invertible fits.

`ols_randomization_distr_cpp_wiring.md` (added 2026-08-30; `→ TODO-1..6`;
see `TODO-17p` below) — gives `InferenceContinOLS` a batch C++ randomization
distribution by wiring an existing, never-called kernel, and deletes eight
other dead kernel exports.

`randomization_ci_affine_shift_reuse.md` (added 2026-08-30; `→ TODO-1..6`;
see `TODO-17o` below) — revives the never-populated `t0s_rand` fast path so a
randomization CI for a linear statistic costs one null distribution instead
of ~20–35.

`custom_rand_stat_batched_cpp_loop.md` (added 2026-10-13, user decision;
`→ TODO-1..7`; moved to `release_v1_2_0.md → TODO-31` on 2026-10-20) — moves `InferenceRandCustom`'s
per-permutation loop over `w_mat` from R into one C++ call that dereferences
the user's compiled statistic once, the pattern
`design_optimal_annealing_search.cpp` already uses for `custom_objective`.

The honest-inference-after-model-selection family's no-substrate half
(moved from v2.0.0 on 2026-09-05, user decision; see `TODO-17y` /
`TODO-17z`, which moved to `release_v1_3_0.md → TODO-5..6` on 2026-10-20): `model_selection_framework.md` **Phase A** — the
`ModelSelection` workflow and the **selection-inclusive randomization
test** on fixed designs — and `model_diagnostics_framework.md` — the
`ModelDiagnostics` declaration contract and pilot batteries. The finding
that unlocked the move: the selection-inclusive randomization test needs
no `Design`-level fold/split substrate (the reason the family had been
slated 2.0.0), only the shipped custom-statistic hook and the registry.
(~~A blinding-commutation shortcut noted here 2026-09-05~~ was removed
2026-09-06, user decision: `w` is in every fit, every replicate re-runs
the full pipeline, embarrassingly parallel over `set_num_cores()`'s
pool.) Phase B is now response-type coverage only (narrowed 2026-09-06);
the design-family extension moved into Phase A the same day.

`../finished_features/v1_0_5/reusable_bootstrap.md` (added 2026-08-27; `→ TODO-1..6`; see `TODO-17e`
below) is a small, additive follow-on fix to that shipped feature, not a new
track.

The test-coverage family (added 2026-08-29; **moved 2026-09-06 to
`release_v1_2_0.md → TODO-18`, lighten-1.1.0 pass, user decision**):
`full_test_coverage.md` — triage and test-writing to take Codecov's line
coverage from 64.79% toward the high 90s, plus a coverage-floor CI gate
against backsliding. Pure test/CI-plumbing work with no dependency on any
other item in any release, so nothing was lost by moving it.

The response-type family: `nominal_response_type_report.md`,
`rank_choice_response_type_report.md`,
`semi_continuous_response_type_report.md`,
`multivariate_response_type_report.md`,
`compositional_response_type_report.md`,
`longitudinal_repeated_measures_response_type_report.md`,
`censored_continuous_response.md`, `censored_count_response.md`,
`betaregscale_duplication.md`,
`interval_censored_survival_response_type_report.md` (second wave,
decision-gated), `response_types_landscape_report.md` (refresh).

The KK one-stage-estimation family (added 2026-08-18; **moved 2026-09-06
to `release_v1_4_0.md → TODO-15`, lighten-1.1.0 pass, user decision**):
`kk_beta_regression_one_lik_derivation.md` — a genuine Beta-family (not
quasi-binomial) one-stage `OneLik` joint likelihood for proportion
responses under KK designs, closing one of the two remaining gaps named
in `../new_research_ideas/KK_followup_research_plan.md`. A new estimator
family, off-theme for a release about inference quality and CPU
performance on existing classes.

The quantile-regression family (added 2026-08-26, brainstormed and
approved same day; **neither member is v1.1.0 scope**):
`survival_quantile_regression.md` moved to `release_v1_4_0.md → TODO-7`
on 2026-08-27 (custom self-consistent EM estimator for survival
responses; note this paragraph had drifted stale before today's pass —
corrected here in passing), and `count_quantile_regression.md` — jittered
(Machado & Santos Silva 2005) `rq()` for count responses — moved
2026-09-06 to `release_v1_2_0.md → TODO-16`, beside the native
quantile-regression C++ kernel it should eventually share machinery with.
Both build on `quantreg::rq()` and are natural `use_rcpp` candidates once
`quantile_regression_cpp_kernel_spec.md` lands.

The survival-model extension (added 2026-08-27, commissioned from the
literature audits below): `competing_risks_response.md` — an `event_type`
cause code on the existing `survival` response plus cause-specific
Cox/log-rank (recode wrappers), Aalen-Johansen CIF difference, Gray's test,
RMTL, and Fine-Gray (via `cmprsk` delegation first, counting-process C++
kernel later); decision-gated (its TODO-1), and to be spliced with the
`dead → uncensored` rename (TODO-15c) since both rewrite the same event-
indicator plumbing — and `cure_fraction_survival_inference.md` —
`InferenceSurvivalMixtureCureWeibull` (logistic cure part + Weibull AFT
latency part, two effects exposed through the shipped `estimand` axis;
`flexsurvcure` delegation first, native kernel second), decision-gated,
sequenced after competing risks. Both are univariate-`y` additions on an
existing response type; no design-side change.

Covariate coefficient table *(added 2026-10-09, user decision)*:
`covariate_coefficient_table.md` (`TODO-47`) adds a public
`get_coefficient_table()` (a `coef(summary(glm))`-style Wald table for the
adjustment covariates, not just `w`), and has `get_summary()` print it instead
of the raw fit list. It ships **only on classes that support it**: a single
covariate regression whose full covariance can be formed with the same
estimator as the class's own treatment SE. The full vcov is built lazily and
never on a resampling hot path, so no existing result changes. **Hard
constraint (2026-10-09, user decision):** all of this is a new, separate
path. The treatment-variance path (`generate_mod()`, `shared()`, the kernels
it calls, their outputs and caches) is untouched and gains no work, memory or
kernel arguments.

Audit reports (2026-08-26/27, reference documents, not work items — they
commission the plans above and rank the remaining gaps):
`missing_inference_classes_literature_audit.md`,
`missing_design_classes_literature_audit.md`,
`missing_theoretical_design_classes_literature_audit.md`. Their
prioritized recommendations (count exposure offset, HC-robust OLS/LPM SEs,
Hedges' g, win odds / Brunner-Munzel, CACE/IV with a design-side
`treatment_received` field, treatment×covariate moderation, cluster-robust
GLMM/GEE, cluster-level covariate-balancing designs, unequal allocation in
matching/greedy designs, Gram-Schmidt Walk, ARM/PSR, generalized quadratic-
form rerandomization, and the two-arm RAR family) are **not yet owned by
any plan** — each needs its own scoping report or a TODO in an existing
plan before it can enter this release index. `nominal_response_type_report.md`
was rewritten 2026-08-27 in light of the inference audit; its recorded
recommendation for its own TODO-1 is now **no / defer indefinitely** (see
`TODO-1` step 8 below).

Designs and orchestration: `multi_arm_designs.md` (TODO-1..5; TODO-6 already
shipped in 1.0.0), `design_fixed_greedy_pair_switch_merge.md`,
`design_seq_many_by_many.md` (added 2026-08-17, user decision — the new
sequential many-by-many design family: `DesignSeqManyByMany` abstract plus
Bernoulli/CRD/Blocking/Rerandomization/Atkinson concrete classes),
`sequential_inference.md` (research scoping — may produce a decision to
defer implementation to 1.2; the scoping itself is in scope).

Persistence: `save_load_api.md → section E` (added 2026-09-01, user
decision — Inference-object serialization; **moved 2026-09-06 to
`release_v1_2_0.md → TODO-19`, lighten-1.1.0 pass, user decision**),
motivated by expensive resampling under slow models, e.g. a bootstrap
distribution from thousands of ZOIB refits. **Scope-rule note, stated
explicitly**: this plan file is named in `release_v1_0_0.md`'s In-scope
list because its Design-side sections A–D shipped in v1.0.0; the file
moved back from `../finished_features/` to `new_feature_plans/` on
2026-09-01 carrying only section E as open scope, and section E itself
now moves on to v1.2.0. A–D remain closed v1.0.0 history.

## Implementation TODOs (dependency order)

Work top to bottom. TODO-3 and TODO-4 may run in parallel with each other
once TODO-1 is recorded; everything from TODO-5 on assumes v1.0.0 has shipped
(shallow hierarchy, frozen kernels). Per the standing constraint, TODOs are
ticked in their **owning plans**; this list is the release index.

- [ ] ~~TODO-74~~ **→ moved 2026-11-10 to `release_v1_0_7.md → TODO-1`** (owner approval of the v1.0.6 triage): Bayesian jackknife depends on call history.

- [ ] TODO-1: **Phase 0 decision batch** (ask the user, no code — one
  sitting, in this order because decisions cascade; this is `_master.md`
  Phase 0 verbatim, minus `marginal_estimand_report.md → TODO-1`, which
  moved to v1.0.0 and was decided **yes** there (2026-08-18); plus
  `expanded_estimate_report.md → TODO-1`, moved back here the same day —
  when decided, check which `estimand` values
  `marginal_estimand_report.md → TODO-3` already landed on so neither
  enum absorbs the other's):
  - Owner decision pending: [DECISION-v1.1.0-TODO-1](PENDING_DECISIONS.md#DECISION-v1.1.0-TODO-1) (the ten Phase 0 decisions, in cascade order).
  ~~11. `local_machine_optimization.md → TODO-1` remaining parts~~ — moved
  to v1.0.0 (2026-08-20, user decision; see `release_v1_0_0.md`'s item 15).
  ~~12. `randomization_ci_construction_audit.md → TODO-1`~~ — implemented
      2026-09-06 (see `TODO-17x` below). Cox-family
      randomization CI on the wrong scale. (A second item, the null
      construction, was withdrawn 2026-09-05: the code already uses
      impute-then-permute, verified by test — see that plan's §B.)
  - Decided 2026-09-06 (owner): refuse, like the stratified class; see [DECISION-v1.1.0-TODO-1a](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-1a).
- ~~TODO-2: `local_machine_optimization.md → TODO-2`~~ — moved to v1.0.0
  along with the rest of that plan (2026-08-20, user decision; see
  `release_v1_0_0.md`'s item 15). Already shipped in a 1.0.x patch, per
  that item's own note.
- [ ] TODO-3: **Diagnostics chain** (`_master.md` Phase 2, strictly ordered):
  `optimizer_diagnostics_report.md → TODO-1` (free diagnostics), `→ TODO-2`
  (hardening), `→ TODO-3` (`SolverDiagnostics` component — **prerequisite
  for Firth, now `release_v1_4_0.md` TODO-14 step 4**), `→ TODO-5` (Phase 4, lower priority); then
  `public_diagnostics_api_spec.md → TODO-1..4`, `→ TODO-5..8`, `→ TODO-9..12`,
  `→ TODO-13..16`, `→ TODO-17..18` (which also closes
  `prw_subsampling_implementation_spec.md → TODO-14..17` **[spliced]**),
  plus `prw_subsampling_implementation_spec.md → TODO-20` alongside.
  - Progress 2026-12-13: `optimizer_diagnostics_report.md → TODO-2` done (the KK conditional-logit classifier shared, wired into `InferenceOrdinalKKCondAdjCatLogitRegr`; the other two classes already had it). `→ TODO-3` in progress: `SolverDiagnostics` component and classifier in `R/EDI/R/inference_solver_diagnostics.R`, composed by the three classes; see the plan's TODO-3 for what remains.
  - Decided 2026-12-13 (owner): reasons are `<family prefix>_<code>`; see [DECISION-v1.1.0-TODO-3a](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-3a).
  - Decided 2026-12-13 (owner): `get_last_fit_diagnostics()` public now on adopting classes; see [DECISION-v1.1.0-TODO-3b](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-3b).
  - Decided 2026-12-13 (owner): first adopters are the two KK conditional-logit classes and stereotype logit; see [DECISION-v1.1.0-TODO-3c](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-3c).
  - Progress 2026-12-14: `edi_classify_fit()`'s numeric core is in C++ (`edi_classify_fit_core_cpp`, `R/EDI/src/_helper_functions.cpp`), bit-identical to the R classifier on 6,000 random fits, about 15 µs per call (was 110-130 µs). Needs RcppExports regeneration and an EDI rebuild; until then the three adopting classes fail.
  - Owner decision pending: [DECISION-v1.1.0-TODO-3d](PENDING_DECISIONS.md#DECISION-v1.1.0-TODO-3d) (the remaining direct `stats::optim()` calls: classify, make cap / degenerate stops nonestimable, or port them first?).
- [ ] TODO-3a (added 2026-11-04, user decision; **after TODO-3**, it reports
  through the diagnostics it returns): **Zero-inflated score test on a
  partly collapsed zero-inflation submodel.** When the data have zeros but
  no excess zeros for part of the covariate space, the ZIP/ZINB
  (`InferenceCountZeroInflatedPoisson`/`NegBin`) zero-inflation logits run
  to +-Inf along a flat ridge: the null refits tie in neg-log-likelihood
  (to ~1e-6) at very different zi coefficients, the nuisance information
  block is numerically singular (min eigenvalue ~1e-14 vs max ~300), and
  `score_test_from_score_information_cpp`'s Schur complement
  `I_jj - I_jn I_nn^-1 I_nj` loses its precision, so the score p-value
  depends on where the optimizer stopped (0.00012 vs 0.064 at the same
  delta; root cause in the 2026-11-03 trail learning). Expected to be rare
  on real data (the calibration harness hit it only because it fed these
  classes plain Poisson counts, now fixed), and numerical error there is
  acceptable for now (user ruling 2026-11-04). Fix: (a) extend the
  2026-09-07 #18 boundary rule (all fitted pi ~ 0) to saturated zi
  coefficients; (b) compute the efficient information through an
  eigen-truncated pseudo-inverse of `I_nn` (relative tolerance ~1e-8),
  which gave the same p on both ridge points (0.0504/0.0504), replacing
  `score_test_with_ridge_fallback` on that path; (c) report the collapse
  through TODO-3's diagnostics instead of silently. The no-zeros case is
  handled separately (v1.0.5: error on the user's data, non-inflated
  fallback inside resampling).
- [ ] ~~TODO-4~~ **→ moved 2026-08-27 to `release_v1_2_0.md → TODO-1..4`** — **Kernel/perf lane** (`_master.md` Phase 4 remainder; parallel
  with TODO-3): `robust_regression_perf_optimization_spec.md → TODO-1..4`
  (profile-first), `quantile_regression_cpp_kernel_spec.md → its TODO list`,
  `ordinal_gee_cpp_kernel_spec.md → TODO-1..2` then `→ TODO-3..5` (the KK
  wirings in both wait on 1.0.0's Phase 1D.2 KK migration landing),
  `cold_starts.md → TODO-1..14` (documentation/audit — also a prerequisite
  for TODO-10, which benchmarks the axes this audit documents).
- [ ] TODO-4b: **Performance profiling & upgrades lane — measurement
  infrastructure only** (`performance_profiling_and_upgrades.md` §8 →
  TODO-132..135, 175; added 2026-08-23, user decision; **narrowed
  2026-09-06, user decision, to lighten this release** — everything past
  measurement infrastructure moved to `release_v1_2_0.md → TODO-11`,
  below; parallel with TODO-3/TODO-4, no Phase 0 dependency). Debug-symbol
  call-graph build, callgrind/cachegrind, top-down microarchitecture
  analysis, **benchmark noise floor + regression gate**, and machine-state
  logging (`→ TODO-132..135, 175`) — the plan's `profile/install_perf_tools.sh`
  / `verify_perf_tools.sh` tool roster is already installed on the dev box
  (§8.0.1). Kept in 1.1.0 because TODO-17o/17p/17w's speedup claims need a
  trustworthy noise floor to benchmark against; everything downstream of
  that (generated-code audits, the large levers, end-to-end/R-layer
  profiling, parallelism/BLAS tuning, roofline) is exploratory measurement
  work with no 1.1.0 consumer and moves with the rest of the build-tuning
  lanes. Infrastructure-only; no user-facing change, no gate needed.
- [ ] ~~TODO-4b (remainder)~~ **→ moved 2026-09-06 to `release_v1_2_0.md
  → TODO-11`**: `performance_profiling_and_upgrades.md → TODO-136..172,
  174, 176..179` — generated-code audits, the vectorized exp/log and
  adaptive-Gauss–Hermite levers, end-to-end/R-layer profiling,
  parallelism/BLAS tuning, and the roofline exit. `_master.md` already
  expects this measurement program to find "small or nil" gains at EDI's
  scale; it belongs beside the v1.2.0 kernel/engine work it measures, not
  gating v1.1.0's inference-quality release.
- [ ] ~~TODO-4c~~ **→ moved 2026-09-06 to `release_v1_2_0.md → TODO-12`**
  (`more_simd_optimization.md → TODO-1..7`): More SIMD optimization —
  consumes TODO-4b's audits, so it moves with them.
- [ ] ~~TODO-4d~~ **→ moved 2026-09-06 to `release_v1_2_0.md → TODO-13`**
  (`fixed_size_eigen_small_p.md → TODO-1..5`): Fixed-size Eigen
  specializations for small `p` — gated on TODO-4b's TODO-155 audit,
  which moved with it.
- [ ] ~~TODO-4e~~ **→ moved 2026-09-06 to `release_v1_2_0.md → TODO-14`**
  (`lto_reevaluation.md → TODO-1..4`): LTO re-evaluation — uses TODO-4b's
  TODO-135 protocol, which moved with it.
- [ ] ~~TODO-4f~~ **→ moved 2026-09-06 to `release_v1_2_0.md → TODO-15`**
  (`memory_layout_row_major_irls.md → TODO-1..4`): Memory-layout audit —
  consumes TODO-4b's TODO-144 classification, which moved with it.
- [ ] TODO-5: **Corrections track — core** (`_master.md` Phase 5A order,
  minus `marginal_estimand_report.md`, moved to v1.0.0, amended
  2026-08-18; `expanded_estimate_report.md` moved back here the same day;
  each decision-gated item gated by its TODO-1 decision; **narrowed
  2026-09-06, user decision, to lighten this release** — steps 5–8 below
  moved to `release_v1_4_0.md → TODO-14`, keeping 1.1.0's scope to the
  shared cumulant machinery plus Firth):
  1. `expanded_estimate_report.md → TODO-2..5` (`estimate_type` first —
     its values are consumed by steps 3 and 5),
  2.–4. ~~`bias_correction_cox_snell.md` + `cordeiro_mccullagh_bias_correction_report.md`; the score / gradient /
     Bartlett batch; `firth_penalties_report.md` + the L1/L2 joint-semantics note~~ **→ moved 2026-12-06 (owner) to
     `release_v1_4_0.md` TODO-14 steps 2–4.** This TODO is now step 1 only (built); tick it when step 1's open
     notes close.
  - Status 2026-12-02 (Claude, step 1 agent): step 1 is blocked, and no code was written.
    `expanded_estimate_report.md` TODO-1 ("whether to implement this at all"; step 1 of
    DECISION-v1.1.0-TODO-1) is still open, and that plan forbids starting TODO-2..5 before it is
    ruled. So the go / no-go was split out on its own (5a), and plan TODO-3 and TODO-4 were filed as
    5b and 5c. Plan TODO-5 (Firth off the axis) is satisfied by every option, so it needs no ruling.
    New evidence: the jackknife bias correction has already shipped as named methods. Steps 2 and 3
    wait on 5a (`bias_correction_cox_snell.md` TODO-4 and `cordeiro_mccullagh_bias_correction_report.md`
    TODO-2 take their API shape from it). v1.1.0-TODO-168..188 checked: none resolved or advanced by
    step 1; notes added there.
  - Decided 2026-12-02, revised 2026-12-03 (owner): (a′) stateful `set_estimate_type()` read by the resampling hooks, plus an optional `estimate_type` constructor argument on the `Inference` root; see [DECISION-v1.1.0-TODO-5a](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-5a).
  - Decided 2026-12-03 (owner): (b) `compute_estimate()` follows the current `estimate_type`; see [DECISION-v1.1.0-TODO-5b](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-5b).
  - Decided 2026-12-04 (owner, via 5h (d)): named param-bootstrap / jackknife methods removed, tuning moves into specs; see [DECISION-v1.1.0-TODO-5c](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-5c).
  - Status 2026-12-02 (Claude, step 1 agent, after the 5a ruling): step 1 built as ruled. The `Inference` root
    (`R/EDI/R/inference_all_abstract.R`) has `get_supported_estimate_types()` (capability-driven: `"raw"`;
    `"param_bootstrap"` when `parametric_likelihood_bootstrap` and `supports_param_bootstrap_estimate()`;
    `"jackknife_bc"` when `jackknife` and not `jackknife_always_nonestimable()`) and
    `compute_typed_estimate(estimate_type = "raw", ...)`, forwarding to `compute_estimate()` /
    `compute_param_bootstrap_estimate()` / `compute_jackknife_estimate()`; no state, no cache key,
    `compute_estimate()` unchanged, Firth off the axis (noted in roxygen). Plan TODO-2 and TODO-5 ticked; TODO-3 and
    TODO-4 carry notes pointing at 5b and 5c, which the build leaves open. Six classes whose jackknife is a permanent
    stub now set `jackknife_always_nonestimable()` (5d below). NEWS entry, hand-synced Rd (`Inference.Rd` plus the
    inherited-method links on 121 pages), test
    `R/EDI/tests/testthat/test-typed-estimate-dispatcher-forwards-to-named-methods.R`. Step 2 needs no structural change:
    `bias_correction_cox_snell.md` TODO-4 and `cordeiro_mccullagh_bias_correction_report.md` TODO-2 got notes naming
    the value and method to add (`"cox_snell"` / `compute_cox_snell_estimate()`).
  - Decided 2026-12-04 (owner): (a) keep `jackknife_always_nonestimable` on the six always-NA classes; see [DECISION-v1.1.0-TODO-5d](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-5d).
  - Status 2026-12-03 (Claude, stateful-switch agent): step 1 rebuilt as the revised rulings (5a (a′), 5b (b), the
    registry and likelihood-test addenda). The `Inference` root has `set_estimate_type()` / `get_estimate_type()` and an
    `estimate_type = "raw"` constructor argument, passed through every inference `initialize()` (108 signatures, 102
    `super$initialize()` calls, 2 shared init helpers; each opens with
    `checkmate::assert_choice(estimate_type, edi_estimate_type_choices(self))`). The supported types are a registry
    entry (`get_inference_class_estimate_types()`, derived from the capabilities); constructor gate, setter and
    `get_supported_estimate_types()` all read it. `compute_estimate()` of every class (83 definitions) first returns the
    estimate for the current type through the single helper `private$compute_current_typed_estimate()`;
    `private$compute_raw_estimate()` and a raw mode keep the jackknife and parametric-bootstrap corrections from
    recursing. The bootstrap worker and randomization statistic hooks read the type centrally
    (`edi_estimate_type_worker_hook()`, `edi_randomization_statistic()`); class fast kernels are skipped under a non-raw
    type. Refusals: nested resampling (filed as 5e), Wald (5f), every procedure that does not read the type yet (5g);
    LR / score / gradient (Bartlett included) are independent of the type. `compute_typed_estimate()` removed. Tests:
    `test-estimate-type-switch-drives-estimate-and-resampling.R` (mocked non-resampling type registered in the registry)
    and the reworked `test-typed-estimate-dispatcher-forwards-to-named-methods.R`.
  - Decided 2026-12-04 (owner): (a) refuse jackknife_bc / param_bootstrap on bootstrap and randomization paths (nested resampling); see [DECISION-v1.1.0-TODO-5e](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-5e).
  - Decided 2026-12-04 (owner): (a) refuse Wald under a non-raw type until the type declares `supplies_se`; see [DECISION-v1.1.0-TODO-5f](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-5f).
  - Decided 2026-12-04 (owner): (a) keep refusing procedures that do not read the estimate type yet; extend one at a time; see [DECISION-v1.1.0-TODO-5g](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-5g).
  - Decided 2026-12-04 (owner): (d) unified four-verb API with procedure specs and smart defaults (v1.1.0-TODO-299); see [DECISION-v1.1.0-TODO-5h](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-5h).
  - Decided 2026-12-06 (owner): (c) a per-call `fit` argument taking a spec object (`edi_ml()` default, `edi_firth()`, later median-BR / ridge / L1); see [DECISION-v1.1.0-TODO-5i](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-5i).
  - Moved 2026-12-06 (owner): steps 2–4 (Cox-Snell / Cordeiro-McCullagh, score / gradient / Bartlett batch, Firth) to `release_v1_4_0.md` TODO-14. v1.1.0 adds the `fit` argument to every verb with only `edi_ml()` (v1.1.0-TODO-299), so the v1.4.0 fits arrive without an API change.
- [ ] ~~TODO-5 (steps 5–8)~~ **→ moved 2026-09-06 to `release_v1_4_0.md →
  TODO-14`**:
  5. `l1_l2_penalties_all_likelihood_paths_report.md → TODO-2` then
     `→ TODO-4` (the L1/L2 path itself; TODO-3's joint-semantics note
     stays with Firth above),
  6. `median_bias_correction_likelihood_paths_report.md → TODO-3..4` (only
     after Firth ships),
  7. `modified_profile_likelihood_report.md → TODO-2..4`,
  8. `bootstrap_calibrated_lr_report.md → Difficult-tier work` (if TODO-1.7
     said yes).
  None of these gate anything else in 1.1.0 — they are additional
  corrections beyond the shared-machinery core, not prerequisites for it.
- [ ] ~~TODO-6~~ **→ moved 2026-08-27: semi-continuous to `release_v1_4_0.md → TODO-8`, all other response-type reports to `release_v2_0_0.md → TODO-4`** — **Response-type track** (`_master.md` Phase 5B order):
  `nominal_… → TODO-2 (Stage 1)` + `rank_choice_… → TODO-2 (Stage 1)`
  (spliced: admit `nominal` once); `nominal_… → TODO-3..4`;
  `rank_choice_… → TODO-3` (and `→ TODO-4` under its own sub-decision);
  `semi_continuous_… → TODO-2`, `→ TODO-6`, `→ TODO-3..5`;
  `multivariate_… → TODO-2..4`; `compositional_… → TODO-5` then
  `→ TODO-2..4` (vector storage last among scalar-adjacent types);
  `longitudinal_repeated_measures_… → TODO-5` then `→ TODO-2..4` (Stage 1
  extracts the clustered-fit core from `KKGEE`, so it follows 1.0.0's
  Phase 1D.2).
- [ ] ~~TODO-7~~ **→ moved 2026-08-27 to `release_v1_4_0.md → TODO-8`** — **Censored-response track** (`_master.md` Phase 5C order):
  `censored_continuous_response.md → TODO-1..` (its TODO-1 generalizes the
  Design-layer bounds schema; everything downstream keys off it), then
  `censored_count_response.md → TODO-1..`, then
  `betaregscale_duplication.md → TODO-1..` (reuses the censored-quantile
  machinery).
- [ ] ~~TODO-8~~ **→ moved 2026-08-27 to `release_v2_0_0.md → TODO-3`** — **Multi-arm track** (`_master.md` Phase 5D):
  `multi_arm_designs.md → TODO-1` (design side; the 1.0.0 hierarchy work
  supplies the capability metadata), `→ TODO-2`, `→ TODO-3`, `→ TODO-4`
  (coordinate with TODO-6's multivariate orchestration layer — same shape),
  `→ TODO-5` (demand-gated).
- [ ] ~~TODO-9~~ **→ moved 2026-08-27 to `release_v2_0_0.md → TODO-6`** — **GPU track** (if TODO-1.9 said yes; `_master.md` Phase 5E):
  `gpu_optimizations.md → TODO-7` (backend/build design) then `→ TODO-2..5`,
  each merge gated by `→ TODO-6`'s benchmark matrix.
- [ ] ~~TODO-9b~~ **→ moved 2026-08-27 to `release_v2_0_0.md → TODO-6` (the backend architecture); only the vignette-plus-hook option, if chosen, stays 1.x** — **Quantum / QUBO track** (if TODO-1.9b said (a) vignette+hook
  or (c) full A1+A3; `_master.md` Phase 6 item 6; added 2026-08-23, user
  decision; amended the same day: **pure R + vendored open-source C++, no
  Python / `reticulate` anywhere**). Part I of `quantum_upgrade.md` only —
  Part II is recorded there as not buildable. Order: `→ TODO-2` (QUBO
  builder + penalty + repair, brute-force-exact tests at `n ≤ 12`), `→ TODO-3`
  (`qubo_sampler` hook, `"qubo_sampled"` certificate, provenance), then
  **before any external backend becomes user-reachable**: `→ TODO-9`
  (`detect_qubo_backends()` — offline-first detection of `httr2` + credentials
  (env vars or the D-Wave INI config file, parsed in base R), optional one
  HTTPS probe for QPU working graph / hybrid limits, session cache,
  test-injection override), `→ TODO-10` (`qubo_backend` dispatch: default
  `"none"` = today's MILP → SA bit-for-bit; opt-in `"auto"` chain D-Wave QPU →
  Leap hybrid → cloud Ising → classical SA; a *named* backend falls back only
  to classical SA, never to a different paid backend; size/embedding/time/cost
  guards; one `warning()` per hop; `backend_requested`/`backend_used`/
  `fallback_reason` provenance), `→ TODO-11` (R-native adapters behind one
  `qubo_submit()` interface — Stage 1: R client for D-Wave's Solver API
  (REST, `httr2`/`jsonlite` in Suggests) + R serializer for dimod's BQM file
  format for the Leap hybrid solver, plus REST adapters for cloud Ising
  services on request; Stage 2, only if TODO-5's numbers justify it: vendor
  `minorminer`'s `busclique` (Apache-2.0 C++, attributed in `inst/COPYRIGHTS`)
  for dense-clique embedding on the direct QPU; no gate-model adapter),
  `→ TODO-12` (hardware-free tests: HTTP-mocked SAPI fixtures, byte-exact
  serializer round-trips against checked-in dimod fixtures, embedding tests on
  synthetic Pegasus/Zephyr graphs, every fallback row; paid tests only under
  `EDI_RUN_PAID_BACKEND_TESTS=true` — never CI), `→ TODO-4` (R-only
  vignette), `→ TODO-5` (benchmark table; decide whether a classical
  Ising-style C++ kernel is the real follow-up), `→ TODO-6` (A3 blocks
  encoding + CQM serializer) **only if TODO-5 is positive**. Hardware per
  proposal is fixed in that plan's §I.6/§I.7.1 (A1: D-Wave Advantage /
  Advantage2 direct QPU ≲170 dense vars, Leap hybrid above; A3: Leap hybrid
  CQM; I.2: EDI's own C++ SA locally, SQBM+/Fujitsu DA/NEC VA cloud;
  gate-model QAOA dropped from the R path). Shares the backend registry /
  "never auto-route to a non-default backend" convention with TODO-9's
  `gpu_optimizations.md → TODO-7`; whichever lands first sets it. `→ TODO-7/8`
  stay explicitly unscheduled. Additive: `qubo_backend = "none"` reproduces
  1.0.0 results bit-for-bit; nothing quantum enters `Imports` (`httr2`,
  `httptest2`/`webfakes` in `Suggests` only; GPL-3-compatible Apache-2.0
  vendoring with attribution).
- ~~TODO-10: **Local machine optimization**~~ — the whole
  `local_machine_optimization.md` plan moved to v1.0.0 (2026-08-20, user
  decision; see `release_v1_0_0.md`'s item 15). Removed from this release's
  scope entirely, not just resequenced.
- [ ] ~~TODO-11~~ **(split 2026-08-27: merge + soft-deprecation → `release_v1_2_0.md → TODO-5`; the hard deletion of `DesignFixedGreedy`/`DesignFixedGreedyDOptimal` → `release_v2_0_0.md → TODO-7`)**: **Greedy-design merge**:
  `design_fixed_greedy_pair_switch_merge.md → TODO-1..10` — deletes
  `DesignFixedGreedy`/`DesignFixedGreedyDOptimal`, replacing both with
  `DesignFixedGreedyPairSwitch`. Sequenced here per its plan (after the
  1.0.0 design-hierarchy shared-engine work and `design_fixed_optimal.md`,
  both already shipped). **Note:** this deletes two public 1.0.0 classes —
  a breaking change under the 1.0.0 freeze. Before implementation, record
  the deprecation story (soft-deprecate with warnings in 1.1.0 and delete
  in 2.0.0, vs. the plan's current delete-outright shape); the explicit
  user instruction (2026-08-16) made it post-1.0.0 but did not settle the
  deprecation mechanics.
- [ ] ~~TODO-12~~ **→ moved 2026-08-27 to `release_v1_4_0.md → TODO-6`** — **Interval-censored second wave** (if TODO-1.10 said yes):
  the NPMLE/Turnbull + stratified-Cox icenReg delegation work per
  `interval_censored_survival_response_type_report.md`, tracked as new
  TODOs in a reopened/new owning plan (the original
  `interval_censored_survival_response.md` is closed in
  `../finished_features/` — do not reopen it; open a fresh implementation
  plan).
- [ ] ~~TODO-13~~ **(split 2026-08-27: the scoping → `release_v1_4_0.md → TODO-12`; implementation → `release_v2_0_0.md → TODO-5`)**: **Sequential inference scoping**:
  `sequential_inference.md` — run the scoping against the now-shipped
  1.0.0 public accessors; output is either a set of implementation TODOs
  (then decide 1.1.0 vs. 1.2) or an explicit defer note in that plan.
- [ ] ~~TODO-14~~ **→ moved 2026-08-27 to `release_v2_0_0.md → TODO-8`** — **Landscape refresh**: `response_types_landscape_report.md →
  remaining open TODOs` — refresh after the TODO-6/7 tracks ship, so the
  landscape describes the release, not the plan.
- [ ] ~~TODO-15b~~ **→ moved 2026-09-06 to `release_v1_4_0.md →
  TODO-15`** (lighten-1.1.0 pass, user decision): **KK one-stage
  Beta-regression estimator** (added 2026-08-18):
  `kk_beta_regression_one_lik_derivation.md → TODO-1..10` — a new
  estimator family (glmmTMB-reuse prototype, then a from-scratch
  Gauss-Hermite backend), off-theme for a release about inference
  quality and CPU performance on existing classes; joins v1.4.0's other
  new-estimand work.
- [ ] ~~TODO-15~~ **→ moved 2026-08-27 to `release_v1_3_0.md → TODO-7` (its TODO-1 decisions may still be taken in this file's Phase 0 sitting)** — **Sequential many-by-many design family**:
  `design_seq_many_by_many.md → TODO-1..10` — its TODO-1 decision batch
  (Atkinson rule, bootstrap shape, threshold schedule) can join this file's
  TODO-1 sitting; the implementation is additive and independent of every
  other track (it needs only the 1.0.0 shallow design hierarchy), so it may
  run in parallel with TODO-5..8 any time after v1.0.0 ships. Note its
  TODO-2 extracts shared ingestion logic from the frozen
  `DesignSeqOneByOne$add_one_subject()` path — behavior-preserving under
  golden test, per the additive constraint below.
- [ ] ~~TODO-15d~~ **→ moved 2026-08-27 to `release_v1_4_0.md → TODO-7` (custom EM estimator with three recorded open risks — not a simple addition)** — **Survival quantile regression** (added 2026-08-26):
  `survival_quantile_regression.md → TODO-1..N` (implementation plan not
  yet written) — `InferenceSurvivalQuantileRegr` plus
  `InferenceSurvivalKKQuantileRegrIVWC`/`OneLik`, a custom self-consistent
  EM estimator for general interval-censored data (no existing
  `quantreg::crq()`-based path covers this), bootstrap + heuristic
  asymptotic-sandwich inference, and KK randomization inference. Additive,
  no decision gate. Open risks flagged in the plan (EM-to-Peng-Huang
  reduction unverified until tested, sandwich variance unproven for
  interval censoring, randomization-inference performance unresolved)
  carry into its implementation plan. May run in parallel with every
  other track; independent of TODO-15b/15e.
- [ ] ~~TODO-15e~~ **→ moved 2026-09-06 to `release_v1_2_0.md →
  TODO-16`** (lighten-1.1.0 pass, user decision): **Count quantile
  regression** (added 2026-08-26): `count_quantile_regression.md →
  TODO-1..N` (implementation plan not yet written) —
  `InferenceCountQuantileRegr` plus
  `InferenceCountKKQuantileRegrIVWC`/`OneLik`, Machado & Santos Silva
  (2005) jittered `rq()`. Moved beside v1.2.0's quantile-regression C++
  kernel (`quantile_regression_cpp_kernel_spec.md → TODO-1` there) rather
  than shipping ahead of the native kernel it should eventually share
  machinery with.
- [ ] ~~TODO-15f~~ **→ moved 2026-08-27 to `release_v1_4_0.md → TODO-2..3` (one plumbing sweep with the rename)** — **Competing risks for survival responses** (added
  2026-08-27): `competing_risks_response.md → TODO-1..9` — gated on its
  TODO-1 (pursue at all; v1 = exact/right-censored only; `event_type`
  storage shape; `cause =` as an inference-class argument; `cmprsk` in
  `Suggests`). Wave 0 (storage + replay) **must be spliced with TODO-15c**
  (the `dead → uncensored` rename) — both rewrite the 31 `Surv(y, dead)`
  call sites and `get_effective_dead()`; do them in one sweep. Waves 1–2
  (cause-specific Cox/log-rank; CIF/Gray/RMTL) target v1.1.0; Wave 3a
  (Fine-Gray via `cmprsk::crr`) if the `Suggests` dependency is accepted;
  Wave 3b (counting-process Cox kernel) is a later kernel spec that also
  serves a future recurrent-events plan. Independent of every other track
  except 15c.
- [ ] ~~TODO-15g~~ **→ moved 2026-08-27 to `release_v1_4_0.md → TODO-4`** — **Cure-fraction (mixture-cure) survival inference** (added
  2026-08-27): `cure_fraction_survival_inference.md → TODO-1..6` — gated on
  its TODO-1 (pursue at all; default `estimand = "latency"`; native kernel
  in the first wave or delegation only; `flexsurvcure` in `Suggests`).
  Small standalone inference-class addition on the existing `survival`
  type; sequenced after TODO-15f and the inference audit's count-offset
  item; may be deferred to 1.2 without loss.
- [ ] ~~TODO-15c~~ **→ moved 2026-08-27 to `release_v1_4_0.md → TODO-2` (same sweep as the competing-risks `event_type` column; the user's 2026-08-19 "full hard rename" decision is unchanged, only its release slot)** — **`dead` → `uncensored` rename** (added 2026-08-19, user
  decision): `../finished_features/v1_0_0/interval_censored_survival_response.md →
  TODO-29` — rename the survival event/censoring indicator `dead` to
  `uncensored` (R, C++, docs, Python binding), now that left-/
  interval-censoring means `dead` no longer accurately describes the field.
  Wide blast radius (~576 R occurrences, `src/*.cpp`/`*.h`, Python
  binding).
  - Decided 2026-08-19 (owner): full hard rename in R, C++ and Python, no compat alias; see [DECISION-v1.1.0-TODO-15c](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-15c).
  Touched `.cpp`/`.h` files must be
  recompiled per this repo's targeted-compile-only rule (never a full
  `R CMD INSTALL`/`pkgbuild::compile_dll()`/`load_all(compile=TRUE)`).
  Additive-adjacent but touches shared survival files, so avoid
  interleaving with TODO-6's response-type track or TODO-12's
  interval-censored second wave on the same files at the same time.
- [ ] TODO-17a: **Count exposure offset** (added 2026-08-27):
  `count_exposure_offset.md → TODO-1..5` — `exposure =` on every count
  class and kernel; unlocks the standard rate-ratio trial analysis
  (inference audit #5, rank 1). Small; no dependencies.
- [ ] TODO-17b: **→ superseded 2026-12-01 by v1.1.0-TODO-294** (`hc_sandwich_standard_errors_all_classes.md`, HC0-HC5 for every applicable class; this item's five TODOs are its TODO-1..3 and TODO-9). **HC-robust standard errors** (added 2026-08-27):
  `heteroskedasticity_robust_standard_errors.md → TODO-1..5` — `se_type =
  HC0..HC3` on `InferenceContinOLS` and `InferenceIncidRiskDiff`; shared
  sandwich helper extracted from the Lin class (inference audit #1). Small;
  the helper is reused by 1.4.0's 2SLS classes.
- [ ] ~~TODO-17c~~ **→ moved 2026-09-06 to `release_v1_4_0.md →
  TODO-16`** (lighten-1.1.0 pass, user decision): **Small estimand
  additions** (added 2026-08-27): `small_estimand_additions.md →
  TODO-1..7` — Hedges' g, win odds / Brunner-Munzel across all six types,
  Mantel-Haenszel OR/RD, non-inferiority / equivalence conveniences,
  unconditional QTE, log-link QMLE / Gamma-log for continuous
  non-negative `y` (inference audit #6, #11, #17–#20). A grab-bag of new
  estimands, not a fix to an existing one; joins v1.4.0's InferenceSuite
  summary additions.
- [ ] TODO-17d: **Nominal one-vs-rest vignette** (ownership resolved
  2026-09-06, user decision: `_master.md`'s thematic-release-split
  summary is the single authoritative statement of this item's release
  placement — `release_v1_4_0.md`'s and `release_v2_0_0.md`'s competing
  mentions are corrected to point here rather than claim it
  independently). Decided 2026-11-27 (owner, DECISION-v2.0.0-TODO-1h):
  no; TODO-1b (vignette section + cross-reference to the multivariate
  plan) ships here. The report stays in `v1_4_0/` (other plans link
  into it by line number) and a true multinomial response type goes to
  v4.0.0 (`release_v4_0_0.md → TODO-6`).
- [x] ~~TODO-17e~~ **→ moved 2026-09-23 to `release_v1_0_5.md → TODO-1`** *(pointer ticked 2026-11-19: its target v1.0.5-TODO-1 is ticked; from the TODO audit's pointer check)*
  (2026-09-23 bug-fix/feature split, user decision): **Reusable-bootstrap-
  worker support for `InferencePropZeroOneInflatedBetaRegr`** —
  `../finished_features/v1_0_5/reusable_bootstrap.md → TODO-1..6`. A fix to already-shipped
  functionality, not new v1.1.0 capability — moved with the rest of this
  release's audit-found/correctness items to the new patch release so it
  isn't gated on v1.1.0's Phase 0 decisions.
- [ ] ~~TODO-17f~~ **→ moved 2026-09-06 to `release_v1_4_0.md →
  TODO-17`** (lighten-1.1.0 pass, user decision): **NegBin mixture
  marginal estimand** (added 2026-08-27): `marginal_estimand_report.md →
  TODO-10` — extend `set_estimand("marginal_mean_diff"/"marginal_ratio")`
  to `InferenceCountZeroInflatedNegBin` and `InferenceCountHurdleNegBin`.
  Response-family estimand extension, not a fix; joins v1.4.0's suite
  summary additions (moved alongside its natural companion TODO-17c).
- [ ] ~~TODO-17g~~ **→ moved 2026-09-06 to `release_v1_2_0.md →
  TODO-17`**: **Ordinal KK GEE Bayesian bootstrap**
  `ordinal_kk_gee_bayesian_bootstrap.md` — restore weighted refits that use
  the primary `multgee::ordLORgee` estimating equations and matched/reservoir
  clustering, then enable the guarded capability after parity and calibration
  tests. Moved beside v1.2.0's ordinal GEE C++ kernel, which these native
  weighted refits should share machinery with.
- [ ] ~~TODO-17h~~ **→ moved 2026-09-06 to `release_v1_2_0.md →
  TODO-17`**: **Ordinal stereotype-logit Bayesian bootstrap**
  `ordinal_stereotype_logit_bayesian_bootstrap.md` — implement weighted
  refits of the native stereotype-logit estimator and enable its registry
  capability only after draw-level parity tests.
- [ ] ~~TODO-17i~~ **→ moved 2026-09-06 to `release_v1_2_0.md →
  TODO-17`**: **Ordinal adjacent-category-logit Bayesian bootstrap**
  `ordinal_adjacent_category_logit_bayesian_bootstrap.md` — replace the
  cumulative-logit surrogate in weighted draws with the native
  adjacent-category likelihood before enabling the capability.
- [ ] TODO-17j: **Ordinal model-coefficient randomization CIs**
  `ordinal_model_coefficient_randomization_confidence_intervals.md` — add
  estimand-scale CI inversion while preserving the existing randomization-test
  and randomization-bootstrap p-value capabilities.
- [ ] TODO-17k: **Incidence randomization CIs**
  `incidence_randomization_cis.md` — implement per-estimand-scale Zhang exact
  intervals and remove the temporary incidence CI disable only after tests
  demonstrate that bounds no longer reuse a log-odds-ratio scale incorrectly.
- [ ] TODO-17l: **Negative-binomial dispersion reparameterization**
  `../bug_fix_plans/v1_1_0/negbin_dispersion_convergence.md → TODO-1..4` — replace the unbounded
  `log_theta` coordinate with an attainable Poisson-boundary parameterization
  (`phi = 1/theta` or `log(phi)`) across ZINB, plain NegBin, and hurdle-NegBin;
  rederive score/Hessian and downstream covariance/warm-start consumers;
  retain the completed boundary-acceptance mitigation as a compatibility
  bridge until parity and non-overdispersion regression tests pass.
- [ ] ~~TODO-17m~~ **→ moved 2026-09-06 to `release_v1_2_0.md →
  TODO-18`, reframed as a rolling non-gating track** (lighten-1.1.0 pass,
  user decision): **Full test coverage triage** (added 2026-08-29):
  `full_test_coverage.md → TODO-1..10` — take Codecov's line coverage
  from 64.79% into the high 90s. Pure test-writing/CI-plumbing with zero
  dependency on any other item in any release; it was in v1.1.0 only
  because it was added while that release was being planned, not because
  anything here needs it. Runs whenever convenient starting in v1.2.0;
  the coverage-floor CI gate (Phase 4) is the only piece that should wait
  for the bulk of Phase 2/3 to land first, wherever that ends up.
- [ ] TODO-17n: **Wilkinson r-out-of-k combined-evidence test, Stage 1**
  (added 2026-08-30): `wilkinson_combined_pval.md → TODO-2` —
  `InferenceSuite`'s existing `combined_evidence$pval` (Cauchy combination
  test) answers "does at least one applicable procedure detect a signal,"
  but structurally cannot answer "do most agree" (its tan-transform
  statistic is always dominated by the smallest p-value). Stage 1 ships a
  plain descriptive vote-count field (`vote_fraction`, overall and
  per-estimand) — cheap, no new theory. No dependencies on other 1.1.0
  items.
- [ ] ~~TODO-17n (Stage 2)~~ **→ moved 2026-09-06 to `release_v1_4_0.md
  → TODO-18`** (lighten-1.1.0 pass, user decision): `wilkinson_combined_pval.md
  → TODO-1 (gate), TODO-3..4` — the formal r-th-order-statistic test,
  gated on deciding whether its bootstrap/permutation null-calibration
  cost (no closed-form result exists under arbitrary dependence, unlike
  CCT) is worth it. The TODO-1 gate decision may still be taken in this
  release's Phase 0 sitting; only the implementation moves.
- [x] ~~TODO-17o~~ **→ moved 2026-09-23 to `release_v1_0_5.md → TODO-2`** *(pointer ticked 2026-11-19: its target v1.0.5-TODO-2 is ticked; from the TODO audit's pointer check)*
  (2026-09-23 bug-fix/feature split, user decision): **Randomization CI
  affine-shift reuse** — `randomization_ci_affine_shift_reuse.md →
  TODO-1..7` (plus a decision-gated TODO-8). Revives a dead fast path
  (`cached_values$t0s_rand` never assigned) so a randomization CI for a
  linear statistic costs one null distribution instead of ~20–35. A
  performance/correctness fix to already-shipped v1.0.0 machinery, not new
  v1.1.0 capability. **Interaction note (2026-09-04; jump formula
  corrected 2026-09-05 per TODO-17x §B, itself now also in
  `release_v1_0_5.md`):** once this lands, a tier-1 class's `p(δ)` is an
  exact step function of δ, so TODO-17w (Brent, below) does not apply to
  it and Robbins–Monro (moved to `release_v1_2_0.md → TODO-21`) is moot on
  it.
- [x] ~~TODO-17p~~ **→ moved 2026-09-23 to `release_v1_0_5.md → TODO-3`** *(pointer ticked 2026-11-19: its target v1.0.5-TODO-3 is ticked; from the TODO audit's pointer check)*
  (same split): **Wire the unused OLS randomization-distribution kernel;
  triage dead kernels** — `ols_randomization_distr_cpp_wiring.md →
  TODO-1..6`. Wires a complete, exported, never-called C++ kernel
  (`compute_ols_distr_parallel_cpp`) so `InferenceContinOLS` gets a fast
  randomization distribution instead of falling through to the R-level
  reused-worker loop; also triages eight other dead kernel exports.
  Multiplicative with the moved TODO-17o.
- [x] ~~TODO-17q~~ **→ moved 2026-09-23 to `release_v1_0_5.md → TODO-4`** *(pointer ticked 2026-11-19: its target v1.0.5-TODO-4 is ticked; from the TODO audit's pointer check)*
  (same split): **Guard the unguarded information-matrix inverses** —
  `../finished_features/v1_0_5/guard_unguarded_information_inverse.md → TODO-1..5`. Correctness, not
  performance: five kernels invert a free-parameter information block with
  a bare `.inverse()` and no invertibility check, unlike their siblings —
  a near-singular fit today yields a finite, wildly wrong SE with no
  warning.
- [ ] ~~TODO-17r~~ **→ moved 2026-09-06 to `release_v1_2_0.md →
  TODO-19`** (lighten-1.1.0 pass, user decision): **Inference-object
  serialization** (added 2026-09-01, user decision): `save_load_api.md →
  section E (E-1..E-7)`. Make a fitted `Inference` object a supported
  `saveRDS()`/`readRDS()` unit, mirroring the v1.0.0 Design-side audit.
  Persistence infrastructure, off-theme for an inference-quality/
  performance release; **E-2's `owns_state` audit is cheapest after
  TODO-17y (ModelSelection Phase A) and every other 1.1.0 item that adds
  `Inference`-side state has landed** — which is itself a reason to run
  this after 1.1.0, not during it.
- [ ] TODO-17s: **Multistart for the nonconcave likelihood kernels —
  documented-failure tranche only** (added 2026-09-03, user decision;
  **narrowed 2026-09-06, user decision, to lighten this release**):
  `multistart_nonconcave_likelihoods.md → TODO-1..10`, scoped in 1.1.0 to
  the kernels with a *documented* failure mode: ZINB / ZIP / hurdle
  NegBin in `(β, log θ)` (the boundary-runaway failure `TODO-17l` and
  `em_algorithm_zero_inflated_mixtures.md` exist to patch) and beta
  regression. Builds the shared infrastructure regardless — one new leaf
  header `src/optimization_multistart.h`
  (`optimize_fixed_likelihood_multistart()` wrapping the existing
  `optimize_fixed_likelihood()`; family-specific deterministic starts + a
  reproducible random layer from a private `edi_rng::RRng`, never R's
  stream), three new kernel arguments (`n_random_starts`,
  `multistart_jitter_sd`, `multistart_seed`), four provenance fields, a
  `get_multistart_dispatch_policy()` table mirroring the cold-start one,
  and `set_multistart()` on the abstract class. **Bit-for-bit** whenever
  the primary start already reaches the best optimum found, on every
  replicate (warm-started) fit, and on every concave kernel. Python
  `edi_kernels` parity included. Shares the "new leaf header, targeted
  compile only" discipline with TODO-17q.
- [ ] ~~TODO-17s (remainder)~~ **→ moved 2026-09-06 to `release_v1_2_0.md
  → TODO-20`**: applying the same infrastructure to the kernels with no
  documented failure — GLMM / LMM / frailty marginal likelihoods, ZOIB,
  stereotype logit, Clayton-copula and dependent-censoring survival,
  ordinal cauchit (the `fast_ordinal_glmm.cpp` 5-point sweep is
  unconditionally bit-for-bit and may land with either tranche), and
  Tukey-bisquare robust regression (additionally starts from a converged
  Huber fit instead of OLS).
- [x] TODO-17t: **Algorithm choice audit** (survey; no code) (added *(ticked by the TODO audit 2026-11-17: metadata/new_feature_plans/v1_0_5/algorithm_choice_audit.md:33; metadata/new_feature_plans/v1_0_5/algorithm_choice_audit.md:47; metadata/new_feature_plans/v1_0_5/algorithm_choice_audit.md:724; metadata/new_feature_plans/v1_0_5/algorithm_choice_audit.md:462;...)*
  2026-09-03, user decision): `algorithm_choice_audit.md`. Complements
  `performance_profiling_and_upgrades.md` (which asks "is the
  implementation fast?") by asking "is the chosen algorithm the right
  one?" per kernel/problem class, with citations and a verdict (keep /
  keep tracked elsewhere / prototype / adopt). Pure document; kept in
  1.1.0 because it costs nothing and TODO-17w (Brent) is already one of
  its Adopt verdicts. **The A/B testing harness the survey's Prototype
  verdicts need — `algorithm_ab_testing_framework.md → TODO-1..4` — and
  the two Prototype items gated on it (Robbins–Monro, EM hybrid start)
  moved 2026-09-06 to `release_v1_2_0.md → TODO-21`**, below: their
  outcome is "win uncertain, validate first," which is exploratory work
  in the same spirit as the profiling lane, not a release-gating item.
  No default changes without a human reading the harness's report, per
  that plan's own rule.
- [ ] TODO-17w: **Brent's method for the score / gradient / Bartlett-LR CI
  inverters** (added 2026-09-04, user decision): `brent_ci_inversion.md →
  TODO-1..3`. `pval_invert_ci_cpp` (`lrt_ci_newton.cpp:214-282`) polishes
  the bracket by pure bisection while the LR inverter in the same file
  (`lrt_ci_nr_cpp`) already uses Newton; Brent–Dekker on the same bracket
  cuts ~20 constrained refits per bound to ~5–8 with the bound unchanged
  within `tol = 1e-6`. **Adopt**, not Prototype — deterministic
  root-finder swap on an exactly-evaluable `p(δ)`, gated on the existing
  CI tests rather than the algorithm-choice A/B harness (moved
  2026-09-06 to `release_v1_2_0.md → TODO-21`); `method = "bisection"` kept
  as an escape hatch. Independent of every other 1.1.0 item.
  (`algorithm_choice_audit.md → row M`; explicitly *not* a
  Garthwaite–Buckland case — see that plan's scope note — and explicitly
  *not* applicable to the randomization CI search either, whose `p(δ)` is
  a step function after TODO-17o; see that plan's interaction section.)
  - See also (research triage, 2026-11-19): Chandrupatla / ITP / modAB root-finders instead of textbook Brent for pval_invert_ci_cpp (`likelihood-ci-inversion#43925959437.1`).
  - See also (research triage, 2026-11-19): Log-binomial gradient CI is bisection, not Brent: fix inventory row, add to Brent plan (`likelihood-ci-inversion#43925959437.2`).
  - Progress 2026-12-14: `pval_invert_ci_cpp` refines each bracket with `edi_root_1d` (Brent; `method = "itp"` and a verbatim
    `"bisection"` are also available) and follows DECISION-v1.1.0-TODO-311h on NaN. Refits per bound went from 21.7 to 7.5
    (score) and from 23.2 to 9.0 (gradient), over 7 classes at n = 50 / 200 / 1000. Bounds agree with the old kernel within
    1e-6 in 626 of 682 calls. The rest differ by up to 1e-4 through warm-started refits, so the plan's "same bound within
    tol" gate holds only for deterministic p-curves.
  - Decided 2026-12-14 (owner): re-check each final bound with one cold-start refit; see [DECISION-v1.1.0-TODO-17w](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-17w).
  - Done 2026-12-14: the cold-refit recheck per bound (`edi_ci_inversion_cold_check()` / `edi_cold_lik_test_pval()` in
    `inference_ext_ci_inversion.R`; test `test-ci-inversion-cold-refit-check.R`). It normally costs 1 extra refit per bound
    (2 per CI); a bound that fails the check is searched again with cold refits (about 6 more). On the ZINB gradient
    fixture the lower bound is now -0.69642, the cold-refit root (Brent alone had given -0.7173). Over 42 benchmark CIs no
    re-search was triggered. Refits per bound: 8.5 (score) and 10.0 (gradient), against 21.7 / 23.2 with bisection.
    Median CI time roughly halved. Judgment calls for the owner to confirm: a failed cold refit keeps the warm bound;
    the Monte Carlo Bartlett types are skipped.
  - 2026-12-15: the ZINB disagreement that motivated the check was a ZINB kernel problem. Cold null refits stopped at
    a worse local optimum; the ZINB multistart (v1.1.0-TODO-326) removes it, and the cold-refit root is now -0.71733,
    the bound the warm search alone gave. The check is kept, since it guards any kernel against the same failure;
    `test-ci-inversion-cold-refit-check.R` is re-pinned.
- [x] ~~TODO-17x~~ **→ moved 2026-09-23 to `release_v1_0_5.md → TODO-5`** *(pointer ticked 2026-11-19: its target v1.0.5-TODO-5 is ticked; from the TODO audit's pointer check)*
  (2026-09-23 bug-fix/feature split, user decision): **Randomization CI
  construction audit** — `randomization_ci_construction_audit.md →
  TODO-1..4`. §A found and fixed a real bug (six log-hazard-ratio Cox-
  family classes' randomization CI reported on the wrong scale, now
  refused with an explanation); §B closed a misreading with no code
  change. Both findings are about already-shipped v1.0.0 randomization-CI
  machinery, not new v1.1.0 capability.
- [ ] TODO-17y: **`ModelSelection` Phase A + the selection-inclusive
  randomization test** (moved from `release_v2_0_0.md → TODO-6h` on
  2026-09-05, user decision; **widened 2026-09-06, user question, to
  cover every design family**): `model_selection_framework.md →
  TODO-1..8` (Phase A parts; TODO-9 stays a narrower, response-type-only
  remainder). **Why it can move:** the selection-inclusive randomization
  test — wrap the whole choose-then-fit pipeline as the randomization
  statistic, redraw `w` from the design, re-run per replicate; exact
  under the sharp null for any selection rule — needs no `Design`-level
  fold/split substrate at all. It is a client of `InferenceRandCustom`
  (`inference_rand_custom.R`; replaced the prior `set_custom_
  randomization_statistic_function()` hook in 2026-09-13's
  `fix_custom_randomization_statistic.md`, `finished_features/`) plus the
  registry, and every design's redraw-of-`w` mechanism for the
  per-replicate re-run already exists and is design-agnostic. ~~Under
  fully treatment-blinded
  selection it commutes with the test, collapsing to the plain
  randomization test of the winner at zero extra cost, with CI inversion
  by de-treating once per δ.~~ **Removed 2026-09-06 (user): blinding is
  stripped from the plan — `w` is in every fit, every replicate re-runs
  the full pipeline, CI inversion is a full re-run per δ (hence
  post-grant, paired with the Garthwaite–Buckland driver — 2026-09-07,
  see the plan's TODO-7), and the cost
  is embarrassingly parallel over `set_num_cores()`'s fork/`mirai`
  pool.** **Why it widened past fixed designs (2026-09-06):** the one
  thing that did still need design cooperation — CV folds for the
  comparative-criteria layer — turns out to
  already exist too. `resolve_resampling_unit()`
  (`inference_ext_exchangeable_resampling_units.R:15-33`) dispatches on
  matching/clustering/blocking structure, never on whether treatment
  assignment was fixed-upfront or sequential, and already returns
  `"matched_set"` for KK-family sequential matching designs exactly as it
  returns `"pair"` for a fixed matched-pair design — the same dispatch
  the bootstrap already relies on for both. The original 2026-09-05
  slating of "matched-pair/cluster/sequential designs" into Phase B had
  conflated this plan's (weak) CV-fold need with sample splitting's
  (genuinely hard) requirement that a subject subset be its own valid
  design realization — a conflation corrected the same day this file's
  header records it. **Scope (the pilot, widened):** every design family
  EDI supports (completely randomized, blocked, stratified, matched-pair,
  cluster, sequential matching-on-the-fly including KK14/KK21), continuous
  + incidence, grid `~w`/`~w + .`/`~w * .` (TODO-1(d), 2026-09-06),
  tier-gated criteria (AIC/BIC at `"full"`, QIC at `"quasi"`, scoring
  rules everywhere; cross-tier AIC refused), a provenance object, the
  per-replicate re-run parallelized over `set_num_cores()`'s pool with
  `method = "auto"` dispatch, naive inference on a selection-tainted winner as a
  typed refusal, and the simulation study (naive inflation → exact size →
  coverage → power cost). Stretch: (e) simultaneous max-|t| bands; (f)
  the rejection-sampled conditional randomization test
  (`selective_inference_post_selection.md → TODO-7`, unblocked by this
  item). Only the remaining response types (count, proportion, survival,
  ordinal) are left to TODO-9, now `release_v1_4_0.md → TODO-21` (owner decision
  2026-11-27, [DECISION-v2.0.0-TODO-6h](COMPLETED_DECISIONS.md#DECISION-v2.0.0-TODO-6h)).
  **Additive:** a new workflow object beside `InferenceSuite`; no default
  of any existing class changes. Consumes TODO-17z's check results (now `release_v1_3_0.md → TODO-5..6`)
  as assumption gates once both exist; with 17z in v1.2.0 the optional gate
  waits for that release (the gate is optional for the pilot;
  the assumption-light fallback class is mandatory regardless).
  Externally: this is also the scoped deliverable of a funding proposal,
  re-scoped 2026-09-06 to this widened Phase A and carrying no blinding
  claims.
- [ ] ~~TODO-17z~~ **→ moved 2026-10-20 to `release_v1_3_0.md → TODO-5..6`** (user decision, lighten-1.1.0 pass 2): `ModelDiagnostics` — declaration contract + pilot batteries.
- [ ] TODO-18: **Consolidate duplicated parallelization primitives**
  (added 2026-09-07, user decision): `consolidate_parallelization_code.md
  → TODO-3..4`; its TODO-1 and TODO-2 shipped in v1.0.5 (see below). Maintenance, not a
  feature — no output/behavior change.
  `Inference$par_lapply` is already a shared chunked-map parallel helper
  reused by ~10 bootstrap/randomization classes, backed by shared
  construction/lifecycle helpers in `globals.R`; `SimulationFramework$run()`
  and `InferenceSuite$run_all_inference()` hand-roll their own backend
  selection instead, for real documented reasons (a stateful
  copy-on-write pool with rolling dispatch, and a zero-blast-radius
  `mcparallel`/PID-kill dispatcher respectively — see
  `parallel_fork_cluster_test_safety.md`'s TODO-5). This item does **not**
  unify those three scheduler shapes; it extracts three sub-pieces that
  duplicate across them and have already drifted: worker single-threading
  env-var setup (defined once for `clusterCall()`, hand-rederived once for
  `mcparallel` children), and, until v1.0.5, the mirai
  poll/liveness-check/stop-on-death loop and two inconsistent
  `ensure_mirai_daemons` implementations.
  Independent of every other 1.1.0 item; no dependency on the decision
  batch. It rebases onto `release_v1_0_5.md → TODO-57` (Bayesian bootstrap
  performance), which ships first. The two meet only where `par_lapply`'s
  mirai branch calls `ensure_mirai_daemons`.

  **Scope reduced 2026-11-03** (owner request, `release_v1_0_5.md →
  TODO-182`): the 2026-10-07 conditional split no longer applies, because
  plan TODO-1 was pulled into v1.0.5 for a bug fix, not because of TODO-57.
  One `ensure_mirai_daemons()` now lives in `globals.R`. TODO-182 also removed
  the private `.settle_mirai_tasks` and `.mirai_daemons_alive`, and moved all
  three polling sites onto `poll_mirai_tasks()` (plan TODO-2). Left for this
  item: plan TODO-3 (worker single-threading setup) and TODO-4.
  `ensure_mirai_daemons()` still inlines the worker env-var list, so count that
  site too.
- [ ] TODO-19: **"Lock-and-key" (Design/Inference) metaphor rotated into
  documentation** (added 2026-09-08, user decision; scope widened same day
  to every doc surface; went through several narrowing/refinement rounds
  same day, all user decisions, ending with "lego" dropped entirely):
  `lock_key_metaphor.md` (renamed from `lego_metaphor.md`) → TODO-2..7.
  Pure prose — no code, no public API, no tests. **Design = lock**
  (capabilities fix at construction), **Inference = key** (declared
  required capabilities are its cut teeth) — settled by
  `InferenceSuite$run_all_inference()`'s one-lock-many-keys usage pattern.
  Two confirmed gates: **warding** (`Design$applicable_inference_class_names()`'s
  coarse metadata-only predicate, no object constructed) then **bitting**
  (the fine `capabilities()`/`supports()` check); the **shear line** names
  the all-or-nothing moment every declared capability must align
  simultaneously (`get_effective_capabilities()`, no partial credit). Real
  locksmith terms **bow** (key) / **housing** (lock) name the internal
  parts (e.g. `likelihood_tier`) that are real but never checked by the
  other side. **Final framing: a key-operated measuring instrument, not a
  door.** `Inference$new(design)` assembles a machine rather than unlocking
  access to a separately-explored room — turning the key both gates
  (capability check) and configures (which computation the assembled
  instrument runs), the same mechanism a real keyed selector-switch meter
  uses. That's why different valid keys legitimately report different
  numbers from the same design (different circuits through one instrument,
  not different tools brought in afterward) — the reason
  `run_all_inference()` reports multiple differing results by design.
  Placements: `README.md` Highlights bullet (top-level only), `R/EDI/
  vignettes/extending-edi.Rmd`'s "How EDI classes are built" section
  (highest value — carries the full picture, mechanism already documented
  there, unnamed), the pkgdown home (a second tagline, not the
  keyword-optimized meta description), the `?EDI` package-level roxygen
  block (`EDI.R`), `DESCRIPTION`'s `Description:` field (one plain factual
  clause, not a slogan, given CRAN's plain-language expectation for that
  field and the imminent submission — lowest-cost item to drop if a
  reviewer flags it), and an optional `CITATION.cff`/`inst/CITATION`
  mention if either has a natural free-text slot. Doc-only knit/parse
  checks, not an `R CMD check`, no package rebuild; independent of every
  other 1.1.0 item.
- [ ] TODO-20: **Harden the capability/slow-path registries — single
  source of truth** (added 2026-09-08, user decision):
  `harden_registry.md → TODO-1..4`. Maintenance, not a feature — no
  output/behavior change. Eliminates
  `EDI_INFERENCE_LEGACY_EXCLUDED_CAPABILITIES`
  (`inference_class_registry.R`), a hardcoded "migration debt"
  capability-exclusion list whose three entries are provably redundant
  with what the affected classes already say about themselves — verified
  by a read-only, 39-class audit: exactly the same three classes, nothing
  more, nothing less. Folds them into the already-permanent
  `EDI_INFERENCE_EXCLUDED_CAPABILITIES` list as plain data (a dynamic
  package-load-time resolver was prototyped and rejected as unnecessary
  risk — see the plan's "Decision: static data, not a runtime resolver"),
  with a test-only (never package-load-time) drift-detection check added
  alongside. Surfaced two further, larger fact-duplication issues in the
  same session that this TODO does **not** attempt, both documented in the
  plan as explicit follow-on work: `comprehensive_tests.R`'s own four
  pre-registry hardcoded exclusion lists plus two single-class
  special-cases (needs a class-by-class structural-vs-performance sort,
  its own scoping pass first — "Finding 2"), and a recheck of the ~82
  already-registry-backed `EDI_COMPREHENSIVE_SLOW_PATHS` category-bucket
  entries for staleness (mechanically identical to this session's
  already-completed `exact_operations` recheck, just larger — "Also still
  open"). Independent of every other 1.1.0 item; no dependency on the
  decision batch.
- [ ] TODO-21: **Design/inference dependence-structure guard** (added
  2026-09-09; revised same day after a challenge to the first draft's
  scope — see the plan's opening note): `design_inference_dependence_
  guard.md → TODO-1..7`. Closes a registry blind spot: `discover_
  applicable_inference_classes()` only checks whether a design gives a
  candidate class structure it *requires* (`requires_kk`/
  `requires_blocking`), never whether the design *imposes* dependence
  (blocking, KK/matching pairs, clustering) the class's Wald-path variance
  ignores. **Not a uniform gate** — a tiered severity model, since the
  direction of the naive-SE error depends on estimand linearity: Tier 0
  (`ci_method = "rand"` is exact regardless, since the design's own
  re-randomization already respects blocking/matching/clustering — no
  action needed); Tier 1 (a linear-contrast class, e.g.
  `InferenceAllAverageDiff`, ignoring blocking/matching on the Wald path
  is provably conservative, never anti-conservative — stays in
  `run_all_inference()`'s default sweep (excluding it would remove a
  legitimate estimand, not just a redundant restatement — the suite's
  documented "many valid keys" design) but now raises a real, once-per-
  session-throttled `warning()` and carries a `dependence_note` results-
  column flag rather than sitting silent and unlabeled next to an exact
  number); Tier 2 (a nonlinear-link class, e.g. logistic regression,
  ignoring blocking/matching risks noncollapsibility attenuation *and* an
  understated SE — or any class ignoring clustering, which understates SE
  outright — hard-gated on the specific Wald-path compute methods, not on
  `$new()`, so `rand`-path methods on the same object stay exact and
  unblocked). Tier 2 gets the new `dependence_naive_on_design` discovery
  bucket, excluded from `run_all_inference()`'s default run with a steer
  toward the KK pair family for matched pairs. Tier assignment is a
  cheap lookup, not a per-`(class, design)` derivation: a one-time
  `splits_arms`/`shares_arm` classification per *design class* (TODO-2a —
  mechanical, fixed by which component it composes) crossed with a
  `estimand_linearity` link-function lookup per *inference class*
  (TODO-2b, defaulting conservatively to "nonlinear_link"); its own
  TODO-1 decision batch (gate placement, linearity rubric, two-speed
  clustering rollout since it has no corrected alternative until 5Y ships
  in v2.0.0) joins the Phase 0 sitting. Additive per this release's
  standing constraint: no result changes for Tier 0, Tier 1, or any class
  that already declares the capability it's run against. Independent of
  every other 1.1.0 item; companion to `cluster_robust_inference_glmm_
  gee.md` (5Y, v2.0.0), which this plan does not duplicate or block on.
  **Also surfaced (TODO-4c), and tracked whether it ships here or as its
  own item, a pre-existing, more general bug in `InferenceSuite`'s Cauchy
  combined-evidence weighting**: `run_all_inference()`'s `methods = NULL`
  default already fans out to every applicable method sentinel per class
  (up to 13, not just `rand`), and the default `"estimand_grouped"`
  weighting counts *rows* (`table(estimand)`) rather than distinct
  classes — correctly balancing across estimand groups but letting a
  class with more supported methods outvote a comparable single-method
  class within one, independent of dependence structure entirely (see the
  "Known gap found 2026-09-09" addendum in
  `../finished_features/v1_0_0/inference_suite_plan.md`, which documented the
  original per-class design intent this drifted from). Fix: one
  highest-priority row per `(class, estimand)` feeds `combined_evidence`;
  `results_table` display is unaffected.
- [x] ~~TODO-22~~ **→ moved 2026-09-23 to `release_v1_0_5.md → TODO-6`** *(pointer ticked 2026-11-19: its target v1.0.5-TODO-6 is ticked; from the TODO audit's pointer check)*
  (2026-09-23 bug-fix/feature split, user decision):
  **`InferenceSurvivalGLMMWeibullFrailtyLoggammaOneLik` optimizer
  stability** — `../bug_fix_plans/v1_0_5/clayton_loggamma_frailty_optimizer_stability.md →
  TODO-1..4`. A ~200× bimodal slowdown found via a comprehensive-test-
  harness timing investigation, traced to an unbounded C++ optimizer
  parameter plus a stale-gradient mismatch. A performance/correctness fix
  to an already-shipped class, not new v1.1.0 capability.
- [x] ~~TODO-39~~ **→ moved 2026-10-07 to `release_v1_0_5.md → TODO-57`** *(pointer ticked 2026-11-19: its target v1.0.5-TODO-57 is ticked; from the TODO audit's pointer check)*
  (user decision, the same day it was added): **Bayesian bootstrap
  performance: parallel scaling and native weighted refits** —
  `../bug_fix_plans/v1_0_5/bayesian_bootstrap_performance.md → TODO-1..9`. It fixes
  already-shipped resampling dispatch that misfires (a serial blocklist with
  no recorded reason, per-job shipping of every draw, and a gate that never
  picks serial), plus R-side Cox, Weibull and OLS refits. That is a
  v1.0.5-type fix under the 2026-09-23 split rule. TODO-18 above rebases
  onto it. Their only contact point is `ensure_mirai_daemons`, already unified
  in v1.0.5 (`release_v1_0_5.md → TODO-182`).
- [ ] TODO-16: **Release mechanics**: see `release.md` for the full generic
  checklist (win-builder/mac-builder, check profile, submission artifacts,
  CHANGELOG, version bump, tagging/pushing/submitting go-ahead, post-
  acceptance plan moves) — run it on the 1.1.0 candidate; `edi_kernels`
  1.1.0 wheel ships from the same commit family, per `release.md`'s
  Python-coordination section.

- **`TODO-23`** (added 2026-09-16, user decision; *(maintenance)*, no
  user-visible effect): **`lintr` policy** — `implement_a_lintr.md →
  TODO-1..4`. EDI has no `.lintr` and its house style (`=` assignment,
  tab indentation — measured 26,306 `=` vs. 605 `<-`, 71,133 tab- vs.
  5,622 space-indented lines in `R/EDI/R`) is the inverse of lintr's
  defaults, so the plan is: write a `.lintr` that describes the code as
  written (zero style findings on the current tree, every *correctness*
  linter on), triage the correctness findings, take one explicit decision
  on the `<-`/space minority (recommended: freeze via per-file exclusions,
  migrate when touched), then gate — content-gated in the pre-push hook on
  changed `R/EDI/R/*.R`, plus a path-filtered CI step with inline PR
  annotations. Depends on nothing; can run any time in the release.
- **`TODO-24`** (added 2026-09-16, user decision; *(maintenance)*):
  **Spell-check the documentation** — `spellcheck.md → TODO-1..3`.
  `spelling::spell_check_package()` + a bootstrapped `inst/WORDLIST` for
  the statistical vocabulary, `Language: en-US` in `DESCRIPTION`, and
  `spelling::spell_check_test()` in `tests/spelling.R` so new typos fail
  `R CMD check` in our matrix (skipped on CRAN). Hook integration is
  content-gated on the same roxygen-edit trigger `fast_roxygenize` already
  uses, plus vignette/`NEWS.md` changes. One-time triage cost, then ~zero.
  Depends on nothing.
- **`TODO-25`, `TODO-30..38`** — **moved 2026-09-23 to `release_v1_0_5.md
  → TODO-7..16`** (bug-fix/feature split, user decision): every
  audit-found correctness bug from the `comprehensive_tests` CSV audit
  waves of 2026-09-17 through 2026-09-23 — `KKQuantileRegrOneLik`
  randomization CI (`TODO-25` → v1.0.5 `TODO-7`), stereotype-logit
  multimodal likelihood (`TODO-30` → `TODO-8`), stale worker-cache in
  reused-worker resampling (`TODO-31` → `TODO-9`), MC coverage-truth wrong
  covariate set (`TODO-32` → `TODO-10`), the Cox Bartlett-approx
  investigation (`TODO-33` → `TODO-11`, resolved: do not enable), the
  latent `cached_mod` reset gap (`TODO-34` → `TODO-12`),
  `InferencePropGCompMeanDiff` all-NA (`TODO-35` → `TODO-13`, fixed),
  `InferenceSurvivalGLMMWeibullFrailtyLoggammaIVWC` all-NA (`TODO-36` →
  `TODO-14`, fixed), `InferenceContinLin` parametric-bootstrap Type-I
  error (`TODO-37` → `TODO-15`), and ordinal cumulative-link
  parametric-bootstrap inference (`TODO-38` → `TODO-16`). None of these
  add new v1.1.0 capability or depend on this release's Phase 0 decisions
  — see `release_v1_0_5.md` for full detail on each.

- [ ] ~~TODO-40~~ **→ moved 2026-10-20 to `release_v1_2_0.md → TODO-24`** (user decision, lighten-1.1.0 pass 2): Closed-form randomization nulls: exact PMFs and exact conditional moments where they exist.

- [ ] ~~TODO-41~~ **→ moved 2026-10-20 to `release_v1_2_0.md → TODO-25`** (user decision, lighten-1.1.0 pass 2): Exact small-sample rank tests via the Streitberg–Röhmel shift algorithm.


- [ ] ~~TODO-42~~ **→ moved 2026-10-20 to `release_v1_2_0.md → TODO-26`** (user decision, lighten-1.1.0 pass 2): Sign the permutation set once at generation; never re-hash or re-copy it per call.

- [ ] ~~TODO-43~~ **→ moved 2026-10-20 to `release_v1_2_0.md → TODO-27`** (user decision, lighten-1.1.0 pass 2): Mean-difference randomization row at parity with `coin`.

- [ ] ~~TODO-44~~ **→ moved 2026-10-20 to `release_v1_2_0.md → TODO-28`** (user decision, lighten-1.1.0 pass 2): Bootstrap CI rows at parity with `boot`.

- [ ] ~~TODO-45~~ **→ moved 2026-10-20 to `release_v1_2_0.md → TODO-29`** (user decision, lighten-1.1.0 pass 2): Zhang exact CI at parity with `fisher.test`.

- [ ] ~~TODO-46~~ **→ moved 2026-10-20 to `release_v1_2_0.md → TODO-30`** (user decision, lighten-1.1.0 pass 2): R6 construction and the per-instance byte-compilation tax.

- [ ] TODO-47 (added 2026-10-09, user decision): **Covariate coefficient
  table on the supporting likelihood classes** —
  `covariate_coefficient_table.md → TODO-1..9`.

  Today every public method reports only on `w`. `get_summary()` would print
  a covariate table, but the `StandardModelCacheSource` `shared()` path caches
  only the scalar treatment variance (`ssq_b_2`/`ssq_b_j`), so it dumps the
  raw fit list instead. A 2026-10-09 sweep of all 102 exported classes sorts
  the ~45 that have a covariate model into tiers. Tier 0 (7 classes) already
  builds the table. Tier 1 (17) has a full vcov in the fit object. Tier 2
  (~20) needs a vcov formed from information, `XtX`, or the class's own
  sandwich. Tier 3 (~15) is include/exclude per class. Excluded:
  unadjusted/nonparametric procedures, g-computation, all `*IVWC`. Gate: the
  table's treatment row reproduces the class's own SE and CI for every
  flagged class; registry-wide wiring test in pre-push; parity vs
  `glm`/`glm.nb`/`betareg`/`coxph`/`survreg`/`polr`/`sandwich`/`pscl`/`lme4`;
  existing results bit-for-bit unchanged. **The table is a separate path**:
  no edits to `generate_mod()`/`shared()`/treatment-path kernels (any needed
  C++ is a new kernel function). It has its own cache slot and is enforced by
  a call-graph separation test, a builder call counter (0 across
  estimate/CI/p-value/resampling), a kernel signature freeze, and a manual
  hot-path timing check against the pre-feature baseline.

- [ ] TODO-48 (added 2026-10-11, user decision): **Cross-platform
  reproducibility guarantee** — `cross_platform_reproducibility.md →
  TODO-1..7`. Every TODO requires its listed tests before it can be ticked.
  - (1) **Guarantee and record:** state the five-level guarantee (D3) in the
    reproducibility vignette, and attach a reproducibility record (seed,
    `RNGkind`, version, threads, workers, build flag) to every result. This
    shares the slot with `algorithm_choice_audit.md → TODO-38`.
  - (2) **Thread- and worker-count invariance everywhere:** use
    `seed_for_index` for every parallel stream; registry-driven invariance
    tests at 1/2/4 cores on both the fork and `mirai` backends; a pre-push
    ban on `std::shuffle`, `<random>`, `rand()` and per-thread seeding,
    plus floating-point `parallel for` reductions, atomics and critical
    sections; `identical()` same-binary determinism tests (D3).
  - (3) **p-value tie tolerance:** verify first, then fix, gated on
    exact-enumeration fixtures.
  - (4) **CI enforcement:** golden integer digests; RNG-only draws must
    match exactly on every platform leg, optimizer-chosen allocations
    exactly except at reported near-ties; floats within tolerance; a
    meta-test that every registry class has a fixture.
  - (5) **Release-equivalence fixtures (D2):** last-release golden values
    checked with the numerical-equivalence tiers.
  - (6) **Near-ties in optimizer-chosen allocations (D3):** measure first;
    tie-tolerant comparisons only if near-ties are common (a one-time
    documented draw change).
  - (7) **`draw_version` (D4):** decision-gated; reproduces earlier
    releases' draws, as R's `RNGversion()` does.
  - **Depends on:** `release_v1_0_5.md → TODO-91, -93, -95`.
  - Decided 2026-10-14 (owner): D1 portable by default, `EDI_PORTABLE=0` opt-in; see [DECISION-v1.1.0-TODO-48](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-48). Implemented in the source tree; see the plan and NEWS.

- [ ] ~~TODO-49~~ **→ moved 2026-10-20 to `release_v1_2_0.md → TODO-31`** (user decision, lighten-1.1.0 pass 2): Batched C++ loop for the custom randomization statistic.

- [ ] TODO-50 (added 2026-10-15, user decision): **Algorithm audit: wins on
  both speed and accuracy, no new options** — `algorithm_choice_audit.md →
  TODO-14, -15, -16, -17, -22, -24, -28`, and the φ half of `-25`. Every item
  replaces an algorithm with one that is faster and at least as accurate,
  and adds no user-facing argument ("auto" in the audit's labelling pass).
  - **TODO-14:** analytic score / Hessian / Louis information instead of
    finite differences (log/identity-binomial, ordinal-GLMM and CLMM engine,
    Poisson marginal-estimand delta method, ordinal g-comp gradient).
  - **TODO-15:** JT exact null by polynomial DP. `release_v1_0_5.md →
    TODO-90` already added the size guard; the DP returns the exact p-value
    where the guard now errors.
  - **TODO-16:** closed-form Gaussian score / gradient / LR CIs, and the
    exact F(1, n−p) LR null as a `type` (the F null changes the p-value, so
    it is opt-in).
  - **TODO-17:** CMH design variance in closed form for complete, Bernoulli
    and blocked designs (Monte Carlo kept for sequential designs).
  - **TODO-22:** accuracy fixes at the same speed: `pnorm_fast` /
    `fast_log_pnorm` tail branch (the `fast_log_pnorm` half done by
    v1.0.7-TODO-60 on 2026-11-28; `pnorm_fast` still open), shifted one-pass variances, stable
    `fast_dnbinom_mu`, exact `qnorm` in Wilson/Newcombe.
  - **TODO-24:** feasible / consistent starting values and glm2-style
    step-halving.
  - **TODO-28:** EMICM for the Turnbull NPMLE: `icfit(initfit =
    "initEMICM")` first, then `icenReg::ic_np` (its `weights=` unblocks the
    interval-censored Bayesian bootstrap).
  - **TODO-25, φ half only:** 1-D Brent on KK21's dispersion profile
    likelihood instead of the 19-point grid. The score-test stepwise half
    is `release_v1_2_0.md → TODO-23`.
  - **Gate:** the existing tests plus an equivalence test per item, using
    the tiers of `../new_feature_plans/v1_1_0/cross_platform_reproducibility.md →
    Release-to-release equivalence`: exact at n ≤ 12 against brute force for
    the JT DP; the iterative-solver tier for the derivative, start and NPMLE
    changes. Items that move results beyond their tier (the tail fix, the φ
    grid, Monte Carlo CMH variance) are documented default changes (see
    Standing constraints).
  - See also (research triage, 2026-11-19): Analytic score and Hessian for log/identity-binomial instead of finite differences (`constrained-binomial-mle#43925959437.2`).
  - See also (research triage, 2026-11-19): Tail-only JT polynomial DP with reachable-range pruning (`exact-rank-null-distribution#43925959437.1`).
  - See also (research triage, 2026-11-19): icenReg::ic_np (C++ EMICM, weights=) instead of interval::icfit EM for Turnbull stats (`interval-censored-npmle#43925959437.2`).
  - See also (research triage, 2026-11-19): erfcx-based log Phi / Phi / Mills ratio for the negative tail (`normal-cdf-quantile#43925959437.1`).

- [ ] ~~TODO-51~~ **→ moved 2026-10-20 to `release_v1_2_0.md → TODO-32`** (user decision, lighten-1.1.0 pass 2): InferenceSuite worker pool.

- [ ] TODO-52 (added 2026-10-19, user decision): **Algorithm-audit leftovers**
  — `algorithm_choice_audit.md → TODO-41, -7` (and TODO-39, now `TODO-61`
  below), the audit items that had no release slot.
  - **TODO-39:** moved 2026-10-22 to its own TODO, **v1.1.0 TODO-61** below
    (Cox `ties`: Efron default, `ties = "breslow"` exposed).
  - **TODO-41:** audit the exposed implementation toggles (`use_rcpp`,
    `smart_cold_start_default`, and any other): every reachable path must fit
    the same model as the default, enforced by one parity test per toggle.
    Document them as developer options.
  - **TODO-7:** re-run the audit's *method* (not its conclusions) as the
    release-close pass, after the v1.1.0 kernels land, to refresh the summary
    table and the exposure column (audit TODO-37). Recurs per release. Also
    ships the monthly drift-check workflow (`algorithm-audit-drift.yml`, 21st
    of each month) and its runbook; see the amended audit TODO-7. The files are
    drafted (2026-10-22); remaining here are the first manual run and triage.
  - **Gate:** parity tests for TODO-41, and the audit re-run plus the first
    drift-workflow run for TODO-7. (TODO-39's gate moved to TODO-61.)

- [ ] TODO-61 (added 2026-10-19 as a bullet of TODO-52, user decision; split into its own TODO 2026-10-22; audit `algorithm_choice_audit.md → TODO-39`, row L): **Cox `ties`: Efron becomes the default, `ties = "breslow"` exposed**
  - Decided 2026-10-19 (owner): Efron default, `ties = "breslow"` available; see [DECISION-v1.1.0-TODO-61](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-61).
  - Not yet implemented: today the kernel is Breslow-only and the R fallbacks are pinned to `ties = "breslow"` (`release_v1_0_5.md → TODO-69`, done, which is the prerequisite).
  - **Scope:**
    1. Efron in `fast_coxph_regression.cpp`: log-likelihood, gradient, Hessian, the neg-ll-only path and the robust sandwich, all on the same form.
    2. A `ties` argument across the Cox family (`"efron"` default, `"breslow"`).
    3. The two R fallbacks and the oracle references follow `ties`.
    4. The chosen method is recorded through `TODO-48`'s algorithm provenance.
  - **Documented default change:** every Cox estimate on tied data moves. `dev_tests` CSVs, parity tests and the Breslow reference oracles are regenerated, and NEWS states it. Open: confirm there is no deprecation period for the changed default.
  - **Gate:** regenerated Cox tests; a tied-data test per `ties` value against `coxph(ties = ...)`; untied data identical under both values.

- [ ] ~~TODO-53~~ **→ moved 2026-10-20 to `release_v1_2_0.md → TODO-33`** (user decision, lighten-1.1.0 pass 2): Amortize across runs.

- [ ] ~~TODO-54~~ **→ moved 2026-10-20 to `release_v1_2_0.md → TODO-34`** (user decision, lighten-1.1.0 pass 2): Anytime results.

- [ ] TODO-55 (added 2026-10-22, maintainer decision; new capability and
  **default behavior change** for v1.1.0, not a bug-fix-only item):
  **Cluster-robust (CR2) variance for the remaining regression classes on
  cluster designs.**
  - Background: `release_v1_0_5.md → TODO-103` gave OLS and Lin a CR2 SE on
    `is_a_cluster_capable()` designs and added an interim warning
    (`edi_cluster_independence_warning`) for every other asymptotic class and for
    all likelihood-based / parametric-bootstrap procedures. This TODO removes
    the warning class by class as each gets a real clustered variance.
    **Depends on v1.0.5 TODO-103** (OLS/Lin CR2, `cluster_robust_cr2_variance()`
    and `design_cluster_ids_for_inference()` in `helper_robust_sandwich.R`, and
    the warning hook).
  - Scope, in order:
    1. GLMs: logistic, Poisson, negative binomial (and quasi/robust Poisson),
       reusing and generalizing `helper_robust_sandwich.R` (clustered score
       sandwich with a CR2-style leverage adjustment).
    2. Cox: clustered score-residual sandwich (see the existing
       `test-cox-cluster-constrained-sandwich-reference.R` kernels).
    3. Ordinal and mixed/other classes.
  - Satterthwaite df (G-1 df is the OLS/Lin interim choice); decide and
    document per class.
  - LR / score / gradient / Bartlett tests and the parametric bootstrap have no
    simple clustered version: document them as not cluster-aware and keep the
    interim warning for those paths (the "likelihood" family), pointing to
    randomization, cluster bootstrap and `compute_jackknife_wald_*(unit = "cluster")`.
  - **Default change:** Wald SE, p and CI move (wider) on cluster designs, so
    this needs validation and a NEWS entry, and regenerated CSVs. Validation
    target: `cluster_trial.csv` (20 schools, `~pretest`): Lin SE 0.605
    pre-fix vs cluster-jackknife 1.627; CR1 1.53, clubSandwich CR2 1.57
    (Satterthwaite df 17.6), lmer 1.61. Add a coverage check (cluster-correlated
    DGP) per class before the warning is dropped for it.
  - Gate: per-class reference test against an independent CR2 implementation
    (1e-8, as for OLS/Lin), warning-removal test, and a documented exception
    under the standing default-change gate below.

- [ ] TODO-56 (added 2026-10-22, maintainer decision; new capability and
  output-format standardization, not a bug fix): **Full per-coefficient
  `get_summary()` tables for every class, with a stable format.**
  - Background: v1.0.5 TODO-114 moved `get_summary()` to the `Inference` base
    class and made it always print and return a table. It builds a full
    per-coefficient table only when named coefficients and a vcov exist and the
    `treatment` coefficient is identifiable by name (helper
    `edi_build_summary_table()` in `inference_all_abstract.R`); every other class
    falls back to a one-row `treatment` table. The fast-C++ classes hit the
    fallback because their coefficient vector `b` is unnamed, and KK OLS because
    its columns carry generated names (`x1..x4`).
  - Scope:
    1. Pass the design matrix's column names through the fast-C++ paths so `b`
       and the vcov carry names, and add the coefficient/vcov/df plumbing each
       class needs to produce a full table (intercept, treatment, covariates).
       Start with the OLS, logistic, Poisson, Cox, ordinal and KK families.
    2. Give every class the same layout: the `treatment` row always present
       and first; the same four columns (Estimate / Std. Error / statistic / p);
       statistic and p-value labels that follow the class's own distribution
       (z vs t) consistently.
    3. Record which variance produced the SE and p (Wald, cluster-robust CR2,
       randomization-only with no SE, none) as an attribute or header line, so
       two classes' tables are not compared as if they were the same inference.
       Consider returning a classed object with a `print` method rather than a
       bare matrix, so the layout can evolve without breaking callers.
    4. Extend the all-class sweep test beyond v1.0.5's coverage (which skips
       the GLMM, Bayes, Exact, GEE, Stan and IVWC families for cost) and
       assert the `treatment`-row contract on every applicable class.
  - Depends on v1.0.5 TODO-114. Interacts with TODO-55 (cluster-robust SEs
    change what the table's SE column means; the method attribute from step 3
    should report CR2 where applied).
  - Output-format change: document in `NEWS.md`. Callers that read the old
    one-row fallback or the printed text of `get_summary()` may be affected.

- [ ] TODO-57 (added 2026-10-22, maintainer decision; moved from v1.0.5
  TODO-3's Lin stretch item, which is closed there; performance feature, not
  a bug fix): **Native randomization-distribution kernel for
  `InferenceContinLin`.**
  - Background: v1.0.5 TODO-3 wired `InferenceContinOLS` to its native batch
    kernel (`compute_ols_distr_parallel_cpp`; measured 43x one-core and 54x
    four-core speedups). `InferenceContinLin` defines
    `compute_fast_randomization_distr()` (`inference_continuous_lin.R`), but it
    delegates to the R reused-worker loop, so Lin's randomization p-value and
    CI still pay the R/R6 per-replicate overhead.
  - Scope (from `../finished_features/v1_0_5/ols_randomization_distr_cpp_wiring.md`
    → TODO-6): a `compute_lin_distr_parallel_cpp` that builds
    `[1, w_b, Xc, w_b·Xc]` per replicate. Only the interaction block
    `diag(w_b)·Xc` changes with `w_b`, so the `XᵀX` blocks can update in
    O(np²) per replicate. Alternatively fold it into
    `ols_distr_kernel_fwl.md`'s scope (v1.2.0) if that plan lands first.
  - Must match the reused-worker path: same hardened covariate block, the same
    `NA` for one-arm or rank-deficient permutations, and fast/worker parity
    tests on the OLS pattern (`test-parallel-distribution-kernel-contracts.R`).
  - Interacts with the affine-shift reuse (`randomization_ci_affine_shift_reuse.md`):
    Lin is tier 1 there, so the kernel speeds up the one full delta = 0
    distribution per CI, not every bisection step.

- [ ] TODO-58 (added 2026-10-22, user decision; from
  `../audits/further_optimizations.md`, "Under fork=FALSE"; performance,
  partly a documented default change): **Bartlett-corrected
  likelihood-ratio intervals: stop over-solving the inversion, and stop the
  harness computing each one twice.** After bootstrap-draw reuse, Bartlett
  CIs were ~26% of `comprehensive_tests.R` time on the six-class mix (36
  calls, 10–82 s each; the matching p-values take ~0.8 s).
  Findings (2026-10-22, installed EDI 1.0.3, `InferenceCountHurdleNegBin`,
  n = 80, unless noted):
  - **One CI runs ~46 Bartlett-factor simulations; the p-value runs 1.**
    `compute_lik_ratio_bartlett_approx_confidence_interval()` inverts the
    approximate-Bartlett p-value (`invert_test_pval_confidence_interval()`),
    and every new `delta` re-simulates `B = 99` null datasets
    (`get_bartlett_factor_approx()`). The root search keeps refining to ~7
    significant digits: −0.94 was evaluated ~9 times and 0.1025 ~10 times.
    That precision is far below the factor's own Monte Carlo error at
    `B = 99`. CI 3.58 s vs. p-value 0.16 s here; plain LR CI 0.02 s.
  - **The harness computes every Bartlett CI twice.** None of the four
    classes in the mix that support Bartlett (`InferenceCountHurdleNegBin`,
    `InferenceIncidLogBinomial`, `InferenceOrdinalContRatioRegr`,
    `InferencePropBetaRegr`) has an exact factor, so
    `compute_lik_ratio_bartlett_confidence_interval()` ("best available")
    dispatches to the approx CI. 18 / 18 harness pairs returned identical
    results with near-identical times. For a user it is free: called right
    after the approx CI on the same object it took 0.06 s with zero new
    simulations (the likelihood-test memo in
    `inference_ext_likelihood_test_memoization.R` hits). The harness pays
    twice because `safe_call()`'s in-process restore wipes that memo.
  Work:
  1. **EDI: a Monte-Carlo-aware stopping rule for the Bartlett-approx
     inversion.** Stop when the bracket is narrow relative to the
     interval's scale (for example 1e-3 × the Wald SE) instead of
     near-machine precision, and seed the search from the uncorrected LR
     endpoints (`invert_lik_ratio_ci_newton()`), where the corrected
     endpoint usually lies close by. Target ~10 factor simulations per CI
     (~4x faster). Endpoints move by less than the new tolerance, which is
     still a **default change** under the bit-for-bit standing constraint:
     document it in NEWS and in the two Bartlett CI method docs. Check the
     exact-factor and score/gradient inversions that share the helper keep
     their current tolerance unless measured to be over-solved too.
  2. **Harness: stop paying twice.** Options, in order of preference:
     (a) when `supports_bartlett_likelihood_ratio_exact()` is `FALSE`, keep
     the likelihood-test memo entries for `lik_ratio_bartlett_approx` across
     the approx-CI → best-available-CI pair only (the way
     `REUSED_RESAMPLING_CACHES` keeps bootstrap draws), then check the pair
     stays identical and no other likelihood rows change, since the memo
     also carries null-fit warm starts (the jackknife-reuse lesson of
     2026-10-22); (b) skip the best-available call for those classes and
     record it as a duplicate of the approx result. Expected: about half
     of the Bartlett time, ~13% of the suite.
  3. Re-measure the six-class mix (quiet machine) and update
     `further_optimizations.md`.

- [ ] TODO-59 (added 2026-10-22, user decision; from
  `../audits/further_optimizations.md`, "Under fork=FALSE"; test harness
  only, no package change): **Make the coverage-truth simulation cheap and
  stop billing it to `compute_estimate`.** After bootstrap-draw reuse,
  `compute_estimate` rows were ~9% of suite time, but only the first per
  object was slow (12–86 s under load; 3–17 s on a quiet machine) and the
  rest took 0.01–0.1 s. Findings (2026-10-22, instrumented scratch copy of
  the harness, quiet machine):
  - **The slow part is the coverage truth, not the estimate.** The first
    numeric result per (class, covariate set, `beta_T`) makes
    `handle_success()` call `get_coverage_truth()`
    (`is_truth_anomalous_result()`), inside the call's timed window. The
    estimate itself took 0.01–0.03 s. The three slow classes are exactly
    the three in the mix with a `COVERAGE_MC_SPEC` entry
    (`InferenceOrdinalContRatioRegr`, `InferencePropBetaRegr`,
    `InferenceSurvivalStratCoxPHRegr`, all `mc_n = 20000`); the other three
    use a closed form or have no truth.
  - **Almost all of that is an unused randomization test.**
    `compute_mc_coverage_truth_simframe()` runs `SimulationFramework` with
    `inference_types_and_params = list(rand_pval = list())`, i.e. a
    201-draw randomization test on the 20,000-row dataset, then reads only
    `res$estimate`. Switching to `asymp_pval` cut each truth from 3.1–16.9
    s to 0.2–0.9 s, and all 28 truths (3 classes × objects × `beta_T`) were
    bit-identical, since the estimate is computed before any inference
    type.
  Work:
  1. Request the cheapest type that each spec class supports:
     `asymp_pval` when `supports_asymp_inference()`, else `rand_pval` with a
     tiny `r` (the estimate does not depend on it). A class that supports
     neither must still return a truth, not zero rows (the framework drops
     rows with no valid inference type).
  2. Verify every `COVERAGE_MC_SPEC` class (not just these three) returns
     an identical truth before and after, at both `beta_T` values and with
     and without real covariates.
  3. ~~Take the truth computation out of the call's timed window~~ **→ moved
     2026-10-22 to `release_v1_0_5.md → TODO-127`** (user decision: it fixes
     wrong recorded durations, so it is a harness correctness fix, not an
     optimization).
  4. Optional: persist truths to disk keyed by `coverage_truth_cache_key()`.
     Since 2026-10-16 each truth is simulated under its own seed, so it is
     deterministic and could be reused across processes and runs. Needs
     invalidation on any change to the DGP, the spec table or EDI's
     estimator.

- [ ] TODO-60 (added 2026-10-22, filed from `release_v1_0_5.md → TODO-125`
  step 4, user decision there; cleanup, no behaviour change): **Remove the
  post-clone rebind helper now that lazy components survive `clone()`.**
  - Background: v1.0.5 TODO-125 made `install_lazy_inference_component()`
    close each installed method over the calling stub's own R6 enclosing
    environment, which R6's `clone()` remaps itself. The helper
    `edi_rebind_lazy_components_after_clone()` (`R/EDI/R/contracts_mixins.R`,
    roxygen + body about L2809-2944) was kept for v1.0.5 as belt and braces
    and is now a no-op (asserted by
    `dev_tests/testthat_bulk/test-lazy-component-raw-clone-isolation.R`).
  - Work:
    1. Delete `edi_rebind_lazy_components_after_clone()` (plus any
       marker-reading code that only it uses; check first), and the `source_private` threading in
       `Inference$duplicate()` (`R/EDI/R/inference_all_abstract.R`, the call
       `edi_rebind_lazy_components_after_clone(i, source_private = private)`
       right after `self$clone()`); about 90 lines in all. Update the comments
       that point at the helper (`contracts_mixins.R` near the installer,
       `inference_class_registry.R` ~L1671).
    2. Tests: drop the helper's no-op assertion from
       `test-lazy-component-raw-clone-isolation.R` (keep its raw-`clone()`
       isolation checks) and delete or rewrite
       `dev_tests/testthat_bulk/test-edi-rebind-lazy-components-after-clone-reference.R`.
    3. Regenerate Rd (removes `man/edi_rebind_lazy_components_after_clone.Rd`)
       and the `comprehensive_suite_{registry,coverage,internal_surfaces,baseline_audit}.csv`
       rows that list the helper.
    4. Run the clone, bootstrap and worker tests and the full bulk suite
       (the change touches every lazy class).

- [ ] TODO-62 (added 2026-10-22, owner decision `release_v1_0_5.md → G6 #31`;
  from v1.0.5 TODO-2): **Direct order-statistic inversion for randomization
  CIs.**
  - Background: v1.0.5 TODO-2 shipped the affine-shift reuse for
    randomization CIs (measured 1.05-2.14x, target restated, G6 #2). The
    owning plan's decision-gated optional item
    `../new_feature_plans/v1_0_5/randomization_ci_affine_shift_reuse.md → TODO-8`
    (direct order-statistic inversion: `p(δ)` is a step function whose jumps
    are the sorted shifted statistics, so the CI endpoint can be read off the
    order statistics instead of bisected) was deferred here. It buys
    exactness, not wall time.
  - Scope: implement plan TODO-8 for the tier-1 (affine) classes as an
    opt-in or a documented default change. It moves CI endpoints from the
    bisection tolerance to the exact jump. Keep the bisection path as the
    fallback for non-affine classes. Add tests against the bisection result
    (within its tolerance) and against brute-force `p(δ)` evaluation at the
    jump points.
  - Standing constraint: endpoints move, so it is a documented default change
    if made the default.
  - Pointer: `release_v1_0_5.md → TODO-2` (closed) and G6 #31.

- [ ] TODO-63 (added 2026-10-22, owner decision `release_v1_0_5.md → G6 #37`;
  moved from v1.0.5 TODO-57): **Bayesian-bootstrap performance remainder.**
  - Background: v1.0.5 TODO-57 shipped the R slices that were done (for
    example plan TODO-11's statistics cache and seed). Option (b) of G6 #37
    moved the rest here because it is large and needs a build plus
    owner-authorized fork/mirai runs.
  - Baseline: the 1.0.5 G2 run (2026-11-09, `release_v1_0_5.md → TODO-57`)
    fails all three acceptance checks. Some rows are slower on 3 cores, Cox
    reaches only 1.72x with the blocklist overridden, and EDI is slower than
    `bayesboot` on difference in means, median regression and Weibull AFT.
  - Scope (`../bug_fix_plans/v1_0_5/bayesian_bootstrap_performance.md`):
    - TODO-2: ship each worker only its slice of draws.
    - TODO-3: a cost-model gate that can say no.
    - TODO-5: audit the bootstrap serial blocklist.
    - TODO-6: native weighted Cox/Weibull refits (C++; a documented default
      change per v1.0.5's standing constraints).
    - TODO-7: thin the per-draw hot loop.
    - TODO-8: the batched-C++ stretch, decided after TODO-7's numbers.
    - TODO-9: re-run the comparison and update the claims.
    - The TODO-11 item 7 audit: jackknife / m-out-of-n / subsampling
      statistics-cache gap.
  - Not moved: plan TODO-1 (benchmark harness into `R/benchmark/`). G6 #37
    did not name it, so it stays with v1.0.5 TODO-57. If it is not done in
    1.0.5, it moves here as the "before" baseline for TODO-2..9.
  - Acceptance: plan TODO-9's before/after table on the TODO-1 harness rows,
    with fixed-seed draw parity, serialized payload bytes and fork/mirai
    validation runs.
  - Pointer: `release_v1_0_5.md → TODO-57`, G6 #37.
  - See also (research triage, 2026-11-19): survreg.fit on prebuilt matrices for weighted Weibull Bayesian-bootstrap draws (`weibull-aft-mle#43925959437.2`).

- [ ] TODO-64 (added 2026-10-22, owner decision `release_v1_0_5.md → G6 #7`;
  from v1.0.5 TODO-105): **`add_block_fixed_effects` opt-in for regression
  inference on blocking designs.**
  - Background: regression classes on `DesignFixedBlocking` add no block
    fixed effects. v1.0.5 TODO-105 documented this on 37 regression classes
    and on `DesignFixedBlocking`, and made few-level integer `strata_cols`
    categorical. With equal within-block allocation the cost is power, not
    validity (simulated: coverage 100%, SE about 2x the true SD). With
    unequal allocation and the per-block floor rule there is Simpson bias.
  - Scope: an `add_block_fixed_effects = FALSE` (default) option that appends
    dummies from `get_block_ids()`, deduplicated against X. It covers
    OLS/Lin/robust/quantile and the GLM families (37 classes; KK/IVWC/OneLik
    variants only if wanted). For Lin, also interact them. Add tests for
    power gain and unchanged default results. Update the "Blocking designs"
    section (`@inheritSection` from `InferenceContinOLS`).
  - Default stays FALSE (additive, no default change).
  - Pointer: `release_v1_0_5.md → TODO-105` (closed by the deferral).

- [ ] TODO-65 (added 2026-10-22, owner decision `release_v1_0_5.md → G6 #10`;
  from v1.0.5 TODO-119): **Randomization CI inversion on the estimand's own
  scale.**
  - Background: v1.0.5 TODO-119 found that `compute_rand_confidence_interval()`
    inverts a sharp-null shift on a transformed scale (logit, log-time,
    rank) and returned those bounds as bounds on the class's estimand. v1.0.5
    refuses instead: the five classes in
    `EDI_RAND_CI_SHIFT_SCALE_MISMATCH_CLASSES` error and lose the
    `randomization_ci` capability, and exact 0/1 proportions are refused on
    the logit shift.
  - Scope: for each refused class, define a sharp-null family on the
    estimand's own scale (for example an additive shift on the
    proportion/mean scale, or a multiplicative one for ratio estimands),
    invert it, and restore the capability. Use the class-level
    "estimand scale == shift scale" contract proposed in TODO-119. Also
    audit the other ordinal and quantile/ZOIB classes. Add a "CI contains the
    estimate, on the same scale" sweep test. Regenerate the `rand` CI rows
    and the capability matrix.
  - Pointer: `release_v1_0_5.md → TODO-119`, G6 #10.

- [ ] TODO-66 (added 2026-10-22, owner decision `release_v1_0_5.md → G6 #41`;
  from v1.0.5 TODO-119): **Return the Monte Carlo SE of randomization CI
  endpoints.**
  - Background: randomization CI endpoints carry Monte Carlo error from the
    `r` draws. Differences such as "CI narrower than the randomization p
    implies" are MC noise. v1.0.5 documents this in
    `compute_rand_confidence_interval()` (docs only, G6 #41).
  - Scope: return `r` and an endpoint MC-SE as attributes of the CI (for
    example from the binomial SE of the p-value at each endpoint divided by
    the local slope of `p(δ)`, or by batching the draws). Test it against
    the empirical endpoint SD over seeds. Additive: the CI values do not
    change.
  - Pointer: `release_v1_0_5.md → TODO-119`, G6 #41.

- [ ] TODO-67 (added 2026-10-22, owner decision `release_v1_0_5.md → G6 #40`
  (a)(b); from v1.0.5 TODO-116): **NegBin jackknife with convergence checks;
  tighter NB `eps_g` in hurdle/ZAP/`helper_glm_fit`.**
  - Background: v1.0.5 TODO-116 made the unsupported-procedure stubs
    classed-warning and cache-safe. It passes `eps_g = 1e-10` for
    `InferenceCountNegBin` (matches `glm.nb` to ~1e-6); patch 04, which
    would have moved the native NegBin defaults (G6 #40 (c)), was withdrawn
    by the owner 2026-11-04: the C++ default stays `eps_g = 1e-6` and 1e-10
    is opt-in from R via `negbin_fit_with_eps_fallback()` (see
    `cpp_patches_v105/README.md` note 04). `InferenceCountNegBin`'s
    five jackknife methods are still documented stubs that return NA. All
    150 delete-one refits converged on the investigated data, giving a
    usable jackknife SE.
  - Scope:
    (a) Enable the NegBin jackknife with per-replicate convergence checks:
    a non-converged fold makes the result nonestimable with a classed
    reason, never a silent NA.
    (b) Tighten the NB `eps_g` used by the hurdle-NegBin, ZAP and
    `helper_glm_fit` NB fits the way NegBin was.
    Both are default changes: validate against `glm.nb` / `pscl` references
    and regenerate the affected rows.
  - Pointer: `release_v1_0_5.md → TODO-116`, G6 #40.

- [ ] TODO-68 (added 2026-10-22, owner decisions `release_v1_0_5.md → G6 #38,
  #39`; from v1.0.5 TODO-58 and TODO-62): **Speed acceptance for the
  restated bootstrap and Zhang targets.**
  - Background: v1.0.5 restated both speed targets as workload-specific and
    closes those TODOs on parity/correctness:
    - TODO-58: public bootstrap CI >= 1x vs `boot`. Measured on full-size
      diagnostics: OLS 0.137x, logistic 1.030x, Cox 0.392x; "no safe R-only
      optimization". TODO-58 closes on G3 parity.
    - TODO-62: Fisher/EDI >= 1 for the Zhang exact CI. Measured 0.149-0.208x
      in every run. TODO-62 closes on the #21 endpoint metric and the G2
      report.
  - Scope, only if a follow-up optimization is warranted:
    - Profile both paths on the G2 quiet host.
    - Decide per workload whether >= 1x is reachable (native refit loops
      overlap TODO-63's plan TODO-7; Zhang CI inversion cost).
    - Either optimize, or record the final workload-specific targets in the
      benchmark docs and close.
  - Pointer: `release_v1_0_5.md → TODO-58`, `→ TODO-62`, G6 #38/#39.

- [ ] TODO-69 (added 2026-10-22, owner decision `release_v1_0_5.md → G6 #19`;
  from v1.0.5 TODO-10): **Firth bias reduction for the KK-matched Cox
  classes, then lift the harness covariate cap.**
  - Background: the MC coverage truth for `InferenceSurvivalKKStratCoxPHOneLik`
    and `InferenceSurvivalKKLWACoxPHOneLik` on `~.` (24 covariates, ~74
    pairs) did not converge across constructions, which is consistent with
    severe small-pairs attenuation bias
    (`../bug_fix_plans/v1_0_5/mc_coverage_truth_covariate_mismatch.md`,
    "Recommendation"). v1.0.5 caps the harness covariates for these classes
    (test rows and MC truth alike; G4 runbook R7) instead.
  - Scope: once this release's Firth track lands for Cox / stratified Cox
    (TODO-4 step 4, `firth_penalties_report.md → TODO-2..5`; the Firth-Cox
    score is derived in that report's appendix), apply it to the two
    KK-matched classes. Then re-run the R7 convergence check without the cap
    and lift or keep the cap.
  - Pointer: `release_v1_0_5.md → TODO-10`, G6 #19.

- [ ] TODO-70 (added 2026-10-22, owner decision `release_v1_0_5.md → G6 #48`;
  from v1.0.5 TODO-126): **Native Clayton optimizer iteration limit /
  fallback start at large n.**
  - Background: v1.0.5 TODO-126's investigation (2026-10-22) found that, at
    n = 3000 with ~25 covariates scaled by 1/ncol, the native Clayton
    Weibull LBFGS hits its 2000-iteration cap on about 2/3 of starts
    (log-theta ~0.83, far from its bound). Most candidates then fall to
    three R BFGS fits (1.1-4.7 s each, all converge), about 6 s per
    randomization draw. This is a performance finding, not a correctness
    bug. The harness side is fixed in 1.0.5 by G6 #47 (cheap truth
    inference type).
  - Scope: raise `maxit` for the native Clayton fit at large n, and/or seed
    the R BFGS fallback with the capped native iterate instead of a cold
    start. Either changes estimates at the tolerance level. Validate against
    the current R-BFGS results (tolerance-equal) and time on a quiet host.
    Needs a build.
  - Pointer: `release_v1_0_5.md → TODO-126`, G6 #48; scripts and logs of
    the investigation were in `/tmp/claude-1000/todo126/` (scratch; may be
    gone).

- [ ] ~~TODO-71~~ **→ moved 2026-11-10 to `release_v1_0_6.md → TODO-2`** (owner approval of the v1.0.6 triage): Fractional-validity guard for bootstrap p-values with `na.rm`.

- [x] TODO-72 (added 2026-10-22, deferred from `release_v1_0_5.md → TODO-129`
  / G6 #50, coordinator default; owner may override):
  **Estimator-internal RNG in `InferenceSurvivalKKRankRegrIVWC`.**
  **Moved back to v1.0.5 TODO-129 on 2026-10-23, done** (owner override of
  G6 #50: every `aftsrr` call runs under a deterministic seed derived from the
  object seed and the fitted data, caller RNG restored; see
  `release_v1_0_5.md → TODO-129`, "Owner override 2026-10-23"). Nothing left
  here.
  - Background: this legacy IVWC class (never published; see the IVWC
    policy) computes its IVWC weights from `aftgee::aftsrr(se = "ISMB")`, a
    multiplier bootstrap that draws from the caller's global RNG inside the
    estimator. So `compute_estimate()` and every randomization /
    randomization-CI evaluation advance the caller's `.Random.seed`, and a
    seeded randomization CI differs by caller seed (2% at r = 7, TODO-129
    seed sweep). The resampling draws themselves are seeded correctly.
  - Scope: wrap the `aftsrr` call in the same save / deterministic
    `set.seed()` / restore pattern used by v1.0.5's fix for
    `robust_survreg_with_surv_object()`'s restart jitter (fixed constant, or
    the inference/design seed when set). This changes the class's seeded
    and unseeded estimates once (the ISMB variance draws change), so it is a
    documented default change. Alternatively drop the class's ISMB
    dependence (e.g. `se = "ZLMB"` or a deterministic sandwich) or retire
    the class with the other legacy IVWC classes. Test: `compute_estimate()`
    leaves `.Random.seed` untouched and is identical under different caller
    seeds.
  - Pointer: `release_v1_0_5.md → TODO-129` (seed sweep note), G6 #50.

- [ ] TODO-73 (added 2026-10-23, deferred from `release_v1_0_5.md → TODO-97`
  closing audit; plan `../new_feature_plans/v1_0_5/inference_component_dependency_cleanup.md
  → TODO-5`): **Retire the legacy ladder parents behind the component
  sources where possible.** *(maintenance; no output or behavior change)*
  - Background: v1.0.5 TODO-97 (plan TODO-3/4/6/7, done 2026-10-22) added the
    neutral `ResamplingCore` component and rewrote every component's
    `dependencies` in `EDI_COMPONENT_SPECS` to the measured call graph
    (acyclic; guarded by `test-inference-component-call-graph-acceptance-reference.R`).
    The retained legacy ladder is still a single `inherit` chain:
    `Inference` → `InferenceResamplingCore` → `InferenceRand` →
    `InferenceRandCI` → `InferenceNonParamBootstrap` → `InferenceRandBootstrap`
    → `InferenceRandBootstrapCI` → `InferenceBayesianBootstrap` →
    `InferenceJackknife` → `InferenceAsymp` → `InferenceMLEorKMSummaryTable` →
    `InferenceAsympLik` → `InferenceParamBootstrap` (plus
    `InferenceAbstractQuantileRandCI`, which inherits a KK pass-through
    generator). Each link now only reproduces packaging order, not a real
    dependency (e.g. `InferenceNonParamBootstrap` inherits `InferenceRandCI`
    although its component depends only on `ResamplingCore`). The owner's
    "do it now" instruction for 1.0.5 named plan TODO-3/4/6/7 only, and plan
    TODO-5 is phrased "where possible", so it was left out of 1.0.5.
  - Scope: for each ladder generator whose `inherit` exists only so its own
    code loads, re-parent it to its real dependency (or to `Inference` /
    `InferenceResamplingCore`) per the component graph. Keep every concrete
    class's effective component list and method-owner bindings exactly
    equal to the TODO-1 registry/method golden (the reviewed
    `inference_component_expect_reviewed_registry_baseline()` fixture in
    `R/dev_tests/inference_component_call_graph_helpers.R`); a change to
    a ladder generator's own inherited method set is a reviewed delta, not a
    silent regeneration. Keep the retained-ladder guardrail
    (`testthat_bulk/test-inference-class-registry.R`, "retained legacy ladder
    generators are enumerated, real, and have no concrete descendants", and
    `EDI_INFERENCE_ABSTRACT_CLASS_NAMES`, which
    `tests/testthat/test-static-cleanup-guardrails.R` keys on) in sync. Check
    the DESCRIPTION Collate order still loads each file, regenerate the
    ladder Rd "Super classes" sections (G8-style roxygenize, twice: the
    first pass leaves new superclass links unlinked), and add a NEWS
    "Internal" line. R-only; no build needed beyond `load_all(compile =
    FALSE)` for tests.
  - Acceptance: registry/method golden unchanged (or only a reviewed delta
    on the abstract ladder generators themselves), call-graph acceptance and
    acyclicity tests pass, the component/registry/migration-baseline suites
    pass, and the retained-ladder guardrail passes. Generators that cannot
    be re-parented without changing a concrete class's bindings stay as
    they are, with the reason recorded here.
  - Pointer: `release_v1_0_5.md → TODO-97` (closing-audit note 2026-10-23);
    plan TODO-5.

- [ ] TODO-156 (added 2026-10-23, owner decision at G1 of v1.0.5):
  **DepCens kernel stalls at the atanh(rho) clamp.** After v1.0.5 patch 02,
  15 of 101 zero-covariate resamples (design seed 111,
  `test-depcens-clayton-kernel-numerics.R`) still end unconverged at
  `|atanh(rho)| = 3 + 1e-14` with `value = NaN`: LBFGSpp's strong-Wolfe line
  search throws at the clamp kink. Not a user-visible bug in v1.0.5 (the R
  retry ladder in `generate_mod()` rescues all of them), but the retries cost
  time in resampling loops.
  - Candidate fix: `metadata/bug_fix_plans/v1_0_5/cpp_patches_v105/deferred_v110/02b-depcens-clamp-boundary-refit.patch`
    (refit with atanh(rho) pinned at the clamp when LBFGS ends there
    unconverged; `git apply --check` clean on 2026-10-23). Known caveat: it
    refits at the clamp on the side LBFGS reached, which is not always the
    better side (resample 37: Newton finds atanh(rho) = -3.07, nll 57.97,
    vs 60.98 at +3). Fit both sides and keep the lower nll, or replace the
    hard clamp with a smooth reparameterization.
  - Acceptance: kernel failures <= 2/101 on the test fixture (tighten the
    test's `expect_lte(bad, 20L)` back to 2), nll at the returned fit no worse
    than the R-retry result on every resample, interior fits bit-identical.
  - Pointer: `release_v1_0_5.md → G1` (post-build verification, owner
    decision 2026-10-23).
- [ ] ~~TODO-160~~ **→ moved 2026-11-10 to `release_v1_0_7.md → TODO-3`** (owner approval of the v1.0.6 triage): Stereotype logit usability gate and silent covariate dropping.
- [ ] TODO-161 (added 2026-10-27, owner decision at v1.0.5 TODO-163): **Design-aware
  RMST variance.** `InferenceSurvivalRestrictedMeanDiff` keeps the independent-arms
  Greenwood-type SE (`get_restricted_mean_se_diff()`) in 1.0.x, documented as
  conservative on every design other than Bernoulli / BCRD / iBCRD. R4B measured
  SD(estimate)/RMS(Wald SE) of 0.72 FixedBinaryMatch, 0.74 FixedMatchingGreedy,
  0.80 KK21stepwise, 0.87 SPBR, 0.91 FixedBlocking (Bernoulli 0.97). Implement,
  using each subject's RMST influence value in place of the outcome:
  - Stratified randomization (SPBR, FixedBlocking): Shao, Yu & Zhong (Biometrika
    2010) and Bugni, Canay & Shaikh (JASA 2018) show the usual variance is
    conservative under strongly balancing designs, and they give the corrected
    form. It is roughly the within-stratum variance of the influence values plus
    a between-strata term weighted by how much balance the design enforces. For
    permuted blocks the overstated part drops out entirely. Ye & Shao (JRSS-B
    2020) do this for survival tests under covariate-adaptive randomization.
  - Matched pairs (FixedBinaryMatch, FixedMatchingGreedy): Bai, Romano & Shaikh
    (JASA 2022) give a variance estimator that compares adjacent pairs ("pairs of
    pairs"). Plugging in influence values instead of outcomes extends it to RMST.
  - KK21 (pairs plus reservoir): no off-the-shelf result known. The natural
    analogue of the Kapelner & Krieger combination: treat the matched pairs as
    above, the reservoir as two independent arms, and combine the two.
  - Citations were given from memory: verify each (volume, pages, DOI) before
    they go into roxygen `@references`.
  - Acceptance: SD/RMS(SE) within 0.95-1.05 and Wald coverage 0.94-0.96 on each
    design above in the R4B harness; Bernoulli/iBCRD results unchanged; remove the
    "conservative" paragraph from the class roxygen for the designs covered.
  - Pointer: `release_v1_0_5.md → TODO-163`.
- [ ] ~~TODO-162~~ **→ moved 2026-11-10 to `release_v1_0_6.md → TODO-1`** (owner approval of the v1.0.6 triage): Block jackknife on SPBR / FixedBlocking leaves out whole strata.

- [ ] TODO-163 (added 2026-10-31, owner decision at v1.0.5 G4-C R7 / survival SD 0.25
  regeneration): **`InferenceSurvivalKKStratCoxPHOneLik` on `~.`: small-sample
  attenuation, anti-conservative tests, and an unvalidated coverage truth.**
  - Evidence (`~/edi_regen/regen_survival_sd025_20261030T140038Z/`, beta 0.5,
    asymp CI): median per-row estimate -1.92 (diamonds) and -2.09 (abalone), but
    harness truth -2.62 / -2.59; coverage 0.29-0.85. At beta 0 (no truth needed):
    param-bootstrap p-value rejects 0.377, LR-bootstrap 0.164, Bartlett 0.158.
    KKLWACoxPH `~.` (0.85-0.94) and the KKStratCoxPH `~1` arm are fine.
  - The harness truth (`get_coverage_truth()`) matches pairs on the FULL X and caps
    only the Cox formula (as the per-row fits do). R7
    (`todo10_capped_truth_convergence.R`) capped X before matching, so it validated a
    different estimand (pte_example -1.59 vs harness -2.30). Before re-grading, fix
    R7 to match on the full X and rerun its convergence check.
  - Decided 2026-10-31 (owner): 1.0.5 keeps grading the `~.` arm, documented as a known limitation; see [DECISION-v1.1.0-TODO-163](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-163).
  - The arm-level exclusion
    `COVERAGE_TRUTH_UNAVAILABLE_REAL_COVARIATES` (`comprehensive_tests.R`) exists but
    is empty. Expect low-coverage audit findings for this arm until this TODO lands.
  - Scope: do it together with TODO-69 (Firth for the KK-matched Cox classes). Check
    whether Firth removes the attenuation and fixes the beta-0 type-I error; then
    remove the class from the list and regrade from
    `work/out/grid_kkcox_regrade_rows.csv`.
  - Pointer: `release_v1_0_5.md` → G4-C R7 notes (2026-10-29 to 31).

- [x] TODO-164 (added 2026-11-03, owner; found by the v1.0.5 TODO-183 allocation audit): **`DesignFixedRerandomization` used two base randomization laws at `prob_T != 0.5`.** Current state: DONE in source (uncommitted when ticked; it will ship with whichever release first includes the commit).
  - **Problem.** With no covariates, or with `prop_acceptable`, candidates were complete randomizations with a fixed `n_T = round(n * prob_T)`. The default rejection sampler (`generate_rerandomized_w_batch()`, plus the single-draw helper `generate_one_rerandomized_w()`) instead drew independent Bernoulli(`prob_T`) candidates, so the treated count varied. One design thus had a different reference distribution depending on `prop_acceptable` vs `obj_val_cutoff`; the audit's realized treated share was 0.355 at `prob_T = 0.3`. At `prob_T = 0.5` every path already used a fixed count.
  - **Fix** (`R/EDI/R/design_fixed_rerandomization.R`). Every path now draws complete randomizations with exactly `n_T = round(n * prob_T)` treated. `draw_ws_raw()` computes `n_T` once and errors clearly when it leaves an empty arm, where before the sampler ran until its draw budget was exhausted. The class docs and `@param prob_T` were updated.
  - **Default change.** Seeded draws change once, only for `prob_T != 0.5` with the rejection sampler. `prob_T = 0.5`, and the `prop_acceptable` and no-covariate paths, are unchanged.
  - **Verified** 2026-11-03 (`load_all(compile = FALSE)`). New tests in `test-rerandomization-objective-and-draw-paths-reference.R` (76 pass) cover exactly `n_T` treated on the cutoff, `prop_acceptable` and no-covariate paths, `generate_one_rerandomized_w()` and the realized assignment at n = 20 and 21, plus the empty-arm error. All 21 test files using `DesignFixedRerandomization` pass.
  - **Docs.** `man/DesignFixedRerandomization.Rd` regenerated with `R/fast_roxygenize.R` on 2026-11-03 (exit 0, no warnings).
  - **Not done when ticked.** `NEWS.md` entry, full test suite.

- [ ] ~~TODO-165~~ **→ moved 2026-11-10 to `release_v1_0_7.md → TODO-4`** (owner approval of the v1.0.6 triage): `InferenceIncidLogBinomial` full-data fit at exp(Xb) = 1.

- [ ] TODO-166 (added 2026-11-09, owner; follow-up of v1.0.5 TODO-189): **`InferenceSurvivalGLMMWeibullFrailtyLoggammaOneLik`: parametric-bootstrap-calibrated score p-value.**
  - Why: the asymptotic score test runs high at moderate n on correctly specified matched-pair data (n = 200: 0.063 vs Wald 0.049 / LR 0.045; n = 400: 0.060; n = 800: 0.069 vs Wald 0.065). The null fit's log-theta drops when the data show an effect, so the null information is small exactly when the score is large (v1.0.5 TODO-189 entry; scripts in `/tmp/claude-1000/t189/`). v1.0.5 documents it and recommends Wald / LR.
  - Fix: refer the score statistic to its parametric-bootstrap distribution under the null fit, reusing the class's `simulate_under_lik_null` (already used by its LR bootstrap).
  - Done when: score size within the binomial band of 0.05 at n = 200 on the TODO-189 DGP; runtime cost documented.

- [ ] ~~TODO-167~~ **→ moved 2026-11-10 to `release_v1_0_7.md → TODO-5`** (owner approval of the v1.0.6 triage): GLMM / CLMM multistart ignores `warm_start_params`.

- [ ] TODO-168 (added 2026-11-09, owner; opened with the accepted calibration rows it covers): **`InferenceOrdinalStereotypeLogitRegr`: score test oversized at small n with unequal allocation.**
  - Why: the v1.0.5 fast-tier re-run after TODO-175/176/178 and the `~1` non-estimable rule (2026-11-09, 1000 reps, installed EDI) gives `~.` score at n = 50, prob_T = 0.2 (about 10 treated) size 0.107 and coverage 0.905, with 982/1000 finite. Wald in the same cell is nominal (0.048); at n = 200 the score size is 0.062. The prob_T = 0.5 cell is also high (0.105). The likelihood is multimodal and the loadings are weakly identified near beta_T = 0, so the null information is unreliable at small n. Accepted rows (size 0.13, coverage 0.89) in `R/dev_tests/calibration/calibration_fast_tier_accepted.csv` cite this TODO. v1.0.5 docs recommend Wald or LR at small n.
  - Investigate first: confirm it is a finite-sample property, not a null-refit bug (score size by n = 50/100/200/400; compare expected vs observed information at the null fit).
  - Fix: refer the score statistic to its parametric-bootstrap distribution under the null fit, reusing the class's `simulate_under_lik_null` (same approach as TODO-166).
  - Done when: score size within the binomial band of 0.05 at n = 50 for both prob_T values, and the TODO-168 accepted rows are pruned.
  - **Triage 2026-11-10:** `release_v1_0_7.md → TODO-10` checks this first; a bug found there moves the fix to v1.0.6, otherwise it stays here.
  - **Triage 2026-12-01 (agent, v1.0.7-TODO-10):** score `~.` size 0.107 / 0.105 (prob_T 0.2 / 0.5) -> 0.062 / 0.070; SE ratio 0.70 / 0.84 -> 0.96 / 0.93; yield 98.2% / 99.9%. Source: fast-tier run 43312471393 (2026-11-12, 1000 null reps per cell); sizes are given as n = 50 -> n = 200. SE ratio = RMS of (CI half-width / 1.96) over sd(estimate), using the class's own CI for that test. Null-refit check, run with v1.1.0-TODO-170's (30 extra random starts on every rejecting rep): only 4 of the 210 score rejections fall on reps where a lower null nll exists. No bug. The excess is small-sample. Placement: stays in v1.1.0.
  - Status 2026-12-02 (Claude, v1.1.0-TODO-5 step 1): not resolved or advanced. Step 1 (`expanded_estimate_report.md` TODO-2..5, `estimate_type`) concerns point-estimate bias corrections, changes no test, and wrote no code (gated on [DECISION-v1.1.0-TODO-5a](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-5a)). The corrections-track item that could reach these score / LR / gradient rows is v1.1.0-TODO-5 step 3 (Cordeiro-Ferrari score, Lemonte gradient and Bartlett LR corrections).

- [ ] ~~TODO-169~~ **→ moved 2026-11-10 to `release_v1_0_7.md → TODO-6`** (owner approval of the v1.0.6 triage): `InferenceIncidModifiedPoisson` `~1` NA at large n.

- [ ] TODO-170 (added 2026-11-09, owner; opened for accepted calibration rows; moved to `release_v1_1_0.md → TODO-170` 2026-11-10, moved back 2026-11-11, owner, after the re-run found no bug): **`InferenceOrdinalStereotypeLogitRegr`: gradient and LR tests oversized at n = 50.**
  - Why: 6 accepted rows (gradient and LR, n = 50, both prob_T). The 2026-11-09 local re-run (1000 reps) gives size 0.084-0.090 with yield >= 99%; n = 200 and n = 1000 are nominal (2026-11-11 re-run at n = 1000: all four `~.` tests size 0.051-0.060, coverage 0.940-0.949, yield 100%; the 8 n = 1000 rows were pruned). So this is a small-sample excess, not a large-n defect. Documented in the class's roxygen ("Small samples").
  - Also covers wald ~. n = 50 prob_T 0.5: 2026-11-09 local run size 0.077, coverage 0.923, p = 1.5e-4; it fails the local K = 32 cutoff but not the nightly's, so it has no accepted row; if the fast tier flags it, add one citing this TODO.
  - Investigate first: whether the excess comes from the null refit landing in a non-global mode (the multimodal likelihood) or from the information at the loading boundary; compare with the score test (TODO-168), which is worse (about 0.105).
  - Fix (candidates): a parametric-bootstrap-calibrated LR / gradient test reusing `simulate_under_lik_null` (same approach as TODO-168 and TODO-166), or a Bartlett correction for LR.
  - Done when: gradient and LR size within the binomial band of 0.05 at n = 50 for both prob_T values and the accepted rows (reason starting `v1.1 TODO-170`) in `R/dev_tests/calibration/calibration_fast_tier_accepted.csv` are pruned; or the owner rules the excess inherent and the rows stay with a reason saying why.
  - **Triage 2026-11-11:** `release_v1_0_7.md → TODO-10` first checks whether the null refit misses the global mode (multistart on the rejecting reps); a bug found there moves the fix to v1.0.6, otherwise it stays here.
  - **Triage 2026-12-01 (agent, v1.0.7-TODO-10):** multistart check done (installed EDI, `stereo_multistart.R` in the session scratchpad). The installed build reproduces all 167 LR rejections (both prob_T). I refit the null model on the 263 reps where any of LR, gradient or score rejects, with the class's own multistart plus 30 random starts. A lower null nll (> 1e-4) turned up on 8 reps; on 2 the gap is material (0.85 and 0.70 nll, prob_T 0.5 reps 12 and 747). **0 of 167 LR rejections go away** with the best null fit, far below the 20% stop condition. Extra starts also improved the full fit on 9 reps, which would only raise LR. Sizes: gradient 0.090 / 0.086 and LR 0.084 / 0.085 (prob_T 0.2 / 0.5) at n = 50, 0.056-0.063 at n = 200. Source: fast-tier run 43312471393 (2026-11-12, 1000 null reps per cell); sizes are given as n = 50 -> n = 200. SE ratio = RMS of (CI half-width / 1.96) over sd(estimate), using the class's own CI for that test. Placement: small-sample property, stays in v1.1.0.
  - Status 2026-12-02 (Claude, v1.1.0-TODO-5 step 1): not resolved or advanced. Step 1 (`expanded_estimate_report.md` TODO-2..5, `estimate_type`) concerns point-estimate bias corrections, changes no test, and wrote no code (gated on [DECISION-v1.1.0-TODO-5a](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-5a)). The corrections-track item that could reach these score / LR / gradient rows is v1.1.0-TODO-5 step 3 (Cordeiro-Ferrari score, Lemonte gradient and Bartlett LR corrections).

- [ ] TODO-171 (added 2026-11-09, owner; opened for accepted calibration rows): **`InferenceContinKKGLMM`: KK GLMM continuous: Wald oversized at n = 50.**
  - Why: accepted rows wald ~. n = 50 prob_T 0.5 (size 0.085, coverage 0.915); small-sample (n = 50 only) asymptotic anti-conservatism, shrinking with n (the n = 200 cell passes); 2026-10-30 run 40833827319. Documented in the class's roxygen ("Small samples") for now.
  - Investigate first: compare the Wald SE with sd(estimate) at n = 50; check whether the random-effect variance is underestimated (REML vs ML) or collapses to 0.
  - Fix (candidates): small-sample correction (REML variance, Kenward-Roger or Satterthwaite-type df, or t reference).
  - Done when: the cell passes the fast-tier gate at nominal and its accepted rows (reason starting `v1.1 TODO-171`) in `R/dev_tests/calibration/calibration_fast_tier_accepted.csv` are pruned; or, if it is an inherent property, the owner rules so and the rows stay with a reason saying why.
  - **Triage 2026-11-10:** `release_v1_0_7.md → TODO-10` checks this first; a bug found there moves the fix to v1.0.6, otherwise it stays here.
  - **Triage 2026-12-01 (agent, v1.0.7-TODO-10):** Wald `~.` 0.085 -> 0.057; SE ratio 0.93 -> 0.99. Source: fast-tier run 43312471393 (2026-11-12, 1000 null reps per cell); sizes are given as n = 50 -> n = 200. SE ratio = RMS of (CI half-width / 1.96) over sd(estimate), using the class's own CI for that test. No fitting or SE bug: no boundary fits, no runaway estimates, no zero-width CIs, and >= 99.5% of fits are ok. The SE is a little small at n = 50 and right at n = 200, which is an honest small-sample property. Placement: stays in v1.1.0 (corrections work, v1.1.0-TODO-5).
  - Status 2026-12-02 (Claude, v1.1.0-TODO-5 step 1): not resolved or advanced. Step 1 (`expanded_estimate_report.md` TODO-2..5, `estimate_type`) concerns point-estimate bias corrections, changes no SE or test, and wrote no code (gated on [DECISION-v1.1.0-TODO-5a](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-5a)); no later corrections-track step targets Wald size.

- [ ] TODO-172 (added 2026-11-09, owner; opened for accepted calibration rows): **`InferenceContinKKRobustRegrOneLik`: KK robust regression OneLik: Wald oversized at n = 50.**
  - Why: accepted rows wald ~. n = 50 prob_T 0.5 (size 0.09, coverage 0.91); small-sample (n = 50 only) asymptotic anti-conservatism, shrinking with n (the n = 200 cell passes); 2026-10-30 run. Documented in the class's roxygen ("Small samples") for now.
  - Investigate first: SE vs sd(estimate) at n = 50; whether the sandwich / scale estimate is biased low at small n.
  - Related comprehensive evidence from [v1.0.7 TODO-20](release_v1_0_7.md#todo-20): the `~1` percentile and smoothed bootstrap-randomization CIs each cover 41/51 null attempts (80.4%, adjusted p = 0.00036). Check them separately from the `~.` Wald correction because they use a different reference distribution.
  - Fix (candidates): small-sample sandwich correction (HC2/HC3-type) or t reference.
  - Done when: the cell passes the fast-tier gate at nominal and its accepted rows (reason starting `v1.1 TODO-172`) in `R/dev_tests/calibration/calibration_fast_tier_accepted.csv` are pruned; or, if it is an inherent property, the owner rules so and the rows stay with a reason saying why.
  - **Triage 2026-11-10:** `release_v1_0_7.md → TODO-10` checks this first; a bug found there moves the fix to v1.0.6, otherwise it stays here.
  - **Triage 2026-12-01 (agent, v1.0.7-TODO-10):** Wald `~.` 0.086 -> 0.051; SE ratio 0.94 -> 1.01. Source: fast-tier run 43312471393 (2026-11-12, 1000 null reps per cell); sizes are given as n = 50 -> n = 200. SE ratio = RMS of (CI half-width / 1.96) over sd(estimate), using the class's own CI for that test. No fitting or SE bug: no boundary fits, no runaway estimates, no zero-width CIs, and >= 99.5% of fits are ok. The SE is a little small at n = 50 and right at n = 200, which is an honest small-sample property. Placement: stays in v1.1.0 (corrections work, v1.1.0-TODO-5). I did not check which HC variant the sandwich uses.
  - Status 2026-12-02 (Claude, v1.1.0-TODO-5 step 1): not resolved or advanced. Step 1 (`expanded_estimate_report.md` TODO-2..5, `estimate_type`) concerns point-estimate bias corrections, changes no SE or test, and wrote no code (gated on [DECISION-v1.1.0-TODO-5a](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-5a)); no later corrections-track step targets Wald size.

- [ ] TODO-173 (added 2026-11-09, owner; opened for accepted calibration rows): **`InferenceContinLin`: Lin (2013) estimator: Wald oversized at prob_T = 0.2, n = 50.**
  - Why: accepted rows wald ~. n = 50 prob_T 0.2 (size 0.105, coverage 0.895); unequal allocation prob_T = 0.2 (about 10 treated at n = 50), shrinking with n (the n = 200 cell passes); 2026-11-06 run 42184383402. Documented in the class's roxygen ("Small samples") for now.
  - Investigate first: which HC variant is used; HC0/HC1 is known to be anti-conservative with about 10 treated and interacted covariates.
  - Fix (candidates): HC2 / HC3 default or a t reference with residual df.
  - Done when: the cell passes the fast-tier gate at nominal and its accepted rows (reason starting `v1.1 TODO-173`) in `R/dev_tests/calibration/calibration_fast_tier_accepted.csv` and `R/dev_tests/calibration/calibration_study_accepted.csv` are pruned; or, if it is an inherent property, the owner rules so and the rows stay with a reason saying why.
  - **2026-11-15:** the full calibration study fails the same cell in every campaign (size 0.17 / 0.17 / 0.192 on 1000 reps, campaigns 2026-11-09-8c32d060, 2026-11-12-a46ab113, 2026-11-15-e36c7710; level cap 0.10). Owner added accepted rows to `calibration_study_accepted.csv` at size 0.20 / coverage 0.80 so this known cell does not turn each campaign red.
  - **Triage 2026-11-10:** `release_v1_0_7.md → TODO-10` checks this first; a bug found there moves the fix to v1.0.6, otherwise it stays here.
  - **Triage 2026-12-01 (agent, v1.0.7-TODO-10):** Wald `~.` prob_T 0.2: 0.103 -> 0.052; SE ratio 0.83 -> 1.01 (the largest SE shortfall among the Wald rows). Source: fast-tier run 43312471393 (2026-11-12, 1000 null reps per cell); sizes are given as n = 50 -> n = 200. SE ratio = RMS of (CI half-width / 1.96) over sd(estimate), using the class's own CI for that test. No fitting or SE bug: no boundary fits, no runaway estimates, no zero-width CIs, and >= 99.5% of fits are ok. The SE is a little small at n = 50 and right at n = 200, which is an honest small-sample property. Placement: stays in v1.1.0 (corrections work, v1.1.0-TODO-5). I did not check the HC variant; it is the first thing to look at in v1.1.0.
  - Status 2026-12-02 (Claude, v1.1.0-TODO-5 step 1): not resolved or advanced. Step 1 (`expanded_estimate_report.md` TODO-2..5, `estimate_type`) concerns point-estimate bias corrections, changes no SE or test, and wrote no code (gated on [DECISION-v1.1.0-TODO-5a](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-5a)); no later corrections-track step targets Wald size.

- [ ] TODO-174 (added 2026-11-09, owner; opened for accepted calibration rows): **`InferenceCountHurdlePoisson`: Hurdle Poisson: model-based likelihood tests anti-conservative when covariates are omitted.**
  - Why: 12 accepted rows: score / gradient / LR, ~1, n = 1000, prob_T 0.2 and 0.5 (size 0.085, coverage 0.915). Model misspecification, not small-sample: ~1 omits the DGP covariates, so the truncated-Poisson count part is overdispersed (0.064 at prob_T 0.5); the sandwich Wald and HurdleNegBin are calibrated; 2026-11-07 run 42366610368. Documented in the class's roxygen ("Small samples") for now.
  - Investigate first: confirm with a correctly specified ~. run at n = 1000 (should be nominal) and quantify overdispersion.
  - Fix (candidates): robust (sandwich-information) score / LR variants, or document only and keep the sandwich Wald as the default.
  - Done when: the cell passes the fast-tier gate at nominal and its accepted rows (reason starting `v1.1 TODO-174`) in `R/dev_tests/calibration/calibration_fast_tier_accepted.csv` are pruned; or, if it is an inherent property, the owner rules so and the rows stay with a reason saying why.
  - **Triage 2026-11-10:** `release_v1_0_7.md → TODO-10` checks this first; a bug found there moves the fix to v1.0.6, otherwise it stays here.
  - **Triage 2026-12-01 (agent, v1.0.7-TODO-10):** confirmed from campaign `2026-11-15-e36c7710` (stats on `origin/calibration-results`, screen stage, n = 1000, null). With `~.`, score / gradient / LR have size 0.051-0.052 and coverage 0.948-0.949, pooled over 33 cells (12 at prob_T 0.2, 21 at 0.5; 33,000 reps), and the sandwich Wald is 0.052-0.053. With `~1`, the likelihood tests are at 0.128-0.144 (coverage 0.856-0.872) and the sandwich Wald at 0.034-0.043. So this is misspecification under `~1`, not a bug. Placement: documentation; stays in v1.1.0, the same cause v1.1.0-TODO-216 was ruled inherent for.
  - **2026-11-19:** v1.1.0-TODO-216 (ZeroInflatedPoisson `~1`, size 0.16-0.17 at every n) has the same cause and was ruled inherent; if robust score / LR variants are built here, build them for ZeroInflatedPoisson too.
  - **2026-11-16, calibration campaign 2026-11-15-e36c7710 (after wave 4, screen stage, 1000 reps per cell):**
    the same cause on far more cells. 54 tests flagged (q down to 7e-35), confirmation pending, on 6 designs:
    FixedBernoulli, FixediBCRD, SeqOneByOneKK14, SeqOneByOneKK21stepwise, SeqOneByOneSPBR and SeqOneByOneUrn.
    - Score, gradient and LR size, averaged over designs: `~1` 0.142-0.148 at n = 50, 0.151-0.153 at n = 200,
      0.099 at n = 1000. With covariates (`~.`) the same tests are nominal (0.038-0.053). That is the "Investigate
      first" check, now done.
    - Randomization p-values are nominal (0.044-0.051). HurdleNegBin `~1` is nominal (0.036-0.084) on the same cells.
    - Sandwich Wald `~1` is conservative at n = 1000 (0.015). That is new and worth a look.
    - The roxygen's "up to about 8.5%" figure understates it: the campaign DGP overdisperses the count part more
      than the fast tier does, so update the number, or word it as depending on how much the omitted covariates
      explain.
    - Not a null-fit bug: the 2026-11-07 check found the EDI score p matches an independent truncated-Poisson score
      test to 2e-5.
  - **2026-11-17, same campaign after wave 7:** 235 tests flagged across all 21 designs, all `~1` score,
    gradient or LR; every one has an accepted row citing this TODO. The excess does not shrink with n: `~1` LR size at
    n = 1000 is 0.15-0.185 on designs that don't balance covariates (Bernoulli, iBCRD, SPBR, Rerandomization,
    PocockSimon, Efron), 0.09-0.11 on covariate-balancing ones (Greedy, Optimal, KK14, Atkinson), and 0.05-0.085 on
    matched ones (KK21, BinaryMatch, PairSwitching). So the size tracks how much covariate imbalance is left
    unadjusted, which fits misspecification, not a finite-sample effect. Sandwich Wald `~1` ranges 0.005-0.069 at
    n = 1000.
  - **2026-11-25 (agent): robust (sandwich) score / LR / gradient fix the `~1` cells and stay nominal with `~.`;
    implemented as an opt-in, default unchanged.**
    - Reproduced: `run_calibration_study.R --response-type count --design DesignFixedBernoulli --n 1000 --effect null
      --only InferenceCountHurdlePoisson --reps 1:200` (installed build) gives score / LR / gradient size 0.130 with
      `~1` and 0.060 with `~.`, Wald 0.040 / 0.055; an own simulation of the same subjects (reps 1-200, source tree)
      gives the identical rejections. n = 200: `~1` 0.150, `~.` 0.040 (Wald 0.050 / 0.055); n = 50: `~1` 0.190,
      `~.` 0.045 (Wald 0.066 / 0.093); randomization 0.040-0.050 throughout.
    - Robust variants (literature): with A the information, B the summed outer products of the per-subject score
      contributions and a = row j of A^{-1}, V = a' B a is the sandwich variance of the tested coefficient. Score:
      (a' U)^2 / V (generalized score test, Kent 1982 Biometrika 69:19-27; Boos 1992 Am. Stat. 46:327-333). LR and
      gradient: multiplied by A^{-1}_jj / V (the scalar case of Kent's 1982 adjusted LR, asymptotically chi-square(1)
      under misspecification). Everything at the null-restricted fit, with an HC1 factor n_pos / (n_pos - p_count)
      on B (the hurdle likelihood factorizes, so only the positive counts and count-part columns enter). The
      full-fit variant of the ratio was worse at small n (LR 0.077-0.101 at n = 50), and without HC1 `~.` at n = 50
      was 0.073-0.075, so both choices matter.
    - Size at alpha 0.05, DesignFixedBernoulli, campaign DGP (`cal_study_seed("count", n, rep)`), prototype on the
      model's own null fits (script `sim.R` / `summarize.R` in the session scratchpad `t174/`):

      | n, prob_T, formula (reps) | model score / LR / grad | robust score / LR / grad | Wald (sandwich) | var. ratio |
      |---|---|---|---|---|
      | 50, 0.5, `~1` (1000) | 0.163 / 0.165 / 0.166 | 0.044 / 0.046 / 0.049 | 0.071 | 1.71 |
      | 200, 0.5, `~1` (1000) | 0.170 / 0.170 / 0.170 | 0.058 / 0.059 / 0.060 | 0.065 | 1.94 |
      | 1000, 0.5, `~1` (1000) | 0.172 / 0.171 / 0.171 | 0.057 / 0.057 / 0.057 | 0.057 | 2.00 |
      | 200, 0.2, `~1` (500) | 0.152 / 0.154 / 0.158 | 0.058 / 0.054 / 0.052 | 0.058 | 1.80 |
      | 1000, 0.2, `~1` (500) | 0.176 / 0.174 / 0.170 | 0.052 / 0.050 / 0.050 | 0.054 | 1.98 |
      | 50, 0.5, `~.` (989) | 0.056 / 0.058 / 0.059 | 0.048 / 0.049 / 0.052 | 0.085 | 0.77 |
      | 200, 0.5, `~.` (1000) | 0.045 / 0.046 / 0.046 | 0.048 / 0.048 / 0.048 | 0.053 | 0.94 |
      | 1000, 0.5, `~.` (1000) | 0.058 / 0.058 / 0.058 | 0.052 / 0.052 / 0.052 | 0.054 | 0.99 |
      | 200, 0.2, `~.` (500) | 0.054 / 0.060 / 0.062 | 0.054 / 0.054 / 0.060 | 0.076 | 0.90 |
      | 1000, 0.2, `~.` (500) | 0.052 / 0.054 / 0.054 | 0.050 / 0.052 / 0.052 | 0.052 | 0.98 |

      (MC SE about 0.007 at 1000 reps, 0.010 at 500.) The model-based variance is about half the sandwich one under
      `~1` (ratio about 2, which predicts size 2(1 - Phi(1.96 / sqrt 2)) = 0.166, as observed), and the ratio goes to 1
      under `~.`. Not tested here: the covariate-balancing and matched designs, where the sandwich Wald runs
      conservative (Greedy 0.03); the robust tests use the same sandwich, so expect the same there.
    - Implemented (opt-in): `set_likelihood_test_variance("model" | "robust")` / `get_likelihood_test_variance()` on
      `InferenceAsympLik` (default `"model"`, so no result changes); robust support is per class
      (`supports_robust_likelihood_tests()`), on for `InferenceCountHurdlePoisson` and
      `InferenceCountZeroInflatedPoisson` (whose default stays model-based, per DECISION-v1.1.0-TODO-216), refused
      elsewhere (ZINB, HurdleNegBin, the other likelihood classes). Shared code: `compute_robust_likelihood_test_pval()`
      and `edi_robust_likelihood_adjustment()` (`inference_ext_likelihood_test_memoization.R`); the spec hooks
      `score_contributions()` / `robust_meat_scale()` / `robust_parameter_block` (`get_likelihood_test_spec()`,
      zero-augmented abstract), from the new `zero_augmented_poisson_score_contributions()`, which the sandwich SE now
      also uses. The hurdle variance uses only the count block of the (block-diagonal) information: with the full
      matrix, a separated hurdle part (eigenvalues ~1e-11 at n = 50 `~.`) made the inverse fail at some nulls, so the
      CI bisection stopped early and returned its outer bracket. CIs invert the robust
      tests (LR via p-value inversion instead of the Newton search). Wald and Bartlett are not affected. The robust
      statistics are bounded in delta (the null-fit sandwich grows as the null moves away), so a robust test may never
      reject on one side; the bracket search then ran 60 doublings of null refits (about a minute per CI) before the
      Wald fallback, so under `"robust"` it now stops at `likelihood_ci_max_abs` (`edi_ci_inversion_max_bracket()`,
      `inference_ext_ci_inversion.R`; model-based searches unchanged).
    - Verified on the implementation (`sim_impl.R`, prob_T 0.5, 500 reps per cell, the first 200 also with CIs):

      | class, n, formula | model score / LR / grad | robust score / LR / grad | robust CI cover (score / LR / grad) | robust CI = Wald fallback (LR / grad) |
      |---|---|---|---|---|
      | HurdlePoisson 50 `~1` | 0.178 / 0.180 / 0.182 | 0.042 / 0.044 / 0.048 | 0.955 / 0.950 / 0.949 | 0.295 / 0.390 |
      | HurdlePoisson 200 `~1` | 0.166 / 0.166 / 0.166 | 0.062 / 0.064 / 0.066 | 0.955 / 0.955 / 0.950 | 0 / 0 |
      | HurdlePoisson 1000 `~1` | 0.168 / 0.168 / 0.168 | 0.050 / 0.050 / 0.050 | 0.960 / 0.960 / 0.960 | 0 / 0 |
      | HurdlePoisson 50 `~.` | 0.056 / 0.058 / 0.060 | 0.050 / 0.052 / 0.056 | 0.945 / 0.930 / 0.925 | 0.110 / 0.135 |
      | HurdlePoisson 200 `~.` | 0.042 / 0.044 / 0.044 | 0.046 / 0.046 / 0.046 | 0.955 / 0.955 / 0.955 | 0 / 0 |
      | HurdlePoisson 1000 `~.` | 0.060 / 0.060 / 0.060 | 0.054 / 0.054 / 0.054 | 0.945 / 0.945 / 0.945 | 0 / 0 |
      | ZIP (`count_zip`) 50 `~1` | 0.150 / 0.154 / 0.160 | 0.044 / 0.048 / 0.048 | 0.955 / 0.950 / 0.945 | not recorded |
      | ZIP 200 `~1` | 0.164 / 0.166 / 0.168 | 0.044 / 0.044 / 0.048 | 0.98 / 0.98 / 0.97 | not recorded |
      | ZIP 1000 `~1` | 0.158 / 0.158 / 0.158 | 0.042 / 0.042 / 0.042 | 0.96 | not recorded |
      | ZIP 50 `~.` | 0.138 / 0.130 / 0.134 | 0.066 / 0.066 / 0.073 (197 of 500 NA) | 0.91-0.93 | not recorded |
      | ZIP 200 `~.` | 0.058 / 0.056 / 0.056 | 0.050 / 0.050 / 0.050 | 0.95 | not recorded |
      | ZIP 1000 `~.` | 0.040 / 0.040 / 0.040 | 0.038 / 0.038 / 0.038 | 0.97 | not recorded |

      Size is fixed everywhere. The cost is at n = 50: the bounded robust LR / gradient could not be inverted in
      30-39% of `~1` reps (11-14% `~.`), and those CIs are the Wald interval with the `edi_lik_test_wald_fallback`
      warning (the robust score CI fell back in 0.5-1.5%); none at n >= 200. ZIP n = 50 `~.` is the degenerate
      small-sample case of v1.1.0-TODO-216 / TODO-217 (model size 0.13), where 40% of robust p-values are NA.
    - Tests: `R/dev_tests/testthat_bulk/test-zero-augmented-poisson-robust-likelihood-tests.R` (hurdle robust p
      against an independent base-R truncated-Poisson computation to 1e-5, CI inversion, switching back, supported
      classes). The registry golden takes a reviewed additive delta (`inference_component_call_graph_helpers.R`).
    - Side finding, not fixed: the hurdle spec's `information(spec$full_fit)` partial-matches `fit$information` to
      `information_invertible` (the full-fit wrapper has no `information` element) and returns a 1 x 1 TRUE. Nothing
      in the current tests calls it on the full fit, but `[[` with `exact = TRUE` would be safer.
  - Decided 2026-11-26 (owner): (a) robust score / LR / gradient are HurdlePoisson's default; see [DECISION-v1.1.0-TODO-174](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-174). The 500 accepted campaign rows citing this TODO are pruned after the next campaign shows the `~1` cells pass.
  - Decided 2026-12-04 (owner): (a) ZIP robust likelihood tests by default after its n = 50 check, via the package-wide rule; see [DECISION-v1.1.0-TODO-174b](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-174b) and [DECISION-v1.1.0-TODO-294d](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-294d).
  - Status 2026-12-02 (Claude, v1.1.0-TODO-5 step 1): not resolved or advanced. Step 1 (`expanded_estimate_report.md` TODO-2..5, `estimate_type`) concerns point-estimate bias corrections, changes no test, and wrote no code (gated on [DECISION-v1.1.0-TODO-5a](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-5a)); this TODO's cause (omitted covariates, fixed by the robust variance) is outside the corrections track.

- [ ] TODO-175 (added 2026-11-09, owner; opened for accepted calibration rows): **`InferenceIncidBinomialIdentityRiskDiff`: Binomial identity risk difference: Wald / LR oversized at prob_T = 0.2, n = 50.**
  - Why: accepted rows wald ~. (size 0.135, coverage 0.865), wald ~1 (size 0.085), lik_ratio ~. coverage 0.88, n = 50 prob_T 0.2; unequal allocation prob_T = 0.2 (about 10 treated at n = 50), shrinking with n (the n = 200 cell passes); 2026-11-06 run. Documented in the class's roxygen ("Small samples") for now.
  - Investigate first: share of fits at the [0,1] boundary in the treated arm; Wald SE at a boundary fit; relation to v1.0.5 TODO-181 (KKT score) and the feasible-start null refit.
  - Fix (candidates): boundary-aware SE or a Newcombe / Miettinen-Nurminen-type interval for small arms.
  - Nightly-tier run 43207882653 (2026-11-12, `e4caff35`): the `~.` n = 50 prob_T 0.2 gradient, LR and score cells are now nominal (size 0.048-0.054, coverage 0.945-0.948, yield >= 99%), so their 3 coverage rows were pruned. Still accepted: Wald `~.` and `~1` at n = 50, prob_T 0.2.
  - Done when: the cell passes the fast-tier gate at nominal and its accepted rows (reason starting `v1.1 TODO-175`) in `R/dev_tests/calibration/calibration_fast_tier_accepted.csv` are pruned; or, if it is an inherent property, the owner rules so and the rows stay with a reason saying why.
  - **Triage 2026-11-10:** `release_v1_0_7.md → TODO-10` checks this first; a bug found there moves the fix to v1.0.6, otherwise it stays here.
  - **Triage 2026-12-01 (agent, v1.0.7-TODO-10):** Wald `~.` prob_T 0.2: 0.134 -> 0.065 (SE ratio 0.91 -> 0.96); `~1`: 0.084 -> 0.048 (0.99 -> 1.01); 0.5% of fits are not ok at n = 50. Source: fast-tier run 43312471393 (2026-11-12, 1000 null reps per cell); sizes are given as n = 50 -> n = 200. SE ratio = RMS of (CI half-width / 1.96) over sd(estimate), using the class's own CI for that test. No SE bug. I did not measure the boundary share here; that is v1.0.7-TODO-7 part (c). Placement: small-sample, stays in v1.1.0.

  - **2026-11-16:** the full calibration study (campaign 2026-11-15-e36c7710) fails the same cell on four designs (Bernoulli, Blocking, iBCRD, SeqOneByOneBernoulli at prob_T 0.2, n = 50, `~.`: size 0.141-0.159). Accepted rows at observed + 3 SE added to `R/dev_tests/calibration/calibration_study_accepted.csv`; prune them too when this is done.
  - Status 2026-12-02 (Claude, v1.1.0-TODO-5 step 1): not resolved or advanced. Step 1 (`expanded_estimate_report.md` TODO-2..5, `estimate_type`) concerns point-estimate bias corrections, changes no SE or test, and wrote no code (gated on [DECISION-v1.1.0-TODO-5a](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-5a)). The LR part could be reached by v1.1.0-TODO-5 step 3 (Bartlett LR correction); the Wald part by no corrections-track step.
- [ ] TODO-176 (added 2026-11-09, owner; opened for accepted calibration rows): **`InferenceIncidGCompRiskDiff`: G-computation risk difference: Wald oversized at prob_T = 0.2, n = 50.**
  - Why: accepted rows wald ~. (size 0.10) and ~1 (size 0.09), n = 50 prob_T 0.2; unequal allocation prob_T = 0.2 (about 10 treated at n = 50), shrinking with n (the n = 200 cell passes); 2026-11-06 run. Documented in the class's roxygen ("Small samples") for now.
  - Investigate first: delta-method SE vs sd(estimate); separation in the 10-subject arm.
  - Fix (candidates): small-sample variance (bias-reduced logistic fit or bootstrap SE).
  - Done when: the cell passes the fast-tier gate at nominal and its accepted rows (reason starting `v1.1 TODO-176`) in `R/dev_tests/calibration/calibration_fast_tier_accepted.csv` are pruned; or, if it is an inherent property, the owner rules so and the rows stay with a reason saying why.
  - **Triage 2026-11-10:** `release_v1_0_7.md → TODO-10` checks this first; a bug found there moves the fix to v1.0.6, otherwise it stays here.
  - **Triage 2026-12-01 (agent, v1.0.7-TODO-10):** Wald `~.` prob_T 0.2: 0.100 -> 0.048 (SE ratio 0.96 -> 1.00); `~1`: 0.089 -> 0.048 (0.98 -> 1.01). Source: fast-tier run 43312471393 (2026-11-12, 1000 null reps per cell); sizes are given as n = 50 -> n = 200. SE ratio = RMS of (CI half-width / 1.96) over sd(estimate), using the class's own CI for that test. No fitting or SE bug: no boundary fits, no runaway estimates, no zero-width CIs, and >= 99.5% of fits are ok. The SE is a little small at n = 50 and right at n = 200, which is an honest small-sample property. Placement: stays in v1.1.0 (corrections work, v1.1.0-TODO-5).
  - Status 2026-12-02 (Claude, v1.1.0-TODO-5 step 1): not resolved or advanced. Step 1 (`expanded_estimate_report.md` TODO-2..5, `estimate_type`) concerns point-estimate bias corrections, changes no SE or test, and wrote no code (gated on [DECISION-v1.1.0-TODO-5a](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-5a)); no later corrections-track step targets Wald size.

- [ ] TODO-177 (added 2026-11-09, owner; opened for accepted calibration rows): **`InferenceIncidKKCondLogitOneLik`: KK conditional logit OneLik: gradient test oversized at n = 50.**
  - Why: accepted rows gradient ~. n = 50 prob_T 0.5 (size 0.09, coverage 0.925); small-sample (n = 50 only) asymptotic anti-conservatism, shrinking with n (the n = 200 cell passes); 2026-10-30 run. Documented in the class's roxygen ("Small samples") for now.
  - Investigate first: compare with score / Wald / LR in the same cell; few discordant pairs at n = 50.
  - Related comprehensive evidence from [v1.0.7 TODO-20](release_v1_0_7.md#todo-20): the `~.` percentile bootstrap-randomization p-values reject 0/50 at .05, with a continuous-uniform screen adjusted p = 0.0044 from upper-end mass. Check the resampling p-value support separately from the oversized gradient test.
  - Fix (candidates): exact conditional test for small discordant counts, or document.
  - Done when: the cell passes the fast-tier gate at nominal and its accepted rows (reason starting `v1.1 TODO-177`) in `R/dev_tests/calibration/calibration_fast_tier_accepted.csv` are pruned; or, if it is an inherent property, the owner rules so and the rows stay with a reason saying why.
  - **Triage 2026-11-10:** `release_v1_0_7.md → TODO-10` checks this first; a bug found there moves the fix to v1.0.6, otherwise it stays here.
  - **Triage 2026-12-01 (agent, v1.0.7-TODO-10):** gradient `~.`: 0.085 -> 0.061; SE ratio 0.95 -> 0.98; 0.2% runaway estimates. Source: fast-tier run 43312471393 (2026-11-12, 1000 null reps per cell); sizes are given as n = 50 -> n = 200. SE ratio = RMS of (CI half-width / 1.96) over sd(estimate), using the class's own CI for that test. No fitting or SE bug: no boundary fits, no runaway estimates, no zero-width CIs, and >= 99.5% of fits are ok. The SE is a little small at n = 50 and right at n = 200, which is an honest small-sample property. Placement: stays in v1.1.0 (corrections work, v1.1.0-TODO-5).

  - **2026-11-16:** the full calibration study (campaign 2026-11-15-e36c7710) shows a larger excess than the fast tier: gradient size 0.145-0.149 at n = 50 on BinaryMatch, KK21 and KK21stepwise (`~.`). Accepted rows at observed + 3 SE added to `R/dev_tests/calibration/calibration_study_accepted.csv`; prune them too when this is done.
  - Status 2026-12-02 (Claude, v1.1.0-TODO-5 step 1): not resolved or advanced. Step 1 (`expanded_estimate_report.md` TODO-2..5, `estimate_type`) concerns point-estimate bias corrections, changes no test, and wrote no code (gated on [DECISION-v1.1.0-TODO-5a](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-5a)). The corrections-track item that could reach these score / LR / gradient rows is v1.1.0-TODO-5 step 3 (Cordeiro-Ferrari score, Lemonte gradient and Bartlett LR corrections).
  - **Campaign `2026-12-16-07f89a8a`, wave 23 (2026-12-22):** SeqOneByOneKK14, gradient `~.`, n = 50, fails at size 0.136 on 4,997
    confirmation replicates (level 0.10; coverage 0.913 passes). It has no accepted row; the other three KK designs do.
    Same small-sample excess as above, so no new TODO.
  - **2026-12-23 (Claude):** accepted row added for SeqOneByOneKK14 (0.151 = observed + 3 SE). The same cell compared across
    tests (213 fresh replicates only, MC SE about 0.025): gradient 0.170, LR 0.132, score 0.132, Wald 0.014. So LR and
    score run high too, and Wald is conservative.
- [ ] ~~TODO-178~~ **→ moved 2026-12-04 to `release_v1_0_7.md → TODO-4`** (owner confirmation of the v1.0.7-TODO-10 triage, which traced the score excess to boundary exp(X b) = 1 fits): `InferenceIncidLogBinomial` score / gradient / LR at prob_T = 0.2, n = 50.
- [x] TODO-216 (added 2026-11-19, owner; opened for accepted calibration rows): **`InferenceCountZeroInflatedPoisson`: model-based likelihood tests anti-conservative when covariates are omitted (`~1`), at every n.**
  - Why: campaign 2026-11-15-e36c7710 (screening stage, 1000 replicates, waves 12-14): score / gradient / LR with `~1` have size and 1 - coverage 0.134-0.173 at n = 50, 200 and 1000, prob_T 0.2 and 0.5 (98 flags; at n = 200 and 1000 so far on FixedBernoulli, FixedRerandomization, SeqOneByOneEfron). Not shrinking with n, so not small-sample: the same pattern as TODO-174 (Hurdle Poisson). `~1` omits the DGP covariates, so the count part is overdispersed for a Poisson model and the model-based information is too large.
  - Investigate first: the `~.` cells at n = 1000 (should be nominal); the overdispersion of the count part under `~1`; whether ZeroInflatedNegBin `~1` is calibrated at n >= 200 (it absorbs the overdispersion, as HurdleNegBin does for TODO-174).
  - Fix (candidates): robust (sandwich-information) score / LR variants shared with TODO-174, or document it in the class roxygen and point to ZeroInflatedNegBin or the sandwich Wald.
  - Not covered here: the randomization flags of this class (9, size 0.075-0.185, mostly n = 50) wait for the confirmation stage.
  - Done when: the `~1` cells pass at nominal and the accepted rows (reason starting `v1.1.0-TODO-216`) in `R/dev_tests/calibration/calibration_study_accepted.csv` are pruned; or the owner rules it inherent and the rows stay with a reason saying why.
  - **Investigated 2026-11-19: inherent misspecification, not a code bug.** Own simulation of the campaign DGP
    (`count_zip`, p = 5, `cal_study_seed("count", n, rep)` for reps 1-1000, so the same subjects as screening reps
    1-1000), DesignFixedBernoulli, null effect, 1000 reps per cell, source tree under `load_all(compile = FALSE)`.
    Script and outputs: `/tmp/claude-1000/-home-kapelner-workspace-EDI/36603969-ed9b-40ba-9f2e-044451c2e3b2/scratchpad/todo216/`
    (`sim.R`, `summarize.R`, `res_n*_p*.rds`). Rejection rates at alpha = 0.05:
  - Accepted rows completed 2026-11-21 (coordinator, owner request): wave 24 of campaign 2026-11-15-e36c7710 had 434 confirmed failing ZIP gradient / LR / score cells but only 98 rows; 336 rows added (168 size, 168 coverage), level = the worse of the screening and confirmation values + 3 SE. The reason text is this TODO's existing one; the owner ruling above (inherent, rows keep citing this TODO) covers them although the TODO is closed.

    | cell | ZIP `~1` score / LR / gradient | ZIP `~1` model-based Wald | ZIP `~1` class Wald (sandwich) | ZIP `~.` score / LR / gradient / Wald | ZINB `~1` Wald / score / LR / gradient |
    |---|---|---|---|---|---|
    | n = 1000, prob_T 0.5 | 0.169 / 0.169 / 0.169 | 0.169 | 0.049 | 0.046 / 0.046 / 0.046 / 0.051 | 0.052 / 0.054 / 0.052 / 0.051 |
    | n = 1000, prob_T 0.2 | 0.168 / 0.171 / 0.173 | 0.166 | 0.053 | 0.041 / 0.040 / 0.040 / 0.043 | 0.053 / 0.058 / 0.053 / 0.051 |
    | n = 200, prob_T 0.5 | 0.165 / 0.169 / 0.170 | 0.165 | 0.057 | 0.056 / 0.055 / 0.055 / 0.065 | 0.055 / 0.066 / 0.053 / 0.049 |
    | n = 200, prob_T 0.2 | 0.154 / 0.154 / 0.154 | 0.152 | 0.067 | 0.059 / 0.056 / 0.059 / 0.071 | 0.059 / 0.072 / 0.061 / 0.056 |
    | n = 50, prob_T 0.5 | 0.156 / 0.162 / 0.166 | 0.150 | 0.080 | 0.108 / 0.103 / 0.109 / 0.123 | 0.075 / 0.107 / 0.074 / 0.059 |

    - These match the campaign's DesignFixedBernoulli rows (e.g. n = 1000, prob_T 0.2: score/LR/gradient 0.168-0.173,
      Wald 0.053).
    - The Wald built from the model-based (inverse Fisher information) SE is oversized exactly like score / LR /
      gradient, so all four model-based tests agree. The class's own Wald is nominal only because it uses the
      sandwich SE (`zero_augmented_sandwich_se()`). At n = 1000, prob_T 0.5: sd(beta_hat_T) = 0.0715, mean
      model-based SE 0.0508, mean sandwich SE 0.0707. That is a variance ratio of 1.98, which predicts size
      2 * (1 - Phi(1.96 / sqrt(1.98))) = 0.164 against the 0.169 observed. With `~.` the three numbers agree
      (0.0501 / 0.0505 / 0.0501).
    - Overdispersion under `~1`: the omitted eta (variance 1) makes the count part Poisson-lognormal, with
      Var/mean = 2.18 instead of 1 (Monte Carlo, 2e6 draws; mean 2.72, so an NB theta of about 2.3). The structural-zero
      probability plogis(-1 + 0.5 x1) also varies and correlates 0.50 with the count mean. The median Pearson
      dispersion of the fitted ZIP `~1` is 1.37-1.39 at every n, and ZINB `~1` estimates theta at 2.19 (n = 1000),
      2.40 (n = 200) and 3.2 (n = 50).
    - ZINB `~1` is calibrated at n >= 200 (0.049-0.072; the highest is score at n = 200, prob_T 0.2) because the NB
      dispersion absorbs the heterogeneity. ZIP `~.` is nominal at n >= 200, and at n = 1000 is if anything slightly
      conservative (0.040-0.046).
    - Code checks: an independent R `optim` ZIP fit (count 1 + w, zi 1 + w, the class's `~1` layout; full fit and
      null fit with beta_T = 0) gives the same LR p as EDI in 100% of reps at n >= 200 (median |dp| 1e-10) and in
      99.6% at n = 50. The estimate matches to about 1e-6. The tested parameter is the count-part w coefficient
      (j = 2). So the null fit, the parameter tested and the LR statistic are right. Score and gradient track LR to
      the third decimal, so their information use is consistent; the excess comes from the model-based information
      itself being too large under misspecification.
    - The campaign's design spread (worse on designs that leave covariate imbalance, smaller on balancing or matched
      ones) and the sandwich Wald running conservative on balancing designs (Greedy 0.03) fit the same explanation,
      as for TODO-174.
    - Recommendation: the owner rules it inherent. Keep the accepted rows with that reason, and document in the
      class roxygen that score / LR / gradient assume the ZIP model is correctly specified: with omitted prognostic
      covariates, size is about 0.15-0.17 on this DGP at any n. Point users to the class's (sandwich) Wald,
      ZeroInflatedNegBin, or adjusting for the covariates. Robust score / LR variants (a sandwich-information score
      test, or a Rao-Scott-type LR adjustment by the variance ratio) are an option to share with TODO-174 if wanted.
      No code changed.
  - Decided 2026-11-19 (owner): inherent (model misspecification), done; see [DECISION-v1.1.0-TODO-216](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-216).
  - The accepted rows (reason starting `v1.1.0-TODO-216`) stay with that reason. Documented in the class roxygen and `man/InferenceCountZeroInflatedPoisson.Rd` ("Omitted covariates": prefer the sandwich Wald, adjust for covariates, or use ZeroInflatedNegBin), mirroring HurdlePoisson. Robust (sandwich-information) score / LR variants, optional, go with v1.1.0-TODO-174, which has the same cause.

- [x] TODO-217 (added 2026-11-19, owner; opened for accepted calibration rows): **`InferenceCountZeroInflatedNegBin`: Wald / score / LR / gradient oversized at n = 50.**
  - Why: campaign 2026-11-15-e36c7710 (screening stage, 1000 replicates, waves 12-14): 215 flags at n = 50 on all 19 designs that run it, prob_T 0.2 and 0.5, both formulas; size and 1 - coverage 0.134-0.230, worst for score with `~.` (0.18-0.23), then Wald `~.` (0.15-0.20). None at n = 200 or 1000 except one `~1` score cell at n = 1000 (0.080). Small-sample: a zero-inflation logit plus a NegBin dispersion is many parameters for 50 subjects, and the dispersion is weakly identified.
  - Investigate first: share of fits at the dispersion boundary (theta -> infinity) or with a degenerate zero-inflation part at n = 50; whether the score test uses the null information at a boundary dispersion.
  - Also open, not accepted here: its randomization test is flagged too (78 flags, size 0.075-0.109, at every n). A randomization test should hold its size whatever the model, so check how failed fits (NA statistics) are handled in the randomization distribution; wait for the confirmation stage first.
  - Fix (candidates): document a minimum n in the class roxygen and recommend the Wald with a bootstrap at small n; or a boundary-aware reference distribution.
  - Done when: the n = 50 cells pass at nominal and the accepted rows (reason starting `v1.1.0-TODO-217`) in `R/dev_tests/calibration/calibration_study_accepted.csv` are pruned; or the owner rules it inherent and the rows stay with a reason saying why.
  - **Investigated 2026-11-19** (agent; scripts in the session scratchpad `todo217/`: `sim_model.R`, `sim_rand.R`, `perdraw.R`, `collapse_rate.R`, `emulate_rand.R`; calibration DGP `count_zinb`, DesignFixedBernoulli, current tree under `load_all(compile = FALSE)`).
    - (a) Model-based tests at n = 50: **small-sample, not a code bug.** `~.` (15 parameters for 50 subjects), 500 reps: Wald 0.185, score 0.186, LR 0.142, gradient 0.152, reproducing the campaign. 68% of fits are degenerate: 48% have a separated zero-inflation logit (a zi coefficient beyond +-10, fitted pi of 0 or 1) and 23% have theta at the Poisson boundary. On the 32% regular fits LR 0.052 and gradient 0.071 are close to nominal, while Wald 0.13 and score 0.14 stay high: the SD of the estimate is 0.46-0.59 against a median sandwich SE of 0.30-0.37. The fix below changes none of this (500 reps after the fix: Wald 0.213, score 0.194, LR 0.162, gradient 0.168, and yield rises from 479 to 500 because previously failed degenerate fits now converge). So the candidates above (document a minimum n, or bootstrap at small n) stand. Side finding: `get_likelihood_test_spec()` falls back to `get_zinb_score_cpp` / `get_zinb_hessian_cpp` / `get_zinb_neg_loglik_cpp`, which do not exist; those fallbacks are reachable only when a fit lacks the fields, which no current path hits.
    - (b) Randomization test: **a real bug, so it belongs in v1.0.6, not here.** `fast_zinb_cpp(optimization_alg = "newton_raphson")` (the class default), warm-started from the full-data MLE, returns a non-MLE fit on permuted assignments in two ways. (1) Newton steps to where every zi linear predictor is below -10, and `fit_zinb_zi_boundary_fallback()` (fast_zinb.cpp) accepts the zi-off NegBin fit (`reduced_model = "NegBinNoZI"`) without comparing likelihoods; its nll is 0.6-4 higher than the interior MLE (cold start, L-BFGS, pscl). (2) Newton runs along a separation ridge (zi coefficients near 1e5), and `accept_zinb_near_stationary_gradient()` reports converged with a gradient norm near 1e-2. Wrong-draw rate against fresh fits, Newton from the full-data fit (the current tree after c28bbb34 / v1.0.6-TODO-25): 14% at n = 200 `~1`, 13% at n = 1000 `~1`, 2% at n = 50 `~.`. Chained from the previous draw (the e36c7710 loop the campaign ran): 36%. NA statistics are not the issue: the NA rate over draws was 0, and NA draws are dropped with a minimum of max(10, r/10) finite draws.
    - Effect on size, class-level `compute_rand_two_sided_pval()` (r = 501): n = 50 `~.`, same 400 datasets: 0.082 before the fix vs 0.045 after (NegBin 0.045, ZIP 0.068 / 0.055). n = 200 `~1`: 0.058-0.060 both before and after (600 and 400 reps; the fix changed the p-value in 299 of 400 reps but not the size). A kernel-level emulation with 200 draws compared the three warm-start policies. n = 200 `~1`, 400 reps: chained 0.072, anchored 0.043, guarded 0.045. n = 1000 `~1`, 300 reps: 0.050 / 0.030 / 0.030. So the campaign's `~1` flags at n = 200 and 1000 fit the e36c7710 chaining (v1.0.6-TODO-6's c28bbb34 gate and v1.0.6-TODO-25 removed it). The n = 50 `~.` flags persist on the current tree and are fixed here. Re-check every n on the confirmation stage at a post-fix sha.
    - Fix (R only, no rebuild): `fast_zinb_cpp_guarded()` and `zinb_neg_loglik_r()` at the end of `R/EDI/R/inference_count_zero_augmented_poisson_abstract.R`. All five ZINB `fast_zinb_cpp()` calls in that file now go through the guard: the full fit, the randomization statistic, the likelihood-test null fits and the parametric-bootstrap full and null fits. A suspect fit is one at the zi boundary, with a zi coefficient beyond +-10, with a gradient norm above 1e-5, or not converged. If the data have zeros and no zi coefficient is fixed, a suspect fit is refit with L-BFGS from the same start and from the cold start, and the lowest-nll fit is kept. Blast radius: ZINB only (ZIP, Hurdle and ZOIB do not call it). The root fix belongs in C++: both acceptance paths should compare nll against an interior refit before accepting. Not built here.
    - A known test changed meaning: `test-count-classes-estimates-match-glm-nb-and-pscl-and-zinb-kernel-reference.R` expected the "no excess zeros" fit to equal glm.nb, but that was the spurious boundary fit. pscl's interior MLE has a lower nll (367.4735 vs 367.5391), and the class now matches pscl. That test was updated. Regression test: `R/dev_tests/testthat_bulk/test-zinb-spurious-zero-inflation-boundary-refit.R` (fails before the fix, passes after).
  - Decided 2026-11-19 (owner): part (a) inherent (small-sample degeneracy at n = 50); see [DECISION-v1.1.0-TODO-217](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-217).
  - The accepted rows (reason starting `v1.1.0-TODO-217`) stay with that reason. Documented in the class roxygen and `man/InferenceCountZeroInflatedNegBin.Rd` ("Many covariates in small samples": adjust for fewer covariates or prefer the LR test at small n), in the same way as v1.1.0-TODO-216. Part (b), the randomization-test bug, moved to v1.0.6-TODO-163; this TODO is done once that is tracked there.
  - Accepted rows completed 2026-11-21 (coordinator, owner request): 19 confirmed n = 50 ZINB likelihood-test cells (10 size, 9 coverage) had no row after wave 24 of campaign 2026-11-15-e36c7710; added with this TODO's reason, level = the worse of the screening and confirmation values + 3 SE. The randomization-test cells are not accepted here; they belong to v1.0.6-TODO-163 (fixed after e36c7710).

- [ ] TODO-218 (added 2026-11-19, owner; opened for accepted calibration rows): **`InferenceCountPoisson` `~1`: every model-based test oversized on the blocking designs (FixedBlocking, SeqOneByOneSPBR, SeqOneByOneRandomBlockSize); cause unknown.**
  - Why: campaign 2026-11-15-e36c7710 (screening stage, 1000 replicates): Wald, score, LR and gradient with `~1` have size and 1 - coverage 0.078-0.106 at n = 200 and 1000, prob_T 0.2 and 0.5, on those three designs only (64 flags). The `~.` cells are nominal there.
  - Puzzle: covariate balancing should make the design-ignoring model-based variance conservative, and it does on the optimizing designs (Wald `~1` n = 1000 prob_T 0.5: FixedGreedy and FixedOptimal 0.008). The unstratified designs are mildly high (FixedBernoulli 0.071, SeqOneByOneBernoulli 0.065), consistent with overdispersion from the omitted covariates; the blocking designs, which stratify on the factor covariates x4 and x5, are worse (FixedBlocking 0.083, SPBR 0.082, RandomBlockSize 0.106).
  - Investigate first: arm sizes and treated share per replicate under these designs (unequal arms within strata at n = 1000?); whether the DGP's count mean depends on x4 / x5 strongly enough that stratification changes the marginal overdispersion; the same cells for QuasiPoisson and RobustPoisson (the sandwich should be nominal). A design bug (wrong allocation or prob_T) would move this to v1.0.6.
  - Done when: the cause is known, the cells pass or the behaviour is documented with an owner ruling, and the accepted rows (reason starting `v1.1.0-TODO-218`) in `R/dev_tests/calibration/calibration_study_accepted.csv` are pruned or kept with that reason.
  - **Investigated 2026-11-19 (agent): cause found, a code bug in `InferenceCountPoisson`'s design-conservative guard, not a design bug and not inherent. Fixed (uncommitted).**
    - Mechanism. Every model-based test of this class reports max(model p, jackknife-Wald p) and the union of the CIs; the jackknife half is what absorbs overdispersion. With `~1` the DGP is overdispersed (Pearson dispersion 2.16; the omitted x1-x3, x4, x5 give Var(Y) about 2.2 x mean), so the raw Poisson Wald has sd(est)/mean(se) = 1.50-1.54 under Bernoulli and size 0.18-0.19. On a blocking design the automatic jackknife unit is `"block"`, and the campaign's blocks are the 4 strata of x4 x x5. Leave-one-stratum-out with 4 units: at the campaign commit e36c7710 it had 3 df with a normal reference, so its SE was usually too small to widen anything (partial rescue); since v1.0.6-TODO-89 (2026-11-18, fewer than 5 units gives NA) it is NA and the raw Poisson test is reported alone. Unstratified designs get the delete-1 observation jackknife (`build_jackknife_deletion_draws()` falls back to observations when there are fewer than 2 blocks, which is also why iBCRD is fine), so the guard works there. Stratification itself helps a little, as expected: the raw ratio drops from 1.50 to 1.35-1.49.
    - Evidence (scratchpad `todo218/sim2.R` and `edi3.R`: campaign seeds `cal_study_seed("count", n, rep)`, `cal_study_gen_X`, potential outcomes and `cal_study_run_design`, 1000 reps, closed-form `~1` leave-one-out). Wald size, n = 200, three blocking designs x prob_T 0.5 / 0.2: raw 0.145-0.185; emulated campaign guard (4-unit jackknife) 0.086-0.105 (the campaign's 0.085-0.106); current code = raw, 0.145-0.185, now worse than the campaign; stratified delete-1 jackknife guard 0.038-0.058; fixed EDI class (first 400 reps) 0.040-0.058. n = 1000 FixedBlocking prob_T 0.5: raw 0.147, campaign guard 0.083 (campaign 0.083), fix 0.047 (150 reps). The n = 1000 run died after that row (no R error text; probably the concurrent user build), so the other n = 1000 cells are not re-run.
    - Leads ruled out. Allocation is exact: n = 200 treated 100.0 (sd 0.7-1.1), per-stratum share 0.49-0.51; prob_T 0.2 gives 40.0 treated, share 0.19-0.21; n = 1000 FixedBlocking 500.0, share 0.499-0.501. The strata are the intended x4 x x5 (4 block ids), and no block variable enters the `~1` fit (EDI estimate and SE equal `glm(y ~ w, poisson)`). QuasiPoisson Wald (0.033-0.056) and RobustPoisson Wald (0.035-0.058) are nominal on the same cells in the campaign CSV, and so is rand (0.040-0.061).
    - Fix (`R/EDI/R/inference_count_poisson.R`): new private `design_stratified_jackknife()`. When the automatic jackknife p-value or CI is NA, the design is blocking with auto unit `"block"` and 2-4 blocks, and the estimand is `"conditional"`, the class falls back to the stratified delete-1 jackknife (Shao & Tu 1995 sec. 6.2): delete-1 refits with `fast_poisson_regression_cpp`, variance pooled within blocks, Wald centred at the full estimate, cached per object. `design_jackknife_pval()` and `design_jackknife_ci()` use it. Nothing else changes: unstratified designs, designs with 5 or more blocks, cluster and matching designs, the marginal estimands, and other classes (only this class has the guard) behave as before. No seeded design draws change.
    - Test: `R/dev_tests/testthat_bulk/test-count-poisson-stratified-jackknife-guard-few-strata.R` (FixedBlocking and SPBR with 4 strata, exact match to a closed-form stratified jackknife; fallback off on iBCRD, on 8 blocks and for `marginal_mean_diff`): 23 pass. Under `load_all(compile = FALSE)` these also pass: the two existing count-poisson guard/refit tests, count-likelihood-families-focused (855 pass), marginal-estimand SE consistency, recorded-na-reason-warns, procedure-failure-keeps-wald-state, blocking-strata-in-design-formula-bca-jackknife.
    - Still open: (1) re-run the campaign cells (all 64 flags) on the fix, then prune the accepted rows; (2) Bernoulli / SeqOneByOneBernoulli `~1` at 0.065-0.076 is the delete-1 jackknife-Wald's own small anti-conservatism (0.071 under every variant at n = 1000), not this bug; tracked as v1.1.0-TODO-219; (3) owner decision pending: [DECISION-v1.1.0-TODO-218](PENDING_DECISIONS.md#DECISION-v1.1.0-TODO-218) (should the stratified delete-1 jackknife replace leave-one-stratum-out for every `"block"` unit?).
  - Decided 2026-11-19 (owner): fix accepted; see [DECISION-v1.1.0-TODO-218a](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-218a).
  - Reworked the same day to reuse the shared estimator instead of a private copy. v1.0.6-TODO-1 (committed 5bdb9dfb) had already moved DesignFixedBlocking to the stratified delete-1 unit `"observation_within_block"` and SPBR to `"permuted_block"`, so the gap left is blocking designs whose automatic unit is still `"block"` (DesignSeqOneByOneRandomBlockSize and the other blocking designs). `design_jackknife_pval()` / `design_jackknife_ci()` now retry the shared jackknife with `unit = "observation_within_block"` (Wolter 2007, Sec. 4.5, with EDI's reweighting scaling) when the automatic jackknife is NA there and the design has at least 2 blocks (private `use_within_block_jackknife_fallback()`); the private `design_stratified_jackknife()` is gone. Because the shared jackknife refits under the active estimand, the fallback now also covers the marginal estimands. Documented in NEWS ("Changes that alter results"), the class roxygen and `man/InferenceCountPoisson.Rd` ("Which jackknife", with the Wolter reference) and REFERENCES.md. Test `test-count-poisson-stratified-jackknife-guard-few-strata.R` rewritten to the Wolter JKn formula (23 pass); the stubs in `test-count-poisson-design-conservative-pval-ci-and-jackknife-wrappers-reference.R` now take `unit` (26 pass). Still open: re-run the 64 campaign cells on this code, then prune the accepted rows; the agent's simulated sizes used the unscaled formula, which differs from the shared one by a factor of about (n_h/(n_h - 1))^2 in the variance, negligible at these stratum sizes.
  - **Verified locally 2026-11-19 (agent): the fallback is nominal where it runs; the cells on the current tree are nominal except two jackknife-unit cells, both outside this fix.** The `InferenceCountPoisson` class itself with `~1` (`pkgload::load_all(compile = FALSE)`), campaign seeds `cal_study_seed("count", n, rep)`, `cal_study_gen_X`, null potential outcomes and `cal_study_run_design` (strata x4 x x5), 2 cores. Wald = `compute_asymp_two_sided_pval()`. Size at alpha 0.05 with a binomial (Clopper-Pearson) 95% interval. Wald, score and LR agree in every cell, because the jackknife p-value is the larger half of max(model p, jackknife p) in every replicate. "Fallback" is the share of replicates where `use_within_block_jackknife_fallback()` was TRUE.
    - Tree. The n = 200 rows ran at 6ae5d609. Commit 72ea20ba (2026-11-20 01:03, v1.0.6-TODO-165) landed before the n = 1000 rows started; it moves DesignSeqOneByOneRandomBlockSize's automatic unit from `"block"` to `"permuted_block"`. On that tree no campaign design reaches the fallback: FixedBlocking uses `"observation_within_block"`, and SPBR and RandomBlockSize use `"permuted_block"`. The RandomBlockSize n = 200 rows were re-run on the current tree (rows marked "re-run").

    | design | prob_T | n | reps | fallback | Wald (= score = LR) | raw glm Wald |
    |---|---|---|---|---|---|---|
    | FixedBlocking | 0.5 | 200 | 1000 | 0 | 0.035 [0.024, 0.048] | 0.145 |
    | FixedBlocking | 0.2 | 200 | 1000 | 0 | 0.041 [0.030, 0.055] | 0.174 |
    | SeqOneByOneSPBR | 0.5 | 200 | 1000 | 0 | 0.063 [0.049, 0.080] | 0.176 |
    | SeqOneByOneSPBR | 0.2 | 200 | 1000 | 0 | 0.063 [0.049, 0.080] | 0.163 |
    | SeqOneByOneRandomBlockSize (fallback, 6ae5d609) | 0.5 | 200 | 1000 | 1 | 0.035 [0.024, 0.048] | 0.173 |
    | SeqOneByOneRandomBlockSize (fallback, 6ae5d609) | 0.2 | 200 | 1000 | 1 | 0.055 [0.042, 0.071] | 0.185 |
    | SeqOneByOneRandomBlockSize (re-run, permuted_block) | 0.5 | 200 | 1000 | 0 | 0.055 [0.042, 0.071] | 0.173 |
    | SeqOneByOneRandomBlockSize (re-run, permuted_block) | 0.2 | 200 | 1000 | 0 | **0.082 [0.066, 0.101]** | 0.185 |
    | FixedBlocking | 0.5 | 1000 | 500 | 0 | 0.032 [0.018, 0.051] | 0.162 |
    | FixedBlocking | 0.2 | 1000 | 500 | 0 | 0.044 [0.028, 0.066] | 0.162 |
    | SeqOneByOneSPBR | 0.5 | 1000 | 500 | 0 | 0.052 [0.034, 0.075] | 0.160 |
    | SeqOneByOneSPBR | 0.2 | 1000 | 500 | 0 | 0.062 [0.043, 0.087] | 0.184 |
    | SeqOneByOneRandomBlockSize (permuted_block) | 0.5 | 1000 | 500 | 0 | 0.060 [0.041, 0.085] | 0.178 |
    | SeqOneByOneRandomBlockSize (permuted_block) | 0.2 | 1000 | 500 | 0 | 0.042 [0.026, 0.063] | 0.168 |

    - Verdict. The fix holds. The `"observation_within_block"` fallback gave 0.035 and 0.055 on RandomBlockSize at n = 200, and FixedBlocking, which uses the same unit automatically, gives 0.032-0.044. The campaign's 0.08-0.11 is gone wherever the jackknife has enough units.
    - New, from v1.0.6-TODO-165, not from this fix: on the current tree RandomBlockSize prob_T 0.2 at n = 200 is oversized (0.082). Its permuted-block layout has only 16-20 deletion units, 3-4 in the smallest stratum (prob_T 0.2 block sizes 5/10/15), and a jackknife-Wald with a normal reference is anti-conservative with that few units. The same cell under the fallback was 0.055. SPBR's `"permuted_block"` (38-49 units at n = 200) is mildly high, 0.052-0.063 over four cells (pooled about 0.061 over 3000 reps). That is similar to the delete-1 jackknife-Wald's own excess in v1.1.0-TODO-219. Options for the owner: fall back to `"observation_within_block"` when a permuted-block layout has fewer than about 5 units in some stratum, or use a t reference with (units - strata) df. The confirmation stage should expect the RandomBlockSize prob_T 0.2 n = 200 `~1` cells to stay flagged until then.
    - Scripts and outputs: session scratchpad `verify218_222/` (`v218.R`, `v218_n200.rds`, `v218_n1000.rds`, `v218_n200_rbs_current.rds`, `units.R`, `tables.md`). Accepted calibration rows not pruned (the owner does that after the confirmation stage).

- [ ] TODO-219 (added 2026-11-19, owner): **`InferenceCountPoisson` `~1` on unstratified designs: model-based tests slightly oversized (about 0.065-0.076) even with the design-conservative jackknife guard.**
  - Why: found while investigating v1.1.0-TODO-218. Under FixedBernoulli and SeqOneByOneBernoulli with `~1` (overdispersed DGP, Pearson dispersion about 2.16), Wald size is 0.065-0.076 in campaign 2026-11-15-e36c7710. In the TODO-218 agent's re-run (1000 reps, campaign seeds), FixedBernoulli prob_T 0.5 gave 0.057 at n = 200 and 0.071 at n = 1000, the same under every guard variant. So the excess is the delete-1 observation jackknife-Wald's own, not the blocking bug: max(model p, jackknife p) is still slightly anti-conservative when the raw Poisson SE is about 1.5x too small.
  - Investigate first: the jackknife-Wald alone at n = 1000 (is its size about 0.07, and why at large n?); the jackknife variance vs the sandwich (HC0/HC3) and vs sd(est) over replicates; whether a t reference or an HC3-style inflation brings it to nominal; whether the same excess appears in other classes that use the design-conservative guard. Scripts: the TODO-218 agent's `sim2.R` (session scratchpad, not in the repo).
  - Done when: the cause is known and either the cells are nominal at the confirmation stage or the owner rules the size inherent, with the advice to use QuasiPoisson / RobustPoisson under overdispersion added to the class documentation. Any accepted calibration rows for these cells cite this TODO.
  - **Investigated 2026-11-19 (agent): no bug, and not inherent to the jackknife. The excess comes from the screening replicate set: on fresh seeds the guard is nominal.** No code changed.
    - Method (scratchpad `todo219/jk1.R`, `analyze.R`): campaign DGP, designs and seeds (`cal_study_seed("count", n, rep)`). The closed-form delete-1 jackknife of log(mean y_T) - log(mean y_C) matches `InferenceCountPoisson` `~1` `compute_asymp_two_sided_pval()` and `compute_jackknife_wald_two_sided_pval()` to 3e-9 (80 reps checked at n = 200 and 1000). Screening reps 1-1000 vs confirmation-range reps 10001-19999 (9999 reps, MC SE of a 0.05 size 0.0022).
    - FixedBernoulli prob_T 0.5, size at nominal 5%. Reps 1-1000: n = 200 guard 0.057, n = 1000 guard 0.071 (the campaign's numbers). Reps 10001-19999: guard **0.051 at n = 200 and 0.051 at n = 1000**. On reps 1-1000 at n = 1000 every studentization gives 0.071: jackknife-Wald centred at the bias-corrected estimate, centred at the plain estimate, t_{n-2} reference, HC0, HC2, HC3, quasi-Poisson. Even the oracle Wald with SE = sd(est) over those same 1000 reps rejects 0.061. So those 1000 replicates happen to have heavy tails in the estimate; no SE formula could fix that. SeqOneByOneBernoulli, reps 1-1000: guard 0.054 at n = 200 and 0.065 at n = 1000 (the campaign's 0.065). At n = 1000 every studentization gives 0.064-0.065 and the oracle 0.056, the same seed-set pattern. Seq shares X and y with FixedBernoulli for each rep, so it is not independent evidence.
    - SE comparison (n = 1000, 9999 reps): sd(est) 0.0569; RMS jackknife SE 0.0566, HC0 0.0564, HC3 0.0565, raw Poisson 0.0384 (ratio 1.48 = sqrt(dispersion)). At n = 200: sd(est) 0.1266, jackknife 0.1276, HC0 0.1257, HC3 0.1270. The jackknife is unbiased for the variance here, and its CV across reps is 3% (n = 1000) and 7% (n = 200).
    - Fixes asked about: centring makes no difference (bias correction about 2e-5; size 0.0507 both ways). A t reference changes size by under 0.002 (0.0503 / 0.0495). HC3 inflation is not needed: the jackknife already sits at HC3 (0.0511 vs 0.0507). The binomial chance of at least 71/1000 rejections at a true size of 0.051 is 0.004; with hundreds of cells screened, one such cell (and its correlated Seq twin) is expected.
    - Other classes: only `InferenceCountPoisson` uses the max(model p, jackknife p) / CI-union guard. The KK conditional-Poisson OneLik classes use a related max(SE_model, SE_jackknife) rule (`.inflate_kk_onelik_standard_error_with_jackknife`), but only on KK matching designs (pair deletion units), so they never see these cells. Because seeds depend only on (response type, n, rep), every count class's `~1` Wald on FixedBernoulli n = 1000 reps 1-1000 should show the same replicate-set excess (the emulated quasi-Poisson and HC0/HC3 Walds give 0.071 there). Check QuasiPoisson / RobustPoisson in the campaign CSV, which was not on disk for this check.
    - Suggested close: let the confirmation stage (reps 10001+) decide these cells. Expect them to pass. Any accepted rows should cite v1.1.0-TODO-219 as screening-seed noise, not a defect. No change to the class or its documentation is needed for this item.

- [ ] TODO-179 (added 2026-11-09, owner; opened for accepted calibration rows): **`InferenceIncidRiskDiff`: Risk difference: Wald oversized at prob_T = 0.2, n = 50.**
  - Why: accepted rows wald ~. (size 0.095) and ~1 (size 0.09), n = 50 prob_T 0.2; unequal allocation prob_T = 0.2 (about 10 treated at n = 50), shrinking with n (the n = 200 cell passes); 2026-11-06 run. Documented in the class's roxygen ("Small samples") for now.
  - Investigate first: unpooled Wald SE with about 10 treated (known anti-conservative); zero-event arms.
  - Fix (candidates): Agresti-Caffo adjustment or Newcombe / Miettinen-Nurminen interval for small arms.
  - Done when: the cell passes the fast-tier gate at nominal and its accepted rows (reason starting `v1.1 TODO-179`) in `R/dev_tests/calibration/calibration_fast_tier_accepted.csv` are pruned; or, if it is an inherent property, the owner rules so and the rows stay with a reason saying why.
  - **Triage 2026-11-10:** `release_v1_0_7.md → TODO-10` checks this first; a bug found there moves the fix to v1.0.6, otherwise it stays here.
  - **Triage 2026-12-01 (agent, v1.0.7-TODO-10):** Wald `~.` prob_T 0.2: 0.095 -> 0.049 (SE ratio 0.96 -> 1.00); `~1`: 0.089 -> 0.048 (0.98 -> 1.01). Source: fast-tier run 43312471393 (2026-11-12, 1000 null reps per cell); sizes are given as n = 50 -> n = 200. SE ratio = RMS of (CI half-width / 1.96) over sd(estimate), using the class's own CI for that test. No fitting or SE bug: no boundary fits, no runaway estimates, no zero-width CIs, and >= 99.5% of fits are ok. The SE is a little small at n = 50 and right at n = 200, which is an honest small-sample property. Placement: stays in v1.1.0 (corrections work, v1.1.0-TODO-5).
  - Status 2026-12-02 (Claude, v1.1.0-TODO-5 step 1): not resolved or advanced. Step 1 (`expanded_estimate_report.md` TODO-2..5, `estimate_type`) concerns point-estimate bias corrections, changes no SE or test, and wrote no code (gated on [DECISION-v1.1.0-TODO-5a](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-5a)); no later corrections-track step targets Wald size.

- [ ] TODO-180 (added 2026-11-09, owner; opened for accepted calibration rows): **`InferenceIncidWald`: Incidence Wald: oversized at prob_T = 0.2, n = 50.**
  - Why: accepted rows wald ~. and ~1, n = 50 prob_T 0.2 (size 0.09, coverage 0.91); unequal allocation prob_T = 0.2 (about 10 treated at n = 50), shrinking with n (the n = 200 cell passes); 2026-11-06 run. Documented in the class's roxygen ("Small samples") for now.
  - Investigate first: same mechanism as TODO-179 (unpooled SE in a small arm).
  - Fix (candidates): adjusted Wald (Agresti-Caffo) or document.
  - Done when: the cell passes the fast-tier gate at nominal and its accepted rows (reason starting `v1.1 TODO-180`) in `R/dev_tests/calibration/calibration_fast_tier_accepted.csv` are pruned; or, if it is an inherent property, the owner rules so and the rows stay with a reason saying why.
  - **Triage 2026-11-10:** `release_v1_0_7.md → TODO-10` checks this first; a bug found there moves the fix to v1.0.6, otherwise it stays here.
  - **Triage 2026-12-01 (agent, v1.0.7-TODO-10):** Wald prob_T 0.2: 0.089 -> 0.048 under both formulas (the class ignores covariates, so its `~.` and `~1` rows are identical); SE ratio 0.98 -> 1.01. Source: fast-tier run 43312471393 (2026-11-12, 1000 null reps per cell); sizes are given as n = 50 -> n = 200. SE ratio = RMS of (CI half-width / 1.96) over sd(estimate), using the class's own CI for that test. No fitting or SE bug: no boundary fits, no runaway estimates, no zero-width CIs, and >= 99.5% of fits are ok. The SE is a little small at n = 50 and right at n = 200, which is an honest small-sample property. Placement: stays in v1.1.0 (corrections work, v1.1.0-TODO-5).
  - Status 2026-12-02 (Claude, v1.1.0-TODO-5 step 1): not resolved or advanced. Step 1 (`expanded_estimate_report.md` TODO-2..5, `estimate_type`) concerns point-estimate bias corrections, changes no SE or test, and wrote no code (gated on [DECISION-v1.1.0-TODO-5a](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-5a)); no later corrections-track step targets Wald size.

- [ ] TODO-181 (added 2026-11-09, owner; opened for accepted calibration rows): **`InferenceOrdinalCauchitRegr`: Ordinal cauchit: likelihood tests oversized at n = 50.**
  - Why: accepted rows gradient / LR / score ~. n = 50 prob_T 0.5 (size 0.09-0.095) and score ~. / ~1 n = 50 prob_T 0.2 (size 0.125 / 0.10); small-sample (n = 50 only) asymptotic anti-conservatism, shrinking with n (the n = 200 cell passes); unequal allocation prob_T = 0.2 (about 10 treated at n = 50), shrinking with n (the n = 200 cell passes); 2026-10-30 and 2026-11-06 runs. Documented in the class's roxygen ("Small samples") for now.
  - Investigate first: heavy-tailed link: information accuracy at small n; separation / extreme cutpoints.
  - Fix (candidates): bootstrap-calibrated p-values or document; compare with OrdinalPropOddsRegr.
  - Done when: the cell passes the fast-tier gate at nominal and its accepted rows (reason starting `v1.1 TODO-181`) in `R/dev_tests/calibration/calibration_fast_tier_accepted.csv` are pruned; or, if it is an inherent property, the owner rules so and the rows stay with a reason saying why.
  - **Triage 2026-11-10:** `release_v1_0_7.md → TODO-10` checks this first; a bug found there moves the fix to v1.0.6, otherwise it stays here.
  - **Triage 2026-12-01 (agent, v1.0.7-TODO-10):** gradient / LR / score `~.` at prob_T 0.5: 0.092 / 0.086 / 0.090 -> 0.060; score at prob_T 0.2: `~.` 0.121 -> 0.071 and `~1` 0.098 -> 0.057. Source: fast-tier run 43312471393 (2026-11-12, 1000 null reps per cell); sizes are given as n = 50 -> n = 200. SE ratio = RMS of (CI half-width / 1.96) over sd(estimate), using the class's own CI for that test. At prob_T 0.2, n = 50, 0.3% of fits run away (estimate more than 8 MAD from the median; sd(estimate) 215 against a robust sd of about 0.6) and yield is 98.1-98.7%. That share is far too small to explain a 5-7 point excess. The robust SE ratio is 0.77-0.81 for score, against 0.92-1.03 for gradient and LR. No bug found. Placement: small-sample, stays in v1.1.0.
  - Status 2026-12-02 (Claude, v1.1.0-TODO-5 step 1): not resolved or advanced. Step 1 (`expanded_estimate_report.md` TODO-2..5, `estimate_type`) concerns point-estimate bias corrections, changes no test, and wrote no code (gated on [DECISION-v1.1.0-TODO-5a](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-5a)). The corrections-track item that could reach these score / LR / gradient rows is v1.1.0-TODO-5 step 3 (Cordeiro-Ferrari score, Lemonte gradient and Bartlett LR corrections).
  - Decided 2026-12-11 (owner): the calibration study has two null-size exceptions for FixedGreedy@0.2, n = 50,
    `~.` on latent-Cauchy data. The accepted levels are 0.135 for LR and 0.14 for gradient. Track both rows here
    alongside the fast-tier exceptions. See [DECISION-v1.0.7-TODO-21](COMPLETED_DECISIONS.md#DECISION-v1.0.7-TODO-21).

- [ ] TODO-182 (added 2026-11-09, owner; opened for accepted calibration rows): **`InferenceOrdinalGCompMeanDiff`: Ordinal G-computation mean difference: Wald oversized at prob_T = 0.2, n = 50.**
  - Why: accepted rows wald ~. n = 50 prob_T 0.2 (size 0.085, coverage 0.915); unequal allocation prob_T = 0.2 (about 10 treated at n = 50), shrinking with n (the n = 200 cell passes); 2026-11-06 run. Documented in the class's roxygen ("Small samples") for now.
  - Investigate first: delta-method SE vs sd(estimate) in the 10-subject arm.
  - Fix (candidates): small-sample variance correction or bootstrap SE.
  - Done when: the cell passes the fast-tier gate at nominal and its accepted rows (reason starting `v1.1 TODO-182`) in `R/dev_tests/calibration/calibration_fast_tier_accepted.csv` are pruned; or, if it is an inherent property, the owner rules so and the rows stay with a reason saying why.
  - **Triage 2026-11-10:** `release_v1_0_7.md → TODO-10` checks this first; a bug found there moves the fix to v1.0.6, otherwise it stays here.
  - **Triage 2026-12-01 (agent, v1.0.7-TODO-10):** Wald `~.` prob_T 0.2: 0.085 -> 0.057; SE ratio 0.93 -> 1.00. Source: fast-tier run 43312471393 (2026-11-12, 1000 null reps per cell); sizes are given as n = 50 -> n = 200. SE ratio = RMS of (CI half-width / 1.96) over sd(estimate), using the class's own CI for that test. No fitting or SE bug: no boundary fits, no runaway estimates, no zero-width CIs, and >= 99.5% of fits are ok. The SE is a little small at n = 50 and right at n = 200, which is an honest small-sample property. Placement: stays in v1.1.0 (corrections work, v1.1.0-TODO-5).
  - Status 2026-12-02 (Claude, v1.1.0-TODO-5 step 1): not resolved or advanced. Step 1 (`expanded_estimate_report.md` TODO-2..5, `estimate_type`) concerns point-estimate bias corrections, changes no SE or test, and wrote no code (gated on [DECISION-v1.1.0-TODO-5a](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-5a)); no later corrections-track step targets Wald size.

- [ ] TODO-183 (added 2026-11-09, owner; opened for accepted calibration rows): **`InferenceSurvivalDepCensTransformRegr`: Dependent-censoring transform regression: score / LR oversized at n = 50.**
  - Why: accepted rows lik_ratio ~. and score ~. / ~1 n = 50 prob_T 0.5 (size 0.085-0.09), score ~. coverage 0.915 at prob_T 0.2; small-sample (n = 50 only) asymptotic anti-conservatism, shrinking with n (the n = 200 cell passes); unequal allocation prob_T = 0.2 (about 10 treated at n = 50), shrinking with n (the n = 200 cell passes); 2026-10-30 and 2026-11-06 runs. Documented in the class's roxygen ("Small samples") for now.
  - Investigate first: few events at n = 50; information accuracy of the copula / transform parameters.
  - Fix (candidates): bootstrap-calibrated p-values or document.
  - Done when: the cell passes the fast-tier gate at nominal and its accepted rows (reason starting `v1.1 TODO-183`) in `R/dev_tests/calibration/calibration_fast_tier_accepted.csv` are pruned; or, if it is an inherent property, the owner rules so and the rows stay with a reason saying why.
  - **Triage 2026-11-10:** `release_v1_0_7.md → TODO-10` checks this first; a bug found there moves the fix to v1.0.6, otherwise it stays here.
  - **Triage 2026-12-01 (agent, v1.0.7-TODO-10):** LR `~.` prob_T 0.5: 0.065 -> 0.061 (now near nominal at n = 50); score `~.` 0.086 / 0.084 (prob_T 0.5 / 0.2) -> 0.069 / 0.057; score `~1` 0.071 -> 0.068; SE ratio 0.88-0.91 -> 0.94-0.97. Source: fast-tier run 43312471393 (2026-11-12, 1000 null reps per cell); sizes are given as n = 50 -> n = 200. SE ratio = RMS of (CI half-width / 1.96) over sd(estimate), using the class's own CI for that test. No fitting or SE bug: no boundary fits, no runaway estimates, no zero-width CIs, and >= 99.5% of fits are ok. The SE is a little small at n = 50 and right at n = 200, which is an honest small-sample property. Placement: stays in v1.1.0 (corrections work, v1.1.0-TODO-5). Separate observation, logged in v1.0.7-TODO-216: on one n = 200 dataset, this class's `compute_param_bootstrap_estimate()` is 0.48 against an estimate of 0.64, about 0.9 SE; not yet checked.
  - Status 2026-12-02 (Claude, v1.1.0-TODO-5 step 1): not resolved or advanced. Step 1 (`expanded_estimate_report.md` TODO-2..5, `estimate_type`) concerns point-estimate bias corrections, changes no test, and wrote no code (gated on [DECISION-v1.1.0-TODO-5a](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-5a)). The corrections-track item that could reach these score / LR / gradient rows is v1.1.0-TODO-5 step 3 (Cordeiro-Ferrari score, Lemonte gradient and Bartlett LR corrections).

- [ ] TODO-184 (added 2026-11-09, owner; opened for accepted calibration rows): **`InferenceSurvivalGLMMWeibullFrailtyLoggammaOneLik`: Weibull frailty (log-gamma) OneLik: Wald oversized at n = 50.**
  - Why: accepted rows wald ~. and ~1 n = 50 prob_T 0.5 (size 0.09, coverage 0.91); small-sample (n = 50 only) asymptotic anti-conservatism, shrinking with n (the n = 200 cell passes); 2026-10-30 run. The score excess at moderate n is TODO-166. Documented in the class's roxygen ("Small samples") for now.
  - Investigate first: frailty variance collapsing to the boundary at n = 50; SE vs sd(estimate).
  - Fix (candidates): boundary-aware SE or bootstrap SE; may share TODO-166's bootstrap.
  - Rows repointed 2026-11-12: the 6 score rows (`~.` n = 50; `~1` n = 50 / 200) that cited a bare `TODO-179` now cite this TODO. An earlier session's 2026-11-07 investigation called `~.` n = 50 small-sample and `~1` honest harness misspecification (BinaryMatch pairs on covariates `~1` omits); the `~1` part needed an owner ruling. The `~.` n = 50 rows remain open here.
  - Decided 2026-11-12 (owner): the 4 `~1` rows are inherent misspecification and stay; see [DECISION-v1.1.0-TODO-184](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-184).
  - Done when: the cell passes the fast-tier gate at nominal and its accepted rows (reason starting `v1.1 TODO-184`) in `R/dev_tests/calibration/calibration_fast_tier_accepted.csv` are pruned; or, if it is an inherent property, the owner rules so and the rows stay with a reason saying why.
  - **Triage 2026-11-10:** `release_v1_0_7.md → TODO-10` checks this first; a bug found there moves the fix to v1.0.6, otherwise it stays here.
  - **Triage 2026-12-01 (agent, v1.0.7-TODO-10):** Wald `~.` 0.086 -> 0.065 (SE ratio 0.92 -> 0.94); score `~.` 0.108 -> 0.070 (0.86 -> 0.92). The `~1` rows were ruled inherent (DECISION-v1.1.0-TODO-184). Source: fast-tier run 43312471393 (2026-11-12, 1000 null reps per cell); sizes are given as n = 50 -> n = 200. SE ratio = RMS of (CI half-width / 1.96) over sd(estimate), using the class's own CI for that test. No boundary or zero-variance fits show up. The score shortfall at n = 200 matches v1.1.0-TODO-166's null-fit frailty-variance mechanism. Placement: stays in v1.1.0.
  - Status 2026-12-02 (Claude, v1.1.0-TODO-5 step 1): not resolved or advanced. Step 1 (`expanded_estimate_report.md` TODO-2..5, `estimate_type`) concerns point-estimate bias corrections, changes no SE or test, and wrote no code (gated on [DECISION-v1.1.0-TODO-5a](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-5a)); no later corrections-track step targets Wald size.

- [ ] TODO-185 (added 2026-11-09, owner; opened for accepted calibration rows): **`InferenceSurvivalGLMMWeibullFrailtyNormalOneLik`: Weibull frailty (normal) OneLik: score oversized at n = 50.**
  - Why: accepted rows score ~. and ~1 n = 50 prob_T 0.5 (size 0.085-0.09); small-sample (n = 50 only) asymptotic anti-conservatism, shrinking with n (the n = 200 cell passes); 2026-10-30 run. Documented in the class's roxygen ("Small samples") for now.
  - Investigate first: check whether TODO-166's mechanism (null fit lowers the frailty variance, shrinking the null information) applies.
  - Fix (candidates): bootstrap-calibrated score p-value (as TODO-166).
  - Done when: the cell passes the fast-tier gate at nominal and its accepted rows (reason starting `v1.1 TODO-185`) in `R/dev_tests/calibration/calibration_fast_tier_accepted.csv` are pruned; or, if it is an inherent property, the owner rules so and the rows stay with a reason saying why.
  - **Triage 2026-11-10:** `release_v1_0_7.md → TODO-10` checks this first; a bug found there moves the fix to v1.0.6, otherwise it stays here.
  - **Triage 2026-12-01 (agent, v1.0.7-TODO-10):** score `~.` 0.090 -> 0.066 (SE ratio 0.88 -> 0.94); `~1` 0.084 -> 0.074. Source: fast-tier run 43312471393 (2026-11-12, 1000 null reps per cell); sizes are given as n = 50 -> n = 200. SE ratio = RMS of (CI half-width / 1.96) over sd(estimate), using the class's own CI for that test. No bug; the same pattern as the log-gamma class (v1.1.0-TODO-166 mechanism likely). Placement: stays in v1.1.0.
  - Status 2026-12-02 (Claude, v1.1.0-TODO-5 step 1): not resolved or advanced. Step 1 (`expanded_estimate_report.md` TODO-2..5, `estimate_type`) concerns point-estimate bias corrections, changes no test, and wrote no code (gated on [DECISION-v1.1.0-TODO-5a](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-5a)). The corrections-track item that could reach these score / LR / gradient rows is v1.1.0-TODO-5 step 3 (Cordeiro-Ferrari score, Lemonte gradient and Bartlett LR corrections).

- [ ] TODO-186 (added 2026-11-09, owner; opened for accepted calibration rows): **`InferenceSurvivalKKWeibullMarginal`: KK Weibull marginal: Wald oversized at n = 50.**
  - Why: accepted rows wald ~. n = 50 prob_T 0.5 (size 0.085, coverage 0.915); small-sample (n = 50 only) asymptotic anti-conservatism, shrinking with n (the n = 200 cell passes); 2026-10-30 run. Documented in the class's roxygen ("Small samples") for now.
  - Investigate first: SE vs sd(estimate); robust variance with few pairs.
  - Fix (candidates): small-sample sandwich correction or document.
  - Done when: the cell passes the fast-tier gate at nominal and its accepted rows (reason starting `v1.1 TODO-186`) in `R/dev_tests/calibration/calibration_fast_tier_accepted.csv` are pruned; or, if it is an inherent property, the owner rules so and the rows stay with a reason saying why.
  - **Triage 2026-11-10:** `release_v1_0_7.md → TODO-10` checks this first; a bug found there moves the fix to v1.0.6, otherwise it stays here.
  - **Triage 2026-12-01 (agent, v1.0.7-TODO-10):** Wald `~.` 0.085 -> 0.069; SE ratio 0.94 -> 0.96. Source: fast-tier run 43312471393 (2026-11-12, 1000 null reps per cell); sizes are given as n = 50 -> n = 200. SE ratio = RMS of (CI half-width / 1.96) over sd(estimate), using the class's own CI for that test. No fitting or SE bug: no boundary fits, no runaway estimates, no zero-width CIs, and >= 99.5% of fits are ok. The SE is a little small at n = 50 and right at n = 200, which is an honest small-sample property. Placement: stays in v1.1.0 (corrections work, v1.1.0-TODO-5).
  - Status 2026-12-02 (Claude, v1.1.0-TODO-5 step 1): not resolved or advanced. Step 1 (`expanded_estimate_report.md` TODO-2..5, `estimate_type`) concerns point-estimate bias corrections, changes no SE or test, and wrote no code (gated on [DECISION-v1.1.0-TODO-5a](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-5a)); no later corrections-track step targets Wald size.

- [ ] TODO-187 (added 2026-11-09, owner; opened for accepted calibration rows): **`InferenceSurvivalLogRank`: Log-rank Wald (HR) CI: oversized at prob_T = 0.2, n = 50.**
  - Why: accepted rows wald ~. and ~1 n = 50 prob_T 0.2 (size 0.095, coverage 0.905); unequal allocation prob_T = 0.2 (about 10 treated at n = 50), shrinking with n (the n = 200 cell passes); 2026-11-06 run. Documented in the class's roxygen ("Small samples") for now.
  - Investigate first: which variance the HR Wald uses (O-E / V vs Cox); log-rank test p-value itself vs the Wald CI.
  - Fix (candidates): use the log-rank score variance for the CI, or document.
  - Done when: the cell passes the fast-tier gate at nominal and its accepted rows (reason starting `v1.1 TODO-187`) in `R/dev_tests/calibration/calibration_fast_tier_accepted.csv` are pruned; or, if it is an inherent property, the owner rules so and the rows stay with a reason saying why.
  - **Triage 2026-11-10:** `release_v1_0_7.md → TODO-10` checks this first; a bug found there moves the fix to v1.0.6, otherwise it stays here.
  - **Triage 2026-12-01 (agent, v1.0.7-TODO-10):** Wald prob_T 0.2: 0.092 -> 0.059 under both formulas. SE ratio 0.97 -> 1.00, but only 0.84 -> 0.96 measured robustly: the log-HR estimate is heavy-tailed with about 10 treated. Source: fast-tier run 43312471393 (2026-11-12, 1000 null reps per cell); sizes are given as n = 50 -> n = 200. SE ratio = RMS of (CI half-width / 1.96) over sd(estimate), using the class's own CI for that test. No fitting or SE bug: no boundary fits, no runaway estimates, no zero-width CIs, and >= 99.5% of fits are ok. The SE is a little small at n = 50 and right at n = 200, which is an honest small-sample property. Placement: stays in v1.1.0 (corrections work, v1.1.0-TODO-5).
  - Status 2026-12-02 (Claude, v1.1.0-TODO-5 step 1): not resolved or advanced. Step 1 (`expanded_estimate_report.md` TODO-2..5, `estimate_type`) concerns point-estimate bias corrections, changes no SE or test, and wrote no code (gated on [DECISION-v1.1.0-TODO-5a](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-5a)); no later corrections-track step targets Wald size.

- [ ] TODO-188 (added 2026-11-09, owner; opened for accepted calibration rows): **`InferenceSurvivalWeibullRegr`: Weibull regression: score oversized at n = 50.**
  - Why: accepted rows score ~1 n = 50 prob_T 0.5 (size 0.095) and score ~. / ~1 n = 50 prob_T 0.2 (size 0.095 / 0.11); small-sample (n = 50 only) asymptotic anti-conservatism, shrinking with n (the n = 200 cell passes); unequal allocation prob_T = 0.2 (about 10 treated at n = 50), shrinking with n (the n = 200 cell passes); 2026-10-30 and 2026-11-06 runs. Documented in the class's roxygen ("Small samples") for now.
  - Investigate first: expected vs observed information at the null fit with few events.
  - Fix (candidates): observed-information score or bootstrap calibration.
  - Done when: the cell passes the fast-tier gate at nominal and its accepted rows (reason starting `v1.1 TODO-188`) in `R/dev_tests/calibration/calibration_fast_tier_accepted.csv` are pruned; or, if it is an inherent property, the owner rules so and the rows stay with a reason saying why.
  - **Triage 2026-11-10:** `release_v1_0_7.md → TODO-10` checks this first; a bug found there moves the fix to v1.0.6, otherwise it stays here.
  - **Triage 2026-12-01 (agent, v1.0.7-TODO-10):** score prob_T 0.2: `~.` 0.095 -> 0.053 and `~1` 0.104 -> 0.066; prob_T 0.5 `~1`: 0.094 -> 0.080; SE ratio 0.83-0.87 -> 0.90-0.98. Source: fast-tier run 43312471393 (2026-11-12, 1000 null reps per cell); sizes are given as n = 50 -> n = 200. SE ratio = RMS of (CI half-width / 1.96) over sd(estimate), using the class's own CI for that test. No fitting or SE bug: no boundary fits, no runaway estimates, no zero-width CIs, and >= 99.5% of fits are ok. The SE is a little small at n = 50 and right at n = 200, which is an honest small-sample property. Placement: stays in v1.1.0 (corrections work, v1.1.0-TODO-5).
  - Status 2026-12-02 (Claude, v1.1.0-TODO-5 step 1): not resolved or advanced. Step 1 (`expanded_estimate_report.md` TODO-2..5, `estimate_type`) concerns point-estimate bias corrections, changes no test, and wrote no code (gated on [DECISION-v1.1.0-TODO-5a](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-5a)). The corrections-track item that could reach these score / LR / gradient rows is v1.1.0-TODO-5 step 3 (Cordeiro-Ferrari score, Lemonte gradient and Bartlett LR corrections).

- [ ] TODO-189 (added 2026-11-09, owner; follow-up of v1.0.5 TODO-179): **Boundary MLEs of the constrained binomial classes: what is left after Wald became NA for `InferenceIncidLogBinomial`.**
  - Done in v1.0.5 TODO-179 (2026-11-09, the "make Wald NA at the boundary (with LR suggested)" idea): `InferenceIncidLogBinomial` returns NA for the Wald p-value and CI when the full-data MLE has a linear predictor within 1e-8 + 1e-6 of 0, with warning class `edi_wald_mle_boundary_unavailable` and `procedure_failure_reason[["wald"]]`; `fit_null` got a strictly feasible last-resort start, so the LR interval at those fits no longer falls back to Wald (526 -> 75 of 1000 at n = 50). Study cell (Bernoulli, `~.`, p = 5, 1000 null reps): Wald NA in 68% (n = 50) / 66% (n = 200) of reps; Wald size over the rest 0.041 / 0.047, coverage 0.959 / 0.953.
  - (a) LR is still oversized at boundary MLEs: size 0.085 (n = 50) / 0.078 (n = 200) in boundary reps vs 0.048 / 0.044 interior; LR coverage 0.924 / 0.934. Candidates: parametric-bootstrap-calibrated LR (`compute_lik_ratio_bootstrap_*`, already supported) as the recommended boundary procedure, or a chi-bar-squared reference.
  - (b) 75 of 1000 LR CIs at n = 50 (7 at n = 200) still fall back to Wald: one null refit at a single delta fails (non-converged) while neighbouring deltas succeed. Overlaps TODO-165 (kernel boundary convergence). Either fix the kernel or let the root search step past one failed refit; and decide whether a Wald fallback under the LR label should itself be NA at a boundary MLE.
  - (c) `InferenceIncidBinomialIdentityRiskDiff` (identity link, bounds at mu = 0 and 1, same TODO-128 warning and `edi_binomial_bound_kkt_core()`) was NOT changed: its Wald path is the generic `StandardModelCache` one, and the identity-link boundary needs its own decision (two-sided bounds; `~1` boundary is a 0% or 100% arm, where the SE is already 0). Measure its boundary share and Wald size in the study cell first. `InferenceIncidRiskDiff` (unpooled Wald, v1.1 TODO-179) does not have this boundary.
  - Done when: (a)-(c) are each fixed or ruled honest by the owner, and the LogBinomial / BinomialIdentity accepted calibration rows say which.
  - **Split 2026-11-10 (owner approval of the v1.0.6 triage):** parts (b) and (c) moved to `release_v1_0_7.md → TODO-7`; part (a) is triaged in `release_v1_0_7.md → TODO-10`. This TODO keeps (a) only.
  - **Triage 2026-12-01 (agent, v1.0.7-TODO-10):** part (a) reproduced, no bug found. Same fast-tier run (2026-11-12), `~.`, a NA Wald marking a boundary MLE: LR size at boundary fits is 0.081 / 0.099 (n = 50, prob_T 0.2 / 0.5) and 0.078 / 0.084 (n = 200), against 0.044 / 0.040 and 0.030 / 0.051 at interior fits (boundary share 31-37%). A boundary-aware reference distribution is a method change. Placement: stays in v1.1.0.
  - Status 2026-12-15 (agent, v1.0.7-TODO-23 triage of campaign 2026-12-14-b0c41456): (a) also holds on correctly specified
    log-link data. FixedBlocking@0.5, n = 50, `~.`, 400 reps: 60% of full MLEs are on the boundary. LR / gradient
    rejected 0.123 / 0.128 at boundary fits and 0.025 / 0.031 at interior ones, 0.083 / 0.088 overall. An nloptr
    reference LR gives the same figures, so the fits are right and the chi-squared reference is not. Pooled campaign
    size: 0.075 at n = 50, 0.062 at n = 200, 0.055 at n = 1000. Details in v1.0.7-TODO-23.

- [ ] ~~TODO-190~~ **→ moved 2026-11-10 to `release_v1_0_7.md → TODO-8`** (owner approval of the v1.0.6 triage): `fast_clogit_plus_glmm_cpp()` false `converged = TRUE`.

- [ ] TODO-191 (added 2026-11-10, owner; rewritten the same day; started from v1.0.5 TODO-1 / `finished_features/v1_0_5/reusable_bootstrap.md` TODO-3): **Cache the column-dropping fallback of `fit_with_hardened_qr_column_dropping()` across resampling draws; first acceptance case: the ZOIB jackknife's "low hundreds of ms" for 50 folds.**
  - The cost. `fit_with_hardened_qr_column_dropping()` (`inference_all_abstract.R` ~L1344, called from 37 files: OLS, robust regression, NegBin, Poisson family, logit/probit/log-binomial/identity/risk-diff/modified Poisson, every ordinal regression, beta, fractional logit, ZOIB, the survival regressions and KK GEE/GLMM/CLMM/cond-logit/survival classes) picks a full-rank column set by pivoted QR, fits, and if `fit_ok` fails drops the least important column (reverse pivot order) and refits, until a fit passes. Every failed attempt is a full model fit, repeated from scratch on every draw that needs it. The existing rank certificate only skips the QR; it does not skip failed fits.
  - Example. ZOIB jackknife on the diagnosed fixture (proportion, n = 50, `edi_tuning_default_seed(cls, 50L)`): 5.84 s reusable vs 7.85 s legacy (earlier 11.05 vs 6.62 s). In 8 of 50 folds the direct fit gives a non-finite treatment coefficient and the fallback runs 3 full fits (two non-finite p = 4, one finite p = 3); see `reusable_bootstrap.md` TODO-3, "Exact-seed fallback observer, 2026-10-21".
  - Not in scope. The rank-only routes do one QR per draw and no refits: `reduce_design_matrix_preserving_treatment*()` (already has `reduced_design_keep_cache`), the class-specific reducers on `qr_reduce_preserve_cols_cpp` (KK quantile, KK cond Poisson, quantile regression, Cox PH) and `drop_linearly_dependent_cols()`. Side check while here: `try_cached_reduced_design_keep()` accepts the previous keep set whenever it is full rank, without checking that a fresh QR would keep more columns; harmless while the generic worker resets the cache per draw (`inference_all_abstract_non_param_boot.R` ~L1751), wrong if that cache is ever kept across draws.
  - Step 1, measure first. Count, per class and per resampling operation (non-parametric / Bayesian bootstrap, jackknife, randomization refits, parametric LR bootstrap refits), how often the drop loop goes past its first attempt and how many failed fits it costs, on the tuning fixtures and on a few real datasets from the catalog. For randomization and parametric LR bootstrap refits, count under both today's full-fit warm start and the v1.1.0-TODO-270 start: many `fit_ok` failures there may come from the off-center start rather than rank, and would go away without this cache. If it is rare outside degenerate fixtures, report the counts to the owner before building steps 2-3 and the API.
  - Parametric LR bootstrap (added 2026-11-24, owner request). It suits this cache well: only y changes between draws, while X and w stay fixed (`inference_all_abstract_param_boot.R` ~L1016 already keeps the design caches for that reason), so the QR and the drop search order are identical on every draw, and they are also identical at every delta of a CI inversion. A worker's cache can therefore cover the whole inversion, not one delta, still under the draw-order rule. Check first which of the 41 classes that define `get_likelihood_test_spec()` reach the drop loop inside the spec's full and null refits (22 of those files call `fit_with_hardened_qr_column_dropping()`, not necessarily from the spec). When the treatment coefficient is non-finite because the simulated data are separated, dropping a covariate cannot fix it: those attempts count as proven to fail for step 2.
  - Shared with v1.1.0-TODO-270: when the loop drops columns, the warm-start vector must be cut down to the kept columns (the treatment column is never dropped, so its start value keeps its place). With a cached column set the cut is the same on every draw.
  - Step 2, exact version. Store per worker and call site (one entry per design matrix) the number of columns the last draw's loop dropped. On a draw that needs the loop, the search order is fixed, so results may change only if attempts are skipped that would have passed: skip only the QR/closure setup, or skip attempts that are proven to fail, and keep every result bit-identical. Results must not depend on draw order (serial vs parallel, v1.0.5 TODO-95 rule). The cache dies with the worker.
  - Step 3, approximate version (owner request 2026-11-10): on a draw that needs the loop, start at the cached column set and accept it if `fit_ok` passes, so a draw can end with fewer columns than a fresh search would keep. It changes results on those draws and makes them depend on draw order, so it is opt-in only and never a default.
  - User API (owner request 2026-11-10): one setting with three modes, for every class and resampling operation on this path:
    - `"scratch"`: the column search runs from scratch on every draw (today's behavior).
    - `"exact"`: step 2; results identical to `"scratch"`.
    - `"approximate"`: step 3.
    - Shape it like the existing dispatch policies (`set_warm_start_dispatch_policy()` and siblings in `globals.R`): `set_column_selection_cache_policy()` / `get_column_selection_cache_policy()` with a global default, `inference_class_overrides`, and `reset = TRUE`. Draft names; settle them before the code lands.
    - Default: `"scratch"` until step 2 passes the parity gate; then `"exact"`. `"approximate"` is never the default, and the tuner (`tune_EDI_for_this_machine()`) must not select it (it changes results).
    - Record the mode in effect in each resampling result's provenance, so a result can say which mode produced it.
    - Document it (what each mode does, that `"approximate"` can change estimates and depends on draw order) in the roxygen of the resampling methods users call (bootstrap, Bayesian bootstrap, jackknife, randomization), not only on the setter. NEWS entry.
    - Tests: `"scratch"` and `"exact"` give bit-identical results on the golden fixtures; `"approximate"` gives the same results as `"scratch"` when no draw needs the loop; per-class override and reset behave like the other policies; serial and parallel give identical results under `"scratch"` and `"exact"`.
  - Done when: step 1's counts are recorded; the three-mode API ships with its docs and tests; if step 2 is built, all golden/parity tests pass unchanged (including `test-zoib-jackknife-reusable-worker-migration-golden.R`), the ZOIB 50-fold jackknife on that fixture runs in low hundreds of ms on a quiet host (or the shortfall is recorded with a reason), and `tune_EDI_for_this_machine()` still completes the ZOIB jackknife axis.

- [ ] TODO-270 (added 2026-11-24, agent, owner request; follows v1.0.6-TODO-25 and v1.0.6-TODO-6): **Randomization replicates and parametric LR bootstrap refits (p-value and CI inversion): warm-start from the null-model fit with the treatment coefficient at its hypothesized value (0 for the p-value), instead of from the full-data fit.**
  - Today. Every redraw starts from the worker's `base_fit_warm_start`, the full-data fit (beta-hat, tau-hat); it is reset per draw in `inference_all_abstract_rand.R` ~L1436. Chaining between redraws is banned (owner 2026-11-19, v1.0.6-TODO-25). Some classes already start each redraw from the redraw's own data instead (KK CLMM; see v1.1.0-TODO-266).
  - Proposal. Use one fixed start for every redraw: (beta_null, 0). beta_null is the fit of y on X without w (the restricted MLE under H0: tau = 0, plus ancillaries such as dispersion, cutpoints and frailty variance). Every treatment-related parameter starts at 0: both the count and zero parts in hurdle / zero-inflated models, and any w interactions. It is one start for all redraws and independent of the core count, so it keeps the TODO-61 reproducibility guarantee.
  - Why. Under the sharp null the permuted w is unrelated to y, so a redraw's treatment estimate centers on 0, not on tau-hat; with a large real effect, the tau-hat start is far from every redraw's optimum. Because w is randomized it is close to orthogonal to X, so the redraw's covariate coefficients land near beta_null. Take beta from the null fit, not beta-hat from the full fit with tau set to 0: under non-collapsibility (logit, Cox, ...), beta-hat is adjusted for a real effect that the permuted w does not have. It may also avoid the v1.0.6-TODO-6 trap: the ZIP full-data start sat on a treatment-driven ridge (zero-part intercept -23.8, treatment +23.8), which zeroing the treatment coefficients removes. The null fit can still sit on a ridge of its own (zero-part intercept going toward -infinity), so this is not a convergence fix for nonconcave likelihoods (`multistart_nonconcave_likelihoods.md`).
  - Generalize to the randomization CI (owner 2026-11-24). Each inversion step tests H0: delta = delta0, and delta0 converts arithmetically to a value of the treatment coefficient, beta_w0 = g(delta0) (identity on the coefficient's own scale, e.g. log-odds or log-rate; log for a ratio estimand; class-specific otherwise). Start every redraw of that step at (beta_null, g(delta0)), so delta0 = 0 gives beta_w = 0 and the p-value test is the special case. The start is fixed per delta0 and shared by all its redraws, so results stay independent of draw order and core count. Covariate start: the delta0 = 0 null fit, or the restricted fit with beta_w held at g(delta0) (offset) if step 1 shows it pays for its extra fit per inversion step. Where the adjusted response depends on w, check that this start is still close to each redraw's optimum. Classes whose estimand has no closed-form map to beta_w (e.g. marginal effects by g-computation) keep today's start; list them in step 1.
  - Third case: the parametric LR bootstrap test and its CI inversion (added 2026-11-24, owner request). At each delta it simulates B datasets from the null fit at delta, then refits the unrestricted and null models on each. The unrestricted refit starts from the observed full fit (`inference_all_abstract_param_boot.R` ~L1019, set from `private$fit_warm_start` at ~L1070), but the simulated data come from the null, so the unrestricted estimates center on g(delta), not tau-hat: the same mismatch as the randomization redraws. Start it from the null fit at delta that the worker already holds (`worker_eval$null_fit`, ~L1068): (beta_null(delta), g(delta)), at no extra fitting cost. Also check how each replicate's null refit is started, since the null warm cache is cleared per draw (~L1014). The non-parametric and Bayesian bootstraps and the parametric bootstrap of the estimate are out of scope: their replicates center on the full-data fit, so it is the right start there.
  - Shared with v1.1.0-TODO-191: when `fit_with_hardened_qr_column_dropping()` drops columns, this start must be cut down to the kept columns (the treatment column is never dropped, so g(delta) keeps its place). A better start may also make the drop loop run less often, which is why TODO-191's step 1 counts under both starts.
  - Reuse. The null fit may already exist through the `null_fit_warm_start_enabled` path (`inference_all_abstract.R` ~L802, ~L1011); check before adding a new fit.
  - Step 1, measure first. Compare (beta_null, 0), today's full-fit start and fresh cold fits on: the v1.0.6-TODO-6 ZIP repro (set.seed(3), n = 80, DesignFixedBernoulli, ~x1+x2, set_seed(11), 30 permutations), a logit with a large effect (non-collapsibility case), Poisson / NegBin, a hurdle model and one ordinal model. Record the per-redraw agreement with fresh fits (D2 numerical-equivalence rule), iteration counts, the share of redraws needing a retry, and wall time at n = 200 and 1000. Run one randomization CI inversion per fixture too, comparing the (beta_null, g(delta0)) start with today's on every inversion step, and list the classes with no closed-form g. Do the same for the parametric LR bootstrap test and its CI inversion on the fixtures whose class supports it (start (beta_null(delta), g(delta)) vs today's), recording how often the column-drop loop runs under each start (shared with v1.1.0-TODO-191 step 1). Report to the owner before changing any default.
  - Step 2. If step 1 favors it, make it the base start for randomization redraws and parametric LR bootstrap unrestricted refits (an opt-in first if results change beyond D2 tolerance; release rule for default changes otherwise). Classes whose redraws already start from their own data keep that unless step 1 shows the new start is better for them.
  - 2026-11-26 (owner request), two additions:
    - Evidence for step 1, from the v1.0.7-TODO-105 agent (ZINB randomization test, current tree, calibration
      campaign 2026-11-15-e36c7710's generator, FixedBernoulli prob_T 0.5, n = 50, `~.`, 30 datasets, 15,060 redraw
      fits; scripts and results in `/tmp/claude-1000/zinb105/`): with every redraw warm-started from the observed
      full fit, 12% of redraw fits stop at a converged interior local maximum (gradient about 1e-7, zero-part
      coefficients about 1) that `fast_zinb_cpp_guarded()` does not flag, while the MLE lies on a zero-part
      separation ridge up to 13.6 negative log-likelihood units lower (pscl and a plain cold start both reach it).
      Adding one cold-start candidate cut the misses from 64 to 30 of 502 draws on one dataset; there are several
      such ridges, so reaching the MLE every time is not a realistic target. The effect on size was not measured.
      At n = 1000 `~1` the same tree has no missed MLEs and nominal size on four designs, so the problem is
      small-n and nonconcave-specific. Add this fixture (ZINB, n = 50, `~.`) to step 1.
    - A second reason for the shared start: exactness. A randomization test is exact when the statistic is one
      fixed function of the data and the assignment, applied the same way to the observed assignment and to every
      redraw. Warm-starting the redraws from the observed fit breaks that symmetry: a redraw's statistic then depends
      on the observed assignment through its start, which matters whenever different starts can end at different
      local maxima (the nonconcave classes, `likelihood_concave = FALSE`). Fitting the observed data and every
      redraw from the same start, (beta_null, 0) for the p-value and (beta_null, g(delta0)) for each CI step,
      restores exactness by construction, whether or not each fit reaches the global maximum. So for the
      nonconcave classes, step 2 should apply the same start to the observed fit too, not only to the redraws (or
      use a fixed multistart rule, such as cold plus null-fit start keeping the best, for all of them). For
      concave classes the start only affects speed.
  - Done when: step 1's table is recorded here; if adopted, redraws match fresh fits within D2 on the step 1 fixtures, results are identical across `set_num_cores()` values, and NEWS names the change.

- [ ] TODO-271 (added 2026-11-25, agent, owner request): **Type I error on real outcomes by re-randomization: a real-data null wave, run first in every monthly calibration campaign.**
  - What it adds. The calibration study simulates outcomes, and `comprehensive_tests.R` puts simulated effects on real covariate matrices; neither tests a procedure on *real outcome distributions* (their skew, ties, excess zeros, censoring patterns, heavy tails, cluster structure) with a known truth. Re-randomization gives one: keep a real trial's covariates X and outcome y, discard its assignment, and draw a fresh w from a design D, independently of (X, y). The treatment then has no effect on any unit (the sharp null holds exactly), so every test of tau = 0 should reject at its nominal rate. For model-based tests the pseudo-true treatment coefficient is also 0 (w is independent of (X, y), so with an intercept the score for w is 0 at tau = 0), so the wave measures each procedure's size under the real y | X it would meet in practice, misspecification included.
  - The redraw design need not be the trial's own. Because w is ours, the null holds for any D; a trial whose catalog row says "Unknown ... assumed BCRD" is as usable as one with a documented design. Use the documented design where the catalog has one (e.g. `cgd`: blocking on `center`) and DesignFixedBernoulli / DesignFixedBCRD otherwise, and add the sequential designs by replaying subjects one at a time, in enrollment order where the data record it and a seeded random order otherwise (as in the README's "Sequential experimental data example → Real data").
  - Data. Start with the CRAN-hosted rows of `metadata/experimental_datasets.csv` whose Redistribution is `yes` (no Dataverse credentials or ICPSR terms in CI; the data are installed from CRAN at the pinned versions, never committed or uploaded as artifacts; only per-test results are published). One unit per (dataset, outcome, response type, design, inference class), using the catalog's outcome columns and types. Rows are taken as-is (complete cases on the analysis columns, the catalog's missingness sidecars say how many are lost); outcomes or datasets too large for a ~25-minute shard are subsampled without replacement to n = 50, 200 and 1000, matching the simulated grid, and the subsample is redrawn per replicate so the result is about the population of rows, not one subsample.
  - Placement (owner 2026-11-25: "maybe add it as the first wave in monthly calibration"). Plan these units ahead of the simulated null units in `plan_calibration_study.R` (a new effect level, e.g. `real_null`, ordered before `null`), so a campaign's first waves are the real-data null and its results publish before the long simulated sweep. They use the same shard packing, time box, dead-shard halving (v1.0.6-TODO-227), ledger and published README/figures; the gate compares each cell's rejection rate with the nominal level by the same binomial rule as the simulated null cells, and `calibration_study_accepted.csv` rows for real-data cells cite their own TODO like any other accepted row.
  - Sanity check built in: every randomization test redrawn from the same design D as the wave's w is exact by construction, so its cells must sit inside the binomial band; one outside it is a harness bug, not a finding.
  - Step 1, measure first. On 5-10 catalog datasets covering all six response types (suggested: `cgd` survival, `lalonde.exp` continuous, `strep_tb` ordinal, `indo_rct` incidence, `polyps` count, `Sleuth2::case1301` proportion; 223 catalog rows are CRAN-hosted with Redistribution `yes`), run 200 null redraws per (outcome, class) locally at the datasets' own n, and record: rejection rates at 0.05 per procedure, how they compare with the simulated null cells at the nearest n, the share of fits that fail or are non-estimable, and seconds per replicate (for `calibration_study_costs.csv`). Report to the owner before changing the planner: which datasets and outcomes to include, whether to subsample, how many replicates per unit (the simulated null uses --null-reps), and the added campaign cost in shards.
  - Step 2. If step 1 is approved: a dataset loader for the calibration scripts (from the installed CRAN packages, keyed by the catalog row), the `real_null` effect in the planner, runner, analysis and README renderer, and roster rules for which classes apply to each outcome's response type.
  - Done when: a campaign's first waves run the real-data null units and publish their size table and figure; the randomization-test cells pass the exactness check; any real-data cell outside the band has an open TODO or an accepted row citing one; and `R/dev_tests/calibration/` documents the wave.
  - **Status 2026-12-01 (agent): step 1 measured, report below; step 2 not started (it needs the owner's go-ahead per step 1).**
    - **Setup.** Scratch script `real_null.R` in the session scratchpad (not committed). It uses the existing loader `R/dev_tests/real_data_catalog.R` (`rdc_resolve`, `rdc_outcome_subset`, `rdc_new_design(w = NULL)` to redraw w) and `cal_run_tasks()`, on the installed EDI 1.0.5 with 3 cores.
      - Data: six catalog datasets at their own n, one outcome each, every class applicable to the redraw design. `Sleuth2::case1301` was skipped (its treatment cell names two columns), so `PowderyMildew` stands in for proportion.
      - Runs: 200 redraws per unit. Wald / score / LR / gradient for every class (56,800 rows, 52 min); `rand` for the AllSimple MeanDiff / Wilcox and LogRank classes (7,600 rows, 4 min).
      - Seconds per redraw (all classes, one core): cgd 14.8, strep_tb 15.5, indo_rct 10.8, polyps 3.0, lalonde 1.5, PowderyMildew 1.4.
    - **Units:**

      | Dataset | Response type | n | Design | Classes |
      |---|---|---|---|---|
      | `cgd` | survival | 128 | blocking on `center` | 9 |
      | `lalonde.exp` | continuous `re78` | 445 | Bernoulli 0.42 | 7 |
      | `strep_tb` | ordinal | 107 | Bernoulli | 14 |
      | `indo_rct` | incidence | 602 | Bernoulli | 14 |
      | `polyps` | count `number3m` | 22 | Bernoulli | 11 |
      | `PowderyMildew` | proportion | 60 | Bernoulli | 8 |

    - **Results.** 284 (class, procedure, formula) cells. Median size is 0.04-0.055 on four datasets. 33 cells are above 0.10, almost all on `polyps` (n = 22, very overdispersed counts) and `cgd` (`~.` with a 13-level center factor and few events).
    - **Leads that need their own check before any TODO or accepted row:**
      1. `cgd` `InferenceSurvivalWeibullRegr` `~.`: score size 0.88, Wald 0.51, LR 0.39. Its CI-implied SE is 0.17 against an sd(estimate) of 0.48, while `~1` is nominal (0.03-0.06). This looks like overfitting with few events per parameter, but 0.88 is extreme for a score test.
      2. `polyps` `InferenceCountHurdlePoisson` `~1`: Wald size 0.94 (SE 0.08 vs sd 0.90), while its score / LR / gradient reject 0-0.5% with CIs of the same narrow width. A test that never rejects next to a CI that is far too narrow suggests the CI and the test disagree. Check whether this is the TODO-174 overdispersion or an inversion problem.
      3. `polyps` NegBin / HurdleNegBin `~1`: 0.27-0.38 at n = 22.
      4. `strep_tb` Cauchit `~.`: 0.12-0.14.
      5. `cgd` CoxPH Wald `~.`: 0.114, with 8% failed fits.
      6. `indo_rct` BinomialIdentity Wald `~.`: 0.11.
      7. Leads 4-6 fit the known small-sample rows (v1.1.0-TODO-181, 175).
    - **Exactness check:** the 18 `rand` cells sit at 0.025-0.05, all inside the band, except `strep_tb` `InferenceAllSimpleWilcox` at 0/200 (two-sided binomial p = 7e-5). That is conservative, not anticonservative. The likely cause is heavy ties in a 6-level ordinal outcome at n = 107 (a discrete randomization distribution counted with >= ties), but it is unverified. The step-2 exactness rule should say whether a conservative exact test counts as a pass.
    - **For the owner (step 1's report):**
      1. Datasets: these six minus case1301, with a guard on outcomes below about 30 subjects. `polyps` at n = 22 dominates the large cells.
      2. Subsampling: none was needed. All six fit well inside a shard at their own n.
      3. Replicates: 200 resolves 0.05 vs 0.10 (MC SD 0.015). Use 500 if real-data cells are to be gated like the simulated ones.
      4. Cost: about 46 single-core seconds per redraw summed over the six datasets, so 200 redraws is about 2.6 core-hours of analytic procedures, plus `rand` for every class (not measured; the simple classes are about 1 s per redraw). That is negligible against about 11,000 core-hours of screening.
  - Owner decision pending: [DECISION-v1.1.0-TODO-271a](PENDING_DECISIONS.md#DECISION-v1.1.0-TODO-271a) (which trials and outcomes: step 1's six with `hnp::cbb` replacing `polyps`?).
  - Owner decision pending: [DECISION-v1.1.0-TODO-271b](PENDING_DECISIONS.md#DECISION-v1.1.0-TODO-271b) (leave out outcomes with fewer than 30 complete cases?).
  - Owner decision pending: [DECISION-v1.1.0-TODO-271c](PENDING_DECISIONS.md#DECISION-v1.1.0-TODO-271c) (500 screening replicates per (outcome, class), gated like the simulated cells?).
  - Owner decision pending: [DECISION-v1.1.0-TODO-271d](PENDING_DECISIONS.md#DECISION-v1.1.0-TODO-271d) (does a conservative randomization test pass the exactness check?).
  - **Status 2026-12-06 (agent): step 2 built (owner go-ahead 2026-12-06); not yet run in a campaign.**
    - **What.** A real-data unit is one (catalog trial, outcome) with design label `real:<id>:<RedrawDesign>` and its own n. It runs as effect `real_null`, ahead of `null` in `CAL_PLAN_EFFECTS`, through the usual roster, packing, time box, dead-shard halving, ledger, BH screen, confirmation, accepted rows, figures and README. Docs: `R/dev_tests/calibration/README_real_null.md`.
    - **Files.** New: `calibration_real_null.R` (loader keyed by unit, reusing `real_data_catalog.R`; redraw; seeds; classes; roster rows), `calibration_real_null_units.csv` (the units), `README_real_null.md`, `R/dev_tests/testthat_bulk/test-calibration-real-null-wave.R` (29 expectations: planning order, effects gating, class progress, analysis split and exactness verdicts). Changed: `calibration_study_plan_common.R` (labels, constants, units), `plan_calibration_study.R` (`--real-null-reps`, real costs neither scaled nor borrowed), `run_calibration_study.R` (`--effect real_null`), `build_calibration_study_roster.R` (real rows, `n_fixed`, `--real-null-units`), `analyze_calibration_study.R` (gated with the null cells, `real_null_summary.csv`, exactness check, markdown block, gate count), `convergence_calibration_study.R` and `compare_designs_calibration_study.R` (exclude `real_null`), `plot_calibration_study.R` (`real-null-<rt>.png`), `render_calibration_study_readme.R` (`real-null.md` page), `.github/workflows/calibration-study.yml` (default `EFFECTS` starts with `real_null`; roster job fetches the data into an Actions cache; `real_null` shards restore it; `httr2` in the runtime for a cache miss).
    - **Roster rules.** The classes are `EDI:::applicable_inference_class_names_for_design()` on a redraw of the unit. That function still exists after the compute_ verbs refactor (`R/EDI/R/inference_suite.R`). The study's design-only restrictions are read with the redraw design, and the tasks come from `cal_study_task_list()`. Full roster on the installed EDI 1.0.5 (22 s): 63 (unit, class) rows, 639 tests. `polyps` is dropped by the n >= 30 guard.
    - **Smoke (local, one core).** A roster for continuous and count on DesignFixedBernoulli with the two matching real units, then the plan (real units ranked 1-18, ahead of every simulated unit, each a probe shard), then 2 replicates each of `lalonde.exp` (4 model classes, 45 s per replicate) and `hnp::cbb` (8 count classes, 363 s per replicate), then merge, convergence, analysis, plot and README. That path ran end to end with only real-data results in the campaign: 96 cells, `real-null.md` page, `real-null-<rt>.png` figures. Too few replicates for any test. One early lead to recheck at 500 replicates: `InferenceCountZeroInflatedPoisson` score / LR / gradient rejected in both replicates on `hnp::cbb`.
    - **Cost.** `rand` for every class makes the wave much dearer than step 1's analytic-only estimate. It is probably 100-250 core-hours a campaign (see DECISION-v1.1.0-TODO-271c), still about 1-2% of the screening.
    - **Owner 2026-12-06: wait for the score randomization statistic, then recheck.** The count classes' `rand` still refits per redraw (only the KK CLMM classes have `type = "score"`, v1.1.0-TODO-267); `hnp::cbb` costs 363 s a replicate, mostly HurdleNegBin and ZeroInflatedNegBin. Once v1.1.0-TODO-300 lands its count family (`randomization_score_statistic_all_classes.md → TODO-5`), re-time the wave with `rand_score` for those classes, redo the cost estimate in DECISION-v1.1.0-TODO-271c, and recheck the ZeroInflatedPoisson score / LR / gradient rejections on `hnp::cbb` (both smoke replicates rejected) at full replicates.
      - **Re-timed 2026-12-06 (agent; installed EDI 1.0.5 built 19:03 with the v1.1.0-TODO-300 count family; harness unchanged).** Scratch script (session scratchpad, not committed) calling the wave's own pieces: `cal_real_load()`, `cal_real_seed()` / `cal_real_redraw()` for replicates 1-4, `cal_real_classes()` (11 classes at n = 192: the 8 count model classes plus AllSimple AverageDiff / MeanDiffPooledVar / Wilcox), `cal_study_task_list()` and `cal_run_tasks()`, one core. Variant (1) is the wave as it runs today (`rand` = refit statistic, default r). Variant (2) reruns the same draw on a fresh design object with the `rand` task replaced by `rand_score` (`compute_pval(edi_randomization(statistic = "score"))`, same default r) for every class that offers it; the three AllSimple classes refuse `statistic = "score"` (`randomization_statistic_not_supported`) and keep `rand`. Every other task is unchanged. Seconds per replicate (median of 4; sum of the class's tasks):

        | Class | (1) refit `rand` | (2) `rand_score` | Of which `rand` / `rand_score` |
        |---|---|---|---|
        | CountHurdleNegBin | 28.1 | 1.2 | 13.2 / 0.06 |
        | CountZeroInflatedNegBin | 20.4 | 6.3 | 6.9 / 0.09 |
        | CountZeroInflatedPoisson | 7.4 | 0.8 | 3.3 / 0.05 |
        | CountHurdlePoisson | 5.7 | 1.2 | 2.2 / 0.06 |
        | CountPoisson | 5.0 | 3.1 | 0.6 / 0.05 |
        | CountNegBin | 3.1 | 0.9 | 1.2 / 0.05 |
        | CountQuasiPoisson | 1.3 | 0.1 | 0.6 / 0.04 |
        | CountRobustPoisson | 1.2 | 0.1 | 0.6 / 0.04 |
        | AllSimple Wilcox / AverageDiff / MeanDiffPooledVar | 0.7 | 0.7 | `rand` in both |
        | **Total** | **71.5** (68-89) | **14.4** (14-17) | 57.6 / 1.3 |

        The score statistic cuts `hnp::cbb` about 5x; what remains is the analytic tests (ZeroInflatedNegBin's fits dominate). The smoke's 363 s (HurdleNegBin 137 s, ZeroInflatedNegBin 104 s) did not reproduce: today's build gives 89 / 73 s on the same replicates 1-2 with the refit statistic, so the smoke figure came from the earlier build or a loaded machine. At 500 replicates the unit costs about 9.9 core-hours with the refit statistic and 2.0 with `rand_score` (DECISION-v1.1.0-TODO-271c updated). Only `hnp::cbb` was re-timed.
      - **ZeroInflatedPoisson recheck (200 null redraws, the wave's seeds 1-200, same scratch setup).** Rejection rate at 0.05 (0.10), `~1` / `~.`: Wald 0.055 (0.110) / 0.065 (0.100); score, LR and gradient each 0.845 (0.885) / 0.845 (0.885); `rand_score` 0.030 (0.095) / 0.055 (0.085). No failed fits. The smoke lead is real: the model-based score / LR / gradient are badly anti-conservative on these overdispersed counts (variance / mean about 110), with or without covariates, while the sandwich Wald and the score randomization test hold their level. Same cause as v1.1.0-TODO-216 (ruled inherent, documented: prefer the sandwich Wald or ZeroInflatedNegBin) and the robust score / LR / gradient variants of v1.1.0-TODO-174 (to be built for ZeroInflatedPoisson too). The campaign's `hnp::cbb` ZeroInflatedPoisson score / LR / gradient cells will fail, and their accepted rows should cite v1.1.0-TODO-216 / 174.
    - **Score randomization test in the wave (owner 2026-12-07: "yes" to running it in place of the refit `rand`).** `cal_real_task_list()` in `calibration_real_null.R` (used by the roster and the runner) relabels each `rand` task `rand_score` for a class with the score hook (`rand_score_residuals`, or the KK CLMM `compute_clmm_score_rand_pval`); the others (the AllSimple classes) keep `rand`. One randomization test per (class, formula), so roster counts are unchanged. Simulated units are unaffected. Tests: `test-calibration-real-null-wave.R` 35/0 (new block on the swap). End to end with `run_calibration_study.R` on `real:hnp_cbb:DesignFixedBernoulli`, 2 replicates, 2 cores: 8 count classes on `rand_score`, the 3 AllSimple on `rand`, 0 failed, 109 s (machine shared; ZeroInflatedNegBin 41 s, mostly its analytic fits).
    - **Left.** The first campaign run: its first waves must publish the size table and figure, the randomization cells must pass the exactness check, and any cell outside the band needs a TODO or an accepted row. The owner also has to confirm the four decisions above.

- [ ] TODO-272 (added 2026-11-26, agent, owner request): **Weekly class-architecture audit: inheritance, components, mixins and overrides.**
  - Plan: `../new_feature_plans/v1_1_0/class_architecture_audit.md`.
  - A new audit on the `audit.yml` framework (`audit-class-architecture.yml`, Saturday 07:07 UTC). It loads EDI with
    `pkgload::load_all(compile = FALSE)` in CI, exports the class graph (parents, resolved components, Pattern-1
    mixins, where each effective method comes from), runs mechanical checks and asks Sonnet for one verdict per new
    finding: `intentional`, `refactor` or `bug` (a bug needs a failing test).
  - Checks, ranked: paired overrides (a class overrides one of a coupled pair and inherits the other, the shape of the
    2026-10-12 KK Wilcox bootstrap-statistic bug); pull-up candidates; parent methods almost every child overrides;
    no-op `super$` overrides; thin abstracts and deep chains; mixin/component hygiene (single-host mixins, stale
    `EDI_MIXIN_ALLOWED_COLLISIONS` entries, contract drift); repeated component sets; large classes.
  - Report only: one issue (label `audit-class-architecture`), decisions `class-architecture-d<hex>`, no PR. Does not
    repeat the pre-push wiring tests.
  - Status 2026-11-26 (agent): implemented (plan Phases 0-3 and 5; see the plan's "As built"). Weekly
    `audit-class-architecture.yml`, module `.github/scripts/audits/class_architecture.py`, exporter
    `class_architecture_export.R`, prompt + schema, `metadata/audits/class_architecture_rules.json`, 25 unit
    tests; end-to-end `audit_run.py` prepare + finish verified locally on the real graph. Not yet run on GitHub. Phase
    0 counts: 75 candidates, 0 paired-rule violations, 5 mechanical mixin-contract findings (unused or missing
    `EDI_MIXIN_CONTRACTS` entries in `InferenceMixinKKGLMMShared`, `InferenceMixinKKPassThrough`,
    `InferenceMixinKKGEEShared`). Left: Phase 4, the owner's review after four runs.
  - Owner decision pending: [DECISION-v1.1.0-TODO-272b](PENDING_DECISIONS.md#DECISION-v1.1.0-TODO-272b) (keep the provisional thresholds, or retune before the first scheduled run?).
  - Decided 2026-12-03 (owner): handed to v1.1.0-TODO-299 (the unified API rewires the Beta / ZOIB randomization p-value); see [DECISION-v1.1.0-TODO-272c](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-272c).
  - Decided 2026-12-06 (owner): (b′) a missing SE gives an NA `edi_result` with a `nonestimable_reason`, in every family; see [DECISION-v1.1.0-TODO-272d](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-272d).
  - Decided 2026-12-06 (owner): closed, Phase 4 of v1.1.0-TODO-299 deletes the wrappers; see [DECISION-v1.1.0-TODO-272e](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-272e).
  - Decided 2026-11-29 (owner): (a) make the 19 `*_generic` aliases and 3 assert guards private (done); see [DECISION-v1.1.0-TODO-272f](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-272f).
  - Decided 2026-11-29 (owner): keep links to Inference's abstract placeholder methods (already the patch's behavior); see [DECISION-v1.1.0-TODO-272g](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-272g).
  - Decided 2026-11-29 (owner): (a) every exported class's page documents its own `$new()`, including arguments from components and abstract parents (done; guarded by `test-rd-exported-class-constructor-documented.R`); see [DECISION-v1.1.0-TODO-272h](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-272h).
  - Decided 2026-11-26 (owner): (b) paired-override rules also run in pre-push (done: `test-class-architecture-paired-overrides.R`, rules in `R/EDI/tests/testthat/class_architecture_paired_overrides.csv`); see [DECISION-v1.1.0-TODO-272](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-272).
  - Done when: the plan's Phases 0-4 are ticked.

- [ ] TODO-273 (added 2026-11-29, agent, owner request): **Weekly plan-consistency audit: release TODOs, their plans and the owner's rulings, read against each other.**
  - Plan: `../new_feature_plans/v1_1_0/plan_consistency_audit.md`.
  - Gap: no audit reads two planning documents side by side. `todo-status` checks a TODO against the code,
    `docs-claims` / `source-comment-rot` / `readme-drift` check docs against code, `reference-check` checks citations.
  - A new audit on the `audit.yml` framework. Mechanical stage (no API cost, whole corpus): decision pointers and
    anchors in `PENDING_DECISIONS.md` / `COMPLETED_DECISIONS.md` resolve and follow the ordering rule; ticked TODOs
    with a pending decision; one plan scheduled in two releases or in the wrong release folder; an open TODO
    depending on a TODO in a later release; citations of TODOs that no longer exist. Claude stage (every cluster not in
    the content-hash cache: Haiku and Sonnet screen, Sonnet verifies, Opus rules; DECISION-v1.1.0-TODO-273b): one cluster = an open TODO, its plans, the
    rulings it cites, its release's standing constraints and the open TODOs that share a plan or class with it.
    Kinds: against a ruling, against a standing constraint, two open items incompatible, TODO vs its plan, ordering,
    superseded text left unmarked. Every finding quotes both sides with `file:line`; the finish step drops any quote
    not found at its line.
  - Report: one issue (label `audit-plan-consistency`), decisions `plan-consistency-d<hex>`, dismissals in
    `audits/DISMISSED_DECISIONS.md`, plus one PR with the mechanical decision-file fixes (DECISION-v1.1.0-TODO-273a). Repeats nothing `todo-status` checks (done-ness, moved pointers, duplicate
    TODO numbers).
  - Status 2026-11-29 (agent): implemented (plan Phases 1-3; see the plan's "As built"). Weekly
    `audit-plan-consistency.yml` (Thursday 10:07 UTC), module `.github/scripts/audits/plan_consistency.py`, prompt +
    schema, 17 unit tests; framework: `audit_run.py api-batch`, SPEC `runner: "api"` and `issue_with_pr`, the API
    path in `audit.yml`. `prepare` + `finish` verified on a clone of the real repo with fake cascade output. Not yet
    run on GitHub; needs the `ANTHROPIC_API_KEY` secret. Phase 0 numbers: 500 units (about 2.2M tokens in all), 9
    mechanical findings (1 fixable: the `COMPLETED_DECISIONS.md` order); first run re-estimated at about $7-15,
    a typical week $4-8. Left: Phase 0's hand-labelled clusters and one real batch (costs money), and Phase 4.
  - Decided 2026-11-29 (owner): (d) weekly cascade over changed clusters, amended the same day to Haiku **and** Sonnet screens → Sonnet verify → Opus; see [DECISION-v1.1.0-TODO-273b](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-273b).
  - Decided 2026-11-29 (owner): (b) issue plus a PR applying the mechanical decision-file fixes; see [DECISION-v1.1.0-TODO-273a](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-273a).
  - Done when: the plan's Phases 0-4 are ticked.

- [ ] TODO-274 (added 2026-11-29, agent, owner request): **ThreadSanitizer for the OpenMP kernels, through `cpp_tests/`.**
  - Plan: `../new_feature_plans/v1_1_0/thread_sanitizer_openmp_kernels.md`.
  - Gap: `R/EDI/src` has 55 OpenMP regions in 23 files, and none of today's checks look for data races (ASan/UBSan
    find memory errors; `check_thread_determinism.py` bans per-thread RNG and thread-ordered sums by text pattern;
    valgrind serialises threads). A race can give a silently wrong p-value, a flaky failure or a crash.
  - A TSan build of `cpp_tests/` with clang, LLVM `libomp` and Archer (GCC's `libgomp` is not TSan-instrumented and
    reports false races), in its own `$TMPDIR` build directory under the `CLAUDE.md` `cpp_tests/` whitelist.
  - Phase 1: one target per threaded kernel already in `EDI_CORE_ONLY` (`fast_wilcox_hl`, `fast_coxph_regression`,
    `fast_survival_stats`, `fast_logrank`, `fast_robust_regression`, `fast_stereotype_logit`,
    `fast_adjacent_category_logit`), at 2 and 4 threads, including failure-path draws. Phase 2: a target for each
    design-draw loop as v1.1.0-TODO-193 (target 1) moves it into the core.
  - Depends on: v1.0.7-TODO-12 (`native_cpp_test_suite.md` TODO-2 scaffold and TODO-6 CI job).
  - Done when: the plan's TODO-1 to TODO-4 are ticked and the `tsan` leg is green at the release SHA with no
    suppression in EDI's code.

- [x] TODO-275 (added 2026-11-29, agent, owner request): **Pre-push C++ safety lint: no R API or escaping exceptions in OpenMP regions, no raw `new`/`delete`.**
  - Plan: `../new_feature_plans/v1_1_0/cpp_thread_and_memory_safety_lint.md`.
  - Gap: R API calls from a worker thread and exceptions escaping a parallel region both crash R, and nothing
    blocks either at push time (`audit-thread-rng.yml` reads for the first monthly).
  - Phase 1: `scripts/check_cpp_safety.py` in pre-push, reusing `check_thread_determinism.py`'s region parser, with
    rules `r-api-in-omp` (not allowlistable), `throw-in-omp` and `raw-alloc`. Measured 2026-11-29: no direct
    violations in the 55 regions, and 3 `new` / 1 `delete` in all of `src/`; the two ownership fixes
    (`result_key_store.cpp`, `fast_coxph_regression.cpp:797,814`, which leaks if `emplace_back` throws) ship with it.
  - Phase 2: the same rules through functions called from a region, where the real risk is.
  - rchk (PROTECT errors) is not part of this TODO: it already gates every push in `R-CMD-check-cran-extra`.
  - Decided 2026-11-29 (owner): (b), text name resolution in pre-push; see [DECISION-v1.1.0-TODO-275](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-275).
  - Status 2026-11-29 (agent): plan TODO-1 to TODO-4 done. The lint is in pre-push and clean (4 allowlisted
    unreachable throws). Phase 2's first run found a real crash: an R time limit or interrupt that expires inside an
    OpenMP region aborts R, at any `num_cores`, because the shared polling helpers' thread-id guard let the master
    thread reach R there. Reproduced on installed 1.0.5 with the Cox randomization bootstrap; fixed with
    `omp_get_level() > 0` guards and verified by `sourceCpp`. Details in the plan, "Phase 2 results". The two
    raw-`new` sites now use `unique_ptr`. NEWS updated.
  - Done when: the plan's TODO-1 to TODO-4 are ticked (done), and
    `R/EDI/tests/testthat/test-openmp-region-time-limit.R` passes on an EDI rebuilt from this tree (it fails on the
    unfixed 1.0.5 install, as it should). Done 2026-11-29: on the owner's rebuild from this tree the test passes
    (2 of 2), and the heavier repro (B = 4000, `num_cores` 1 and 4) finishes instead of aborting.

- [ ] TODO-276 (added 2026-11-29, agent, owner request): **Help pages: say what every public method returns, and give every exported class an example.**
  - Gap, measured 2026-11-29 over the 867 method sections on the 133 exported class pages (current sources,
    `load_all(compile = FALSE)`): with constructors, arguments and descriptions already complete (v1.1.0-TODO-272,
    DECISION-v1.1.0-TODO-272h), two holes remain.
  - Gap 1, no Returns: 445 method sections in 89 classes have no `\subsection{Returns}` (not counting roxygen's
    generated `clone()`). By method: `compute_estimate` 62, `compute_asymp_confidence_interval` 59,
    `compute_asymp_two_sided_pval` 58, `compute_estimate_with_bootstrap_weights` 49,
    `approximate_randomization_distribution_beta_hat_T` 33, `supports_rand_pval_for_incidence` 33,
    `compute_rand_two_sided_pval` 28, the Wald, jackknife, bootstrap, gradient and likelihood-ratio CI / p-value
    methods about 120 more. Each method returns the same kind of value on every class, so the fix is one
    `man-roxygen/` template per method (`@return` text, used with `@template`), like the existing
    `rand-compute-rand-two-sided-pval-params.R`, plus a hand-written `@return` where a class differs (e.g. an
    estimate on another scale, or `NA` cases).
  - Gap 2, no examples: 16 exported classes have no `\examples{}`. Four are legacy IVWC classes, which get no public
    example by the owner's rule, and `InferenceRandCustom` is outside the quoted 88 classes; the other 11 need
    one: InferencePropKKGLMM, InferenceIncidKKCondLogitOneLik, InferenceSurvivalGLMMWeibullFrailtyLoggammaOneLik,
    InferenceSurvivalGLMMWeibullFrailtyNormalOneLik, InferenceCountKKHurdlePoissonOneLik,
    InferenceCountKKCondPoissonOneLik, InferenceContinKKRobustRegrOneLik, InferenceSurvivalKKStratCoxPHOneLik,
    InferenceOrdinalPartialProportionalOddsRegr, InferenceOrdinalStereotypeLogitRegr, InferenceOrdinalCloglogRegr.
    Each example builds a small completed design and calls `compute_estimate()`, in `\donttest{}` when it fits a
    model, the same shape as the existing class examples.
  - Guard: extend `R/EDI/tests/testthat/test-rd-exported-class-constructor-documented.R` (or a sibling test) so every
    non-`clone` method section of an exported class has a Returns subsection, and every exported class except the
    IVWC classes and `InferenceRandCustom` has an `\examples{}` section.
  - Not in scope: whether the vignettes still match the API (needs the vignette code run; separate pass), and the 24
    internal public methods with no page (DECISION-v1.1.0-TODO-272f).
  - Done when: both counts are 0 (Returns over non-`clone` sections; examples over the 11 classes), the guard test
    passes, and `R CMD check` runs the new examples without error or NOTE.
  - Status 2026-12-01 (agent): both counts are 0 and the guard tests pass (committed in 07b82ff9). Five Sonnet agents
    wrote the Returns text and the 11 examples, one file set each. Templates now work in R6 method blocks:
    `R/fast_roxygenize.R` patches roxygen2's `process_templates()` so expanded tags keep the `@template` tag's file,
    line and `@R6method` target, and moves an inline `@template` from a component source list with its method's
    other tags. Before, a template's `@description` was dropped and its `@return` landed in the class-level
    `\value{}`. So shared return text lives once, in `man-roxygen/return-*.R` (159 uses) and the `rand-*` /
    `gcomp-bootstrap-distribution-beta-hat-t` templates (92 uses), and per-class `@return` text only where behaviour
    differs. All 11 examples run under `load_all(compile = FALSE)` in 0.5 s or less each. Left: the `R CMD check`
    run on an installed build. The two unused templates (`return-rand-distribution-beta-hat-t.R`,
    `return-supports-rand-pval-incidence.R`; the `rand-*` templates cover those methods) were deleted 2026-12-01.
  - Status 2026-12-02 (agent, owner request): two more holes closed. (1) The 56 methods documented on unexported base
    pages (`Design`, `Inference`, `InferenceAsympLik`, the bootstrap bases, the KK abstract bases), which every exported
    page links to as inherited methods, now have `@return` (mostly the existing `return-asymp-*` / `return-compute-estimate`
    / `return-estimate-with-bootstrap-weights` templates). (2) Every `$new()` has a Returns via
    `man-roxygen/return-new.R`. The guard now checks `$new()` too and follows every inherited-method link to the
    linked section; a mutation test (one Returns removed from `InferenceAsympLik.Rd`) fails it. `fast_roxygenize.R` no
    longer links an inherited method that no page documents: KK21's two links to the nonexistent
    `DesignSeqOneByOneKK14` CMH sections (DECISION-v1.1.0-TODO-272f allowlist) were dead anchors.
    Examples: all 172 example sections run (`\donttest{}` included) under `load_all(compile = FALSE)` with 0 errors;
    the two that warned (n too small to identify the treatment effect: `InferenceMLEorKMSummaryTable`,
    `InferenceIncidKKCondLogitGLMMIVWC`) now use n = 30. Vignettes: the code of all 13 vignettes and 15 articles runs,
    display-only (`eval = FALSE`) ones included; fixed the last snippet of `articles/relation-to-other-packages.Rmd`,
    which used undefined `X` and `y`. `articles/try-edi-in-your-browser.Rmd` needs `webr` (by design); its other chunks
    run. Owner ran `R CMD build` + `R CMD check` on 2026-12-03: examples, tests, vignettes and the PDF manual all OK; the one WARNING (a non-ASCII `§` in a string in `inference_class_registry.R`) and the one NOTE (`.claude` sandbox stub directories under `R/` and `tests/`, which `.Rbuildignore` only excluded at the top level) are fixed.

- [ ] TODO-278 (added 2026-12-01, agent, owner request; first of six "make the audits improve themselves" items, v1.1.0-TODO-278..283, highest leverage first): **Score every audit: accepted findings, cost per accepted finding, time to merge.**
  - Why: without a score, a change to an audit (prompt, model, thresholds) cannot be shown to be an improvement. v1.1.0-TODO-279..283 all need this as their yardstick.
  - The labels already exist: `metadata/audits/research_triage.csv` (decision, status, reason per finding), `metadata/audits/DISMISSED_DECISIONS.md` (ids the owner let go), the `PENDING_DECISIONS.md` / `COMPLETED_DECISIONS.md` rulings, and which audit PRs and issues were merged or closed.
  - Build: a script (and a monthly job on the `audit.yml` framework) that, per audit workflow and per run, counts findings raised, accepted (became a TODO, fix or merged PR), dismissed and still open; the run's model cost (tokens x rate) and wall time; and the median time from finding to ruling and to merge. Output one committed CSV (one row per audit per run) plus a short report.
  - Done when: every `audit-*.yml` run of the last 90 days has a row, and the report ranks the audits by accepted findings per dollar.
  - Progress 2026-12-22 (Claude): built and run. `.github/scripts/audit_scores.py` wrote the first
    `metadata/audits/audit_scores.csv` (365 rows: every run since 2026-09-22 of every `audit-*.yml` except
    `audit-status.yml`, plus the algorithm research runs) and `audit_scores.md` (ranked by accepted findings per
    dollar; mechanical audits apart). Costs are Claude Code's `total_cost_usd` from each agent job's log ($920 in
    all; 10 runs with a cost not found). The monthly job is `.github/workflows/audit-scores.yml` (first Monday;
    module `audits/scores.py`), which opens one PR with both files; it has not run on GitHub yet.
    `audit-docs-scenarios.yml` now prints its agent's cost into the log, since the transcript artifact is kept only
    30 days. `test_audit_scores.py`: 12 tests. Left to tick: the first scheduled run of `audit-scores.yml`.
  - Owner decision pending: [DECISION-v1.1.0-TODO-278](PENDING_DECISIONS.md#DECISION-v1.1.0-TODO-278) (what counts as accepted, which runs are scored, Claude Code's list-price cost as the dollar figure?).
- [ ] TODO-279 (added 2026-12-01, agent, owner request; needs v1.1.0-TODO-278): **A review agent that proposes prompt changes to the audits, accepted only when they agree better with the owner's past rulings.**
  - After each audit run, an agent reads the run's transcripts and the owner's triage reasons (`research_triage.csv`, `DISMISSED_DECISIONS.md`, `COMPLETED_DECISIONS.md`) and opens a PR against `.github/prompts/` (prompt and, if needed, schema).
  - Acceptance gate: rerun the old and new prompt on the same frozen inputs (past runs whose findings the owner has already ruled on) and accept the new one only if it agrees better with those rulings (more accepted findings kept, fewer dismissed ones raised), scored as in v1.1.0-TODO-278. Hold out part of the past rulings so the prompt is not tuned to the examples it was shown.
  - The PR states the old and new agreement scores and the cost of the rerun. The owner merges; the agent never does.
  - Progress 2026-12-22 (Claude): built, not run yet. `.github/workflows/prompt-review.yml` (after each Claude audit
    run while the repository variable `EDI_PROMPT_REVIEW` is `on`, or by hand) and
    `.github/scripts/audit_prompt_review.py`. The finish stage of every Claude audit now freezes the run's inputs on
    the audit-notes branch (`<audit>/eval/<run>/`, last 20 runs; not privacy, not plan-consistency) and each agent's
    transcript is kept 30 days. One batch in three (by hash) is held out from the proposing agent; both prompts are
    rerun on at most 6 held-out batches at the commit those batches audited, and the new prompt is accepted only if
    it keeps at least as many accepted findings and raises at most as many dismissed ones, strictly better on one.
    Accepted: one PR (label `audit-prompt-review`) with both scores and the rerun's cost. Prompt only, never the
    schema. `test_audit_prompt_review.py`: 10 tests. Not done until a first review has run on real rulings: the eval
    set starts filling with the next Claude audit run.
  - Owner decision pending: [DECISION-v1.1.0-TODO-279](PENDING_DECISIONS.md#DECISION-v1.1.0-TODO-279) (acceptance rule, hold-out, prompt only, frozen inputs on the public notes branch, off until `EDI_PROMPT_REVIEW=on`?).
- [ ] TODO-280 (added 2026-12-01, agent, owner request): **Turn speed findings into code PRs: benchmark each one automatically, and open a PR only when it holds up.**
  - Partly exists: `.github/workflows/algorithm-research-bench.yml` and `.github/scripts/algorithm_audit_bench.py` benchmark a finding once it is approved (e.g. the Phase 0 ABBA bench behind the `adjacent-cat-cr-logit-mle#43925959437.2` reject). Today the bench is started by hand and no code comes out of it.
  - Change: start the bench for each new speed finding without waiting for triage. When it shows a speedup, a sandboxed agent writes the change and opens a code PR only if all of these hold: the speedup holds with its interval excluding 1, results match the current code within the class's tolerance, and the exactness, determinism (thread count included) and calibration tests for the touched classes pass. Otherwise it records the numbers in the finding's `research_triage.csv` row and stops.
  - The sandbox follows the repo's compile rules (CLAUDE.md: no full rebuild of `R/EDI`; targeted compiles with `EDI_UNITY=0`; `cpp_tests/` limits). The owner merges.
- [ ] TODO-281 (added 2026-12-01, agent, owner request): **Make every miss a new check: when a bug gets past every audit, propose the rule or audit that would have caught it.**
  - Trigger: a bug fix lands (a commit or TODO tagged as a bug) that no audit, pre-push test or CI job flagged first. An agent works out where it should have been caught and proposes one of: a pre-push test, a new rule for an existing audit (e.g. a `class_architecture_rules.json` entry, as the KK Wilcox paired-override bug became), a CLAUDE.md / memory rule, or a new audit.
  - Each proposal comes as a PR or a `PENDING_DECISIONS.md` entry, and must show that the new check fails on the commit before the fix and passes after it.
  - This is the part that makes the set of checks grow itself. The CLAUDE.md "never run `R CMD INSTALL`" section and the paired-override rules in `test-class-architecture-paired-overrides.R` are this pattern done by hand.
- [ ] TODO-282 (added 2026-12-01, agent, owner request; needs v1.1.0-TODO-278 to measure it): **Pre-triage the owner's queue: draft each pending decision from the owner's past rulings, so the owner confirms instead of reading cold.**
  - Partly exists: `metadata/audits/research_triage_drafts.md` is a first-pass triage for the algorithm-research audit only (run 43925959437, 27 drafts approved 2026-11-17).
  - Extend to every queue the owner works through: all `audit-*` issue findings, `PENDING_DECISIONS.md` entries and calibration drafts (`triage_calibration_study.R`). For each item, an agent shown similar past rulings and their reasons drafts the decision (option, one-line reason, the past rulings it follows) and its confidence.
  - Measure it: the share of drafts the owner accepts unchanged, and owner time per item before and after. Drafts never rule on their own; the owner still decides each one.
  - Progress 2026-12-22 (Claude): built, not run yet. `.github/scripts/pretriage.py` and
    `.github/workflows/pretriage.yml` (weekly while the repository variable `EDI_PRETRIAGE` is `on`, or by hand).
    Queue: open audit decisions and mechanical findings, docs-scenario findings, `PENDING_DECISIONS.md`, calibration
    TODOs under a "(review)" heading (2,501 items today). For each, the 6 most similar of 2,269 past rulings
    (completed decisions, dismissed and cited audit ids, research triage, accepted calibration rows) go to Sonnet,
    which drafts the option, a one-line reason, the rulings it follows and its confidence; at most 150 items a run,
    pending decisions first. Output: one pinned issue (label `pretriage`) that also reports the share of drafts taken
    unchanged and the median days to a ruling with and without a draft (1.3 days before any draft); drafts are
    logged on audit-notes (`pretriage/drafts.jsonl`). `test_pretriage.py`: 11 tests; dry run (`--no-api`) clean.
    Not done until drafts exist and you have ruled on some (needs `ANTHROPIC_API_KEY`).
  - Owner decision pending: [DECISION-v1.1.0-TODO-282](PENDING_DECISIONS.md#DECISION-v1.1.0-TODO-282) (Sonnet via the Messages API, 150 items a run, one pinned issue, off until `EDI_PRETRIAGE=on`; days to ruling as the proxy for owner time?).
- [ ] TODO-283 (added 2026-12-01, agent, owner request): **Periodic cleanup of the agents' learnings: merge duplicates, drop stale ones, keep them short.**
  - `.trail/learnings/` (157 local files as of 2026-12-01, gitignored and never committed, per CLAUDE.md) and the memory files only grow. Duplicates, superseded rulings and notes about code that has since changed make them slower to read and can mislead.
  - A monthly local job (not a GitHub workflow: `.trail/` is not in git) proposes merges, replacements (`trail note --replaces <id>`) and deletions, each with the reason (superseded by which ruling, or the code it names no longer exists). The owner approves the list before anything is changed.
  - Learnings about grants, papers or talks are out of scope here; they live in the private research repo.

- [ ] TODO-284 (added 2026-12-01, agent, owner request; first of three "safe agent merges" items, v1.1.0-TODO-284..286; gates the code PRs of v1.1.0-TODO-280): **Auto-merge an agent's PR only when every output matches to the bit.**
  - The bar: on a fixed set of test datasets that oversamples the hard cases (boundary fits, separation, ties, heavy censoring, tiny n, near-singular designs, many strata), every output (estimates, SEs, p-values, CI bounds, design draws) is bit-identical to the current code under several seeds and several thread counts (at least 1, 2 and the runner's maximum).
  - Reachable because EDI already promises the same results for any seed and thread count (thread-count draws fixed in v1.0.5-TODO-95; the package-wide guarantee is still open as v1.1.0-TODO-48, so build this after it or alongside it). It covers refactors, faster versions of the same algorithm, and docs or dead-code changes.
  - Build: the dataset set (committed, versioned), a harness that runs it on the base and the PR and compares with `identical()` (no tolerance), and a required check that labels the PR `exact-match` when every comparison passes. Only a PR with that label, from an agent, and with all other required checks green may be auto-merged.
  - Done when: the harness runs in CI on agent PRs, and a deliberately changed last bit in one kernel makes it fail.
  - Progress 2026-12-18 (Claude): built, not yet run in CI.
    - Dataset set (committed, versioned): `R/dev_tests/exact_match/datasets/` (set version 1, `MANIFEST.csv` with
      md5s), from `build_exact_match_datasets.R`. 19 inference datasets with potential outcomes (y0, y1, and a
      censoring time for survival), for the six response types: boundary (proportions at 0 and 1, zero-heavy
      overdispersed counts, an empty ordinal category), separation, rare events, ties, heavy censoring (55-70%),
      tiny n (12-14), near-singular covariates and heavy tails, each type with an ordinary sibling. Plus 4 covariate
      sets for the design draws (ordinary, discrete ties, near-singular, 15 strata / 30 clusters).
    - Harness: `run_exact_match_outputs.R` records every exported concrete Inference class on every dataset of a
      type it supports (default-procedure estimate, SE, p-value, CI; randomization p and bootstrap CI at the first
      seed) and every design's draws, at seeds 1 and 2 and thread counts 1, 2 and the runner's maximum: 468 units,
      11,558 outputs, about 6 minutes on 2 cores. `compare_exact_match_outputs.R` compares with `identical()`, no
      tolerance. `test_compare_exact_match_outputs.R` tests the verdict rules.
    - CI: `.github/workflows/agent-pr-gate.yml` builds the base and the PR, runs both harness runs of each shard on
      one runner with the BASE commit's harness and datasets, and its `exact match` job labels the PR `exact-match`
      or `needs-owner-review`. `.github/workflows/agent-auto-merge.yml` (+ `.github/scripts/agent_auto_merge.py`)
      merges only PRs from an agent identity whose gate jobs passed on the exact head commit, never on the label.
      It is a dry run until the owner turns it on (see v1.1.0-TODO-286).
    - "Last bit" check, done locally: patching `fast_ols_cpp` / `fast_ols_with_var_cpp` in the namespace to move the
      coefficients by one ulp made 42 outputs differ (verdict needs-owner-review, exit 1). Two full runs of the
      installed EDI were bit-identical on all 11,558 outputs (no nondeterminism at 1 and 2 threads). Left for "Done when": the
      same in CI, on a test PR from the agent identity.
  - Owner decision pending: [DECISION-v1.1.0-TODO-284](PENDING_DECISIONS.md#DECISION-v1.1.0-TODO-284) (what counts as an output, resampling sizes, timeouts and a moved main never auto-merge?).
- [ ] TODO-285 (added 2026-12-01, agent, owner request; with v1.1.0-TODO-284): **Anything that matches only within tolerance goes to the owner for review, never auto-merge.**
  - Examples: a new solver or optimizer, a different quadrature or number of nodes, a change of starting values, a reordered floating-point sum. Tolerance differences pile up exactly in the hard cases, so "close on the usual data" is not enough.
  - When the exact-match check of v1.1.0-TODO-284 fails, the harness reports, per output and per dataset, the largest absolute and relative difference, with the hard-case datasets listed first, and the PR is labelled `needs-owner-review`. The owner merges or closes.
  - Progress 2026-12-18 (Claude): built with v1.1.0-TODO-284. On any difference the `exact match` job fails, labels
    the PR `needs-owner-review`, and writes per output and per dataset the number of differing calls and the largest
    absolute and relative difference over every number in the returned objects, hard-case datasets first (job
    summary, plus the full CSV in the `agent-gate-exact-match-report` artifact). Errors on one side, changed
    lengths or NA patterns, and changed warnings are reported as such; timeouts never match; a differing unit is
    rerun on the base, and a base that does not reproduce itself is marked. Tested in
    `test_compare_exact_match_outputs.R`.
- [ ] TODO-286 (added 2026-12-01, agent, owner request; before any auto-merge of v1.1.0-TODO-284 is turned on): **Agents must not be able to change what checks them: CODEOWNERS plus branch protection.**
  - Protected paths (owner review required): the tests (`R/EDI/tests/`, `R/dev_tests/`, `cpp_tests/`, `python/tests/`), reference outputs and golden files, the comparison harness and dataset set of v1.1.0-TODO-284, `.github/workflows/`, `.github/scripts/`, `.github/prompts/`, `CLAUDE.md` (all copies), `.claude/`, `R/EDI/DESCRIPTION` (dependencies) and `.github/CODEOWNERS` itself. Otherwise an agent can pass a check by editing the check.
  - Build: add `.github/CODEOWNERS` (none exists as of 2026-12-01) naming the owner on those paths, and turn on "Require review from Code Owners" in the `main` branch protection. Keep `enforce_admins: false` so the owner can still push directly (memory: owner keeps direct-push-to-main).
  - Watch out: branch protection only binds identities other than the owner. Agents that push with the owner's own credentials (local Claude Code sessions) bypass it, so the auto-merge path of v1.1.0-TODO-284 must run under a separate bot or GitHub App identity with no admin rights, and the auto-merge job must also refuse any PR whose diff touches a protected path.
  - Done when: a test PR from the bot identity that edits a test file cannot be merged without the owner's review, and the auto-merge job rejects it.
  - Progress 2026-12-18 (Claude): `.github/CODEOWNERS` added (the TODO's paths plus the owner's rulings and the
    audits' rules and allowlists). `scripts/agent_merge_route.py` reads it from the BASE commit, so a PR cannot
    unprotect a path, and routes any PR touching a protected path to the owner; `agent-auto-merge.yml` recomputes
    the route from main and refuses those PRs. Its merge runs with `EDI_AUTOMERGE_TOKEN` (a no-admin bot identity),
    after an approval by `github-actions[bot]`.
  - Left for the owner: turn on "Require review from Code Owners" on `main` (keep `enforce_admins: false`); create the
    agents' GitHub App identity and list it in the repository variable `EDI_AGENT_PR_AUTHORS`; set the secret
    `EDI_AUTOMERGE_TOKEN` and the variable `EDI_AGENT_AUTOMERGE=on`. Then "Done when": a test PR from the bot that
    edits a test file cannot merge without the owner, and the auto-merge job rejects it.
  - Owner decision pending: [DECISION-v1.1.0-TODO-286](PENDING_DECISIONS.md#DECISION-v1.1.0-TODO-286) (protect the rulings and audit rules too; Actions approves, a no-admin bot token merges?).

- [ ] TODO-287 (added 2026-12-01, agent, owner request; extends v1.1.0-TODO-284..286): **Auto-merge rule by what the PR touches: PRs that leave package code byte-identical merge without CI, help-page PRs get a cheap check, machinery PRs stay with the owner.**
  - **Merge without CI** only when both hold: every package-code file (`R/EDI/R/`, `R/EDI/src/`, `R/EDI/tests/`, `R/EDI/DESCRIPTION`, `R/EDI/NAMESPACE`, `R/EDI/man/`) is byte-identical between the base and the PR (an exact comparison: `git diff --quiet <base> <head> -- <those paths>`, no exception for comments or whitespace), and the PR touches no protected path (v1.1.0-TODO-286 plus the machinery list below). Anything else goes to CI (exact-match rule, v1.1.0-TODO-284) or to the owner (v1.1.0-TODO-285).
  - Decided 2026-12-01 (owner): auto-merge uses the exact comparison, not `scripts/significant_changes.py`. That gate's comments-and-whitespace judgment stays for skipping CI jobs (where it fails open), but never decides a merge. A PR that changes only comments in package code is not exempt: it goes to CI, and the help-page route below when roxygen text changed.
  - **Help-page PRs get a cheap check, not a bypass.** `significant_changes.py` counts roxygen edits as comments, because they reach the checks only through the regenerated `man/*.Rd` and `NAMESPACE`. But `@examples` become code that `R CMD check` runs, an Rd syntax error fails CRAN, and a `NAMESPACE` change alters the exports. So any PR whose diff changes roxygen text, `man/` or `NAMESPACE` (the `audit-rd` PRs always do) runs `tools::checkRd` on the changed pages, `scripts/check_rd_usage_for_cran.R` and `scripts/check_examples_for_cran.R` (minutes, not the full test suite), and a `NAMESPACE` diff must have no change to the export list unless the owner approves it. Pass = merge; fail = back to the agent.
  - **Machinery PRs stay with the owner, never auto-merged**, though they are not package code: everything under `.github/` (workflows, scripts, prompts), `scripts/` (including `significant_changes.py` itself and its test `scripts/test_significant_changes.py`), `CLAUDE.md` and `AGENTS.md`. They are the riskiest to auto-merge: one agent edit to `significant_changes.py` could make the gate call every change "not code". Add them to the CODEOWNERS list of v1.1.0-TODO-286.
  - Done when: the three routes are wired, and test PRs show each one: a README typo merges without CI, an `@examples` edit with a broken example is stopped by the cheap check, and a one-line edit to `significant_changes.py` waits for the owner.
  - Progress 2026-12-18 (Claude): `scripts/agent_merge_route.py` decides the route (owner / no-ci / help-pages /
    exact-match) with `git diff`, never `significant_changes.py`; a roxygen-only edit counts as help text only when
    every changed line of the file is a `#'` line. The `help pages check` job of `agent-pr-gate.yml` runs
    `tools::checkRd`, `check_rd_usage_for_cran.R` and `check_examples_for_cran.R` (the base commit's copies). A
    NAMESPACE export-list change goes to the owner. `scripts/test_agent_merge_route.py` (30 tests) covers the three
    test PRs of "Done when" on throwaway repos: README typo → no-ci, `@examples` edit → help-pages,
    `significant_changes.py` edit → owner. Left: the same three as real PRs from the agent identity.
  - Owner decision pending: [DECISION-v1.1.0-TODO-287](PENDING_DECISIONS.md#DECISION-v1.1.0-TODO-287) (all of `R/EDI/` and `python/` count as package code; `python/` changes go to the owner?).

- [ ] TODO-288 (added 2026-12-01, agent, owner request): **Calibration stress study: small n, rare events, odd errors and odd covariates, under the sharp null.**
  - Plan: `../new_feature_plans/v1_1_0/calibration_stress_study.md`.
  - A separate, report-only campaign (`calibration-stress.yml`) at n = 10-30 (5-15 matched pairs), 10,000 replicates per cell, effect 0 with y(0) = y(1). One-change-at-a-time scenarios off a small-n base: 2-5% event rates, zero-heavy and overdispersed counts, t3 / lognormal / outlier errors, arm-dependent variance, skewed / high-leverage / rare-level covariates, p/n up to 0.5, 80-90% censoring, tied times, an ordinal category with ~1% mass, exact 0/1 proportions, prob_T = 0.1 and tiny strata.
  - Verdicts split by `EDI_INFERENCE_PROCEDURE_REGIME`: a confirmed `finite_sample` failure (rand on any design; exact on the design(s) it is tied to) is a bug and gets a TODO; an `asymptotic` failure becomes a documented small-n threshold ("below n ~ X, use exact or rand"), not a red X.
  - Why: at 1,000 replicates a true size of 6% at alpha = 5% fails a single binomial test only 36% of the time; at 10,000, 99.7%.
  - Step 1 (measure cost, yield and early finite-sample failures on 200 replicates) is reported to the owner before the campaign is built.
  - Decided 2026-12-06 (owner): (d) cut the cost first (profile the two costliest classes, land v1.1.0-TODO-302 / v1.1.0-TODO-304), re-measure, then tier; see [DECISION-v1.1.0-TODO-288c](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-288c).
  - Step 1 pilot 2026-12-04 (3 reps, 546 units): rand size 0.040 pooled; hangs and slow rand filed as v1.1.0-TODO-302 / v1.1.0-TODO-304; cost and options in DECISION-v1.1.0-TODO-288c.
  - Pilot cost re-cut 2026-12-06: two simultaneous ~10,590 s "fits" (`InferenceAllSimpleMeanDiffPooledVar`, `InferenceCountKKCondPoissonOneLik`) and two ~4,700 s ones (ordinal KK CLMM Probit, OrderedProbit) were the laptop suspending mid-run (heartbeats on both workers jump 11:44 to 14:41), not cost. Without them: ~16,000 s per replicate over the 546 units, ~275,000 core-hours at 10,000 reps; `rand` is 85% of it, mostly KK mixed-model refits (v1.1.0-TODO-304). The runner now also records the child's CPU time (`cpu_secs`), which a suspend does not inflate.
  - Re-measure 2026-12-06 after the fallback removal (affected KK cells rerun on the edited source, same seeds): those cells -33% and 18 timeouts to 1, the whole pilot only -9% (19,082 to 17,437 s per replicate, ~300,000 core-hours at 10,000 reps); rand is 79%, about half of it the slow refits v1.1.0-TODO-304 still covers.
  - Owner decision pending: [DECISION-v1.1.0-TODO-288d](PENDING_DECISIONS.md#DECISION-v1.1.0-TODO-288d) (tier the replicates now, sequential 1,000 then 10,000, or finish v1.1.0-TODO-304 first?).
  - Decided 2026-12-02 (owner): keep `hetero_arm` as a report-only weak-null cell on the studentized-default classes (v1.1.0-TODO-289), plain statistic alongside; see [DECISION-v1.1.0-TODO-288a](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-288a).
  - Decided 2026-12-01 (owner): (a) an `exact` failure is a bug only on the design(s) the test is tied to; see [DECISION-v1.1.0-TODO-288b](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-288b).

- [ ] TODO-289 (added 2026-12-01, agent, owner request): **Studentized randomization test for the weak null (Wu & Ding 2021).**
  - Plan: `../new_feature_plans/v1_1_0/studentized_randomization_test_weak_null.md`.
  - Today every randomization p-value and CI uses the raw estimate, which is exact under the sharp null but can reject far too often under the weak null (average effect zero, heterogeneous unit effects), e.g. with unequal arm sizes and variances. Dividing the estimate by a Neyman-type SE on the observed and every permuted assignment keeps sharp-null finite-sample exactness and gives conservative large-sample size under the weak null, whatever the heterogeneity (Wu & Ding 2021, JASA 116(536):1898-1913, arXiv 1809.07419; Lin-adjusted with HC2: Zhao & Ding 2021, J. Econometrics 225(2):278-294, arXiv 2010.14555).
  - Adds `statistic = c("estimate", "studentized")` to `compute_rand_two_sided_pval()` and `compute_rand_confidence_interval()`, default `"studentized"` for in-scope classes (owner ruling below; out-of-scope classes keep `"estimate"`); a `randomization_studentized` capability for mean-difference, Lin/OLS (HC2), blocked and clustered classes; refusal for nonlinear estimands; reuses the randomization-bootstrap per-draw (estimate, SE) path.
  - Answers `missing_theoretical_design_classes_literature_audit.md` row 45 and `randomization_ci_construction_audit.md` §B.4; the stress study's weak-null cell (v1.1.0-TODO-288) is its calibration target. Lin/OLS part waits for HC2 (`heteroskedasticity_robust_standard_errors.md`).
  - Done when: `statistic = "estimate"` reproduces the v1.0.x p-values and CIs (golden), the NEWS entry flags the changed default, the studentized p-value is exact under the sharp null by enumeration, and at n_T = 20, n_C = 80 with arm SDs 4 and 1 and zero average effect its size is <= 0.05 + MC error while the raw statistic's is not.
  - Decided 2026-12-01 (owner): `"studentized"` is the default now for in-scope classes (exception to the 1.x default rule); see [DECISION-v1.1.0-TODO-289](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-289).
  - Decided 2026-12-01 (owner): studentized default also for the conditional-coefficient classes once each has a sandwich SE (KK: once its design clears plan §2b); see [DECISION-v1.1.0-TODO-289b](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-289b).
  - Checks run 2026-12-01 (plan §2c; harness and results in `R/dev_tests/studentized_rand_weak_null_prototype/`): studentizing restores size only with a robust SE (model SE: 0.11-0.37 at alpha 0.05; sandwich / nid / DeLong / Brunner-Munzel: 0.045-0.09). 12 classes ready now; `InferenceContinOLS` reports the homoskedastic SE (not HC2), `InferenceIncidNewcombeRiskDiff` has no SE, and most GLM, ordinal and NB-type classes need a sandwich SE before their default switches.
  - Re-audit 2026-12-02 against the robust-SE registry (plan §2d, supersedes the §2c status table): 12 ready now; 12 after v1.1.0-TODO-294 with HC2/HC3; 16 likelihood-tier classes get HC0/HC1 only and switch after an HC1 size check (plan TODO-7d); `InferenceIncidNewcombeRiskDiff` borrows the unpooled SE (plan TODO-7e); all 29 KK classes get a pair-aware robust SE (CR types, the pair jackknife, the marginal-likelihood cluster sandwich for the GLMM/CLMM fits, a cluster quantile sandwich, the paired Newcombe variance) and wait on §2b; censored survival revised from "No" to "Check" (studentized permutation tests stay asymptotically valid under arm-dependent censoring; plan TODO-7g), except `InferenceSurvivalDepCensTransformRegr`.

- [ ] TODO-290 (added 2026-12-01, agent, owner request): **`InferenceAdvisor`: choose the inference procedure from the design, X and pooled y, never the assignment.**
  - Plan: `../new_feature_plans/v1_1_0/inference_advisor.md`.
  - A new class on top of `SimulationFramework`: redraws `w` from the real design, simulates outcomes (size: `y` fixed; realistic: observed `y` as `y(0)` plus each class's own effect model; floor: shuffled `y`), runs every applicable procedure in asymptotic and randomization form, and returns size, power, coverage and CI width per procedure, plus a recommendation from a written rule, with a provenance record.
  - Two modes: before `y` (assumed baselines, worst-case size) is for planning; after `y` (pooled `y`, no treatment codes: an automated ICH E9 blind review) makes the choice.
  - Needs per-class truths in `SimulationFramework` (`make_estimand_fn` returns one scalar today), a `betaT ↔ delta_c` conversion by fitting each class to the full potential-outcome table, and a `run_all_inference(advice = )` hook that restricts the Cauchy combination to size-valid procedures.
  - Randomization CIs are off by default (reported "not assessed"); randomization tests stay in as the size-exact fallback.
  - Decided 2026-12-01 (owner): size passes unless it exceeds alpha beyond Bonferroni tolerance (exact binomial at 0.05 / K procedures); see [DECISION-v1.1.0-TODO-290a](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-290a).
  - Decided 2026-12-01 (owner): checks must catch a true size of 0.07 (coverage 0.93) with 80% power under Bonferroni; redraw counts derived from that; see [DECISION-v1.1.0-TODO-290d](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-290d).
  - Decided 2026-12-01 (owner): rank by worst-case power, shortest CI width as tie-break; see [DECISION-v1.1.0-TODO-290c](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-290c).
  - Decided 2026-12-01 (owner): coverage gate on the recommended CI only (>= nominal within Bonferroni tolerance); see [DECISION-v1.1.0-TODO-290e](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-290e).
  - Decided 2026-12-01 (owner): no rule locking; `w` is never passed, the after run makes the choice, hashes kept as optional provenance, docs cite ICH E9 blind review; see [DECISION-v1.1.0-TODO-290b](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-290b).
  - Decided 2026-12-01 (owner): all classes compete by default; ICH E9(R1) users set `cross_estimand = FALSE` and a valid estimand (checkmate); design object required; see [DECISION-v1.1.0-TODO-290f](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-290f).
  - Decided 2026-12-01 (owner): the advisor accepts only designs passed through `design_strip_w()` (stripped deep clone, inert and read-only: any other use errors); see [DECISION-v1.1.0-TODO-290g](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-290g).
  - Owner decision pending: [DECISION-v1.1.0-TODO-290h](PENDING_DECISIONS.md#DECISION-v1.1.0-TODO-290h) (form of `effects`).
  - Owner decision pending: [DECISION-v1.1.0-TODO-290i](PENDING_DECISIONS.md#DECISION-v1.1.0-TODO-290i) (replicates for the power / coverage runs).
  - Owner decision pending: [DECISION-v1.1.0-TODO-290j](PENDING_DECISIONS.md#DECISION-v1.1.0-TODO-290j) (selection settings in `advisor_rule()` or top-level).

- [x] TODO-291 (added 2026-12-01, agent, owner request; found by the v1.1.0-TODO-276 docs agents): **Wald p-values at a nonzero `delta`: 10 code paths refuse it, and what they do depends on the assertions switch.**
  - The 9 paths below test `if (delta == 0)` and call `compute_z_or_t_two_sided_pval_from_s_and_df(delta)`. That helper already computes `(beta_hat_T - delta) / s_beta_hat_T` (`inference_all_abstract_asymp.R` ~L210), so the guard buys nothing. Otherwise they `stop()` when `should_run_asserts()` is on and return a bare `NA_real_` (no classed warning, no reason) when it is off. Five of them stop with the literal message `"TO-DO"`:
    - `inference_all_abstract_mle_or_KM_summary_table.R:65` (`"TO-DO"`)
    - `inference_continuous_KK_ols_ivwc.R:75` (`"TO-DO"`)
    - `inference_mixin_kk_gee_shared.R:129` (`"TO-DO"`)
    - `inference_ordinal_KK_clmm_abstract.R:164` (`"TO-DO"`)
    - `inference_count_KK_cond_poisson.R:360`
    - `inference_all_KK_wilcox_ivwc.R:129`
    - `inference_survival_KK_lwa_cox_ivwc_abstract.R:87`
    - `inference_survival_KK_rank_regr_ivwc_abstract.R:98`
    - `inference_survival_KK_strat_cox.R:99`
  - The tenth path, `inference_survival_rmst.R:~301` (`InferenceSurvivalRestrictedMeanDiff`), also stops with `"TO-DO"`. Its delta = 0 branch computes `z = beta_hat_T / s` without `delta`, so the fix there must subtract `delta`.
  - Exported classes that reach a `"TO-DO"` stub through `compute_asymp_two_sided_pval` (inheritance scan 2026-12-01):
    - `InferenceCountPoissonKKGEE`, `InferenceIncidKKGEE`, `InferenceOrdinalKKGEE`, `InferencePropKKGEE`
    - `InferenceOrdinalKKCLMM` and its `Probit`, `Cauchit` and `Cloglog` variants
    - `InferenceSurvivalRestrictedMeanDiff`
  - The other paths reach the KK conditional-Poisson, KK stratified Cox and the legacy IVWC classes.
  - Fix: drop the `delta == 0` guard and pass `delta` to the Wald helper, on the model's estimand scale. Where a nonzero `delta` really has no meaning, refuse it the same way whether or not assertions are on: a classed error with a real message.
    - For the combined rank estimator (`InferenceAllKKWilcoxIVWC`), check that the Hodges-Lehmann shift is on the `delta` scale before enabling it.
    - Every CI method that inverts these p-values at a nonzero `delta` gains a working path too, so rerun the CI tests for these classes.
  - Additive: `delta = 0` is unchanged, and a nonzero `delta` used to error or return NA.
  - Done when: no `stop("TO-DO")` remains in `R/EDI/R`; a test calls `compute_asymp_two_sided_pval(delta = 0.3)` on each class above, with assertions on and off, and gets the same finite value both ways, equal to the Wald formula; the `@return` text that says "only `delta = 0` is supported" is updated.
  - Status 2026-12-03 (agent): fixed.
    - All 10 paths now pass `delta` to the Wald statistic. In `inference_survival_rmst.R` the statistic now subtracts `delta`; it used to ignore it.
    - Correction to the class list above: the OneLik variants (`InferenceCountKKCondPoissonOneLik`, `InferenceCountKKHurdlePoissonOneLik`, `InferenceSurvivalKKStratCoxPHOneLik`, `InferenceContinKKOLSOneLik`) already tested a nonzero `delta`.
    - The classes that changed:
      - the four KK GEE classes;
      - the four KK CLMM classes;
      - `InferenceSurvivalRestrictedMeanDiff`;
      - the legacy IVWC classes `InferenceContinKKOLSIVWC`, `InferenceAllKKWilcoxIVWC`, `InferenceCountKKHurdlePoissonIVWC`, `InferenceSurvivalKKStratCoxPHIVWC`, `InferenceSurvivalKKLWACoxPHIVWC` and `InferenceSurvivalKKRankRegrIVWC`.

      The KK GEE classes that use jackknife-Wald calibration already took their own `delta`-aware path.
    - `test-wald-pval-nonzero-delta.R` checks each class at `delta = 0.3` with assertions on and off (identical values), against the Wald formula from the cached estimate, SE and df, and checks that p = 1 at `delta` equal to the estimate. A static check bans `stop("TO-DO")`.
    - Roxygen and NEWS are updated.
    - Out of scope (they are rank tests, not Wald): the log-rank, Gehan-Wilcoxon, KM-difference log-rank, paired sign and exact Fisher tests still refuse a nonzero `delta`.

- [x] TODO-292 (added 2026-12-01, agent, owner request; found by the v1.1.0-TODO-276 docs agents; widened 2026-12-02 by the owner to one naming standard for every CI): **One naming standard for every confidence interval EDI returns, on success and on failure.**
  - Standard: every `compute_*confidence_interval()` returns a length-2 numeric vector named by `edi_ci_names(alpha)`: the lower name is `100 * alpha / 2` to 4 significant digits plus `"%"`, the upper is 100 minus the lower (`"2.5%"`, `"97.5%"` at `alpha = 0.05`; `"1.667%"`, `"98.333%"` at `alpha = 0.1 / 3`). `edi_na_ci(alpha)` is the all-`NA` case. The helper also replaces the 56 hand-written `paste0(...)` copies.
  - Survey 2026-12-02 (installed build, `alpha = 0.1`, `DesignFixedBernoulli` or KK14 data, every exported non-IVWC class):
    - Asymptotic CI: 92 of the 94 classes that returned one are named `"5%"`/`"95%"`.
    - Bootstrap, Bayesian-bootstrap and randomization CIs on OLS, Poisson, KM-diff, Wilcox and Miettinen-Nurminen are all named the same way.
    - Exceptions on the success path: `InferenceAllSimpleWilcox$compute_asymp_confidence_interval()` returns an unnamed vector.
    - Exceptions on the failure path: `inference_survival_km_diff.R:716` returns `c(lower = NA, upper = NA)`. `grep -n "return(c(NA_real_, NA_real_))" R/EDI/R/*.R` finds 25 unnamed `NA` returns, among them:
      - `InferenceIncidMiettinenNurminenRiskDiff` (`inference_incidence_miettinen_nurminen_univ.R:159`)
      - `InferenceIncidLogBinomial` score/gradient CIs (`inference_incidence_log_binomial.R:198, 205, 235, 242`)
      - `InferencePropGCompMeanDiff` (`inference_proportion_gcomp.R:1091`)
      - `InferenceAllSimpleWilcox` (`inference_all_simple_wilcox.R:149, 154, 163`)
      - the dependent-censoring bootstrap (`inference_all_abstract_non_param_boot.R:2646`)
      - the Newcombe, Zhang, Jonckheere-Terpstra, param-boot, rand-CI and CI-inversion helpers
    - Not yet surveyed: jackknife-Wald, likelihood-ratio (incl. Bartlett), score, gradient, exact, subsampling, m-out-of-n and the `rr_*` CIs; the test below covers them.
  - Three failure paths already return named `NA`s and fold into the helper:
    - `edi_log_binomial_na_ci()`
    - `helper_robust_sandwich.R:1309`
    - `inference_count_zero_augmented_poisson_abstract.R:2584`
  - Why: code that reads `ci["2.5%"]` or `rbind()`s CIs from several classes or methods gets `NA` or misaligned columns, but only for the classes and failure paths above.
  - Additive: values never change; only `names` are added or corrected (KM-diff's `lower`/`upper` on failure becomes the percent names).
  - Done when:
    - every `compute_*confidence_interval` method of every exported class names its result with the shared helper, on success and failure;
    - a test calls every CI method of every exported class at `alpha = 0.1` (B small), on data where it succeeds and, where one can be built, on data where it fails, and asserts `names(ci) == c("5%", "95%")`;
    - the `@return` templates (`return-asymp-confidence-interval` and the per-class texts) say the names are always present.
  - Decided 2026-12-02 (owner): (a) percent names everywhere, 4 significant digits; see [DECISION-v1.1.0-TODO-292](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-292).
  - Status 2026-12-02 (agent): implemented; committed by the owner in `ff2f364f` and `9c9d99aa`.
    - `edi_ci_names()` / `edi_na_ci()` / `edi_name_ci()` are in `R/EDI/R/helper_bootstrap_ci.R`. All 56 hand-built name sites and about 75 unnamed-`NA` returns now use them.
    - Also named:
      - the Wilcoxon success path;
      - the Bartlett approx/exact CIs;
      - the base likelihood-ratio, score and gradient CIs;
      - the exact CIs (Zhang);
      - the dependent-censoring bootstrap.
    - A one-off sweep called every `compute_*confidence_interval` of every exported class at `alpha = 0.1` (`load_all(compile = FALSE)`, n = 60 Bernoulli or KK14). Before the fix: 865 named, 50 unnamed, 390 refusals. After: 0 unnamed on the 41 affected classes.
    - `test-confidence-interval-names.R` checks:
      - the naming rule;
      - a static ban on hand-built names and unnamed `NA` returns;
      - representative classes on success and failure paths.

      The full sweep is too slow for the suite (about 40 min), so it stays a one-off.
    - The shared Returns template now documents the rule.
    - Left: `test-na-result-warns-on-every-call.R` fails on `InferenceOrdinalStereotypeLogitRegr` (v1.0.7-TODO-224), which is unrelated.

- [ ] TODO-293 (added 2026-12-01, agent, owner request; from the real-data null wave of v1.1.0-TODO-271 step 1): **`InferenceCountHurdlePoisson` at very small n with heavy-tailed counts: the sandwich Wald test is still anti-conservative, and the robust score / LR / gradient tests cannot reject.**
  - Data: `polyps` `number3m`, n = 22, Bernoulli redraws of w (sharp null), 200 redraws. The outcome has no zeros, so the hurdle part is separated on every redraw.
  - Fixed separately (2026-12-01, commit 61a7affb): the Wald SE had silently fallen back to the model-based Poisson SE when the full sandwich was degenerate. `zero_augmented_hurdle_count_block_sandwich_se()` (`inference_count_zero_augmented_poisson_abstract.R`) now computes the count block of the sandwich on its own. Wald size went from 0.94 to 0.26 (`~1`) and from 0.705 to 0.255 (`~.`).
  - Left: 0.26 is still far above 0.05. It is HC0 with one extreme count (347) at n = 22. The robust score / LR / gradient statistics are bounded: their minimum p over 200 redraws is 0.087 / 0.074 / 0.050 (`~1`), and on one redraw the robust score p never drops below 0.07 for any delta in [-3, 6]. Test inversion then finds no finite bound, and the CI falls back to the Wald CI (100% of `~1` redraws, 59-98% with `~.`) with an `edi_lik_test_wald_fallback` warning.
  - Options: an HC-type small-sample correction (HC2 / HC3) for the sandwich; or return an unbounded / NA interval with a reason, instead of the Wald fallback, when robust inversion fails.
  - Extends the n = 50 caveat of [DECISION-v1.1.0-TODO-174](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-174); related to v1.1.0-TODO-174.
  - Done when: on the `polyps` null redraws the Wald size is within the binomial band of 0.05, or the class documents the small-n limitation and the CIs no longer silently fall back to a too-narrow Wald interval.

- [ ] ~~TODO-192~~ **→ moved 2026-11-10 to `release_v1_0_7.md → TODO-9`** (owner approval of the v1.0.6 triage): Realistic proportion data for `tune_EDI_for_this_machine()`.

- [ ] TODO-294 (added 2026-12-01, agent, owner request; supersedes v1.1.0-TODO-17b; unblocks v1.1.0-TODO-289): **HC0-HC5 sandwich standard errors for every applicable inference class.**
  - Plan: `../new_feature_plans/v1_1_0/hc_sandwich_standard_errors_all_classes.md`.
  - Today no class lets the user choose its treatment SE: HC2 is hard-wired in `InferenceContinLin` and the KK OLS fits, HC0 in risk difference, modified/robust Poisson, G-computation and the GEE classes, and HC3/HC4/HC4m/HC5 exist nowhere. `InferenceContinOLS` reports the homoskedastic SE, and `InferenceCountZeroInflatedNegBin`'s sandwich silently falls back to the model vcov.
  - Adds `se_type = NULL | "classical" | "HC0" | "HC1" | "HC2" | "HC3" | "HC4" | "HC4m" | "HC5"` (and `"CR0"`-`"CR3"` on cluster designs) by tier: linear classes (exact hat matrix) and GLMs (weighted hat matrix) get all seven HC types; likelihood / M-estimator classes without a hat matrix (beta, ZOIB, hurdle, ZI, ordinal, robust regression, Weibull, Cox) get HC0/HC1; KK pair-level classes get the CR analogues; random-effects, quantile, rank, design-based, closed-form 2x2 and exact classes refuse it. One C++ meat engine; parity with `sandwich::vcovHC` / `vcovCL` / `clubSandwich`.
  - Done when: every tier 1-4 class matches `sandwich` for each offered type, `se_type = NULL` reproduces the current golden outputs, unsupported types refuse with a reason, and the studentized-randomization harness shows HC2/HC3 at or below 0.05 + MC error on the count and proportion cells where HC0 was 0.09-0.105.
  - Decided 2026-12-02 (owner): switch the Wald default to HC2 + BM df / HC2 / HC1 / CR2 (else CR1, t(G − 1)) in v1.1.0; see [DECISION-v1.1.0-TODO-294](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-294).
  - Decided 2026-12-03 (owner): both GLM CR2 forms, `CR2a` (whitened) and `CR2b` (clubSandwich; `CR2` = alias); see [DECISION-v1.1.0-TODO-294a](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-294a).
  - Decided 2026-12-03 (owner): both CR2 df, `bell_mccaffrey` (BM, default) and `imbens_kolesar` (Imbens–Kolesár); see [DECISION-v1.1.0-TODO-294b](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-294b).
  - Decided 2026-12-03 (owner): all-zero I − H_gg block contributes zero, counted in `summary()`; see [DECISION-v1.1.0-TODO-294c](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-294c).
  - Decided 2026-12-04 (owner): robust variance by default wherever a class can compute it, incl. `edi_asymp(variance = "auto")` → robust where supported and calibrated at small n (plan TODO-25); see [DECISION-v1.1.0-TODO-294d](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-294d).
  - Decided 2026-12-06 (owner): follow the plan, a numeric / normal df is accepted with any `se` incl. `"class_default"`; see [DECISION-v1.1.0-TODO-294g](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-294g).
  - Decided 2026-12-06 (owner): (a), the seven hard-wired-HC classes accept only `"class_default"` until their tier ships; see [DECISION-v1.1.0-TODO-294h](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-294h).
  - Decided 2026-12-06 (owner): (b), boundary MLE gives NA for every sandwich / classical `se` on both constrained-binomial classes; see [DECISION-v1.1.0-TODO-294l](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-294l).
  - Decided 2026-12-06 (owner): (b), `se = "classical"` on PropGCompMeanDiff scaled by the Pearson dispersion (C++); see [DECISION-v1.1.0-TODO-294k](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-294k).
  - Decided 2026-12-06 (owner): explicit df with the class's own SE: log-scale interval on the two risk-ratio classes, plain Wald accepted elsewhere; see [DECISION-v1.1.0-TODO-294j](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-294j).
  - Decided 2026-12-06 (owner): jackknife SE with an explicit df on the two risk-ratio classes uses the log scale; see [DECISION-v1.1.0-TODO-294o](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-294o).
  - Decided 2026-12-11 (owner): (b) identity-binomial: treatment-only fits exempt from the boundary NA for every SE type, as for the own Wald; see [DECISION-v1.1.0-TODO-294p](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-294p).
  - Decided 2026-12-11 (owner): (a) identity-binomial boundary NA on both estimands; see [DECISION-v1.1.0-TODO-294q](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-294q).
  - Decided 2026-12-11 (owner): (a) skip model-based fallbacks when φ̂ is missing (stale builds); see [DECISION-v1.1.0-TODO-294r](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-294r).
  - Decided 2026-12-11 (owner): (b) withhold the Wald fallback for every likelihood CI on log-binomial at a boundary MLE; see [DECISION-v1.1.0-TODO-294s](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-294s).
  - Decided 2026-12-06 (owner): `nuisance` hidden from the printed spec at its default; see [DECISION-v1.1.0-TODO-294m](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-294m).
  - Decided 2026-12-06 (owner): NegBin HC1 k = p with θ held fixed, p + 1 with `nuisance = "estimated"`; see [DECISION-v1.1.0-TODO-294n](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-294n).
  - Decided 2026-12-06 (owner): (a), jackknife with an explicit df keeps its bias-corrected centre; see [DECISION-v1.1.0-TODO-294i](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-294i).
  - Decided 2026-12-24 (owner): split: `InferenceCountKKGLMM` defaults to max(model SE, one-step jackknife) again; KK conditional Poisson and hurdle Poisson keep CR1 + t(G - 1); see [DECISION-v1.1.0-TODO-294ak](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-294ak).
  - 2026-12-24 (agent; EDI 1.0.7 built 2026-12-24 12:53 UTC, with the checkout's R sources loaded over it): built
    DECISION-v1.1.0-TODO-294ak. `InferenceCountKKGLMM`'s registry entry has no `cr_type_default`, so `edi_wald()`, the suite's se
    row, the help and studentized `se = "auto"` all use its own SE with the normal reference. Fresh KK14 data, n = 100, null and
    0.35 pooled, 220 fits per cell, misses of the nominal 95% interval: SD 2, 8 (3.6%, exact 95% interval 1.6 to 7.0) against 19
    (8.6%, 5.3 to 13.2) for CR1 on the same data; SD 0.7, 11 (5.0%, 2.5 to 8.8) against 14 (6.4%). With the earlier run, CR1
    missed 56 of 488 at SD 2. The studentized bootstrap divided the replicates by the model SE but the observed estimate by the
    larger SE; the replicates now use the larger SE too. The other two classes still mix them under an explicit
    `se = "class_default"`. The unified API goldens for this class and `InferenceOrdinalKKGLMM` need a recapture after the next build.

<a id="todo-295"></a>

- [x] TODO-295 (added 2026-12-01, agent, owner request; from calibration campaign 2026-11-15-e36c7710): **`InferenceAllSimpleMeanDiffPooledVar`
  on counts at prob_T 0.2: the pooled-variance Wald CI undercovers at power80.**
  - Symptom: Fixed:Bernoulli@0.2, n = 200, power80, count, Wald coverage 0.908 for both `~.` and `~1` (the class ignores
    covariates, so it is one cell twice) on 500 screening replicates and 0.925 on 5,000 confirmation replicates, against
    level 0.95 (rule `rate_check`: its convergence verdict is `slower`).
  - Suspected cause: the Behrens-Fisher case. At power80 the treated arm's count mean, and so its variance, is higher,
    while the treated arm is the small one (about 40 of 200); the pooled variance is weighted toward the control arm and
    understates the SE of the difference. The Welch-type `InferenceAllSimpleAverageDiff` gives 0.928 on the same cell
    (held to 0.90, so it passes). Not a code bug: the equal-variance assumption is what the class is.
  - Fix (candidates): say in the class roxygen that the pooled SE is anti-conservative under unequal allocation with
    unequal arm variances and point to `InferenceAllSimpleAverageDiff`; or, with v1.1.0-TODO-294, offer an HC SE.
  - Accepted rows: 2 coverage rows (effect power80) in `R/dev_tests/calibration/calibration_study_accepted.csv` cite
    this TODO.
  - Done when: documented (or an HC option added) and the accepted rows either pruned or kept citing the documentation.
  - Status 2026-12-02 (agent, uncommitted): documented; the accepted-row wording is with the owner. No code change, no
    calibration run (the TODO's 5,000-replicate confirmation already measures the cell).
    - Class roxygen (`R/EDI/R/inference_all_simple_mean_diff_pooled_var.R`) and `man/InferenceAllSimpleMeanDiffPooledVar.Rd`
      (hand-synced, `tools::checkRd` gives the same 3 pre-existing non-ASCII notes as HEAD): the description now says
      which way the error goes (the pooled variance is weighted toward the larger arm, so a smaller arm with the larger
      variance makes the SE too small and the Wald CI undercover, at any n; the reverse is conservative; equal arms
      coincide to first order), gives the measured example (counts, prob_T 0.2, n = 200, coverage 0.925 on 5,000 data
      sets against 0.95), and points to `InferenceAllSimpleAverageDiff`.
    - HC note: checked numerically (Fixed:Bernoulli@0.2 count data, n = 60) that `InferenceAllSimpleAverageDiff`'s
      Welch SE sqrt(s_T^2/n_T + s_C^2/n_C) equals the HC2 sandwich SE of the OLS of y on (1, w) to all printed digits
      (0.7899917 both), and this class's pooled SE equals that regression's classical SE (0.5734757). The docs now say
      so: `InferenceAllSimpleAverageDiff` already is this class's heteroskedasticity-robust counterpart. So an HC
      option on this class (v1.1.0-TODO-294, which lists it in tier 1) adds nothing a user cannot get today, and the
      accepted cells stay failing at this class's default whatever DECISION-v1.1.0-TODO-294 rules.
    - Not ticked: the two accepted rows (`calibration_study_accepted.csv`, count Fixed:Bernoulli@0.2 n = 200 power80
      coverage, `~.` and `~1`, level 0.865) cite this TODO and the Behrens-Fisher cause, not the documentation; changing
      their wording (or the TODO they cite) is the owner's call.
  - Decided 2026-12-04 (owner): (a) keep the pooled SE, inherent and documented; rows reworded, TODO ticked; the class is an exception to the TODO-294 tier-1 HC2 default; see [DECISION-v1.1.0-TODO-295](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-295).

## Release checklist: full comprehensive-results regeneration

<a id="todo-345"></a>

- [ ] TODO-345 (added 2026-12-23, Claude, owner request): **Regenerate the comprehensive results on the v1.1.0 release
  build, then the tables and path audits made from them.**
  - Why a full run: the current `R/dev_tests/comprehensive_tests_results_nc_1_<type>.csv` files are the v1.0.5
    regeneration (release SHA f4eb9cd2). v1.1.0 changes many defaults on purpose: robust Wald SEs (v1.1.0-TODO-294), the
    studentized resampling `se = "auto"` ([DECISION-v1.1.0-TODO-294ar](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-294ar)),
    robust score / LR tests, draw counts and exact enumeration (v1.1.0-TODO-299), the score randomization statistic
    (v1.1.0-TODO-300). Refreshing single procedures would mix two builds, so run it once, after the last such change.
  - Gate: a complete local regeneration or a complete cloud campaign, whichever finishes first
    ([DECISION-v1.1.0-TODO-194a](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-194a)); 50 reps, every class complete. The
    calibration campaign is a separate x.y.0 gate (`release.md`).
  - Model: v1.0.5's runbook and its results, `release_v1_0_5.md`, "Checklist", steps 0-5 (that run: 2 waves, about 4-5
    days on the 48-core machine).
  - Who: O = owner, A = an agent may do it. `$R` = a clean clone at the release commit; `$W` = a work directory outside
    it (`export R W`).

  **1. Before the freeze**
  - [ ] (O/A) Every open TODO that changes a result in `R/EDI` has landed or is deferred by name. Known ones: the
    rest of v1.1.0-TODO-294 (plan TODO-10, TODO-25), v1.1.0-TODO-289, v1.1.0-TODO-300, v1.1.0-TODO-316.
  - [ ] (O/A) v1.1.0-TODO-344 (`InferenceCountHurdleNegBin` 10-250x slower, some intervals effectively hang) is fixed;
    otherwise its calls fill the run with timeouts.
  - [ ] (A) `comprehensive_tests.R` runs on the release API: one rep of a few cases per response type gives no
    unexpected errors, and the slow-path rules still match the new defaults' cost.
  - [ ] (A) Time estimate: `R/dev_tests/cloud/comprehensive_study_costs.csv` dates from 2026-11-14, before the new
    draw counts. It decides job order and the ETA, not correctness. Rebuild it from the v1.0.5 rows with
    `build_comprehensive_study_costs.R <results-dir> <out.csv>`, and compare it with the smoke run's times.

  **2. Freeze and build** (O; the 48-core machine; a full compile)
  - [ ] Pick the release commit `$SHA`; no `R/EDI` or harness commit reaches the release after it.
  - [ ] Build from a clean clone and record the build:

        git clone <EDI remote> $R && cd $R && git checkout --detach $SHA && git status --porcelain   # prints nothing
        Rscript R/dev_tests/install_comprehensive_tests_deps.R
        R CMD INSTALL --preclean R/EDI
        mkdir -p $W/c; { git rev-parse HEAD; sha256sum "$(Rscript -e 'cat(system.file("libs","EDI.so",package="EDI"))')"; } | tee $W/build.txt

  - [ ] Do not reinstall EDI on that machine until step 4 is done: a new `EDI.so` breaks the provenance check.

  **3. Run the waves** (O; inside `tmux`; nothing else heavy on the machine, no benchmarks)
  - [ ] Repeat with `N` = 1, 2, ... until the planner prints `remaining_pieces=0`. Wave 1 also finds classes missing from
    the cost table; later waves run them. `-P` = cores minus one. Watch `free -g` in the first minutes.

        cd $R; export OMP_NUM_THREADS=1 MKL_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 NOT_CRAN=true
        Rscript R/dev_tests/cloud/plan_comprehensive_study.R --costs R/dev_tests/cloud/comprehensive_study_costs.csv \
          --discovered $W/c/discovered.csv --ledger $W/c/ledger.csv --reps 50 --wave-size 100000 --procs 1 --speed 1 \
          --out-plan $W/plan-$N.csv --out-matrix $W/matrix-$N.json | tee $W/planner-$N.out
        NJOBS=$(sed -n 's/^jobs=//p' $W/planner-$N.out)
        seq 1 $NJOBS | xargs -P 47 -I{} Rscript R/dev_tests/cloud/run_comprehensive_shard.R --plan $W/plan-$N.csv \
          --job {} --out-dir $W/wave-$N/{} --reps 50 --deadline-minutes 100000 --repo $R > $W/wave-$N.log 2>&1
        Rscript R/dev_tests/cloud/merge_comprehensive_study_wave.R --wave-dir $W/wave-$N --plan $W/plan-$N.csv \
          --campaign-dir $W/c --wave $N

  - [ ] If the same calls fail in every wave, read `$W/wave-N/*/*/log.txt` instead of starting another wave.

  **4. Join and check** (O runs, A may read the output)
  - [ ] Join: `mkdir -p $W/results && Rscript R/dev_tests/cloud/finalize_comprehensive_study.R --campaign-dir $W/c
    --results-dir $W/results`. Passed when `$W/c/audit/rep_variation.count` is 0 and all six response types are there.
  - [ ] Provenance and completeness: the two `Rscript -e` commands of `release_v1_0_5.md` step 3(c). Passed when there is
    one DLL hash, equal to `$W/build.txt`, one `checkout_head` = `$SHA`, no dirty-tree entry, and every class reaches rep 50.
  - [ ] Results audit:

        cp R/dev_tests/comprehensive_results_audit_baseline.csv $W/results/
        EDI_COMPREHENSIVE_RESULTS_DIR=$W/results Rscript R/dev_tests/audit_comprehensive_results.R --force

    Expect many new findings, because the defaults moved (v1.0.5 had 1,534). Passed when each is fixed, has a TODO,
    or is accepted by the owner. `--write-baseline` needs the owner's approval.

  **5. Install the rows and rebuild the tables** (O; in `$R`, only after step 4 passes)
  - [ ] Copy the six `$W/results/comprehensive_tests_results_nc_1_<type>.csv` files and
    `comprehensive_coverage_attempt_summary.csv` into `R/dev_tests/`. Keep no other unfiltered
    `comprehensive_tests_results_nc_*.csv` there: some readers pool them and would count rows twice.
  - [ ] `( cd R && Rscript dev_tests/analyze_comprehensive_tests.R )` (size, power, coverage, MSE; needs `pacman`).
  - [ ] `Rscript R/dev_tests/na_audit_gate.R digest`
  - [ ] `Rscript R/dev_tests/prune_stale_result_rows.R` (dry run). Passed when it reports no stale rows.

  **6. Path audits** (O; same machine and build)
  - [ ] Generate and compare as in `release.md`, "Path audits". Passed when `RESULT: PASS` and `gen.log` has no
    `path_audits: could not ...`. Intentional changes go in `path_audits_regression_allowlist.csv`, each with its reason.
  - [ ] Copy `path_audits.html` and `path_audits_nonestimability_defaults.csv` into `R/dev_tests/`.

  **7. Bring back and commit**
  - [ ] (O) Copy to the workstation: the six CSVs (gitignored, never committed), the tables and reports of steps 4-6, and
    `$W/provenance.tar.xz` (the `.provenance-*.rds` sidecars and `$W/c/logs/`).
  - [ ] (O/A) Commit only the tables and reports: `comprehensive_tests_{size,power,coverage,mse}.csv`, the coverage
    attempt summary, `comprehensive_suite_na_audit.csv`, the audit baseline if approved, and the two path-audit files.
  - [ ] (A) Rebuild `comprehensive_study_costs.csv` from the new rows for the next release.
  - [ ] Then run the benchmarks (`release.md`), never during step 3.

  **Cloud alternative:** `gh workflow run comprehensive-study.yml -f sha=$SHA`. It replaces steps 2-4 and runs its own path
  audits. Estimated 6-8 days when planned for v1.0.5 (unverified), and its waves queue behind the calibration study's. Fix it
  first: its latest run (46584651552, 2026-12-01) failed in "Upload rows and logs to the campaign's prerelease"; the cause
  has not been looked into. Bringing the rows back: `release_v1_0_5.md`, "Investigation answers", item 2. Its provenance
  sidecars are not published.

  - Done when: steps 1-7 are ticked (or the cloud campaign completed and its rows, tables and path audits are in), and
    this entry records the release SHA, the `EDI.so` hash, the row counts and the audit results.

## Standing constraints

All of `_master.md`'s standing constraints apply unchanged (update
`R/EDI/vignettes/extending-edi.Rmd` — which replaced `extending-edi-r6.md`
on 2026-08-23 — on any extension-contract change; new kernels follow
the SEXP/RcppEigen conventions including unity-build group membership; new
classes go through `define_inference_class()`/`define_design_class()`; tick
TODOs in owning plans). Additionally, everything in this release must be
**additive**: default behavior with no new switches set must reproduce
1.0.0 results — since 2026-10-15 (owner decision D2) under the
numerical-equivalence rule in
`../new_feature_plans/v1_1_0/cross_platform_reproducibility.md → Release-to-release
equivalence`, no longer bit-for-bit — except where a plan explicitly documents a
default change (currently TODO-11's class deletion, pending its
deprecation decision; the exact-null, small-n exact and Zhang-kernel default changes formerly listed here (TODO-40, -41, -45) moved to `release_v1_2_0.md → TODO-24, -25, -29` and are restated there; and TODO-48's reproducibility work, whose TODO-3 tie tolerance changes p-values only where a tie was resolved by rounding, its plan's TODO-3, documented when it lands, and its plan's TODO-6 tie-tolerant optimizer comparisons, if measurement adopts them, which change seed-pinned draws of the optimizer designs once; and TODO-50's algorithm-audit items that move results beyond the equivalence tiers because the old algorithm was inaccurate (clamped normal tails, the 19-point φ grid, Monte Carlo CMH variance), documented per item when it lands; its derivative, start and NPMLE changes need no exception when they land inside the iterative-solver tier). TODO-4b is narrowed to measurement infrastructure
only in this release (`performance_profiling_and_upgrades.md →
TODO-132..135, 175`, all infrastructure-only, no gate needed); the
result-changing performance items formerly gated here
(`→ TODO-137/149/153/156`, each requiring opt-in or a documented default
change with re-justified equivalence tolerances) moved with the rest of
TODO-4b's remainder to `release_v1_2_0.md → TODO-11` on 2026-09-06 — that
file's own standing constraints restate this gate. TODO-9b's
`qubo_backend` defaults to `"none"`, which must reproduce 1.0.0's MILP → SA
results (allocations exact, per the equivalence rule); every external backend is opt-in and falls back to the
classical solver with a warning, never silently.

- [ ] TODO-157 (added 2026-10-25, owner decision at G4-C R4A of v1.0.5):
  **RMST randomization-bootstrap: per-draw tau, and a possible
  uncensored-only CI.** v1.0.5 refuses every
  `compute_rand_bootstrap_confidence_interval*` type for
  `InferenceSurvivalRestrictedMeanDiff` (the survival shift is a log-time
  ratio, not the RMST difference). Two follow-ups:
  - Per-draw tau: with the default horizon, each null draw recomputes tau as
    the smaller arm's maximum follow-up (~10 in R4 vs ~4 observed), so the
    studentized pivot's SE is ~1.85x too large. Hold tau at the observed
    value in every draw (fast kernel `fast_survival_stats.cpp` `rmst_tau` arg
    plus the R slow path). This also affects the rand-bootstrap p-value at
    delta = 0; measure its null rejection (5% CP rule) before and after.
    Needs a rebuild.
  - Uncensored-only CI (optional): with no censoring, the RMST difference at
    a fixed tau is the mean difference of z = min(y, tau), so the sharp null
    "z shifted by delta" is invertible. It needs its own statistic (the mean
    difference of the pre-truncated z, with no re-truncation and no tau
    recompute) and an additive transform, not the log path. Validate the
    coverage with an R4-style study before enabling. The censored case stays
    refused.
  - Pointer: `release_v1_0_5.md → G4-C batch failures, R4A`.
  - **Split 2026-11-10 (owner approval of the v1.0.6 triage):** the per-draw tau half moved to `release_v1_0_7.md → TODO-2`. This TODO keeps the uncensored-only CI half only.

- [ ] TODO-158 (added 2026-10-25, owner decision): **Split
  `ObservationalDesign` into `FixedObservationalDesign` and
  `SeqOneByOneObservationalDesign`.** Today the observational family
  (`ObservationalDesign`, `ObservationalDesignBlocks`,
  `ObservationalDesignMatching`) inherits `DesignFixed`, so the whole table
  and the observed `w` arrive in one `add_all_subjects_to_experiment()` call.
  There is no way to record subjects as they arrive. The sequential family
  cannot stand in: `add_one_subject_to_experiment_and_assign()` calls the
  design's own `assign_wt()` (`design_seq_one_by_one_abstract.R:218-235`), a
  randomization step.
  - Decided 2026-10-25 (owner): all three get the `Fixed` prefix and stay fixed designs; see [DECISION-v1.1.0-TODO-158](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-158).
  - Rename: `ObservationalDesign` → `FixedObservationalDesign`,
    `ObservationalDesignBlocks` → `FixedObservationalDesignBlocks`,
    `ObservationalDesignMatching` → `FixedObservationalDesignMatching`. Keep
    each old name as a deprecated alias for one release (warn once, same
    class object). Update the registry entries, docs, examples, tests and
    NEWS under the new names.
  - New: `SeqOneByOneObservationalDesign`, inheriting the sequential
    one-by-one base. It exposes a recording method,
    `add_one_subject(x_new, w_new)`, that stores the externally observed `w`
    with no draw, and a matching hook for `y`. `assign_wt()` errors with a
    clear message.
  - Capability flags: both classes answer FALSE to `supports_randomization_draw()`
    and `supports_resampling_replay()` (and keep the existing
    `supports_resampling()` behavior), so randomization and
    bootstrap-randomization inference stay blocked and asymptotic,
    nonparametric-bootstrap and Bayesian-bootstrap inference work unchanged.
  - Touch points to check first: `design_class_registry.R:81-83` (the
    `"none"` entries), `inference_all_abstract.R:~115` and `~1157` (flag
    reads), `design_component_registry.R`, `inference_suite.R`,
    `simulations_framework.R`, and the sequential evolving-schema tests,
    which may assume sequential means randomized. Run `trail callers` on
    `ObservationalDesign` with `--depth all` before editing. Also check the
    `InferenceKK*` classes, which may assume a sequential KK design.
  - Tests: a sequential-observational design fed the same rows as the fixed
    one gives identical asymptotic estimates and SEs; every randomization
    method errors with the standard message; the deprecated alias works and
    warns once; add the new class to the wiring and registry gates.
  - Out of scope: streaming or warm-start refits (separate decision).
- [ ] TODO-159 (added 2026-10-25, owner decision at G4-C R1 of v1.0.5):
  **Cloglog ordinal: anti-conservative likelihood tests at `~.`, and a
  conservative parametric-bootstrap p-value.** v1.0.5 null study
  (`InferenceOrdinalCloglogRegr`, Bernoulli, `diamonds`, beta_T = 0, 500 null
  datasets per cell, B = 151; rows in `~/edi_regen/r1_todo16_pboot_20261025T071458Z/`):
  - LR-bootstrap at `~.`: 41/499 = 8.2% (CP 6.0-11.0%). It still rejects too
    often, but less than the direct LR test (12.0%). That fits the known
    limitation already recorded for `~.` with many covariates (before 1.0.5
    all five model-based tests rejected 16% at `~.`, 6% at `~1`). `~1` is
    calibrated (5.2%). Bartlett at `~.` is 54/499 = 10.8% (CP 8.2-13.9%; `~1`
    5.6%), so the correction barely helps there
    (`~/edi_regen/r1_todo16_bartlett_20261025T150308Z/`).
  - Parametric bootstrap (`compute_param_bootstrap_pval()`) is too
    conservative: 14/500 = 2.8% at `~1`, 3/499 = 0.6% at `~.`. It won't
    produce false positives, but it will miss real effects. Look into why
    (null-distribution width; centering of the bootstrap statistic; whether
    it is a test of `delta = 0` on the right scale), then fix or document.
  - Also measure power at beta_T = 0.5 for both, and the small-n `~.`
    excess at a larger n (the R1 re-scope gated only `~1`).
  - Documented in v1.0.5: NEWS "Known limitations" and the
    `InferenceOrdinalCloglogRegr` Details.
  - **Triage 2026-11-10:** `release_v1_0_7.md → TODO-10` checks this first; a bug found there moves the fix to v1.0.6, otherwise it stays here.
  - **Triage 2026-12-01 (agent, v1.0.7-TODO-10):** no centring or scale bug at delta = 0, but a sign bug for delta != 0 (new v1.0.7-TODO-216, fixed). Check: installed EDI, calibration ordinal DGP, `DesignFixedBernoulli`, 500 null reps, B = 99 (`cloglog_pboot.R` in the session scratchpad). Parametric-bootstrap size is 3.6% (`~.`) / 4.0% (`~1`) at n = 200 and 1.2% / 1.2% at n = 50, against Wald 4.6-5.6%. The replicate sd equals sd(estimate) (n = 200: 0.179 vs 0.179; n = 50: 0.408 vs 0.399) and the replicate mean sits at the estimate (shift < 0.005). The conservatism at n = 200 is the Monte Carlo ceiling of the +1 p-value with a strict `<`: 2(1 + k) / (B + 1) < 0.05 needs k <= 1 / 2 / 3 at B = 99 / 151 / 199, so the size cannot exceed about 4%. The 1.2% at n = 50 (0.6% at `~.` on diamonds in the original study) is a small-sample tail effect. Bug found on the way: `compute_param_bootstrap_estimate()` / `_confidence_interval()` read the native (negated) slope, so the estimate came back negated (+0.108 -> -0.110), the CI mirrored, and `compute_param_bootstrap_pval(delta)` tested -delta (p(delta = estimate) = 0.23, p(-estimate) = 0.99). A sweep of every class with the parametric-bootstrap estimate found no other sign flip. The LR `~.` excess was not rechecked. Placement: the conservatism stays here (document it, or use B with alpha (B + 1) / 2 not an integer); the sign fix is v1.0.7-TODO-216.

- [ ] TODO-193 (added 2026-11-10, owner): **Native C++ tests for this release's core additions.**
  - Plan: `../new_feature_plans/v1_1_0/native_cpp_tests_v1_1_0.md`, the follow-on to `release_v1_0_7.md` TODO-12.
  - Every C++ addition to the `EDI_CORE_ONLY` core in this release lands with its `cpp_tests/` target in the same
    change.
  - Each target builds from a minimal source subset (the CLAUDE.md whitelist).

- [x] TODO-194 (added 2026-11-13, owner; built and closed 2026-11-14 by owner request): **Run `comprehensive_tests.R` in the cloud after each calibration campaign.**
  - Built 2026-11-14: `.github/workflows/comprehensive-study.yml` + `R/dev_tests/cloud/`, dispatched by calibration's last
    wave; see the plan's Status block for what differs from the design. Not yet run on GitHub: the first campaign is the
    real check (runtime, runner speed vs local, audit results vs the local baseline).
  - Plan: `../new_feature_plans/v1_1_0/comprehensive_tests_cloud_campaign.md`.
  - Why: the calibration study simulates its data; `comprehensive_tests.R` is the only harness on real covariates,
    and it runs only on the owner's machine, with gitignored results.
  - The calibration campaign's last wave dispatches a `comprehensive-study.yml` campaign at the same commit, on
    free hosted runners, published under `comprehensive/<campaign>/` on the `calibration-results` branch.
  - Never a required check; not part of the pre-push hook.
  - Raw rows and logs are published xz-compressed on the results branch (about 20x and 29x, measured 2026-11-13).
  - Decided 2026-11-13 (owner): path-audit gate is a complete cloud campaign or local regeneration, whichever finishes first; see [DECISION-v1.1.0-TODO-194a](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-194a).
  - Decided 2026-11-13 (owner): 50 reps; see [DECISION-v1.1.0-TODO-194b](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-194b).
  - The final wave regenerates the path audits and runs `compare_path_audits.R` against the campaign's commit;
    that script's fixed 2-point tolerance becomes an FDR-controlled exact test (plan Design 5, Phase 3b).
  - Start with the plan's Phase 0 (measure cost and compressed sizes).
  - Done when: the plan's Phase 6 (first full campaign compared with the local baseline) is ticked.

- [ ] TODO-195 (added 2026-11-13, owner): **Weekly benchmark regression check on GitHub-hosted runners.**
  - Plan: `../new_feature_plans/v1_1_0/weekly_benchmark_regression_check.md`.
  - Weekly, compares the last successfully benchmarked commit with `main`, timing both on the same runner in
    alternating order, and fails only on a slowdown seen in both comparisons and not in the allowlist.
  - Owner rules: no published results (pass/fail, log and step summary only); fail only on a commit-to-commit
    regression; skip when no functional R or C++ line changed.
  - Does not replace the release gate G2 benchmark regeneration.
  - Implemented 2026-11-14 as a nightly job (`.github/workflows/nightly.yml`, `bench-build`/`bench`), baseline = newest
    release tag; see the plan's header for the differences from its weekly design.
  - Done when: the plan's Phase 4 (a known speedup or slowdown is detected in the right direction) is ticked.
- [ ] TODO-196 (added 2026-11-17, agent, owner approved; from the algorithm-research triage of run 43925959437, finding
  `adjacent-cat-cr-logit-mle#43925959437.1`, see `audits/research_triage_drafts.md`): **Pattern-compressed
  (count-weighted) likelihood for adjacent-category and continuation-ratio fits**
  - Add a grouped path to AdjacentCategoryLogitNegLogLik/hessian (fast_adjacent_category_logit.cpp) and route CR through
    fast_continuation_ratio_regression_weighted_cpp with pattern counts when distinct (x, y) rows G < n/2. Benchmark
    against the current path on treatment-only and one-binary-covariate designs, n in {50, 200, 1000, 2000}, K in {3,
    5, 7}, timing one randomization CI and one parametric-bootstrap run.
  - Done when: >= 1.5x on the treatment-only rows with b, ssq_b_1 and neg_loglik equal within 1e-10 and no fallback
    change for continuous X; or closed with the numbers.
- [ ] TODO-197 (added 2026-11-17, agent, owner approved; from the algorithm-research triage of run 43925959437, finding
  `beta-regression-mle#43925959437.1`, see `audits/research_triage_drafts.md`): **ZOIB Bayesian-bootstrap replicates:
  fast_beta_regression_weighted_cpp instead of formula betareg()**
  - In inference_proportion_zero_one_inflated_beta.R compute_estimate_with_bootstrap_weights, replace betareg::betareg
    (keep it and lm.wfit as fallbacks) with fast_beta_regression_weighted_cpp on the interior rows. Benchmark one
    Bayesian-bootstrap CI (B = 1000) at n in {100, 500, 2000}, p in {1, 5}, old vs new.
  - Done when: >= 1.5x on the CI with every replicate beta_hat_T within 1e-6 of betareg's on the same weights (and
    fallback rate not higher); or closed with the numbers.
- [ ] TODO-198 (added 2026-11-17, agent, owner approved; from the algorithm-research triage of run 43925959437, finding
  `binary-glm-mle#43925959437.1`, see `audits/research_triage_drafts.md`): **fast_logistic_regression[_with_var]
  wrappers: decide lbfgs vs irls default**
  - First confirm whether the "lbfgs" default at helper_glm_fit.R:852/923 is intentional. If not, A/B irls vs lbfgs on
    the wrapper callers (KK21 and KK21-stepwise designs, helper_glm_fit.R:2015) at n in {50, 200, 1000}, p = 2,
    including separated fixtures: wall clock per design run and KK21 match/weight equality.
  - Done when: switched with identical KK21 assignments (or explained differences) and >= 1.5x on the wrapper calls, or
    closed with the numbers and the inventory wording fixed either way.
- [ ] TODO-199 (added 2026-11-17, agent, owner approved; from the algorithm-research triage of run 43925959437, finding
  `blocking-partition#43925959437.2`, see `audits/research_triage_drafts.md`): **DesignFixedOptimalBlocks: nonbimatch
  fast path when n == 2B**
  - In design_fixed_optimal_blocks.R solve_optimal_blocks, dispatch n == 2B to nbpMatching::nonbimatch on D (offset
    negatives) and convert pairs to block ids. Compare with the MILP at n in {8, 12, 16} (B = n/2) on euclidean, mahal
    and a custom dist.
  - Done when: objective equal to the MILP's within the nonbimatch integer-scaling tolerance on every fixture and >=
    1.5x per solve; or closed with the numbers.
- [x] TODO-200 (added 2026-11-17, agent, owner approved; from the algorithm-research triage of run 43925959437, finding
  `conditional-logit-matched-fit#43925959437.1`, see `audits/research_triage_drafts.md`): **Clogit reservoir logit:
  fast_logistic_regression_weighted_cpp with fixed_idx instead of glm.fit**
  - Replace both glm.fit calls in fit_clogit_reservoir_logit (full fit, Bayesian-bootstrap replicate and fixed-delta
    null refit) with fast_logistic_regression_weighted_cpp, fixing the treatment coordinate via
    fixed_idx/fixed_values, keeping glm.fit as a fallback and preserving the aliased-column drop. Benchmark one
    bootstrap CI and one LR CI inversion at KK sizes n in {50, 200, 1000}.
  - Done when: >= 1.5x with params and neg_loglik within 1e-6 of glm.fit on fixtures (incl. separated/aliased ones); or
    closed with the numbers.
  - Done 2026-12-14: both `InferenceIncidKKCondLogitGLMMOneLik` and the legacy IVWC class fit the stacked rows with
    `fast_logistic_regression_cpp` / `_weighted_cpp` (`solve_clogit_reservoir_logit_native()`), with `fixed_idx` for
    null refits and `optimization_alg` honoured. glm.fit and its fallback are gone (the native path failed where glm.fit
    succeeded once in 7,200 stress fits, on a draw the class drops anyway; the reverse happened 20 times). Kernel calls
    are 3-16x faster; class-level timings are within noise except LR CIs and the bootstrap. Results move by at most
    1e-9 (OneLik) and 3.4e-7 (IVWC). Test: `test-incid-kk-cond-logit-glmm-onelik-matches-cond-logit-onelik-native-fit.R`.
  - Decided 2026-12-14 (owner): the IVWC class also moves off glm.fit; see [DECISION-v1.1.0-TODO-200c](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-200c).
  - Owner decision pending: [DECISION-v1.1.0-TODO-200a](PENDING_DECISIONS.md#DECISION-v1.1.0-TODO-200a) (which reservoir rule is right for the two KK conditional-logit OneLik classes?).
  - Owner decision pending: [DECISION-v1.1.0-TODO-200b](PENDING_DECISIONS.md#DECISION-v1.1.0-TODO-200b) (keep the Newton polish after the native L-BFGS fit, and move it into the C++ kernel?).
- [ ] TODO-201 (added 2026-11-17, agent, owner approved; from the algorithm-research triage of run 43925959437, finding
  `cox-ph-fit#43925959437.2`, see `audits/research_triage_drafts.md`): **KK strat-Cox: build the design-ladder rungs
  lazily**
  - Profile shared() in InferenceSurvivalKKStratCox over one randomization CI at n in {100, 500}, p in {2, 10}: share of
    time spent building rungs (inference_survival_KK_strat_cox.R:155-177) vs fitting. If material, generate each rung
    only after the previous fit is rejected.
  - Done when: >= 1.5x on shared() with bit-identical estimates on the KK strat-Cox fixtures; or closed with the profile
    numbers if ladder building is < 10% of shared().
- [ ] TODO-202 (added 2026-11-17, agent, owner approved; from the algorithm-research triage of run 43925959437, finding
  `cumulative-link-ordinal-mle#43925959437.1`, see `audits/research_triage_drafts.md`): **Weighted native kernels for
  the ordinal bootstrap surrogate (replace per-draw MASS::polr)**
  - Add a weights argument to fast_ordinal_{probit,cloglog}_regression_cpp (FixedOrdinalRegression already supports it)
    and route weighted_ordinal_bootstrap_surrogate_fit (globals.R:177) through the weighted C++ kernels for logistic,
    probit and cloglog, warm-started from the full-data fit; keep polr for cauchit (nonconcave) and as the failure
    fallback. Mind the cloglog sign convention (catalog F18, linpred_sign = 1). Benchmark per-draw time and treatment
    coefficient against the current polr path on the ordinal Bayesian-bootstrap fixtures at n in {50, 200, 1000}, K in
    {3, 5}, p in {1, 5}.
  - Done when: >= 1.5x per-draw speedup with coefficients equal to polr within 1e-6 relative (polr reltol), or closed
    with the numbers.
  - 2026-12-15 (owner request): superseded by v1.2.0-TODO-289, which removes polr entirely, cauchit and the failure
    fallback included. Close this when v1.2.0-TODO-289 is done.
- [ ] TODO-203 (added 2026-11-17, agent, owner approved; from the algorithm-research triage of run 43925959437, finding
  `cumulative-link-ordinal-mle#43925959437.5`, see `audits/research_triage_drafts.md`): **Cloglog ordinal: run the
  full-data multistart only when the primary fit fails a convergence certificate**
  - Gate .cloglog_full_data_multistart (inference_ordinal_cloglog.R:1) on a certificate of the primary fit (gradient
    norm plus PD Hessian, or the Newton decrement already used by ordinal_scale_guard.h), or replace it with a
    damped-Newton polish. A/B against the current always-on multistart on the cases that motivated it
    (test-cloglog-parametric-bootstrap-native-sign.R, test-ordinal-cloglog-lik-test-null-refit-multistart-reference.R,
    and the null-truth comprehensive rows) and time a randomization/bootstrap run at n in {50, 200, 1000}.
  - Done when: identical selected fits (NLL within 1e-8) on all those cases and >= 1.5x faster per fit, or closed with
    the numbers (keep the multistart if any case regresses).
- [ ] TODO-204 (added 2026-11-17, agent, owner approved; from the algorithm-research triage of run 43925959437, finding
  `design-matrix-preprocessing#43925959437.1`, see `audits/research_triage_drafts.md`): **Correlation-threshold design
  ladder: one cor() per call and candidates cached per dataset**
  - Add a ladder helper that drops constant columns once, computes cor() once and returns the keep-set for every
    threshold; use it at the five ladder call sites, and cache the candidate list (cox_design_candidates,
    gee_predictors_df_candidates) by covariate key so BB replicates reuse it. Test that per-rung keep-sets equal the
    current drop_highly_correlated_cols output across the test corpus. Benchmark a Bayesian-bootstrap run of the KK
    GEE and KK LWA Cox classes at n in {100, 500, 2000}, p in {5, 20}.
  - Done when: identical keep-sets and estimates and >= 1.5x end-to-end on the BB run, or closed with the numbers.
- [ ] TODO-205 (added 2026-11-17, agent, owner approved; from the algorithm-research triage of run 43925959437, finding
  `glmm-marginal-likelihood#43925959437.1`, see `audits/research_triage_drafts.md`): **Poisson GLMM: cluster-total
  (sufficient-statistic) form of the GH objective and Louis Hessian**
  - Rewrite PoissonGLMMObjective::operator(), hessian and the score/Hessian exports in fast_poisson_glmm.cpp to use
    per-group S_g, log Lambda_g (log-sum-exp) and A_g, so per-node work is O(G) and the beta blocks are one
    GEMV/crossprod with posterior-weighted e^eta; carry row weights into the group totals and reproduce the eta+b
    clamp at 700 or document its removal. A/B against the current kernel on the R8 accuracy grid (all.equal tol 1e-10
    on estimates and SEs) and time fits plus a BB run at n in {100, 500, 1000}, p in {2, 5, 10}, cluster sizes 2 and
    5, n_gh = 60.
  - Done when: >= 1.5x per fit with results equal within 1e-10, or closed with the numbers.
- [ ] TODO-206 (added 2026-11-17, agent, owner approved; from the algorithm-research triage of run 43925959437, finding
  `grouping-and-level-coding#43925959437.1`, see `audits/research_triage_drafts.md`): **KK pair weights: grouped
  aggregation instead of a per-pair which() scan in every replicate**
  - Replace the vapply/which loop in kk_pair_and_reservoir_bootstrap_weights (globals.R:276) with a rowsum-based mean
    (NA weights excluded from both sum and count) or a pair-row index cached per design, and cache the pair extraction
    in build_combined_cpoisson_data across replicates. Test pair weights equal the old ones to 1e-12. Benchmark the
    helper alone and a Bayesian-bootstrap run of InferenceContinKKOLSOneLik and the KK cond-Poisson class at n in
    {100, 1000, 5000}.
  - Done when: identical results and >= 1.5x on the helper with a measurable end-to-end share, or closed with the
    numbers.
- [ ] TODO-207 (added 2026-11-17, agent, owner approved; from the algorithm-research triage of run 43925959437, finding
  `jackknife-replicates#43925959437.1`, see `audits/research_triage_drafts.md`): **Closed-form exact jackknife for
  least-squares classes (mean difference, OLS, Lin, WLS)**
  - Add a per-class fast-path hook that computes delete-one-unit/cluster replicates by cross-product downdating
    (MacKinnon, Nielsen & Webb 2023, eq. 15), weighted for the Bayesian jackknife, falling back to the refit path (or
    non-estimable) when X'X - X_g'X_g is near-singular. Compare against the current refit jackknife and BCa on the
    continuous fixtures for unit, pair and cluster deletion at n in {50, 500, 2000}, p in {1, 5, 20}.
  - Done when: replicates equal the refit jackknife within 1e-10 relative and the jackknife/BCa call is >= 1.5x faster,
    or closed with the numbers. Coordinate with the v1.0.6 block-jackknife unit fix (SPBR) so both use the same unit
    resolver.
- [ ] TODO-208 (added 2026-11-17, agent, owner approved; from the algorithm-research triage of run 43925959437, finding
  `likelihood-tests-null-refits#43925959437.1`, see `audits/research_triage_drafts.md`): **Cloglog null refit: second
  start only when the first fails a convergence certificate**
  - In both fit_null closures of inference_ordinal_cloglog.R (:194, :240), run fit_from(full_start) only when the first
    refit is NULL, non-converged, has max|score| > tol, or a non-PD observed information. Benchmark LR/score/gradient
    CI and param-bootstrap LR p-value wall time on the existing cloglog fixtures (n = 50, 200, 1000; prob_T 0.5 and
    0.2), and count how often the second start changes neg_loglik by > 1e-8 on the current code (the fixtures that
    motivated the multistart, ordinal_cumulative_link_null_refit_multistart.md). Coordinate with release_v1_1_0.md
    TODO-159.
  - Done when: the second start never wins by > 1e-8 on certificate-passing fits and the change gives >= 1.5x on the
    null-refit-heavy paths with p-values/CIs identical within tolerance; or closed with the counts if the second start
    does win.
- [ ] TODO-209 (added 2026-11-17, agent, owner approved; from the algorithm-research triage of run 43925959437, finding
  `logrank-family-tests#43925959437.1`, see `audits/research_triage_drafts.md`): **Linear-statistic fast path for
  right-censored log-rank / Gehan-Wilcoxon randomization nulls**
  - Add compute_fast_randomization_distr to InferenceSurvivalLogRank and InferenceSurvivalGehanWilcox for right-censored
    data at delta = 0: compute pooled null scores once (Nelson-Aalen martingale residuals; Peto-Prentice weighted for
    Gehan) and evaluate all draws as one t(W) %*% m product, falling back to the current path for delta != 0 or
    general censoring. Benchmark compute_rand_two_sided_pval at n = 100, 500, 2000, r = 501 and 5001 against the
    per-draw path. Gate: estimates tolerance-equal (1e-12) to fast_logrank_stats_cpp / fast_gehan_wilcox_stats_cpp per
    draw on fixtures with ties, deaths tied with censorings, and a Bernoulli design with variable n_T. Implement
    together with the interval-censored version (release_v1_2_0.md TODO-22, audit TODO-11) if that lands first.
  - Done when: >= 1.5x with identical p-values within tolerance, or closed with the numbers.
- [ ] TODO-210 (added 2026-11-17, agent, owner approved; from the algorithm-research triage of run 43925959437, finding
  `performance-autotuning#43925959437.1`, see `audits/research_triage_drafts.md`): **Tuning harness: paired-difference
  acceptance with adaptive stopping (catalog §12 TODO-12)**
  - In local_machine_tuning_harness.R (edi_tuning_interleaved_ab / _blocked_ab / _accept_candidate), analyze per-round
    paired differences with a seeded percentile-bootstrap CI (or Wilcoxon signed-rank), accept only when the CI clears
    the 5% band, and add pairs adaptively between a minimum and maximum. Self-check on seeded synthetic timings (true
    effects 0%, 3%, 10%, 30%; noise CV 5-20%): false-accept rate, power, and mean reps per cell vs the current median
    + 2*IQR rule; then one real tune_EDI_for_this_machine() run.
  - Done when: false accepts at a 0% effect fall at equal or fewer reps, or closed with the numbers.
- [ ] TODO-211 (added 2026-11-17, agent, owner approved; from the algorithm-research triage of run 43925959437, finding
  `pvalue-combination#43925959437.2`, see `audits/research_triage_drafts.md`): **Tail-accurate p-value combination:
  Stouffer, min-p and CCT (catalog §11 TODO-7)**
  - Rewrite zhang_combine_exact_pvals's Stouffer branch as qnorm(p/2, lower.tail=FALSE) and 2*pnorm(abs(z),
    lower.tail=FALSE), its min-p branch as -expm1(2*log1p(-p)), and cct_combine_pvalues_full with the ACAT small-p
    branch (1/(p*pi) for p < 1e-15) and pcauchy(T, lower.tail=FALSE). Unit tests at p in {0.5, 1e-8, 1e-16, 1e-20,
    1e-300}: equal to the old code within 1e-12 relative for p >= 1e-6, and finite, nonzero and correct against Rmpfr
    references below. No speed benchmark needed (same cost).
  - Done when: the tests pass and the moved values are listed in NEWS.
- [ ] TODO-212 (added 2026-11-17, agent, owner approved; from the algorithm-research triage of run 43925959437, finding
  `random-number-generation#43925959437.1`, see `audits/research_triage_drafts.md`): **Per-draw RNG setup cost in
  index-seeded kernels; widen seed_for_index past 32 bits**
  - Micro-benchmark RRng(seed_for_index(master, d)) construction plus first draw against the full per-candidate work in
    rerandomization_search_cpp (and the greedy/optimal/binary-match search loops) at n in {50, 200, 1000}, p in {2,
    10}. If setup is >= 30% of a candidate, prototype a counter-based child stream (Philox4x32-10 from Random123,
    BSD-3, or xoshiro256++ via SplitMix64) keyed by the 64-bit (master, index), keeping draw-index determinism and
    thread-count invariance (TODO-48 (2) tests).
  - Done when: a >= 1.5x win on rerandomization_search_cpp end-to-end with thread-count invariance tests green and the
    draw change documented, or closed with the setup-share numbers. The 32-bit truncation is fixed either way (owner:
    confirm the one-time seed-pinned draw change).
- [ ] TODO-213 (added 2026-11-17, agent, owner approved; from the algorithm-research triage of run 43925959437, finding
  `weibull-aft-mle#43925959437.1`, see `audits/research_triage_drafts.md`): **robust_survreg: deterministic data-driven
  starts before random jitter**
  - On the survival fixtures (lognormal, loglogistic, and Weibull when the C++ warm start fails), count survreg attempts
    per fit and wall-clock for the current rule vs (1) init omitted (survreg's own start), (2) intercept = mean log
    time and log-scale from residual SD, then (3) jitter scaled by |start| only as a last resort, at n = 50, 200,
    1000, p = 1-10.
  - Done when: >= 1.5x fewer attempts or time with estimates identical within 1e-6 where both converge, or closed with
    the numbers.
- [ ] TODO-214 (added 2026-11-17, agent, owner approved; from the algorithm-research triage of run 43925959437, finding
  `zero-inflated-count-mle#43925959437.1`, see `audits/research_triage_drafts.md`): **Skip sdreport on estimate-only
  weighted glmmTMB replicates (ZIP/ZINB/hurdle)**
  - Add se = !estimate_only at the two weighted glmmTMB call sites and time one Bayesian-bootstrap run (B = 200) per
    class at n = 100, 500, 2000, before and after; check parallel = 1 inside already-parallel replicate loops in the
    same run.
  - Done when: a >= 1.5x win with identical replicate estimates (tolerance 1e-10), or closed with the numbers.
- [ ] TODO-215 (added 2026-11-17, agent, owner request; opened for accepted calibration rows): **`InferenceIncidExtendedRobins`:
  owner revisit of the matched-design anti-conservatism (size about 0.15 at every n).**
  - v1.0.5-TODO-168 (closed) checked the kernel against the paper (Azriel, Krieger, Kapelner, arXiv:2607.05768,
    Sec. 2.3.2: Eq. 12 per-block Robins + Eq. 13) and recorded the owner ruling of 2026-10-28: published estimator,
    inherent at small blocks, fix not applied because it changes default output.
  - The allowlist-hygiene audit (PR #19, 2026-11-17) removed the 24 `calibration_study_accepted.csv` rows citing that
    closed TODO, so later campaigns would flag these cells again.
  - Decided 2026-11-17 (owner): the rows stay for now and cite this TODO; owner revisits later; see [DECISION-v1.1.0-TODO-215](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-215).
  - Cells: `DesignFixedBinaryMatch` and `DesignFixedMatchingGreedyPairSwitching`, prob_T 0.5, formulas `~.` and `~1`,
    n = 50 (52), 200, 1000, size and coverage (campaign 2026-11-15-e36c7710).
  - Done when: the owner either keeps the published estimator (record the ruling here, and the rows keep citing a
    permanent rationale the hygiene audit accepts) or changes it (then the rows go and the cells pass).
- [ ] TODO-259 (added 2026-11-20, agent, owner request; from the algorithm-research triage of run 44618445718, finding
  `beta-regression-mle#44618445718.1`): **Use the cached observed Hessian when a beta (and ZOIB) refit is
  warm-started.** `optimize_fixed_likelihood` ignores `warm_start_fisher_info` on every path: the L-BFGS branch never
  forwards it (`_helper_functions_core.h` ~L1635) and `optimize_likelihood_newton` discards it (~L1460), so each
  warm-started bootstrap or randomization refit rebuilds curvature from scratch. Related: v1.1.0-TODO-197 and the
  catalog's v1.0.5 TODO-7 (Fisher-scoring polish); the same gap applies to every fitter routed through
  `optimize_fixed_likelihood`.
  - First decide whether to honour or document `warm_start_fisher_info` there. Then A/B warm-started beta refits on
    bootstrap and randomization paths: L-BFGS from cold curvature vs Newton steps seeded with the cached Hessian
    (refreshed after the first accepted step). Count function evaluations and wall time at n = 100-1000, p = 2-10.
  - Done when: the faster variant reaches the same MLE to tolerance with timings recorded and is wired in, or the item
    closes with the numbers.
- [ ] TODO-260 (added 2026-11-20, agent, owner request; from the algorithm-research triage of run 44683751221, finding
  `weibull-aft-mle#44683751221.1`): **Weibull AFT: damped Newton first on the standardized scale.**
  Since v1.0.6-TODO-112, `fit_weibull_aft_with_column_scaling` (`R/EDI/src/fast_weibull_regression.cpp`) runs L-BFGS on
  the standardized design and then up to 5 Newton polish steps. With the conditioning problem removed, run the existing
  `newton_then_lbfgs` from the smart cold start instead, keeping L-BFGS only as Newton's fallback. New evidence for the
  catalog's v1.0.5 TODO-3 prototype; see also v1.1.0-TODO-213 and v1.1.0-TODO-63.
  - Benchmark Newton-first against L-BFGS + polish (iterations, wall time, failure rate) on `survival::colon` and the
    simulation DGPs, for `fast_weibull_regression_internal` and the left/interval-censoring variant.
  - Done when: estimates match the current fit to 1e-8 on the dev_tests CSVs and the faster path is the default, or
    the item closes with the numbers.
- [ ] TODO-261 (added 2026-11-20, agent, owner request; from the algorithm-research triage of run 44618445718, finding
  `resampling-refit-loop#44618445718.1`): **Weibull bootstrap-randomization replicates: smart start and
  Newton polish.** `compute_weibull_rand_bootstrap_parallel_cpp` still runs L-BFGS from all-zero parameters (maxit 100,
  tol 1e-8) with no polish, while the observed fit (v1.0.6-TODO-112) uses a smart start plus Newton polish; the code's
  own comment says L-BFGS alone stops about 1e-3 from the optimum, so replicates and the observed statistic converge to
  different tolerances. Reuse `fit_weibull_aft_with_column_scaling` (or the in-file damped Newton) from
  `weibull_aft_start_or_legacy` on each replicate's standardized X. Pairs with v1.1.0-TODO-260.
  - Benchmark at EDI's BRT sizes for iteration count and NA-draw rate; check that the replicate beta_T at the observed
    data matches the observed fit to within 1e-8.
  - Done when: replicates reach the observed fit's tolerance with timings and NA rates recorded, or the item closes with
    the numbers.

## Drafted from calibration campaign 2026-11-15-e36c7710 (review)

Drafted by `R/dev_tests/calibration/triage_calibration_study.R` from the campaign's `summary/triage.csv`: one TODO per failing class x procedure x metric. Review each: edit, merge or delete it, and move kept ones into the implementation list.

- [ ] TODO-254 (added 2026-11-19, drafted by `triage_calibration_study.R` from calibration campaign `2026-11-15-e36c7710`; owner to review): **`InferenceCountZeroInflatedPoisson`'s `wald` fails its coverage gate; small n only: passes at the largest n.** 3 failing cell(s) (0 confirmed, 3 awaiting confirmation (campaign still running when drafted)) on 3 design(s): Fixed:Bernoulli@0.2, SeqOneByOne:Bernoulli@0.2, SeqOneByOne:iBCRD@0.2; formulas ~., ~1; failing at n = 50 (tested at n = 50, 200, 1000); effects null. Worst cell: SeqOneByOne:Bernoulli@0.2, ~1, n = 50, null: coverage 0.855 vs level 0.9 (1000 replicates). It passes at the largest n, so this looks like a small-sample effect: fix it, or document the small-sample behaviour and accept the cells. Reproduce: `Rscript R/dev_tests/calibration/run_calibration_study.R --response-type count --design 'DesignSeqOneByOneBernoulli@prob_T=0.2' --n 50 --effect null --only InferenceCountZeroInflatedPoisson --reps 1:200 --out-dir "$TMPDIR/cal_repro"`. Campaign summary: https://github.com/kapelner/EDI/blob/calibration-results/campaigns/2026-11-15-e36c7710/README.md. Any calibration_study_accepted.csv row for these cells cites this TODO. <!-- triage: count/CountZeroInflatedPoisson/wald/coverage -->
- [ ] TODO-255 (added 2026-11-19, drafted by `triage_calibration_study.R` from calibration campaign `2026-11-15-e36c7710`; owner to review): **`InferenceCountZeroInflatedPoisson`'s `wald` fails its null size gate; small n only: passes at the largest n.** 3 failing cell(s) (0 confirmed, 3 awaiting confirmation (campaign still running when drafted)) on 3 design(s): Fixed:Bernoulli@0.2, SeqOneByOne:Bernoulli@0.2, SeqOneByOne:iBCRD@0.2; formulas ~., ~1; failing at n = 50 (tested at n = 50, 200, 1000); effects null. Worst cell: SeqOneByOne:Bernoulli@0.2, ~1, n = 50, null: size 0.145 vs level 0.1 (1000 replicates). It passes at the largest n, so this looks like a small-sample effect: fix it, or document the small-sample behaviour and accept the cells. Reproduce: `Rscript R/dev_tests/calibration/run_calibration_study.R --response-type count --design 'DesignSeqOneByOneBernoulli@prob_T=0.2' --n 50 --effect null --only InferenceCountZeroInflatedPoisson --reps 1:200 --out-dir "$TMPDIR/cal_repro"`. Campaign summary: https://github.com/kapelner/EDI/blob/calibration-results/campaigns/2026-11-15-e36c7710/README.md. Any calibration_study_accepted.csv row for these cells cites this TODO. <!-- triage: count/CountZeroInflatedPoisson/wald/size -->
- [ ] TODO-256 (added 2026-11-19, drafted by `triage_calibration_study.R` from calibration campaign `2026-11-15-e36c7710`; owner to review): **`InferenceSurvivalGLMMWeibullFrailtyLoggammaOneLik`'s `score` fails its coverage gate; small n only: passes at the largest n.** 1 failing cell(s) (0 confirmed, 1 awaiting confirmation (campaign still running when drafted)) on 1 design(s): Fixed:BinaryMatch; formulas ~1; failing at n = 50 (tested at n = 50, 200, 1000); effects null. Worst cell: Fixed:BinaryMatch, ~1, n = 50, null: coverage 0.864 vs level 0.9 (1000 replicates). It passes at the largest n, so this looks like a small-sample effect: fix it, or document the small-sample behaviour and accept the cells. Reproduce: `Rscript R/dev_tests/calibration/run_calibration_study.R --response-type survival --design 'DesignFixedBinaryMatch' --n 50 --effect null --only InferenceSurvivalGLMMWeibullFrailtyLoggammaOneLik --reps 1:200 --out-dir "$TMPDIR/cal_repro"`. Campaign summary: https://github.com/kapelner/EDI/blob/calibration-results/campaigns/2026-11-15-e36c7710/README.md. Any calibration_study_accepted.csv row for these cells cites this TODO. <!-- triage: survival/SurvivalGLMMWeibullFrailtyLoggammaOneLik/score/coverage -->
- [ ] TODO-257 (added 2026-11-19, drafted by `triage_calibration_study.R` from calibration campaign `2026-11-15-e36c7710`; owner to review): **`InferenceSurvivalGLMMWeibullFrailtyLoggammaOneLik`'s `score` fails its null size gate; small n only: passes at the largest n.** 1 failing cell(s) (0 confirmed, 1 awaiting confirmation (campaign still running when drafted)) on 1 design(s): Fixed:BinaryMatch; formulas ~1; failing at n = 50 (tested at n = 50, 200, 1000); effects null. Worst cell: Fixed:BinaryMatch, ~1, n = 50, null: size 0.136 vs level 0.1 (1000 replicates). It passes at the largest n, so this looks like a small-sample effect: fix it, or document the small-sample behaviour and accept the cells. Reproduce: `Rscript R/dev_tests/calibration/run_calibration_study.R --response-type survival --design 'DesignFixedBinaryMatch' --n 50 --effect null --only InferenceSurvivalGLMMWeibullFrailtyLoggammaOneLik --reps 1:200 --out-dir "$TMPDIR/cal_repro"`. Campaign summary: https://github.com/kapelner/EDI/blob/calibration-results/campaigns/2026-11-15-e36c7710/README.md. Any calibration_study_accepted.csv row for these cells cites this TODO. <!-- triage: survival/SurvivalGLMMWeibullFrailtyLoggammaOneLik/score/size -->
- [ ] TODO-258 (added 2026-11-20, coordinator; owner decision on v1.0.6-TODO-166): **ZIP ridge detector.** At small n
  with continuous covariates in the zero-inflation formula the ZIP MLE often does not exist (a separated zero-part
  ridge). v1.0.6-TODO-166 added a sharpened-start candidate, but about 41 of 602 unflagged fits in the 1197-dataset
  sweep still stop at a lower interior local maximum without a warning (the limit is documented in the
  `InferenceCountZeroInflatedPoisson` roxygen). Detect the ridge directly: solve an LP for which zeros can be separated
  from every positive count, compare against the Poisson fit on the remaining rows, and flag (or return) the ridge fit.
  Sweep scripts: /tmp/claude-1000/t232/ and /tmp/claude-1000/sweep/ (may be gone; rebuild the sweep if so).
- [ ] TODO-262 (added 2026-11-21, coordinator, owner request; found by calibration campaign 2026-11-15-e36c7710 (simulated at e36c7710), screen flags after wave 24, confirmation pending): **`InferenceSurvivalKKStratCoxPHOneLik`: gradient test oversized at n = 50 on KK21stepwise.**
  - One cell: SeqOneByOneKK21stepwise `~.` n = 50, size 0.146 (level 0.1). Triage category small-sample.
  - Repro: `Rscript R/dev_tests/calibration/run_calibration_study.R --response-type survival --design 'DesignSeqOneByOneKK21stepwise' --n 50 --effect null --only InferenceSurvivalKKStratCoxPHOneLik --reps 1:200 --out-dir "$TMPDIR/cal_repro"`. Campaign summary: https://github.com/kapelner/EDI/blob/calibration-results/campaigns/2026-11-15-e36c7710/README.md.
  - Done when: confirmation decides the cell; if confirmed, fixed or accepted as small-sample with rows citing this TODO.
  - Status 2026-12-02 (agent, uncommitted): **confirmed on fresh seeds; a small-sample property of the gradient
    statistic, not a code bug.** No code changed; how to settle the cell is with the owner.
    - Confirmation: `run_calibration_study.R`, survival, null, SeqOneByOneKK21stepwise n = 50, working tree
      (`load_all(compile = FALSE)`), reps 8001:9000 with every procedure and 9001:13000 with Wald / score / LR / gradient
      only (the campaign drew 1..~1,000 and 10001+, so 10001:13000 overlap its confirmation range; 8001:10000 do not).
      Raw tally over all 5,000 replicates, and `analyze_calibration_study.R`'s verdict (on the 2,000 replicates of the
      stage it selects):

      | formula | procedure | size (5,000 reps) | MC SE | coverage | analyzer size / level / p |
      |---|---|---|---|---|---|
      | `~.` | gradient | 0.122 | 0.005 | 0.889 | 0.1195 / 0.10 / 0.0025 (fail) |
      | `~.` | lik_ratio | 0.102 | 0.004 | 0.900 | 0.097 / 0.10 / 0.68 |
      | `~.` | score | 0.087 | 0.004 | 0.908 | 0.083 / 0.10 / 1 |
      | `~.` | wald | 0.039 | 0.003 | 0.961 | 0.037 / 0.10 / 1 |
      | `~.` | rand (1,000 reps) | 0.048 | 0.007 | | 0.048 / 0.05 / 0.63 |
      | `~1` | gradient / LR / score / Wald | 0.057 / 0.054 / 0.051 / 0.041 | 0.003 | 0.94-0.96 | all pass |

    - Not a bug: an independent computation with `survival::coxph` (Breslow, same stacked design, strata = the class's
      pair ids with the reservoir as one stratum; null fit with the treatment coefficient fixed at 0; gradient =
      U_T(null) x beta_hat_T) on 300 of these replicates gives the same LR p-value on all 300 (max |diff| 2.4e-7) and the
      same gradient p-value to 4e-5 on the 286 where the reference's own null-fit score is usable (on 14 the
      `coxph(init =, iter.max = 0)` score / vcov trick breaks down, e.g. score p = 0; the LR still agrees there). Score
      differs by up to 0.007 there (variance at the null vs the reference's).
    - Why: `~.` fits 6 coefficients from about 34 events, with about 20 two-subject pair strata, each contributing at
      most one comparison. The tests order gradient > LR > score > Wald in size on every KK design at n = 50 in the
      campaign (BinaryMatch / KK14 / KK21 gradient 0.116 / 0.12 / 0.126, under their caps only by MC error), and all
      four are 0.049-0.059 at n = 200 and 1000 on this design. KK21stepwise is just the worst of the set.
  - Owner decision pending: [DECISION-v1.1.0-TODO-262](PENDING_DECISIONS.md#DECISION-v1.1.0-TODO-262) (accept the n = 50
    `~.` gradient cell as small-sample with an accepted row, or document / restrict the gradient test at small n?).
- [ ] TODO-263 (added 2026-11-21, coordinator, owner request; found by calibration campaign 2026-11-15-e36c7710 (simulated at e36c7710), screen flags after wave 24): **Null bias above 0.1 SD at n = 1000 in 17 class x procedure groups (reported, not gated).**
  The study reports `bias_sd_large_n` but never fails a cell on it; these are the groups over the 0.1 SD line at n = 1000.
  - `InferenceSurvivalRestrictedMeanDiff`: 22 cells, all at prob_T 0.2 (FixedBernoulli, FixedRerandomization,
    FixedBlocking, FixedOptimalBlocks, FixedOptimal, FixediBCRD, FixedGreedyDOptimal, SeqOneByOneSPBR, iBCRD, Bernoulli,
    RandomBlockSize); worst FixedBernoulli@0.2 `~.`: 0.185. The largest and most systematic: look first at the
    restriction time and the arm-specific KM tail at unequal allocation.
  - Eight proportion groups on SeqOneByOneSPBR@0.2 only, 0.105-0.120: PropQuantileRegr 0.12, PropFractionalLogit 0.119,
    AllSimpleAverageDiff 0.114, AllSimpleMeanDiffPooledVar 0.114, PropGCompMeanDiff 0.114, AllSimpleWilcox 0.106,
    PropBetaRegr 0.105, PropZeroOneInflatedBetaRegr 0.105. One design shared by unrelated estimators points at the
    design or the proportion DGP at prob_T 0.2 (check the SPBR treated share), not at the classes.
  - Survival: SurvivalStratCoxPHRegr 0.129 (3 cells: FixedGreedy@0.2, FixedGreedyDOptimal, SeqOneByOneUrn), SurvivalLogRank
    0.122 (4 cells: FixedGreedy@0.2, FixedGreedyDOptimal), SurvivalWeibullRegr 0.111 (3 cells: SeqOneByOneUrn,
    FixedGreedyDOptimal).
  - Others, one or two cells just over the line: IncidModifiedPoisson -0.105 and IncidLogBinomial -0.100
    (FixedRerandomization@0.2), ContinQuantileRegr 0.105 and ContinRobustRegr 0.103 (SeqOneByOneEfron), PropKKGLMM
    -0.101 (FixedBinaryMatch `~1`).
  - Most sit within MC error of 0.1 on 1000 reps; only RestrictedMeanDiff, StratCoxPHRegr and LogRank are clearly over.
  - Repro: `Rscript R/dev_tests/calibration/run_calibration_study.R --response-type survival --design 'DesignFixedBernoulli@prob_T=0.2' --n 1000 --effect null --only InferenceSurvivalRestrictedMeanDiff --reps 1:200 --out-dir "$TMPDIR/cal_repro"`. Campaign summary: https://github.com/kapelner/EDI/blob/calibration-results/campaigns/2026-11-15-e36c7710/README.md.
  - Done when: each group is explained (estimand mismatch with the DGP truth, design artefact, or a real bias) and
    either fixed or documented; re-check against the next campaign's `null-bias.md`.
  - **Status 2026-12-01 (agent): partly done. Groups re-measured and the two largest explained; the RMST fix-or-document choice is with the owner.**
  - Re-measured from campaign `2026-11-15-e36c7710` at wave 61 (`stats/est.csv.gz`, largest-stage row per cell): 43 of 4,430 n = 1000 null cells are over 0.1 SD. About 7 such cells are expected by chance alone if every estimator were unbiased.
  - Not over the line any more, with more replicates in: StratCoxPHRegr, LogRank and WeibullRegr.
  - **RestrictedMeanDiff (24 cells, every prob_T 0.2 design; worst 0.185, z up to 5.8): explained, a real bias of the default horizon.**
    - Bias / SD averages 0.31 / 0.20 / 0.145 at n = 50 / 200 / 1000 at prob_T 0.2, and about 0 at prob_T 0.5.
    - Fresh simulation on the study's DGP (Bernoulli@0.2, installed EDI, `rmst_nullbias.R` in the session scratchpad): the default tau gives 0.221 SD at n = 200 and 0.171 at n = 1000. With tau fixed inside both arms' support it gives 0.023 / 0.011.
    - Cause: the default tau, the smaller arm's largest time, is the treated arm's own maximum at prob_T 0.2, so the horizon depends on that arm's data.
    - Owner decision pending: [DECISION-v1.1.0-TODO-263](PENDING_DECISIONS.md#DECISION-v1.1.0-TODO-263) (document only, or change the default horizon rule?).
  - **Proportion on SeqOneByOneSPBR@0.2 (8 classes, 0.105-0.120): explained, chance, not a design artefact.**
    - All 8 classes share the same 1000 replicates, so this is one 3.6-SE event, not eight.
    - Its sign changes with n in the campaign: -0.079 at n = 50, 0.001 at 200, +0.114 at 1000.
    - 1,000 fresh-seed replicates at n = 1000 (AllSimpleAverageDiff, `spbr_check.R`): bias -0.055 SD (z -1.7), and the treated share is exactly 0.200 (198-202 treated).
  - **Others** (ModifiedPoisson / LogBinomial on FixedRerandomization@0.2, ContinQuantileRegr / RobustRegr on SeqOneByOneEfron, PropKKGLMM on FixedBinaryMatch, and the two KK CLMM cells, which are v1.1.0-TODO-264's): each is 1-2 cells at z of about 2.6-3.8, the size expected from noise among about 4,400 cells. Not investigated further. Re-check against the next campaign's `null-bias.md`, as the Done-when says.
  - **Campaign `2026-12-16-07f89a8a`, wave 23 (2026-12-22):** the null bias is still there and is now gated (`GATE_BIAS=1`).
    `InferenceSurvivalRestrictedMeanDiff` fails, confirmed on 5,000 replicates, at n = 1000 on six designs at prob_T =
    0.2: bias / SD 0.176 (FixedBernoulli), 0.155 (FixedBlocking, SeqOneByOneSPBR), 0.143 (FixediBCRD), 0.138
    (SeqOneByOneiBCRD), 0.137 (SeqOneByOneBernoulli). `~.` and `~1` agree. The same default horizon probably also makes
    the randomization test inexact ([v1.1.0-TODO-340](#todo-340)), so decide the two together.
- [ ] TODO-264 (added 2026-11-22, coordinator, owner request; found by calibration campaign 2026-11-15-e36c7710 (simulated at e36c7710), screen flags after wave 27): **`InferenceOrdinalKKCLMM`: null bias 0.217 SD at n = 1000 on KK14 (reported, not gated).**
  - Two cells, SeqOneByOneKK14 `~.` and `~1` n = 1000: bias 0.217 SD (line 0.1). No TODO covers it; compare
    v1.1.0-TODO-263 (the other null-bias groups).
  - Caveat: the campaign abandoned the OrdinalKKCLMM n = 1000 units on FixedBinaryMatch and KK14 after repeated shard
    timeouts (about 12 min per replicate), so this bias rests on the replicates that finished, which may be a biased
    subset (the slow fits). Re-measure on a full replicate set before investigating the estimator.
  - Repro: `Rscript R/dev_tests/calibration/run_calibration_study.R --response-type ordinal --design 'DesignSeqOneByOneKK14' --n 1000 --effect null --only InferenceOrdinalKKCLMM --reps 1:200 --out-dir "$TMPDIR/cal_repro"`. Campaign summary: https://github.com/kapelner/EDI/blob/calibration-results/campaigns/2026-11-15-e36c7710/README.md.
  - Done when: the bias is re-measured on complete replicates, and explained, fixed or documented.
  - Status 2026-11-23 (coordinator): wave 29 of campaign 2026-11-15-e36c7710: 4 cells now, SeqOneByOneKK14 and SeqOneByOneKK21stepwise at n = 1000; both units were abandoned after shard timeouts (KK21stepwise in wave 29), so the caveat above applies to all four. Re-measure once v1.0.6-TODO-227 (planner fix) is pushed and those units complete.
  - Status 2026-12-02 (agent, uncommitted): **re-measured on complete replicate sets: no null bias.** No code changed.
    `run_calibration_study.R`, ordinal, null, n = 1000, Wald only, working tree (`load_all(compile = FALSE)`, current
    60-node coarse-to-fine CLMM kernel), fresh reps 8001:9000, every replicate finished (0 failed, 0 skipped).
    `InferenceOrdinalPropOddsRegr` (the non-mixed cumulative logit) ran on the same data sets as a control. Bias / SD
    has an MC SE of about 0.032 at 1,000 replicates:

    | design | formula | KKCLMM bias / SD | PropOdds bias / SD | KKCLMM Wald size | KKCLMM coverage |
    |---|---|---|---|---|---|
    | SeqOneByOneKK14 | `~.` | -0.036 | -0.036 | 0.050 | 0.950 |
    | SeqOneByOneKK14 | `~1` | -0.050 | -0.049 | 0.045 | 0.955 |
    | SeqOneByOneKK21stepwise | `~.` | -0.013 | -0.014 | 0.051 | 0.949 |
    | SeqOneByOneKK21stepwise | `~1` | -0.018 | -0.025 | 0.052 | 0.948 |

    All within 1.6 MC SE of 0 and of the opposite sign to the campaign's +0.217; the control has the same values. So the
    campaign figure came from the abandoned units' finished replicates (a non-random subset, as the caveat warned),
    not from the estimator. Done-when (re-measured on complete replicates and explained) is met on this targeted
    evidence; ticking before the next campaign's `null-bias.md` confirms it is the owner's call.
  - Owner decision pending: [DECISION-v1.1.0-TODO-264](PENDING_DECISIONS.md#DECISION-v1.1.0-TODO-264) (tick on the
    targeted re-measure, or wait for the next campaign's `null-bias.md`?).
- [x] TODO-265 (added 2026-11-23, coordinator, owner request; from the OrdinalKKCLMM shard timeouts in calibration campaign 2026-11-15-e36c7710): **`InferenceOrdinalKKCLMM` randomization test: find why its cost grows faster than n.** `InferenceOrdinalKKCLMM`'s randomization test costs about 870 s per replicate at n = 1000 against 2.7 s for Wald (13.5 s at n = 50, 55 s at n = 200: 5x the data from 200 to 1000 costs 16x), which made its calibration shards time out (the planner side is fixed separately in v1.0.6).
  - Each redraw refits the full CLMM, but the growth beyond the fit's own cost suggests extra per-draw work. First suspect:
    the KK matching (pairs / reservoir) being redone on every redraw instead of once per design; also check per-draw
    setup (model matrix, cluster ids) and the number of redraws B used at n = 1000.
  - Profile one replicate at n = 200 and n = 1000 on SeqOneByOneKK14 and FixedBinaryMatch (`Rprof` or the timing hooks);
    report the share of time in the refit vs everything else.
  - Done when: the per-draw cost is broken down, any redundant per-draw work is removed, and the fixes in the next three
    TODOs are ranked by expected speed-up.
  - See also v1.2.0-TODO-21 (`garthwaite_buckland_ci_search.md`): Robbins-Monro CI search. It does not speed up the p-value tracked here (one pass of redraws, no endpoint to search), but it is the candidate for this class's randomization CI, whose bisection repeats this per-draw refit cost at every step; this class is now listed in that plan's benchmark corpus. Any per-draw saving found here also cuts the CI's cost.
  - Status 2026-11-23 (agent): cost broken down; no package code changed. Measured on this machine, calibration DGP
    (null), r = 501 (the `compute_rand_two_sided_pval()` default; the harness passes no r, and no early stop is used for a
    standalone p-value), num_cores = 1:
    - n = 200 (SeqOneByOneKK14 / FixedBinaryMatch): ~0.25 s per redraw, 100-135 s per p-value. 92-94% is the native
      CLMM fit (one 5-start L-BFGS fit at eps_g = 1e-12, ~0.22 s); the Newton retry fired in 0 of 61 redraws. The rest is
      R: design matrix, group ids, the redraw's fixed-effects start (~2 ms), cache resets, gc (~2%). The KK match data is
      not recomputed per redraw (0.4%); nothing else redundant in R.
    - n = 1000: 4.0 s (KK14) / 5.7 s (FixedBinaryMatch) per redraw, 99% in the kernel. The L-BFGS fit is 1.0-1.4 s
      (linear in n), but its gradient norm (a sum over n) now exceeds `clmm_gradient_accept = 1e-4` in 35-65% of
      redraws, and each Newton retry costs 6-9 s because the kernel reruns all 5 starts with Newton (numerical
      Hessians): 70-73% of the time. That is the extra growth (16x for 5x n). The retry's eps_g does not matter
      (1e-12..1e-6: 7-8.5 s).
    - Fix found: run the retry from the L-BFGS point only. End to end at n = 1000: 2.9x (KK14), 2.45x
      (FixedBinaryMatch), 5.3x (Cauchit), identical p-values; n = 200 unchanged. Not implemented: it is a C++ change
      to the kernel's multistart guard, one related test shows the guard can matter (a loosened L-BFGS stuck at the
      sigma boundary), and `fast_ordinal_clmm.cpp` has another session's uncommitted v1.0.6-TODO-228 edits.
    - Ranking of the next three by expected speed-up at n = 1000: v1.1.0-TODO-267 (score statistic, ~1000x, changes the
      statistic) >> this TODO's retry fix (2.5x-5x, numerically equivalent on the calibration data) > v1.1.0-TODO-268
      (sequential stop, ~3x at the null, 1.7x under power, changes p-values) >> v1.1.0-TODO-266 (none; ruled out).
      The retry fix and the sequential stop multiply.
  - Decided 2026-11-23 (owner): (b) single-start Newton retry except at a far-from-stationary boundary, then (d) the kernel KKT polish (plan TODO-5); see [DECISION-v1.1.0-TODO-265a](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-265a).
  - Status 2026-11-24 (agent): both implemented (C++ `fast_ordinal_clmm.cpp` + hand-edited `RcppExports`, R
    `clmm_accept_fit()`; verified by `sourceCpp` swap, no relink: **the owner must rebuild** for it to be live). The
    kernel now polishes its multistart winner and judges convergence by the projected gradient (KKT at the sigma
    boundary), so the R retry no longer fires on n <= 200 calibration fits and on 10 of 160 at n = 1000 (was 35); when
    it does, it starts from the fitted point only. End-to-end randomization p-value, same seeds: n = 1000
    SeqOneByOneKK14 4.3x, FixedBinaryMatch 3.2x, Cauchit 2.5x (single fit 4-9 s -> 0.6-1.2 s); n = 200 1.1x-1.7x.
    Equivalence on 1,600 fits (n = 50 / 200 / 1000, four links, both formulas): estimate <= 4.9e-6, SE <= 1.6e-5,
    Wald p <= 5.4e-6; randomization p identical at n = 200 and 1000, but 5 of 80 differ at n = 50 (up to 0.039) because
    degenerate redraws that were `NA` now return values (and one tie flip). Details:
    `../bug_fix_plans/v1_0_5/clmm_sigma_collapse_false_convergence.md` "TODO-5 implementation record". Tests: new
    `test-ordinal-kk-clmm-newton-retry-single-start-unless-boundary.R`, KKT assertions added to
    `test-ordinal-kk-clmm-stationary-fit-kkt.R`; 38 related files pass except 3 pre-existing failures in
    `test-randomization-sequential-mc-pval-stopping-rule-reference.R` (same with the HEAD kernel; from the merged
    v1.2.0-TODO-207 "+1" p-value change). `python/tests/test_fast_ordinal_clmm.py` re-pinned from R; it still needs the
    pre-push Python build to confirm. NEWS entry under "Changes that alter results / Ordinal responses".
  - Decided 2026-11-24 (owner): accept that degenerate n = 50 redraws that used to be `NA` now return values; see [DECISION-v1.1.0-TODO-265b](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-265b).
  - Status 2026-11-24 (agent, owner request; re-measured A/B): **the kernel change's speed-up holds where it was
    measured (n = 1000, `~ .`), but the current code is 2.3-3x slower everywhere else, because of the 60-node
    Gauss-Hermite rule (v1.0.6-TODO-13, commit dd161678), which landed after this TODO's measurement.** Three arms, each
    its own R code with its own kernel (`sourceCpp` of the single kernel file swapped into the namespace, no relink):
    "old" = b9567dd0 (f27d8c00^; e36c7710 has the same kernel and only doc/assert edits in the CLMM R code), "new" = the
    working tree (= HEAD), and "new20" = the working tree with `KK_CLMM_N_GH` set back to 20 (the TODO-265 change alone).
    Calibration DGP (null), SeqOneByOneKK14 and FixedBinaryMatch, logit and Cauchit, `~1` and `~.`, n = 200 and
    1000, study reps 1-3, r = 21 with identical permutations in all arms, single-threaded (OMP/MKL 1), arms
    interleaved per data set (ABC / CBA), load average 1.0-3.3 (12 cores). Rand p-value time, median [range] over 3
    data sets, speed-up = old / arm:

    | n | design | link | formula | old (s) | new20 (s) | new (s) | new20 speed-up | new speed-up |
    |---|---|---|---|---|---|---|---|---|
    | 1000 | KK14 | logit | `~.` | 65.3 [23-96] | 20.1 [12-23] | 48.2 [24-50] | 3.3x [2.0-4.1] | 1.4x [0.96-1.9] |
    | 1000 | BinaryMatch | logit | `~.` | 93.7 [80-103] | 21.6 [22-26] | 53.6 [50-63] | 4.0x [3.7-4.4] | 1.6x [1.5-1.9] |
    | 1000 | KK14 | cauchit | `~.` | 32.9 [31-47] | 14.0 [14-16] | 36.2 [34-37] | 2.4x [2.2-3.0] | 0.96x [0.85-1.3] |
    | 1000 | BinaryMatch | cauchit | `~.` | 28.8 [23-51] | 13.7 [13-23] | 33.9 [31-54] | 2.1x [1.8-2.3] | 0.85x [0.74-0.95] |
    | 1000 | both | both | `~1` | 5.6-7.5 | 6.2-8.2 | 17.5-24.1 | 0.81-0.98x | 0.30-0.33x |
    | 200 | both | both | both | 1.3-6.5 | 1.3-6.4 | 3.3-14.3 | 0.89-0.97x | 0.38-0.43x |

    Single observed fit at n = 1000, `~.` logit (medians of KK14 and BinaryMatch): old 6.9-7.3 s, new20 1.0-1.15 s, new 2.4-2.65 s (`~1`: 0.26-0.41 s,
    0.29-0.40 s, 0.82-1.11 s). Newton retries per 63 redraws at n = 1000 (old / new20 / new): `~.` 29-34 / 0 / 0-1
    (old: all 5-start, 2.5-5.6 s each, 60-77% of its time); `~1` 0-3 / 2-13 / 8-15 (single start, ~0.07 s each with
    20 nodes). n = 200: retries 0-1 in every arm. So TODO-265's 2.5-4.3x was right for its comparison (old vs the
    kernel + retry change at 20 nodes), and TODO-269's measurement was also right for the code as it now is: what makes
    the current code slow is the 60-node rule, which costs 2.3-3x per fit in every regime (likelihood and gradient cost
    are linear in the node count). The kernel change alone is 2-20% slower where the old code had no retries to save
    (`~1`, n = 200): the extra objective evaluation, the tight L-BFGS polish and the Newton steps (numerical Hessians)
    whenever the projected gradient exceeds 1e-5; at n = 1000 `~1` one redraw fit (without retry) costs ~0.24 s old vs ~0.30 s
    new20. (TODO-269's `~1` A/B gave the old kernel the current R code, so both its arms ran 60 nodes: a kernel-only
    comparison, 1.7x on a loaded machine against ~1.2x here.)
    Results agree: same data and permutations in every arm (checked); old vs new20 estimate <= 9.4e-7, SE <= 3.4e-7,
    redraw estimates <= 2.2e-6; old vs new (60 nodes) estimate <= 7e-4 (Cauchit `~1`; the node count, not the kernel);
    randomization p-values identical in all 48 data sets for both arms when recomputed under one counting rule (the
    reported ones differ only by the v1.2.0-TODO-207 (1 + b)/(1 + B) change between b9567dd0 and HEAD). The installed EDI
    (built 2026-11-24 02:00) already has the new kernel (17-argument signature, same result as the source kernel).
    Likely fixes, not implemented (owner to choose): (1) run the multistart L-BFGS at 20 nodes and refine only the winner
    at 60 nodes (a warm-started polish), which should recover most of new20's speed while landing on the 60-node
    optimum; or adaptive (mode-centred) quadrature, which reaches the same accuracy with far fewer nodes for these
    2-member clusters; (2) for the remaining ~1.2x at `~1`, skip the kernel polish when the L-BFGS gradient is already
    below the R acceptance (1e-4) instead of the kernel's 1e-5, so the extra L-BFGS/Newton pass and the R retry do not
    both run. Scratch scripts: `bench.R`, `driver.sh`, `analyze.R` in the measuring session's scratchpad (temporary).
  - Status 2026-11-24 (agent; owner approved both fixes above): implemented in `fast_ordinal_clmm.cpp` only (no signature
    or `RcppExports` change; verified by `sourceCpp` swap, no relink: **the owner must rebuild**). (1) Coarse-to-fine
    quadrature: with `n_gh > 20` the L-BFGS variance multistart runs on 20 nodes, the coarse endpoint best under the
    60-node rule is refit on 60 nodes (the far-from-stationary boundary guard refits every endpoint), so the reported
    fit is still the 60-node optimum and v1.0.6-TODO-13's accuracy is kept (its all-links `ordinal::clmm` test passes).
    Adaptive quadrature was not chosen: it changes the objective (beyond D2, a new decision) and needs a new engine
    path, while the coarse stage already brings a fit to 1.1-1.5x the 20-node cost. (2) The polish runs only when the
    projected gradient exceeds the R acceptance `max(1e-4, eps_g)`, and `converged` uses the same bound, so no fit pays
    for both polish and R retry (0 retries in the A/B at n = 1000; HEAD 8-15 per cell at `~ 1`). Same A/B harness, a
    fourth arm, 48 data sets, r = 21, ABCD/DCBA, one core, load 1.0-3.5: rand p-value vs HEAD 1.4x-2.2x faster in every
    cell (n = 1000 `~ .` logit 2.0-2.2x, Cauchit 1.6-1.7x, `~ 1` 1.8-2.2x; n = 200 1.4-2.2x); vs 1.0.5 (b9567dd0):
    n = 1000 `~ .` logit 2.7-3.8x, Cauchit 1.4x faster, but `~ 1` at n = 1000 0.52-0.67x and n = 200 0.59-0.96x (the
    60-node refit's own cost; per redraw `~ 1` ~0.5 s vs 0.35 s at 20 nodes). Equivalence vs HEAD (D2): estimate <=
    1.2e-6, SE <= 3.0e-7, Wald p <= 2.9e-6, redraw estimates <= 3.9e-6, randomization p identical in all 48.
    `test-ordinal-kk-clmm-stationary-fit-kkt.R` drops its kernel-verdict `gradient_norm <= 1e-5` assertion (now 1e-4 by
    design; 14 of 48 fits were 1.1e-5..6.2e-5); 44 related test files pass (4,652 / 0). Python fixture
    (`test_fast_ordinal_clmm.py`, n_gh 20) reproduced bit for bit from R; the pytest run itself needs the pre-push
    Python build. Docs: class roxygen + `man/InferenceAbstractKKOrdinalCLMM.Rd` (checkRd clean), NEWS (speed-up
    figures corrected for the 60-node rule), plan `clmm_sigma_collapse_false_convergence.md` follow-up section.
    Cross-reference: v1.0.6-TODO-13.
- [x] TODO-266 (added 2026-11-23, coordinator, owner request; from the OrdinalKKCLMM shard timeouts in calibration campaign 2026-11-15-e36c7710): **`InferenceOrdinalKKCLMM` randomization test: start each redraw's refit from the observed-data fit.** `InferenceOrdinalKKCLMM`'s randomization test costs about 870 s per replicate at n = 1000 against 2.7 s for Wald (13.5 s at n = 50, 55 s at n = 200: 5x the data from 200 to 1000 costs 16x), which made its calibration shards time out (the planner side is fixed separately in v1.0.6).
  - Warm-start every redraw from the observed-data fit, never from the previous redraw: the owner ruling of 2026-11-19
    (v1.0.6-TODO-25) bans chaining warm starts across redraws, not a fixed start from the observed fit. Check that the
    multimodality guards (`multistart_nonconcave_likelihoods.md`) still hold, since the CLMM likelihood is not concave.
  - Done when: redraw results match cold starts within the D2 numerical-equivalence rule (or the difference is
    documented), with the measured speed-up at n = 200 and 1000.
  - Status 2026-11-23 (agent): ruled out with evidence, no code change. Redraws already start from their own data (the
    fixed-effects cumulative-link MLE on the redraw, plus the kernel's log-sigma starts), never chained. Starting from
    the observed fit instead reaches the same maximum on every redraw tried (|d neg-loglik| <= 2e-10; 100 redraws at
    n = 200 on KK14, FixedBinaryMatch and Cauchit, 20 at n = 1000 on KK14 and FixedBinaryMatch, plus 100 + 20 with an
    interior sigma, model `~ x1`), but is 3-25% slower; the share of redraws needing the Newton retry barely moves (n = 1000: 8 vs 8 of 20 on
    KK14, 8 vs 11 on FixedBinaryMatch).
  - Decided 2026-11-24 (owner): ruled out, no code change; see [DECISION-v1.1.0-TODO-266](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-266).
- [x] TODO-267 (added 2026-11-23, coordinator, owner request; from the OrdinalKKCLMM shard timeouts in calibration campaign 2026-11-15-e36c7710): **`InferenceOrdinalKKCLMM` randomization test: a statistic that does not need a full refit per redraw.** `InferenceOrdinalKKCLMM`'s randomization test costs about 870 s per replicate at n = 1000 against 2.7 s for Wald (13.5 s at n = 50, 55 s at n = 200: 5x the data from 200 to 1000 costs 16x), which made its calibration shards time out (the planner side is fixed separately in v1.0.6).
  - Candidates: a score statistic evaluated at the null fit (computed once; each redraw only re-evaluates the score under
    the permuted assignment), or a one-step Newton update from the observed fit. Either changes the test statistic, so
    it changes results: put it behind an option, or follow the release rule for default changes.
  - Done when: a no-refit statistic is implemented and its null size checked against the current one (calibration
    cells at n = 50, 200, 1000), with the speed-up measured.
  - Status 2026-11-23 (agent): prototyped in scratch (not in the package), default unchanged. Statistic: the score for
    beta_T at the null fit, T(w) = sum_i w_i r_i, where the null CLMM is fit once (treatment coefficient fixed at 0) and
    r_i is the posterior mean over unit i's pair intercept of d log p(y_i | eta) / d eta (same 20-node Gauss-Hermite
    rule; checked against a numeric derivative). A redraw is one dot product. Cost per p-value (r = 501): 0.05 s at
    n = 50 (now 31 s), 0.17 s at n = 200 (now ~120 s), 0.55-0.87 s at n = 1000 (now ~2,000-2,900 s here; ~870 s in the
    campaign). Null size at alpha = 0.05 (calibration DGP): KK14 n = 50 0.050 (300 reps), n = 200 0.037 (300), n = 1000
    0.070 (400; 0.100 on reps 1-150, 0.052 on 151-400); FixedBinaryMatch n = 200 0.067 (300), n = 1000 0.065 (200);
    Cauchit KK14 n = 200 0.037 (300). On three n = 1000 data sets where the score test rejected, the current statistic
    also gave p = 0.059 / 0.020 / 0.020 (r = 101), so that excess is not the score statistic's (it is either noise or
    a property of the data/design shared with the current test; see v1.1.0-TODO-264's n = 1000 caveat). Agreement with
    the current statistic on the same data (KK14 n = 50, 40 null reps): cor(p) = 0.997, max |dp| = 0.06; at the power50
    effect (60 reps, same data) power 0.43 vs 0.37 now. Calibration cells at n = 50, 200, 1000 for the option are still
    to run once it is implemented.
  - Decided 2026-11-24 (owner): ship as an opt-in, `compute_rand_two_sided_pval(type = "score")`, default unchanged; see [DECISION-v1.1.0-TODO-267](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-267).
  - Status 2026-11-24 (agent): implemented (R only) in `inference_ordinal_KK_clmm_abstract.R`: public
    `compute_rand_two_sided_pval()` on the CLMM base dispatches `type = "score"` to private
    `compute_clmm_score_rand_pval()` and otherwise calls the shared `InferenceRandCI` method as before (which still
    rejects any other `type`); private `clmm_score_residuals()` (null fit via `fixed_idx`, cached). Same draws
    (`generate_permutations(r)` or `permutations`), +1 rule, tie tolerance, alternatives and finite-draw minimum
    (`compute_two_sided_randomization_pval_from_t0s()`); the null distribution is cached under a `type=score|` key.
    Only `delta = 0`, `transform_responses = "none"`, `args_for_type = NULL`; a failed null fit gives `NA` with reason
    `kk_clmm_score_null_fit_unavailable`. Other classes reject it (generic "type dispatch is only supported for
    incidence outcomes", or an unused-argument error). Package timing, r = 501, score vs default (default estimated
    from r = 101 at n = 200, r = 21 at n = 1000): n = 50 0.08-0.15 s vs 40-53 s; n = 200 0.28-0.47 s vs 155-258 s;
    n = 1000 1.0-2.0 s vs 558-1,169 s (KK14, FixedBinaryMatch, Cauchit; 250x-650x). Null size (300 reps each, alpha
    0.05): KK14 n = 50 0.043, n = 200 0.037; FixedBinaryMatch n = 200 0.057; Cauchit KK14 n = 200 0.037 (prototype
    0.050 / 0.037 / 0.067 / 0.037; the differences are the +1 rule merged since). Tests: new
    `test-ordinal-kk-clmm-score-statistic-randomization-pval.R` (23 expectations: score = numeric derivative for all four
    links, p-value = hand computation on the same w_mat for all three alternatives, seeded and separately cached,
    default unchanged, refusals); 39 related files 1,504 pass, 0 fail. Roxygen + hand-edited
    `man/InferenceAbstractKKOrdinalCLMM.Rd` (`tools::checkRd` clean), NEWS "New features".
  - CI: not wired (owner correction 2026-11-24: not ruled out, decide later). These classes refuse every
    randomization CI today (`EDI_ORDINAL_MODEL_COEFFICIENT_INFERENCE_CLASSES`), and the default p-value at delta != 0
    shifts the integer levels (1..4 -> 1, 1.5, ..., 4.5), not the latent log-odds coefficient. The private score
    function takes `delta` so a CI search can pass `type` through.
  - Decided 2026-11-24 (owner): (a) + (d), no randomization CI, and the default p-value refuses `delta != 0` (done); routes (b) and (c) recorded in `ordinal_model_coefficient_randomization_confidence_intervals.md`; see [DECISION-v1.1.0-TODO-267b](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-267b).
- [ ] TODO-268 (added 2026-11-23, coordinator, owner request; from the OrdinalKKCLMM shard timeouts in calibration campaign 2026-11-15-e36c7710): **`InferenceOrdinalKKCLMM` randomization test: fewer redraws at large n.** `InferenceOrdinalKKCLMM`'s randomization test costs about 870 s per replicate at n = 1000 against 2.7 s for Wald (13.5 s at n = 50, 55 s at n = 200: 5x the data from 200 to 1000 costs 16x), which made its calibration shards time out (the planner side is fixed separately in v1.0.6).
  - Use fewer redraws when n is large (or a sequential Monte Carlo stopping rule, which EDI already has for
    randomization p-values), so the p-value resolution is kept where it matters (near alpha) and spent less elsewhere.
  - Done when: the redraw count or stopping rule is chosen, documented, and its effect on size and on the p-value's Monte
    Carlo error at alpha = 0.05 measured.
  - Status 2026-11-23 (agent): measured, default unchanged. EDI's sequential-MC stop works for this class unchanged, but
    only the randomization CI turns it on; a standalone p-value always draws all r. With the CI-search defaults
    (r = 501, batch 45, >= 100 draws, 99% band, threshold 0.05), simulated under the null: 34% of the draws, size 0.0536
    both ways, 1 of 20,000 decisions differs (0 of 20,000 at a 99.9% band); under 32-80% power: 51-59% of the draws, 0
    of 5,000 differ. The p-value is the prefix's (SD of the change 0.06 under the null). On the class (KK14, n = 200):
    98-135 s -> 25-37 s per p-value. Enabling it changes every p-value away from alpha, so it is an owner decision.
  - Decided 2026-12-03 (owner): (b) early stop on by default for every class's randomization p-value at r >= 200, every statistic (refit, studentized, score); see [DECISION-v1.1.0-TODO-268](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-268).
  - **Status 2026-12-01 (agent): blocked on the owner decision** (unblocked 2026-12-03: ruled (b), above). [DECISION-v1.1.0-TODO-268](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-268) was still pending (checked 2026-12-01), and enabling the stop changes p-values away from alpha. So no code was changed and nothing was re-measured. Since then the campaign side has been dealt with apart from this TODO: v1.0.6-TODO-227 halves dead shards and gives them a 180-minute timeout (all four `InferenceOrdinalKKCLMM` n = 1000 null units finished by wave 32 of campaign `2026-11-15-e36c7710`), and the v1.1.0-TODO-269 slow-unit cap (300 replicates) is on. Only the per-p-value cost for users is left, which is what this decision settles.
- [x] TODO-269 (added 2026-11-24, agent, owner request; follows v1.1.0-TODO-265 and v1.1.0-TODO-267): **Calibration study: run the KK CLMM score-statistic randomization test (`rand_score`), and an opt-in replicate cap for slow units.** [DECISION-v1.1.0-TODO-267](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-267) shipped `compute_rand_two_sided_pval(type = "score")` as an opt-in and rejected making it the default "until a full calibration run shows no power loss" (its revisit condition: a calibration run of `type = "score"` with size and power at least as good as the refit statistic). The study had no way to produce that run.
  - Done (2026-11-24, agent), for the NEXT campaign: tier 1 has a seventh, p-value-only procedure `rand_score`
    (`CAL_STUDY_TIER1_METHODS` / `CAL_STUDY_TIER1_PVAL_ONLY` in `calibration_study_common.R`), declared in
    `CAL_EXTRA_PVAL_PROCEDURES` (`calibration_fast_tier_common.R`): run only for the four `InferenceOrdinalKKCLMM*`
    links, as a copy of each `rand` task (same formula, right after it), calling `compute_rand_two_sided_pval(type =
    "score")` with the method's default r (501, as `rand`) and the design's cached draws (the same ones `rand` used;
    checked: one permutation-cache entry per design). The default `rand` still runs. Capability check: a task is added
    only if the installed EDI's class (or an ancestor) has the private `compute_clmm_score_rand_pval`, so an EDI
    without it (e.g. the campaign 2026-11-15-e36c7710 commit) is skipped cleanly. Downstream: raw rows and stats carry it
    as `inf_procedure = "rand_score"` (its own cell; no cell-key change, so older campaigns analyze unchanged); the roster
    counts it in `n_size`, not `n_cov`; the gate, convergence study, triage and plots take it as a variant of `rand`
    (new `EDI_INFERENCE_PROCEDURE_VARIANTS` + `inference_procedure_base_label()` in `R/EDI/R/inference_procedure_regime.R`:
    finite-sample, every convergence-registry layer of `rand`; kept out of `EDI_INFERENCE_PROCEDURE_REGIME`, which must
    stay the sentinel list); size and power only, no coverage; README "Procedures" / "Data" text. The planner's cost
    model needs no change (a class's cost sums `fit_secs` over its procedures; `rand_score` costs 0.4-0.7 s per row at
    n = 50 and ~6 s at n = 1000, against ~100 s and ~1,100-1,400 s for `rand`).
  - What runs where (`.github/workflows/calibration-study.yml`): from the campaign's PINNED commit: EDI itself, the roster
    (`build_calibration_study_roster.R`), the shards (`run_calibration_study.R` and the `calibration_study_common.R` /
    `calibration_fast_tier_common.R` / `calibration_common.R` / `calibration_study_stats.R` it sources), the wave merge
    and the balance backfill's data generation, and the acceptance list. From the run's own commit (`main`): the
    planner (`plan_calibration_study.R` + `calibration_study_plan_common.R` + `calibration_study_stats.R` +
    `calibration_study_costs.csv`), the analysis, convergence, triage, plots, design comparison, balance summary, README
    rendering, and the regime / convergence registry (`inference_procedure_regime.R`, sourced from the checkout). So
    `rand_score` starts with the first campaign pinned at a commit that has this change (the next monthly one); the
    running campaign 2026-11-15-e36c7710 never produces it, and its analysis is unchanged (checked on its real
    `stats/` files: same plan and wave with the cap off).
  - Default `rand` cost with the v1.1.0-TODO-265 kernel (measured 2026-11-24, this machine, `load_all(compile = FALSE)`
    of the working tree, src/EDI.so built after the kernel change, one replicate, single core, machine shared with an
    EDI install and other sessions): see the Status line below. It is well above ~3 min per replicate
    at n = 1000, so a cap was added (next bullet). For comparison the running campaign (old kernel, GitHub runners)
    measured 1,595-1,870 s per replicate (logit) and 996-1,066 s (Cauchit) at n = 1000; nearly all of it is `rand`
    with `~ .`.
  - Done (2026-11-24, agent), opt-in: planner slow-unit cap `--slow-unit-cap-secs S --slow-unit-cap-reps R` (default
    S = 0, off; R = 300): a screening unit whose estimated single-core cost per replicate (the planner's own, measured
    on the campaign once it has `--min-measured-reps`) exceeds S runs at most R replicates. Confirmation units are never
    capped. `plan.csv` gets `rep_cap` / `rep_cap_secs` (only when something is capped), the `--plan-only` call in the
    workflow now passes `--campaign-dir` so it writes the same plan, and the campaign README names the capped units.
    Workflow env `SLOW_UNIT_CAP_SECS: '0'`, `SLOW_UNIT_CAP_REPS: '300'`. Test:
    `testthat_bulk/test-calibration-slow-unit-replicate-cap.R`.
  - Dry run on the running campaign (real `ledger.csv`, `planned.csv`, `roster.csv`, `stats/`, `summary/confirm_cells.csv`
    from `origin/calibration-results` 0dcff7de) with S = 300, R = 300: 21 units capped, all null at n = 1000: the 16
    `InferenceOrdinalKKCLMM*` units (4 links x KK14 / KK21 / KK21stepwise / FixedBinaryMatch), 4 `InferenceCountKKGLMM`
    units (already 500 done) and `InferenceIncidCMH` on DesignFixedGreedy (379 s per replicate, already 1,000 done).
    11 of them are already past 300, so their extra replicates stay in the statistics and only the plan's target moves.
    It skips 2,213 replicates still to run (Probit and Cloglog at n = 1000 not started, 200 each; Cauchit two at 0,
    two at 400-429; logit 2-24 each): about 2,000 x ~1,000-1,900 s, i.e. ~600-1,000 core-hours, ~10-16 h of the
    campaign's 64 cores. Plan: reps_total 15,265,000 -> 15,260,300, units done 6,477 -> 6,478, shards left after this
    wave 2,544 -> 2,350; 80 of the wave's 256 shards change. It also lowers those cells' replicate counts (size MC SD at
    300 replicates 0.0126 vs 0.0097 at 500).
  - Status 2026-11-24 (agent), measured default `rand` cost per replicate (both formulas, wald + rand + rand_score),
    SeqOneByOneKK14, rep 1 (the study's seed), single core, this machine under load 4-11 of 12 (an EDI install and other
    sessions): n = 1000: logit 3,166 s (`rand` `~1` 1,012 s, `~.` 2,110 s), Probit 3,342 s, Cauchit 2,484 s; n = 200:
    logit 521 s, Probit 555 s, Cauchit 642 s. `rand_score` 0.5-2 s per row at n = 200 and 4-8 s at n = 1000. Cloglog and
    FixedBinaryMatch were stopped unfinished (too slow to wait for). This machine is slower than a GitHub runner (wald `~1`
    at n = 1000: 2.0-2.9 s here against 0.23-0.44 s in the campaign), so on runners expect very roughly 3-7x less, i.e.
    ~8-17 min per replicate at n = 1000: far above ~3 min, hence the cap. Lead, not verified: a same-process A/B at n = 1000
    (KK14 logit, r = 21, current R code, e36c7710 kernel swapped in by `sourceCpp`, no relink) gave `~1` 0.88-0.90 s per
    redraw with the old kernel against 1.54 s with the new one, while `~.` took 4.2-4.6 s per redraw with the new kernel
    (the old kernel's `~.` fit is rejected as non-stationary by the current R acceptance, so no `~.` comparison). That is
    not the 2.5-4.3x end-to-end speedup v1.1.0-TODO-265 reported on its data; worth re-measuring on an idle machine
    before relying on the new kernel to bring the campaign's n = 1000 cost down.
  - Status 2026-11-24 (agent): re-measured side by side; both measurements were right. The kernel change is 2.1-4.0x
    faster at n = 1000 `~.`, but the 60-node quadrature rule (v1.0.6-TODO-13) makes the current code 2.3-3x slower at
    `~1` and at n = 200 and only 0.85-1.6x at n = 1000 `~.`; see the 2026-11-24 A/B status under v1.1.0-TODO-265.
  - Decided 2026-11-24 (owner): (d), cap only the planner's slow-list classes, on now (300 s / 300 replicates); planner flag `--slow-unit-cap-scope` (default `slow_classes`) and workflow `SLOW_UNIT_CAP_SECS: '300'` done; see [DECISION-v1.1.0-TODO-269](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-269).
  - Tests: new `test-calibration-kk-clmm-score-randomization-procedure.R` (task insertion, capability check, the call,
    registry variant, roster counts, a real n = 50 replicate on the same draws) and
    `test-calibration-slow-unit-replicate-cap.R`; a `rand_score` case in `test-calibration-gate-regime-levels.R`; the
    roster check in `test-calibration-class-major-order.R` counts every p-value-only procedure. All 12 calibration and
    registry test files pass (dev EDI via `load_all(compile = FALSE)`).
  - **Status 2026-12-01 (agent): done.** Both parts are on `main` (`rand_score` since `dd161678`, 2026-11-24) and the
    cap is live.
    - Cap: `calibration-study.yml` has `SLOW_UNIT_CAP_SECS: '300'` / `SLOW_UNIT_CAP_REPS: '300'`. Campaign
      `2026-11-15-e36c7710`'s README (wave 61) lists 20 capped screening units (CountKKGLMM and the four OrdinalKKCLMM
      links), and `plan.csv` carries `rep_cap = 300` on them.
    - `rand_score`: re-ran `test-calibration-kk-clmm-score-randomization-procedure.R` on the installed EDI (1.0.5), all
      pass; `test-calibration-class-major-order.R` passes too.
    - Left, outside this TODO: `rand_score` data first appears in the next campaign pinned at a commit with it. The
      score-vs-refit comparison that [DECISION-v1.1.0-TODO-267](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-267)'s
      revisit condition asks for is read from that campaign.

<a id="todo-346"></a>

- [ ] TODO-346 (added 2026-12-24, agent, owner ruling DECISION-v1.0.7-TODO-269b; low priority): **Time reusing the probit density in
  `cdf_pdf_fpdf()` for portable builds.**
  - `cdf_pdf_fpdf()` (`R/EDI/src/ordinal_fixed_link_helpers.h`) computes the normal density twice for probit, in `pdf()` and again in
    `pdf_derivative()`. Without `-fno-math-errno` the compiler cannot merge the two `exp` calls (2.32 calls per cutpoint
    in the Hessian against 1.32 with that flag), so only portable builds would gain.
  - Reusing the density (`f = dnorm_fast(z)`, `fp = -z * f`) was bit-identical on 1.2 million points, except the sign of a NaN for NaN input
    at `-O2`. Not timed, and not tested in full fits.
  - Audit decision: `compiled-code-d0a2f4b8c`.
  - Done when: the change is at least 2% faster in a portable build with bit-identical fits and is merged, or it is not and the audit
    id is dismissed with that reason.

<a id="todo-277"></a>

- [ ] TODO-277 (moved 2026-11-29 from `release_v1_0_7.md → TODO-213`, owner ruling [DECISION-v1.0.7-TODO-213](COMPLETED_DECISIONS.md#DECISION-v1.0.7-TODO-213): all steps in v1.1.0; originally added 2026-11-29, agent, owner request; absorbs `release_v1_0_7.md → TODO-200`): **The "fit unstable -> drop covariates and refit" step has
  no single implementation: at least seven loops with different triggers, orders, thresholds and endpoints, and no
  user control.** Plan and full inventory:
  [`covariate_drop_on_instability.md`](../new_feature_plans/v1_0_7/covariate_drop_on_instability.md).
  - Owner request 2026-11-29: "audit the codebase to make sure the numerically unstable -> drop covariate loop is
    standard throughout and has one implementation with arguments the user can specify."
  - Found (2026-11-29 audit, read plus timed under `load_all(compile = FALSE)`): the shared
    `fit_with_hardened_qr_column_dropping()` (53 call sites) takes its trigger from each caller's `fit_ok()` (|coef|
    caps of 5, 10, 15, 25, 50, 100, 1e4 or none; convergence checked at some sites only) and walks columns in reverse
    design order, one per refit; g-computation drops the largest |coef|; negbin wrappers drop by reverse QR pivot on
    errors only; hurdle / KK marginal jump to treatment-only silently; KK classes use correlation ladders.
  - Wrong output: 26 sites pass `required_cols = 2L`, so the walk's last fit has no intercept (verified: the attempt
    sequence ends `1+T | T`); two gm sites (`inference_incidence_risk_diff.R` L278, `inference_count_quasipoisson.R`
    L292) pass none, so the treatment is dropped last. Results depend on column order: on one synthetic separated
    design (n = 600, 30 covariates) `InferenceIncidLogRegr` gives 0.550 with 0 covariates kept (31 fits) or 0.792 with
    29 kept (2 fits) depending only on whether the separating column is first or last.
  - Cost: bootstrap draws rerun the walk on every resample (28.8 fits per draw vs 0.9); absorbs v1.0.7-TODO-200 (below).
  - Silent: an exhausted walk returns the required-only fit with no warning and 13 callers accept it unchecked.
  - Plan steps: M1 endpoint fix (`c(1L, 2L)` everywhere, warn on exhaustion) and M2 cache plus fit budget
    (= v1.0.7-TODO-200) are bug fixes; M3 one helper `edi_fit_with_covariate_drop()` (no result change); M4 the
    `covariate_drop = edi_covariate_drop_control(...)` constructor argument; M5 move the hand-rolled loops; M6 default
    drop order `"diagnostic"`; M7 docs (`@param harden` is wrong today).
  - Decided 2026-11-29 (owner): every recommendation (one `covariate_drop = edi_covariate_drop_control(...)` constructor argument, default order `"diagnostic"`, defaults may change results, GLM / incidence / count first) and all of M1-M7 in v1.1.0; see [DECISION-v1.0.7-TODO-213](COMPLETED_DECISIONS.md#DECISION-v1.0.7-TODO-213).
  - Done when: every instability drop goes through one helper; a structural test fails on any new hand-rolled drop
    loop; the section-2 cases of the plan have golden tests; the `tanf` rows (formerly v1.0.7-TODO-200) finish within 120 s.
  - Absorbed v1.0.7-TODO-200 (added 2026-11-29, agent; found by v1.0.7-TODO-236): **Under quasi-separation the hardened GLM fit drops
  one column per refit until it gives up, ~40 logistic fits per draw, on every randomization and bootstrap draw.**
  `tanf` (`success`, n = 2,346, 16 covariates, 12.9% missing, imputed matrix 44 columns) carries post-assignment
  columns (`recert_status`, `denial_reason`, `date_of_recert`, `recert_status_dcas`) that almost determine the outcome;
  EDI drops the exact predictor (`recert_statusProcessed`, `edi_perfect_predictor_warning`) but the rest still
  quasi-separate. Run alone on one core (`--cores 1 --timeout 600`): `InferenceIncidLogRegr` estimate 5.2 s, rand p
  (r = 49) 252 s, bootstrap (B = 49) 228 s; `InferenceIncidBinomialIdentityRiskDiff` rand 226 s, boot 310 s;
  `InferenceIncidGCompRiskDiff` 175 s / 175 s; `InferenceIncidGCompRiskRatio` rand 188 s. So these timeouts are
  per-fit cost, not contention. Rprof: 99% in `fast_logistic_regression_cpp` under
  `private$fit_with_hardened_qr_column_dropping()` (`R/EDI/R/inference_all_abstract.R` ~L1493). A trace of one draw
  shows fits at p = 44, 43, 42, ... 26 ..., each 0.2-0.37 s, `converged = FALSE`, max |beta| 1e4 to 3e5: the loop
  removes one pivot column per attempt and refits, and since no subset converges it walks the whole column list (130
  logistic fits for r = 3). Nothing is remembered across draws, so every draw repeats the walk. Imputation runs once
  per (trial, outcome) in the runner's parent (20 s on `tanf`), not per call or per resample.
    - Options: stop the walk early (a cap on attempts, or drop the columns with diverging coefficients in one step),
      reuse the full-sample fit's final keep set as the first attempt on each draw, or refuse quasi-separated fits with a
      warning. Which result the class should report is a statistical choice; the speed fix alone is not.
    - Repro: `Rscript R/dev_tests/real_data_crash_corpus.R --datasets tanf --classes InferenceIncidLogRegr --cores 1 --timeout 600`.
    - Corpus at the 120 s limit (2026-11-29 rebase): `InferenceIncidProbitRegr` on `tanf` now finishes (rand 53 s, boot
      43 s); `LogRegr`, `ModifiedPoisson`, `GCompRiskDiff`, `GCompRiskRatio`, `LogBinomial` and
      `BinomialIdentityRiskDiff` still time out (30 baseline rows, now citing v1.1.0-TODO-277).
    - Done when: a quasi-separated draw costs a bounded number of fits (a test counts them on synthetic data), and the
      `tanf` corpus cases finish within 120 s or refuse with a reason.
    - Subsumed 2026-11-29 by v1.0.7-TODO-213, now this TODO: it is the plan's step M2
      (cache the point fit's keep set for every draw, a fit budget per draw). Mechanism found by the audit: bootstrap
      draws rerun the walk from the full design on every resample (28.8 fits per draw vs 0.9 on a synthetic separated
      design, n = 600, p = 30), and randomization draws do the same whenever the point fit failed (`best_X_colnames`
      stays NULL). Closed by step M2.

- [x] TODO-296 (added 2026-12-03, agent, owner request; (a) done 2026-12-03, (b) deferred; found while writing
  `../new_feature_plans/v1_1_0/randomization_score_statistic_all_classes.md` rule 3): **KK CLMM
  `compute_rand_two_sided_pval(type = "score")` must refuse, or recompute its scores, when redraws carry their own
  pairings (`permutations$m_mat`)**
  - Problem: the score statistic (v1.1.0-TODO-267, `compute_clmm_score_rand_pval()`,
    `R/EDI/R/inference_ordinal_KK_clmm_abstract.R` ~L295-333) computes its per-unit scores once from the observed
    pairing (`clmm_group_id()`) and reads only `permutations$w_mat`. On `DesignSeqOneByOneKK21stepwise` with
    `condition_on_ws_for_rand_tests = FALSE` the redraws replay the full sequential rule and form their own pairs,
    which `generate_permutations()` returns as `permutations$m_mat` (`R/EDI/R/inference_all_abstract_rand.R`
    ~L1363-1368). The score path ignores them, so its statistic depends on the realized assignment through the
    observed pairing and the test is no longer exact. The same holds for user-supplied `permutations` with an
    `m_mat`. Found by reading the code; not yet reproduced.
  - Not affected: KK14 and KK21 (redraws keep the observed pairs and that conditioning is exact,
    `design_seq_one_by_one_KK21.R` ~L401), and KK21stepwise with the default `condition_on_ws_for_rand_tests = TRUE`
    (conditions on the realized pairs, approximate and documented, the same as the default refit statistic).
  - Fix: (a) refuse `type = "score"` with a classed `edi_unsupported_procedure` condition when `permutations$m_mat`
    is non-NULL, naming the design setting; or (b) compute one null fit per distinct replayed pairing and score each
    redraw against its own pairing. (a) first; (b) only if the exact-replay mode needs the score statistic.
  - Tests: a KK21stepwise design with `condition_on_ws_for_rand_tests = FALSE` refuses `type = "score"` (or, under (b),
    matches a reference that refits the null per pairing); supplied `permutations` with an `m_mat` refuse too; KK14 /
    KK21 results unchanged. Document the restriction in the `type` parameter's roxygen.
  - The all-classes plan (v1.1.0-TODO-300, was v1.2.0-TODO-271) uses the same guard in its shared plumbing (its TODO-1); land this first or
    fold it in there.
  - Done (a) 2026-12-03 (agent, owner request; R only, no rebuild; Rd not regenerated): `compute_clmm_score_rand_pval()`
    returns NA with a classed `edi_unsupported_procedure` warning (reason `kk_clmm_score_rand_requires_fixed_pairs`)
    when `private$rand_draws_depend_on_delta()` is TRUE (checked before any draw, so the slow replay never runs), or
    when the supplied or generated permutations carry pairings (`m_mat`, or draws with `m_vec`). The `type` roxygen
    documents it. Note: `DesignSeqOneByOneKK21` itself also has the exact-replay switch
    (`design_seq_one_by_one_KK21.R` ~L442-459), not only KK21stepwise. Test:
    `R/dev_tests/testthat_bulk/test-ordinal-kk-clmm-score-randomization-refuses-replayed-pairs.R`.
  - (b) not built. The first reason given (2026-12-03), that exact-replay draws are nearly all NA, was checked the
    same day and no longer holds: on the installed build (07:04, which includes the uncommitted v1.0.7-TODO-226 replay
    rework) a KK21stepwise exact-replay design with `InferenceContinKKOLSOneLik` gave 0 of 30 NA statistics on the
    default p-value path, at delta = 0.5, and with supplied draws, because the reusable worker now installs each
    redraw's own pairing (`m_vec` from `m_mat`). The Dec 2 learning described the code before that rework. (b) stays
    unbuilt because nothing needs the score statistic in exact-replay mode yet; build it if exact replay becomes a
    supported mode for CLMM randomization tests. The guard calls `rand_draws_depend_on_delta()` defensively, since that
    method arrives with the v1.0.7-TODO-226 work.
  - Ticked 2026-12-03 (owner request) with (b) deferred: reopen, or open a new TODO, if exact replay becomes a
    supported mode for the CLMM score randomization test. Until then the guard's refusal is the intended behaviour.

- [ ] TODO-297 (from v1.0.7-TODO-30): Remove the deprecated `robust_negbinreg()` export
  after the v1.0.7 deprecation period. Remove its Rd, tests specific to the old export, and
  inventory entry, and regenerate the API registries. The matrix-based alternative is
  `fast_negbin_regression_with_var()`.

- [ ] TODO-298 (added 2026-12-03, Claude, owner request): **`get_summary()`: confidence intervals, public
  coefficient / vcov accessors, and a treatment row that follows the stored switches**
  - Today: `get_summary()` (`R/EDI/R/inference_all_abstract.R` ~L368, table built by `edi_build_summary_table()`
    ~L1901) prints Estimate / Std. Error / z or t / Wald p-value. It shows every coefficient (intercept, covariates,
    treatment) when the class caches named `full_coefficients` and `full_vcov` with the treatment name among them, and
    a one-row treatment summary otherwise (model-free classes, KK OLS-style internal names, classes that cache no
    vcov). It has no CI columns, always uses the raw estimate (`compute_raw_estimate()`) and Wald, and ignores
    `testing_type` and `estimate_type`. `full_coefficients` / `full_vcov` are reachable only through
    `private$cached_values`; there is no public accessor.
  - Part 1 (no decision needed): add an `alpha = 0.05` argument and two CI columns to the table (Wald, from the same SE
    and df, t quantiles when df is finite); the treatment row's CI equals `compute_asymp_confidence_interval(alpha)`
    whenever its SE is the Wald SE (the v1.0.7-TODO-86 rule). Add public `get_coefficients()` and `get_vcov()`
    (named vector / matrix, or NULL when the class has no full fit), documented once in the root class. Keep the
    never-errors contract: unavailable pieces are NA.
  - Part 2 (gated): make the treatment row follow the stored `testing_type` (Wald, score, gradient, LR, Bartlett
    variants) and `estimate_type`, with a column or footnote naming the procedure used; the intercept and covariate
    rows stay Wald (most classes have no LR / score / resampling code for a nuisance coefficient) and say so.
    - Decided 2026-12-04 (owner): (d) unified four-verb API with procedure specs and smart defaults (v1.1.0-TODO-299); see [DECISION-v1.1.0-TODO-5h](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-5h).
  - Part 3 (owner, 2026-12-03): what the intercept and covariate (β_j) rows offer. In a randomized design the β_j are
    nuisance terms with no causal meaning, so they get only what is cheap or comes as a byproduct; the table says in a
    footnote which procedure each row used.
    - **Robust (HC) SE:** yes, once v1.1.0-TODO-294 lands. The sandwich is a full matrix, so every coefficient's SE
      comes at once. Use: covariate tables in papers (reviewers ask for robust SEs).
    - **Bias-corrected estimates** (Firth, Cox–Snell, `jackknife_bc`, `param_bootstrap`): yes, show the corrected β_j
      when the correction produced the full vector. Firth and Cox–Snell give the vector anyway; `jackknife_bc` and
      `param_bootstrap` need the full coefficient vector kept per replicate. Use: small samples and separation (Firth
      also keeps a separated covariate's coefficient finite).
    - **Bootstrap:** percentile only. Keep the coefficient vector per replicate and report percentile CIs for the β_j;
      no studentized or BCa intervals (they need per-replicate SEs or a jackknife of each coefficient). The bootstrap is
      a valid design-respecting distribution for β_j.
    - **Interaction terms (treatment × covariate):** effect modification is a real target of inference; each such
      coefficient is treatment-like, so it is the one β_j case for full LR / score treatment, if EDI ever supports
      interactions.
    - **LR, score, gradient, Bartlett:** no. One null refit per coefficient, often with no existing code path, for a
      nuisance target.
    - **Randomization tests and CIs:** never; the covariates were not randomized, so randomization says nothing about
      β_j. The table must not show a randomization result on a β_j row.
  - Tests: CI columns match `compute_asymp_confidence_interval()` on the treatment row for OLS, logistic, Poisson and
    Cox; `get_coefficients()` / `get_vcov()` agree with the printed table and return NULL on a model-free class (e.g.
    a log-rank class); one-row fallback still never errors (extend `test-get-summary-all-classes.R`). Part 2: the
    treatment row's p-value equals the stored-`testing_type` method's p-value.
    Part 3: β_j percentile bootstrap CIs come from the same replicates as the treatment's; a corrected β_j row matches
    the correction's own vector; HC β_j SEs match the sandwich diagonal; no β_j row ever carries a randomization result.
  - Status 2026-12-12 (agent, plan `unified_procedure_api.md` TODO-8): parts 1 and 3 built (CI columns on the
    no-argument table, `get_coefficients()` / `get_vcov()` on the root class, the beta_j rows of
    `get_summary(procedure = )`: Wald / sandwich SEs, corrected vector hook, percentile bootstrap CIs from the
    treatment's own resamples, no randomization on a beta_j row); tests `test-unified-api-get-coefficients-and-vcov-contracts.R`,
    `test-unified-api-summary-beta-rows-*.R`. Part 2 is carried by the unified API (DECISION-v1.1.0-TODO-5h). Open: the
    Rd regeneration below; no estimate type returns a coefficient vector yet (Firth / Cox-Snell are v1.4.0-TODO-14),
    so the corrected-vector rows are tested through the helper only.
  - Decided 2026-12-15 (owner): (c) `get_vcov(procedure = "auto")`, the covariance behind the Wald SE of the procedure the user ran; see [DECISION-v1.1.0-TODO-298d](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-298d).
  - Decided 2026-12-15 (owner): (c) treatment row only; see [DECISION-v1.1.0-TODO-298c](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-298c).
  - Decided 2026-12-12 (owner): each coefficient's own Bell-McCaffrey / Imbens-Kolesar df on its beta_j row; see [DECISION-v1.1.0-TODO-298b](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-298b).
  - Decided 2026-12-15 (owner): (a) dedicated replay pass, as built; see [DECISION-v1.1.0-TODO-298a](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-298a).
  - Rd: regenerate the root-class page; NEWS entry.

- [ ] TODO-299 (added 2026-12-04, Claude, owner request; moved from v2.0.0 the same day, owner: "We shouldn't wait
  until v2.0.0. It's already unwieldy"): **One entry point per quantity: `compute_estimate` / `compute_se` /
  `compute_pval` / `compute_ci` (plus `get_summary()`), with procedure specs and smart defaults.**
  - Plan: `../new_feature_plans/v1_1_0/unified_procedure_api.md` (draft, for owner review; its TODO-1 to TODO-11).
  - Also settles [DECISION-v1.1.0-TODO-272c](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-272c) (owner 2026-12-03): Beta, ZOIB and
    FractionalLogit get one randomization p-value wiring under the new API.
  - Every choice becomes an argument: `estimand`, `estimate_type` and a procedure spec per family (`edi_wald()`,
    `edi_asymp()`, `edi_bootstrap()`, `edi_randomization()`, `edi_exact()`, `edi_jackknife()`, …). Every argument has a
    deterministic smart default recorded on the result; caches are keyed on the resolved spec. The old per-procedure
    methods and the stored switches are removed in v1.1.0 (defunct stubs that name the replacement). Revises DECISION-v1.1.0-TODO-5a / -5b if
    adopted; absorbs v1.1.0-TODO-298 parts 2 and 3; the v1.1.0-TODO-5 stateful switch becomes the per-call argument.
  - Decided 2026-12-04 (owner): (d) unified four-verb API with procedure specs and smart defaults (v1.1.0-TODO-299); see [DECISION-v1.1.0-TODO-5h](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-5h).
  - Decided 2026-12-04 (owner): `estimate_type = "auto"` always resolves to `"raw"` (Firth opt-in only); see [DECISION-v1.1.0-TODO-299c](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-299c).
  - Decided 2026-12-04 (owner): `edi_asymp(test = "auto")` is `"lik_ratio"`, else `"score"` (Bartlett opt-in); see [DECISION-v1.1.0-TODO-299d](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-299d).
  - Decided 2026-12-04 (owner): (a) bootstrap `type = "auto"` keeps each class's 1.0.x default; see [DECISION-v1.1.0-TODO-299e](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-299e).
  - Decided 2026-12-04 (owner): (a) likelihood classes default to Wald with the TODO-294 HC SE; see [DECISION-v1.1.0-TODO-299f](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-299f).
  - Decided 2026-12-04 (owner): (a) raise `B` / `r` defaults (999 / 1999 by tail count) and enumerate exactly at most 10,000 assignments; see [DECISION-v1.1.0-TODO-299g](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-299g).
  - Decided 2026-12-04 (owner): (a) `edi_result` is a classed numeric with attributes; see [DECISION-v1.1.0-TODO-299h](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-299h).
  - Decided 2026-12-04 (owner): remove the old methods and setters in v1.1.0, no deprecation period; see [DECISION-v1.1.0-TODO-299b](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-299b).
  - Decided 2026-12-04 (owner): one-sided p-values on every family that can support it (signed statistics; Bartlett variants and symmetric types refused); see [DECISION-v1.1.0-TODO-299a](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-299a).
  - Decided 2026-12-06 (owner): Suite / SimulationFramework results in long format, one row per call; see [DECISION-v1.1.0-TODO-299y](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-299y).
  - Decided 2026-12-06 (owner): Suite / Sim long format with value vectors, per-request `quantities`, one seed per request, subsampling / m-out-of-n kept out; see [DECISION-v1.1.0-TODO-299aa](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-299aa).
  - Decided 2026-12-06 (owner): (a) `seed = "auto"` falls back to the design seed before a session draw, every resampling family; see [DECISION-v1.1.0-TODO-299ag](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-299ag).
  - Decided 2026-12-06 (owner): (a) once-per-object warnings fire once per resampling verb call; see [DECISION-v1.1.0-TODO-299af](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-299af).
  - Decided 2026-12-06 (owner): parametric-bootstrap runs always seeded under the verbs, seedless test deleted in Phase 4; see [DECISION-v1.1.0-TODO-299ae](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-299ae).
  - Decided 2026-12-06 (owner): all 11 Suite / SimulationFramework long-format choices confirmed as built; see [DECISION-v1.1.0-TODO-299ab](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-299ab).
  - Decided 2026-12-06 (owner): restore all three (KK multinomial bootstrap, PropGCompMeanDiff Wald, Wilcox jackknife-replicate test leg); see [DECISION-v1.1.0-TODO-299ac](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-299ac).
  - Decided 2026-12-06 (owner): unregistered subclasses use the nearest registered ancestor's entry (live overlay); run diagnostics on results; list-valued m / b dropped; jackknife_bc refusal carries the class reason; see [DECISION-v1.1.0-TODO-299ad](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-299ad).
  - Decided 2026-12-06 (owner): (d) refuse on interval-censored RMST / KM difference, naming edi_bootstrap(); see [DECISION-v1.1.0-TODO-299x](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-299x).
  - Decided 2026-12-06 (owner): (a) rebuild the argument-combination harness from the registry schema; every consumer reads the registry; see [DECISION-v1.1.0-TODO-299w](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-299w).
  - Decided 2026-12-06 (owner): (a) keep refusing `resample` on PropGCompMeanDiff; (b) as v1.2.0-TODO-279; see [DECISION-v1.1.0-TODO-299v](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-299v).
  - Decided 2026-12-06 (owner): (a) refuse one-sided on InferenceCountPoisson; (c) as v1.2.0-TODO-278; see [DECISION-v1.1.0-TODO-299u](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-299u).
  - Decided 2026-12-06 (owner): (a) fallback interval at 1 - alpha (bug fix); see [DECISION-v1.1.0-TODO-299r](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-299r).
  - Decided 2026-12-06 (owner): estimand as a spec `edi_estimand(name, ...)`, strings as shorthand; see [DECISION-v1.1.0-TODO-299z](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-299z).
  - Decided 2026-12-06 (owner): (a) accept the 53 draws cases as golden exceptions; see [DECISION-v1.1.0-TODO-299s](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-299s).
  - Decided 2026-12-06 (owner): (c) remove `shift`, derive it from the estimand's scale (same transform as 1.0.x); see [DECISION-v1.1.0-TODO-299t](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-299t).
  - Decided 2026-12-04 (owner): (a) refuse one-sided Zhang with Stouffer; see [DECISION-v1.1.0-TODO-299p](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-299p).
  - Decided 2026-12-04 (owner): (a) add exact type `"Jonckheere_Terpstra"`; see [DECISION-v1.1.0-TODO-299q](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-299q).
  - Decided 2026-12-04 (owner): (a) `edi_randomization(on_search_failure = )`, default `"fallback"`, `procedure_used()` names the fallback; see [DECISION-v1.1.0-TODO-299o](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-299o).
  - Decided 2026-12-04 (owner): (a) keep the verbs' behaviour where the gate exposed old-method bugs (NEWS behaviour changes); see [DECISION-v1.1.0-TODO-299i](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-299i).
  - Decided 2026-12-04 (owner): (a) adopt the extra spec vocabulary Phase 1 added, as named; see [DECISION-v1.1.0-TODO-299j](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-299j).
  - Decided 2026-12-04 (owner): (a) every unmapped old argument gets a home (`resample`, spec arguments, `edi_numerics()`); `rand_bootstrap_draws` dropped; see [DECISION-v1.1.0-TODO-299k](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-299k).
  - Decided 2026-12-04 (owner): (c) `delta` is a real-line shift with null 0; the registry refuses a nonzero `delta` on ratio estimands; see [DECISION-v1.1.0-TODO-299l](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-299l).
  - Decided 2026-12-04 (owner): (c) accessors `procedure_used()`, `resampled_draws()`, `test_statistic()`, `estimated_bias()`; see [DECISION-v1.1.0-TODO-299m](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-299m).
  - Decided 2026-12-04 (owner): (a) flag the GCompRiskDiff case nondeterministic and open v1.1.0-TODO-301 (warm-start dependence of draws); see [DECISION-v1.1.0-TODO-299n](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-299n).
  - Decided 2026-12-07 (owner): `edi_wald()` on `InferenceIncidNewcombeRiskDiff` is refused, naming `edi_asymp(test = "native")`; see [DECISION-v1.1.0-TODO-299al](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-299al).
  - Implemented 2026-12-07 (agent): the Wald family's validator refuses `edi_wald()` with the class SE on a class declaring `wald_unavailable` (reason `wald_no_standard_error_use_native`); test `test-newcombe-edi-wald-refused-names-native-test.R`.
  - Decided 2026-12-11 (owner): architecture fix, a separate `asymptotic_inference` capability for `edi_asymp()`, `wald` means a Wald SE; see [DECISION-v1.1.0-TODO-299am](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-299am).
  - Decided 2026-12-07 (owner): superseded by the revised 299ah (rand-CI refusal for `InferencePropGCompMeanDiff` stays as 1.0.x); see [DECISION-v1.1.0-TODO-299ak](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-299ak).
  - Decided 2026-12-07 (owner): superseded by the revised 299ah (`InferenceRandCustom` follows its response type); see [DECISION-v1.1.0-TODO-299aj](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-299aj).
  - Decided 2026-12-07 (owner): (b) add `inf$get_supported_values(family, arg, verb)`, registry-driven; see [DECISION-v1.1.0-TODO-299ai](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-299ai).
  - Decided 2026-12-07 (owner), revised the same day: shift by response type as 1.0.x (log for count / survival, logit for proportion); incidence and ordinal refuse delta ≠ 0 and rand intervals; see [DECISION-v1.1.0-TODO-299ah](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-299ah).
  - Decided 2026-12-12 (owner): accept independent draws for calibration rand_score; see [DECISION-v1.1.0-TODO-299ao](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-299ao).
  - Done 2026-12-13 (Claude), DECISION-v1.1.0-TODO-299ao (a): the runner comment on `CAL_EXTRA_PVAL_PROCEDURES`
    (`calibration_fast_tier_common.R`) and the README renderer now say `rand_score` uses its own draws;
    `test-calibration-kk-clmm-score-randomization-procedure.R` checks each procedure on its own (valid p-value, no CI,
    one cache entry per procedure, reproducible rerun, `rand` alone unchanged by `rand_score`): 8 tests pass. NEWS note.
  - Done 2026-12-13 (Claude), bug fix with the owner's chosen value (owner 2026-12-12: "the Wald seed use
    min(2 * alpha, 0.99). Ensure it's documented"): `get_randomization_ci_seed_candidates()` built its Wald /
    asymptotic seed intervals at `alpha * 2`, not a valid level for alpha >= 0.5 (classes that validate alpha, e.g.
    `InferenceContinOLS` / `InferenceCountPoisson`, lost the Wald seed and the Wald fallback; the others got a
    reversed interval). Now `edi_rand_ci_seed_alpha(alpha) = min(2 * alpha, EDI_RAND_CI_SEED_ALPHA_MAX = 0.99)`
    (`inference_all_abstract_rand_ci.R`), with the matching quantile `edi_rand_ci_seed_z()` in the SE guesses
    (also the score-CI search in `inference_all_abstract_rand.R`); identical below alpha = 0.495. Documented in
    `edi_randomization()` details and `edi_numerics(ci_search_seed)` (Rd hand-edited) and NEWS (Bug fixes). Test
    `test-randomization-ci-wald-seed-at-large-alpha.R` (fails 5 expectations under the old rule).
  - Phase 5 started 2026-12-13 (Claude, owner request "do phase 5 of the unified api"). Owner scope: the first flip
    (DECISION-v1.1.0-TODO-299g) now; flips 2-4 are recorded as blocked (plan §14 status). Done 2026-12-13, first flip:
    "auto" `B` / `r` from `R/EDI/R/unified_api_draw_defaults.R` (bootstrap families 999 for p-values / SEs, 25 / 50
    draws per interval tail; randomization and bootstrap randomization 999 / 1999; parametric bootstrap 199 kept),
    exact enumeration with the R6 cost guard behind the new `edi_randomization(enumeration = )` (cheap statistics in
    `EDI_RAND_CHEAP_REFIT_STATISTIC_CLASSES`), the resolved `B` / `r` always passed to the private implementations,
    an interval's resolution keyed on its alpha. Test `test-unified-api-draw-defaults-and-exact-enumeration.R`
    (exact p-values equal brute force); NEWS; Rd hand-edited (`edi_wald.Rd`); schema contracts CSV regenerated.
  - Decided 2026-12-13 (owner): studentized wins over score as the default randomization statistic on the 289b classes once it exists; see [DECISION-v1.1.0-TODO-299ap](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-299ap).
  - Decided 2026-12-15 (owner): 299g as built except bootstrap SE B keeps 501, plus user cap `edi_randomization(max_N_W_exact_enumeration = 10000L)`; notation N_W; see [DECISION-v1.1.0-TODO-299aq](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-299aq).
  - Decided 2026-12-15 (owner): Phase 5 closed on flip 1; flips 2–4 handed to HC plan TODO-10 / TODO-25 and the 289 plan's TODO-8; see [DECISION-v1.1.0-TODO-299ar](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-299ar).
  - Moved 2026-12-15 (owner): plan TODO-12 (remove the defunct stubs) to `release_v1_4_0.md` v1.4.0-TODO-25, which also removes the defunct-argument errors. Superseded later the same day by DECISION-v1.1.0-TODO-299as (below): the stubs are removed in v1.1.0; v1.4.0-TODO-25 keeps only the defunct-argument errors.
  - Decided 2026-12-15 (owner): remove the per-object defunct procedure-method stubs now, in v1.1.0 (amends the stub part of DECISION-v1.1.0-TODO-299b); see [DECISION-v1.1.0-TODO-299as](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-299as).
  - Decided 2026-12-15 (owner, "those argument errors also go in v1.1.0"): the `edi_defunct_argument` errors are removed in v1.1.0 too; a removed argument is now an ordinary unknown-argument error, and v1.4.0-TODO-25 is closed; see [DECISION-v1.1.0-TODO-299as](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-299as) (amended).
  - Status 2026-12-15 (later): stubs removed (`unified_api_defunct.R`, `unified_api_defunct_table.R`, `generate_defunct_procedure_methods.R` deleted; no install call in `Inference$initialize()` / `duplicate()`); plan TODO-12 is done for the stubs. The `edi_defunct_argument` errors were removed later the same day too (owner amendment, above).
  - Status 2026-12-16 (agent, coordinator request): six test files still replaced an implementation by assigning to the removed public name on the object (`stub_method(inf, "approximate_*_distribution_beta_hat_T", f)` / `wna_stub(inf, "compute_bootstrap_*", f)`), which went through the defunct stub's active binding; with the stubs gone they errored with `no binding for "approximate_..."` (or a locked-environment add). That was 35 erroring tests, under `load_all(compile = FALSE)` and the installed EDI alike. Fixed in the tests only: each file's stub helper now sends a name the object no longer binds to `edi_test_removed_method(env, name) <- f`, which replaces the private implementation as the stub did. Files: `R/EDI/tests/testthat/test-bayesian-wald-pval-se-na-warns-and-nested-resampling-restores-operation.R`, `test-bootstrap-pval-min-valid-fraction.R`, `test-rand-bootstrap-pval-na-rm-false-every-path.R`; `R/dev_tests/testthat_bulk/test-rand-and-bootstrap-pval-silent-na-warns.R`, `test-rand-bootstrap-ci-and-bayesian-bca-silent-na-warns.R`, `test-wald-se-unavailable-returns-na-never-bootstrap.R`. All 48 tests in them pass (356 expectations). The search matched only literal removed names in stub / `assign` / `unlockBinding` calls, so a helper that gets the name from a variable would not have been found; a full-suite run would catch those.

- [ ] TODO-300 (added 2026-12-02 as v1.2.0-TODO-271, agent, owner request: "write a new plan to implement type=score
  for randomization tests throughout the inference classes"; moved to v1.1.0 2026-12-03, owner): **`type = "score"` randomization p-values for every inference class**
  - Owning plan: `../new_feature_plans/v1_1_0/randomization_score_statistic_all_classes.md → TODO-1..13`, in order: shared
    plumbing (generalizing the KK CLMM version, DECISION-v1.1.0-TODO-267), inventory and validity audit, then the
    families (continuous, incidence, count, ordinal, proportion, survival, KK GLMM / GEE / compound), calibration of
    `rand_score` for every class, then the owner's per-family default decision; the additive-family randomization CI
    (plan TODO-13, required: owner 2026-12-03); optional studentized (weak-null) piece.
  - Opt-in, default unchanged; p-values at delta = 0 (no sharp null for nonlinear coefficients); per-unit scores in C++
    (owner rule 2026-12-02).
  - Why: one null fit plus a dot product per redraw instead of a refit (KK CLMM: ~600-3,000x per p-value), no per-redraw
    optimization failures, exact under the sharp null; the randomization p-value is 77% of calibration CPU.
  - Ordering with v1.2.0-TODO-270 (native refit loop): this now lands a release earlier, so the per-family
    default-statistic decision (plan TODO-11) is in before TODO-270 builds the refit loop for hurdle / zero-inflated.
  - API: build on v1.1.0-TODO-299 (`unified_procedure_api.md`), which removes the per-call `type` argument; the score
    statistic becomes a choice in the randomization procedure spec. The shared plumbing (plan TODO-1) absorbs the
    v1.1.0-TODO-296 refuse-on-replayed-pairs guard.
  - Early stop: the score p-value uses the same sequential-MC stop as every other statistic
    ([DECISION-v1.1.0-TODO-268](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-268) (b)); the shared plumbing routes it
    through `compute_two_sided_pval_with_sequential_mc()`, not the KK CLMM version's all-r `crossprod`.
  - Randomization CIs: additive (continuous) families, the four Weibull AFT survival classes (log-time shift), the
    proportion classes (logit shift, mapped to a mean-difference CI) and the count classes (rounded log shift,
    approximate; DECISION-v1.1.0-TODO-300f) get one via plan TODO-13 (one null fit per delta; required, owner 2026-12-03: "TODO13 is
    not optional"); other nonlinear-coefficient families have no sharp null at delta != 0, so the score type gives
    p-values only.
  - Done when: the plan's TODO-1..11 and TODO-13 are landed or closed with a reason (TODO-12 optional).
  - Decided 2026-12-06 (owner): (a) keep both reason-name sets (KK CLMM `kk_clmm_*`, others generic); see [DECISION-v1.1.0-TODO-300a](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-300a).
  - Decided 2026-12-06 (owner): (b) no R fallback, C++ only before the push; see [DECISION-v1.1.0-TODO-300b](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-300b).
  - Decided 2026-12-06 (owner): (a) do nothing on the old method (verb refuses; Phase 4 removes it); see [DECISION-v1.1.0-TODO-300c](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-300c).
  - Decided 2026-12-06 (owner): (a) the 18 model-free / rank classes refuse the score statistic; see [DECISION-v1.1.0-TODO-300d](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-300d).
  - Amended 2026-12-10 (owner): KK21 replay ungated for every class at delta = 0, KK21stepwise still refuses; see [DECISION-v1.0.7-TODO-229](COMPLETED_DECISIONS.md#DECISION-v1.0.7-TODO-229).
  - Decided 2026-12-06 (owner): (a) refuse the score statistic on KK21 and KK21stepwise replay; see [DECISION-v1.1.0-TODO-300e](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-300e).
  - Decided 2026-12-06 (owner): (b) score rand CI also for the four Weibull AFT classes (log-time shift); amended the same day: plus the proportion classes (logit shift; delta and mapped mean-difference CI; refused with exact 0/1) and the count classes (rounded log shift, documented approximate); see [DECISION-v1.1.0-TODO-300f](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-300f).
  - Decided 2026-12-06 (owner): stereotype logit offers the score (phi from the treatment-free null fit; no covariates: max over phi); see [DECISION-v1.1.0-TODO-300g](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-300g).
  - Plan TODO-2 (inventory and validity audit) done 2026-12-06: 84 classes in scope; the replayed-pairing guard holds.
  - Decided 2026-12-06 (owner): quantile score: quantreg null fit (accepted exception), minimum-norm rank scores for tied units; see [DECISION-v1.1.0-TODO-300h](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-300h).
  - Decided 2026-12-06 (owner): KK quantile class with pairs at tau != 0.5 refuses the score statistic; see [DECISION-v1.1.0-TODO-300i](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-300i).
  - Decided 2026-12-06 (owner): robust score: MAD of the null fit, C++ IRLS for both backends; see [DECISION-v1.1.0-TODO-300j](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-300j).
  - Decided 2026-12-06 (owner): KK one-likelihood null layout from the design structure (exact), not the observed reservoir arms; see [DECISION-v1.1.0-TODO-300k](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-300k).
  - Decided 2026-12-06 (owner): retag hurdle Poisson and ZIP `log_rate_ratio_conditional` (to implement); see [DECISION-v1.1.0-TODO-300l](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-300l).
  - Decided 2026-12-06 (owner): score CI conventions as built (all draws per delta, an exception to -268; hull; NA on failure); see [DECISION-v1.1.0-TODO-300m](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-300m).
  - Decided 2026-12-06 (owner): hurdle Poisson / ZIP marginal score uses the information-weighted direction (to implement); see [DECISION-v1.1.0-TODO-300n](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-300n).
  - Decided 2026-12-06 (owner): incidence degenerate null fits accepted, rounding-level scores zeroed, one-sided scores at a bound; see [DECISION-v1.1.0-TODO-300o](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-300o).
  - Decided 2026-12-06 (owner): stereotype switch rule as built (SE bound 0.5); see [DECISION-v1.1.0-TODO-300p](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-300p).
  - Decided 2026-12-06 (owner): ordinal null fits as built (Newton polish and tolerances, separated = p 1, C++ partial-PO null, KK reservoir 0); see [DECISION-v1.1.0-TODO-300q](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-300q).
  - Decided 2026-12-07 (owner): survival null fits as built; see [DECISION-v1.1.0-TODO-300r](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-300r).
  - Decided 2026-12-07 (owner): proportion score as built; see [DECISION-v1.1.0-TODO-300s](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-300s).
  - Decided 2026-12-07 (owner): ordinal KK GEE refuses the score until a C++ core exists; see [DECISION-v1.1.0-TODO-300t](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-300t).
  - Decided 2026-12-07 (owner): KK mixed null fits as built; see [DECISION-v1.1.0-TODO-300u](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-300u).
  - Decided 2026-12-07 (owner): score CI conventions as built; the three hurdle classes refuse the score CI (to implement); see [DECISION-v1.1.0-TODO-300v](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-300v).
  - Decided 2026-12-11 (owner): score is the default randomization statistic everywhere it runs, now; revisit after the power study; see [DECISION-v1.1.0-TODO-300w](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-300w).
- [ ] TODO-301 (added 2026-12-04, Claude, per [DECISION-v1.1.0-TODO-299n](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-299n)):
  **Resampling draws depend on the object's fit history (warm starts).** The v1.1.0-TODO-299 Phase 1 gate found that
  `approximate_*_distribution` draws on the same object, same seed, differ by up to 2.9e-2 relative depending on which
  fits ran on that object before (warm starts and cached fits carried into the replicates); a fresh object reproduces
  the golden values. The unified verbs work around it by drawing on a clean work object, but the old methods and any
  caller-object path still show it. Find which families and fields carry the history (start with bootstrap, Bayesian
  bootstrap, jackknife, subsampling, m-out-of-n; randomization never chains warm starts, owner 2026-11-19), and make
  replicates independent of fit history, or bound the difference to solver tolerance. Also explain the
  `InferenceIncidGCompRiskDiff` `compute_subsampling_sensitivity(B = 49)` case that does not reproduce its own value
  on a fresh object (golden case `fc5d5086f5ee0ce8`, `n_finite` 47 vs 46), now flagged nondeterministic.
  Test: same seed, same draws on a fresh object and on an object that has already run every other procedure.
  - Size (2026-12-04, Phase 2 families (b) and (c)): m-out-of-n / subsampling draws move by up to 207% relative
    (`InferenceOrdinalCauchitRegr`; PropOdds 21%, NegBin 3%) and randomization draws by up to 0.07 (`InferenceContinRobustRegr`)
    depending on earlier fits; 53 golden draws cases differ for this reason (DECISION-v1.1.0-TODO-299s).
  - Also (2026-12-04, Phase 2 family (e)): `InferenceContinKKGLMM`'s jackknife bias is 0.0181 on a fresh object but
    0.0069 after a prior `compute_estimate()`, from the leftover `cached_vc_params` warm start (golden case
    `d7af44231c775f64`). The verbs now start isolated calls from a fresh fit state; the old method is still history-dependent.
  - Also (2026-12-04, Phase 2 family (e)): the bare old `compute_jackknife_estimate()` leaves refits in
    `fit_warm_start` / `cached_mod`, so the next `compute_estimate()` on `InferencePropZeroOneInflatedBetaRegr` moves by
    about 2e-5. The unified verbs isolate per-call contexts, so only the old methods show it.

- [ ] TODO-302 (added 2026-12-04, Claude, owner request): **KK GEE classes hang on sparse matched data.** The
  calibration stress pilot (v1.1.0-TODO-288, Step 1) found two KK GEE fits that ran about 9.5 h at ~70% CPU without
  finishing, on 3-replicate units whose other classes take seconds:
  - `InferenceIncidKKGEE`: scenario `rare_events_02` (incidence, ~2% events), `DesignSeqOneByOneKK14`, n = 30, rep 1,
    seed 62722066. Reproduced 2026-12-04: hung again and was killed at a 20 s per-fit limit while every other class
    on the replicate finished. The same unit also never finished in the first pilot run.
  - `InferenceCountPoissonKKGEE`: scenario `zero_heavy` (count, ~75% zeros), `DesignFixedBinaryMatch`, n = 10, rep 3,
    seed 1866276935. Seen once (9.5 h); not yet re-run in isolation.
  Reproduce on the installed EDI (from `R/dev_tests/calibration`; the runner sets the seed from scenario, response
  type, effective n and rep):
  ```r
  library(EDI); script_dir <- getwd(); source("calibration_stress_common.R")
  cls <- "InferenceIncidKKGEE"   # or InferenceCountPoissonKKGEE with "zero_heavy", "count", "DesignFixedBinaryMatch", 10, 3
  cal_stress_run_rep("rare_events_02", "incidence", "DesignSeqOneByOneKK14", 30L, 1L, cls)  # does not return
  ```
  or `Rscript stress_step1_measure.R --out-dir $TMPDIR/kkgee --reps 1 --cores 1 --ns 30 --scenarios rare_events_02
  --designs DesignSeqOneByOneKK14 --fit-timeout 20` (the heartbeat in `status/` names the stuck class). The call runs
  every planned procedure for the class (`CAL_STUDY_TIER1_METHODS`), so first find which one hangs: the point fit, a
  likelihood test, or a resampling loop (a replicate refit with no iteration cap). Likely cause: the GEE solver
  (`R/EDI/src/fast_gee.cpp`, `gee_grouped_fit.h`, `R/EDI/R/inference_mixin_kk_gee_shared.R`) iterating without bound
  on near-separated or all-zero matched strata. Fix: a hard iteration cap and a non-convergence exit (NA plus a
  reason) on every GEE loop, in C++; check the other KK GEE classes (Prop, Ordinal, ...) on the same path. The stress
  pilot's `timeouts.csv` lists any further hanging cells; add them here. Test: each reproduction above returns
  (a value or NA with a reason) within seconds.
  - Full Step 1 pilot, 2026-12-04 (546 units, 3 reps, 300 s per-fit limit): 16 KK GEE fits killed, all on the two
    matched designs (BinaryMatch, KK14), none elsewhere. Args to `cal_stress_run_rep(scenario, response_type, design,
    n, rep, class)`; seed = `cal_stress_seed(scenario, response_type, n, rep)`. The same seed on both designs (common
    random numbers) times out on both, so the data, not the design, triggers it.
    - `InferenceCountPoissonKKGEE` (14): zero_heavy BinaryMatch n10 rep3 (1866276935), n30 rep1 (1866261359); zero_heavy
      KK14 n10 reps 1/2/3 (1866261097 / 1866269016 / 1866276935), n30 rep1 (1866261359); overdispersed BinaryMatch n10
      rep3 (390031946); overdispersed KK14 n10 rep2 (390024027), n30 rep2 (390024289); wide_X BinaryMatch n10 rep2
      (874106399); wide_X KK14 n10 reps 2/3 (874106399 / 874114318); skewed_X KK14 n10 rep2 (1058229725); leverage_X
      KK14 n10 rep1 (1515505653).
    - `InferenceIncidKKGEE` (1): rare_events_02 KK14 n30 rep1 (62722066), the reproduction above.
  - Diagnosis 2026-12-06 (Claude): the hang is not EDI's C++ but the `geepack::geeglm` fallback in
    `fit_gee_on_data()` / `fit_weighted_gee_on_data()`, reached after the C++ GEE fails to converge. geepack 1.3.13
    loops forever inside its compiled solver (`.Call` in `geese.fit`, 85% of profile samples); no `maxit` bounds it.
    - rare_events_02 cell: all 30 outcomes are 0, and the observed-data estimate itself hung. FIXED (uncommitted):
      `gee_response_is_constant()` skips geepack on a one-valued response (NA estimate, reason `kk_gee_fit_failed`);
      test `test-kk-gee-constant-response-skips-geepack.R` (fails without the guard, passes with it). The 19 KK GEE
      test files pass, except `test-kk-gee-rand-pval-nonfinite-observed-statistic-guard-contracts.R`, which fails
      identically without this change.
    - overdispersed KK14 n30 rep2 (390024289): hangs in a randomization-draw refit on near-separated data (control
      arm 1 nonzero of 13). Open: [DECISION-v1.1.0-TODO-302](PENDING_DECISIONS.md#DECISION-v1.1.0-TODO-302).
    - Re-run on the 2026-12-06 install: zero_heavy BinaryMatch n10 rep3, zero_heavy KK14 n10 rep1 and wide_X KK14
      n10 rep3 now finish in ~10 s (all procedures); their pilot timeouts were not reproduced.
    - Side finding, unchanged by the fix: on an all-zero count response the C++ Poisson GEE converges to a treatment
      coefficient of ~0 (5.9e-16) instead of NA (rate ratio 0/0 is undefined). Also: on zero_heavy BinaryMatch n10
      rep3 the `~.` Wald test gives p = 0 with estimate -14.2 and CI [-14.52, -14.14] (near-separation reported as a
      tight finite estimate under the sharp null); check the KK GEE separation guard covers Poisson.
  - Decided 2026-12-06 (owner): remove the geepack / glmmTMB fallbacks (C++ failure returns NA); see [DECISION-v1.1.0-TODO-302](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-302).
  - Decided 2026-12-06 (owner): keep geepack / glmmTMB in Suggests for the sole-engine paths and the reference tests; see [DECISION-v1.1.0-TODO-302b](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-302b).
    - `InferenceOrdinalKKGEE` (1): rare_category BinaryMatch n10 rep3 (1798682248). Not a hang: rerun alone
      2026-12-04 with a 1 h limit it finished in 111 s (101 s in one rand call), so slow under load, as in
      v1.1.0-TODO-304. Hangs confirmed so far: IncidKKGEE (reran, hung again) and CountPoissonKKGEE (9.5 h).

<a id="todo-303"></a>

- [ ] TODO-303 (moved 2026-12-04 from `release_v1_0_7.md → TODO-64`, owner request; originally added 2026-11-19, owner; `source-comment-rot-df6e615ac`): **The KK "Newcombe" risk-difference class
  uses Wald variances.** `shared_combined()` in `R/EDI/R/inference_incidence_KK_newcombe_ivwc_univ.R` computes
  Wald variances (var_m = (p10 + p01 - (p10 - p01)^2)/n, var_r = pRT(1-pRT)/nRT + pRC(1-pRC)/nRC) and no Wilson-score
  interval. The docs now say so, but the class name promises Newcombe.
  - Decide: implement the paired (Newcombe Method 10) and independent Newcombe intervals for the components, or
    rename the class (with a deprecated alias) to describe the Wald combination.
  - Done when: the name and the method agree; if the method changes, calibration coverage is rechecked and NEWS says
    so.
  - Decided 2026-12-04 (owner): implement real Newcombe intervals, keep the class name; see [DECISION-v1.0.7-TODO-64](COMPLETED_DECISIONS.md#DECISION-v1.0.7-TODO-64). Next: a short plan for combining the paired and reservoir Wilson-score intervals. Release: v1.1.0 (owner, 2026-12-04).
  - Plan 2026-12-04 (Claude, owner request): [`kk_newcombe_risk_diff_intervals.md`](../new_feature_plans/v1_1_0/kk_newcombe_risk_diff_intervals.md). Recommends combining the paired and independent Method 10 intervals by MOVER (Zou and Donner 2008), with weights from the Wilson-derived variances, and an inverted p-value. Open for the owner: combination option and whether DECISION-v1.0.7-TODO-22 waits for the plan's calibration step.
  - Decided 2026-12-12 (owner): MOVER with 95%-interval weights and an inverted p-value, documented; DECISION-v1.0.7-TODO-22 does not wait; see [DECISION-v1.0.7-TODO-64b](COMPLETED_DECISIONS.md#DECISION-v1.0.7-TODO-64b).
  - Status 2026-12-12 (Claude): implemented, not ticked (needs the owner's build).
    - C++ (`R/EDI/src/newcombe_speedups.cpp`): `newcombe_paired_ci_cpp()` (paired Method 10, Fagerland et al. 2014 form),
      `kk_newcombe_mover_cpp()` (MOVER, weights from the 95% intervals, so the estimate does not depend on alpha) and
      `kk_newcombe_mover_pval_cpp()` (inverts the interval by bisection on z). `RcppExports` regenerated (only these three added).
    - R (`inference_incidence_KK_newcombe_ivwc_univ.R`): `shared_combined()` and the Bayesian-bootstrap replicate use the
      kernels; `compute_wald_confidence_interval_impl()` / `compute_wald_two_sided_pval_impl()` and
      `unified_one_sided_tests()` / `unified_one_sided_pval()` overridden; `pool_estimates_ivwc()` removed. Roxygen rewritten
      (parts, weights, MOVER, inverted p-value, SE, references; no TODO ids). NEWS entry under "Changes that alter results".
    - Verified (kernel swap, `sourceCpp` + `load_all(compile = FALSE)`): the paired kernel matches an R reimplementation to 6e-10
      (the gap is `fast_qnorm`), the independent part matches DescTools' Newcombe score interval to 4e-10, and MOVER matches a hand
      computation; the p-value equals alpha at both bounds of the 1 - alpha interval (alpha 0.01 / 0.05 / 0.1 / 0.2); single-part and
      all-zero cases; Bayesian bootstrap, jackknife-Wald and randomization still run.
      Test `R/dev_tests/testthat_bulk/test-kk-newcombe-risk-diff-mover-interval.R`
      (217 expectations pass under the swap; it skips until the loaded `EDI.so` has `_EDI_kk_newcombe_mover_cpp`).
    - Null size (Claude's DGP: n subjects, x1, x2 ~ N(0,1), y ~ Bernoulli(plogis(-0.5 + 0.8 x1)), responses added as subjects
      enroll, no treatment effect; MOVER vs the old Wald pooling on the same datasets):
      n = 50 (400 reps, MCSE 0.011): KK14 0.068 vs 0.130, KK21 0.083 vs 0.138, KK21stepwise 0.070 vs 0.118;
      n = 200 (150 reps, MCSE 0.018): 0.053 vs 0.073, 0.053 vs 0.073, 0.087 vs 0.093. An earlier n = 50 run with all responses
      added at the end gave 0.100 vs 0.135 (identical across designs). So MOVER roughly halves the n = 50 excess but does not
      remove it.
    - Left: the owner's build, then run the new test and the class's existing bulk tests natively; a calibration-campaign rerun of
      the class (accepted rows and `calibration_study_truths.csv` may move); unified-API golden cases for this class will change
      (accepted exceptions needed); Python bindings for the three kernels (`python/cpp/bindings_incidence.cpp`, stubs, pytest
      golden), deferred because they need a wheel build. Until the build, the class errors under `load_all(compile = FALSE)`
      (its R code calls the new native symbols).

<a id="todo-304"></a>
- [ ] TODO-304 (added 2026-12-04, Claude, owner request; sibling of v1.1.0-TODO-302): **Randomization test takes
  minutes per call for KK GLMM and Weibull-frailty classes on small matched designs.** The calibration stress pilot
  (v1.1.0-TODO-288, Step 1; 546 units, 3 reps, 300 s per-fit limit) killed 15 fits of these classes, all at n = 10 on
  `DesignFixedBinaryMatch` / `DesignSeqOneByOneKK14`. Rerun alone with a 1 h limit, they finish: not hangs, but one
  `rand` call takes nearly all the time while every other procedure takes 0-2 s:
  - `InferenceContinKKGLMM`: `cal_stress_run_rep("hetero_arm", "continuous", "DesignSeqOneByOneKK14", 10L, 2L,
    "InferenceContinKKGLMM")` (seed 929547078): 526 s, of which one rand call 525 s. Also timed out: outliers KK14 n10
    rep3 (1875299429).
  - `InferenceSurvivalGLMMWeibullFrailtyLoggammaOneLik`: `cal_stress_run_rep("heavy_censoring_80", "survival",
    "DesignFixedBinaryMatch", 10L, 1L, "InferenceSurvivalGLMMWeibullFrailtyLoggammaOneLik")` (seed 1780034949):
    1,103 s, of which one rand call 1,092 s. Also timed out (n = 10, seed in brackets): heavy_censoring_80 BinaryMatch
    rep2 (1780042868), KK14 reps 1/2 (1780034949 / 1780042868); heavy_censoring_90 BinaryMatch reps 1/3 (538648840 /
    538664678), KK14 rep3 (538664678); leverage_X BinaryMatch and KK14 rep3 (1651609270); rare_level_X KK14 rep3
    (1993676500); skewed_X BinaryMatch rep1 (1404911784); tied_times KK14 rep2 (1730028773); wide_X KK14 rep1
    (738316721).
  - `InferenceOrdinalKKGEE` showed the same pattern once (111 s, 101 s in rand; see v1.1.0-TODO-302).
  Run from `R/dev_tests/calibration` after `library(EDI); script_dir <- getwd(); source("calibration_stress_common.R")`.
  Find why: each randomization draw refits a mixed model whose optimizer, at n = 10 with heavy censoring or a
  heteroskedastic arm, likely runs to its iteration limit, or restarts, on many draws (time per draw, iterations,
  convergence codes). Then bound it: a per-draw iteration cap with non-converged draws counted and reported, a warm
  start from the observed fit, or the 2^(pairs) exact enumeration where it is smaller than the draw count. Test: both
  reproductions run their rand call in under 30 s, with p-values unchanged up to Monte Carlo error.
  - Cost, not just timeouts (pilot re-cut 2026-12-06, suspend artifacts removed): `rand` is 85% of the pilot's whole
    compute (asymptotic procedures together 15%), and its top consumers are the KK mixed-model classes:
    `InferenceOrdinalKKGEE` 10%, `InferenceOrdinalKKCLMMCloglog` 8%, `InferenceOrdinalKKCLMM` 6%,
    `InferenceOrdinalKKCLMMCauchit` 6%, `InferenceSurvivalGLMMWeibullFrailtyLoggammaOneLik` 6%,
    `InferenceOrdinalKKCLMMProbit` 6%, `InferenceCountKKGLMM` 4%, `InferenceOrdinalKKGLMM` 3%. The same fix (bounded,
    warm-started per-draw refits) is the main lever on the stress campaign's cost (DECISION-v1.1.0-TODO-288c); include
    the ordinal KK CLMM family in scope.
  - Diagnosis 2026-12-06 (Claude), `InferenceContinKKGLMM` reproduction: 98% of the rand time is `glmmTMB::glmmTMB`, the
    fallback in `shared_rcpp()` (`inference_continuous_KK_glmm.R:383-388`) after `fast_gaussian_lmm_cpp` fails on a
    draw, retried over the predictor candidates; ~1 s per draw x 501 draws. The observed data (1 matched pair, 8
    reservoir, 7 fixed effects, n = 10) fit in C++; KK14 draws rebuild the matching and mostly fail. glmmTMB did not
    converge on 116 of 124 fits seen.
  - Decided 2026-12-06 (owner): remove the geepack / glmmTMB fallbacks (C++ failure returns NA); see [DECISION-v1.1.0-TODO-304](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-304).
  - Re-measure 2026-12-06 (fallbacks removed, edited source): `InferenceContinKKGLMM` timeouts gone (319 to 57 s per replicate over its cells). Still open: `InferenceSurvivalGLMMWeibullFrailtyLoggammaOneLik` (13% of the pilot's remaining cost), `InferenceOrdinalKKGEE` (11%; one 300 s timeout, base BinaryMatch n10 rep2) and the ordinal KK CLMM family (24%), whose rand time is in the C++ refits themselves.

- [x] TODO-305 (added 2026-12-06, Claude, owner request; found by the v1.1.0-TODO-299 Phase 3 test-residue pass; done 2026-12-06):
  **The two 1.0.x Wald CI paths disagree on two classes, and `compute_ci(edi_wald())` inherits the wrong one.** Fix
  before v1.1.0-TODO-299 Phase 4 deletes `compute_asymp_confidence_interval()`, the reference the comparison needs.
  `edi_wald()` runs the 1.0.x `compute_wald_confidence_interval()`; the old `compute_asymp_confidence_interval()`
  gives a different answer:
  - `InferenceSurvivalCoxPHRegr`, treatment variance unstable (generalized-inverse variance mocked to NA, reason
    `coxph_treatment_variance_unstable`): the asymp CI is [NA, NA] with that reason (DECISION-v1.0.7-TODO-240
    contract); the Wald path, and so `compute_ci(edi_wald())`, gives the finite [-0.3244, 0.8044] while flagging the
    SE unavailable (`model_standard_error_unavailable`). Test:
    `test-coxph-nuisance-divergence-reports-treatment-estimate.R` ("an unstable treatment variance gives an NA Wald SE
    with its reason, keeping the estimate").
  - `InferencePropZeroOneInflatedBetaRegr`, estimand `marginal_mean_diff`, `simulate_zoib_design(11)`: estimate
    0.1208, delta-method SE 0.03734 (`compute_se(estimand = )` agrees). The asymp CI is [0.0476, 0.1940] = estimate
    ± 1.96 SE; the Wald path gives [-0.0733, 0.3149] (half-width implies SE ~0.099; p 0.223 vs 0.00121), so
    `compute_ci(edi_wald())` disagrees with `compute_se()` of the same call. Test:
    `dev_tests/testthat_bulk/test-zoib-marginal-estimand-delta-method-reference.R`.
  Find where the Wald path takes its SE in each case (likely the conditional-estimand SE for ZOIB, and a fallback that
  skips the unstable-variance check for Cox), make it agree with the class's SE and nonestimable reason, and check the
  other classes with a marginal estimand or a custom variance check for the same split. Test: both tests above pass
  on the verbs (they stay on the old methods until then; `status = suspected_bug` in
  `R/dev_tests/unified_api_migration/residue_reverted_blocks.csv`), and `compute_ci(edi_wald())` equals estimate
  ± q · `compute_se(edi_wald())` wherever the class's interval is of that form.
  - Done 2026-12-06 (agent, owner request; R only, no rebuild; Rd not regenerated): both classes inherited StandardModelCache's private `get_standard_error()` (observed-information SE of the treatment coefficient first), which `compute_wald_confidence_interval()` / `compute_wald_two_sided_pval()` (and so `edi_wald()`) use, while `compute_asymp_*()` and `compute_se()` read the cached SE. `InferencePropZeroOneInflatedBetaRegr` gained an estimand-aware `get_standard_error()` / `get_degrees_of_freedom()` (as `InferencePropBetaRegr`): the marginal delta-method SE, NA with its reason when unavailable. `InferenceSurvivalCoxPHRegr` gained a `get_standard_error()` that, with a diverged nuisance coefficient, returns the generalized-inverse SE or NA with `coxph_nuisance_se_reason` cached (DECISION-v1.0.7-TODO-240), never the plain inverse. Audit: every (class, estimand) pair on the golden fixtures (139 pairs, 103 classes) plus 23 (class, estimand) pairs of the 8 marginal-estimand classes and the 2 conditional-only hurdle / zero-inflated NegBin classes on 5 seeds each (n = 120, with zeros / 0-1 endpoints): no other SE-source split. Not of the estimate ± q · SE form, all three paths agree: count design-conservative widening (`InferenceCountPoisson`, `InferenceCountPoissonKKGEE`), Hodges-Lehmann (`InferenceAllSimpleWilcox`), log-scale risk ratios (`InferenceIncidGCompRiskRatio`, `InferenceIncidKKGCompRiskRatio`). Reported, not changed: the 1.0.x asymp interval is a different procedure from the Wald one on `InferenceSurvivalKMDiff` (MOVER), `InferenceIncidMiettinenNurminenRiskDiff` (MN score) and `InferenceIncidNewcombeRiskDiff` (Newcombe; no Wald SE), and differs by ~3e-6 on `InferenceOrdinalStereotypeLogitRegr`. Golden cases 90670a00a343debe, b53f8e2e164042b5, e020abb95796ceec (ZOIB marginal, no 0/1 responses) change from the conditional-SE interval to NA. Tests: `test-wald-ci-uses-class-se-and-nonestimable-reason.R`; both residue blocks moved to the verbs.

<a id="todo-306"></a>
- [x] TODO-306 (added 2026-12-07, Claude, owner request; found by the independent review of the v1.1.0-TODO-299 verbs;
  pre-existing since at least v1.0.4, not a refactor regression and not v1.1.0-TODO-300 work): **`InferencePropBetaRegr`'s
  asymptotic score test uses the observed information at the null fit, which inflates the statistic and over-rejects.**
  - Repro: `unified_api_fixture_design("proportion", "ibcrd")` (`helper-unified-api-fixtures.R`), n = 48:
    `compute_pval(procedure = edi_asymp(test = "score"))` = 6.0e-17 (S = 69.97), LR 1.3e-6 (23.45), Wald 3.9e-8
    (30.2). The 1.0.x path (`private$compute_score_two_sided_pval_impl(0)`) gives the same 6.0e-17, as do the other
    fixture designs (bernoulli 1.9e-9 vs LR 2.3e-5; kk14 1.8e-15 vs 1.9e-6; blocking 5.4e-13 vs 5.3e-6).
  - The arithmetic is right: an independent fit (`betareg.fit` null and full, `numDeriv` Hessian) reproduces the null
    MLE, the score vector (nuisance entries ~0, treatment 32.7) and S = 69.97 with the observed information. With the
    expected information (Ferrari and Cribari-Neto 2004) at the same null fit S = 18.39 (p 1.8e-5), in line with LR.
    Under the null the observed-information version over-rejects: 1000 draws, n = 48, logit-normal response: size at
    0.05 is 0.069 (observed-information score), 0.043 (expected-information score), 0.052 (LR), 0.059 (Wald); the EDI
    verb on 300 design draws gave 0.087 (score) vs 0.050 (LR). At tau = 0.5 the median statistic is 31.7 (observed)
    vs 14.2 (expected) vs 17.0 (LR).
  - Cause: `fast_beta_regression.cpp` ~L272 returns `fun.hessian(params)` (the observed Hessian) as
    `fisher_information`; v1.0.7-TODO-59 kept that label for the SE (Wald is observed by DECISION-v1.0.6-TODO-215a).
    The likelihood-test spec (`inference_proportion_beta.R` ~L552-566) then has no expected information, so the score
    test's "auto" information resolves to observed (the registry, `unified_api_class_support.R` ~L4135, offers
    `information = c("auto", "observed")` only). DECISION-v1.0.6-TODO-215a kept "fisher" as the score-test default
    because it calibrates better; this class never got it. `BetaRegression::expected_hessian()` (~L168) already
    computes the expected information (used only by the convergence rule).
  - Suggested fix: export the expected information from the C++ fit (a new `expected_information` field, leaving
    `fisher_information` / `vcov` as they are so no Wald SE moves), have the spec's `fisher_information(fit)` return
    it, add "fisher" to the class's `information` in the registry so "auto" resolves to it for the score test and
    score CI. Check `InferencePropZeroOneInflatedBetaRegr` (its C++ also sets `fisher_information` to the observed
    information, `fast_zero_one_inflated_beta.cpp` ~L561) for the same effect. Result-moving (score p-values / score
    CIs): NEWS bullet and golden refresh. Test: on the ibcrd fixture the score statistic equals the expected-information
    value 18.39 (to 1e-3), and a null-size check stays within MC error of 0.05.
  - Decided 2026-12-11 (owner): (a) score test on the expected (Fisher) information, Wald SE unchanged; see [DECISION-v1.1.0-TODO-306](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-306).
  - Done 2026-12-11 (Claude): `fast_beta_regression.cpp` (all three fit exports) and `fast_zero_one_inflated_beta.cpp` return the expected information as a new `expected_information` field (exported signatures unchanged, RcppExports untouched); `fisher_information` / `vcov` stay observed. Both classes' likelihood-test specs return it from `fisher_information(fit)`, `supports_fisher_information()` is TRUE, and the registry offers `information = c("auto", "fisher", "observed")`, so "auto" is "fisher" for the score test and score CI (frozen class-support fixture refreshed). Verified by swapping the two kernels in with `sourceCpp` under `load_all(compile = FALSE)`: ibcrd fixture score S 69.97 -> 18.387 (ZOIB 69.92 -> 18.377), LR 23.45, Wald p and Wald SE bit-identical. Null size at 0.05 (n = 48, iBCRD, two covariates; verb level): beta responses, 2,000 draws: 0.083 -> 0.062 (LR 0.068, MC SE 0.005); logit-normal, 1,000 draws: 0.094 -> 0.067 (LR 0.081); ZOIB with 8% exact 0s / 1s, 1,000 draws: 0.083 -> 0.060 (LR 0.066). All asymptotic tests are liberal at this n with four mean parameters plus phi; the expected-information score is now the closest to nominal but not within MC error of 0.05. Golden: 12 verb cases (6 per class, the score p-values and CIs; 18 1.0.x ids) accepted in `accepted_golden_exceptions.csv`. Test `test-beta-regression-score-test-uses-expected-information.R`. **Needs the owner's rebuild to take effect in an installed package**: until then the plain-loaded kernel has no `expected_information` field, the score test / score CI of both classes return NA, and the new test fails.

- [x] TODO-307 (added 2026-12-07, Claude, owner request; found by the independent review of the v1.1.0-TODO-299 verbs;
  same code in v1.0.4 and `main`, not a refactor regression): **`InferenceSurvivalKMDiff`'s native p-value is dual to
  its native CI only at alpha = 0.05, and the docs understate the gap.** The native CI is a MOVER combination of each
  arm's Brookmeyer–Crowley median interval at level 1 − alpha (`inference_survival_km_diff.R` ~L699-735); the native
  p-value is a z test `(d - delta) / se` with `se` the side-specific 95% MOVER half-width / qnorm(0.975), whatever
  alpha (`unified_one_sided_pval` ~L196-202, `compute_asymp_two_sided_pval_private` ~L752-781). On the ibcrd survival
  fixture (~24 per arm): alpha 0.05 CI [-0.104, 2.987], p at the bounds 0.0500 / 0.0500; alpha 0.10 CI [0.533, 1.153],
  p at the bounds 0.582 / 0.741. The Brookmeyer–Crowley limits are step functions of the level on sparse tails (treated
  upper limit 1.744 / 2.345 / 3.640 at 90 / 94 / 95%). The roxygen says the two are "close but not exact inverses" at
  other levels, which is false here. `edi_wald()` on KMDiff is dual at every alpha.
  - Decided 2026-12-11 (owner): (a) fix the doc only; see [DECISION-v1.1.0-TODO-307](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-307).
  - Done 2026-12-11 (Claude): class roxygen and the native p-value method comment in `inference_survival_km_diff.R` now say the native p-value is the CI inverse only at alpha = 0.05 and point to `edi_wald()`; Rd picks it up at the next regeneration.

<a id="todo-308"></a>

- [ ] TODO-308 (added 2026-12-11, owner, follow-up to [v1.0.7 TODO-13](release_v1_0_7.md#todo-13)): **Calibrate ZIP and ZINB inference in small samples with boundary fits.**
  - Compare a penalized zero-inflation fit with bootstrap calibration under the fitted null. Include separated zero parts, ZINB size parameters near the Poisson limit, and interior-fit controls. Check what the penalty does to the count-part treatment estimate.
  - Compare null rejection, interval coverage, usable-result rates and runtime on the existing Bernoulli grid at n = 50, 100 and 200, for both formulas and allocation probabilities. Report boundary and interior fits separately.
  - Done when the chosen procedure is documented and calibrated. Retire the corresponding fast-tier exceptions as the cells pass at standard thresholds.
  - Source ruling: [DECISION-v1.0.7-TODO-13](COMPLETED_DECISIONS.md#DECISION-v1.0.7-TODO-13).

<a id="todo-309"></a>

- [ ] TODO-309 (added 2026-12-11, owner, follow-up to [v1.0.7 TODO-32](release_v1_0_7.md#todo-32)): **Weight the integrated pair likelihood in the KK mixed-model Bayesian bootstrap.**
  - For a matched pair g, compute its marginal likelihood by integrating the product of the conditional observation likelihoods over the shared random effect. Its contribution to the weighted objective is w_g times the log of that marginal likelihood. A reservoir subject modeled as a singleton contributes its own group likelihood and weight.
  - Add group weights to the affected native GLMM and ordinal GLMM objectives and derivatives, then route the KK Bayesian-bootstrap callers through them. Any fallback for those calls must implement the same objective. Coordinate the weighted ordinal implementation with [v1.0.7 TODO-232](release_v1_0_7.md#todo-232).
  - Verify unit-weight agreement with unweighted fits and objective, score and Hessian against an independent integrated reference at the same parameters. Use unequal weights and mixed pair/singleton layouts and check that group weights follow the groups through row reordering.
  - Compare interval coverage, usable-replicate rates and per-replicate time with the existing backend. Document changed results in NEWS and update the weighted reference fixtures once the new objective is enabled.
  - Source ruling: [DECISION-v1.0.7-TODO-32](COMPLETED_DECISIONS.md#DECISION-v1.0.7-TODO-32).

- [ ] TODO-310 (added 2026-12-11, Claude, owner request; found while reviewing the registry baseline for v1.1.0-TODO-299):
  **The call-graph acceptance test cannot parse classes built by `define_incidence_likelihood_class()`, so it errors
  before comparing anything.** `R/dev_tests/testthat_bulk/test-inference-component-call-graph-acceptance-reference.R`
  stops with "Concrete inference class has no parsed definition: InferenceIncidModifiedPoisson"
  (`R/dev_tests/inference_component_call_graph_helpers.R` ~L223) and has done so since commit adffe077
  (2026-11-26). The helper's AST parser recognizes only `define_inference_class()` / `R6::R6Class()` calls; the two
  classes built by the factory `define_incidence_likelihood_class()` (`R/EDI/R/contracts_mixins.R` ~L3791) have no
  parsed definition. Until this is fixed, `test-inference-class-registry.R` ("method-owner surface") is the only
  working check on the method-owner baseline. Fix: teach the parser to expand that factory, i.e. parse the factory body
  once and substitute each call's arguments (`classname`, `likelihood_component`, `extra_private_overrides`) to build
  the class definition, or have the factory record its generated definition in a form the parser reads; keep the
  parser generic so a future factory is one registration. Test: the acceptance test runs to its comparison and passes
  against the reviewed baseline, and a fixture factory class is parsed.

- [x] TODO-311 (added 2026-12-11, Claude, owner request; follow-up to v1.1.0-TODO-306): **Audit every likelihood class's
  score-test information: is what the class calls "Fisher" really the expected information, and does the score test
  calibrate?** v1.1.0-TODO-306 found `InferencePropBetaRegr` returning the observed Hessian as `fisher_information`, so
  the "adaptive" rule (`get_default_information_source()`, `inference_all_abstract_asymp_lik.R` ~L640: Fisher if
  exposed, else observed, else legacy) silently ran the score test on the observed information while reporting
  Fisher, and the test over-rejected (size 0.069-0.087 at 0.05, n = 48). 9 classes declare `information = c("auto",
  "fisher", "observed")` and 30 declare `c("auto", "observed")` (`unified_api_class_support.R`); what decides the
  result is what each fit's `fisher_information` / `observed_information` / `information` field actually holds.
  - For every class with a likelihood score test: (1) classify the field the score test uses under "auto" (expected,
    observed, observed-under-the-Fisher-name, legacy), from the C++ / R source and numerically (compare against an
    independent expected information where one exists, e.g. canonical-link GLMs where observed = expected); (2) where
    observed and expected differ, run a small null-size check of the score test (n ~ 50, a few hundred draws) with each
    available information; (3) record the table.
  - Fix where the evidence shows a problem, following DECISION-v1.0.6-TODO-215a ("fisher" is the score-test default)
    and DECISION-v1.1.0-TODO-306 (export the expected information as a new field; Wald SE untouched): correct
    mislabelled fields, add "fisher" to the registry where the expected information becomes available; file an owner
    decision for anything result-moving that is not a straightforward instance of 306.
  - Done when: every likelihood class has a recorded information classification and, where observed ≠ expected, a size
    result; mislabelled fields are fixed or have a pending decision.
  - Done 2026-12-11 (Claude): all 39 score-test classes classified, with null-size checks (n = 50, 300 draws) wherever
    observed ≠ expected; table in `../new_feature_plans/v1_1_0/score_test_information_audit.md`. 5 expected (probit,
    4 cumulative-link ordinal), 9 equal by theory (canonical / sigma^2 plug-in), 18 observed, 4 Cox partial likelihood,
    1 hybrid (KK Gaussian LMM), 2 observed under the Fisher name (beta, ZOIB: the v1.1.0-TODO-306 fix, in progress).
    No other 306 instance exists, so no code changed. Score-test size problems explained by the information:
    hurdle NB (0.135; expected 0.054), log-binomial (0.084; expected 0.035 on interior fits), Weibull AFT family
    (0.127 / 0.083 / 0.087 vs LR 0.080 / 0.053 / 0.073); plus probit's "observed" hook holding the expected matrix.
    Also seen, not information-driven: `InferencePropKKGLMM` rejects 0% for every test (binomial likelihood on
    proportions, no dispersion).
  - Decided 2026-12-11 (owner): hurdle NB score test on the truncated-NB expected information (C++); see [DECISION-v1.1.0-TODO-311a](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-311a).
  - Decided 2026-12-11 (owner): log / identity binomial score test on the closed-form expected information (interior fits); see [DECISION-v1.1.0-TODO-311b](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-311b).
  - Decided 2026-12-11 (owner): Weibull: document now, derive the expected information later (v1.4.0-TODO-23); see [DECISION-v1.1.0-TODO-311c](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-311c).
  - Decided 2026-12-11 (owner): probit observed-information hook becomes the true observed Hessian; see [DECISION-v1.1.0-TODO-311d](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-311d).
  - Done 2026-12-11 (Claude), DECISION-v1.1.0-TODO-311a: `fast_hurdle_negbin.cpp` fits return `expected_information`
    (`TruncatedNegBinCount::expected_hessian()` at the fit's parameters) and `fisher_information` now holds it (was the
    observed matrix); the hurdle NB spec's `fisher_information` reads it, `supports_fisher_information()` TRUE, `"fisher"`
    in the registry; Wald SE unchanged. Null size (n = 50, NB(2), 300 draws): score 0.135 -> 0.054 (LR 0.071, Wald
    0.083). Needs the owner's rebuild (verified by a sourceCpp kernel swap).
  - Done 2026-12-11 (Claude), DECISION-v1.1.0-TODO-311b: new C++ `get_log_binomial_regression_expected_information_cpp()`
    / `get_identity_binomial_regression_expected_information_cpp()` (X'WX); the spec's `fisher_information` uses them on
    interior null fits and keeps the Kuhn-Tucker information at boundary fits; `"fisher"` offered and adaptive. Null
    size (n = 50, 300 draws): log 0.084 -> 0.040 (LR 0.043), identity 0.060 -> 0.044 (LR 0.054). Needs the rebuild.
  - Done 2026-12-11 (Claude), DECISION-v1.1.0-TODO-311d: new C++ `get_probit_regression_observed_information_cpp()`
    (X' diag(lambda (lambda + eta)) X, matches numDeriv to 1e-11); the probit spec's observed hook uses it. Default
    score unchanged (0.047); Wald size 0.050 -> 0.047, observed-information score 0.047 -> 0.050; n = 48 fixture score
    statistic 0.4133 (observed) vs 0.4165 (expected). Needs the rebuild.
  - Done 2026-12-11 (Claude), DECISION-v1.1.0-TODO-311c: roxygen and Rd of the three Weibull AFT classes state the
    score test's small-n over-rejection (0.127 / 0.083 / 0.087 vs LR 0.080 / 0.053 / 0.073) and point to LR /
    `lik_ratio_bartlett_approx`; expected information left to v1.4.0-TODO-23. No code change.
  - NEWS entries for all four; tests in `R/EDI/tests/testthat/test-score-test-expected-information-hurdle-negbin-binomial-probit.R`.
  - Decided 2026-12-12 (owner): probit reported Wald SE becomes observed (C++); see [DECISION-v1.1.0-TODO-311e](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-311e).
  - Decided 2026-12-12 (owner): log- and identity-binomial class Wald SE becomes observed (C++); see [DECISION-v1.1.0-TODO-311g](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-311g).
  - Done 2026-12-12 (Claude), DECISION-v1.1.0-TODO-311g: `edi_binomial_class_se_observed()` (`inference_incidence_log_binomial.R`)
    replaces both classes' class SE (and the identity class's `vcov`) with the inverse observed information (the
    spec's C++ observed hook) at an interior MLE; boundary MLEs keep the IRLS SE; `information = "fisher"` still gives
    the expected SE. Fixture: log 0.26632 -> 0.25546, identity 0.13369 -> 0.13550. No C++ change. Docs (roxygen /
    Rd, `?edi_wald` information param, provenance notes), NEWS 311b entry; golden A/B: 31 rows added.
  - Decided 2026-12-12 (owner): fix the CI inversion NA handling in C++; see [DECISION-v1.1.0-TODO-311h](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-311h).
  - Done 2026-12-13 (Claude), DECISION-v1.1.0-TODO-311h: `pval_invert_ci_cpp()` (`src/lrt_ci_newton.cpp`) no longer
    returns the bracket end after an NA p inside the bracket: it tries other interior points and returns a bound only
    where the bracket collapses onto a crossing of alpha, else NA (the caller's Wald fallback / NA conventions apply);
    `lrt_ci_nr_cpp()`'s collapsed-bracket bound gets the same check. Owner addendum 2026-12-13: the crossing tolerance
    is `EDI_CI_INVERSION_CROSSING_TOL` (`inference_ext_ci_inversion.R`), 1e-3 for deterministic p-values (twice the
    measured null-refit path jitter of ~5e-4; 1e-4 turned real roots of beta / ZOIB / KK GLMM / hurdle NB / NB LR
    CIs into Wald fallbacks) and alpha / 2 for Monte Carlo ones (`EDI_UNIFIED_BARTLETT_MC_TESTS`), passed to both
    kernels as the new required `p_cross_tol`.
    Identity score CI upper 0.6440351 -> 0.3797982 (p 0.05); log-binomial score / gradient / Bartlett uppers are roots
    (0.6663, 0.7164, 0.6916) or Wald fallbacks where no crossing exists. Needs the owner's rebuild (kernel-swap
    verified); regression test `test-ci-inversion-na-in-bracket-returns-root-or-na.R`.
  - Done 2026-12-12 (Claude), DECISION-v1.1.0-TODO-311e and its addendum: `fast_probit_regression_with_var_cpp()`
    inverts the observed information (shared C++ helper `probit_observed_information_internal()`; `fisher_information`
    stays expected), so the classical SE, Wald CI and p-value agree (fixture 0.38468 -> 0.38378);
    `fast_probit_regression_weighted_cpp()` returns the weighted observed information and the weighted-bootstrap SE
    inverts it; Python `fast_probit_regression` returns `observed_information` and its `vcov` / `ssq_b_2` invert it.
    Live in the owner's 2026-12-12 19:42 build; numDeriv-checked (unweighted 8e-12, weighted 7e-10).
  - Decided 2026-12-12 (owner): `se = "classical"` stays summary(glm())'s expected SE on probit, log- and identity-binomial; see [DECISION-v1.1.0-TODO-311f](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-311f).
  - Done 2026-12-13 (Claude), DECISION-v1.1.0-TODO-311f (a): the three classes' `wald_glm_parts()` no longer pass
    `classical_variance` (the class SE), so the engine reports the fit's dispersion-1 bread (C++ `sandwich_parts`, X'WX):
    = `summary(glm())` (probit unit / cluster / pair 0.3444992 / 0.3584992 / 0.4600319; log-binomial unit / cluster
    0.3752016 / 0.2769317; identity unit / cluster 0.1211412 / 0.1345551; pairs NA at the boundary, as before).
    Registry `hc_note` + the three Rd pages say so; `test-robust-se-df-parity-glm.R` passes (3798 expectations);
    `test-robust-se-tier2-class-default-unchanged.R` compares "classical" to the pre-change golden again. NEWS entry.

<a id="todo-312"></a>

- [ ] TODO-312 (added 2026-12-11, Claude, owner request; follow-up to v1.1.0-TODO-300 and [DECISION-v1.0.7-TODO-229](COMPLETED_DECISIONS.md#DECISION-v1.0.7-TODO-229)): **Score randomization at delta != 0, and the score CI, on KK21 replay.**
  - Today, on a `DesignSeqOneByOneKK21` design with `condition_on_ws_for_rand_tests = FALSE`, the score statistic runs only at delta = 0. The p-value at delta != 0 and the score CI refuse with `rand_score_replay_requires_delta_zero` (`rand_score_draw_matrix(..., fixed_delta_only = TRUE)`, `inference_all_abstract_rand.R`). The reason: KK21's replayed draws depend on the responses, so the draw set changes when y is shifted by delta. The score CI's single draw set (one `w_mat` for every delta) is then wrong.
  - Build the delta-specific path. For each delta, replay the design on the shifted responses, rebuild the null-fit scores on the observed pairs, and compute the p-value on that delta's draws. The CI then becomes a search over delta (as in the refit statistic's exact-replay CI, v1.0.7-TODO-226), not the single-draw-set closed form. Keep the per-delta scores in C++.
  - Check the cost first. A fresh replay per delta may cost more than the refit statistic saves; if it does, record that and keep the refusal.
  - Done when: delta != 0 p-values and score CIs work on KK21 replay for the classes with a shift (additive, log-time, logit, rounded log); a null-size and CI-coverage check is recorded; or the refusal is kept with the timing evidence. KK21stepwise replay is out of scope (its weights regress on w; it still refuses).

- [ ] TODO-313 (added 2026-12-12, Claude, owner request; follow-up to v1.1.0-TODO-311 and [DECISION-v1.0.6-TODO-215a](COMPLETED_DECISIONS.md#DECISION-v1.0.6-TODO-215a)): **Information-matrix policy and provenance in the registry; code queries it, no hardcoded choices.**
  - Owner: "one source of truth and not magic hardcoded choices in the code".
  - [x] (a) (done 2026-12-12: `EDI_INFORMATION_POLICY` + accessors in `inference_class_registry.R`; static check `test-information-policy-registry-single-source.R`) Policy: which information each procedure uses (Wald SE / CI / p-value: observed, DECISION-v1.0.6-TODO-215a; score test and score CI default: expected/Fisher when the class has it; fallbacks when a class lacks the preferred matrix; the KKT rule at boundary fits) becomes registry data. `compute_standard_error_from_information_matrix()` and `get_information_matrix()` (`inference_ext_information_matrix.R`) and every other site that picks a matrix by literal (`preference = "observed"`, `get_default_information_source()`, class overrides) read it from the registry instead.
  - [x] (b) (done 2026-12-12: `EDI_INFERENCE_INFORMATION_PROVENANCE`, registry field `information_provenance`; `supports_fisher_information()` and the class-support `information` fields derived from it, the 12 per-class overrides removed) Provenance: per class (and per estimand where it differs), which matrix each hook actually returns: `fisher_information` / `observed_information` / legacy `information` -> one of "expected", "observed", "equal_by_theory" (canonical link / plug-in), "kkt_at_boundary", "hybrid", "none". Filled from the v1.1.0-TODO-311 audit table (`../new_feature_plans/v1_1_0/score_test_information_audit.md`); a class may not offer `"fisher"` unless its provenance says its Fisher hook is expected (or equal by theory).
  - [x] (c) (done 2026-12-12: `test-information-provenance-labels.R`, 40 classes at the MLE and a null fit; ZINB skipped, documented; no new mislabel) A test checks each hook against its label numerically on a small fixture per class (observed vs a numerical Hessian of the log-likelihood; expected vs an enumeration / Monte Carlo average where feasible), so a mislabel like 306 / 311a / 311d fails a test.
  - [x] (d) (done 2026-12-12: `edi_wald()` / `edi_asymp()` `@param information` and `man/edi_wald.Rd`, NEWS) Docs: `edi_asymp()` `@param information` states the policy from the registry (with EfronHinkley1978); the REFERENCES entries follow.
  - [x] Provenance field `expected_conditioning` (owner request 2026-12-12; done 2026-12-12): what an expected / equal-by-theory matrix averages over: "covariates" (conditional on X and w, over y only: every class today), "covariates_and_censoring" (reserved for the Weibull expected information, v1.4.0-TODO-23), "not_applicable" iff no hook is expected or equal by theory; validated by the registry, checked in `test-information-policy-registry-single-source.R`, stated in `@param information` and NEWS.
  - Done when: no literal information choice remains outside the registry (static check), the provenance field covers every likelihood class, the label test passes, results unchanged (golden sample identical) except where the label test exposes a new mislabel (pending decision).
  - Decided 2026-12-12 (owner): offer both "fisher" and "observed" on the seven classes, report the equality in results; see [DECISION-v1.1.0-TODO-313a](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-313a).
  - Decided 2026-12-12 (owner): honour `edi_wald(information = "fisher")` as an opt-in Fisher-at-MLE Wald SE, observed default, amends 215a; see [DECISION-v1.1.0-TODO-313b](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-313b).
  - [x] 313b implementation (done 2026-12-12): `EDI_INFORMATION_POLICY` Wald rows `user_choice = TRUE` (default observed); `edi_wald(information = "fisher")` on a class whose Fisher hook is the expected information gives `compute_se()`, the CI and the p-value (explicit df and nonzero delta included) from the Fisher hook at the MLE (`edi_unified_wald_fisher_dispatch()`, `compute_standard_error_from_information_matrix(preference = )`); equal-by-theory classes keep the class numbers with the 313a note; refused without an expected information, with a sandwich SE and (new) on a marginal estimand. Test `test-wald-information-fisher-on-request.R`; 8 golden rows (cumulative-link Wald under `information_preference = "fisher"`) added to `accepted_golden_exceptions.csv`.
  - Status 2026-12-12 (Claude): (a)-(d) built; golden gate sample:250 identical before / after (250 of 250 cases, same verdict and difference); information-related tests unchanged; frozen class-support fixture unchanged. 313a (a) implemented the same day: the seven classes offer both values (fixture refreshed for those seven fields), results / `procedure_used()` / `get_summary()` carry `information_note` where the two matrices are equal by theory. 313b (a) implemented the same day (see the sub-item below).

- [x] TODO-314 (added 2026-12-12, Claude, owner request; bug found while implementing v1.1.0-TODO-294 plan TODO-10, `hc_sandwich_standard_errors_all_classes.md`): **Bug: explicit sandwich se with a marginal estimand returns the conditional coefficient's CI.**
  - Repro: on `InferenceCountPoisson`, `compute_ci(estimand = "marginal_mean_diff", procedure = edi_wald(se = "HC2"))` reports estimate 1.730 (the g-computation mean difference) with the HC2 interval of the log-rate coefficient [0.362, 1.307], which does not even contain it. `edi_unified_wald_sandwich_fit()` (`unified_api_family_wald_asymp.R`) computes the sandwich of the fitted contrast (the coefficient) whatever the call's estimand, and memoizes it per `se` only. `se = "auto"` already avoids it (`edi_unified_wald_auto_se()` resolves to "class_default" for a non-"conditional" estimand); an explicit `se` did not.
  - Scope: every class with a `sandwich_fit` and more than one estimand, every sandwich `se` ("classical", HC*, CR*), and compute_se() / compute_pval() / compute_ci().
  - Survey 2026-12-12 (Claude): four classes have a `sandwich_fit` and more than one estimand. Mismatched (estimate of the estimand, SE / p / CI of the coefficient), for every sandwich `se` on unit and cluster designs: `InferenceIncidLogRegr` "marginal_mean_diff" and "marginal_ratio"; `InferenceCountPoisson` and `InferenceCountQuasiPoisson` "marginal_mean_diff". Consistent (the estimand equals the coefficient exactly): Poisson / quasi-Poisson "marginal_ratio" (log link, no interactions) and `InferenceIncidBinomialIdentityRiskDiff` "marginal_mean_diff" (identity link).
  - Fix 2026-12-12 (Claude): `EDI_UNIFIED_WALD_SANDWICH_ESTIMANDS` (`unified_api_family_wald_asymp.R`) records per class and estimand what the sandwich computes. "delta" (`InferenceIncidLogRegr`, both marginal estimands): `private$wald_glm_marginal_parts()` / `edi_wald_logistic_marginal_parts()` (`helper_robust_sandwich.R`) feed the C++ gradient from `gcomp_logistic_post_fit_cpp()` (`grad_rd` / `grad_log_rr`) into `hc_meat_cpp()` as the contrast, as the G-computation classes do; `"classical"` equals the class's own marginal SE. "coefficient": unchanged. Not listed (Poisson / quasi-Poisson "marginal_mean_diff"): refused in the Wald resolve hook (`edi_unsupported_procedure`, reason `wald_se_not_supported_for_estimand`, naming `"class_default"` and `"jackknife"`), and the `se` supported values drop the sandwich types for that estimand. The sandwich memo is now keyed by the estimand too. `se = "auto"` unchanged. No C++ change.
  - Tests: `test-robust-se-sandwich-marginal-estimand-consistency.R` (5 tests, 610 expectations: CI centred on and bracketing the estimate; LogRegr values = `sandwich::vcovHC` / `vcovCL` / `clubSandwich` with the analytic gradient for every tier-2 (se, df) cell; coefficient-equivalent cells unchanged; refusals; `"auto"` unchanged). Related files pass except the 15 known ProbitRegr "classical" failures of `test-robust-se-df-parity-glm.R` (DECISION-v1.1.0-TODO-311f). NEWS entry under Bug fixes.
  - Decided 2026-12-12 (owner): add a C++ gradient kernel and compute the Poisson-family marginal-mean-difference sandwich (built 2026-12-12); see [DECISION-v1.1.0-TODO-314](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-314).
  - Kernel 2026-12-12 (Claude, per DECISION-v1.1.0-TODO-314): `gcomp_log_link_marginal_mean_diff_cpp(X_fit, coef_hat, j_treat)` in `R/EDI/src/fast_poisson_regression.cpp` (returns mu1 / mu0 per unit, mean1, mean0, md, grad_md, and log_ratio / grad_log_ratio for reuse; any log-link count class). `InferenceCountPoisson` / `InferenceCountQuasiPoisson` gained `private$wald_glm_marginal_parts()` (`edi_wald_log_link_marginal_parts()`, `helper_robust_sandwich.R`), the gradient goes into `hc_meat_cpp()`, and their "marginal_mean_diff" cells in `EDI_UNIFIED_WALD_SANDWICH_ESTIMANDS` are now "delta", so every sandwich type is offered there; "classical" is the delta method on the model covariance (quasi-Poisson: phi x bread), equal to the class's own marginal SE. No (class, estimand) is refused today; the refusal path stays as a guard. `RcppExports` regenerated with `Rcpp::compileAttributes()` (adds only this export). Compile: the file compiled alone with `EDI_UNITY=0` to a scratch object (not in `src/`); `EDI.so` is a unity build, so no relink: verified through `Rcpp::sourceCpp()` of the kernel block plus namespace assignment under `load_all(compile = FALSE)`. The user's next build picks it up; until then the Poisson-family cells of the test skip. Tests: `test-robust-se-sandwich-marginal-estimand-consistency.R` now 6 tests, 953 expectations with the kernel swapped in (Poisson / quasi-Poisson values = `sandwich::vcovHC` / `vcovCL` / `clubSandwich` on `glm(poisson / quasipoisson)` with the analytic gradient for every tier-2 (se, df) cell, unit and cluster); refusal expectations dropped.

- [ ] TODO-315 (added 2026-12-12, Claude, owner request; follow-up to [DECISION-v1.1.0-TODO-313b](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-313b)): **Explain the pre-313b drift of the cumulative-link `information = "fisher"` golden cases.**
  - The 8 golden cases where the 1.0.x corpus passes `information_preference = "fisher"` to a cumulative-link class's Wald (`InferenceOrdinalCloglogRegr`, `InferenceOrdinalCauchitRegr` and the other cumulative-link classes; rows citing 313b in `R/dev_tests/unified_api_golden/accepted_golden_exceptions.csv`) already failed before 313b, by 1e-5 to 1e-3 relative, and the 313b exception rows now mask that older difference too.
  - Find the cause (candidates: ordinal fit / start changes since the 1.0.x capture, the cumulative-link Hessian or Fisher kernel, the null-refit or warm-start path, the 11 ordinal golden failures seen 2026-12-11 from another session's uncommitted ordinal edits). Compare against the 1.0.x snapshot values and a fresh fit with tight tolerances.
  - Done when: the drift is explained; if it is a regression, fixed (golden rows narrowed to the 313b move only); if it is an accepted change, each row's reason names it.

- [ ] TODO-316 (added 2026-12-12, Claude, owner request; follow-up to v1.1.0-TODO-294 and v1.1.0-TODO-299,
  `../new_feature_plans/v1_1_0/hc_sandwich_standard_errors_all_classes.md`): **Name each class's own SE after its
  estimator, and rename `se = "class_default"` to `se = "native"`, kept permanently as the portable request.**
  - Decided 2026-12-12 (owner): add the names; keep the generic request permanently, renamed `"native"`; see
    [DECISION-v1.1.0-TODO-316a](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-316a).
  - Today `edi_wald(se = "class_default")` means "this class's own SE", which differs per class: the homoskedastic
    least-squares SE, HC0 / HC2 hard-wired in a few classes, the unpooled Neyman SE with Welch df, the pooled SE, the
    observed-information SE (probit, DECISION-v1.1.0-TODO-311e), `nid` for quantile regression, DeLong, the pair
    jackknife, Kaplan-Meier, the design-conservative union of the count-likelihood classes, the log-scale delta
    method of the risk ratios, and so on.
  - Names: give every distinct own-SE estimator a descriptive `se` name (e.g. `"welch"`, `"neyman"`, `"pooled"`,
    `"observed_information"`, `"expected_information"`, `"nid"`, `"delong"`, `"pair_jackknife"`, ...), one meaning
    per name across classes, recorded per class in `EDI_INFERENCE_ROBUST_SE_PROPERTIES` (replacing
    `robust_se_current`) and offered through `wald_se_types`; decide how the `information` argument maps onto the
    information-based names; settle the name list with the owner before building (an owner decision in
    `PENDING_DECISIONS.md`).
  - The generic request: `se = "native"` (renamed from `"class_default"`) stays permanently as the one name that
    means "this class's own SE" on every class, for code that runs across classes (`InferenceSuite`, loops, the
    studentized resampling specs); it resolves per class through the registry, like `"auto"`. `"class_default"`
    keeps working as a deprecated alias of `"native"` (classed deprecation warning) for one release.
  - The name matches the existing `edi_asymp(test = "native")` (the class's own test): `"native"` means "the class's
    own" in both places; the docs say so.
  - Code that runs across classes asks for the generic one (`"native"`), and it resolves per class, just as `"auto"`
    does.
  - The registry stores each class's specific name, so the generic one is just a lookup (no per-class code path).
  - Results always record and print the specific name the request resolved to (`se = "welch"`, not `"native"`), as
    `"auto"` already does; `se_type_default` / `cr_type_default` store the specific names. The argument default of
    `edi_wald()` stays `se = "auto"` in every class.
  - Docs must keep `"auto"` (the ruled, usually robust, default), `"native"` (the class's own SE, which on some classes is itself robust) and `"classical"` (the lm / glm SE) clearly apart:
    `?edi_wald`, the per-class help sections (`rd_wald_se_section()`), the print of resolved specs, the studentized
    resampling `se =` arguments and the tests move to the new names.
  - Scope: all 88 public classes. Substantial; the owner put it in v1.1.0 (2026-12-12) though it may slip to v1.2.0.
  - Done when: every class's own SE has a name, results print the specific name, `"native"` resolves to it on every
    class, `"class_default"` appears only as the deprecated alias, the registry test pins the names, and NEWS
    documents the rename and the alias.

- [ ] TODO-317 (added 2026-12-14, Claude, owner request; from `../audits/inference_optimizer_audit.md` finding 1):
  **C++ `method = "MM"` robust regression is now a real MM-estimator.**
  - Bug: `fast_robust_regression_cpp`'s "MM" was bisquare IRLS from a least-squares start with the scale fixed at the
    starting MAD. It had no S-estimator start, so it was not high-breakdown, and it differed from `MASS::rlm(method =
    "MM")` (the `use_rcpp = FALSE` path) under the same label. Affects `InferenceContinRobustRegr`,
    `InferenceContinKKRobustRegrOneLik` (and its IVWC sibling), `robust_null_unit_scores_cpp` and
    `compute_robust_rand_bootstrap_parallel_cpp`.
  - Built (commit f0bc7378): a deterministic fast-S start (`namespace edi_fast_s` in
    `R/EDI/src/fast_robust_regression.cpp`), then bisquare IRLS at c = 4.685 with the S scale fixed. It matches rlm MM
    to 2e-7 to 3e-5. Test: `test-robust-regression-mm-s-start-breakdown-and-rlm-agreement.R`. "M" is bit-identical.
  - Owner decision pending: [DECISION-v1.1.0-TODO-317](PENDING_DECISIONS.md#DECISION-v1.1.0-TODO-317) (every resampling draw runs the full S search, about 100x the old per-fit cost: keep exact, use fewer starts on draws, or skip the search on warm starts?).
  - Done when: the decision is applied, EDI is rebuilt, the Python fixture test passes on a fresh wheel,
    comprehensive / path-audit rows for the two robust classes are regenerated, and NEWS documents the estimator
    change.

- [ ] TODO-318 (added 2026-12-14, Claude, owner request; from `../audits/inference_optimizer_audit.md` finding 6):
  **Native C++ kernel for the `InferenceCountKKHurdlePoissonOneLik` fit.**
  - Was `stats::optim(BFGS)` over an R-level sum, with a method selector whose branches both returned "BFGS", so
    `optimization_alg` was ignored. Now `fast_kk_combined_hurdle_poisson_cpp` (`R/EDI/src/fast_hurdle_poisson_glmm.cpp`)
    runs `optimize_fixed_likelihood()` with an analytic Hessian, boundary restarts and a Newton polish. It serves the
    point fit, the null refits (`fixed_idx`) and the weighted refits, and returns the fields `edi_classify_fit()` reads.
    Test: `test-kk-hurdle-poisson-onelik-native-kernel-matches-optim-and-honours-optimizer.R`.
  - The old optim stopped early on about 10 of 75 fixtures (log sigma near -5 while the optimum was interior). There
    the estimate moves by up to 0.21, the SE by up to 2x and the Wald p by up to 0.24, so comprehensive / path-audit
    rows for this class will shift.
  - Needs RcppExports regeneration and an EDI rebuild before the installed package can call the kernel. Until then
    every fit of this class is nonestimable.
  - Owner decision pending: [DECISION-v1.1.0-TODO-318a](PENDING_DECISIONS.md#DECISION-v1.1.0-TODO-318a) (keep the shared log-sigma barrier at sigma -> 0, or fit the sigma = 0 limit exactly?).
  - Owner decision pending: [DECISION-v1.1.0-TODO-318b](PENDING_DECISIONS.md#DECISION-v1.1.0-TODO-318b) (add a guard for separated / flat matched likelihoods the count guards miss?).
  - Owner decision pending: [DECISION-v1.1.0-TODO-318c](PENDING_DECISIONS.md#DECISION-v1.1.0-TODO-318c) (what should `use_rcpp = FALSE` do on this class?).
  - Done when: rebuilt, the decisions applied, a Python binding added if R / Python parity requires one, rows
    regenerated, and NEWS updated.

- [ ] TODO-319 (added 2026-12-14, Claude, owner request; from `../audits/inference_optimizer_audit.md` findings 9-10):
  **Make `optimization_alg` mean what it says on every class.**
  - 28 iterative classes accept the option and ignore it; about 12 dispatch-policy entries never take effect; the
    `tune_EDI_for_this_machine` optimizer axis measures nothing on those classes. See the audit for the per-class
    table.
  - Already fixed (2026-12-14): `InferenceSurvivalStratCoxPHRegr` (constructor default "lbfgs" was stored while every fit
    hard-coded Newton-Raphson; now the policy default, passed to every native Cox call;
    `test-strat-cox-optimization-alg-reaches-native-cox-kernel.R`), and `InferenceCountKKGLMM` (accepted "irls", which
    its kernel rejects, so every fit was NA; now `allow_irls = FALSE`;
    `test-count-kk-glmm-rejects-irls-optimizer-at-construction.R`).
  - Owner decision pending: [DECISION-v1.1.0-TODO-319](PENDING_DECISIONS.md#DECISION-v1.1.0-TODO-319) (on the classes that ignore it: wire it up, reject it, warn, or document?).
  - Done when: every class either honours each accepted value or refuses it, the policy table has no dead entries, a
    registry test checks that the value reaches the kernel, and NEWS documents the change.

- [ ] TODO-320 (added 2026-12-14, Claude, owner request; from `../audits/inference_optimizer_audit.md` findings 6 and 8):
  **Bayesian-bootstrap weighted refits should refit the class's own model.**
  - AdjCat, stereotype and KK conditional adjacent-category logit refit a proportional-odds `MASS::polr` surrogate
    per draw. The zero-augmented count classes and `InferenceCountHurdleNegBin` use glmmTMB, and
    `InferenceCountKKCondPoissonOneLik` uses `stats::optim` BFGS, even with the default `use_rcpp = TRUE`. Related:
    v1.1.0-TODO-202 (native weighted kernels for the same-model polr surrogates).
  - Added 2026-12-14 (owner request): the Cox and Weibull classes' weighted refits also go through
    `survival::coxph` / `survreg` (`weighted_cox_bootstrap_surrogate_fit` / `weighted_weibull_bootstrap_surrogate_fit`,
    `globals.R`). Moving them to EDI's own weighted Cox / Weibull kernels is in progress; this is the same model, so no
    owner decision is needed for that part.
  - Progress 2026-12-15:
    - Done (same model, uncommitted): Cox / Weibull weighted refits on EDI's weighted kernels. The zero-augmented count
      classes and `InferenceCountHurdleNegBin` have native weighted kernels; glmmTMB is gone from package code.
    - In progress: `InferenceCountKKCondPoissonOneLik`'s weighted refit, from `stats::optim` to the native kernel.
    - Moved: probit / cloglog / cauchit (same-model polr surrogate) to v1.2.0-TODO-289.
    - Done 2026-12-15 (Claude, option (a); needs the owner's compileAttributes + rebuild, then roxygenize): AdjCat,
      stereotype and KK conditional adjacent-category refit their own model under the weights.
      `fast_adjacent_category_logit_cpp` / `_with_var_cpp`, `fast_stereotype_logit_cpp` / `_with_var_cpp`, their
      score / Hessian exports and the portable `*_internal` cores take optional `weights` (NULL = unweighted,
      unchanged; zero weights drop rows). AdjCat and stereotype refit with these kernels on the full fit's kept
      columns from the full fit's parameters (stereotype: phi re-estimated, same multistart and usability rule). The
      KK class refits its conditional logit on the expanded pair x cut data with `fast_logistic_regression_weighted_cpp`
      (see DECISION-v1.1.0-TODO-320b). Failure is NA (`adj_cat_weighted_fit_failed`,
      `stereotype_logit_weighted_fit_failed`, `kk_cond_adj_cat_weighted_fit_failed`); the three no longer call
      `weighted_ordinal_bootstrap_surrogate_fit()`. The Bayesian bootstrap is offered again on the three
      (DECISION-v1.1.0-TODO-320c).
    - Checks (kernel-swap harness): integer weights equal row replication (kernels, 1e-8; AdjCat class 2e-9;
      stereotype class ~1e-4, the kernel's early stop; KK class vs replicated pairs ~1e-5); weighted AdjCat equals
      `VGAM::vglm(acat(parallel = TRUE), weights =)` to 2e-7; weighted stereotype score / Hessian equal numDeriv.
    - Numbers (seeded fixtures, 500 Bayesian-bootstrap draws; SE old surrogate -> own model, vs the nonparametric
      bootstrap of the class's estimator (KK: its Wald SE)): AdjCat n = 50: 0.58 -> 0.40 (0.43, K = 3), 0.58 -> 0.24
      (0.28, K = 5); n = 200: 0.27 -> 0.18 (0.18), 0.28 -> 0.12 (0.11). Stereotype n = 50: 0.58 -> 0.96 (1.05),
      0.58 -> 0.93 (1.31); n = 200: 0.27 -> 0.38 (0.38), 0.28 -> 0.44 (0.44); the old 95% CIs at n = 200 ([0.33,
      1.36], [0.09, 1.18]) sat on the wrong scale for estimates 1.19 and 0.90. KK n = 200: 0.28 -> 0.37 (0.36), 0.28
      -> 0.61 (0.57); n = 50 (20 pairs): 0.70 -> 1.65 (0.88), 0.57 -> 1.10 (0.91), heavy-tailed near separation.
      Failures per 500 draws: 0 for AdjCat and KK; stereotype 2 (n = 50, K = 3), 33 (n = 50, K = 5), 0 and 1 at n =
      200 (old surrogate: 0 everywhere). Per-draw time old -> new: AdjCat 30-34 ms -> 3-8 ms; stereotype 31-48 ms ->
      31-170 ms (multistart, K = 5 at n = 200 slowest); KK 22-34 ms -> 1.2-1.7 ms (expanded design kept from the full
      fit). With weights = NULL every kernel output is bit-identical to the pre-change code (40 random fits each, same
      compiler flags).
  - Decided 2026-12-15 (owner): KK conditional AdjCat weighted refit = its own weighted conditional logit; see [DECISION-v1.1.0-TODO-320b](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-320b).
  - Decided 2026-12-15 (owner): Bayesian bootstrap on for the three ordinal classes; coverage check before release; see [DECISION-v1.1.0-TODO-320c](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-320c).
  - Before the v1.1.0 release (DECISION-v1.1.0-TODO-320c): run a Bayesian-bootstrap coverage check for
    `InferenceOrdinalAdjCatLogitRegr`, `InferenceOrdinalStereotypeLogitRegr` and `InferenceOrdinalKKCondAdjCatLogitRegr`
    in the calibration campaign (n = 50 and 200, K = 3 and 5). Watch the stereotype failure rate at n = 50, K = 5
    (33/500 draws NA) and the KK heavy tail near separation at 20 pairs.
  - Decided 2026-12-15 (owner): (a) each class refits its own model under weights with its own native kernel; see [DECISION-v1.1.0-TODO-320](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-320).
  - Done when: each listed class's weighted refit is its own model in its own kernel, or the decision's alternative
    is applied and documented.

- [ ] TODO-321 (added 2026-12-14, Claude, owner request; from `../audits/inference_optimizer_audit.md`): **Remove the
  silent R / external-package fallbacks: when the native fit fails, fix the C++ or report nonestimable.**
  - Owner, 2026-12-14: "why do we need fallbacks? Our software should be even more stable than the fallback software".
    Same direction as [DECISION-v1.1.0-TODO-300b](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-300b) (no R fallback,
    C++ only), v1.1.0-TODO-304 (no glmmTMB rescue for the KK GLMM classes) and v1.1.0-TODO-302 (no geepack rescue for
    the KK GEE classes). A fallback hides the failure from `SolverDiagnostics` and makes the result depend on which
    engine ran. Sometimes it is a different estimator: the robust "MM" label meant two estimators before
    v1.1.0-TODO-317.
  - Remove (each: find the inputs where the native fit fails, fix them in C++ with better starts, multistart or
    boundary handling, and otherwise return nonestimable with a `<prefix>_<code>` reason):
    - `InferenceSurvivalCoxPHRegr`, `InferenceSurvivalStratCoxPHRegr`: `survival::coxph.fit` when the C++ Cox fit fails
      (StratCox: stratified C++, unstratified C++, `coxph.fit`, then a treatment-only refit).
    - `InferenceSurvivalKKWeibullMarginal`: `survival::survreg` when the C++ Weibull fit fails.
    - `InferenceSurvivalGLMMWeibullFrailtyLoggammaOneLik`: `stats::optim` BFGS, then Nelder-Mead, in
      `.fit_clayton_weibull_aft()` (`helper_survival_fits.R`) when no C++ start converges.
    - `InferenceCountNegBin`: the `stats::glm` fallback (`inference_count_negbin.R` ~L210).
    - `InferenceCountKKCondPoissonOneLik`: `glm.fit` refits on only the pairs or only the reservoir
      (`inference_count_KK_cond_poisson.R` ~L163-180). This silently fits a smaller model, not just another solver.
    - `InferencePropFractionalLogit`, `InferencePropGCompMeanDiff`, `InferenceIncidGCompRiskDiff` /
      `RiskRatio` (and the KK g-comp classes if they share it): the `glm.fit` path under `harden = FALSE` +
      estimate-only. Use the C++ kernel there too.
    - Dead code: `.fit_dep_cens_transform_model()` (`helper_survival_fits.R`, no callers).
  - Not in scope: closed-form `lm.fit` / QR paths (no iterative solver); the external solvers that are the estimator
    itself until their own ports land (quantreg: v1.2.0-TODO-1; multgee: v1.2.0-TODO-2; VGAM for partial proportional
    odds; interval censoring; `nbpMatching`); Bayesian-bootstrap engines (v1.1.0-TODO-320); the Cox likelihood-test
    null refits through `coxph.fit` (not a fallback, the main path: move them to the C++ kernel with `fixed_idx`,
    tracked here as a related item).
  - Decided 2026-12-14 (owner): remove `use_rcpp` and the R engines everywhere, no deprecation; packages kept in Suggests only for golden tests; see [DECISION-v1.1.0-TODO-321](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-321).
  - Progress 2026-12-14: all listed fallbacks removed (R only, no C++ change) and the Cox likelihood-test null refits moved to
    the C++ kernel with `fixed_idx`. Measured on 1,000 seeded fits per response type from the v1.1.0-TODO-288 stress
    generators (KK14, n 12-100; the comprehensive-test datasets were not included):
    - **CoxPH:** NAs rose 132 to 149; all 17 lost cases were 0 or |b| 10-16 with SE in the thousands.
    - **StratCox:** C++ rungs reproduce all 59 former fallbacks.
    - **KKWeibullMarginal:** `survreg` had not converged in 62 of 65 rescues, and all 71 are now fitted natively.
    - **Loggamma:** finite estimates went 152 to 150, the 2 lost ones unusable; mean fit 1.03 to 0.23 s.
    - **NegBin and KKCondPoisson:** the fallback never fired, results identical.
    - **IncidGComp RD / RR:** 322 / 297 of 1,000 differ (mostly n <= 20, separation: glm.fit returned the stopped fit,
      the C++ path drops covariates).
    - **Old Cox null refits were wrong:** zero information rows for the fixed coefficient, so score CIs were NA with
      factor covariates. The new LR / score CIs are exact and faster.

    Test `test-native-fit-failure-is-nonestimable-without-r-fallback.R`. About 180 other test files mentioning these
    classes were not run.
  - Decided 2026-12-14 (owner): StratCox reports nonestimable instead of falling back to an unstratified model; see [DECISION-v1.1.0-TODO-321b](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-321b).
  - Decided 2026-12-15 (owner): GLMM case weights multiply each cluster's integrated log-likelihood (outside the integral) in every mixed-model kernel; see [DECISION-v1.1.0-TODO-321c](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-321c).
  - Decided 2026-12-15 (owner): keep the sigma^2 = 0 boundary refit for KK hurdle-Poisson IVWC, weighted and unweighted (rerun its stress after the rebuild); see [DECISION-v1.1.0-TODO-321d](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-321d).
  - Decided 2026-12-15 (owner): `InferenceCountHurdleNegBin`'s unweighted fit rejects unconverged kernel fits too; see [DECISION-v1.1.0-TODO-321e](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-321e).
    - Progress 2026-12-15 (R only): `try_hurdle_negbin_fit()` classifies the fit with `edi_classify_fit()` (converged
      and finite coefficients, as the weighted refit); an unconverged fit gives NA estimate and SE with reason
      `hurdle_negbin_not_converged` and one `edi_nonestimable_estimate_warning`, without trying the treatment-only
      model. The warm-started randomization-statistic fit rejects unconverged fits too. Likelihood-test full and null
      refits keep the shared rule (full refit must converge, as before; null refits go through the warm-retry wrapper
      like the zero-augmented Poisson classes). ZIP, ZINB and hurdle Poisson already rejected unconverged unweighted
      fits, so no further decision is needed there.
    - Consequence: on a seeded grid (n = 50 / 100 / 200, zero share 0.3 / 0.6, NB size 0.5 / 2 / 1e4, 200 reps each,
      3,600 datasets), 3 more datasets are NA (13 -> 16), all at n = 50, zero share 0.6, size 0.5, with 6-7 positive
      counts. There the count optimizer stalls (gradient norm 0.02-0.5) and a refit with `maxit = 1e5`, `tol = 1e-12`
      stalls at the same point: the treated arm's positive counts are mostly 1 and the coefficient runs toward -15 to
      -19, so the old values (-1.27, -2.05, -19.18; SE 1.2, 3.7, 38) were not MLEs. No finite estimate changed. In
      the 52 HurdleNegBin / hurdle test files no assertion changed (2 of 268 unweighted kernel calls outside the new
      test were unconverged). Test `test-hurdle-negbin-unconverged-unweighted-fit-is-nonestimable.R`.
  - Decided 2026-12-15 (owner): ZINB kernel also fits from a full-ZINB start and keeps the higher likelihood instead of accepting the ZIP limit outright; see [DECISION-v1.1.0-TODO-321f](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-321f).
    - Progress 2026-12-15 (C++ only, needs a rebuild): `fit_zinb()` (`R/EDI/src/fast_zinb.cpp`) now restarts once when
      its fit ends at the ZIP limit (log theta >= log(1e4)). The start is the ZIP coefficients with a moment estimate
      of theta, capped at 100 iterations, with no boundary refits. The restart replaces the fit only if it converges at
      finite theta and is better by more than 1e-6 x |neg_ll|. Otherwise the fit is unchanged, bit for bit. Measured
      by kernel swap on 1,016 fits (n = 20 / 40 / 100; ZIP, ZINB and NB data; 507 unweighted, 509 with Dirichlet
      weights): 481 ended at the ZIP limit, and the restart won 6 times (4 weighted, all at n <= 40), with a maximum
      gain of 0.020. Each of the 6 matches glmmTMB's optimum to 1e-5. No fit got worse, and the other 1,010 are
      identical. The reported draw (neg_ll 30.7548) now reaches 30.6103. A second, negative-binomial start never won
      and was dropped. Cost: non-ZIP-limit fits are unchanged; ZIP-limit fits are about 1.6x to 2.3x slower (n = 100:
      1.04 to 2.41 ms). One existing fixture moved: `test-zinb-poisson-boundary-score-length.R` seed 1 now fits at
      finite theta (neg_ll 42.856 to 42.767), so it uses seed 3. Test
      `test-zinb-zip-limit-fit-also-tries-full-zinb-start.R`. Still open: against pscl / glmmTMB, 92 of 1,016 fits
      remain more than 1e-4 below the best reference (77 at the zero-inflation boundary refit `NegBinNoZI`, 11
      interior, 4 ZIP; max 1.02). DECISION-v1.1.0-TODO-321f does not cover these.
  - Decided 2026-12-15 (owner): tighten the weighted beta kernel's convergence test and delete PropBetaRegr's logit-OLS fallback; see [DECISION-v1.1.0-TODO-321g](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-321g).
  - Progress 2026-12-15 (321g, done):
    - **Cause.** The loose flag was not specific to the weights or to L-BFGS. The shared optimizers accept a point
      when the Newton decrement is at most `tol * (2 |f| + 0.1)`. For beta regression `|f|` is a large total, so
      that let through gradients of 0.01-0.5 on both optimizers, weighted and unweighted.
    - **Fix.** `fast_beta_regression.cpp` (`beta_regression_newton_polish()`) now ends every fit with damped Newton
      steps on the analytic Hessian. `converged` means `sqrt(g' I^{-1} g) <= 1e-6`, judged on the observed
      Hessian. This covers all three entry points. The ZOIB caller-side Newton restarts were removed.
    - **PropBetaRegr.** The weighted refit keeps only converged native fits. Otherwise the estimate is NA with the
      reason `beta_weighted_fit_failed`, and the logit-OLS fallback is deleted.
    - **Stress.** 1,080 fits per kernel version and optimizer: n 20/40/100, mean 0.5/0.1/0.02, phi 2/10/100,
      boundary-clamped y or not, unweighted or exponential weights with 10% zeros.
      - Median gradient at "converged": 1.4e-2 before, 5e-13 after.
      - Maximum gradient at "converged": 0.58 before, 3e-11 after.
      - Distance to betareg (953 references; 127 betareg fits failed): before up to 7.1e-3 in a coefficient and
        8.7e-3 relative in phi, with 98.6% of L-BFGS fits off by more than 1e-6; after at most 3e-11 (coefficient)
        and 4e-10 (phi).
      - Convergence and failures: 1,079 of 1,080 converged both before and after, with no errors. The one
        unconverged fit is degenerate (most y at the 1e-12 clamp).
      - Cost: about 20-30% more time per fit.
      - The logit-OLS fallback fired 0 times in the stress run. It also fired 0 times in the 26 test files that use
        `InferencePropBetaRegr`, which make 2,051 weighted kernel calls with none left unconverged.
      - ZOIB weighted interior fits (300 draws) agree with the old Newton-restart polish to within 1.6e-7. The
        largest gap is a draw where the old polish stopped at gradient 9.7e-7; the new fit is at 8e-14.
    - **Tests.** `test-beta-regression-converged-means-small-gradient-and-weighted-refit-has-no-ols-fallback.R`.
      Two stale test files that still pinned the removed betareg / OLS fallbacks of `fast_beta_regression()` were
      rewritten. All 59 beta / ZOIB / PropBetaRegr / KK21-proportion test files now pass. No pinned reference moved
      at its tolerance, so nothing was re-pinned under DECISION-v1.1.0-TODO-321h. The C++ change takes effect only
      after a rebuild; the owner's 01:09 rebuild already contains it.
  - Decided 2026-12-15 (owner): re-pin references to native values, with a separate package golden at a realistic tolerance; see [DECISION-v1.1.0-TODO-321h](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-321h).
  - Progress 2026-12-15 (DECISION-v1.1.0-TODO-321c, Claude): every native random-effect kernel that takes case
    weights now multiplies each cluster's integrated log-likelihood by its weight. Converted from inside the integral:
    `fast_poisson_glmm_cpp`, `fast_ordinal_clmm_cpp` (the `_glmm_engine.h` `GLMMObjective`), `fast_ordinal_glmm_cpp`
    and the GLMM part of `fast_clogit_plus_glmm_cpp`; score and information scale with the cluster weight. Already
    outside: `fast_hurdle_poisson_glmm_cpp` (the reference) and `fast_gaussian_lmm_cpp` / `_gls_cpp` (it took the
    first row's weight; now the shared rule, and the 2*pi constant uses sum w_g m_g). No case weights at all: logistic
    GLMM, Weibull normal frailty, Clayton/loggamma, `rand_score_kk_mixed`, `kk_cluster_sandwich`. One row-to-cluster
    rule (`glmm::cluster_case_weights()`): zero-weight rows dropped, cluster weight = mean of its rows' weights; every
    caller passes constant within-cluster weights (owner to confirm the rule:
    [DECISION-v1.1.0-TODO-321i](PENDING_DECISIONS.md#DECISION-v1.1.0-TODO-321i)). Unweighted fits are bit-identical to
    before. Bayesian-bootstrap SE on seeded KK14 fixtures (n = 80, B = 100, 2 seeds): KK CLMM logit / probit / cloglog
    / cauchit and KK ordinal GLMM shrink to 0.43-0.95 of the old SE (cloglog draws that failed under the old
    convention, 18 and 5 of 100, now fit); KK Poisson GLMM +2-4%; PropKKGLMM +0.1-0.2%; ContinKKGLMM and
    IncidKKCondLogitGLMMOneLik unchanged. Tests: `test-random-effect-kernels-case-weights-multiply-cluster-loglik.R`
    (new) and the ordinal native-weights test rewritten to cluster replication; re-pinned per
    DECISION-v1.1.0-TODO-321h: `test-kk-glmm-shared-weighted-bootstrap-estimate-reference.R`,
    `test-ordinal-kk-clmm-weighted-logit-reference.R`, `test-ordinal-kk-clmm-link-helpers-and-weighted-estimate-reference.R`,
    `test-ordinal-kk-clmm-boundaries-coverage.R`, `test-hurdle-poisson-ivwc-weighted-bootstrap-reference.R`. Found on
    the way: the hurdle-Poisson GLMM's default 7-node rule is off by 0.14 on that test's fixture (30 nodes agree with
    glmmTMB to 2e-3). Needs a rebuild for the `fast_clogit_plus_glmm.cpp` unit-weight Hessian fix (no new exports).
  - Decided 2026-12-15 (owner): GLMM kernels keep row weights; a cluster's weight is the mean of its nonzero rows' weights; see [DECISION-v1.1.0-TODO-321i](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-321i).
  - Decided 2026-12-15 (owner): LU branch in `compute_diagonal_inverse_entry()` for indefinite information; see [DECISION-v1.1.0-TODO-321n](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-321n).
  - Decided 2026-12-15 (owner): symmetrize the information matrix before the native inverse entry; see [DECISION-v1.1.0-TODO-321m](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-321m).
  - Progress 2026-12-15 (DECISION-v1.1.0-TODO-321n / 321m implemented, Claude): one solver rule,
    `edi_symmetric_inverse_diagonal_entry()` in `src/_helper_functions_core.h`, now serves both
    `compute_diagonal_inverse_entry()` (about 25 C++ fitters) and `edi_inverse_information_diagonal_entry_internal()`
    (`src/fast_ols.cpp`): symmetrize `(M + t(M)) / 2` (`edi_symmetrize_square_matrix()`, which returns M itself when M
    is exactly symmetric, so symmetric input is used bit for bit), then the diagonally pivoted LDLT when it succeeds
    with no negative D, and a partial-pivoting LU (R's `solve()`) otherwise; NaN when the input is non-finite or the
    LU solve is not finite. The native routine symmetrizes before its 1 x 1 case, rank check and solve. The old QR
    fallback of `compute_diagonal_inverse_entry()` is gone (it was reached only when the LDLT failed). A structurally
    singular PSD matrix (exact zero pivot) stays on the LDLT generalized inverse, unchanged; owner to confirm:
    [DECISION-v1.1.0-TODO-321o](PENDING_DECISIONS.md#DECISION-v1.1.0-TODO-321o). Callers (NaN / non-positive
    handling): `glm_regression_rcpp.h` (logistic, probit, Poisson with_var), `fast_poisson_regression.cpp`
    (quasi-Poisson, times dispersion), `fast_log_binomial_regression.cpp`, `fast_continuation_ratio_regression.cpp`,
    `fast_cpoisson_combined.cpp` (2), `fast_hurdle_negbin.cpp` (4) and `fast_stereotype_logit.cpp` (2; NaN triggers
    its existing profile-likelihood fallback) return `ssq_*` raw, and the R classes accept it only when finite and
    `> 0` (else NA through their usability predicates; the KK conditional Poisson guard is `>= 0`);
    `ordinal_fixed_link_internal.h` (ordinal probit / cloglog / cauchit) maps NaN / non-positive to NaN itself;
    `fast_robust_regression.cpp` uses it only when its own entry is non-finite and keeps NA otherwise;
    `kk21_weights.cpp` (5) maps NaN / non-positive to -1 / nullopt, i.e. the weight falls back. The only unguarded
    R-side use is the per-covariate fallback loop of the KK21 designs (`abs(b / sqrt(ssq))`, normally unused), as
    before. No caller turns a NaN into an un-reasoned crash. Evidence (kernel swap via `Rcpp::sourceCpp` of the
    logistic, ordinal cloglog and KK21 TUs against the installed EDI.so, old and new rule computed side by side):
    PD matrices bit-identical (9,095 random PD entries; native routine 18,190 symmetric PD and indefinite entries);
    over 236 test files (logistic / cloglog / KK21 / Wald / information / incidence) 917 calls, 4 took the LU branch
    and changed, all in the deliberately rank-deficient `_rankdef` cases of `test-glm-fitters-sandwich-parts.R`
    (that test checks names only there and passes); no non-symmetric matrix reached the routine. Stress (old vs new
    on identical seeds): separated tiny-n logistic 0 / 500 fits changed; logistic with a column collinear to 1e-9
    173 / 300 changed (old variance was 0 or a garbage +-1e15 from zeroed pivots; new is `solve()`'s, 126 negative ->
    NA); separated tiny-n ordinal cloglog 1 / 300 (a variance of order 1e18); KK21 logistic / survival / negbin /
    ordinal weights 0 / 300 each. Tests: `test-diagonal-inverse-entry-ldlt-for-pd-lu-otherwise.R` (new) and the
    non-symmetric case of `test-inverse-information-diagonal-entry-native-without-r-fallback.R` (now symmetrized);
    both fail on the current EDI.so for the new behaviour and pass with the kernel swap. Needs a rebuild (no export
    or signature change, no `compileAttributes`).
  - Decided 2026-12-15 (owner): LDLT when every D >= 0, LU only for indefinite information; see [DECISION-v1.1.0-TODO-321o](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-321o).
  - Done when: none of the listed fallbacks remain; each removal is backed by a stress run (at least 1,000 seeded
    fits per class over the comprehensive-test datasets and the v1.1.0-TODO-288 stress cells) showing the native
    failure rate is no higher than the old native-plus-fallback rate, or the remaining failures are reported
    nonestimable with a reason; tests pin the nonestimable reasons; and NEWS states the behaviour change.
- [ ] TODO-322 (added 2026-12-14, Claude, owner request; found by the real-data crash corpus, v1.0.7-TODO-102): **The
  robust MM and stereotype-logit classes now time out on larger real trials.** Since `f0bc7378`, 70 crash-corpus cases
  exceed the 120 s per-case limit (`R/dev_tests/ci/real_data_crash_corpus_baseline.csv` rows citing this TODO):
  `InferenceContinRobustRegr` on `STAR` (8 outcomes x 5 calls; n subsampled to 2,000 per arm) and
  `InferenceOrdinalStereotypeLogitRegr` on `causalweight::coffeeleaflet` (6 outcomes x 5 calls).
  - Robust MM: every fit, including each bootstrap and randomization redraw, runs the full 500-start fast-S search
    (`edi_fast_s::kS_nsamp`, `R/EDI/src/fast_robust_regression.cpp`). Refining from the warm start alone was tried and
    rejected (it changed the estimate on about 5% of bootstrap draws; see the comment there). Measured 2026-12-14 on
    the installed build: about 0.27 s of CPU per fit at n = 4,000, p = 14, and a corpus case makes about 100 fits.
  - Stereotype logit: cause not yet identified; its fit path was reworked in the same commit (multistart walk and
    solver-diagnostics classification).
  - Owner, 2026-12-14: track the slowdown here and accept the timeouts in the corpus baseline meanwhile (rather than
    raising the per-case timeout or cheapening the redraw search).
  - Done when: both classes finish these corpus cases within the limit without changing the estimator, and the baseline
    rows are refreshed (they then show as improved).

<a id="todo-323"></a>

- [ ] TODO-323 (added 2026-12-15, Claude, owner request 2026-12-15; extends v1.0.5-TODO-199 / v1.0.5-TODO-200,
  `../new_feature_plans/v1_0_5/calibration_convergence_slopes.md`, `calibration_rate_derived_gate.md`): **Calibration
  study convergence audit: gate the bias rate, fit MSE and SE-ratio, and re-run the `slower` cells at more sample sizes.**
  Placed in v1.1.0, not v1.0.7: it adds capabilities to the study's test infrastructure (new metrics, a new gate test, a
  follow-up campaign mode) and fixes no wrong package output, so it fails v1.0.7's entry rule 1.
  - [x] (a) Bias rate gated like size and coverage (done 2026-12-15): `analyze_calibration_study.R --gate-bias` tests every
    null estimand cell, H0 |bias| / SD <= tol, in the same BH screen and confirmation (confirmation on the confirmation
    replicates' estimates). Tolerance `cal_gate_bias_levels()` (`calibration_study_stats.R`): the standardized bias that alone
    pushes a two-sided 5% Wald test to the cell's size level, at size order 2b - 1 for the registry's bias order b (b = 1:
    0.65 SD at n_eff <= 50, 0.33 at 200, 0.15 at 1000); tolerance 0 for bias order Inf; unknown order as for size; a `slower`
    bias verdict gets tolerance 0 at the cell's largest n (rule `rate_check`). Cells with fewer than 30 finite estimates are
    not tested. Only for campaigns whose `campaign.env` has `GATE_BIAS=1` (written for campaigns started after the change),
    so a running campaign's test family and m_total never change mid-way; the planner's `--gate-bias` counts the bias tests
    in plan.csv's `n_tests` (`n_bias`; roster column `n_est`, else `n_size` as the upper bound). Power-effect bias stays
    reported only.
  - [x] (b) MSE and SE-ratio in the convergence fit (done 2026-12-15): `convergence_calibration_study.R` metrics `mse`
    (est `sum_d2 / n_est`, normal-theory SE) and `se_ratio` (mean CI-width-implied SE, (b - a) / (2 z_0.975), over the
    estimate's SD, minus 1, delta-method SE). Registry (`R/EDI/R/inference_procedure_regime.R`, internal, not exported):
    procedure-layer `mse_*` and `se_ratio_*` order / basis / reference / keys, resolved by `inference_convergence_expectation()`
    (procedure layer reported as "assumed_default"); overrides: quantile-regression Wald SE-ratio 2/3, design mismatch 0,
    explicit unknown wherever the size order is unknown. Reported only. Shard stats gain optional `n_se`, `sum_se`,
    `sum_se2` (`cal_stats_from_rows()`); `cal_stats_merge()` keeps a total NA when any part lacks them. **SE-ratio starts
    with the first campaign whose pinned commit has this change**: published stats carry no SE information (raw rows of
    the last two campaigns survive only as 60-day `study-rows` artifacts, so a one-off backfill from them would be possible
    but is not built).
  - [x] (c) Targeted follow-up mode (done 2026-12-15; not dispatched): `plan_calibration_followup.R` (`select`: the parent's
    null `slower` cells -> units at `--ns` 100, 400, 2000, 5000, replicates from the MC SE needed to tell the slower fit from
    the registry's order, a per-replicate cost cap and a core-hour budget; `combine`: parent + follow-up stats and plans),
    `plan_calibration_study.R --units / --no-confirm`, and `calibration-study.yml` input `followup_of` (+ `followup_options`):
    a follow-up campaign `<date>-fu-<parent sha8>`, simulated at the parent's pinned commit, same jobs and shards, verdicts
    refitted on all points, gate reported only. Obeys the one-campaign guard and sorts as the newest campaign.
  - Status 2026-12-15 (Claude): verification numbers on campaign 2026-11-15-e36c7710 in
    `../new_feature_plans/v1_0_5/calibration_convergence_slopes.md` (Amendment, v1.1.0-TODO-323). Tests:
    `test-calibration-convergence-slopes.R`, `test-calibration-gate-regime-levels.R`,
    `test-calibration-followup-reruns-slower-cells.R` (new), `test-inference-convergence-rate-registry.R`,
    `test-inference-small-sample-section-references.R`. Roxygen comments in the registry file changed (internal, `@noRd`:
    no Rd output). Not committed.
  - Owner decision pending: [DECISION-v1.1.0-TODO-323a](PENDING_DECISIONS.md#DECISION-v1.1.0-TODO-323a) (gate the MSE and SE-ratio verdicts, or keep them reported only?).
  - Owner decision pending: [DECISION-v1.1.0-TODO-323b](PENDING_DECISIONS.md#DECISION-v1.1.0-TODO-323b) (bias tolerance: derived from the size level as built, a fixed 0.1 SD, or rate check only?).
  - Owner decision pending: [DECISION-v1.1.0-TODO-323c](PENDING_DECISIONS.md#DECISION-v1.1.0-TODO-323c) (gate power-effect bias too, or keep it reported?).
  - Owner decision pending: [DECISION-v1.1.0-TODO-323d](PENDING_DECISIONS.md#DECISION-v1.1.0-TODO-323d) (follow-up replicate counts, budget and priority).
  - Owner decision pending: [DECISION-v1.1.0-TODO-323e](PENDING_DECISIONS.md#DECISION-v1.1.0-TODO-323e) (follow-ups vs the monthly cron and a running campaign; report-only gate).
  - Done when: the owner has ruled on the five decisions, one campaign started after the change has run with
    `GATE_BIAS=1` and SE columns, and (if the owner dispatches it) one follow-up has completed and its refitted verdicts
    are recorded here.


- [ ] TODO-324 (added 2026-12-15, Claude, owner request; found by the GLMM-weighting agent for DECISION-v1.1.0-TODO-321c):
  **Hurdle-Poisson GLMM: the default Gauss-Hermite rule is too coarse and moves the point estimate.**
  - On the `test-hurdle-poisson-ivwc-weighted-bootstrap-reference.R` fixture, `fast_hurdle_poisson_glmm_cpp` at its
    default 7 nodes gives -0.2947, glmmTMB (Laplace) gives -0.1574, and the same kernel at 30 nodes gives -0.1554.
    So the default is not a converged quadrature, and the class's estimate (not only its bootstrap) is wrong there.
  - Precedent: the Poisson GLMM default was raised 20 -> 60 on 2026-10-24 (the default R callers get lives in
    `R/RcppExports.R`).
  - Work: measure the node-count convergence of the hurdle GLMM (and the KK combined hurdle path) over fixtures and a
    grid. Choose a default, or an adaptive rule (adaptive GH centred at the conditional mode, or doubling until the
    log-likelihood is stable), with a timing budget. Check the other GLMM kernels' defaults the same way.
  - Done when: the default agrees with a high-node reference within a stated tolerance on the grid, the timing cost
    is reported, the reference tests are re-pinned per DECISION-v1.1.0-TODO-321h, and NEWS notes the change.
  - Progress 2026-12-15 (Claude): implemented, verified by kernel swap; needs the owner's rebuild (the C++ changed;
    `R/RcppExports.R` defaults were hand-edited to match, so `compileAttributes()` regenerates the same text).
    - Grid: 144 seeded datasets (20/50/150 pairs; pair SD 0.3/1/2; zero share 15%/55%; unweighted and
      Bayesian-bootstrap weights), both `fast_hurdle_poisson_glmm_cpp` and `fast_kk_combined_hurdle_poisson_cpp`,
      against a 100-node adaptive fit (on a pair-SD-2 check set its log-likelihood is within 5e-10 of a dense-grid
      integral).
    - The plain rule does not converge: worst treatment-estimate gap 19.7 SE at the old 7 nodes, 15 SE at 30, 11.5 SE
      at 60, 2.1 SE at 200; past ~60 nodes its eigenvector weights lose relative accuracy and it gets worse, not better.
    - Fix: adaptive Gauss-Hermite centred at each pair's conditional mode, recentred at every evaluation, with the exact
      gradient (the centre and scale terms by the implicit-function theorem) and the Hessian by central differences of
      that gradient (the Louis identity holds the centres fixed and missed by ~2e-3 relatively at 7 nodes); the
      exported score / Hessian are now the derivatives of the exported likelihood, so the hurdle rows of the
      v1.1.0-TODO-325 audit can be measured. Two cheaper variants failed (recentring
      only between optimizer runs stalled 0.4 log-likelihood units short; recentring without the centre terms made
      L-BFGS line searches fail). New shared helpers in `src/_glmm_engine.h` (`gauss_hermite_rule_accurate()`,
      `adaptive_gh_centre()`, `adaptive_gh_centre_derivatives()`, `ztpoisson_d3()`); `kk_cluster_sandwich.cpp`
      family 1 uses the same rule, so the CR3 unit scores still sum to the kernel's score.
    - Tolerance: treatment estimate within 1e-3 SE and log sigma within 1e-3 of the 100-node fit, measured on the KK
      combined kernel (Newton-polished, so it isolates quadrature error). Worst gaps by adaptive node count: 15 nodes
      3.9e-3 SE; 20: 7.5e-3; 30: 1.2e-3; 40: 5.2e-4 SE, log sigma 7.2e-4; 60: 1.8e-4. Default set to 40 (1e-4 SE would
      need more than 60). The plain kernel's fit plateaus at ~7e-3 SE at any node count: L-BFGS stopping noise
      (v1.1.0-TODO-325), not quadrature.
    - Cost per fit (P = 20/50/150 pairs): old 7 plain nodes 1.8/3.4/9.2 ms; 40 adaptive 10/22/41 ms (about 4-6x); the
      KK combined fit 7 -> 37 ms on average. glmmTMB (Laplace) agrees with the new fit to 0.015-0.06 SE.
    - Weights stay outside the integral (DECISION-v1.1.0-TODO-321c; the centres do not depend on them), the
      sigma^2 = 0 boundary refit (DECISION-v1.1.0-TODO-321d) is unchanged, and the kernels have no threading. No fit in
      the grid ended unconverged at any node count.
    - Re-pinned (DECISION-v1.1.0-TODO-321h): IVWC weighted fixture -0.294687955526 -> -0.15541208337; unit weights
      0.0264927886559 -> 0.0253934603268; the Python fixture pins; the weighted-evaluator, log1p and CR3 references
      now use the adaptive rule. The randomization score statistic keeps its own plain 7-node null fit (still an exact
      test; its test now checks it against the plain-rule likelihood): DECISION-v1.1.0-TODO-324b.
    - Other kernels: see [DECISION-v1.1.0-TODO-324a](PENDING_DECISIONS.md#DECISION-v1.1.0-TODO-324a).
  - Decided 2026-12-15 (owner): adaptive quadrature for the Poisson GLMM and Weibull frailty kernels; see [DECISION-v1.1.0-TODO-324a](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-324a).
  - Decided 2026-12-16 (owner): (b) a generic sigma -> 0 boundary case in the shared stopping rule (KKT on the free block), for every random-effect kernel; see [DECISION-v1.1.0-TODO-324c](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-324c).
  - Decided 2026-12-15 (owner): the KK hurdle-Poisson randomization score statistic's null fit moves to the class's adaptive rule; see [DECISION-v1.1.0-TODO-324b](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-324b).
  - Progress 2026-12-15 (Claude, DECISION-v1.1.0-TODO-324b implemented; C++ changed, needs the owner's rebuild;
    verified by kernel swap, no export signature change):
    - `src/rand_score_kk_mixed.cpp`: the `ztpoisson` rows of `MixedNull` (only caller: the hurdle class) integrate
      with the kernel's adaptive rule (`MixedNull::eval_adaptive_ztp()`, the `_glmm_engine.h` helpers, the kernel's
      row guards and exact gradient with the centre / scale terms). The per-unit scores are the exact eta-derivatives
      of that quadrature. `kk_hurdle_onelik_rand_score_residuals()` passes `n_gh = KK_HURDLE_POISSON_N_GH` (40), not 7.
    - Agreement on 12 seeded KK14 designs (n = 60, pair SD 0.6 / 1.5): sum(w r) equals the kernel's treatment score at
      the null fit (`get_hurdle_poisson_glmm_score_cpp()` plus the reservoir Poisson score) to <= 7e-15. The null fit
      equals `fast_kk_combined_hurdle_poisson_cpp()` with beta_T fixed at 0. Each unit score equals the kernel
      likelihood's derivative along that unit's indicator column.
    - p-values (r = 999, seed 17), old 7 plain nodes -> new: moves 0.036 (0.738 -> 0.702), 0.026 (0.356 -> 0.382),
      0.018, 0.016, 0.012, 0.008, 0.006 (0.004 -> 0.010), 0.006, 0.002, 0.002, 0, 0. No accept / reject flip at 0.05. Null-fit time 28-45 ms -> 38-100 ms on a loaded machine
      (one fit per test).
    - Other families of `rand_score_kk_mixed.cpp` (plain rule): `cumlogit` 20 nodes and `logistic` 20 nodes match
      their kernels (`fast_ordinal_glmm.cpp`, `fast_clogit_plus_glmm.cpp`: plain). `poisson` 60 nodes and `weibull`
      20 nodes no longer match once the adaptive Poisson GLMM / Weibull frailty kernels (DECISION-v1.1.0-TODO-324a,
      another agent) land. They need the same port as a follow-up, and their score checks in
      `test-randomization-score-statistic-kk-mixed.R` (against `get_poisson_glmm_score_cpp()` /
      `get_weibull_frailty_score_cpp()`) will fail until then. On the 17:04 rebuild the Poisson one already fails
      (sum(w r) vs `get_poisson_glmm_score_cpp()`: 3.6e-6 apart, beyond the 1e-8 tolerance); the Weibull one still passed.
    - Tests on the 17:04 rebuild: the two hurdle blocks of `test-randomization-score-statistic-kk-mixed.R` pass (19
      expectations), as do all 13 KK hurdle-Poisson / hurdle-Poisson GLMM files. The null-size simulations were
      skipped (`skip_on_cran`).
  - Progress 2026-12-15 (Claude, DECISION-v1.1.0-TODO-324a implemented; C++ changed, needs the owner's rebuild;
    verified by kernel swap; no export signature change, only defaults, and `R/RcppExports.R` defaults were hand-edited
    to match, so `compileAttributes()` regenerates the same text):
    - `src/fast_poisson_glmm.cpp` (`PoissonGLMMObjective`) and `src/fast_weibull_frailty.cpp`
      (`WeibullFrailtyNormalLikelihood`) integrate each cluster by adaptive Gauss-Hermite quadrature at its conditional
      mode, with the `_glmm_engine.h` helpers and the hurdle pattern: Newton mode search from u = 0 at every
      evaluation, exact gradient including the centre / scale terms, relative-accuracy weights. Poisson Hessian:
      central differences of that gradient (was the Louis identity); Weibull keeps `numerical_hessian()`.
      `kk_cluster_sandwich.cpp` family 0 (Poisson) now uses the same adaptive rule and finite-difference unit
      Hessians, so the CR3 unit scores still sum to the kernel's score (checked to ~1e-13).
    - Checks (kernel swap): log-likelihood vs a dense-grid integral at pair SD 3: Poisson 1.4e-5 at 40 nodes, Weibull
      5.5e-7 at 40 nodes (the old 20 plain Weibull nodes: 2.1); score vs numDeriv of the likelihood <= 4e-7; Poisson
      Hessian vs numDeriv of the score ~1e-10 relative.
    - Grid: 20/50/150 pairs x pair SD 0.3/1/2/3 x 2 seeds (Poisson also unweighted / Bayesian-bootstrap weights: 48
      datasets; Weibull 24, the kernel takes no weights), each against a 100-node adaptive fit; "pol" = after Newton
      polishing at each node count (isolates quadrature error from optimizer stopping, v1.1.0-TODO-325). Worst gaps
      (treatment estimate in SE; log sigma):

      | n_gh | Poisson est | Poisson pol | Poisson log sigma | Weibull est | Weibull log sigma_u |
      |---|---|---|---|---|---|
      | old default (60 / 20 plain) | 6.5 (SE off 53%) | - | 1.3 | 0.70 (SE off 52%) | 0.37 |
      | 7 | 1.4e-3 | 1.4e-3 | 3.3e-2 | 6.1e-3 | 0.32 |
      | 15 | 4.8e-4 | 2.9e-4 | 8.0e-3 | 6.6e-4 | 0.83 (SD 0.3, flat in sigma_u) |
      | 20 | 2.7e-4 | 1.0e-4 | 2.9e-3 | 1.8e-5 | 4.2e-3 |
      | 30 | 2.1e-4 | 7.1e-5 | 1.4e-3 | 6.6e-6 | 1.5e-4 |
      | 40 | 4.0e-4 | 5.5e-5 | 5.9e-4 | 1.1e-6 | 1.1e-5 |
      | 60 | 1.8e-4 | 6.5e-5 | 3.5e-5 | 1.9e-7 | 2.7e-7 |

      Log sigma is the binding criterion in both. Defaults: Poisson 40 (30 misses with 1.4e-3 at pair SD 3), Weibull 30
      (20 misses with 4.2e-3 at pair SD 0.3). No fit in the grid ended unconverged.
    - Cost per fit (P = 20/50/150 pairs, loaded machine): Poisson old 60 plain 94/176/451 ms, new 40 adaptive
      68/129/352 ms; Weibull old 20 plain 6.5/10/29 ms, new 30 adaptive 6.8/11/46 ms.
    - Kept: weights outside the integral (integer pair weights still equal replicating pairs), the cluster weight rule
      (DECISION-v1.1.0-TODO-321i), the soft log-sigma barrier and the Weibull log-scale clamps, the diagnostic fields;
      the kernels have no threading.
    - Default sites changed: C++ defaults, `R/RcppExports.R`, `fit_null` in `inference_count_KK_combined.R` (60L ->
      40L), the CR3 call in `inference_count_KK_cond_poisson.R` (60L -> 40L), `python/cpp/bindings_glmm.cpp` /
      `bindings_survival.cpp` defaults and docstrings (`python/src/edi_kernels/_core.pyi` is generated and still shows
      60 / 20, as it still shows 7 for the hurdle kernel).
    - Not changed (the DECISION-v1.1.0-TODO-324b agent's follow-up): `rand_score_kk_mixed.cpp`'s `poisson` (60 plain) and
      `weibull` (20 plain) null fits and their callers in `inference_mixin_kk_glmm_shared.R`.
    - Tests (on the owner's 18:29 relink, which contains these kernels: its fits equal the kernel-swap fits exactly):
      new `test-poisson-glmm-and-weibull-frailty-default-adaptive-quadrature-converged.R` (with the R reference in
      `helper-poisson-weibull-adaptive-quadrature-reference.R`) passes. Re-pinned or rewritten for the adaptive rule
      (DECISION-v1.1.0-TODO-321h): the CR3 per-unit reference (`test-kk-count-cluster-cr3-standard-error-floor.R`: R
      adaptive reference, the class's CR3 call at 40 nodes), the shipped-default check (60L -> 40L), the score error
      check (`...score-hessian-kernels-reference.R`: no longer monotone from 20 nodes, all <= 1e-5), the rescaled-pairs
      reference (`...glmer-agreement-reference.R`: R adaptive rule at 20 nodes instead of the plain 60-node rule) and
      the "coarse quadrature moves the intercept" check (now: converged at 10 nodes). The glmer / exact-integral
      goldens pass unchanged. Python pin `test_fast_poisson_glmm.py`: b = [0.396505411462932, 0.32504298400233,
      -0.181494048503991] -> [0.396487999397213, 0.325085355978889, -0.181512711240533], log_sigma -0.98803693350734 ->
      -0.988063566993672, neg_loglik 344.026120170644 -> 344.026120050629, vcov[0,0] 0.0100496726397232 ->
      0.0100496141841041, vcov[1,1] 0.0127772516541618 -> 0.0127772566843258.
    - Not from this change, found here: with the DECISION-v1.1.0-TODO-325 stopping rule now in
      `_helper_functions_core.h`, Weibull frailty fits whose MLE is at sigma_u = 0 end `converged = FALSE` (log sigma_u
      runs to the -8 clamp; the old plain kernel compiled against the current header gives the identical fit), so the
      classes return NA. Fails: `EDI/tests/testthat/test-weibull-frailty-normal.R`,
      `test-kk-weibull-frailty-onelik-randomization-estimate-refit-reference.R`,
      `test-glmm-weibull-frailty-normal-onelik-randomization-estimate-effective-time-dead-reference.R`, and the Python
      pin `test_fast_weibull_frailty.py` (log_sigma_u -5.21 -> -8.09, not re-pinned). Needs a sigma_u = 0 boundary
      rule in the Weibull kernel (as the hurdle kernel's DECISION-v1.1.0-TODO-321d refit) or a boundary case in the
      TODO-325 rule.
  - Progress 2026-12-15 (Claude, follow-up of DECISION-v1.1.0-TODO-324b after DECISION-v1.1.0-TODO-324a; C++ changed,
    needs the owner's rebuild; verified by kernel swap, no export signature change):
    - `src/rand_score_kk_mixed.cpp`: the `poisson` and `weibull` rows of `MixedNull` now integrate with their class
      kernels' adaptive rule, as the `ztpoisson` rows do. `eval_adaptive_ztp()` became `eval_adaptive_count()`
      (ztpoisson unchanged term by term; poisson mirrors `PoissonGLMMObjective`, d2 = d3 = -mu) and the new
      `eval_adaptive_weibull()` mirrors `WeibullFrailtyNormalLikelihood` (centre / scale terms in eta_i, log sigma_eps
      and log s_u). `cumlogit` and `logistic` keep the plain rule (their kernels are plain).
    - `R/inference_mixin_kk_glmm_shared.R`: `KK_POISSON_GLMM_N_GH = 40L` and `KK_WEIBULL_FRAILTY_N_GH = 30L` (the kernels'
      defaults) replace the hard-coded 60L / 20L in `kk_poisson_glmm_rand_score_residuals()` and
      `kk_weibull_frailty_rand_score_residuals()`; comments updated.
    - Kept, not in the kernels: the soft barrier on log s (|log s| > 5) and the wall at |log s| = 8 of `MixedNull`.
      The Weibull kernel has no barrier and clamps log sigma_u at -8, where it now reports `converged = FALSE`
      (DECISION-v1.1.0-TODO-324c). So at sigma_u = 0 the score null fit stops at log s_u = -5 and is accepted (2 of the
      12 Weibull designs below) while the class's own fit there is NA; no boundary rule was added here.
    - Agreement: sum(w r) equals `get_poisson_glmm_score_cpp()` to 9e-16 (was 3.6e-6) and `get_weibull_frailty_score_cpp()`
      to 8e-15, both at the null fit; the Poisson CR3 cluster scores (`kk_glmm_cluster_scores_cpp(..., 40L, 0L, ...)`)
      to 3e-15. `fast_poisson_glmm_cpp()` / `fast_weibull_frailty_cpp()` with beta_T fixed at 0, started at the null
      fit, stay there (converged). Each unit score equals the kernel's score (Poisson) or the derivative of the kernel's
      log-likelihood (Weibull) along that unit's indicator column.
    - p-values (r = 999, seed 17, KK14 n = 60, effect 0.25, 6 seeds each at pair SD 0.6 and 1.5), old -> new: at SD
      0.6 Poisson moves 0 on all 6, Weibull 0 or 0.002; at SD 1.5 Poisson -0.066 (0.202 -> 0.136), 0.014, -0.008,
      0.008, -0.004 (0.020 -> 0.016), 0.004; Weibull -0.132 (0.744 -> 0.612), -0.056 (0.980 -> 0.924), 0.026, -0.010,
      -0.002, 0. No accept / reject flip at 0.05. Null-fit time (median, loaded machine): Poisson 74 -> 17 ms, Weibull
      42 -> 19 ms.
    - Tests: `test-randomization-score-statistic-kk-mixed.R` rewritten for the Poisson and normal-frailty blocks (kernel
      references: constrained kernel fit, per-unit kernel scores, total and cluster scores, determinism) plus a new
      core-count invariance block for both classes; no values were pinned, so nothing to re-pin.
      Kernel swap on the owner's 18:29 EDI.so: `test-randomization-score-statistic-kk-mixed.R` 269 pass, 0 fail (2
      skipped, `skip_on_cran`: the null-size simulation and the score-vs-refit agreement). In 31 related Poisson
      GLMM / KK count GLMM / Weibull normal-frailty / randomization-score files the only failures are outside this
      change: the known Weibull sigma_u = 0 ones (DECISION-v1.1.0-TODO-324c: `...normal-onelik-randomization-estimate-
      effective-time-dead-reference.R` 4, `test-kk-weibull-frailty-onelik-randomization-estimate-refit-reference.R` 1),
      and the `InferenceCountNegBin` / `InferenceCountHurdleNegBin` / `InferenceCountZeroInflatedPoisson` score null
      fits returning NA in `test-randomization-score-statistic-ci-survival-proportion-count.R` (7) and
      `test-randomization-score-statistic-count.R` (6), which fail the same way without the swap.
  - Progress 2026-12-16 (Claude, DECISION-v1.1.0-TODO-324c (b); C++ only, no export signature change, needs the
    owner's rebuild; verified by kernel swap on the 11:04 EDI.so):
    - `src/_helper_functions_core.h`: new `certify_variance_lower_bound()` (with `EdiVarianceLowerBound` /
      `EdiVarianceBoundaryCertification`), the shared rule's sigma -> 0 case. A log sigma within `near` (default 3)
      of its clamp is moved to the clamp (may not raise the objective by more than 1e-6 relative) and held; the
      other free parameters are refitted with `optimize_fixed_likelihood()` (Newton, then L-BFGS) and must pass
      lambda <= convergence_tol and not raise the objective beyond rounding; then the KKT sign in v = sigma^2:
      d f / d v = (d f / d log sigma) / (2 v) >= 0, a negative value tolerated only when
      |d f / d v| / sqrt(d2 f / d v2) <= convergence_tol (curvature from the same derivative one log-sigma unit
      above the clamp). On success the kernel gets the boundary fit and a spec with the clamped parameter added,
      for the free-block covariance.
    - `src/fast_weibull_frailty.cpp` (`fast_weibull_frailty_internal()`): calls it for log sigma_u at
      -max_abs_log_sigma; the covariance is then the free block's (log sigma_u row / column NaN), and `ssq_b_T`
      is filled from it. `src/fast_clogit_plus_glmm.cpp`: the sigma -> 0 end now goes through the same rule
      (near = 1); its own clamp-and-block certification stays for the upper cap and as fallback (sigma -> infinity
      flat region still not converged, DECISION-v1.1.0-TODO-325d). Poisson GLMM, hurdle-Poisson GLMM, logistic
      GLMM (`_glmm_engine.h`) need no call: their soft log-sigma barrier (|log sigma| > 5) makes the penalized
      optimum interior with a PD Hessian (probe: converged at log sigma -5.00); the Gaussian LMM reaches
      log sigma_b -11.7 with a usable analytic Hessian and stays converged (anti-correlated pairs, 4 seeds).
    - Check (n = 200 pairs, no frailty, 6 seeds): the 3 fits that ended at the clamp (old: not converged, log sigma_u
      -8.02 / -8.12 / -8.35) are now converged at -8 with beta_T equal to `survival::survreg()` (the sigma_u = 0
      model) to 3e-8 and the same SE to 6 digits; interior fits (3 seeds without and 3 with frailty) are unchanged.
      clogit+GLMM concordant-only fixture: identical to before (beta 2e-10 from `glm.fit()`, SE unchanged).
    - Tests (kernel swap): `R/EDI/tests/testthat/test-weibull-frailty-normal.R` 5 failed -> 0 (25 pass);
      `test-kk-weibull-frailty-onelik-randomization-estimate-refit-reference.R` (1 failed before) and
      `test-glmm-weibull-frailty-normal-onelik-randomization-estimate-effective-time-dead-reference.R` (4 before)
      -> 0. All 49 Weibull test files and 9 clogit+GLMM / prop KK GLMM files: no new failures (failures in
      `test-clayton-weibull-aft-dependent-censoring-reference.R`, `test-weibull-marginal.R`,
      `test-weibull-per-unit-scores.R`, `test-weibull-aft-unscaled-covariates-converges.R:138` and
      `test-weibull-unscaled-covariates-fit-converges.R` are identical without the swap). No test re-pinned.
    - Python: `test_fast_weibull_frailty.py` already uses an interior fixture (frailty scale 0.8) and reproduces to
      all digits; nothing to re-pin. The old scale-0.3 fixture would now give converged, log_sigma_u -8 (the clamp),
      b = [-0.314659260719017, 0.24074119847154], log_sigma_eps 0.0239682175164279, neg_loglik 200.384724897207.
- [ ] TODO-325 (added 2026-12-15, Claude, owner request; found by the beta-kernel agent for DECISION-v1.1.0-TODO-321g):
  **Audit the shared optimizers' stopping rule: fits are reported converged short of the maximum.**
  - The shared optimizers in `src/_helper_functions_core.h` accept a point when the squared Newton decrement is at most
    `tol * (2|f| + 0.1)`. That threshold is relative to the objective, so models with a large total log-likelihood stop
    early and still report `converged`.
    - Beta regression stopped at gradient norms of 0.01-0.5, up to 7e-3 from the MLE; it was fixed locally with a
      Newton polish.
    - The KK conditional-logit weighted kernel was 1.2e-5 off at its default tolerance.
    - The stereotype kernel stops about 1e-4 short.
  - Work: for every kernel on the shared optimizers, measure sqrt(g' I^-1 g) (gradient in SE units) and the distance to
    a tight-tolerance MLE at reported convergence, over n and scales. Recommend a fix (a scale-free stopping test, a
    shared Newton polish, or per-kernel tolerances), with the cost and which results would move. Change nothing
    without an owner ruling.
  - Done when: the measurement table and the recommendation are in an audit file with a pending decision.
  - Progress 2026-12-15 (Claude): audit done, no source changed:
    [../audits/shared_optimizer_stopping_rule_audit.md](../audits/shared_optimizer_stopping_rule_audit.md) (scripts and
    768-fit results in `../audits/shared_optimizer_stopping_rule_audit_files/`).
    - All 33 measured kernels report `converged = TRUE`. The early stop is the acceptance test: after LBFGSpp's
      relative-decrease stop, `lbfgs_finish_with_newton_decrement()` accepts lambda <= sqrt(2 tol |f|) without taking
      its Newton step.
    - Worst distance from the MLE at the default (L-BFGS): <= 0.01 SE at n = 50, <= 0.025 SE at n = 500, 0.085 SE at
      n = 5000 (Gaussian LMM), 0.25 SE in the large-scale cell. Newton is exact except where it fell back to L-BFGS
      (negbin, ZINB, frailty, clogit GLMM).
    - Lowering `tol` to 1e-12 still leaves 1e-4 SE. Every point reaches lambda <= 1e-6 in at most 2 Newton steps.
    - The hurdle-Poisson GLMM Newton rows could not be measured: the exported score uses fixed quadrature, the fit uses
      adaptive quadrature. Re-measure after v1.1.0-TODO-324.
  - Decided 2026-12-15 (owner): shared optimizers: converged iff gradient in SE units <= convergence_tol (default 1e-6), settable package-wide and per object; see [DECISION-v1.1.0-TODO-325](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-325).
  - Progress 2026-12-15 (Claude, implementation; NOT complete, needs compileAttributes + a full rebuild):
    - Driver (`src/_helper_functions_core.h`): converged iff lambda = sqrt(g' H^-1 g) on the observed Hessian <=
      `convergence_tol` (`kEdiDefaultConvergenceTol` = 1e-6, sanitized to [1e-12, 1e-2]), decoupled from `tol`. The
      L-BFGS finish (`lbfgs_finish_with_newton_decrement()`) always runs (the `||g|| < tol` shortcut is gone), takes
      at least 10 damped Newton steps when LBFGSpp stopped on its own, accepts a full step that is flat within
      rounding but lowers the gradient, and accepts a rounding plateau only at lambda <= max(1e-4, convergence_tol),
      flagged (`decrement_plateau`). No PD observed Hessian = not converged (the 5%-of-|f| fallback and the
      exception fallback are gone). Newton (`optimize_likelihood_newton_impl()`): iteration unchanged, verdicts by
      lambda (the `||g|| < tol` exit needs lambda <= convergence_tol; step-size exits above it keep iterating; stalled
      exits and three full steps not lowering lambda below 0.9x are flagged plateaus <= 1e-4; `newton_stalled_at_optimum()`
      and the relative rule no longer decide); a flat-within-rounding full step that lowers the gradient is accepted.
      Every driver entry point takes a trailing `convergence_tol` (default 1e-6). `LikelihoodFitResult` /
      `ModelResult` carry `newton_decrement` and `decrement_plateau`. The relative `newton_decrement_within_tol()`
      stays for the IRLS kernels and the GLMM engine's warm-start screen.
    - User control: `get/set_optimization_dispatch_policy()` hold `convergence_tol` (validated by
      `edi_validate_convergence_tol()`: 1e-12..1e-2, warning above 1e-4); `Inference$set_convergence_tol()` /
      `get_convergence_tol()` (NULL follows the policy; a change clears cached values, warm starts, the null-fit warm
      cache and `cached_mod`); `EDI_UNIFIED_MODEL_STATE$convergence_tol` (the effective value) in the state key;
      constructor argument on `InferenceCountNegBin`, `InferencePropBetaRegr`, `InferenceSurvivalWeibullRegr`;
      `edi_classify_fit()` diagnostics gain `newton_decrement` / `decrement_plateau`. R callers pass the value
      through `edi_call_kernel_ct()` (only when it differs from 1e-6; see DECISION-v1.1.0-TODO-325b).
    - Kernel plumbing done (trailing `convergence_tol` export argument + `newton_decrement` / `decrement_plateau` in
      the result): negbin (3 exports), proportional odds (3), ordinal probit / cloglog / cauchit (2 each, via
      `ordinal_fixed_link_internal.h`), ZIP / hurdle Poisson (`fast_zero_augmented_poisson_cpp`), Weibull AFT
      (`fast_weibull_regression_cpp`, `_general_cpp`), beta (3; its polish now uses convergence_tol and the plateau
      rule). R callers done: NegBin class + count rand-score null fit, Weibull class, beta class (+ beta/ZOIB
      rand-score null fits), every ordinal fit through `ordinal_fit_scaled()` (cumulative-link classes, gcomp,
      partial PO). Python prototypes updated (`bindings_count.cpp` negbin, `bindings_ordinal.cpp` x4,
      `bindings_survival.cpp` Weibull general, `bindings_proportion.cpp` beta); the pybind wrappers do not expose
      the argument yet.
    - Left (the driver rule already applies to all of them at the default 1e-6; only a non-default per-object value
      is not passed yet): adjacent category, continuation ratio, stereotype, ZOIB, hurdle NB / truncated NB, Cox /
      strat Cox L-BFGS branch, dep-cens / Clayton-Weibull, GLM L-BFGS / NR branches, Gaussian LMM, conditional
      logit + GLMM, conditional Poisson combined, ordinal GLMM / CLMM, hurdle-Poisson GLMM, logistic GLMM
      (`_glmm_engine.h`), and the phase-2 files under other agents' edits (Poisson GLMM, Weibull frailty, ZINB,
      KK mixed randomization score); R callers of ZIP / hurdle / ZINB (`inference_count_zero_augmented_poisson_abstract.R`
      was being edited by another session) and of the Weibull kernel outside `InferenceSurvivalWeibullRegr`.
    - Kernel-level boundary certifications added because the shared rule no longer accepts non-PD points:
      `accept_negbin_poisson_boundary_convergence()` (`_negbin_boundary_convergence.h`, used by negbin, hurdle NB,
      ZINB) now also certifies the Poisson limit when log(theta) is past the boundary and the coefficient block's
      decrement is <= convergence_tol (small near-Poisson data: the log-theta information is ~1e-6 and its Hessian
      entry inexact there, so the full decrement stalls at ~1e-4; this broke
      `test-count-negbin-deferred-fit-and-count-response-guard.R`); `fast_clogit_plus_glmm.cpp` certifies fits with
      log sigma at the max_abs_log_sigma cap on the conditional-logit block (intercept and log sigma held), which
      the after-grid showed non-converged in 9/12 cells. Both were edited after the 18:19/18:29 builds started:
      UNVERIFIED, rerun those tests and the clogit row (`full_after.R clogit_glmm lbfgs`) after the next rebuild.
    - Evidence (audit section 6, `../audits/shared_optimizer_stopping_rule_audit.md`): on the 17:04 build (new driver
      at the default) every L-BFGS kernel except clogit + GLMM is <= 7.7e-7 SE in all cells (before: up to 0.25 SE);
      Newton rows unchanged or better. Newly non-converged: dep-cens n = 50 (2 seeds, both algs) and hurdle-Poisson
      GLMM n = 50 seed 2 (non-PD, expected); ZOIB Newton stress seed 1 (lambda 1.25e-4) and beta Newton stress seed 2
      (8.9e-6), both to recheck with the later Newton flat-step refinement; clogit + GLMM (fixed, unverified).
    - Resampling cost, n = 500, Bayesian bootstrap B = 200 / randomization p-value r = 200, same process type,
      pre-ruling kernels (b7b23eaf, kernel swap) vs the 18:29 build, machine at load 40-55 (noisy): negbin 6.0 ->
      8.4 s / 3.2 -> 3.6 s; proportional odds 4.7 -> 6.1 / 2.4 -> 2.6; ZIP 24.3 -> 33.9 / 0.36 -> 0.41; hurdle Poisson
      3.3 -> 4.7 / 0.36 -> 0.51 (about +30-40% on the bootstrap path, every replicate now pays at least one Hessian
      in the L-BFGS finish). Point estimates: negbin moved 4e-6 (log RR), the others unchanged to 1e-9.
    - Tests: `R/dev_tests/testthat_bulk/test-shared-optimizer-scale-free-convergence-tol.R` (6 tests) passes on
      the 18:29 build. Re-pinned: `test-hurdle-negbin-poisson-boundary-rescue-acceptance-reference.R` second test
      (near-Poisson data now ends at the certified boundary; the "rescue is not always TRUE" check uses overdispersed
      counts). Selected bulk run (62 of 233 relevant files done on the 17:04 build): failures attributable to this
      change: the stereotype zero-weight-vs-dropped-rows check (params 18.6/19.4 on a flat direction differ by
      3.7e-6 > tolerance 1e-8; not re-pinned, owner call), the cond. adj.-cat separated-fit reason codes
      (DECISION-v1.1.0-TODO-325c), the negbin deferred-fit NA (boundary fix above). Not attributable (working-tree
      drift / concurrent edits): `_EDI_get_column_types_cpp` not found (RcppExports newer than that .so: KK
      cond-logit GLMM golden, KK hurdle-Poisson IVWC), `za_family()` "attempt to apply non-function" (ZAP abstract
      under edit), three hurdle-NB R-builder / glmmTMB-guard files (not investigated). Goldens that passed:
      contin-KK-GLMM, contin-KK-BAI, count-KK-cond-Poisson migration goldens. No golden or tolerance was loosened.
  - Decided 2026-12-16 (owner): (b) clogit+GLMM sigma -> infinity flat-region fits stay not converged; the test data change; see [DECISION-v1.1.0-TODO-325d](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-325d).
  - Decided 2026-12-16 (owner): (a) classify a diverging treatment coefficient as separation even when the fit did not converge; see [DECISION-v1.1.0-TODO-325c](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-325c).
  - Decided 2026-12-16 (owner): (b) move the robust likelihood-test adjustment and its singular-information fallback into C++; see [DECISION-v1.1.0-TODO-325f](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-325f).
  - Decided 2026-12-16 (owner): (a) the ZIP / hurdle-Poisson kernel certifies a separated zero-part boundary; see [DECISION-v1.1.0-TODO-325e](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-325e).
  - Decided 2026-12-24 (owner): (a) route every separated-zero-part ZIP / hurdle fit through the ridge check, after counting the converged calibration / bulk-test fits it changes; see [DECISION-v1.1.0-TODO-325h](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-325h).
  - Decided 2026-12-16 (owner): (b) the Weibull polish must also pass lambda <= convergence_tol; NegBin and ZINB boundary rules kept; see [DECISION-v1.1.0-TODO-325b](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-325b).
  - Owner decision pending: [DECISION-v1.1.0-TODO-325g](PENDING_DECISIONS.md#DECISION-v1.1.0-TODO-325g) (truncated NB count part at the Poisson limit: the coefficient decrement cannot reach 1e-6 where L-BFGS leaves log(theta) near 20; certify with log(theta) held, or at the exact Poisson limit, or accept NA?).
  - Progress 2026-12-16 (Claude, DECISION-v1.1.0-TODO-325b (b); C++ only, needs the owner's rebuild; verified by
    kernel swap): `fit_weibull_aft_with_column_scaling()` (`src/fast_weibull_regression.cpp`) now computes lambda on
    the free block (standardized scale) at each polish step and sets `converged = TRUE` (with `newton_decrement`)
    only when lambda <= convergence_tol; it still polishes while ||g|| >= tol as before (a first version that stopped
    at lambda <= 1e-6 left a raw-scale gradient of 3.3e-4 on the colon design and broke
    `test-weibull-aft-unscaled-covariates-converges.R:50`). Otherwise the driver's verdict stands. NegBin / ZINB
    boundary rules and `edi_call_kernel_ct()` unchanged. All 49 Weibull test files: no new failures (see the
    v1.1.0-TODO-324 note of the same date). The sigma -> 0 boundary rule (DECISION-v1.1.0-TODO-324c) is in that note.
    - Count score files (13 failures reported earlier, 9 now on the 11:04 build, identical with and without the
      swap; the NegBin ones pass): `test-randomization-score-statistic-count.R` 4 and
      `test-randomization-score-statistic-ci-survival-proportion-count.R` 5, all `InferenceCountHurdleNegBin` and
      `InferenceCountZeroInflatedPoisson` null fits. Neither is a sigma -> 0 variance boundary, so neither ruling
      covers it. HurdleNegBin: the truncated NB count part runs to log(theta) about 20 (Poisson limit), where the
      NB likelihood is too noisy for `accept_negbin_poisson_boundary_convergence()` (coefficient decrement 7.6e-6,
      gradient 1e-5); the class's own estimate is NA on the same data (`hurdle_negbin_not_converged`); filed as
      DECISION-v1.1.0-TODO-325g. ZIP: the zero part is separated (null fit zero-part coefficients -715 / -337,
      decrement NaN), the case of the pending DECISION-v1.1.0-TODO-325e.
    - `test-zinb-zip-limit-fit-also-tries-full-zinb-start.R` (4 failures, unchanged): the kernel returns glmmTMB's
      interior optimum (neg_ll 30.6102743, converged); the multistart's better ridge candidate (30.34353, zero
      part separated) is not certified by `accept_zinb_ridge_limit_convergence()`, so it is dropped. That is a ZINB
      ridge rule kept as built by DECISION-v1.1.0-TODO-325b, not a variance boundary; not changed, not re-pinned.
- [ ] TODO-326 (added 2026-12-15, Claude, owner request; found by the ZINB agent for DECISION-v1.1.0-TODO-321f):
  **ZINB: a general multistart; 9% of stress fits end at a worse optimum.**
  - In a 1,016-fit stress run (n 20/40/100; ZIP, ZINB and NB truths; unweighted and Dirichlet-weighted), 92 fits ended
    more than 1e-4 below the best pscl / glmmTMB likelihood, with a worst gap of 1.02.
    - 77 end at the zero-inflation-boundary refit (`NegBinNoZI`).
    - 11 end at other local optima with finite theta.
    - 4 end at the ZIP limit.
  - Work: a deterministic multistart for `fit_zinb()` (as stereotype has), covering the boundary refits, keeping the
    best likelihood. Keep it thread-count invariant and report the cost.
  - Done when: the stress gap rate is near zero against the package references, the cost is reported, tests are added,
    and changed references are re-pinned per DECISION-v1.1.0-TODO-321h.
  - Progress 2026-12-15 (Claude; C++ only, needs a rebuild):
    - Diagnosis of the 92. 49 of the 77 NegBinNoZI cases are not real gaps. A NegBinNoZI fit stands for pi = 0 (its
      `neg_ll`, and `zinb_neg_loglik_r(zi_off = TRUE)`), but the returned zero intercept is anchored at -10 (pi =
      4.5e-5), so the likelihood evaluated at the returned parameters is a little lower. At pi = 0 they match the
      references. That leaves 43 real gaps: 28 NegBinNoZI, 11 interior finite-theta, 4 ZIP limit.
    - No acceptance-rule bug. In every NegBinNoZI case the main optimizer itself ran to pi -> 0 in all rows, and
      the refit only finishes that. The better optimum is nearly always a "split" boundary: pi -> 0 in one treatment
      arm and 0.01-0.2 in the other (zero intercept -> -infinity, slope -> +infinity), and the default start never
      heads there. Warm-started at the reference optimum, the same pipeline stays there. The interior and ZIP-limit
      cases are the same split optima, reached from the wrong side.
    - Fix (`fit_zinb()`): when the first fit (after the 321f restart) ended at a boundary, has some
      |eta_z| > 5, or did not converge, it also fits from an EM-style start (logistic regression of the posterior
      excess-zero probabilities) and from two split starts per zero-part column (pi = 0.03 at one end, ~0 at the
      other; at most 3 columns). Each start goes through the usual boundary pipeline and is capped at 100
      iterations. The lowest `neg_ll` wins by a 1e-7 relative margin, in a fixed order, so the result does not
      depend on thread count. Weighted and unweighted paths are the same; the diagnostic fields are unchanged.
    - Stress (the same 1,016 fits; script and results in `$TMPDIR/zinb326/`): fits more than 1e-4 below the best
      of pscl and glmmTMB went from 43 to 1, worst gap from 1.02 to 0.0019 (k = 100, a ZIP-limit fit). 55 fits
      changed (51 better by more than 1e-6, none worse). Always-on starts gave the same 1. Explicit NegBinNoZI / ZIP
      refits as extra candidates never won and were dropped.
    - Cost: 0.84 -> 3.68 ms per fit on average (x4.4, median x3.0). The starts run for about 70% of these
      small-sample fits; interior fits are unchanged.
    - Tests: `R/dev_tests/testthat_bulk/test-zinb-multistart-reaches-higher-likelihood.R` (a NegBinNoZI trap, a
      finite-theta local optimum and a weighted fit whose best model is the ZIP limit).
    - Goldens re-pinned per DECISION-v1.1.0-TODO-321h (the native fit now beats pscl / glmmTMB there, on a zero-part
      ridge): `test-count-classes-estimates-match-glm-nb-and-pscl-and-zinb-kernel-reference.R` no-excess-zeros class
      estimate 0.3837 (pscl) -> 0.46345; `test-zinb-zip-limit-fit-also-tries-full-zinb-start.R` neg_ll 30.61027 ->
      30.34353, log(theta) 1.493477 -> 0.934031, treatment -0.33875 -> -0.31272.
  - Decided 2026-12-15 (owner): ZINB multistart: keep it, but make it cheaper (fewer starts / lower cap / tighter trigger) at the same accuracy; see [DECISION-v1.1.0-TODO-326a](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-326a).
    - Progress 2026-12-15 (Claude; C++ in `fit_zinb()`, in the owner's 17:04 build): variants measured with an
      instrumented copy of the kernel on the 1,016-fit stress (Xz = (1, w)) and a new 892-fit stress with a continuous
      zero-part covariate (Xz = (1, w, x1), same DGPs, pi depending on x1; pscl / glmmTMB references). Cost is
      objective+gradient evaluations per fit relative to no multistart (wall clock was unusable: load average 45-65).
      Accuracy is fits more than 1e-4 below min(pscl, glmmTMB), and below the best any variant found.
      - Which starts win (1,016 stress, 55 improved fits): EM 33, split side 0 41, split side 1 9; each is the only
        winner somewhere (7 / 15 / 6), so no start can go. EM only: 16 gaps; splits only: 5; EM + one split: 6.
      - Which triggers win: on the 1,016 stress a ZIP-limit fit with every |eta_z| <= 5 never improved (0 of 373), and
        those fits were 56% of the multistart's work. On the 892 stress they improved 47 fits (gains up to 3.9).
      - Iteration cap: 50 holds on the 1,016 stress (1 gap) but loses 118 best-known fits on the 892 stress; 30 gives
        3 gaps (worst 0.021), 20 gives 24 (worst 0.53). Early termination (probe 5-10 iterations, drop a start more than
        0.5-1 above the incumbent, continue the rest): 1 gap on the 1,016 stress but 12-13 gaps (worst 2.7) on the 892
        stress, and only 5% cheaper on the first. Split starts only for binary zero-part columns (326b's option (c)):
        5 gaps / 46 below best-known on the 892 stress (current 4 / 6).
      - Built: the ZIP-limit condition triggers only when the zero part has a column with more than two distinct
        values (`zinb_zero_part_has_nonbinary_column()`); everything else is unchanged. 1,016 stress: 1 gap (worst
        0.0019, as before), triggered 701 -> 328 fits, cost x2.49 -> x1.66 of no multistart (extra work -56%).
        892 stress: identical to the current multistart (4 gaps vs pscl / glmmTMB, worst 0.52; cost x2.80). No
        variant was cheaper on the 892 stress without losing likelihood; the trade-off is filed as
        DECISION-v1.1.0-TODO-326c.
  - Decided 2026-12-16 (owner): (a) keep the full ZIP-limit trigger when a zero-part column is non-binary (as built); see [DECISION-v1.1.0-TODO-326c](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-326c).
  - Decided 2026-12-15 (owner): ZINB separation-ridge fits: keep the best fit, warn about separation, zero-part SEs NA with a reason (no pseudo-inverse); see [DECISION-v1.1.0-TODO-326b](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-326b).
    - Progress 2026-12-15 (Claude; C++ + R, in the owner's 17:04 build): ridge rule in `zinb_zero_part_on_ridge()`
      (`fast_zinb.cpp`), the rule the R classes already used (`zero_augmented_zero_part_separation()`): some
      positive-weight row has |eta_z| >= qlogis(1 - 1e-8), or some |eta_z| >= 10 and the zero-part block of the
      observed information is not positive definite or has min / max eigenvalue < 1e-5; NegBinNoZI fits and fits with a
      fixed zero coefficient are excluded. On the ridge `zinb_information()` skips the pseudo-inverse: count +
      log(theta) covariance from the ridge-limit information J = T'HT, T = diag(I, Q, I), Q an orthonormal basis of the
      row space of Xz on the rows with |eta_z| < 10 (so the count block of J^-1 is the inverse of the Schur complement
      of the identified zero directions); zero-part rows NaN; `covariance_type` "count_block_zero_part_separated", or
      "zero_part_separated_count_unidentified" (all NaN) when J is singular; new fields `zero_part_separation_ridge`
      and `zero_part_identified_basis` (also in the Python binding's `fast_zinb_with_var_internal()`).
      R: `zero_augmented_zero_part_separation()` takes the kernel's flag for ZINB fits with variance (warning, NA zero
      rows, reason "zero_part_separated", as before); `safe_zero_augmented_vcov_se()` accepts the new type;
      the likelihood-test spec's `boundary_information()` applies the same limit (`zinb_ridge_limit_information()`),
      so the Wald fallback, score and gradient tests use it; the unidentified case gives SE NA with reason
      "zero_part_separated_count_unidentified"; the warning's count-part sentence says how the SE was computed.
      The non-ridge pseudo-inverse branch (exact design collinearity, v1.0.5 TODO-4 note) is unchanged.
      Test: `R/dev_tests/testthat_bulk/test-zinb-separation-ridge-count-block-se.R`. Python test
      `test_with_var_rejects_a_duplicated_information_column` not run (no wheel build).
    - Follow-up 2026-12-15 evening (Claude; C++, after the owner's 17:04 build, needs a rebuild): with the
      scale-free stopping rule of DECISION-v1.1.0-TODO-325 in that build, a start that ends on a ridge gets no
      convergence verdict (singular information), so the multistart can no longer keep it. Two changes:
      (1) `accept_zinb_ridge_limit_convergence()` accepts such a fit (some |eta_z| >= 18.42) when its Newton
      decrement in the ridge-limit model (T'g, J = T'HT) is <= 1e-4 with J positive definite, flagged
      `decrement_plateau` above 1e-6; (2) on the ridge a J that is still singular (an aliased count design)
      gets the identified-coordinates rule instead of all NaN. Even so, the weighted fixture of
      `test-zinb-zip-limit-fit-also-tries-full-zinb-start.R` now stops at glmmTMB's 30.61027 (the ridge start
      ends at 30.34353 with gradient norm 2e-4 and is not stationary in the limit model): that test fails in the
      17:04 build and with this change; feeding such candidates through `fast_zinb_ridge_limit_cpp()`
      (v1.0.6-TODO-240's face fit) is the likely fix and is left open. The 326b ridge test was moved to an
      unweighted fixture that does not depend on it. Re-pinned per DECISION-v1.1.0-TODO-321h:
      `test-zinb-poisson-boundary-rescue-acceptance-reference.R` covariance type
      "observed_conditional_on_poisson_boundary" -> "count_block_zero_part_separated";
      `R/EDI/tests/testthat/test-information-inverse-guard.R` (duplicated count column on Poisson data)
      "pseudo_inverse_identified_coordinates" -> "count_block_zero_part_separated".
<a id="todo-327"></a>

- [x] TODO-327 (added 2026-12-15, Claude, owner request 2026-12-15; found by the v1.0.7-TODO-272 triage): **Calibration
  harness: record each fit's warnings instead of discarding them.**
  - Why: `cal_run_tasks()` (`R/dev_tests/calibration/calibration_fast_tier_common.R`) wraps every fit and procedure
    call in `suppressWarnings()`. In campaign 2026-11-15-e36c7710, `InferenceIncidBinomialIdentityRiskDiff` `~.` silently
    fell back to a refit that dropped covariates (all 5 kept in 2 of 300 replicates at n = 1000), so its likelihood tests
    looked nominal while fitting a smaller model than asked; the dropped-covariate warning never reached the results.
    Other classes' fallbacks (separation, boundary, non-convergence, refused procedures) may be hidden the same way.
  - What: capture warnings per task row (as `comprehensive_tests.R`'s `safe_call` does: `warnings=none|<classes>`)
    with `withCallingHandlers()` + `invokeRestart("muffleWarning")`, recording the warning class (and a short message
    key) for the estimate, CI and p-value calls separately; carry them through `cal_stats_from_rows()` as per-cell counts
    of rows with each warning kind (optional columns, so old stats and a running campaign's pinned shards still
    merge and analyse); report them in the campaign summary / class pages and the triage, and flag cells where a
    warning that changes the fitted model (dropped covariates, fallback refit, boundary) occurs in more than a set share
    of replicates. Report-only; gating on warnings is a separate owner decision.
  - Watch out: the campaign's shards run its pinned commit, so the columns appear only in campaigns started after this
    lands. Keep per-row output small (raw rows are an artifact; stats are per cell). Warnings EDI raises on purpose
    (documented refusals, `edi_unsupported_procedure`) must stay distinguishable from fallbacks.
  - Done when: the harness records warning kinds per row and per cell, old-format stats still analyse, the summary
    lists the cells with model-changing warnings, a test covers capture and merge, and a dry run on the identity-binomial
    `~.` cell with the e36c7710 kernel swapped in shows the dropped-covariate warning in the stats.
  - Status 2026-12-15 (Claude): harness capture done. `cal_run_tasks()` replaces `suppressWarnings()` with a
    `withCallingHandlers()` that records and muffles every warning (the `edi_unsupported_procedure` refusal handler is
    kept), writing per row `warn_est` / `warn_ci` / `warn_pval`: the unique keys of the phase joined by `|`, `""` for
    none. A key is the condition class, or `simpleWarning:<digit-free message key>` (`cal_warning_key()`).
  - Status 2026-12-15 (Claude): stats done. `cal_warning_kind()` (`calibration_study_stats.R`) maps keys to seven kinds
    (refusal, covariate_dropped, procedure_fallback, boundary, nonconvergence, unavailable, other);
    `cal_stats_from_rows()` adds `warn_any` and `warn_<kind>` (rows per kind, any phase, in tests; replicates, estimate
    phase, in est) only when the rows have the warning columns. `cal_stats_merge()` needed no change: a column some
    parts lack totals NA (not reported).
  - Status 2026-12-15 (Claude): reporting done. `analyze_calibration_study.R` writes `warnings_summary.csv` and a "Fit
    warnings (reported, not gated)" section listing the cells where a model-changing kind occurs in more than
    `--warn-share` (default 0.05) of the rows, or says the warnings were not recorded; the README gets a `warnings.md`
    page, class-page tables and a data-page link; `triage.csv` gets a `warnings` column and the drafted TODOs mention
    it. Nothing is gated.
  - Status 2026-12-15 (Claude): verified. Dry run (`cal_study_run_rep`, incidence, FixedBernoulli, n = 1000, null,
    reps 1-10, wald/score/lik_ratio/gradient) with the e36c7710 identity kernel sourceCpp'd into the namespace:
    `warn_covariate_dropped` = 10/10 in every `~.` tests cell and the est cell (`edi_covariate_dropped_warning` in
    `warn_est`), 0 under `~ 1`; on the HEAD kernel (reps 1-5) 0/5 dropped, `warn_boundary` 5/5. The e36c7710 stats
    (no warning columns) analyse and report "Not recorded". Test: `test-calibration-fit-warnings-recorded.R`.
  - Owner decision pending: [DECISION-v1.1.0-TODO-327a](PENDING_DECISIONS.md#DECISION-v1.1.0-TODO-327a) (which warning
    kinds count as model-changing?).
  - Owner decision pending: [DECISION-v1.1.0-TODO-327b](PENDING_DECISIONS.md#DECISION-v1.1.0-TODO-327b) (flag share: 5%
    of a cell's rows, or another?).

<a id="todo-328"></a>

- [ ] TODO-328 (added 2026-12-15, Claude, owner ruling 2026-12-15; found by calibration campaign 2026-12-14-b0c41456):
  **`seed = "auto"`: one session seed per design, not per Inference object.**
  - Decided 2026-12-15 (owner): (b) one session draw stored on the design, shared by every Inference object on it; an object or spec seed still overrides; see [DECISION-v1.1.0-TODO-328](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-328).
  - Where: `edi_unified_object_seed()` (`R/EDI/R/unified_api_registry.R`) draws `private$unified_seed` per object when
    neither the object nor the design has a seed; the rollback in `unified_api_verbs.R` (~line 626) undoes that draw when
    validation fails; the randomization draw cache key (`inference_all_abstract_rand.R` ~line 1993) includes the seed.
  - What: store the session draw on the design (made once, on first need), so every Inference object on that design
    resolves the same seed; keep the rollback correct; keep object `seed =` / `set_seed()` and spec `seed =` overriding.
    Decide (and document) how `duplicate()`d designs and bootstrap/worker copies treat the stored draw, and keep
    `InferenceSuite` / `run_all_inference()` per-task seeding (v1.0.6-TODO-219) unchanged.
  - Documentation: the `set_seed()` help (its "Without any seed ..." sentence is stale since DECISION-v1.1.0-TODO-299ag),
    the `seed` argument of every `edi_*()` resampling spec, the reproducibility article, and NEWS under "Changes that
    alter results" (unseeded randomization and other resampling results change: draws now come from the design's seed),
    with how to get independent draws per analysis (set a seed on each object).
  - Done when: two Inference objects on one unseeded design share the cached randomization draws and give results
    computed on the same assignments; an object or spec seed overrides; a failed validation leaves the session RNG and
    the design untouched; docs and NEWS updated; tests cover all of it.
  - Decided 2026-12-15 (owner): (a) `Design$duplicate()` keeps the stored session seed, as built; see [DECISION-v1.1.0-TODO-328a](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-328a).
  - Status 2026-12-15 (Claude, TODO-328 agent): built. `edi_unified_object_seed()` stores the session draw in the
    design's new private `unified_session_seed` (declared on `Design`; an object whose design cannot hold it keeps the
    per-object `unified_seed` fallback). The verbs install the resolved seed as the object's seed for the call, so it
    reaches `effective_draw_seed()` and the permutation-cache key: there is one path, and two objects on one unseeded
    design get the same key. `edi_unified_validate_cached()` keys on the design's stored seed and its rollback clears a
    design seed the failed call drew (and restores the session RNG). `run_all_inference_with_task_seed()` hides and
    restores the design's stored seed per task, so suite per-task seeding is unchanged. `Design$duplicate()` keeps the
    stored seed (pending decision above). Docs: `set_seed()`, the shared `seed` argument of the `edi_*()` specs
    (`edi_wald` Rd), `Design$duplicate()`, the simulation framework's `inference_procedures`, the reproducibility
    vignette (new "One seed per design" section), NEWS, plan §5 `seed` row. Tests:
    `R/dev_tests/testthat_bulk/test-seed-auto-one-session-seed-per-design.R`.

<a id="todo-329"></a>

- [x] TODO-329 (added 2026-12-15, Claude, owner request; found comparing calibration campaigns 2026-11-15-e36c7710 and
  2026-12-14-b0c41456): **The exhaustive Greedy swap search got 1.8-2.3x slower per draw with the near-tie rule.**
  - Cause: commit 07b4e391 (2026-12-03, v1.0.7-TODO-26) rewrote `exhaustive_best_improvement_search()` in
    `R/EDI/src/greedy_pairwise_swap_engine.h` around `best_improving_swap()`. The draws changed on purpose; the
    slowdown did not. Two things cost time:
    - a second full O(n_T x n_C) scan in every round whose runner-up is within the tie window (4.5 of 13.2 rounds
      per draw at n = 1000 with continuous X, because `objective_tie_margin()` is absolute below |delta| = 1 and
      the Mahalanobis deltas are about 1e-5 there);
    - a slower inner loop: `treated[ti]`, `treated.size()` and `control.size()` reloaded on every pair, and the
      runner-up test `delta < improvement_limit && delta < runner_up` puts the about-50% branch first, so it
      mispredicts. At n = 200 there are no rescans and the search was still 1.4-1.9x slower.
  - Measured 2026-12-15 (sourceCpp builds of the e36c7710 and HEAD kernels, same inputs and seeds, back to back,
    loaded machine, 2 cores): Greedy `mahal_dist`, n = 1000, n_T = 500, continuous X (the calibration cell): HEAD/old
    2.05; n = 200: 1.87. Across 16 configurations (n 200/1000, continuous/discrete X, both objectives, n_T = n/2 and
    0.3n) HEAD/old ran 1.04-3.3, plus one outlier not explained: n = 200, continuous, `mahal_dist`, n_T = 60, where
    the e36c7710 kernel took 2.5 ms per draw against 21 ms at n_T = 100 (HEAD/old 15, fix/old 7).
  - Fix (applied to the source 2026-12-15, needs the owner's build): `best_improving_swap_one_scan()` for the
    unpruned search keeps, during its one scan, every pair at or below the tie cutoff at visit time. The cutoff only
    falls as the minimum falls, so the kept pairs include the whole final window; the lowest subject pair among them
    is the pair the second scan chose. The scan hoists `treated[ti]` and the sizes, and the runner-up test checks
    `delta < runner_up` first. The pruned search (`DesignFixedGreedyDOptimal`, `optimal_design_search.cpp`) is
    unchanged: its second scan prunes at the final cutoff, and making it one-scan needs its own identity check.
  - Result: fix/HEAD 0.30-0.99 (calibration cell 0.45, about 2.2x faster). Against e36c7710, continuous X at
    n_T = n/2 is back to 0.80-1.01; n_T = 0.3n or discrete X at n = 1000 stays up to 1.1-1.5x slower: windows holding
    many exact ties still cost, and the old search did no tie handling. Draws identical to HEAD in all 16
    configurations (`identical()` on the full `w` matrices) and in 8 seed-pinned `DesignFixedGreedy` cases with tied
    covariates (about half their rounds have a near tie).
  - Test: `R/dev_tests/testthat_bulk/test-greedy-exhaustive-search-near-tie-draws-are-pinned.R` (digests from
    the two-scan build; passes on it, and must still pass after the rebuild).
  - Rand task at n = 1000 (Rprof, HEAD build, `InferenceContinOLS` `~1`, 40 draws): the Greedy kernel is 83% of the
    sampled time, one-off byte compilation under `load_all()` 15%, and the score statistic, sequential-MC logic and
    unified-API wrappers together about 2%. The kernel is the whole per-draw story.
  - Done 2026-12-15 (coordinator): the owner's rebuild (installed EDI.so 18:29, after the header edit at 17:39) includes
    the one-scan search. On it, `test-greedy-exhaustive-search-near-tie-draws-are-pinned.R` passes 8/8 and
    `test-cross-platform-reproducibility-digests.R` passes 155/155 (run with `package = "EDI"`; it calls internal helpers).
    Timed again: 100 `DesignFixedGreedy` redraws at n = 1000 (calibration seed 1) take 35.4 s, 354 ms per draw, at load
    average ~19, against ~1.7 s per draw measured on the pre-fix build earlier the same day at higher load; the clean
    old/new ratio is the agent's back-to-back kernel comparison above (fixed / HEAD 0.45 on this cell).
  - Done when: the owner's build includes the header change, that test and
    `test-cross-platform-reproducibility-digests.R` pass on it, and a Greedy n = 1000 rand task is timed again.
- [x] TODO-330 (added 2026-12-15, Claude, owner request; from `metadata/audits/constructor_cost_audit.md`
  findings 1, 4 and 5): **Every Inference `$new()` re-runs the design's covariate pipeline, rebuilds its model matrix
  and reruns the perfect-predictor check, though the design has not changed.**
  - Cost (audit, CPU time, state 2, mean 11.5 ms per `$new()`): the covariate re-pass
    (`inference_all_abstract.R:182` → `covariate_impute_if_necessary_and_then_create_model_matrix()`,
    `design_abstract.R:1202`) about 4 ms; the per-object model matrix (`inference_all_abstract.R:215`,
    `create_model_matrix_from_features()`) about 1.7 ms; the perfect-predictor check (`:251`) about 0.6 ms.
  - Fix: a data-version counter on the design, bumped by every subject, response and covariate mutation; the
    covariate pipeline returns early when it already ran at the current version; the reduced model matrix and the
    perfect-predictor result are cached on the design, keyed by (data version, deparsed formula, column filter).
  - Done when: results are identical (existing goldens and cross-platform digests pass), a test shows a mutation of
    the design (new subject, `add_one_subject_response`, covariate change, bootstrap rebuild) invalidates the cache,
    and `$new()` CPU time is remeasured on the audit's classes.
  - Status 2026-12-15 (Claude, TODO-330 agent): done. The design keeps `data_version` (bumped by adding subjects,
    responses, overwriting assignments, `transform_y()`, `resample_assignment()`) and a snapshot of the pipeline's
    inputs and outputs (`Xraw`, `Ximp`, `X`, `t`, the missing-data / formula / cluster / seed / imputation settings and
    state), compared with `identical()` (immediate on the same object), so direct private-field writes by bootstrap
    workers, the simulation framework and snapshot restores also invalidate it (`edi_covariate_pipeline_key()`,
    `design_abstract.R`). An incremental sequential imputation is never treated as current (a re-run refits, as
    before), and a verbose design always re-runs. The `model_formula` matrices (`helper_model_matrix.R`,
    keyed also by the formula's text and its resolved functions, the asserts flag and the `contrasts` / `na.action`
    options; not cached when a formula variable is not a covariate) and the perfect-predictor results (keyed by X,
    y, w, dead, y_L, y_R, censoring and response type) are cached on the design.
    - Identical results: 420 class x design x formula cells (plus missing covariates on fixed and sequential designs,
      incremental and full imputation, and a leakage covariate) give identical matrices, imputations, dropped
      covariates and estimates with the caches on and off. `test-cross-platform-reproducibility-digests.R` passes
      (155). 152 bulk files (goldens, seeded-reproducibility, imputation, model-matrix, perfect-predictor, design)
      and 60 package-test files: 4 failures + 3 errors (4 bulk files, KK GLMM/CLMM goldens) and 7 failures (4
      package files), each the same with the caches off (concurrent edits elsewhere in the tree, not this change).
    - New test `R/dev_tests/testthat_bulk/test-design-construction-caches-invalidate-on-design-mutation.R`
      (46 expectations): new subject, response, assignment overwrite, covariate change, bootstrap rebuild,
      `duplicate()`, incremental imputation; each against the uncached result.
    - Remeasured (`audits/constructor_cost_audit.md`, "Remeasure after v1.1.0-TODO-330";
      `audits/constructor_cost_audit_todo330_remeasure.csv`): median `$new()` 9.0 -> 5.0 ms CPU over the 404 cells.
  - Decided 2026-12-16 (owner): (a) accept that an in-place `:=` on `get_X_imp()`'s table persists; see
    [DECISION-v1.1.0-TODO-330](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-330).
- [x] TODO-331 (added 2026-12-15, Claude, owner request; from `metadata/audits/constructor_cost_audit.md`
  finding 2): **R6 sets up about 340 private methods per Inference object (median 341, max 448), about 26% of
  `$new()`.**
  - Fix options, in rising order of risk: move rarely used component method sets (bootstrap, jackknife, subsampling,
    randomization CI, BRT, likelihood-test machinery) to lazy components (`install_lazy_inference_component()`);
    turn methods that only read `self`/`private` into namespace functions called as `fn(self, private, ...)`;
    `portable = FALSE` (not recommended without a separate review: it changes scoping for user subclasses).
  - Halving the method count saves about 1.5-2 ms per object (audit's synthetic scaling).
  - Watch out: the component system, clone semantics and `super` resolution of lazily installed methods (see the
    2026-10-22 R6 lazy-install learning).
  - Done when: a plan for the method sets to move is written, the moved sets pass their tests, results are
    identical, and `$new()` CPU time and the per-class private-method count are remeasured.
  - Status 2026-12-15 (Claude, measurement only, no package code changed): option (a) as worded cannot reach the
    target. A lazy component still puts one stub closure per method into `private` (`lazy_component_entries()`), and
    R6 rebinds and locks a stub exactly like a real method; 54 of the 80 component specs are already lazy, and stubs
    are already 190-224 of the ~350-450 private methods per class (InferenceContinOLS: 353 at the leaf, 190 stubs).
    Synthetic R6 timings (CPU, 2 cores): `new()` cost depends on binding count, not body size (340 methods 1.13 ms,
    same with 200-line bodies 1.06 ms; 170 methods 0.46 ms; 340 NULL private fields 0.13 ms). R6-only `new()` of five
    real class shapes is 3.3-5.6 ms; turning every stub into a NULL field (upper bound, not implementable as is) gives
    2.7-3.8 ms. Only methods no code outside their component names could lose their stub safely: 218 of the 887 lazy
    private methods by a token scan of the package, 41 if tests are counted, about 0.3 ms per object. The levers that
    would remove the stub cost (namespace functions, one dispatcher per component) change call sites and clone or
    override semantics. Proposal sent to the coordinator; nothing implemented. Scripts: `$TMPDIR/t331/`.
  - Closed 2026-12-16 (owner): measured; lazy loading does not lower the per-object R6 cost, so the done-when as
    worded cannot be met. No package code changed. The remaining lever (pure, never-overridden, no-`super` helpers
    to namespace functions, about 1 ms per object at most) was not taken up.
- [x] TODO-332 (added 2026-12-16, Claude, owner request; from `metadata/audits/constructor_cost_audit.md`
  finding 6): **Registry and policy lookups are recomputed on every Inference `$new()`, about 0.3-0.4 ms.**
  - Where: `edi_cold_start_dispatch_policy()` (`globals.R` ~1400) loops `grepl()` over the override patterns per
    construction; `get_inference_class_metadata()` / `get_design_class_metadata()`
    (`inference_class_registry.R` ~3763, `design_class_registry.R` ~412) re-resolve `getNamespaceExports("EDI")`
    while a record's `exported` is `NA`.
  - Fix: resolve `exported` once and store it back; memoize the per-class policy and per-(class, design class) gate
    answers in an environment cleared by `clear_inference_effective_metadata_cache()` (and by anything that changes
    the registries or the override options).
  - Done when: identical behaviour (registry, gate and dispatch tests pass), a test shows a policy/option change
    clears the memo, and `$new()` CPU time is remeasured.
  - Done 2026-12-16 (Claude):
    - `exported = NA` is resolved once and stored back in the record (`edi_registry_resolve_exported()`,
      `design_class_registry.R`), in both `get_*_class_metadata()` and both `*_registry_as_list()`. It is stored
      only when `getNamespaceExports("EDI")` is non-empty, so a read during sourcing, `.onLoad()` or `load_all()`
      does not freeze the answer at FALSE. Explicitly registered values are never overwritten.
    - `edi_cold_start_dispatch_policy()` memoizes its answer per class name, keyed on the config it was computed
      from (`identical()`, so the setter, a reset, the tuner's temporary swap and direct assignments to
      `edi_env$cold_start_dispatch_policy_config` all start a new memo). `clear_inference_effective_metadata_cache()`
      drops it. The policy reads no `options()`.
    - `get_design_class_excluded_inference_capabilities()` is memoized per design class vector (constant table);
      cleared by `clear_inference_effective_metadata_cache()`.
    - The per-object `tryCatch()` registry reads (`edi_assert_inference_design_registry_compatible()`,
      `Design$randomization_family()`, `supports_resampling_by_registry_abstract_check()`) became `exists()` checks
      (`design_class_metadata_field()`). The gate itself is not memoized: it reads the design instance's response
      type and KK capability, and with the lookups cheap it costs about 10 us.
    - Measured (CPU time, A/B in one process, old and new functions swapped in alternately, 6 rounds, 8 classes x
      n = 50/1000, `~ .`): `$new()` median 5.8 -> 4.5 ms, paired saving median 1.1 ms (IQR 0.6-1.6), larger than
      the audit's 0.3-0.4 ms because `getNamespaceExports()` ran several times per object. Pieces: policy 130 -> 2.5
      us, `get_inference_class_metadata()` 42 -> 3 us, `get_design_class_metadata()` 36 -> 3 us.
    - Test: `R/dev_tests/testthat_bulk/test-registry-and-cold-start-policy-memoization.R` (memo equals the
      uncached rule for every class; setter, reset and direct assignment are seen at once by new objects; the
      clear drops both memos; NA is stored back only when exports are known; a user class registered mid-session
      is gated straight away and gets its own policy answer). 33 registry, gate, dispatch and tuning test files
      pass; the 4 failures in `test-inference-class-registry.R` (method-owner baseline, v1.1.0-TODO-314) and
      `test-inference-required-packages-registry.R` (`interval` not in Suggests; guard scan) fail the same with
      this change swapped out.
- [x] TODO-333 (added 2026-12-16, Claude, owner request; from `metadata/audits/constructor_cost_audit.md`
  finding 7): **The KK g-computation classes install lazy components during `initialize()`, 11-14% of their
  `$new()` (about 1.4 ms).**
  - Seen on `InferenceIncidKKGCompRiskDiff` / `RiskRatio` (`install_lazy_inference_component()` called from
    `initialize()`), and at 4-6% on `InferenceIncidLogRegr`, `InferenceOrdinalPropOddsRegr`,
    `InferenceContinKKRobustRegrOneLik` and `InferenceIncidKKCondLogitOneLik`.
  - Fix: find which constructor step calls a lazy stub (a component method or field read at construction) and defer
    it to first use, or make that component eager if it is always needed.
  - Done when: those classes no longer install components at construction (or the reason is documented), results
    are identical, and their `$new()` CPU time is remeasured.
  - Status 2026-12-16 (Claude): done for the six named classes. Cause: in all six, `initialize` itself is
    provided by a lazy component, so the class's constructor was that component's stub, and the stub installed the
    whole component (every method onto the new object, plus the verb and weighted-refit wrappers). This is true of 40
    classes. On the two KK g-computation classes there was a second trigger: the constructor's
    `init_kk_passthrough()` calls `private$compute_basic_match_data()`, and `IncidenceKKGComputation` carried a lazy
    copy of it, identical to the eager one `KKPassThrough` provides.
    - Fix (`R/EDI/R/contracts_mixins.R`): the `initialize` stub now runs only the component's real
      `initialize()` (new `lazy_component_initialize_method()`, cached per class and component). It is closed over the
      same environment the full install uses, so `self`, `private` and `super` are unchanged, and the component's
      owned-state slots are filled first, as before (some hold functions that code calls directly). The rest of the
      component installs on the first call to any other stub. Clone, duplicate and worker paths are unchanged,
      because the full install is unchanged. One knock-on change in `install_lazy_inference_component()`: the
      unified-verb and weighted-refit wrappers now go only on a method that install puts in place. A method replaced
      on the object before first use (a test's stand-in) is kept and not wrapped, as it was when the install ran at
      construction.
      `compute_basic_match_data` was dropped from `IncidenceKKGComputation` (source in
      `inference_incidence_KK_gcomp_abstract.R` and the spec), so the eager `KKPassThrough` method is used.
    - Results identical (`identical()`) to before for estimate, Wald p and CI, bootstrap CI, clone and duplicate
      estimates on the six classes plus `InferenceSurvivalWeibullRegr` and `InferenceIncidGCompRiskDiff`.
    - `$new()` CPU (median, n = 50 and 1000, `~ 1` and `~ .`, interleaved A/B, before = the same object with the
      component installed): KK g-comp RD/RR 4.4-5.4 ms → 2.8-3.9 ms (-28 to -40%, about 1.5 ms); IncidLogRegr -10 to
      -18%; OrdinalPropOddsRegr -8 to -18%; ContinKKRobustRegrOneLik -14 to -21%; IncidKKCondLogitOneLik -5 to -17%
      (one cell within noise). For an object that is then fitted, the install cost moves to the first
      `compute_estimate()`, so new + fit together cost the same as before. The saving is for objects that are built
      but not fitted, and for the construction share of a call.
    - Test: `R/dev_tests/testthat_bulk/test-lazy-component-initialize-defers-install.R`. One white-box test
      (`test-rand-bootstrap-and-kk-gcomp-fallback-branches-reference.R`) captured a private method of a fresh object
      to wrap it, and now got the stub, so it installs the component first.
    - Open (not in this TODO): 11 other KK classes still install at construction by the same second route (the
      constructor calls a component's lazy `compute_basic_match_data` or, for the KK GLMM classes,
      `init_kk_glmm_shared`): ContinKKGLMM, CountKKGLMM, OrdinalKKGLMM, Contin/PropKKQuantileRegrOneLik,
      CountKKCondPoissonOneLik, CountKKHurdlePoissonOneLik, SurvivalKKLWACoxPHOneLik, SurvivalKKRankRegrOneLik,
      SurvivalKKStratCoxPHOneLik, SurvivalKKWeibullMarginal. LWA Cox, rank regression and Weibull marginal carry the
      same duplicate `compute_basic_match_data` the KK g-computation component had; the others have their own.
- [ ] TODO-334 (added 2026-12-16, Claude, owner request; from `metadata/audits/constructor_cost_audit.md`):
  **`InferenceCountPoissonKKGEE`'s Wald p-value costs about 24 s per call at n = 1000 with `~ .` (3 s with `~ 1`),
  because its standard error comes from a jackknife.** Probably the largest single per-call cost left in the
  calibration campaigns.
  - Questions: why the Wald SE is a jackknife rather than the GEE sandwich (unavailable for this model, a fallback,
    or a deliberate choice); whether an analytic sandwich in C++ is correct here; otherwise whether the calibration
    harness should budget the cell as a jackknife (tier, replicate count, shard sizing) or skip it.
  - Done when: the cause is explained, and either the SE is computed without the jackknife (results change: NEWS,
    calibration rows) or the harness budgets it, with the per-call time remeasured.
  - Status 2026-12-16 (Claude, v1.1.0-TODO-334 agent): cause explained; nothing changed in the package.
    - Only the count KK GEE class routes its Wald test and CI to the delete-one jackknife-Wald
      (`use_kk_gee_jackknife_wald_calibration()`, added in a5f3964f, 2026-07-10, with no recorded reason). The kernel's
      CR0 sandwich is computed and then ignored. CR0 is too liberal at n = 50 (size 0.062-0.070 against 0.048-0.054
      for the jackknife).
    - Rprof at n = 1000 `~ .`: 82% of the call is the hardened fallback design list
      (`gee_predictors_df_candidates()`), built eagerly on every one of the 500 refits; the C++ fits are about 4%.
    - Building that list only when the full-design fit fails gives identical p-values (prototype, 8 cells) and cuts
      the call from 12-15 s to 2.3-3.4 s. The same eager list is built in every KK GEE redraw.
    - A one-step CR3-type sandwich (prototype) matches the jackknife SE to within 1-2% at `~ .` and is 2-6% smaller at
      `~ 1` (n = 50 size 0.068 with a normal reference, 0.052 with t(G-1)).
    - Harness: the class is not on the planner's slow list; shards are sized by measured cost, so the cost is
      core-hours only (about 7.5 per matched design at n = 1000).
  - Owner decision pending: [DECISION-v1.1.0-TODO-334](PENDING_DECISIONS.md#DECISION-v1.1.0-TODO-334) (keep the
    jackknife-Wald with the results-identical speed fix, switch to a C++ CR3-type sandwich (normal or t(G-1)), or
    CR0; and whether the harness budget changes).
- [ ] TODO-335 (added 2026-12-16, Claude, owner request): **One source of truth for numerical fit failures,
  applied by every inference class that optimizes.** The taxonomy exists (`EDI_SOLVER_DIAGNOSTIC_CODES` in
  `R/EDI/R/inference_solver_diagnostics.R`, applied by `edi_classify_fit()` -> `edi_classify_fit_core_cpp()` in
  `src/_helper_functions.cpp`, and `edi_classify_optim_result()`), but only 9 R files call it. About 54 of the 143
  `inference_*.R` files fit a native kernel and never classify the fit; they test convergence themselves and set
  their own NA reason strings (`robust_regression_fit_unavailable`, `jackknife_full_data_separation`,
  `ordinal_cumulative_separation`, `modified_poisson_separation`, `ppor_standard_error_unavailable`, `kkt_at_boundary`,
  `wald_mle_on_parameter_space_boundary`, ...). The same failure reaches the user under different names by class, and
  some outcomes (certified boundary optima, limit models, nuisance-block separation) have no code at all.
  - Severity means what the user should do: `failure` (estimate NA, with the reason), `warning` (estimate valid,
    read the note), `ok`.
  - Existing categories (kept; reason codes in brackets): `fit_unavailable` [`fit_unavailable`]; `not_converged`
    [`not_converged`, `gradient_norm_nonfinite`]; `iteration_cap` [`iteration_cap_reached`]; `nonfinite_estimate`
    [`coefficients_nonfinite`]; `separation` [`extreme_treatment_coefficient`, `loading_boundary_treatment_only`];
    `information_unavailable` [`information_unavailable`]; `near_singular_information`
    [`information_not_positive_definite`, `information_ill_conditioned`]; `standard_error_unavailable`
    [`treatment_variance_unavailable`]; `simplex_degenerate`; `optimizer_error`; `optimizer_warning`;
    `variance_boundary` (set in C++ only, not in the table: fold into `boundary_optimum` below).
  - New categories and reason codes to add (proposed names; severity after the arrow):
    - `boundary_optimum` -> warning: a certified optimum with a constraint active (KKT on the free block).
      `variance_component_at_zero` (sigma^2 = 0, DECISION-v1.1.0-TODO-321d / 324c); `parameter_at_bound_kkt`
      (any other active bound: log-binomial / binomial-identity fitted probability at 1, a mixing or inflation
      probability at 0 or 1); replaces `kkt_at_boundary`, `wald_mle_on_parameter_space_boundary` and
      `variance_boundary`.
    - `limit_model` -> warning: the fit is the limit of a simpler model, which is the estimate.
      `negbin_poisson_limit` (theta -> infinity, `accept_negbin_poisson_boundary_convergence()`, NegBin / hurdle NB /
      ZINB); `zero_inflation_vanishes` (ZIP / ZINB inflation probability -> 0); `zinb_zip_limit` (ZINB -> ZIP,
      DECISION-v1.1.0-TODO-321f).
    - `unbounded_likelihood` -> failure: the likelihood keeps rising along a direction, so no finite MLE.
      `variance_component_unbounded` (sigma -> infinity flat region, DECISION-v1.1.0-TODO-325d);
      `likelihood_unbounded` (any other).
    - `nuisance_separation` -> warning: separation in a non-treatment block; the treatment estimate is valid, the
      affected standard errors are NA. `nuisance_block_separation` (ZINB zero part on a ridge,
      DECISION-v1.1.0-TODO-326b; ordinal cumulative / modified-Poisson separation in nuisance coefficients); replaces
      `ordinal_cumulative_separation` and `modified_poisson_separation` where the treatment is unaffected.
    - `rank_deficient` -> warning when only covariates are aliased and dropped [`design_rank_deficient`], failure
      when the treatment is aliased [`treatment_aliased`].
    - `data_degenerate` -> failure, checked before fitting (a property of the data, not of the optimizer):
      `response_constant`, `arm_empty`, `no_events_in_arm` (survival / incidence), `insufficient_observations`
      (fewer rows or clusters than parameters).
    - `rounding_plateau` -> warning: accepted on the 1e-4 rounding plateau rather than at `convergence_tol`
      (`decrement_plateau = TRUE` today, a field with no category). [`decrement_plateau`]
    - `not_converged` gains `boundary_not_certified` (a fit stopped at a clamp whose KKT check failed), so it is no
      longer a bare `not_converged`.
  - Work:
    1. Inventory (read-only): every optimizing class (R6 class, kernel, file), what it checks after the fit, every NA
       reason string it can emit, and where each maps in the list above. Strings that fit no code come back to the
       owner as new codes, not silently folded in.
    2. Add the new codes to `EDI_SOLVER_DIAGNOSTIC_CODES` and to `edi_classify_fit_core_cpp()` (the C++ core is
       shared with the Python package: expose the same codes there). The kernels report boundary / limit / plateau
       outcomes in their fit lists so the classifier can tell them apart.
    3. Route every optimizing class's main fit through `edi_classify_fit()` (or `edi_classify_optim_result()`), and
       use the same codes for the NA reasons of resampling refits (randomization, bootstrap, jackknife, CI searches).
       Class-local guards (e.g. `InferenceAbstractKKCondLogitGLMM`) go through the classifier.
    4. A drift test: every NA reason / diagnostic category the package can emit is a code in the table (grep of the
       R sources plus a runtime check on the reason fields).
    5. Docs: `get_last_fit_diagnostics()` roxygen lists every category with its severity; NEWS.
  - Done when: every class that optimizes classifies through the shared classifier, every reason string it emits is in
    the table with a category and a severity, the new codes above are present (or ruled otherwise), the drift test
    passes, and the Python package reports the same codes.
  - Owner decisions to file from the inventory: the final code names and severities (Claude's proposal above), and
    whether `warning` outcomes (boundary optimum, limit model, plateau) raise an R warning or are recorded only.
  - Status 2026-12-16 (Claude, v1.1.0-TODO-335 inventory agent): step 1 (inventory) done, read-only; nothing in
    `R/EDI` changed. See [fit_failure_taxonomy_inventory.md](../audits/fit_failure_taxonomy_inventory.md).
    - Classifier coverage:
      - 75 concrete classes optimize. In 4 the main fit goes through the classifier (IncidKKCondLogitOneLik,
        OrdinalStereotypeLogitRegr, OrdinalKKCondAdjCatLogitRegr, CountHurdleNegBin); in 2 only the weighted refit does.
      - 68 are class-local, and 25 of those never read the main fit's `converged`. 1 is unchecked
        (OrdinalGCompMeanDiff).
      - `edi_classify_optim_result()` has no caller.
    - Separation: more than 20 names and 9 ceilings (5 to 1e6), mostly on all coefficients.
    - Boundary and limit signals are computed and dropped: the Weibull-frailty sigma = 0 certification is not returned;
      CLMM `clmm_variance_boundary`, Clayton `log_theta_at_upper_bound` and `decrement_plateau` are never read. Beta
      regression and ZINB compute `decrement_plateau` and do not return it. `variance_boundary_hit` covers both
      sigma -> 0 and sigma -> infinity.
    - Bugs found on the way (not fixed, part of step 3):
      - IncidLogRegr, IncidProbitRegr, IncidModifiedPoisson and IncidLogBinomial cache a specific reason, then return
        NULL; `standard_model_cache_shared()` overwrites the reason with `model_fit_unavailable`.
      - SurvivalWeibullRegr and SurvivalKKWeibullMarginal use a fit whose `fit_accepted` is FALSE.
    - Most randomization, weighted, parametric-bootstrap and null refits fail with no reason.
    - Proposed additions: `association_unbounded`, `parameters_not_identified`, `data_separated`,
      `standard_error_above_ceiling`, `fallback_model_used` (new category `fallback_model`), `root_not_bracketed`,
      a `block` attribute, and a separate procedure-code table for resampling, CI-search and likelihood-test outcomes.
  - Owner decision pending: [DECISION-v1.1.0-TODO-335](PENDING_DECISIONS.md#DECISION-v1.1.0-TODO-335) (final taxonomy:
    the TODO's codes plus the inventory's additions, a smaller set, or that set with a block attribute and a separate
    procedure-code table?).
  - Owner decision pending: [DECISION-v1.1.0-TODO-335b](PENDING_DECISIONS.md#DECISION-v1.1.0-TODO-335b) (warning-severity
    fit outcomes: raise an R warning, record only, or warn only for model-changing kinds?).

<a id="todo-336"></a>

- [ ] TODO-336 (added 2026-12-22, Claude, owner request; from v1.0.7-TODO-236): **Speed up the dependent-censoring
  multistart search and the log-binomial refits, the last slow fits in the real-data crash corpus that have no other
  TODO.** Five corpus cases exceed the 120 s per-case limit; their 25 rows in
  `R/dev_tests/ci/real_data_crash_corpus_baseline.csv` cite this TODO. A case makes one estimate plus about 98 refits
  (r = B = 49), so a fit slower than about 1.2 s cannot finish.
  - `InferenceSurvivalDepCensTransformRegr` on `pbc`, `Gbsg_df`, `LongCART::ACTG175` and `quantreg::uis`. Every fit,
    including every resample, runs up to 8 optimizations (`dep_cens_multistart_fit()` in
    `R/EDI/R/inference_survival_dep_cens_transform.R`) because the likelihood can be bimodal in rho
    (v1.0.5-TODO-188). On `pbc` (n = 312, 20 model columns, 43 parameters) one estimate takes 13.5 s on one core, 90% of
    it in that search (profiled 2026-12-18). Only `pbc` was profiled. Ten resamples still exceed 120 s in all four.
  - `InferenceIncidLogBinomial` on `ResumeNames` (n = 4,870): about 4.4 s per fit, so about 220 s each for the
    randomization and bootstrap loops.
  - Ideas, none tried: run the screening starts without the Fisher information and compute it once for the winner; stop
    the search early when starts agree; use fewer starts on resamples, warm-started from the full-data fit.
  - Watch out: fewer starts can land a resample in the wrong mode, which changes p-values and intervals. Any change to
    the set of starts needs a check of the fitted modes against the full search, then a calibration check. Start from the
    boundary handling of v1.0.7-TODO-280, which edits the same fit, and re-profile first.
  - Done when: the five cases finish within 120 s, resampled fits reach the same optimum as the full search (or the
    differences are measured and accepted by the owner), calibration is unchanged, and the baseline rows are refreshed.

<a id="todo-337"></a>

- [ ] TODO-337 (added 2026-12-22, Claude, owner request; found by calibration campaign `2026-12-16-07f89a8a`, wave 23, results commit `cd363acd`): **`InferenceCountZeroInflatedPoisson`:
  the gradient test is badly anti-conservative because it alone still uses the model-based variance.**
  - Real data `hnp_cbb` (n = 192, Bernoulli redraws, no effect), confirmed on 5,000 replicates: size 0.849 (`~.`) and
    0.851 (`~1`), coverage 0.151 and 0.149. In the 500 screening replicates the score and LR tests, robust by default,
    have size 0.044-0.048 and `rand_score` 0.050. Mean CI-implied SE: gradient 0.023, against 0.25 for score / LR.
  - Simulated `~1`: mean gradient size over 33 design cells is 0.148 / 0.137 / 0.137 at n = 50 / 200 / 1000 (LR
    0.039-0.041). Most of these cells pass only through accepted rows citing v1.1.0-TODO-216, which is closed. The one
    simulated failure is FixedOptimalBlocks@0.2, n = 50: size 0.150, coverage 0.850 on 5,000 replicates; it has no row.
  - Cause: overdispersion, as in v1.1.0-TODO-216 and v1.1.0-TODO-174. `EDI_LIKELIHOOD_TEST_VARIANCE_PROPERTIES`
    (`inference_class_registry.R`) resolves `variance = "auto"` to `"robust"` for ZIP score and LR but leaves the
    gradient on `"model"`. The Kent-scaled robust gradient already exists for this class
    (`edi_asymp(test = "gradient", variance = "robust")`), and hurdle Poisson uses it by default: size 0.054 on the
    same data.
  - Fix (candidate): make the robust gradient ZIP's default, as for hurdle Poisson. Calibrate it first at n = 50, 200
    and 1000 and on `hnp_cbb`. This touches [DECISION-v1.1.0-TODO-294ao](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-294ao)
    (ruled 2026-12-23). The general robust gradient for the other classes stays with v1.2.0-TODO-272.
  - `~.` at n = 50 (mean size 0.116, no overdispersion) is the separate small-sample case.
  - Done when: the `hnp_cbb` and `~1` gradient cells pass at their levels, and the ZIP gradient rows citing
    v1.1.0-TODO-216 in `R/dev_tests/calibration/calibration_study_accepted.csv` are pruned; or the owner keeps the
    model-based default and the rows cite this TODO.
  - **Status 2026-12-23 (Claude): implemented, uncommitted.** `variance = "auto"` now resolves to `"robust"` for ZIP's
    gradient test (`EDI_LIKELIHOOD_TEST_VARIANCE_PROPERTIES`); roxygen, Rd and NEWS updated; test in
    `test-robust-likelihood-tests-tier3-score-and-lr.R`. This is option (d) of
    [DECISION-v1.1.0-TODO-294ao](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-294ao).
  - Decided 2026-12-23 (owner): robust gradient by default for ZIP too; see [DECISION-v1.1.0-TODO-294ao](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-294ao).
  - Calibration (fresh replicates 16001 on, model-based and robust on the same data):

    | Data | Replicates per cell | Model-based size | Robust size |
    |---|---|---|---|
    | `hnp_cbb`, `~1` / `~.` | 1,368 / 1,188 | 0.861 / 0.879 | 0.055 / 0.047 (interval coverage 0.96, first 150 or so) |
    | Simulated `~1`, n = 50 (3 designs) | 220-753 | 0.127-0.193 | 0.040-0.093 |
    | Simulated `~1`, n = 200 (3 designs) and 1000 (2) | 493-690 | 0.132-0.166 | 0.045-0.069 |
    | Simulated `~.`, n = 50 (3 designs) | 684-1,174 | 0.109-0.135 | 0.047-0.053 |
    | Simulated `~.`, n = 200 (3 designs) and 1000 (2) | 576-1,500 | 0.045-0.061 | 0.038-0.061 |

    Designs: FixedBernoulli at prob_T 0.5 and 0.2, and FixedOptimalBlocks@0.2 (n = 50 and 200). The highest robust value,
    0.093, is `~1`, n = 50, FixedBernoulli@0.2 (level 0.10). The `~.` small-sample excess at n = 50 goes away too.
  - Left: pruning the 307 ZIP gradient rows citing v1.1.0-TODO-216 once a campaign pinned
    after this change passes. The current campaign still runs the old default, so it needs them.

<a id="todo-338"></a>

- [ ] TODO-338 (added 2026-12-22, Claude, owner request; found by calibration campaign `2026-12-16-07f89a8a`, wave 23, results commit `cd363acd`): **`InferenceCountZeroInflatedNegBin`:
  likelihood-ratio, gradient, score and Wald intervals under-cover at n = 50.**
  - 26 failing null cells, all n = 50: 21 LR `~.`, 3 gradient `~.`, 1 score `~1` (SeqOneByOneiBCRD), 1 Wald `~1`
    (SeqOneByOneBernoulli@0.2). Confirmed LR coverage is 0.839-0.861 against 0.90 (about 4,900 replicates each). There
    are also failures at the power effects (coverage 0.849-0.864 where confirmed; others are pending).
  - Follows v1.1.0-TODO-217 (closed; [ruled inherent](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-217)): 15 parameters
    for 50 subjects, 68% of fits degenerate. Most of these cells already have an accepted size row but no coverage row,
    so the gate still fails them. An accepted row needs an open TODO to cite, which is this one.
  - Not explained by that ruling: the two `~1` cells, which have far fewer parameters (score size 0.133, Wald size
    0.129, confirmed).
  - Investigate first: the degenerate share in the two `~1` cells; whether the robust score / LR of v1.1.0-TODO-294
    (plan `hc_sandwich_standard_errors_all_classes.md` TODO-25; available per call, not yet the default) help at n = 50; whether the ZINB multistart of v1.1.0-TODO-326 changes
    the LR.
  - Fix (candidates): pass the small-n gate and make robust score / LR the default; a bootstrap-calibrated LR at small
    n; or accept and document.
  - Done when: the cells pass, or the owner confirms the ruling covers them and the missing rows are added citing this
    TODO.
  - Repro: `Rscript R/dev_tests/calibration/run_calibration_study.R --response-type count --design DesignFixedBernoulli --n 50 --effect null --only InferenceCountZeroInflatedNegBin --reps 1:200 --out-dir "$TMPDIR/cal_repro"`.
  - **Status 2026-12-23 (Claude): cause found for all cells, including the two `~1` ones: degenerate fits.** Fresh
    replicates 16001 on, model-based and robust tests on the same data, installed EDI. "Fallback" is the share of
    replicates whose robust and model-based score p-values are identical, taken as the robust test falling back:

    | Cell | Replicates | Score model / robust | LR model / robust | Gradient | Wald | Fallback |
    |---|---|---|---|---|---|---|
    | iBCRD (sequential), n = 50, `~1` | 1,607 | 0.154 / 0.108 | 0.088 / 0.051 | 0.062 | 0.097 | 0.33 |
    | Bernoulli@0.2 (sequential), n = 50, `~1` | 2,373 | 0.143 / 0.097 | 0.084 / 0.061 | 0.069 | 0.138 | 0.41 |
    | FixedBernoulli, n = 50, `~.` | 2,000 | 0.180 / 0.125 | 0.152 / 0.117 | 0.125 | 0.142 | 0.53 |
    | FixedBernoulli, n = 200, `~.` | 1,970 | 0.083 / 0.058 | 0.069 / 0.047 | 0.063 | 0.058 | 0.11 |
    | FixedBernoulli, n = 200, `~1` | 2,000 | 0.084 / 0.082 | 0.069 / 0.064 | 0.064 | 0.067 | 0.25 |

    At n = 50 the robust LR has size 0.002-0.047 where it can be computed, and 0.129-0.179 on the fallback fits.
  - The robust tests are not ready to be the default. Under the plan TODO-25 gate (95% lower bound at most 0.10 at n = 50,
    0.0625 at n = 200) the LR misses at n = 50 `~.` (0.105), and the score misses there (0.113) and at n = 200 `~1` (0.072).
    Improving them means giving the degenerate fits a robust p-value
    ([DECISION-v1.1.0-TODO-294af](PENDING_DECISIONS.md#DECISION-v1.1.0-TODO-294af)).
  - Not checked: whether the multistart of v1.1.0-TODO-326 changes the LR.
  - Decided 2026-12-23 (owner): do not accept the cells until DECISION-v1.1.0-TODO-294af is settled; see [DECISION-v1.1.0-TODO-338](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-338).
    Blocked on [DECISION-v1.1.0-TODO-294af](PENDING_DECISIONS.md#DECISION-v1.1.0-TODO-294af).

<a id="todo-339"></a>

- [ ] TODO-339 (added 2026-12-22, Claude, owner request; found by calibration campaign `2026-12-16-07f89a8a`, wave 23, results commit `cd363acd`): **`InferenceCountHurdleNegBin` `~.`:
  the gradient test is oversized, and only about half of the replicates give a p-value.**
  - 10 failing null cells: 8 at n = 200 (screening size 0.110-0.125, level 0.0625) and 2 at n = 1000 (0.093-0.096, level
    0.05). As of wave 24, 9 are confirmed (0.077-0.104 on about 2,500 finite replicates) and
    FixedMatchingGreedyPairSwitching (n = 1000, 0.071) was cleared.
  - Every `~.` cell is affected, not only the failing ones. Campaign means over 33 design cells:

    | n | Gradient size, `2026-11-15-e36c7710` | Gradient size, `2026-12-16-07f89a8a` | Replicates with a p-value, old -> new |
    |---|---|---|---|
    | 50 | 0.048 | 0.124 | 1.00 -> 0.54 |
    | 200 | 0.049 | 0.098 | 1.00 -> 0.51 |
    | 1000 | 0.049 | 0.077 | 1.00 -> 0.52 |

  - `~1` is unaffected (yield 0.98-1.00, gradient size 0.037-0.040). LR, score and Wald `~.` hold their size but lose
    the same replicates.
  - Likely cause (not verified): unconverged fits have been rejected since `239dc517` (2026-12-15,
    [DECISION-v1.1.0-TODO-321e](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-321e)), and fits at the Poisson limit did
    not certify as converged. The size would then be measured on a non-random half of the data sets. v1.0.7-TODO-280
    fixed that certification in `fast_hurdle_negbin.cpp` (`83314c05`, 2026-12-22), after this campaign's commit.
    Related: [DECISION-v1.1.0-TODO-325g](PENDING_DECISIONS.md#DECISION-v1.1.0-TODO-325g).
  - The score, LR and gradient tests of this class also became much slower: at n = 50 the score test went from 0.08 to
    7.9 s per replicate, the gradient from 0.03 to 4.2 s. Tracked in [v1.1.0-TODO-344](#todo-344).
  - First step: rerun one n = 200 cell on a build that has `83314c05`. If the yield is back near 1 and the gradient
    size near 0.05, close this. If the yield is back but the size is not, look at the gradient statistic at the Poisson
    limit.
  - Done when: `~.` yield is at least 0.95 and the gradient cells pass, in a campaign pinned after the fix.
  - Repro: `Rscript R/dev_tests/calibration/run_calibration_study.R --response-type count --design DesignFixedBlocking --n 200 --effect null --only InferenceCountHurdleNegBin --reps 1:200 --out-dir "$TMPDIR/cal_repro"`.
  - **Status 2026-12-23 (Claude): fixed by `83314c05` (v1.0.7-TODO-280); no further change needed.** `~.` rerun on a build
    that has it, fresh replicates 16001 on:

    | n (design) | Replicates | Yield, gradient | Gradient | LR | Score | Wald |
    |---|---|---|---|---|---|---|
    | 50 (FixedBernoulli) | 1,500 | 0.991 | 0.046 | 0.049 | 0.043 | 0.053 |
    | 200 (FixedBlocking) | 1,500 | 0.998 | 0.043 | 0.049 | 0.047 | 0.049 |
    | 1000 (FixedBernoulli) | 625 | 1.000 | 0.040 | 0.042 | 0.042 | 0.042 |

    p-values are fast again on these data (median 0.01-0.07 CPU s, largest 2.2). Intervals were not timed;
    see v1.1.0-TODO-344 for those. Left: close when a campaign pinned after `83314c05` passes.

<a id="todo-340"></a>

- [ ] TODO-340 (added 2026-12-22, Claude, owner request; found by calibration campaign `2026-12-16-07f89a8a`, wave 23, results commit `cd363acd`): **`InferenceSurvivalRestrictedMeanDiff`:
  the randomization test exceeds its size, because the default horizon is taken from the observed assignment.**
  - As of wave 24, one finding is confirmed: FixediBCRD at prob_T = 0.2, n = 50, size 0.0686 on 5,000 replicates (`~.`
    and `~1` give the same numbers). FixedGreedy (0.0592) and FixedGreedyDOptimal (0.0588) at n = 200 were cleared: over
    0.05, but not significant at the gate's strict confirmation level.
  - The excess is general. Mean size over designs (`~1`), old campaign -> this one:

    | prob_T | n = 50 | n = 200 | n = 1000 |
    |---|---|---|---|
    | 0.2 | 0.055 -> 0.068 | 0.051 -> 0.061 | 0.052 -> 0.053 |
    | 0.5 | 0.051 -> 0.059 | 0.054 -> 0.056 | 0.050 -> 0.053 |

  - Likely cause (from the code and timing, not yet tested): since `abd7e49d` (2026-11-18, v1.0.6-TODO-69) the default
    horizon is set once from the observed arms (`rmst_default_horizon()`) and held fixed in every draw. The statistic
    then depends on the observed assignment, so the observed value is not exchangeable with the redraws and the test is
    not exact. The old campaign predates that commit. A horizon chosen without the assignment (a user `tau`, or a
    pooled rule) would restore exactness.
  - Watch out: recomputing the horizon in each draw is exact, but v1.0.6-TODO-69 dropped it because the test could lose
    almost all its power (see the class roxygen).
  - Decide together with [DECISION-v1.1.0-TODO-263](PENDING_DECISIONS.md#DECISION-v1.1.0-TODO-263), which asks about the
    same default horizon because of its null bias: an assignment-free default could fix both. Documenting the bias only
    would leave this test inexact.
  - First step: rerun FixediBCRD@0.2 n = 50 three ways: the default horizon, a prespecified `tau`, and a pooled rule.
  - Done when: the randomization test holds 0.05 at every n under the default horizon, or the class documents that it is
    exact only with a prespecified `tau` and its regime in the calibration gate says so.
  - Repro: `Rscript R/dev_tests/calibration/run_calibration_study.R --response-type survival --design 'DesignFixediBCRD@prob_T=0.2' --n 50 --effect null --only InferenceSurvivalRestrictedMeanDiff --reps 1:1000 --out-dir "$TMPDIR/cal_repro"`.
  - **Status 2026-12-23 (Claude): cause confirmed; the fix waits for
    [DECISION-v1.1.0-TODO-263](PENDING_DECISIONS.md#DECISION-v1.1.0-TODO-263).** Null size of the randomization test
    (iBCRD, 499 draws, about 3,700-3,900 replicates per cell, MC SE about 0.004; a vectorized Kaplan-Meier version whose
    estimates were checked against EDI's):

    | Horizon | n = 50, prob_T 0.2 | n = 50, prob_T 0.5 | n = 200, prob_T 0.2 |
    |---|---|---|---|
    | Default (observed smaller arm maximum, fixed) | 0.071 | 0.067 | 0.057 |
    | Pooled 80th percentile of the times | 0.048 | 0.045 | 0.049 |
    | Pooled 90th percentile | 0.050 | 0.047 | 0.050 |
    | Pooled maximum (smaller arm maximum of each draw) | 0.054 | 0.052 | 0.046 |

    A pooled rule stays exact even when a draw's smaller arm maximum is below it and that draw is cut there: the
    statistic is still a function of the assignment and the pooled data only. Bias, Wald size and power are in the decision.

<a id="todo-341"></a>

- [ ] TODO-341 (added 2026-12-22, Claude, owner request; found by calibration campaign `2026-12-16-07f89a8a`, wave 23, results commit `cd363acd`): **Cox, stratified Cox and Weibull
  Wald intervals under-cover on the greedy designs.**
  - `InferenceSurvivalCoxPHRegr`, `InferenceSurvivalStratCoxPHRegr`, `InferenceSurvivalWeibullRegr`, `~.`, n = 200,
    prob_T = 0.2, FixedGreedy and FixedGreedyDOptimal. As of wave 24, five tests are confirmed at power20 on 5,000
    replicates: Weibull 0.930 / 0.931, stratified Cox 0.930 / 0.931 and Cox FixedGreedy 0.933, against 0.95. Cox
    FixedGreedyDOptimal power20 (0.933) and five of the six power50 tests (0.933-0.936) were cleared; Weibull
    FixedGreedy power50 (0.938 so far) is pending. The cleared values are about as low, so the split is mostly the
    strict confirmation level.
  - The SE is too small on these designs. Mean SE / sd(estimate) at prob_T = 0.2, `~.`:

    | n, effect | Greedy designs (2 cells) | Other designs (10 cells) |
    |---|---|---|
    | 200, null | 0.90-0.91 | 0.94-0.95 |
    | 200, power20 | 0.87 | 0.95-0.97 |
    | 1000, null | 0.94-0.96 | 0.99-1.00 |

  - prob_T = 0.5 shows a smaller gap in the same direction (n = 200: 0.90-0.94 against 0.95-0.98).
  - Caveat: the two greedy designs give identical results in most of these cells, and the three classes share data sets.
    This may be one unlucky set of replicates seen several times. The confirmation runs use fresh replicates and still
    show about 0.93, so part of the gap is real; the other designs at n = 200 are also slightly low (0.936-0.942).
  - Investigate first: whether the other designs' confirmation-size runs also give about 0.93 (then it is ordinary
    small-sample SE bias with few treated events, about 40 treated subjects); why the two designs coincide at
    prob_T = 0.2; treated event counts by design.
  - Fix (candidates): a small-sample SE correction or t reference for the three classes; or accept and document. Related:
    v1.1.0-TODO-294 (HC0-HC5 sandwich SEs) and v1.1.0-TODO-188 (Weibull score at n = 50).
  - Done when: the cells pass, or the excess is shown to be inherent and accepted rows cite this TODO.
  - Repro: `Rscript R/dev_tests/calibration/run_calibration_study.R --response-type survival --design 'DesignFixedGreedy@prob_T=0.2' --n 200 --effect power20 --only InferenceSurvivalWeibullRegr --reps 1:500 --out-dir "$TMPDIR/cal_repro"`.
  - **Status 2026-12-23 (Claude): not a greedy-design problem; ordinary small-sample SE bias.** FixedGreedy and
    FixedBernoulli on the same 1,401 fresh data sets (n = 200, prob_T 0.2, power20, `~.`):

    | Class | SE / sd, greedy | SE / sd, Bernoulli | Coverage, greedy | Coverage, Bernoulli |
    |---|---|---|---|---|
    | Cox | 0.947 | 0.940 | 0.936 | 0.931 |
    | Stratified Cox | 0.933 | 0.934 | 0.925 | 0.931 |
    | Weibull | 0.946 | 0.940 | 0.929 | 0.923 |

    MC SE is about 0.018 for the ratio and 0.007 for coverage. FixedGreedyDOptimal was not rerun. With `~1` the SE is
    about 20% too large on the greedy design, as expected when a design balances covariates the model omits.
  - Nothing already in the package clearly fixes it. Null size, FixedBernoulli@0.2, n = 200, `~.`:

    | Class (replicates) | Wald, classical | Wald, HC1 | Score model / robust | LR model / robust |
    |---|---|---|---|---|
    | Cox (2,863) | 0.059 | 0.069 | 0.062 / 0.067 | 0.062 / 0.065 |
    | Weibull (3,902) | 0.062 | 0.068 | 0.066 / 0.064 | 0.061 / 0.057 |

  - Accepted rows added for the five confirmed cells, citing this TODO. Left: the small-sample SE correction or t reference,
    which should go with the shared corrections of v1.1.0-TODO-5 and cover every design.

<a id="todo-342"></a>

- [ ] TODO-342 (added 2026-12-23, Claude, owner request; from calibration campaign `2026-12-16-07f89a8a`, wave 23):
  **`InferenceSurvivalKKRankRegrOneLik`: the randomization test refits the O(n²) rank regression at every redraw.**
  - Cost: 628 hours of fitting for 56 cell rows, about a third of all randomization time in the campaign's simulated
    cells; the 8 rows at n = 1000 took 585 of them. Seconds per replicate (r = 501):

    | n | `rand` `~1` | `rand` `~.` | Wald `~1` / `~.` |
    |---|---|---|---|
    | 50 | 0.85 | 1.78 | 0.03 / 0.02 |
    | 200 | 5.2 | 11.5 | 0.05 / 0.04 |
    | 1000 | 174 | 353 | 0.32 / 0.55 |

  - Not a regression: the class was added on 2026-12-15 (`239dc517`, v1.2.0-TODO-281), after the previous campaign.
  - Causes (verified 2026-12-23 from the source, kernel call counts and Rprof):
    - The class has no score hook (`rand_score_residuals`), so `statistic = "auto"` falls back to a full refit per
      redraw. The variance is already skipped and the starts are already good (3-4 Newton iterations).
    - The kernel, `R/EDI/src/survival_gehan_aft.h`, does avoidable all-pairs work. It evaluates each accepted point
      twice (line search ~L392, then again ~L406) and once more after convergence (~L374), visits every unordered pair
      twice, and computes `erfc` / `exp` (~L140-153) where they are saturated.
  - Step 1, same results: rewrite the kernel to visit each pair once, skip saturated terms and reuse the accepted
    evaluation. A single-threaded prototype matched the installed coefficients to 7e-16 on 6 fixtures and was 6.8x
    (`~1`) and 4.9x (`~.`) faster at n = 1000, 3.5-5x at n = 50 and 200. The 628 hours would become about 120. Wald, the
    CI and the bootstraps gain too. Keep the per-row reduction that makes results independent of the thread count.
  - Step 2, changes p-values: a Gehan score statistic from one null fit (u_i = sum_j [d_i Phi_ij - d_j Phi_ji]), then
    one matrix product for all redraws. The prototype took 0.29 s at n = 1000 `~.`, against 353 s.
  - Decided 2026-12-23 (owner): (a) add the score statistic and make it the default; see [DECISION-v1.1.0-TODO-342](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-342).
  - Optional for `~1`: the bandwidth is constant and only cross-arm pairs count, so sorting could avoid most of the n²
    work. Not prototyped.
  - Not measured: a full r = 501 run at n = 1000. The profiles used r = 9-101 on a loaded machine, so trust the ratios
    more than the seconds.
  - Related: v1.1.0-TODO-300 (score statistics; its plan left rank regression out before this class existed),
    v1.1.0-TODO-209 and v1.2.0-TODO-281 (the class; its randomization offering is an open point there).
  - **Status 2026-12-23 (agent): step 1 is written, uncommitted, and needs the owner's rebuild.** Changed:
    `R/EDI/src/survival_gehan_aft.h`; new test
    `test-gehan-aft-kernel-unordered-pair-pass-matches-ordered-pair-sums.R` (golden values, brute-force sums, threads).
    - Beyond the plan, the normal tail and density now share one vectorized `exp`. Terms at |z| > 8.5 are taken at their
      limits (error at most 9.5e-18 per pair, before the covariate difference), with a full recomputation when the
      skipped Hessian terms could matter.
    - Against the old kernel on ordinary, weighted, fixed-coefficient and tied data: coefficients within 3e-16, variances
      within 6e-15, same iteration counts but for one tied data set (below). Ill-conditioned data differ more in the
      variance (up to 7e-5 with 80% censoring at n = 50, 1.4e-4 with near-collinear covariates).
    - CPU time per fit with `-O3 -march=native`: 7.4x (`~1`) and 9.1x (`~.`) faster at n = 1000, 5-6x at n = 200, 2-3x at
      n = 50. With plain `-O2`, closer to a portable build: 7x, 4-5x and 2-3x. Results are bit-identical at 1, 2 and 4 threads.
    - Two convergence faults found and fixed the same day (`gehan_aft_certify()`): a fit started exactly at its optimum
      (gradient 0) was never marked converged, and near the optimum rounding error could reject good Newton steps. Such a
      fit is now certified only when its Newton decrement is within rounding error, its Hessian is positive definite and
      it locates the minimum to 1e-5 relative. Restarts at the root that failed, old kernel -> now: 21 -> 0 of 600 (n = 50
      `~1`) and 1 -> 0 of 300 (n = 200 `~1`). Flat fits are still refused. Test:
      `test-gehan-aft-kernel-converges-at-the-root-and-refuses-flat-fits.R`.
    - Covariates collinear to 1e-6 (n = 50, 1,073 fits): 149 did not converge with the old kernel, 192 with the first
      rewrite (a real increase) and 117 now.
    - The EDI built at 00:54-01:33 on 2026-12-23 probably has an earlier, slower draft of this kernel. Do not time or
      compare against it.
  - **Status 2026-12-23 (agent): step 2 is written, uncommitted, and needs the owner's rebuild.** The score statistic is
    the class's default; `statistic = "estimate"` still refits. New: `R/EDI/src/rand_score_gehan.cpp`, a hook in
    `inference_survival_KK_rank_regr_one_lik.R`, NEWS, and
    `testthat_bulk/test-randomization-score-statistic-kk-rank-regression.R` (187 expectations, 0 failures).
    - The statistic is the class's own treatment score at beta_T = 0, with one null fit per delta. Replay designs:
      KK21stepwise always refits under `"auto"`; KK21 refits when delta is not 0 and for intervals.
    - Size at 5% (1,000 replicates per cell, FixedBinaryMatch and KK14, n = 50 and 200, `~1` and `~.`): 0.045-0.053, MC
      SE 0.007. KK21 at n = 50 (400 replicates): 0.033 and 0.043.
    - Power against the refit (n = 50, 315 data sets with an effect): 6 were rejected only by the score, 7 only by the
      refit. p-value correlation 0.995-0.999.
    - CPU per p-value at n = 1000: 0.11 s (`~1`) and 0.21 s (`~.`), against about 27 and 58 s for the refit on the new
      kernel (extrapolated from r = 11).
    - Not checked: KK21 at n = 200, power at larger n, coverage of the score interval.
    - Refits that start exactly at the optimum gave NA in 9 of 320 `~1` data sets with the old kernel; fixed in the kernel,
      see step 1.
    - After the rebuild: run the three new test files on the installed package, regenerate the Rd of this class and
      `InferenceRandCI`, and re-time `rand` at n = 1000.
  - Done when: step 1 is in with a golden test against the current coefficients and a thread-count test, step 2 is ruled
    and applied, and the n = 1000 `rand` cost is re-measured.
  - Repro: `Rscript R/dev_tests/calibration/run_calibration_study.R --response-type survival --design DesignSeqOneByOneKK14 --n 50 --effect null --only InferenceSurvivalKKRankRegrOneLik --reps 1:3 --out-dir "$TMPDIR/cal_repro"` (about 21 s of CPU).

<a id="todo-343"></a>

- [ ] TODO-343 (added 2026-12-23, Claude, owner request; from calibration campaign `2026-12-16-07f89a8a`, wave 23):
  **`InferenceCountNegBin` `~.`: score, LR and gradient tests became 12-200x slower, and the LR test is now NA in 25-39%
  of replicates.**
  - Mean over the null cells, campaign `2026-11-15-e36c7710` -> this one (seconds per replicate, p-value plus CI). `~1`
    has no comparable slowdown (0.04-0.12 s now) and no NAs.

    | n | Score | Gradient | LR | LR replicates with a p-value |
    |---|---|---|---|---|
    | 50 | 0.045 -> 0.55 | 0.043 -> 0.63 | 0.043 -> 1.58 | 1.00 -> 0.61 |
    | 200 | 0.047 -> 1.64 | 0.046 -> 1.88 | 0.045 -> 4.68 | 1.00 -> 0.68 |
    | 1000 | 0.070 -> 5.35 | 0.064 -> 5.79 | 0.061 -> 12.4 | 1.00 -> 0.75 |

  - The study's counts are Poisson given all covariates, so with `~.` the fit often runs to theta -> infinity.
  - Cause of the time (verified by profiling and a prototype): the expected-information series in
    `R/EDI/src/fast_negbin_regression.cpp` (~L278) stops only when `1.0 - cdf < 1e-12`. At large theta rounding can
    prevent that, so rows run to the 100,000-term cap. At n = 1000 one evaluation costs 0.13-0.21 s for log(theta) >= 11,
    against 0.0002 s for the observed Hessian. The Newton-decrement finish calls it when the observed Hessian is not
    positive definite (`8d8c5f78`, v1.0.6-TODO-117). DECISION-v1.1.0-TODO-325's stopping rule probably calls it more
    often (not verified).
  - Cause of the NAs (seen on 12 replicates at n = 200, 4 of them NA): `fit_null` in
    `R/EDI/R/inference_count_negbin.R` (~L372) starts from the full fit, whose theta is about 1e7. The null fit runs 1,000
    iterations to NaN, the looser retry can fail too, and the LR p-value is NA. Probably from `adffe077`
    (v1.0.6-TODO-216).
  - Fix 1: drop the cdf condition once `y > min_iter && pk < 1e-14`.
  - Fix 2: cap the starting log(theta) near log(1e4), and drop the warm Fisher matrix when the cap applies. The start still
    depends only on the full fit, as v1.0.6-TODO-216 requires.
  - Prototype, one n = 1000 replicate: score CI 8.7 s -> 0.76 s with fix 1 and 0.23 s with both. With both, all 4 NA LR
    p-values became finite, the other 8 moved by at most 3e-6, and score CI bounds by about 1e-5.
  - Check too: how often the user meets this outside the study (any count data with little overdispersion); the ZINB
    kernel for the same stopping rule.
  - Done when: `~.` LR yield is back to 1.00, the three tests cost about what they did in the previous campaign, tests
    cover a Poisson-like data set (yield, and a bound on series terms or iterations rather than on time), and size and
    coverage are unchanged.
  - Repro: `Rscript R/dev_tests/calibration/run_calibration_study.R --response-type count --design DesignFixedBernoulli --n 1000 --effect null --only InferenceCountNegBin --reps 1:3 --out-dir "$TMPDIR/cal_repro"` (may take several minutes).

<a id="todo-344"></a>

- [ ] TODO-344 (added 2026-12-23, Claude, owner request; from calibration campaign `2026-12-16-07f89a8a`, wave 23):
  **`InferenceCountHurdleNegBin`: score, LR and gradient tests became 10-250x slower, and some confidence intervals
  effectively hang.**
  - Mean over the null cells, `2026-11-15-e36c7710` -> this campaign, seconds per replicate:

    | n | Formula | Score | Gradient | LR |
    |---|---|---|---|---|
    | 50 | `~1` | 0.080 -> 8.87 | 0.030 -> 7.64 | 0.078 -> 3.63 |
    | 50 | `~.` | 0.084 -> 6.88 | 0.026 -> 0.84 | 0.084 -> 1.22 |
    | 200 | `~.` | 0.117 -> 1.22 | 0.028 -> 0.97 | 0.116 -> 1.27 |
    | 1000 | `~.` | 0.235 -> 3.03 | 0.044 -> 2.36 | 0.244 -> 3.21 |

  - `~1` at n = 50 is mostly prob_T = 0.2: the gradient averages 99 s (FixedBernoulli) and 75 s (SeqOneByOneBernoulli),
    against 0.2-1.0 s at prob_T = 0.5. In waves 23 and 24, shards of these
    two designs at the power effects were cancelled, at least one at the 3-hour job limit.
  - Cause found on one stuck replicate (n = 50, `~1`, FixedBernoulli, replicate 19, gradient CI): the expected-information
    series in `R/EDI/src/fast_hurdle_negbin.cpp` (~L593) must sum to mu + 12 sd, up to 1e6 terms per row. During the CI
    search the dispersion parameter r drifts to 0, where sd is huge. One null fit made 18 series calls (42.6 million
    terms, 8 s), and the CI had not finished after 100 s. With the series disabled the p-value and CI took 2.5 s. That
    this explains the prob_T = 0.2 cells is likely, not verified.
  - Also (from the source, share not measured): `expected_hessian()` is computed on every fit that is not estimate-only,
    though only the score test uses it (~L908 and ~L1085; `5a573456`, DECISION-v1.1.0-TODO-311a).
  - Not the main cause (likely): the robust variance default, since the model-based gradient test slowed as well. The
    three starts per null fit are older than the slowdown.
  - v1.0.7-TODO-280 (`83314c05`) does not fix this: the stuck replicate was run on a build that has it. It may fix the
    missing `~.` p-values, which are [v1.1.0-TODO-339](#todo-339); do 339's rerun first, since it changes these timings.
  - Fix 1 (candidate, untested): do not use the series for the finish step when it would be very long; use a ridged
    observed Hessian or stop. Convergence verdicts and CI bounds could change, so compare them.
  - Fix 2 (candidate, untested): compute the expected information only when the score test asks for it.
  - Related: v1.0.6-TODO-411 (an earlier hang in the same series),
    [DECISION-v1.1.0-TODO-325g](PENDING_DECISIONS.md#DECISION-v1.1.0-TODO-325g), v1.1.0-TODO-343 (the same finish step in
    the NegBin kernel).
  - Done when: replicate 19 finishes in a few seconds with CI bounds checked against a reference, the prob_T = 0.2 cells
    run without shard timeouts, and a test bounds the number of series terms per fit.
  - Repro: `timeout 120 Rscript R/dev_tests/calibration/run_calibration_study.R --response-type count --design DesignFixedBernoulli --n 50 --effect null --only InferenceCountHurdleNegBin --reps 19:19 --out-dir "$TMPDIR/cal_repro"` (expected to hit the timeout today).
