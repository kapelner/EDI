[← Campaign 2026-12-16-07f89a8a summary](README.md)

# Class SurvivalLogRank

Part of the [Classes index](classes.md). Response type: survival. Status: null effect in progress, power effects not started. Verdict: **pass so far**.

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/class-SurvivalLogRank-dark.png"><img alt="SurvivalLogRank convergence of the error with n" src="figures/class-SurvivalLogRank.png"></picture>

Convergence verdicts (worst over designs, formulas and effects; provisional until the class is complete):

| procedure | metric | verdict |
|---|---|---|
| estimator | bias | undetermined |
| wald | coverage | undetermined |
| estimator | mse | undetermined |
| wald | se_ratio | undetermined |
| rand | size | not applicable |
| wald | size | undetermined |

Null effect: 54 cells (0 failing). Size, coverage and bias / SD against the level each is held to.

| design | n | formula | procedure | size | coverage | bias / SD | size level | coverage level | verdict |
|---|---|---|---|---|---|---|---|---|---|
| Fixed:Blocking | 50 | `~.` | rand | 0.043 |  | -0.0061 | 0.05 | 0.95 | ok |
| Fixed:Blocking | 50 | `~.` | wald | 0.049 | 0.951 | -0.0061 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 50 | `~1` | rand | 0.043 |  | -0.0061 | 0.05 | 0.95 | ok |
| Fixed:Blocking | 50 | `~1` | wald | 0.049 | 0.951 | -0.0061 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~.` | rand | 0.042 |  | 0.05 | 0.05 | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~.` | wald | 0.021 | 0.979 | 0.05 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~1` | rand | 0.042 |  | 0.05 | 0.05 | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~1` | wald | 0.021 | 0.979 | 0.05 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | `~.` | wald | 0.046 | 0.954 | 0.041 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | `~1` | wald | 0.046 | 0.954 | 0.041 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | `~.` | rand | 0.056 |  | -0.026 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks | 50 | `~.` | wald | 0.045 | 0.955 | -0.026 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | `~1` | rand | 0.056 |  | -0.026 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks | 50 | `~1` | wald | 0.045 | 0.955 | -0.026 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | `~.` | rand | 0.049 |  | -0.024 | 0.05 | 0.95 | ok |
| SeqOneByOne:Efron | 50 | `~.` | wald | 0.059 | 0.941 | -0.024 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | `~1` | rand | 0.049 |  | -0.024 | 0.05 | 0.95 | ok |
| SeqOneByOne:Efron | 50 | `~1` | wald | 0.059 | 0.941 | -0.024 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | `~.` | rand | 0.045 |  | 0.0098 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD | 50 | `~.` | wald | 0.05 | 0.95 | 0.0098 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | `~1` | rand | 0.045 |  | 0.0098 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD | 50 | `~1` | wald | 0.05 | 0.95 | 0.0098 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~.` | rand | 0.052 |  | -0.025 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~.` | wald | 0.084 | 0.916 | -0.025 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~1` | rand | 0.052 |  | -0.025 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~1` | wald | 0.084 | 0.916 | -0.025 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | `~.` | rand | 0.048 |  | 0.018 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | `~.` | wald | 0.039 | 0.961 | 0.018 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | `~1` | rand | 0.048 |  | 0.018 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | `~1` | wald | 0.039 | 0.961 | 0.018 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~.` | rand | 0.052 |  | 0.0026 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~.` | wald | 0.036 | 0.964 | 0.0026 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~1` | rand | 0.052 |  | 0.0026 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~1` | wald | 0.036 | 0.964 | 0.0026 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | `~.` | rand | 0.04 |  | 0.0011 | 0.05 | 0.95 | ok |
| SeqOneByOne:PocockSimon | 50 | `~.` | wald | 0.039 | 0.961 | 0.0011 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | `~1` | rand | 0.04 |  | 0.0011 | 0.05 | 0.95 | ok |
| SeqOneByOne:PocockSimon | 50 | `~1` | wald | 0.039 | 0.961 | 0.0011 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~.` | rand | 0.056 |  | 0.016 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~.` | wald | 0.058 | 0.942 | 0.016 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~1` | rand | 0.056 |  | 0.016 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~1` | wald | 0.058 | 0.942 | 0.016 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~.` | rand | 0.049 |  | -0.018 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~.` | wald | 0.075 | 0.925 | -0.018 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~1` | rand | 0.049 |  | -0.018 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~1` | wald | 0.075 | 0.925 | -0.018 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | `~.` | rand | 0.053 |  | 0.0064 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR | 50 | `~.` | wald | 0.059 | 0.941 | 0.0064 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | `~1` | rand | 0.053 |  | 0.0064 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR | 50 | `~1` | wald | 0.059 | 0.941 | 0.0064 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | `~.` | rand | 0.047 |  | 0.021 | 0.05 | 0.95 | ok |
| SeqOneByOne:Urn | 50 | `~.` | wald | 0.059 | 0.941 | 0.021 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | `~1` | rand | 0.047 |  | 0.021 | 0.05 | 0.95 | ok |
| SeqOneByOne:Urn | 50 | `~1` | wald | 0.059 | 0.941 | 0.021 | 0.1 | 0.9 | ok |

[← Campaign 2026-12-16-07f89a8a summary](README.md)
