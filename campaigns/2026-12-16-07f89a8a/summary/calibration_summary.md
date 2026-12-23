## EDI calibration study, campaign 2026-12-16-07f89a8a

Progress: 13720500 of 13720500 replicates (100%) after wave 28; 20018 of 20018 cells complete, 0 abandoned.

38451 null cells and 76494 power cells have results; 132905 of the plan's 137911 tests (null size and coverage, coverage of the true estimand at the power effects) have a p-value from a completed cell. Two-stage gate: Benjamini-Hochberg q < 0.05 over all 137911 tests of the plan on the screening replicates (a test enters with its p-value when its cell's screening replicates are all in and counts as p = 1 until then, so a flag is never withdrawn; only "not flagged" is provisional) flags **122** test(s); each flagged test is re-run on fresh replicates and fails only if those alone reject at 0.01 / 137911, fixed in advance, so a confirmed failure is final when it is made.

Confirmation: 95 confirmed failing, 0 pending, 0 could not be confirmed (counted as failing), 27 cleared. Failing null cells: **39**.

Levels (TODO-200): finite-sample procedures 0.05 / 0.95; asymptotic ones 0.05 + c n_eff^-a up to a cap of 0.1 reached at n_eff = 50 (a = the registry's expected order; rule `rate` below the cap, `cap` at it); unknown order: the cap below the campaign's largest n; a `slower` convergence verdict is held to the nominal level at the cell's largest n (`rate check`). Null cells by rule (size): accepted 642, cap 8811, finite 9932, mismatch 1320, rate 12690, rate_check 175, unknown 4881.

770 design-mismatch null cell(s) are conservative (expected: model SE ignores the design); reported, never failed.

Real-data null (v1.1.0-TODO-271): 369 cell(s) on 6 real outcome(s), 2 failing (provisional until the campaign completes); randomization-test exactness: 93 checked, 0 anticonservative, 2 conservative. See the Real-data null page.

Low-yield cells (finite p-values, or finite CIs, in fewer than 0.5 of the replicates; at least 30 replicates): **1684** (reported, not gated).

| response | design | class | procedure | formula | n | n_eff | order (basis) | size | coverage | finite | accepted | note |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| incidence | SeqOneByOne:KK14 | IncidKKCondLogitOneLik | gradient | ~. | 50 | 25 (proxy) | 1 (assumed_default) | 0.145 **FAIL** (level 0.1, cap) | 0.913 (level 0.9, cap) | 998/1000 |  |  |
| count | Fixed:Blocking | CountHurdleNegBin | gradient | ~. | 200 | 200 (proxy) | 1 (assumed_default) | 0.115 **FAIL** (level 0.0625, rate) | 0.953 (level 0.938, rate) | 528/1000 |  |  |
| count | Fixed:Blocking@0.2 | CountHurdleNegBin | gradient | ~. | 200 | 200 (proxy) | 1 (assumed_default) | 0.116 **FAIL** (level 0.0625, rate) | 0.941 (level 0.938, rate) | 538/1000 |  |  |
| count | Fixed:OptimalBlocks | CountHurdleNegBin | gradient | ~. | 200 | 200 (proxy) | 1 (assumed_default) | 0.115 **FAIL** (level 0.0625, rate) | 0.963 (level 0.938, rate) | 509/1000 |  |  |
| count | SeqOneByOne:iBCRD | CountHurdleNegBin | gradient | ~. | 200 | 200 (proxy) | 1 (assumed_default) | 0.114 **FAIL** (level 0.0625, rate) | 0.937 (level 0.938, rate) | 509/1000 |  |  |
| count | SeqOneByOne:KK14 | CountHurdleNegBin | gradient | ~. | 200 | 200 (proxy) | 1 (assumed_default) | 0.11 **FAIL** (level 0.0625, rate) | 0.962 (level 0.938, rate) | 526/1000 |  |  |
| count | SeqOneByOne:KK21 | CountHurdleNegBin | gradient | ~. | 200 | 200 (proxy) | 1 (assumed_default) | 0.125 **FAIL** (level 0.0625, rate) | 0.939 (level 0.938, rate) | 509/1000 |  |  |
| count | SeqOneByOne:RandomBlockSize@0.2 | CountHurdleNegBin | gradient | ~. | 200 | 200 (proxy) | 1 (assumed_default) | 0.117 **FAIL** (level 0.0625, rate) | 0.949 (level 0.938, rate) | 530/1000 |  |  |
| count | SeqOneByOne:SPBR | CountHurdleNegBin | gradient | ~. | 200 | 200 (proxy) | 1 (assumed_default) | 0.115 **FAIL** (level 0.0625, rate) | 0.948 (level 0.938, rate) | 504/1000 |  |  |
| count | Fixed:GreedyDOptimal@0.2 | CountHurdleNegBin | gradient | ~. | 1000 | 1000 (proxy) | 1 (assumed_default) | 0.0959 **FAIL** (level 0.05, rate check) | 0.936 (level 0.948, rate) | 534/1000 |  |  |
| count | SeqOneByOne:iBCRD | CountZeroInflatedNegBin | gradient | ~. | 50 | 50 | unknown | 0.134 (level 0.175, accepted) | 0.846 **FAIL** (level 0.9, unknown) | 976/1000 | size | rate unknown: open a TODO to establish it |
| count | SeqOneByOne:KK14 | CountZeroInflatedNegBin | gradient | ~. | 50 | 50 | unknown | 0.127 (level 0.17, accepted) | 0.857 **FAIL** (level 0.9, unknown) | 977/1000 | size | rate unknown: open a TODO to establish it |
| count | SeqOneByOne:SPBR | CountZeroInflatedNegBin | gradient | ~. | 50 | 50 | unknown | 0.116 (level 0.175, accepted) | 0.853 **FAIL** (level 0.9, unknown) | 978/1000 | size | rate unknown: open a TODO to establish it |
| count | Fixed:Bernoulli | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | 50 | unknown | 0.151 (level 0.185, accepted) | 0.847 **FAIL** (level 0.9, unknown) | 986/1000 | size | rate unknown: open a TODO to establish it |
| count | Fixed:Bernoulli@0.2 | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | 10 | unknown | 0.133 (level 0.175, accepted) | 0.857 **FAIL** (level 0.9, unknown) | 982/1000 | size | rate unknown: open a TODO to establish it |
| count | Fixed:BinaryMatch | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | 50 | unknown | 0.167 (level 0.19, accepted) | 0.836 **FAIL** (level 0.9, unknown) | 978/1000 | size | rate unknown: open a TODO to establish it |
| count | Fixed:Blocking | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | 50 | unknown | 0.149 (level 0.18, accepted) | 0.844 **FAIL** (level 0.9, unknown) | 979/1000 | size | rate unknown: open a TODO to establish it |
| count | Fixed:Greedy | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | 50 | unknown | 0.155 (level 0.18, accepted) | 0.842 **FAIL** (level 0.9, unknown) | 980/1000 | size | rate unknown: open a TODO to establish it |
| count | Fixed:GreedyDOptimal | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | 50 | unknown | 0.155 (level 0.18, accepted) | 0.842 **FAIL** (level 0.9, unknown) | 980/1000 | size | rate unknown: open a TODO to establish it |
| count | Fixed:iBCRD | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | 50 | unknown | 0.142 (level 0.18, accepted) | 0.848 **FAIL** (level 0.9, unknown) | 977/1000 | size | rate unknown: open a TODO to establish it |
| count | Fixed:Optimal | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | 50 | unknown | 0.143 (level 0.175, accepted) | 0.844 **FAIL** (level 0.9, unknown) | 986/1000 | size | rate unknown: open a TODO to establish it |
| count | Fixed:Optimal@0.2 | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | 10 | unknown | 0.141 (level 0.19, accepted) | 0.848 **FAIL** (level 0.9, unknown) | 971/1000 | size | rate unknown: open a TODO to establish it |
| count | Fixed:OptimalBlocks@0.2 | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | 10 | unknown | 0.143 **FAIL** (level 0.1, unknown) | 0.864 (level 0.9, unknown) | 982/1000 |  | rate unknown: open a TODO to establish it |
| count | Fixed:OptimalBlocks | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | 50 | unknown | 0.133 (level 0.19, accepted) | 0.851 **FAIL** (level 0.9, unknown) | 984/1000 | size | rate unknown: open a TODO to establish it |
| count | Fixed:Rerandomization | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | 50 | unknown | 0.135 (level 0.19, accepted) | 0.857 **FAIL** (level 0.9, unknown) | 989/1000 | size | rate unknown: open a TODO to establish it |
| count | Fixed:Rerandomization@0.2 | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | 10 | unknown | 0.155 (level 0.16, accepted) | 0.831 **FAIL** (level 0.9, unknown) | 986/1000 | size | rate unknown: open a TODO to establish it |
| count | SeqOneByOne:Atkinson | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | 50 | unknown | 0.15 (level 0.18, accepted) | 0.838 **FAIL** (level 0.9, unknown) | 986/1000 | size | rate unknown: open a TODO to establish it |
| count | SeqOneByOne:Bernoulli@0.2 | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | 10 | unknown | 0.144 (level 0.17, accepted) | 0.852 **FAIL** (level 0.9, unknown) | 980/1000 | size | rate unknown: open a TODO to establish it |
| count | SeqOneByOne:iBCRD | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | 50 | unknown | 0.154 (level 0.175, accepted) | 0.84 **FAIL** (level 0.9, unknown) | 976/1000 | size | rate unknown: open a TODO to establish it |
| count | SeqOneByOne:KK14 | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | 50 | unknown | 0.156 **FAIL** (level 0.1, unknown) | 0.839 **FAIL** (level 0.9, unknown) | 977/1000 |  | rate unknown: open a TODO to establish it |
| count | SeqOneByOne:KK21stepwise | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | 50 | unknown | 0.155 (level 0.195, accepted) | 0.838 **FAIL** (level 0.9, unknown) | 979/1000 | size | rate unknown: open a TODO to establish it |
| count | SeqOneByOne:RandomBlockSize | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | 50 | unknown | 0.156 (level 0.175, accepted) | 0.835 **FAIL** (level 0.9, unknown) | 986/1000 | size | rate unknown: open a TODO to establish it |
| count | SeqOneByOne:SPBR | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | 50 | unknown | 0.135 (level 0.1, unknown) | 0.858 **FAIL** (level 0.9, unknown) | 978/1000 |  | rate unknown: open a TODO to establish it |
| count | SeqOneByOne:Urn | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | 50 | unknown | 0.148 **FAIL** (level 0.1, unknown) | 0.851 **FAIL** (level 0.9, unknown) | 981/1000 |  | rate unknown: open a TODO to establish it |
| count | SeqOneByOne:iBCRD | CountZeroInflatedNegBin | score | ~1 | 50 | 50 | unknown | 0.14 **FAIL** (level 0.1, unknown) | 0.864 (level 0.9, unknown) | 1000/1000 |  | rate unknown: open a TODO to establish it |
| count | SeqOneByOne:Bernoulli@0.2 | CountZeroInflatedNegBin | wald | ~1 | 50 | 10 | unknown | 0.146 **FAIL** (level 0.1, unknown) | 0.854 **FAIL** (level 0.9, unknown) | 1000/1000 |  | rate unknown: open a TODO to establish it |
| count | Fixed:OptimalBlocks@0.2 | CountZeroInflatedPoisson | gradient | ~1 | 50 | 10 | unknown | 0.163 **FAIL** (level 0.1, unknown) | 0.838 **FAIL** (level 0.9, unknown) | 1000/1000 |  | rate unknown: open a TODO to establish it |
| survival | Fixed:iBCRD@0.2 | SurvivalRestrictedMeanDiff | rand | ~. | 50 | 50 | Inf (theory) | 0.08 **FAIL** (level 0.05, finite) |  (level 0.95, finite) | 1000/1000 |  |  |
| survival | Fixed:iBCRD@0.2 | SurvivalRestrictedMeanDiff | rand | ~1 | 50 | 50 | Inf (theory) | 0.08 **FAIL** (level 0.05, finite) |  (level 0.95, finite) | 1000/1000 |  |  |

### Real-data null (re-randomization)

Real covariates and outcomes from CRAN-hosted trials; the assignment is redrawn from the design named in the unit's label, independently of them, so the treatment has no effect on anyone and every test of a zero effect should reject at its nominal rate. Same levels and two-stage gate as the simulated null; the randomization tests (redrawn from the same design) must also sit in the binomial band around 0.05 (two one-sided exact tests at 0.01 / 93; only the anticonservative side fails, a conservative cell is reported). All cells: `real_null_summary.csv`.

| dataset | response | redraw design | n | classes | cells | replicates | median size | size > 0.10 | failing |
|---|---|---|---|---|---|---|---|---|---|
| lalonde_exp | continuous | Fixed:Bernoulli | 445 | 7 | 40 | 500 | 0.06 | 0 | 0 |
| indo_rct | incidence | Fixed:Bernoulli | 602 | 14 | 52 | 500 | 0.056 | 0 | 0 |
| hnp_cbb | count | Fixed:Bernoulli | 192 | 11 | 80 | 500 | 0.054 | 13 | 2 |
| PowderyMildew | proportion | Fixed:Bernoulli | 60 | 8 | 44 | 500 | 0.05 | 0 | 0 |
| cgd | survival | Fixed:Blocking | 128 | 9 | 58 | 500 | 0.034 | 0 | 0 |
| strep_tb | ordinal | Fixed:Bernoulli | 107 | 14 | 95 | 500 | 0.052 | 1 | 0 |

Failing real-data cells: **2**.

| dataset | response | class | procedure | formula | n | size | coverage | exactness | finite | accepted | note |
|---|---|---|---|---|---|---|---|---|---|---|---|
| hnp_cbb | count | CountZeroInflatedPoisson | gradient | ~. | 192 | 0.836 **FAIL** (level 0.1, unknown) | 0.164 **FAIL** (level 0.9, unknown) |  | 500/500 |  | rate unknown: open a TODO to establish it |
| hnp_cbb | count | CountZeroInflatedPoisson | gradient | ~1 | 192 | 0.872 **FAIL** (level 0.1, unknown) | 0.128 **FAIL** (level 0.9, unknown) |  | 500/500 |  | rate unknown: open a TODO to establish it |

Exactness check (randomization tests):

| dataset | class | procedure | formula | size | rejections | verdict |
|---|---|---|---|---|---|---|
| lalonde_exp | AllSimpleAverageDiff | rand | ~. | 0.062 | 31/500 | in band |
| lalonde_exp | AllSimpleAverageDiff | rand | ~1 | 0.062 | 31/500 | in band |
| lalonde_exp | AllSimpleMeanDiffPooledVar | rand | ~. | 0.062 | 31/500 | in band |
| lalonde_exp | AllSimpleMeanDiffPooledVar | rand | ~1 | 0.062 | 31/500 | in band |
| lalonde_exp | AllSimpleWilcox | rand | ~. | 0.064 | 32/500 | in band |
| lalonde_exp | AllSimpleWilcox | rand | ~1 | 0.064 | 32/500 | in band |
| lalonde_exp | ContinLin | rand_score | ~. | 0.064 | 32/500 | in band |
| lalonde_exp | ContinLin | rand_score | ~1 | 0.06 | 30/500 | in band |
| lalonde_exp | ContinOLS | rand_score | ~. | 0.064 | 32/500 | in band |
| lalonde_exp | ContinOLS | rand_score | ~1 | 0.06 | 30/500 | in band |
| lalonde_exp | ContinQuantileRegr | rand_score | ~. | 0.05 | 25/500 | in band |
| lalonde_exp | ContinQuantileRegr | rand_score | ~1 | 0.064 | 32/500 | in band |
| lalonde_exp | ContinRobustRegr | rand_score | ~. | 0.06 | 30/500 | in band |
| lalonde_exp | ContinRobustRegr | rand_score | ~1 | 0.06 | 30/500 | in band |
| hnp_cbb | AllSimpleAverageDiff | rand | ~. | 0.038 | 19/500 | in band |
| hnp_cbb | AllSimpleAverageDiff | rand | ~1 | 0.038 | 19/500 | in band |
| hnp_cbb | AllSimpleMeanDiffPooledVar | rand | ~. | 0.038 | 19/500 | in band |
| hnp_cbb | AllSimpleMeanDiffPooledVar | rand | ~1 | 0.038 | 19/500 | in band |
| hnp_cbb | AllSimpleWilcox | rand | ~. | 0.024 | 12/500 | in band |
| hnp_cbb | AllSimpleWilcox | rand | ~1 | 0.024 | 12/500 | in band |
| hnp_cbb | CountHurdleNegBin | rand_score | ~. | 0.04 | 20/500 | in band |
| hnp_cbb | CountHurdleNegBin | rand_score | ~1 | 0.05 | 25/500 | in band |
| hnp_cbb | CountHurdlePoisson | rand_score | ~. | 0.05 | 25/500 | in band |
| hnp_cbb | CountHurdlePoisson | rand_score | ~1 | 0.05 | 25/500 | in band |
| hnp_cbb | CountNegBin | rand_score | ~. | 0.038 | 19/500 | in band |
| hnp_cbb | CountNegBin | rand_score | ~1 | 0.05 | 25/500 | in band |
| hnp_cbb | CountPoisson | rand_score | ~. | 0.048 | 24/500 | in band |
| hnp_cbb | CountPoisson | rand_score | ~1 | 0.05 | 25/500 | in band |
| hnp_cbb | CountQuasiPoisson | rand_score | ~. | 0.048 | 24/500 | in band |
| hnp_cbb | CountQuasiPoisson | rand_score | ~1 | 0.05 | 25/500 | in band |
| hnp_cbb | CountRobustPoisson | rand_score | ~. | 0.048 | 24/500 | in band |
| hnp_cbb | CountRobustPoisson | rand_score | ~1 | 0.05 | 25/500 | in band |
| hnp_cbb | CountZeroInflatedNegBin | rand_score | ~. | 0.04 | 20/500 | in band |
| hnp_cbb | CountZeroInflatedNegBin | rand_score | ~1 | 0.05 | 25/500 | in band |
| hnp_cbb | CountZeroInflatedPoisson | rand_score | ~. | 0.05 | 25/500 | in band |
| hnp_cbb | CountZeroInflatedPoisson | rand_score | ~1 | 0.05 | 25/500 | in band |
| PowderyMildew | AllSimpleAverageDiff | rand | ~. | 0.05 | 25/500 | in band |
| PowderyMildew | AllSimpleAverageDiff | rand | ~1 | 0.05 | 25/500 | in band |
| PowderyMildew | AllSimpleMeanDiffPooledVar | rand | ~. | 0.05 | 25/500 | in band |
| PowderyMildew | AllSimpleMeanDiffPooledVar | rand | ~1 | 0.05 | 25/500 | in band |
| PowderyMildew | AllSimpleWilcox | rand | ~. | 0.048 | 24/500 | in band |
| PowderyMildew | AllSimpleWilcox | rand | ~1 | 0.048 | 24/500 | in band |
| PowderyMildew | PropBetaRegr | rand_score | ~. | 0.05 | 25/500 | in band |
| PowderyMildew | PropBetaRegr | rand_score | ~1 | 0.048 | 24/500 | in band |
| PowderyMildew | PropFractionalLogit | rand_score | ~. | 0.048 | 24/500 | in band |
| PowderyMildew | PropFractionalLogit | rand_score | ~1 | 0.056 | 28/500 | in band |
| PowderyMildew | PropGCompMeanDiff | rand_score | ~. | 0.048 | 24/500 | in band |
| PowderyMildew | PropGCompMeanDiff | rand_score | ~1 | 0.056 | 28/500 | in band |
| PowderyMildew | PropQuantileRegr | rand_score | ~. | 0.028 | 14/500 | in band |
| PowderyMildew | PropQuantileRegr | rand_score | ~1 | 0.04 | 20/500 | in band |
| PowderyMildew | PropZeroOneInflatedBetaRegr | rand_score | ~. | 0.05 | 25/500 | in band |
| PowderyMildew | PropZeroOneInflatedBetaRegr | rand_score | ~1 | 0.048 | 24/500 | in band |
| cgd | AllSimpleAverageDiff | rand | ~. | 0.028 | 14/500 | in band |
| cgd | AllSimpleAverageDiff | rand | ~1 | 0.028 | 14/500 | in band |
| cgd | SurvivalCoxPHRegr | rand_score | ~. | 0.036 | 18/500 | in band |
| cgd | SurvivalCoxPHRegr | rand_score | ~1 | 0.026 | 13/500 | in band |
| cgd | SurvivalGehanWilcox | rand | ~. | 0.034 | 17/500 | in band |
| cgd | SurvivalGehanWilcox | rand | ~1 | 0.034 | 17/500 | in band |
| cgd | SurvivalLogRank | rand | ~. | 0.03 | 15/500 | in band |
| cgd | SurvivalLogRank | rand | ~1 | 0.03 | 15/500 | in band |
| cgd | SurvivalRestrictedMeanDiff | rand | ~. | 0.03 | 15/500 | in band |
| cgd | SurvivalRestrictedMeanDiff | rand | ~1 | 0.03 | 15/500 | in band |
| cgd | SurvivalStratCoxPHRegr | rand_score | ~. | 0.038 | 19/500 | in band |
| cgd | SurvivalStratCoxPHRegr | rand_score | ~1 | 0.026 | 13/500 | in band |
| cgd | SurvivalWeibullRegr | rand_score | ~. | 0.034 | 17/500 | in band |
| cgd | SurvivalWeibullRegr | rand_score | ~1 | 0.028 | 14/500 | in band |
| strep_tb | AllSimpleAverageDiff | rand | ~. | 0.05 | 25/500 | in band |
| strep_tb | AllSimpleAverageDiff | rand | ~1 | 0.05 | 25/500 | in band |
| strep_tb | AllSimpleMeanDiffPooledVar | rand | ~. | 0.05 | 25/500 | in band |
| strep_tb | AllSimpleMeanDiffPooledVar | rand | ~1 | 0.05 | 25/500 | in band |
| strep_tb | AllSimpleWilcox | rand | ~. | 0 | 0/500 | conservative |
| strep_tb | AllSimpleWilcox | rand | ~1 | 0 | 0/500 | conservative |
| strep_tb | OrdinalAdjCatLogitRegr | rand_score | ~. | 0.062 | 31/500 | in band |
| strep_tb | OrdinalAdjCatLogitRegr | rand_score | ~1 | 0.048 | 24/500 | in band |
| strep_tb | OrdinalCauchitRegr | rand_score | ~. | 0.054 | 27/500 | in band |
| strep_tb | OrdinalCauchitRegr | rand_score | ~1 | 0.056 | 28/500 | in band |
| strep_tb | OrdinalCloglogRegr | rand_score | ~. | 0.062 | 31/500 | in band |
| strep_tb | OrdinalCloglogRegr | rand_score | ~1 | 0.05 | 25/500 | in band |
| strep_tb | OrdinalContRatioRegr | rand_score | ~. | 0.058 | 29/500 | in band |
| strep_tb | OrdinalContRatioRegr | rand_score | ~1 | 0.05 | 25/500 | in band |
| strep_tb | OrdinalGCompMeanDiff | rand_score | ~. | 0.054 | 27/500 | in band |
| strep_tb | OrdinalGCompMeanDiff | rand_score | ~1 | 0.048 | 24/500 | in band |
| strep_tb | OrdinalJonckheereTerpstraTest | rand | ~. | 0.048 | 24/500 | in band |
| strep_tb | OrdinalJonckheereTerpstraTest | rand | ~1 | 0.048 | 24/500 | in band |
| strep_tb | OrdinalOrderedProbitRegr | rand_score | ~. | 0.054 | 27/500 | in band |
| strep_tb | OrdinalOrderedProbitRegr | rand_score | ~1 | 0.046 | 23/500 | in band |
| strep_tb | OrdinalPartialProportionalOddsRegr | rand_score | ~. | 0.054 | 27/500 | in band |
| strep_tb | OrdinalPartialProportionalOddsRegr | rand_score | ~1 | 0.048 | 24/500 | in band |
| strep_tb | OrdinalPropOddsRegr | rand_score | ~. | 0.054 | 27/500 | in band |
| strep_tb | OrdinalPropOddsRegr | rand_score | ~1 | 0.048 | 24/500 | in band |
| strep_tb | OrdinalRidit | rand | ~. | 0.048 | 24/500 | in band |
| strep_tb | OrdinalRidit | rand | ~1 | 0.048 | 24/500 | in band |
| strep_tb | OrdinalStereotypeLogitRegr | rand_score | ~. | 0.052 | 26/500 | in band |

### Low yield (reported, not gated)

1684 cell(s) with at least 30 replicates have a finite p-value, or (null cells of a procedure with a CI) a finite CI, in fewer than 0.5 of their replicates (`low_yield_summary.csv`). The size / coverage tests use only the finite results, so these cells are mostly untested: a class that stops producing results shows up here.

| response | design | class | procedure | formula | n | effect | replicates | finite p | finite CI | low |
|---|---|---|---|---|---|---|---|---|---|---|
| continuous | real:lalonde_exp:DesignFixedBernoulli | ContinLin | gradient | ~. | 445 | real_null | 500 | 1 | 0 | CI |
| continuous | real:lalonde_exp:DesignFixedBernoulli | ContinLin | gradient | ~1 | 445 | real_null | 500 | 1 | 0 | CI |
| continuous | real:lalonde_exp:DesignFixedBernoulli | ContinLin | lik_ratio | ~. | 445 | real_null | 500 | 1 | 0 | CI |
| continuous | real:lalonde_exp:DesignFixedBernoulli | ContinLin | lik_ratio | ~1 | 445 | real_null | 500 | 1 | 0 | CI |
| continuous | real:lalonde_exp:DesignFixedBernoulli | ContinLin | score | ~. | 445 | real_null | 500 | 1 | 0 | CI |
| continuous | real:lalonde_exp:DesignFixedBernoulli | ContinLin | score | ~1 | 445 | real_null | 500 | 1 | 0 | CI |
| continuous | real:lalonde_exp:DesignFixedBernoulli | ContinOLS | gradient | ~. | 445 | real_null | 500 | 1 | 0 | CI |
| continuous | real:lalonde_exp:DesignFixedBernoulli | ContinOLS | gradient | ~1 | 445 | real_null | 500 | 1 | 0 | CI |
| continuous | real:lalonde_exp:DesignFixedBernoulli | ContinOLS | lik_ratio | ~. | 445 | real_null | 500 | 1 | 0 | CI |
| continuous | real:lalonde_exp:DesignFixedBernoulli | ContinOLS | lik_ratio | ~1 | 445 | real_null | 500 | 1 | 0 | CI |
| continuous | real:lalonde_exp:DesignFixedBernoulli | ContinOLS | score | ~. | 445 | real_null | 500 | 1 | 0 | CI |
| continuous | real:lalonde_exp:DesignFixedBernoulli | ContinOLS | score | ~1 | 445 | real_null | 500 | 1 | 0 | CI |
| incidence | real:indo_rct:DesignFixedBernoulli | IncidBinomialIdentityRiskDiff | wald | ~. | 602 | real_null | 500 | 0 | 0 | p-value and CI |
| incidence | Fixed:Bernoulli | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | 1000 | 0.24 | 0.24 | p-value and CI |
| incidence | Fixed:Bernoulli@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | 1000 | 0.22 | 0.22 | p-value and CI |
| incidence | Fixed:BinaryMatch | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | 1000 | 0.23 | 0.23 | p-value and CI |
| incidence | Fixed:Blocking | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | 1000 | 0.23 | 0.23 | p-value and CI |
| incidence | Fixed:Blocking@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | 1000 | 0.22 | 0.22 | p-value and CI |
| incidence | Fixed:Greedy | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | 1000 | 0.23 | 0.23 | p-value and CI |
| incidence | Fixed:Greedy@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | 1000 | 0.24 | 0.24 | p-value and CI |
| incidence | Fixed:GreedyDOptimal | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | 1000 | 0.23 | 0.23 | p-value and CI |
| incidence | Fixed:GreedyDOptimal@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | 1000 | 0.24 | 0.24 | p-value and CI |
| incidence | Fixed:iBCRD | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | 1000 | 0.23 | 0.23 | p-value and CI |
| incidence | Fixed:iBCRD@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | 1000 | 0.23 | 0.23 | p-value and CI |
| incidence | Fixed:Optimal | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | 1000 | 0.23 | 0.23 | p-value and CI |
| incidence | Fixed:Optimal@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | 1000 | 0.24 | 0.24 | p-value and CI |
| incidence | Fixed:OptimalBlocks | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | 1000 | 0.24 | 0.24 | p-value and CI |
| incidence | Fixed:OptimalBlocks@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | 1000 | 0.22 | 0.22 | p-value and CI |
| incidence | Fixed:Rerandomization | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | 1000 | 0.23 | 0.23 | p-value and CI |
| incidence | Fixed:Rerandomization@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | 1000 | 0.23 | 0.23 | p-value and CI |
| incidence | SeqOneByOne:Atkinson | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | 1000 | 0.22 | 0.22 | p-value and CI |
| incidence | SeqOneByOne:Bernoulli | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | 1000 | 0.24 | 0.24 | p-value and CI |
| incidence | SeqOneByOne:Bernoulli@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | 1000 | 0.21 | 0.21 | p-value and CI |
| incidence | SeqOneByOne:Efron | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | 1000 | 0.25 | 0.25 | p-value and CI |
| incidence | SeqOneByOne:iBCRD | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | 1000 | 0.23 | 0.23 | p-value and CI |
| incidence | SeqOneByOne:iBCRD@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | 1000 | 0.22 | 0.22 | p-value and CI |
| incidence | SeqOneByOne:KK14 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | 1000 | 0.24 | 0.24 | p-value and CI |
| incidence | SeqOneByOne:KK21 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | 1000 | 0.23 | 0.23 | p-value and CI |
| incidence | SeqOneByOne:KK21stepwise | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | 1000 | 0.25 | 0.25 | p-value and CI |
| incidence | SeqOneByOne:PocockSimon | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | 1000 | 0.24 | 0.24 | p-value and CI |
| incidence | SeqOneByOne:RandomBlockSize | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | 1000 | 0.24 | 0.24 | p-value and CI |
| incidence | SeqOneByOne:RandomBlockSize@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | 1000 | 0.22 | 0.22 | p-value and CI |
| incidence | SeqOneByOne:SPBR | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | 1000 | 0.23 | 0.23 | p-value and CI |
| incidence | SeqOneByOne:SPBR@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | 1000 | 0.21 | 0.21 | p-value and CI |
| incidence | SeqOneByOne:Urn | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | 1000 | 0.24 | 0.24 | p-value and CI |
| incidence | Fixed:MatchingGreedyPairSwitching | IncidBinomialIdentityRiskDiff | wald | ~. | 52 | null | 1000 | 0.28 | 0.28 | p-value and CI |
| incidence | Fixed:Bernoulli | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power20 | 500 | 0.33 |  | p-value |
| incidence | Fixed:Bernoulli@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power20 | 500 | 0.28 |  | p-value |
| incidence | Fixed:BinaryMatch | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power20 | 500 | 0.33 |  | p-value |
| incidence | Fixed:Blocking | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power20 | 500 | 0.35 |  | p-value |
| incidence | Fixed:Blocking@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power20 | 500 | 0.3 |  | p-value |
| incidence | Fixed:Greedy | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power20 | 500 | 0.37 |  | p-value |
| incidence | Fixed:Greedy@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power20 | 500 | 0.33 |  | p-value |
| incidence | Fixed:GreedyDOptimal | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power20 | 500 | 0.37 |  | p-value |
| incidence | Fixed:GreedyDOptimal@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power20 | 500 | 0.33 |  | p-value |
| incidence | Fixed:iBCRD | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power20 | 500 | 0.36 |  | p-value |
| incidence | Fixed:iBCRD@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power20 | 500 | 0.28 |  | p-value |
| incidence | Fixed:Optimal | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power20 | 500 | 0.34 |  | p-value |
| incidence | Fixed:Optimal@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power20 | 500 | 0.32 |  | p-value |
| incidence | Fixed:OptimalBlocks | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power20 | 500 | 0.33 |  | p-value |
| incidence | Fixed:OptimalBlocks@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power20 | 500 | 0.27 |  | p-value |
| incidence | Fixed:Rerandomization | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power20 | 500 | 0.34 |  | p-value |
| incidence | Fixed:Rerandomization@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power20 | 500 | 0.3 |  | p-value |
| incidence | SeqOneByOne:Atkinson | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power20 | 500 | 0.34 |  | p-value |
| incidence | SeqOneByOne:Bernoulli | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power20 | 500 | 0.34 |  | p-value |
| incidence | SeqOneByOne:Bernoulli@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power20 | 500 | 0.28 |  | p-value |
| incidence | SeqOneByOne:Efron | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power20 | 500 | 0.34 |  | p-value |
| incidence | SeqOneByOne:iBCRD | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power20 | 500 | 0.33 |  | p-value |
| incidence | SeqOneByOne:iBCRD@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power20 | 500 | 0.27 |  | p-value |
| incidence | SeqOneByOne:KK14 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power20 | 500 | 0.32 |  | p-value |
| incidence | SeqOneByOne:KK21 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power20 | 500 | 0.32 |  | p-value |
| incidence | SeqOneByOne:KK21stepwise | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power20 | 500 | 0.32 |  | p-value |
| incidence | SeqOneByOne:PocockSimon | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power20 | 500 | 0.36 |  | p-value |
| incidence | SeqOneByOne:RandomBlockSize | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power20 | 500 | 0.33 |  | p-value |
| incidence | SeqOneByOne:RandomBlockSize@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power20 | 500 | 0.31 |  | p-value |
| incidence | SeqOneByOne:SPBR | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power20 | 500 | 0.31 |  | p-value |
| incidence | SeqOneByOne:SPBR@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power20 | 500 | 0.32 |  | p-value |
| incidence | SeqOneByOne:Urn | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power20 | 500 | 0.34 |  | p-value |
| incidence | Fixed:MatchingGreedyPairSwitching | IncidBinomialIdentityRiskDiff | wald | ~. | 52 | power20 | 500 | 0.38 |  | p-value |
| incidence | Fixed:Bernoulli | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power50 | 500 | 0.34 |  | p-value |
| incidence | Fixed:Bernoulli@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power50 | 500 | 0.27 |  | p-value |
| incidence | Fixed:BinaryMatch | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power50 | 500 | 0.33 |  | p-value |
| incidence | Fixed:Blocking | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power50 | 500 | 0.28 |  | p-value |
| incidence | Fixed:Blocking@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power50 | 500 | 0.27 |  | p-value |
| incidence | Fixed:Greedy | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power50 | 500 | 0.34 |  | p-value |
| incidence | Fixed:Greedy@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power50 | 500 | 0.3 |  | p-value |
| incidence | Fixed:GreedyDOptimal | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power50 | 500 | 0.34 |  | p-value |
| incidence | Fixed:GreedyDOptimal@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power50 | 500 | 0.3 |  | p-value |
| incidence | Fixed:iBCRD | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power50 | 500 | 0.3 |  | p-value |
| incidence | Fixed:iBCRD@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power50 | 500 | 0.29 |  | p-value |
| incidence | Fixed:Optimal | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power50 | 500 | 0.34 |  | p-value |
| incidence | Fixed:Optimal@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power50 | 500 | 0.28 |  | p-value |
| incidence | Fixed:OptimalBlocks | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power50 | 500 | 0.31 |  | p-value |
| incidence | Fixed:OptimalBlocks@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power50 | 500 | 0.27 |  | p-value |
| incidence | Fixed:Rerandomization | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power50 | 500 | 0.3 |  | p-value |
| incidence | Fixed:Rerandomization@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power50 | 500 | 0.3 |  | p-value |
| incidence | SeqOneByOne:Atkinson | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power50 | 500 | 0.33 |  | p-value |
| incidence | SeqOneByOne:Bernoulli | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power50 | 500 | 0.32 |  | p-value |
| incidence | SeqOneByOne:Bernoulli@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power50 | 500 | 0.27 |  | p-value |
| incidence | SeqOneByOne:Efron | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power50 | 500 | 0.34 |  | p-value |
| incidence | SeqOneByOne:iBCRD | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power50 | 500 | 0.37 |  | p-value |
| incidence | SeqOneByOne:iBCRD@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power50 | 500 | 0.28 |  | p-value |
| incidence | SeqOneByOne:KK14 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power50 | 500 | 0.35 |  | p-value |
| incidence | SeqOneByOne:KK21 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power50 | 500 | 0.35 |  | p-value |
| incidence | SeqOneByOne:KK21stepwise | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power50 | 500 | 0.38 |  | p-value |
| incidence | SeqOneByOne:PocockSimon | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power50 | 500 | 0.33 |  | p-value |
| incidence | SeqOneByOne:RandomBlockSize | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power50 | 500 | 0.28 |  | p-value |
| incidence | SeqOneByOne:RandomBlockSize@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power50 | 500 | 0.27 |  | p-value |
| incidence | SeqOneByOne:SPBR | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power50 | 500 | 0.3 |  | p-value |
| incidence | SeqOneByOne:SPBR@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power50 | 500 | 0.28 |  | p-value |
| incidence | SeqOneByOne:Urn | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power50 | 500 | 0.33 |  | p-value |
| incidence | Fixed:MatchingGreedyPairSwitching | IncidBinomialIdentityRiskDiff | wald | ~. | 52 | power50 | 500 | 0.35 |  | p-value |
| incidence | Fixed:Bernoulli | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power80 | 500 | 0.25 |  | p-value |
| incidence | Fixed:Bernoulli@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power80 | 500 | 0.24 |  | p-value |
| incidence | Fixed:BinaryMatch | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power80 | 500 | 0.25 |  | p-value |
| incidence | Fixed:Blocking | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power80 | 500 | 0.24 |  | p-value |
| incidence | Fixed:Blocking@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power80 | 500 | 0.23 |  | p-value |
| incidence | Fixed:Greedy | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power80 | 500 | 0.25 |  | p-value |
| incidence | Fixed:Greedy@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power80 | 500 | 0.24 |  | p-value |
| incidence | Fixed:GreedyDOptimal | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power80 | 500 | 0.25 |  | p-value |
| incidence | Fixed:GreedyDOptimal@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power80 | 500 | 0.24 |  | p-value |
| incidence | Fixed:iBCRD | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power80 | 500 | 0.25 |  | p-value |
| incidence | Fixed:iBCRD@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power80 | 500 | 0.21 |  | p-value |
| incidence | Fixed:Optimal | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power80 | 500 | 0.25 |  | p-value |
| incidence | Fixed:Optimal@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power80 | 500 | 0.23 |  | p-value |
| incidence | Fixed:OptimalBlocks | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power80 | 500 | 0.22 |  | p-value |
| incidence | Fixed:OptimalBlocks@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power80 | 500 | 0.23 |  | p-value |
| incidence | Fixed:Rerandomization | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power80 | 500 | 0.24 |  | p-value |
| incidence | Fixed:Rerandomization@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power80 | 500 | 0.22 |  | p-value |
| incidence | SeqOneByOne:Atkinson | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power80 | 500 | 0.25 |  | p-value |
| incidence | SeqOneByOne:Bernoulli | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power80 | 500 | 0.22 |  | p-value |
| incidence | SeqOneByOne:Bernoulli@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power80 | 500 | 0.21 |  | p-value |
| incidence | SeqOneByOne:Efron | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power80 | 500 | 0.26 |  | p-value |
| incidence | SeqOneByOne:iBCRD | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power80 | 500 | 0.24 |  | p-value |
| incidence | SeqOneByOne:iBCRD@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power80 | 500 | 0.22 |  | p-value |
| incidence | SeqOneByOne:KK14 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power80 | 500 | 0.27 |  | p-value |
| incidence | SeqOneByOne:KK21 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power80 | 500 | 0.23 |  | p-value |
| incidence | SeqOneByOne:KK21stepwise | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power80 | 500 | 0.26 |  | p-value |
| incidence | SeqOneByOne:PocockSimon | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power80 | 500 | 0.22 |  | p-value |
| incidence | SeqOneByOne:RandomBlockSize | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power80 | 500 | 0.21 |  | p-value |
| incidence | SeqOneByOne:RandomBlockSize@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power80 | 500 | 0.23 |  | p-value |
| incidence | SeqOneByOne:SPBR | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power80 | 500 | 0.24 |  | p-value |
| incidence | SeqOneByOne:SPBR@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power80 | 500 | 0.23 |  | p-value |
| incidence | SeqOneByOne:Urn | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power80 | 500 | 0.24 |  | p-value |
| incidence | Fixed:MatchingGreedyPairSwitching | IncidBinomialIdentityRiskDiff | wald | ~. | 52 | power80 | 500 | 0.24 |  | p-value |
| incidence | real:indo_rct:DesignFixedBernoulli | IncidGCompRiskDiff | wald | ~. | 602 | real_null | 500 | 0 | 0 | p-value and CI |
| incidence | real:indo_rct:DesignFixedBernoulli | IncidGCompRiskRatio | wald | ~. | 602 | real_null | 500 | 0 | 0 | p-value and CI |
| incidence | Fixed:BinaryMatch | IncidKKCondLogitGLMMOneLik | gradient | ~. | 50 | null | 1000 | 0.55 | 0.47 | CI |
| incidence | Fixed:BinaryMatch | IncidKKCondLogitGLMMOneLik | gradient | ~. | 50 | power20 | 500 | 0.48 |  | p-value |
| incidence | Fixed:BinaryMatch | IncidKKCondLogitGLMMOneLik | gradient | ~. | 50 | power50 | 500 | 0.41 |  | p-value |
| incidence | Fixed:BinaryMatch | IncidKKCondLogitGLMMOneLik | gradient | ~. | 50 | power80 | 500 | 0.32 |  | p-value |
| incidence | SeqOneByOne:KK14 | IncidKKCondLogitGLMMOneLik | gradient | ~. | 50 | power80 | 500 | 0.49 |  | p-value |
| incidence | SeqOneByOne:KK21 | IncidKKCondLogitGLMMOneLik | gradient | ~. | 50 | power80 | 500 | 0.4 |  | p-value |
| incidence | SeqOneByOne:KK21stepwise | IncidKKCondLogitGLMMOneLik | gradient | ~. | 50 | power80 | 500 | 0.44 |  | p-value |
| incidence | Fixed:BinaryMatch | IncidKKCondLogitGLMMOneLik | lik_ratio | ~. | 50 | power20 | 500 | 0.48 |  | p-value |
| incidence | Fixed:BinaryMatch | IncidKKCondLogitGLMMOneLik | lik_ratio | ~. | 50 | power50 | 500 | 0.41 |  | p-value |
| incidence | Fixed:BinaryMatch | IncidKKCondLogitGLMMOneLik | lik_ratio | ~. | 50 | power80 | 500 | 0.32 |  | p-value |
| incidence | SeqOneByOne:KK14 | IncidKKCondLogitGLMMOneLik | lik_ratio | ~. | 50 | power80 | 500 | 0.49 |  | p-value |
| incidence | SeqOneByOne:KK21 | IncidKKCondLogitGLMMOneLik | lik_ratio | ~. | 50 | power80 | 500 | 0.4 |  | p-value |
| incidence | SeqOneByOne:KK21stepwise | IncidKKCondLogitGLMMOneLik | lik_ratio | ~. | 50 | power80 | 500 | 0.44 |  | p-value |
| incidence | Fixed:BinaryMatch | IncidKKCondLogitGLMMOneLik | score | ~. | 50 | power20 | 500 | 0.48 |  | p-value |
| incidence | Fixed:BinaryMatch | IncidKKCondLogitGLMMOneLik | score | ~. | 50 | power50 | 500 | 0.41 |  | p-value |
| incidence | Fixed:BinaryMatch | IncidKKCondLogitGLMMOneLik | score | ~. | 50 | power80 | 500 | 0.32 |  | p-value |
| incidence | SeqOneByOne:KK14 | IncidKKCondLogitGLMMOneLik | score | ~. | 50 | power80 | 500 | 0.49 |  | p-value |
| incidence | SeqOneByOne:KK21 | IncidKKCondLogitGLMMOneLik | score | ~. | 50 | power80 | 500 | 0.4 |  | p-value |
| incidence | SeqOneByOne:KK21stepwise | IncidKKCondLogitGLMMOneLik | score | ~. | 50 | power80 | 500 | 0.44 |  | p-value |
| incidence | Fixed:BinaryMatch | IncidKKCondLogitGLMMOneLik | wald | ~. | 50 | null | 1000 | 0.38 | 0.38 | p-value and CI |
| incidence | SeqOneByOne:KK21 | IncidKKCondLogitGLMMOneLik | wald | ~. | 50 | null | 1000 | 0.47 | 0.47 | p-value and CI |
| incidence | SeqOneByOne:KK21stepwise | IncidKKCondLogitGLMMOneLik | wald | ~. | 50 | null | 1000 | 0.48 | 0.48 | p-value and CI |
| incidence | Fixed:BinaryMatch | IncidKKCondLogitGLMMOneLik | wald | ~. | 50 | power20 | 500 | 0.34 |  | p-value |
| incidence | SeqOneByOne:KK21 | IncidKKCondLogitGLMMOneLik | wald | ~. | 50 | power20 | 500 | 0.43 |  | p-value |
| incidence | SeqOneByOne:KK21stepwise | IncidKKCondLogitGLMMOneLik | wald | ~. | 50 | power20 | 500 | 0.42 |  | p-value |
| incidence | Fixed:BinaryMatch | IncidKKCondLogitGLMMOneLik | wald | ~. | 50 | power50 | 500 | 0.24 |  | p-value |
| incidence | SeqOneByOne:KK14 | IncidKKCondLogitGLMMOneLik | wald | ~. | 50 | power50 | 500 | 0.41 |  | p-value |
| incidence | SeqOneByOne:KK21 | IncidKKCondLogitGLMMOneLik | wald | ~. | 50 | power50 | 500 | 0.31 |  | p-value |
| incidence | SeqOneByOne:KK21stepwise | IncidKKCondLogitGLMMOneLik | wald | ~. | 50 | power50 | 500 | 0.3 |  | p-value |
| incidence | Fixed:BinaryMatch | IncidKKCondLogitGLMMOneLik | wald | ~. | 50 | power80 | 500 | 0.14 |  | p-value |
| incidence | SeqOneByOne:KK14 | IncidKKCondLogitGLMMOneLik | wald | ~. | 50 | power80 | 500 | 0.26 |  | p-value |
| incidence | SeqOneByOne:KK21 | IncidKKCondLogitGLMMOneLik | wald | ~. | 50 | power80 | 500 | 0.21 |  | p-value |
| incidence | SeqOneByOne:KK21stepwise | IncidKKCondLogitGLMMOneLik | wald | ~. | 50 | power80 | 500 | 0.21 |  | p-value |
| incidence | Fixed:Bernoulli | IncidLogBinomial | wald | ~. | 50 | null | 1000 | 0.37 | 0.37 | p-value and CI |
| incidence | Fixed:Bernoulli@0.2 | IncidLogBinomial | wald | ~. | 50 | null | 1000 | 0.35 | 0.35 | p-value and CI |
| incidence | Fixed:BinaryMatch | IncidLogBinomial | wald | ~. | 50 | null | 1000 | 0.36 | 0.36 | p-value and CI |
| incidence | Fixed:Blocking | IncidLogBinomial | wald | ~. | 50 | null | 1000 | 0.38 | 0.38 | p-value and CI |
| incidence | Fixed:Blocking@0.2 | IncidLogBinomial | wald | ~. | 50 | null | 1000 | 0.36 | 0.36 | p-value and CI |
| incidence | Fixed:Greedy | IncidLogBinomial | wald | ~. | 50 | null | 1000 | 0.38 | 0.38 | p-value and CI |
| incidence | Fixed:Greedy@0.2 | IncidLogBinomial | wald | ~. | 50 | null | 1000 | 0.34 | 0.34 | p-value and CI |
| incidence | Fixed:GreedyDOptimal | IncidLogBinomial | wald | ~. | 50 | null | 1000 | 0.38 | 0.38 | p-value and CI |
| incidence | Fixed:GreedyDOptimal@0.2 | IncidLogBinomial | wald | ~. | 50 | null | 1000 | 0.34 | 0.34 | p-value and CI |
| incidence | Fixed:iBCRD | IncidLogBinomial | wald | ~. | 50 | null | 1000 | 0.38 | 0.38 | p-value and CI |
| incidence | Fixed:iBCRD@0.2 | IncidLogBinomial | wald | ~. | 50 | null | 1000 | 0.34 | 0.34 | p-value and CI |
| incidence | Fixed:Optimal | IncidLogBinomial | wald | ~. | 50 | null | 1000 | 0.37 | 0.37 | p-value and CI |
| incidence | Fixed:Optimal@0.2 | IncidLogBinomial | wald | ~. | 50 | null | 1000 | 0.36 | 0.36 | p-value and CI |
| incidence | Fixed:OptimalBlocks | IncidLogBinomial | wald | ~. | 50 | null | 1000 | 0.37 | 0.37 | p-value and CI |
| incidence | Fixed:OptimalBlocks@0.2 | IncidLogBinomial | wald | ~. | 50 | null | 1000 | 0.35 | 0.35 | p-value and CI |
| incidence | Fixed:Rerandomization | IncidLogBinomial | wald | ~. | 50 | null | 1000 | 0.38 | 0.38 | p-value and CI |
| incidence | Fixed:Rerandomization@0.2 | IncidLogBinomial | wald | ~. | 50 | null | 1000 | 0.35 | 0.35 | p-value and CI |
| incidence | SeqOneByOne:Atkinson | IncidLogBinomial | wald | ~. | 50 | null | 1000 | 0.37 | 0.37 | p-value and CI |
| incidence | SeqOneByOne:Bernoulli | IncidLogBinomial | wald | ~. | 50 | null | 1000 | 0.37 | 0.37 | p-value and CI |
| incidence | SeqOneByOne:Bernoulli@0.2 | IncidLogBinomial | wald | ~. | 50 | null | 1000 | 0.34 | 0.34 | p-value and CI |
| incidence | SeqOneByOne:Efron | IncidLogBinomial | wald | ~. | 50 | null | 1000 | 0.36 | 0.36 | p-value and CI |
| incidence | SeqOneByOne:iBCRD | IncidLogBinomial | wald | ~. | 50 | null | 1000 | 0.37 | 0.37 | p-value and CI |
| incidence | SeqOneByOne:iBCRD@0.2 | IncidLogBinomial | wald | ~. | 50 | null | 1000 | 0.34 | 0.34 | p-value and CI |
| incidence | SeqOneByOne:KK14 | IncidLogBinomial | wald | ~. | 50 | null | 1000 | 0.37 | 0.37 | p-value and CI |
| incidence | SeqOneByOne:KK21 | IncidLogBinomial | wald | ~. | 50 | null | 1000 | 0.36 | 0.36 | p-value and CI |
| incidence | SeqOneByOne:KK21stepwise | IncidLogBinomial | wald | ~. | 50 | null | 1000 | 0.38 | 0.38 | p-value and CI |
| incidence | SeqOneByOne:PocockSimon | IncidLogBinomial | wald | ~. | 50 | null | 1000 | 0.36 | 0.36 | p-value and CI |
| incidence | SeqOneByOne:RandomBlockSize | IncidLogBinomial | wald | ~. | 50 | null | 1000 | 0.39 | 0.39 | p-value and CI |
| incidence | SeqOneByOne:RandomBlockSize@0.2 | IncidLogBinomial | wald | ~. | 50 | null | 1000 | 0.34 | 0.34 | p-value and CI |
| incidence | SeqOneByOne:SPBR | IncidLogBinomial | wald | ~. | 50 | null | 1000 | 0.37 | 0.37 | p-value and CI |
| incidence | SeqOneByOne:SPBR@0.2 | IncidLogBinomial | wald | ~. | 50 | null | 1000 | 0.37 | 0.37 | p-value and CI |
| incidence | SeqOneByOne:Urn | IncidLogBinomial | wald | ~. | 50 | null | 1000 | 0.37 | 0.37 | p-value and CI |
| incidence | Fixed:MatchingGreedyPairSwitching | IncidLogBinomial | wald | ~. | 52 | null | 1000 | 0.41 | 0.41 | p-value and CI |
| incidence | Fixed:Bernoulli | IncidLogBinomial | wald | ~. | 50 | power20 | 500 | 0.2 |  | p-value |
| incidence | Fixed:Bernoulli@0.2 | IncidLogBinomial | wald | ~. | 50 | power20 | 500 | 0.21 |  | p-value |
| incidence | Fixed:BinaryMatch | IncidLogBinomial | wald | ~. | 50 | power20 | 500 | 0.15 |  | p-value |
| incidence | Fixed:Blocking | IncidLogBinomial | wald | ~. | 50 | power20 | 500 | 0.18 |  | p-value |
| incidence | Fixed:Blocking@0.2 | IncidLogBinomial | wald | ~. | 50 | power20 | 500 | 0.23 |  | p-value |
| incidence | Fixed:Greedy | IncidLogBinomial | wald | ~. | 50 | power20 | 500 | 0.22 |  | p-value |
| incidence | Fixed:Greedy@0.2 | IncidLogBinomial | wald | ~. | 50 | power20 | 500 | 0.21 |  | p-value |
| incidence | Fixed:GreedyDOptimal | IncidLogBinomial | wald | ~. | 50 | power20 | 500 | 0.22 |  | p-value |
| incidence | Fixed:GreedyDOptimal@0.2 | IncidLogBinomial | wald | ~. | 50 | power20 | 500 | 0.21 |  | p-value |
| incidence | Fixed:iBCRD | IncidLogBinomial | wald | ~. | 50 | power20 | 500 | 0.18 |  | p-value |
| incidence | Fixed:iBCRD@0.2 | IncidLogBinomial | wald | ~. | 50 | power20 | 500 | 0.26 |  | p-value |
| incidence | Fixed:Optimal | IncidLogBinomial | wald | ~. | 50 | power20 | 500 | 0.19 |  | p-value |
| incidence | Fixed:Optimal@0.2 | IncidLogBinomial | wald | ~. | 50 | power20 | 500 | 0.22 |  | p-value |
| incidence | Fixed:OptimalBlocks | IncidLogBinomial | wald | ~. | 50 | power20 | 500 | 0.16 |  | p-value |
| incidence | Fixed:OptimalBlocks@0.2 | IncidLogBinomial | wald | ~. | 50 | power20 | 500 | 0.19 |  | p-value |
| incidence | Fixed:Rerandomization | IncidLogBinomial | wald | ~. | 50 | power20 | 500 | 0.17 |  | p-value |
| incidence | Fixed:Rerandomization@0.2 | IncidLogBinomial | wald | ~. | 50 | power20 | 500 | 0.24 |  | p-value |
| incidence | SeqOneByOne:Atkinson | IncidLogBinomial | wald | ~. | 50 | power20 | 500 | 0.21 |  | p-value |
| incidence | SeqOneByOne:Bernoulli | IncidLogBinomial | wald | ~. | 50 | power20 | 500 | 0.18 |  | p-value |
| incidence | SeqOneByOne:Bernoulli@0.2 | IncidLogBinomial | wald | ~. | 50 | power20 | 500 | 0.24 |  | p-value |
| incidence | SeqOneByOne:Efron | IncidLogBinomial | wald | ~. | 50 | power20 | 500 | 0.23 |  | p-value |
| incidence | SeqOneByOne:iBCRD | IncidLogBinomial | wald | ~. | 50 | power20 | 500 | 0.22 |  | p-value |
| incidence | SeqOneByOne:iBCRD@0.2 | IncidLogBinomial | wald | ~. | 50 | power20 | 500 | 0.22 |  | p-value |
| incidence | SeqOneByOne:KK14 | IncidLogBinomial | wald | ~. | 50 | power20 | 500 | 0.17 |  | p-value |
| incidence | SeqOneByOne:KK21 | IncidLogBinomial | wald | ~. | 50 | power20 | 500 | 0.18 |  | p-value |
| incidence | SeqOneByOne:KK21stepwise | IncidLogBinomial | wald | ~. | 50 | power20 | 500 | 0.19 |  | p-value |
| incidence | SeqOneByOne:PocockSimon | IncidLogBinomial | wald | ~. | 50 | power20 | 500 | 0.18 |  | p-value |
| incidence | SeqOneByOne:RandomBlockSize | IncidLogBinomial | wald | ~. | 50 | power20 | 500 | 0.2 |  | p-value |
| incidence | SeqOneByOne:RandomBlockSize@0.2 | IncidLogBinomial | wald | ~. | 50 | power20 | 500 | 0.23 |  | p-value |
| incidence | SeqOneByOne:SPBR | IncidLogBinomial | wald | ~. | 50 | power20 | 500 | 0.19 |  | p-value |
| incidence | SeqOneByOne:SPBR@0.2 | IncidLogBinomial | wald | ~. | 50 | power20 | 500 | 0.24 |  | p-value |
| incidence | SeqOneByOne:Urn | IncidLogBinomial | wald | ~. | 50 | power20 | 500 | 0.19 |  | p-value |
| incidence | Fixed:MatchingGreedyPairSwitching | IncidLogBinomial | wald | ~. | 52 | power20 | 500 | 0.17 |  | p-value |
| incidence | Fixed:Bernoulli | IncidLogBinomial | wald | ~. | 50 | power50 | 500 | 0.026 |  | p-value |
| incidence | Fixed:Bernoulli@0.2 | IncidLogBinomial | wald | ~. | 50 | power50 | 500 | 0.068 |  | p-value |
| incidence | Fixed:BinaryMatch | IncidLogBinomial | wald | ~. | 50 | power50 | 500 | 0.024 |  | p-value |
| incidence | Fixed:Blocking | IncidLogBinomial | wald | ~. | 50 | power50 | 500 | 0.018 |  | p-value |
| incidence | Fixed:Blocking@0.2 | IncidLogBinomial | wald | ~. | 50 | power50 | 500 | 0.062 |  | p-value |
| incidence | Fixed:Greedy | IncidLogBinomial | wald | ~. | 50 | power50 | 500 | 0.032 |  | p-value |
| incidence | Fixed:Greedy@0.2 | IncidLogBinomial | wald | ~. | 50 | power50 | 500 | 0.052 |  | p-value |
| incidence | Fixed:GreedyDOptimal | IncidLogBinomial | wald | ~. | 50 | power50 | 500 | 0.032 |  | p-value |
| incidence | Fixed:GreedyDOptimal@0.2 | IncidLogBinomial | wald | ~. | 50 | power50 | 500 | 0.052 |  | p-value |
| incidence | Fixed:iBCRD | IncidLogBinomial | wald | ~. | 50 | power50 | 500 | 0.03 |  | p-value |
| incidence | Fixed:iBCRD@0.2 | IncidLogBinomial | wald | ~. | 50 | power50 | 500 | 0.068 |  | p-value |
| incidence | Fixed:Optimal | IncidLogBinomial | wald | ~. | 50 | power50 | 500 | 0.028 |  | p-value |
| incidence | Fixed:Optimal@0.2 | IncidLogBinomial | wald | ~. | 50 | power50 | 500 | 0.066 |  | p-value |
| incidence | Fixed:OptimalBlocks | IncidLogBinomial | wald | ~. | 50 | power50 | 500 | 0.03 |  | p-value |
| incidence | Fixed:OptimalBlocks@0.2 | IncidLogBinomial | wald | ~. | 50 | power50 | 500 | 0.05 |  | p-value |
| incidence | Fixed:Rerandomization | IncidLogBinomial | wald | ~. | 50 | power50 | 500 | 0.03 |  | p-value |
| incidence | Fixed:Rerandomization@0.2 | IncidLogBinomial | wald | ~. | 50 | power50 | 500 | 0.072 |  | p-value |
| incidence | SeqOneByOne:Atkinson | IncidLogBinomial | wald | ~. | 50 | power50 | 500 | 0.03 |  | p-value |
| incidence | SeqOneByOne:Bernoulli | IncidLogBinomial | wald | ~. | 50 | power50 | 500 | 0.034 |  | p-value |
| incidence | SeqOneByOne:Bernoulli@0.2 | IncidLogBinomial | wald | ~. | 50 | power50 | 500 | 0.076 |  | p-value |
| incidence | SeqOneByOne:Efron | IncidLogBinomial | wald | ~. | 50 | power50 | 500 | 0.02 |  | p-value |
| incidence | SeqOneByOne:iBCRD | IncidLogBinomial | wald | ~. | 50 | power50 | 500 | 0.04 |  | p-value |
| incidence | SeqOneByOne:iBCRD@0.2 | IncidLogBinomial | wald | ~. | 50 | power50 | 500 | 0.076 |  | p-value |
| incidence | SeqOneByOne:KK14 | IncidLogBinomial | wald | ~. | 50 | power50 | 500 | 0.03 |  | p-value |
| incidence | SeqOneByOne:KK21 | IncidLogBinomial | wald | ~. | 50 | power50 | 500 | 0.032 |  | p-value |
| incidence | SeqOneByOne:KK21stepwise | IncidLogBinomial | wald | ~. | 50 | power50 | 500 | 0.022 |  | p-value |
| incidence | SeqOneByOne:PocockSimon | IncidLogBinomial | wald | ~. | 50 | power50 | 500 | 0.022 |  | p-value |
| incidence | SeqOneByOne:RandomBlockSize | IncidLogBinomial | wald | ~. | 50 | power50 | 500 | 0.022 |  | p-value |
| incidence | SeqOneByOne:RandomBlockSize@0.2 | IncidLogBinomial | wald | ~. | 50 | power50 | 500 | 0.072 |  | p-value |
| incidence | SeqOneByOne:SPBR | IncidLogBinomial | wald | ~. | 50 | power50 | 500 | 0.024 |  | p-value |
| incidence | SeqOneByOne:SPBR@0.2 | IncidLogBinomial | wald | ~. | 50 | power50 | 500 | 0.054 |  | p-value |
| incidence | SeqOneByOne:Urn | IncidLogBinomial | wald | ~. | 50 | power50 | 500 | 0.034 |  | p-value |
| incidence | Fixed:MatchingGreedyPairSwitching | IncidLogBinomial | wald | ~. | 52 | power50 | 500 | 0.038 |  | p-value |
| incidence | Fixed:Bernoulli | IncidLogBinomial | wald | ~. | 50 | power80 | 500 | 0.006 |  | p-value |
| incidence | Fixed:Bernoulli@0.2 | IncidLogBinomial | wald | ~. | 50 | power80 | 500 | 0.014 |  | p-value |
| incidence | Fixed:BinaryMatch | IncidLogBinomial | wald | ~. | 50 | power80 | 500 | 0.002 |  | p-value |
| incidence | Fixed:Blocking | IncidLogBinomial | wald | ~. | 50 | power80 | 500 | 0 |  | p-value |
| incidence | Fixed:Blocking@0.2 | IncidLogBinomial | wald | ~. | 50 | power80 | 500 | 0.016 |  | p-value |
| incidence | Fixed:Greedy | IncidLogBinomial | wald | ~. | 50 | power80 | 500 | 0.004 |  | p-value |
| incidence | Fixed:Greedy@0.2 | IncidLogBinomial | wald | ~. | 50 | power80 | 500 | 0.006 |  | p-value |
| incidence | Fixed:GreedyDOptimal | IncidLogBinomial | wald | ~. | 50 | power80 | 500 | 0.004 |  | p-value |
| incidence | Fixed:GreedyDOptimal@0.2 | IncidLogBinomial | wald | ~. | 50 | power80 | 500 | 0.006 |  | p-value |
| incidence | Fixed:iBCRD | IncidLogBinomial | wald | ~. | 50 | power80 | 500 | 0.002 |  | p-value |
| incidence | Fixed:iBCRD@0.2 | IncidLogBinomial | wald | ~. | 50 | power80 | 500 | 0.012 |  | p-value |
| incidence | Fixed:Optimal | IncidLogBinomial | wald | ~. | 50 | power80 | 500 | 0.002 |  | p-value |
| incidence | Fixed:Optimal@0.2 | IncidLogBinomial | wald | ~. | 50 | power80 | 500 | 0.014 |  | p-value |
| incidence | Fixed:OptimalBlocks | IncidLogBinomial | wald | ~. | 50 | power80 | 500 | 0.002 |  | p-value |
| incidence | Fixed:OptimalBlocks@0.2 | IncidLogBinomial | wald | ~. | 50 | power80 | 500 | 0.01 |  | p-value |
| incidence | Fixed:Rerandomization | IncidLogBinomial | wald | ~. | 50 | power80 | 500 | 0.002 |  | p-value |
| incidence | Fixed:Rerandomization@0.2 | IncidLogBinomial | wald | ~. | 50 | power80 | 500 | 0.008 |  | p-value |
| incidence | SeqOneByOne:Atkinson | IncidLogBinomial | wald | ~. | 50 | power80 | 500 | 0 |  | p-value |
| incidence | SeqOneByOne:Bernoulli | IncidLogBinomial | wald | ~. | 50 | power80 | 500 | 0.004 |  | p-value |
| incidence | SeqOneByOne:Bernoulli@0.2 | IncidLogBinomial | wald | ~. | 50 | power80 | 500 | 0.032 |  | p-value |
| incidence | SeqOneByOne:Efron | IncidLogBinomial | wald | ~. | 50 | power80 | 500 | 0.006 |  | p-value |
(300 shown of 1684; all in `low_yield_summary.csv`.)

### Null bias (gated)

13185 estimand cells; flagged (z-test at 0.01 / 13033 and |bias| / SD > 0.1): **102**.

Bias gate: each null estimand cell is tested against a rate-derived tolerance on |bias| / SD (the standardized bias that alone would push a two-sided 5% Wald test to the cell's size level; 0 for an estimator unbiased by construction, and 0 at the cell's largest n when its bias converges `slower` than the registry's order), in the same two-stage gate as size and coverage. Tested: 13033; by rule: cap 4449, finite 2178, rate 6527, rate_check 31. Failing: **12**.

| response | design | class | formula | n | bias | bias / SD | tolerance (rule) | n_est |
|---|---|---|---|---|---|---|---|---|
| survival | Fixed:Bernoulli@0.2 | SurvivalRestrictedMeanDiff | ~. | 1000 | 0.0269 | 0.18 | 0 (rate check) | 1000 |
| survival | Fixed:Bernoulli@0.2 | SurvivalRestrictedMeanDiff | ~1 | 1000 | 0.0269 | 0.18 | 0 (rate check) | 1000 |
| survival | Fixed:Blocking@0.2 | SurvivalRestrictedMeanDiff | ~. | 1000 | 0.0232 | 0.16 | 0 (rate check) | 1000 |
| survival | Fixed:Blocking@0.2 | SurvivalRestrictedMeanDiff | ~1 | 1000 | 0.0232 | 0.16 | 0 (rate check) | 1000 |
| survival | SeqOneByOne:SPBR@0.2 | SurvivalRestrictedMeanDiff | ~. | 1000 | 0.0205 | 0.15 | 0 (rate check) | 1000 |
| survival | SeqOneByOne:SPBR@0.2 | SurvivalRestrictedMeanDiff | ~1 | 1000 | 0.0205 | 0.15 | 0 (rate check) | 1000 |
| survival | Fixed:iBCRD@0.2 | SurvivalRestrictedMeanDiff | ~. | 1000 | 0.0213 | 0.14 | 0 (rate check) | 1000 |
| survival | Fixed:iBCRD@0.2 | SurvivalRestrictedMeanDiff | ~1 | 1000 | 0.0213 | 0.14 | 0 (rate check) | 1000 |
| survival | SeqOneByOne:iBCRD@0.2 | SurvivalRestrictedMeanDiff | ~. | 1000 | 0.0199 | 0.14 | 0 (rate check) | 1000 |
| survival | SeqOneByOne:iBCRD@0.2 | SurvivalRestrictedMeanDiff | ~1 | 1000 | 0.0199 | 0.14 | 0 (rate check) | 1000 |
| survival | SeqOneByOne:Bernoulli@0.2 | SurvivalRestrictedMeanDiff | ~. | 1000 | 0.0195 | 0.14 | 0 (rate check) | 1000 |
| survival | SeqOneByOne:Bernoulli@0.2 | SurvivalRestrictedMeanDiff | ~1 | 1000 | 0.0195 | 0.14 | 0 (rate check) | 1000 |

`bias_sd_large_n` (|bias| / SD > 0.1 at the campaign's largest n, 1000): **42** of 4395 cell(s) there; reported, not part of the gate.

| response | design | class | formula | n | null bias | bias / SD |
|---|---|---|---|---|---|---|
| survival | Fixed:Bernoulli@0.2 | SurvivalRestrictedMeanDiff | ~. | 1000 | 0.0269 | 0.18 |
| survival | Fixed:Bernoulli@0.2 | SurvivalRestrictedMeanDiff | ~1 | 1000 | 0.0269 | 0.18 |
| survival | Fixed:Blocking@0.2 | SurvivalRestrictedMeanDiff | ~. | 1000 | 0.0232 | 0.16 |
| survival | Fixed:Blocking@0.2 | SurvivalRestrictedMeanDiff | ~1 | 1000 | 0.0232 | 0.16 |
| survival | SeqOneByOne:SPBR@0.2 | SurvivalRestrictedMeanDiff | ~. | 1000 | 0.0205 | 0.15 |
| survival | SeqOneByOne:SPBR@0.2 | SurvivalRestrictedMeanDiff | ~1 | 1000 | 0.0205 | 0.15 |
| survival | Fixed:iBCRD@0.2 | SurvivalRestrictedMeanDiff | ~. | 1000 | 0.0213 | 0.14 |
| survival | Fixed:iBCRD@0.2 | SurvivalRestrictedMeanDiff | ~1 | 1000 | 0.0213 | 0.14 |
| survival | SeqOneByOne:iBCRD@0.2 | SurvivalRestrictedMeanDiff | ~. | 1000 | 0.0199 | 0.14 |
| survival | SeqOneByOne:iBCRD@0.2 | SurvivalRestrictedMeanDiff | ~1 | 1000 | 0.0199 | 0.14 |
| survival | SeqOneByOne:Bernoulli@0.2 | SurvivalRestrictedMeanDiff | ~. | 1000 | 0.0195 | 0.14 |
| survival | SeqOneByOne:Bernoulli@0.2 | SurvivalRestrictedMeanDiff | ~1 | 1000 | 0.0195 | 0.14 |
| ordinal | SeqOneByOne:KK21stepwise | OrdinalKKCLMMCloglog | ~1 | 1000 | 0.0115 | 0.13 |
| ordinal | SeqOneByOne:KK21stepwise | OrdinalKKCLMMCloglog | ~. | 1000 | 0.0117 | 0.13 |
| ordinal | SeqOneByOne:KK21stepwise | OrdinalKKCLMMProbit | ~1 | 1000 | 0.00918 | 0.13 |
| ordinal | SeqOneByOne:KK21stepwise | OrdinalKKCLMM | ~1 | 1000 | 0.0152 | 0.13 |
| survival | Fixed:Optimal@0.2 | SurvivalRestrictedMeanDiff | ~. | 1000 | 0.0162 | 0.13 |
| survival | Fixed:Optimal@0.2 | SurvivalRestrictedMeanDiff | ~1 | 1000 | 0.0162 | 0.13 |
| survival | SeqOneByOne:RandomBlockSize@0.2 | SurvivalRestrictedMeanDiff | ~. | 1000 | 0.0179 | 0.12 |
| survival | SeqOneByOne:RandomBlockSize@0.2 | SurvivalRestrictedMeanDiff | ~1 | 1000 | 0.0179 | 0.12 |
| survival | Fixed:OptimalBlocks@0.2 | SurvivalRestrictedMeanDiff | ~. | 1000 | 0.0167 | 0.12 |
| survival | Fixed:OptimalBlocks@0.2 | SurvivalRestrictedMeanDiff | ~1 | 1000 | 0.0167 | 0.12 |
| survival | Fixed:Greedy@0.2 | SurvivalRestrictedMeanDiff | ~. | 1000 | 0.0159 | 0.12 |
| survival | Fixed:Greedy@0.2 | SurvivalRestrictedMeanDiff | ~1 | 1000 | 0.0159 | 0.12 |
| proportion | SeqOneByOne:SPBR@0.2 | PropQuantileRegr | ~1 | 1000 | 0.0137 | 0.12 |
| proportion | SeqOneByOne:SPBR@0.2 | PropFractionalLogit | ~1 | 1000 | 0.00882 | 0.12 |
| survival | Fixed:GreedyDOptimal@0.2 | SurvivalRestrictedMeanDiff | ~. | 1000 | 0.0153 | 0.12 |
| survival | Fixed:GreedyDOptimal@0.2 | SurvivalRestrictedMeanDiff | ~1 | 1000 | 0.0153 | 0.12 |
| proportion | SeqOneByOne:SPBR@0.2 | AllSimpleAverageDiff | ~. | 1000 | 0.00201 | 0.11 |
| proportion | SeqOneByOne:SPBR@0.2 | AllSimpleAverageDiff | ~1 | 1000 | 0.00201 | 0.11 |
(30 shown of 42; all in `null_bias_summary.csv`.)

| response | design | class | formula | n | null value | null bias | bias / SD | share below null | non-finite |
|---|---|---|---|---|---|---|---|---|---|
| survival | Fixed:Bernoulli@0.2 | SurvivalRestrictedMeanDiff | ~. | 1000 | 0 | 0.0269 | 0.18 | 0.46 | 0.0% |
| survival | Fixed:Bernoulli@0.2 | SurvivalRestrictedMeanDiff | ~1 | 1000 | 0 | 0.0269 | 0.18 | 0.46 | 0.0% |
| survival | Fixed:Blocking@0.2 | SurvivalRestrictedMeanDiff | ~. | 1000 | 0 | 0.0232 | 0.16 | 0.46 | 0.0% |
| survival | Fixed:Blocking@0.2 | SurvivalRestrictedMeanDiff | ~1 | 1000 | 0 | 0.0232 | 0.16 | 0.46 | 0.0% |
| survival | SeqOneByOne:RandomBlockSize@0.2 | SurvivalRestrictedMeanDiff | ~. | 50 | 0 | 0.132 | 0.34 | 0.42 | 0.0% |
| survival | SeqOneByOne:RandomBlockSize@0.2 | SurvivalRestrictedMeanDiff | ~1 | 50 | 0 | 0.132 | 0.34 | 0.42 | 0.0% |
| survival | SeqOneByOne:Bernoulli@0.2 | SurvivalRestrictedMeanDiff | ~. | 50 | 0 | 0.128 | 0.34 | 0.41 | 0.0% |
| survival | SeqOneByOne:Bernoulli@0.2 | SurvivalRestrictedMeanDiff | ~1 | 50 | 0 | 0.128 | 0.34 | 0.41 | 0.0% |
| survival | Fixed:Blocking@0.2 | SurvivalRestrictedMeanDiff | ~. | 50 | 0 | 0.129 | 0.33 | 0.42 | 0.0% |
| survival | Fixed:Blocking@0.2 | SurvivalRestrictedMeanDiff | ~1 | 50 | 0 | 0.129 | 0.33 | 0.42 | 0.0% |
| survival | SeqOneByOne:iBCRD@0.2 | SurvivalRestrictedMeanDiff | ~. | 50 | 0 | 0.126 | 0.32 | 0.42 | 0.0% |
| survival | SeqOneByOne:iBCRD@0.2 | SurvivalRestrictedMeanDiff | ~1 | 50 | 0 | 0.126 | 0.32 | 0.42 | 0.0% |
| survival | SeqOneByOne:SPBR@0.2 | SurvivalRestrictedMeanDiff | ~. | 50 | 0 | 0.12 | 0.32 | 0.42 | 0.0% |
| survival | SeqOneByOne:SPBR@0.2 | SurvivalRestrictedMeanDiff | ~1 | 50 | 0 | 0.12 | 0.32 | 0.42 | 0.0% |
| survival | Fixed:Bernoulli@0.2 | SurvivalRestrictedMeanDiff | ~. | 50 | 0 | 0.119 | 0.31 | 0.43 | 0.0% |
| survival | Fixed:Bernoulli@0.2 | SurvivalRestrictedMeanDiff | ~1 | 50 | 0 | 0.119 | 0.31 | 0.43 | 0.0% |
| survival | Fixed:Rerandomization@0.2 | SurvivalRestrictedMeanDiff | ~. | 50 | 0 | 0.106 | 0.3 | 0.44 | 0.0% |
| survival | Fixed:Rerandomization@0.2 | SurvivalRestrictedMeanDiff | ~1 | 50 | 0 | 0.106 | 0.3 | 0.44 | 0.0% |
| survival | Fixed:Optimal@0.2 | SurvivalRestrictedMeanDiff | ~. | 50 | 0 | 0.0965 | 0.3 | 0.43 | 0.0% |
| survival | Fixed:Optimal@0.2 | SurvivalRestrictedMeanDiff | ~1 | 50 | 0 | 0.0965 | 0.3 | 0.43 | 0.0% |
| survival | Fixed:GreedyDOptimal@0.2 | SurvivalRestrictedMeanDiff | ~. | 50 | 0 | 0.0972 | 0.3 | 0.43 | 0.0% |
| survival | Fixed:GreedyDOptimal@0.2 | SurvivalRestrictedMeanDiff | ~1 | 50 | 0 | 0.0972 | 0.3 | 0.43 | 0.0% |
| survival | Fixed:Greedy@0.2 | SurvivalRestrictedMeanDiff | ~. | 50 | 0 | 0.0972 | 0.3 | 0.43 | 0.0% |
| survival | Fixed:Greedy@0.2 | SurvivalRestrictedMeanDiff | ~1 | 50 | 0 | 0.0972 | 0.3 | 0.43 | 0.0% |
| survival | Fixed:OptimalBlocks@0.2 | SurvivalRestrictedMeanDiff | ~. | 50 | 0 | 0.108 | 0.29 | 0.42 | 0.0% |
| survival | Fixed:OptimalBlocks@0.2 | SurvivalRestrictedMeanDiff | ~1 | 50 | 0 | 0.108 | 0.29 | 0.42 | 0.0% |
| survival | Fixed:iBCRD@0.2 | SurvivalRestrictedMeanDiff | ~. | 50 | 0 | 0.1 | 0.27 | 0.45 | 0.0% |
| survival | Fixed:iBCRD@0.2 | SurvivalRestrictedMeanDiff | ~1 | 50 | 0 | 0.1 | 0.27 | 0.45 | 0.0% |
| continuous | Fixed:Optimal@0.2 | ContinQuantileRegr | ~1 | 50 | 0 | 0.0991 | 0.25 | 0.33 | 0.0% |
| survival | SeqOneByOne:RandomBlockSize@0.2 | SurvivalRestrictedMeanDiff | ~. | 200 | 0 | 0.0634 | 0.25 | 0.45 | 0.0% |
| survival | SeqOneByOne:RandomBlockSize@0.2 | SurvivalRestrictedMeanDiff | ~1 | 200 | 0 | 0.0634 | 0.25 | 0.45 | 0.0% |
| survival | Fixed:Rerandomization@0.2 | SurvivalRestrictedMeanDiff | ~. | 200 | 0 | 0.0589 | 0.24 | 0.44 | 0.0% |
| survival | Fixed:Rerandomization@0.2 | SurvivalRestrictedMeanDiff | ~1 | 200 | 0 | 0.0589 | 0.24 | 0.44 | 0.0% |
| survival | Fixed:Blocking@0.2 | SurvivalRestrictedMeanDiff | ~. | 200 | 0 | 0.0595 | 0.23 | 0.45 | 0.0% |
| survival | Fixed:Blocking@0.2 | SurvivalRestrictedMeanDiff | ~1 | 200 | 0 | 0.0595 | 0.23 | 0.45 | 0.0% |
| count | Fixed:Bernoulli@0.2 | CountZeroInflatedPoisson | ~1 | 50 | 0 | -0.107 | -0.23 | 0.56 | 0.2% |
| survival | Fixed:GreedyDOptimal@0.2 | SurvivalRestrictedMeanDiff | ~. | 200 | 0 | 0.053 | 0.22 | 0.45 | 0.0% |
| survival | Fixed:GreedyDOptimal@0.2 | SurvivalRestrictedMeanDiff | ~1 | 200 | 0 | 0.053 | 0.22 | 0.45 | 0.0% |
| survival | Fixed:Greedy@0.2 | SurvivalRestrictedMeanDiff | ~. | 200 | 0 | 0.0528 | 0.22 | 0.45 | 0.0% |
| survival | Fixed:Greedy@0.2 | SurvivalRestrictedMeanDiff | ~1 | 200 | 0 | 0.0528 | 0.22 | 0.45 | 0.0% |
| survival | Fixed:OptimalBlocks@0.2 | SurvivalRestrictedMeanDiff | ~. | 200 | 0 | 0.0507 | 0.21 | 0.46 | 0.0% |
| survival | Fixed:OptimalBlocks@0.2 | SurvivalRestrictedMeanDiff | ~1 | 200 | 0 | 0.0507 | 0.21 | 0.46 | 0.0% |
| survival | SeqOneByOne:RandomBlockSize@0.2 | SurvivalKMDiff | ~. | 50 | 0 | 0.14 | 0.2 | 0.49 | 1.1% |
| survival | SeqOneByOne:RandomBlockSize@0.2 | SurvivalKMDiff | ~1 | 50 | 0 | 0.14 | 0.2 | 0.49 | 1.1% |
| count | SeqOneByOne:SPBR@0.2 | CountZeroInflatedNegBin | ~1 | 50 | 0 | -0.124 | -0.19 | 0.56 | 0.1% |
| survival | Fixed:iBCRD@0.2 | SurvivalRestrictedMeanDiff | ~. | 200 | 0 | 0.0502 | 0.19 | 0.46 | 0.0% |
| survival | Fixed:iBCRD@0.2 | SurvivalRestrictedMeanDiff | ~1 | 200 | 0 | 0.0502 | 0.19 | 0.46 | 0.0% |
| survival | SeqOneByOne:iBCRD@0.2 | SurvivalRestrictedMeanDiff | ~. | 200 | 0 | 0.0492 | 0.19 | 0.45 | 0.0% |
| survival | SeqOneByOne:iBCRD@0.2 | SurvivalRestrictedMeanDiff | ~1 | 200 | 0 | 0.0492 | 0.19 | 0.45 | 0.0% |
| continuous | Fixed:Rerandomization@0.2 | ContinQuantileRegr | ~1 | 50 | 0 | 0.0822 | 0.19 | 0.35 | 0.0% |
| survival | SeqOneByOne:Bernoulli@0.2 | SurvivalRestrictedMeanDiff | ~. | 200 | 0 | 0.05 | 0.19 | 0.45 | 0.0% |
| survival | SeqOneByOne:Bernoulli@0.2 | SurvivalRestrictedMeanDiff | ~1 | 200 | 0 | 0.05 | 0.19 | 0.45 | 0.0% |
| survival | Fixed:Bernoulli@0.2 | SurvivalKMDiff | ~. | 50 | 0 | 0.12 | 0.19 | 0.47 | 1.6% |
| survival | Fixed:Bernoulli@0.2 | SurvivalKMDiff | ~1 | 50 | 0 | 0.12 | 0.19 | 0.47 | 1.6% |
| incidence | SeqOneByOne:Bernoulli | IncidGCompRiskRatio | ~1 | 50 | 1 | 0.0584 | 0.19 | 0.49 | 0.0% |
| survival | SeqOneByOne:SPBR@0.2 | SurvivalRestrictedMeanDiff | ~. | 200 | 0 | 0.0486 | 0.19 | 0.46 | 0.0% |
| survival | SeqOneByOne:SPBR@0.2 | SurvivalRestrictedMeanDiff | ~1 | 200 | 0 | 0.0486 | 0.19 | 0.46 | 0.0% |
| continuous | SeqOneByOne:iBCRD@0.2 | ContinQuantileRegr | ~1 | 50 | 0 | 0.087 | 0.18 | 0.32 | 0.0% |
| survival | SeqOneByOne:SPBR@0.2 | SurvivalKMDiff | ~. | 50 | 0 | 0.116 | 0.18 | 0.47 | 0.6% |
| survival | SeqOneByOne:SPBR@0.2 | SurvivalKMDiff | ~1 | 50 | 0 | 0.116 | 0.18 | 0.47 | 0.6% |
| count | Fixed:Optimal@0.2 | CountZeroInflatedPoisson | ~1 | 50 | 0 | -0.0758 | -0.18 | 0.52 | 0.0% |
| incidence | SeqOneByOne:Efron | IncidGCompRiskRatio | ~1 | 50 | 1 | 0.0603 | 0.18 | 0.5 | 0.0% |
| count | Fixed:Rerandomization@0.2 | CountZeroInflatedPoisson | ~1 | 50 | 0 | -0.0776 | -0.18 | 0.55 | 0.0% |
| count | SeqOneByOne:RandomBlockSize@0.2 | CountZeroInflatedPoisson | ~1 | 50 | 0 | -0.0846 | -0.18 | 0.54 | 0.1% |
| survival | SeqOneByOne:iBCRD@0.2 | SurvivalKMDiff | ~. | 50 | 0 | 0.114 | 0.18 | 0.5 | 0.4% |
| survival | SeqOneByOne:iBCRD@0.2 | SurvivalKMDiff | ~1 | 50 | 0 | 0.114 | 0.18 | 0.5 | 0.4% |
| incidence | SeqOneByOne:PocockSimon | IncidGCompRiskRatio | ~1 | 50 | 1 | 0.056 | 0.18 | 0.48 | 0.0% |
| count | Fixed:Optimal@0.2 | CountHurdleNegBin | ~1 | 50 | 0 | -0.0584 | -0.17 | 0.55 | 1.6% |
| survival | Fixed:Blocking@0.2 | SurvivalKMDiff | ~. | 50 | 0 | 0.12 | 0.17 | 0.49 | 1.1% |
| survival | Fixed:Blocking@0.2 | SurvivalKMDiff | ~1 | 50 | 0 | 0.12 | 0.17 | 0.49 | 1.1% |
| count | Fixed:Optimal@0.2 | CountHurdlePoisson | ~1 | 50 | 0 | -0.0509 | -0.17 | 0.55 | 0.0% |
| count | SeqOneByOne:iBCRD@0.2 | CountZeroInflatedPoisson | ~1 | 50 | 0 | -0.0787 | -0.17 | 0.55 | 0.0% |
| count | Fixed:iBCRD@0.2 | CountZeroInflatedNegBin | ~1 | 50 | 0 | -0.117 | -0.17 | 0.55 | 0.0% |
| incidence | Fixed:Rerandomization | IncidGCompRiskRatio | ~. | 50 | 1 | 0.0551 | 0.17 | 0.48 | 0.0% |
| incidence | SeqOneByOne:PocockSimon | IncidGCompRiskRatio | ~. | 50 | 1 | 0.0517 | 0.17 | 0.48 | 0.0% |
| count | SeqOneByOne:Bernoulli@0.2 | CountZeroInflatedPoisson | ~1 | 50 | 0 | -0.0815 | -0.17 | 0.56 | 0.0% |
| continuous | Fixed:GreedyDOptimal@0.2 | ContinQuantileRegr | ~1 | 50 | 0 | 0.0676 | 0.17 | 0.36 | 0.0% |
| continuous | Fixed:Greedy@0.2 | ContinQuantileRegr | ~1 | 50 | 0 | 0.0676 | 0.17 | 0.36 | 0.0% |
| continuous | Fixed:OptimalBlocks@0.2 | ContinQuantileRegr | ~1 | 50 | 0 | 0.0755 | 0.17 | 0.34 | 0.0% |
| survival | SeqOneByOne:Bernoulli@0.2 | SurvivalKMDiff | ~. | 50 | 0 | 0.107 | 0.17 | 0.48 | 1.5% |
| survival | SeqOneByOne:Bernoulli@0.2 | SurvivalKMDiff | ~1 | 50 | 0 | 0.107 | 0.17 | 0.48 | 1.5% |
| survival | Fixed:OptimalBlocks@0.2 | SurvivalKMDiff | ~. | 50 | 0 | 0.107 | 0.17 | 0.49 | 1.0% |
| survival | Fixed:OptimalBlocks@0.2 | SurvivalKMDiff | ~1 | 50 | 0 | 0.107 | 0.17 | 0.49 | 1.0% |
| count | Fixed:Greedy@0.2 | CountHurdleNegBin | ~1 | 50 | 0 | -0.056 | -0.17 | 0.54 | 1.5% |
| count | Fixed:GreedyDOptimal@0.2 | CountHurdleNegBin | ~1 | 50 | 0 | -0.056 | -0.17 | 0.54 | 1.5% |
| incidence | SeqOneByOne:iBCRD | IncidGCompRiskRatio | ~1 | 50 | 1 | 0.0528 | 0.17 | 0.49 | 0.0% |
| survival | Fixed:Bernoulli@0.2 | SurvivalRestrictedMeanDiff | ~. | 200 | 0 | 0.0417 | 0.17 | 0.47 | 0.0% |
| survival | Fixed:Bernoulli@0.2 | SurvivalRestrictedMeanDiff | ~1 | 200 | 0 | 0.0417 | 0.17 | 0.47 | 0.0% |
| count | SeqOneByOne:RandomBlockSize@0.2 | CountHurdleNegBin | ~1 | 50 | 0 | -0.0687 | -0.17 | 0.54 | 1.4% |
| count | Fixed:GreedyDOptimal@0.2 | CountHurdlePoisson | ~1 | 50 | 0 | -0.0484 | -0.17 | 0.54 | 0.0% |
| count | Fixed:Greedy@0.2 | CountHurdlePoisson | ~1 | 50 | 0 | -0.0484 | -0.17 | 0.54 | 0.0% |
| count | Fixed:Bernoulli@0.2 | CountZeroInflatedNegBin | ~1 | 50 | 0 | -0.109 | -0.16 | 0.55 | 0.2% |
| survival | Fixed:GreedyDOptimal@0.2 | SurvivalKMDiff | ~. | 50 | 0 | 0.101 | 0.16 | 0.5 | 1.2% |
| survival | Fixed:GreedyDOptimal@0.2 | SurvivalKMDiff | ~1 | 50 | 0 | 0.101 | 0.16 | 0.5 | 1.2% |
| survival | Fixed:Greedy@0.2 | SurvivalKMDiff | ~. | 50 | 0 | 0.101 | 0.16 | 0.5 | 1.2% |
| survival | Fixed:Greedy@0.2 | SurvivalKMDiff | ~1 | 50 | 0 | 0.101 | 0.16 | 0.5 | 1.2% |
| incidence | SeqOneByOne:Efron | IncidGCompRiskRatio | ~. | 50 | 1 | 0.0499 | 0.16 | 0.49 | 0.0% |
| count | SeqOneByOne:RandomBlockSize@0.2 | CountHurdlePoisson | ~1 | 50 | 0 | -0.0586 | -0.16 | 0.54 | 0.0% |
| incidence | Fixed:Rerandomization | IncidGCompRiskRatio | ~1 | 50 | 1 | 0.0509 | 0.16 | 0.5 | 0.0% |
| incidence | SeqOneByOne:Urn | IncidGCompRiskRatio | ~1 | 50 | 1 | 0.0502 | 0.16 | 0.48 | 0.0% |
| incidence | SeqOneByOne:KK21 | IncidGCompRiskRatio | ~1 | 50 | 1 | 0.0476 | 0.16 | 0.49 | 0.0% |
| incidence | SeqOneByOne:KK21 | IncidKKGCompRiskRatio | ~1 | 50 | 1 | 0.0476 | 0.16 | 0.49 | 0.0% |

### Coverage at beta_T != 0

76494 power cells, 53316 with a true estimand value (calibrate_study_truths.R; none for classes that apply only to matched designs, or whose large-sample fits failed); 52410 with enough results tested. Failing cells: **36**.

Coverage for 1536 Wilcoxon cells on count and ordinal outcomes is reported outside the gate.

| response | design | class | procedure | formula | n | n_eff | order (basis) | effect | coverage | finite | note |
|---|---|---|---|---|---|---|---|---|---|---|---|
| incidence | Fixed:Rerandomization@0.2 | IncidLogRegr | wald | ~. | 50 | 50 (proxy) | 1 (assumed_default) | power80 | 0.84 **FAIL** (level 0.9, cap) | 500/500 |  |
| incidence | SeqOneByOne:Bernoulli@0.2 | IncidLogRegr | wald | ~. | 50 | 50 (proxy) | 1 (assumed_default) | power80 | 0.818 **FAIL** (level 0.9, cap) | 500/500 |  |
| incidence | SeqOneByOne:RandomBlockSize@0.2 | IncidLogRegr | wald | ~. | 50 | 50 (proxy) | 1 (assumed_default) | power80 | 0.822 **FAIL** (level 0.9, cap) | 500/500 |  |
| incidence | Fixed:Bernoulli@0.2 | IncidLogRegr | wald | ~1 | 50 | 50 (proxy) | 1 (assumed_default) | power80 | 0.842 **FAIL** (level 0.9, cap) | 500/500 |  |
| incidence | Fixed:Blocking@0.2 | IncidLogRegr | wald | ~1 | 50 | 50 (proxy) | 1 (assumed_default) | power80 | 0.836 **FAIL** (level 0.9, cap) | 500/500 |  |
| incidence | SeqOneByOne:Bernoulli@0.2 | IncidLogRegr | wald | ~1 | 50 | 50 (proxy) | 1 (assumed_default) | power80 | 0.828 **FAIL** (level 0.9, cap) | 500/500 |  |
| incidence | SeqOneByOne:RandomBlockSize@0.2 | IncidLogRegr | wald | ~1 | 50 | 50 (proxy) | 1 (assumed_default) | power80 | 0.838 **FAIL** (level 0.9, cap) | 500/500 |  |
| incidence | SeqOneByOne:Bernoulli@0.2 | IncidProbitRegr | wald | ~. | 50 | 50 (proxy) | 1 (assumed_default) | power80 | 0.836 **FAIL** (level 0.9, cap) | 500/500 |  |
| incidence | SeqOneByOne:RandomBlockSize@0.2 | IncidProbitRegr | wald | ~. | 50 | 50 (proxy) | 1 (assumed_default) | power80 | 0.836 **FAIL** (level 0.9, cap) | 500/500 |  |
| incidence | Fixed:Blocking@0.2 | IncidProbitRegr | wald | ~1 | 50 | 50 (proxy) | 1 (assumed_default) | power80 | 0.838 **FAIL** (level 0.9, cap) | 500/500 |  |
| incidence | SeqOneByOne:Bernoulli@0.2 | IncidProbitRegr | wald | ~1 | 50 | 50 (proxy) | 1 (assumed_default) | power80 | 0.832 **FAIL** (level 0.9, cap) | 500/500 |  |
| incidence | SeqOneByOne:RandomBlockSize@0.2 | IncidProbitRegr | wald | ~1 | 50 | 50 (proxy) | 1 (assumed_default) | power80 | 0.842 **FAIL** (level 0.9, cap) | 500/500 |  |
| count | Fixed:Optimal@0.2 | CountZeroInflatedNegBin | gradient | ~. | 50 | 10 | unknown | power50 | 0.834 **FAIL** (level 0.9, unknown) | 493/500 | rate unknown: open a TODO to establish it |
| count | Fixed:Greedy@0.2 | CountZeroInflatedNegBin | gradient | ~. | 50 | 10 | unknown | power80 | 0.84 **FAIL** (level 0.9, unknown) | 494/500 | rate unknown: open a TODO to establish it |
| count | Fixed:GreedyDOptimal@0.2 | CountZeroInflatedNegBin | gradient | ~. | 50 | 10 | unknown | power80 | 0.84 **FAIL** (level 0.9, unknown) | 494/500 | rate unknown: open a TODO to establish it |
| count | Fixed:Greedy | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | 50 | unknown | power20 | 0.835 **FAIL** (level 0.9, unknown) | 490/500 | rate unknown: open a TODO to establish it |
| count | Fixed:GreedyDOptimal | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | 50 | unknown | power20 | 0.835 **FAIL** (level 0.9, unknown) | 490/500 | rate unknown: open a TODO to establish it |
| count | Fixed:OptimalBlocks@0.2 | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | 10 | unknown | power20 | 0.839 **FAIL** (level 0.9, unknown) | 490/500 | rate unknown: open a TODO to establish it |
| count | Fixed:Rerandomization@0.2 | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | 10 | unknown | power20 | 0.832 **FAIL** (level 0.9, unknown) | 488/500 | rate unknown: open a TODO to establish it |
| count | Fixed:Blocking@0.2 | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | 10 | unknown | power50 | 0.837 **FAIL** (level 0.9, unknown) | 498/500 | rate unknown: open a TODO to establish it |
| count | Fixed:Greedy@0.2 | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | 10 | unknown | power50 | 0.831 **FAIL** (level 0.9, unknown) | 485/500 | rate unknown: open a TODO to establish it |
| count | Fixed:GreedyDOptimal@0.2 | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | 10 | unknown | power50 | 0.831 **FAIL** (level 0.9, unknown) | 485/500 | rate unknown: open a TODO to establish it |
| count | Fixed:Optimal@0.2 | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | 10 | unknown | power50 | 0.827 **FAIL** (level 0.9, unknown) | 492/500 | rate unknown: open a TODO to establish it |
| count | Fixed:OptimalBlocks@0.2 | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | 10 | unknown | power50 | 0.841 **FAIL** (level 0.9, unknown) | 496/500 | rate unknown: open a TODO to establish it |
| count | Fixed:Bernoulli@0.2 | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | 10 | unknown | power80 | 0.839 **FAIL** (level 0.9, unknown) | 491/500 | rate unknown: open a TODO to establish it |
| count | SeqOneByOne:Urn | CountZeroInflatedNegBin | score | ~. | 50 | 50 | unknown | power50 | 0.838 **FAIL** (level 0.9, unknown) | 493/500 | rate unknown: open a TODO to establish it |
| count | Fixed:Rerandomization@0.2 | CountZeroInflatedNegBin | wald | ~. | 50 | 10 | unknown | power20 | 0.836 **FAIL** (level 0.9, unknown) | 488/500 | rate unknown: open a TODO to establish it |
| survival | Fixed:Greedy@0.2 | SurvivalCoxPHRegr | wald | ~. | 200 | 200 (proxy) | 1 (assumed_default) | power20 | 0.898 **FAIL** (level 0.95, rate check) | 500/500 |  |
| survival | Fixed:Greedy@0.2 | SurvivalStratCoxPHRegr | wald | ~. | 200 | 200 (proxy) | 1 (assumed_default) | power20 | 0.906 **FAIL** (level 0.95, rate check) | 500/500 |  |
| survival | Fixed:GreedyDOptimal@0.2 | SurvivalStratCoxPHRegr | wald | ~. | 200 | 200 (proxy) | 1 (assumed_default) | power20 | 0.906 **FAIL** (level 0.95, rate check) | 500/500 |  |
| survival | Fixed:Greedy@0.2 | SurvivalStratCoxPHRegr | wald | ~. | 200 | 200 (proxy) | 1 (assumed_default) | power80 | 0.896 **FAIL** (level 0.95, rate check) | 500/500 |  |
| survival | Fixed:GreedyDOptimal@0.2 | SurvivalStratCoxPHRegr | wald | ~. | 200 | 200 (proxy) | 1 (assumed_default) | power80 | 0.896 **FAIL** (level 0.95, rate check) | 500/500 |  |
| survival | Fixed:Greedy@0.2 | SurvivalWeibullRegr | wald | ~. | 200 | 200 (proxy) | 1 (assumed_default) | power20 | 0.896 **FAIL** (level 0.95, rate check) | 500/500 |  |
| survival | Fixed:GreedyDOptimal@0.2 | SurvivalWeibullRegr | wald | ~. | 200 | 200 (proxy) | 1 (assumed_default) | power20 | 0.896 **FAIL** (level 0.95, rate check) | 500/500 |  |
| survival | Fixed:Greedy@0.2 | SurvivalWeibullRegr | wald | ~. | 200 | 200 (proxy) | 1 (assumed_default) | power80 | 0.9 **FAIL** (level 0.95, rate check) | 500/500 |  |
| survival | Fixed:GreedyDOptimal@0.2 | SurvivalWeibullRegr | wald | ~. | 200 | 200 (proxy) | 1 (assumed_default) | power80 | 0.9 **FAIL** (level 0.95, rate check) | 500/500 |  |

### Bias at beta_T != 0 (reported, not gated)

26250 estimand cells; flagged (z-test at 0.01 / 24405 and |bias| / SD > 0.1): **1511**.

`bias_sd_large_n` (|bias| / SD > 0.1 at the largest n, 200): **2794** of 13065 cell(s) there; reported, not part of the gate.

| response | design | class | formula | n | effect | bias | bias / SD |
|---|---|---|---|---|---|---|---|
| count | SeqOneByOne:SPBR@0.2 | AllSimpleWilcox | ~. | 200 | power80 | -0.47 | -0.92 |
| count | SeqOneByOne:SPBR@0.2 | AllSimpleWilcox | ~1 | 200 | power80 | -0.47 | -0.92 |
| count | Fixed:Optimal@0.2 | AllSimpleWilcox | ~. | 200 | power80 | -0.441 | -0.88 |
| count | Fixed:Optimal@0.2 | AllSimpleWilcox | ~1 | 200 | power80 | -0.441 | -0.88 |
| count | SeqOneByOne:KK21stepwise | AllSimpleWilcox | ~. | 200 | power80 | -0.43 | -0.87 |
| count | SeqOneByOne:KK21stepwise | AllSimpleWilcox | ~1 | 200 | power80 | -0.43 | -0.87 |
| count | SeqOneByOne:iBCRD | AllSimpleWilcox | ~. | 200 | power80 | -0.429 | -0.87 |
| count | SeqOneByOne:iBCRD | AllSimpleWilcox | ~1 | 200 | power80 | -0.429 | -0.87 |
| count | Fixed:Bernoulli | AllSimpleWilcox | ~. | 200 | power80 | -0.426 | -0.86 |
| count | Fixed:Bernoulli | AllSimpleWilcox | ~1 | 200 | power80 | -0.426 | -0.86 |
| count | SeqOneByOne:Efron | AllSimpleWilcox | ~. | 200 | power80 | -0.424 | -0.86 |
| count | SeqOneByOne:Efron | AllSimpleWilcox | ~1 | 200 | power80 | -0.424 | -0.86 |
| count | SeqOneByOne:Urn | AllSimpleWilcox | ~. | 200 | power80 | -0.424 | -0.86 |
| count | SeqOneByOne:Urn | AllSimpleWilcox | ~1 | 200 | power80 | -0.424 | -0.86 |
| count | SeqOneByOne:SPBR | AllSimpleWilcox | ~. | 200 | power80 | -0.417 | -0.84 |
| count | SeqOneByOne:SPBR | AllSimpleWilcox | ~1 | 200 | power80 | -0.417 | -0.84 |
| count | Fixed:iBCRD | AllSimpleWilcox | ~. | 200 | power80 | -0.412 | -0.84 |
| count | Fixed:iBCRD | AllSimpleWilcox | ~1 | 200 | power80 | -0.412 | -0.84 |
| count | SeqOneByOne:Bernoulli | AllSimpleWilcox | ~. | 200 | power80 | -0.412 | -0.84 |
| count | SeqOneByOne:Bernoulli | AllSimpleWilcox | ~1 | 200 | power80 | -0.412 | -0.84 |
| count | Fixed:iBCRD@0.2 | AllSimpleWilcox | ~. | 200 | power80 | -0.434 | -0.82 |
| count | Fixed:iBCRD@0.2 | AllSimpleWilcox | ~1 | 200 | power80 | -0.434 | -0.82 |
| count | SeqOneByOne:KK21 | AllSimpleWilcox | ~. | 200 | power80 | -0.404 | -0.82 |
| count | SeqOneByOne:KK21 | AllSimpleWilcox | ~1 | 200 | power80 | -0.404 | -0.82 |
| count | SeqOneByOne:PocockSimon | AllSimpleWilcox | ~. | 200 | power80 | -0.402 | -0.82 |
| count | SeqOneByOne:PocockSimon | AllSimpleWilcox | ~1 | 200 | power80 | -0.402 | -0.82 |
| count | SeqOneByOne:KK14 | AllSimpleWilcox | ~. | 200 | power80 | -0.398 | -0.81 |
| count | SeqOneByOne:KK14 | AllSimpleWilcox | ~1 | 200 | power80 | -0.398 | -0.81 |
| count | SeqOneByOne:RandomBlockSize@0.2 | AllSimpleWilcox | ~. | 200 | power50 | 0.408 | 0.81 |
| count | SeqOneByOne:RandomBlockSize@0.2 | AllSimpleWilcox | ~1 | 200 | power50 | 0.408 | 0.81 |
(30 shown of 2794; all in `nonnull_bias_summary.csv`.)

| response | design | class | formula | n | effect | true value | bias | bias / SD |
|---|---|---|---|---|---|---|---|---|
| count | SeqOneByOne:SPBR@0.2 | AllSimpleWilcox | ~. | 200 | power80 | 1 | -0.47 | -0.92 |
| count | SeqOneByOne:SPBR@0.2 | AllSimpleWilcox | ~1 | 200 | power80 | 1 | -0.47 | -0.92 |
| count | Fixed:Optimal@0.2 | AllSimpleWilcox | ~. | 200 | power80 | 1 | -0.441 | -0.88 |
| count | Fixed:Optimal@0.2 | AllSimpleWilcox | ~1 | 200 | power80 | 1 | -0.441 | -0.88 |
| count | SeqOneByOne:KK21stepwise | AllSimpleWilcox | ~. | 200 | power80 | 1 | -0.43 | -0.87 |
| count | SeqOneByOne:KK21stepwise | AllSimpleWilcox | ~1 | 200 | power80 | 1 | -0.43 | -0.87 |
| count | SeqOneByOne:iBCRD | AllSimpleWilcox | ~. | 200 | power80 | 1 | -0.429 | -0.87 |
| count | SeqOneByOne:iBCRD | AllSimpleWilcox | ~1 | 200 | power80 | 1 | -0.429 | -0.87 |
| count | Fixed:Bernoulli | AllSimpleWilcox | ~. | 200 | power80 | 1 | -0.426 | -0.86 |
| count | Fixed:Bernoulli | AllSimpleWilcox | ~1 | 200 | power80 | 1 | -0.426 | -0.86 |
| count | SeqOneByOne:Efron | AllSimpleWilcox | ~. | 200 | power80 | 1 | -0.424 | -0.86 |
| count | SeqOneByOne:Efron | AllSimpleWilcox | ~1 | 200 | power80 | 1 | -0.424 | -0.86 |
| count | SeqOneByOne:Urn | AllSimpleWilcox | ~. | 200 | power80 | 1 | -0.424 | -0.86 |
| count | SeqOneByOne:Urn | AllSimpleWilcox | ~1 | 200 | power80 | 1 | -0.424 | -0.86 |
| count | SeqOneByOne:SPBR | AllSimpleWilcox | ~. | 200 | power80 | 1 | -0.417 | -0.84 |
| count | SeqOneByOne:SPBR | AllSimpleWilcox | ~1 | 200 | power80 | 1 | -0.417 | -0.84 |
| count | Fixed:iBCRD | AllSimpleWilcox | ~. | 200 | power80 | 1 | -0.412 | -0.84 |
| count | Fixed:iBCRD | AllSimpleWilcox | ~1 | 200 | power80 | 1 | -0.412 | -0.84 |
| count | SeqOneByOne:Bernoulli | AllSimpleWilcox | ~. | 200 | power80 | 1 | -0.412 | -0.84 |
| count | SeqOneByOne:Bernoulli | AllSimpleWilcox | ~1 | 200 | power80 | 1 | -0.412 | -0.84 |
| count | Fixed:iBCRD@0.2 | AllSimpleWilcox | ~. | 200 | power80 | 1 | -0.434 | -0.82 |
| count | Fixed:iBCRD@0.2 | AllSimpleWilcox | ~1 | 200 | power80 | 1 | -0.434 | -0.82 |
| count | SeqOneByOne:KK21 | AllSimpleWilcox | ~. | 200 | power80 | 1 | -0.404 | -0.82 |
| count | SeqOneByOne:KK21 | AllSimpleWilcox | ~1 | 200 | power80 | 1 | -0.404 | -0.82 |
| count | SeqOneByOne:PocockSimon | AllSimpleWilcox | ~. | 200 | power80 | 1 | -0.402 | -0.82 |
| count | SeqOneByOne:PocockSimon | AllSimpleWilcox | ~1 | 200 | power80 | 1 | -0.402 | -0.82 |
| count | SeqOneByOne:KK14 | AllSimpleWilcox | ~. | 200 | power80 | 1 | -0.398 | -0.81 |
| count | SeqOneByOne:KK14 | AllSimpleWilcox | ~1 | 200 | power80 | 1 | -0.398 | -0.81 |
| count | SeqOneByOne:RandomBlockSize@0.2 | AllSimpleWilcox | ~. | 200 | power50 | 0 | 0.408 | 0.81 |
| count | SeqOneByOne:RandomBlockSize@0.2 | AllSimpleWilcox | ~1 | 200 | power50 | 0 | 0.408 | 0.81 |
| count | Fixed:MatchingGreedyPairSwitching | AllSimpleWilcox | ~. | 200 | power80 | 1 | -0.394 | -0.81 |
| count | Fixed:MatchingGreedyPairSwitching | AllSimpleWilcox | ~1 | 200 | power80 | 1 | -0.394 | -0.81 |
| count | Fixed:Rerandomization | AllSimpleWilcox | ~. | 200 | power80 | 1 | -0.393 | -0.8 |
| count | Fixed:Rerandomization | AllSimpleWilcox | ~1 | 200 | power80 | 1 | -0.393 | -0.8 |
| count | Fixed:OptimalBlocks@0.2 | AllSimpleWilcox | ~. | 200 | power80 | 1 | -0.407 | -0.8 |
| count | Fixed:OptimalBlocks@0.2 | AllSimpleWilcox | ~1 | 200 | power80 | 1 | -0.407 | -0.8 |
| count | Fixed:Blocking | AllSimpleWilcox | ~. | 200 | power80 | 1 | -0.392 | -0.8 |
| count | Fixed:Blocking | AllSimpleWilcox | ~1 | 200 | power80 | 1 | -0.392 | -0.8 |
| count | Fixed:Blocking@0.2 | AllSimpleWilcox | ~. | 200 | power50 | 0 | 0.394 | 0.8 |
| count | Fixed:Blocking@0.2 | AllSimpleWilcox | ~1 | 200 | power50 | 0 | 0.394 | 0.8 |
| count | SeqOneByOne:Bernoulli@0.2 | AllSimpleWilcox | ~. | 200 | power80 | 1 | -0.42 | -0.79 |
| count | SeqOneByOne:Bernoulli@0.2 | AllSimpleWilcox | ~1 | 200 | power80 | 1 | -0.42 | -0.79 |
| count | SeqOneByOne:iBCRD@0.2 | AllSimpleWilcox | ~. | 200 | power80 | 1 | -0.409 | -0.79 |
| count | SeqOneByOne:iBCRD@0.2 | AllSimpleWilcox | ~1 | 200 | power80 | 1 | -0.409 | -0.79 |
| count | SeqOneByOne:RandomBlockSize | AllSimpleWilcox | ~. | 200 | power80 | 1 | -0.386 | -0.79 |
| count | SeqOneByOne:RandomBlockSize | AllSimpleWilcox | ~1 | 200 | power80 | 1 | -0.386 | -0.79 |
| count | Fixed:OptimalBlocks | AllSimpleWilcox | ~. | 200 | power80 | 1 | -0.384 | -0.79 |
| count | Fixed:OptimalBlocks | AllSimpleWilcox | ~1 | 200 | power80 | 1 | -0.384 | -0.79 |
| count | Fixed:GreedyDOptimal@0.2 | AllSimpleWilcox | ~. | 200 | power80 | 1 | -0.383 | -0.79 |
| count | Fixed:GreedyDOptimal@0.2 | AllSimpleWilcox | ~1 | 200 | power80 | 1 | -0.383 | -0.79 |
| count | Fixed:Greedy@0.2 | AllSimpleWilcox | ~. | 200 | power80 | 1 | -0.383 | -0.79 |
| count | Fixed:Greedy@0.2 | AllSimpleWilcox | ~1 | 200 | power80 | 1 | -0.383 | -0.79 |
| count | SeqOneByOne:iBCRD@0.2 | AllSimpleWilcox | ~. | 200 | power50 | 0 | 0.39 | 0.78 |
| count | SeqOneByOne:iBCRD@0.2 | AllSimpleWilcox | ~1 | 200 | power50 | 0 | 0.39 | 0.78 |
| count | Fixed:iBCRD@0.2 | AllSimpleWilcox | ~. | 200 | power50 | 0 | 0.394 | 0.77 |
| count | Fixed:iBCRD@0.2 | AllSimpleWilcox | ~1 | 200 | power50 | 0 | 0.394 | 0.77 |
| count | SeqOneByOne:Atkinson | AllSimpleWilcox | ~. | 200 | power80 | 1 | -0.372 | -0.77 |
| count | SeqOneByOne:Atkinson | AllSimpleWilcox | ~1 | 200 | power80 | 1 | -0.372 | -0.77 |
| count | Fixed:Greedy | AllSimpleWilcox | ~. | 200 | power80 | 1 | -0.369 | -0.76 |
| count | Fixed:Greedy | AllSimpleWilcox | ~1 | 200 | power80 | 1 | -0.369 | -0.76 |
| count | Fixed:GreedyDOptimal | AllSimpleWilcox | ~. | 200 | power80 | 1 | -0.369 | -0.76 |
| count | Fixed:GreedyDOptimal | AllSimpleWilcox | ~1 | 200 | power80 | 1 | -0.369 | -0.76 |
| count | SeqOneByOne:Bernoulli@0.2 | AllSimpleWilcox | ~. | 200 | power50 | 0 | 0.369 | 0.75 |
| count | SeqOneByOne:Bernoulli@0.2 | AllSimpleWilcox | ~1 | 200 | power50 | 0 | 0.369 | 0.75 |
| count | Fixed:Rerandomization@0.2 | AllSimpleWilcox | ~. | 200 | power80 | 1 | -0.367 | -0.74 |
| count | Fixed:Rerandomization@0.2 | AllSimpleWilcox | ~1 | 200 | power80 | 1 | -0.367 | -0.74 |
| count | Fixed:Bernoulli@0.2 | AllSimpleWilcox | ~. | 200 | power80 | 1 | -0.393 | -0.74 |
| count | Fixed:Bernoulli@0.2 | AllSimpleWilcox | ~1 | 200 | power80 | 1 | -0.393 | -0.74 |
| count | SeqOneByOne:RandomBlockSize@0.2 | AllSimpleWilcox | ~. | 200 | power80 | 1 | -0.387 | -0.73 |
| count | SeqOneByOne:RandomBlockSize@0.2 | AllSimpleWilcox | ~1 | 200 | power80 | 1 | -0.387 | -0.73 |
| count | Fixed:Bernoulli@0.2 | AllSimpleWilcox | ~. | 200 | power50 | 0 | 0.372 | 0.73 |
| count | Fixed:Bernoulli@0.2 | AllSimpleWilcox | ~1 | 200 | power50 | 0 | 0.372 | 0.73 |
| count | Fixed:BinaryMatch | AllSimpleWilcox | ~. | 200 | power80 | 1 | -0.346 | -0.73 |
| count | Fixed:BinaryMatch | AllSimpleWilcox | ~1 | 200 | power80 | 1 | -0.346 | -0.73 |
| count | Fixed:Blocking | AllSimpleWilcox | ~. | 200 | power50 | 0 | 0.345 | 0.73 |
| count | Fixed:Blocking | AllSimpleWilcox | ~1 | 200 | power50 | 0 | 0.345 | 0.73 |
| count | Fixed:Blocking@0.2 | AllSimpleWilcox | ~. | 200 | power80 | 1 | -0.367 | -0.72 |
| count | Fixed:Blocking@0.2 | AllSimpleWilcox | ~1 | 200 | power80 | 1 | -0.367 | -0.72 |
| count | Fixed:Rerandomization@0.2 | AllSimpleWilcox | ~. | 200 | power50 | 0 | 0.34 | 0.72 |
| count | Fixed:Rerandomization@0.2 | AllSimpleWilcox | ~1 | 200 | power50 | 0 | 0.34 | 0.72 |
| count | SeqOneByOne:RandomBlockSize | AllSimpleWilcox | ~. | 200 | power50 | 0 | 0.34 | 0.72 |
| count | SeqOneByOne:RandomBlockSize | AllSimpleWilcox | ~1 | 200 | power50 | 0 | 0.34 | 0.72 |
| count | Fixed:OptimalBlocks@0.2 | AllSimpleWilcox | ~. | 200 | power50 | 0 | 0.345 | 0.71 |
| count | Fixed:OptimalBlocks@0.2 | AllSimpleWilcox | ~1 | 200 | power50 | 0 | 0.345 | 0.71 |
| count | Fixed:Bernoulli | AllSimpleWilcox | ~. | 200 | power50 | 0 | 0.336 | 0.7 |
| count | Fixed:Bernoulli | AllSimpleWilcox | ~1 | 200 | power50 | 0 | 0.336 | 0.7 |
| count | SeqOneByOne:SPBR@0.2 | AllSimpleWilcox | ~. | 200 | power50 | 0 | 0.354 | 0.7 |
| count | SeqOneByOne:SPBR@0.2 | AllSimpleWilcox | ~1 | 200 | power50 | 0 | 0.354 | 0.7 |
| count | Fixed:iBCRD | AllSimpleWilcox | ~. | 200 | power50 | 0 | 0.332 | 0.7 |
| count | Fixed:iBCRD | AllSimpleWilcox | ~1 | 200 | power50 | 0 | 0.332 | 0.7 |
| count | SeqOneByOne:Urn | AllSimpleWilcox | ~. | 200 | power50 | 0 | 0.33 | 0.69 |
| count | SeqOneByOne:Urn | AllSimpleWilcox | ~1 | 200 | power50 | 0 | 0.33 | 0.69 |
| count | Fixed:Optimal | AllSimpleWilcox | ~. | 200 | power80 | 1 | -0.325 | -0.69 |
| count | Fixed:Optimal | AllSimpleWilcox | ~1 | 200 | power80 | 1 | -0.325 | -0.69 |
| count | SeqOneByOne:iBCRD | AllSimpleWilcox | ~. | 200 | power50 | 0 | 0.322 | 0.69 |
| count | SeqOneByOne:iBCRD | AllSimpleWilcox | ~1 | 200 | power50 | 0 | 0.322 | 0.69 |
| count | SeqOneByOne:Bernoulli | AllSimpleWilcox | ~. | 200 | power50 | 0 | 0.324 | 0.69 |
| count | SeqOneByOne:Bernoulli | AllSimpleWilcox | ~1 | 200 | power50 | 0 | 0.324 | 0.69 |
| count | SeqOneByOne:SPBR | AllSimpleWilcox | ~. | 200 | power50 | 0 | 0.319 | 0.68 |
| count | SeqOneByOne:SPBR | AllSimpleWilcox | ~1 | 200 | power50 | 0 | 0.319 | 0.68 |
| count | Fixed:GreedyDOptimal@0.2 | AllSimpleWilcox | ~. | 200 | power50 | 0 | 0.319 | 0.68 |
| count | Fixed:GreedyDOptimal@0.2 | AllSimpleWilcox | ~1 | 200 | power50 | 0 | 0.319 | 0.68 |
| count | Fixed:Greedy@0.2 | AllSimpleWilcox | ~. | 200 | power50 | 0 | 0.319 | 0.68 |
| count | Fixed:Greedy@0.2 | AllSimpleWilcox | ~1 | 200 | power50 | 0 | 0.319 | 0.68 |
| count | Fixed:Optimal@0.2 | AllSimpleWilcox | ~. | 200 | power50 | 0 | 0.315 | 0.67 |
| count | Fixed:Optimal@0.2 | AllSimpleWilcox | ~1 | 200 | power50 | 0 | 0.315 | 0.67 |
| count | Fixed:OptimalBlocks | AllSimpleWilcox | ~. | 200 | power50 | 0 | 0.311 | 0.67 |
| count | Fixed:OptimalBlocks | AllSimpleWilcox | ~1 | 200 | power50 | 0 | 0.311 | 0.67 |
| count | SeqOneByOne:PocockSimon | AllSimpleWilcox | ~. | 200 | power50 | 0 | 0.31 | 0.67 |
| count | SeqOneByOne:PocockSimon | AllSimpleWilcox | ~1 | 200 | power50 | 0 | 0.31 | 0.67 |
| count | SeqOneByOne:Efron | AllSimpleWilcox | ~. | 200 | power50 | 0 | 0.308 | 0.67 |
| count | SeqOneByOne:Efron | AllSimpleWilcox | ~1 | 200 | power50 | 0 | 0.308 | 0.67 |
| count | SeqOneByOne:Atkinson | AllSimpleWilcox | ~. | 200 | power50 | 0 | 0.29 | 0.64 |
| count | SeqOneByOne:Atkinson | AllSimpleWilcox | ~1 | 200 | power50 | 0 | 0.29 | 0.64 |
| count | Fixed:Rerandomization | AllSimpleWilcox | ~. | 200 | power50 | 0 | 0.286 | 0.63 |
| count | Fixed:Rerandomization | AllSimpleWilcox | ~1 | 200 | power50 | 0 | 0.286 | 0.63 |
| count | Fixed:MatchingGreedyPairSwitching | AllSimpleWilcox | ~. | 200 | power50 | 0 | 0.284 | 0.63 |
| count | Fixed:MatchingGreedyPairSwitching | AllSimpleWilcox | ~1 | 200 | power50 | 0 | 0.284 | 0.63 |
| count | SeqOneByOne:KK14 | AllSimpleWilcox | ~. | 200 | power50 | 0 | 0.28 | 0.62 |
| count | SeqOneByOne:KK14 | AllSimpleWilcox | ~1 | 200 | power50 | 0 | 0.28 | 0.62 |
| count | Fixed:BinaryMatch | AllSimpleWilcox | ~. | 200 | power50 | 0 | 0.272 | 0.61 |
| count | Fixed:BinaryMatch | AllSimpleWilcox | ~1 | 200 | power50 | 0 | 0.272 | 0.61 |
| count | Fixed:Optimal | AllSimpleWilcox | ~. | 200 | power50 | 0 | 0.252 | 0.58 |
| count | Fixed:Optimal | AllSimpleWilcox | ~1 | 200 | power50 | 0 | 0.252 | 0.58 |
| count | SeqOneByOne:KK21stepwise | AllSimpleWilcox | ~. | 200 | power50 | 0 | 0.252 | 0.58 |
| count | SeqOneByOne:KK21stepwise | AllSimpleWilcox | ~1 | 200 | power50 | 0 | 0.252 | 0.58 |
| count | SeqOneByOne:KK21 | AllSimpleWilcox | ~. | 200 | power50 | 0 | 0.251 | 0.58 |
| count | SeqOneByOne:KK21 | AllSimpleWilcox | ~1 | 200 | power50 | 0 | 0.251 | 0.58 |
| count | Fixed:Greedy | AllSimpleWilcox | ~. | 200 | power50 | 0 | 0.243 | 0.57 |
| count | Fixed:Greedy | AllSimpleWilcox | ~1 | 200 | power50 | 0 | 0.243 | 0.57 |
| count | Fixed:GreedyDOptimal | AllSimpleWilcox | ~. | 200 | power50 | 0 | 0.243 | 0.57 |
| count | Fixed:GreedyDOptimal | AllSimpleWilcox | ~1 | 200 | power50 | 0 | 0.243 | 0.57 |
| count | SeqOneByOne:RandomBlockSize@0.2 | AllSimpleWilcox | ~. | 200 | power20 | 0 | 0.216 | 0.5 |
| count | SeqOneByOne:RandomBlockSize@0.2 | AllSimpleWilcox | ~1 | 200 | power20 | 0 | 0.216 | 0.5 |
| count | Fixed:OptimalBlocks@0.2 | AllSimpleWilcox | ~. | 200 | power20 | 0 | 0.194 | 0.48 |
| count | Fixed:OptimalBlocks@0.2 | AllSimpleWilcox | ~1 | 200 | power20 | 0 | 0.194 | 0.48 |
| count | Fixed:Rerandomization@0.2 | AllSimpleWilcox | ~. | 200 | power20 | 0 | 0.188 | 0.47 |
| count | Fixed:Rerandomization@0.2 | AllSimpleWilcox | ~1 | 200 | power20 | 0 | 0.188 | 0.47 |
| count | Fixed:iBCRD@0.2 | AllSimpleWilcox | ~. | 200 | power20 | 0 | 0.199 | 0.45 |
| count | Fixed:iBCRD@0.2 | AllSimpleWilcox | ~1 | 200 | power20 | 0 | 0.199 | 0.45 |
| count | SeqOneByOne:Bernoulli@0.2 | AllSimpleWilcox | ~. | 200 | power20 | 0 | 0.196 | 0.45 |
| count | SeqOneByOne:Bernoulli@0.2 | AllSimpleWilcox | ~1 | 200 | power20 | 0 | 0.196 | 0.45 |
| count | SeqOneByOne:iBCRD@0.2 | AllSimpleWilcox | ~. | 200 | power20 | 0 | 0.196 | 0.45 |
| count | SeqOneByOne:iBCRD@0.2 | AllSimpleWilcox | ~1 | 200 | power20 | 0 | 0.196 | 0.45 |
| count | Fixed:Bernoulli@0.2 | AllSimpleWilcox | ~. | 200 | power20 | 0 | 0.192 | 0.44 |
| count | Fixed:Bernoulli@0.2 | AllSimpleWilcox | ~1 | 200 | power20 | 0 | 0.192 | 0.44 |
| count | SeqOneByOne:RandomBlockSize | AllSimpleWilcox | ~. | 200 | power20 | 0 | 0.164 | 0.43 |
| count | SeqOneByOne:RandomBlockSize | AllSimpleWilcox | ~1 | 200 | power20 | 0 | 0.164 | 0.43 |
| count | SeqOneByOne:SPBR@0.2 | AllSimpleWilcox | ~. | 200 | power20 | 0 | 0.172 | 0.41 |
| count | SeqOneByOne:SPBR@0.2 | AllSimpleWilcox | ~1 | 200 | power20 | 0 | 0.172 | 0.41 |
| count | SeqOneByOne:PocockSimon | AllSimpleWilcox | ~. | 200 | power20 | 0 | 0.146 | 0.41 |
| count | SeqOneByOne:PocockSimon | AllSimpleWilcox | ~1 | 200 | power20 | 0 | 0.146 | 0.41 |
| count | Fixed:Blocking@0.2 | AllSimpleWilcox | ~. | 200 | power20 | 0 | 0.176 | 0.4 |
| count | Fixed:Blocking@0.2 | AllSimpleWilcox | ~1 | 200 | power20 | 0 | 0.176 | 0.4 |
| count | SeqOneByOne:iBCRD | AllSimpleWilcox | ~. | 200 | power20 | 0 | 0.137 | 0.39 |
| count | SeqOneByOne:iBCRD | AllSimpleWilcox | ~1 | 200 | power20 | 0 | 0.137 | 0.39 |
| count | SeqOneByOne:SPBR | AllSimpleWilcox | ~. | 200 | power20 | 0 | 0.132 | 0.39 |
| count | SeqOneByOne:SPBR | AllSimpleWilcox | ~1 | 200 | power20 | 0 | 0.132 | 0.39 |
| count | Fixed:Blocking | AllSimpleWilcox | ~. | 200 | power20 | 0 | 0.14 | 0.38 |
| count | Fixed:Blocking | AllSimpleWilcox | ~1 | 200 | power20 | 0 | 0.14 | 0.38 |
| count | Fixed:GreedyDOptimal@0.2 | AllSimpleWilcox | ~. | 200 | power20 | 0 | 0.129 | 0.38 |
| count | Fixed:GreedyDOptimal@0.2 | AllSimpleWilcox | ~1 | 200 | power20 | 0 | 0.129 | 0.38 |
| count | Fixed:Greedy@0.2 | AllSimpleWilcox | ~. | 200 | power20 | 0 | 0.129 | 0.38 |
| count | Fixed:Greedy@0.2 | AllSimpleWilcox | ~1 | 200 | power20 | 0 | 0.129 | 0.38 |
| count | Fixed:iBCRD | AllSimpleWilcox | ~. | 200 | power20 | 0 | 0.132 | 0.38 |
| count | Fixed:iBCRD | AllSimpleWilcox | ~1 | 200 | power20 | 0 | 0.132 | 0.38 |
| count | SeqOneByOne:Urn | AllSimpleWilcox | ~. | 200 | power20 | 0 | 0.129 | 0.37 |
| count | SeqOneByOne:Urn | AllSimpleWilcox | ~1 | 200 | power20 | 0 | 0.129 | 0.37 |
| count | SeqOneByOne:Efron | AllSimpleWilcox | ~. | 200 | power20 | 0 | 0.124 | 0.37 |
| count | SeqOneByOne:Efron | AllSimpleWilcox | ~1 | 200 | power20 | 0 | 0.124 | 0.37 |
| count | Fixed:Bernoulli | AllSimpleWilcox | ~. | 200 | power20 | 0 | 0.124 | 0.36 |
| count | Fixed:Bernoulli | AllSimpleWilcox | ~1 | 200 | power20 | 0 | 0.124 | 0.36 |
| count | Fixed:OptimalBlocks | AllSimpleWilcox | ~. | 200 | power20 | 0 | 0.111 | 0.35 |
| count | Fixed:OptimalBlocks | AllSimpleWilcox | ~1 | 200 | power20 | 0 | 0.111 | 0.35 |
| ordinal | SeqOneByOne:RandomBlockSize | OrdinalStereotypeLogitRegr | ~. | 200 | power80 | 1.06 | 0.166 | 0.34 |
| count | Fixed:Optimal@0.2 | AllSimpleWilcox | ~. | 200 | power20 | 0 | 0.119 | 0.34 |
| count | Fixed:Optimal@0.2 | AllSimpleWilcox | ~1 | 200 | power20 | 0 | 0.119 | 0.34 |
| count | SeqOneByOne:Atkinson | AllSimpleWilcox | ~. | 200 | power20 | 0 | 0.106 | 0.34 |
| count | SeqOneByOne:Atkinson | AllSimpleWilcox | ~1 | 200 | power20 | 0 | 0.106 | 0.34 |
| count | Fixed:Rerandomization | AllSimpleWilcox | ~. | 200 | power20 | 0 | 0.105 | 0.34 |
| count | Fixed:Rerandomization | AllSimpleWilcox | ~1 | 200 | power20 | 0 | 0.105 | 0.34 |
| count | SeqOneByOne:Bernoulli | AllSimpleWilcox | ~. | 200 | power20 | 0 | 0.11 | 0.33 |
| count | SeqOneByOne:Bernoulli | AllSimpleWilcox | ~1 | 200 | power20 | 0 | 0.11 | 0.33 |
| ordinal | SeqOneByOne:Bernoulli | AllSimpleWilcox | ~. | 200 | power80 | 0 | 0.09 | 0.31 |
| ordinal | SeqOneByOne:Bernoulli | AllSimpleWilcox | ~1 | 200 | power80 | 0 | 0.09 | 0.31 |
| count | SeqOneByOne:KK14 | AllSimpleWilcox | ~. | 200 | power20 | 0 | 0.088 | 0.31 |
| count | SeqOneByOne:KK14 | AllSimpleWilcox | ~1 | 200 | power20 | 0 | 0.088 | 0.31 |
| ordinal | SeqOneByOne:SPBR | OrdinalStereotypeLogitRegr | ~. | 200 | power80 | 1.06 | 0.144 | 0.31 |
| ordinal | SeqOneByOne:SPBR@0.2 | AllSimpleWilcox | ~. | 200 | power80 | 0 | 0.086 | 0.31 |
| ordinal | SeqOneByOne:SPBR@0.2 | AllSimpleWilcox | ~1 | 200 | power80 | 0 | 0.086 | 0.31 |
| ordinal | Fixed:OptimalBlocks | OrdinalCauchitRegr | ~. | 200 | power80 | 0.737 | 0.0978 | 0.3 |
| ordinal | Fixed:iBCRD | OrdinalStereotypeLogitRegr | ~. | 200 | power80 | 1.06 | 0.145 | 0.3 |
| ordinal | Fixed:Blocking | OrdinalCauchitRegr | ~. | 200 | power80 | 0.737 | 0.0908 | 0.3 |
| ordinal | SeqOneByOne:Bernoulli@0.2 | AllSimpleWilcox | ~. | 200 | power80 | 0 | 0.082 | 0.3 |
| ordinal | SeqOneByOne:Bernoulli@0.2 | AllSimpleWilcox | ~1 | 200 | power80 | 0 | 0.082 | 0.3 |
| continuous | Fixed:GreedyDOptimal@0.2 | ContinQuantileRegr | ~1 | 200 | power80 | 0.409 | -0.0674 | -0.3 |
| continuous | Fixed:Greedy@0.2 | ContinQuantileRegr | ~1 | 200 | power80 | 0.409 | -0.0674 | -0.3 |
| ordinal | Fixed:Bernoulli | OrdinalStereotypeLogitRegr | ~. | 200 | power80 | 1.06 | 0.144 | 0.3 |
| ordinal | Fixed:MatchingGreedyPairSwitching | OrdinalStereotypeLogitRegr | ~. | 200 | power80 | 1.06 | 0.138 | 0.3 |
| count | SeqOneByOne:KK21 | AllSimpleWilcox | ~. | 200 | power20 | 0 | 0.084 | 0.29 |
| count | SeqOneByOne:KK21 | AllSimpleWilcox | ~1 | 200 | power20 | 0 | 0.084 | 0.29 |
| ordinal | SeqOneByOne:RandomBlockSize | AllSimpleWilcox | ~. | 200 | power80 | 0 | 0.08 | 0.29 |
| ordinal | SeqOneByOne:RandomBlockSize | AllSimpleWilcox | ~1 | 200 | power80 | 0 | 0.08 | 0.29 |
| survival | Fixed:Blocking@0.2 | SurvivalRestrictedMeanDiff | ~. | 200 | power50 | 0.255 | 0.0893 | 0.29 |
| survival | Fixed:Blocking@0.2 | SurvivalRestrictedMeanDiff | ~1 | 200 | power50 | 0.255 | 0.0893 | 0.29 |
| ordinal | SeqOneByOne:Urn | AllSimpleWilcox | ~. | 200 | power80 | 0 | 0.078 | 0.29 |
| ordinal | SeqOneByOne:Urn | AllSimpleWilcox | ~1 | 200 | power80 | 0 | 0.078 | 0.29 |
| ordinal | Fixed:Optimal@0.2 | AllSimpleWilcox | ~. | 200 | power80 | 0 | 0.077 | 0.29 |
| ordinal | Fixed:Optimal@0.2 | AllSimpleWilcox | ~1 | 200 | power80 | 0 | 0.077 | 0.29 |
| ordinal | Fixed:Bernoulli@0.2 | OrdinalCauchitRegr | ~. | 200 | power80 | 0.732 | 0.112 | 0.29 |
| count | SeqOneByOne:KK21stepwise | AllSimpleWilcox | ~. | 200 | power20 | 0 | 0.076 | 0.29 |
| count | SeqOneByOne:KK21stepwise | AllSimpleWilcox | ~1 | 200 | power20 | 0 | 0.076 | 0.29 |
| ordinal | SeqOneByOne:PocockSimon | AllSimpleWilcox | ~. | 200 | power80 | 0 | 0.076 | 0.29 |
| ordinal | SeqOneByOne:PocockSimon | AllSimpleWilcox | ~1 | 200 | power80 | 0 | 0.076 | 0.29 |
| ordinal | Fixed:Rerandomization | OrdinalStereotypeLogitRegr | ~. | 200 | power80 | 1.06 | 0.139 | 0.29 |
| ordinal | SeqOneByOne:Efron | AllSimpleWilcox | ~. | 200 | power80 | 0 | 0.075 | 0.29 |
| ordinal | SeqOneByOne:Efron | AllSimpleWilcox | ~1 | 200 | power80 | 0 | 0.075 | 0.29 |
| ordinal | SeqOneByOne:Bernoulli@0.2 | OrdinalStereotypeLogitRegr | ~. | 200 | power80 | 1.09 | 0.169 | 0.28 |
| survival | SeqOneByOne:RandomBlockSize@0.2 | SurvivalRestrictedMeanDiff | ~. | 200 | power50 | 0.212 | 0.0892 | 0.28 |
| survival | SeqOneByOne:RandomBlockSize@0.2 | SurvivalRestrictedMeanDiff | ~1 | 200 | power50 | 0.212 | 0.0892 | 0.28 |
| ordinal | Fixed:MatchingGreedyPairSwitching | OrdinalCauchitRegr | ~. | 200 | power80 | 0.737 | 0.0852 | 0.28 |
| ordinal | SeqOneByOne:KK21 | OrdinalStereotypeLogitRegr | ~. | 200 | power80 | 1.06 | 0.135 | 0.28 |
| ordinal | Fixed:OptimalBlocks@0.2 | OrdinalCauchitRegr | ~. | 200 | power80 | 0.732 | 0.111 | 0.28 |
| ordinal | Fixed:Bernoulli | AllSimpleWilcox | ~. | 200 | power80 | 0 | 0.074 | 0.28 |
| ordinal | Fixed:Bernoulli | AllSimpleWilcox | ~1 | 200 | power80 | 0 | 0.074 | 0.28 |
| ordinal | SeqOneByOne:iBCRD@0.2 | AllSimpleWilcox | ~. | 200 | power80 | 0 | 0.074 | 0.28 |
| ordinal | SeqOneByOne:iBCRD@0.2 | AllSimpleWilcox | ~1 | 200 | power80 | 0 | 0.074 | 0.28 |
| ordinal | SeqOneByOne:RandomBlockSize@0.2 | AllSimpleWilcox | ~. | 200 | power80 | 0 | 0.074 | 0.28 |
| ordinal | SeqOneByOne:RandomBlockSize@0.2 | AllSimpleWilcox | ~1 | 200 | power80 | 0 | 0.074 | 0.28 |
| ordinal | SeqOneByOne:iBCRD@0.2 | OrdinalStereotypeLogitRegr | ~. | 200 | power80 | 1.09 | 0.17 | 0.28 |
| ordinal | Fixed:OptimalBlocks | AllSimpleWilcox | ~. | 200 | power80 | 0 | 0.072 | 0.28 |
| ordinal | Fixed:OptimalBlocks | AllSimpleWilcox | ~1 | 200 | power80 | 0 | 0.072 | 0.28 |
| ordinal | SeqOneByOne:iBCRD | AllSimpleWilcox | ~. | 200 | power80 | 0 | 0.072 | 0.28 |
| ordinal | SeqOneByOne:iBCRD | AllSimpleWilcox | ~1 | 200 | power80 | 0 | 0.072 | 0.28 |
| ordinal | SeqOneByOne:KK14 | OrdinalStereotypeLogitRegr | ~. | 200 | power80 | 1.06 | 0.128 | 0.28 |
| ordinal | Fixed:Optimal | OrdinalCauchitRegr | ~. | 200 | power80 | 0.737 | 0.0846 | 0.27 |
| survival | Fixed:Rerandomization@0.2 | SurvivalRestrictedMeanDiff | ~. | 200 | power50 | 0.255 | 0.0754 | 0.27 |
| survival | Fixed:Rerandomization@0.2 | SurvivalRestrictedMeanDiff | ~1 | 200 | power50 | 0.255 | 0.0754 | 0.27 |
| ordinal | SeqOneByOne:Bernoulli | OrdinalStereotypeLogitRegr | ~. | 200 | power80 | 1.06 | 0.128 | 0.27 |
| ordinal | Fixed:OptimalBlocks@0.2 | AllSimpleWilcox | ~. | 200 | power80 | 0 | 0.068 | 0.27 |
| ordinal | Fixed:OptimalBlocks@0.2 | AllSimpleWilcox | ~1 | 200 | power80 | 0 | 0.068 | 0.27 |
| ordinal | Fixed:GreedyDOptimal | OrdinalCauchitRegr | ~. | 200 | power80 | 0.737 | 0.0763 | 0.27 |
| count | Fixed:Optimal | AllSimpleWilcox | ~. | 200 | power20 | 0 | 0.067 | 0.27 |
| count | Fixed:Optimal | AllSimpleWilcox | ~1 | 200 | power20 | 0 | 0.067 | 0.27 |
| ordinal | Fixed:Greedy | OrdinalCauchitRegr | ~. | 200 | power80 | 0.737 | 0.0758 | 0.27 |
| ordinal | Fixed:BinaryMatch | OrdinalStereotypeLogitRegr | ~. | 200 | power80 | 1.06 | 0.132 | 0.27 |
| count | Fixed:MatchingGreedyPairSwitching | AllSimpleWilcox | ~. | 200 | power20 | 0 | 0.066 | 0.27 |
| count | Fixed:MatchingGreedyPairSwitching | AllSimpleWilcox | ~1 | 200 | power20 | 0 | 0.066 | 0.27 |
| ordinal | Fixed:Bernoulli@0.2 | AllSimpleWilcox | ~. | 200 | power80 | 0 | 0.066 | 0.27 |
| ordinal | Fixed:Bernoulli@0.2 | AllSimpleWilcox | ~1 | 200 | power80 | 0 | 0.066 | 0.27 |
| survival | Fixed:iBCRD@0.2 | SurvivalRestrictedMeanDiff | ~. | 200 | power50 | 0.281 | 0.0849 | 0.27 |
| survival | Fixed:iBCRD@0.2 | SurvivalRestrictedMeanDiff | ~1 | 200 | power50 | 0.281 | 0.0849 | 0.27 |
| ordinal | SeqOneByOne:Atkinson | OrdinalCauchitRegr | ~. | 200 | power80 | 0.737 | 0.0783 | 0.27 |
| ordinal | SeqOneByOne:Urn | OrdinalCauchitRegr | ~. | 200 | power80 | 0.737 | 0.0754 | 0.27 |
| ordinal | Fixed:Blocking@0.2 | AllSimpleWilcox | ~. | 200 | power80 | 0 | 0.064 | 0.26 |
| ordinal | Fixed:Blocking@0.2 | AllSimpleWilcox | ~1 | 200 | power80 | 0 | 0.064 | 0.26 |
| ordinal | Fixed:BinaryMatch | AllSimpleWilcox | ~. | 200 | power80 | 0 | 0.064 | 0.26 |
| ordinal | Fixed:BinaryMatch | AllSimpleWilcox | ~1 | 200 | power80 | 0 | 0.064 | 0.26 |
| ordinal | SeqOneByOne:KK21 | AllSimpleWilcox | ~. | 200 | power80 | 0 | 0.064 | 0.26 |
| ordinal | SeqOneByOne:KK21 | AllSimpleWilcox | ~1 | 200 | power80 | 0 | 0.064 | 0.26 |
| ordinal | SeqOneByOne:KK21stepwise | OrdinalCauchitRegr | ~. | 200 | power80 | 0.737 | 0.0767 | 0.26 |
| ordinal | Fixed:iBCRD | AllSimpleWilcox | ~. | 200 | power80 | 0 | 0.063 | 0.26 |
| ordinal | Fixed:iBCRD | AllSimpleWilcox | ~1 | 200 | power80 | 0 | 0.063 | 0.26 |
| ordinal | Fixed:Rerandomization@0.2 | OrdinalCauchitRegr | ~. | 200 | power80 | 0.732 | 0.106 | 0.26 |
| survival | Fixed:OptimalBlocks@0.2 | SurvivalRestrictedMeanDiff | ~. | 200 | power50 | 0.255 | 0.0751 | 0.26 |
| survival | Fixed:OptimalBlocks@0.2 | SurvivalRestrictedMeanDiff | ~1 | 200 | power50 | 0.255 | 0.0751 | 0.26 |
| ordinal | Fixed:Optimal@0.2 | OrdinalStereotypeLogitRegr | ~. | 200 | power80 | 1.09 | 0.166 | 0.26 |
| ordinal | SeqOneByOne:Efron | OrdinalCauchitRegr | ~. | 200 | power80 | 0.737 | 0.079 | 0.26 |
| ordinal | SeqOneByOne:KK21stepwise | AllSimpleWilcox | ~. | 200 | power80 | 0 | 0.062 | 0.26 |
| ordinal | SeqOneByOne:KK21stepwise | AllSimpleWilcox | ~1 | 200 | power80 | 0 | 0.062 | 0.26 |
| ordinal | SeqOneByOne:SPBR | AllSimpleWilcox | ~. | 200 | power80 | 0 | 0.062 | 0.26 |
| ordinal | SeqOneByOne:SPBR | AllSimpleWilcox | ~1 | 200 | power80 | 0 | 0.062 | 0.26 |
| ordinal | Fixed:iBCRD@0.2 | AllSimpleWilcox | ~. | 200 | power80 | 0 | 0.061 | 0.26 |
| ordinal | Fixed:iBCRD@0.2 | AllSimpleWilcox | ~1 | 200 | power80 | 0 | 0.061 | 0.26 |
| ordinal | SeqOneByOne:RandomBlockSize@0.2 | OrdinalStereotypeLogitRegr | ~. | 200 | power80 | 1.09 | 0.16 | 0.26 |
| ordinal | SeqOneByOne:KK14 | OrdinalCauchitRegr | ~. | 200 | power80 | 0.737 | 0.0736 | 0.26 |
| ordinal | SeqOneByOne:Bernoulli@0.2 | OrdinalAdjCatLogitRegr | ~. | 200 | power80 | 0.368 | 0.0495 | 0.25 |
| ordinal | SeqOneByOne:PocockSimon | OrdinalStereotypeLogitRegr | ~. | 200 | power80 | 1.06 | 0.127 | 0.25 |
| continuous | Fixed:Optimal | ContinQuantileRegr | ~1 | 200 | power80 | 0.404 | -0.0508 | -0.25 |
| ordinal | Fixed:GreedyDOptimal@0.2 | AllSimpleWilcox | ~. | 200 | power80 | 0 | 0.06 | 0.25 |
| ordinal | Fixed:GreedyDOptimal@0.2 | AllSimpleWilcox | ~1 | 200 | power80 | 0 | 0.06 | 0.25 |
| ordinal | Fixed:Greedy@0.2 | AllSimpleWilcox | ~. | 200 | power80 | 0 | 0.06 | 0.25 |
| ordinal | Fixed:Greedy@0.2 | AllSimpleWilcox | ~1 | 200 | power80 | 0 | 0.06 | 0.25 |
| ordinal | Fixed:Bernoulli@0.2 | OrdinalCauchitRegr | ~1 | 200 | power80 | 0.459 | 0.0758 | 0.25 |
| ordinal | Fixed:Blocking@0.2 | OrdinalCauchitRegr | ~. | 200 | power80 | 0.732 | 0.091 | 0.25 |
| ordinal | SeqOneByOne:iBCRD@0.2 | OrdinalAdjCatLogitRegr | ~. | 200 | power80 | 0.368 | 0.0492 | 0.25 |
| ordinal | Fixed:Rerandomization@0.2 | AllSimpleWilcox | ~. | 200 | power80 | 0 | 0.058 | 0.25 |
| ordinal | Fixed:Rerandomization@0.2 | AllSimpleWilcox | ~1 | 200 | power80 | 0 | 0.058 | 0.25 |
| survival | SeqOneByOne:RandomBlockSize@0.2 | SurvivalRestrictedMeanDiff | ~. | 200 | power20 | 0.12 | 0.0725 | 0.25 |
| survival | SeqOneByOne:RandomBlockSize@0.2 | SurvivalRestrictedMeanDiff | ~1 | 200 | power20 | 0.12 | 0.0725 | 0.25 |
| ordinal | SeqOneByOne:Efron | OrdinalStereotypeLogitRegr | ~. | 200 | power80 | 1.06 | 0.118 | 0.25 |
| ordinal | SeqOneByOne:Bernoulli | OrdinalCauchitRegr | ~. | 200 | power80 | 0.737 | 0.0761 | 0.24 |
| ordinal | SeqOneByOne:iBCRD | OrdinalStereotypeLogitRegr | ~. | 200 | power80 | 1.06 | 0.121 | 0.24 |
| survival | Fixed:Rerandomization@0.2 | SurvivalRestrictedMeanDiff | ~. | 200 | power20 | 0.148 | 0.0637 | 0.24 |
| survival | Fixed:Rerandomization@0.2 | SurvivalRestrictedMeanDiff | ~1 | 200 | power20 | 0.148 | 0.0637 | 0.24 |
| survival | Fixed:Blocking@0.2 | SurvivalRestrictedMeanDiff | ~. | 200 | power20 | 0.148 | 0.0697 | 0.24 |
| survival | Fixed:Blocking@0.2 | SurvivalRestrictedMeanDiff | ~1 | 200 | power20 | 0.148 | 0.0697 | 0.24 |
| survival | Fixed:GreedyDOptimal | SurvivalLogRank | ~. | 200 | power80 | -0.234 | 0.0227 | 0.24 |
| survival | Fixed:GreedyDOptimal | SurvivalLogRank | ~1 | 200 | power80 | -0.234 | 0.0227 | 0.24 |
| ordinal | Fixed:Bernoulli | OrdinalCauchitRegr | ~. | 200 | power80 | 0.737 | 0.0756 | 0.24 |
| ordinal | SeqOneByOne:RandomBlockSize@0.2 | OrdinalAdjCatLogitRegr | ~. | 200 | power80 | 0.368 | 0.0479 | 0.24 |
| survival | Fixed:Greedy | SurvivalLogRank | ~. | 200 | power80 | -0.234 | 0.0226 | 0.24 |
| survival | Fixed:Greedy | SurvivalLogRank | ~1 | 200 | power80 | -0.234 | 0.0226 | 0.24 |
| continuous | Fixed:iBCRD | ContinQuantileRegr | ~1 | 200 | power80 | 0.404 | -0.0592 | -0.24 |
| survival | Fixed:OptimalBlocks@0.2 | SurvivalRestrictedMeanDiff | ~. | 200 | power20 | 0.148 | 0.0655 | 0.24 |
| survival | Fixed:OptimalBlocks@0.2 | SurvivalRestrictedMeanDiff | ~1 | 200 | power20 | 0.148 | 0.0655 | 0.24 |
| ordinal | SeqOneByOne:SPBR@0.2 | OrdinalStereotypeLogitRegr | ~. | 200 | power80 | 1.09 | 0.155 | 0.24 |
| ordinal | SeqOneByOne:Bernoulli@0.2 | OrdinalOrderedProbitRegr | ~. | 200 | power80 | 0.434 | 0.0516 | 0.24 |
| ordinal | Fixed:Optimal@0.2 | OrdinalAdjCatLogitRegr | ~. | 200 | power80 | 0.368 | 0.049 | 0.24 |
| ordinal | SeqOneByOne:KK21stepwise | OrdinalStereotypeLogitRegr | ~. | 200 | power80 | 1.06 | 0.114 | 0.24 |
| survival | Fixed:Bernoulli@0.2 | SurvivalRestrictedMeanDiff | ~. | 200 | power50 | 0.255 | 0.07 | 0.23 |
| survival | Fixed:Bernoulli@0.2 | SurvivalRestrictedMeanDiff | ~1 | 200 | power50 | 0.255 | 0.07 | 0.23 |
| survival | Fixed:GreedyDOptimal | SurvivalRestrictedMeanDiff | ~. | 200 | power80 | 0.349 | -0.0529 | -0.23 |
| survival | Fixed:GreedyDOptimal | SurvivalRestrictedMeanDiff | ~1 | 200 | power80 | 0.349 | -0.0529 | -0.23 |
| proportion | Fixed:Optimal@0.2 | PropFractionalLogit | ~1 | 200 | power50 | 0.129 | 0.0235 | 0.23 |
| ordinal | SeqOneByOne:iBCRD@0.2 | OrdinalOrderedProbitRegr | ~. | 200 | power80 | 0.434 | 0.0504 | 0.23 |
| survival | Fixed:Greedy | SurvivalRestrictedMeanDiff | ~. | 200 | power80 | 0.349 | -0.0525 | -0.23 |
| survival | Fixed:Greedy | SurvivalRestrictedMeanDiff | ~1 | 200 | power80 | 0.349 | -0.0525 | -0.23 |
| ordinal | Fixed:Rerandomization | AllSimpleWilcox | ~. | 200 | power80 | 0 | 0.05 | 0.23 |
| ordinal | Fixed:Rerandomization | AllSimpleWilcox | ~1 | 200 | power80 | 0 | 0.05 | 0.23 |
| survival | Fixed:GreedyDOptimal | SurvivalRestrictedMeanDiff | ~. | 200 | power20 | 0.147 | -0.0472 | -0.23 |
| survival | Fixed:GreedyDOptimal | SurvivalRestrictedMeanDiff | ~1 | 200 | power20 | 0.147 | -0.0472 | -0.23 |
| survival | Fixed:Greedy | SurvivalRestrictedMeanDiff | ~. | 200 | power20 | 0.147 | -0.0468 | -0.23 |
| survival | Fixed:Greedy | SurvivalRestrictedMeanDiff | ~1 | 200 | power20 | 0.147 | -0.0468 | -0.23 |
| continuous | Fixed:Blocking | ContinQuantileRegr | ~1 | 200 | power80 | 0.404 | -0.0539 | -0.23 |
| ordinal | Fixed:Blocking | OrdinalStereotypeLogitRegr | ~. | 200 | power80 | 1.06 | 0.104 | 0.23 |
| ordinal | SeqOneByOne:RandomBlockSize | AllSimpleWilcox | ~. | 50 | power80 | 0 | 0.516 | 0.97 |
| ordinal | SeqOneByOne:RandomBlockSize | AllSimpleWilcox | ~1 | 50 | power80 | 0 | 0.516 | 0.97 |
| ordinal | SeqOneByOne:iBCRD | AllSimpleWilcox | ~. | 50 | power80 | 0 | 0.504 | 0.97 |
| ordinal | SeqOneByOne:iBCRD | AllSimpleWilcox | ~1 | 50 | power80 | 0 | 0.504 | 0.97 |
| ordinal | Fixed:OptimalBlocks@0.2 | AllSimpleWilcox | ~. | 50 | power80 | 0 | 0.478 | 0.95 |
| ordinal | Fixed:OptimalBlocks@0.2 | AllSimpleWilcox | ~1 | 50 | power80 | 0 | 0.478 | 0.95 |
| ordinal | SeqOneByOne:Urn | AllSimpleWilcox | ~. | 50 | power80 | 0 | 0.495 | 0.93 |
| ordinal | SeqOneByOne:Urn | AllSimpleWilcox | ~1 | 50 | power80 | 0 | 0.495 | 0.93 |
| ordinal | Fixed:BinaryMatch | AllSimpleWilcox | ~. | 50 | power80 | 0 | 0.472 | 0.93 |
| ordinal | Fixed:BinaryMatch | AllSimpleWilcox | ~1 | 50 | power80 | 0 | 0.472 | 0.93 |
| ordinal | SeqOneByOne:Atkinson | AllSimpleWilcox | ~. | 50 | power80 | 0 | 0.475 | 0.93 |
| ordinal | SeqOneByOne:Atkinson | AllSimpleWilcox | ~1 | 50 | power80 | 0 | 0.475 | 0.93 |
| ordinal | SeqOneByOne:PocockSimon | AllSimpleWilcox | ~. | 50 | power80 | 0 | 0.473 | 0.92 |
| ordinal | SeqOneByOne:PocockSimon | AllSimpleWilcox | ~1 | 50 | power80 | 0 | 0.473 | 0.92 |
| ordinal | Fixed:Rerandomization | AllSimpleWilcox | ~. | 50 | power80 | 0 | 0.482 | 0.91 |
| ordinal | Fixed:Rerandomization | AllSimpleWilcox | ~1 | 50 | power80 | 0 | 0.482 | 0.91 |
| ordinal | SeqOneByOne:Bernoulli@0.2 | AllSimpleWilcox | ~. | 50 | power80 | 0 | 0.477 | 0.91 |
| ordinal | SeqOneByOne:Bernoulli@0.2 | AllSimpleWilcox | ~1 | 50 | power80 | 0 | 0.477 | 0.91 |
| ordinal | Fixed:iBCRD@0.2 | AllSimpleWilcox | ~. | 50 | power80 | 0 | 0.462 | 0.91 |
| ordinal | Fixed:iBCRD@0.2 | AllSimpleWilcox | ~1 | 50 | power80 | 0 | 0.462 | 0.91 |
| ordinal | SeqOneByOne:RandomBlockSize@0.2 | AllSimpleWilcox | ~. | 50 | power80 | 0 | 0.464 | 0.91 |
| ordinal | SeqOneByOne:RandomBlockSize@0.2 | AllSimpleWilcox | ~1 | 50 | power80 | 0 | 0.464 | 0.91 |
| ordinal | Fixed:GreedyDOptimal@0.2 | AllSimpleWilcox | ~. | 50 | power80 | 0 | 0.468 | 0.9 |
| ordinal | Fixed:GreedyDOptimal@0.2 | AllSimpleWilcox | ~1 | 50 | power80 | 0 | 0.468 | 0.9 |
| ordinal | Fixed:Greedy@0.2 | AllSimpleWilcox | ~. | 50 | power80 | 0 | 0.468 | 0.9 |
| ordinal | Fixed:Greedy@0.2 | AllSimpleWilcox | ~1 | 50 | power80 | 0 | 0.468 | 0.9 |
| ordinal | Fixed:Blocking | AllSimpleWilcox | ~. | 50 | power80 | 0 | 0.482 | 0.9 |
| ordinal | Fixed:Blocking | AllSimpleWilcox | ~1 | 50 | power80 | 0 | 0.482 | 0.9 |
| ordinal | Fixed:Greedy | AllSimpleWilcox | ~. | 50 | power80 | 0 | 0.456 | 0.9 |
| ordinal | Fixed:Greedy | AllSimpleWilcox | ~1 | 50 | power80 | 0 | 0.456 | 0.9 |
| ordinal | Fixed:GreedyDOptimal | AllSimpleWilcox | ~. | 50 | power80 | 0 | 0.456 | 0.9 |
| ordinal | Fixed:GreedyDOptimal | AllSimpleWilcox | ~1 | 50 | power80 | 0 | 0.456 | 0.9 |
| ordinal | SeqOneByOne:SPBR | AllSimpleWilcox | ~. | 50 | power80 | 0 | 0.463 | 0.9 |
| ordinal | SeqOneByOne:SPBR | AllSimpleWilcox | ~1 | 50 | power80 | 0 | 0.463 | 0.9 |
| ordinal | Fixed:Bernoulli | AllSimpleWilcox | ~. | 50 | power80 | 0 | 0.474 | 0.9 |
| ordinal | Fixed:Bernoulli | AllSimpleWilcox | ~1 | 50 | power80 | 0 | 0.474 | 0.9 |
| ordinal | Fixed:Rerandomization@0.2 | AllSimpleWilcox | ~. | 50 | power80 | 0 | 0.456 | 0.9 |
| ordinal | Fixed:Rerandomization@0.2 | AllSimpleWilcox | ~1 | 50 | power80 | 0 | 0.456 | 0.9 |
| ordinal | Fixed:OptimalBlocks | AllSimpleWilcox | ~. | 50 | power80 | 0 | 0.47 | 0.89 |
| ordinal | Fixed:OptimalBlocks | AllSimpleWilcox | ~1 | 50 | power80 | 0 | 0.47 | 0.89 |
| ordinal | Fixed:MatchingGreedyPairSwitching | AllSimpleWilcox | ~. | 52 | power80 | 0 | 0.479 | 0.89 |
| ordinal | Fixed:MatchingGreedyPairSwitching | AllSimpleWilcox | ~1 | 52 | power80 | 0 | 0.479 | 0.89 |
| ordinal | SeqOneByOne:Bernoulli | AllSimpleWilcox | ~. | 50 | power80 | 0 | 0.462 | 0.88 |
| ordinal | SeqOneByOne:Bernoulli | AllSimpleWilcox | ~1 | 50 | power80 | 0 | 0.462 | 0.88 |
| ordinal | SeqOneByOne:SPBR@0.2 | AllSimpleWilcox | ~. | 50 | power80 | 0 | 0.448 | 0.88 |
| ordinal | SeqOneByOne:SPBR@0.2 | AllSimpleWilcox | ~1 | 50 | power80 | 0 | 0.448 | 0.88 |
| ordinal | SeqOneByOne:Efron | AllSimpleWilcox | ~. | 50 | power80 | 0 | 0.461 | 0.88 |
| ordinal | SeqOneByOne:Efron | AllSimpleWilcox | ~1 | 50 | power80 | 0 | 0.461 | 0.88 |
| ordinal | Fixed:iBCRD | AllSimpleWilcox | ~. | 50 | power80 | 0 | 0.464 | 0.88 |
| ordinal | Fixed:iBCRD | AllSimpleWilcox | ~1 | 50 | power80 | 0 | 0.464 | 0.88 |
| ordinal | Fixed:Optimal@0.2 | AllSimpleWilcox | ~. | 50 | power80 | 0 | 0.452 | 0.88 |
| ordinal | Fixed:Optimal@0.2 | AllSimpleWilcox | ~1 | 50 | power80 | 0 | 0.452 | 0.88 |
| ordinal | SeqOneByOne:iBCRD@0.2 | AllSimpleWilcox | ~. | 50 | power80 | 0 | 0.465 | 0.88 |
| ordinal | SeqOneByOne:iBCRD@0.2 | AllSimpleWilcox | ~1 | 50 | power80 | 0 | 0.465 | 0.88 |
| ordinal | Fixed:Optimal | AllSimpleWilcox | ~. | 50 | power80 | 0 | 0.436 | 0.87 |
| ordinal | Fixed:Optimal | AllSimpleWilcox | ~1 | 50 | power80 | 0 | 0.436 | 0.87 |
| ordinal | SeqOneByOne:KK21 | AllSimpleWilcox | ~. | 50 | power80 | 0 | 0.441 | 0.87 |
| ordinal | SeqOneByOne:KK21 | AllSimpleWilcox | ~1 | 50 | power80 | 0 | 0.441 | 0.87 |
| ordinal | Fixed:Bernoulli@0.2 | AllSimpleWilcox | ~. | 50 | power80 | 0 | 0.456 | 0.87 |
| ordinal | Fixed:Bernoulli@0.2 | AllSimpleWilcox | ~1 | 50 | power80 | 0 | 0.456 | 0.87 |
| ordinal | SeqOneByOne:KK21stepwise | AllSimpleWilcox | ~. | 50 | power80 | 0 | 0.439 | 0.84 |
| ordinal | SeqOneByOne:KK21stepwise | AllSimpleWilcox | ~1 | 50 | power80 | 0 | 0.439 | 0.84 |
| count | Fixed:MatchingGreedyPairSwitching | AllSimpleWilcox | ~. | 52 | power20 | 0 | 0.449 | 0.83 |
| count | Fixed:MatchingGreedyPairSwitching | AllSimpleWilcox | ~1 | 52 | power20 | 0 | 0.449 | 0.83 |
| count | Fixed:GreedyDOptimal | AllSimpleWilcox | ~. | 50 | power20 | 0 | 0.46 | 0.83 |
| count | Fixed:GreedyDOptimal | AllSimpleWilcox | ~1 | 50 | power20 | 0 | 0.46 | 0.83 |
| count | Fixed:Greedy | AllSimpleWilcox | ~. | 50 | power20 | 0 | 0.46 | 0.83 |
| count | Fixed:Greedy | AllSimpleWilcox | ~1 | 50 | power20 | 0 | 0.46 | 0.83 |
| ordinal | Fixed:Blocking@0.2 | AllSimpleWilcox | ~. | 50 | power80 | 0 | 0.421 | 0.83 |
| ordinal | Fixed:Blocking@0.2 | AllSimpleWilcox | ~1 | 50 | power80 | 0 | 0.421 | 0.83 |
| ordinal | SeqOneByOne:KK14 | AllSimpleWilcox | ~. | 50 | power80 | 0 | 0.406 | 0.81 |
| ordinal | SeqOneByOne:KK14 | AllSimpleWilcox | ~1 | 50 | power80 | 0 | 0.406 | 0.81 |
| count | SeqOneByOne:Atkinson | AllSimpleWilcox | ~. | 50 | power20 | 0 | 0.451 | 0.8 |
| count | SeqOneByOne:Atkinson | AllSimpleWilcox | ~1 | 50 | power20 | 0 | 0.451 | 0.8 |
| count | SeqOneByOne:KK21stepwise | AllSimpleWilcox | ~. | 50 | power20 | 0 | 0.474 | 0.77 |
| count | SeqOneByOne:KK21stepwise | AllSimpleWilcox | ~1 | 50 | power20 | 0 | 0.474 | 0.77 |
| count | Fixed:BinaryMatch | AllSimpleWilcox | ~. | 50 | power20 | 0 | 0.414 | 0.76 |
| count | Fixed:BinaryMatch | AllSimpleWilcox | ~1 | 50 | power20 | 0 | 0.414 | 0.76 |
| count | Fixed:GreedyDOptimal@0.2 | AllSimpleWilcox | ~. | 50 | power20 | 0 | 0.492 | 0.75 |
| count | Fixed:GreedyDOptimal@0.2 | AllSimpleWilcox | ~1 | 50 | power20 | 0 | 0.492 | 0.75 |
| count | Fixed:Greedy@0.2 | AllSimpleWilcox | ~. | 50 | power20 | 0 | 0.492 | 0.75 |
| count | Fixed:Greedy@0.2 | AllSimpleWilcox | ~1 | 50 | power20 | 0 | 0.492 | 0.75 |
| count | Fixed:OptimalBlocks | AllSimpleWilcox | ~. | 50 | power20 | 0 | 0.432 | 0.75 |
| count | Fixed:OptimalBlocks | AllSimpleWilcox | ~1 | 50 | power20 | 0 | 0.432 | 0.75 |
| count | Fixed:Optimal | AllSimpleWilcox | ~. | 50 | power20 | 0 | 0.394 | 0.75 |
| count | Fixed:Optimal | AllSimpleWilcox | ~1 | 50 | power20 | 0 | 0.394 | 0.75 |
| count | Fixed:Rerandomization | AllSimpleWilcox | ~. | 50 | power20 | 0 | 0.426 | 0.74 |
| count | Fixed:Rerandomization | AllSimpleWilcox | ~1 | 50 | power20 | 0 | 0.426 | 0.74 |
| ordinal | SeqOneByOne:iBCRD | AllSimpleWilcox | ~. | 50 | power50 | 0 | 0.358 | 0.74 |
| ordinal | SeqOneByOne:iBCRD | AllSimpleWilcox | ~1 | 50 | power50 | 0 | 0.358 | 0.74 |
| ordinal | Fixed:OptimalBlocks@0.2 | AllSimpleWilcox | ~. | 50 | power50 | 0 | 0.347 | 0.72 |
| ordinal | Fixed:OptimalBlocks@0.2 | AllSimpleWilcox | ~1 | 50 | power50 | 0 | 0.347 | 0.72 |
| count | Fixed:Blocking | AllSimpleWilcox | ~. | 50 | power20 | 0 | 0.464 | 0.72 |
| count | Fixed:Blocking | AllSimpleWilcox | ~1 | 50 | power20 | 0 | 0.464 | 0.72 |
| count | Fixed:iBCRD | AllSimpleWilcox | ~. | 50 | power20 | 0 | 0.472 | 0.72 |
| count | Fixed:iBCRD | AllSimpleWilcox | ~1 | 50 | power20 | 0 | 0.472 | 0.72 |
| count | Fixed:Bernoulli | AllSimpleWilcox | ~. | 50 | power20 | 0 | 0.479 | 0.71 |
| count | Fixed:Bernoulli | AllSimpleWilcox | ~1 | 50 | power20 | 0 | 0.479 | 0.71 |
| ordinal | Fixed:BinaryMatch | AllSimpleWilcox | ~. | 50 | power50 | 0 | 0.338 | 0.71 |
| ordinal | Fixed:BinaryMatch | AllSimpleWilcox | ~1 | 50 | power50 | 0 | 0.338 | 0.71 |
| ordinal | SeqOneByOne:RandomBlockSize | AllSimpleWilcox | ~. | 50 | power50 | 0 | 0.343 | 0.7 |
| ordinal | SeqOneByOne:RandomBlockSize | AllSimpleWilcox | ~1 | 50 | power50 | 0 | 0.343 | 0.7 |
| count | SeqOneByOne:Efron | AllSimpleWilcox | ~. | 50 | power20 | 0 | 0.437 | 0.7 |
| count | SeqOneByOne:Efron | AllSimpleWilcox | ~1 | 50 | power20 | 0 | 0.437 | 0.7 |
| ordinal | Fixed:OptimalBlocks | AllSimpleWilcox | ~. | 50 | power50 | 0 | 0.332 | 0.7 |
| ordinal | Fixed:OptimalBlocks | AllSimpleWilcox | ~1 | 50 | power50 | 0 | 0.332 | 0.7 |
| count | SeqOneByOne:RandomBlockSize | AllSimpleWilcox | ~. | 50 | power20 | 0 | 0.44 | 0.7 |
| count | SeqOneByOne:RandomBlockSize | AllSimpleWilcox | ~1 | 50 | power20 | 0 | 0.44 | 0.7 |
| count | SeqOneByOne:KK21 | AllSimpleWilcox | ~. | 50 | power20 | 0 | 0.415 | 0.7 |
| count | SeqOneByOne:KK21 | AllSimpleWilcox | ~1 | 50 | power20 | 0 | 0.415 | 0.7 |
| ordinal | Fixed:iBCRD | AllSimpleWilcox | ~. | 50 | power50 | 0 | 0.332 | 0.69 |
| ordinal | Fixed:iBCRD | AllSimpleWilcox | ~1 | 50 | power50 | 0 | 0.332 | 0.69 |
| count | SeqOneByOne:KK14 | AllSimpleWilcox | ~. | 50 | power20 | 0 | 0.408 | 0.68 |
| count | SeqOneByOne:KK14 | AllSimpleWilcox | ~1 | 50 | power20 | 0 | 0.408 | 0.68 |
| ordinal | Fixed:iBCRD@0.2 | AllSimpleWilcox | ~. | 50 | power50 | 0 | 0.323 | 0.68 |
| ordinal | Fixed:iBCRD@0.2 | AllSimpleWilcox | ~1 | 50 | power50 | 0 | 0.323 | 0.68 |
| ordinal | Fixed:Rerandomization@0.2 | AllSimpleWilcox | ~. | 50 | power50 | 0 | 0.313 | 0.68 |
| ordinal | Fixed:Rerandomization@0.2 | AllSimpleWilcox | ~1 | 50 | power50 | 0 | 0.313 | 0.68 |
| ordinal | SeqOneByOne:Efron | AllSimpleWilcox | ~. | 50 | power50 | 0 | 0.326 | 0.68 |
| ordinal | SeqOneByOne:Efron | AllSimpleWilcox | ~1 | 50 | power50 | 0 | 0.326 | 0.68 |
| ordinal | SeqOneByOne:Atkinson | AllSimpleWilcox | ~. | 50 | power50 | 0 | 0.312 | 0.68 |
| ordinal | SeqOneByOne:Atkinson | AllSimpleWilcox | ~1 | 50 | power50 | 0 | 0.312 | 0.68 |
| ordinal | SeqOneByOne:Urn | AllSimpleWilcox | ~. | 50 | power50 | 0 | 0.323 | 0.67 |
| ordinal | SeqOneByOne:Urn | AllSimpleWilcox | ~1 | 50 | power50 | 0 | 0.323 | 0.67 |
| ordinal | Fixed:Blocking | AllSimpleWilcox | ~. | 50 | power50 | 0 | 0.322 | 0.67 |
| ordinal | Fixed:Blocking | AllSimpleWilcox | ~1 | 50 | power50 | 0 | 0.322 | 0.67 |
| count | Fixed:OptimalBlocks@0.2 | AllSimpleWilcox | ~. | 50 | power20 | 0 | 0.467 | 0.67 |
| count | Fixed:OptimalBlocks@0.2 | AllSimpleWilcox | ~1 | 50 | power20 | 0 | 0.467 | 0.67 |
| ordinal | SeqOneByOne:Bernoulli@0.2 | AllSimpleWilcox | ~. | 50 | power50 | 0 | 0.33 | 0.67 |
| ordinal | SeqOneByOne:Bernoulli@0.2 | AllSimpleWilcox | ~1 | 50 | power50 | 0 | 0.33 | 0.67 |
| ordinal | Fixed:GreedyDOptimal@0.2 | AllSimpleWilcox | ~. | 50 | power50 | 0 | 0.313 | 0.67 |
| ordinal | Fixed:GreedyDOptimal@0.2 | AllSimpleWilcox | ~1 | 50 | power50 | 0 | 0.313 | 0.67 |
| ordinal | Fixed:Greedy@0.2 | AllSimpleWilcox | ~. | 50 | power50 | 0 | 0.313 | 0.67 |
| ordinal | Fixed:Greedy@0.2 | AllSimpleWilcox | ~1 | 50 | power50 | 0 | 0.313 | 0.67 |
| count | SeqOneByOne:SPBR | AllSimpleWilcox | ~. | 50 | power20 | 0 | 0.446 | 0.66 |
| count | SeqOneByOne:SPBR | AllSimpleWilcox | ~1 | 50 | power20 | 0 | 0.446 | 0.66 |
| ordinal | SeqOneByOne:Bernoulli | AllSimpleWilcox | ~. | 50 | power50 | 0 | 0.306 | 0.66 |
| ordinal | SeqOneByOne:Bernoulli | AllSimpleWilcox | ~1 | 50 | power50 | 0 | 0.306 | 0.66 |
| ordinal | Fixed:Rerandomization | AllSimpleWilcox | ~. | 50 | power50 | 0 | 0.318 | 0.66 |
| ordinal | Fixed:Rerandomization | AllSimpleWilcox | ~1 | 50 | power50 | 0 | 0.318 | 0.66 |
| ordinal | SeqOneByOne:KK21 | AllSimpleWilcox | ~. | 50 | power50 | 0 | 0.299 | 0.66 |
| ordinal | SeqOneByOne:KK21 | AllSimpleWilcox | ~1 | 50 | power50 | 0 | 0.299 | 0.66 |
| count | SeqOneByOne:iBCRD | AllSimpleWilcox | ~. | 50 | power20 | 0 | 0.418 | 0.66 |
| count | SeqOneByOne:iBCRD | AllSimpleWilcox | ~1 | 50 | power20 | 0 | 0.418 | 0.66 |
| ordinal | SeqOneByOne:PocockSimon | AllSimpleWilcox | ~. | 50 | power50 | 0 | 0.306 | 0.66 |
| ordinal | SeqOneByOne:PocockSimon | AllSimpleWilcox | ~1 | 50 | power50 | 0 | 0.306 | 0.66 |
| ordinal | SeqOneByOne:KK21stepwise | OrdinalCauchitRegr | ~. | 50 | power80 | 1.48 | 1.05 | 0.65 |
| ordinal | Fixed:Greedy | AllSimpleWilcox | ~. | 50 | power50 | 0 | 0.3 | 0.65 |
| ordinal | Fixed:Greedy | AllSimpleWilcox | ~1 | 50 | power50 | 0 | 0.3 | 0.65 |
| ordinal | Fixed:GreedyDOptimal | AllSimpleWilcox | ~. | 50 | power50 | 0 | 0.3 | 0.65 |
| ordinal | Fixed:GreedyDOptimal | AllSimpleWilcox | ~1 | 50 | power50 | 0 | 0.3 | 0.65 |
| ordinal | Fixed:Bernoulli | AllSimpleWilcox | ~. | 50 | power50 | 0 | 0.314 | 0.65 |
| ordinal | Fixed:Bernoulli | AllSimpleWilcox | ~1 | 50 | power50 | 0 | 0.314 | 0.65 |
| ordinal | SeqOneByOne:SPBR | AllSimpleWilcox | ~. | 50 | power50 | 0 | 0.302 | 0.65 |
| ordinal | SeqOneByOne:SPBR | AllSimpleWilcox | ~1 | 50 | power50 | 0 | 0.302 | 0.65 |
| ordinal | Fixed:BinaryMatch | OrdinalCauchitRegr | ~. | 50 | power80 | 1.48 | 0.947 | 0.65 |
| ordinal | SeqOneByOne:KK21 | OrdinalCauchitRegr | ~. | 50 | power80 | 1.48 | 1.13 | 0.65 |
| ordinal | SeqOneByOne:RandomBlockSize@0.2 | AllSimpleWilcox | ~. | 50 | power50 | 0 | 0.313 | 0.64 |
| ordinal | SeqOneByOne:RandomBlockSize@0.2 | AllSimpleWilcox | ~1 | 50 | power50 | 0 | 0.313 | 0.64 |
| count | Fixed:Optimal@0.2 | AllSimpleWilcox | ~. | 50 | power20 | 0 | 0.412 | 0.64 |
| count | Fixed:Optimal@0.2 | AllSimpleWilcox | ~1 | 50 | power20 | 0 | 0.412 | 0.64 |
| ordinal | SeqOneByOne:SPBR@0.2 | AllSimpleWilcox | ~. | 50 | power50 | 0 | 0.303 | 0.64 |
| ordinal | SeqOneByOne:SPBR@0.2 | AllSimpleWilcox | ~1 | 50 | power50 | 0 | 0.303 | 0.64 |
| ordinal | Fixed:Optimal@0.2 | AllSimpleWilcox | ~. | 50 | power50 | 0 | 0.302 | 0.64 |
| ordinal | Fixed:Optimal@0.2 | AllSimpleWilcox | ~1 | 50 | power50 | 0 | 0.302 | 0.64 |
| ordinal | Fixed:Bernoulli@0.2 | AllSimpleWilcox | ~. | 50 | power50 | 0 | 0.32 | 0.64 |
| ordinal | Fixed:Bernoulli@0.2 | AllSimpleWilcox | ~1 | 50 | power50 | 0 | 0.32 | 0.64 |
| ordinal | Fixed:Rerandomization | OrdinalCauchitRegr | ~. | 50 | power80 | 1.48 | 0.976 | 0.63 |
| count | Fixed:Rerandomization@0.2 | AllSimpleWilcox | ~. | 50 | power20 | 0 | 0.449 | 0.63 |
| count | Fixed:Rerandomization@0.2 | AllSimpleWilcox | ~1 | 50 | power20 | 0 | 0.449 | 0.63 |
| ordinal | SeqOneByOne:SPBR | OrdinalCauchitRegr | ~. | 50 | power80 | 1.48 | 0.946 | 0.63 |
| count | SeqOneByOne:Urn | AllSimpleWilcox | ~. | 50 | power20 | 0 | 0.4 | 0.63 |
| count | SeqOneByOne:Urn | AllSimpleWilcox | ~1 | 50 | power20 | 0 | 0.4 | 0.63 |
| ordinal | Fixed:MatchingGreedyPairSwitching | AllSimpleWilcox | ~. | 52 | power50 | 0 | 0.297 | 0.63 |
| ordinal | Fixed:MatchingGreedyPairSwitching | AllSimpleWilcox | ~1 | 52 | power50 | 0 | 0.297 | 0.63 |
| count | SeqOneByOne:SPBR@0.2 | AllSimpleWilcox | ~. | 50 | power20 | 0 | 0.533 | 0.63 |
| count | SeqOneByOne:SPBR@0.2 | AllSimpleWilcox | ~1 | 50 | power20 | 0 | 0.533 | 0.63 |
| count | SeqOneByOne:PocockSimon | AllSimpleWilcox | ~. | 50 | power20 | 0 | 0.423 | 0.62 |
| count | SeqOneByOne:PocockSimon | AllSimpleWilcox | ~1 | 50 | power20 | 0 | 0.423 | 0.62 |
| ordinal | Fixed:Optimal | AllSimpleWilcox | ~. | 50 | power50 | 0 | 0.278 | 0.62 |
| ordinal | Fixed:Optimal | AllSimpleWilcox | ~1 | 50 | power50 | 0 | 0.278 | 0.62 |
| ordinal | Fixed:Optimal | OrdinalCauchitRegr | ~. | 50 | power80 | 1.48 | 0.924 | 0.61 |
| ordinal | SeqOneByOne:iBCRD@0.2 | AllSimpleWilcox | ~. | 50 | power50 | 0 | 0.298 | 0.61 |
| ordinal | SeqOneByOne:iBCRD@0.2 | AllSimpleWilcox | ~1 | 50 | power50 | 0 | 0.298 | 0.61 |
| ordinal | Fixed:Blocking@0.2 | AllSimpleWilcox | ~. | 50 | power50 | 0 | 0.297 | 0.61 |
| ordinal | Fixed:Blocking@0.2 | AllSimpleWilcox | ~1 | 50 | power50 | 0 | 0.297 | 0.61 |
| ordinal | SeqOneByOne:KK14 | AllSimpleWilcox | ~. | 50 | power50 | 0 | 0.275 | 0.61 |
| ordinal | SeqOneByOne:KK14 | AllSimpleWilcox | ~1 | 50 | power50 | 0 | 0.275 | 0.61 |
| count | Fixed:Bernoulli@0.2 | AllSimpleWilcox | ~. | 50 | power20 | 0 | 0.541 | 0.61 |
| count | Fixed:Bernoulli@0.2 | AllSimpleWilcox | ~1 | 50 | power20 | 0 | 0.541 | 0.61 |
| count | SeqOneByOne:RandomBlockSize@0.2 | AllSimpleWilcox | ~. | 50 | power20 | 0 | 0.481 | 0.6 |
| count | SeqOneByOne:RandomBlockSize@0.2 | AllSimpleWilcox | ~1 | 50 | power20 | 0 | 0.481 | 0.6 |
| ordinal | Fixed:Bernoulli | OrdinalCauchitRegr | ~. | 50 | power80 | 1.48 | 0.897 | 0.6 |
| ordinal | Fixed:MatchingGreedyPairSwitching | OrdinalCauchitRegr | ~. | 52 | power80 | 1.48 | 0.899 | 0.6 |
| ordinal | SeqOneByOne:KK21stepwise | AllSimpleWilcox | ~. | 50 | power50 | 0 | 0.265 | 0.59 |
| ordinal | SeqOneByOne:KK21stepwise | AllSimpleWilcox | ~1 | 50 | power50 | 0 | 0.265 | 0.59 |
| count | SeqOneByOne:Bernoulli | AllSimpleWilcox | ~. | 50 | power20 | 0 | 0.385 | 0.59 |
| count | SeqOneByOne:Bernoulli | AllSimpleWilcox | ~1 | 50 | power20 | 0 | 0.385 | 0.59 |
| ordinal | SeqOneByOne:RandomBlockSize | OrdinalCauchitRegr | ~. | 50 | power80 | 1.48 | 0.97 | 0.59 |
| ordinal | Fixed:iBCRD | OrdinalCauchitRegr | ~. | 50 | power80 | 1.48 | 0.934 | 0.59 |
| ordinal | SeqOneByOne:Atkinson | OrdinalCauchitRegr | ~. | 50 | power80 | 1.48 | 0.933 | 0.58 |
| ordinal | SeqOneByOne:RandomBlockSize | OrdinalStereotypeLogitRegr | ~. | 50 | power80 | 2.2 | 1.04 | 0.58 |
| ordinal | SeqOneByOne:Urn | OrdinalCauchitRegr | ~. | 50 | power80 | 1.48 | 0.955 | 0.58 |
| ordinal | SeqOneByOne:iBCRD | OrdinalStereotypeLogitRegr | ~. | 50 | power80 | 2.2 | 1.1 | 0.58 |
| ordinal | Fixed:Bernoulli | OrdinalStereotypeLogitRegr | ~. | 50 | power80 | 2.2 | 1.13 | 0.58 |
| count | Fixed:iBCRD@0.2 | AllSimpleWilcox | ~. | 50 | power20 | 0 | 0.485 | 0.58 |
| count | Fixed:iBCRD@0.2 | AllSimpleWilcox | ~1 | 50 | power20 | 0 | 0.485 | 0.58 |
| ordinal | SeqOneByOne:Urn | OrdinalStereotypeLogitRegr | ~. | 50 | power80 | 2.2 | 1.11 | 0.57 |
| ordinal | Fixed:BinaryMatch | OrdinalStereotypeLogitRegr | ~. | 50 | power80 | 2.2 | 1.11 | 0.57 |
| count | Fixed:Blocking@0.2 | AllSimpleWilcox | ~. | 50 | power20 | 0 | 0.474 | 0.57 |
| count | Fixed:Blocking@0.2 | AllSimpleWilcox | ~1 | 50 | power20 | 0 | 0.474 | 0.57 |
| ordinal | SeqOneByOne:Efron | OrdinalCauchitRegr | ~. | 50 | power80 | 1.48 | 1.02 | 0.57 |
| count | SeqOneByOne:iBCRD@0.2 | AllSimpleWilcox | ~. | 50 | power20 | 0 | 0.457 | 0.57 |
| count | SeqOneByOne:iBCRD@0.2 | AllSimpleWilcox | ~1 | 50 | power20 | 0 | 0.457 | 0.57 |
| ordinal | SeqOneByOne:KK21 | OrdinalCauchitRegr | ~. | 50 | power50 | 1.06 | 0.652 | 0.57 |
| ordinal | Fixed:Optimal | OrdinalStereotypeLogitRegr | ~. | 50 | power80 | 2.2 | 1.06 | 0.56 |
| count | Fixed:MatchingGreedyPairSwitching | AllSimpleWilcox | ~. | 52 | power80 | 1 | 0.292 | 0.56 |
| count | Fixed:MatchingGreedyPairSwitching | AllSimpleWilcox | ~1 | 52 | power80 | 1 | 0.292 | 0.56 |
| ordinal | SeqOneByOne:Efron | OrdinalStereotypeLogitRegr | ~. | 50 | power80 | 2.2 | 1.11 | 0.56 |
| count | Fixed:BinaryMatch | AllSimpleWilcox | ~. | 50 | power80 | 1 | 0.32 | 0.55 |
| count | Fixed:BinaryMatch | AllSimpleWilcox | ~1 | 50 | power80 | 1 | 0.32 | 0.55 |
| ordinal | SeqOneByOne:KK14 | OrdinalCauchitRegr | ~. | 50 | power80 | 1.48 | 1.17 | 0.55 |
| ordinal | SeqOneByOne:Atkinson | OrdinalStereotypeLogitRegr | ~. | 50 | power80 | 2.2 | 1.07 | 0.55 |
| ordinal | Fixed:Greedy | OrdinalCauchitRegr | ~. | 50 | power80 | 1.48 | 0.925 | 0.55 |
| ordinal | Fixed:GreedyDOptimal | OrdinalCauchitRegr | ~. | 50 | power80 | 1.48 | 0.925 | 0.55 |
| ordinal | SeqOneByOne:Bernoulli | OrdinalStereotypeLogitRegr | ~. | 50 | power80 | 2.2 | 1.18 | 0.55 |
| ordinal | Fixed:MatchingGreedyPairSwitching | OrdinalStereotypeLogitRegr | ~. | 52 | power80 | 2.2 | 1.05 | 0.54 |
| ordinal | Fixed:OptimalBlocks | OrdinalCauchitRegr | ~. | 50 | power80 | 1.48 | 1.07 | 0.54 |
| ordinal | Fixed:Rerandomization | OrdinalStereotypeLogitRegr | ~. | 50 | power80 | 2.2 | 1.04 | 0.54 |
| ordinal | Fixed:Blocking | OrdinalStereotypeLogitRegr | ~. | 50 | power80 | 2.2 | 1.04 | 0.53 |
| ordinal | SeqOneByOne:iBCRD | OrdinalCauchitRegr | ~. | 50 | power80 | 1.48 | 0.929 | 0.53 |
| count | Fixed:GreedyDOptimal | AllSimpleWilcox | ~. | 50 | power80 | 1 | 0.278 | 0.53 |
| count | Fixed:GreedyDOptimal | AllSimpleWilcox | ~1 | 50 | power80 | 1 | 0.278 | 0.53 |
| count | Fixed:Greedy | AllSimpleWilcox | ~. | 50 | power80 | 1 | 0.278 | 0.53 |
| count | Fixed:Greedy | AllSimpleWilcox | ~1 | 50 | power80 | 1 | 0.278 | 0.53 |
| ordinal | Fixed:Greedy | OrdinalStereotypeLogitRegr | ~. | 50 | power80 | 2.2 | 1.03 | 0.52 |
| ordinal | Fixed:GreedyDOptimal | OrdinalStereotypeLogitRegr | ~. | 50 | power80 | 2.2 | 1.03 | 0.52 |
| ordinal | Fixed:iBCRD | OrdinalStereotypeLogitRegr | ~. | 50 | power80 | 2.2 | 1.02 | 0.52 |
| count | SeqOneByOne:Bernoulli@0.2 | AllSimpleWilcox | ~. | 50 | power20 | 0 | 0.482 | 0.52 |
| count | SeqOneByOne:Bernoulli@0.2 | AllSimpleWilcox | ~1 | 50 | power20 | 0 | 0.482 | 0.52 |
| ordinal | SeqOneByOne:SPBR | OrdinalStereotypeLogitRegr | ~. | 50 | power80 | 2.2 | 1.02 | 0.51 |
| ordinal | SeqOneByOne:PocockSimon | OrdinalStereotypeLogitRegr | ~. | 50 | power80 | 2.2 | 0.998 | 0.51 |
| ordinal | SeqOneByOne:Bernoulli | OrdinalCauchitRegr | ~. | 50 | power50 | 1.06 | 0.623 | 0.5 |
| ordinal | Fixed:OptimalBlocks | OrdinalStereotypeLogitRegr | ~. | 50 | power80 | 2.2 | 0.979 | 0.5 |
| ordinal | Fixed:OptimalBlocks@0.2 | OrdinalStereotypeLogitRegr | ~. | 50 | power80 | 2.22 | 1.09 | 0.5 |
| ordinal | SeqOneByOne:KK21 | OrdinalStereotypeLogitRegr | ~. | 50 | power80 | 2.2 | 0.924 | 0.5 |
| ordinal | SeqOneByOne:Bernoulli | OrdinalCauchitRegr | ~. | 50 | power80 | 1.48 | 1.15 | 0.5 |
| ordinal | Fixed:Blocking | OrdinalCauchitRegr | ~. | 50 | power80 | 1.48 | 0.978 | 0.49 |
| count | SeqOneByOne:Atkinson | AllSimpleWilcox | ~. | 50 | power80 | 1 | 0.292 | 0.49 |
| count | SeqOneByOne:Atkinson | AllSimpleWilcox | ~1 | 50 | power80 | 1 | 0.292 | 0.49 |
| ordinal | Fixed:MatchingGreedyPairSwitching | OrdinalCauchitRegr | ~. | 52 | power50 | 1.06 | 0.57 | 0.49 |
| ordinal | Fixed:Rerandomization | OrdinalCauchitRegr | ~. | 50 | power50 | 1.06 | 0.573 | 0.49 |
| ordinal | SeqOneByOne:KK21stepwise | OrdinalStereotypeLogitRegr | ~. | 50 | power80 | 2.2 | 0.949 | 0.49 |
| ordinal | SeqOneByOne:KK14 | OrdinalStereotypeLogitRegr | ~. | 50 | power80 | 2.2 | 0.93 | 0.49 |
| ordinal | SeqOneByOne:iBCRD | OrdinalAdjCatLogitRegr | ~. | 50 | power80 | 0.762 | 0.25 | 0.49 |
| count | Fixed:GreedyDOptimal@0.2 | AllSimpleWilcox | ~. | 50 | power80 | 1 | 0.357 | 0.49 |
| count | Fixed:GreedyDOptimal@0.2 | AllSimpleWilcox | ~1 | 50 | power80 | 1 | 0.357 | 0.49 |
| count | Fixed:Greedy@0.2 | AllSimpleWilcox | ~. | 50 | power80 | 1 | 0.357 | 0.49 |
| count | Fixed:Greedy@0.2 | AllSimpleWilcox | ~1 | 50 | power80 | 1 | 0.357 | 0.49 |
| ordinal | Fixed:Optimal | OrdinalCauchitRegr | ~. | 50 | power50 | 1.06 | 0.551 | 0.49 |
| ordinal | Fixed:OptimalBlocks | OrdinalCauchitRegr | ~. | 50 | power50 | 1.06 | 0.596 | 0.49 |
| ordinal | SeqOneByOne:SPBR | OrdinalCauchitRegr | ~. | 50 | power50 | 1.06 | 0.562 | 0.48 |
| count | Fixed:Rerandomization | AllSimpleWilcox | ~. | 50 | power80 | 1 | 0.288 | 0.48 |
| count | Fixed:Rerandomization | AllSimpleWilcox | ~1 | 50 | power80 | 1 | 0.288 | 0.48 |
| ordinal | SeqOneByOne:PocockSimon | OrdinalCauchitRegr | ~. | 50 | power50 | 1.06 | 0.532 | 0.48 |
| ordinal | SeqOneByOne:RandomBlockSize | OrdinalStereotypeLogitRegr | ~. | 50 | power50 | 1.52 | 0.773 | 0.48 |
| count | Fixed:Bernoulli | AllSimpleWilcox | ~. | 50 | power80 | 1 | 0.354 | 0.48 |
| count | Fixed:Bernoulli | AllSimpleWilcox | ~1 | 50 | power80 | 1 | 0.354 | 0.48 |
| ordinal | SeqOneByOne:KK21stepwise | OrdinalCauchitRegr | ~. | 50 | power50 | 1.06 | 0.598 | 0.48 |
| ordinal | Fixed:iBCRD | AllSimpleWilcox | ~. | 50 | power20 | 0 | 0.188 | 0.47 |
| ordinal | Fixed:iBCRD | AllSimpleWilcox | ~1 | 50 | power20 | 0 | 0.188 | 0.47 |
| ordinal | Fixed:OptimalBlocks | AllSimpleWilcox | ~. | 50 | power20 | 0 | 0.184 | 0.47 |
| ordinal | Fixed:OptimalBlocks | AllSimpleWilcox | ~1 | 50 | power20 | 0 | 0.184 | 0.47 |
| ordinal | SeqOneByOne:Efron | OrdinalCauchitRegr | ~. | 50 | power50 | 1.06 | 0.572 | 0.47 |
| ordinal | Fixed:OptimalBlocks@0.2 | AllSimpleWilcox | ~. | 50 | power20 | 0 | 0.192 | 0.47 |
| ordinal | Fixed:OptimalBlocks@0.2 | AllSimpleWilcox | ~1 | 50 | power20 | 0 | 0.192 | 0.47 |
| ordinal | Fixed:GreedyDOptimal@0.2 | OrdinalStereotypeLogitRegr | ~. | 50 | power80 | 2.22 | 1.05 | 0.47 |
| ordinal | Fixed:Greedy@0.2 | OrdinalStereotypeLogitRegr | ~. | 50 | power80 | 2.22 | 1.05 | 0.47 |
| ordinal | Fixed:BinaryMatch | OrdinalCauchitRegr | ~. | 50 | power50 | 1.06 | 0.559 | 0.47 |
| count | Fixed:OptimalBlocks | AllSimpleWilcox | ~. | 50 | power80 | 1 | 0.292 | 0.47 |
| count | Fixed:OptimalBlocks | AllSimpleWilcox | ~1 | 50 | power80 | 1 | 0.292 | 0.47 |
| ordinal | Fixed:MatchingGreedyPairSwitching | AllSimpleWilcox | ~. | 52 | power20 | 0 | 0.18 | 0.47 |
| ordinal | Fixed:MatchingGreedyPairSwitching | AllSimpleWilcox | ~1 | 52 | power20 | 0 | 0.18 | 0.47 |
| ordinal | SeqOneByOne:Efron | AllSimpleWilcox | ~. | 50 | power20 | 0 | 0.178 | 0.47 |
| ordinal | SeqOneByOne:Efron | AllSimpleWilcox | ~1 | 50 | power20 | 0 | 0.178 | 0.47 |
| ordinal | SeqOneByOne:RandomBlockSize | OrdinalAdjCatLogitRegr | ~. | 50 | power80 | 0.762 | 0.249 | 0.46 |
| ordinal | Fixed:BinaryMatch | OrdinalAdjCatLogitRegr | ~. | 50 | power80 | 0.762 | 0.248 | 0.46 |
| ordinal | SeqOneByOne:iBCRD | AllSimpleWilcox | ~. | 50 | power20 | 0 | 0.186 | 0.46 |
| ordinal | SeqOneByOne:iBCRD | AllSimpleWilcox | ~1 | 50 | power20 | 0 | 0.186 | 0.46 |
| ordinal | SeqOneByOne:iBCRD | OrdinalStereotypeLogitRegr | ~. | 50 | power50 | 1.52 | 0.832 | 0.46 |
| ordinal | Fixed:iBCRD@0.2 | OrdinalStereotypeLogitRegr | ~. | 50 | power80 | 2.22 | 1.03 | 0.46 |
| ordinal | SeqOneByOne:Urn | AllSimpleWilcox | ~. | 50 | power20 | 0 | 0.177 | 0.46 |
| ordinal | SeqOneByOne:Urn | AllSimpleWilcox | ~1 | 50 | power20 | 0 | 0.177 | 0.46 |
| ordinal | SeqOneByOne:PocockSimon | AllSimpleWilcox | ~. | 50 | power20 | 0 | 0.184 | 0.46 |
| ordinal | SeqOneByOne:PocockSimon | AllSimpleWilcox | ~1 | 50 | power20 | 0 | 0.184 | 0.46 |
| ordinal | SeqOneByOne:Atkinson | AllSimpleWilcox | ~. | 50 | power20 | 0 | 0.174 | 0.46 |
| ordinal | SeqOneByOne:Atkinson | AllSimpleWilcox | ~1 | 50 | power20 | 0 | 0.174 | 0.46 |
| ordinal | Fixed:BinaryMatch | OrdinalStereotypeLogitRegr | ~. | 50 | power50 | 1.52 | 0.749 | 0.45 |
| ordinal | SeqOneByOne:Urn | OrdinalAdjCatLogitRegr | ~. | 50 | power80 | 0.762 | 0.252 | 0.45 |
| count | SeqOneByOne:iBCRD | AllSimpleWilcox | ~. | 50 | power80 | 1 | 0.32 | 0.45 |
| count | SeqOneByOne:iBCRD | AllSimpleWilcox | ~1 | 50 | power80 | 1 | 0.32 | 0.45 |
| incidence | Fixed:iBCRD@0.2 | IncidProbitRegr | ~. | 50 | power80 | 1.01 | 1.05 | 0.45 |
| ordinal | SeqOneByOne:RandomBlockSize | AllSimpleWilcox | ~. | 50 | power20 | 0 | 0.171 | 0.45 |
| ordinal | SeqOneByOne:RandomBlockSize | AllSimpleWilcox | ~1 | 50 | power20 | 0 | 0.171 | 0.45 |
| count | SeqOneByOne:RandomBlockSize | AllSimpleWilcox | ~. | 50 | power80 | 1 | 0.308 | 0.45 |
| count | SeqOneByOne:RandomBlockSize | AllSimpleWilcox | ~1 | 50 | power80 | 1 | 0.308 | 0.45 |
| ordinal | Fixed:MatchingGreedyPairSwitching | OrdinalAdjCatLogitRegr | ~. | 52 | power80 | 0.762 | 0.223 | 0.45 |
| ordinal | SeqOneByOne:Bernoulli | AllSimpleWilcox | ~. | 50 | power20 | 0 | 0.174 | 0.45 |
| ordinal | SeqOneByOne:Bernoulli | AllSimpleWilcox | ~1 | 50 | power20 | 0 | 0.174 | 0.45 |
| ordinal | Fixed:Optimal@0.2 | OrdinalStereotypeLogitRegr | ~. | 50 | power80 | 2.22 | 0.982 | 0.45 |
| ordinal | Fixed:Rerandomization@0.2 | AllSimpleWilcox | ~. | 50 | power20 | 0 | 0.179 | 0.45 |
| ordinal | Fixed:Rerandomization@0.2 | AllSimpleWilcox | ~1 | 50 | power20 | 0 | 0.179 | 0.45 |
| incidence | SeqOneByOne:Bernoulli@0.2 | IncidProbitRegr | ~. | 50 | power80 | 1.01 | 1.03 | 0.44 |
| ordinal | SeqOneByOne:Atkinson | OrdinalCauchitRegr | ~. | 50 | power50 | 1.06 | 0.498 | 0.44 |
| ordinal | Fixed:MatchingGreedyPairSwitching | OrdinalStereotypeLogitRegr | ~. | 52 | power50 | 1.52 | 0.755 | 0.44 |
| ordinal | Fixed:Bernoulli | AllSimpleWilcox | ~. | 50 | power20 | 0 | 0.165 | 0.44 |
| ordinal | Fixed:Bernoulli | AllSimpleWilcox | ~1 | 50 | power20 | 0 | 0.165 | 0.44 |
| incidence | SeqOneByOne:Bernoulli@0.2 | IncidLogRegr | ~. | 50 | power80 | 1.71 | 3.23 | 0.44 |
| incidence | SeqOneByOne:RandomBlockSize@0.2 | IncidProbitRegr | ~. | 50 | power80 | 1.01 | 0.997 | 0.44 |
| ordinal | Fixed:Bernoulli@0.2 | OrdinalStereotypeLogitRegr | ~. | 50 | power80 | 2.22 | 1.04 | 0.44 |
| incidence | Fixed:Bernoulli@0.2 | IncidProbitRegr | ~. | 50 | power80 | 1.01 | 0.949 | 0.44 |
| incidence | Fixed:iBCRD@0.2 | IncidLogRegr | ~. | 50 | power80 | 1.71 | 3.19 | 0.44 |
| ordinal | SeqOneByOne:SPBR | AllSimpleWilcox | ~. | 50 | power20 | 0 | 0.159 | 0.44 |
| ordinal | SeqOneByOne:SPBR | AllSimpleWilcox | ~1 | 50 | power20 | 0 | 0.159 | 0.44 |
| ordinal | SeqOneByOne:KK14 | OrdinalCauchitRegr | ~. | 50 | power50 | 1.06 | 0.683 | 0.44 |
| ordinal | SeqOneByOne:Urn | OrdinalCauchitRegr | ~. | 50 | power50 | 1.06 | 0.54 | 0.44 |
| count | Fixed:Blocking | AllSimpleWilcox | ~. | 50 | power80 | 1 | 0.308 | 0.43 |
| count | Fixed:Blocking | AllSimpleWilcox | ~1 | 50 | power80 | 1 | 0.308 | 0.43 |
| ordinal | SeqOneByOne:RandomBlockSize | OrdinalCauchitRegr | ~. | 50 | power50 | 1.06 | 0.482 | 0.43 |
| ordinal | Fixed:Bernoulli | OrdinalCauchitRegr | ~. | 50 | power50 | 1.06 | 0.514 | 0.43 |
| ordinal | Fixed:Bernoulli | OrdinalStereotypeLogitRegr | ~. | 50 | power50 | 1.52 | 0.81 | 0.43 |
| ordinal | SeqOneByOne:Efron | OrdinalAdjCatLogitRegr | ~. | 50 | power80 | 0.762 | 0.235 | 0.43 |
| incidence | Fixed:Rerandomization@0.2 | IncidProbitRegr | ~. | 50 | power80 | 1.01 | 0.945 | 0.43 |
| ordinal | SeqOneByOne:Bernoulli | OrdinalAdjCatLogitRegr | ~. | 50 | power80 | 0.762 | 0.239 | 0.43 |
| count | SeqOneByOne:Efron | AllSimpleWilcox | ~. | 50 | power80 | 1 | 0.311 | 0.43 |
| count | SeqOneByOne:Efron | AllSimpleWilcox | ~1 | 50 | power80 | 1 | 0.311 | 0.43 |
| ordinal | SeqOneByOne:Bernoulli | OrdinalStereotypeLogitRegr | ~. | 50 | power50 | 1.52 | 0.783 | 0.43 |
| ordinal | Fixed:iBCRD@0.2 | AllSimpleWilcox | ~. | 50 | power20 | 0 | 0.184 | 0.43 |
| ordinal | Fixed:iBCRD@0.2 | AllSimpleWilcox | ~1 | 50 | power20 | 0 | 0.184 | 0.43 |
| ordinal | Fixed:iBCRD | OrdinalCauchitRegr | ~. | 50 | power50 | 1.06 | 0.547 | 0.43 |
| ordinal | Fixed:iBCRD | OrdinalAdjCatLogitRegr | ~. | 50 | power80 | 0.762 | 0.216 | 0.43 |
| ordinal | SeqOneByOne:PocockSimon | OrdinalCauchitRegr | ~. | 50 | power80 | 1.48 | 1.08 | 0.43 |
| ordinal | SeqOneByOne:Urn | OrdinalStereotypeLogitRegr | ~. | 50 | power50 | 1.52 | 0.744 | 0.43 |
| ordinal | SeqOneByOne:iBCRD@0.2 | AllSimpleWilcox | ~. | 50 | power20 | 0 | 0.182 | 0.43 |
| ordinal | SeqOneByOne:iBCRD@0.2 | AllSimpleWilcox | ~1 | 50 | power20 | 0 | 0.182 | 0.43 |
| incidence | Fixed:Blocking@0.2 | IncidProbitRegr | ~. | 50 | power80 | 1.01 | 0.971 | 0.43 |
| ordinal | SeqOneByOne:PocockSimon | OrdinalStereotypeLogitRegr | ~. | 50 | power50 | 1.52 | 0.805 | 0.43 |
| ordinal | Fixed:Rerandomization | AllSimpleWilcox | ~. | 50 | power20 | 0 | 0.166 | 0.43 |
| ordinal | Fixed:Rerandomization | AllSimpleWilcox | ~1 | 50 | power20 | 0 | 0.166 | 0.43 |
| ordinal | Fixed:iBCRD | OrdinalStereotypeLogitRegr | ~. | 50 | power50 | 1.52 | 0.746 | 0.43 |
| incidence | SeqOneByOne:RandomBlockSize@0.2 | IncidLogRegr | ~. | 50 | power80 | 1.71 | 3.13 | 0.43 |
| ordinal | SeqOneByOne:KK14 | AllSimpleWilcox | ~. | 50 | power20 | 0 | 0.158 | 0.43 |
| ordinal | SeqOneByOne:KK14 | AllSimpleWilcox | ~1 | 50 | power20 | 0 | 0.158 | 0.43 |
| ordinal | Fixed:Rerandomization | OrdinalAdjCatLogitRegr | ~. | 50 | power80 | 0.762 | 0.217 | 0.43 |
| ordinal | SeqOneByOne:PocockSimon | OrdinalAdjCatLogitRegr | ~. | 50 | power80 | 0.762 | 0.235 | 0.43 |
| ordinal | Fixed:Blocking@0.2 | OrdinalStereotypeLogitRegr | ~. | 50 | power80 | 2.22 | 0.97 | 0.43 |
| incidence | Fixed:Rerandomization | IncidProbitRegr | ~. | 50 | power80 | 1.01 | 0.29 | 0.43 |
| ordinal | SeqOneByOne:RandomBlockSize | OrdinalAdjCatLogitRegr | ~. | 50 | power50 | 0.517 | 0.188 | 0.43 |
| ordinal | Fixed:Blocking | OrdinalAdjCatLogitRegr | ~. | 50 | power80 | 0.762 | 0.2 | 0.42 |
| incidence | Fixed:Optimal@0.2 | IncidProbitRegr | ~. | 50 | power80 | 1.01 | 0.912 | 0.42 |
| ordinal | Fixed:BinaryMatch | AllSimpleWilcox | ~. | 50 | power20 | 0 | 0.16 | 0.42 |
| ordinal | Fixed:BinaryMatch | AllSimpleWilcox | ~1 | 50 | power20 | 0 | 0.16 | 0.42 |
| ordinal | Fixed:Greedy | OrdinalAdjCatLogitRegr | ~. | 50 | power80 | 0.762 | 0.223 | 0.42 |
| ordinal | Fixed:GreedyDOptimal | OrdinalAdjCatLogitRegr | ~. | 50 | power80 | 0.762 | 0.223 | 0.42 |
| ordinal | SeqOneByOne:Atkinson | OrdinalAdjCatLogitRegr | ~. | 50 | power80 | 0.762 | 0.235 | 0.42 |
| incidence | Fixed:Bernoulli@0.2 | IncidLogRegr | ~. | 50 | power80 | 1.71 | 2.94 | 0.42 |
| ordinal | Fixed:Blocking | OrdinalStereotypeLogitRegr | ~. | 50 | power50 | 1.52 | 0.669 | 0.42 |
| ordinal | Fixed:Rerandomization@0.2 | OrdinalStereotypeLogitRegr | ~. | 50 | power80 | 2.22 | 0.892 | 0.42 |
| ordinal | Fixed:Rerandomization | OrdinalStereotypeLogitRegr | ~. | 50 | power50 | 1.52 | 0.742 | 0.42 |
| ordinal | Fixed:Greedy | AllSimpleWilcox | ~. | 50 | power20 | 0 | 0.148 | 0.42 |
| ordinal | Fixed:Greedy | AllSimpleWilcox | ~1 | 50 | power20 | 0 | 0.148 | 0.42 |
| ordinal | Fixed:GreedyDOptimal | AllSimpleWilcox | ~. | 50 | power20 | 0 | 0.148 | 0.42 |
| ordinal | Fixed:GreedyDOptimal | AllSimpleWilcox | ~1 | 50 | power20 | 0 | 0.148 | 0.42 |
| incidence | Fixed:Rerandomization@0.2 | IncidLogRegr | ~. | 50 | power80 | 1.71 | 2.93 | 0.42 |
| ordinal | SeqOneByOne:iBCRD | OrdinalCauchitRegr | ~. | 50 | power50 | 1.06 | 0.544 | 0.42 |
| incidence | Fixed:OptimalBlocks@0.2 | IncidProbitRegr | ~. | 50 | power80 | 1.01 | 0.897 | 0.41 |
| incidence | SeqOneByOne:RandomBlockSize | IncidLogRegr | ~. | 50 | power80 | 1.72 | 0.446 | 0.41 |
| incidence | Fixed:Greedy | IncidProbitRegr | ~. | 50 | power80 | 1.01 | 0.283 | 0.41 |
| incidence | Fixed:GreedyDOptimal | IncidProbitRegr | ~. | 50 | power80 | 1.01 | 0.283 | 0.41 |
| count | Fixed:Optimal | AllSimpleWilcox | ~. | 50 | power80 | 1 | 0.236 | 0.41 |
| count | Fixed:Optimal | AllSimpleWilcox | ~1 | 50 | power80 | 1 | 0.236 | 0.41 |
| incidence | Fixed:GreedyDOptimal@0.2 | IncidProbitRegr | ~. | 50 | power80 | 1.01 | 0.865 | 0.41 |
| incidence | Fixed:Greedy@0.2 | IncidProbitRegr | ~. | 50 | power80 | 1.01 | 0.865 | 0.41 |
| ordinal | Fixed:Optimal | OrdinalAdjCatLogitRegr | ~. | 50 | power80 | 0.762 | 0.201 | 0.41 |
| incidence | Fixed:Blocking@0.2 | IncidLogRegr | ~. | 50 | power80 | 1.71 | 2.96 | 0.41 |
| ordinal | Fixed:OptimalBlocks | OrdinalAdjCatLogitRegr | ~. | 50 | power80 | 0.762 | 0.233 | 0.41 |
| ordinal | SeqOneByOne:iBCRD | OrdinalAdjCatLogitRegr | ~. | 50 | power50 | 0.517 | 0.185 | 0.41 |
| ordinal | Fixed:OptimalBlocks@0.2 | OrdinalAdjCatLogitRegr | ~. | 50 | power50 | 0.516 | 0.232 | 0.41 |
| ordinal | Fixed:Blocking | AllSimpleWilcox | ~. | 50 | power20 | 0 | 0.159 | 0.41 |
| ordinal | Fixed:Blocking | AllSimpleWilcox | ~1 | 50 | power20 | 0 | 0.159 | 0.41 |
| ordinal | SeqOneByOne:Atkinson | OrdinalStereotypeLogitRegr | ~. | 50 | power50 | 1.52 | 0.647 | 0.41 |
| incidence | SeqOneByOne:iBCRD@0.2 | IncidProbitRegr | ~. | 50 | power80 | 1.01 | 0.885 | 0.41 |
| ordinal | SeqOneByOne:KK21 | AllSimpleWilcox | ~. | 50 | power20 | 0 | 0.144 | 0.41 |
| ordinal | SeqOneByOne:KK21 | AllSimpleWilcox | ~1 | 50 | power20 | 0 | 0.144 | 0.41 |
| ordinal | Fixed:Greedy | OrdinalStereotypeLogitRegr | ~. | 50 | power50 | 1.52 | 0.718 | 0.41 |
| ordinal | Fixed:GreedyDOptimal | OrdinalStereotypeLogitRegr | ~. | 50 | power50 | 1.52 | 0.718 | 0.41 |
| count | SeqOneByOne:KK21stepwise | AllSimpleWilcox | ~. | 50 | power80 | 1 | 0.253 | 0.41 |
| count | SeqOneByOne:KK21stepwise | AllSimpleWilcox | ~1 | 50 | power80 | 1 | 0.253 | 0.41 |
| incidence | SeqOneByOne:SPBR@0.2 | IncidProbitRegr | ~. | 50 | power80 | 1.01 | 0.873 | 0.41 |
| ordinal | SeqOneByOne:Efron | OrdinalStereotypeLogitRegr | ~. | 50 | power50 | 1.52 | 0.717 | 0.41 |
| ordinal | Fixed:OptimalBlocks@0.2 | OrdinalStereotypeLogitRegr | ~. | 50 | power50 | 1.52 | 0.854 | 0.41 |
| ordinal | Fixed:OptimalBlocks | OrdinalStereotypeLogitRegr | ~. | 50 | power50 | 1.52 | 0.728 | 0.41 |
| survival | SeqOneByOne:Bernoulli | SurvivalCoxPHRegr | ~. | 50 | power80 | -1.01 | -0.218 | -0.4 |
| count | SeqOneByOne:KK21 | AllSimpleWilcox | ~. | 50 | power80 | 1 | 0.27 | 0.4 |
| count | SeqOneByOne:KK21 | AllSimpleWilcox | ~1 | 50 | power80 | 1 | 0.27 | 0.4 |
| incidence | SeqOneByOne:PocockSimon | IncidProbitRegr | ~. | 50 | power80 | 1.01 | 0.307 | 0.4 |
| count | SeqOneByOne:SPBR | AllSimpleWilcox | ~. | 50 | power80 | 1 | 0.281 | 0.4 |
| count | SeqOneByOne:SPBR | AllSimpleWilcox | ~1 | 50 | power80 | 1 | 0.281 | 0.4 |
| ordinal | SeqOneByOne:iBCRD@0.2 | OrdinalStereotypeLogitRegr | ~. | 50 | power80 | 2.22 | 0.913 | 0.4 |
| incidence | Fixed:Optimal@0.2 | IncidLogRegr | ~. | 50 | power80 | 1.71 | 2.73 | 0.4 |
| ordinal | Fixed:BinaryMatch | OrdinalAdjCatLogitRegr | ~. | 50 | power50 | 0.517 | 0.17 | 0.4 |
| incidence | Fixed:OptimalBlocks@0.2 | IncidLogRegr | ~. | 50 | power80 | 1.71 | 2.77 | 0.4 |
| ordinal | SeqOneByOne:RandomBlockSize@0.2 | OrdinalStereotypeLogitRegr | ~. | 50 | power80 | 2.22 | 0.877 | 0.4 |
| ordinal | Fixed:Optimal | AllSimpleWilcox | ~. | 50 | power20 | 0 | 0.138 | 0.4 |
| ordinal | Fixed:Optimal | AllSimpleWilcox | ~1 | 50 | power20 | 0 | 0.138 | 0.4 |
| incidence | SeqOneByOne:iBCRD@0.2 | IncidLogRegr | ~. | 50 | power80 | 1.71 | 2.72 | 0.4 |
| ordinal | SeqOneByOne:RandomBlockSize@0.2 | AllSimpleWilcox | ~. | 50 | power20 | 0 | 0.162 | 0.4 |
| ordinal | SeqOneByOne:RandomBlockSize@0.2 | AllSimpleWilcox | ~1 | 50 | power20 | 0 | 0.162 | 0.4 |
| incidence | SeqOneByOne:Bernoulli@0.2 | IncidLogRegr | ~1 | 50 | power80 | 1.43 | 2.85 | 0.4 |
| incidence | SeqOneByOne:SPBR@0.2 | IncidLogRegr | ~. | 50 | power80 | 1.71 | 2.72 | 0.4 |
| ordinal | Fixed:Blocking | OrdinalCauchitRegr | ~. | 50 | power50 | 1.06 | 0.487 | 0.4 |
| incidence | Fixed:iBCRD@0.2 | IncidLogRegr | ~1 | 50 | power80 | 1.43 | 2.73 | 0.4 |
| ordinal | SeqOneByOne:iBCRD | OrdinalOrderedProbitRegr | ~. | 50 | power80 | 0.879 | 0.183 | 0.39 |
| ordinal | SeqOneByOne:iBCRD | OrdinalContRatioRegr | ~. | 50 | power80 | 1.3 | 0.29 | 0.39 |
| ordinal | SeqOneByOne:RandomBlockSize | OrdinalContRatioRegr | ~. | 50 | power80 | 1.3 | 0.302 | 0.39 |
| incidence | SeqOneByOne:RandomBlockSize@0.2 | IncidLogRegr | ~1 | 50 | power80 | 1.43 | 2.72 | 0.39 |
| ordinal | Fixed:Optimal | OrdinalStereotypeLogitRegr | ~. | 50 | power50 | 1.52 | 0.649 | 0.39 |
| ordinal | Fixed:Greedy | OrdinalCauchitRegr | ~. | 50 | power50 | 1.06 | 0.461 | 0.39 |
| ordinal | Fixed:GreedyDOptimal | OrdinalCauchitRegr | ~. | 50 | power50 | 1.06 | 0.461 | 0.39 |
| ordinal | Fixed:Optimal@0.2 | AllSimpleWilcox | ~. | 50 | power20 | 0 | 0.156 | 0.39 |
| ordinal | Fixed:Optimal@0.2 | AllSimpleWilcox | ~1 | 50 | power20 | 0 | 0.156 | 0.39 |
| ordinal | SeqOneByOne:Urn | OrdinalContRatioRegr | ~. | 50 | power80 | 1.3 | 0.297 | 0.39 |
| count | Fixed:OptimalBlocks@0.2 | AllSimpleWilcox | ~. | 50 | power80 | 1 | 0.337 | 0.39 |
| count | Fixed:OptimalBlocks@0.2 | AllSimpleWilcox | ~1 | 50 | power80 | 1 | 0.337 | 0.39 |
| ordinal | SeqOneByOne:RandomBlockSize | OrdinalCloglogRegr | ~. | 50 | power80 | 1.11 | 0.258 | 0.39 |
| incidence | Fixed:GreedyDOptimal@0.2 | IncidLogRegr | ~. | 50 | power80 | 1.71 | 2.61 | 0.39 |
| incidence | Fixed:Greedy@0.2 | IncidLogRegr | ~. | 50 | power80 | 1.71 | 2.61 | 0.39 |
| incidence | SeqOneByOne:RandomBlockSize | IncidProbitRegr | ~. | 50 | power80 | 1.01 | 0.238 | 0.39 |
| ordinal | SeqOneByOne:Urn | OrdinalCloglogRegr | ~. | 50 | power80 | 1.11 | 0.252 | 0.39 |
| ordinal | SeqOneByOne:iBCRD | OrdinalPropOddsRegr | ~. | 50 | power80 | 1.51 | 0.319 | 0.39 |
| ordinal | SeqOneByOne:iBCRD | OrdinalPartialProportionalOddsRegr | ~. | 50 | power80 | 1.51 | 0.319 | 0.39 |
| ordinal | SeqOneByOne:SPBR | OrdinalStereotypeLogitRegr | ~. | 50 | power50 | 1.52 | 0.707 | 0.39 |
| count | SeqOneByOne:iBCRD@0.2 | AllSimpleWilcox | ~. | 50 | power80 | 1 | 0.385 | 0.39 |
| count | SeqOneByOne:iBCRD@0.2 | AllSimpleWilcox | ~1 | 50 | power80 | 1 | 0.385 | 0.39 |
| ordinal | SeqOneByOne:SPBR@0.2 | AllSimpleWilcox | ~. | 50 | power20 | 0 | 0.155 | 0.39 |
| ordinal | SeqOneByOne:SPBR@0.2 | AllSimpleWilcox | ~1 | 50 | power20 | 0 | 0.155 | 0.39 |
| incidence | Fixed:BinaryMatch | IncidProbitRegr | ~. | 50 | power80 | 1.01 | 0.29 | 0.39 |
| ordinal | SeqOneByOne:KK21 | OrdinalStereotypeLogitRegr | ~. | 50 | power50 | 1.52 | 0.589 | 0.39 |
| count | Fixed:Bernoulli@0.2 | AllSimpleWilcox | ~. | 50 | power80 | 1 | 0.427 | 0.39 |
| count | Fixed:Bernoulli@0.2 | AllSimpleWilcox | ~1 | 50 | power80 | 1 | 0.427 | 0.39 |
| ordinal | SeqOneByOne:Bernoulli@0.2 | OrdinalStereotypeLogitRegr | ~. | 50 | power80 | 2.22 | 0.891 | 0.39 |
| incidence | SeqOneByOne:KK21 | IncidProbitRegr | ~. | 50 | power80 | 1.01 | 0.31 | 0.39 |
| ordinal | SeqOneByOne:KK21 | OrdinalAdjCatLogitRegr | ~. | 50 | power80 | 0.762 | 0.205 | 0.39 |
| incidence | SeqOneByOne:SPBR | IncidProbitRegr | ~. | 50 | power80 | 1.01 | 0.281 | 0.39 |
| ordinal | Fixed:GreedyDOptimal@0.2 | OrdinalStereotypeLogitRegr | ~. | 50 | power50 | 1.52 | 0.836 | 0.38 |
| ordinal | Fixed:Greedy@0.2 | OrdinalStereotypeLogitRegr | ~. | 50 | power50 | 1.52 | 0.836 | 0.38 |
| ordinal | Fixed:BinaryMatch | OrdinalCloglogRegr | ~. | 50 | power80 | 1.11 | 0.237 | 0.38 |
| ordinal | Fixed:BinaryMatch | OrdinalContRatioRegr | ~. | 50 | power80 | 1.3 | 0.28 | 0.38 |
| ordinal | SeqOneByOne:iBCRD | OrdinalCloglogRegr | ~. | 50 | power80 | 1.11 | 0.246 | 0.38 |
| incidence | Fixed:MatchingGreedyPairSwitching | IncidProbitRegr | ~. | 52 | power80 | 1.01 | 0.302 | 0.38 |
| ordinal | SeqOneByOne:RandomBlockSize | OrdinalPropOddsRegr | ~. | 50 | power80 | 1.51 | 0.32 | 0.38 |
| ordinal | SeqOneByOne:RandomBlockSize | OrdinalPartialProportionalOddsRegr | ~. | 50 | power80 | 1.51 | 0.32 | 0.38 |
| ordinal | SeqOneByOne:KK21stepwise | AllSimpleWilcox | ~. | 50 | power20 | 0 | 0.126 | 0.38 |
| ordinal | SeqOneByOne:KK21stepwise | AllSimpleWilcox | ~1 | 50 | power20 | 0 | 0.126 | 0.38 |
| continuous | Fixed:GreedyDOptimal@0.2 | ContinQuantileRegr | ~1 | 50 | power80 | 0.779 | -0.161 | -0.38 |
| continuous | Fixed:Greedy@0.2 | ContinQuantileRegr | ~1 | 50 | power80 | 0.779 | -0.161 | -0.38 |
| incidence | Fixed:Rerandomization | IncidLogRegr | ~. | 50 | power80 | 1.72 | 0.553 | 0.38 |
| ordinal | Fixed:MatchingGreedyPairSwitching | OrdinalAdjCatLogitRegr | ~. | 52 | power50 | 0.517 | 0.156 | 0.38 |
| count | Fixed:iBCRD | AllSimpleWilcox | ~. | 50 | power80 | 1 | 0.268 | 0.38 |
| count | Fixed:iBCRD | AllSimpleWilcox | ~1 | 50 | power80 | 1 | 0.268 | 0.38 |
| ordinal | SeqOneByOne:RandomBlockSize | OrdinalOrderedProbitRegr | ~. | 50 | power80 | 0.879 | 0.178 | 0.38 |
| incidence | Fixed:Bernoulli@0.2 | IncidLogRegr | ~1 | 50 | power80 | 1.43 | 2.57 | 0.38 |
| incidence | Fixed:Blocking | IncidProbitRegr | ~. | 50 | power80 | 1.01 | 0.359 | 0.38 |
| ordinal | SeqOneByOne:RandomBlockSize | OrdinalCloglogRegr | ~. | 50 | power50 | 0.743 | 0.209 | 0.38 |
| ordinal | SeqOneByOne:SPBR@0.2 | OrdinalCauchitRegr | ~. | 50 | power50 | 1.05 | 0.66 | 0.38 |
| incidence | Fixed:Rerandomization | IncidLogRegr | ~. | 50 | power50 | 1.19 | 0.367 | 0.38 |
| ordinal | Fixed:Blocking@0.2 | AllSimpleWilcox | ~. | 50 | power20 | 0 | 0.159 | 0.38 |
| ordinal | Fixed:Blocking@0.2 | AllSimpleWilcox | ~1 | 50 | power20 | 0 | 0.159 | 0.38 |
| incidence | Fixed:iBCRD@0.2 | IncidProbitRegr | ~1 | 50 | power80 | 0.865 | 0.74 | 0.38 |
| ordinal | SeqOneByOne:Bernoulli | OrdinalCloglogRegr | ~. | 50 | power80 | 1.11 | 0.25 | 0.38 |
| count | Fixed:Optimal@0.2 | AllSimpleWilcox | ~. | 50 | power80 | 1 | 0.269 | 0.37 |
| count | Fixed:Optimal@0.2 | AllSimpleWilcox | ~1 | 50 | power80 | 1 | 0.269 | 0.37 |
| incidence | Fixed:Rerandomization@0.2 | IncidLogRegr | ~1 | 50 | power80 | 1.43 | 2.5 | 0.37 |
| incidence | Fixed:Blocking@0.2 | IncidLogRegr | ~1 | 50 | power80 | 1.43 | 2.51 | 0.37 |
| ordinal | SeqOneByOne:Urn | OrdinalPartialProportionalOddsRegr | ~. | 50 | power80 | 1.51 | 0.316 | 0.37 |
| ordinal | SeqOneByOne:Urn | OrdinalPropOddsRegr | ~. | 50 | power80 | 1.51 | 0.316 | 0.37 |
| ordinal | SeqOneByOne:RandomBlockSize | OrdinalContRatioRegr | ~. | 50 | power50 | 0.883 | 0.241 | 0.37 |
| incidence | Fixed:Greedy | IncidLogRegr | ~. | 50 | power80 | 1.72 | 0.541 | 0.37 |
| incidence | Fixed:GreedyDOptimal | IncidLogRegr | ~. | 50 | power80 | 1.72 | 0.541 | 0.37 |
| survival | SeqOneByOne:Efron | SurvivalCoxPHRegr | ~. | 50 | power80 | -1.01 | -0.203 | -0.37 |
| ordinal | Fixed:GreedyDOptimal@0.2 | AllSimpleWilcox | ~. | 50 | power20 | 0 | 0.144 | 0.37 |
| ordinal | Fixed:GreedyDOptimal@0.2 | AllSimpleWilcox | ~1 | 50 | power20 | 0 | 0.144 | 0.37 |
| ordinal | Fixed:Greedy@0.2 | AllSimpleWilcox | ~. | 50 | power20 | 0 | 0.144 | 0.37 |
| ordinal | Fixed:Greedy@0.2 | AllSimpleWilcox | ~1 | 50 | power20 | 0 | 0.144 | 0.37 |
| ordinal | SeqOneByOne:Bernoulli | OrdinalContRatioRegr | ~. | 50 | power80 | 1.3 | 0.287 | 0.37 |
| incidence | Fixed:Bernoulli | IncidProbitRegr | ~. | 50 | power80 | 1.01 | 0.307 | 0.37 |
| ordinal | Fixed:Bernoulli@0.2 | OrdinalStereotypeLogitRegr | ~. | 50 | power50 | 1.52 | 0.817 | 0.37 |
| ordinal | Fixed:iBCRD@0.2 | OrdinalStereotypeLogitRegr | ~. | 50 | power50 | 1.52 | 0.795 | 0.37 |
| incidence | SeqOneByOne:RandomBlockSize@0.2 | IncidProbitRegr | ~1 | 50 | power80 | 0.865 | 0.728 | 0.37 |
| ordinal | SeqOneByOne:KK21stepwise | OrdinalAdjCatLogitRegr | ~. | 50 | power80 | 0.762 | 0.205 | 0.37 |
| incidence | Fixed:iBCRD | IncidLogRegr | ~. | 50 | power50 | 1.19 | 0.356 | 0.37 |
| ordinal | SeqOneByOne:Urn | OrdinalOrderedProbitRegr | ~. | 50 | power80 | 0.879 | 0.178 | 0.37 |
| count | SeqOneByOne:Urn | AllSimpleWilcox | ~. | 50 | power80 | 1 | 0.277 | 0.37 |
| count | SeqOneByOne:Urn | AllSimpleWilcox | ~1 | 50 | power80 | 1 | 0.277 | 0.37 |
| count | SeqOneByOne:SPBR@0.2 | AllSimpleWilcox | ~. | 50 | power80 | 1 | 0.379 | 0.37 |
| count | SeqOneByOne:SPBR@0.2 | AllSimpleWilcox | ~1 | 50 | power80 | 1 | 0.379 | 0.37 |
| ordinal | SeqOneByOne:Urn | OrdinalAdjCatLogitRegr | ~. | 50 | power50 | 0.517 | 0.176 | 0.37 |
| ordinal | Fixed:Bernoulli@0.2 | AllSimpleWilcox | ~. | 50 | power20 | 0 | 0.164 | 0.37 |
| ordinal | Fixed:Bernoulli@0.2 | AllSimpleWilcox | ~1 | 50 | power20 | 0 | 0.164 | 0.37 |
| incidence | SeqOneByOne:SPBR@0.2 | IncidLogRegr | ~1 | 50 | power80 | 1.43 | 2.4 | 0.37 |
| count | SeqOneByOne:RandomBlockSize@0.2 | AllSimpleWilcox | ~. | 50 | power80 | 1 | 0.369 | 0.37 |
| count | SeqOneByOne:RandomBlockSize@0.2 | AllSimpleWilcox | ~1 | 50 | power80 | 1 | 0.369 | 0.37 |
| count | SeqOneByOne:Bernoulli@0.2 | AllSimpleWilcox | ~. | 50 | power80 | 1 | 0.382 | 0.37 |
| count | SeqOneByOne:Bernoulli@0.2 | AllSimpleWilcox | ~1 | 50 | power80 | 1 | 0.382 | 0.37 |
| count | SeqOneByOne:PocockSimon | AllSimpleWilcox | ~. | 50 | power80 | 1 | 0.25 | 0.37 |
| count | SeqOneByOne:PocockSimon | AllSimpleWilcox | ~1 | 50 | power80 | 1 | 0.25 | 0.37 |
| ordinal | Fixed:Optimal@0.2 | OrdinalStereotypeLogitRegr | ~. | 50 | power50 | 1.52 | 0.741 | 0.37 |
| incidence | Fixed:OptimalBlocks@0.2 | IncidLogRegr | ~1 | 50 | power80 | 1.43 | 2.37 | 0.37 |
| incidence | Fixed:iBCRD | IncidProbitRegr | ~. | 50 | power80 | 1.01 | 0.312 | 0.36 |
| incidence | Fixed:BinaryMatch | IncidLogRegr | ~. | 50 | power80 | 1.72 | 0.557 | 0.36 |
| incidence | SeqOneByOne:Bernoulli@0.2 | IncidProbitRegr | ~1 | 50 | power80 | 0.865 | 0.745 | 0.36 |
| ordinal | SeqOneByOne:KK21stepwise | OrdinalStereotypeLogitRegr | ~. | 50 | power50 | 1.52 | 0.583 | 0.36 |
| incidence | SeqOneByOne:iBCRD | IncidProbitRegr | ~. | 50 | power80 | 1.01 | 0.306 | 0.36 |
| ordinal | SeqOneByOne:Bernoulli@0.2 | AllSimpleWilcox | ~. | 50 | power20 | 0 | 0.162 | 0.36 |
| ordinal | SeqOneByOne:Bernoulli@0.2 | AllSimpleWilcox | ~1 | 50 | power20 | 0 | 0.162 | 0.36 |
| ordinal | Fixed:MatchingGreedyPairSwitching | OrdinalContRatioRegr | ~. | 52 | power80 | 1.3 | 0.246 | 0.36 |
| ordinal | Fixed:Optimal | OrdinalCloglogRegr | ~. | 50 | power80 | 1.11 | 0.209 | 0.36 |
| ordinal | Fixed:iBCRD | OrdinalCloglogRegr | ~. | 50 | power80 | 1.11 | 0.216 | 0.36 |
| incidence | Fixed:Optimal@0.2 | IncidLogRegr | ~1 | 50 | power80 | 1.43 | 2.29 | 0.36 |
| incidence | SeqOneByOne:Bernoulli | IncidProbitRegr | ~. | 50 | power80 | 1.01 | 0.376 | 0.36 |
| ordinal | SeqOneByOne:SPBR@0.2 | OrdinalStereotypeLogitRegr | ~. | 50 | power80 | 2.22 | 0.761 | 0.36 |
| ordinal | SeqOneByOne:Atkinson | OrdinalCloglogRegr | ~. | 50 | power80 | 1.11 | 0.231 | 0.36 |
| ordinal | SeqOneByOne:KK14 | OrdinalAdjCatLogitRegr | ~. | 50 | power80 | 0.762 | 0.19 | 0.36 |
| ordinal | Fixed:OptimalBlocks@0.2 | OrdinalContRatioRegr | ~. | 50 | power50 | 0.861 | 0.282 | 0.36 |
| incidence | Fixed:Bernoulli@0.2 | IncidProbitRegr | ~1 | 50 | power80 | 0.865 | 0.688 | 0.36 |
| ordinal | SeqOneByOne:Atkinson | OrdinalContRatioRegr | ~. | 50 | power80 | 1.3 | 0.271 | 0.36 |
| ordinal | Fixed:MatchingGreedyPairSwitching | OrdinalCloglogRegr | ~. | 52 | power80 | 1.11 | 0.207 | 0.36 |
| ordinal | SeqOneByOne:Efron | OrdinalContRatioRegr | ~. | 50 | power80 | 1.3 | 0.275 | 0.36 |
| ordinal | SeqOneByOne:KK21 | OrdinalCauchitRegr | ~1 | 50 | power80 | 0.98 | 0.206 | 0.36 |
| ordinal | Fixed:Blocking@0.2 | OrdinalStereotypeLogitRegr | ~. | 50 | power50 | 1.52 | 0.747 | 0.36 |
| incidence | SeqOneByOne:Urn | IncidProbitRegr | ~. | 50 | power80 | 1.01 | 0.306 | 0.36 |
| incidence | SeqOneByOne:SPBR | IncidLogRegr | ~. | 50 | power80 | 1.72 | 0.544 | 0.36 |
| count | SeqOneByOne:KK14 | AllSimpleWilcox | ~. | 50 | power80 | 1 | 0.226 | 0.36 |
| count | SeqOneByOne:KK14 | AllSimpleWilcox | ~1 | 50 | power80 | 1 | 0.226 | 0.36 |
| ordinal | Fixed:iBCRD | OrdinalContRatioRegr | ~. | 50 | power80 | 1.3 | 0.248 | 0.36 |
| ordinal | SeqOneByOne:KK14 | OrdinalStereotypeLogitRegr | ~. | 50 | power50 | 1.52 | 0.583 | 0.35 |
| ordinal | SeqOneByOne:KK21 | OrdinalCauchitRegr | ~. | 50 | power20 | 0.601 | 0.343 | 0.35 |
| ordinal | Fixed:BinaryMatch | OrdinalPropOddsRegr | ~. | 50 | power80 | 1.51 | 0.295 | 0.35 |
| ordinal | Fixed:BinaryMatch | OrdinalPartialProportionalOddsRegr | ~. | 50 | power80 | 1.51 | 0.295 | 0.35 |
| ordinal | SeqOneByOne:KK14 | OrdinalCauchitRegr | ~. | 50 | power20 | 0.601 | 0.365 | 0.35 |
| incidence | SeqOneByOne:iBCRD@0.2 | IncidLogRegr | ~1 | 50 | power80 | 1.43 | 2.3 | 0.35 |
| count | SeqOneByOne:Bernoulli | AllSimpleWilcox | ~. | 50 | power80 | 1 | 0.266 | 0.35 |
| count | SeqOneByOne:Bernoulli | AllSimpleWilcox | ~1 | 50 | power80 | 1 | 0.266 | 0.35 |
| incidence | SeqOneByOne:SPBR@0.2 | IncidProbitRegr | ~1 | 50 | power80 | 0.865 | 0.652 | 0.35 |
| ordinal | SeqOneByOne:PocockSimon | OrdinalAdjCatLogitRegr | ~. | 50 | power50 | 0.517 | 0.16 | 0.35 |
| ordinal | SeqOneByOne:Efron | OrdinalCloglogRegr | ~. | 50 | power80 | 1.11 | 0.24 | 0.35 |
| incidence | Fixed:Rerandomization@0.2 | IncidProbitRegr | ~1 | 50 | power80 | 0.865 | 0.668 | 0.35 |
| ordinal | SeqOneByOne:RandomBlockSize | OrdinalPropOddsRegr | ~. | 50 | power50 | 1.04 | 0.257 | 0.35 |
| ordinal | SeqOneByOne:RandomBlockSize | OrdinalPartialProportionalOddsRegr | ~. | 50 | power50 | 1.04 | 0.257 | 0.35 |
| ordinal | Fixed:OptimalBlocks@0.2 | OrdinalPropOddsRegr | ~. | 50 | power50 | 1.02 | 0.313 | 0.35 |
| survival | Fixed:Rerandomization@0.2 | SurvivalRestrictedMeanDiff | ~. | 50 | power20 | 0.262 | 0.142 | 0.35 |
| survival | Fixed:Rerandomization@0.2 | SurvivalRestrictedMeanDiff | ~1 | 50 | power20 | 0.262 | 0.142 | 0.35 |
| incidence | SeqOneByOne:PocockSimon | IncidLogRegr | ~. | 50 | power50 | 1.19 | 0.367 | 0.35 |
| ordinal | Fixed:OptimalBlocks@0.2 | OrdinalPartialProportionalOddsRegr | ~. | 50 | power50 | 1.02 | 0.312 | 0.35 |
| incidence | Fixed:Blocking@0.2 | IncidProbitRegr | ~1 | 50 | power80 | 0.865 | 0.673 | 0.35 |
| ordinal | SeqOneByOne:PocockSimon | OrdinalContRatioRegr | ~. | 50 | power80 | 1.3 | 0.268 | 0.35 |
| ordinal | Fixed:Optimal | OrdinalContRatioRegr | ~. | 50 | power80 | 1.3 | 0.235 | 0.35 |
| incidence | Fixed:Rerandomization | IncidProbitRegr | ~. | 50 | power50 | 0.709 | 0.196 | 0.35 |
| ordinal | Fixed:OptimalBlocks@0.2 | OrdinalCloglogRegr | ~. | 50 | power50 | 0.723 | 0.239 | 0.35 |
| count | Fixed:Rerandomization@0.2 | AllSimpleWilcox | ~. | 50 | power80 | 1 | 0.275 | 0.35 |
| count | Fixed:Rerandomization@0.2 | AllSimpleWilcox | ~1 | 50 | power80 | 1 | 0.275 | 0.35 |
| ordinal | SeqOneByOne:Atkinson | OrdinalAdjCatLogitRegr | ~. | 50 | power50 | 0.517 | 0.152 | 0.35 |
| incidence | SeqOneByOne:Atkinson | IncidProbitRegr | ~. | 50 | power80 | 1.01 | 0.281 | 0.35 |
| ordinal | Fixed:Rerandomization | OrdinalContRatioRegr | ~. | 50 | power80 | 1.3 | 0.249 | 0.35 |
| ordinal | SeqOneByOne:Bernoulli | OrdinalPartialProportionalOddsRegr | ~. | 50 | power80 | 1.51 | 0.299 | 0.35 |
| ordinal | SeqOneByOne:Bernoulli | OrdinalPropOddsRegr | ~. | 50 | power80 | 1.51 | 0.299 | 0.35 |
| ordinal | Fixed:Greedy | OrdinalAdjCatLogitRegr | ~. | 50 | power50 | 0.517 | 0.151 | 0.35 |
| ordinal | Fixed:GreedyDOptimal | OrdinalAdjCatLogitRegr | ~. | 50 | power50 | 0.517 | 0.151 | 0.35 |
| ordinal | SeqOneByOne:Bernoulli | OrdinalAdjCatLogitRegr | ~. | 50 | power50 | 0.517 | 0.161 | 0.35 |
| survival | SeqOneByOne:Bernoulli | SurvivalStratCoxPHRegr | ~. | 50 | power80 | -1.01 | -0.206 | -0.35 |
| ordinal | Fixed:Blocking | OrdinalContRatioRegr | ~. | 50 | power80 | 1.3 | 0.236 | 0.35 |
| ordinal | Fixed:Bernoulli | OrdinalAdjCatLogitRegr | ~. | 50 | power50 | 0.517 | 0.156 | 0.35 |
| incidence | Fixed:Optimal@0.2 | IncidProbitRegr | ~1 | 50 | power80 | 0.865 | 0.628 | 0.35 |
| incidence | Fixed:MatchingGreedyPairSwitching | IncidLogRegr | ~. | 52 | power50 | 1.19 | 0.33 | 0.35 |
| incidence | Fixed:OptimalBlocks@0.2 | IncidProbitRegr | ~1 | 50 | power80 | 0.865 | 0.641 | 0.35 |
| incidence | SeqOneByOne:KK21stepwise | IncidProbitRegr | ~. | 50 | power80 | 1.01 | 0.269 | 0.35 |
| ordinal | Fixed:BinaryMatch | OrdinalOrderedProbitRegr | ~. | 50 | power80 | 0.879 | 0.162 | 0.35 |
| incidence | Fixed:iBCRD | IncidProbitRegr | ~. | 50 | power50 | 0.709 | 0.192 | 0.35 |
| ordinal | Fixed:Blocking | OrdinalCloglogRegr | ~. | 50 | power80 | 1.11 | 0.205 | 0.35 |
| continuous | Fixed:MatchingGreedyPairSwitching | ContinQuantileRegr | ~1 | 52 | power80 | 0.774 | -0.128 | -0.35 |
| ordinal | Fixed:iBCRD | OrdinalAdjCatLogitRegr | ~. | 50 | power50 | 0.517 | 0.146 | 0.34 |
| ordinal | SeqOneByOne:KK21stepwise | OrdinalCauchitRegr | ~. | 50 | power20 | 0.601 | 0.334 | 0.34 |
| incidence | Fixed:GreedyDOptimal@0.2 | IncidLogRegr | ~1 | 50 | power80 | 1.43 | 2.13 | 0.34 |
| incidence | Fixed:Greedy@0.2 | IncidLogRegr | ~1 | 50 | power80 | 1.43 | 2.13 | 0.34 |
| survival | SeqOneByOne:RandomBlockSize@0.2 | SurvivalRestrictedMeanDiff | ~. | 50 | power20 | 0.262 | 0.147 | 0.34 |
| survival | SeqOneByOne:RandomBlockSize@0.2 | SurvivalRestrictedMeanDiff | ~1 | 50 | power20 | 0.262 | 0.147 | 0.34 |
| ordinal | SeqOneByOne:Atkinson | OrdinalPropOddsRegr | ~. | 50 | power80 | 1.51 | 0.284 | 0.34 |
| ordinal | SeqOneByOne:Atkinson | OrdinalPartialProportionalOddsRegr | ~. | 50 | power80 | 1.51 | 0.284 | 0.34 |
| ordinal | SeqOneByOne:PocockSimon | OrdinalCloglogRegr | ~. | 50 | power80 | 1.11 | 0.226 | 0.34 |
| incidence | SeqOneByOne:Efron | IncidProbitRegr | ~. | 50 | power80 | 1.01 | 0.326 | 0.34 |
| ordinal | Fixed:OptimalBlocks@0.2 | OrdinalOrderedProbitRegr | ~. | 50 | power50 | 0.604 | 0.177 | 0.34 |
| ordinal | SeqOneByOne:Atkinson | OrdinalOrderedProbitRegr | ~. | 50 | power80 | 0.879 | 0.161 | 0.34 |
| ordinal | SeqOneByOne:Efron | OrdinalPartialProportionalOddsRegr | ~. | 50 | power80 | 1.51 | 0.287 | 0.34 |
| ordinal | SeqOneByOne:Efron | OrdinalPropOddsRegr | ~. | 50 | power80 | 1.51 | 0.287 | 0.34 |
| ordinal | Fixed:Greedy | OrdinalCloglogRegr | ~. | 50 | power80 | 1.11 | 0.212 | 0.34 |
| ordinal | Fixed:GreedyDOptimal | OrdinalCloglogRegr | ~. | 50 | power80 | 1.11 | 0.212 | 0.34 |
| continuous | Fixed:Optimal@0.2 | ContinQuantileRegr | ~1 | 50 | power80 | 0.779 | -0.143 | -0.34 |
| ordinal | Fixed:Greedy | OrdinalContRatioRegr | ~. | 50 | power80 | 1.3 | 0.245 | 0.34 |
| ordinal | Fixed:GreedyDOptimal | OrdinalContRatioRegr | ~. | 50 | power80 | 1.3 | 0.245 | 0.34 |
| ordinal | Fixed:MatchingGreedyPairSwitching | OrdinalPartialProportionalOddsRegr | ~. | 52 | power80 | 1.51 | 0.264 | 0.34 |
| ordinal | Fixed:MatchingGreedyPairSwitching | OrdinalPropOddsRegr | ~. | 52 | power80 | 1.51 | 0.264 | 0.34 |
| ordinal | SeqOneByOne:RandomBlockSize | OrdinalOrderedProbitRegr | ~. | 50 | power50 | 0.614 | 0.142 | 0.34 |
| ordinal | Fixed:Rerandomization@0.2 | OrdinalStereotypeLogitRegr | ~. | 50 | power50 | 1.52 | 0.678 | 0.34 |
| count | Fixed:Blocking@0.2 | AllSimpleWilcox | ~. | 50 | power80 | 1 | 0.352 | 0.34 |
| count | Fixed:Blocking@0.2 | AllSimpleWilcox | ~1 | 50 | power80 | 1 | 0.352 | 0.34 |
| ordinal | Fixed:Rerandomization | OrdinalCloglogRegr | ~. | 50 | power80 | 1.11 | 0.207 | 0.34 |
| ordinal | SeqOneByOne:iBCRD | OrdinalPropOddsRegr | ~. | 50 | power50 | 1.04 | 0.253 | 0.34 |
| ordinal | SeqOneByOne:iBCRD | OrdinalPartialProportionalOddsRegr | ~. | 50 | power50 | 1.04 | 0.253 | 0.34 |
| survival | Fixed:Bernoulli@0.2 | SurvivalRestrictedMeanDiff | ~. | 50 | power20 | 0.188 | 0.151 | 0.34 |
| survival | Fixed:Bernoulli@0.2 | SurvivalRestrictedMeanDiff | ~1 | 50 | power20 | 0.188 | 0.151 | 0.34 |
| ordinal | SeqOneByOne:Efron | OrdinalAdjCatLogitRegr | ~. | 50 | power50 | 0.517 | 0.161 | 0.34 |
| ordinal | SeqOneByOne:PocockSimon | OrdinalPropOddsRegr | ~. | 50 | power80 | 1.51 | 0.283 | 0.34 |
| ordinal | SeqOneByOne:PocockSimon | OrdinalPartialProportionalOddsRegr | ~. | 50 | power80 | 1.51 | 0.283 | 0.34 |
| ordinal | SeqOneByOne:iBCRD | OrdinalContRatioRegr | ~. | 50 | power50 | 0.883 | 0.224 | 0.34 |
| ordinal | Fixed:BinaryMatch | OrdinalCloglogRegr | ~. | 50 | power50 | 0.743 | 0.182 | 0.34 |
| ordinal | Fixed:Rerandomization | OrdinalAdjCatLogitRegr | ~. | 50 | power50 | 0.517 | 0.143 | 0.33 |
| ordinal | SeqOneByOne:SPBR | OrdinalCauchitRegr | ~. | 50 | power20 | 0.601 | 0.332 | 0.33 |
| ordinal | Fixed:MatchingGreedyPairSwitching | OrdinalOrderedProbitRegr | ~. | 52 | power80 | 0.879 | 0.147 | 0.33 |
| incidence | Fixed:Rerandomization@0.2 | IncidProbitRegr | ~. | 50 | power50 | 0.721 | 0.551 | 0.33 |
| ordinal | Fixed:MatchingGreedyPairSwitching | OrdinalCauchitRegr | ~. | 52 | power20 | 0.601 | 0.308 | 0.33 |
| incidence | Fixed:Optimal | IncidProbitRegr | ~. | 50 | power80 | 1.01 | 0.298 | 0.33 |
| ordinal | Fixed:iBCRD | OrdinalPartialProportionalOddsRegr | ~. | 50 | power80 | 1.51 | 0.265 | 0.33 |
| ordinal | Fixed:iBCRD | OrdinalPropOddsRegr | ~. | 50 | power80 | 1.51 | 0.265 | 0.33 |
| ordinal | SeqOneByOne:Bernoulli@0.2 | OrdinalStereotypeLogitRegr | ~. | 50 | power50 | 1.52 | 0.724 | 0.33 |
| survival | Fixed:Optimal@0.2 | SurvivalRestrictedMeanDiff | ~. | 50 | power20 | 0.262 | 0.122 | 0.33 |
| survival | Fixed:Optimal@0.2 | SurvivalRestrictedMeanDiff | ~1 | 50 | power20 | 0.262 | 0.122 | 0.33 |
| ordinal | Fixed:Blocking | OrdinalAdjCatLogitRegr | ~. | 50 | power50 | 0.517 | 0.133 | 0.33 |
| ordinal | SeqOneByOne:iBCRD | OrdinalOrderedProbitRegr | ~. | 50 | power50 | 0.614 | 0.141 | 0.33 |
| ordinal | SeqOneByOne:iBCRD | OrdinalCloglogRegr | ~. | 50 | power50 | 0.743 | 0.192 | 0.33 |
| ordinal | SeqOneByOne:Bernoulli | OrdinalOrderedProbitRegr | ~. | 50 | power80 | 0.879 | 0.161 | 0.33 |
| incidence | SeqOneByOne:RandomBlockSize | IncidLogRegr | ~. | 50 | power50 | 1.19 | 0.305 | 0.33 |
| survival | SeqOneByOne:Urn | SurvivalCoxPHRegr | ~. | 50 | power80 | -1.01 | -0.177 | -0.33 |
| ordinal | SeqOneByOne:Atkinson | OrdinalCauchitRegr | ~. | 50 | power20 | 0.601 | 0.302 | 0.33 |
| incidence | SeqOneByOne:PocockSimon | IncidProbitRegr | ~. | 50 | power50 | 0.709 | 0.2 | 0.33 |
| incidence | Fixed:MatchingGreedyPairSwitching | IncidLogRegr | ~. | 52 | power80 | 1.72 | 0.6 | 0.33 |
| ordinal | Fixed:OptimalBlocks | OrdinalContRatioRegr | ~. | 50 | power80 | 1.3 | 0.26 | 0.33 |
| ordinal | SeqOneByOne:KK21stepwise | OrdinalCauchitRegr | ~1 | 50 | power80 | 0.98 | 0.204 | 0.33 |
| ordinal | Fixed:OptimalBlocks | OrdinalAdjCatLogitRegr | ~. | 50 | power50 | 0.517 | 0.157 | 0.33 |
| ordinal | SeqOneByOne:Efron | OrdinalOrderedProbitRegr | ~. | 50 | power80 | 0.879 | 0.156 | 0.33 |
| count | SeqOneByOne:KK14 | AllSimpleWilcox | ~. | 50 | power50 | 1 | -0.199 | -0.33 |
| count | SeqOneByOne:KK14 | AllSimpleWilcox | ~1 | 50 | power50 | 1 | -0.199 | -0.33 |
| incidence | SeqOneByOne:Efron | IncidLogRegr | ~. | 50 | power50 | 1.19 | 0.327 | 0.33 |
| incidence | Fixed:BinaryMatch | IncidProbitRegr | ~. | 50 | power50 | 0.709 | 0.196 | 0.33 |
| incidence | Fixed:Bernoulli | IncidLogRegr | ~. | 50 | power80 | 1.72 | 0.587 | 0.33 |
| survival | SeqOneByOne:Bernoulli@0.2 | SurvivalRestrictedMeanDiff | ~. | 50 | power20 | 0.2 | 0.142 | 0.33 |
| survival | SeqOneByOne:Bernoulli@0.2 | SurvivalRestrictedMeanDiff | ~1 | 50 | power20 | 0.2 | 0.142 | 0.33 |
| incidence | SeqOneByOne:iBCRD@0.2 | IncidProbitRegr | ~1 | 50 | power80 | 0.865 | 0.609 | 0.33 |
| ordinal | Fixed:BinaryMatch | OrdinalContRatioRegr | ~. | 50 | power50 | 0.883 | 0.209 | 0.33 |
| ordinal | Fixed:OptimalBlocks | OrdinalCloglogRegr | ~. | 50 | power80 | 1.11 | 0.218 | 0.33 |
| ordinal | Fixed:Optimal@0.2 | OrdinalCauchitRegr | ~. | 50 | power20 | 0.592 | 0.388 | 0.32 |
| incidence | Fixed:MatchingGreedyPairSwitching | IncidProbitRegr | ~. | 52 | power50 | 0.709 | 0.175 | 0.32 |
| survival | SeqOneByOne:KK14 | SurvivalCoxPHRegr | ~. | 50 | power80 | -1.01 | -0.164 | -0.32 |
| count | SeqOneByOne:KK21 | AllSimpleWilcox | ~. | 50 | power50 | 1 | -0.202 | -0.32 |
| count | SeqOneByOne:KK21 | AllSimpleWilcox | ~1 | 50 | power50 | 1 | -0.202 | -0.32 |
| incidence | Fixed:OptimalBlocks | IncidProbitRegr | ~. | 50 | power80 | 1.01 | 0.318 | 0.32 |
| ordinal | Fixed:Rerandomization | OrdinalPartialProportionalOddsRegr | ~. | 50 | power80 | 1.51 | 0.258 | 0.32 |
| ordinal | Fixed:Rerandomization | OrdinalPropOddsRegr | ~. | 50 | power80 | 1.51 | 0.258 | 0.32 |
| ordinal | SeqOneByOne:Urn | OrdinalCloglogRegr | ~. | 50 | power50 | 0.743 | 0.19 | 0.32 |
| ordinal | SeqOneByOne:RandomBlockSize@0.2 | OrdinalStereotypeLogitRegr | ~. | 50 | power50 | 1.52 | 0.666 | 0.32 |
| incidence | Fixed:GreedyDOptimal@0.2 | IncidProbitRegr | ~1 | 50 | power80 | 0.865 | 0.573 | 0.32 |
| incidence | Fixed:Greedy@0.2 | IncidProbitRegr | ~1 | 50 | power80 | 0.865 | 0.573 | 0.32 |
| continuous | Fixed:MatchingGreedyPairSwitching | ContinQuantileRegr | ~1 | 52 | power50 | 0.543 | -0.11 | -0.32 |
| ordinal | SeqOneByOne:PocockSimon | OrdinalOrderedProbitRegr | ~. | 50 | power80 | 0.879 | 0.154 | 0.32 |
| incidence | SeqOneByOne:iBCRD | IncidLogRegr | ~. | 50 | power80 | 1.72 | 0.601 | 0.32 |
| survival | SeqOneByOne:Efron | SurvivalStratCoxPHRegr | ~. | 50 | power80 | -1.01 | -0.192 | -0.32 |
| count | Fixed:MatchingGreedyPairSwitching | AllSimpleWilcox | ~. | 52 | power50 | 1 | -0.164 | -0.32 |
| count | Fixed:MatchingGreedyPairSwitching | AllSimpleWilcox | ~1 | 52 | power50 | 1 | -0.164 | -0.32 |
| incidence | Fixed:iBCRD@0.2 | IncidProbitRegr | ~. | 50 | power50 | 0.721 | 0.476 | 0.32 |
| incidence | SeqOneByOne:KK21stepwise | IncidLogRegr | ~. | 50 | power50 | 1.19 | 0.309 | 0.32 |
| survival | Fixed:Bernoulli | SurvivalCoxPHRegr | ~. | 50 | power80 | -1.01 | -0.167 | -0.32 |
| ordinal | Fixed:Greedy | OrdinalPropOddsRegr | ~. | 50 | power80 | 1.51 | 0.259 | 0.32 |
| ordinal | Fixed:GreedyDOptimal | OrdinalPropOddsRegr | ~. | 50 | power80 | 1.51 | 0.259 | 0.32 |
| ordinal | Fixed:Greedy | OrdinalPartialProportionalOddsRegr | ~. | 50 | power80 | 1.51 | 0.259 | 0.32 |
| ordinal | Fixed:GreedyDOptimal | OrdinalPartialProportionalOddsRegr | ~. | 50 | power80 | 1.51 | 0.259 | 0.32 |
| ordinal | Fixed:OptimalBlocks | OrdinalPropOddsRegr | ~. | 50 | power80 | 1.51 | 0.28 | 0.32 |
| ordinal | Fixed:OptimalBlocks | OrdinalPartialProportionalOddsRegr | ~. | 50 | power80 | 1.51 | 0.28 | 0.32 |
| ordinal | SeqOneByOne:iBCRD@0.2 | OrdinalStereotypeLogitRegr | ~. | 50 | power50 | 1.52 | 0.736 | 0.32 |
| incidence | SeqOneByOne:RandomBlockSize@0.2 | IncidProbitRegr | ~. | 50 | power50 | 0.721 | 0.525 | 0.32 |
| incidence | SeqOneByOne:KK14 | IncidProbitRegr | ~. | 50 | power80 | 1.01 | 0.267 | 0.32 |
| incidence | Fixed:OptimalBlocks | IncidLogRegr | ~. | 50 | power50 | 1.19 | 0.33 | 0.32 |
| ordinal | Fixed:Optimal | OrdinalAdjCatLogitRegr | ~. | 50 | power50 | 0.517 | 0.131 | 0.32 |
| ordinal | Fixed:OptimalBlocks | OrdinalCauchitRegr | ~. | 50 | power20 | 0.601 | 0.346 | 0.32 |
| ordinal | Fixed:MatchingGreedyPairSwitching | OrdinalCloglogRegr | ~. | 52 | power50 | 0.743 | 0.163 | 0.32 |
| ordinal | SeqOneByOne:Urn | OrdinalContRatioRegr | ~. | 50 | power50 | 0.883 | 0.218 | 0.32 |
| incidence | SeqOneByOne:iBCRD | IncidLogRegr | ~. | 50 | power50 | 1.19 | 0.304 | 0.32 |
| ordinal | Fixed:Blocking | OrdinalPropOddsRegr | ~. | 50 | power80 | 1.51 | 0.238 | 0.32 |
| ordinal | Fixed:Blocking | OrdinalPartialProportionalOddsRegr | ~. | 50 | power80 | 1.51 | 0.238 | 0.32 |
| ordinal | SeqOneByOne:Bernoulli | OrdinalCauchitRegr | ~. | 50 | power20 | 0.601 | 0.315 | 0.31 |
| ordinal | Fixed:iBCRD | OrdinalOrderedProbitRegr | ~. | 50 | power80 | 0.879 | 0.141 | 0.31 |
| ordinal | SeqOneByOne:KK21 | OrdinalContRatioRegr | ~. | 50 | power80 | 1.3 | 0.228 | 0.31 |
| incidence | Fixed:Greedy | IncidProbitRegr | ~. | 50 | power50 | 0.709 | 0.195 | 0.31 |
| incidence | Fixed:GreedyDOptimal | IncidProbitRegr | ~. | 50 | power50 | 0.709 | 0.195 | 0.31 |
| ordinal | SeqOneByOne:Efron | OrdinalCauchitRegr | ~. | 50 | power20 | 0.601 | 0.321 | 0.31 |
| survival | SeqOneByOne:RandomBlockSize | SurvivalCoxPHRegr | ~. | 50 | power80 | -1.01 | -0.175 | -0.31 |
| ordinal | SeqOneByOne:KK21 | OrdinalCloglogRegr | ~. | 50 | power80 | 1.11 | 0.195 | 0.31 |
| incidence | SeqOneByOne:KK14 | IncidLogRegr | ~. | 50 | power50 | 1.19 | 0.28 | 0.31 |
| count | Fixed:GreedyDOptimal | AllSimpleWilcox | ~. | 50 | power50 | 1 | -0.17 | -0.31 |
| count | Fixed:GreedyDOptimal | AllSimpleWilcox | ~1 | 50 | power50 | 1 | -0.17 | -0.31 |
| count | Fixed:Greedy | AllSimpleWilcox | ~. | 50 | power50 | 1 | -0.17 | -0.31 |
| count | Fixed:Greedy | AllSimpleWilcox | ~1 | 50 | power50 | 1 | -0.17 | -0.31 |
| incidence | SeqOneByOne:Atkinson | IncidLogRegr | ~. | 50 | power80 | 1.72 | 0.56 | 0.31 |
| survival | SeqOneByOne:KK21stepwise | SurvivalCoxPHRegr | ~. | 50 | power80 | -1.01 | -0.163 | -0.31 |
| ordinal | Fixed:Optimal | OrdinalPartialProportionalOddsRegr | ~. | 50 | power80 | 1.51 | 0.235 | 0.31 |
| ordinal | Fixed:Optimal | OrdinalPropOddsRegr | ~. | 50 | power80 | 1.51 | 0.235 | 0.31 |
| ordinal | Fixed:OptimalBlocks | OrdinalOrderedProbitRegr | ~. | 50 | power80 | 0.879 | 0.155 | 0.31 |
| incidence | SeqOneByOne:KK21 | IncidLogRegr | ~. | 50 | power80 | 1.72 | 0.625 | 0.31 |
| incidence | SeqOneByOne:KK21 | IncidProbitRegr | ~. | 50 | power50 | 0.709 | 0.18 | 0.31 |
| ordinal | SeqOneByOne:SPBR | OrdinalAdjCatLogitRegr | ~. | 50 | power50 | 0.517 | 0.146 | 0.31 |
| ordinal | SeqOneByOne:Urn | OrdinalCauchitRegr | ~1 | 50 | power80 | 0.98 | 0.208 | 0.31 |
| survival | Fixed:Rerandomization@0.2 | SurvivalRestrictedMeanDiff | ~. | 50 | power80 | 0.664 | 0.138 | 0.31 |
| survival | Fixed:Rerandomization@0.2 | SurvivalRestrictedMeanDiff | ~1 | 50 | power80 | 0.664 | 0.138 | 0.31 |
| ordinal | Fixed:Rerandomization | OrdinalCauchitRegr | ~. | 50 | power20 | 0.601 | 0.303 | 0.31 |
| ordinal | SeqOneByOne:RandomBlockSize | OrdinalStereotypeLogitRegr | ~. | 50 | power20 | 0.895 | 0.444 | 0.31 |
| incidence | Fixed:GreedyDOptimal@0.2 | IncidProbitRegr | ~. | 50 | power50 | 0.721 | 0.506 | 0.31 |
| incidence | Fixed:Greedy@0.2 | IncidProbitRegr | ~. | 50 | power50 | 0.721 | 0.506 | 0.31 |
| ordinal | Fixed:BinaryMatch | OrdinalStereotypeLogitRegr | ~. | 50 | power20 | 0.895 | 0.414 | 0.31 |
| survival | SeqOneByOne:PocockSimon | SurvivalCoxPHRegr | ~. | 50 | power80 | -1.01 | -0.163 | -0.31 |
| incidence | SeqOneByOne:Efron | IncidProbitRegr | ~. | 50 | power50 | 0.709 | 0.177 | 0.31 |
| incidence | SeqOneByOne:PocockSimon | IncidLogRegr | ~. | 50 | power80 | 1.72 | 0.671 | 0.31 |
| ordinal | Fixed:Greedy | OrdinalOrderedProbitRegr | ~. | 50 | power80 | 0.879 | 0.141 | 0.31 |
| ordinal | Fixed:GreedyDOptimal | OrdinalOrderedProbitRegr | ~. | 50 | power80 | 0.879 | 0.141 | 0.31 |
| incidence | Fixed:Bernoulli | IncidProbitRegr | ~. | 50 | power50 | 0.709 | 0.204 | 0.31 |
| ordinal | Fixed:iBCRD | OrdinalCloglogRegr | ~. | 50 | power50 | 0.743 | 0.165 | 0.31 |
| incidence | Fixed:Blocking | IncidProbitRegr | ~. | 50 | power50 | 0.709 | 0.197 | 0.31 |
| incidence | Fixed:Rerandomization@0.2 | IncidLogRegr | ~. | 50 | power50 | 1.2 | 1.57 | 0.31 |
| ordinal | Fixed:Rerandomization | OrdinalOrderedProbitRegr | ~. | 50 | power80 | 0.879 | 0.139 | 0.31 |
| ordinal | SeqOneByOne:KK21 | OrdinalAdjCatLogitRegr | ~. | 50 | power50 | 0.517 | 0.125 | 0.31 |
| ordinal | Fixed:MatchingGreedyPairSwitching | OrdinalContRatioRegr | ~. | 52 | power50 | 0.883 | 0.184 | 0.3 |
| incidence | SeqOneByOne:Bernoulli | IncidLogRegr | ~. | 50 | power80 | 1.72 | 0.776 | 0.3 |
| survival | SeqOneByOne:iBCRD@0.2 | SurvivalRestrictedMeanDiff | ~. | 50 | power20 | 0.2 | 0.139 | 0.3 |
| survival | SeqOneByOne:iBCRD@0.2 | SurvivalRestrictedMeanDiff | ~1 | 50 | power20 | 0.2 | 0.139 | 0.3 |
| ordinal | SeqOneByOne:Bernoulli | OrdinalCloglogRegr | ~. | 50 | power50 | 0.743 | 0.179 | 0.3 |
| ordinal | SeqOneByOne:Bernoulli@0.2 | OrdinalOrderedProbitRegr | ~. | 50 | power80 | 0.872 | 0.554 | 0.3 |
| survival | Fixed:iBCRD | SurvivalCoxPHRegr | ~. | 50 | power80 | -1.01 | -0.161 | -0.3 |
| ordinal | Fixed:Rerandomization | OrdinalCauchitRegr | ~1 | 50 | power80 | 0.98 | 0.195 | 0.3 |
| incidence | Fixed:iBCRD | IncidLogRegr | ~. | 50 | power80 | 1.72 | 0.631 | 0.3 |
| survival | Fixed:Bernoulli@0.2 | SurvivalRestrictedMeanDiff | ~. | 50 | power50 | 0.407 | 0.146 | 0.3 |
| survival | Fixed:Bernoulli@0.2 | SurvivalRestrictedMeanDiff | ~1 | 50 | power50 | 0.407 | 0.146 | 0.3 |
| ordinal | SeqOneByOne:KK14 | OrdinalCauchitRegr | ~1 | 50 | power80 | 0.98 | 0.253 | 0.3 |
| ordinal | Fixed:Blocking | OrdinalOrderedProbitRegr | ~. | 50 | power80 | 0.879 | 0.13 | 0.3 |
| ordinal | SeqOneByOne:Bernoulli | OrdinalCauchitRegr | ~1 | 50 | power80 | 0.98 | 0.206 | 0.3 |
| incidence | SeqOneByOne:Bernoulli@0.2 | IncidProbitRegr | ~. | 50 | power50 | 0.721 | 0.52 | 0.3 |
| incidence | SeqOneByOne:KK21stepwise | IncidProbitRegr | ~. | 50 | power50 | 0.709 | 0.167 | 0.3 |
| count | Fixed:iBCRD@0.2 | AllSimpleWilcox | ~. | 50 | power80 | 1 | 0.29 | 0.3 |
| count | Fixed:iBCRD@0.2 | AllSimpleWilcox | ~1 | 50 | power80 | 1 | 0.29 | 0.3 |
| ordinal | Fixed:Bernoulli | OrdinalCloglogRegr | ~. | 50 | power50 | 0.743 | 0.172 | 0.3 |
| incidence | SeqOneByOne:KK21stepwise | IncidLogRegr | ~. | 50 | power80 | 1.72 | 0.534 | 0.3 |
| ordinal | SeqOneByOne:Urn | OrdinalPartialProportionalOddsRegr | ~. | 50 | power50 | 1.04 | 0.233 | 0.3 |
| ordinal | SeqOneByOne:Urn | OrdinalPropOddsRegr | ~. | 50 | power50 | 1.04 | 0.233 | 0.3 |
| ordinal | Fixed:Greedy | OrdinalCloglogRegr | ~. | 50 | power50 | 0.743 | 0.17 | 0.3 |
| ordinal | Fixed:GreedyDOptimal | OrdinalCloglogRegr | ~. | 50 | power50 | 0.743 | 0.17 | 0.3 |
| incidence | Fixed:Optimal@0.2 | IncidProbitRegr | ~. | 50 | power50 | 0.721 | 0.439 | 0.3 |
| ordinal | SeqOneByOne:SPBR | OrdinalCauchitRegr | ~1 | 50 | power80 | 0.98 | 0.189 | 0.3 |
| incidence | SeqOneByOne:RandomBlockSize | IncidProbitRegr | ~. | 50 | power50 | 0.709 | 0.159 | 0.3 |
| survival | Fixed:Optimal | SurvivalCoxPHRegr | ~. | 50 | power80 | -1.01 | -0.155 | -0.3 |
| incidence | SeqOneByOne:Urn | IncidLogRegr | ~. | 50 | power50 | 1.19 | 0.294 | 0.3 |
| incidence | Fixed:Blocking@0.2 | IncidProbitRegr | ~. | 50 | power50 | 0.721 | 0.443 | 0.3 |
| ordinal | Fixed:BinaryMatch | OrdinalCauchitRegr | ~. | 50 | power20 | 0.601 | 0.294 | 0.3 |
| survival | Fixed:GreedyDOptimal@0.2 | SurvivalRestrictedMeanDiff | ~. | 50 | power20 | 0.262 | 0.116 | 0.3 |
| survival | Fixed:GreedyDOptimal@0.2 | SurvivalRestrictedMeanDiff | ~1 | 50 | power20 | 0.262 | 0.116 | 0.3 |
| survival | Fixed:Greedy@0.2 | SurvivalRestrictedMeanDiff | ~. | 50 | power20 | 0.262 | 0.116 | 0.3 |
| survival | Fixed:Greedy@0.2 | SurvivalRestrictedMeanDiff | ~1 | 50 | power20 | 0.262 | 0.116 | 0.3 |
| survival | Fixed:Greedy | SurvivalCoxPHRegr | ~. | 50 | power80 | -1.01 | -0.147 | -0.3 |
| survival | Fixed:GreedyDOptimal | SurvivalCoxPHRegr | ~. | 50 | power80 | -1.01 | -0.147 | -0.3 |
| count | Fixed:OptimalBlocks | AllSimpleWilcox | ~. | 50 | power50 | 1 | -0.184 | -0.3 |
| count | Fixed:OptimalBlocks | AllSimpleWilcox | ~1 | 50 | power50 | 1 | -0.184 | -0.3 |
| count | Fixed:BinaryMatch | AllSimpleWilcox | ~. | 50 | power50 | 1 | -0.168 | -0.3 |
| count | Fixed:BinaryMatch | AllSimpleWilcox | ~1 | 50 | power50 | 1 | -0.168 | -0.3 |
| ordinal | SeqOneByOne:PocockSimon | OrdinalCauchitRegr | ~. | 50 | power20 | 0.601 | 0.28 | 0.3 |
| incidence | SeqOneByOne:Efron | IncidLogRegr | ~. | 50 | power80 | 1.72 | 0.649 | 0.3 |
| ordinal | Fixed:Bernoulli@0.2 | OrdinalOrderedProbitRegr | ~. | 50 | power80 | 0.872 | 0.541 | 0.3 |
| ordinal | SeqOneByOne:Urn | OrdinalCauchitRegr | ~. | 50 | power20 | 0.601 | 0.296 | 0.3 |
| incidence | SeqOneByOne:RandomBlockSize@0.2 | IncidLogRegr | ~. | 50 | power50 | 1.2 | 1.52 | 0.3 |
| ordinal | SeqOneByOne:KK21 | OrdinalPartialProportionalOddsRegr | ~. | 50 | power80 | 1.51 | 0.236 | 0.3 |
| ordinal | SeqOneByOne:KK21 | OrdinalPropOddsRegr | ~. | 50 | power80 | 1.51 | 0.236 | 0.3 |
| survival | SeqOneByOne:SPBR@0.2 | SurvivalRestrictedMeanDiff | ~. | 50 | power20 | 0.206 | 0.13 | 0.3 |
| survival | SeqOneByOne:SPBR@0.2 | SurvivalRestrictedMeanDiff | ~1 | 50 | power20 | 0.206 | 0.13 | 0.3 |
| ordinal | Fixed:iBCRD | OrdinalContRatioRegr | ~. | 50 | power50 | 0.883 | 0.188 | 0.3 |
| ordinal | SeqOneByOne:SPBR@0.2 | OrdinalStereotypeLogitRegr | ~. | 50 | power50 | 1.52 | 0.635 | 0.3 |
| ordinal | Fixed:Blocking | OrdinalCloglogRegr | ~. | 50 | power50 | 0.743 | 0.159 | 0.3 |
| ordinal | Fixed:OptimalBlocks | OrdinalCauchitRegr | ~1 | 50 | power80 | 0.98 | 0.218 | 0.3 |
| incidence | SeqOneByOne:Atkinson | IncidLogRegr | ~. | 50 | power50 | 1.19 | 0.289 | 0.29 |
| incidence | Fixed:Optimal | IncidProbitRegr | ~. | 50 | power50 | 0.709 | 0.176 | 0.29 |
| ordinal | Fixed:BinaryMatch | OrdinalPropOddsRegr | ~. | 50 | power50 | 1.04 | 0.215 | 0.29 |
| ordinal | Fixed:BinaryMatch | OrdinalPartialProportionalOddsRegr | ~. | 50 | power50 | 1.04 | 0.215 | 0.29 |
| incidence | SeqOneByOne:Bernoulli@0.2 | IncidLogRegr | ~. | 50 | power50 | 1.2 | 1.55 | 0.29 |
| incidence | Fixed:OptimalBlocks | IncidProbitRegr | ~. | 50 | power50 | 0.709 | 0.176 | 0.29 |
| ordinal | SeqOneByOne:Bernoulli | OrdinalContRatioRegr | ~. | 50 | power50 | 0.883 | 0.202 | 0.29 |
| ordinal | Fixed:Optimal | OrdinalCauchitRegr | ~. | 50 | power20 | 0.601 | 0.295 | 0.29 |
| ordinal | Fixed:Optimal | OrdinalOrderedProbitRegr | ~. | 50 | power80 | 0.879 | 0.127 | 0.29 |
| survival | SeqOneByOne:Bernoulli | SurvivalCoxPHRegr | ~. | 50 | power50 | -0.721 | -0.149 | -0.29 |
| incidence | SeqOneByOne:Urn | IncidLogRegr | ~. | 50 | power80 | 1.72 | 0.648 | 0.29 |
| survival | Fixed:Rerandomization@0.2 | SurvivalRestrictedMeanDiff | ~. | 50 | power50 | 0.469 | 0.123 | 0.29 |
| survival | Fixed:Rerandomization@0.2 | SurvivalRestrictedMeanDiff | ~1 | 50 | power50 | 0.469 | 0.123 | 0.29 |
| ordinal | SeqOneByOne:PocockSimon | OrdinalCloglogRegr | ~. | 50 | power50 | 0.743 | 0.169 | 0.29 |
| survival | SeqOneByOne:RandomBlockSize@0.2 | SurvivalRestrictedMeanDiff | ~. | 50 | power50 | 0.469 | 0.134 | 0.29 |
| survival | SeqOneByOne:RandomBlockSize@0.2 | SurvivalRestrictedMeanDiff | ~1 | 50 | power50 | 0.469 | 0.134 | 0.29 |
| ordinal | SeqOneByOne:KK14 | OrdinalCloglogRegr | ~. | 50 | power80 | 1.11 | 0.18 | 0.29 |
| survival | Fixed:GreedyDOptimal@0.2 | SurvivalRestrictedMeanDiff | ~. | 50 | power50 | 0.469 | 0.122 | 0.29 |
| survival | Fixed:GreedyDOptimal@0.2 | SurvivalRestrictedMeanDiff | ~1 | 50 | power50 | 0.469 | 0.122 | 0.29 |
| survival | Fixed:Greedy@0.2 | SurvivalRestrictedMeanDiff | ~. | 50 | power50 | 0.469 | 0.122 | 0.29 |
| survival | Fixed:Greedy@0.2 | SurvivalRestrictedMeanDiff | ~1 | 50 | power50 | 0.469 | 0.122 | 0.29 |
| ordinal | SeqOneByOne:iBCRD | OrdinalStereotypeLogitRegr | ~. | 50 | power20 | 0.895 | 0.464 | 0.29 |
| ordinal | SeqOneByOne:iBCRD | OrdinalCauchitRegr | ~1 | 50 | power80 | 0.98 | 0.18 | 0.29 |
| ordinal | Fixed:Bernoulli | OrdinalContRatioRegr | ~. | 50 | power50 | 0.883 | 0.194 | 0.29 |
| ordinal | SeqOneByOne:KK14 | OrdinalContRatioRegr | ~. | 50 | power80 | 1.3 | 0.209 | 0.29 |
| survival | Fixed:BinaryMatch | SurvivalCoxPHRegr | ~. | 50 | power80 | -1.01 | -0.151 | -0.29 |
| ordinal | Fixed:Greedy | OrdinalContRatioRegr | ~. | 50 | power50 | 0.883 | 0.189 | 0.29 |
| ordinal | Fixed:GreedyDOptimal | OrdinalContRatioRegr | ~. | 50 | power50 | 0.883 | 0.189 | 0.29 |
| ordinal | SeqOneByOne:Efron | OrdinalCauchitRegr | ~1 | 50 | power80 | 0.98 | 0.194 | 0.29 |
| survival | Fixed:OptimalBlocks | SurvivalCoxPHRegr | ~. | 50 | power80 | -1.01 | -0.152 | -0.29 |
| ordinal | Fixed:iBCRD | OrdinalCauchitRegr | ~. | 50 | power20 | 0.601 | 0.284 | 0.29 |
| ordinal | SeqOneByOne:KK21stepwise | OrdinalContRatioRegr | ~. | 50 | power80 | 1.3 | 0.214 | 0.29 |
| ordinal | SeqOneByOne:KK21stepwise | OrdinalCloglogRegr | ~. | 50 | power80 | 1.11 | 0.186 | 0.29 |
| incidence | SeqOneByOne:KK14 | IncidProbitRegr | ~. | 50 | power50 | 0.709 | 0.149 | 0.29 |
| ordinal | SeqOneByOne:PocockSimon | OrdinalContRatioRegr | ~. | 50 | power50 | 0.883 | 0.193 | 0.29 |
| survival | Fixed:Optimal@0.2 | SurvivalRestrictedMeanDiff | ~. | 50 | power80 | 0.664 | 0.136 | 0.29 |
| survival | Fixed:Optimal@0.2 | SurvivalRestrictedMeanDiff | ~1 | 50 | power80 | 0.664 | 0.136 | 0.29 |
| survival | Fixed:Bernoulli@0.2 | SurvivalRestrictedMeanDiff | ~. | 50 | power80 | 0.704 | 0.145 | 0.29 |
| survival | Fixed:Bernoulli@0.2 | SurvivalRestrictedMeanDiff | ~1 | 50 | power80 | 0.704 | 0.145 | 0.29 |
| survival | SeqOneByOne:SPBR | SurvivalCoxPHRegr | ~. | 50 | power80 | -1.01 | -0.153 | -0.29 |
| incidence | Fixed:OptimalBlocks | IncidLogRegr | ~. | 50 | power80 | 1.72 | 0.638 | 0.29 |
| ordinal | SeqOneByOne:Bernoulli@0.2 | OrdinalContRatioRegr | ~. | 50 | power80 | 1.25 | 1.37 | 0.29 |
| ordinal | Fixed:OptimalBlocks@0.2 | OrdinalOrderedProbitRegr | ~. | 50 | power80 | 0.872 | 0.39 | 0.29 |
| ordinal | SeqOneByOne:Urn | OrdinalOrderedProbitRegr | ~. | 50 | power50 | 0.614 | 0.127 | 0.29 |
| ordinal | Fixed:Optimal | OrdinalCloglogRegr | ~. | 50 | power50 | 0.743 | 0.15 | 0.29 |
| incidence | SeqOneByOne:iBCRD | IncidProbitRegr | ~. | 50 | power50 | 0.709 | 0.161 | 0.29 |
| incidence | Fixed:GreedyDOptimal@0.2 | IncidLogRegr | ~. | 50 | power50 | 1.2 | 1.44 | 0.29 |
| incidence | Fixed:Greedy@0.2 | IncidLogRegr | ~. | 50 | power50 | 1.2 | 1.44 | 0.29 |
| ordinal | SeqOneByOne:Efron | OrdinalCloglogRegr | ~. | 50 | power50 | 0.743 | 0.176 | 0.29 |
| ordinal | Fixed:Blocking | OrdinalContRatioRegr | ~. | 50 | power50 | 0.883 | 0.178 | 0.29 |
| incidence | Fixed:BinaryMatch | IncidLogRegr | ~. | 50 | power50 | 1.19 | 0.391 | 0.29 |
| survival | SeqOneByOne:KK21 | SurvivalCoxPHRegr | ~. | 50 | power80 | -1.01 | -0.143 | -0.29 |
| ordinal | SeqOneByOne:Atkinson | OrdinalCloglogRegr | ~. | 50 | power50 | 0.743 | 0.161 | 0.29 |
| survival | Fixed:Optimal@0.2 | SurvivalRestrictedMeanDiff | ~. | 50 | power50 | 0.469 | 0.115 | 0.29 |
| survival | Fixed:Optimal@0.2 | SurvivalRestrictedMeanDiff | ~1 | 50 | power50 | 0.469 | 0.115 | 0.29 |
| ordinal | SeqOneByOne:iBCRD | OrdinalAdjCatLogitRegr | ~. | 50 | power20 | 0.301 | 0.111 | 0.29 |
| count | Fixed:Optimal | AllSimpleWilcox | ~. | 50 | power50 | 1 | -0.15 | -0.29 |
| count | Fixed:Optimal | AllSimpleWilcox | ~1 | 50 | power50 | 1 | -0.15 | -0.29 |
| survival | Fixed:Blocking | SurvivalCoxPHRegr | ~. | 50 | power80 | -1.01 | -0.154 | -0.29 |
| incidence | Fixed:iBCRD@0.2 | IncidLogRegr | ~. | 50 | power50 | 1.2 | 1.28 | 0.28 |
| survival | SeqOneByOne:Atkinson | SurvivalCoxPHRegr | ~. | 50 | power80 | -1.01 | -0.144 | -0.28 |
| incidence | Fixed:Bernoulli | IncidLogRegr | ~. | 50 | power50 | 1.19 | 0.395 | 0.28 |
| incidence | Fixed:Greedy | IncidLogRegr | ~. | 50 | power50 | 1.19 | 0.384 | 0.28 |
| incidence | Fixed:GreedyDOptimal | IncidLogRegr | ~. | 50 | power50 | 1.19 | 0.384 | 0.28 |
| count | SeqOneByOne:iBCRD | AllSimpleWilcox | ~. | 50 | power50 | 1 | -0.192 | -0.28 |
| count | SeqOneByOne:iBCRD | AllSimpleWilcox | ~1 | 50 | power50 | 1 | -0.192 | -0.28 |
| ordinal | SeqOneByOne:KK21 | OrdinalOrderedProbitRegr | ~. | 50 | power80 | 0.879 | 0.128 | 0.28 |
| survival | Fixed:Bernoulli@0.2 | SurvivalKMDiff | ~. | 50 | power20 | 0.316 | 0.245 | 0.28 |
| survival | Fixed:Bernoulli@0.2 | SurvivalKMDiff | ~1 | 50 | power20 | 0.316 | 0.245 | 0.28 |
| ordinal | SeqOneByOne:Atkinson | OrdinalCauchitRegr | ~1 | 50 | power80 | 0.98 | 0.166 | 0.28 |
| incidence | Fixed:OptimalBlocks@0.2 | IncidProbitRegr | ~. | 50 | power50 | 0.721 | 0.375 | 0.28 |
| survival | Fixed:Blocking@0.2 | SurvivalRestrictedMeanDiff | ~. | 50 | power20 | 0.262 | 0.127 | 0.28 |
| survival | Fixed:Blocking@0.2 | SurvivalRestrictedMeanDiff | ~1 | 50 | power20 | 0.262 | 0.127 | 0.28 |
| ordinal | SeqOneByOne:Efron | OrdinalContRatioRegr | ~. | 50 | power50 | 0.883 | 0.199 | 0.28 |
| ordinal | Fixed:Optimal | OrdinalCauchitRegr | ~1 | 50 | power80 | 0.98 | 0.172 | 0.28 |
| ordinal | Fixed:Bernoulli | OrdinalOrderedProbitRegr | ~. | 50 | power80 | 0.879 | 0.17 | 0.28 |
| ordinal | Fixed:iBCRD@0.2 | OrdinalOrderedProbitRegr | ~. | 50 | power80 | 0.872 | 0.422 | 0.28 |
| incidence | Fixed:Bernoulli@0.2 | IncidProbitRegr | ~. | 50 | power50 | 0.721 | 0.417 | 0.28 |
| count | Fixed:Rerandomization | AllSimpleWilcox | ~. | 50 | power50 | 1 | -0.158 | -0.28 |
| count | Fixed:Rerandomization | AllSimpleWilcox | ~1 | 50 | power50 | 1 | -0.158 | -0.28 |
| ordinal | SeqOneByOne:RandomBlockSize@0.2 | OrdinalOrderedProbitRegr | ~. | 50 | power80 | 0.872 | 0.419 | 0.28 |
| ordinal | Fixed:MatchingGreedyPairSwitching | OrdinalPartialProportionalOddsRegr | ~. | 52 | power50 | 1.04 | 0.195 | 0.28 |
| ordinal | Fixed:MatchingGreedyPairSwitching | OrdinalPropOddsRegr | ~. | 52 | power50 | 1.04 | 0.195 | 0.28 |
| ordinal | SeqOneByOne:Atkinson | OrdinalContRatioRegr | ~. | 50 | power50 | 0.883 | 0.183 | 0.28 |
| incidence | SeqOneByOne:Bernoulli | IncidProbitRegr | ~. | 50 | power50 | 0.709 | 0.234 | 0.28 |
| ordinal | Fixed:BinaryMatch | OrdinalOrderedProbitRegr | ~. | 50 | power50 | 0.614 | 0.116 | 0.28 |
| survival | SeqOneByOne:RandomBlockSize@0.2 | SurvivalRestrictedMeanDiff | ~. | 50 | power80 | 0.664 | 0.138 | 0.28 |
| survival | SeqOneByOne:RandomBlockSize@0.2 | SurvivalRestrictedMeanDiff | ~1 | 50 | power80 | 0.664 | 0.138 | 0.28 |
| survival | SeqOneByOne:RandomBlockSize | SurvivalStratCoxPHRegr | ~. | 50 | power80 | -1.01 | -0.17 | -0.28 |
| incidence | Fixed:Blocking | IncidLogRegr | ~. | 50 | power50 | 1.19 | 0.38 | 0.28 |
| ordinal | Fixed:Bernoulli@0.2 | OrdinalContRatioRegr | ~. | 50 | power80 | 1.25 | 1.35 | 0.28 |
| ordinal | SeqOneByOne:Bernoulli@0.2 | OrdinalPartialProportionalOddsRegr | ~. | 50 | power80 | 1.48 | 1.93 | 0.28 |
| ordinal | SeqOneByOne:KK21stepwise | OrdinalPropOddsRegr | ~. | 50 | power80 | 1.51 | 0.228 | 0.28 |
| ordinal | SeqOneByOne:KK21stepwise | OrdinalPartialProportionalOddsRegr | ~. | 50 | power80 | 1.51 | 0.228 | 0.28 |
| ordinal | SeqOneByOne:Bernoulli@0.2 | OrdinalPropOddsRegr | ~. | 50 | power80 | 1.48 | 1.93 | 0.28 |
| incidence | SeqOneByOne:KK21 | IncidLogRegr | ~. | 50 | power50 | 1.19 | 0.353 | 0.28 |
| incidence | Fixed:Blocking | IncidLogRegr | ~. | 50 | power80 | 1.72 | 0.823 | 0.28 |
| incidence | SeqOneByOne:iBCRD@0.2 | IncidProbitRegr | ~. | 50 | power50 | 0.721 | 0.438 | 0.28 |
| ordinal | Fixed:Optimal@0.2 | OrdinalOrderedProbitRegr | ~. | 50 | power80 | 0.872 | 0.386 | 0.28 |
| ordinal | Fixed:Bernoulli | OrdinalCauchitRegr | ~1 | 50 | power80 | 0.98 | 0.212 | 0.28 |
| incidence | SeqOneByOne:Urn | IncidProbitRegr | ~. | 50 | power50 | 0.709 | 0.156 | 0.28 |
| ordinal | SeqOneByOne:RandomBlockSize | OrdinalAdjCatLogitRegr | ~. | 50 | power20 | 0.301 | 0.107 | 0.27 |
| survival | SeqOneByOne:SPBR@0.2 | SurvivalCoxPHRegr | ~. | 50 | power80 | -1.01 | -0.188 | -0.27 |
| survival | SeqOneByOne:iBCRD | SurvivalCoxPHRegr | ~. | 50 | power80 | -1.01 | -0.147 | -0.27 |
| continuous | Fixed:OptimalBlocks@0.2 | ContinQuantileRegr | ~1 | 50 | power80 | 0.779 | -0.128 | -0.27 |
| survival | SeqOneByOne:KK14 | SurvivalStratCoxPHRegr | ~. | 50 | power80 | -1.01 | -0.151 | -0.27 |
| ordinal | SeqOneByOne:PocockSimon | OrdinalPartialProportionalOddsRegr | ~. | 50 | power50 | 1.04 | 0.205 | 0.27 |
| ordinal | SeqOneByOne:PocockSimon | OrdinalPropOddsRegr | ~. | 50 | power50 | 1.04 | 0.205 | 0.27 |
| survival | Fixed:Bernoulli@0.2 | SurvivalCoxPHRegr | ~. | 50 | power80 | -1.01 | -0.188 | -0.27 |
| incidence | SeqOneByOne:SPBR@0.2 | IncidProbitRegr | ~. | 50 | power50 | 0.721 | 0.362 | 0.27 |
| ordinal | Fixed:iBCRD | OrdinalPropOddsRegr | ~. | 50 | power50 | 1.04 | 0.198 | 0.27 |
| ordinal | Fixed:iBCRD | OrdinalPartialProportionalOddsRegr | ~. | 50 | power50 | 1.04 | 0.198 | 0.27 |
| count | SeqOneByOne:SPBR | AllSimpleWilcox | ~. | 50 | power50 | 1 | -0.177 | -0.27 |
| count | SeqOneByOne:SPBR | AllSimpleWilcox | ~1 | 50 | power50 | 1 | -0.177 | -0.27 |
| ordinal | Fixed:OptimalBlocks | OrdinalCloglogRegr | ~. | 50 | power50 | 0.743 | 0.162 | 0.27 |
| ordinal | SeqOneByOne:Bernoulli@0.2 | OrdinalAdjCatLogitRegr | ~. | 50 | power80 | 0.754 | 1.83 | 0.27 |
| ordinal | Fixed:OptimalBlocks@0.2 | OrdinalStereotypeLogitRegr | ~. | 50 | power20 | 0.895 | 0.523 | 0.27 |
| count | SeqOneByOne:Urn | AllSimpleWilcox | ~. | 50 | power50 | 1 | -0.181 | -0.27 |
| count | SeqOneByOne:Urn | AllSimpleWilcox | ~1 | 50 | power50 | 1 | -0.181 | -0.27 |
| ordinal | Fixed:BinaryMatch | OrdinalCauchitRegr | ~1 | 50 | power80 | 0.98 | 0.175 | 0.27 |
| ordinal | SeqOneByOne:PocockSimon | OrdinalStereotypeLogitRegr | ~. | 50 | power20 | 0.895 | 0.423 | 0.27 |
| survival | Fixed:GreedyDOptimal@0.2 | SurvivalCoxPHRegr | ~. | 50 | power80 | -1.01 | -0.188 | -0.27 |
| survival | Fixed:Greedy@0.2 | SurvivalCoxPHRegr | ~. | 50 | power80 | -1.01 | -0.188 | -0.27 |
| ordinal | Fixed:Rerandomization | OrdinalContRatioRegr | ~. | 50 | power50 | 0.883 | 0.172 | 0.27 |
| survival | Fixed:Blocking@0.2 | SurvivalCoxPHRegr | ~. | 50 | power80 | -1.01 | -0.188 | -0.27 |
| ordinal | Fixed:Rerandomization | OrdinalCloglogRegr | ~. | 50 | power50 | 0.743 | 0.148 | 0.27 |
| ordinal | Fixed:Bernoulli | OrdinalPropOddsRegr | ~. | 50 | power50 | 1.04 | 0.206 | 0.27 |
| ordinal | Fixed:Bernoulli | OrdinalPartialProportionalOddsRegr | ~. | 50 | power50 | 1.04 | 0.206 | 0.27 |
| ordinal | Fixed:Optimal | OrdinalContRatioRegr | ~. | 50 | power50 | 0.883 | 0.163 | 0.27 |
| ordinal | SeqOneByOne:Bernoulli@0.2 | OrdinalCloglogRegr | ~. | 50 | power80 | 1.06 | 1.84 | 0.27 |
| ordinal | Fixed:Bernoulli@0.2 | OrdinalAdjCatLogitRegr | ~. | 50 | power80 | 0.754 | 1.8 | 0.27 |
| ordinal | SeqOneByOne:Bernoulli | OrdinalPropOddsRegr | ~. | 50 | power50 | 1.04 | 0.211 | 0.27 |
| ordinal | SeqOneByOne:Bernoulli | OrdinalPartialProportionalOddsRegr | ~. | 50 | power50 | 1.04 | 0.211 | 0.27 |
| incidence | Fixed:Optimal@0.2 | IncidLogRegr | ~. | 50 | power50 | 1.2 | 1.2 | 0.27 |
| incidence | Fixed:Blocking@0.2 | IncidLogRegr | ~. | 50 | power50 | 1.2 | 1.23 | 0.27 |
| ordinal | Fixed:OptimalBlocks@0.2 | OrdinalAdjCatLogitRegr | ~1 | 50 | power50 | 0.414 | 0.12 | 0.27 |
| incidence | SeqOneByOne:Atkinson | IncidProbitRegr | ~. | 50 | power50 | 0.709 | 0.152 | 0.27 |
| ordinal | Fixed:OptimalBlocks | OrdinalContRatioRegr | ~. | 50 | power50 | 0.883 | 0.189 | 0.27 |
| ordinal | Fixed:Greedy | OrdinalPartialProportionalOddsRegr | ~. | 50 | power50 | 1.04 | 0.196 | 0.27 |
| ordinal | Fixed:GreedyDOptimal | OrdinalPartialProportionalOddsRegr | ~. | 50 | power50 | 1.04 | 0.196 | 0.27 |
| ordinal | Fixed:Greedy | OrdinalPropOddsRegr | ~. | 50 | power50 | 1.04 | 0.196 | 0.27 |
| ordinal | Fixed:GreedyDOptimal | OrdinalPropOddsRegr | ~. | 50 | power50 | 1.04 | 0.196 | 0.27 |
| ordinal | SeqOneByOne:KK14 | OrdinalAdjCatLogitRegr | ~. | 50 | power50 | 0.517 | 0.111 | 0.27 |
| ordinal | Fixed:Bernoulli@0.2 | OrdinalPropOddsRegr | ~. | 50 | power80 | 1.48 | 1.85 | 0.27 |
| ordinal | Fixed:iBCRD | OrdinalCauchitRegr | ~1 | 50 | power80 | 0.98 | 0.177 | 0.27 |
| ordinal | Fixed:Bernoulli@0.2 | OrdinalPartialProportionalOddsRegr | ~. | 50 | power80 | 1.48 | 1.86 | 0.27 |
| incidence | Fixed:Blocking | IncidLogRegr | ~. | 50 | power20 | 0.667 | 0.226 | 0.27 |
| ordinal | SeqOneByOne:iBCRD@0.2 | OrdinalOrderedProbitRegr | ~. | 50 | power80 | 0.872 | 0.423 | 0.27 |
| ordinal | SeqOneByOne:PocockSimon | OrdinalCauchitRegr | ~1 | 50 | power80 | 0.98 | 0.182 | 0.27 |
| ordinal | SeqOneByOne:KK21stepwise | OrdinalOrderedProbitRegr | ~. | 50 | power80 | 0.879 | 0.124 | 0.27 |
| survival | Fixed:GreedyDOptimal@0.2 | SurvivalRestrictedMeanDiff | ~. | 50 | power80 | 0.664 | 0.124 | 0.27 |
| survival | Fixed:GreedyDOptimal@0.2 | SurvivalRestrictedMeanDiff | ~1 | 50 | power80 | 0.664 | 0.124 | 0.27 |
| survival | Fixed:Greedy@0.2 | SurvivalRestrictedMeanDiff | ~. | 50 | power80 | 0.664 | 0.124 | 0.27 |
| survival | Fixed:Greedy@0.2 | SurvivalRestrictedMeanDiff | ~1 | 50 | power80 | 0.664 | 0.124 | 0.27 |
| ordinal | SeqOneByOne:Bernoulli | OrdinalStereotypeLogitRegr | ~. | 50 | power20 | 0.895 | 0.415 | 0.27 |
| ordinal | Fixed:Bernoulli | OrdinalContRatioRegr | ~. | 50 | power80 | 1.3 | 0.31 | 0.27 |
| ordinal | SeqOneByOne:RandomBlockSize@0.2 | OrdinalCauchitRegr | ~. | 50 | power20 | 0.592 | 0.346 | 0.27 |
| incidence | SeqOneByOne:iBCRD@0.2 | IncidLogRegr | ~. | 50 | power50 | 1.2 | 1.29 | 0.27 |
| ordinal | SeqOneByOne:Efron | OrdinalPropOddsRegr | ~. | 50 | power50 | 1.04 | 0.212 | 0.27 |
| ordinal | SeqOneByOne:Efron | OrdinalPartialProportionalOddsRegr | ~. | 50 | power50 | 1.04 | 0.212 | 0.27 |
| ordinal | SeqOneByOne:KK14 | OrdinalPartialProportionalOddsRegr | ~. | 50 | power80 | 1.51 | 0.215 | 0.27 |
| ordinal | SeqOneByOne:KK14 | OrdinalPropOddsRegr | ~. | 50 | power80 | 1.51 | 0.215 | 0.27 |
| ordinal | Fixed:MatchingGreedyPairSwitching | OrdinalOrderedProbitRegr | ~. | 52 | power50 | 0.614 | 0.107 | 0.27 |
| survival | SeqOneByOne:Urn | SurvivalStratCoxPHRegr | ~. | 50 | power80 | -1.01 | -0.163 | -0.27 |
| ordinal | SeqOneByOne:Urn | OrdinalStereotypeLogitRegr | ~. | 50 | power20 | 0.895 | 0.422 | 0.27 |
| count | Fixed:Blocking@0.2 | CountZeroInflatedNegBin | ~1 | 50 | power80 | 0.596 | -0.159 | -0.27 |
| survival | Fixed:OptimalBlocks@0.2 | SurvivalRestrictedMeanDiff | ~. | 50 | power20 | 0.248 | 0.109 | 0.27 |
| survival | Fixed:OptimalBlocks@0.2 | SurvivalRestrictedMeanDiff | ~1 | 50 | power20 | 0.248 | 0.109 | 0.27 |
| incidence | Fixed:Bernoulli@0.2 | IncidLogRegr | ~. | 50 | power50 | 1.2 | 1.19 | 0.27 |
| ordinal | Fixed:GreedyDOptimal@0.2 | OrdinalOrderedProbitRegr | ~. | 50 | power80 | 0.872 | 0.241 | 0.27 |
| ordinal | Fixed:Greedy@0.2 | OrdinalOrderedProbitRegr | ~. | 50 | power80 | 0.872 | 0.241 | 0.27 |
| survival | SeqOneByOne:iBCRD@0.2 | SurvivalCoxPHRegr | ~. | 50 | power80 | -1.01 | -0.185 | -0.27 |
| ordinal | Fixed:Bernoulli | OrdinalCauchitRegr | ~. | 50 | power20 | 0.601 | 0.255 | 0.27 |
| ordinal | SeqOneByOne:Urn | OrdinalAdjCatLogitRegr | ~. | 50 | power20 | 0.301 | 0.108 | 0.26 |
| survival | SeqOneByOne:Bernoulli@0.2 | SurvivalRestrictedMeanDiff | ~. | 50 | power50 | 0.345 | 0.119 | 0.26 |
| survival | SeqOneByOne:Bernoulli@0.2 | SurvivalRestrictedMeanDiff | ~1 | 50 | power50 | 0.345 | 0.119 | 0.26 |
| ordinal | SeqOneByOne:SPBR@0.2 | OrdinalCauchitRegr | ~. | 50 | power20 | 0.592 | 0.367 | 0.26 |
| ordinal | SeqOneByOne:SPBR | OrdinalCloglogRegr | ~. | 50 | power50 | 0.743 | 0.156 | 0.26 |
| ordinal | Fixed:Bernoulli@0.2 | OrdinalCloglogRegr | ~. | 50 | power80 | 1.06 | 1.77 | 0.26 |
| ordinal | Fixed:OptimalBlocks@0.2 | OrdinalCauchitRegr | ~. | 50 | power20 | 0.592 | 0.37 | 0.26 |
| incidence | SeqOneByOne:RandomBlockSize@0.2 | IncidLogRegr | ~1 | 50 | power50 | 1 | 1.27 | 0.26 |
| incidence | Fixed:Rerandomization@0.2 | IncidLogRegr | ~1 | 50 | power50 | 1 | 1.26 | 0.26 |
| incidence | SeqOneByOne:KK14 | IncidLogRegr | ~. | 50 | power80 | 1.72 | 0.569 | 0.26 |
| ordinal | Fixed:GreedyDOptimal@0.2 | OrdinalOrderedProbitRegr | ~. | 50 | power50 | 0.604 | 0.162 | 0.26 |
| ordinal | Fixed:Greedy@0.2 | OrdinalOrderedProbitRegr | ~. | 50 | power50 | 0.604 | 0.162 | 0.26 |
| incidence | Fixed:Greedy | IncidLogRegr | ~. | 50 | power20 | 0.667 | 0.217 | 0.26 |
| incidence | Fixed:GreedyDOptimal | IncidLogRegr | ~. | 50 | power20 | 0.667 | 0.217 | 0.26 |
| ordinal | Fixed:MatchingGreedyPairSwitching | OrdinalStereotypeLogitRegr | ~. | 52 | power20 | 0.895 | 0.355 | 0.26 |
| ordinal | Fixed:Optimal@0.2 | OrdinalStereotypeLogitRegr | ~. | 50 | power20 | 0.895 | 0.525 | 0.26 |
| ordinal | Fixed:Rerandomization | OrdinalStereotypeLogitRegr | ~. | 50 | power20 | 0.895 | 0.414 | 0.26 |
| incidence | Fixed:Optimal | IncidLogRegr | ~. | 50 | power50 | 1.19 | 0.346 | 0.26 |
| survival | SeqOneByOne:SPBR@0.2 | SurvivalRestrictedMeanDiff | ~. | 50 | power50 | 0.443 | 0.126 | 0.26 |
| survival | SeqOneByOne:SPBR@0.2 | SurvivalRestrictedMeanDiff | ~1 | 50 | power50 | 0.443 | 0.126 | 0.26 |
| ordinal | SeqOneByOne:Atkinson | OrdinalPropOddsRegr | ~. | 50 | power50 | 1.04 | 0.191 | 0.26 |
| ordinal | SeqOneByOne:Atkinson | OrdinalPartialProportionalOddsRegr | ~. | 50 | power50 | 1.04 | 0.191 | 0.26 |
| survival | SeqOneByOne:Efron | SurvivalCoxPHRegr | ~. | 50 | power50 | -0.721 | -0.134 | -0.26 |
| ordinal | SeqOneByOne:iBCRD@0.2 | OrdinalCauchitRegr | ~. | 50 | power20 | 0.592 | 0.341 | 0.26 |
| count | Fixed:Blocking@0.2 | CountZeroInflatedNegBin | ~1 | 50 | power50 | 0.423 | -0.154 | -0.26 |
| ordinal | SeqOneByOne:SPBR | OrdinalContRatioRegr | ~. | 50 | power50 | 0.883 | 0.175 | 0.26 |
| ordinal | SeqOneByOne:Bernoulli@0.2 | OrdinalOrderedProbitRegr | ~1 | 50 | power80 | 0.752 | 0.418 | 0.26 |
| ordinal | Fixed:Blocking | OrdinalPropOddsRegr | ~. | 50 | power50 | 1.04 | 0.181 | 0.26 |
| ordinal | Fixed:Blocking | OrdinalPartialProportionalOddsRegr | ~. | 50 | power50 | 1.04 | 0.181 | 0.26 |
| incidence | SeqOneByOne:RandomBlockSize@0.2 | IncidProbitRegr | ~1 | 50 | power50 | 0.616 | 0.37 | 0.26 |
| survival | SeqOneByOne:Bernoulli | SurvivalStratCoxPHRegr | ~. | 50 | power50 | -0.721 | -0.139 | -0.26 |
| ordinal | Fixed:OptimalBlocks@0.2 | OrdinalAdjCatLogitRegr | ~. | 50 | power20 | 0.298 | 0.123 | 0.26 |
| ordinal | SeqOneByOne:KK14 | OrdinalOrderedProbitRegr | ~. | 50 | power80 | 0.879 | 0.118 | 0.26 |
| incidence | Fixed:Optimal | IncidLogRegr | ~. | 50 | power80 | 1.72 | 0.679 | 0.26 |
| incidence | SeqOneByOne:SPBR | IncidProbitRegr | ~. | 50 | power50 | 0.709 | 0.157 | 0.26 |
| survival | Fixed:Greedy | SurvivalStratCoxPHRegr | ~. | 50 | power80 | -1.01 | -0.139 | -0.26 |
| survival | Fixed:GreedyDOptimal | SurvivalStratCoxPHRegr | ~. | 50 | power80 | -1.01 | -0.139 | -0.26 |
| ordinal | SeqOneByOne:SPBR@0.2 | OrdinalOrderedProbitRegr | ~. | 50 | power80 | 0.872 | 0.362 | 0.26 |
| ordinal | SeqOneByOne:RandomBlockSize | OrdinalCauchitRegr | ~. | 50 | power20 | 0.601 | 0.242 | 0.26 |
| incidence | Fixed:Rerandomization@0.2 | IncidProbitRegr | ~1 | 50 | power50 | 0.616 | 0.364 | 0.26 |
| ordinal | SeqOneByOne:Bernoulli@0.2 | OrdinalContRatioRegr | ~1 | 50 | power80 | 1.06 | 1.17 | 0.26 |
| survival | SeqOneByOne:KK21stepwise | SurvivalStratCoxPHRegr | ~. | 50 | power80 | -1.01 | -0.149 | -0.26 |
| ordinal | SeqOneByOne:iBCRD | OrdinalCauchitRegr | ~. | 50 | power20 | 0.601 | 0.278 | 0.26 |
| ordinal | SeqOneByOne:Bernoulli@0.2 | OrdinalAdjCatLogitRegr | ~1 | 50 | power80 | 0.613 | 1.63 | 0.26 |
| count | Fixed:GreedyDOptimal@0.2 | AllSimpleWilcox | ~. | 50 | power50 | 1 | -0.169 | -0.26 |
| count | Fixed:GreedyDOptimal@0.2 | AllSimpleWilcox | ~1 | 50 | power50 | 1 | -0.169 | -0.26 |
| count | Fixed:Greedy@0.2 | AllSimpleWilcox | ~. | 50 | power50 | 1 | -0.169 | -0.26 |
| count | Fixed:Greedy@0.2 | AllSimpleWilcox | ~1 | 50 | power50 | 1 | -0.169 | -0.26 |
| incidence | SeqOneByOne:Bernoulli@0.2 | IncidLogRegr | ~1 | 50 | power50 | 1 | 1.3 | 0.26 |
| ordinal | SeqOneByOne:RandomBlockSize | OrdinalCauchitRegr | ~1 | 50 | power80 | 0.98 | 0.174 | 0.25 |
| ordinal | SeqOneByOne:Efron | OrdinalStereotypeLogitRegr | ~. | 50 | power20 | 0.895 | 0.397 | 0.25 |
| ordinal | Fixed:OptimalBlocks | OrdinalPropOddsRegr | ~. | 50 | power50 | 1.04 | 0.2 | 0.25 |
| ordinal | Fixed:OptimalBlocks | OrdinalPartialProportionalOddsRegr | ~. | 50 | power50 | 1.04 | 0.2 | 0.25 |
| continuous | Fixed:MatchingGreedyPairSwitching | ContinQuantileRegr | ~1 | 52 | power20 | 0.317 | -0.0803 | -0.25 |
| incidence | Fixed:BinaryMatch | IncidLogRegr | ~. | 50 | power20 | 0.667 | 0.207 | 0.25 |
| ordinal | Fixed:Rerandomization@0.2 | OrdinalOrderedProbitRegr | ~. | 50 | power80 | 0.872 | 0.259 | 0.25 |
| survival | Fixed:GreedyDOptimal@0.2 | SurvivalKMDiff | ~. | 50 | power50 | 0.64 | 0.267 | 0.25 |
| survival | Fixed:GreedyDOptimal@0.2 | SurvivalKMDiff | ~1 | 50 | power50 | 0.64 | 0.267 | 0.25 |
| survival | Fixed:Greedy@0.2 | SurvivalKMDiff | ~. | 50 | power50 | 0.64 | 0.267 | 0.25 |
| survival | Fixed:Greedy@0.2 | SurvivalKMDiff | ~1 | 50 | power50 | 0.64 | 0.267 | 0.25 |
| incidence | Fixed:Blocking | IncidProbitRegr | ~. | 50 | power20 | 0.401 | 0.125 | 0.25 |
| continuous | Fixed:Rerandomization@0.2 | ContinQuantileRegr | ~1 | 50 | power80 | 0.779 | -0.117 | -0.25 |
| ordinal | SeqOneByOne:PocockSimon | OrdinalOrderedProbitRegr | ~. | 50 | power50 | 0.614 | 0.109 | 0.25 |
| ordinal | Fixed:Bernoulli@0.2 | OrdinalAdjCatLogitRegr | ~1 | 50 | power80 | 0.613 | 1.63 | 0.25 |
| ordinal | Fixed:Rerandomization | OrdinalPartialProportionalOddsRegr | ~. | 50 | power50 | 1.04 | 0.179 | 0.25 |
| ordinal | Fixed:Rerandomization | OrdinalPropOddsRegr | ~. | 50 | power50 | 1.04 | 0.179 | 0.25 |
| ordinal | SeqOneByOne:RandomBlockSize@0.2 | OrdinalContRatioRegr | ~. | 50 | power80 | 1.25 | 0.967 | 0.25 |
| survival | SeqOneByOne:iBCRD@0.2 | SurvivalKMDiff | ~. | 50 | power20 | 0.316 | 0.248 | 0.25 |
| survival | SeqOneByOne:iBCRD@0.2 | SurvivalKMDiff | ~1 | 50 | power20 | 0.316 | 0.248 | 0.25 |
| ordinal | SeqOneByOne:Bernoulli@0.2 | OrdinalCloglogRegr | ~1 | 50 | power80 | 0.956 | 1.66 | 0.25 |
| ordinal | Fixed:iBCRD@0.2 | OrdinalContRatioRegr | ~. | 50 | power80 | 1.25 | 0.997 | 0.25 |
| ordinal | SeqOneByOne:Bernoulli@0.2 | OrdinalPartialProportionalOddsRegr | ~1 | 50 | power80 | 1.25 | 1.65 | 0.25 |
| ordinal | SeqOneByOne:Bernoulli@0.2 | OrdinalPropOddsRegr | ~1 | 50 | power80 | 1.25 | 1.65 | 0.25 |
| survival | Fixed:Bernoulli | SurvivalStratCoxPHRegr | ~. | 50 | power80 | -1.01 | -0.148 | -0.25 |
| survival | SeqOneByOne:SPBR | SurvivalStratCoxPHRegr | ~. | 50 | power80 | -1.01 | -0.14 | -0.25 |
| ordinal | Fixed:Blocking@0.2 | OrdinalOrderedProbitRegr | ~. | 50 | power80 | 0.872 | 0.277 | 0.25 |
| ordinal | SeqOneByOne:Atkinson | OrdinalOrderedProbitRegr | ~. | 50 | power50 | 0.614 | 0.105 | 0.25 |
| incidence | Fixed:Bernoulli | IncidLogRegr | ~. | 50 | power20 | 0.667 | 0.23 | 0.25 |
| ordinal | SeqOneByOne:Atkinson | OrdinalStereotypeLogitRegr | ~. | 50 | power20 | 0.895 | 0.358 | 0.25 |
| ordinal | Fixed:Bernoulli@0.2 | OrdinalOrderedProbitRegr | ~1 | 50 | power80 | 0.752 | 0.403 | 0.25 |
| count | Fixed:Optimal@0.2 | AllSimpleWilcox | ~. | 50 | power50 | 1 | -0.168 | -0.25 |
| count | Fixed:Optimal@0.2 | AllSimpleWilcox | ~1 | 50 | power50 | 1 | -0.168 | -0.25 |
| ordinal | Fixed:Greedy | OrdinalOrderedProbitRegr | ~. | 50 | power50 | 0.614 | 0.103 | 0.25 |
| ordinal | Fixed:GreedyDOptimal | OrdinalOrderedProbitRegr | ~. | 50 | power50 | 0.614 | 0.103 | 0.25 |
| incidence | Fixed:OptimalBlocks@0.2 | IncidLogRegr | ~. | 50 | power50 | 1.2 | 0.975 | 0.25 |
| ordinal | Fixed:Bernoulli@0.2 | OrdinalContRatioRegr | ~1 | 50 | power80 | 1.06 | 1.12 | 0.25 |
| ordinal | SeqOneByOne:iBCRD@0.2 | OrdinalContRatioRegr | ~. | 50 | power80 | 1.25 | 0.992 | 0.25 |
| survival | Fixed:Bernoulli@0.2 | SurvivalKMDiff | ~. | 50 | power80 | 1.01 | 0.336 | 0.25 |
| survival | Fixed:Bernoulli@0.2 | SurvivalKMDiff | ~1 | 50 | power80 | 1.01 | 0.336 | 0.25 |
| count | SeqOneByOne:KK21stepwise | AllSimpleWilcox | ~. | 50 | power50 | 1 | -0.152 | -0.25 |
| count | SeqOneByOne:KK21stepwise | AllSimpleWilcox | ~1 | 50 | power50 | 1 | -0.152 | -0.25 |
| ordinal | SeqOneByOne:KK21stepwise | OrdinalAdjCatLogitRegr | ~. | 50 | power50 | 0.517 | 0.105 | 0.25 |
| incidence | Fixed:iBCRD | IncidLogRegr | ~. | 50 | power20 | 0.667 | 0.213 | 0.25 |
| incidence | SeqOneByOne:SPBR@0.2 | IncidLogRegr | ~. | 50 | power50 | 1.2 | 0.974 | 0.25 |
| ordinal | SeqOneByOne:Bernoulli | OrdinalOrderedProbitRegr | ~. | 50 | power50 | 0.614 | 0.111 | 0.25 |
| count | SeqOneByOne:RandomBlockSize | AllSimpleWilcox | ~. | 50 | power50 | 1 | -0.162 | -0.25 |
| count | SeqOneByOne:RandomBlockSize | AllSimpleWilcox | ~1 | 50 | power50 | 1 | -0.162 | -0.25 |
| ordinal | Fixed:iBCRD@0.2 | OrdinalStereotypeLogitRegr | ~. | 50 | power20 | 0.895 | 0.485 | 0.25 |
| survival | SeqOneByOne:SPBR@0.2 | SurvivalKMDiff | ~. | 50 | power20 | 0.316 | 0.224 | 0.25 |
| survival | SeqOneByOne:SPBR@0.2 | SurvivalKMDiff | ~1 | 50 | power20 | 0.316 | 0.224 | 0.25 |
| count | SeqOneByOne:Bernoulli | AllSimpleWilcox | ~. | 50 | power50 | 1 | -0.169 | -0.25 |
| count | SeqOneByOne:Bernoulli | AllSimpleWilcox | ~1 | 50 | power50 | 1 | -0.169 | -0.25 |
| ordinal | Fixed:Bernoulli | OrdinalOrderedProbitRegr | ~. | 50 | power50 | 0.614 | 0.106 | 0.25 |
| ordinal | Fixed:BinaryMatch | OrdinalAdjCatLogitRegr | ~. | 50 | power20 | 0.301 | 0.0941 | 0.25 |
| ordinal | Fixed:iBCRD | OrdinalOrderedProbitRegr | ~. | 50 | power50 | 0.614 | 0.102 | 0.25 |
| survival | SeqOneByOne:iBCRD@0.2 | SurvivalRestrictedMeanDiff | ~. | 50 | power50 | 0.345 | 0.117 | 0.25 |
| survival | SeqOneByOne:iBCRD@0.2 | SurvivalRestrictedMeanDiff | ~1 | 50 | power50 | 0.345 | 0.117 | 0.25 |
| ordinal | Fixed:Bernoulli@0.2 | OrdinalPartialProportionalOddsRegr | ~1 | 50 | power80 | 1.25 | 1.62 | 0.25 |
| ordinal | Fixed:Bernoulli@0.2 | OrdinalPropOddsRegr | ~1 | 50 | power80 | 1.25 | 1.62 | 0.25 |
| ordinal | Fixed:Bernoulli@0.2 | OrdinalCloglogRegr | ~1 | 50 | power80 | 0.956 | 1.61 | 0.25 |
| survival | SeqOneByOne:PocockSimon | SurvivalStratCoxPHRegr | ~. | 50 | power80 | -1.01 | -0.147 | -0.24 |
| count | SeqOneByOne:Atkinson | AllSimpleWilcox | ~. | 50 | power50 | 1 | -0.137 | -0.24 |
| count | SeqOneByOne:Atkinson | AllSimpleWilcox | ~1 | 50 | power50 | 1 | -0.137 | -0.24 |
| ordinal | Fixed:OptimalBlocks@0.2 | OrdinalContRatioRegr | ~. | 50 | power80 | 1.25 | 0.884 | 0.24 |
| ordinal | SeqOneByOne:Efron | OrdinalOrderedProbitRegr | ~. | 50 | power50 | 0.614 | 0.111 | 0.24 |
| incidence | Fixed:MatchingGreedyPairSwitching | IncidLogRegr | ~. | 52 | power20 | 0.667 | 0.212 | 0.24 |
| incidence | Fixed:GreedyDOptimal@0.2 | IncidLogRegr | ~1 | 50 | power50 | 1 | 1.14 | 0.24 |
| incidence | Fixed:Greedy@0.2 | IncidLogRegr | ~1 | 50 | power50 | 1 | 1.14 | 0.24 |
| survival | Fixed:Rerandomization@0.2 | SurvivalCoxPHRegr | ~. | 50 | power80 | -1.01 | -0.153 | -0.24 |
| ordinal | Fixed:GreedyDOptimal@0.2 | OrdinalCauchitRegr | ~. | 50 | power20 | 0.592 | 0.292 | 0.24 |
| ordinal | Fixed:Greedy@0.2 | OrdinalCauchitRegr | ~. | 50 | power20 | 0.592 | 0.292 | 0.24 |
| survival | SeqOneByOne:Bernoulli@0.2 | SurvivalCoxPHRegr | ~. | 50 | power80 | -1.01 | -0.165 | -0.24 |
| survival | Fixed:Optimal | SurvivalStratCoxPHRegr | ~. | 50 | power80 | -1.01 | -0.133 | -0.24 |
| survival | SeqOneByOne:RandomBlockSize@0.2 | SurvivalKMDiff | ~. | 50 | power20 | 0.316 | 0.233 | 0.24 |
| survival | SeqOneByOne:RandomBlockSize@0.2 | SurvivalKMDiff | ~1 | 50 | power20 | 0.316 | 0.233 | 0.24 |
| ordinal | Fixed:Blocking | OrdinalStereotypeLogitRegr | ~. | 50 | power20 | 0.895 | 0.361 | 0.24 |
| survival | SeqOneByOne:Bernoulli@0.2 | SurvivalRestrictedMeanDiff | ~. | 50 | power80 | 0.487 | 0.115 | 0.24 |
| survival | SeqOneByOne:Bernoulli@0.2 | SurvivalRestrictedMeanDiff | ~1 | 50 | power80 | 0.487 | 0.115 | 0.24 |
| incidence | Fixed:Greedy | IncidProbitRegr | ~. | 50 | power20 | 0.401 | 0.117 | 0.24 |
| incidence | Fixed:GreedyDOptimal | IncidProbitRegr | ~. | 50 | power20 | 0.401 | 0.117 | 0.24 |
| ordinal | Fixed:Optimal@0.2 | OrdinalContRatioRegr | ~. | 50 | power80 | 1.25 | 0.858 | 0.24 |
| ordinal | Fixed:Optimal@0.2 | OrdinalOrderedProbitRegr | ~. | 50 | power50 | 0.604 | 0.214 | 0.24 |
| survival | Fixed:BinaryMatch | SurvivalStratCoxPHRegr | ~. | 50 | power80 | -1.01 | -0.13 | -0.24 |
| ordinal | Fixed:Greedy | OrdinalCauchitRegr | ~1 | 50 | power80 | 0.98 | 0.147 | 0.24 |
| ordinal | Fixed:GreedyDOptimal | OrdinalCauchitRegr | ~1 | 50 | power80 | 0.98 | 0.147 | 0.24 |
| incidence | SeqOneByOne:Bernoulli | IncidLogRegr | ~. | 50 | power50 | 1.19 | 0.476 | 0.24 |
| survival | SeqOneByOne:SPBR@0.2 | SurvivalRestrictedMeanDiff | ~. | 50 | power80 | 0.723 | 0.129 | 0.24 |
| survival | SeqOneByOne:SPBR@0.2 | SurvivalRestrictedMeanDiff | ~1 | 50 | power80 | 0.723 | 0.129 | 0.24 |
| survival | Fixed:Rerandomization | SurvivalCoxPHRegr | ~. | 50 | power80 | -1.01 | -0.128 | -0.24 |
| ordinal | SeqOneByOne:RandomBlockSize | OrdinalCloglogRegr | ~. | 50 | power20 | 0.418 | 0.124 | 0.24 |
| survival | Fixed:Bernoulli@0.2 | SurvivalKMDiff | ~. | 50 | power50 | 0.64 | 0.243 | 0.24 |
| survival | Fixed:Bernoulli@0.2 | SurvivalKMDiff | ~1 | 50 | power50 | 0.64 | 0.243 | 0.24 |
| survival | SeqOneByOne:Atkinson | SurvivalStratCoxPHRegr | ~. | 50 | power80 | -1.01 | -0.128 | -0.24 |
| incidence | SeqOneByOne:Bernoulli | IncidLogRegr | ~. | 50 | power20 | 0.667 | 0.215 | 0.24 |
| incidence | SeqOneByOne:SPBR | IncidLogRegr | ~. | 50 | power50 | 1.19 | 0.317 | 0.24 |
| ordinal | Fixed:OptimalBlocks | OrdinalOrderedProbitRegr | ~. | 50 | power50 | 0.614 | 0.107 | 0.24 |
| ordinal | Fixed:iBCRD | OrdinalStereotypeLogitRegr | ~. | 50 | power20 | 0.895 | 0.373 | 0.24 |
| survival | SeqOneByOne:KK21 | SurvivalStratCoxPHRegr | ~. | 50 | power80 | -1.01 | -0.133 | -0.24 |
| ordinal | SeqOneByOne:KK21 | OrdinalContRatioRegr | ~. | 50 | power50 | 0.883 | 0.142 | 0.24 |
| incidence | Fixed:Rerandomization | IncidLogRegr | ~. | 50 | power20 | 0.667 | 0.205 | 0.24 |
| survival | Fixed:OptimalBlocks@0.2 | SurvivalRestrictedMeanDiff | ~. | 50 | power50 | 0.438 | 0.105 | 0.24 |
| survival | Fixed:OptimalBlocks@0.2 | SurvivalRestrictedMeanDiff | ~1 | 50 | power50 | 0.438 | 0.105 | 0.24 |
| incidence | Fixed:BinaryMatch | IncidProbitRegr | ~. | 50 | power20 | 0.401 | 0.113 | 0.24 |
| incidence | Fixed:Optimal@0.2 | IncidProbitRegr | ~. | 50 | power20 | 0.421 | 0.263 | 0.24 |
| survival | SeqOneByOne:iBCRD | SurvivalStratCoxPHRegr | ~. | 50 | power80 | -1.01 | -0.137 | -0.24 |
| survival | Fixed:Optimal@0.2 | SurvivalCoxPHRegr | ~. | 50 | power80 | -1.01 | -0.165 | -0.24 |
| ordinal | SeqOneByOne:SPBR | OrdinalStereotypeLogitRegr | ~. | 50 | power20 | 0.895 | 0.366 | 0.24 |
| ordinal | SeqOneByOne:iBCRD@0.2 | OrdinalPartialProportionalOddsRegr | ~. | 50 | power80 | 1.48 | 1.39 | 0.24 |
| ordinal | SeqOneByOne:iBCRD@0.2 | OrdinalPropOddsRegr | ~. | 50 | power80 | 1.48 | 1.39 | 0.24 |
| ordinal | SeqOneByOne:RandomBlockSize@0.2 | OrdinalPropOddsRegr | ~. | 50 | power80 | 1.48 | 1.34 | 0.24 |
| ordinal | SeqOneByOne:RandomBlockSize@0.2 | OrdinalPartialProportionalOddsRegr | ~. | 50 | power80 | 1.48 | 1.34 | 0.24 |
| ordinal | Fixed:Blocking | OrdinalOrderedProbitRegr | ~. | 50 | power50 | 0.614 | 0.0945 | 0.24 |
| ordinal | Fixed:iBCRD@0.2 | OrdinalPartialProportionalOddsRegr | ~. | 50 | power80 | 1.48 | 1.32 | 0.24 |
| ordinal | Fixed:iBCRD@0.2 | OrdinalPropOddsRegr | ~. | 50 | power80 | 1.48 | 1.32 | 0.24 |
| ordinal | SeqOneByOne:KK21 | OrdinalCloglogRegr | ~. | 50 | power50 | 0.743 | 0.122 | 0.24 |
| ordinal | SeqOneByOne:iBCRD@0.2 | OrdinalAdjCatLogitRegr | ~. | 50 | power80 | 0.754 | 1.32 | 0.24 |
| ordinal | Fixed:Optimal | OrdinalPartialProportionalOddsRegr | ~. | 50 | power50 | 1.04 | 0.16 | 0.23 |
| ordinal | Fixed:Optimal | OrdinalPropOddsRegr | ~. | 50 | power50 | 1.04 | 0.16 | 0.23 |
| survival | Fixed:iBCRD | SurvivalStratCoxPHRegr | ~. | 50 | power80 | -1.01 | -0.143 | -0.23 |
| ordinal | Fixed:Bernoulli | OrdinalStereotypeLogitRegr | ~. | 50 | power20 | 0.895 | 0.376 | 0.23 |
| incidence | SeqOneByOne:Efron | IncidLogRegr | ~. | 50 | power20 | 0.667 | 0.197 | 0.23 |
| ordinal | SeqOneByOne:RandomBlockSize@0.2 | OrdinalAdjCatLogitRegr | ~. | 50 | power80 | 0.754 | 1.28 | 0.23 |
| survival | SeqOneByOne:RandomBlockSize@0.2 | SurvivalKMDiff | ~. | 50 | power50 | 0.64 | 0.253 | 0.23 |
| survival | SeqOneByOne:RandomBlockSize@0.2 | SurvivalKMDiff | ~1 | 50 | power50 | 0.64 | 0.253 | 0.23 |
| ordinal | SeqOneByOne:SPBR | OrdinalOrderedProbitRegr | ~. | 50 | power80 | 0.879 | 0.145 | 0.23 |
| ordinal | Fixed:iBCRD@0.2 | OrdinalAdjCatLogitRegr | ~. | 50 | power20 | 0.298 | 0.124 | 0.23 |
| incidence | Fixed:Bernoulli | IncidProbitRegr | ~. | 50 | power20 | 0.401 | 0.125 | 0.23 |
| count | Fixed:Optimal@0.2 | CountHurdleNegBin | ~1 | 50 | power20 | 0.199 | -0.0693 | -0.23 |
| continuous | Fixed:GreedyDOptimal@0.2 | ContinQuantileRegr | ~1 | 50 | power50 | 0.532 | -0.0911 | -0.23 |
| continuous | Fixed:Greedy@0.2 | ContinQuantileRegr | ~1 | 50 | power50 | 0.532 | -0.0911 | -0.23 |
| ordinal | Fixed:GreedyDOptimal@0.2 | OrdinalStereotypeLogitRegr | ~. | 50 | power20 | 0.895 | 0.43 | 0.23 |
| ordinal | Fixed:Greedy@0.2 | OrdinalStereotypeLogitRegr | ~. | 50 | power20 | 0.895 | 0.43 | 0.23 |
| incidence | Fixed:Blocking | IncidGCompRiskRatio | ~. | 50 | power80 | 1.6 | 0.0942 | 0.23 |
| ordinal | Fixed:MatchingGreedyPairSwitching | OrdinalCauchitRegr | ~1 | 52 | power80 | 0.98 | 0.134 | 0.23 |
| ordinal | Fixed:iBCRD@0.2 | OrdinalAdjCatLogitRegr | ~. | 50 | power80 | 0.754 | 1.25 | 0.23 |
| incidence | SeqOneByOne:Bernoulli | IncidGCompRiskRatio | ~1 | 50 | power20 | 1.26 | 0.0799 | 0.23 |
| incidence | SeqOneByOne:Bernoulli@0.2 | IncidProbitRegr | ~1 | 50 | power50 | 0.616 | 0.348 | 0.23 |
| incidence | SeqOneByOne:PocockSimon | IncidGCompRiskRatio | ~1 | 50 | power80 | 1.59 | 0.0979 | 0.23 |
| incidence | Fixed:GreedyDOptimal@0.2 | IncidProbitRegr | ~1 | 50 | power50 | 0.616 | 0.32 | 0.23 |
| incidence | Fixed:Greedy@0.2 | IncidProbitRegr | ~1 | 50 | power50 | 0.616 | 0.32 | 0.23 |
| ordinal | Fixed:Blocking@0.2 | OrdinalStereotypeLogitRegr | ~. | 50 | power20 | 0.895 | 0.439 | 0.23 |
| count | Fixed:Optimal@0.2 | CountHurdlePoisson | ~1 | 50 | power20 | 0.176 | -0.0603 | -0.23 |
| ordinal | SeqOneByOne:RandomBlockSize | OrdinalContRatioRegr | ~. | 50 | power20 | 0.508 | 0.139 | 0.23 |
| incidence | Fixed:MatchingGreedyPairSwitching | IncidProbitRegr | ~. | 52 | power20 | 0.401 | 0.115 | 0.23 |
| survival | SeqOneByOne:Bernoulli@0.2 | SurvivalKMDiff | ~. | 50 | power20 | 0.316 | 0.221 | 0.23 |
| survival | SeqOneByOne:Bernoulli@0.2 | SurvivalKMDiff | ~1 | 50 | power20 | 0.316 | 0.221 | 0.23 |
| survival | SeqOneByOne:iBCRD@0.2 | SurvivalRestrictedMeanDiff | ~. | 50 | power80 | 0.487 | 0.113 | 0.23 |
| survival | SeqOneByOne:iBCRD@0.2 | SurvivalRestrictedMeanDiff | ~1 | 50 | power80 | 0.487 | 0.113 | 0.23 |
| ordinal | SeqOneByOne:Bernoulli@0.2 | OrdinalOrderedProbitRegr | ~. | 50 | power50 | 0.604 | 0.278 | 0.23 |
| ordinal | SeqOneByOne:SPBR@0.2 | OrdinalContRatioRegr | ~. | 50 | power80 | 1.25 | 0.858 | 0.23 |
| incidence | Fixed:iBCRD@0.2 | IncidLogRegr | ~1 | 50 | power50 | 1 | 0.966 | 0.23 |
| ordinal | Fixed:Blocking | OrdinalCauchitRegr | ~. | 50 | power20 | 0.601 | 0.252 | 0.23 |
| incidence | Fixed:iBCRD | IncidProbitRegr | ~. | 50 | power20 | 0.401 | 0.116 | 0.23 |
| ordinal | Fixed:iBCRD@0.2 | OrdinalCauchitRegr | ~. | 50 | power20 | 0.592 | 0.296 | 0.23 |
| survival | SeqOneByOne:Bernoulli | SurvivalCoxPHRegr | ~. | 50 | power20 | -0.405 | -0.112 | -0.23 |
| ordinal | Fixed:OptimalBlocks@0.2 | OrdinalPropOddsRegr | ~. | 50 | power80 | 1.48 | 1.15 | 0.23 |
| ordinal | Fixed:OptimalBlocks@0.2 | OrdinalPartialProportionalOddsRegr | ~. | 50 | power80 | 1.48 | 1.16 | 0.23 |
| ordinal | SeqOneByOne:iBCRD@0.2 | OrdinalCloglogRegr | ~. | 50 | power80 | 1.06 | 1.31 | 0.23 |
| ordinal | Fixed:iBCRD@0.2 | OrdinalCloglogRegr | ~. | 50 | power80 | 1.06 | 1.25 | 0.23 |
| ordinal | Fixed:GreedyDOptimal@0.2 | OrdinalContRatioRegr | ~. | 50 | power50 | 0.861 | 0.272 | 0.23 |
| ordinal | Fixed:Greedy@0.2 | OrdinalContRatioRegr | ~. | 50 | power50 | 0.861 | 0.272 | 0.23 |
| ordinal | Fixed:Rerandomization | OrdinalOrderedProbitRegr | ~. | 50 | power50 | 0.614 | 0.0934 | 0.23 |
| ordinal | SeqOneByOne:KK21 | OrdinalPartialProportionalOddsRegr | ~. | 50 | power50 | 1.04 | 0.149 | 0.23 |
| ordinal | SeqOneByOne:KK21 | OrdinalPropOddsRegr | ~. | 50 | power50 | 1.04 | 0.149 | 0.23 |
| ordinal | SeqOneByOne:RandomBlockSize@0.2 | OrdinalCloglogRegr | ~. | 50 | power80 | 1.06 | 1.28 | 0.23 |
| survival | Fixed:OptimalBlocks | SurvivalStratCoxPHRegr | ~. | 50 | power80 | -1.01 | -0.129 | -0.23 |
| incidence | Fixed:iBCRD@0.2 | IncidProbitRegr | ~1 | 50 | power50 | 0.616 | 0.287 | 0.23 |
| incidence | SeqOneByOne:iBCRD@0.2 | IncidLogRegr | ~1 | 50 | power50 | 1 | 1.03 | 0.23 |
| incidence | Fixed:Blocking | IncidGCompRiskRatio | ~. | 50 | power20 | 1.26 | 0.0763 | 0.23 |
| survival | SeqOneByOne:Urn | SurvivalCoxPHRegr | ~. | 50 | power50 | -0.721 | -0.116 | -0.23 |
| ordinal | Fixed:MatchingGreedyPairSwitching | OrdinalAdjCatLogitRegr | ~. | 52 | power20 | 0.301 | 0.0836 | 0.23 |

### Power (reported, not gated)

76494 power cells; see `power_summary.csv`, `design_comparison.csv` (paired tests between designs, when the campaign is complete) and the power figures.

### Fit warnings (reported, not gated)

115314 of 115314 cell(s) recorded their warnings; 26620 raised at least one (`warnings_summary.csv`, counts of rows per kind: refusal, covariate_dropped, procedure_fallback, boundary, nonconvergence, unavailable, other). Cells where a model-changing kind (covariate_dropped, boundary, nonconvergence) occurs in more than 0.05 of the rows: **11002**.

| response | design | class | procedure | formula | n | effect | model-changing (rows / replicates) |
|---|---|---|---|---|---|---|---|
| continuous | SeqOneByOne:Bernoulli@0.2 | ContinLin | gradient | ~. | 50 | null | boundary (61/1000) |
| continuous | Fixed:Bernoulli@0.2 | ContinLin | gradient | ~. | 50 | power20 | boundary (26/500) |
| continuous | SeqOneByOne:Bernoulli@0.2 | ContinLin | gradient | ~. | 50 | power20 | boundary (31/500) |
| continuous | Fixed:Bernoulli@0.2 | ContinLin | gradient | ~. | 50 | power50 | boundary (26/500) |
| continuous | SeqOneByOne:Bernoulli@0.2 | ContinLin | gradient | ~. | 50 | power50 | boundary (31/500) |
| continuous | Fixed:Bernoulli@0.2 | ContinLin | gradient | ~. | 50 | power80 | boundary (26/500) |
| continuous | SeqOneByOne:Bernoulli@0.2 | ContinLin | gradient | ~. | 50 | power80 | boundary (31/500) |
| continuous | SeqOneByOne:Bernoulli@0.2 | ContinLin | lik_ratio | ~. | 50 | null | boundary (61/1000) |
| continuous | Fixed:Bernoulli@0.2 | ContinLin | lik_ratio | ~. | 50 | power20 | boundary (26/500) |
| continuous | SeqOneByOne:Bernoulli@0.2 | ContinLin | lik_ratio | ~. | 50 | power20 | boundary (31/500) |
| continuous | Fixed:Bernoulli@0.2 | ContinLin | lik_ratio | ~. | 50 | power50 | boundary (26/500) |
| continuous | SeqOneByOne:Bernoulli@0.2 | ContinLin | lik_ratio | ~. | 50 | power50 | boundary (31/500) |
| continuous | Fixed:Bernoulli@0.2 | ContinLin | lik_ratio | ~. | 50 | power80 | boundary (26/500) |
| continuous | SeqOneByOne:Bernoulli@0.2 | ContinLin | lik_ratio | ~. | 50 | power80 | boundary (31/500) |
| continuous | SeqOneByOne:Bernoulli@0.2 | ContinLin | rand | ~. | 50 | null | boundary (61/1000) |
| continuous | Fixed:Bernoulli@0.2 | ContinLin | rand | ~. | 50 | power20 | boundary (26/500) |
| continuous | SeqOneByOne:Bernoulli@0.2 | ContinLin | rand | ~. | 50 | power20 | boundary (31/500) |
| continuous | Fixed:Bernoulli@0.2 | ContinLin | rand | ~. | 50 | power50 | boundary (26/500) |
| continuous | SeqOneByOne:Bernoulli@0.2 | ContinLin | rand | ~. | 50 | power50 | boundary (31/500) |
| continuous | Fixed:Bernoulli@0.2 | ContinLin | rand | ~. | 50 | power80 | boundary (26/500) |
| continuous | SeqOneByOne:Bernoulli@0.2 | ContinLin | rand | ~. | 50 | power80 | boundary (31/500) |
| continuous | SeqOneByOne:Bernoulli@0.2 | ContinLin | score | ~. | 50 | null | boundary (61/1000) |
| continuous | Fixed:Bernoulli@0.2 | ContinLin | score | ~. | 50 | power20 | boundary (26/500) |
| continuous | SeqOneByOne:Bernoulli@0.2 | ContinLin | score | ~. | 50 | power20 | boundary (31/500) |
| continuous | Fixed:Bernoulli@0.2 | ContinLin | score | ~. | 50 | power50 | boundary (26/500) |
| continuous | SeqOneByOne:Bernoulli@0.2 | ContinLin | score | ~. | 50 | power50 | boundary (31/500) |
| continuous | Fixed:Bernoulli@0.2 | ContinLin | score | ~. | 50 | power80 | boundary (26/500) |
| continuous | SeqOneByOne:Bernoulli@0.2 | ContinLin | score | ~. | 50 | power80 | boundary (31/500) |
| continuous | SeqOneByOne:Bernoulli@0.2 | ContinLin | wald | ~. | 50 | null | boundary (61/1000) |
| continuous | Fixed:Bernoulli@0.2 | ContinLin | wald | ~. | 50 | power20 | boundary (26/500) |
| continuous | SeqOneByOne:Bernoulli@0.2 | ContinLin | wald | ~. | 50 | power20 | boundary (31/500) |
| continuous | Fixed:Bernoulli@0.2 | ContinLin | wald | ~. | 50 | power50 | boundary (26/500) |
| continuous | SeqOneByOne:Bernoulli@0.2 | ContinLin | wald | ~. | 50 | power50 | boundary (31/500) |
| continuous | Fixed:Bernoulli@0.2 | ContinLin | wald | ~. | 50 | power80 | boundary (26/500) |
| continuous | SeqOneByOne:Bernoulli@0.2 | ContinLin | wald | ~. | 50 | power80 | boundary (31/500) |
| incidence | real:indo_rct:DesignFixedBernoulli | IncidBinomialIdentityRiskDiff | gradient | ~. | 602 | real_null | covariate_dropped (39/500); boundary (500/500) |
| incidence | Fixed:Bernoulli | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | null | boundary (761/1000) |
| incidence | Fixed:Bernoulli@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | null | boundary (784/1000) |
| incidence | Fixed:BinaryMatch | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | null | boundary (772/1000) |
| incidence | Fixed:Blocking | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | null | boundary (769/1000) |
| incidence | Fixed:Blocking@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | null | boundary (780/1000) |
| incidence | Fixed:Greedy | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | null | boundary (772/1000) |
| incidence | Fixed:Greedy@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | null | boundary (764/1000) |
| incidence | Fixed:GreedyDOptimal | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | null | boundary (772/1000) |
| incidence | Fixed:GreedyDOptimal@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | null | boundary (764/1000) |
| incidence | Fixed:iBCRD | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | null | boundary (774/1000) |
| incidence | Fixed:iBCRD@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | null | boundary (771/1000) |
| incidence | Fixed:Optimal | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | null | boundary (768/1000) |
| incidence | Fixed:Optimal@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | null | boundary (764/1000) |
| incidence | Fixed:OptimalBlocks | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | null | boundary (764/1000) |
| incidence | Fixed:OptimalBlocks@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | null | boundary (780/1000) |
| incidence | Fixed:Rerandomization | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | null | boundary (772/1000) |
| incidence | Fixed:Rerandomization@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | null | boundary (775/1000) |
| incidence | SeqOneByOne:Atkinson | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | null | boundary (776/1000) |
| incidence | SeqOneByOne:Bernoulli | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | null | boundary (755/1000) |
| incidence | SeqOneByOne:Bernoulli@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | null | boundary (791/1000) |
| incidence | SeqOneByOne:Efron | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | null | boundary (752/1000) |
| incidence | SeqOneByOne:iBCRD | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | null | boundary (775/1000) |
| incidence | SeqOneByOne:iBCRD@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | null | boundary (782/1000) |
| incidence | SeqOneByOne:KK14 | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | null | boundary (762/1000) |
| incidence | SeqOneByOne:KK21 | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | null | boundary (769/1000) |
| incidence | SeqOneByOne:KK21stepwise | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | null | boundary (750/1000) |
| incidence | SeqOneByOne:PocockSimon | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | null | boundary (755/1000) |
| incidence | SeqOneByOne:RandomBlockSize | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | null | boundary (760/1000) |
| incidence | SeqOneByOne:RandomBlockSize@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | null | boundary (779/1000) |
| incidence | SeqOneByOne:SPBR | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | null | boundary (771/1000) |
| incidence | SeqOneByOne:SPBR@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | null | boundary (788/1000) |
| incidence | SeqOneByOne:Urn | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | null | boundary (759/1000) |
| incidence | Fixed:MatchingGreedyPairSwitching | IncidBinomialIdentityRiskDiff | gradient | ~. | 52 | null | boundary (720/1000) |
| incidence | Fixed:Bernoulli | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | null | boundary (202/1000) |
| incidence | Fixed:Bernoulli@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | null | boundary (210/1000) |
| incidence | Fixed:BinaryMatch | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | null | boundary (188/1000) |
| incidence | Fixed:Blocking | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | null | boundary (188/1000) |
| incidence | Fixed:Blocking@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | null | boundary (197/1000) |
| incidence | Fixed:Greedy | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | null | boundary (193/1000) |
| incidence | Fixed:Greedy@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | null | boundary (220/1000) |
| incidence | Fixed:GreedyDOptimal | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | null | boundary (193/1000) |
| incidence | Fixed:GreedyDOptimal@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | null | boundary (219/1000) |
| incidence | Fixed:iBCRD | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | null | boundary (186/1000) |
| incidence | Fixed:iBCRD@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | null | boundary (191/1000) |
| incidence | Fixed:MatchingGreedyPairSwitching | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | null | boundary (193/1000) |
| incidence | Fixed:Optimal | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | null | boundary (193/1000) |
| incidence | Fixed:Optimal@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | null | boundary (197/1000) |
| incidence | Fixed:OptimalBlocks | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | null | boundary (182/1000) |
| incidence | Fixed:OptimalBlocks@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | null | boundary (212/1000) |
| incidence | Fixed:Rerandomization | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | null | boundary (180/1000) |
| incidence | Fixed:Rerandomization@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | null | boundary (188/1000) |
| incidence | SeqOneByOne:Atkinson | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | null | boundary (177/1000) |
| incidence | SeqOneByOne:Bernoulli | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | null | boundary (195/1000) |
| incidence | SeqOneByOne:Bernoulli@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | null | boundary (201/1000) |
| incidence | SeqOneByOne:Efron | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | null | boundary (189/1000) |
| incidence | SeqOneByOne:iBCRD | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | null | boundary (188/1000) |
| incidence | SeqOneByOne:iBCRD@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | null | boundary (210/1000) |
| incidence | SeqOneByOne:KK14 | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | null | boundary (184/1000) |
| incidence | SeqOneByOne:KK21 | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | null | boundary (198/1000) |
| incidence | SeqOneByOne:KK21stepwise | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | null | boundary (196/1000) |
| incidence | SeqOneByOne:PocockSimon | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | null | boundary (201/1000) |
| incidence | SeqOneByOne:RandomBlockSize | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | null | boundary (204/1000) |
| incidence | SeqOneByOne:RandomBlockSize@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | null | boundary (203/1000) |
| incidence | SeqOneByOne:SPBR | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | null | boundary (200/1000) |
| incidence | SeqOneByOne:SPBR@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | null | boundary (194/1000) |
| incidence | SeqOneByOne:Urn | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | null | boundary (183/1000) |
| incidence | Fixed:Bernoulli | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | power20 | boundary (334/500) |
| incidence | Fixed:Bernoulli@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | power20 | boundary (362/500) |
| incidence | Fixed:BinaryMatch | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | power20 | boundary (333/500) |
| incidence | Fixed:Blocking | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | power20 | boundary (327/500) |
| incidence | Fixed:Blocking@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | power20 | boundary (352/500) |
| incidence | Fixed:Greedy | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | power20 | boundary (316/500) |
| incidence | Fixed:Greedy@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | power20 | boundary (335/500) |
| incidence | Fixed:GreedyDOptimal | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | power20 | boundary (316/500) |
| incidence | Fixed:GreedyDOptimal@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | power20 | boundary (335/500) |
| incidence | Fixed:iBCRD | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | power20 | boundary (321/500) |
| incidence | Fixed:iBCRD@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | power20 | boundary (361/500) |
| incidence | Fixed:Optimal | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | power20 | boundary (332/500) |
| incidence | Fixed:Optimal@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | power20 | boundary (339/500) |
| incidence | Fixed:OptimalBlocks | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | power20 | boundary (334/500) |
| incidence | Fixed:OptimalBlocks@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | power20 | boundary (365/500) |
| incidence | Fixed:Rerandomization | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | power20 | boundary (328/500) |
| incidence | Fixed:Rerandomization@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | power20 | boundary (352/500) |
| incidence | SeqOneByOne:Atkinson | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | power20 | boundary (331/500) |
| incidence | SeqOneByOne:Bernoulli | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | power20 | boundary (328/500) |
| incidence | SeqOneByOne:Bernoulli@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | power20 | boundary (361/500) |
| incidence | SeqOneByOne:Efron | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | power20 | boundary (329/500) |
| incidence | SeqOneByOne:iBCRD | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | power20 | boundary (337/500) |
| incidence | SeqOneByOne:iBCRD@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | power20 | boundary (367/500) |
| incidence | SeqOneByOne:KK14 | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | power20 | boundary (338/500) |
| incidence | SeqOneByOne:KK21 | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | power20 | boundary (341/500) |
| incidence | SeqOneByOne:KK21stepwise | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | power20 | boundary (339/500) |
| incidence | SeqOneByOne:PocockSimon | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | power20 | boundary (319/500) |
| incidence | SeqOneByOne:RandomBlockSize | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | power20 | boundary (335/500) |
| incidence | SeqOneByOne:RandomBlockSize@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | power20 | boundary (347/500) |
| incidence | SeqOneByOne:SPBR | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | power20 | boundary (346/500) |
| incidence | SeqOneByOne:SPBR@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | power20 | boundary (339/500) |
| incidence | SeqOneByOne:Urn | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | power20 | boundary (331/500) |
| incidence | Fixed:MatchingGreedyPairSwitching | IncidBinomialIdentityRiskDiff | gradient | ~. | 52 | power20 | boundary (310/500) |
| incidence | Fixed:Bernoulli | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | power20 | boundary (72/500) |
| incidence | Fixed:Bernoulli@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | power20 | boundary (90/500) |
| incidence | Fixed:BinaryMatch | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | power20 | boundary (65/500) |
| incidence | Fixed:Blocking | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | power20 | boundary (65/500) |
| incidence | Fixed:Blocking@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | power20 | boundary (79/500) |
| incidence | Fixed:Greedy | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | power20 | boundary (75/500) |
| incidence | Fixed:Greedy@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | power20 | boundary (83/500) |
| incidence | Fixed:GreedyDOptimal | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | power20 | boundary (75/500) |
| incidence | Fixed:GreedyDOptimal@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | power20 | boundary (83/500) |
| incidence | Fixed:iBCRD | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | power20 | boundary (73/500) |
| incidence | Fixed:iBCRD@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | power20 | boundary (80/500) |
| incidence | Fixed:MatchingGreedyPairSwitching | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | power20 | boundary (74/500) |
| incidence | Fixed:Optimal | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | power20 | boundary (72/500) |
| incidence | Fixed:Optimal@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | power20 | boundary (78/500) |
| incidence | Fixed:OptimalBlocks | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | power20 | boundary (74/500) |
| incidence | Fixed:OptimalBlocks@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | power20 | boundary (82/500) |
| incidence | Fixed:Rerandomization | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | power20 | boundary (63/500) |
| incidence | Fixed:Rerandomization@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | power20 | boundary (77/500) |
| incidence | SeqOneByOne:Atkinson | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | power20 | boundary (74/500) |
| incidence | SeqOneByOne:Bernoulli | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | power20 | boundary (68/500) |
| incidence | SeqOneByOne:Bernoulli@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | power20 | boundary (92/500) |
| incidence | SeqOneByOne:Efron | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | power20 | boundary (73/500) |
| incidence | SeqOneByOne:iBCRD | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | power20 | boundary (77/500) |
| incidence | SeqOneByOne:iBCRD@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | power20 | boundary (83/500) |
| incidence | SeqOneByOne:KK14 | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | power20 | boundary (74/500) |
| incidence | SeqOneByOne:KK21 | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | power20 | boundary (74/500) |
| incidence | SeqOneByOne:KK21stepwise | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | power20 | boundary (68/500) |
| incidence | SeqOneByOne:PocockSimon | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | power20 | boundary (80/500) |
| incidence | SeqOneByOne:RandomBlockSize | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | power20 | boundary (75/500) |
| incidence | SeqOneByOne:RandomBlockSize@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | power20 | boundary (83/500) |
| incidence | SeqOneByOne:SPBR | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | power20 | boundary (68/500) |
| incidence | SeqOneByOne:SPBR@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | power20 | boundary (72/500) |
| incidence | SeqOneByOne:Urn | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | power20 | boundary (74/500) |
| incidence | Fixed:Bernoulli | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | power50 | boundary (329/500) |
| incidence | Fixed:Bernoulli@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | power50 | boundary (364/500) |
| incidence | Fixed:BinaryMatch | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | power50 | boundary (334/500) |
| incidence | Fixed:Blocking | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | power50 | boundary (360/500) |
| incidence | Fixed:Blocking@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | power50 | boundary (365/500) |
| incidence | Fixed:Greedy | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | power50 | boundary (330/500) |
| incidence | Fixed:Greedy@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | power50 | boundary (348/500) |
| incidence | Fixed:GreedyDOptimal | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | power50 | boundary (330/500) |
| incidence | Fixed:GreedyDOptimal@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | power50 | boundary (348/500) |
| incidence | Fixed:iBCRD | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | power50 | boundary (351/500) |
| incidence | Fixed:iBCRD@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | power50 | boundary (353/500) |
| incidence | Fixed:Optimal | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | power50 | boundary (329/500) |
| incidence | Fixed:Optimal@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | power50 | boundary (358/500) |
| incidence | Fixed:OptimalBlocks | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | power50 | boundary (347/500) |
| incidence | Fixed:OptimalBlocks@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | power50 | boundary (365/500) |
| incidence | Fixed:Rerandomization | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | power50 | boundary (349/500) |
| incidence | Fixed:Rerandomization@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | power50 | boundary (348/500) |
| incidence | SeqOneByOne:Atkinson | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | power50 | boundary (336/500) |
| incidence | SeqOneByOne:Bernoulli | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | power50 | boundary (342/500) |
| incidence | SeqOneByOne:Bernoulli@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | power50 | boundary (364/500) |
| incidence | SeqOneByOne:Efron | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | power50 | boundary (331/500) |
| incidence | SeqOneByOne:iBCRD | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | power50 | boundary (314/500) |
| incidence | SeqOneByOne:iBCRD@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | power50 | boundary (362/500) |
| incidence | SeqOneByOne:KK14 | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | power50 | boundary (327/500) |
| incidence | SeqOneByOne:KK21 | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | power50 | boundary (325/500) |
| incidence | SeqOneByOne:KK21stepwise | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | power50 | boundary (308/500) |
| incidence | SeqOneByOne:PocockSimon | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | power50 | boundary (336/500) |
| incidence | SeqOneByOne:RandomBlockSize | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | power50 | boundary (359/500) |
| incidence | SeqOneByOne:RandomBlockSize@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | power50 | boundary (367/500) |
| incidence | SeqOneByOne:SPBR | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | power50 | boundary (351/500) |
| incidence | SeqOneByOne:SPBR@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | power50 | boundary (362/500) |
| incidence | SeqOneByOne:Urn | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | power50 | boundary (336/500) |
| incidence | Fixed:MatchingGreedyPairSwitching | IncidBinomialIdentityRiskDiff | gradient | ~. | 52 | power50 | boundary (326/500) |
| incidence | Fixed:Bernoulli | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | power50 | boundary (70/500) |
| incidence | Fixed:Bernoulli@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | power50 | boundary (82/500) |
| incidence | Fixed:BinaryMatch | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | power50 | boundary (60/500) |
| incidence | Fixed:Blocking | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | power50 | boundary (58/500) |
| incidence | Fixed:Blocking@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | power50 | boundary (81/500) |
| incidence | Fixed:Greedy | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | power50 | boundary (71/500) |
| incidence | Fixed:Greedy@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | power50 | boundary (79/500) |
| incidence | Fixed:GreedyDOptimal | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | power50 | boundary (71/500) |
| incidence | Fixed:GreedyDOptimal@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | power50 | boundary (79/500) |
| incidence | Fixed:iBCRD | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | power50 | boundary (63/500) |
| incidence | Fixed:iBCRD@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | power50 | boundary (80/500) |
| incidence | Fixed:MatchingGreedyPairSwitching | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | power50 | boundary (58/500) |
| incidence | Fixed:Optimal | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | power50 | boundary (63/500) |
| incidence | Fixed:Optimal@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | power50 | boundary (72/500) |
| incidence | Fixed:OptimalBlocks | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | power50 | boundary (70/500) |
| incidence | Fixed:OptimalBlocks@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | power50 | boundary (84/500) |
| incidence | Fixed:Rerandomization | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | power50 | boundary (67/500) |
| incidence | Fixed:Rerandomization@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | power50 | boundary (70/500) |
| incidence | SeqOneByOne:Atkinson | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | power50 | boundary (71/500) |
| incidence | SeqOneByOne:Bernoulli | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | power50 | boundary (69/500) |
| incidence | SeqOneByOne:Bernoulli@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | power50 | boundary (70/500) |
| incidence | SeqOneByOne:Efron | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | power50 | boundary (66/500) |
| incidence | SeqOneByOne:iBCRD | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | power50 | boundary (65/500) |
| incidence | SeqOneByOne:iBCRD@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | power50 | boundary (67/500) |
| incidence | SeqOneByOne:KK14 | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | power50 | boundary (69/500) |
| incidence | SeqOneByOne:KK21 | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | power50 | boundary (75/500) |
| incidence | SeqOneByOne:KK21stepwise | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | power50 | boundary (71/500) |
| incidence | SeqOneByOne:PocockSimon | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | power50 | boundary (66/500) |
| incidence | SeqOneByOne:RandomBlockSize | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | power50 | boundary (68/500) |
| incidence | SeqOneByOne:RandomBlockSize@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | power50 | boundary (71/500) |
| incidence | SeqOneByOne:SPBR | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | power50 | boundary (61/500) |
| incidence | SeqOneByOne:SPBR@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | power50 | boundary (70/500) |
| incidence | SeqOneByOne:Urn | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | power50 | boundary (57/500) |
| incidence | Fixed:Bernoulli | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | power80 | boundary (377/500) |
| incidence | Fixed:Bernoulli@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | power80 | boundary (378/500) |
| incidence | Fixed:BinaryMatch | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | power80 | boundary (374/500) |
| incidence | Fixed:Blocking | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | power80 | boundary (382/500) |
| incidence | Fixed:Blocking@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | power80 | boundary (384/500) |
| incidence | Fixed:Greedy | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | power80 | boundary (375/500) |
| incidence | Fixed:Greedy@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | power80 | boundary (379/500) |
| incidence | Fixed:GreedyDOptimal | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | power80 | boundary (375/500) |
| incidence | Fixed:GreedyDOptimal@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | power80 | boundary (379/500) |
| incidence | Fixed:iBCRD | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | power80 | boundary (375/500) |
| incidence | Fixed:iBCRD@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | power80 | boundary (393/500) |
| incidence | Fixed:Optimal | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | power80 | boundary (374/500) |
| incidence | Fixed:Optimal@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | power80 | boundary (387/500) |
| incidence | Fixed:OptimalBlocks | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | power80 | boundary (392/500) |
| incidence | Fixed:OptimalBlocks@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | power80 | boundary (383/500) |
| incidence | Fixed:Rerandomization | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | power80 | boundary (378/500) |
| incidence | Fixed:Rerandomization@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | power80 | boundary (390/500) |
| incidence | SeqOneByOne:Atkinson | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | power80 | boundary (374/500) |
| incidence | SeqOneByOne:Bernoulli | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | power80 | boundary (388/500) |
| incidence | SeqOneByOne:Bernoulli@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | power80 | boundary (393/500) |
| incidence | SeqOneByOne:Efron | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | power80 | boundary (369/500) |
| incidence | SeqOneByOne:iBCRD | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | power80 | boundary (382/500) |
| incidence | SeqOneByOne:iBCRD@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | power80 | boundary (388/500) |
| incidence | SeqOneByOne:KK14 | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | power80 | boundary (364/500) |
| incidence | SeqOneByOne:KK21 | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | power80 | boundary (387/500) |
| incidence | SeqOneByOne:KK21stepwise | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | power80 | boundary (369/500) |
| incidence | SeqOneByOne:PocockSimon | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | power80 | boundary (390/500) |
| incidence | SeqOneByOne:RandomBlockSize | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | power80 | boundary (395/500) |
| incidence | SeqOneByOne:RandomBlockSize@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | power80 | boundary (387/500) |
| incidence | SeqOneByOne:SPBR | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | power80 | boundary (382/500) |
| incidence | SeqOneByOne:SPBR@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | power80 | boundary (383/500) |
| incidence | SeqOneByOne:Urn | IncidBinomialIdentityRiskDiff | gradient | ~. | 50 | power80 | boundary (379/500) |
| incidence | Fixed:MatchingGreedyPairSwitching | IncidBinomialIdentityRiskDiff | gradient | ~. | 52 | power80 | boundary (378/500) |
| incidence | Fixed:Bernoulli | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | power80 | boundary (62/500) |
| incidence | Fixed:Bernoulli@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | power80 | boundary (75/500) |
| incidence | Fixed:BinaryMatch | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | power80 | boundary (59/500) |
| incidence | Fixed:Blocking | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | power80 | boundary (62/500) |
| incidence | Fixed:Blocking@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | power80 | boundary (81/500) |
| incidence | Fixed:Greedy | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | power80 | boundary (76/500) |
| incidence | Fixed:Greedy@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | power80 | boundary (81/500) |
| incidence | Fixed:GreedyDOptimal | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | power80 | boundary (75/500) |
| incidence | Fixed:GreedyDOptimal@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | power80 | boundary (81/500) |
| incidence | Fixed:iBCRD | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | power80 | boundary (62/500) |
| incidence | Fixed:iBCRD@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | power80 | boundary (76/500) |
| incidence | Fixed:MatchingGreedyPairSwitching | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | power80 | boundary (57/500) |
| incidence | Fixed:Optimal | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | power80 | boundary (60/500) |
| incidence | Fixed:Optimal@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | power80 | boundary (72/500) |
| incidence | Fixed:OptimalBlocks | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | power80 | boundary (59/500) |
| incidence | Fixed:OptimalBlocks@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | power80 | boundary (76/500) |
| incidence | Fixed:Rerandomization | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | power80 | boundary (60/500) |
| incidence | Fixed:Rerandomization@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | power80 | boundary (63/500) |
| incidence | SeqOneByOne:Atkinson | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | power80 | boundary (63/500) |
| incidence | SeqOneByOne:Bernoulli | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | power80 | boundary (52/500) |
| incidence | SeqOneByOne:Bernoulli@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | power80 | boundary (77/500) |
| incidence | SeqOneByOne:Efron | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | power80 | boundary (48/500) |
| incidence | SeqOneByOne:iBCRD | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | power80 | boundary (45/500) |
| incidence | SeqOneByOne:iBCRD@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | power80 | boundary (68/500) |
| incidence | SeqOneByOne:KK14 | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | power80 | boundary (58/500) |
| incidence | SeqOneByOne:KK21 | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | power80 | boundary (71/500) |
| incidence | SeqOneByOne:KK21stepwise | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | power80 | boundary (75/500) |
| incidence | SeqOneByOne:PocockSimon | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | power80 | boundary (66/500) |
| incidence | SeqOneByOne:RandomBlockSize | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | power80 | boundary (65/500) |
| incidence | SeqOneByOne:RandomBlockSize@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | power80 | boundary (69/500) |
| incidence | SeqOneByOne:SPBR | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | power80 | boundary (58/500) |
| incidence | SeqOneByOne:SPBR@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | power80 | boundary (67/500) |
| incidence | SeqOneByOne:Urn | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | power80 | boundary (43/500) |
(300 shown of 11002; all in `warnings_summary.csv`.)

