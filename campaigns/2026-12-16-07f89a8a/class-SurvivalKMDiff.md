[← Campaign 2026-12-16-07f89a8a summary](README.md)

# Class SurvivalKMDiff

Part of the [Classes index](classes.md). Response type: survival. Status: null effect in progress, power effects not started. Verdict: **pass so far**.

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/class-SurvivalKMDiff-dark.png"><img alt="SurvivalKMDiff convergence of the error with n" src="figures/class-SurvivalKMDiff.png"></picture>

Convergence verdicts (worst over designs, formulas and effects; provisional until the class is complete):

| procedure | metric | verdict |
|---|---|---|
| estimator | bias | undetermined |
| wald | coverage | undetermined |
| estimator | mse | undetermined |
| wald | se_ratio | undetermined |
| rand | size | not applicable |
| wald | size | undetermined |

Null effect: 74 cells (0 failing). Size, coverage and bias / SD against the level each is held to.

| design | n | formula | procedure | size | coverage | bias / SD | size level | coverage level | verdict |
|---|---|---|---|---|---|---|---|---|---|
| Fixed:Bernoulli@0.2 | 200 | `~.` | rand | 0.043 |  | 0.07 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~.` | wald | 0.0289 | 0.971 | 0.07 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~1` | rand | 0.043 |  | 0.07 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~1` | wald | 0.0289 | 0.971 | 0.07 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 50 | `~.` | rand | 0.046 |  | 0.0069 | 0.05 | 0.95 | ok |
| Fixed:Blocking | 50 | `~.` | wald | 0.00433 | 0.996 | 0.0069 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 50 | `~1` | rand | 0.046 |  | 0.0069 | 0.05 | 0.95 | ok |
| Fixed:Blocking | 50 | `~1` | wald | 0.00433 | 0.996 | 0.0069 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | `~.` | rand | 0.052 |  | 0.017 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal | 200 | `~.` | wald | 0.016 | 0.984 | 0.017 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal | 200 | `~1` | rand | 0.052 |  | 0.017 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal | 200 | `~1` | wald | 0.016 | 0.984 | 0.017 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD | 200 | `~.` | rand | 0.047 |  | 0.054 | 0.05 | 0.95 | ok |
| Fixed:iBCRD | 200 | `~.` | wald | 0.029 | 0.971 | 0.054 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD | 200 | `~1` | rand | 0.047 |  | 0.054 | 0.05 | 0.95 | ok |
| Fixed:iBCRD | 200 | `~1` | wald | 0.029 | 0.971 | 0.054 | 0.0625 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~.` | rand | 0.032 |  | -0.034 | 0.05 | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~.` | wald | 0 | 1 | -0.034 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~1` | rand | 0.032 |  | -0.034 | 0.05 | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~1` | wald | 0 | 1 | -0.034 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | `~.` | wald |  |  | 0.14 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | `~1` | wald |  |  | 0.14 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | `~.` | rand | 0.043 |  | 0.037 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks | 50 | `~.` | wald | 0.0128 | 0.987 | 0.037 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | `~1` | rand | 0.043 |  | 0.037 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks | 50 | `~1` | wald | 0.0128 | 0.987 | 0.037 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 200 | `~.` | rand | 0.047 |  | -0.037 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization | 200 | `~.` | wald | 0.026 | 0.974 | -0.037 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization | 200 | `~1` | rand | 0.047 |  | -0.037 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization | 200 | `~1` | wald | 0.026 | 0.974 | -0.037 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | `~.` | rand | 0.052 |  | 0.018 | 0.05 | 0.95 | ok |
| SeqOneByOne:Efron | 50 | `~.` | wald | 0.0212 | 0.979 | 0.018 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | `~1` | rand | 0.052 |  | 0.018 | 0.05 | 0.95 | ok |
| SeqOneByOne:Efron | 50 | `~1` | wald | 0.0212 | 0.979 | 0.018 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | `~.` | rand | 0.046 |  | -0.032 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD | 50 | `~.` | wald | 0.021 | 0.979 | -0.032 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | `~1` | rand | 0.046 |  | -0.032 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD | 50 | `~1` | wald | 0.021 | 0.979 | -0.032 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~.` | rand | 0.0392 |  | 0.18 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~.` | wald |  |  | 0.18 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~1` | rand | 0.0392 |  | 0.18 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~1` | wald |  |  | 0.18 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | `~.` | rand | 0.042 |  | 0.00069 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | `~.` | wald | 0.0045 | 0.995 | 0.00069 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | `~1` | rand | 0.042 |  | 0.00069 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | `~1` | wald | 0.0045 | 0.995 | 0.00069 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | `~.` | rand | 0.043 |  | -0.041 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | `~.` | wald | 0.0179 | 0.982 | -0.041 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | `~1` | rand | 0.043 |  | -0.041 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | `~1` | wald | 0.0179 | 0.982 | -0.041 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~.` | rand | 0.049 |  | -0.017 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~.` | wald | 0 | 1 | -0.017 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~1` | rand | 0.049 |  | -0.017 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~1` | wald | 0 | 1 | -0.017 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | `~.` | rand | 0.043 |  | -0.0039 | 0.05 | 0.95 | ok |
| SeqOneByOne:PocockSimon | 50 | `~.` | wald | 0.0208 | 0.979 | -0.0039 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | `~1` | rand | 0.043 |  | -0.0039 | 0.05 | 0.95 | ok |
| SeqOneByOne:PocockSimon | 50 | `~1` | wald | 0.0208 | 0.979 | -0.0039 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~.` | rand | 0.045 |  | -0.0045 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~.` | wald | 0.0275 | 0.972 | -0.0045 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~1` | rand | 0.045 |  | -0.0045 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~1` | wald | 0.0275 | 0.972 | -0.0045 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~.` | rand | 0.0415 |  | 0.2 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~.` | wald |  |  | 0.2 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~1` | rand | 0.0415 |  | 0.2 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~1` | wald |  |  | 0.2 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | `~.` | rand | 0.043 |  | -0.0032 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR | 50 | `~.` | wald | 0.00858 | 0.991 | -0.0032 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | `~1` | rand | 0.043 |  | -0.0032 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR | 50 | `~1` | wald | 0.00858 | 0.991 | -0.0032 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | `~.` | rand | 0.047 |  | -0.038 | 0.05 | 0.95 | ok |
| SeqOneByOne:Urn | 50 | `~.` | wald | 0.0275 | 0.972 | -0.038 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | `~1` | rand | 0.047 |  | -0.038 | 0.05 | 0.95 | ok |
| SeqOneByOne:Urn | 50 | `~1` | wald | 0.0275 | 0.972 | -0.038 | 0.1 | 0.9 | ok |

[← Campaign 2026-12-16-07f89a8a summary](README.md)
