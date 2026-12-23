[← Campaign 2026-12-16-07f89a8a summary](README.md)

# Convergence slopes

## Convergence slopes

118681 cell-metrics: 14814 consistent, 13260 slower, 7239 faster, 69647 undetermined, 13721 not_applicable. 117739 of them ran at two or more sample sizes.

Each asymptotic cell's error (size - 5%, 95% - coverage, bias) is fitted against n_eff with a noise-aware power law (binomial / normal likelihood, 95% profile CI for the order `a`) and compared with the registry's expected order (`consistent`, `slower`, `faster`; `undetermined` = the error is below 2 Monte Carlo SE at fewer than 2 sizes). The log-log regression of |error| on n_eff is in the table too (`loglog_slope`, expected `-expected_order`), but it is biased toward 0 wherever |error| is dominated by Monte Carlo noise: with 1,000 replicates the size SE is about 0.007, while an O(1/n) excess at n = 1000 is about 0.001. Reported, not gated.

Verdicts by metric (size, coverage and bias feed the gate's rate check; MSE and SE-ratio are reported, not gated):

| metric | consistent | slower | faster | undetermined | not applicable |
|---|---|---|---|---|---|
| size | 496 | 1775 | 21 | 6273 | 4184 |
| coverage | 1475 | 4395 | 51 | 27464 | 2955 |
| bias | 768 | 239 | 645 | 12070 | 2904 |
| MSE | 9447 | 1333 | 5302 | 544 | 0 |
| SE-ratio | 2628 | 5518 | 1220 | 23296 | 3678 |

### Cells converging slower than expected (6409, 25 shown)

| class | design | procedure | formula | metric | effect | expected | a (95% CI) | basis |
|---|---|---|---|---|---|---|---|---|
| AllSimpleWilcox | SeqOneByOneSPBR | (estimator) | `~.` | bias | power80 | 1.00 | 0.00 (0.00, 0.01) | assumed_default |
| AllSimpleWilcox | SeqOneByOneSPBR | (estimator) | `~1` | bias | power80 | 1.00 | 0.00 (0.00, 0.01) | assumed_default |
| AllSimpleWilcox | FixedBlocking | (estimator) | `~.` | bias | power50 | 1.00 | 0.00 (0.00, 0.02) | assumed_default |
| AllSimpleWilcox | FixedBlocking | (estimator) | `~1` | bias | power50 | 1.00 | 0.00 (0.00, 0.02) | assumed_default |
| AllSimpleWilcox | SeqOneByOneRandomBlockSize | (estimator) | `~.` | bias | power50 | 1.00 | 0.00 (0.00, 0.02) | assumed_default |
| AllSimpleWilcox | SeqOneByOneRandomBlockSize | (estimator) | `~1` | bias | power50 | 1.00 | 0.00 (0.00, 0.02) | assumed_default |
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

Tables: [`summary/convergence_summary.csv`](summary/convergence_summary.csv) (one row per cell and metric),
[`summary/convergence_points.csv`](summary/convergence_points.csv) (the errors it was fitted to).

[← Campaign 2026-12-16-07f89a8a summary](README.md)
