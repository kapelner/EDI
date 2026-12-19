[← Campaign 2026-11-15-e36c7710 summary](README.md)

# Screen flags and confirmation verdicts

3874 test(s) flagged at the screen (Benjamini-Hochberg q < 0.05): 395 cleared by confirmation, 3479 fail (confirmed).

By the rule that set the level: cap 836, finite 178, rate 369, rate_check 963, unknown 1528.

The 300 most significant (all rows: [`summary/confirmation_summary.csv`](summary/confirmation_summary.csv)).

| response | design | class | procedure | formula | n | effect | metric | level | rule | q | confirmation | status |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| ordinal | Fixed:OptimalBlocks | AllSimpleWilcox | wald | ~. | 200 | power80 | coverage | 0.95 | rate_check | 1.5e-297 | 0.371 over 5000 | fail (confirmed) |
| ordinal | Fixed:OptimalBlocks | AllSimpleWilcox | wald | ~1 | 200 | power80 | coverage | 0.95 | rate_check | 1.5e-297 | 0.371 over 5000 | fail (confirmed) |
| ordinal | SeqOneByOne:KK21 | AllSimpleWilcox | wald | ~. | 200 | power80 | coverage | 0.95 | rate_check | 7.13e-287 | 0.383 over 5000 | fail (confirmed) |
| ordinal | SeqOneByOne:KK21 | AllSimpleWilcox | wald | ~1 | 200 | power80 | coverage | 0.95 | rate_check | 7.13e-287 | 0.383 over 5000 | fail (confirmed) |
| ordinal | SeqOneByOne:SPBR | AllSimpleWilcox | wald | ~. | 200 | power80 | coverage | 0.95 | rate_check | 1.27e-285 | 0.378 over 5000 | fail (confirmed) |
| ordinal | SeqOneByOne:SPBR | AllSimpleWilcox | wald | ~1 | 200 | power80 | coverage | 0.95 | rate_check | 1.27e-285 | 0.378 over 5000 | fail (confirmed) |
| ordinal | Fixed:Bernoulli | AllSimpleWilcox | wald | ~. | 200 | power80 | coverage | 0.95 | rate_check | 1.27e-285 | 0.384 over 5000 | fail (confirmed) |
| ordinal | Fixed:Bernoulli | AllSimpleWilcox | wald | ~1 | 200 | power80 | coverage | 0.95 | rate_check | 1.27e-285 | 0.384 over 5000 | fail (confirmed) |
| ordinal | Fixed:MatchingGreedyPairSwitching | AllSimpleWilcox | wald | ~. | 200 | power80 | coverage | 0.95 | rate_check | 3.61e-284 | 0.363 over 5000 | fail (confirmed) |
| ordinal | Fixed:MatchingGreedyPairSwitching | AllSimpleWilcox | wald | ~1 | 200 | power80 | coverage | 0.95 | rate_check | 3.61e-284 | 0.363 over 5000 | fail (confirmed) |
| ordinal | Fixed:iBCRD | AllSimpleWilcox | wald | ~. | 200 | power80 | coverage | 0.95 | rate_check | 3.71e-278 | 0.374 over 5000 | fail (confirmed) |
| ordinal | Fixed:iBCRD | AllSimpleWilcox | wald | ~1 | 200 | power80 | coverage | 0.95 | rate_check | 3.71e-278 | 0.374 over 5000 | fail (confirmed) |
| ordinal | SeqOneByOne:RandomBlockSize | AllSimpleWilcox | wald | ~. | 200 | power80 | coverage | 0.95 | rate_check | 3.71e-278 | 0.38 over 5000 | fail (confirmed) |
| ordinal | SeqOneByOne:RandomBlockSize | AllSimpleWilcox | wald | ~1 | 200 | power80 | coverage | 0.95 | rate_check | 3.71e-278 | 0.38 over 5000 | fail (confirmed) |
| ordinal | Fixed:BinaryMatch | AllSimpleWilcox | wald | ~. | 200 | power80 | coverage | 0.95 | rate_check | 3.7e-275 | 0.371 over 5000 | fail (confirmed) |
| ordinal | Fixed:BinaryMatch | AllSimpleWilcox | wald | ~1 | 200 | power80 | coverage | 0.95 | rate_check | 3.7e-275 | 0.371 over 5000 | fail (confirmed) |
| ordinal | SeqOneByOne:KK14 | AllSimpleWilcox | wald | ~. | 200 | power80 | coverage | 0.95 | rate_check | 1.06e-270 | 0.368 over 5000 | fail (confirmed) |
| ordinal | SeqOneByOne:KK14 | AllSimpleWilcox | wald | ~1 | 200 | power80 | coverage | 0.95 | rate_check | 1.06e-270 | 0.368 over 5000 | fail (confirmed) |
| ordinal | SeqOneByOne:KK21stepwise | AllSimpleWilcox | wald | ~. | 200 | power80 | coverage | 0.95 | rate_check | 1.06e-270 | 0.372 over 5000 | fail (confirmed) |
| ordinal | SeqOneByOne:KK21stepwise | AllSimpleWilcox | wald | ~1 | 200 | power80 | coverage | 0.95 | rate_check | 1.06e-270 | 0.372 over 5000 | fail (confirmed) |
| ordinal | SeqOneByOne:Efron | AllSimpleWilcox | wald | ~. | 200 | power80 | coverage | 0.95 | rate_check | 3.14e-269 | 0.378 over 5000 | fail (confirmed) |
| ordinal | SeqOneByOne:Efron | AllSimpleWilcox | wald | ~1 | 200 | power80 | coverage | 0.95 | rate_check | 3.14e-269 | 0.378 over 5000 | fail (confirmed) |
| ordinal | Fixed:Optimal | AllSimpleWilcox | wald | ~. | 200 | power80 | coverage | 0.95 | rate_check | 9.27e-268 | 0.365 over 5000 | fail (confirmed) |
| ordinal | Fixed:Optimal | AllSimpleWilcox | wald | ~1 | 200 | power80 | coverage | 0.95 | rate_check | 9.27e-268 | 0.365 over 5000 | fail (confirmed) |
| ordinal | SeqOneByOne:Bernoulli | AllSimpleWilcox | wald | ~. | 200 | power80 | coverage | 0.95 | rate_check | 2.42e-260 | 0.383 over 5000 | fail (confirmed) |
| ordinal | SeqOneByOne:Bernoulli | AllSimpleWilcox | wald | ~1 | 200 | power80 | coverage | 0.95 | rate_check | 2.42e-260 | 0.383 over 5000 | fail (confirmed) |
| ordinal | Fixed:Blocking | AllSimpleWilcox | wald | ~. | 200 | power80 | coverage | 0.95 | rate_check | 2.42e-260 | 0.367 over 5000 | fail (confirmed) |
| ordinal | Fixed:Blocking | AllSimpleWilcox | wald | ~1 | 200 | power80 | coverage | 0.95 | rate_check | 2.42e-260 | 0.367 over 5000 | fail (confirmed) |
| ordinal | SeqOneByOne:PocockSimon | AllSimpleWilcox | wald | ~. | 200 | power80 | coverage | 0.95 | rate_check | 2.09e-257 | 0.374 over 5000 | fail (confirmed) |
| ordinal | SeqOneByOne:PocockSimon | AllSimpleWilcox | wald | ~1 | 200 | power80 | coverage | 0.95 | rate_check | 2.09e-257 | 0.374 over 5000 | fail (confirmed) |
| ordinal | SeqOneByOne:iBCRD | AllSimpleWilcox | wald | ~. | 200 | power80 | coverage | 0.95 | rate_check | 1.76e-254 | 0.392 over 5000 | fail (confirmed) |
| ordinal | SeqOneByOne:iBCRD | AllSimpleWilcox | wald | ~1 | 200 | power80 | coverage | 0.95 | rate_check | 1.76e-254 | 0.392 over 5000 | fail (confirmed) |
| ordinal | SeqOneByOne:Atkinson | AllSimpleWilcox | wald | ~. | 200 | power80 | coverage | 0.95 | rate_check | 3.25e-247 | 0.359 over 5000 | fail (confirmed) |
| ordinal | SeqOneByOne:Atkinson | AllSimpleWilcox | wald | ~1 | 200 | power80 | coverage | 0.95 | rate_check | 3.25e-247 | 0.359 over 5000 | fail (confirmed) |
| ordinal | SeqOneByOne:Urn | AllSimpleWilcox | wald | ~. | 200 | power80 | coverage | 0.95 | rate_check | 3.25e-247 | 0.393 over 5000 | fail (confirmed) |
| ordinal | SeqOneByOne:Urn | AllSimpleWilcox | wald | ~1 | 200 | power80 | coverage | 0.95 | rate_check | 3.25e-247 | 0.393 over 5000 | fail (confirmed) |
| ordinal | Fixed:Greedy | AllSimpleWilcox | wald | ~. | 200 | power80 | coverage | 0.95 | rate_check | 8.31e-246 | 0.368 over 5000 | fail (confirmed) |
| ordinal | Fixed:Greedy | AllSimpleWilcox | wald | ~1 | 200 | power80 | coverage | 0.95 | rate_check | 8.31e-246 | 0.368 over 5000 | fail (confirmed) |
| ordinal | Fixed:GreedyDOptimal | AllSimpleWilcox | wald | ~. | 200 | power80 | coverage | 0.95 | rate_check | 8.31e-246 | 0.368 over 5000 | fail (confirmed) |
| ordinal | Fixed:GreedyDOptimal | AllSimpleWilcox | wald | ~1 | 200 | power80 | coverage | 0.95 | rate_check | 8.31e-246 | 0.368 over 5000 | fail (confirmed) |
| ordinal | Fixed:Rerandomization | AllSimpleWilcox | wald | ~. | 200 | power80 | coverage | 0.95 | rate_check | 2.46e-234 | 0.381 over 5000 | fail (confirmed) |
| ordinal | Fixed:Rerandomization | AllSimpleWilcox | wald | ~1 | 200 | power80 | coverage | 0.95 | rate_check | 2.46e-234 | 0.381 over 5000 | fail (confirmed) |
| incidence | SeqOneByOne:Urn | IncidLogRegr | score | ~1 | 50 | power80 | coverage |  0.9 | cap | 2.08e-212 | 0.91 over 4976 | cleared by confirmation |
| incidence | SeqOneByOne:Urn | IncidNewcombeRiskDiff | wald | ~. | 50 | power80 | coverage |  0.9 | cap | 1.4e-208 | 0.949 over 5000 | cleared by confirmation |
| incidence | SeqOneByOne:Urn | IncidNewcombeRiskDiff | wald | ~1 | 50 | power80 | coverage |  0.9 | cap | 1.4e-208 | 0.949 over 5000 | cleared by confirmation |
| incidence | SeqOneByOne:Urn | IncidGCompRiskDiff | wald | ~. | 50 | power80 | coverage |  0.9 | cap | 4.73e-206 | 0.847 over 5000 | fail (confirmed) |
| incidence | SeqOneByOne:Urn | IncidGCompRiskRatio | wald | ~. | 50 | power80 | coverage |  0.9 | cap | 4.73e-206 | 0.865 over 5000 | fail (confirmed) |
| incidence | SeqOneByOne:Urn | IncidProbitRegr | score | ~1 | 50 | power80 | coverage |  0.9 | cap | 8.56e-205 | 0.955 over 4975 | cleared by confirmation |
| incidence | SeqOneByOne:Urn | IncidLogBinomial | score | ~. | 50 | power80 | coverage |  0.9 | unknown | 2.04e-202 | 0.875 over 4925 | fail (confirmed) |
| incidence | SeqOneByOne:Urn | IncidRiskDiff | wald | ~. | 50 | power80 | coverage |  0.9 | cap | 2.74e-202 | 0.922 over 5000 | cleared by confirmation |
| incidence | SeqOneByOne:Urn | IncidLogRegr | wald | ~1 | 50 | power80 | coverage |  0.9 | cap | 8.63e-200 | 0.923 over 5000 | cleared by confirmation |
| incidence | SeqOneByOne:Urn | IncidProbitRegr | wald | ~1 | 50 | power80 | coverage |  0.9 | cap | 1.34e-193 | 0.959 over 5000 | cleared by confirmation |
| incidence | SeqOneByOne:Urn | IncidProbitRegr | gradient | ~1 | 50 | power80 | coverage |  0.9 | cap | 3.67e-191 | 0.951 over 4975 | cleared by confirmation |
| incidence | SeqOneByOne:Urn | IncidProbitRegr | lik_ratio | ~1 | 50 | power80 | coverage |  0.9 | cap | 3.67e-191 | 0.956 over 4975 | cleared by confirmation |
| incidence | SeqOneByOne:Urn | IncidLogBinomial | score | ~1 | 50 | power80 | coverage |  0.9 | unknown | 5.88e-190 | 0.88 over 4978 | cleared by confirmation |
| incidence | SeqOneByOne:Urn | IncidLogRegr | lik_ratio | ~1 | 50 | power80 | coverage |  0.9 | cap | 5.88e-190 | 0.912 over 4976 | cleared by confirmation |
| incidence | SeqOneByOne:Urn | IncidCMH | wald | ~. | 200 | power80 | coverage | 0.95 | rate_check | 1.9e-189 | 0.488 over 5000 | fail (confirmed) |
| incidence | SeqOneByOne:Urn | IncidMiettinenNurminenRiskDiff | wald | ~. | 50 | power80 | coverage |  0.9 | cap | 9.2e-189 | 0.911 over 5000 | cleared by confirmation |
| incidence | SeqOneByOne:Urn | IncidMiettinenNurminenRiskDiff | wald | ~1 | 50 | power80 | coverage |  0.9 | cap | 9.2e-189 | 0.911 over 5000 | cleared by confirmation |
| incidence | SeqOneByOne:Urn | IncidProbitRegr | score | ~. | 50 | power80 | coverage |  0.9 | cap | 6.13e-184 | 0.941 over 4966 | cleared by confirmation |
| incidence | SeqOneByOne:Urn | IncidLogRegr | score | ~. | 50 | power80 | coverage |  0.9 | cap | 3.84e-183 |  0.9 over 4909 | cleared by confirmation |
| incidence | SeqOneByOne:Urn | IncidLogRegr | gradient | ~1 | 50 | power80 | coverage |  0.9 | cap | 1.46e-181 | 0.905 over 4976 | cleared by confirmation |
| incidence | SeqOneByOne:Urn | IncidGCompRiskRatio | wald | ~1 | 50 | power80 | coverage |  0.9 | cap | 3.33e-179 | 0.894 over 5000 | cleared by confirmation |
| incidence | SeqOneByOne:Urn | IncidLogBinomial | wald | ~1 | 50 | power80 | coverage |  0.9 | unknown | 3.33e-179 | 0.895 over 4978 | cleared by confirmation |
| incidence | SeqOneByOne:Urn | IncidModifiedPoisson | wald | ~. | 50 | power80 | coverage |  0.9 | cap | 3.33e-179 | 0.94 over 5000 | cleared by confirmation |
| incidence | SeqOneByOne:Urn | IncidGCompRiskDiff | wald | ~1 | 50 | power80 | coverage |  0.9 | cap | 7.14e-177 | 0.883 over 5000 | cleared by confirmation |
| incidence | SeqOneByOne:Urn | IncidProbitRegr | wald | ~. | 50 | power80 | coverage |  0.9 | cap | 7.14e-177 | 0.944 over 5000 | cleared by confirmation |
| incidence | SeqOneByOne:Urn | IncidRiskDiff | wald | ~1 | 50 | power80 | coverage |  0.9 | cap | 7.14e-177 | 0.939 over 5000 | cleared by confirmation |
| incidence | SeqOneByOne:Urn | IncidWald | wald | ~. | 50 | power80 | coverage |  0.9 | cap | 7.14e-177 | 0.939 over 5000 | cleared by confirmation |
| incidence | SeqOneByOne:Urn | IncidWald | wald | ~1 | 50 | power80 | coverage |  0.9 | cap | 7.14e-177 | 0.939 over 5000 | cleared by confirmation |
| incidence | SeqOneByOne:Urn | IncidLogRegr | wald | ~. | 50 | power80 | coverage |  0.9 | cap | 1.57e-174 | 0.919 over 5000 | cleared by confirmation |
| incidence | SeqOneByOne:Urn | IncidProbitRegr | lik_ratio | ~. | 50 | power80 | coverage |  0.9 | cap | 6.94e-170 | 0.921 over 4965 | cleared by confirmation |
| ordinal | Fixed:Rerandomization@0.2 | AllSimpleWilcox | wald | ~. | 200 | power80 | coverage | 0.95 | rate_check | 4.26e-169 | 0.554 over 5000 | fail (confirmed) |
| ordinal | Fixed:Rerandomization@0.2 | AllSimpleWilcox | wald | ~1 | 200 | power80 | coverage | 0.95 | rate_check | 4.26e-169 | 0.554 over 5000 | fail (confirmed) |
| incidence | SeqOneByOne:Urn | IncidLogBinomial | lik_ratio | ~. | 50 | power80 | coverage |  0.9 | unknown | 9.5e-169 | 0.888 over 4978 | cleared by confirmation |
| ordinal | SeqOneByOne:iBCRD@0.2 | AllSimpleWilcox | wald | ~. | 200 | power80 | coverage | 0.95 | rate_check | 1.28e-166 | 0.559 over 5000 | fail (confirmed) |
| ordinal | SeqOneByOne:iBCRD@0.2 | AllSimpleWilcox | wald | ~1 | 200 | power80 | coverage | 0.95 | rate_check | 1.28e-166 | 0.559 over 5000 | fail (confirmed) |
| incidence | SeqOneByOne:Urn | IncidProbitRegr | gradient | ~. | 50 | power80 | coverage |  0.9 | cap | 1.81e-166 | 0.931 over 4965 | cleared by confirmation |
| ordinal | SeqOneByOne:Bernoulli@0.2 | AllSimpleWilcox | wald | ~. | 200 | power80 | coverage | 0.95 | rate_check | 3.74e-164 | 0.561 over 5000 | fail (confirmed) |
| ordinal | SeqOneByOne:Bernoulli@0.2 | AllSimpleWilcox | wald | ~1 | 200 | power80 | coverage | 0.95 | rate_check | 3.74e-164 | 0.561 over 5000 | fail (confirmed) |
| ordinal | Fixed:Optimal@0.2 | AllSimpleWilcox | wald | ~. | 200 | power80 | coverage | 0.95 | rate_check | 3.04e-159 | 0.553 over 5000 | fail (confirmed) |
| ordinal | Fixed:Optimal@0.2 | AllSimpleWilcox | wald | ~1 | 200 | power80 | coverage | 0.95 | rate_check | 3.04e-159 | 0.553 over 5000 | fail (confirmed) |
| incidence | SeqOneByOne:Urn | IncidLogRegr | lik_ratio | ~. | 50 | power80 | coverage |  0.9 | cap | 8.49e-158 | 0.888 over 4905 | cleared by confirmation |
| ordinal | SeqOneByOne:SPBR@0.2 | AllSimpleWilcox | wald | ~. | 200 | power80 | coverage | 0.95 | rate_check | 8.08e-157 | 0.553 over 5000 | fail (confirmed) |
| ordinal | SeqOneByOne:SPBR@0.2 | AllSimpleWilcox | wald | ~1 | 200 | power80 | coverage | 0.95 | rate_check | 8.08e-157 | 0.553 over 5000 | fail (confirmed) |
| ordinal | SeqOneByOne:RandomBlockSize | AllSimpleWilcox | wald | ~. | 50 | power80 | coverage |  0.9 | cap | 3.83e-154 | 0.459 over 5000 | fail (confirmed) |
| ordinal | SeqOneByOne:RandomBlockSize | AllSimpleWilcox | wald | ~1 | 50 | power80 | coverage |  0.9 | cap | 3.83e-154 | 0.459 over 5000 | fail (confirmed) |
| incidence | SeqOneByOne:Urn | IncidLogBinomial | lik_ratio | ~1 | 50 | power80 | coverage |  0.9 | unknown | 1.15e-148 | 0.894 over 4978 | cleared by confirmation |
| incidence | SeqOneByOne:Urn | IncidLogRegr | gradient | ~. | 50 | power80 | coverage |  0.9 | cap | 6.54e-148 | 0.886 over 4908 | cleared by confirmation |
| ordinal | Fixed:OptimalBlocks | AllSimpleWilcox | wald | ~. | 50 | power80 | coverage |  0.9 | cap | 1.96e-145 | 0.436 over 5000 | fail (confirmed) |
| ordinal | Fixed:OptimalBlocks | AllSimpleWilcox | wald | ~1 | 50 | power80 | coverage |  0.9 | cap | 1.96e-145 | 0.436 over 5000 | fail (confirmed) |
| ordinal | Fixed:BinaryMatch | AllSimpleWilcox | wald | ~. | 50 | power80 | coverage |  0.9 | cap | 2.27e-144 | 0.439 over 5000 | fail (confirmed) |
| ordinal | Fixed:BinaryMatch | AllSimpleWilcox | wald | ~1 | 50 | power80 | coverage |  0.9 | cap | 2.27e-144 | 0.439 over 5000 | fail (confirmed) |
| ordinal | Fixed:GreedyDOptimal@0.2 | AllSimpleWilcox | wald | ~. | 200 | power80 | coverage | 0.95 | rate_check | 1.05e-143 | 0.573 over 5000 | fail (confirmed) |
| ordinal | Fixed:GreedyDOptimal@0.2 | AllSimpleWilcox | wald | ~1 | 200 | power80 | coverage | 0.95 | rate_check | 1.05e-143 | 0.573 over 5000 | fail (confirmed) |
| ordinal | Fixed:Greedy@0.2 | AllSimpleWilcox | wald | ~. | 200 | power80 | coverage | 0.95 | rate_check | 1.05e-143 | 0.573 over 5000 | fail (confirmed) |
| ordinal | Fixed:Greedy@0.2 | AllSimpleWilcox | wald | ~1 | 200 | power80 | coverage | 0.95 | rate_check | 1.05e-143 | 0.573 over 5000 | fail (confirmed) |
| ordinal | SeqOneByOne:Urn | AllSimpleWilcox | wald | ~. | 50 | power80 | coverage |  0.9 | cap | 2.94e-142 | 0.47 over 5000 | fail (confirmed) |
| ordinal | SeqOneByOne:Urn | AllSimpleWilcox | wald | ~1 | 50 | power80 | coverage |  0.9 | cap | 2.94e-142 | 0.47 over 5000 | fail (confirmed) |
| ordinal | Fixed:Blocking@0.2 | AllSimpleWilcox | wald | ~. | 200 | power80 | coverage | 0.95 | rate_check | 3.32e-140 | 0.573 over 5000 | fail (confirmed) |
| ordinal | Fixed:Blocking@0.2 | AllSimpleWilcox | wald | ~1 | 200 | power80 | coverage | 0.95 | rate_check | 3.32e-140 | 0.573 over 5000 | fail (confirmed) |
| ordinal | SeqOneByOne:iBCRD | AllSimpleWilcox | wald | ~. | 50 | power80 | coverage |  0.9 | cap | 3.78e-140 | 0.463 over 5000 | fail (confirmed) |
| ordinal | SeqOneByOne:iBCRD | AllSimpleWilcox | wald | ~1 | 50 | power80 | coverage |  0.9 | cap | 3.78e-140 | 0.463 over 5000 | fail (confirmed) |
| ordinal | Fixed:MatchingGreedyPairSwitching | AllSimpleWilcox | wald | ~. | 52 | power80 | coverage |  0.9 | cap | 4.15e-139 | 0.433 over 5000 | fail (confirmed) |
| ordinal | Fixed:MatchingGreedyPairSwitching | AllSimpleWilcox | wald | ~1 | 52 | power80 | coverage |  0.9 | cap | 4.15e-139 | 0.433 over 5000 | fail (confirmed) |
| ordinal | SeqOneByOne:PocockSimon | AllSimpleWilcox | wald | ~. | 50 | power80 | coverage |  0.9 | cap | 4.15e-139 | 0.445 over 5000 | fail (confirmed) |
| ordinal | SeqOneByOne:PocockSimon | AllSimpleWilcox | wald | ~1 | 50 | power80 | coverage |  0.9 | cap | 4.15e-139 | 0.445 over 5000 | fail (confirmed) |
| ordinal | Fixed:Blocking | AllSimpleWilcox | wald | ~. | 50 | power80 | coverage |  0.9 | cap | 4.53e-138 | 0.444 over 5000 | fail (confirmed) |
| ordinal | Fixed:Blocking | AllSimpleWilcox | wald | ~1 | 50 | power80 | coverage |  0.9 | cap | 4.53e-138 | 0.444 over 5000 | fail (confirmed) |
| ordinal | SeqOneByOne:Efron | AllSimpleWilcox | wald | ~. | 50 | power80 | coverage |  0.9 | cap | 4.53e-138 | 0.455 over 5000 | fail (confirmed) |
| ordinal | SeqOneByOne:Efron | AllSimpleWilcox | wald | ~1 | 50 | power80 | coverage |  0.9 | cap | 4.53e-138 | 0.455 over 5000 | fail (confirmed) |
| ordinal | SeqOneByOne:RandomBlockSize@0.2 | AllSimpleWilcox | wald | ~. | 200 | power80 | coverage | 0.95 | rate_check | 6.3e-138 | 0.558 over 5000 | fail (confirmed) |
| ordinal | SeqOneByOne:RandomBlockSize@0.2 | AllSimpleWilcox | wald | ~1 | 200 | power80 | coverage | 0.95 | rate_check | 6.3e-138 | 0.558 over 5000 | fail (confirmed) |
| ordinal | SeqOneByOne:Atkinson | AllSimpleWilcox | wald | ~. | 50 | power80 | coverage |  0.9 | cap | 4.91e-137 | 0.448 over 5000 | fail (confirmed) |
| ordinal | SeqOneByOne:Atkinson | AllSimpleWilcox | wald | ~1 | 50 | power80 | coverage |  0.9 | cap | 4.91e-137 | 0.448 over 5000 | fail (confirmed) |
| ordinal | SeqOneByOne:Bernoulli | AllSimpleWilcox | wald | ~. | 50 | power80 | coverage |  0.9 | cap | 5.37e-136 | 0.456 over 5000 | fail (confirmed) |
| ordinal | SeqOneByOne:Bernoulli | AllSimpleWilcox | wald | ~1 | 50 | power80 | coverage |  0.9 | cap | 5.37e-136 | 0.456 over 5000 | fail (confirmed) |
| ordinal | Fixed:Greedy | AllSimpleWilcox | wald | ~. | 50 | power80 | coverage |  0.9 | cap | 5.74e-135 | 0.45 over 5000 | fail (confirmed) |
| ordinal | Fixed:Greedy | AllSimpleWilcox | wald | ~1 | 50 | power80 | coverage |  0.9 | cap | 5.74e-135 | 0.45 over 5000 | fail (confirmed) |
| ordinal | Fixed:GreedyDOptimal | AllSimpleWilcox | wald | ~. | 50 | power80 | coverage |  0.9 | cap | 5.74e-135 | 0.45 over 5000 | fail (confirmed) |
| ordinal | Fixed:GreedyDOptimal | AllSimpleWilcox | wald | ~1 | 50 | power80 | coverage |  0.9 | cap | 5.74e-135 | 0.45 over 5000 | fail (confirmed) |
| ordinal | Fixed:iBCRD | AllSimpleWilcox | wald | ~. | 50 | power80 | coverage |  0.9 | cap | 6.19e-134 | 0.446 over 5000 | fail (confirmed) |
| ordinal | Fixed:iBCRD | AllSimpleWilcox | wald | ~1 | 50 | power80 | coverage |  0.9 | cap | 6.19e-134 | 0.446 over 5000 | fail (confirmed) |
| ordinal | Fixed:iBCRD@0.2 | AllSimpleWilcox | wald | ~. | 200 | power80 | coverage | 0.95 | rate_check | 4.51e-131 | 0.554 over 5000 | fail (confirmed) |
| ordinal | Fixed:iBCRD@0.2 | AllSimpleWilcox | wald | ~1 | 200 | power80 | coverage | 0.95 | rate_check | 4.51e-131 | 0.554 over 5000 | fail (confirmed) |
| ordinal | Fixed:Rerandomization | AllSimpleWilcox | wald | ~. | 50 | power80 | coverage |  0.9 | cap | 7.52e-131 | 0.461 over 5000 | fail (confirmed) |
| ordinal | Fixed:Rerandomization | AllSimpleWilcox | wald | ~1 | 50 | power80 | coverage |  0.9 | cap | 7.52e-131 | 0.461 over 5000 | fail (confirmed) |
| ordinal | Fixed:OptimalBlocks@0.2 | AllSimpleWilcox | wald | ~. | 200 | power80 | coverage | 0.95 | rate_check | 6e-130 | 0.56 over 5000 | fail (confirmed) |
| ordinal | Fixed:OptimalBlocks@0.2 | AllSimpleWilcox | wald | ~1 | 200 | power80 | coverage | 0.95 | rate_check | 6e-130 | 0.56 over 5000 | fail (confirmed) |
| ordinal | SeqOneByOne:KK14 | AllSimpleWilcox | wald | ~. | 50 | power80 | coverage |  0.9 | cap | 7.73e-130 | 0.44 over 5000 | fail (confirmed) |
| ordinal | SeqOneByOne:KK14 | AllSimpleWilcox | wald | ~1 | 50 | power80 | coverage |  0.9 | cap | 7.73e-130 | 0.44 over 5000 | fail (confirmed) |
| ordinal | Fixed:Bernoulli@0.2 | AllSimpleWilcox | wald | ~. | 200 | power80 | coverage | 0.95 | rate_check | 7.9e-129 | 0.557 over 5000 | fail (confirmed) |
| ordinal | Fixed:Bernoulli@0.2 | AllSimpleWilcox | wald | ~1 | 200 | power80 | coverage | 0.95 | rate_check | 7.9e-129 | 0.557 over 5000 | fail (confirmed) |
| ordinal | SeqOneByOne:SPBR | AllSimpleWilcox | wald | ~. | 50 | power80 | coverage |  0.9 | cap | 7.9e-129 | 0.441 over 5000 | fail (confirmed) |
| ordinal | SeqOneByOne:SPBR | AllSimpleWilcox | wald | ~1 | 50 | power80 | coverage |  0.9 | cap | 7.9e-129 | 0.441 over 5000 | fail (confirmed) |
| incidence | SeqOneByOne:Urn | IncidLogBinomial | gradient | ~. | 50 | power80 | coverage |  0.9 | unknown | 8.47e-126 | 0.897 over 4978 | cleared by confirmation |
| ordinal | Fixed:Bernoulli | AllSimpleWilcox | wald | ~. | 50 | power80 | coverage |  0.9 | cap | 8.47e-126 | 0.459 over 5000 | fail (confirmed) |
| ordinal | Fixed:Bernoulli | AllSimpleWilcox | wald | ~1 | 50 | power80 | coverage |  0.9 | cap | 8.47e-126 | 0.459 over 5000 | fail (confirmed) |
| survival | Fixed:iBCRD | SurvivalRestrictedMeanDiff | wald | ~. | 50 | power80 | coverage |  0.9 | cap | 8.47e-126 | 0.502 over 5000 | fail (confirmed) |
| survival | Fixed:iBCRD | SurvivalRestrictedMeanDiff | wald | ~1 | 50 | power80 | coverage |  0.9 | cap | 8.47e-126 | 0.502 over 5000 | fail (confirmed) |
| incidence | SeqOneByOne:Urn | IncidLogBinomial | gradient | ~1 | 50 | power80 | coverage |  0.9 | unknown | 8.46e-125 | 0.894 over 4978 | cleared by confirmation |
| ordinal | SeqOneByOne:KK21stepwise | AllSimpleWilcox | wald | ~. | 50 | power80 | coverage |  0.9 | cap | 8.46e-125 | 0.436 over 5000 | fail (confirmed) |
| ordinal | SeqOneByOne:KK21stepwise | AllSimpleWilcox | wald | ~1 | 50 | power80 | coverage |  0.9 | cap | 8.46e-125 | 0.436 over 5000 | fail (confirmed) |
| ordinal | Fixed:Optimal | AllSimpleWilcox | wald | ~. | 50 | power80 | coverage |  0.9 | cap | 8.32e-124 | 0.45 over 5000 | fail (confirmed) |
| ordinal | Fixed:Optimal | AllSimpleWilcox | wald | ~1 | 50 | power80 | coverage |  0.9 | cap | 8.32e-124 | 0.45 over 5000 | fail (confirmed) |
| ordinal | SeqOneByOne:KK21 | AllSimpleWilcox | wald | ~. | 50 | power80 | coverage |  0.9 | cap | 8.32e-124 | 0.452 over 5000 | fail (confirmed) |
| ordinal | SeqOneByOne:KK21 | AllSimpleWilcox | wald | ~1 | 50 | power80 | coverage |  0.9 | cap | 8.32e-124 | 0.452 over 5000 | fail (confirmed) |
| ordinal | Fixed:Bernoulli | AllSimpleWilcox | wald | ~. | 200 | power50 | coverage | 0.95 | rate_check | 6.18e-120 | 0.647 over 5000 | fail (confirmed) |
| ordinal | Fixed:Bernoulli | AllSimpleWilcox | wald | ~1 | 200 | power50 | coverage | 0.95 | rate_check | 6.18e-120 | 0.647 over 5000 | fail (confirmed) |
| survival | SeqOneByOne:Urn | SurvivalRestrictedMeanDiff | wald | ~. | 50 | power80 | coverage |  0.9 | cap | 7.33e-118 | 0.495 over 5000 | fail (confirmed) |
| survival | SeqOneByOne:Urn | SurvivalRestrictedMeanDiff | wald | ~1 | 50 | power80 | coverage |  0.9 | cap | 7.33e-118 | 0.495 over 5000 | fail (confirmed) |
| survival | SeqOneByOne:iBCRD | SurvivalRestrictedMeanDiff | wald | ~. | 50 | power80 | coverage |  0.9 | cap | 6.92e-117 | 0.492 over 5000 | fail (confirmed) |
| survival | SeqOneByOne:iBCRD | SurvivalRestrictedMeanDiff | wald | ~1 | 50 | power80 | coverage |  0.9 | cap | 6.92e-117 | 0.492 over 5000 | fail (confirmed) |
| survival | Fixed:Blocking | SurvivalRestrictedMeanDiff | wald | ~. | 50 | power80 | coverage |  0.9 | cap | 6.48e-116 | 0.495 over 5000 | fail (confirmed) |
| survival | Fixed:Blocking | SurvivalRestrictedMeanDiff | wald | ~1 | 50 | power80 | coverage |  0.9 | cap | 6.48e-116 | 0.495 over 5000 | fail (confirmed) |
| survival | SeqOneByOne:RandomBlockSize | SurvivalRestrictedMeanDiff | wald | ~. | 50 | power80 | coverage |  0.9 | cap | 5.63e-114 | 0.501 over 5000 | fail (confirmed) |
| survival | SeqOneByOne:RandomBlockSize | SurvivalRestrictedMeanDiff | wald | ~1 | 50 | power80 | coverage |  0.9 | cap | 5.63e-114 | 0.501 over 5000 | fail (confirmed) |
| survival | Fixed:OptimalBlocks | SurvivalRestrictedMeanDiff | wald | ~. | 50 | power80 | coverage |  0.9 | cap | 4.73e-112 | 0.515 over 5000 | fail (confirmed) |
| survival | Fixed:OptimalBlocks | SurvivalRestrictedMeanDiff | wald | ~1 | 50 | power80 | coverage |  0.9 | cap | 4.73e-112 | 0.515 over 5000 | fail (confirmed) |
| incidence | SeqOneByOne:Urn | IncidLogBinomial | score | ~. | 50 | power50 | coverage |  0.9 | unknown | 1.68e-111 | 0.917 over 4924 | cleared by confirmation |
| survival | SeqOneByOne:SPBR | SurvivalRestrictedMeanDiff | wald | ~. | 50 | power80 | coverage |  0.9 | cap | 4.23e-111 | 0.503 over 5000 | fail (confirmed) |
| survival | SeqOneByOne:SPBR | SurvivalRestrictedMeanDiff | wald | ~1 | 50 | power80 | coverage |  0.9 | cap | 4.23e-111 | 0.503 over 5000 | fail (confirmed) |
| survival | Fixed:Optimal | SurvivalRestrictedMeanDiff | wald | ~. | 50 | power80 | coverage |  0.9 | cap | 3.39e-109 | 0.519 over 5000 | fail (confirmed) |
| survival | Fixed:Optimal | SurvivalRestrictedMeanDiff | wald | ~1 | 50 | power80 | coverage |  0.9 | cap | 3.39e-109 | 0.519 over 5000 | fail (confirmed) |
| survival | Fixed:MatchingGreedyPairSwitching | SurvivalRestrictedMeanDiff | wald | ~. | 52 | power80 | coverage |  0.9 | cap | 2.95e-108 | 0.515 over 5000 | fail (confirmed) |
| survival | Fixed:MatchingGreedyPairSwitching | SurvivalRestrictedMeanDiff | wald | ~1 | 52 | power80 | coverage |  0.9 | cap | 2.95e-108 | 0.515 over 5000 | fail (confirmed) |
| survival | SeqOneByOne:Bernoulli | SurvivalRestrictedMeanDiff | wald | ~. | 50 | power80 | coverage |  0.9 | cap | 2.95e-108 | 0.49 over 5000 | fail (confirmed) |
| survival | SeqOneByOne:Bernoulli | SurvivalRestrictedMeanDiff | wald | ~1 | 50 | power80 | coverage |  0.9 | cap | 2.95e-108 | 0.49 over 5000 | fail (confirmed) |
| survival | SeqOneByOne:KK21 | SurvivalRestrictedMeanDiff | wald | ~. | 50 | power80 | coverage |  0.9 | cap | 2.57e-107 |  0.5 over 5000 | fail (confirmed) |
| survival | SeqOneByOne:KK21 | SurvivalRestrictedMeanDiff | wald | ~1 | 50 | power80 | coverage |  0.9 | cap | 2.57e-107 |  0.5 over 5000 | fail (confirmed) |
| survival | SeqOneByOne:Atkinson | SurvivalRestrictedMeanDiff | wald | ~. | 50 | power80 | coverage |  0.9 | cap | 2.23e-106 | 0.516 over 5000 | fail (confirmed) |
| survival | SeqOneByOne:Atkinson | SurvivalRestrictedMeanDiff | wald | ~1 | 50 | power80 | coverage |  0.9 | cap | 2.23e-106 | 0.516 over 5000 | fail (confirmed) |
| ordinal | SeqOneByOne:Bernoulli | AllSimpleWilcox | wald | ~. | 200 | power50 | coverage | 0.95 | rate_check | 6.44e-105 | 0.65 over 5000 | fail (confirmed) |
| ordinal | SeqOneByOne:Bernoulli | AllSimpleWilcox | wald | ~1 | 200 | power50 | coverage | 0.95 | rate_check | 6.44e-105 | 0.65 over 5000 | fail (confirmed) |
| ordinal | SeqOneByOne:RandomBlockSize | AllSimpleWilcox | wald | ~. | 200 | power50 | coverage | 0.95 | rate_check | 6.44e-105 | 0.665 over 5000 | fail (confirmed) |
| ordinal | SeqOneByOne:RandomBlockSize | AllSimpleWilcox | wald | ~1 | 200 | power50 | coverage | 0.95 | rate_check | 6.44e-105 | 0.665 over 5000 | fail (confirmed) |
| incidence | SeqOneByOne:Urn | IncidLogBinomial | wald | ~. | 50 | power80 | coverage |  0.9 | unknown | 4e-104 |  0.9 over 3358 | cleared by confirmation |
| survival | SeqOneByOne:PocockSimon | SurvivalRestrictedMeanDiff | wald | ~. | 50 | power80 | coverage |  0.9 | cap | 1.37e-103 | 0.499 over 5000 | fail (confirmed) |
| survival | SeqOneByOne:PocockSimon | SurvivalRestrictedMeanDiff | wald | ~1 | 50 | power80 | coverage |  0.9 | cap | 1.37e-103 | 0.499 over 5000 | fail (confirmed) |
| survival | SeqOneByOne:KK14 | SurvivalRestrictedMeanDiff | wald | ~. | 50 | power80 | coverage |  0.9 | cap | 1.15e-102 | 0.496 over 5000 | fail (confirmed) |
| survival | SeqOneByOne:KK14 | SurvivalRestrictedMeanDiff | wald | ~1 | 50 | power80 | coverage |  0.9 | cap | 1.15e-102 | 0.496 over 5000 | fail (confirmed) |
| ordinal | SeqOneByOne:SPBR | AllSimpleWilcox | wald | ~. | 200 | power50 | coverage | 0.95 | rate_check | 8.45e-102 | 0.643 over 5000 | fail (confirmed) |
| ordinal | SeqOneByOne:SPBR | AllSimpleWilcox | wald | ~1 | 200 | power50 | coverage | 0.95 | rate_check | 8.45e-102 | 0.643 over 5000 | fail (confirmed) |
| ordinal | Fixed:iBCRD | AllSimpleWilcox | wald | ~. | 200 | power50 | coverage | 0.95 | rate_check | 8.45e-102 | 0.652 over 5000 | fail (confirmed) |
| ordinal | Fixed:iBCRD | AllSimpleWilcox | wald | ~1 | 200 | power50 | coverage | 0.95 | rate_check | 8.45e-102 | 0.652 over 5000 | fail (confirmed) |
| survival | Fixed:Rerandomization | SurvivalRestrictedMeanDiff | wald | ~. | 50 | power80 | coverage |  0.9 | cap | 7.84e-101 | 0.495 over 5000 | fail (confirmed) |
| survival | Fixed:Rerandomization | SurvivalRestrictedMeanDiff | wald | ~1 | 50 | power80 | coverage |  0.9 | cap | 7.84e-101 | 0.495 over 5000 | fail (confirmed) |
| ordinal | Fixed:OptimalBlocks | AllSimpleWilcox | wald | ~. | 200 | power50 | coverage | 0.95 | rate_check | 9.05e-101 | 0.661 over 5000 | fail (confirmed) |
| ordinal | Fixed:OptimalBlocks | AllSimpleWilcox | wald | ~1 | 200 | power50 | coverage | 0.95 | rate_check | 9.05e-101 | 0.661 over 5000 | fail (confirmed) |
| survival | Fixed:BinaryMatch | SurvivalRestrictedMeanDiff | wald | ~. | 50 | power80 | coverage |  0.9 | cap | 6.36e-100 | 0.516 over 5000 | fail (confirmed) |
| survival | Fixed:BinaryMatch | SurvivalRestrictedMeanDiff | wald | ~1 | 50 | power80 | coverage |  0.9 | cap | 6.36e-100 | 0.516 over 5000 | fail (confirmed) |
| ordinal | Fixed:Blocking | AllSimpleWilcox | wald | ~. | 200 | power50 | coverage | 0.95 | rate_check | 9.62e-100 | 0.644 over 5000 | fail (confirmed) |
| ordinal | Fixed:Blocking | AllSimpleWilcox | wald | ~1 | 200 | power50 | coverage | 0.95 | rate_check | 9.62e-100 | 0.644 over 5000 | fail (confirmed) |
| incidence | SeqOneByOne:Urn | IncidGCompRiskDiff | wald | ~. | 50 | power50 | coverage |  0.9 | cap | 5.15e-99 | 0.91 over 5000 | cleared by confirmation |
| ordinal | Fixed:BinaryMatch | AllSimpleWilcox | wald | ~. | 200 | power50 | coverage | 0.95 | rate_check | 1.01e-98 | 0.655 over 5000 | fail (confirmed) |
| ordinal | Fixed:BinaryMatch | AllSimpleWilcox | wald | ~1 | 200 | power50 | coverage | 0.95 | rate_check | 1.01e-98 | 0.655 over 5000 | fail (confirmed) |
| ordinal | SeqOneByOne:Efron | AllSimpleWilcox | wald | ~. | 200 | power50 | coverage | 0.95 | rate_check | 1.01e-98 | 0.648 over 5000 | fail (confirmed) |
| ordinal | SeqOneByOne:Efron | AllSimpleWilcox | wald | ~1 | 200 | power50 | coverage | 0.95 | rate_check | 1.01e-98 | 0.648 over 5000 | fail (confirmed) |
| survival | Fixed:Bernoulli | SurvivalRestrictedMeanDiff | wald | ~. | 50 | power80 | coverage |  0.9 | cap | 3.91e-98 | 0.494 over 5000 | fail (confirmed) |
| survival | Fixed:Bernoulli | SurvivalRestrictedMeanDiff | wald | ~1 | 50 | power80 | coverage |  0.9 | cap | 3.91e-98 | 0.494 over 5000 | fail (confirmed) |
| survival | Fixed:Greedy | SurvivalRestrictedMeanDiff | wald | ~. | 50 | power80 | coverage |  0.9 | cap | 3.91e-98 | 0.512 over 5000 | fail (confirmed) |
| survival | Fixed:Greedy | SurvivalRestrictedMeanDiff | wald | ~1 | 50 | power80 | coverage |  0.9 | cap | 3.91e-98 | 0.512 over 5000 | fail (confirmed) |
| survival | Fixed:GreedyDOptimal | SurvivalRestrictedMeanDiff | wald | ~. | 50 | power80 | coverage |  0.9 | cap | 3.91e-98 | 0.512 over 5000 | fail (confirmed) |
| survival | Fixed:GreedyDOptimal | SurvivalRestrictedMeanDiff | wald | ~1 | 50 | power80 | coverage |  0.9 | cap | 3.91e-98 | 0.512 over 5000 | fail (confirmed) |
| survival | SeqOneByOne:Efron | SurvivalRestrictedMeanDiff | wald | ~. | 50 | power80 | coverage |  0.9 | cap | 3.91e-98 | 0.507 over 5000 | fail (confirmed) |
| survival | SeqOneByOne:Efron | SurvivalRestrictedMeanDiff | wald | ~1 | 50 | power80 | coverage |  0.9 | cap | 3.91e-98 | 0.507 over 5000 | fail (confirmed) |
| survival | SeqOneByOne:KK21stepwise | SurvivalRestrictedMeanDiff | wald | ~. | 50 | power80 | coverage |  0.9 | cap | 3.91e-98 | 0.505 over 5000 | fail (confirmed) |
| survival | SeqOneByOne:KK21stepwise | SurvivalRestrictedMeanDiff | wald | ~1 | 50 | power80 | coverage |  0.9 | cap | 3.91e-98 | 0.505 over 5000 | fail (confirmed) |
| ordinal | SeqOneByOne:KK21stepwise | AllSimpleWilcox | wald | ~. | 200 | power50 | coverage | 0.95 | rate_check | 1e-97 | 0.664 over 5000 | fail (confirmed) |
| ordinal | SeqOneByOne:KK21stepwise | AllSimpleWilcox | wald | ~1 | 200 | power50 | coverage | 0.95 | rate_check | 1e-97 | 0.664 over 5000 | fail (confirmed) |
| ordinal | SeqOneByOne:PocockSimon | AllSimpleWilcox | wald | ~. | 200 | power50 | coverage | 0.95 | rate_check | 1e-97 | 0.648 over 5000 | fail (confirmed) |
| ordinal | SeqOneByOne:PocockSimon | AllSimpleWilcox | wald | ~1 | 200 | power50 | coverage | 0.95 | rate_check | 1e-97 | 0.648 over 5000 | fail (confirmed) |
| incidence | SeqOneByOne:Urn | IncidGCompRiskRatio | wald | ~. | 50 | power50 | coverage |  0.9 | cap | 2.46e-96 | 0.925 over 5000 | cleared by confirmation |
| incidence | SeqOneByOne:Urn | IncidNewcombeRiskDiff | wald | ~. | 50 | power50 | coverage |  0.9 | cap | 2.46e-96 | 0.939 over 5000 | cleared by confirmation |
| incidence | SeqOneByOne:Urn | IncidNewcombeRiskDiff | wald | ~1 | 50 | power50 | coverage |  0.9 | cap | 2.46e-96 | 0.939 over 5000 | cleared by confirmation |
| ordinal | Fixed:MatchingGreedyPairSwitching | AllSimpleWilcox | wald | ~. | 200 | power50 | coverage | 0.95 | rate_check | 1.07e-95 | 0.659 over 5000 | fail (confirmed) |
| ordinal | Fixed:MatchingGreedyPairSwitching | AllSimpleWilcox | wald | ~1 | 200 | power50 | coverage | 0.95 | rate_check | 1.07e-95 | 0.659 over 5000 | fail (confirmed) |
| ordinal | Fixed:Optimal | AllSimpleWilcox | wald | ~. | 200 | power50 | coverage | 0.95 | rate_check | 1.07e-95 | 0.664 over 5000 | fail (confirmed) |
| ordinal | Fixed:Optimal | AllSimpleWilcox | wald | ~1 | 200 | power50 | coverage | 0.95 | rate_check | 1.07e-95 | 0.664 over 5000 | fail (confirmed) |
| ordinal | SeqOneByOne:KK21 | AllSimpleWilcox | wald | ~. | 200 | power50 | coverage | 0.95 | rate_check | 1.07e-95 | 0.672 over 5000 | fail (confirmed) |
| ordinal | SeqOneByOne:KK21 | AllSimpleWilcox | wald | ~1 | 200 | power50 | coverage | 0.95 | rate_check | 1.07e-95 | 0.672 over 5000 | fail (confirmed) |
| incidence | SeqOneByOne:Urn | IncidLogBinomial | score | ~1 | 50 | power50 | coverage |  0.9 | unknown | 9.07e-93 | 0.928 over 4999 | cleared by confirmation |
| incidence | SeqOneByOne:Urn | IncidRiskDiff | wald | ~. | 50 | power50 | coverage |  0.9 | cap | 9.07e-93 | 0.923 over 5000 | cleared by confirmation |
| incidence | SeqOneByOne:Urn | IncidLogRegr | score | ~1 | 50 | power50 | coverage |  0.9 | cap | 6.96e-92 | 0.941 over 4999 | cleared by confirmation |
| ordinal | SeqOneByOne:iBCRD | AllSimpleWilcox | wald | ~. | 200 | power50 | coverage | 0.95 | rate_check | 1.15e-91 | 0.656 over 5000 | fail (confirmed) |
| ordinal | SeqOneByOne:iBCRD | AllSimpleWilcox | wald | ~1 | 200 | power50 | coverage | 0.95 | rate_check | 1.15e-91 | 0.656 over 5000 | fail (confirmed) |
| ordinal | SeqOneByOne:KK14 | AllSimpleWilcox | wald | ~. | 200 | power50 | coverage | 0.95 | rate_check | 1.12e-88 | 0.661 over 5000 | fail (confirmed) |
| ordinal | SeqOneByOne:KK14 | AllSimpleWilcox | wald | ~1 | 200 | power50 | coverage | 0.95 | rate_check | 1.12e-88 | 0.661 over 5000 | fail (confirmed) |
| incidence | SeqOneByOne:Urn | IncidProbitRegr | score | ~1 | 50 | power50 | coverage |  0.9 | cap | 2.22e-88 | 0.942 over 4999 | cleared by confirmation |
| incidence | SeqOneByOne:Urn | IncidLogRegr | wald | ~1 | 50 | power50 | coverage |  0.9 | cap | 1.64e-87 | 0.949 over 5000 | cleared by confirmation |
| incidence | SeqOneByOne:Urn | IncidLogRegr | lik_ratio | ~1 | 50 | power50 | coverage |  0.9 | cap | 1.19e-86 | 0.938 over 4999 | cleared by confirmation |
| incidence | SeqOneByOne:Urn | IncidProbitRegr | wald | ~1 | 50 | power50 | coverage |  0.9 | cap | 1.19e-86 | 0.941 over 5000 | cleared by confirmation |
| incidence | SeqOneByOne:Urn | IncidMiettinenNurminenRiskDiff | wald | ~. | 50 | power50 | coverage |  0.9 | cap | 8.53e-86 | 0.943 over 5000 | cleared by confirmation |
| incidence | SeqOneByOne:Urn | IncidMiettinenNurminenRiskDiff | wald | ~1 | 50 | power50 | coverage |  0.9 | cap | 8.53e-86 | 0.943 over 5000 | cleared by confirmation |
| incidence | SeqOneByOne:Urn | IncidProbitRegr | gradient | ~1 | 50 | power50 | coverage |  0.9 | cap | 8.53e-86 | 0.937 over 4999 | cleared by confirmation |
| incidence | SeqOneByOne:Urn | IncidProbitRegr | lik_ratio | ~1 | 50 | power50 | coverage |  0.9 | cap | 8.53e-86 | 0.938 over 4999 | cleared by confirmation |
| ordinal | SeqOneByOne:Urn | AllSimpleWilcox | wald | ~. | 200 | power50 | coverage | 0.95 | rate_check | 9.77e-86 | 0.65 over 5000 | fail (confirmed) |
| ordinal | SeqOneByOne:Urn | AllSimpleWilcox | wald | ~1 | 200 | power50 | coverage | 0.95 | rate_check | 9.77e-86 | 0.65 over 5000 | fail (confirmed) |
| incidence | SeqOneByOne:Urn | IncidLogRegr | gradient | ~1 | 50 | power50 | coverage |  0.9 | cap | 3.11e-83 | 0.935 over 4999 | cleared by confirmation |
| ordinal | Fixed:Greedy | AllSimpleWilcox | wald | ~. | 200 | power50 | coverage | 0.95 | rate_check | 7.42e-82 | 0.672 over 5000 | fail (confirmed) |
| ordinal | Fixed:Greedy | AllSimpleWilcox | wald | ~1 | 200 | power50 | coverage | 0.95 | rate_check | 7.42e-82 | 0.672 over 5000 | fail (confirmed) |
| ordinal | Fixed:GreedyDOptimal | AllSimpleWilcox | wald | ~. | 200 | power50 | coverage | 0.95 | rate_check | 7.42e-82 | 0.672 over 5000 | fail (confirmed) |
| ordinal | Fixed:GreedyDOptimal | AllSimpleWilcox | wald | ~1 | 200 | power50 | coverage | 0.95 | rate_check | 7.42e-82 | 0.672 over 5000 | fail (confirmed) |
| incidence | SeqOneByOne:Urn | IncidModifiedPoisson | wald | ~. | 50 | power50 | coverage |  0.9 | cap | 1.04e-80 | 0.942 over 5000 | cleared by confirmation |
| incidence | SeqOneByOne:Urn | IncidLogBinomial | lik_ratio | ~. | 50 | power50 | coverage |  0.9 | unknown | 7.15e-80 | 0.931 over 4999 | cleared by confirmation |
| incidence | SeqOneByOne:Urn | IncidGCompRiskDiff | wald | ~1 | 50 | power50 | coverage |  0.9 | cap | 3.26e-78 | 0.925 over 5000 | cleared by confirmation |
| incidence | SeqOneByOne:Urn | IncidRiskDiff | wald | ~1 | 50 | power50 | coverage |  0.9 | cap | 3.26e-78 | 0.925 over 5000 | cleared by confirmation |
| incidence | SeqOneByOne:Urn | IncidWald | wald | ~. | 50 | power50 | coverage |  0.9 | cap | 3.26e-78 | 0.925 over 5000 | cleared by confirmation |
| incidence | SeqOneByOne:Urn | IncidWald | wald | ~1 | 50 | power50 | coverage |  0.9 | cap | 3.26e-78 | 0.925 over 5000 | cleared by confirmation |
| ordinal | Fixed:Rerandomization | AllSimpleWilcox | wald | ~. | 200 | power50 | coverage | 0.95 | rate_check | 4.26e-77 | 0.642 over 5000 | fail (confirmed) |
| ordinal | Fixed:Rerandomization | AllSimpleWilcox | wald | ~1 | 200 | power50 | coverage | 0.95 | rate_check | 4.26e-77 | 0.642 over 5000 | fail (confirmed) |
| incidence | SeqOneByOne:Urn | IncidGCompRiskRatio | wald | ~1 | 50 | power50 | coverage |  0.9 | cap | 9.5e-76 | 0.952 over 5000 | cleared by confirmation |
| incidence | SeqOneByOne:Urn | IncidLogBinomial | wald | ~1 | 50 | power50 | coverage |  0.9 | unknown | 9.5e-76 | 0.952 over 4999 | cleared by confirmation |
| incidence | SeqOneByOne:Urn | IncidLogRegr | score | ~. | 50 | power50 | coverage |  0.9 | cap | 1.06e-71 | 0.936 over 4976 | cleared by confirmation |
| incidence | SeqOneByOne:Urn | IncidLogBinomial | lik_ratio | ~1 | 50 | power50 | coverage |  0.9 | unknown | 6.63e-71 | 0.939 over 4999 | cleared by confirmation |
| incidence | SeqOneByOne:Urn | IncidProbitRegr | score | ~. | 50 | power50 | coverage |  0.9 | cap | 4.12e-70 | 0.936 over 4992 | cleared by confirmation |
| ordinal | SeqOneByOne:Atkinson | AllSimpleWilcox | wald | ~. | 200 | power50 | coverage | 0.95 | rate_check | 1.11e-69 | 0.639 over 5000 | fail (confirmed) |
| ordinal | SeqOneByOne:Atkinson | AllSimpleWilcox | wald | ~1 | 200 | power50 | coverage | 0.95 | rate_check | 1.11e-69 | 0.639 over 5000 | fail (confirmed) |
| incidence | SeqOneByOne:Urn | IncidProbitRegr | lik_ratio | ~. | 50 | power50 | coverage |  0.9 | cap | 3.41e-66 | 0.917 over 4992 | cleared by confirmation |
| incidence | SeqOneByOne:Urn | IncidCMH | wald | ~. | 200 | power50 | coverage | 0.95 | rate_check | 4.54e-66 | 0.73 over 5000 | fail (confirmed) |
| incidence | SeqOneByOne:Urn | IncidProbitRegr | gradient | ~. | 50 | power50 | coverage |  0.9 | cap | 1.18e-64 | 0.926 over 4992 | cleared by confirmation |
| incidence | SeqOneByOne:Urn | IncidProbitRegr | wald | ~. | 50 | power50 | coverage |  0.9 | cap | 1.18e-64 | 0.936 over 5000 | cleared by confirmation |
| incidence | SeqOneByOne:Urn | IncidLogRegr | lik_ratio | ~. | 50 | power50 | coverage |  0.9 | cap | 7.36e-61 | 0.923 over 4975 | cleared by confirmation |
| ordinal | SeqOneByOne:iBCRD@0.2 | AllSimpleWilcox | wald | ~. | 200 | power50 | coverage | 0.95 | rate_check | 8.84e-61 | 0.755 over 5000 | fail (confirmed) |
| ordinal | SeqOneByOne:iBCRD@0.2 | AllSimpleWilcox | wald | ~1 | 200 | power50 | coverage | 0.95 | rate_check | 8.84e-61 | 0.755 over 5000 | fail (confirmed) |
| incidence | SeqOneByOne:Urn | IncidLogBinomial | gradient | ~1 | 50 | power50 | coverage |  0.9 | unknown | 4.05e-60 | 0.938 over 4999 | cleared by confirmation |
| incidence | SeqOneByOne:Urn | IncidLogRegr | wald | ~. | 50 | power50 | coverage |  0.9 | cap | 4.05e-60 | 0.952 over 5000 | cleared by confirmation |
| incidence | SeqOneByOne:Urn | IncidCMH | wald | ~. | 50 | power80 | coverage |  0.9 | cap | 4.05e-60 | 0.602 over 5000 | fail (confirmed) |
| ordinal | SeqOneByOne:SPBR@0.2 | AllSimpleWilcox | wald | ~. | 200 | power50 | coverage | 0.95 | rate_check | 4.68e-59 | 0.757 over 5000 | fail (confirmed) |
| ordinal | SeqOneByOne:SPBR@0.2 | AllSimpleWilcox | wald | ~1 | 200 | power50 | coverage | 0.95 | rate_check | 4.68e-59 | 0.757 over 5000 | fail (confirmed) |
| incidence | SeqOneByOne:Urn | IncidLogBinomial | gradient | ~. | 50 | power50 | coverage |  0.9 | unknown | 6.69e-58 | 0.94 over 4999 | cleared by confirmation |
| ordinal | SeqOneByOne:Bernoulli@0.2 | AllSimpleWilcox | wald | ~. | 200 | power50 | coverage | 0.95 | rate_check | 1.7e-56 | 0.761 over 5000 | fail (confirmed) |
| ordinal | SeqOneByOne:Bernoulli@0.2 | AllSimpleWilcox | wald | ~1 | 200 | power50 | coverage | 0.95 | rate_check | 1.7e-56 | 0.761 over 5000 | fail (confirmed) |
| count | SeqOneByOne:Urn | AllSimpleWilcox | wald | ~. | 200 | power80 | coverage | 0.938 | rate | 2.31e-56 | 0.728 over 5000 | fail (confirmed) |
| count | SeqOneByOne:Urn | AllSimpleWilcox | wald | ~1 | 200 | power80 | coverage | 0.938 | rate | 2.31e-56 | 0.728 over 5000 | fail (confirmed) |
| count | Fixed:Bernoulli | AllSimpleWilcox | wald | ~. | 200 | power80 | coverage | 0.938 | rate | 1.46e-55 | 0.717 over 5000 | fail (confirmed) |
| count | Fixed:Bernoulli | AllSimpleWilcox | wald | ~1 | 200 | power80 | coverage | 0.938 | rate | 1.46e-55 | 0.717 over 5000 | fail (confirmed) |
| incidence | SeqOneByOne:Urn | IncidLogRegr | gradient | ~. | 50 | power50 | coverage |  0.9 | cap | 5.33e-55 | 0.92 over 4975 | cleared by confirmation |
| count | SeqOneByOne:Bernoulli | AllSimpleWilcox | wald | ~. | 200 | power80 | coverage | 0.938 | rate | 5.68e-54 | 0.735 over 5000 | fail (confirmed) |
| count | SeqOneByOne:Bernoulli | AllSimpleWilcox | wald | ~1 | 200 | power80 | coverage | 0.938 | rate | 5.68e-54 | 0.735 over 5000 | fail (confirmed) |
| ordinal | Fixed:Optimal@0.2 | AllSimpleWilcox | wald | ~. | 200 | power50 | coverage | 0.95 | rate_check | 3.76e-53 | 0.776 over 5000 | fail (confirmed) |
| ordinal | Fixed:Optimal@0.2 | AllSimpleWilcox | wald | ~1 | 200 | power50 | coverage | 0.95 | rate_check | 3.76e-53 | 0.776 over 5000 | fail (confirmed) |
| count | SeqOneByOne:Efron | AllSimpleWilcox | wald | ~. | 200 | power80 | coverage | 0.938 | rate | 2.12e-52 | 0.74 over 5000 | fail (confirmed) |
| count | SeqOneByOne:Efron | AllSimpleWilcox | wald | ~1 | 200 | power80 | coverage | 0.938 | rate | 2.12e-52 | 0.74 over 5000 | fail (confirmed) |
| survival | Fixed:iBCRD@0.2 | SurvivalRestrictedMeanDiff | wald | ~. | 50 | power80 | coverage |  0.9 | cap | 9.37e-51 | 0.66 over 5000 | fail (confirmed) |
| survival | Fixed:iBCRD@0.2 | SurvivalRestrictedMeanDiff | wald | ~1 | 50 | power80 | coverage |  0.9 | cap | 9.37e-51 | 0.66 over 5000 | fail (confirmed) |
| count | Fixed:GreedyDOptimal@0.2 | CountZeroInflatedPoisson | rand | ~1 | 50 | null | size | 0.05 | finite | 2.56e-50 | 0.186 over 5000 | fail (confirmed) |
| count | SeqOneByOne:Bernoulli@0.2 | CountHurdlePoisson | gradient | ~1 | 1000 | null | size | 0.05 | rate_check | 2.56e-50 | 0.177 over 5000 | fail (confirmed) |
| count | SeqOneByOne:Bernoulli@0.2 | CountHurdlePoisson | lik_ratio | ~1 | 1000 | null | size | 0.05 | rate_check | 2.56e-50 | 0.176 over 5000 | fail (confirmed) |
| count | Fixed:Greedy@0.2 | CountZeroInflatedPoisson | rand | ~1 | 50 | null | size | 0.05 | finite | 2.56e-50 | 0.186 over 5000 | fail (confirmed) |
| count | SeqOneByOne:Bernoulli@0.2 | CountHurdlePoisson | gradient | ~1 | 1000 | null | coverage | 0.95 | rate_check | 2.56e-50 | 0.823 over 5000 | fail (confirmed) |
| count | SeqOneByOne:Bernoulli@0.2 | CountHurdlePoisson | lik_ratio | ~1 | 1000 | null | coverage | 0.95 | rate_check | 2.56e-50 | 0.824 over 5000 | fail (confirmed) |
| count | SeqOneByOne:iBCRD | AllSimpleWilcox | wald | ~. | 200 | power80 | coverage | 0.938 | rate | 4.43e-50 | 0.735 over 5000 | fail (confirmed) |
| count | SeqOneByOne:iBCRD | AllSimpleWilcox | wald | ~1 | 200 | power80 | coverage | 0.938 | rate | 4.43e-50 | 0.735 over 5000 | fail (confirmed) |
| ordinal | Fixed:OptimalBlocks@0.2 | AllSimpleWilcox | wald | ~. | 50 | power80 | coverage |  0.9 | cap | 4.5e-50 | 0.656 over 5000 | fail (confirmed) |
| ordinal | Fixed:OptimalBlocks@0.2 | AllSimpleWilcox | wald | ~1 | 50 | power80 | coverage |  0.9 | cap | 4.5e-50 | 0.656 over 5000 | fail (confirmed) |
| ordinal | Fixed:Rerandomization@0.2 | AllSimpleWilcox | wald | ~. | 200 | power50 | coverage | 0.95 | rate_check | 6.9e-50 | 0.758 over 5000 | fail (confirmed) |
| ordinal | Fixed:Rerandomization@0.2 | AllSimpleWilcox | wald | ~1 | 200 | power50 | coverage | 0.95 | rate_check | 6.9e-50 | 0.758 over 5000 | fail (confirmed) |
| count | Fixed:iBCRD | AllSimpleWilcox | wald | ~. | 200 | power80 | coverage | 0.938 | rate | 2.56e-49 | 0.724 over 5000 | fail (confirmed) |
| count | Fixed:iBCRD | AllSimpleWilcox | wald | ~1 | 200 | power80 | coverage | 0.938 | rate | 2.56e-49 | 0.724 over 5000 | fail (confirmed) |

[← Campaign 2026-11-15-e36c7710 summary](README.md)
