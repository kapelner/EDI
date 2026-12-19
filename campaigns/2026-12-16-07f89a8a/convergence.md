[← Campaign 2026-12-16-07f89a8a summary](README.md)

# Convergence slopes

## Convergence slopes

**Provisional.** 27050 cell-metrics: 2803 consistent, 2931 slower, 1043 faster, 15166 undetermined, 5107 not_applicable. 26326 of them ran at two or more sample sizes.

Each asymptotic cell's error (size - 5%, 95% - coverage, bias) is fitted against n_eff with a noise-aware power law (binomial / normal likelihood, 95% profile CI for the order `a`) and compared with the registry's expected order (`consistent`, `slower`, `faster`; `undetermined` = the error is below 2 Monte Carlo SE at fewer than 2 sizes). The log-log regression of |error| on n_eff is in the table too (`loglog_slope`, expected `-expected_order`), but it is biased toward 0 wherever |error| is dominated by Monte Carlo noise: with 1,000 replicates the size SE is about 0.007, while an O(1/n) excess at n = 1000 is about 0.001. Reported, not gated.

Verdicts by metric (size, coverage and bias feed the gate's rate check; MSE and SE-ratio are reported, not gated):

| metric | consistent | slower | faster | undetermined | not applicable |
|---|---|---|---|---|---|
| size | 260 | 935 | 13 | 4291 | 2763 |
| coverage | 255 | 938 | 13 | 4289 | 821 |
| bias | 96 | 3 | 17 | 2368 | 594 |
| MSE | 1762 | 21 | 882 | 413 | 0 |
| SE-ratio | 430 | 1034 | 118 | 3805 | 929 |

### Cells converging slower than expected (1876, 25 shown)

| class | design | procedure | formula | metric | effect | expected | a (95% CI) | basis |
|---|---|---|---|---|---|---|---|---|
| AllSimpleWilcox | FixedGreedy | wald | `~.` | coverage | null | 1.00 | 0.00 (0.00, 0.01) | assumed_default |
| AllSimpleWilcox | FixedGreedy | wald | `~1` | coverage | null | 1.00 | 0.00 (0.00, 0.01) | assumed_default |
| AllSimpleWilcox | FixedGreedyDOptimal | wald | `~.` | coverage | null | 1.00 | 0.00 (0.00, 0.01) | assumed_default |
| AllSimpleWilcox | FixedGreedyDOptimal | wald | `~1` | coverage | null | 1.00 | 0.00 (0.00, 0.01) | assumed_default |
| AllSimpleWilcox | FixedGreedyDOptimal | wald | `~.` | coverage | null | 1.00 | 0.00 (0.00, 0.01) | assumed_default |
| AllSimpleWilcox | FixedGreedyDOptimal | wald | `~1` | coverage | null | 1.00 | 0.00 (0.00, 0.01) | assumed_default |
| AllSimpleWilcox | FixedGreedy | wald | `~.` | coverage | null | 1.00 | 0.00 (0.00, 0.01) | assumed_default |
| AllSimpleWilcox | FixedGreedy | wald | `~1` | coverage | null | 1.00 | 0.00 (0.00, 0.01) | assumed_default |
| AllSimpleWilcox | FixedMatchingGreedyPairSwitching | wald | `~.` | coverage | null | 1.00 | 0.00 (0.00, 0.01) | assumed_default |
| AllSimpleWilcox | FixedMatchingGreedyPairSwitching | wald | `~1` | coverage | null | 1.00 | 0.00 (0.00, 0.01) | assumed_default |
| AllSimpleWilcox | FixedOptimal | wald | `~.` | coverage | null | 1.00 | 0.00 (0.00, 0.01) | assumed_default |
| AllSimpleWilcox | FixedOptimal | wald | `~1` | coverage | null | 1.00 | 0.00 (0.00, 0.01) | assumed_default |
| AllSimpleWilcox | FixedRerandomization | wald | `~.` | coverage | null | 1.00 | 0.00 (0.00, 0.01) | assumed_default |
| AllSimpleWilcox | FixedRerandomization | wald | `~1` | coverage | null | 1.00 | 0.00 (0.00, 0.01) | assumed_default |
| AllSimpleWilcox | SeqOneByOneAtkinson | wald | `~.` | coverage | null | 1.00 | 0.00 (0.00, 0.01) | assumed_default |
| AllSimpleWilcox | SeqOneByOneAtkinson | wald | `~1` | coverage | null | 1.00 | 0.00 (0.00, 0.01) | assumed_default |
| AllSimpleWilcox | SeqOneByOneKK14 | wald | `~.` | coverage | null | 1.00 | 0.00 (0.00, 0.01) | assumed_default |
| AllSimpleWilcox | SeqOneByOneKK14 | wald | `~1` | coverage | null | 1.00 | 0.00 (0.00, 0.01) | assumed_default |
| AllSimpleWilcox | SeqOneByOneKK21 | wald | `~.` | coverage | null | 1.00 | 0.00 (0.00, 0.01) | assumed_default |
| AllSimpleWilcox | SeqOneByOneKK21 | wald | `~1` | coverage | null | 1.00 | 0.00 (0.00, 0.01) | assumed_default |
| AllSimpleWilcox | FixedBinaryMatch | wald | `~.` | coverage | null | 1.00 | 0.00 (0.00, 0.01) | assumed_default |
| AllSimpleWilcox | FixedBinaryMatch | wald | `~1` | coverage | null | 1.00 | 0.00 (0.00, 0.01) | assumed_default |
| AllSimpleWilcox | FixedOptimal | wald | `~.` | coverage | null | 1.00 | 0.00 (0.00, 0.01) | assumed_default |
| AllSimpleWilcox | FixedOptimal | wald | `~1` | coverage | null | 1.00 | 0.00 (0.00, 0.01) | assumed_default |
| AllSimpleWilcox | SeqOneByOneEfron | wald | `~.` | coverage | null | 1.00 | 0.00 (0.00, 0.01) | assumed_default |

Tables: [`summary/convergence_summary.csv`](summary/convergence_summary.csv) (one row per cell and metric),
[`summary/convergence_points.csv`](summary/convergence_points.csv) (the errors it was fitted to).

[← Campaign 2026-12-16-07f89a8a summary](README.md)
