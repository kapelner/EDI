[← Campaign 2026-12-16-07f89a8a summary](README.md)

# Class IncidExactBinomial

Part of the [Classes index](classes.md). Response type: incidence. Status: null effect complete, power effects complete. Verdict: **pass**.

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/class-IncidExactBinomial-dark.png"><img alt="IncidExactBinomial convergence of the error with n" src="figures/class-IncidExactBinomial.png"></picture>

Convergence verdicts (worst over designs, formulas and effects; provisional until the class is complete):

| procedure | metric | verdict |
|---|---|---|
| estimator | bias | undetermined |
| exact | coverage | not applicable |
| estimator | mse | faster |
| exact | se_ratio | slower |
| exact | size | not applicable |

Null effect: 24 cells (0 failing). Size, coverage and bias / SD against the level each is held to.

| design | n | formula | procedure | size | coverage | bias / SD | size level | coverage level | verdict |
|---|---|---|---|---|---|---|---|---|---|
| Fixed:BinaryMatch | 50 | `~.` | exact | 0.018 | 0.984 | 0.017 | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 200 | `~.` | exact | 0.041 | 0.959 | -0.063 | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 1000 | `~.` | exact | 0.047 | 0.953 | 0.0032 | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 50 | `~1` | exact | 0.018 | 0.984 | 0.017 | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 200 | `~1` | exact | 0.041 | 0.959 | -0.063 | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 1000 | `~1` | exact | 0.047 | 0.953 | 0.0032 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | `~.` | exact | 0.025 | 0.982 | -0.05 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | `~.` | exact | 0.033 | 0.967 | 0.025 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 1000 | `~.` | exact | 0.037 | 0.963 | -0.022 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | `~1` | exact | 0.025 | 0.982 | -0.05 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | `~1` | exact | 0.033 | 0.967 | 0.025 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 1000 | `~1` | exact | 0.037 | 0.963 | -0.022 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | `~.` | exact | 0.016 | 0.992 | -0.015 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | `~.` | exact | 0.033 | 0.967 | 0.013 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21 | 1000 | `~.` | exact | 0.049 | 0.951 | -0.0026 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | `~1` | exact | 0.016 | 0.992 | -0.015 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | `~1` | exact | 0.033 | 0.967 | 0.013 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21 | 1000 | `~1` | exact | 0.049 | 0.951 | -0.0026 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~.` | exact | 0.026 | 0.987 | -0.035 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~.` | exact | 0.036 | 0.964 | 0.058 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~.` | exact | 0.046 | 0.954 | -0.034 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~1` | exact | 0.026 | 0.987 | -0.035 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~1` | exact | 0.036 | 0.964 | 0.058 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~1` | exact | 0.046 | 0.954 | -0.034 | 0.05 | 0.95 | ok |

Power effects: 48 cells (0 failing coverage).

| design | n | effect | formula | procedure | power | coverage of the true estimand | coverage level | verdict |
|---|---|---|---|---|---|---|---|---|
| Fixed:BinaryMatch | 50 | power20 | `~.` | exact | 0.09 |  | 0.95 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~.` | exact | 0.122 |  | 0.95 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~.` | exact | 0.302 |  | 0.95 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~.` | exact | 0.388 |  | 0.95 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~.` | exact | 0.536 |  | 0.95 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~.` | exact | 0.702 |  | 0.95 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~1` | exact | 0.09 |  | 0.95 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~1` | exact | 0.122 |  | 0.95 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~1` | exact | 0.302 |  | 0.95 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~1` | exact | 0.388 |  | 0.95 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~1` | exact | 0.536 |  | 0.95 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~1` | exact | 0.702 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | exact | 0.066 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~.` | exact | 0.144 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | exact | 0.22 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~.` | exact | 0.394 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | exact | 0.394 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~.` | exact | 0.658 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~1` | exact | 0.066 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~1` | exact | 0.144 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~1` | exact | 0.22 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~1` | exact | 0.394 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~1` | exact | 0.394 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~1` | exact | 0.658 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | exact | 0.062 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~.` | exact | 0.142 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | exact | 0.222 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~.` | exact | 0.402 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | exact | 0.414 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~.` | exact | 0.678 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~1` | exact | 0.062 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~1` | exact | 0.142 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~1` | exact | 0.222 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~1` | exact | 0.402 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~1` | exact | 0.414 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~1` | exact | 0.678 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | exact | 0.074 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~.` | exact | 0.162 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | exact | 0.226 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~.` | exact | 0.39 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | exact | 0.43 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~.` | exact | 0.678 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~1` | exact | 0.074 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~1` | exact | 0.162 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~1` | exact | 0.226 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~1` | exact | 0.39 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~1` | exact | 0.43 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~1` | exact | 0.678 |  | 0.95 | ok |

[← Campaign 2026-12-16-07f89a8a summary](README.md)
