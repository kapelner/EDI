[← Campaign 2026-12-14-b0c41456 summary](README.md)

# Screen flags and confirmation verdicts

187 test(s) flagged at the screen (Benjamini-Hochberg q < 0.05): 16 fail (confirmed), 171 flagged, confirmation pending.

By the rule that set the level: cap 1, rate 2, unknown 184.

The 187 most significant (all rows: [`summary/confirmation_summary.csv`](summary/confirmation_summary.csv)).

| response | design | class | procedure | formula | n | effect | metric | level | rule | q | confirmation | status |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| count | real:hnp_cbb:DesignFixedBernoulli | CountZeroInflatedPoisson | gradient | ~. | 192 | real_null | size |  0.1 | unknown |    0 | 0.849 over 5000 | fail (confirmed) |
| count | real:hnp_cbb:DesignFixedBernoulli | CountZeroInflatedPoisson | lik_ratio | ~. | 192 | real_null | size |  0.1 | unknown |    0 | 0.849 over 5000 | fail (confirmed) |
| count | real:hnp_cbb:DesignFixedBernoulli | CountZeroInflatedPoisson | score | ~. | 192 | real_null | size |  0.1 | unknown |    0 | 0.849 over 5000 | fail (confirmed) |
| count | real:hnp_cbb:DesignFixedBernoulli | CountZeroInflatedPoisson | gradient | ~1 | 192 | real_null | size |  0.1 | unknown |    0 | 0.851 over 5000 | fail (confirmed) |
| count | real:hnp_cbb:DesignFixedBernoulli | CountZeroInflatedPoisson | lik_ratio | ~1 | 192 | real_null | size |  0.1 | unknown |    0 | 0.851 over 5000 | fail (confirmed) |
| count | real:hnp_cbb:DesignFixedBernoulli | CountZeroInflatedPoisson | score | ~1 | 192 | real_null | size |  0.1 | unknown |    0 | 0.851 over 5000 | fail (confirmed) |
| count | real:hnp_cbb:DesignFixedBernoulli | CountZeroInflatedPoisson | gradient | ~. | 192 | real_null | coverage |  0.9 | unknown |    0 | 0.151 over 5000 | fail (confirmed) |
| count | real:hnp_cbb:DesignFixedBernoulli | CountZeroInflatedPoisson | lik_ratio | ~. | 192 | real_null | coverage |  0.9 | unknown |    0 | 0.151 over 5000 | fail (confirmed) |
| count | real:hnp_cbb:DesignFixedBernoulli | CountZeroInflatedPoisson | score | ~. | 192 | real_null | coverage |  0.9 | unknown |    0 | 0.151 over 5000 | fail (confirmed) |
| count | real:hnp_cbb:DesignFixedBernoulli | CountZeroInflatedPoisson | gradient | ~1 | 192 | real_null | coverage |  0.9 | unknown |    0 | 0.149 over 5000 | fail (confirmed) |
| count | real:hnp_cbb:DesignFixedBernoulli | CountZeroInflatedPoisson | lik_ratio | ~1 | 192 | real_null | coverage |  0.9 | unknown |    0 | 0.149 over 5000 | fail (confirmed) |
| count | real:hnp_cbb:DesignFixedBernoulli | CountZeroInflatedPoisson | score | ~1 | 192 | real_null | coverage |  0.9 | unknown |    0 | 0.149 over 5000 | fail (confirmed) |
| incidence | Fixed:Greedy | IncidBinomialIdentityRiskDiff | score | ~. | 1000 | null | coverage | 0.948 | unknown | 3.97e-35 | pending | flagged, confirmation pending |
| incidence | SeqOneByOne:PocockSimon | IncidBinomialIdentityRiskDiff | score | ~. | 1000 | null | coverage | 0.948 | unknown | 1.71e-33 | pending | flagged, confirmation pending |
| incidence | Fixed:GreedyDOptimal | IncidBinomialIdentityRiskDiff | score | ~. | 1000 | null | coverage | 0.948 | unknown | 2.54e-32 | pending | flagged, confirmation pending |
| incidence | SeqOneByOne:SPBR | IncidBinomialIdentityRiskDiff | score | ~. | 1000 | null | coverage | 0.948 | unknown | 9.84e-31 | pending | flagged, confirmation pending |
| incidence | SeqOneByOne:KK21 | IncidBinomialIdentityRiskDiff | score | ~. | 1000 | null | coverage | 0.948 | unknown | 1.32e-30 | pending | flagged, confirmation pending |
| incidence | Fixed:Optimal | IncidBinomialIdentityRiskDiff | score | ~. | 1000 | null | coverage | 0.948 | unknown | 1.27e-29 | pending | flagged, confirmation pending |
| incidence | SeqOneByOne:Atkinson | IncidBinomialIdentityRiskDiff | score | ~. | 1000 | null | coverage | 0.948 | unknown | 3.59e-29 | pending | flagged, confirmation pending |
| incidence | Fixed:Greedy | IncidBinomialIdentityRiskDiff | score | ~. | 1000 | null | size | 0.0525 | unknown | 3.83e-29 | pending | flagged, confirmation pending |
| incidence | Fixed:Greedy@0.2 | IncidBinomialIdentityRiskDiff | score | ~. | 1000 | null | coverage | 0.948 | unknown | 1.17e-27 | pending | flagged, confirmation pending |
| incidence | Fixed:GreedyDOptimal | IncidBinomialIdentityRiskDiff | score | ~. | 1000 | null | size | 0.0525 | unknown | 1.25e-27 | pending | flagged, confirmation pending |
| incidence | Fixed:GreedyDOptimal@0.2 | IncidBinomialIdentityRiskDiff | score | ~. | 1000 | null | coverage | 0.948 | unknown | 2.78e-27 | pending | flagged, confirmation pending |
| incidence | SeqOneByOne:PocockSimon | IncidBinomialIdentityRiskDiff | score | ~. | 1000 | null | size | 0.0525 | unknown | 2.97e-27 | pending | flagged, confirmation pending |
| incidence | SeqOneByOne:KK14 | IncidBinomialIdentityRiskDiff | score | ~. | 1000 | null | coverage | 0.948 | unknown | 9.21e-27 | pending | flagged, confirmation pending |
| incidence | SeqOneByOne:KK21stepwise | IncidBinomialIdentityRiskDiff | score | ~. | 1000 | null | coverage | 0.948 | unknown | 1.12e-25 | pending | flagged, confirmation pending |
| incidence | Fixed:iBCRD | IncidBinomialIdentityRiskDiff | score | ~. | 1000 | null | coverage | 0.948 | unknown | 1.17e-24 | pending | flagged, confirmation pending |
| incidence | SeqOneByOne:SPBR | IncidBinomialIdentityRiskDiff | score | ~. | 1000 | null | size | 0.0525 | unknown | 3.05e-24 | pending | flagged, confirmation pending |
| incidence | Fixed:Bernoulli@0.2 | IncidBinomialIdentityRiskDiff | score | ~. | 1000 | null | coverage | 0.948 | unknown | 3.05e-24 | pending | flagged, confirmation pending |
| incidence | Fixed:Blocking | IncidBinomialIdentityRiskDiff | score | ~. | 1000 | null | coverage | 0.948 | unknown | 7.38e-24 | pending | flagged, confirmation pending |
| incidence | Fixed:OptimalBlocks | IncidBinomialIdentityRiskDiff | score | ~. | 1000 | null | coverage | 0.948 | unknown | 2.18e-23 | pending | flagged, confirmation pending |
| incidence | Fixed:BinaryMatch | IncidBinomialIdentityRiskDiff | score | ~. | 1000 | null | coverage | 0.948 | unknown | 2.51e-23 | pending | flagged, confirmation pending |
| incidence | SeqOneByOne:Efron | IncidBinomialIdentityRiskDiff | score | ~. | 1000 | null | coverage | 0.948 | unknown | 2.51e-23 | pending | flagged, confirmation pending |
| incidence | Fixed:Rerandomization | IncidBinomialIdentityRiskDiff | score | ~. | 1000 | null | coverage | 0.948 | unknown | 6.03e-23 | pending | flagged, confirmation pending |
| incidence | Fixed:Blocking@0.2 | IncidBinomialIdentityRiskDiff | score | ~. | 1000 | null | coverage | 0.948 | unknown | 7.15e-23 | pending | flagged, confirmation pending |
| incidence | Fixed:iBCRD | IncidBinomialIdentityRiskDiff | score | ~. | 1000 | null | size | 0.0525 | unknown | 5.62e-22 | pending | flagged, confirmation pending |
| incidence | Fixed:Optimal | IncidBinomialIdentityRiskDiff | score | ~. | 1000 | null | size | 0.0525 | unknown | 6.03e-22 | pending | flagged, confirmation pending |
| incidence | Fixed:MatchingGreedyPairSwitching | IncidBinomialIdentityRiskDiff | score | ~. | 1000 | null | coverage | 0.948 | unknown | 6.48e-22 | pending | flagged, confirmation pending |
| incidence | SeqOneByOne:KK14 | IncidBinomialIdentityRiskDiff | score | ~. | 1000 | null | size | 0.0525 | unknown | 1.69e-21 | pending | flagged, confirmation pending |
| incidence | SeqOneByOne:Efron | IncidBinomialIdentityRiskDiff | score | ~. | 1000 | null | size | 0.0525 | unknown | 3.98e-21 | pending | flagged, confirmation pending |
| incidence | Fixed:Bernoulli@0.2 | IncidBinomialIdentityRiskDiff | score | ~. | 1000 | null | size | 0.0525 | unknown | 1e-20 | pending | flagged, confirmation pending |
| incidence | SeqOneByOne:KK21stepwise | IncidBinomialIdentityRiskDiff | score | ~. | 1000 | null | size | 0.0525 | unknown | 1e-20 | pending | flagged, confirmation pending |
| incidence | Fixed:Blocking | IncidBinomialIdentityRiskDiff | score | ~. | 1000 | null | size | 0.0525 | unknown | 1.18e-20 | pending | flagged, confirmation pending |
| incidence | SeqOneByOne:Atkinson | IncidBinomialIdentityRiskDiff | score | ~. | 1000 | null | size | 0.0525 | unknown | 3.04e-20 | pending | flagged, confirmation pending |
| incidence | Fixed:GreedyDOptimal@0.2 | IncidBinomialIdentityRiskDiff | score | ~. | 1000 | null | size | 0.0525 | unknown | 9.98e-20 | pending | flagged, confirmation pending |
| incidence | Fixed:Bernoulli | IncidBinomialIdentityRiskDiff | score | ~. | 1000 | null | coverage | 0.948 | unknown | 9.98e-20 | pending | flagged, confirmation pending |
| incidence | SeqOneByOne:RandomBlockSize@0.2 | IncidBinomialIdentityRiskDiff | score | ~. | 1000 | null | coverage | 0.948 | unknown | 1.07e-19 | pending | flagged, confirmation pending |
| incidence | Fixed:Blocking@0.2 | IncidBinomialIdentityRiskDiff | score | ~. | 1000 | null | size | 0.0525 | unknown | 2.26e-19 | pending | flagged, confirmation pending |
| incidence | SeqOneByOne:KK21 | IncidBinomialIdentityRiskDiff | score | ~. | 1000 | null | size | 0.0525 | unknown | 2.65e-19 | pending | flagged, confirmation pending |
| incidence | Fixed:Bernoulli | IncidBinomialIdentityRiskDiff | score | ~. | 1000 | null | size | 0.0525 | unknown | 6.09e-19 | pending | flagged, confirmation pending |
| incidence | Fixed:GreedyDOptimal | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 1000 | null | size | 0.0525 | unknown | 7.15e-19 | pending | flagged, confirmation pending |
| incidence | Fixed:GreedyDOptimal | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 1000 | null | coverage | 0.948 | unknown | 7.67e-19 | pending | flagged, confirmation pending |
| incidence | Fixed:OptimalBlocks | IncidBinomialIdentityRiskDiff | score | ~. | 1000 | null | size | 0.0525 | unknown | 1.75e-18 | pending | flagged, confirmation pending |
| incidence | Fixed:Greedy@0.2 | IncidBinomialIdentityRiskDiff | score | ~. | 1000 | null | size | 0.0525 | unknown | 5.18e-18 | pending | flagged, confirmation pending |
| incidence | Fixed:BinaryMatch | IncidBinomialIdentityRiskDiff | score | ~. | 1000 | null | size | 0.0525 | unknown | 1.17e-17 | pending | flagged, confirmation pending |
| incidence | Fixed:Greedy | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 1000 | null | size | 0.0525 | unknown | 1.37e-17 | pending | flagged, confirmation pending |
| incidence | Fixed:Greedy | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 1000 | null | coverage | 0.948 | unknown | 1.46e-17 | pending | flagged, confirmation pending |
| incidence | SeqOneByOne:SPBR@0.2 | IncidBinomialIdentityRiskDiff | score | ~. | 1000 | null | coverage | 0.948 | unknown | 3.89e-17 | pending | flagged, confirmation pending |
| incidence | Fixed:Rerandomization | IncidBinomialIdentityRiskDiff | score | ~. | 1000 | null | size | 0.0525 | unknown | 5.19e-16 | pending | flagged, confirmation pending |
| incidence | Fixed:Rerandomization@0.2 | IncidBinomialIdentityRiskDiff | score | ~. | 1000 | null | coverage | 0.948 | unknown | 1.58e-15 | pending | flagged, confirmation pending |
| incidence | SeqOneByOne:Urn | IncidBinomialIdentityRiskDiff | score | ~. | 1000 | null | coverage | 0.948 | unknown | 1.82e-15 | pending | flagged, confirmation pending |
| incidence | Fixed:iBCRD@0.2 | IncidBinomialIdentityRiskDiff | score | ~. | 1000 | null | coverage | 0.948 | unknown | 4.64e-15 | pending | flagged, confirmation pending |
| incidence | Fixed:MatchingGreedyPairSwitching | IncidBinomialIdentityRiskDiff | score | ~. | 1000 | null | size | 0.0525 | unknown | 9.12e-15 | pending | flagged, confirmation pending |
| incidence | SeqOneByOne:SPBR@0.2 | IncidBinomialIdentityRiskDiff | score | ~. | 1000 | null | size | 0.0525 | unknown | 9.12e-15 | pending | flagged, confirmation pending |
| incidence | Fixed:Rerandomization@0.2 | IncidBinomialIdentityRiskDiff | score | ~. | 1000 | null | size | 0.0525 | unknown | 6.74e-14 | pending | flagged, confirmation pending |
| incidence | Fixed:iBCRD@0.2 | IncidBinomialIdentityRiskDiff | score | ~. | 1000 | null | size | 0.0525 | unknown | 1.33e-13 | pending | flagged, confirmation pending |
| incidence | Fixed:GreedyDOptimal | IncidBinomialIdentityRiskDiff | gradient | ~. | 1000 | null | size | 0.0525 | unknown | 4.05e-13 | pending | flagged, confirmation pending |
| incidence | Fixed:GreedyDOptimal | IncidBinomialIdentityRiskDiff | gradient | ~. | 1000 | null | coverage | 0.948 | unknown | 8.46e-13 | pending | flagged, confirmation pending |
| incidence | Fixed:Greedy | IncidBinomialIdentityRiskDiff | gradient | ~. | 1000 | null | size | 0.0525 | unknown | 8.97e-13 | pending | flagged, confirmation pending |
| incidence | Fixed:Greedy | IncidBinomialIdentityRiskDiff | gradient | ~. | 1000 | null | coverage | 0.948 | unknown | 1.74e-12 | pending | flagged, confirmation pending |
| incidence | SeqOneByOne:PocockSimon | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 1000 | null | size | 0.0525 | unknown | 2.28e-12 | pending | flagged, confirmation pending |
| incidence | SeqOneByOne:PocockSimon | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 1000 | null | coverage | 0.948 | unknown | 2.41e-12 | pending | flagged, confirmation pending |
| incidence | SeqOneByOne:KK14 | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 1000 | null | size | 0.0525 | unknown | 5.33e-12 | pending | flagged, confirmation pending |
| incidence | SeqOneByOne:KK14 | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 1000 | null | coverage | 0.948 | unknown | 5.65e-12 | pending | flagged, confirmation pending |
| incidence | SeqOneByOne:RandomBlockSize@0.2 | IncidBinomialIdentityRiskDiff | score | ~. | 1000 | null | size | 0.0525 | unknown | 1.14e-11 | pending | flagged, confirmation pending |
| incidence | Fixed:OptimalBlocks@0.2 | IncidBinomialIdentityRiskDiff | score | ~. | 1000 | null | coverage | 0.948 | unknown | 1.14e-11 | pending | flagged, confirmation pending |
| incidence | Fixed:iBCRD | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 1000 | null | size | 0.0525 | unknown | 1.19e-11 | pending | flagged, confirmation pending |
| incidence | SeqOneByOne:Urn | IncidBinomialIdentityRiskDiff | score | ~. | 1000 | null | size | 0.0525 | unknown | 1.19e-11 | pending | flagged, confirmation pending |
| incidence | Fixed:Blocking@0.2 | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 1000 | null | coverage | 0.948 | unknown | 1.24e-11 | pending | flagged, confirmation pending |
| incidence | Fixed:iBCRD | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 1000 | null | coverage | 0.948 | unknown | 1.24e-11 | pending | flagged, confirmation pending |
| incidence | Fixed:Optimal@0.2 | IncidBinomialIdentityRiskDiff | score | ~. | 1000 | null | coverage | 0.948 | unknown | 2.53e-11 | pending | flagged, confirmation pending |
| incidence | Fixed:Blocking@0.2 | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 1000 | null | size | 0.0525 | unknown | 2.67e-11 | pending | flagged, confirmation pending |
| incidence | SeqOneByOne:iBCRD@0.2 | IncidBinomialIdentityRiskDiff | score | ~. | 1000 | null | coverage | 0.948 | unknown | 5.78e-11 | pending | flagged, confirmation pending |
| incidence | SeqOneByOne:SPBR | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 1000 | null | size | 0.0525 | unknown | 6.11e-11 | pending | flagged, confirmation pending |
| incidence | SeqOneByOne:SPBR | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 1000 | null | coverage | 0.948 | unknown | 6.45e-11 | pending | flagged, confirmation pending |
| incidence | SeqOneByOne:Efron | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 1000 | null | size | 0.0525 | unknown | 1.38e-10 | pending | flagged, confirmation pending |
| incidence | SeqOneByOne:Efron | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 1000 | null | coverage | 0.948 | unknown | 1.46e-10 | pending | flagged, confirmation pending |
| incidence | Fixed:Blocking | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 1000 | null | size | 0.0525 | unknown | 2.99e-10 | pending | flagged, confirmation pending |
| incidence | Fixed:GreedyDOptimal@0.2 | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 1000 | null | size | 0.0525 | unknown | 2.99e-10 | pending | flagged, confirmation pending |
| incidence | Fixed:OptimalBlocks | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 1000 | null | size | 0.0525 | unknown | 2.99e-10 | pending | flagged, confirmation pending |
| incidence | SeqOneByOne:KK21stepwise | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 1000 | null | size | 0.0525 | unknown | 2.99e-10 | pending | flagged, confirmation pending |
| incidence | Fixed:Blocking | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 1000 | null | coverage | 0.948 | unknown | 3.06e-10 | pending | flagged, confirmation pending |
| incidence | Fixed:GreedyDOptimal@0.2 | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 1000 | null | coverage | 0.948 | unknown | 3.06e-10 | pending | flagged, confirmation pending |
| incidence | Fixed:OptimalBlocks | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 1000 | null | coverage | 0.948 | unknown | 3.06e-10 | pending | flagged, confirmation pending |
| incidence | SeqOneByOne:KK21stepwise | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 1000 | null | coverage | 0.948 | unknown | 3.06e-10 | pending | flagged, confirmation pending |
| incidence | SeqOneByOne:PocockSimon | IncidBinomialIdentityRiskDiff | gradient | ~. | 1000 | null | size | 0.0525 | unknown | 1.28e-09 | pending | flagged, confirmation pending |
| incidence | Fixed:Bernoulli | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 1000 | null | size | 0.0525 | unknown | 1.39e-09 | pending | flagged, confirmation pending |
| incidence | Fixed:Optimal | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 1000 | null | size | 0.0525 | unknown | 1.39e-09 | pending | flagged, confirmation pending |
| incidence | SeqOneByOne:Atkinson | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 1000 | null | size | 0.0525 | unknown | 1.39e-09 | pending | flagged, confirmation pending |
| incidence | SeqOneByOne:KK21 | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 1000 | null | size | 0.0525 | unknown | 1.39e-09 | pending | flagged, confirmation pending |
| incidence | Fixed:Bernoulli | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 1000 | null | coverage | 0.948 | unknown | 1.42e-09 | pending | flagged, confirmation pending |
| incidence | Fixed:Optimal | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 1000 | null | coverage | 0.948 | unknown | 1.42e-09 | pending | flagged, confirmation pending |
| incidence | SeqOneByOne:Atkinson | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 1000 | null | coverage | 0.948 | unknown | 1.42e-09 | pending | flagged, confirmation pending |
| incidence | SeqOneByOne:KK21 | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 1000 | null | coverage | 0.948 | unknown | 1.42e-09 | pending | flagged, confirmation pending |
| incidence | SeqOneByOne:PocockSimon | IncidBinomialIdentityRiskDiff | gradient | ~. | 1000 | null | coverage | 0.948 | unknown | 2.31e-09 | pending | flagged, confirmation pending |
| incidence | Fixed:Greedy@0.2 | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 1000 | null | size | 0.0525 | unknown | 6.44e-09 | pending | flagged, confirmation pending |
| incidence | Fixed:Greedy@0.2 | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 1000 | null | coverage | 0.948 | unknown | 6.77e-09 | pending | flagged, confirmation pending |
| continuous | SeqOneByOne:KK21stepwise | ContinKKGLMM | wald | ~. | 50 | null | size |  0.1 | unknown | 7.28e-09 | 0.14 over 4989 | fail (confirmed) |
| incidence | Fixed:iBCRD | IncidBinomialIdentityRiskDiff | gradient | ~. | 1000 | null | size | 0.0525 | unknown | 1.14e-08 | pending | flagged, confirmation pending |
| incidence | SeqOneByOne:SPBR | IncidBinomialIdentityRiskDiff | gradient | ~. | 1000 | null | coverage | 0.948 | unknown | 1.2e-08 | pending | flagged, confirmation pending |
| incidence | SeqOneByOne:SPBR | IncidBinomialIdentityRiskDiff | gradient | ~. | 1000 | null | size | 0.0525 | unknown | 1.26e-08 | pending | flagged, confirmation pending |
| incidence | Fixed:Bernoulli@0.2 | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 1000 | null | size | 0.0525 | unknown | 1.33e-08 | pending | flagged, confirmation pending |
| incidence | Fixed:Bernoulli@0.2 | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 1000 | null | coverage | 0.948 | unknown | 1.38e-08 | pending | flagged, confirmation pending |
| incidence | Fixed:iBCRD | IncidBinomialIdentityRiskDiff | gradient | ~. | 1000 | null | coverage | 0.948 | unknown | 1.38e-08 | pending | flagged, confirmation pending |
| incidence | Fixed:Rerandomization | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 1000 | null | size | 0.0525 | unknown | 2.79e-08 | pending | flagged, confirmation pending |
| incidence | Fixed:Rerandomization | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 1000 | null | coverage | 0.948 | unknown | 2.93e-08 | pending | flagged, confirmation pending |
| incidence | Fixed:OptimalBlocks@0.2 | IncidBinomialIdentityRiskDiff | score | ~. | 1000 | null | size | 0.0525 | unknown | 5.54e-08 | pending | flagged, confirmation pending |
| incidence | Fixed:BinaryMatch | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 1000 | null | size | 0.0525 | unknown | 5.77e-08 | pending | flagged, confirmation pending |
| incidence | Fixed:Optimal@0.2 | IncidBinomialIdentityRiskDiff | score | ~. | 1000 | null | size | 0.0525 | unknown | 5.77e-08 | pending | flagged, confirmation pending |
| incidence | Fixed:BinaryMatch | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 1000 | null | coverage | 0.948 | unknown | 6.05e-08 | pending | flagged, confirmation pending |
| continuous | SeqOneByOne:KK21stepwise | ContinKKGLMM | wald | ~. | 50 | null | coverage |  0.9 | unknown | 6.21e-08 | 0.861 over 4956 | fail (confirmed) |
| incidence | SeqOneByOne:iBCRD@0.2 | IncidBinomialIdentityRiskDiff | score | ~. | 1000 | null | size | 0.0525 | unknown | 1.12e-07 | pending | flagged, confirmation pending |
| incidence | Fixed:MatchingGreedyPairSwitching | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 1000 | null | size | 0.0525 | unknown | 2.43e-07 | pending | flagged, confirmation pending |
| incidence | SeqOneByOne:SPBR@0.2 | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 1000 | null | size | 0.0525 | unknown | 2.43e-07 | pending | flagged, confirmation pending |
| incidence | Fixed:Blocking@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 1000 | null | coverage | 0.948 | unknown | 2.43e-07 | pending | flagged, confirmation pending |
| incidence | Fixed:MatchingGreedyPairSwitching | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 1000 | null | coverage | 0.948 | unknown | 2.53e-07 | pending | flagged, confirmation pending |
| incidence | SeqOneByOne:SPBR@0.2 | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 1000 | null | coverage | 0.948 | unknown | 2.53e-07 | pending | flagged, confirmation pending |
| incidence | Fixed:iBCRD@0.2 | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 1000 | null | size | 0.0525 | unknown | 4.91e-07 | pending | flagged, confirmation pending |
| incidence | Fixed:iBCRD@0.2 | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 1000 | null | coverage | 0.948 | unknown | 5.14e-07 | pending | flagged, confirmation pending |
| incidence | Fixed:Blocking@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 1000 | null | size | 0.0525 | unknown | 8.91e-07 | pending | flagged, confirmation pending |
| incidence | Fixed:Rerandomization@0.2 | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 1000 | null | size | 0.0525 | unknown | 1.03e-06 | pending | flagged, confirmation pending |
| incidence | Fixed:Rerandomization@0.2 | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 1000 | null | coverage | 0.948 | unknown | 1.03e-06 | pending | flagged, confirmation pending |
| incidence | Fixed:GreedyDOptimal@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 1000 | null | coverage | 0.948 | unknown | 1.68e-06 | pending | flagged, confirmation pending |
| incidence | Fixed:GreedyDOptimal@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 1000 | null | size | 0.0525 | unknown | 1.73e-06 | pending | flagged, confirmation pending |
| incidence | SeqOneByOne:Efron | IncidBinomialIdentityRiskDiff | gradient | ~. | 1000 | null | size | 0.0525 | unknown | 1.73e-06 | pending | flagged, confirmation pending |
| incidence | Fixed:OptimalBlocks | IncidBinomialIdentityRiskDiff | gradient | ~. | 1000 | null | coverage | 0.948 | unknown | 1.73e-06 | pending | flagged, confirmation pending |
| incidence | Fixed:OptimalBlocks | IncidBinomialIdentityRiskDiff | gradient | ~. | 1000 | null | size | 0.0525 | unknown | 1.81e-06 | pending | flagged, confirmation pending |
| incidence | SeqOneByOne:Efron | IncidBinomialIdentityRiskDiff | gradient | ~. | 1000 | null | coverage | 0.948 | unknown | 1.89e-06 | pending | flagged, confirmation pending |
| incidence | Fixed:Rerandomization | IncidBinomialIdentityRiskDiff | gradient | ~. | 1000 | null | coverage | 0.948 | unknown | 3.4e-06 | pending | flagged, confirmation pending |
| incidence | Fixed:Greedy@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 1000 | null | size | 0.0525 | unknown | 3.5e-06 | pending | flagged, confirmation pending |
| incidence | Fixed:Optimal | IncidBinomialIdentityRiskDiff | gradient | ~. | 1000 | null | size | 0.0525 | unknown | 3.5e-06 | pending | flagged, confirmation pending |
| incidence | Fixed:Greedy@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 1000 | null | coverage | 0.948 | unknown | 3.5e-06 | pending | flagged, confirmation pending |
| incidence | Fixed:Optimal | IncidBinomialIdentityRiskDiff | gradient | ~. | 1000 | null | coverage | 0.948 | unknown | 3.66e-06 | pending | flagged, confirmation pending |
| incidence | SeqOneByOne:KK14 | IncidBinomialIdentityRiskDiff | gradient | ~. | 1000 | null | size | 0.0525 | unknown | 6.43e-06 | pending | flagged, confirmation pending |
| incidence | SeqOneByOne:KK21 | IncidBinomialIdentityRiskDiff | gradient | ~. | 1000 | null | size | 0.0525 | unknown | 6.43e-06 | pending | flagged, confirmation pending |
| incidence | SeqOneByOne:KK14 | IncidBinomialIdentityRiskDiff | gradient | ~. | 1000 | null | coverage | 0.948 | unknown | 6.43e-06 | pending | flagged, confirmation pending |
| incidence | SeqOneByOne:Atkinson | IncidBinomialIdentityRiskDiff | gradient | ~. | 1000 | null | coverage | 0.948 | unknown | 6.71e-06 | pending | flagged, confirmation pending |
| incidence | SeqOneByOne:KK21 | IncidBinomialIdentityRiskDiff | gradient | ~. | 1000 | null | coverage | 0.948 | unknown | 7.36e-06 | pending | flagged, confirmation pending |
| incidence | Fixed:Rerandomization | IncidBinomialIdentityRiskDiff | gradient | ~. | 1000 | null | size | 0.0525 | unknown | 1.18e-05 | pending | flagged, confirmation pending |
| incidence | SeqOneByOne:Atkinson | IncidBinomialIdentityRiskDiff | gradient | ~. | 1000 | null | size | 0.0525 | unknown | 1.29e-05 | pending | flagged, confirmation pending |
| incidence | Fixed:Blocking | IncidBinomialIdentityRiskDiff | gradient | ~. | 1000 | null | size | 0.0525 | unknown | 2.34e-05 | pending | flagged, confirmation pending |
| incidence | Fixed:iBCRD@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 1000 | null | size | 0.0525 | unknown | 2.34e-05 | pending | flagged, confirmation pending |
| incidence | Fixed:Blocking | IncidBinomialIdentityRiskDiff | gradient | ~. | 1000 | null | coverage | 0.948 | unknown | 2.34e-05 | pending | flagged, confirmation pending |
| incidence | Fixed:Bernoulli@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 1000 | null | size | 0.0525 | unknown | 2.43e-05 | pending | flagged, confirmation pending |
| incidence | SeqOneByOne:KK21stepwise | IncidBinomialIdentityRiskDiff | gradient | ~. | 1000 | null | size | 0.0525 | unknown | 2.43e-05 | pending | flagged, confirmation pending |
| incidence | SeqOneByOne:Urn | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 1000 | null | size | 0.0525 | unknown | 2.49e-05 | pending | flagged, confirmation pending |
| incidence | Fixed:Bernoulli@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 1000 | null | coverage | 0.948 | unknown | 2.49e-05 | pending | flagged, confirmation pending |
| incidence | SeqOneByOne:KK21stepwise | IncidBinomialIdentityRiskDiff | gradient | ~. | 1000 | null | coverage | 0.948 | unknown | 2.49e-05 | pending | flagged, confirmation pending |
| incidence | Fixed:iBCRD@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 1000 | null | coverage | 0.948 | unknown | 2.58e-05 | pending | flagged, confirmation pending |
| incidence | SeqOneByOne:Urn | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 1000 | null | coverage | 0.948 | unknown | 2.58e-05 | pending | flagged, confirmation pending |
| incidence | SeqOneByOne:SPBR@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 1000 | null | size | 0.0525 | unknown | 4.48e-05 | pending | flagged, confirmation pending |
| incidence | SeqOneByOne:RandomBlockSize@0.2 | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 1000 | null | size | 0.0525 | unknown | 4.66e-05 | pending | flagged, confirmation pending |
| incidence | SeqOneByOne:RandomBlockSize@0.2 | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 1000 | null | coverage | 0.948 | unknown | 4.82e-05 | pending | flagged, confirmation pending |
| incidence | SeqOneByOne:SPBR@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 1000 | null | coverage | 0.948 | unknown | 4.82e-05 | pending | flagged, confirmation pending |
| incidence | Fixed:MatchingGreedyPairSwitching | IncidBinomialIdentityRiskDiff | gradient | ~. | 1000 | null | size | 0.0525 | unknown | 0.000155 | pending | flagged, confirmation pending |
| incidence | Fixed:Rerandomization@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 1000 | null | coverage | 0.948 | unknown | 0.000155 | pending | flagged, confirmation pending |
| incidence | Fixed:Rerandomization@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 1000 | null | size | 0.0525 | unknown | 0.000161 | pending | flagged, confirmation pending |
| incidence | Fixed:MatchingGreedyPairSwitching | IncidBinomialIdentityRiskDiff | gradient | ~. | 1000 | null | coverage | 0.948 | unknown | 0.000167 | pending | flagged, confirmation pending |
| incidence | Fixed:Bernoulli | IncidBinomialIdentityRiskDiff | gradient | ~. | 1000 | null | size | 0.0525 | unknown | 0.000282 | pending | flagged, confirmation pending |
| incidence | Fixed:Bernoulli | IncidBinomialIdentityRiskDiff | gradient | ~. | 1000 | null | coverage | 0.948 | unknown | 0.000536 | pending | flagged, confirmation pending |
| incidence | Fixed:OptimalBlocks@0.2 | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 1000 | null | size | 0.0525 | unknown | 0.000965 | pending | flagged, confirmation pending |
| incidence | Fixed:OptimalBlocks@0.2 | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 1000 | null | coverage | 0.948 | unknown | 0.000999 | pending | flagged, confirmation pending |
| incidence | SeqOneByOne:RandomBlockSize@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 1000 | null | size | 0.0525 | unknown | 0.00171 | pending | flagged, confirmation pending |
| incidence | SeqOneByOne:RandomBlockSize@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 1000 | null | coverage | 0.948 | unknown | 0.00177 | pending | flagged, confirmation pending |
| incidence | SeqOneByOne:Urn | IncidBinomialIdentityRiskDiff | gradient | ~. | 1000 | null | size | 0.0525 | unknown | 0.00287 | pending | flagged, confirmation pending |
| incidence | SeqOneByOne:Urn | IncidBinomialIdentityRiskDiff | gradient | ~. | 1000 | null | coverage | 0.948 | unknown | 0.00308 | pending | flagged, confirmation pending |
| continuous | SeqOneByOne:KK14 | ContinKKGLMM | wald | ~. | 50 | null | size |  0.1 | unknown | 0.00675 | 0.139 over 4932 | flagged, confirmation pending |
| continuous | SeqOneByOne:KK14 | ContinKKGLMM | wald | ~. | 50 | null | coverage |  0.9 | unknown | 0.00895 | 0.861 over 4883 | flagged, confirmation pending |
| incidence | SeqOneByOne:iBCRD@0.2 | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 1000 | null | size | 0.0525 | unknown | 0.00907 | pending | flagged, confirmation pending |
| incidence | SeqOneByOne:iBCRD@0.2 | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 1000 | null | coverage | 0.948 | unknown | 0.00907 | pending | flagged, confirmation pending |
| continuous | SeqOneByOne:KK21 | ContinKKGLMM | wald | ~. | 50 | null | size |  0.1 | unknown | 0.0106 | 0.135 over 4995 | fail (confirmed) |
| incidence | SeqOneByOne:KK14 | IncidKKCondLogitOneLik | gradient | ~. | 50 | null | size |  0.1 | cap | 0.0109 | pending | flagged, confirmation pending |
| continuous | SeqOneByOne:KK21 | ContinKKGLMM | wald | ~. | 50 | null | coverage |  0.9 | unknown | 0.013 | 0.866 over 4961 | fail (confirmed) |
| incidence | Fixed:Optimal@0.2 | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 1000 | null | size | 0.0525 | unknown | 0.0146 | pending | flagged, confirmation pending |
| incidence | Fixed:Optimal@0.2 | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 1000 | null | coverage | 0.948 | unknown | 0.015 | pending | flagged, confirmation pending |
| count | real:hnp_cbb:DesignFixedBernoulli | CountNegBin | score | ~. | 192 | real_null | size | 0.063 | rate | 0.0347 | pending | flagged, confirmation pending |
| count | real:hnp_cbb:DesignFixedBernoulli | CountNegBin | score | ~. | 192 | real_null | coverage | 0.937 | rate | 0.0347 | pending | flagged, confirmation pending |

[← Campaign 2026-12-14-b0c41456 summary](README.md)
