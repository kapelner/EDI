# Release Scope: v4.0.0 (Tentative)

> **Depends on:** `release_v3_0_0.md` (ships first). Release index over plans
> in `../new_feature_plans/`; not new work of its own. (Global ordering: see
> `../new_feature_plans/_master.md`.)

Written 2026-09-19 (user decision). **Low priority and tentative.** The full
C++ migration and the language bindings that depend on it were moved here
from `release_v2_0_0.md` because they are "not a priority whatsoever." This
release has no committed scope beyond the items below and no decision batch
yet; revisit only after v3.0.0 nears completion. Nothing in v2.0.0 or v3.0.0
depends on it.

## In scope (by plan)

- True multinomial (`nominal`) response type (added 2026-11-27, owner request; `TODO-6`):
  `nominal_response_type_report.md → TODO-2..4`.

- Compute backends (moved from v2.0.0 on 2026-11-27, owner request; `TODO-5`):
  `gpu_optimizations.md`, `quantum_upgrade.md`, `npu_ai_engine_optimizations.md`
  (now in `../new_feature_plans/v4_0_0/`), each behind its own go/no-go decision.

### Shared C++ inference and design backend

- `migrate_EDI_into_shared_cpp_backend.md` — one native implementation of
  model fitting and statistical inference behind a versioned `libedi_core` C
  ABI, with R and Python as thin adapters and a dual-backend compatibility
  window. Includes Phases 0–7 (portable inference algebra, evaluator vertical
  slice, draws-in resampling, Python and R on the shared ABI, native draws)
  and **Phase D** (the native design protocol: design handle, versioned RNG,
  serializable state). Practical first release estimated at 20–35 engineer-
  weeks; broad parity 50–90; Phase D adds an estimated 22–39, partly
  overlapping Phase 7. Effort figures are planning ranges only.

### Additional language bindings

- `more_language_bindings.md` — MATLAB, JVM, Stata, .NET, Julia, Node.js, and
  other bindings over the shared ABI, sequenced strictly after the shared
  backend so that no language gets a separately handwritten kernel
  implementation. Level K (kernels and inference) is the supported scope;
  Level W (full R6 workflow parity) is not promised.

### Fully parametric joint multivariate models

- `multivariate_response_modeling.md` Level 3 (added 2026-09-21) — SUR /
  MANOVA, copula, and multivariate-GLMM joint models with new C++ likelihood
  cores and a vector-valued treatment-effect cache contract. Levels 1-2
  (marginal + joint sandwich covariance, randomization-based joint
  inference) ship in v2.0.0; this level is gated on a separate go/no-go and
  should reuse the shared C++ backend above if it lands first.

## Implementation TODOs (dependency order)

- [ ] TODO-1: **Shared C++ inference and design backend**
  `migrate_EDI_into_shared_cpp_backend.md → CPPABI-001..` and `Phase D`
  (`CPPABI-D001..`) — land the ABI, the evaluator, draws-in inference, and
  the design handle, with the dual-backend window, before any downstream
  binding work. The plan's "Measured speedup ranking (2026-11-30)" maps each
  measured C++ conversion to its `CPPABI-*` item; the five that need no new
  architecture are v1.2.0-TODO-264..268.
- [ ] TODO-2: **Additional language bindings**
  `more_language_bindings.md → TODO-1..` — execute only after TODO-1's ABI,
  release, and ownership decisions are complete.
- [ ] TODO-3: **Parametric joint multivariate models**
  `multivariate_response_modeling.md → TODO-5`;
  requires v2.0.0's Levels 1-2 (`→ TODO-2..4`) and one-`Design`
  named-response architecture to have shipped.
  - Decided 2026-11-26 (owner): go, schedule it for v4.0.0 after Levels 1-2 ship; see [DECISION-v4.0.0-TODO-3](COMPLETED_DECISIONS.md#DECISION-v4.0.0-TODO-3).

- [ ] TODO-5 (moved 2026-11-27 from `release_v2_0_0.md → TODO-6`, owner request): **Compute backends** — GPU
  dispatch architecture first (`../new_feature_plans/v4_0_0/gpu_optimizations.md → TODO-7`), the quantum QUBO hook
  second (`quantum_upgrade.md`), then the optional NPU / AI-engine runtime adapter
  (`npu_ai_engine_optimizations.md`). Should sit on TODO-1's shared C++ backend if that lands first. Each is
  decision-gated:
  - Owner decision pending: [DECISION-v4.0.0-TODO-5a](PENDING_DECISIONS.md#DECISION-v4.0.0-TODO-5a) (GPU backends: implement at all?).
  - Owner decision pending: [DECISION-v4.0.0-TODO-5b](PENDING_DECISIONS.md#DECISION-v4.0.0-TODO-5b) (quantum optimization hook: implement at all?).
  - Owner decision pending: [DECISION-v4.0.0-TODO-5c](PENDING_DECISIONS.md#DECISION-v4.0.0-TODO-5c) (NPU / AI-engine runtime adapter: pursue?).

- [ ] TODO-6 (added 2026-11-27, owner request: "Add true multinomial response to v4.0.0"): **True multinomial
  (`nominal`) response type** — unordered outcomes with K >= 3 categories, analysed as such rather than by
  one-vs-rest recodes. Owning plan: `../new_feature_plans/v1_4_0/nominal_response_type_report.md → TODO-2..4`
  (left in its folder because `rank_choice_response_type_report.md` links into it by line).
  - Stage 1: admit `response_type = "nominal"` (design enum, level bookkeeping, factor coercion, `assert_y()`),
    fencing incompatible classes through the registry; shared with `rank_choice_response_type_report.md → TODO-2`.
  - Stage 2: `InferenceNominalCategoryContrast` (focal category, delegating to incidence) and
    `InferenceNominalPearsonChisq` (global K x 2 test: Pearson / G^2 / Fisher-Freeman-Halton exact / permutation),
    with the p-value-only contract shape agreed with the multi-endpoint plan.
  - Stage 3: `InferenceNominalMultinomLogit`, a baseline-category multinomial logit on a new C++ kernel (scalar
    focal-category treatment coefficient first; the full K - 1 vector once a vector-valued result contract
    exists, which v4.0.0-TODO-3's joint multivariate models also need), then KK21 nominal weights and a
    `SimulationFramework` generator with a known truth.
  - Should sit on TODO-1's shared C++ backend if that lands first. Until it ships, the v2.0.0 decision stands:
    nominal outcomes are handled by one-vs-rest recodes, documented by `nominal_response_type_report.md → TODO-1b`
    ([DECISION-v2.0.0-TODO-1h](COMPLETED_DECISIONS.md#DECISION-v2.0.0-TODO-1h), amended 2026-11-27).

## Standing constraints

Same as every release: `define_inference_class()` for every new class; no
mixin splicing, no class-name dispatch; kernel conventions per
`sexp_removal_rcppeigen_conversion_spec.md`; targeted compile only (see the
repo `CLAUDE.md`). The existing public R and `edi_kernels` Python APIs must
keep working through the migration; the R-RNG path stays selectable for one
release cycle because native design generation changes the random stream.

- [ ] TODO-4 (added 2026-11-10, owner): **Native C++ tests for this release's core additions.**
  - Plan: `../new_feature_plans/v4_0_0/native_cpp_tests_v4_0_0.md`, the follow-on to `release_v1_0_7.md` TODO-12.
  - Every C++ addition to the `EDI_CORE_ONLY` core in this release lands with its `cpp_tests/` target in the same
    change.
  - Each target builds from a minimal source subset (the CLAUDE.md whitelist).
