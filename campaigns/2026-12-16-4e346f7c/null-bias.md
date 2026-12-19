[← Campaign 2026-12-16-4e346f7c summary](README.md)

# Null bias

### Null bias (gated)

4074 estimand cells; flagged (z-test at 0.01 / 4074 and |bias| / SD > 0.1): **20**.

Bias gate: each null estimand cell is tested against a rate-derived tolerance on |bias| / SD (the standardized bias that alone would push a two-sided 5% Wald test to the cell's size level; 0 for an estimator unbiased by construction, and 0 at the cell's largest n when its bias converges `slower` than the registry's order), in the same two-stage gate as size and coverage. Tested: 4074; by rule: cap 1344, finite 748, rate 1981, rate_check 1. Failing so far (provisional): **0**.

`bias_sd_large_n` (|bias| / SD > 0.1 at the campaign's largest n, 1000): **38** of 1144 cell(s) there; reported, not part of the gate.

| response | design | class | formula | n | null bias | bias / SD |
|---|---|---|---|---|---|---|
| incidence | SeqOneByOne:KK14 | IncidKKCondLogitGLMMOneLik | ~. | 1000 | -0.0271 | -0.18 |
| incidence | SeqOneByOne:KK14 | IncidKKCondLogitOneLik | ~. | 1000 | -0.0266 | -0.18 |
| incidence | SeqOneByOne:KK14 | IncidGCompRiskDiff | ~. | 1000 | -0.00521 | -0.18 |
| incidence | SeqOneByOne:KK14 | IncidKKGCompRiskDiff | ~. | 1000 | -0.00521 | -0.18 |
| incidence | SeqOneByOne:KK14 | IncidKKModifiedPoisson | ~. | 1000 | -0.0103 | -0.18 |
| incidence | SeqOneByOne:KK14 | IncidKKGEE | ~. | 1000 | -0.0251 | -0.18 |
| incidence | SeqOneByOne:KK14 | IncidKKNewcombeRiskDiff | ~. | 1000 | -0.0051 | -0.17 |
| incidence | SeqOneByOne:KK14 | IncidKKNewcombeRiskDiff | ~1 | 1000 | -0.0051 | -0.17 |
| incidence | SeqOneByOne:KK14 | IncidExactZhang | ~. | 1000 | -0.0202 | -0.17 |
| incidence | SeqOneByOne:KK14 | IncidExactZhang | ~1 | 1000 | -0.0202 | -0.17 |
| incidence | SeqOneByOne:KK14 | AllSimpleAverageDiff | ~. | 1000 | -0.00505 | -0.17 |
| incidence | SeqOneByOne:KK14 | AllSimpleAverageDiff | ~1 | 1000 | -0.00505 | -0.17 |
| incidence | SeqOneByOne:KK14 | AllSimpleMeanDiffPooledVar | ~. | 1000 | -0.00505 | -0.17 |
| incidence | SeqOneByOne:KK14 | AllSimpleMeanDiffPooledVar | ~1 | 1000 | -0.00505 | -0.17 |
| incidence | SeqOneByOne:KK14 | IncidGCompRiskDiff | ~1 | 1000 | -0.00505 | -0.17 |
| incidence | SeqOneByOne:KK14 | IncidKKGCompRiskDiff | ~1 | 1000 | -0.00505 | -0.17 |
| incidence | SeqOneByOne:KK14 | IncidKKModifiedPoisson | ~1 | 1000 | -0.00999 | -0.17 |
| incidence | SeqOneByOne:KK14 | IncidKKGEE | ~1 | 1000 | -0.0202 | -0.17 |
| incidence | SeqOneByOne:KK14 | IncidKKCondLogitOneLik | ~1 | 1000 | -0.023 | -0.17 |
| incidence | SeqOneByOne:KK14 | IncidKKCondLogitGLMMOneLik | ~1 | 1000 | -0.023 | -0.17 |
| incidence | SeqOneByOne:KK14 | IncidExactFisher | ~. | 1000 | -0.023 | -0.17 |
| incidence | SeqOneByOne:KK14 | IncidExactFisher | ~1 | 1000 | -0.023 | -0.17 |
| incidence | SeqOneByOne:KK14 | IncidExactBinomial | ~. | 1000 | -0.022 | -0.16 |
| incidence | SeqOneByOne:KK14 | IncidExactBinomial | ~1 | 1000 | -0.022 | -0.16 |
| incidence | SeqOneByOne:KK14 | IncidGCompRiskRatio | ~. | 1000 | -0.00859 | -0.15 |
| incidence | SeqOneByOne:KK14 | IncidKKGCompRiskRatio | ~. | 1000 | -0.00859 | -0.15 |
| incidence | SeqOneByOne:KK14 | IncidGCompRiskRatio | ~1 | 1000 | -0.00827 | -0.14 |
| incidence | SeqOneByOne:KK14 | IncidKKGCompRiskRatio | ~1 | 1000 | -0.00827 | -0.14 |
| incidence | SeqOneByOne:Atkinson | IncidLogBinomial | ~. | 1000 | -0.0118 | -0.13 |
| incidence | SeqOneByOne:Atkinson | IncidLogBinomial | ~1 | 1000 | -0.0113 | -0.12 |
(30 shown of 38; all in [`summary/null_bias_summary.csv`](summary/null_bias_summary.csv).)

| response | design | class | formula | n | null value | null bias | bias / SD | share below null | non-finite |
|---|---|---|---|---|---|---|---|---|---|
| continuous | Fixed:Optimal@0.2 | ContinQuantileRegr | ~1 | 50 | 0 | 0.0991 | 0.25 | 0.33 | 0.0% |
| continuous | Fixed:Rerandomization@0.2 | ContinQuantileRegr | ~1 | 50 | 0 | 0.0822 | 0.19 | 0.35 | 0.0% |
| incidence | SeqOneByOne:Bernoulli | IncidGCompRiskRatio | ~1 | 50 | 1 | 0.0584 | 0.19 | 0.49 | 0.0% |
| continuous | SeqOneByOne:iBCRD@0.2 | ContinQuantileRegr | ~1 | 50 | 0 | 0.087 | 0.18 | 0.32 | 0.0% |
| incidence | SeqOneByOne:Efron | IncidGCompRiskRatio | ~1 | 50 | 1 | 0.0603 | 0.18 | 0.5 | 0.0% |
| incidence | SeqOneByOne:PocockSimon | IncidGCompRiskRatio | ~1 | 50 | 1 | 0.056 | 0.18 | 0.48 | 0.0% |
| incidence | Fixed:Rerandomization | IncidGCompRiskRatio | ~. | 50 | 1 | 0.0551 | 0.17 | 0.48 | 0.0% |
| incidence | SeqOneByOne:PocockSimon | IncidGCompRiskRatio | ~. | 50 | 1 | 0.0517 | 0.17 | 0.48 | 0.0% |
| continuous | Fixed:GreedyDOptimal@0.2 | ContinQuantileRegr | ~1 | 50 | 0 | 0.0676 | 0.17 | 0.36 | 0.0% |
| continuous | Fixed:Greedy@0.2 | ContinQuantileRegr | ~1 | 50 | 0 | 0.0676 | 0.17 | 0.36 | 0.0% |
| continuous | Fixed:OptimalBlocks@0.2 | ContinQuantileRegr | ~1 | 50 | 0 | 0.0755 | 0.17 | 0.34 | 0.0% |
| incidence | SeqOneByOne:iBCRD | IncidGCompRiskRatio | ~1 | 50 | 1 | 0.0528 | 0.17 | 0.49 | 0.0% |
| incidence | SeqOneByOne:Efron | IncidGCompRiskRatio | ~. | 50 | 1 | 0.0499 | 0.16 | 0.49 | 0.0% |
| incidence | Fixed:Rerandomization | IncidGCompRiskRatio | ~1 | 50 | 1 | 0.0509 | 0.16 | 0.5 | 0.0% |
| incidence | SeqOneByOne:Urn | IncidGCompRiskRatio | ~1 | 50 | 1 | 0.0502 | 0.16 | 0.48 | 0.0% |
| incidence | SeqOneByOne:KK21 | IncidGCompRiskRatio | ~1 | 50 | 1 | 0.0476 | 0.16 | 0.49 | 0.0% |
| incidence | SeqOneByOne:KK21 | IncidKKGCompRiskRatio | ~1 | 50 | 1 | 0.0476 | 0.16 | 0.49 | 0.0% |
| incidence | Fixed:Rerandomization@0.2 | IncidLogBinomial | ~1 | 50 | 0 | -0.0857 | -0.15 | 0.51 | 1.9% |
| incidence | Fixed:Rerandomization@0.2 | IncidModifiedPoisson | ~1 | 50 | 0 | -0.0555 | -0.15 | 0.53 | 0.0% |
| incidence | Fixed:Blocking | IncidGCompRiskRatio | ~. | 50 | 1 | 0.0461 | 0.15 | 0.49 | 0.0% |

[← Campaign 2026-12-16-4e346f7c summary](README.md)
