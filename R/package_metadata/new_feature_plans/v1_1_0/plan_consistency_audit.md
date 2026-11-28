# Plan-Consistency Audit (weekly CI job)

> **Release:** v1.1.0-TODO-273 (`../../future_release_plans/release_v1_1_0.md`). Owner request 2026-11-29.
>
> **Status:** planned, nothing built. Owner decisions pending:
> [DECISION-v1.1.0-TODO-273a](../../future_release_plans/PENDING_DECISIONS.md#DECISION-v1.1.0-TODO-273a) (report form)
> and [DECISION-v1.1.0-TODO-273b](../../future_release_plans/PENDING_DECISIONS.md#DECISION-v1.1.0-TODO-273b) (cadence
> and model).
>
> **Related:**
> - `../v1_0_6/audit_jobs_framework.md`: the framework this audit plugs into (`audit.yml`, `audit_common.py`,
>   `_rotation.py`, the `audit-notes` state branch, decision ids and dismissals). Part 4's table gets a row for this
>   audit when it is built.
> - `.github/scripts/audits/todo_status.py`: the TODO-status audit. Reuse its parser (`parse_checkboxes`,
>   `release_state`, `load_todo_state`, `linked_plans`, `model_split`) the way `allowlist_hygiene.py` already does.
>   It owns "is this TODO really done?" and the moved-pointer checks (target exists, target ticked) and its tidy owns
>   duplicate TODO numbers. This audit repeats none of that.
> - `.github/scripts/audits/rpy_parity.py` / `.github/prompts/audit_rpy_parity.md`: the closest existing prompt in
>   shape (two texts that should agree, both sides quoted).
> - `../v1_1_0/class_architecture_audit.md`: the most recent audit plan; same file layout and phases.
> - The repo `CLAUDE.md` section "Owner decisions: `PENDING_DECISIONS.md`, `COMPLETED_DECISIONS.md` and
>   `DISMISSED_DECISIONS.md`": the format rules the mechanical stage checks.

## Goal

Every week, read the release files and the plans they link to against each other, and against the owner's rulings,
and report places where they disagree. Today nothing checks this: the existing audits compare documents with code
(`docs-claims`, `source-comment-rot`, `readme-drift`), with outside records (`reference-check`), or a TODO with the
code that should close it (`todo-status`). None reads two planning documents side by side.

Report only. Choosing which side of a contradiction is right is usually an owner decision; the report says which side
looks current and why, and proposes the edit.

Not goals:
- Judging whether a TODO is done (`todo-status`).
- Plan text against the code (`docs-claims` and `source-comment-rot` cover the code side; a plan that describes code
  wrongly is a later phase at most).
- `_master.md`: generated 2026-08-14 and superseded by the release split of 2026-08-27; it is read as history only.
- `finished_features/`, the private research repo (`private/`), and `.trail/learnings/` (gitignored, so CI never
  sees it).
- Style, wording, TODO-citation format (`TODO-30` without a release prefix is allowed in old text).

## What counts as a contradiction

The kinds, ranked by how much damage they have done or could do:

1. **Against a ruling.** An open TODO or plan proposes, assumes or schedules an option that
   `COMPLETED_DECISIONS.md` rejected, or ignores a "revisit-if" condition. Example shape: a plan still planning to
   chain warm starts between randomization redraws after the owner banned it (2026-11-19,
   DECISION-v1.0.6-TODO-61).
2. **Against a standing constraint.** An open plan contradicts a release file's "Standing constraints" section or
   a repo-wide rule written in a release file (the D2 numerical-equivalence rule of 2026-10-15 against a plan that
   still demands "bit-for-bit"; the per-draw-index seeding rule; the `EDI_UNITY` / no-full-build rules where a plan
   prescribes a build step).
3. **Two open items prescribe incompatible things** for the same object: a default value, an argument or class
   name, an API shape, a threshold, or which release ships it.
4. **TODO against its own plan:** different scope, different "done when", different numbers, or the plan says
   "implemented" / "DONE" while the TODO is open with no reason given (or the reverse).
5. **Ordering:** an open TODO in release X depends on ("follows", "after", "blocked by", "Depends on") an open TODO
   in a later release Y > X.
6. **Superseded text left unmarked:** text that a later amendment, ruling or moved pointer overrides, with no
   "superseded" / "moved" / "historical" marker near it, so a reader acting on it would do the wrong thing.

Not a contradiction: text inside a section marked historical or superseded; a moved stub kept verbatim "for
history"; two options listed side by side in a still-pending decision; an older dated status line followed by a
newer one in the same item.

## Design

### Stage 1: mechanical checks (no API cost, every run, whole corpus)

Scope: the release files of releases not yet on CRAN (`release_state` from `todo_status.py`), `PENDING_DECISIONS.md`,
`COMPLETED_DECISIONS.md`, `audits/DISMISSED_DECISIONS.md`, and every plan under `new_feature_plans/` and
`bug_fix_plans/` that an unreleased release file links to.

- **M1 decision pointers.** Every `Owner decision pending: [DECISION-…](PENDING_DECISIONS.md#…)` line resolves to an
  anchor in `PENDING_DECISIONS.md`, and every `Decided … (COMPLETED_DECISIONS.md#…)` line to one in
  `COMPLETED_DECISIONS.md`. Every pending section has a pointer back from its TODO and a summary-table row, and every
  row has a section. No id is in both files. The id's release and TODO number match the TODO that points to it.
- **M2 decision order.** Both decision files follow the ordering rule (releases newest first, TODO numbers highest
  first, in the table and the sections).
- **M3 ticked with a pending decision.** A ticked TODO that still carries an `Owner decision pending` pointer, or a
  plan whose header says "implemented" while a pending decision on it says the design is still open.
- **M4 one plan, two homes.** The same plan file is the `Plan:` of open, non-moved TODOs in two different releases,
  or a plan's `> **Release:** v<X>-TODO-<n>` header names a release or TODO that does not link back to it, or the
  plan sits in a `v<X>` folder while only another release links it (the per-release folder split of 2026-11-10).
- **M5 dependency order.** Parse explicit edges in open TODOs and plan headers (`follows v…-TODO-n`, `after
  v…-TODO-n`, `blocked by`, `Depends on`, `Shared with`). Flag an open item in release X that depends on an open
  item in a later release.
- **M6 dead cross-references.** A `v<version>-TODO-<n>` citation or `<plan>.md TODO-n` citation in open text that
  names no TODO at all (renumbered or deleted). Moved-pointer targets stay with `todo-status`.

Mechanical findings get stable ids `plan-consistency-m<hex>` (hash of check name + the cited lines' text, not line
numbers, so an unrelated edit above them does not churn the id).

### Stage 2: Claude contradiction review (changed clusters + rotation)

**Units are clusters, not files.** A cluster is one open release TODO plus everything it must agree with:
- the plan files it links to (whole file when under 600 lines; otherwise the sections it names plus the header and
  any "Status" / "As built" / "Decided" blocks);
- the `COMPLETED_DECISIONS.md` sections it cites, and the ones whose TODO is the same TODO;
- the "Standing constraints" section of its release file;
- other open TODOs that cite it, share a linked plan with it, or name the same class (`Inference\w+`, `Design\w+`)
  or source file in their title line.

Clusters overlap; each finding is reported once (dedup by the hash of the two quoted sides). The prepare step writes
each cluster to the work folder with line numbers, so agents (Read/Glob/Grep, no shell) cite `file:line` exactly.

**Selection.** A cluster is reviewed when any of its files changed since its last verdict (the verdict cache on
`audit-notes` keys each cluster by the hash of its text), plus a 1/8 rotation of unchanged clusters (`_rotation.py`)
so the whole corpus is re-read about every two months. `max_batches` caps the cost of a run; the rest wait a week.

**Agents.** 6 clusters per agent. Opus for clusters of the current and next release (`model_split`), Sonnet for
later releases. The prompt lists the six kinds above with one real example each, the "not a contradiction" list,
and requires, for every finding:
- `kind` (1-6), both sides as `file:line` plus the exact quoted text, and the date on each side where the text has
  one;
- `current_side` (`a`, `b` or `unclear`) with the reason (a later dated ruling, an amendment heading, a moved
  pointer);
- `proposed_edit`: the smallest change that removes the contradiction (usually: mark the stale side superseded and
  point to the current one), or `needs_owner_ruling: true` when neither side is clearly current. Those become a
  suggested `PENDING_DECISIONS.md` entry in the report, not an edit.

**Verification (finish step, mechanical).** Every quote must appear verbatim (whitespace-normalised) at or within 3
lines of the cited line, or the finding is dropped and counted as rejected. Findings whose both sides sit inside a
section marked historical/superseded are dropped. This is the guard against made-up contradictions.

### Models and cost (estimate, 2026-11-29)

Which model does what:
- **No model:** the whole mechanical stage (M1-M6), the cluster builder, the quote verifier and the report. Free
  apart from runner minutes.
- **Opus 5.5 (`ac.OPUS`, `claude-opus-5-5`):** the contradiction review of clusters whose TODO is in the current or
  next release (today v1.0.6 and v1.0.7), where a missed contradiction costs the most and the clusters are longest.
- **Sonnet 5.5 (`ac.SONNET`, `claude-sonnet-5-5`):** the same review for every later release (v1.1.0 to v4.0.0).
- No Haiku. A Haiku 5.5 pre-filter (flag clusters that might hold a contradiction, then send only those to
  Sonnet/Opus) could cut the cost several times over; try it in Phase 4 if precision allows.

Inputs to the estimate: 448 open TODOs in the unreleased release files on 2026-11-29 (149 in v1.0.6 + v1.0.7, 299
later), so about 448 clusters; about 25k tokens of text per cluster (TODO + plan capped at 600 lines + rulings +
standing constraints + neighbours); 6 clusters per agent. List prices per million tokens: Opus 5.5 $4 input / $20
output / $0.20 cache read; Sonnet 5.5 $2 / $10 / $0.10; cache writes at 1.25x input. An agent session of about 40
turns rereads its growing context from cache: about 3.6M cache-read tokens, 0.17M cache-write tokens and 30k output
tokens (thinking included) per batch.

| | Opus batch | Sonnet batch |
|---|---|---|
| Cost per batch (6 clusters) | about $2-3 | about $1-1.5 |

| Run | Batches | Cost |
|---|---|---|
| Full pass, every cluster (25 Opus + 50 Sonnet) | 75 | about $90-150 |
| Weekly, (a): changed + 1/8 rotation, capped at 16 batches (about 6 Opus + 10 Sonnet) | 16 | about $20-35 a week, $85-150 a month |
| Weekly, all Sonnet, (c), same cap | 16 | about $15-25 a week, $65-100 a month |
| Monthly full pass, all Sonnet, (b) | 75 | about $75-115 a month |
| Phase 0-2 testing (a few real batches) | 3-5 | about $5-15 once |

With a 16-batch cap the first weekly runs work through the initial backlog in about five weeks. These figures are
guesses until Phase 0 measures real cluster sizes and one real batch's `total_cost_usd`; replace them then.

### Report

One GitHub issue, label `audit-plan-consistency`, rebuilt each run (the code-duplication / class-architecture
shape). Sections: "Decision-file hygiene" (M1-M3), "Release placement and order" (M4-M6), "Contradictions" (kinds
1-6, most severe first, each with both quotes, the current side and the proposed edit), "Needs an owner ruling"
(with a drafted `PENDING_DECISIONS.md` entry each), and a footer with clusters reviewed / skipped / rejected
findings and the run's cost. Decision ids `plan-consistency-d<hex>`; the owner dismisses one with a line in
`audits/DISMISSED_DECISIONS.md`, and the audit stops listing it. Whether a later version also opens a PR with the
mechanical fixes is DECISION-v1.1.0-TODO-273a.

### Files

- `.github/workflows/audit-plan-consistency.yml` (calls `audit.yml`; no R, no EDI build).
- `.github/scripts/audits/plan_consistency.py` (SPEC, mechanical checks, cluster builder, verifier, report).
- `.github/prompts/audit_plan_consistency.md` and `.github/prompts/audit_plan_consistency.schema.json`.
- `.github/scripts/test_audit_plan_consistency.py` (unit tests on fixture documents).
- `.github/scripts/fixtures/plan_consistency/`: a small fake release file, plan and decision files with one planted
  case per check and per kind, plus near-misses that must not be flagged (historical section, moved stub, pending
  decision listing both options).
- A row in `../v1_0_6/audit_jobs_framework.md` Part 4, and the audit in `audit-status`'s list.

## Phases

- [ ] **Phase 0, measure.** Run the mechanical checks locally on today's files and the cluster builder; report to
  the owner the count per check, the number of clusters and their size distribution (lines per cluster), and the
  estimated tokens and dollars for a full pass and for a typical weekly pass. Hand-label 10 clusters for
  contradictions to have a first recall/precision baseline. Settle DECISION-v1.1.0-TODO-273b with these numbers.
- [ ] **Phase 1, mechanical stage.** M1-M6, the fixtures and unit tests; wired into the issue with no Claude stage
  (`mode: none`). The M1-M3 findings that exist today get fixed or dismissed in the same change, so the first
  scheduled run starts clean.
- [ ] **Phase 2, Claude stage.** Prompt, schema, cluster files, verdict cache, quote verifier; tested end to end
  with `audit_run.py prepare` + `finish` on the real repo with fake agent output, then one real agent batch on the
  hand-labelled clusters.
- [ ] **Phase 3, schedule.** Workflow on the cadence DECISION-v1.1.0-TODO-273b picks; framework table row; audit
  status registration.
- [ ] **Phase 4, owner review after four runs.** Precision by kind (how many reported contradictions were real),
  rejected-quote rate, cost per run; retune the cluster size, rotation and the kinds list, or drop a kind that is
  mostly noise.

Done when Phases 0-4 are ticked.
