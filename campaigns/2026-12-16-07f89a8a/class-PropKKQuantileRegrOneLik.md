[← Campaign 2026-12-16-07f89a8a summary](README.md)

# Class PropKKQuantileRegrOneLik

Part of the [Classes index](classes.md). Response type: proportion. Status: null effect in progress, power effects not started. Verdict: **pass so far**.

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/class-PropKKQuantileRegrOneLik-dark.png"><img alt="PropKKQuantileRegrOneLik convergence of the error with n" src="figures/class-PropKKQuantileRegrOneLik.png"></picture>

Convergence verdicts (worst over designs, formulas and effects; provisional until the class is complete):

| procedure | metric | verdict |
|---|---|---|
| estimator | bias | undetermined |
| wald | coverage | slower |
| estimator | mse | faster |
| wald | se_ratio | slower |
| rand | size | not applicable |
| wald | size | slower |

Null effect: 12 cells (0 failing). Size, coverage and bias / SD against the level each is held to.

| design | n | formula | procedure | size | coverage | bias / SD | size level | coverage level | verdict |
|---|---|---|---|---|---|---|---|---|---|
| Fixed:BinaryMatch | 50 | `~.` | rand | 0.039 |  | 0.025 | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 200 | `~.` | rand | 0.035 |  | 0.02 | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 1000 | `~.` | rand | 0.056 |  | 0.011 | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 50 | `~.` | wald | 0 | 1 | 0.025 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~.` | wald | 0.004 | 0.996 | 0.02 | 0.0815 | 0.919 | ok |
| Fixed:BinaryMatch | 1000 | `~.` | wald | 0.024 | 0.976 | 0.011 | 0.0608 | 0.939 | ok |
| Fixed:BinaryMatch | 50 | `~1` | rand | 0.028 |  | 0.0067 | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 200 | `~1` | rand | 0.037 |  | 0.0086 | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 1000 | `~1` | rand | 0.039 |  | 0.021 | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 50 | `~1` | wald | 0 | 1 | 0.0067 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~1` | wald | 0.003 | 0.997 | 0.0086 | 0.0815 | 0.919 | ok |
| Fixed:BinaryMatch | 1000 | `~1` | wald | 0.021 | 0.979 | 0.021 | 0.0608 | 0.939 | ok |

[← Campaign 2026-12-16-07f89a8a summary](README.md)
