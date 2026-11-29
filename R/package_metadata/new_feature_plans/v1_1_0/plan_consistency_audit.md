# Plan-Consistency Audit (weekly CI job)

> **Release:** v1.1.0-TODO-273 (`../../future_release_plans/release_v1_1_0.md`). Owner request 2026-11-29.
>
> **Status:** implemented 2026-11-29 (agent; Phases 1-3, see "As built"); not yet run on GitHub. Left: Phase 0's
> hand-labelled clusters and one real batch (needs the owner's go-ahead to spend), and Phase 4. No owner decision
> pending.
> Decided 2026-11-29 (owner): option (b), the issue plus one PR that applies the mechanical decision-file fixes; see
> [DECISION-v1.1.0-TODO-273a](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-273a).
> Decided 2026-11-29 (owner): option (d), a weekly cascade over every cluster not in the content-hash cache, no batch
> cap; **amended the same day: Haiku 5.5 and Sonnet 5.5 both screen each unit, Sonnet 5.5 verifies the union, Opus 5.5
> rules** (trial: Haiku alone caught 14 and Sonnet alone 19 of 22 real contradictions); see
> [DECISION-v1.1.0-TODO-273b](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-273b). Where
> this plan still describes the Opus/Sonnet-by-release agents of option (a) ("Agents", the first cost tables), the
> cascade replaces them; (a) is the fallback if Haiku's recall in Phase 0 is too low.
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

Contradictions are reported, not fixed: choosing which side is right is usually an owner decision, so the report says
which side looks current and why, and proposes the edit. Only the mechanical decision-file fixes, which have one right
answer, are applied, in a PR (DECISION-v1.1.0-TODO-273a).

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

**Selection: content hashes, so static text is never checked twice.** The verdict cache on `audit-notes` stores,
per cluster, a hash built from the hashes of its members plus the prompt, schema and model versions. A cluster
whose hash is in the cache is skipped at every stage, Haiku included; a prompt or model change re-checks
everything once. Rules, from a measurement on 2026-11-29 (below):
- **Key clusters by content, not by TODO number.** The TODO's hash leaves out its own `TODO-<n>` id and the audit
  notes (`strip_notes`), so a renumbering or a move to another release (the 2026-11-25 migration renumbered about
  145 TODOs) reuses the verdict.
- **Keep "Standing constraints" out of the cluster hash.** Hash each standing-constraint bullet on its own. A new
  or changed bullet becomes its own unit: that bullet against the titles and plans of its release's open TODOs.
  With the whole section inside every cluster, one edit to it re-checked the entire release.
- **Hash plans by section** (heading to heading), and put only the sections the TODO names, plus the header and
  any "Status" / "As built" / "Decided" blocks, into the cluster. Long, often-edited plans
  (`algorithm_choice_audit.md` changed under 9 TODOs in one week) then re-check only the TODOs whose sections changed.
- **Leave `_master.md` out** (it is history; see Not goals).
- **Findings** keep their own ids (hash of the two quoted sides), so a finding still open in a re-checked cluster
  keeps its id and any dismissal.

Measured 2026-11-29 (agent, scratch script over git history; open TODOs of v1.0.6 to v4.0.0, plans as whole files,
so the section rule above should do better): clusters unchanged vs 7 / 14 / 28 days earlier were 5% / 5% / 1% with
a naive hash (TODO id as key, standing constraints inside every cluster) and **52% / 24% / 5%** with the first two
rules. Standing-constraint bullets: 16 of 102 new or changed in the last week.

Optional safety net: a monthly Haiku-only sweep of every cluster (about $2, see cost), so a contradiction Haiku
missed once is looked at again.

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

With a 16-batch cap the first weekly runs work through the initial backlog in about five weeks.

**Option (d): Haiku → Sonnet → Opus cascade, owner question 2026-11-29.** Every cluster not in the hash cache goes
to Haiku 5.5 ($0.10 / $0.50 per million tokens up to 100K prompt tokens, 5x above) as one plain Messages API call
from the audit module, not an agent session (the cluster text is prebuilt, about 30k tokens in, 3k out, so it stays
under the 100K price step). Haiku is told to flag anything doubtful. Sonnet re-checks Haiku's flags; Opus rules on
what Sonnet confirms and writes the final finding.

| Stage | Clusters (first run / typical week, ~50% changed) | Per cluster | First run | Typical week |
|---|---|---|---|---|
| Haiku 5.5, screen | 448 / ~220 | ~$0.005 | ~$2 | ~$1 |
| Sonnet 5.5, re-check flags (20-40%) | ~90-180 / ~45-90 | ~$0.10-0.20 | ~$9-36 | ~$5-18 |
| Opus 5.5, final ruling | ~20-50 / ~10-25 | ~$0.30-0.40 | ~$6-20 | ~$3-10 |
| **Total** | | | **~$20-55** | **~$9-29 (~$40-120 a month)** |

The weekly figure is from the busiest month so far (the 2026-11-25 migration); a quieter week changes fewer
clusters. Standing-constraint bullet units add well under $1. Main risk: a contradiction Haiku misses never goes
up the chain; measure Haiku's recall on the Phase 0 hand-labelled clusters and the planted fixtures before relying
on it, and keep the monthly Haiku sweep or a small Sonnet sample of cleared clusters.

These figures are guesses until Phase 0 measures real cluster sizes and one real batch's `total_cost_usd`; replace
them then.

### Report

One GitHub issue, label `audit-plan-consistency`, rebuilt each run (the code-duplication / class-architecture
shape). Sections: "Decision-file hygiene" (M1-M3), "Release placement and order" (M4-M6), "Contradictions" (kinds
1-6, most severe first, each with both quotes, the current side and the proposed edit), "Needs an owner ruling"
(with a drafted `PENDING_DECISIONS.md` entry each), and a footer with clusters reviewed / skipped / rejected
findings and the run's cost. Decision ids `plan-consistency-d<hex>`; the owner dismisses one with a line in
`audits/DISMISSED_DECISIONS.md`, and the audit stops listing it.

**PR with the mechanical fixes** (DECISION-v1.1.0-TODO-273a, owner 2026-11-29). One PR (label
`audit-plan-consistency`, branch `audit/plan-consistency`, `report: "pr"` in the SPEC, the `todo-status` shape) that
applies only the M1/M2 fixes with one right answer:
- add a missing summary-table row for a decision section (built from its heading and TODO line), or delete a row
  whose section no longer exists;
- put sections and rows back in the ordering rule (releases newest first, TODO numbers highest first);
- repoint a TODO's decision link to the file that now holds the section (pending → completed after a ruling) and
  turn an `Owner decision pending` pointer into the `Decided …` line when the section is already in
  `COMPLETED_DECISIONS.md` (date and who taken from its Ruling line).
Anything that needs judgment stays in the issue: a pointer with no section anywhere, an id that is in both files,
an id whose TODO does not match, and every M3-M6 and Claude finding. The PR never edits planning prose. Like
`todo-status`, it is opened with `GITHUB_TOKEN`, so main's required checks do not run on it and the owner merges
with the admin bypass; a decision file edited on main after the run makes it conflict, and the next run rebuilds
the branch from main. The PR's body lists each fix with the line it changed.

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
  contradictions to have a first recall/precision baseline, and run Haiku on them and on the fixtures: its recall
  decides whether the cascade ruled in DECISION-v1.1.0-TODO-273b stands or falls back to (a).
  *Status 2026-11-29 (agent): measured (see "As built"); left: the 10 hand-labelled clusters and the real Haiku run
  on them (costs money; needs the owner's go-ahead).*
- [ ] **Phase 1, mechanical stage.** M1-M6, the fixtures and unit tests, and the PR that applies the M1/M2 fixes; wired into the issue and PR with no Claude stage
  (`mode: none`). The M1-M3 findings that exist today get fixed or dismissed in the same change, so the first
  scheduled run starts clean.
  *Status 2026-11-29 (agent): built and tested; left: the 8 judgment findings on today's tree (see "As built") need
  the owner's ruling, fix or dismissal. The one fixable finding (the `COMPLETED_DECISIONS.md` order) is left for the
  first run's PR.*
- [ ] **Phase 2, Claude stage.** Prompt, schema, cluster files, verdict cache, quote verifier; tested end to end
  with `audit_run.py prepare` + `finish` on the real repo with fake agent output, then one real agent batch on the
  hand-labelled clusters.
  *Status 2026-11-29 (agent): built; `prepare` + `finish` verified on a clone of the real repo with fake cascade
  output; left: one real batch (same go-ahead as Phase 0).*
- [x] **Phase 3, schedule.** Weekly workflow (proposed Thursday 10:07 UTC) running the cascade of DECISION-v1.1.0-TODO-273b; framework table row; audit
  status registration.
  *Done 2026-11-29 (agent): `audit-plan-consistency.yml`, Thursday 10:07 UTC; row in `../v1_0_6/audit_jobs_framework.md`
  Part 4; listed in `audit-status.yml`. Not yet run on GitHub.*
- [ ] **Phase 4, owner review after four runs.** Precision by kind (how many reported contradictions were real),
  rejected-quote rate, cost per run; retune the cluster size, rotation and the kinds list, or drop a kind that is
  mostly noise.

Done when Phases 0-4 are ticked.

## As built (2026-11-29, agent)

**Files.**
- `.github/scripts/audits/plan_consistency.py`: SPEC, the mechanical checks and fixes, the cluster builder,
  `run_batch` / `cascade_unit` (the cascade), the quote verifier, `apply`.
- `.github/prompts/audit_plan_consistency.md` (shared rules plus one `## Stage:` section per model) and
  `.github/prompts/audit_plan_consistency.schema.json` (structured output, one schema for all three stages).
- `.github/workflows/audit-plan-consistency.yml` (Thursday 10:07 UTC; `scope`: auto / all / none).
- `.github/scripts/test_audit_plan_consistency.py`: 17 tests on a fixture repo built in the test (planted case per
  check, near-misses, fake API calls). The fixture lives in the test file, not in `.github/scripts/fixtures/`.
- Framework changes, used only by this audit so far:
  - `audit_common.py`: `HAIKU = "claude-haiku-5-5"`.
  - `audit_run.py`: an `api-batch` stage (one batch through the module's `run_batch()`; writes
    `results/<batch>.json`, or `<batch>.notrun` when no unit finished) and SPEC `issue_with_pr` (publish updates
    the standing issue on every run and opens the PR only when there are edits).
  - `audit.yml`: SPEC `runner: "api"` makes the batch job install `anthropic>=1,<2` and run `api-batch` instead of
    the Claude Code agent. It needs the `ANTHROPIC_API_KEY` secret (an OAuth token does not serve direct API
    calls); the batch job's time limit rose from 30 to 60 minutes for these batches.

**API calls.** One plain Messages request per stage per unit, structured output (`output_config.format`) with
adaptive thinking; effort medium (Haiku, Sonnet) and high (Opus). Sonnet 5.5 and Opus 5.5 calls go through the beta
endpoint with the server-side refusal fallback (`fallbacks: "default"`, beta `server-side-fallback-2026-07-01`), as
recommended for those models; Haiku 5.5 has no server-side fallback. A refusal, a cut output or an API error leaves
the unit unchecked, so it stays due.

**Differences from the design above.**
- M1's "the id's release and TODO number match the TODO that points to it" is **not built**: it flagged 98 ids on
  today's tree, and `PENDING_DECISIONS.md` gives every decision a stable id (the 2026-11-25 migration renamed the
  citations but kept the ids). Decisions are also cited from TODOs other than the one that raised them.
- M2 enforces release and TODO-number order only. Suffix letters keep the file's own order: `PENDING_DECISIONS.md`
  lists them f, e, d..., `COMPLETED_DECISIONS.md` mostly a, b...; the rule does not say which.
- M1's fixes cover: a pending pointer whose decision is already ruled (becomes the Decided line, from the ruling's
  date and who and the completed row's one-line ruling), a pointer or Decided line linking the wrong file, a missing
  `PENDING_DECISIONS.md` row (from the heading), a row with no section, and the order. A missing
  `COMPLETED_DECISIONS.md` row is reported, not written: it needs a one-line ruling.
- M3's "plan header says implemented while a decision is open" half is not built (implemented audits such as
  v1.1.0-TODO-272 legitimately keep follow-up decisions open). M6 checks `v<version>-TODO-<n>` citations in open
  release TODOs only, not `<plan>.md TODO-n` citations inside plans.
- "Standing constraints" are paragraphs in the release files, not bullets, and several files file TODO checkboxes
  under that heading: a standing unit is one paragraph or top-level bullet of at least 40 characters, checkboxes
  and their indented lines excluded.
- Units with "open findings" are not re-checked: a contradiction is a decision for the owner (it stays listed, "not
  re-checked this run", until fixed, cited or dismissed), not a proposed edit. There is no rotation and no monthly
  Haiku sweep; `workflow_dispatch` with `scope: all` re-checks everything once.
- Unit ids come from the TODO's bold title (`todo-<hash>`), so a renumbered or moved TODO keeps its id, its cached
  hash and its open decisions; editing the title gives it a new id.

**Phase 0 measurements (2026-11-29, today's working tree, local `prepare`, no API calls).**
- Mechanical: 9 findings. Fixable: `COMPLETED_DECISIONS.md` order (two number-order breaks: v1.2.0-TODO-258 above
  -263, v1.0.5-TODO-174 above -189). Judgment: 6 ticked TODOs with a pending decision (v1.0.6-TODO-60, -108, -177,
  -178, -190; v1.0.7-TODO-156), `DECISION-v1.1.0-TODO-218` pending with no TODO pointing to it (v1.1.0-TODO-218
  points to the ruled -218a only), and `docs_only_scenario_runbook.md` naming v1.0.6-TODO-56, which does not link
  it back.
- Units: 500 (488 TODO clusters, 12 standing-constraint paragraphs), 13 batches of 40 at the time; the batch size was
  halved to 20 on 2026-11-29 (owner) after the switch to two screens, so a run is about 26 jobs, 4 at a time. TODO clusters: median 5,151
  characters (about 1.4k tokens), 90th percentile 47k, largest 161k (v1.2.0-TODO-21, the A/B harness with its
  plans); none cut. All units together: about 2.2M tokens. `prepare` takes about 10 s.
- Cost re-estimated from these sizes (list prices; output, thinking included, guessed at 1.5k tokens a Haiku call,
  3k Sonnet, 5k Opus; still to be replaced by a real batch's `cost_usd`): Haiku on all 500 units about $0.70;
  Sonnet on 20-40% of them about $4-8; Opus on 20-50 units about $2.50-6. **First run about $7-15; a week with half
  the units changed about $4-8.** That is well under the $20-55 / $9-29 estimated before the units existed: the
  average unit is about 4.4k tokens, not 25k.
- Cache check on a clone: after one run had checked 39 units, the next `prepare` chose the other 461; renumbering a
  TODO and editing a standing-constraint paragraph left all 39 hashes valid.

**First cascade trial (2026-11-29, agent, owner request; batch b001 = 40 units of v1.0.5-v1.0.7, run with Claude
Code subagents standing in for the API calls, so no dollar figure).**
- Haiku screen (2 agents): 15 candidates in 11 units. Sonnet verify: 2 confirmed, 13 rejected (mostly older dated
  status lines followed by newer ones, pre-split v1.0.6 wording the v1.0.7 header says keeps its meaning, and two
  limits that govern different runs). Opus: both confirmed; `finish` kept both (quotes at their lines):
  `bug_fix_plans/v1_0_5/cpp_patches_v105/README.md:269` (TODO-107 listed "not written", written as patch 12 on
  2026-10-22) and `new_feature_plans/v1_0_5/calibration_gates.md:75` (nightly fast tier; dispatch only since
  2026-11-09).
- Haiku recall check: Sonnet screened the same 40 units independently (14 candidates: 10 shared with Haiku, 5 not
  raised by Haiku). Through the same verify and rule stages, 1 of the 5 held: the Newton plan
  (`optimize_likelihood_newton_false_nonconvergence.md:343`) still prescribes `clmm_eps_g = 1e-6`, superseded by
  1e-12 in `clmm_sigma_collapse_false_convergence.md:212`. So on this batch Haiku caught **2 of the 3** real
  contradictions both screens together found (67%). One batch is too small for a rate; repeat on more batches
  (and the hand-labelled clusters) before Phase 4 decides between keeping Haiku, a Sonnet screen, or the 1/8
  Sonnet sample of Haiku-cleared units suggested in "Models and cost".

**Second trial and the switch to two screens (2026-11-29, agent; owner ruled "use both Sonnet and Haiku").**
- Batches b002 (v1.0.5-v1.0.7) and b006 (mostly v1.1.0, some later releases), 80 units, both models screening every
  unit. 80 distinct candidates after merging (16 + 10 only Haiku, 21 + 23 only Sonnet, 2 + 8 both); Sonnet verify
  confirmed 31 (27 distinct across the two batches); Opus confirmed 20 distinct (6 duplicates of the same stale
  text, 1 not real). Haiku's screen had raised 13 of the 20, Sonnet's 17.
- With b001, 22 distinct real contradictions: **Haiku screen 14 (~64%), Sonnet screen 19 (~86%), both screens
  together 22** (by construction: the reference is what the two found together; anything both missed is not
  counted). Typical findings: plan headers still naming the release a TODO moved from; citations of renumbered or
  non-existent TODOs (`TODO-35` for v1.0.6-TODO-7, `TODO-5c`); plan status text contradicting the plan's own ticked
  TODOs; one numeric conflict (`variance_component` <= 0 in §2A vs <= 1e-8 relative in §2B,
  `model_diagnostics_framework.md`).
- Code: `cascade_unit` runs `SCREENS` (Haiku, Sonnet) independently, merges their candidates (same file pair, lines
  within 5), then `STAGES` (Sonnet verify, Opus rule). `CLUSTER_RULES` is `2026-11-29.2`, so every unit is re-screened
  once by both. A unit with no candidate costs two calls. The report's info line counts candidates only-Haiku /
  only-Sonnet / both.
- Cost re-estimated (list prices, measured unit sizes): about $13 for a full pass, $6-7 a typical week (Sonnet's
  screen is most of it).
- Seen but not reportable by a unit: a stale citation whose two sides sit in different units (the Haiku screen of
  b002 noticed `release_v1_0_7.md TODO-35` cited for same-binary failures). Extending M6 to `<plan>.md TODO-n` and
  `release_vX.md TODO-n` citations inside plans would catch these mechanically.
