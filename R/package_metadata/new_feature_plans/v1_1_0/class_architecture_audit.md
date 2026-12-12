# Class-Architecture Audit (weekly CI job)

> **Release:** v1.1.0-TODO-272 (`../../future_release_plans/release_v1_1_0.md`). Owner request 2026-11-26.
>
> **Implemented 2026-11-26 (Phases 0-3 and 5; Phase 4 is the owner's review after four runs).** Files:
> `.github/workflows/audit-class-architecture.yml`, `.github/scripts/audits/class_architecture.py`,
> `.github/scripts/audits/class_architecture_export.R`, `.github/prompts/audit_class_architecture{.md,.schema.json}`,
> `R/package_metadata/audits/class_architecture_rules.json`, `.github/scripts/test_audit_class_architecture.py`
> (25 tests), and the pre-push gate `R/EDI/tests/testthat/test-class-architecture-paired-overrides.R` with its CSV.
> Verified locally: the unit tests, the shared module checks (`test_audit_common.py`, `test_audit_status.py`), and
> an end-to-end `audit_run.py prepare` + `finish` on the real repo and graph (fake agent output; a bug test run in R
> against the installed EDI and kept because it failed, two others rejected because they errored). Not yet run on
> GitHub. The thresholds are provisional until the owner rules on
> [DECISION-v1.1.0-TODO-272b](../../future_release_plans/PENDING_DECISIONS.md#DECISION-v1.1.0-TODO-272b).
> Differences from the design below are listed under "As built".
>
> **Related:**
> - `../v1_0_6/audit_jobs_framework.md`: the framework this audit plugs into (`audit.yml`, `audit_common.py`,
>   the `audit-notes` state branch, decisions and dismissals). Part 4's table gets a row for this audit.
> - `.github/workflows/audit-code-duplication.yml` + `.github/scripts/audits/code_duplication.py`: the closest
>   existing audit in shape (mechanical candidates, Sonnet verdicts, one issue, no PR). Copy its structure.
> - `R/EDI/tests/testthat/test-inference-class-wiring-completeness.R`, `test-design-abstract-hierarchy.R`,
>   `test-extracted-likelihood-mixin-public-contracts.R`, `test-design-component-registry.R`: the pre-push structural
>   tests. They catch **broken** wiring (a NULL component method, an unresolvable `private$x()` call). This audit
>   does not repeat them.
> - `R/EDI/R/contracts_mixins.R`: the Pattern-1 mixin host contracts, `EDI_MIXIN_ALLOWED_COLLISIONS` (line 89) and
>   `define_inference_class()` (line 3613), which stores `generator$edi_declaration` (metadata + components).
> - `R/EDI/R/design_class_factory.R`: `define_design_class()`.

## Goal

Every week, look over the R6 class architecture (inheritance, components, Pattern-1 mixins, overrides) and report
structure that works today but could be simpler, plus override patterns that have caused real bugs here. Report
only; edit nothing. Refactors of the hierarchy are owner decisions.

Not goals:
- Re-checking that wiring resolves (the pre-push tests own that).
- Code duplication in general (the code-duplication audit owns that; this audit only cross-references its
  verdicts for method bodies repeated across sibling classes).
- The Python class tree. A later phase may compare it with R; it is out of scope here.

## Why

Two bugs that cost real time had an architectural shape the existing tests could not see:

- **KK Wilcox randomization-bootstrap scale mismatch (2026-10-12).** A class overrode the randomization statistic
  but inherited `compute_bootstrap_worker_estimate`, so the bootstrap worker computed a different statistic (BRT
  p 0.02 against rand 0.31). Rule learned: a class that overrides one method of a coupled pair must override the
  other.
- **The 2026-09-19 wiring bugs** (Cox missing `ParametricLikelihoodBootstrap`, KK quantile classes missing the
  matched-pairs hooks) are now caught by the wiring test, but they show the class tree's composition grew faster
  than anyone could review by hand.

With 143 `define_inference_class` and 41 `define_design_class` calls, 97 classes inheriting `Inference` directly,
and a dozen intermediate abstracts, no one re-reads the whole tree. A weekly diff plus a ranked candidate list
makes changes to it visible.

## Design

Name `class-architecture`. Workflow `.github/workflows/audit-class-architecture.yml`, a thin caller of `audit.yml`
like `audit-code-duplication.yml`. Weekly, **Saturday 07:07 UTC** (`"7 7 * * 6"`, free as of 2026-11-26; Saturday
06:07 is the Rd audit). `workflow_dispatch` with `scope: auto | all | none`, as in code-duplication.

### Stage 1: export the class graph (R, no Claude)

New `.github/scripts/audits/class_architecture_export.R`. It **loads EDI and introspects the generators** rather
than parsing source, because `define_inference_class()` and `define_design_class()` assemble public/private lists
from components at definition time: static parsing would misattribute where an effective method comes from.

- Load: `pkgload::load_all("R/EDI", compile = FALSE)` over a cached `EDI.so`, keyed on a hash of `R/EDI/src`, so an
  R-only change costs no compile. On a cache miss, build once in CI with `EDI_UNITY=0`. CI only; never run this
  locally as a build step (project CLAUDE.md). `audit.yml` has an install step only for the finish stage
  (`finish_install_edi`); this audit needs a `prepare_load_edi` input (or equivalent) on the prepare stage.
- For every `R6ClassGenerator` in the namespace, write to `class_graph.json`:
  - class name, file:line of its definition, parent, depth from the root, children;
  - `edi_declaration$components` (after `resolve_component_dependencies()`), declared `overrides`, metadata;
  - Pattern-1 mixins spliced in (from the host contracts in `contracts_mixins.R`);
  - each public and private method: origin (`own`, `inherited:<ancestor>`, `component:<name>`, `mixin:<name>`),
    a hash of the normalized deparsed body, whether the body calls `super$`, and whether it is a bare `stop()`;
  - method count, active-binding count.
- Deterministic output (sorted keys and lists), so the week-over-week diff is meaningful.

### Stage 2: mechanical checks (Python, no Claude)

New `.github/scripts/audits/class_architecture.py` on top of `audit_common.py`. Each finding gets a stable id
`arch-<hex>` from (check, class names, method names), so it survives line moves.

| Check | What it flags |
|---|---|
| **Paired overrides** | A class overrides method A of a coupled pair but inherits B from an ancestor whose A differs. Pairs come from two sources: (1) the hand-kept pairs in `R/EDI/tests/testthat/class_architecture_paired_overrides.csv` (also run in pre-push by `test-class-architecture-paired-overrides.R`, DECISION-v1.1.0-TODO-272), seeded with the randomization statistic ↔ `compute_bootstrap_worker_estimate` pair and grown after each bug of this shape; an inherited coupled method that calls the statistic or a listed delegate helper passes; (2) mined pairs overridden together in ≥ 90% of the classes that override either, with the outliers flagged. Ranked first. |
| Pull-up candidates | The same method body hash in ≥ 2 sibling classes but not on their parent: a candidate to move into the parent or a component. Skip pairs the code-duplication audit already has a verdict for (`code-duplication/verdicts.json`). |
| Overrides that defeat the parent | A parent method that ≥ 90% of its children override (the parent's version is effectively dead), or children that override it with a bare `stop("not supported")` (a capability that belongs behind a `supports_*` hook instead). |
| No-op overrides | An override whose body only calls `super$<same>(...)` with the same arguments. |
| Thin abstracts | An abstract class with one child (collapse candidate) or none (dead). Chains deeper than a threshold (start at 5; tune in Phase 0). |
| Mixin and component hygiene | A Pattern-1 mixin used by only one host (inline it); one used by every child of one parent (promote it into the parent); `EDI_MIXIN_ALLOWED_COLLISIONS` entries that no longer collide; host-contract requirements no method calls; `private$` calls a mixin makes that its contract does not list. |
| Repeated component sets | The same resolved component set in ≥ k classes (start at 4): a candidate for a named bundle (like `define_incidence_likelihood_class()`) or an intermediate abstract. |
| Large classes | Method count above a threshold, with separate thresholds for the root classes (`Inference`, `Design`) and leaves. |
| Graph diff | Not a finding: classes added or removed, parent changes, depth changes and new overrides since the last run, for the job summary. |

Thresholds live in the rules file, not in code.

### Stage 3: Claude verdicts

Sonnet, batches of 8, at most 8 batches a run, highest-ranked first. Only findings with no verdict yet and not
dismissed; the rest wait for the next run. The agent has no shell, so the prepare stage hands it each finding with
the relevant class-graph excerpt and the method sources inlined (reuse `_edi_index.py` for which tests mention each
class). One verdict per finding:

- `intentional`: why the structure is right as it is (one sentence).
- `refactor`: target (parent, component or new abstract), the methods that move, every class affected, and the
  tests that would cover the move.
- `bug`: file:line evidence of a wrong result. As in the numerical-robustness audit, a bug counts only with a
  testthat test that fails on the branch; the finish stage runs it under `pkgload::load_all(compile = FALSE)` and
  keeps the finding only if the test fails. The test is reported, never committed.

Optional Phase 5: a rotating Opus pass, one subtree per run (survival, KK, ordinal, count, proportion, incidence,
continuous, designs, base; 1/9 rotation via `_rotation.py`), given that subtree's graph and asked for at most 2 restructurings with the same
`refactor` fields.

### Output

- **One issue**, label `audit-class-architecture`, updated in place, closed when there is nothing open: findings
  by verdict, paired-override findings first, plus the graph diff.
- **Decisions**: `refactor` and `bug` verdicts become decisions with ids `class-architecture-d<hex>` on the pinned
  `audit-decisions` issue; the owner dismisses them in `R/package_metadata/audits/DISMISSED_DECISIONS.md`. A fixed
  finding stays there until re-run, cited or dismissed.
- **No PR**: nothing here is a mechanical edit.
- **State** on `audit-notes`: `class-architecture/graph.json` (last run's graph, for the diff),
  `class-architecture/verdicts.json`, `class-architecture/manifest.json`.
- **Skip**: when `scripts/significant_changes.py` finds no change in `R/EDI/R` since the last run and nothing is
  waiting for a verdict.
- **Secrets**: needs `ANTHROPIC_API_KEY` or `CLAUDE_CODE_OAUTH_TOKEN`; without one, stages 1 and 2 still run and
  every batch is reported NOT RUN.

### Files

- `.github/workflows/audit-class-architecture.yml`
- `.github/scripts/audits/class_architecture.py`, `.github/scripts/audits/class_architecture_export.R`
- `.github/prompts/audit_class_architecture.md`, `.github/prompts/audit_class_architecture.schema.json`
- `R/package_metadata/audits/class_architecture_rules.json` (thresholds; the coupled pairs are in `R/EDI/tests/testthat/class_architecture_paired_overrides.csv`)
- `.github/scripts/test_audit_class_architecture.py` (unit tests of the checks on a small fixture graph)
- `audit.yml`: the prepare-stage EDI load input
- a row in `../v1_0_6/audit_jobs_framework.md` Part 4

## As built (2026-11-26)

- **EDI is installed, not loaded over a cached `.so`.** `audit.yml` already has `install_edi` for the prepare stage, so
  the caller sets `install_edi: true` (export) and `finish_install_edi: true` (bug tests): two installs a run in CI,
  no new framework input. A cached `.so` stays a possible speed-up.
- **The export is ~11-15 s and 6.8 MB** (installed EDI 1.0.5: 167 classes, 29,553 method slots, 1,994 distinct
  bodies). Each distinct body is stored once in `texts`; component methods repeat in every class that uses them.
  Lazy-component stubs are resolved to the real method with `load_inference_component()`, in the exporter and in
  the pre-push test (a stub's body calls only the installer, so judging the stub would be wrong).
- **Rules are JSON, not YAML** (`class_architecture_rules.json`): the audit framework is stdlib-only Python, which
  has no YAML parser.
- **Found while measuring, and handled:**
  - R6 adds `clone()` to every cloneable generator: 147 of the first 166 redundant-override hits. Ignored
    (`ignore_methods`).
  - jsonlite's `auto_unbox` writes a one-element list as a bare string; read naively, a call list `"x"` became the
    set of its characters and the paired rule flagged 4 false positives. The exporter writes lists and the module
    reads every list field through `_aslist()`.
  - Classes that components are built from (`source_name = "X"` in `contracts_mixins.R`, or
    `inference_component_source_parts(X)`) have no subclasses by design: never "thin abstract"; a mixin that is a
    component source is never "single-host". The class registry file is not a splice.
  - Guarded calls (`is.function(private$x)`, `has_private_method("x")`, as in the wiring test) are optional, not
    contract requirements.
  - A child override that calls `super$<same>()` still uses the parent's version: it does not count toward
    "defeat-parent".
  - Pull-up candidates whose only common ancestor is the root (`Inference`, `Design`) with fewer than 3 classes are
    left to the code-duplication audit (`pull_up_root_min_classes`), as are classes with no common ancestor.
  - Redundant overrides are grouped per (class, ancestor): the `InferenceAsympLikStdModCache*` classes re-splice
    whole method lists they already inherit, one cause each.
- **Frozen IVWC classes are never candidates, but the paired rule still checks them.** The 2026-10-12 bug was in an
  IVWC class; the rule is about correctness, like the pre-push test, which checks every class.
- **Phase 0 counts (installed EDI 1.0.5, provisional thresholds):** 75 candidates: 33 pull-up, 12 no-op override (all
  `initialize`), 9 defeat-parent, 7 redundant-override, 7 large-class, 3 component-set, 2 thin-abstract, 1
  deep-chain (13 levels under `InferenceRandBootstrapCI`, deepest `InferenceKKPassThroughCompound`), 1
  stop-override, 0 mined-pair. At 64 candidates a run the backlog clears in two weekly runs. Paired rule: 0
  violations. Five mechanical mixin-contract findings, each checked against the source: `InferenceMixinKKGLMMShared`
  lists `compute_standard_error_from_information_matrix` and `InferenceMixinKKPassThrough` lists
  `object_has_private_method` but neither mixin calls them; `InferenceMixinKKGLMMShared` calls
  `clear_nonestimable_state`, `InferenceMixinKKPassThrough` calls `supports_likelihood_tests` and
  `InferenceMixinKKGEEShared` calls nine randomization helpers, none of them in the contracts. The existing
  `test-mixin-contracts.R` checks only the registry's shape, so these were not caught.
- **Tuned after the first full local run (2026-11-26, owner: "run this ci locally ... then we can tune it"):** reading
  all 75 candidates showed three checks misreading deliberate patterns, so three filters were added (tests in
  `test_audit_class_architecture.py`): (1) pull-up skips a method that is not written in any of the classes' own
  sources, i.e. one shared list spliced into each (28 of 33, e.g. `get_strata_keys`, written once in
  `design_blocking_abstract.R` and spliced into 12 design classes); (2) defeat-parent skips a parent method that is a
  bare `stop()`, an abstract-method stub (8 of 9, e.g. `Inference$compute_estimate`, `DesignFixed$draw_ws_raw`); (3)
  no-op override skips an `initialize` with its own roxygen block, kept for the class's constructor help page (all
  12). Result: 27 candidates (7 redundant-override, 7 large-class, 5 pull-up, 3 component-set, 2 thin-abstract, 1
  each defeat-parent, deep-chain, stop-override). The large-class limit stays 40.
- **Second tuning, after a local Claude verdict pass (2026-11-27, owner):** 22 verdicts (14 intentional, 8 refactor,
  0 bug) plus 2 Opus proposals for the proportion subtree. All 7 redundant overrides and the 1 stop() override were
  judged intentional, so: (4) redundant-override skips a copy that is spliced in or carries its own roxygen block
  (a documented abstract stub); (5) stop-override skips a stop() whose message says the method must be implemented
  (an abstract contract). 27 -> 19 candidates. Pull-up (5 of 5 refactor) and thin-abstract (2 of 2) were the most
  useful checks. The Opus pass found that `InferencePropBetaRegr` applies its 2026-11-18 exact-length warm-start
  guard at one of five sites (line 244, `compute_estimate_with_bootstrap_weights`); the randomization refit,
  `simulate_under_lik_null` and the likelihood-test `fit_null` take `ws_args$start_beta` at any length.
- **Subtrees widened (2026-11-27, owner: "what about incidence and continuous?"):** the first six patterns left 48
  of 153 non-IVWC classes in no subtree (17 incidence, 4 continuous, 27 shared base classes: `Inference`, `InferenceAsymp*`,
  `InferenceRand*`, the bootstrap/jackknife/custom classes, `InferenceAll*`). Added `incidence` (`^InferenceIncid`),
  `continuous` (`^InferenceContin`) and `base`, a catch-all (`"rest": true`, `subtree_members()`) that takes every
  class no pattern matches: the shared R6 base classes (27 today, incl. the two `SimulationFramework*`) and any class
  added later. Every non-frozen R6 class is now in some subtree by construction (test
  `test_real_subtrees_cover_every_class`). Rotation is 1/9 (each subtree every nine weeks). The audit covers the R6
  class graph only: R/EDI/src has one C++ inheritance (`UnweightedOrdinalRegression : FixedOrdinalRegression`) and
  no virtual methods, so there is no C++ class structure to audit; Pattern-1 mixins are lists, judged by the mixin
  hygiene checks, not by a subtree.
- **Batches:** at most 64 units a run (8 Sonnet batches of 8) plus the week's subtree, which always gets its own Opus
  batch.

## Phases

- [x] **Phase 0: measure.** Done 2026-11-26 (see "As built"; export 11-15 s, no warm-cache timing needed since EDI
  is installed). Thresholds wired provisionally, owner to confirm (DECISION-v1.1.0-TODO-272b).
- [x] **Phase 1: mechanical audit.** Stage 2 checks, the issue, the
  graph diff, the skip rule, unit tests on a fixture graph. No Claude yet.
- [x] **Phase 2: verdicts.** Stage 3 with Sonnet, the prompt and schema, decisions and dismissals.
- [x] **Phase 3: bug confirmation.** The finish stage runs each `bug` verdict's test and drops it if the test
  passes.
- [ ] **Phase 4: first month review.** After four runs, the owner reviews the verdict mix; drop or retune any check
  whose findings are almost all `intentional`.
- [x] **Phase 5 (optional): Opus subtree rotation.**

## Open questions for the owner

1. ~~Should the paired-override rules also run in pre-push?~~ Decided 2026-11-26 (owner): yes; see
   [DECISION-v1.1.0-TODO-272](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-272). Done:
   `R/EDI/tests/testthat/test-class-architecture-paired-overrides.R`. The hand-kept pairs therefore live in
   `R/EDI/tests/testthat/class_architecture_paired_overrides.csv` (not in `class_architecture_rules.json`, which keeps
   the thresholds); the weekly audit reads that CSV and adds the mined pairs.
2. Thresholds: wired provisionally after Phase 0; owner decision pending:
   [DECISION-v1.1.0-TODO-272b](../../future_release_plans/PENDING_DECISIONS.md#DECISION-v1.1.0-TODO-272b).

## Done when

Phases 0-4 are ticked: the weekly job runs on `main`, posts one issue with verdicts, records decisions, and the
owner has reviewed one month of output and retuned or dropped the noisy checks.
