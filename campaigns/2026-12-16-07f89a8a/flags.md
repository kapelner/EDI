[← Campaign 2026-12-16-07f89a8a summary](README.md)

# Screen flags and confirmation verdicts

47 test(s) flagged at the screen (Benjamini-Hochberg q < 0.05): 5 fail (confirmed), 42 flagged, confirmation pending.

By the rule that set the level: cap 1, rate 8, rate_check 1, unknown 37.

The 47 most significant (all rows: [`summary/confirmation_summary.csv`](summary/confirmation_summary.csv)).

| response | design | class | procedure | formula | n | effect | metric | level | rule | q | confirmation | status |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| count | real:hnp_cbb:DesignFixedBernoulli | CountZeroInflatedPoisson | gradient | ~. | 192 | real_null | size |  0.1 | unknown |    0 | 0.849 over 5000 | fail (confirmed) |
| count | real:hnp_cbb:DesignFixedBernoulli | CountZeroInflatedPoisson | gradient | ~1 | 192 | real_null | size |  0.1 | unknown |    0 | 0.851 over 5000 | fail (confirmed) |
| count | real:hnp_cbb:DesignFixedBernoulli | CountZeroInflatedPoisson | gradient | ~. | 192 | real_null | coverage |  0.9 | unknown |    0 | 0.151 over 5000 | fail (confirmed) |
| count | real:hnp_cbb:DesignFixedBernoulli | CountZeroInflatedPoisson | gradient | ~1 | 192 | real_null | coverage |  0.9 | unknown |    0 | 0.149 over 5000 | fail (confirmed) |
| count | Fixed:Rerandomization@0.2 | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | null | coverage |  0.9 | unknown | 6.58e-07 | pending | flagged, confirmation pending |
| count | SeqOneByOne:RandomBlockSize | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | null | coverage |  0.9 | unknown | 3.61e-06 | pending | flagged, confirmation pending |
| count | Fixed:OptimalBlocks@0.2 | CountZeroInflatedPoisson | gradient | ~1 | 50 | null | size |  0.1 | unknown | 8.52e-06 | pending | flagged, confirmation pending |
| count | Fixed:BinaryMatch | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | null | coverage |  0.9 | unknown | 8.52e-06 | pending | flagged, confirmation pending |
| count | Fixed:OptimalBlocks@0.2 | CountZeroInflatedPoisson | gradient | ~1 | 50 | null | coverage |  0.9 | unknown | 1.27e-05 | pending | flagged, confirmation pending |
| count | SeqOneByOne:Atkinson | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | null | coverage |  0.9 | unknown | 1.27e-05 | pending | flagged, confirmation pending |
| count | SeqOneByOne:KK21stepwise | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | null | coverage |  0.9 | unknown | 1.27e-05 | pending | flagged, confirmation pending |
| count | SeqOneByOne:KK14 | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | null | coverage |  0.9 | unknown | 3.12e-05 | pending | flagged, confirmation pending |
| count | SeqOneByOne:iBCRD | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | null | coverage |  0.9 | unknown | 4.66e-05 | pending | flagged, confirmation pending |
| count | Fixed:GreedyDOptimal | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | null | coverage |  0.9 | unknown | 8.58e-05 | pending | flagged, confirmation pending |
| count | Fixed:Greedy | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | null | coverage |  0.9 | unknown | 8.58e-05 | pending | flagged, confirmation pending |
| count | Fixed:Optimal | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | null | coverage |  0.9 | unknown | 0.000205 | pending | flagged, confirmation pending |
| count | Fixed:Blocking | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | null | coverage |  0.9 | unknown | 0.000205 | pending | flagged, confirmation pending |
| count | SeqOneByOne:KK14 | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | null | size |  0.1 | unknown | 0.000306 | pending | flagged, confirmation pending |
| count | SeqOneByOne:iBCRD | CountZeroInflatedNegBin | gradient | ~. | 50 | null | coverage |  0.9 | unknown | 0.00072 | pending | flagged, confirmation pending |
| count | Fixed:Bernoulli | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | null | coverage |  0.9 | unknown | 0.00072 | pending | flagged, confirmation pending |
| count | SeqOneByOne:KK21 | CountHurdleNegBin | gradient | ~. | 200 | null | size | 0.0625 | rate | 0.00107 | pending | flagged, confirmation pending |
| count | Fixed:iBCRD | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | null | coverage |  0.9 | unknown | 0.00177 | pending | flagged, confirmation pending |
| count | Fixed:Optimal@0.2 | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | null | coverage |  0.9 | unknown | 0.00192 | pending | flagged, confirmation pending |
| count | Fixed:OptimalBlocks | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | null | coverage |  0.9 | unknown | 0.00423 | pending | flagged, confirmation pending |
| count | SeqOneByOne:Urn | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | null | coverage |  0.9 | unknown | 0.00547 | pending | flagged, confirmation pending |
| count | SeqOneByOne:Bernoulli@0.2 | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | null | coverage |  0.9 | unknown | 0.00791 | pending | flagged, confirmation pending |
| count | SeqOneByOne:Urn | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | null | size |  0.1 | unknown | 0.00806 | pending | flagged, confirmation pending |
| count | SeqOneByOne:Atkinson | CountZeroInflatedPoisson | gradient | ~1 | 50 | null | size |  0.1 | unknown | 0.00869 | pending | flagged, confirmation pending |
| count | SeqOneByOne:Atkinson | CountZeroInflatedPoisson | gradient | ~1 | 50 | null | coverage |  0.9 | unknown | 0.00869 | pending | flagged, confirmation pending |
| count | SeqOneByOne:SPBR | CountZeroInflatedNegBin | gradient | ~. | 50 | null | coverage |  0.9 | unknown | 0.0097 | pending | flagged, confirmation pending |
| count | Fixed:Blocking@0.2 | CountHurdleNegBin | gradient | ~. | 200 | null | size | 0.0625 | rate | 0.0116 | pending | flagged, confirmation pending |
| count | SeqOneByOne:RandomBlockSize@0.2 | CountHurdleNegBin | gradient | ~. | 200 | null | size | 0.0625 | rate | 0.0116 | pending | flagged, confirmation pending |
| count | SeqOneByOne:Bernoulli@0.2 | CountZeroInflatedNegBin | wald | ~1 | 50 | null | size |  0.1 | unknown | 0.0116 | pending | flagged, confirmation pending |
| count | SeqOneByOne:Bernoulli@0.2 | CountZeroInflatedNegBin | wald | ~1 | 50 | null | coverage |  0.9 | unknown | 0.0116 | pending | flagged, confirmation pending |
| incidence | SeqOneByOne:KK14 | IncidKKCondLogitOneLik | gradient | ~. | 50 | null | size |  0.1 | cap | 0.0158 | 0.136 over 4997 | fail (confirmed) |
| count | Fixed:Blocking | CountHurdleNegBin | gradient | ~. | 200 | null | size | 0.0625 | rate | 0.0209 | pending | flagged, confirmation pending |
| count | Fixed:OptimalBlocks | CountHurdleNegBin | gradient | ~. | 200 | null | size | 0.0625 | rate | 0.0296 | pending | flagged, confirmation pending |
| count | SeqOneByOne:SPBR | CountHurdleNegBin | gradient | ~. | 200 | null | size | 0.0625 | rate | 0.0299 | pending | flagged, confirmation pending |
| count | Fixed:GreedyDOptimal@0.2 | CountHurdleNegBin | gradient | ~. | 1000 | null | size | 0.05 | rate_check | 0.0332 | pending | flagged, confirmation pending |
| count | SeqOneByOne:KK14 | CountZeroInflatedNegBin | gradient | ~. | 50 | null | coverage |  0.9 | unknown | 0.0404 | pending | flagged, confirmation pending |
| count | SeqOneByOne:iBCRD | CountHurdleNegBin | gradient | ~. | 200 | null | size | 0.0625 | rate | 0.0462 | pending | flagged, confirmation pending |
| count | Fixed:Rerandomization | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | null | coverage |  0.9 | unknown | 0.0464 | pending | flagged, confirmation pending |
| count | Fixed:OptimalBlocks@0.2 | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | null | size |  0.1 | unknown | 0.0473 | pending | flagged, confirmation pending |
| count | Fixed:Bernoulli@0.2 | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | null | coverage |  0.9 | unknown | 0.0473 | pending | flagged, confirmation pending |
| count | Fixed:Optimal@0.2 | CountZeroInflatedPoisson | gradient | ~1 | 200 | null | size |  0.1 | unknown | 0.0484 | pending | flagged, confirmation pending |
| count | Fixed:Optimal@0.2 | CountZeroInflatedPoisson | gradient | ~1 | 200 | null | coverage |  0.9 | unknown | 0.0484 | pending | flagged, confirmation pending |
| count | SeqOneByOne:KK21stepwise | CountHurdleNegBin | gradient | ~. | 200 | null | size | 0.0625 | rate | 0.0486 | pending | flagged, confirmation pending |

[← Campaign 2026-12-16-07f89a8a summary](README.md)
