[← Campaign 2026-12-16-07f89a8a summary](README.md)

# Class IncidExtendedRobins

Part of the [Classes index](classes.md). Response type: incidence. Status: null effect complete, power effects complete. Verdict: **pass**.

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/class-IncidExtendedRobins-dark.png"><img alt="IncidExtendedRobins convergence of the error with n" src="figures/class-IncidExtendedRobins.png"></picture>

Convergence verdicts (worst over designs, formulas and effects; provisional until the class is complete):

| procedure | metric | verdict |
|---|---|---|
| estimator | bias | undetermined |
| wald | coverage | slower |
| estimator | mse | consistent |
| wald | se_ratio | slower |
| wald | size | slower |

Null effect: 30 cells (0 failing). Size, coverage and bias / SD against the level each is held to.

| design | n | formula | procedure | size | coverage | bias / SD | size level | coverage level | verdict |
|---|---|---|---|---|---|---|---|---|---|
| Fixed:BinaryMatch | 50 | `~.` | wald | 0.15 | 0.85 | 0.02 | 0.185 | 0.815 | ok |
| Fixed:BinaryMatch | 200 | `~.` | wald | 0.142 | 0.858 | -0.054 | 0.18 | 0.82 | ok |
| Fixed:BinaryMatch | 1000 | `~.` | wald | 0.15 | 0.85 | 0.0056 | 0.185 | 0.815 | ok |
| Fixed:BinaryMatch | 50 | `~1` | wald | 0.15 | 0.85 | 0.02 | 0.185 | 0.815 | ok |
| Fixed:BinaryMatch | 200 | `~1` | wald | 0.142 | 0.858 | -0.054 | 0.18 | 0.82 | ok |
| Fixed:BinaryMatch | 1000 | `~1` | wald | 0.15 | 0.85 | 0.0056 | 0.185 | 0.815 | ok |
| Fixed:iBCRD | 50 | `~.` | wald | 0.039 | 0.961 | -0.0049 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 200 | `~.` | wald | 0.022 | 0.978 | -0.037 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD | 1000 | `~.` | wald | 0.015 | 0.985 | 0.043 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD | 50 | `~1` | wald | 0.039 | 0.961 | -0.0049 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 200 | `~1` | wald | 0.022 | 0.978 | -0.037 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD | 1000 | `~1` | wald | 0.015 | 0.985 | 0.043 | 0.0525 | 0.948 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~.` | wald | 0.178 | 0.822 | 0.019 | 0.215 | 0.785 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~.` | wald | 0.14 | 0.86 | 0.011 | 0.175 | 0.825 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~.` | wald | 0.132 | 0.868 | -0.0098 | 0.17 | 0.83 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~1` | wald | 0.178 | 0.822 | 0.019 | 0.215 | 0.785 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~1` | wald | 0.14 | 0.86 | 0.011 | 0.175 | 0.825 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~1` | wald | 0.132 | 0.868 | -0.0098 | 0.17 | 0.83 | ok |
| Fixed:OptimalBlocks | 50 | `~.` | wald | 0.05 | 0.95 | 0.013 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | `~.` | wald | 0.028 | 0.972 | 0.0091 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks | 1000 | `~.` | wald | 0.017 | 0.983 | 0.0043 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks | 50 | `~1` | wald | 0.05 | 0.95 | 0.013 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | `~1` | wald | 0.028 | 0.972 | 0.0091 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks | 1000 | `~1` | wald | 0.017 | 0.983 | 0.0043 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD | 50 | `~.` | wald | 0.029 | 0.971 | 0.031 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | `~.` | wald | 0.038 | 0.962 | 0.0065 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD | 1000 | `~.` | wald | 0.02 | 0.98 | 0.0055 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD | 50 | `~1` | wald | 0.029 | 0.971 | 0.031 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | `~1` | wald | 0.038 | 0.962 | 0.0065 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD | 1000 | `~1` | wald | 0.02 | 0.98 | 0.0055 | 0.0525 | 0.948 | ok |

Power effects: 60 cells (0 failing coverage).

| design | n | effect | formula | procedure | power | coverage of the true estimand | coverage level | verdict |
|---|---|---|---|---|---|---|---|---|
| Fixed:BinaryMatch | 50 | power20 | `~.` | wald | 0.394 |  | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~.` | wald | 0.32 |  | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~.` | wald | 0.666 |  | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~.` | wald | 0.642 |  | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~.` | wald | 0.862 |  | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~.` | wald | 0.892 |  | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~1` | wald | 0.394 |  | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~1` | wald | 0.32 |  | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~1` | wald | 0.666 |  | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~1` | wald | 0.642 |  | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~1` | wald | 0.862 |  | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~1` | wald | 0.892 |  | 0.938 | ok |
| Fixed:iBCRD | 50 | power20 | `~.` | wald | 0.116 |  | 0.9 | ok |
| Fixed:iBCRD | 200 | power20 | `~.` | wald | 0.11 |  | 0.938 | ok |
| Fixed:iBCRD | 50 | power50 | `~.` | wald | 0.294 |  | 0.9 | ok |
| Fixed:iBCRD | 200 | power50 | `~.` | wald | 0.314 |  | 0.938 | ok |
| Fixed:iBCRD | 50 | power80 | `~.` | wald | 0.524 |  | 0.9 | ok |
| Fixed:iBCRD | 200 | power80 | `~.` | wald | 0.604 |  | 0.938 | ok |
| Fixed:iBCRD | 50 | power20 | `~1` | wald | 0.116 |  | 0.9 | ok |
| Fixed:iBCRD | 200 | power20 | `~1` | wald | 0.11 |  | 0.938 | ok |
| Fixed:iBCRD | 50 | power50 | `~1` | wald | 0.294 |  | 0.9 | ok |
| Fixed:iBCRD | 200 | power50 | `~1` | wald | 0.314 |  | 0.938 | ok |
| Fixed:iBCRD | 50 | power80 | `~1` | wald | 0.524 |  | 0.9 | ok |
| Fixed:iBCRD | 200 | power80 | `~1` | wald | 0.604 |  | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~.` | wald | 0.412 |  | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~.` | wald | 0.354 |  | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~.` | wald | 0.696 |  | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~.` | wald | 0.666 |  | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | wald | 0.894 |  | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~.` | wald | 0.886 |  | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~1` | wald | 0.412 |  | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~1` | wald | 0.354 |  | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~1` | wald | 0.696 |  | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~1` | wald | 0.666 |  | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~1` | wald | 0.894 |  | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~1` | wald | 0.886 |  | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | wald | 0.156 |  | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~.` | wald | 0.132 |  | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | wald | 0.39 |  | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~.` | wald | 0.368 |  | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | wald | 0.634 |  | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~.` | wald | 0.676 |  | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~1` | wald | 0.156 |  | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~1` | wald | 0.132 |  | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~1` | wald | 0.39 |  | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~1` | wald | 0.368 |  | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~1` | wald | 0.634 |  | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~1` | wald | 0.676 |  | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~.` | wald | 0.122 |  | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~.` | wald | 0.14 |  | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | wald | 0.32 |  | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~.` | wald | 0.346 |  | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | wald | 0.602 |  | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~.` | wald | 0.604 |  | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~1` | wald | 0.122 |  | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~1` | wald | 0.14 |  | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~1` | wald | 0.32 |  | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~1` | wald | 0.346 |  | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~1` | wald | 0.602 |  | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~1` | wald | 0.604 |  | 0.938 | ok |

[← Campaign 2026-12-16-07f89a8a summary](README.md)
