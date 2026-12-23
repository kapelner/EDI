[← Campaign 2026-12-16-07f89a8a summary](README.md)

# Design comparison and power

### Power (reported, not gated)

76494 power cells; see [`summary/power_summary.csv`](summary/power_summary.csv), [`summary/design_comparison.csv`](summary/design_comparison.csv) (paired tests between designs, when the campaign is complete) and the power figures.

68913 paired / unpaired power comparison(s) against the Bernoulli baseline; 22051 with q < 0.05. Table: [`summary/design_comparison.csv`](summary/design_comparison.csv).

The 25 most significant:

| response | n | effect | class | procedure | formula | design | power (design) | power (Bernoulli) | q |
|---|---|---|---|---|---|---|---|---|---|
| count | 200 | power80 | AllSimpleWilcox | rand | ~. | Fixed:Greedy | 0.558 | 0.008 | 1.4e-75 |
| count | 200 | power80 | AllSimpleWilcox | rand | ~. | Fixed:GreedyDOptimal | 0.558 | 0.008 | 1.4e-75 |
| count | 200 | power80 | AllSimpleWilcox | rand | ~1 | Fixed:Greedy | 0.558 | 0.008 | 1.4e-75 |
| count | 200 | power80 | AllSimpleWilcox | rand | ~1 | Fixed:GreedyDOptimal | 0.558 | 0.008 | 1.4e-75 |
| count | 200 | power80 | AllSimpleWilcox | rand | ~. | Fixed:MatchingGreedyPairSwitching | 0.518 | 0.008 | 1.8e-68 |
| count | 200 | power80 | AllSimpleWilcox | rand | ~1 | Fixed:MatchingGreedyPairSwitching | 0.518 | 0.008 | 1.8e-68 |
| count | 200 | power80 | AllSimpleWilcox | rand | ~. | Fixed:BinaryMatch | 0.472 | 0.008 | 2.5e-66 |
| count | 200 | power80 | AllSimpleWilcox | rand | ~1 | Fixed:BinaryMatch | 0.472 | 0.008 | 2.5e-66 |
| count | 200 | power80 | AllSimpleWilcox | rand | ~. | SeqOneByOne:Atkinson | 0.408 | 0.008 | 1.1e-53 |
| count | 200 | power80 | AllSimpleWilcox | rand | ~1 | SeqOneByOne:Atkinson | 0.408 | 0.008 | 1.1e-53 |
| proportion | 50 | power80 | PropQuantileRegr | wald | ~. | SeqOneByOne:KK21 | 0.082 | 0.524 | 5.6e-52 |
| proportion | 50 | power80 | PropQuantileRegr | wald | ~. | SeqOneByOne:KK21stepwise | 0.086 | 0.524 | 1.9e-51 |
| proportion | 50 | power80 | PropQuantileRegr | wald | ~. | SeqOneByOne:KK14 | 0.100 | 0.524 | 2.7e-50 |
| continuous | 50 | power80 | ContinLin | wald | ~. | Fixed:iBCRD@prob_T=0.2 | 0.176 | 0.692 | 1.3e-49 |
| proportion | 50 | power80 | PropQuantileRegr | wald | ~. | Fixed:BinaryMatch | 0.112 | 0.524 | 4e-45 |
| continuous | 50 | power80 | ContinQuantileRegr | wald | ~. | SeqOneByOne:KK14 | 0.128 | 0.578 | 3.2e-44 |
| proportion | 200 | power80 | AllSimpleAverageDiff | rand | ~. | Fixed:MatchingGreedyPairSwitching | 0.734 | 0.288 | 1.9e-42 |
| proportion | 200 | power80 | AllSimpleAverageDiff | rand | ~1 | Fixed:MatchingGreedyPairSwitching | 0.734 | 0.288 | 1.9e-42 |
| proportion | 200 | power80 | AllSimpleMeanDiffPooledVar | rand | ~. | Fixed:MatchingGreedyPairSwitching | 0.734 | 0.288 | 1.9e-42 |
| proportion | 200 | power80 | AllSimpleMeanDiffPooledVar | rand | ~1 | Fixed:MatchingGreedyPairSwitching | 0.734 | 0.288 | 1.9e-42 |
| proportion | 200 | power80 | PropFractionalLogit | rand | ~1 | Fixed:MatchingGreedyPairSwitching | 0.734 | 0.290 | 3.2e-42 |
| proportion | 200 | power80 | PropGCompMeanDiff | rand | ~1 | Fixed:MatchingGreedyPairSwitching | 0.734 | 0.290 | 3.2e-42 |
| continuous | 50 | power80 | ContinQuantileRegr | wald | ~. | Fixed:BinaryMatch | 0.132 | 0.578 | 1.2e-41 |
| count | 50 | power80 | CountHurdleNegBin | lik_ratio | ~1 | Fixed:Optimal@prob_T=0.2 | 0.022 | 0.374 | 1.2e-41 |
| count | 50 | power80 | CountHurdlePoisson | gradient | ~1 | Fixed:Optimal@prob_T=0.2 | 0.016 | 0.360 | 1.2e-41 |

[← Campaign 2026-12-16-07f89a8a summary](README.md)
