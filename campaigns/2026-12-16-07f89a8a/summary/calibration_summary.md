## EDI calibration study, campaign 2026-12-16-07f89a8a

Progress: 4511224 of 13402300 replicates (33%) after wave 9; 4508 of 19955 cells complete, 0 abandoned.

24242 null cells and 0 power cells have results; 51785 of the plan's 138703 tests (null size and coverage, coverage of the true estimand at the power effects) have a p-value from a completed cell. Two-stage gate: Benjamini-Hochberg q < 0.05 over all 138703 tests of the plan on the screening replicates (a test enters with its p-value when its cell's screening replicates are all in and counts as p = 1 until then, so a flag is never withdrawn; only "not flagged" is provisional) flags **47** test(s); each flagged test is re-run on fresh replicates and fails only if those alone reject at 0.01 / 138703, fixed in advance, so a confirmed failure is final when it is made.

Confirmation so far: 5 confirmed failing, 42 pending, 0 could not be confirmed (counted as failing), 0 cleared. Failing null cells so far (provisional): **37**.

Levels (TODO-200): finite-sample procedures 0.05 / 0.95; asymptotic ones 0.05 + c n_eff^-a up to a cap of 0.1 reached at n_eff = 50 (a = the registry's expected order; rule `rate` below the cap, `cap` at it); unknown order: the cap below the campaign's largest n; a `slower` convergence verdict is held to the nominal level at the cell's largest n (`rate check`). Null cells by rule (size): accepted 632, cap 5140, finite 5779, mismatch 1074, rate 7488, rate_check 93, unknown 4036.

618 design-mismatch null cell(s) are conservative (expected: model SE ignores the design); reported, never failed.

Real-data null (v1.1.0-TODO-271): 369 cell(s) on 6 real outcome(s), 2 failing (provisional until the campaign completes); randomization-test exactness: 93 checked, 0 anticonservative, 2 conservative. See the Real-data null page.

Low-yield cells (finite p-values, or finite CIs, in fewer than 0.5 of the replicates; at least 30 replicates): **268** (reported, not gated).

| response | design | class | procedure | formula | n | n_eff | order (basis) | size | coverage | finite | accepted | note |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| incidence | SeqOneByOne:KK14 | IncidKKCondLogitOneLik | gradient | ~. | 50 | 25 (proxy) | 1 (assumed_default) | 0.145 **FAIL** (level 0.1, cap) | 0.913 (level 0.9, cap) | 998/1000 |  |  |
| count | Fixed:Blocking | CountHurdleNegBin | gradient | ~. | 200 | 200 (proxy) | 1 (assumed_default) | 0.115 **FAIL** (level 0.0625, rate) | 0.953 (level 0.938, rate) | 528/1000 |  |  |
| count | Fixed:Blocking@0.2 | CountHurdleNegBin | gradient | ~. | 200 | 200 (proxy) | 1 (assumed_default) | 0.116 **FAIL** (level 0.0625, rate) | 0.941 (level 0.938, rate) | 538/1000 |  |  |
| count | Fixed:OptimalBlocks | CountHurdleNegBin | gradient | ~. | 200 | 200 (proxy) | 1 (assumed_default) | 0.115 **FAIL** (level 0.0625, rate) | 0.963 (level 0.938, rate) | 509/1000 |  |  |
| count | SeqOneByOne:iBCRD | CountHurdleNegBin | gradient | ~. | 200 | 200 (proxy) | 1 (assumed_default) | 0.114 **FAIL** (level 0.0625, rate) | 0.937 (level 0.938, rate) | 509/1000 |  |  |
| count | SeqOneByOne:KK21 | CountHurdleNegBin | gradient | ~. | 200 | 200 (proxy) | 1 (assumed_default) | 0.125 **FAIL** (level 0.0625, rate) | 0.939 (level 0.938, rate) | 509/1000 |  |  |
| count | SeqOneByOne:KK21stepwise | CountHurdleNegBin | gradient | ~. | 200 | 200 (proxy) | 1 (assumed_default) | 0.112 **FAIL** (level 0.0625, rate) | 0.949 (level 0.938, rate) | 514/1000 |  |  |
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
| count | SeqOneByOne:Urn | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | 50 | unknown | 0.148 **FAIL** (level 0.1, unknown) | 0.851 **FAIL** (level 0.9, unknown) | 981/1000 |  | rate unknown: open a TODO to establish it |
| count | SeqOneByOne:Bernoulli@0.2 | CountZeroInflatedNegBin | wald | ~1 | 50 | 10 | unknown | 0.146 **FAIL** (level 0.1, unknown) | 0.854 **FAIL** (level 0.9, unknown) | 1000/1000 |  | rate unknown: open a TODO to establish it |
| count | Fixed:OptimalBlocks@0.2 | CountZeroInflatedPoisson | gradient | ~1 | 50 | 10 | unknown | 0.163 **FAIL** (level 0.1, unknown) | 0.838 **FAIL** (level 0.9, unknown) | 1000/1000 |  | rate unknown: open a TODO to establish it |
| count | SeqOneByOne:Atkinson | CountZeroInflatedPoisson | gradient | ~1 | 50 | 50 | unknown | 0.147 **FAIL** (level 0.1, unknown) | 0.853 **FAIL** (level 0.9, unknown) | 1000/1000 |  | rate unknown: open a TODO to establish it |
| count | Fixed:Optimal@0.2 | CountZeroInflatedPoisson | gradient | ~1 | 200 | 40 | unknown | 0.142 **FAIL** (level 0.1, unknown) | 0.858 **FAIL** (level 0.9, unknown) | 1000/1000 |  | rate unknown: open a TODO to establish it |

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

Failing real-data cells so far (provisional): **2**.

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

268 cell(s) with at least 30 replicates have a finite p-value, or (null cells of a procedure with a CI) a finite CI, in fewer than 0.5 of their replicates (`low_yield_summary.csv`). The size / coverage tests use only the finite results, so these cells are mostly untested: a class that stops producing results shows up here.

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
| incidence | real:indo_rct:DesignFixedBernoulli | IncidGCompRiskDiff | wald | ~. | 602 | real_null | 500 | 0 | 0 | p-value and CI |
| incidence | real:indo_rct:DesignFixedBernoulli | IncidGCompRiskRatio | wald | ~. | 602 | real_null | 500 | 0 | 0 | p-value and CI |
| incidence | Fixed:BinaryMatch | IncidKKCondLogitGLMMOneLik | gradient | ~. | 50 | null | 1000 | 0.55 | 0.47 | CI |
| incidence | Fixed:BinaryMatch | IncidKKCondLogitGLMMOneLik | wald | ~. | 50 | null | 1000 | 0.38 | 0.38 | p-value and CI |
| incidence | SeqOneByOne:KK21 | IncidKKCondLogitGLMMOneLik | wald | ~. | 50 | null | 1000 | 0.47 | 0.47 | p-value and CI |
| incidence | SeqOneByOne:KK21stepwise | IncidKKCondLogitGLMMOneLik | wald | ~. | 50 | null | 1000 | 0.48 | 0.48 | p-value and CI |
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
| incidence | real:indo_rct:DesignFixedBernoulli | IncidLogRegr | wald | ~. | 602 | real_null | 500 | 0 | 0 | p-value and CI |
| incidence | real:indo_rct:DesignFixedBernoulli | IncidModifiedPoisson | wald | ~. | 602 | real_null | 500 | 0 | 0 | p-value and CI |
| incidence | real:indo_rct:DesignFixedBernoulli | IncidProbitRegr | wald | ~. | 602 | real_null | 500 | 0 | 0 | p-value and CI |
| incidence | real:indo_rct:DesignFixedBernoulli | IncidRiskDiff | wald | ~. | 602 | real_null | 500 | 0 | 0 | p-value and CI |
| count | Fixed:Greedy | CountHurdleNegBin | gradient | ~. | 200 | null | 1000 | 0.49 | 0.5 | p-value and CI |
| count | Fixed:Greedy@0.2 | CountHurdleNegBin | gradient | ~. | 200 | null | 1000 | 0.49 | 0.5 | p-value and CI |
| count | Fixed:GreedyDOptimal@0.2 | CountHurdleNegBin | gradient | ~. | 200 | null | 1000 | 0.49 | 0.5 | p-value and CI |
| count | Fixed:GreedyDOptimal | CountHurdleNegBin | gradient | ~. | 200 | null | 1000 | 0.49 | 0.5 | p-value and CI |
| count | Fixed:Optimal@0.2 | CountHurdleNegBin | gradient | ~. | 200 | null | 1000 | 0.49 | 0.5 | p-value |
| count | SeqOneByOne:Bernoulli | CountHurdleNegBin | gradient | ~. | 200 | null | 1000 | 0.49 | 0.5 | p-value |
| count | SeqOneByOne:iBCRD | CountHurdleNegBin | gradient | ~. | 200 | null | 1000 | 0.49 | 0.51 | p-value |
| count | SeqOneByOne:SPBR | CountHurdleNegBin | gradient | ~. | 200 | null | 1000 | 0.49 | 0.5 | p-value |
| count | Fixed:Bernoulli | CountHurdleNegBin | lik_ratio | ~. | 50 | null | 1000 | 0.53 | 0.5 | CI |
| count | Fixed:Greedy | CountHurdleNegBin | lik_ratio | ~. | 50 | null | 1000 | 0.52 | 0.49 | CI |
| count | Fixed:GreedyDOptimal | CountHurdleNegBin | lik_ratio | ~. | 50 | null | 1000 | 0.52 | 0.49 | CI |
| count | Fixed:Optimal@0.2 | CountHurdleNegBin | lik_ratio | ~. | 50 | null | 1000 | 0.53 | 0.49 | CI |
| count | Fixed:Rerandomization@0.2 | CountHurdleNegBin | lik_ratio | ~. | 50 | null | 1000 | 0.5 | 0.47 | CI |
| count | SeqOneByOne:iBCRD | CountHurdleNegBin | lik_ratio | ~. | 50 | null | 1000 | 0.5 | 0.48 | CI |
| count | SeqOneByOne:Urn | CountHurdleNegBin | lik_ratio | ~. | 50 | null | 1000 | 0.52 | 0.5 | CI |
| count | Fixed:MatchingGreedyPairSwitching | CountHurdleNegBin | lik_ratio | ~. | 52 | null | 1000 | 0.51 | 0.48 | CI |
| count | Fixed:Bernoulli | CountHurdleNegBin | lik_ratio | ~. | 200 | null | 1000 | 0.51 | 0.48 | CI |
| count | Fixed:Bernoulli@0.2 | CountHurdleNegBin | lik_ratio | ~. | 200 | null | 1000 | 0.5 | 0.48 | CI |
| count | Fixed:BinaryMatch | CountHurdleNegBin | lik_ratio | ~. | 200 | null | 1000 | 0.52 | 0.5 | CI |
| count | Fixed:Blocking | CountHurdleNegBin | lik_ratio | ~. | 200 | null | 1000 | 0.52 | 0.5 | CI |
| count | Fixed:Greedy | CountHurdleNegBin | lik_ratio | ~. | 200 | null | 1000 | 0.49 | 0.47 | p-value and CI |
| count | Fixed:Greedy@0.2 | CountHurdleNegBin | lik_ratio | ~. | 200 | null | 1000 | 0.49 | 0.47 | p-value and CI |
| count | Fixed:GreedyDOptimal@0.2 | CountHurdleNegBin | lik_ratio | ~. | 200 | null | 1000 | 0.49 | 0.47 | p-value and CI |
| count | Fixed:GreedyDOptimal | CountHurdleNegBin | lik_ratio | ~. | 200 | null | 1000 | 0.49 | 0.47 | p-value and CI |
| count | Fixed:iBCRD | CountHurdleNegBin | lik_ratio | ~. | 200 | null | 1000 | 0.52 | 0.5 | CI |
| count | Fixed:MatchingGreedyPairSwitching | CountHurdleNegBin | lik_ratio | ~. | 200 | null | 1000 | 0.5 | 0.48 | CI |
| count | Fixed:Optimal@0.2 | CountHurdleNegBin | lik_ratio | ~. | 200 | null | 1000 | 0.49 | 0.48 | p-value and CI |
| count | Fixed:OptimalBlocks | CountHurdleNegBin | lik_ratio | ~. | 200 | null | 1000 | 0.51 | 0.48 | CI |
| count | Fixed:OptimalBlocks@0.2 | CountHurdleNegBin | lik_ratio | ~. | 200 | null | 1000 | 0.52 | 0.49 | CI |
| count | Fixed:Rerandomization | CountHurdleNegBin | lik_ratio | ~. | 200 | null | 1000 | 0.53 | 0.5 | CI |
| count | Fixed:Rerandomization@0.2 | CountHurdleNegBin | lik_ratio | ~. | 200 | null | 1000 | 0.52 | 0.49 | CI |
| count | SeqOneByOne:Atkinson | CountHurdleNegBin | lik_ratio | ~. | 200 | null | 1000 | 0.51 | 0.5 | CI |
| count | SeqOneByOne:Bernoulli | CountHurdleNegBin | lik_ratio | ~. | 200 | null | 1000 | 0.49 | 0.47 | p-value and CI |
| count | SeqOneByOne:Bernoulli@0.2 | CountHurdleNegBin | lik_ratio | ~. | 200 | null | 1000 | 0.5 | 0.48 | CI |
| count | SeqOneByOne:Efron | CountHurdleNegBin | lik_ratio | ~. | 200 | null | 1000 | 0.51 | 0.49 | CI |
| count | SeqOneByOne:iBCRD | CountHurdleNegBin | lik_ratio | ~. | 200 | null | 1000 | 0.49 | 0.48 | p-value and CI |
| count | SeqOneByOne:iBCRD@0.2 | CountHurdleNegBin | lik_ratio | ~. | 200 | null | 1000 | 0.52 | 0.49 | CI |
| count | SeqOneByOne:KK14 | CountHurdleNegBin | lik_ratio | ~. | 200 | null | 1000 | 0.52 | 0.5 | CI |
| count | SeqOneByOne:KK21 | CountHurdleNegBin | lik_ratio | ~. | 200 | null | 1000 | 0.5 | 0.48 | CI |
| count | SeqOneByOne:KK21stepwise | CountHurdleNegBin | lik_ratio | ~. | 200 | null | 1000 | 0.51 | 0.49 | CI |
| count | SeqOneByOne:PocockSimon | CountHurdleNegBin | lik_ratio | ~. | 200 | null | 1000 | 0.5 | 0.49 | CI |
| count | SeqOneByOne:RandomBlockSize | CountHurdleNegBin | lik_ratio | ~. | 200 | null | 1000 | 0.5 | 0.48 | CI |
| count | SeqOneByOne:RandomBlockSize@0.2 | CountHurdleNegBin | lik_ratio | ~. | 200 | null | 1000 | 0.52 | 0.49 | CI |
| count | SeqOneByOne:SPBR@0.2 | CountHurdleNegBin | lik_ratio | ~. | 200 | null | 1000 | 0.51 | 0.49 | CI |
| count | SeqOneByOne:SPBR | CountHurdleNegBin | lik_ratio | ~. | 200 | null | 1000 | 0.49 | 0.48 | p-value and CI |
| count | SeqOneByOne:Urn | CountHurdleNegBin | lik_ratio | ~. | 200 | null | 1000 | 0.51 | 0.49 | CI |
| count | SeqOneByOne:Atkinson | CountHurdleNegBin | lik_ratio | ~. | 1000 | null | 1000 | 0.52 | 0.49 | CI |
| count | SeqOneByOne:Bernoulli@0.2 | CountHurdleNegBin | lik_ratio | ~. | 1000 | null | 1000 | 0.51 | 0.5 | CI |
| count | SeqOneByOne:iBCRD@0.2 | CountHurdleNegBin | lik_ratio | ~. | 1000 | null | 1000 | 0.51 | 0.5 | CI |
| count | SeqOneByOne:PocockSimon | CountHurdleNegBin | lik_ratio | ~. | 1000 | null | 1000 | 0.51 | 0.5 | CI |
| count | Fixed:Bernoulli | CountHurdleNegBin | score | ~. | 50 | null | 1000 | 0.51 | 0.5 | CI |
| count | Fixed:Bernoulli@0.2 | CountHurdleNegBin | score | ~. | 50 | null | 1000 | 0.5 | 0.5 | p-value |
| count | Fixed:Greedy | CountHurdleNegBin | score | ~. | 50 | null | 1000 | 0.49 | 0.49 | p-value and CI |
| count | Fixed:GreedyDOptimal | CountHurdleNegBin | score | ~. | 50 | null | 1000 | 0.49 | 0.49 | p-value and CI |
| count | Fixed:iBCRD@0.2 | CountHurdleNegBin | score | ~. | 50 | null | 1000 | 0.5 | 0.51 | p-value |
| count | Fixed:Optimal@0.2 | CountHurdleNegBin | score | ~. | 50 | null | 1000 | 0.49 | 0.49 | p-value and CI |
| count | Fixed:Rerandomization@0.2 | CountHurdleNegBin | score | ~. | 50 | null | 1000 | 0.47 | 0.47 | p-value and CI |
| count | SeqOneByOne:iBCRD | CountHurdleNegBin | score | ~. | 50 | null | 1000 | 0.48 | 0.48 | p-value and CI |
| count | SeqOneByOne:SPBR@0.2 | CountHurdleNegBin | score | ~. | 50 | null | 1000 | 0.48 | 0.5 | p-value |
| count | SeqOneByOne:Urn | CountHurdleNegBin | score | ~. | 50 | null | 1000 | 0.5 | 0.5 | CI |
| count | Fixed:MatchingGreedyPairSwitching | CountHurdleNegBin | score | ~. | 52 | null | 1000 | 0.48 | 0.48 | p-value and CI |
| count | Fixed:Bernoulli | CountHurdleNegBin | score | ~. | 200 | null | 1000 | 0.47 | 0.48 | p-value and CI |
| count | Fixed:Bernoulli@0.2 | CountHurdleNegBin | score | ~. | 200 | null | 1000 | 0.47 | 0.48 | p-value and CI |
| count | Fixed:BinaryMatch | CountHurdleNegBin | score | ~. | 200 | null | 1000 | 0.49 | 0.5 | p-value and CI |
| count | Fixed:Blocking | CountHurdleNegBin | score | ~. | 200 | null | 1000 | 0.49 | 0.5 | p-value and CI |
| count | Fixed:Blocking@0.2 | CountHurdleNegBin | score | ~. | 200 | null | 1000 | 0.49 | 0.5 | p-value |
| count | Fixed:Greedy | CountHurdleNegBin | score | ~. | 200 | null | 1000 | 0.47 | 0.47 | p-value and CI |
| count | Fixed:Greedy@0.2 | CountHurdleNegBin | score | ~. | 200 | null | 1000 | 0.45 | 0.47 | p-value and CI |
| count | Fixed:GreedyDOptimal@0.2 | CountHurdleNegBin | score | ~. | 200 | null | 1000 | 0.45 | 0.47 | p-value and CI |
| count | Fixed:GreedyDOptimal | CountHurdleNegBin | score | ~. | 200 | null | 1000 | 0.47 | 0.47 | p-value and CI |
| count | Fixed:iBCRD | CountHurdleNegBin | score | ~. | 200 | null | 1000 | 0.49 | 0.5 | p-value and CI |
| count | Fixed:iBCRD@0.2 | CountHurdleNegBin | score | ~. | 200 | null | 1000 | 0.49 | 0.5 | p-value |
| count | Fixed:MatchingGreedyPairSwitching | CountHurdleNegBin | score | ~. | 200 | null | 1000 | 0.47 | 0.48 | p-value and CI |
| count | Fixed:Optimal@0.2 | CountHurdleNegBin | score | ~. | 200 | null | 1000 | 0.46 | 0.48 | p-value and CI |
| count | Fixed:Optimal | CountHurdleNegBin | score | ~. | 200 | null | 1000 | 0.5 | 0.5 | p-value |
| count | Fixed:OptimalBlocks | CountHurdleNegBin | score | ~. | 200 | null | 1000 | 0.48 | 0.48 | p-value and CI |
| count | Fixed:OptimalBlocks@0.2 | CountHurdleNegBin | score | ~. | 200 | null | 1000 | 0.48 | 0.49 | p-value and CI |
| count | Fixed:Rerandomization | CountHurdleNegBin | score | ~. | 200 | null | 1000 | 0.5 | 0.5 | p-value and CI |
| count | Fixed:Rerandomization@0.2 | CountHurdleNegBin | score | ~. | 200 | null | 1000 | 0.46 | 0.49 | p-value and CI |
| count | SeqOneByOne:Atkinson | CountHurdleNegBin | score | ~. | 200 | null | 1000 | 0.48 | 0.5 | p-value and CI |
| count | SeqOneByOne:Bernoulli | CountHurdleNegBin | score | ~. | 200 | null | 1000 | 0.47 | 0.47 | p-value and CI |
| count | SeqOneByOne:Bernoulli@0.2 | CountHurdleNegBin | score | ~. | 200 | null | 1000 | 0.47 | 0.48 | p-value and CI |
| count | SeqOneByOne:Efron | CountHurdleNegBin | score | ~. | 200 | null | 1000 | 0.48 | 0.49 | p-value and CI |
| count | SeqOneByOne:iBCRD | CountHurdleNegBin | score | ~. | 200 | null | 1000 | 0.47 | 0.48 | p-value and CI |
| count | SeqOneByOne:iBCRD@0.2 | CountHurdleNegBin | score | ~. | 200 | null | 1000 | 0.49 | 0.49 | p-value and CI |
| count | SeqOneByOne:KK14 | CountHurdleNegBin | score | ~. | 200 | null | 1000 | 0.49 | 0.5 | p-value and CI |
| count | SeqOneByOne:KK21 | CountHurdleNegBin | score | ~. | 200 | null | 1000 | 0.48 | 0.48 | p-value and CI |
| count | SeqOneByOne:KK21stepwise | CountHurdleNegBin | score | ~. | 200 | null | 1000 | 0.47 | 0.49 | p-value and CI |
| count | SeqOneByOne:PocockSimon | CountHurdleNegBin | score | ~. | 200 | null | 1000 | 0.48 | 0.49 | p-value and CI |
| count | SeqOneByOne:RandomBlockSize | CountHurdleNegBin | score | ~. | 200 | null | 1000 | 0.48 | 0.48 | p-value and CI |
| count | SeqOneByOne:RandomBlockSize@0.2 | CountHurdleNegBin | score | ~. | 200 | null | 1000 | 0.48 | 0.49 | p-value and CI |
| count | SeqOneByOne:SPBR@0.2 | CountHurdleNegBin | score | ~. | 200 | null | 1000 | 0.47 | 0.49 | p-value and CI |
| count | SeqOneByOne:SPBR | CountHurdleNegBin | score | ~. | 200 | null | 1000 | 0.46 | 0.48 | p-value and CI |
| count | SeqOneByOne:Urn | CountHurdleNegBin | score | ~. | 200 | null | 1000 | 0.49 | 0.49 | p-value and CI |
| count | Fixed:Blocking | CountHurdleNegBin | score | ~. | 1000 | null | 1000 | 0.5 | 0.51 | p-value |
| count | Fixed:Blocking@0.2 | CountHurdleNegBin | score | ~. | 1000 | null | 1000 | 0.49 | 0.5 | p-value |
| count | Fixed:Optimal | CountHurdleNegBin | score | ~. | 1000 | null | 1000 | 0.5 | 0.51 | p-value |
| count | Fixed:Optimal@0.2 | CountHurdleNegBin | score | ~. | 1000 | null | 1000 | 0.5 | 0.5 | p-value |
| count | Fixed:OptimalBlocks | CountHurdleNegBin | score | ~. | 1000 | null | 1000 | 0.49 | 0.51 | p-value |
| count | Fixed:OptimalBlocks@0.2 | CountHurdleNegBin | score | ~. | 1000 | null | 1000 | 0.49 | 0.51 | p-value |
| count | SeqOneByOne:Atkinson | CountHurdleNegBin | score | ~. | 1000 | null | 1000 | 0.5 | 0.49 | CI |
| count | SeqOneByOne:Bernoulli@0.2 | CountHurdleNegBin | score | ~. | 1000 | null | 1000 | 0.48 | 0.5 | p-value and CI |
| count | SeqOneByOne:iBCRD@0.2 | CountHurdleNegBin | score | ~. | 1000 | null | 1000 | 0.5 | 0.5 | p-value and CI |
| count | SeqOneByOne:PocockSimon | CountHurdleNegBin | score | ~. | 1000 | null | 1000 | 0.48 | 0.5 | p-value and CI |
| count | SeqOneByOne:RandomBlockSize@0.2 | CountHurdleNegBin | score | ~. | 1000 | null | 1000 | 0.49 | 0.5 | p-value |
| count | Fixed:Greedy | CountHurdleNegBin | wald | ~. | 200 | null | 1000 | 0.5 | 0.5 | p-value and CI |
| count | Fixed:Greedy@0.2 | CountHurdleNegBin | wald | ~. | 200 | null | 1000 | 0.5 | 0.5 | p-value and CI |
| count | Fixed:GreedyDOptimal@0.2 | CountHurdleNegBin | wald | ~. | 200 | null | 1000 | 0.5 | 0.5 | p-value and CI |
| count | Fixed:GreedyDOptimal | CountHurdleNegBin | wald | ~. | 200 | null | 1000 | 0.5 | 0.5 | p-value and CI |
| count | Fixed:BinaryMatch | CountKKCondPoissonOneLik | wald | ~. | 50 | null | 1000 | 0 | 0 | p-value and CI |
| count | Fixed:BinaryMatch | CountKKCondPoissonOneLik | wald | ~. | 200 | null | 1000 | 0 | 0 | p-value and CI |
| count | Fixed:BinaryMatch | CountKKCondPoissonOneLik | wald | ~. | 1000 | null | 1000 | 0 | 0 | p-value and CI |
| count | Fixed:BinaryMatch | CountKKCondPoissonOneLik | wald | ~1 | 50 | null | 1000 | 0 | 0 | p-value and CI |
| count | Fixed:BinaryMatch | CountKKCondPoissonOneLik | wald | ~1 | 200 | null | 1000 | 0 | 0 | p-value and CI |
| count | Fixed:BinaryMatch | CountKKCondPoissonOneLik | wald | ~1 | 1000 | null | 1000 | 0 | 0 | p-value and CI |
| survival | real:cgd:DesignFixedBlocking | SurvivalCoxPHRegr | lik_ratio | ~. | 128 | real_null | 500 | 1 | 0 | CI |
| survival | real:cgd:DesignFixedBlocking | SurvivalCoxPHRegr | score | ~. | 128 | real_null | 500 | 1 | 0 | CI |
| survival | real:cgd:DesignFixedBlocking | SurvivalDepCensTransformRegr | gradient | ~1 | 128 | real_null | 500 | 0.47 | 0.47 | p-value and CI |
| survival | real:cgd:DesignFixedBlocking | SurvivalDepCensTransformRegr | lik_ratio | ~1 | 128 | real_null | 500 | 0.46 | 0.47 | p-value and CI |
| survival | real:cgd:DesignFixedBlocking | SurvivalDepCensTransformRegr | score | ~1 | 128 | real_null | 500 | 0.47 | 0.47 | p-value and CI |
| survival | real:cgd:DesignFixedBlocking | SurvivalDepCensTransformRegr | wald | ~. | 128 | real_null | 500 | 0 | 0 | p-value and CI |
| survival | Fixed:Bernoulli | SurvivalDepCensTransformRegr | wald | ~. | 50 | null | 1000 | 0.33 | 0.33 | p-value and CI |
| survival | Fixed:Bernoulli@0.2 | SurvivalDepCensTransformRegr | wald | ~. | 50 | null | 1000 | 0.38 | 0.38 | p-value and CI |
| survival | Fixed:BinaryMatch | SurvivalDepCensTransformRegr | wald | ~. | 50 | null | 1000 | 0.34 | 0.34 | p-value and CI |
| survival | Fixed:Blocking | SurvivalDepCensTransformRegr | wald | ~. | 50 | null | 1000 | 0.35 | 0.35 | p-value and CI |
| survival | Fixed:Blocking@0.2 | SurvivalDepCensTransformRegr | wald | ~. | 50 | null | 1000 | 0.34 | 0.34 | p-value and CI |
| survival | Fixed:Greedy | SurvivalDepCensTransformRegr | wald | ~. | 50 | null | 1000 | 0.34 | 0.34 | p-value and CI |
| survival | Fixed:GreedyDOptimal | SurvivalDepCensTransformRegr | wald | ~. | 50 | null | 1000 | 0.34 | 0.34 | p-value and CI |
| survival | Fixed:GreedyDOptimal@0.2 | SurvivalDepCensTransformRegr | wald | ~. | 50 | null | 1000 | 0.36 | 0.36 | p-value and CI |
| survival | Fixed:iBCRD | SurvivalDepCensTransformRegr | wald | ~. | 50 | null | 1000 | 0.34 | 0.34 | p-value and CI |
| survival | Fixed:iBCRD@0.2 | SurvivalDepCensTransformRegr | wald | ~. | 50 | null | 1000 | 0.36 | 0.36 | p-value and CI |
| survival | Fixed:Optimal | SurvivalDepCensTransformRegr | wald | ~. | 50 | null | 1000 | 0.34 | 0.34 | p-value and CI |
| survival | Fixed:OptimalBlocks@0.2 | SurvivalDepCensTransformRegr | wald | ~. | 50 | null | 1000 | 0.36 | 0.36 | p-value and CI |
| survival | Fixed:Rerandomization | SurvivalDepCensTransformRegr | wald | ~. | 50 | null | 1000 | 0.35 | 0.35 | p-value and CI |
| survival | Fixed:Rerandomization@0.2 | SurvivalDepCensTransformRegr | wald | ~. | 50 | null | 1000 | 0.33 | 0.33 | p-value and CI |
| survival | SeqOneByOne:Bernoulli@0.2 | SurvivalDepCensTransformRegr | wald | ~. | 50 | null | 1000 | 0.4 | 0.4 | p-value and CI |
| survival | SeqOneByOne:SPBR@0.2 | SurvivalDepCensTransformRegr | wald | ~. | 50 | null | 1000 | 0.38 | 0.38 | p-value and CI |
| survival | Fixed:MatchingGreedyPairSwitching | SurvivalDepCensTransformRegr | wald | ~. | 52 | null | 1000 | 0.34 | 0.34 | p-value and CI |
| survival | real:cgd:DesignFixedBlocking | SurvivalDepCensTransformRegr | wald | ~1 | 128 | real_null | 500 | 0.022 | 0.022 | p-value and CI |
| survival | real:cgd:DesignFixedBlocking | SurvivalKMDiff | rand | ~. | 128 | real_null | 500 | 0.008 |  | p-value |
| survival | real:cgd:DesignFixedBlocking | SurvivalKMDiff | rand | ~1 | 128 | real_null | 500 | 0.008 |  | p-value |
| survival | real:cgd:DesignFixedBlocking | SurvivalKMDiff | wald | ~. | 128 | real_null | 500 | 0 | 0 | p-value and CI |
| survival | Fixed:Blocking | SurvivalKMDiff | wald | ~. | 50 | null | 1000 | 0.23 | 0.23 | p-value and CI |
| survival | Fixed:Optimal@0.2 | SurvivalKMDiff | wald | ~. | 50 | null | 1000 | 0 | 0 | p-value and CI |
| survival | Fixed:OptimalBlocks | SurvivalKMDiff | wald | ~. | 50 | null | 1000 | 0.23 | 0.23 | p-value and CI |
| survival | SeqOneByOne:Efron | SurvivalKMDiff | wald | ~. | 50 | null | 1000 | 0.24 | 0.24 | p-value and CI |
| survival | SeqOneByOne:iBCRD | SurvivalKMDiff | wald | ~. | 50 | null | 1000 | 0.24 | 0.24 | p-value and CI |
| survival | SeqOneByOne:iBCRD@0.2 | SurvivalKMDiff | wald | ~. | 50 | null | 1000 | 0 | 0 | p-value and CI |
| survival | SeqOneByOne:KK14 | SurvivalKMDiff | wald | ~. | 50 | null | 1000 | 0.22 | 0.22 | p-value and CI |
| survival | SeqOneByOne:KK21 | SurvivalKMDiff | wald | ~. | 50 | null | 1000 | 0.22 | 0.22 | p-value and CI |
| survival | SeqOneByOne:KK21stepwise | SurvivalKMDiff | wald | ~. | 50 | null | 1000 | 0.22 | 0.22 | p-value and CI |
| survival | SeqOneByOne:PocockSimon | SurvivalKMDiff | wald | ~. | 50 | null | 1000 | 0.24 | 0.24 | p-value and CI |
| survival | SeqOneByOne:RandomBlockSize | SurvivalKMDiff | wald | ~. | 50 | null | 1000 | 0.22 | 0.22 | p-value and CI |
| survival | SeqOneByOne:RandomBlockSize@0.2 | SurvivalKMDiff | wald | ~. | 50 | null | 1000 | 0 | 0 | p-value and CI |
| survival | SeqOneByOne:SPBR | SurvivalKMDiff | wald | ~. | 50 | null | 1000 | 0.23 | 0.23 | p-value and CI |
| survival | SeqOneByOne:Urn | SurvivalKMDiff | wald | ~. | 50 | null | 1000 | 0.22 | 0.22 | p-value and CI |
| survival | Fixed:MatchingGreedyPairSwitching | SurvivalKMDiff | wald | ~. | 52 | null | 1000 | 0.26 | 0.26 | p-value and CI |
| survival | real:cgd:DesignFixedBlocking | SurvivalKMDiff | wald | ~1 | 128 | real_null | 500 | 0 | 0 | p-value and CI |
| survival | Fixed:Blocking | SurvivalKMDiff | wald | ~1 | 50 | null | 1000 | 0.23 | 0.23 | p-value and CI |
| survival | Fixed:Optimal@0.2 | SurvivalKMDiff | wald | ~1 | 50 | null | 1000 | 0 | 0 | p-value and CI |
| survival | Fixed:OptimalBlocks | SurvivalKMDiff | wald | ~1 | 50 | null | 1000 | 0.23 | 0.23 | p-value and CI |
| survival | SeqOneByOne:Efron | SurvivalKMDiff | wald | ~1 | 50 | null | 1000 | 0.24 | 0.24 | p-value and CI |
| survival | SeqOneByOne:iBCRD | SurvivalKMDiff | wald | ~1 | 50 | null | 1000 | 0.24 | 0.24 | p-value and CI |
| survival | SeqOneByOne:iBCRD@0.2 | SurvivalKMDiff | wald | ~1 | 50 | null | 1000 | 0 | 0 | p-value and CI |
| survival | SeqOneByOne:KK14 | SurvivalKMDiff | wald | ~1 | 50 | null | 1000 | 0.22 | 0.22 | p-value and CI |
| survival | SeqOneByOne:KK21 | SurvivalKMDiff | wald | ~1 | 50 | null | 1000 | 0.22 | 0.22 | p-value and CI |
| survival | SeqOneByOne:KK21stepwise | SurvivalKMDiff | wald | ~1 | 50 | null | 1000 | 0.22 | 0.22 | p-value and CI |
| survival | SeqOneByOne:PocockSimon | SurvivalKMDiff | wald | ~1 | 50 | null | 1000 | 0.24 | 0.24 | p-value and CI |
| survival | SeqOneByOne:RandomBlockSize | SurvivalKMDiff | wald | ~1 | 50 | null | 1000 | 0.22 | 0.22 | p-value and CI |
| survival | SeqOneByOne:RandomBlockSize@0.2 | SurvivalKMDiff | wald | ~1 | 50 | null | 1000 | 0 | 0 | p-value and CI |
| survival | SeqOneByOne:SPBR | SurvivalKMDiff | wald | ~1 | 50 | null | 1000 | 0.23 | 0.23 | p-value and CI |
| survival | SeqOneByOne:Urn | SurvivalKMDiff | wald | ~1 | 50 | null | 1000 | 0.22 | 0.22 | p-value and CI |
| survival | Fixed:MatchingGreedyPairSwitching | SurvivalKMDiff | wald | ~1 | 52 | null | 1000 | 0.26 | 0.26 | p-value and CI |
| ordinal | real:strep_tb:DesignFixedBernoulli | OrdinalJonckheereTerpstraTest | exact | ~. | 107 | real_null | 500 | 0 | 0 | p-value and CI |
| ordinal | real:strep_tb:DesignFixedBernoulli | OrdinalJonckheereTerpstraTest | exact | ~1 | 107 | real_null | 500 | 0 | 0 | p-value and CI |
| ordinal | real:strep_tb:DesignFixedBernoulli | OrdinalOrderedProbitRegr | lik_ratio | ~. | 107 | real_null | 500 | 1 | 0 | CI |
| ordinal | real:strep_tb:DesignFixedBernoulli | OrdinalOrderedProbitRegr | wald | ~. | 107 | real_null | 500 | 0 | 0 | p-value and CI |
| ordinal | real:strep_tb:DesignFixedBernoulli | OrdinalPropOddsRegr | lik_ratio | ~. | 107 | real_null | 500 | 1 | 0 | CI |
| ordinal | real:strep_tb:DesignFixedBernoulli | OrdinalPropOddsRegr | wald | ~. | 107 | real_null | 500 | 0 | 0 | p-value and CI |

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

### Fit warnings (reported, not gated)

24611 of 24611 cell(s) recorded their warnings; 4972 raised at least one (`warnings_summary.csv`, counts of rows per kind: refusal, covariate_dropped, procedure_fallback, boundary, nonconvergence, unavailable, other). Cells where a model-changing kind (covariate_dropped, boundary, nonconvergence) occurs in more than 0.05 of the rows: **2526**.

| response | design | class | procedure | formula | n | effect | model-changing (rows / replicates) |
|---|---|---|---|---|---|---|---|
| continuous | SeqOneByOne:Bernoulli@0.2 | ContinLin | gradient | ~. | 50 | null | boundary (61/1000) |
| continuous | SeqOneByOne:Bernoulli@0.2 | ContinLin | lik_ratio | ~. | 50 | null | boundary (61/1000) |
| continuous | SeqOneByOne:Bernoulli@0.2 | ContinLin | rand | ~. | 50 | null | boundary (61/1000) |
| continuous | SeqOneByOne:Bernoulli@0.2 | ContinLin | score | ~. | 50 | null | boundary (61/1000) |
| continuous | SeqOneByOne:Bernoulli@0.2 | ContinLin | wald | ~. | 50 | null | boundary (61/1000) |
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
| incidence | real:indo_rct:DesignFixedBernoulli | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 602 | real_null | covariate_dropped (39/500); boundary (500/500) |
| incidence | Fixed:Bernoulli | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 50 | null | boundary (761/1000) |
| incidence | Fixed:Bernoulli@0.2 | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 50 | null | boundary (784/1000) |
| incidence | Fixed:BinaryMatch | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 50 | null | boundary (772/1000) |
| incidence | Fixed:Blocking | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 50 | null | boundary (769/1000) |
| incidence | Fixed:Blocking@0.2 | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 50 | null | boundary (780/1000) |
| incidence | Fixed:Greedy | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 50 | null | boundary (772/1000) |
| incidence | Fixed:Greedy@0.2 | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 50 | null | boundary (764/1000) |
| incidence | Fixed:GreedyDOptimal | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 50 | null | boundary (772/1000) |
| incidence | Fixed:GreedyDOptimal@0.2 | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 50 | null | boundary (764/1000) |
| incidence | Fixed:iBCRD | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 50 | null | boundary (774/1000) |
| incidence | Fixed:iBCRD@0.2 | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 50 | null | boundary (771/1000) |
| incidence | Fixed:Optimal | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 50 | null | boundary (768/1000) |
| incidence | Fixed:Optimal@0.2 | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 50 | null | boundary (764/1000) |
| incidence | Fixed:OptimalBlocks | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 50 | null | boundary (764/1000) |
| incidence | Fixed:OptimalBlocks@0.2 | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 50 | null | boundary (780/1000) |
| incidence | Fixed:Rerandomization | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 50 | null | boundary (772/1000) |
| incidence | Fixed:Rerandomization@0.2 | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 50 | null | boundary (775/1000) |
| incidence | SeqOneByOne:Atkinson | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 50 | null | boundary (776/1000) |
| incidence | SeqOneByOne:Bernoulli | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 50 | null | boundary (755/1000) |
| incidence | SeqOneByOne:Bernoulli@0.2 | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 50 | null | boundary (791/1000) |
| incidence | SeqOneByOne:Efron | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 50 | null | boundary (752/1000) |
| incidence | SeqOneByOne:iBCRD | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 50 | null | boundary (775/1000) |
| incidence | SeqOneByOne:iBCRD@0.2 | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 50 | null | boundary (782/1000) |
| incidence | SeqOneByOne:KK14 | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 50 | null | boundary (762/1000) |
| incidence | SeqOneByOne:KK21 | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 50 | null | boundary (769/1000) |
| incidence | SeqOneByOne:KK21stepwise | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 50 | null | boundary (750/1000) |
| incidence | SeqOneByOne:PocockSimon | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 50 | null | boundary (755/1000) |
| incidence | SeqOneByOne:RandomBlockSize | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 50 | null | boundary (760/1000) |
| incidence | SeqOneByOne:RandomBlockSize@0.2 | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 50 | null | boundary (779/1000) |
| incidence | SeqOneByOne:SPBR | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 50 | null | boundary (771/1000) |
| incidence | SeqOneByOne:SPBR@0.2 | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 50 | null | boundary (788/1000) |
| incidence | SeqOneByOne:Urn | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 50 | null | boundary (759/1000) |
| incidence | Fixed:MatchingGreedyPairSwitching | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 52 | null | boundary (720/1000) |
| incidence | Fixed:Bernoulli | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 200 | null | boundary (202/1000) |
| incidence | Fixed:Bernoulli@0.2 | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 200 | null | boundary (210/1000) |
| incidence | Fixed:BinaryMatch | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 200 | null | boundary (188/1000) |
| incidence | Fixed:Blocking | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 200 | null | boundary (188/1000) |
| incidence | Fixed:Blocking@0.2 | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 200 | null | boundary (197/1000) |
| incidence | Fixed:Greedy | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 200 | null | boundary (193/1000) |
| incidence | Fixed:Greedy@0.2 | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 200 | null | boundary (220/1000) |
| incidence | Fixed:GreedyDOptimal | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 200 | null | boundary (193/1000) |
| incidence | Fixed:GreedyDOptimal@0.2 | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 200 | null | boundary (219/1000) |
| incidence | Fixed:iBCRD | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 200 | null | boundary (186/1000) |
| incidence | Fixed:iBCRD@0.2 | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 200 | null | boundary (191/1000) |
| incidence | Fixed:MatchingGreedyPairSwitching | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 200 | null | boundary (193/1000) |
| incidence | Fixed:Optimal | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 200 | null | boundary (193/1000) |
| incidence | Fixed:Optimal@0.2 | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 200 | null | boundary (197/1000) |
| incidence | Fixed:OptimalBlocks | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 200 | null | boundary (182/1000) |
| incidence | Fixed:OptimalBlocks@0.2 | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 200 | null | boundary (212/1000) |
| incidence | Fixed:Rerandomization | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 200 | null | boundary (180/1000) |
| incidence | Fixed:Rerandomization@0.2 | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 200 | null | boundary (188/1000) |
| incidence | SeqOneByOne:Atkinson | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 200 | null | boundary (177/1000) |
| incidence | SeqOneByOne:Bernoulli | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 200 | null | boundary (195/1000) |
| incidence | SeqOneByOne:Bernoulli@0.2 | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 200 | null | boundary (201/1000) |
| incidence | SeqOneByOne:Efron | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 200 | null | boundary (189/1000) |
| incidence | SeqOneByOne:iBCRD | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 200 | null | boundary (188/1000) |
| incidence | SeqOneByOne:iBCRD@0.2 | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 200 | null | boundary (210/1000) |
| incidence | SeqOneByOne:KK14 | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 200 | null | boundary (184/1000) |
| incidence | SeqOneByOne:KK21 | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 200 | null | boundary (198/1000) |
| incidence | SeqOneByOne:KK21stepwise | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 200 | null | boundary (196/1000) |
| incidence | SeqOneByOne:PocockSimon | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 200 | null | boundary (201/1000) |
| incidence | SeqOneByOne:RandomBlockSize | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 200 | null | boundary (204/1000) |
| incidence | SeqOneByOne:RandomBlockSize@0.2 | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 200 | null | boundary (203/1000) |
| incidence | SeqOneByOne:SPBR | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 200 | null | boundary (200/1000) |
| incidence | SeqOneByOne:SPBR@0.2 | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 200 | null | boundary (194/1000) |
| incidence | SeqOneByOne:Urn | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 200 | null | boundary (183/1000) |
| incidence | real:indo_rct:DesignFixedBernoulli | IncidBinomialIdentityRiskDiff | score | ~. | 602 | real_null | covariate_dropped (39/500); boundary (500/500) |
| incidence | Fixed:Bernoulli | IncidBinomialIdentityRiskDiff | score | ~. | 50 | null | boundary (761/1000) |
| incidence | Fixed:Bernoulli@0.2 | IncidBinomialIdentityRiskDiff | score | ~. | 50 | null | boundary (784/1000) |
| incidence | Fixed:BinaryMatch | IncidBinomialIdentityRiskDiff | score | ~. | 50 | null | boundary (772/1000) |
| incidence | Fixed:Blocking | IncidBinomialIdentityRiskDiff | score | ~. | 50 | null | boundary (769/1000) |
| incidence | Fixed:Blocking@0.2 | IncidBinomialIdentityRiskDiff | score | ~. | 50 | null | boundary (780/1000) |
| incidence | Fixed:Greedy | IncidBinomialIdentityRiskDiff | score | ~. | 50 | null | boundary (772/1000) |
| incidence | Fixed:Greedy@0.2 | IncidBinomialIdentityRiskDiff | score | ~. | 50 | null | boundary (764/1000) |
| incidence | Fixed:GreedyDOptimal | IncidBinomialIdentityRiskDiff | score | ~. | 50 | null | boundary (772/1000) |
| incidence | Fixed:GreedyDOptimal@0.2 | IncidBinomialIdentityRiskDiff | score | ~. | 50 | null | boundary (764/1000) |
| incidence | Fixed:iBCRD | IncidBinomialIdentityRiskDiff | score | ~. | 50 | null | boundary (774/1000) |
| incidence | Fixed:iBCRD@0.2 | IncidBinomialIdentityRiskDiff | score | ~. | 50 | null | boundary (771/1000) |
| incidence | Fixed:Optimal | IncidBinomialIdentityRiskDiff | score | ~. | 50 | null | boundary (768/1000) |
| incidence | Fixed:Optimal@0.2 | IncidBinomialIdentityRiskDiff | score | ~. | 50 | null | boundary (764/1000) |
| incidence | Fixed:OptimalBlocks | IncidBinomialIdentityRiskDiff | score | ~. | 50 | null | boundary (764/1000) |
| incidence | Fixed:OptimalBlocks@0.2 | IncidBinomialIdentityRiskDiff | score | ~. | 50 | null | boundary (780/1000) |
| incidence | Fixed:Rerandomization | IncidBinomialIdentityRiskDiff | score | ~. | 50 | null | boundary (772/1000) |
| incidence | Fixed:Rerandomization@0.2 | IncidBinomialIdentityRiskDiff | score | ~. | 50 | null | boundary (775/1000) |
| incidence | SeqOneByOne:Atkinson | IncidBinomialIdentityRiskDiff | score | ~. | 50 | null | boundary (776/1000) |
| incidence | SeqOneByOne:Bernoulli | IncidBinomialIdentityRiskDiff | score | ~. | 50 | null | boundary (755/1000) |
| incidence | SeqOneByOne:Bernoulli@0.2 | IncidBinomialIdentityRiskDiff | score | ~. | 50 | null | boundary (791/1000) |
| incidence | SeqOneByOne:Efron | IncidBinomialIdentityRiskDiff | score | ~. | 50 | null | boundary (752/1000) |
| incidence | SeqOneByOne:iBCRD | IncidBinomialIdentityRiskDiff | score | ~. | 50 | null | boundary (775/1000) |
| incidence | SeqOneByOne:iBCRD@0.2 | IncidBinomialIdentityRiskDiff | score | ~. | 50 | null | boundary (782/1000) |
| incidence | SeqOneByOne:KK14 | IncidBinomialIdentityRiskDiff | score | ~. | 50 | null | boundary (762/1000) |
| incidence | SeqOneByOne:KK21 | IncidBinomialIdentityRiskDiff | score | ~. | 50 | null | boundary (769/1000) |
| incidence | SeqOneByOne:KK21stepwise | IncidBinomialIdentityRiskDiff | score | ~. | 50 | null | boundary (750/1000) |
| incidence | SeqOneByOne:PocockSimon | IncidBinomialIdentityRiskDiff | score | ~. | 50 | null | boundary (755/1000) |
| incidence | SeqOneByOne:RandomBlockSize | IncidBinomialIdentityRiskDiff | score | ~. | 50 | null | boundary (760/1000) |
| incidence | SeqOneByOne:RandomBlockSize@0.2 | IncidBinomialIdentityRiskDiff | score | ~. | 50 | null | boundary (779/1000) |
| incidence | SeqOneByOne:SPBR | IncidBinomialIdentityRiskDiff | score | ~. | 50 | null | boundary (771/1000) |
| incidence | SeqOneByOne:SPBR@0.2 | IncidBinomialIdentityRiskDiff | score | ~. | 50 | null | boundary (788/1000) |
| incidence | SeqOneByOne:Urn | IncidBinomialIdentityRiskDiff | score | ~. | 50 | null | boundary (759/1000) |
| incidence | Fixed:MatchingGreedyPairSwitching | IncidBinomialIdentityRiskDiff | score | ~. | 52 | null | boundary (720/1000) |
| incidence | Fixed:Bernoulli | IncidBinomialIdentityRiskDiff | score | ~. | 200 | null | boundary (202/1000) |
| incidence | Fixed:Bernoulli@0.2 | IncidBinomialIdentityRiskDiff | score | ~. | 200 | null | boundary (210/1000) |
| incidence | Fixed:BinaryMatch | IncidBinomialIdentityRiskDiff | score | ~. | 200 | null | boundary (188/1000) |
| incidence | Fixed:Blocking | IncidBinomialIdentityRiskDiff | score | ~. | 200 | null | boundary (188/1000) |
| incidence | Fixed:Blocking@0.2 | IncidBinomialIdentityRiskDiff | score | ~. | 200 | null | boundary (197/1000) |
| incidence | Fixed:Greedy | IncidBinomialIdentityRiskDiff | score | ~. | 200 | null | boundary (193/1000) |
| incidence | Fixed:Greedy@0.2 | IncidBinomialIdentityRiskDiff | score | ~. | 200 | null | boundary (220/1000) |
| incidence | Fixed:GreedyDOptimal | IncidBinomialIdentityRiskDiff | score | ~. | 200 | null | boundary (193/1000) |
| incidence | Fixed:GreedyDOptimal@0.2 | IncidBinomialIdentityRiskDiff | score | ~. | 200 | null | boundary (219/1000) |
| incidence | Fixed:iBCRD | IncidBinomialIdentityRiskDiff | score | ~. | 200 | null | boundary (186/1000) |
| incidence | Fixed:iBCRD@0.2 | IncidBinomialIdentityRiskDiff | score | ~. | 200 | null | boundary (191/1000) |
| incidence | Fixed:MatchingGreedyPairSwitching | IncidBinomialIdentityRiskDiff | score | ~. | 200 | null | boundary (193/1000) |
| incidence | Fixed:Optimal | IncidBinomialIdentityRiskDiff | score | ~. | 200 | null | boundary (193/1000) |
| incidence | Fixed:Optimal@0.2 | IncidBinomialIdentityRiskDiff | score | ~. | 200 | null | boundary (197/1000) |
| incidence | Fixed:OptimalBlocks | IncidBinomialIdentityRiskDiff | score | ~. | 200 | null | boundary (182/1000) |
| incidence | Fixed:OptimalBlocks@0.2 | IncidBinomialIdentityRiskDiff | score | ~. | 200 | null | boundary (212/1000) |
| incidence | Fixed:Rerandomization | IncidBinomialIdentityRiskDiff | score | ~. | 200 | null | boundary (180/1000) |
| incidence | Fixed:Rerandomization@0.2 | IncidBinomialIdentityRiskDiff | score | ~. | 200 | null | boundary (188/1000) |
| incidence | SeqOneByOne:Atkinson | IncidBinomialIdentityRiskDiff | score | ~. | 200 | null | boundary (177/1000) |
| incidence | SeqOneByOne:Bernoulli | IncidBinomialIdentityRiskDiff | score | ~. | 200 | null | boundary (195/1000) |
| incidence | SeqOneByOne:Bernoulli@0.2 | IncidBinomialIdentityRiskDiff | score | ~. | 200 | null | boundary (201/1000) |
| incidence | SeqOneByOne:Efron | IncidBinomialIdentityRiskDiff | score | ~. | 200 | null | boundary (189/1000) |
| incidence | SeqOneByOne:iBCRD | IncidBinomialIdentityRiskDiff | score | ~. | 200 | null | boundary (188/1000) |
| incidence | SeqOneByOne:iBCRD@0.2 | IncidBinomialIdentityRiskDiff | score | ~. | 200 | null | boundary (210/1000) |
| incidence | SeqOneByOne:KK14 | IncidBinomialIdentityRiskDiff | score | ~. | 200 | null | boundary (184/1000) |
| incidence | SeqOneByOne:KK21 | IncidBinomialIdentityRiskDiff | score | ~. | 200 | null | boundary (198/1000) |
| incidence | SeqOneByOne:KK21stepwise | IncidBinomialIdentityRiskDiff | score | ~. | 200 | null | boundary (196/1000) |
| incidence | SeqOneByOne:PocockSimon | IncidBinomialIdentityRiskDiff | score | ~. | 200 | null | boundary (201/1000) |
| incidence | SeqOneByOne:RandomBlockSize | IncidBinomialIdentityRiskDiff | score | ~. | 200 | null | boundary (204/1000) |
| incidence | SeqOneByOne:RandomBlockSize@0.2 | IncidBinomialIdentityRiskDiff | score | ~. | 200 | null | boundary (203/1000) |
| incidence | SeqOneByOne:SPBR | IncidBinomialIdentityRiskDiff | score | ~. | 200 | null | boundary (200/1000) |
| incidence | SeqOneByOne:SPBR@0.2 | IncidBinomialIdentityRiskDiff | score | ~. | 200 | null | boundary (194/1000) |
| incidence | SeqOneByOne:Urn | IncidBinomialIdentityRiskDiff | score | ~. | 200 | null | boundary (183/1000) |
| incidence | real:indo_rct:DesignFixedBernoulli | IncidBinomialIdentityRiskDiff | wald | ~. | 602 | real_null | covariate_dropped (39/500); boundary (500/500) |
| incidence | Fixed:Bernoulli | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | boundary (761/1000) |
| incidence | Fixed:Bernoulli@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | boundary (784/1000) |
| incidence | Fixed:BinaryMatch | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | boundary (772/1000) |
| incidence | Fixed:Blocking | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | boundary (769/1000) |
| incidence | Fixed:Blocking@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | boundary (780/1000) |
| incidence | Fixed:Greedy | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | boundary (772/1000) |
| incidence | Fixed:Greedy@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | boundary (764/1000) |
| incidence | Fixed:GreedyDOptimal | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | boundary (772/1000) |
| incidence | Fixed:GreedyDOptimal@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | boundary (764/1000) |
| incidence | Fixed:iBCRD | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | boundary (774/1000) |
| incidence | Fixed:iBCRD@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | boundary (771/1000) |
| incidence | Fixed:Optimal | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | boundary (768/1000) |
| incidence | Fixed:Optimal@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | boundary (764/1000) |
| incidence | Fixed:OptimalBlocks | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | boundary (764/1000) |
| incidence | Fixed:OptimalBlocks@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | boundary (780/1000) |
| incidence | Fixed:Rerandomization | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | boundary (772/1000) |
| incidence | Fixed:Rerandomization@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | boundary (775/1000) |
| incidence | SeqOneByOne:Atkinson | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | boundary (776/1000) |
| incidence | SeqOneByOne:Bernoulli | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | boundary (755/1000) |
| incidence | SeqOneByOne:Bernoulli@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | boundary (791/1000) |
| incidence | SeqOneByOne:Efron | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | boundary (752/1000) |
| incidence | SeqOneByOne:iBCRD | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | boundary (775/1000) |
| incidence | SeqOneByOne:iBCRD@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | boundary (782/1000) |
| incidence | SeqOneByOne:KK14 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | boundary (762/1000) |
| incidence | SeqOneByOne:KK21 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | boundary (769/1000) |
| incidence | SeqOneByOne:KK21stepwise | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | boundary (750/1000) |
| incidence | SeqOneByOne:PocockSimon | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | boundary (755/1000) |
| incidence | SeqOneByOne:RandomBlockSize | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | boundary (760/1000) |
| incidence | SeqOneByOne:RandomBlockSize@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | boundary (779/1000) |
| incidence | SeqOneByOne:SPBR | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | boundary (771/1000) |
| incidence | SeqOneByOne:SPBR@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | boundary (788/1000) |
| incidence | SeqOneByOne:Urn | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | boundary (759/1000) |
| incidence | Fixed:MatchingGreedyPairSwitching | IncidBinomialIdentityRiskDiff | wald | ~. | 52 | null | boundary (720/1000) |
| incidence | Fixed:Bernoulli | IncidBinomialIdentityRiskDiff | wald | ~. | 200 | null | boundary (202/1000) |
| incidence | Fixed:Bernoulli@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 200 | null | boundary (210/1000) |
| incidence | Fixed:BinaryMatch | IncidBinomialIdentityRiskDiff | wald | ~. | 200 | null | boundary (188/1000) |
| incidence | Fixed:Blocking | IncidBinomialIdentityRiskDiff | wald | ~. | 200 | null | boundary (188/1000) |
| incidence | Fixed:Blocking@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 200 | null | boundary (197/1000) |
| incidence | Fixed:Greedy | IncidBinomialIdentityRiskDiff | wald | ~. | 200 | null | boundary (193/1000) |
| incidence | Fixed:Greedy@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 200 | null | boundary (220/1000) |
| incidence | Fixed:GreedyDOptimal | IncidBinomialIdentityRiskDiff | wald | ~. | 200 | null | boundary (193/1000) |
| incidence | Fixed:GreedyDOptimal@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 200 | null | boundary (219/1000) |
| incidence | Fixed:iBCRD | IncidBinomialIdentityRiskDiff | wald | ~. | 200 | null | boundary (186/1000) |
| incidence | Fixed:iBCRD@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 200 | null | boundary (191/1000) |
| incidence | Fixed:MatchingGreedyPairSwitching | IncidBinomialIdentityRiskDiff | wald | ~. | 200 | null | boundary (193/1000) |
| incidence | Fixed:Optimal | IncidBinomialIdentityRiskDiff | wald | ~. | 200 | null | boundary (193/1000) |
| incidence | Fixed:Optimal@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 200 | null | boundary (197/1000) |
| incidence | Fixed:OptimalBlocks | IncidBinomialIdentityRiskDiff | wald | ~. | 200 | null | boundary (182/1000) |
| incidence | Fixed:OptimalBlocks@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 200 | null | boundary (212/1000) |
| incidence | Fixed:Rerandomization | IncidBinomialIdentityRiskDiff | wald | ~. | 200 | null | boundary (180/1000) |
| incidence | Fixed:Rerandomization@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 200 | null | boundary (188/1000) |
| incidence | SeqOneByOne:Atkinson | IncidBinomialIdentityRiskDiff | wald | ~. | 200 | null | boundary (177/1000) |
| incidence | SeqOneByOne:Bernoulli | IncidBinomialIdentityRiskDiff | wald | ~. | 200 | null | boundary (195/1000) |
| incidence | SeqOneByOne:Bernoulli@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 200 | null | boundary (201/1000) |
| incidence | SeqOneByOne:Efron | IncidBinomialIdentityRiskDiff | wald | ~. | 200 | null | boundary (189/1000) |
| incidence | SeqOneByOne:iBCRD | IncidBinomialIdentityRiskDiff | wald | ~. | 200 | null | boundary (188/1000) |
| incidence | SeqOneByOne:iBCRD@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 200 | null | boundary (210/1000) |
| incidence | SeqOneByOne:KK14 | IncidBinomialIdentityRiskDiff | wald | ~. | 200 | null | boundary (184/1000) |
| incidence | SeqOneByOne:KK21 | IncidBinomialIdentityRiskDiff | wald | ~. | 200 | null | boundary (198/1000) |
| incidence | SeqOneByOne:KK21stepwise | IncidBinomialIdentityRiskDiff | wald | ~. | 200 | null | boundary (196/1000) |
| incidence | SeqOneByOne:PocockSimon | IncidBinomialIdentityRiskDiff | wald | ~. | 200 | null | boundary (201/1000) |
| incidence | SeqOneByOne:RandomBlockSize | IncidBinomialIdentityRiskDiff | wald | ~. | 200 | null | boundary (204/1000) |
| incidence | SeqOneByOne:RandomBlockSize@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 200 | null | boundary (203/1000) |
| incidence | SeqOneByOne:SPBR | IncidBinomialIdentityRiskDiff | wald | ~. | 200 | null | boundary (200/1000) |
| incidence | SeqOneByOne:SPBR@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 200 | null | boundary (194/1000) |
| incidence | SeqOneByOne:Urn | IncidBinomialIdentityRiskDiff | wald | ~. | 200 | null | boundary (183/1000) |
| incidence | real:indo_rct:DesignFixedBernoulli | IncidGCompRiskDiff | wald | ~. | 602 | real_null | boundary (500/500) |
| incidence | real:indo_rct:DesignFixedBernoulli | IncidGCompRiskRatio | wald | ~. | 602 | real_null | boundary (500/500) |
| incidence | Fixed:BinaryMatch | IncidKKCondLogitOneLik | gradient | ~. | 50 | null | covariate_dropped (734/1000) |
| incidence | SeqOneByOne:KK14 | IncidKKCondLogitOneLik | gradient | ~. | 50 | null | covariate_dropped (435/1000) |
| incidence | SeqOneByOne:KK21 | IncidKKCondLogitOneLik | gradient | ~. | 50 | null | covariate_dropped (493/1000) |
| incidence | SeqOneByOne:KK21stepwise | IncidKKCondLogitOneLik | gradient | ~. | 50 | null | covariate_dropped (466/1000) |
| incidence | Fixed:BinaryMatch | IncidKKCondLogitOneLik | gradient | ~. | 200 | null | covariate_dropped (479/1000) |
| incidence | SeqOneByOne:KK14 | IncidKKCondLogitOneLik | gradient | ~. | 200 | null | covariate_dropped (173/1000) |
| incidence | SeqOneByOne:KK21 | IncidKKCondLogitOneLik | gradient | ~. | 200 | null | covariate_dropped (83/1000) |
| incidence | SeqOneByOne:KK21stepwise | IncidKKCondLogitOneLik | gradient | ~. | 200 | null | covariate_dropped (87/1000) |
| incidence | Fixed:BinaryMatch | IncidKKCondLogitOneLik | gradient | ~. | 1000 | null | covariate_dropped (379/1000) |
| incidence | SeqOneByOne:KK14 | IncidKKCondLogitOneLik | gradient | ~. | 1000 | null | covariate_dropped (115/1000) |
| incidence | Fixed:BinaryMatch | IncidKKCondLogitOneLik | lik_ratio | ~. | 50 | null | covariate_dropped (734/1000) |
| incidence | SeqOneByOne:KK14 | IncidKKCondLogitOneLik | lik_ratio | ~. | 50 | null | covariate_dropped (435/1000) |
| incidence | SeqOneByOne:KK21 | IncidKKCondLogitOneLik | lik_ratio | ~. | 50 | null | covariate_dropped (493/1000) |
| incidence | SeqOneByOne:KK21stepwise | IncidKKCondLogitOneLik | lik_ratio | ~. | 50 | null | covariate_dropped (466/1000) |
| incidence | Fixed:BinaryMatch | IncidKKCondLogitOneLik | lik_ratio | ~. | 200 | null | covariate_dropped (479/1000) |
| incidence | SeqOneByOne:KK14 | IncidKKCondLogitOneLik | lik_ratio | ~. | 200 | null | covariate_dropped (173/1000) |
| incidence | SeqOneByOne:KK21 | IncidKKCondLogitOneLik | lik_ratio | ~. | 200 | null | covariate_dropped (83/1000) |
| incidence | SeqOneByOne:KK21stepwise | IncidKKCondLogitOneLik | lik_ratio | ~. | 200 | null | covariate_dropped (87/1000) |
| incidence | Fixed:BinaryMatch | IncidKKCondLogitOneLik | lik_ratio | ~. | 1000 | null | covariate_dropped (379/1000) |
| incidence | SeqOneByOne:KK14 | IncidKKCondLogitOneLik | lik_ratio | ~. | 1000 | null | covariate_dropped (115/1000) |
| incidence | Fixed:BinaryMatch | IncidKKCondLogitOneLik | score | ~. | 50 | null | covariate_dropped (734/1000) |
| incidence | SeqOneByOne:KK14 | IncidKKCondLogitOneLik | score | ~. | 50 | null | covariate_dropped (435/1000) |
| incidence | SeqOneByOne:KK21 | IncidKKCondLogitOneLik | score | ~. | 50 | null | covariate_dropped (493/1000) |
| incidence | SeqOneByOne:KK21stepwise | IncidKKCondLogitOneLik | score | ~. | 50 | null | covariate_dropped (466/1000) |
| incidence | Fixed:BinaryMatch | IncidKKCondLogitOneLik | score | ~. | 200 | null | covariate_dropped (479/1000) |
(300 shown of 2526; all in `warnings_summary.csv`.)

