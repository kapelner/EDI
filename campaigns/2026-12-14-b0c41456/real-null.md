[← Campaign 2026-12-14-b0c41456 summary](README.md)

# Real-data null (re-randomization)

Real covariates and outcomes from CRAN-hosted trials; the assignment is redrawn from the design named in the unit's label, independently of them, so the treatment has no effect on anyone and every test of a zero effect should reject at its nominal rate. Same levels and two-stage gate as the simulated null; the randomization tests (redrawn from the same design) must also sit in the binomial band around 0.05 (two one-sided exact tests at 0.01 / 93; only the anticonservative side fails, a conservative cell is reported). All cells: [`summary/real_null_summary.csv`](summary/real_null_summary.csv).

| dataset | response | redraw design | n | classes | cells | replicates | median size | size > 0.10 | failing |
|---|---|---|---|---|---|---|---|---|---|
| lalonde_exp | continuous | Fixed:Bernoulli | 445 | 7 | 40 | 500 | 0.06 | 0 | 0 |
| indo_rct | incidence | Fixed:Bernoulli | 602 | 14 | 52 | 500 | 0.056 | 0 | 0 |
| hnp_cbb | count | Fixed:Bernoulli | 192 | 11 | 80 | 500 | 0.06 | 18 | 7 |
| PowderyMildew | proportion | Fixed:Bernoulli | 60 | 8 | 44 | 500 | 0.05 | 0 | 0 |
| cgd | survival | Fixed:Blocking | 128 | 9 | 58 | 500 | 0.036 | 0 | 0 |
| strep_tb | ordinal | Fixed:Bernoulli | 107 | 14 | 95 | 500 | 0.058 | 4 | 0 |

Failing real-data cells so far (provisional): **7**.

| dataset | response | class | procedure | formula | n | size | coverage | exactness | finite | accepted | note |
|---|---|---|---|---|---|---|---|---|---|---|---|
| hnp_cbb | count | CountNegBin | score | ~. | 192 | 0.11 **FAIL** (level 0.063, rate) | 0.89 **FAIL** (level 0.937, rate) |  | 500/500 |  |  |
| hnp_cbb | count | CountZeroInflatedPoisson | gradient | ~. | 192 | 0.836 **FAIL** (level 0.1, unknown) | 0.164 **FAIL** (level 0.9, unknown) |  | 500/500 |  | rate unknown: open a TODO to establish it |
| hnp_cbb | count | CountZeroInflatedPoisson | gradient | ~1 | 192 | 0.872 **FAIL** (level 0.1, unknown) | 0.128 **FAIL** (level 0.9, unknown) |  | 500/500 |  | rate unknown: open a TODO to establish it |
| hnp_cbb | count | CountZeroInflatedPoisson | lik_ratio | ~. | 192 | 0.836 **FAIL** (level 0.1, unknown) | 0.164 **FAIL** (level 0.9, unknown) |  | 500/500 |  | rate unknown: open a TODO to establish it |
| hnp_cbb | count | CountZeroInflatedPoisson | lik_ratio | ~1 | 192 | 0.872 **FAIL** (level 0.1, unknown) | 0.128 **FAIL** (level 0.9, unknown) |  | 500/500 |  | rate unknown: open a TODO to establish it |
| hnp_cbb | count | CountZeroInflatedPoisson | score | ~. | 192 | 0.836 **FAIL** (level 0.1, unknown) | 0.164 **FAIL** (level 0.9, unknown) |  | 500/500 |  | rate unknown: open a TODO to establish it |
| hnp_cbb | count | CountZeroInflatedPoisson | score | ~1 | 192 | 0.872 **FAIL** (level 0.1, unknown) | 0.128 **FAIL** (level 0.9, unknown) |  | 500/500 |  | rate unknown: open a TODO to establish it |

Exactness check (randomization tests):

| dataset | class | procedure | formula | size | rejections | verdict |
|---|---|---|---|---|---|---|
| lalonde_exp | AllSimpleAverageDiff | rand | ~. | 0.056 | 28/500 | in band |
| lalonde_exp | AllSimpleAverageDiff | rand | ~1 | 0.06 | 30/500 | in band |
| lalonde_exp | AllSimpleMeanDiffPooledVar | rand | ~. | 0.056 | 28/500 | in band |
| lalonde_exp | AllSimpleMeanDiffPooledVar | rand | ~1 | 0.06 | 30/500 | in band |
| lalonde_exp | AllSimpleWilcox | rand | ~. | 0.07 | 35/500 | in band |
| lalonde_exp | AllSimpleWilcox | rand | ~1 | 0.064 | 32/500 | in band |
| lalonde_exp | ContinLin | rand_score | ~. | 0.056 | 28/500 | in band |
| lalonde_exp | ContinLin | rand_score | ~1 | 0.058 | 29/500 | in band |
| lalonde_exp | ContinOLS | rand_score | ~. | 0.056 | 28/500 | in band |
| lalonde_exp | ContinOLS | rand_score | ~1 | 0.058 | 29/500 | in band |
| lalonde_exp | ContinQuantileRegr | rand_score | ~. | 0.052 | 26/500 | in band |
| lalonde_exp | ContinQuantileRegr | rand_score | ~1 | 0.064 | 32/500 | in band |
| lalonde_exp | ContinRobustRegr | rand_score | ~. | 0.05 | 25/500 | in band |
| lalonde_exp | ContinRobustRegr | rand_score | ~1 | 0.062 | 31/500 | in band |
| hnp_cbb | AllSimpleAverageDiff | rand | ~. | 0.042 | 21/500 | in band |
| hnp_cbb | AllSimpleAverageDiff | rand | ~1 | 0.036 | 18/500 | in band |
| hnp_cbb | AllSimpleMeanDiffPooledVar | rand | ~. | 0.042 | 21/500 | in band |
| hnp_cbb | AllSimpleMeanDiffPooledVar | rand | ~1 | 0.036 | 18/500 | in band |
| hnp_cbb | AllSimpleWilcox | rand | ~. | 0.024 | 12/500 | in band |
| hnp_cbb | AllSimpleWilcox | rand | ~1 | 0.026 | 13/500 | in band |
| hnp_cbb | CountHurdleNegBin | rand_score | ~. | 0.046 | 23/500 | in band |
| hnp_cbb | CountHurdleNegBin | rand_score | ~1 | 0.044 | 22/500 | in band |
| hnp_cbb | CountHurdlePoisson | rand_score | ~. | 0.05 | 25/500 | in band |
| hnp_cbb | CountHurdlePoisson | rand_score | ~1 | 0.044 | 22/500 | in band |
| hnp_cbb | CountNegBin | rand_score | ~. | 0.04 | 20/500 | in band |
| hnp_cbb | CountNegBin | rand_score | ~1 | 0.038 | 19/500 | in band |
| hnp_cbb | CountPoisson | rand_score | ~. | 0.048 | 24/500 | in band |
| hnp_cbb | CountPoisson | rand_score | ~1 | 0.038 | 19/500 | in band |
| hnp_cbb | CountQuasiPoisson | rand_score | ~. | 0.048 | 24/500 | in band |
| hnp_cbb | CountQuasiPoisson | rand_score | ~1 | 0.038 | 19/500 | in band |
| hnp_cbb | CountRobustPoisson | rand_score | ~. | 0.048 | 24/500 | in band |
| hnp_cbb | CountRobustPoisson | rand_score | ~1 | 0.038 | 19/500 | in band |
| hnp_cbb | CountZeroInflatedNegBin | rand_score | ~. | 0.038 | 19/500 | in band |
| hnp_cbb | CountZeroInflatedNegBin | rand_score | ~1 | 0.038 | 19/500 | in band |
| hnp_cbb | CountZeroInflatedPoisson | rand_score | ~. | 0.05 | 25/500 | in band |
| hnp_cbb | CountZeroInflatedPoisson | rand_score | ~1 | 0.044 | 22/500 | in band |
| PowderyMildew | AllSimpleAverageDiff | rand | ~. | 0.048 | 24/500 | in band |
| PowderyMildew | AllSimpleAverageDiff | rand | ~1 | 0.05 | 25/500 | in band |
| PowderyMildew | AllSimpleMeanDiffPooledVar | rand | ~. | 0.048 | 24/500 | in band |
| PowderyMildew | AllSimpleMeanDiffPooledVar | rand | ~1 | 0.05 | 25/500 | in band |
| PowderyMildew | AllSimpleWilcox | rand | ~. | 0.05 | 25/500 | in band |
| PowderyMildew | AllSimpleWilcox | rand | ~1 | 0.054 | 27/500 | in band |
| PowderyMildew | PropBetaRegr | rand_score | ~. | 0.046 | 23/500 | in band |
| PowderyMildew | PropBetaRegr | rand_score | ~1 | 0.052 | 26/500 | in band |
| PowderyMildew | PropFractionalLogit | rand_score | ~. | 0.046 | 23/500 | in band |
| PowderyMildew | PropFractionalLogit | rand_score | ~1 | 0.052 | 26/500 | in band |
| PowderyMildew | PropGCompMeanDiff | rand_score | ~. | 0.046 | 23/500 | in band |
| PowderyMildew | PropGCompMeanDiff | rand_score | ~1 | 0.052 | 26/500 | in band |
| PowderyMildew | PropQuantileRegr | rand_score | ~. | 0.028 | 14/500 | in band |
| PowderyMildew | PropQuantileRegr | rand_score | ~1 | 0.036 | 18/500 | in band |
| PowderyMildew | PropZeroOneInflatedBetaRegr | rand_score | ~. | 0.046 | 23/500 | in band |
| PowderyMildew | PropZeroOneInflatedBetaRegr | rand_score | ~1 | 0.052 | 26/500 | in band |
| cgd | AllSimpleAverageDiff | rand | ~. | 0.026 | 13/500 | in band |
| cgd | AllSimpleAverageDiff | rand | ~1 | 0.022 | 11/500 | in band |
| cgd | SurvivalCoxPHRegr | rand_score | ~. | 0.038 | 19/500 | in band |
| cgd | SurvivalCoxPHRegr | rand_score | ~1 | 0.036 | 18/500 | in band |
| cgd | SurvivalGehanWilcox | rand | ~. | 0.034 | 17/500 | in band |
| cgd | SurvivalGehanWilcox | rand | ~1 | 0.034 | 17/500 | in band |
| cgd | SurvivalLogRank | rand | ~. | 0.032 | 16/500 | in band |
| cgd | SurvivalLogRank | rand | ~1 | 0.036 | 18/500 | in band |
| cgd | SurvivalRestrictedMeanDiff | rand | ~. | 0.038 | 19/500 | in band |
| cgd | SurvivalRestrictedMeanDiff | rand | ~1 | 0.038 | 19/500 | in band |
| cgd | SurvivalStratCoxPHRegr | rand_score | ~. | 0.04 | 20/500 | in band |
| cgd | SurvivalStratCoxPHRegr | rand_score | ~1 | 0.036 | 18/500 | in band |
| cgd | SurvivalWeibullRegr | rand_score | ~. | 0.034 | 17/500 | in band |
| cgd | SurvivalWeibullRegr | rand_score | ~1 | 0.032 | 16/500 | in band |
| strep_tb | AllSimpleAverageDiff | rand | ~. | 0.05 | 25/500 | in band |
| strep_tb | AllSimpleAverageDiff | rand | ~1 | 0.054 | 27/500 | in band |
| strep_tb | AllSimpleMeanDiffPooledVar | rand | ~. | 0.05 | 25/500 | in band |
| strep_tb | AllSimpleMeanDiffPooledVar | rand | ~1 | 0.054 | 27/500 | in band |
| strep_tb | AllSimpleWilcox | rand | ~. | 0 | 0/500 | conservative |
| strep_tb | AllSimpleWilcox | rand | ~1 | 0 | 0/500 | conservative |
| strep_tb | OrdinalAdjCatLogitRegr | rand_score | ~. | 0.058 | 29/500 | in band |
| strep_tb | OrdinalAdjCatLogitRegr | rand_score | ~1 | 0.05 | 25/500 | in band |
| strep_tb | OrdinalCauchitRegr | rand_score | ~. | 0.05 | 25/500 | in band |
| strep_tb | OrdinalCauchitRegr | rand_score | ~1 | 0.056 | 28/500 | in band |
| strep_tb | OrdinalCloglogRegr | rand_score | ~. | 0.054 | 27/500 | in band |
| strep_tb | OrdinalCloglogRegr | rand_score | ~1 | 0.05 | 25/500 | in band |
| strep_tb | OrdinalContRatioRegr | rand_score | ~. | 0.06 | 30/500 | in band |
| strep_tb | OrdinalContRatioRegr | rand_score | ~1 | 0.052 | 26/500 | in band |
| strep_tb | OrdinalGCompMeanDiff | rand_score | ~. | 0.052 | 26/500 | in band |
| strep_tb | OrdinalGCompMeanDiff | rand_score | ~1 | 0.05 | 25/500 | in band |
| strep_tb | OrdinalJonckheereTerpstraTest | rand | ~. | 0.056 | 28/500 | in band |
| strep_tb | OrdinalJonckheereTerpstraTest | rand | ~1 | 0.048 | 24/500 | in band |
| strep_tb | OrdinalOrderedProbitRegr | rand_score | ~. | 0.052 | 26/500 | in band |
| strep_tb | OrdinalOrderedProbitRegr | rand_score | ~1 | 0.048 | 24/500 | in band |
| strep_tb | OrdinalPartialProportionalOddsRegr | rand_score | ~. | 0.052 | 26/500 | in band |
| strep_tb | OrdinalPartialProportionalOddsRegr | rand_score | ~1 | 0.05 | 25/500 | in band |
| strep_tb | OrdinalPropOddsRegr | rand_score | ~. | 0.052 | 26/500 | in band |
| strep_tb | OrdinalPropOddsRegr | rand_score | ~1 | 0.05 | 25/500 | in band |
| strep_tb | OrdinalRidit | rand | ~. | 0.056 | 28/500 | in band |
| strep_tb | OrdinalRidit | rand | ~1 | 0.048 | 24/500 | in band |
| strep_tb | OrdinalStereotypeLogitRegr | rand_score | ~. | 0.054 | 27/500 | in band |

How the wave works: [`README_real_null.md`](https://github.com/kapelner/EDI/blob/main/R/package_tests/calibration/README_real_null.md).

[← Campaign 2026-12-14-b0c41456 summary](README.md)
