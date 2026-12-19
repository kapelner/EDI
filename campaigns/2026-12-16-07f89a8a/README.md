# EDI calibration study: campaign 2026-12-16-07f89a8a

**In progress: provisional.** Cells fill in as waves finish; the size / coverage gate is applied when the campaign completes.

Simulated at EDI commit [`07f89a8a`](https://github.com/kapelner/EDI/commit/07f89a8adacba5ff96e919ac0b97c1cc5efca84e) (started 2026-12-16T23:07Z); analysed at [`e2de5c19`](https://github.com/kapelner/EDI/commit/e2de5c192f10792cd68c9e0dea336673bc3552e2).

## Summary

Progress: 4511224 of 13402300 replicates (33%) after wave 9; 4508 of 19955 cells complete, 0 abandoned.

24242 null cells and 0 power cells have results; 51785 of the plan's 138703 tests (null size and coverage, coverage of the true estimand at the power effects) have a p-value from a completed cell. Two-stage gate: Benjamini-Hochberg q < 0.05 over all 138703 tests of the plan on the screening replicates (a test enters with its p-value when its cell's screening replicates are all in and counts as p = 1 until then, so a flag is never withdrawn; only "not flagged" is provisional) flags **47** test(s); each flagged test is re-run on fresh replicates and fails only if those alone reject at 0.01 / 138703, fixed in advance, so a confirmed failure is final when it is made.

Confirmation so far: 5 confirmed failing, 42 pending, 0 could not be confirmed (counted as failing), 0 cleared. Failing null cells so far (provisional): **37**.

618 design-mismatch null cell(s) are conservative (expected: model SE ignores the design); reported, never failed.

Real-data null (v1.1.0-TODO-271): 369 cell(s) on 6 real outcome(s), 2 failing (provisional until the campaign completes); randomization-test exactness: 93 checked, 0 anticonservative, 2 conservative. See the Real-data null page.

Low-yield cells (finite p-values, or finite CIs, in fewer than 0.5 of the replicates; at least 30 replicates): **268** (reported, not gated).

Classes: 0 complete, 87 in progress, 14 not started ([Classes](classes.md)).

Slow-unit cap: 16 screening unit(s) (OrdinalKKCLMM, OrdinalKKCLMMCauchit, OrdinalKKCLMMCloglog, OrdinalKKCLMMProbit) run at most 300 replicates, because the planner's measured cost was above 300 single-core seconds per replicate (`rep_cap` in [`plan.csv`](plan.csv)); their tables give each cell's own replicate count.

A red campaign is one whose `analyze` job's last step, `Gate verdict`, failed: confirmed failing cells (a calibration result).
Any other failed step or job is a bug in the check itself (annotation "Calibration CI bug"), not a result.

## Contents

| Page | Contents |
|---|---|
| [Real-data null](real-null.md) | size and coverage on real outcomes with the assignment redrawn (the campaign's first waves) |
| [Failing cells: continuous](failing-continuous.md) | 0 failing cell(s) |
| [Failing cells: incidence](failing-incidence.md) | 1 failing cell(s) |
| [Failing cells: count](failing-count.md) | 36 failing cell(s) |
| [Failing cells: proportion](failing-proportion.md) | 0 failing cell(s) |
| [Failing cells: survival](failing-survival.md) | 0 failing cell(s) |
| [Failing cells: ordinal](failing-ordinal.md) | pending (not run yet) |
| [Screen flags and confirmation](flags.md) | every test the screen flagged, with its confirmation verdict |
| [Low-yield cells](low-yield.md) | cells whose p-values or CIs are NA in most replicates, so mostly untested |
| [Fit warnings](warnings.md) | cells whose fits raised warnings; model-changing ones (dropped covariates, boundary, non-convergence) listed |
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
