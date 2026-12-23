[← Campaign 2026-12-14-b0c41456 summary](README.md)

# Convergence slopes

## Convergence slopes

**Provisional.** 9002 cell-metrics: 1178 consistent, 615 slower, 422 faster, 5393 undetermined, 1394 not_applicable. 8966 of them ran at two or more sample sizes.

Each asymptotic cell's error (size - 5%, 95% - coverage, bias) is fitted against n_eff with a noise-aware power law (binomial / normal likelihood, 95% profile CI for the order `a`) and compared with the registry's expected order (`consistent`, `slower`, `faster`; `undetermined` = the error is below 2 Monte Carlo SE at fewer than 2 sizes). The log-log regression of |error| on n_eff is in the table too (`loglog_slope`, expected `-expected_order`), but it is biased toward 0 wherever |error| is dominated by Monte Carlo noise: with 1,000 replicates the size SE is about 0.007, while an O(1/n) excess at n = 1000 is about 0.001. Reported, not gated.

Verdicts by metric (size, coverage and bias feed the gate's rate check; MSE and SE-ratio are reported, not gated):

| metric | consistent | slower | faster | undetermined | not applicable |
|---|---|---|---|---|---|
| size | 98 | 284 | 12 | 2053 | 807 |
| coverage | 95 | 284 | 12 | 2058 | 323 |
| bias | 58 | 1 | 0 | 1165 | 264 |
| MSE | 927 | 46 | 398 | 117 | 0 |

SE-ratio: not available for this campaign (its shards predate the CI-width SE columns; the metric starts with the first campaign whose pinned commit writes them).

### Cells converging slower than expected (569, 25 shown)

| class | design | procedure | formula | metric | effect | expected | a (95% CI) | basis |
|---|---|---|---|---|---|---|---|---|
| IncidExtendedRobins | FixedBinaryMatch | wald | `~.` | size | null | 1.00 | 0.00 (0.00, 0.11) | assumed_default |
| IncidExtendedRobins | FixedBinaryMatch | wald | `~1` | size | null | 1.00 | 0.00 (0.00, 0.11) | assumed_default |
| IncidExtendedRobins | FixedBinaryMatch | wald | `~.` | coverage | null | 1.00 | 0.00 (0.00, 0.11) | assumed_default |
| IncidExtendedRobins | FixedBinaryMatch | wald | `~1` | coverage | null | 1.00 | 0.00 (0.00, 0.11) | assumed_default |
| AllSimpleWilcox | FixedGreedyDOptimal | wald | `~.` | coverage | null | 1.00 | 0.00 (0.00, 0.03) | assumed_default |
| AllSimpleWilcox | FixedGreedyDOptimal | wald | `~1` | coverage | null | 1.00 | 0.00 (0.00, 0.03) | assumed_default |
| AllSimpleWilcox | FixedGreedyDOptimal | wald | `~.` | size | null | 1.00 | 0.00 (0.00, 0.03) | assumed_default |
| AllSimpleWilcox | FixedGreedyDOptimal | wald | `~1` | size | null | 1.00 | 0.00 (0.00, 0.03) | assumed_default |
| ContinLin | FixedOptimal | wald | `~1` | size | null | 1.00 | 0.00 (0.00, 0.02) | assumed_default |
| ContinOLS | FixedOptimal | wald | `~1` | size | null | 1.00 | 0.00 (0.00, 0.02) | assumed_default |
| ContinLin | FixedOptimal | wald | `~1` | coverage | null | 1.00 | 0.00 (0.00, 0.02) | assumed_default |
| ContinOLS | FixedOptimal | wald | `~1` | coverage | null | 1.00 | 0.00 (0.00, 0.02) | assumed_default |
| ContinLin | FixedOptimal | wald | `~1` | coverage | null | 1.00 | 0.00 (0.00, 0.03) | assumed_default |
| ContinOLS | FixedOptimal | wald | `~1` | coverage | null | 1.00 | 0.00 (0.00, 0.03) | assumed_default |
| ContinLin | FixedOptimal | wald | `~1` | size | null | 1.00 | 0.00 (0.00, 0.03) | assumed_default |
| ContinOLS | FixedOptimal | wald | `~1` | size | null | 1.00 | 0.00 (0.00, 0.03) | assumed_default |
| ContinLin | FixedMatchingGreedyPairSwitching | gradient | `~1` | coverage | null | 1.00 | 0.00 (0.00, 0.04) | assumed_default |
| ContinLin | FixedMatchingGreedyPairSwitching | lik_ratio | `~1` | coverage | null | 1.00 | 0.00 (0.00, 0.04) | assumed_default |
| ContinLin | FixedMatchingGreedyPairSwitching | score | `~1` | coverage | null | 1.00 | 0.00 (0.00, 0.04) | assumed_default |
| ContinOLS | FixedMatchingGreedyPairSwitching | gradient | `~1` | coverage | null | 1.00 | 0.00 (0.00, 0.04) | assumed_default |
| ContinOLS | FixedMatchingGreedyPairSwitching | lik_ratio | `~1` | coverage | null | 1.00 | 0.00 (0.00, 0.04) | assumed_default |
| ContinOLS | FixedMatchingGreedyPairSwitching | score | `~1` | coverage | null | 1.00 | 0.00 (0.00, 0.04) | assumed_default |
| ContinLin | FixedMatchingGreedyPairSwitching | gradient | `~1` | size | null | 1.00 | 0.00 (0.00, 0.04) | assumed_default |
| ContinLin | FixedMatchingGreedyPairSwitching | lik_ratio | `~1` | size | null | 1.00 | 0.00 (0.00, 0.04) | assumed_default |
| ContinLin | FixedMatchingGreedyPairSwitching | score | `~1` | size | null | 1.00 | 0.00 (0.00, 0.04) | assumed_default |

Tables: [`summary/convergence_summary.csv`](summary/convergence_summary.csv) (one row per cell and metric),
[`summary/convergence_points.csv`](summary/convergence_points.csv) (the errors it was fitted to).

[← Campaign 2026-12-14-b0c41456 summary](README.md)
