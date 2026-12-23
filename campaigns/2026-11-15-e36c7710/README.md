# EDI calibration study: campaign 2026-11-15-e36c7710

**Complete.**

Simulated at EDI commit [`e36c7710`](https://github.com/kapelner/EDI/commit/e36c77103826bbd7e0f1a475a6c598d1f59d949d) (started 2026-11-15T17:22Z); analysed at [`5cf7c37a`](https://github.com/kapelner/EDI/commit/5cf7c37ab791495e626929b74b7b4c7410d6bbe1).

## Summary

Progress: 19800436 of 19802000 replicates (99%) after wave 63; 21219 of 21226 cells complete, 7 abandoned.

39826 null cells and 79380 power cells have results; 122991 of the plan's 129978 tests (null size and coverage, coverage of the true estimand at the power effects) have a p-value from a completed cell. Two-stage gate: Benjamini-Hochberg q < 0.05 over all 129978 tests of the plan on the screening replicates (a test enters with its p-value when its cell's screening replicates are all in and counts as p = 1 until then, so a flag is never withdrawn; only "not flagged" is provisional) flags **3874** test(s); each flagged test is re-run on fresh replicates and fails only if those alone reject at 0.01 / 129978, fixed in advance, so a confirmed failure is final when it is made.

Confirmation: 3479 confirmed failing, 0 pending, 0 could not be confirmed (counted as failing), 395 cleared. Failing null cells: **914**.

770 design-mismatch null cell(s) are conservative (expected: model SE ignores the design); reported, never failed.

Classes: 98 complete, 2 in progress, 0 not started ([Classes](classes.md)).

Slow-unit cap: 20 screening unit(s) (CountKKGLMM, OrdinalKKCLMM, OrdinalKKCLMMCauchit, OrdinalKKCLMMCloglog, OrdinalKKCLMMProbit) run at most 300 replicates, because the planner's measured cost was above 300 single-core seconds per replicate (`rep_cap` in [`plan.csv`](plan.csv)); their tables give each cell's own replicate count.

A red campaign is one whose `analyze` job's last step, `Gate verdict`, failed: confirmed failing cells (a calibration result).
Any other failed step or job is a bug in the check itself (annotation "Calibration CI bug"), not a result.

## Contents

| Page | Contents |
|---|---|
| [Failing cells: continuous](failing-continuous.md) | 2 failing cell(s) |
| [Failing cells: incidence](failing-incidence.md) | 52 failing cell(s) |
| [Failing cells: count](failing-count.md) | 770 failing cell(s) |
| [Failing cells: proportion](failing-proportion.md) | 0 failing cell(s) |
| [Failing cells: survival](failing-survival.md) | 33 failing cell(s) |
| [Failing cells: ordinal](failing-ordinal.md) | 57 failing cell(s) |
| [Screen flags and confirmation](flags.md) | every test the screen flagged, with its confirmation verdict |
| [Null bias](null-bias.md) | bias at beta_T = 0, `bias_sd_large_n` flag (reported, not gated) |
| [Coverage and bias away from the null](nonnull.md) | gated coverage of the true estimand, bias at beta_T != 0 |
| [Design comparison and power](designs.md) | paired power tests between designs |
| [Covariate balance](balance.md) | each design's covariate imbalance: Mahalanobis, SMD, variance ratio, KS, energy |
| [Classes](classes.md) | every class: status, verdict and its own page (figure, cells) |
| [Convergence slopes](convergence.md) | error versus n_eff against the registry's expected order |
| [Figures: continuous](figures-continuous.md) | null and non-null figures |
| [Figures: incidence](figures-incidence.md) | null and non-null figures |
| [Figures: count](figures-count.md) | null and non-null figures |
| [Figures: proportion](figures-proportion.md) | null and non-null figures |
| [Figures: survival](figures-survival.md) | null and non-null figures |
| [Figures: ordinal](figures-ordinal.md) | null and non-null figures |
| [Data](data.md) | tables, raw rows, column descriptions |
| [About this study](about.md) | design of the study, levels, gate |

## Data

Tables as CSV, raw replicate rows as workflow artifacts: see [Data](data.md).

## About this study

Every month EDI re-runs a simulation study of its own inference procedures and publishes the results here, failures included. How the data are generated, the level each cell is held to and the two-stage gate are on the [About page](about.md).
