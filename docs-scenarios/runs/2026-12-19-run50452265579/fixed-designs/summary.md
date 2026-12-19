# Summary: fixed designs for 40 mice, two diets (run 2026-12-19, EDI 1.0.6)

## What I set out to do
A careful applied statistician assigning 40 mice (weight and age known beforehand) to two diets wants three things:
1. the best covariate balance the design can deliver;
2. an analysis that respects how the assignment was made (randomization inference under the design's own law, or a bootstrap randomization test for a deterministic design);
3. a clear comparison of how much balance buys in CI width, for the unadjusted difference in means and for OLS adjustment, under equal and unequal (16/24) allocation.

## What I finished
- **Data**: base R, seed 20261219. Weight rounded to 0.1 g and age in whole weeks, so there are ties. y0 = 20 + 0.8·weight + 0.5·age + N(0, 2²), real effect τ = 2. All outcomes were generated before any design was built.
- **17 design configurations, end to end** (`analysis.R`): build, add subjects, assign, add responses, then OLS Wald (HC2/Bell-McCaffrey), pooled-variance Wald, and a design-based CI and p-value. The design-based method was a randomization CI/p with r = 999, or `edi_rand_bootstrap` for `DesignFixedOptimal`. Configurations:
  - Bernoulli; iBCRD at prob_T 0.5 and 0.4;
  - Rerandomization: `prop_acceptable = 0.01` (also at prob_T 0.4), `obj_val_cutoff` from the documented chi-square formula, and `abs_sum_diff` with `prop_acceptable = 0.05`;
  - Greedy: default, `abs_sum_diff` with `n_iter = 50`, and prob_T 0.4; GreedyDOptimal;
  - Optimal: `mahal_dist` (annealing, also at prob_T 0.4) and `abs_sum_diff` (MILP with `milp_time_limit`, `brt_solver = "annealing"`);
  - BinaryMatch, PairSwitching, OptimalBlocks (B = 5).

  Every CI contains its estimate and every p-value is in [0, 1]. There were no silent NAs.
- **Monte Carlo** (`sim.R`, `sim_report.R`): 80 data sets × 8 designs, design-based CIs for the unadjusted and OLS estimators.

| design | mean M(w) | SD unadj. est. | unadj. design-based CI width | OLS design-based CI width | OLS Wald width |
|---|---|---|---|---|---|
| Bernoulli | 0.227 | 1.07 | 4.36 | 2.79 | 2.74 |
| iBCRD | 0.198 | 1.07 | 4.32 | 2.68 | 2.65 |
| Rerand p = 0.01 | 0.0018 | 0.67 | 2.64 | 2.60 | 2.57 |
| Rerand cutoff | 0.0008 | 0.65 | 2.68 | 2.64 | 2.58 |
| Greedy | 0.0004 | 0.61 | 2.61 | 2.59 | 2.58 |
| PairSwitching | 0.0004 | 0.69 | 2.72 | 2.70 | 2.57 |
| OptimalBlocks B = 5 | 0.058 | 0.79 | 3.10 | 2.67 | 2.60 |
| Optimal mahal (BRT) | 0.0004 | 0.69 | 2.77 | 2.67 | 2.57 |

  **Conclusion:**
  - Balancing designs cut the SD of the unadjusted estimate by about 40%. The design-based (randomization) CI shows the gain: width 4.3 → about 2.6.
  - The pooled-variance Wald CI ignores the design: width 4.24 everywhere, coverage 100% for balanced designs, so it is conservative.
  - After OLS adjustment for weight and age, all designs give about the same width (2.6–2.8). The design matters little once you adjust for the same covariates.
  - Coverage with 80 reps is only accurate to about ±5 points. All cells were 0.90–0.975, and none is a clear miss.
- **Cross-checks**:
  - OLS estimate = `lm`.
  - EDI's default SE/CI/p = `sandwich::vcovHC(HC2)` and `clubSandwich::coef_test(CR2, Satterthwaite)`: SE 0.6137, df 34.13, p 0.004545 vs 0.614, 34.1, 0.00454.
  - The classical SE (`edi_wald(se = "classical")`) = `lm` (0.6379).
  - OptimalBlocks K-way = `anticlust::balanced_clustering` on raw covariates (identical partitions for B = 4, 5, 8).
- **Docs claims tested and confirmed**:
  - Rerandomization best-of-k law matches simulation; `objective` changes draws as documented; draws obey `obj_val_cutoff`.
  - n_T = round(n·prob_T) for n = 21, 23, 41 in iBCRD, Rerandomization (both modes), Greedy and GreedyDOptimal.
  - Optimal "D" and "mahal_dist" give the same allocation (certificate "global", n = 16).
  - The Optimal diagnostics scale is now as documented (known F5 fixed).
  - Blocking's per-block rounding is as documented: 2 or 3 treated per 5-subject block, 50/50.
  - `design_formula = ~ weight` restricts the balance criterion to weight.

## New findings (findings.md)
- F1: ?InferenceContinOLS says the SE is homoskedastic; it is HC2.
- F2: ?InferenceContinOLS says the score randomization statistic is opt-in; it is the default.
- F3: the Optimal solver message is repeated once per BRT replicate.
- F4: `get_covariates()` and `get_analysis_data()` ignore `model_formula`.

## Could not do / not done
- `DesignFixedOptimal(abs_sum_diff)` + `edi_rand_bootstrap` with the default BRT solver profile ran for more than 10 minutes, and I killed it. That is consistent with the docs: replays inherit the 20 s-limit MILP per replicate. I switched to `brt_solver = "annealing"` and did not measure the exact time.
- No custom C++ objective, no BlockedCluster/Cluster/Factorial (out of time). No size simulation at τ = 0.
- All cross-check packages I needed were installed (sandwich, clubSandwich, anticlust, blockTools, ompr/ROI.plugin.glpk).

## Places I had to guess
- I took the "design-respecting" method for `DesignFixedOptimal` to be `edi_rand_bootstrap` (as ?DesignFixedOptimal says), with `type = "studentized"` after the warning recommended it. It worked: p = 0.03, CI [0.277, 2.734].
- For the cutoff I used the doc formula `qchisq(0.01, 2) * n / (n_T n_C)` = 0.00201. On these data its empirical acceptance rate is 0.76%, not 1%. The docs call it approximate, so this is not a finding.
- I did not count the identical realized allocations of `mahal_dist` and `abs_sum_diff` rerandomization on the mouse data as a bug. With correlated covariates the two objectives give clearly different draws, matching theory.

## Known findings re-checked
- `ds-fixed-designs-44358267779-f5` (closed): fixed. `objective_value` equals M(w) and A(w) exactly, and `objective_value_internal` = M × 4n_T²n_C²/n⁴ (or 2n_Tn_C/n²) for prob_T 0.5/0.4/0.3.
- `ds-fixed-designs-44358267779-f6` (closed): fixed. `n = NULL` works for every fixed design I used except OptimalBlocks without `B`, which gives the documented error "requires B when n is not supplied".
- `ds-fixed-designs-44358267779-f3` (closed): Greedy and GreedyDOptimal gave the same allocation on my tied data (seed 7). The docs now describe the tie exception.
- `ds-fixed-designs-44358267779-f4` (closed): the abs_sum_diff MILP at n = 40 now finishes (0.76 s, certificate "global").
- `ds-fixed-designs-46127655814-f1` (open): still reproduces: "exact_num_blocks = TRUE but the greedy blocking key construction produced 2 blocks instead of the requested 4."
- `ds-fixed-designs-46127655814-f2` (open): did not reproduce in my setup (`strata_cols = c("age","weight")`, `B_target = 20`, `equal_block_sizes = FALSE`): age kept its 7 integer levels. I did not try the original order.
- `ds-fixed-designs-46127655814-f3` (open): still reproduces with `n = NULL` ("With B_target = NA the chosen blocks still have unequal sizes"). With `n = 40` the message now reports `B_target = 5`, but the error remains.
- `ds-fixed-designs-46127655814-f4` (open): still reproduces: "Block identifiers are undefined for this design." for an iBCRD `n = NULL` bootstrap.
- `ds-fixed-designs-46127655814-f5` (open): still reproduces: `argument "n" is missing, with no default`.
- `ds-fixed-designs-46127655814-f6` (open): still reproduces, with the same message text, listing asymptotic and plain bootstrap but not the bootstrap randomization test.
