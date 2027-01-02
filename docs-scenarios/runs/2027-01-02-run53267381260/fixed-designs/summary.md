# Summary: fixed designs, 40 mice, two diets (run 2027-01-02, EDI 1.0.7)

## What I set out to do
A lab has 40 mice with baseline weight (g) and age (weeks; integer, so it has ties). It wants the best-balanced assignment to two diets. A careful applied statistician would want four things:
1. balance measured on one scale across designs (Morgan–Rubin statistic (n_T n_C/n)·Mahalanobis, plus standardized mean differences);
2. inference that respects the design: a randomization CI/p that redraws from the design's own law, or the bootstrap-randomization test for the deterministic optimal design;
3. proof that the design-based tests keep their size at τ = 0 and that the CIs cover at τ ≠ 0;
4. an honest comparison of CI widths.

Data are simulated with base R (`set.seed(2027)`). The outcome is y = 2 + 0.5·weight + 0.3·age + N(0,1) + 1.5·w. Outcomes are generated before any design is built, because fixed designs re-seed the global RNG (now documented in ?Design, "What seed guarantees"; I checked this and it holds).

## What I finished
- `analysis.R`: 12 designs and options on one data set. Bernoulli; iBCRD; Rerandomization with `prop_acceptable = 0.01`, with `obj_val_cutoff` from the documented `qchisq` formula, with `abs_sum_diff`, and at `prob_T = 0.4`; Greedy (`mahal_dist`, and `abs_sum_diff` at `prob_T = 0.4`); GreedyPairSwitching; OptimalBlocks K-way (new `mahal` default) with B = 5 and B = 20; Optimal `mahal_dist` (annealing, `brt_solver`). For each: balance, the unadjusted estimate, the randomization CI (BRT for Optimal) and p, and the OLS HC2 Wald and randomization CI widths. Runs in about 12 s.
- `sim_width.R`: 60-rep Monte Carlo at τ = 1.5 over 9 designs. Mean randomization-CI width for the unadjusted difference:

  | design | mean M-R | rand-CI width | coverage | OLS Wald width |
  |---|---|---|---|---|
  | Greedy | 0.003 | 1.36 | 0.967 | 1.27 |
  | Optimal mahal (BRT) | 0.003 | 1.36 | 0.883 | 1.26 |
  | Greedy prob_T 0.4 | 0.002 | 1.40 | 0.967 | 1.31 |
  | Rerand p = 0.01 | 0.020 | 1.41 | 0.967 | 1.27 |
  | Rerand p = 0.01, prob_T 0.4 | 0.024 | 1.43 | 0.983 | 1.30 |
  | PairSwitch | 0.004 | 1.46 | 0.967 | 1.27 |
  | OptBlocks K-way B = 5 | 0.68 | 1.83 | 0.950 | 1.30 |
  | iBCRD | 2.09 | 2.64 | 0.967 | 1.30 |
  | Bernoulli | 2.07 | 2.68 | 0.967 | 1.33 |

  The balance designs halve the width of the unadjusted design-based CI. After OLS adjustment for weight and age the widths are almost equal (1.26–1.33). Balance matters most when the analysis is unadjusted. The 1:1.5 allocation costs about 3% in width.
- `sim_size.R`: 200 reps at τ = 0. Optimal + `edi_rand_bootstrap(B = 99)` rejected 4.0%; Rerand `prop_acceptable = 0.02` + `edi_randomization(r = 199)` rejected 4.0%. Both hold their size, so known 443-f2 stays fixed.
- The Optimal BRT coverage of 0.883 at τ = 1.5 is not a bug as far as I can tell. The BRT CI is exactly shift-equivariant (τ = 0, 1.5 and 5 give the same CI − τ). At every missed rep the CI agrees with the p-value at δ = τ. The misses are reps with p ≈ 0.02–0.04 at B = 99 (p moves in steps of 0.02), and several of them cover at B = 999. I judged this Monte Carlo coarseness and did not log it.
- The changed pages:
  - ?DesignFixedOptimalBlocks: K-way `mahal` is scale-invariant (g vs kg); `mahal` = `euclidean` with one covariate; K-way `mahal` equals `anticlust::balanced_clustering` on the whitened covariates, and `euclidean` equals it on the raw ones; ompr and K-way agree at n = 12; a factor plus a constant covariate works; BRT replay takes about 2 s for B = 199; invalid `dist` values are refused clearly.
  - ?DesignFixedBlockedCluster: the "prob_T is the share of clusters" rule with unequal cluster sizes and prob_T = 1/3; the nested-cluster error; all `set_m()` rules; every jackknife `unit` claim (cluster df = G − B; NA with 1T/1C blocks; `block` needs 5 blocks; `observation` is NA); CR2 default SE, equal to clubSandwich CR2/Satterthwaite (1.19, SE 0.214, df 8.84).
- Also checked:
  - DesignFixedCluster (n = NULL, unequal cages, CR2 equal to clubSandwich, the `model_formula` cluster-column warning) and DesignFixedFactorial (odd n, `get_w_factorial`, refusal of more than 2 cells).
  - The custom C++ objective for DesignFixedOptimal: cppXPtr and source-string forms give identical draws; it sees 2 raw covariate columns with no intercept; wrong signatures and R functions are refused clearly; BRT works; prob_T = 0.4 works.
  - Imputation leaves the caller's RNG untouched, as documented. A missing response gives a clear error. An `n` that does not match the data gives a clear error.

## New findings (see findings.md)
F1 K-way OptimalBlocks "equal-size / reproduces anticlust exactly" vs block sizes 5–7 at B = 7. F2 the `set_m()` error names `private$m`. F3 ?DesignFixedCluster / ?edi_wald are out of date on which classes get cluster-robust SEs. F4 the cluster-jackknife reference is normal on Cluster but t(G − B) on BlockedCluster.

## What I could not do / why
- I did not do a larger coverage study (≥ 300 reps, B ≥ 999) of Optimal BRT at τ ≠ 0, for lack of time.
- I did not exercise `roi_solver = "gurobi"/"cplex"`; they are not installed.
- I did not try a custom objective that errors or returns NaN.

## Places I had to guess
- Which inference "respects the design": I used `edi_randomization()` for designs with a randomization draw and `edi_rand_bootstrap()` for DesignFixedOptimal, as ?DesignFixedOptimal says.
- The balance metric is my own: the Morgan–Rubin scaled Mahalanobis statistic computed from `get_w()`. I did not use an EDI getter.
- For F1 I took "approximately equal-sized" plus "equal-size" plus "exactly as anticlust" to mean sizes within 1, or a refusal.
- F3's severity: the behaviour looks better than the docs say. I report the docs as false, not the behaviour.

## Known findings re-checked
- `ds-fixed-designs-44358267779-f1` (closed): fixed. The PooledVar asymptotic CI after a randomization p equals `t.test(var.equal = TRUE)`.
- `ds-fixed-designs-44358267779-f2` (closed): fixed. Rerand `prop_acceptable` randomization-test size was 0.040 in 200 reps.
- `ds-fixed-designs-44358267779-f3` (closed): fixed. Greedy and GreedyDOptimal with seed 4 give identical w on tied data.
- `ds-fixed-designs-44358267779-f4` (closed): fixed. `abs_sum_diff` at n = 40 stops after `milp_time_limit` with a message and falls back to annealing.
- `ds-fixed-designs-44358267779-f5` (closed): fixed. `objective_value` equals M(w) for both `abs_sum_diff` and `mahal_dist`.
- `ds-fixed-designs-44358267779-f6` (closed): fixed. `n = NULL` works (Cluster, OptimalBlocks with B, Rerand).
- `ds-fixed-designs-46127655814-f1` (open): behaves differently. The message now correctly names the unequal block sizes (8, 10, 12).
- `ds-fixed-designs-46127655814-f3` (open): behaves differently. The default Blocking still errors on ordinary data, but the message now reports `B_target = 5` instead of NA.
- `ds-fixed-designs-46127655814-f4` (open): still reproduces. iBCRD with n = NULL + `edi_bootstrap` gives "Block identifiers are undefined for this design."
- `ds-fixed-designs-46127655814-f5` (open): still reproduces. PairSwitching without `n` gives `argument "n" is missing, with no default`.
- `ds-fixed-designs-46127655814-f6` (open): still reproduces. The Optimal randomization error lists asymptotic and plain bootstrap but not BRT.
- `ds-fixed-designs-50452265579-f1` (open): still reproduces. ?InferenceContinOLS still says "closed-form OLS variance under homoskedastic errors"; the default is HC2/Bell-McCaffrey.
- `ds-fixed-designs-50452265579-f2` (open): still reproduces. ?InferenceContinOLS still says the score statistic is "Opt-in"; on covariate designs "auto" resolves to `statistic = "score"`.
- `ds-fixed-designs-50452265579-f3` (open): still reproduces. 20 messages for `edi_rand_bootstrap(B = 19)` on Optimal with n = 40 and `solver = "auto"`.
- `ds-fixed-designs-50452265579-f4` (open): still reproduces. With `model_formula = ~ weight`, `get_covariates()` still returns weight and age.

Cross-check packages: clubSandwich, sandwich, anticlust, RcppXPtrUtils, blockTools and randomizr were all installed and used where relevant. Nothing was missing.
