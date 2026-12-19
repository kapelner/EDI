[← Campaign 2026-11-15-e36c7710 summary](README.md)

# Convergence slopes

## Convergence slopes

67015 cell-metrics: 3350 consistent, 6918 slower, 911 faster, 45226 undetermined, 10610 not_applicable. 66446 of them ran at two or more sample sizes.

Each asymptotic cell's error (size - 5%, 95% - coverage, bias) is fitted against n_eff with a noise-aware power law (binomial / normal likelihood, 95% profile CI for the order `a`) and compared with the registry's expected order (`consistent`, `slower`, `faster`; `undetermined` = the error is below 2 Monte Carlo SE at fewer than 2 sizes). The log-log regression of |error| on n_eff is in the table too (`loglog_slope`, expected `-expected_order`), but it is biased toward 0 wherever |error| is dominated by Monte Carlo noise: with 1,000 replicates the size SE is about 0.007, while an O(1/n) excess at n = 1000 is about 0.001. Reported, not gated.

### Cells converging slower than expected (6918, 25 shown)

| class | design | procedure | formula | metric | effect | expected | a (95% CI) | basis |
|---|---|---|---|---|---|---|---|---|
| IncidCMH | SeqOneByOneUrn | (estimator) | `~.` | bias | power80 | 1.00 | 0.41 (0.37, 0.45) | assumed_default |
| AllSimpleWilcox | FixedOptimalBlocks | wald | `~.` | coverage | power80 | 1.00 | 0.00 (0.00, 0.02) | assumed_default |
| AllSimpleWilcox | FixedOptimalBlocks | wald | `~1` | coverage | power80 | 1.00 | 0.00 (0.00, 0.02) | assumed_default |
| AllSimpleWilcox | SeqOneByOneKK21 | wald | `~.` | coverage | power80 | 1.00 | 0.00 (0.00, 0.02) | assumed_default |
| AllSimpleWilcox | SeqOneByOneKK21 | wald | `~1` | coverage | power80 | 1.00 | 0.00 (0.00, 0.02) | assumed_default |
| AllSimpleWilcox | FixedBernoulli | wald | `~.` | coverage | power80 | 1.00 | 0.00 (0.00, 0.02) | assumed_default |
| AllSimpleWilcox | FixedBernoulli | wald | `~1` | coverage | power80 | 1.00 | 0.00 (0.00, 0.02) | assumed_default |
| AllSimpleWilcox | SeqOneByOneSPBR | wald | `~.` | coverage | power80 | 1.00 | 0.00 (0.00, 0.02) | assumed_default |
| AllSimpleWilcox | SeqOneByOneSPBR | wald | `~1` | coverage | power80 | 1.00 | 0.00 (0.00, 0.02) | assumed_default |
| AllSimpleWilcox | FixedMatchingGreedyPairSwitching | wald | `~.` | coverage | power80 | 1.00 | 0.00 (0.00, 0.02) | assumed_default |
| AllSimpleWilcox | FixedMatchingGreedyPairSwitching | wald | `~1` | coverage | power80 | 1.00 | 0.00 (0.00, 0.02) | assumed_default |
| AllSimpleWilcox | FixediBCRD | wald | `~.` | coverage | power80 | 1.00 | 0.00 (0.00, 0.02) | assumed_default |
| AllSimpleWilcox | FixediBCRD | wald | `~1` | coverage | power80 | 1.00 | 0.00 (0.00, 0.02) | assumed_default |
| AllSimpleWilcox | SeqOneByOneKK21stepwise | wald | `~.` | coverage | power80 | 1.00 | 0.00 (0.00, 0.02) | assumed_default |
| AllSimpleWilcox | SeqOneByOneKK21stepwise | wald | `~1` | coverage | power80 | 1.00 | 0.00 (0.00, 0.02) | assumed_default |
| AllSimpleWilcox | SeqOneByOneKK14 | wald | `~.` | coverage | power80 | 1.00 | 0.00 (0.00, 0.02) | assumed_default |
| AllSimpleWilcox | SeqOneByOneKK14 | wald | `~1` | coverage | power80 | 1.00 | 0.00 (0.00, 0.02) | assumed_default |
| AllSimpleWilcox | FixedBinaryMatch | wald | `~.` | coverage | power80 | 1.00 | 0.00 (0.00, 0.03) | assumed_default |
| AllSimpleWilcox | FixedBinaryMatch | wald | `~1` | coverage | power80 | 1.00 | 0.00 (0.00, 0.03) | assumed_default |
| AllSimpleWilcox | FixedOptimal | wald | `~.` | coverage | power80 | 1.00 | 0.00 (0.00, 0.02) | assumed_default |
| AllSimpleWilcox | FixedOptimal | wald | `~1` | coverage | power80 | 1.00 | 0.00 (0.00, 0.02) | assumed_default |
| AllSimpleWilcox | SeqOneByOneRandomBlockSize | wald | `~.` | coverage | power80 | 1.00 | 0.00 (0.00, 0.03) | assumed_default |
| AllSimpleWilcox | SeqOneByOneRandomBlockSize | wald | `~1` | coverage | power80 | 1.00 | 0.00 (0.00, 0.03) | assumed_default |
| AllSimpleWilcox | SeqOneByOneEfron | wald | `~.` | coverage | power80 | 1.00 | 0.00 (0.00, 0.03) | assumed_default |
| AllSimpleWilcox | SeqOneByOneEfron | wald | `~1` | coverage | power80 | 1.00 | 0.00 (0.00, 0.03) | assumed_default |

Tables: [`summary/convergence_summary.csv`](summary/convergence_summary.csv) (one row per cell and metric),
[`summary/convergence_points.csv`](summary/convergence_points.csv) (the errors it was fitted to).

[← Campaign 2026-11-15-e36c7710 summary](README.md)
