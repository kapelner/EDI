## EDI calibration study, campaign 2026-12-16-4e346f7c

Progress: 1958219 of 13276500 replicates (14%) after wave 1; 1786 of 19930 cells complete, 0 abandoned.

9036 null cells and 0 power cells have results; 18097 of the plan's 138703 tests (null size and coverage, coverage of the true estimand at the power effects) have a p-value from a completed cell. Two-stage gate: Benjamini-Hochberg q < 0.05 over all 138703 tests of the plan on the screening replicates (a test enters with its p-value when its cell's screening replicates are all in and counts as p = 1 until then, so a flag is never withdrawn; only "not flagged" is provisional) flags **4** test(s); each flagged test is re-run on fresh replicates and fails only if those alone reject at 0.01 / 138703, fixed in advance, so a confirmed failure is final when it is made.

Confirmation so far: 0 confirmed failing, 4 pending, 0 could not be confirmed (counted as failing), 0 cleared. Failing null cells so far (provisional): **0**.

Levels (TODO-200): finite-sample procedures 0.05 / 0.95; asymptotic ones 0.05 + c n_eff^-a up to a cap of 0.1 reached at n_eff = 50 (a = the registry's expected order; rule `rate` below the cap, `cap` at it); unknown order: the cap below the campaign's largest n; a `slower` convergence verdict is held to the nominal level at the cell's largest n (`rate check`). Null cells by rule (size): accepted 25, cap 2196, finite 1581, mismatch 444, rate 3073, rate_check 13, unknown 1704.

226 design-mismatch null cell(s) are conservative (expected: model SE ignores the design); reported, never failed.

Real-data null (v1.1.0-TODO-271): 369 cell(s) on 6 real outcome(s), 2 failing (provisional until the campaign completes); randomization-test exactness: 91 checked, 0 anticonservative, 2 conservative. See the Real-data null page.

Low-yield cells (finite p-values, or finite CIs, in fewer than 0.5 of the replicates; at least 30 replicates): **106** (reported, not gated).

### Real-data null (re-randomization)

Real covariates and outcomes from CRAN-hosted trials; the assignment is redrawn from the design named in the unit's label, independently of them, so the treatment has no effect on anyone and every test of a zero effect should reject at its nominal rate. Same levels and two-stage gate as the simulated null; the randomization tests (redrawn from the same design) must also sit in the binomial band around 0.05 (two one-sided exact tests at 0.01 / 91; only the anticonservative side fails, a conservative cell is reported). All cells: `real_null_summary.csv`.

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

106 cell(s) with at least 30 replicates have a finite p-value, or (null cells of a procedure with a CI) a finite CI, in fewer than 0.5 of their replicates (`low_yield_summary.csv`). The size / coverage tests use only the finite results, so these cells are mostly untested: a class that stops producing results shows up here.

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
| survival | real:cgd:DesignFixedBlocking | SurvivalCoxPHRegr | lik_ratio | ~. | 128 | real_null | 500 | 1 | 0 | CI |
| survival | real:cgd:DesignFixedBlocking | SurvivalCoxPHRegr | score | ~. | 128 | real_null | 500 | 1 | 0 | CI |
| survival | real:cgd:DesignFixedBlocking | SurvivalDepCensTransformRegr | gradient | ~1 | 128 | real_null | 500 | 0.47 | 0.47 | p-value and CI |
| survival | real:cgd:DesignFixedBlocking | SurvivalDepCensTransformRegr | lik_ratio | ~1 | 128 | real_null | 500 | 0.46 | 0.47 | p-value and CI |
| survival | real:cgd:DesignFixedBlocking | SurvivalDepCensTransformRegr | score | ~1 | 128 | real_null | 500 | 0.47 | 0.47 | p-value and CI |
| survival | real:cgd:DesignFixedBlocking | SurvivalDepCensTransformRegr | wald | ~. | 128 | real_null | 500 | 0 | 0 | p-value and CI |
| survival | real:cgd:DesignFixedBlocking | SurvivalDepCensTransformRegr | wald | ~1 | 128 | real_null | 500 | 0.022 | 0.022 | p-value and CI |
| survival | real:cgd:DesignFixedBlocking | SurvivalKMDiff | rand | ~. | 128 | real_null | 500 | 0.008 |  | p-value |
| survival | real:cgd:DesignFixedBlocking | SurvivalKMDiff | rand | ~1 | 128 | real_null | 500 | 0.008 |  | p-value |
| survival | real:cgd:DesignFixedBlocking | SurvivalKMDiff | wald | ~. | 128 | real_null | 500 | 0 | 0 | p-value and CI |
| survival | real:cgd:DesignFixedBlocking | SurvivalKMDiff | wald | ~1 | 128 | real_null | 500 | 0 | 0 | p-value and CI |
| ordinal | real:strep_tb:DesignFixedBernoulli | OrdinalJonckheereTerpstraTest | exact | ~. | 107 | real_null | 500 | 0 | 0 | p-value and CI |
| ordinal | real:strep_tb:DesignFixedBernoulli | OrdinalJonckheereTerpstraTest | exact | ~1 | 107 | real_null | 500 | 0 | 0 | p-value and CI |
| ordinal | real:strep_tb:DesignFixedBernoulli | OrdinalOrderedProbitRegr | lik_ratio | ~. | 107 | real_null | 500 | 1 | 0 | CI |
| ordinal | real:strep_tb:DesignFixedBernoulli | OrdinalOrderedProbitRegr | wald | ~. | 107 | real_null | 500 | 0 | 0 | p-value and CI |
| ordinal | real:strep_tb:DesignFixedBernoulli | OrdinalPropOddsRegr | lik_ratio | ~. | 107 | real_null | 500 | 1 | 0 | CI |
| ordinal | real:strep_tb:DesignFixedBernoulli | OrdinalPropOddsRegr | wald | ~. | 107 | real_null | 500 | 0 | 0 | p-value and CI |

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
(30 shown of 38; all in `null_bias_summary.csv`.)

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

### Fit warnings (reported, not gated)

9405 of 9405 cell(s) recorded their warnings; 1448 raised at least one (`warnings_summary.csv`, counts of rows per kind: refusal, covariate_dropped, procedure_fallback, boundary, nonconvergence, unavailable, other). Cells where a model-changing kind (covariate_dropped, boundary, nonconvergence) occurs in more than 0.05 of the rows: **624**.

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
| incidence | SeqOneByOne:Atkinson | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | null | boundary (162/903) |
| incidence | SeqOneByOne:Bernoulli | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | null | boundary (195/1000) |
| incidence | SeqOneByOne:Bernoulli@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | null | boundary (201/1000) |
| incidence | SeqOneByOne:Efron | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | null | boundary (189/1000) |
| incidence | SeqOneByOne:iBCRD | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | null | boundary (188/1000) |
| incidence | SeqOneByOne:iBCRD@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | null | boundary (210/1000) |
| incidence | SeqOneByOne:KK14 | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | null | boundary (138/761) |
| incidence | SeqOneByOne:KK21 | IncidBinomialIdentityRiskDiff | gradient | ~. | 200 | null | boundary (147/750) |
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
| incidence | SeqOneByOne:Atkinson | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 200 | null | boundary (162/903) |
| incidence | SeqOneByOne:Bernoulli | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 200 | null | boundary (195/1000) |
| incidence | SeqOneByOne:Bernoulli@0.2 | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 200 | null | boundary (201/1000) |
| incidence | SeqOneByOne:Efron | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 200 | null | boundary (189/1000) |
| incidence | SeqOneByOne:iBCRD | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 200 | null | boundary (188/1000) |
| incidence | SeqOneByOne:iBCRD@0.2 | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 200 | null | boundary (210/1000) |
| incidence | SeqOneByOne:KK14 | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 200 | null | boundary (138/761) |
| incidence | SeqOneByOne:KK21 | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 200 | null | boundary (147/750) |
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
| incidence | SeqOneByOne:Atkinson | IncidBinomialIdentityRiskDiff | score | ~. | 200 | null | boundary (162/903) |
| incidence | SeqOneByOne:Bernoulli | IncidBinomialIdentityRiskDiff | score | ~. | 200 | null | boundary (195/1000) |
| incidence | SeqOneByOne:Bernoulli@0.2 | IncidBinomialIdentityRiskDiff | score | ~. | 200 | null | boundary (201/1000) |
| incidence | SeqOneByOne:Efron | IncidBinomialIdentityRiskDiff | score | ~. | 200 | null | boundary (189/1000) |
| incidence | SeqOneByOne:iBCRD | IncidBinomialIdentityRiskDiff | score | ~. | 200 | null | boundary (188/1000) |
| incidence | SeqOneByOne:iBCRD@0.2 | IncidBinomialIdentityRiskDiff | score | ~. | 200 | null | boundary (210/1000) |
| incidence | SeqOneByOne:KK14 | IncidBinomialIdentityRiskDiff | score | ~. | 200 | null | boundary (138/761) |
| incidence | SeqOneByOne:KK21 | IncidBinomialIdentityRiskDiff | score | ~. | 200 | null | boundary (147/750) |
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
| incidence | SeqOneByOne:Atkinson | IncidBinomialIdentityRiskDiff | wald | ~. | 200 | null | boundary (162/903) |
| incidence | SeqOneByOne:Bernoulli | IncidBinomialIdentityRiskDiff | wald | ~. | 200 | null | boundary (195/1000) |
| incidence | SeqOneByOne:Bernoulli@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 200 | null | boundary (201/1000) |
| incidence | SeqOneByOne:Efron | IncidBinomialIdentityRiskDiff | wald | ~. | 200 | null | boundary (189/1000) |
| incidence | SeqOneByOne:iBCRD | IncidBinomialIdentityRiskDiff | wald | ~. | 200 | null | boundary (188/1000) |
| incidence | SeqOneByOne:iBCRD@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 200 | null | boundary (210/1000) |
| incidence | SeqOneByOne:KK14 | IncidBinomialIdentityRiskDiff | wald | ~. | 200 | null | boundary (138/761) |
| incidence | SeqOneByOne:KK21 | IncidBinomialIdentityRiskDiff | wald | ~. | 200 | null | boundary (147/750) |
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
| incidence | SeqOneByOne:KK14 | IncidKKCondLogitOneLik | gradient | ~. | 200 | null | covariate_dropped (133/761) |
| incidence | SeqOneByOne:KK21 | IncidKKCondLogitOneLik | gradient | ~. | 200 | null | covariate_dropped (68/750) |
| incidence | Fixed:BinaryMatch | IncidKKCondLogitOneLik | gradient | ~. | 1000 | null | covariate_dropped (379/1000) |
| incidence | SeqOneByOne:KK14 | IncidKKCondLogitOneLik | gradient | ~. | 1000 | null | covariate_dropped (35/260) |
| incidence | Fixed:BinaryMatch | IncidKKCondLogitOneLik | lik_ratio | ~. | 50 | null | covariate_dropped (734/1000) |
| incidence | SeqOneByOne:KK14 | IncidKKCondLogitOneLik | lik_ratio | ~. | 50 | null | covariate_dropped (435/1000) |
| incidence | SeqOneByOne:KK21 | IncidKKCondLogitOneLik | lik_ratio | ~. | 50 | null | covariate_dropped (493/1000) |
| incidence | SeqOneByOne:KK21stepwise | IncidKKCondLogitOneLik | lik_ratio | ~. | 50 | null | covariate_dropped (466/1000) |
| incidence | Fixed:BinaryMatch | IncidKKCondLogitOneLik | lik_ratio | ~. | 200 | null | covariate_dropped (479/1000) |
| incidence | SeqOneByOne:KK14 | IncidKKCondLogitOneLik | lik_ratio | ~. | 200 | null | covariate_dropped (133/761) |
| incidence | SeqOneByOne:KK21 | IncidKKCondLogitOneLik | lik_ratio | ~. | 200 | null | covariate_dropped (68/750) |
| incidence | Fixed:BinaryMatch | IncidKKCondLogitOneLik | lik_ratio | ~. | 1000 | null | covariate_dropped (379/1000) |
| incidence | SeqOneByOne:KK14 | IncidKKCondLogitOneLik | lik_ratio | ~. | 1000 | null | covariate_dropped (35/260) |
| incidence | Fixed:BinaryMatch | IncidKKCondLogitOneLik | score | ~. | 50 | null | covariate_dropped (734/1000) |
| incidence | SeqOneByOne:KK14 | IncidKKCondLogitOneLik | score | ~. | 50 | null | covariate_dropped (435/1000) |
| incidence | SeqOneByOne:KK21 | IncidKKCondLogitOneLik | score | ~. | 50 | null | covariate_dropped (493/1000) |
| incidence | SeqOneByOne:KK21stepwise | IncidKKCondLogitOneLik | score | ~. | 50 | null | covariate_dropped (466/1000) |
| incidence | Fixed:BinaryMatch | IncidKKCondLogitOneLik | score | ~. | 200 | null | covariate_dropped (479/1000) |
| incidence | SeqOneByOne:KK14 | IncidKKCondLogitOneLik | score | ~. | 200 | null | covariate_dropped (133/761) |
| incidence | SeqOneByOne:KK21 | IncidKKCondLogitOneLik | score | ~. | 200 | null | covariate_dropped (68/750) |
| incidence | Fixed:BinaryMatch | IncidKKCondLogitOneLik | score | ~. | 1000 | null | covariate_dropped (379/1000) |
| incidence | SeqOneByOne:KK14 | IncidKKCondLogitOneLik | score | ~. | 1000 | null | covariate_dropped (35/260) |
| incidence | Fixed:BinaryMatch | IncidKKCondLogitOneLik | wald | ~. | 50 | null | covariate_dropped (734/1000) |
| incidence | SeqOneByOne:KK14 | IncidKKCondLogitOneLik | wald | ~. | 50 | null | covariate_dropped (435/1000) |
(300 shown of 624; all in `warnings_summary.csv`.)

