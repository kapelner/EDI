[← Campaign 2026-12-16-07f89a8a summary](README.md)

# Screen flags and confirmation verdicts

122 test(s) flagged at the screen (Benjamini-Hochberg q < 0.05): 27 cleared by confirmation, 95 fail (confirmed).

By the rule that set the level: cap 15, finite 6, rate 9, rate_check 37, unknown 55.

The 122 most significant (all rows: [`summary/confirmation_summary.csv`](summary/confirmation_summary.csv)).

| response | design | class | procedure | formula | n | effect | metric | level | rule | q | confirmation | status |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| count | real:hnp_cbb:DesignFixedBernoulli | CountZeroInflatedPoisson | gradient | ~. | 192 | real_null | size |  0.1 | unknown |    0 | 0.849 over 5000 | fail (confirmed) |
| count | real:hnp_cbb:DesignFixedBernoulli | CountZeroInflatedPoisson | gradient | ~1 | 192 | real_null | size |  0.1 | unknown |    0 | 0.851 over 5000 | fail (confirmed) |
| count | real:hnp_cbb:DesignFixedBernoulli | CountZeroInflatedPoisson | gradient | ~. | 192 | real_null | coverage |  0.9 | unknown |    0 | 0.151 over 5000 | fail (confirmed) |
| count | real:hnp_cbb:DesignFixedBernoulli | CountZeroInflatedPoisson | gradient | ~1 | 192 | real_null | coverage |  0.9 | unknown |    0 | 0.149 over 5000 | fail (confirmed) |
| count | Fixed:Rerandomization@0.2 | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | null | coverage |  0.9 | unknown | 6.54e-07 | 0.845 over 4932 | fail (confirmed) |
| count | SeqOneByOne:RandomBlockSize | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | null | coverage |  0.9 | unknown | 3.59e-06 | 0.843 over 4902 | fail (confirmed) |
| count | Fixed:OptimalBlocks@0.2 | CountZeroInflatedPoisson | gradient | ~1 | 50 | null | size |  0.1 | unknown | 8.47e-06 | 0.15 over 5000 | fail (confirmed) |
| count | Fixed:BinaryMatch | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | null | coverage |  0.9 | unknown | 8.47e-06 | 0.84 over 4903 | fail (confirmed) |
| count | Fixed:OptimalBlocks@0.2 | CountZeroInflatedPoisson | gradient | ~1 | 50 | null | coverage |  0.9 | unknown | 1.27e-05 | 0.85 over 5000 | fail (confirmed) |
| count | SeqOneByOne:Atkinson | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | null | coverage |  0.9 | unknown | 1.27e-05 | 0.841 over 4909 | fail (confirmed) |
| count | SeqOneByOne:KK21stepwise | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | null | coverage |  0.9 | unknown | 1.27e-05 | 0.848 over 4905 | fail (confirmed) |
| count | SeqOneByOne:KK14 | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | null | coverage |  0.9 | unknown | 3.1e-05 | 0.847 over 4899 | fail (confirmed) |
| count | SeqOneByOne:iBCRD | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | null | coverage |  0.9 | unknown | 4.52e-05 | 0.854 over 4915 | fail (confirmed) |
| survival | Fixed:Bernoulli@0.2 | SurvivalRestrictedMeanDiff | (estimator) | ~. | 1000 | null | bias |    0 | rate_check | 4.52e-05 | 0.176 over 5000 | fail (confirmed) |
| survival | Fixed:Bernoulli@0.2 | SurvivalRestrictedMeanDiff | (estimator) | ~1 | 1000 | null | bias |    0 | rate_check | 4.52e-05 | 0.176 over 5000 | fail (confirmed) |
| count | Fixed:GreedyDOptimal | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | null | coverage |  0.9 | unknown | 7.52e-05 | 0.839 over 4892 | fail (confirmed) |
| count | Fixed:Greedy | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | null | coverage |  0.9 | unknown | 7.52e-05 | 0.839 over 4892 | fail (confirmed) |
| incidence | SeqOneByOne:Bernoulli@0.2 | IncidLogRegr | wald | ~. | 50 | power80 | coverage |  0.9 | cap | 0.000139 | 0.824 over 5000 | fail (confirmed) |
| count | Fixed:Optimal | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | null | coverage |  0.9 | unknown | 0.000172 | 0.851 over 4922 | fail (confirmed) |
| count | Fixed:Blocking | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | null | coverage |  0.9 | unknown | 0.000173 | 0.852 over 4910 | fail (confirmed) |
| count | SeqOneByOne:KK14 | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | null | size |  0.1 | unknown | 0.000261 | 0.148 over 4906 | fail (confirmed) |
| incidence | SeqOneByOne:RandomBlockSize@0.2 | IncidLogRegr | wald | ~. | 50 | power80 | coverage |  0.9 | cap | 0.000458 | 0.847 over 5000 | fail (confirmed) |
| count | SeqOneByOne:iBCRD | CountZeroInflatedNegBin | gradient | ~. | 50 | null | coverage |  0.9 | unknown | 0.000596 | 0.859 over 4915 | fail (confirmed) |
| count | Fixed:Bernoulli | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | null | coverage |  0.9 | unknown | 0.000596 | 0.847 over 4908 | fail (confirmed) |
| survival | Fixed:GreedyDOptimal@0.2 | SurvivalStratCoxPHRegr | wald | ~. | 200 | power50 | coverage | 0.95 | rate_check | 0.000728 | 0.934 over 5000 | cleared by confirmation |
| survival | Fixed:Greedy@0.2 | SurvivalStratCoxPHRegr | wald | ~. | 200 | power50 | coverage | 0.95 | rate_check | 0.000728 | 0.933 over 5000 | cleared by confirmation |
| count | SeqOneByOne:KK21 | CountHurdleNegBin | gradient | ~. | 200 | null | size | 0.0625 | rate | 0.000828 | 0.0974 over 2526 | fail (confirmed) |
| count | Fixed:iBCRD | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | null | coverage |  0.9 | unknown | 0.00138 | 0.843 over 4912 | fail (confirmed) |
| count | Fixed:Optimal@0.2 | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | null | coverage |  0.9 | unknown | 0.00151 | 0.861 over 4905 | fail (confirmed) |
| survival | Fixed:Blocking@0.2 | SurvivalRestrictedMeanDiff | (estimator) | ~. | 1000 | null | bias |    0 | rate_check | 0.00177 | 0.155 over 5000 | fail (confirmed) |
| survival | Fixed:Blocking@0.2 | SurvivalRestrictedMeanDiff | (estimator) | ~1 | 1000 | null | bias |    0 | rate_check | 0.00177 | 0.155 over 5000 | fail (confirmed) |
| count | Fixed:Optimal@0.2 | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | power50 | coverage |  0.9 | unknown | 0.00222 | 0.862 over 4934 | fail (confirmed) |
| incidence | SeqOneByOne:Bernoulli@0.2 | IncidLogRegr | wald | ~1 | 50 | power80 | coverage |  0.9 | cap | 0.00225 | 0.825 over 5000 | fail (confirmed) |
| ordinal | Fixed:BinaryMatch | OrdinalCauchitRegr | gradient | ~. | 50 | null | size |  0.1 | cap | 0.00259 | 0.112 over 5000 | cleared by confirmation |
| count | Fixed:OptimalBlocks | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | null | coverage |  0.9 | unknown | 0.00259 | 0.839 over 4913 | fail (confirmed) |
| survival | Fixed:GreedyDOptimal@0.2 | SurvivalWeibullRegr | wald | ~. | 200 | power20 | coverage | 0.95 | rate_check | 0.00259 | 0.931 over 5000 | fail (confirmed) |
| survival | Fixed:Greedy@0.2 | SurvivalWeibullRegr | wald | ~. | 200 | power20 | coverage | 0.95 | rate_check | 0.00259 | 0.93 over 5000 | fail (confirmed) |
| survival | Fixed:GreedyDOptimal@0.2 | SurvivalStratCoxPHRegr | wald | ~. | 200 | power80 | coverage | 0.95 | rate_check | 0.00259 | 0.932 over 5000 | fail (confirmed) |
| survival | Fixed:Greedy@0.2 | SurvivalStratCoxPHRegr | wald | ~. | 200 | power80 | coverage | 0.95 | rate_check | 0.00259 | 0.932 over 5000 | fail (confirmed) |
| count | SeqOneByOne:Urn | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | null | coverage |  0.9 | unknown | 0.0034 | 0.855 over 4911 | fail (confirmed) |
| count | SeqOneByOne:Bernoulli@0.2 | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | null | coverage |  0.9 | unknown | 0.00499 | 0.856 over 4895 | fail (confirmed) |
| count | SeqOneByOne:Urn | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | null | size |  0.1 | unknown | 0.00512 | 0.137 over 4913 | fail (confirmed) |
| survival | Fixed:GreedyDOptimal@0.2 | SurvivalCoxPHRegr | wald | ~. | 200 | power20 | coverage | 0.95 | rate_check | 0.00512 | 0.933 over 5000 | cleared by confirmation |
| survival | Fixed:Greedy@0.2 | SurvivalCoxPHRegr | wald | ~. | 200 | power20 | coverage | 0.95 | rate_check | 0.00512 | 0.933 over 5000 | fail (confirmed) |
| count | SeqOneByOne:Atkinson | CountZeroInflatedPoisson | gradient | ~1 | 50 | null | size |  0.1 | unknown | 0.00544 | 0.122 over 5000 | cleared by confirmation |
| count | SeqOneByOne:Atkinson | CountZeroInflatedPoisson | gradient | ~1 | 50 | null | coverage |  0.9 | unknown | 0.00544 | 0.878 over 5000 | cleared by confirmation |
| count | Fixed:GreedyDOptimal@0.2 | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | power50 | coverage |  0.9 | unknown | 0.00544 | 0.862 over 4941 | fail (confirmed) |
| count | Fixed:Greedy@0.2 | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | power50 | coverage |  0.9 | unknown | 0.00544 | 0.862 over 4941 | fail (confirmed) |
| incidence | SeqOneByOne:Bernoulli@0.2 | IncidProbitRegr | wald | ~1 | 50 | power80 | coverage |  0.9 | cap | 0.00544 | 0.829 over 5000 | fail (confirmed) |
| count | SeqOneByOne:SPBR | CountZeroInflatedNegBin | gradient | ~. | 50 | null | coverage |  0.9 | unknown | 0.00579 | 0.852 over 4916 | fail (confirmed) |
| count | Fixed:Rerandomization@0.2 | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | power20 | coverage |  0.9 | unknown | 0.00669 | 0.855 over 4915 | fail (confirmed) |
| count | Fixed:Blocking@0.2 | CountHurdleNegBin | gradient | ~. | 200 | null | size | 0.0625 | rate | 0.00694 | 0.101 over 2545 | fail (confirmed) |
| count | SeqOneByOne:RandomBlockSize@0.2 | CountHurdleNegBin | gradient | ~. | 200 | null | size | 0.0625 | rate | 0.00704 | 0.104 over 2531 | fail (confirmed) |
| count | SeqOneByOne:Bernoulli@0.2 | CountZeroInflatedNegBin | wald | ~1 | 50 | null | size |  0.1 | unknown | 0.00716 | 0.129 over 4983 | fail (confirmed) |
| count | SeqOneByOne:Bernoulli@0.2 | CountZeroInflatedNegBin | wald | ~1 | 50 | null | coverage |  0.9 | unknown | 0.00716 | 0.871 over 4983 | fail (confirmed) |
| survival | Fixed:GreedyDOptimal@0.2 | SurvivalCoxPHRegr | wald | ~. | 200 | power80 | coverage | 0.95 | rate_check | 0.00836 | 0.936 over 5000 | cleared by confirmation |
| survival | Fixed:GreedyDOptimal@0.2 | SurvivalWeibullRegr | wald | ~. | 200 | power80 | coverage | 0.95 | rate_check | 0.00836 | 0.932 over 5000 | fail (confirmed) |
| survival | Fixed:Greedy@0.2 | SurvivalCoxPHRegr | wald | ~. | 200 | power80 | coverage | 0.95 | rate_check | 0.00836 | 0.936 over 5000 | cleared by confirmation |
| survival | Fixed:Greedy@0.2 | SurvivalWeibullRegr | wald | ~. | 200 | power80 | coverage | 0.95 | rate_check | 0.00836 | 0.932 over 5000 | fail (confirmed) |
| count | Fixed:Optimal@0.2 | CountZeroInflatedNegBin | gradient | ~. | 50 | power50 | coverage |  0.9 | unknown | 0.00848 | 0.869 over 4934 | fail (confirmed) |
| incidence | SeqOneByOne:KK14 | IncidKKCondLogitOneLik | gradient | ~. | 50 | null | size |  0.1 | cap | 0.00903 | 0.136 over 4997 | fail (confirmed) |
| survival | SeqOneByOne:SPBR@0.2 | SurvivalRestrictedMeanDiff | (estimator) | ~. | 1000 | null | bias |    0 | rate_check | 0.00992 | 0.155 over 5000 | fail (confirmed) |
| survival | SeqOneByOne:SPBR@0.2 | SurvivalRestrictedMeanDiff | (estimator) | ~1 | 1000 | null | bias |    0 | rate_check | 0.00992 | 0.155 over 5000 | fail (confirmed) |
| survival | Fixed:iBCRD@0.2 | SurvivalRestrictedMeanDiff | (estimator) | ~. | 1000 | null | bias |    0 | rate_check | 0.0102 | 0.143 over 5000 | fail (confirmed) |
| survival | Fixed:iBCRD@0.2 | SurvivalRestrictedMeanDiff | (estimator) | ~1 | 1000 | null | bias |    0 | rate_check | 0.0102 | 0.143 over 5000 | fail (confirmed) |
| count | Fixed:Greedy | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | power20 | coverage |  0.9 | unknown | 0.011 | 0.864 over 4921 | fail (confirmed) |
| count | Fixed:GreedyDOptimal | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | power20 | coverage |  0.9 | unknown | 0.011 | 0.864 over 4921 | fail (confirmed) |
| count | Fixed:Blocking | CountHurdleNegBin | gradient | ~. | 200 | null | size | 0.0625 | rate | 0.011 | 0.0963 over 2544 | fail (confirmed) |
| incidence | Fixed:Blocking@0.2 | IncidLogRegr | wald | ~1 | 50 | power80 | coverage |  0.9 | cap | 0.0124 | 0.854 over 5000 | fail (confirmed) |
| incidence | SeqOneByOne:Bernoulli@0.2 | IncidProbitRegr | wald | ~. | 50 | power80 | coverage |  0.9 | cap | 0.0124 | 0.828 over 4998 | fail (confirmed) |
| incidence | SeqOneByOne:RandomBlockSize@0.2 | IncidProbitRegr | wald | ~. | 50 | power80 | coverage |  0.9 | cap | 0.0124 | 0.853 over 4996 | fail (confirmed) |
| count | Fixed:OptimalBlocks | CountHurdleNegBin | gradient | ~. | 200 | null | size | 0.0625 | rate | 0.0151 | 0.098 over 2509 | fail (confirmed) |
| count | SeqOneByOne:SPBR | CountHurdleNegBin | gradient | ~. | 200 | null | size | 0.0625 | rate | 0.0154 | 0.102 over 2512 | fail (confirmed) |
| count | Fixed:Rerandomization@0.2 | CountZeroInflatedNegBin | wald | ~. | 50 | power20 | coverage |  0.9 | unknown | 0.0154 | 0.849 over 4915 | fail (confirmed) |
| count | Fixed:GreedyDOptimal@0.2 | CountHurdleNegBin | gradient | ~. | 1000 | null | size | 0.05 | rate_check | 0.0172 | 0.0775 over 2568 | fail (confirmed) |
| count | Fixed:Blocking@0.2 | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | power50 | coverage |  0.9 | unknown | 0.0178 | 0.858 over 4941 | fail (confirmed) |
| incidence | Fixed:Blocking@0.2 | IncidProbitRegr | wald | ~1 | 50 | power80 | coverage |  0.9 | cap | 0.0197 | 0.857 over 5000 | fail (confirmed) |
| incidence | SeqOneByOne:RandomBlockSize@0.2 | IncidLogRegr | wald | ~1 | 50 | power80 | coverage |  0.9 | cap | 0.0197 | 0.848 over 5000 | fail (confirmed) |
| survival | SeqOneByOne:iBCRD@0.2 | SurvivalRestrictedMeanDiff | (estimator) | ~. | 1000 | null | bias |    0 | rate_check | 0.0197 | 0.138 over 5000 | fail (confirmed) |
| survival | SeqOneByOne:iBCRD@0.2 | SurvivalRestrictedMeanDiff | (estimator) | ~1 | 1000 | null | bias |    0 | rate_check | 0.0197 | 0.138 over 5000 | fail (confirmed) |
| count | SeqOneByOne:KK14 | CountZeroInflatedNegBin | gradient | ~. | 50 | null | coverage |  0.9 | unknown | 0.0198 | 0.852 over 4899 | fail (confirmed) |
| count | SeqOneByOne:Urn | CountZeroInflatedNegBin | score | ~. | 50 | power50 | coverage |  0.9 | unknown | 0.0203 | 0.852 over 4926 | fail (confirmed) |
| survival | SeqOneByOne:Bernoulli@0.2 | SurvivalRestrictedMeanDiff | (estimator) | ~. | 1000 | null | bias |    0 | rate_check | 0.0207 | 0.137 over 5000 | fail (confirmed) |
| survival | SeqOneByOne:Bernoulli@0.2 | SurvivalRestrictedMeanDiff | (estimator) | ~1 | 1000 | null | bias |    0 | rate_check | 0.0207 | 0.137 over 5000 | fail (confirmed) |
| count | SeqOneByOne:iBCRD | CountHurdleNegBin | gradient | ~. | 200 | null | size | 0.0625 | rate | 0.0221 | 0.0961 over 2517 | fail (confirmed) |
| count | Fixed:Rerandomization | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | null | coverage |  0.9 | unknown | 0.0225 | 0.845 over 4899 | fail (confirmed) |
| count | Fixed:OptimalBlocks@0.2 | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | null | size |  0.1 | unknown | 0.0235 | 0.135 over 4909 | fail (confirmed) |
| count | Fixed:Bernoulli@0.2 | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | null | coverage |  0.9 | unknown | 0.0235 | 0.853 over 4904 | fail (confirmed) |
| count | Fixed:Optimal@0.2 | CountZeroInflatedPoisson | gradient | ~1 | 200 | null | size |  0.1 | unknown | 0.0239 | 0.11 over 5000 | cleared by confirmation |
| count | Fixed:Optimal@0.2 | CountZeroInflatedPoisson | gradient | ~1 | 200 | null | coverage |  0.9 | unknown | 0.0239 | 0.89 over 5000 | cleared by confirmation |
| ordinal | Fixed:BinaryMatch | OrdinalCauchitRegr | gradient | ~. | 50 | null | coverage |  0.9 | cap | 0.0239 | 0.892 over 4998 | cleared by confirmation |
| survival | Fixed:GreedyDOptimal@0.2 | SurvivalCoxPHRegr | lik_ratio | ~. | 200 | power80 | coverage | 0.95 | rate_check | 0.0239 | 0.942 over 5000 | cleared by confirmation |
| survival | Fixed:Greedy@0.2 | SurvivalCoxPHRegr | lik_ratio | ~. | 200 | power80 | coverage | 0.95 | rate_check | 0.0239 | 0.942 over 5000 | cleared by confirmation |
| count | SeqOneByOne:KK21stepwise | CountHurdleNegBin | gradient | ~. | 200 | null | size | 0.0625 | rate | 0.0242 | 0.0841 over 2521 | cleared by confirmation |
| count | Fixed:OptimalBlocks@0.2 | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | power20 | coverage |  0.9 | unknown | 0.025 | 0.864 over 4910 | fail (confirmed) |
| count | SeqOneByOne:SPBR | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | null | coverage |  0.9 | unknown | 0.0266 | 0.845 over 4915 | fail (confirmed) |
| count | Fixed:Bernoulli@0.2 | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | power80 | coverage |  0.9 | unknown | 0.0266 | 0.858 over 4917 | fail (confirmed) |
| survival | Fixed:Bernoulli | SurvivalWeibullRegr | gradient | ~1 | 1000 | null | size | 0.05 | rate_check | 0.0283 | 0.0662 over 5000 | cleared by confirmation |
| survival | Fixed:Bernoulli | SurvivalWeibullRegr | gradient | ~1 | 1000 | null | coverage | 0.95 | rate_check | 0.0283 | 0.934 over 5000 | cleared by confirmation |
| incidence | Fixed:Rerandomization@0.2 | IncidLogRegr | wald | ~. | 50 | power80 | coverage |  0.9 | cap | 0.0283 | 0.854 over 5000 | fail (confirmed) |
| count | Fixed:Greedy@0.2 | CountZeroInflatedNegBin | gradient | ~. | 50 | power80 | coverage |  0.9 | unknown | 0.0311 | 0.873 over 4928 | fail (confirmed) |
| count | Fixed:GreedyDOptimal@0.2 | CountZeroInflatedNegBin | gradient | ~. | 50 | power80 | coverage |  0.9 | unknown | 0.0311 | 0.873 over 4928 | fail (confirmed) |
| count | SeqOneByOne:RandomBlockSize | CountZeroInflatedPoisson | gradient | ~. | 50 | null | coverage |  0.9 | unknown | 0.0325 | 0.878 over 4995 | cleared by confirmation |
| count | Fixed:OptimalBlocks@0.2 | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | power50 | coverage |  0.9 | unknown | 0.0351 | 0.868 over 4925 | fail (confirmed) |
| count | Fixed:MatchingGreedyPairSwitching | CountHurdleNegBin | gradient | ~. | 1000 | null | size | 0.05 | rate_check | 0.0398 | 0.0714 over 2563 | cleared by confirmation |
| count | SeqOneByOne:KK14 | CountHurdleNegBin | gradient | ~. | 200 | null | size | 0.0625 | rate | 0.04 | 0.0903 over 2525 | fail (confirmed) |
| survival | Fixed:GreedyDOptimal@0.2 | SurvivalRestrictedMeanDiff | rand | ~. | 200 | null | size | 0.05 | finite | 0.04 | 0.0588 over 5000 | cleared by confirmation |
| survival | Fixed:GreedyDOptimal@0.2 | SurvivalRestrictedMeanDiff | rand | ~1 | 200 | null | size | 0.05 | finite | 0.04 | 0.0588 over 5000 | cleared by confirmation |
| survival | Fixed:Greedy@0.2 | SurvivalRestrictedMeanDiff | rand | ~. | 200 | null | size | 0.05 | finite | 0.04 | 0.0592 over 5000 | cleared by confirmation |
| survival | Fixed:Greedy@0.2 | SurvivalRestrictedMeanDiff | rand | ~1 | 200 | null | size | 0.05 | finite | 0.04 | 0.0592 over 5000 | cleared by confirmation |
| survival | Fixed:iBCRD@0.2 | SurvivalRestrictedMeanDiff | rand | ~. | 50 | null | size | 0.05 | finite | 0.04 | 0.0686 over 5000 | fail (confirmed) |
| survival | Fixed:iBCRD@0.2 | SurvivalRestrictedMeanDiff | rand | ~1 | 50 | null | size | 0.05 | finite | 0.04 | 0.0686 over 5000 | fail (confirmed) |
| ordinal | Fixed:OptimalBlocks | OrdinalCauchitRegr | gradient | ~. | 200 | power20 | coverage | 0.95 | rate_check | 0.04 | 0.935 over 5000 | cleared by confirmation |
| survival | Fixed:GreedyDOptimal@0.2 | SurvivalStratCoxPHRegr | wald | ~. | 200 | power20 | coverage | 0.95 | rate_check | 0.04 | 0.931 over 5000 | fail (confirmed) |
| survival | Fixed:Greedy@0.2 | SurvivalStratCoxPHRegr | wald | ~. | 200 | power20 | coverage | 0.95 | rate_check | 0.04 | 0.93 over 5000 | fail (confirmed) |
| survival | Fixed:GreedyDOptimal@0.2 | SurvivalCoxPHRegr | wald | ~. | 200 | power50 | coverage | 0.95 | rate_check | 0.04 | 0.936 over 5000 | cleared by confirmation |
| survival | Fixed:GreedyDOptimal@0.2 | SurvivalWeibullRegr | wald | ~. | 200 | power50 | coverage | 0.95 | rate_check | 0.04 | 0.936 over 5000 | cleared by confirmation |
| survival | Fixed:Greedy@0.2 | SurvivalCoxPHRegr | wald | ~. | 200 | power50 | coverage | 0.95 | rate_check | 0.04 | 0.936 over 5000 | cleared by confirmation |
| survival | Fixed:Greedy@0.2 | SurvivalWeibullRegr | wald | ~. | 200 | power50 | coverage | 0.95 | rate_check | 0.04 | 0.936 over 5000 | cleared by confirmation |
| incidence | Fixed:Bernoulli@0.2 | IncidLogRegr | wald | ~1 | 50 | power80 | coverage |  0.9 | cap | 0.04 | 0.83 over 5000 | fail (confirmed) |
| incidence | SeqOneByOne:RandomBlockSize@0.2 | IncidProbitRegr | wald | ~1 | 50 | power80 | coverage |  0.9 | cap | 0.04 | 0.851 over 5000 | fail (confirmed) |
| count | SeqOneByOne:iBCRD | CountZeroInflatedNegBin | score | ~1 | 50 | null | size |  0.1 | unknown | 0.0411 | 0.133 over 5000 | fail (confirmed) |

[← Campaign 2026-12-16-07f89a8a summary](README.md)
