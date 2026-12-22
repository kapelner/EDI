# Audit scores

Generated 2026-12-21 by `.github/scripts/audit_scores.py` (v1.1.0-TODO-278) over the runs since 2026-09-22: 365 run(s) of 28 audit(s). One row per run is in [`audit_scores.csv`](audit_scores.csv). Do not edit by hand; the monthly `audit-scores.yml` job rewrites both files.

**Accepted**: applied by a merged audit PR, cited by a release TODO or a completed decision, or research triaged adopt/investigate. **Dismissed**: rejected in the PR, listed in `DISMISSED_DECISIONS.md`, or triaged reject. **Resolved**: no longer found, with no ruling naming it (not counted as accepted). **Acceptance** = accepted / (accepted + dismissed). Days to ruling and to merge are medians of the per-run medians.

## Audits with a model cost, by accepted findings per dollar

| Audit | Runs | Cost ($) | Accepted | Per $ | $ per accepted | Dismissed | Acceptance | Resolved | Open | Days to ruling | Days to merge |
|---|---|---|---|---|---|---|---|---|---|---|---|
| `dead-code` | 11 | 1.38 (1 run(s) with a cost missing) | 20 | 14.467 | 0.07 | 0 | 1 | 0 | 0 | 0.35 | 0.02 |
| `code-duplication` | 7 | 19.58 | 142 | 7.253 | 0.14 | 1 | 0.993 | 58 | 57 | 1.03 |  |
| `source-comment-rot` | 12 | 20.87 | 59 | 2.827 | 0.35 | 16 | 0.787 | 0 | 21 | 0.84 | 0.2 |
| `docs-scenarios` | 7 | 85.21 (3 run(s) with a cost missing) | 111 | 1.303 | 0.77 | 26 | 0.81 | 0 | 153 | 1.68 | 0.35 |
| `compiled-code` | 15 | 12.72 | 16 | 1.258 | 0.8 | 41 | 0.281 | 8 | 20 | 0.96 | 0.41 |
| `rpy-parity` | 58 | 38.40 (2 run(s) with a cost missing) | 47 | 1.224 | 0.82 | 11 | 0.81 | 44 | 221 | 0.27 | 0.1 |
| `untested-code` | 4 | 14.28 | 15 | 1.051 | 0.95 | 0 | 1 | 5 | 10 | 7 | 0.17 |
| `rd` | 12 | 77.23 | 71 | 0.919 | 1.09 | 41 | 0.634 | 227 | 318 | 2.13 | 0.17 |
| `todo-status` | 12 | 103.88 | 84 | 0.809 | 1.24 | 9 | 0.903 | 1 | 25 | 0.68 | 0.13 |
| `numerical-robustness` | 12 | 49.74 (1 run(s) with a cost missing) | 33 | 0.663 | 1.51 | 0 | 1 | 0 | 7 | 0.69 | 0.35 |
| `thread-rng` | 12 | 27.77 | 8 | 0.288 | 3.47 | 0 | 1 | 0 | 1 | 0.32 | 0.01 |
| `docs-claims` | 12 | 61.12 (1 run(s) with a cost missing) | 15 | 0.245 | 4.07 | 45 | 0.25 | 0 | 23 | 3.05 |  |
| `algorithm-research` | 27 | 381.45 | 85 | 0.223 | 4.49 | 20 | 0.81 | 0 | 199 | 1 | 0 |
| `class-architecture` | 1 | 3.50 | 0 | 0 |  | 0 |  | 0 | 17 |  |  |
| `news-version` | 11 | 8.93 (1 run(s) with a cost missing) | 0 | 0 |  | 5 | 0 | 8 | 1 | 3.06 |  |
| `privacy` | 11 | 0.30 | 0 | 0 |  | 0 |  | 1 | 0 |  |  |
| `readme-drift` | 12 | 10.63 | 0 | 0 |  | 1 | 0 | 1 | 10 | 3.05 |  |
| `reference-check` | 11 | 3.08 | 0 | 0 |  | 0 |  | 1 | 1 |  |  |

## Audits with no model cost (mechanical checks), by accepted findings

| Audit | Runs | Runner min | Accepted | Dismissed | Acceptance | Resolved | Open | Days to ruling | Days to merge | Uncosted agent runs |
|---|---|---|---|---|---|---|---|---|---|---|
| `allowlist-hygiene` | 11 | 40 | 765 | 0 | 1 | 4 | 1441 | 6.79 | 0.15 | 0 |
| `ci-self-check` | 11 | 40 | 8 | 0 | 1 | 5 | 21 | 0.6 |  | 0 |
| `generated-drift` | 10 | 42 | 4 | 0 | 1 | 0 | 2 | 0.83 | 0.3 | 0 |
| `message-args` | 5 | 8 | 3 | 0 | 1 | 0 | 1 | 0 |  | 0 |
| `test-suite-health` | 10 | 79 | 3 | 12 | 0.2 | 0 | 28 | 3.38 | 0.18 | 0 |
| `cran-watcher` | 36 | 52 | 0 | 0 |  | 2 | 0 |  |  | 0 |
| `dependency-license` | 11 | 23 | 0 | 0 |  | 0 | 3 |  |  | 0 |
| `plan-consistency` | 1 | 8 | 0 | 0 |  | 0 | 80 |  |  | 1 |
| `python-vulns` | 11 | 18 | 0 | 0 |  | 0 | 0 |  |  | 0 |
| `results-freshness` | 12 | 42 | 0 | 0 |  | 1871 | 1156 |  |  | 0 |

## Caveats

- 10 run(s) had an agent job whose cost was not found (log expired, or the job stopped before Claude Code reported a result): their cost counts as $0, so these audits look cheaper than they were.
- Costs are Claude Code's own `total_cost_usd` (list prices), also when the job ran on the subscription token.
- A finding counts for the run that first raised it; a later run that re-reads it adds nothing.
