[← Campaign 2026-12-16-07f89a8a summary](README.md)

# Class IncidCMH

Part of the [Classes index](classes.md). Response type: incidence. Status: null effect complete, power effects complete. Verdict: **pass**.

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/class-IncidCMH-dark.png"><img alt="IncidCMH convergence of the error with n" src="figures/class-IncidCMH.png"></picture>

Convergence verdicts (worst over designs, formulas and effects; provisional until the class is complete):

| procedure | metric | verdict |
|---|---|---|
| estimator | bias | undetermined |
| wald | coverage | undetermined |
| estimator | mse | slower |
| wald | se_ratio | undetermined |
| wald | size | undetermined |

Null effect: 6 cells (0 failing). Size, coverage and bias / SD against the level each is held to.

| design | n | formula | procedure | size | coverage | bias / SD | size level | coverage level | verdict |
|---|---|---|---|---|---|---|---|---|---|
| Fixed:OptimalBlocks | 50 | `~.` | wald | 0.055 | 0.945 | 0.013 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | `~.` | wald | 0.06 | 0.94 | 0.0091 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks | 1000 | `~.` | wald | 0.053 | 0.947 | 0.0043 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks | 50 | `~1` | wald | 0.055 | 0.945 | 0.013 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | `~1` | wald | 0.06 | 0.94 | 0.0091 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks | 1000 | `~1` | wald | 0.053 | 0.947 | 0.0043 | 0.0525 | 0.948 | ok |

Power effects: 12 cells (0 failing coverage).

| design | n | effect | formula | procedure | power | coverage of the true estimand | coverage level | verdict |
|---|---|---|---|---|---|---|---|---|
| Fixed:OptimalBlocks | 50 | power20 | `~.` | wald | 0.164 | 0.97 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~.` | wald | 0.172 | 0.946 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | wald | 0.406 | 0.958 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~.` | wald | 0.44 | 0.926 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | wald | 0.644 | 0.97 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~.` | wald | 0.772 | 0.946 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~1` | wald | 0.164 | 0.97 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~1` | wald | 0.172 | 0.946 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~1` | wald | 0.406 | 0.958 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~1` | wald | 0.44 | 0.926 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~1` | wald | 0.644 | 0.97 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~1` | wald | 0.772 | 0.946 | 0.938 | ok |

[← Campaign 2026-12-16-07f89a8a summary](README.md)
