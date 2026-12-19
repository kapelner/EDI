[← Campaign 2026-12-16-07f89a8a summary](README.md)

# Null bias

### Null bias (gated)

8976 estimand cells; flagged (z-test at 0.01 / 8918 and |bias| / SD > 0.1): **40**.

Bias gate: each null estimand cell is tested against a rate-derived tolerance on |bias| / SD (the standardized bias that alone would push a two-sided 5% Wald test to the cell's size level; 0 for an estimator unbiased by construction, and 0 at the cell's largest n when its bias converges `slower` than the registry's order), in the same two-stage gate as size and coverage. Tested: 8918; by rule: cap 2900, finite 1776, rate 4297, rate_check 3. Failing so far (provisional): **0**.

`bias_sd_large_n` (|bias| / SD > 0.1 at the campaign's largest n, 1000): **20** of 2942 cell(s) there; reported, not part of the gate.

| response | design | class | formula | n | null bias | bias / SD |
|---|---|---|---|---|---|---|
| survival | Fixed:Greedy | SurvivalCoxPHRegr | ~1 | 1000 | 0.00991 | 0.15 |
| proportion | SeqOneByOne:Atkinson | PropGCompMeanDiff | ~1 | 1000 | 0.00133 | 0.13 |
| survival | Fixed:Greedy | AllSimpleAverageDiff | ~. | 1000 | -0.00792 | -0.13 |
| survival | Fixed:Greedy | AllSimpleAverageDiff | ~1 | 1000 | -0.00792 | -0.13 |
| survival | Fixed:Greedy | SurvivalCoxPHRegr | ~. | 1000 | 0.0102 | 0.13 |
| proportion | SeqOneByOne:SPBR@0.2 | PropQuantileRegr | ~1 | 1000 | 0.0137 | 0.12 |
| proportion | SeqOneByOne:SPBR@0.2 | PropFractionalLogit | ~1 | 1000 | 0.00882 | 0.12 |
| proportion | SeqOneByOne:SPBR@0.2 | AllSimpleAverageDiff | ~. | 1000 | 0.00201 | 0.11 |
| proportion | SeqOneByOne:SPBR@0.2 | AllSimpleAverageDiff | ~1 | 1000 | 0.00201 | 0.11 |
| proportion | SeqOneByOne:SPBR@0.2 | AllSimpleMeanDiffPooledVar | ~. | 1000 | 0.00201 | 0.11 |
| proportion | SeqOneByOne:SPBR@0.2 | AllSimpleMeanDiffPooledVar | ~1 | 1000 | 0.00201 | 0.11 |
| proportion | SeqOneByOne:SPBR@0.2 | PropGCompMeanDiff | ~1 | 1000 | 0.00201 | 0.11 |
| survival | Fixed:Greedy@0.2 | SurvivalCoxPHRegr | ~1 | 1000 | 0.00935 | 0.11 |
| count | Fixed:BinaryMatch | CountHurdleNegBin | ~. | 1000 | 0.00458 | 0.11 |
| proportion | SeqOneByOne:SPBR@0.2 | AllSimpleWilcox | ~. | 1000 | 0.00192 | 0.11 |
| proportion | SeqOneByOne:SPBR@0.2 | AllSimpleWilcox | ~1 | 1000 | 0.00192 | 0.11 |
| proportion | SeqOneByOne:SPBR@0.2 | PropZeroOneInflatedBetaRegr | ~1 | 1000 | 0.00805 | 0.11 |
| proportion | SeqOneByOne:SPBR@0.2 | PropBetaRegr | ~1 | 1000 | 0.00805 | 0.11 |
| continuous | SeqOneByOne:Efron | ContinQuantileRegr | ~. | 1000 | 0.00829 | 0.1 |
| continuous | SeqOneByOne:Efron | ContinRobustRegr | ~. | 1000 | 0.0067 | 0.1 |

| response | design | class | formula | n | null value | null bias | bias / SD | share below null | non-finite |
|---|---|---|---|---|---|---|---|---|---|
| continuous | Fixed:Optimal@0.2 | ContinQuantileRegr | ~1 | 50 | 0 | 0.0991 | 0.25 | 0.33 | 0.0% |
| count | Fixed:Bernoulli@0.2 | CountZeroInflatedPoisson | ~1 | 50 | 0 | -0.107 | -0.23 | 0.56 | 0.2% |
| survival | SeqOneByOne:RandomBlockSize@0.2 | SurvivalKMDiff | ~. | 50 | 0 | 0.14 | 0.2 | 0.49 | 1.1% |
| survival | SeqOneByOne:RandomBlockSize@0.2 | SurvivalKMDiff | ~1 | 50 | 0 | 0.14 | 0.2 | 0.49 | 1.1% |
| count | SeqOneByOne:SPBR@0.2 | CountZeroInflatedNegBin | ~1 | 50 | 0 | -0.124 | -0.19 | 0.56 | 0.1% |
| continuous | Fixed:Rerandomization@0.2 | ContinQuantileRegr | ~1 | 50 | 0 | 0.0822 | 0.19 | 0.35 | 0.0% |
| incidence | SeqOneByOne:Bernoulli | IncidGCompRiskRatio | ~1 | 50 | 1 | 0.0584 | 0.19 | 0.49 | 0.0% |
| continuous | SeqOneByOne:iBCRD@0.2 | ContinQuantileRegr | ~1 | 50 | 0 | 0.087 | 0.18 | 0.32 | 0.0% |
| count | Fixed:Optimal@0.2 | CountZeroInflatedPoisson | ~1 | 50 | 0 | -0.0758 | -0.18 | 0.52 | 0.0% |
| incidence | SeqOneByOne:Efron | IncidGCompRiskRatio | ~1 | 50 | 1 | 0.0603 | 0.18 | 0.5 | 0.0% |
| count | Fixed:Rerandomization@0.2 | CountZeroInflatedPoisson | ~1 | 50 | 0 | -0.0776 | -0.18 | 0.55 | 0.0% |
| count | SeqOneByOne:RandomBlockSize@0.2 | CountZeroInflatedPoisson | ~1 | 50 | 0 | -0.0846 | -0.18 | 0.54 | 0.1% |
| survival | SeqOneByOne:iBCRD@0.2 | SurvivalKMDiff | ~. | 50 | 0 | 0.114 | 0.18 | 0.5 | 0.4% |
| survival | SeqOneByOne:iBCRD@0.2 | SurvivalKMDiff | ~1 | 50 | 0 | 0.114 | 0.18 | 0.5 | 0.4% |
| incidence | SeqOneByOne:PocockSimon | IncidGCompRiskRatio | ~1 | 50 | 1 | 0.056 | 0.18 | 0.48 | 0.0% |
| count | Fixed:Optimal@0.2 | CountHurdleNegBin | ~1 | 50 | 0 | -0.0584 | -0.17 | 0.55 | 1.6% |
| count | Fixed:Optimal@0.2 | CountHurdlePoisson | ~1 | 50 | 0 | -0.0509 | -0.17 | 0.55 | 0.0% |
| count | SeqOneByOne:iBCRD@0.2 | CountZeroInflatedPoisson | ~1 | 50 | 0 | -0.0787 | -0.17 | 0.55 | 0.0% |
| count | Fixed:iBCRD@0.2 | CountZeroInflatedNegBin | ~1 | 50 | 0 | -0.117 | -0.17 | 0.55 | 0.0% |
| incidence | Fixed:Rerandomization | IncidGCompRiskRatio | ~. | 50 | 1 | 0.0551 | 0.17 | 0.48 | 0.0% |
| incidence | SeqOneByOne:PocockSimon | IncidGCompRiskRatio | ~. | 50 | 1 | 0.0517 | 0.17 | 0.48 | 0.0% |
| count | SeqOneByOne:Bernoulli@0.2 | CountZeroInflatedPoisson | ~1 | 50 | 0 | -0.0815 | -0.17 | 0.56 | 0.0% |
| continuous | Fixed:GreedyDOptimal@0.2 | ContinQuantileRegr | ~1 | 50 | 0 | 0.0676 | 0.17 | 0.36 | 0.0% |
| continuous | Fixed:Greedy@0.2 | ContinQuantileRegr | ~1 | 50 | 0 | 0.0676 | 0.17 | 0.36 | 0.0% |
| continuous | Fixed:OptimalBlocks@0.2 | ContinQuantileRegr | ~1 | 50 | 0 | 0.0755 | 0.17 | 0.34 | 0.0% |
| count | Fixed:Greedy@0.2 | CountHurdleNegBin | ~1 | 50 | 0 | -0.056 | -0.17 | 0.54 | 1.5% |
| count | Fixed:GreedyDOptimal@0.2 | CountHurdleNegBin | ~1 | 50 | 0 | -0.056 | -0.17 | 0.54 | 1.5% |
| incidence | SeqOneByOne:iBCRD | IncidGCompRiskRatio | ~1 | 50 | 1 | 0.0528 | 0.17 | 0.49 | 0.0% |
| count | SeqOneByOne:RandomBlockSize@0.2 | CountHurdleNegBin | ~1 | 50 | 0 | -0.0687 | -0.17 | 0.54 | 1.4% |
| count | Fixed:GreedyDOptimal@0.2 | CountHurdlePoisson | ~1 | 50 | 0 | -0.0484 | -0.17 | 0.54 | 0.0% |
| count | Fixed:Greedy@0.2 | CountHurdlePoisson | ~1 | 50 | 0 | -0.0484 | -0.17 | 0.54 | 0.0% |
| count | Fixed:Bernoulli@0.2 | CountZeroInflatedNegBin | ~1 | 50 | 0 | -0.109 | -0.16 | 0.55 | 0.2% |
| incidence | SeqOneByOne:Efron | IncidGCompRiskRatio | ~. | 50 | 1 | 0.0499 | 0.16 | 0.49 | 0.0% |
| count | SeqOneByOne:RandomBlockSize@0.2 | CountHurdlePoisson | ~1 | 50 | 0 | -0.0586 | -0.16 | 0.54 | 0.0% |
| incidence | Fixed:Rerandomization | IncidGCompRiskRatio | ~1 | 50 | 1 | 0.0509 | 0.16 | 0.5 | 0.0% |
| incidence | SeqOneByOne:Urn | IncidGCompRiskRatio | ~1 | 50 | 1 | 0.0502 | 0.16 | 0.48 | 0.0% |
| count | Fixed:iBCRD@0.2 | CountHurdleNegBin | ~1 | 50 | 0 | -0.0643 | -0.16 | 0.55 | 2.0% |
| incidence | SeqOneByOne:KK21 | IncidGCompRiskRatio | ~1 | 50 | 1 | 0.0476 | 0.16 | 0.49 | 0.0% |
| incidence | SeqOneByOne:KK21 | IncidKKGCompRiskRatio | ~1 | 50 | 1 | 0.0476 | 0.16 | 0.49 | 0.0% |
| count | SeqOneByOne:SPBR@0.2 | CountZeroInflatedPoisson | ~1 | 50 | 0 | -0.0691 | -0.16 | 0.55 | 0.0% |

[← Campaign 2026-12-16-07f89a8a summary](README.md)
