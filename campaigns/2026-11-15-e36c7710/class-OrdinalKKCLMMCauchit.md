[← Campaign 2026-11-15-e36c7710 summary](README.md)

# Class OrdinalKKCLMMCauchit

Part of the [Classes index](classes.md). Response type: ordinal. Status: null effect complete, power effects complete. Verdict: **pass**.

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/class-OrdinalKKCLMMCauchit-dark.png"><img alt="OrdinalKKCLMMCauchit convergence of the error with n" src="figures/class-OrdinalKKCLMMCauchit.png"></picture>

Convergence verdicts (worst over designs, formulas and effects; provisional until the class is complete):

| procedure | metric | verdict |
|---|---|---|
| estimator (bias) | bias | consistent |
| wald | coverage | undetermined |
| rand | size | not applicable |
| wald | size | undetermined |

Null effect: 48 cells (0 failing). Size, coverage and bias / SD against the level each is held to.

| design | n | formula | procedure | size | coverage | bias / SD | size level | coverage level | verdict |
|---|---|---|---|---|---|---|---|---|---|
| Fixed:BinaryMatch | 50 | `~.` | rand | 0.0601 |  | -0.035 | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 200 | `~.` | rand | 0.058 |  | 0.028 | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 1000 | `~.` | rand | 0.054 |  | -0.035 | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 50 | `~.` | wald | 0.0641 | 0.936 | -0.035 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~.` | wald | 0.081 | 0.919 | 0.028 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 1000 | `~.` | wald | 0.074 | 0.926 | -0.035 | 0.055 | 0.945 | ok |
| Fixed:BinaryMatch | 50 | `~1` | rand | 0.063 |  | -0.0053 | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 200 | `~1` | rand | 0.046 |  | 0.038 | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 1000 | `~1` | rand | 0.07 |  | -0.03 | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 50 | `~1` | wald | 0.014 | 0.986 | -0.0053 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~1` | wald | 0.037 | 0.963 | 0.038 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 1000 | `~1` | wald | 0.072 | 0.928 | -0.03 | 0.055 | 0.945 | ok |
| SeqOneByOne:KK14 | 50 | `~.` | rand | 0.0454 |  | -0.027 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | `~.` | rand | 0.049 |  | -0.0061 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 1000 | `~.` | rand | 0.0542 |  | 0.032 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | `~.` | wald | 0.0521 | 0.948 | -0.027 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | `~.` | wald | 0.07 | 0.93 | -0.0061 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 1000 | `~.` | wald | 0.0743 | 0.926 | 0.032 | 0.055 | 0.945 | ok |
| SeqOneByOne:KK14 | 50 | `~1` | rand | 0.05 |  | 0.028 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | `~1` | rand | 0.052 |  | 0.0042 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 1000 | `~1` | rand | 0.0522 |  | 0.044 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | `~1` | wald | 0.015 | 0.985 | 0.028 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | `~1` | wald | 0.037 | 0.963 | 0.0042 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 1000 | `~1` | wald | 0.0462 | 0.954 | 0.044 | 0.055 | 0.945 | ok |
| SeqOneByOne:KK21 | 50 | `~.` | rand | 0.0452 |  | -0.016 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | `~.` | rand | 0.059 |  | 0.0093 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21 | 1000 | `~.` | rand | 0.0467 |  | 0.027 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | `~.` | wald | 0.0475 | 0.952 | -0.016 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~.` | wald | 0.063 | 0.937 | 0.0093 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 1000 | `~.` | wald | 0.0772 | 0.923 | 0.027 | 0.055 | 0.945 | ok |
| SeqOneByOne:KK21 | 50 | `~1` | rand | 0.038 |  | -0.0008 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | `~1` | rand | 0.046 |  | 0.019 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21 | 1000 | `~1` | rand | 0.0508 |  | 0.046 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | `~1` | wald | 0.006 | 0.994 | -0.0008 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~1` | wald | 0.043 | 0.957 | 0.019 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 1000 | `~1` | wald | 0.0528 | 0.947 | 0.046 | 0.055 | 0.945 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~.` | rand | 0.045 |  | -0.0086 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~.` | rand | 0.043 |  | 0.065 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~.` | rand | 0.0652 |  | 0.094 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~.` | wald | 0.0356 | 0.964 | -0.0086 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~.` | wald | 0.062 | 0.938 | 0.065 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~.` | wald | 0.0804 | 0.92 | 0.094 | 0.055 | 0.945 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~1` | rand | 0.06 |  | -0.025 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~1` | rand | 0.044 |  | 0.05 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~1` | rand | 0.0587 |  | 0.12 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~1` | wald | 0.014 | 0.986 | -0.025 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~1` | wald | 0.026 | 0.974 | 0.05 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~1` | wald | 0.0522 | 0.948 | 0.12 | 0.055 | 0.945 | ok |

Power effects: 48 cells (0 failing coverage).

| design | n | effect | formula | procedure | power | coverage of the true estimand | coverage level | verdict |
|---|---|---|---|---|---|---|---|---|
| Fixed:BinaryMatch | 50 | power20 | `~.` | rand | 0.149 |  | 0.95 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~.` | rand | 0.365 |  | 0.95 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~.` | rand | 0.578 |  | 0.95 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~.` | wald | 0.147 |  | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~.` | wald | 0.282 |  | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~.` | wald | 0.395 |  | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~1` | rand | 0.16 |  | 0.95 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~1` | rand | 0.384 |  | 0.95 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~1` | rand | 0.608 |  | 0.95 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~1` | wald | 0.044 |  | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~1` | wald | 0.112 |  | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~1` | wald | 0.15 |  | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | rand | 0.137 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | rand | 0.267 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | rand | 0.474 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | wald | 0.127 |  | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | wald | 0.259 |  | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | wald | 0.376 |  | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~1` | rand | 0.122 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~1` | rand | 0.307 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~1` | rand | 0.512 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~1` | wald | 0.03 |  | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~1` | wald | 0.0741 |  | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~1` | wald | 0.131 |  | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | rand | 0.124 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | rand | 0.278 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | rand | 0.474 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | wald | 0.0891 |  | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | wald | 0.209 |  | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | wald | 0.364 |  | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~1` | rand | 0.118 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~1` | rand | 0.301 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~1` | rand | 0.561 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~1` | wald | 0.034 |  | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~1` | wald | 0.092 |  | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~1` | wald | 0.11 |  | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | rand | 0.124 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | rand | 0.287 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | rand | 0.507 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | wald | 0.107 |  | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | wald | 0.238 |  | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | wald | 0.379 |  | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~1` | rand | 0.124 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~1` | rand | 0.284 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~1` | rand | 0.542 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~1` | wald | 0.042 |  | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~1` | wald | 0.08 |  | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~1` | wald | 0.116 |  | 0.9 | ok |

[← Campaign 2026-11-15-e36c7710 summary](README.md)
