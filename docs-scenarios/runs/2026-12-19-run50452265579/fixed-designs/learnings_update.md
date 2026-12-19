## Covered
- A side-by-side of 17 fixed-design configurations on one 40-mouse data set, plus an 80-data-set Monte Carlo of design-based CI width and coverage for the unadjusted and OLS estimators: Bernoulli, iBCRD, Rerand (prop/cutoff/abs), Greedy, PairSwitch, OptimalBlocks B = 5, Optimal mahal + BRT.
- `edi_randomization()` / `edi_rand_bootstrap()` through the unified `compute_ci()`/`compute_pval()` verbs (not the old `compute_rand_*` methods). `edi_rand_bootstrap(type = "studentized")` on DesignFixedOptimal.
- The default OLS SE cross-checked against sandwich HC2 and clubSandwich CR2/Satterthwaite (exact match).
- DesignFixedOptimalBlocks: K-way vs greedy vs ompr; `dist` = euclidean/sum_abs_diff/mahal/function (ompr, n = 12); B not dividing n; `n = NULL` with and without B; invalid `method`/`roi_solver`/too-large B errors; scale (in)variance; equality with `anticlust::balanced_clustering`.
- n_T = round(n·prob_T) at n = 21/23/41 across classes; the Rerand cutoff formula's real acceptance rate; Optimal "D" = "mahal_dist" allocation; `design_formula = ~ weight` for Rerand/Greedy, and its effect on inference covariates; `model_formula` override.

## Not reached
- Size of `edi_rand_bootstrap` for DesignFixedOptimal at τ = 0. Coverage was 0.90 in 80 reps at τ = 2: worth 300+ reps.
- How long Optimal `abs_sum_diff` BRT takes with the default (MILP-per-replicate) replay profile. It ran for more than 10 minutes with B = 199 and `milp_time_limit = 20`.
- Custom C++ objective (RcppXPtrUtils is installed); BlockedCluster, Cluster, Factorial.
- Whether known f2 (integer column binned under B_target) depends on column order.

## Workarounds
- Use `solver = "annealing"` (or `suppressMessages`) on DesignFixedOptimal with n > 20 before any BRT. Otherwise you get one solver message per replicate.
- For DesignFixedOptimal `abs_sum_diff` + BRT, set `solver_args = list(brt_solver = "annealing")`, or each replicate re-runs the MILP.
- The pooled-variance Wald CI does not reflect design balance. To see the precision gained from balance in the unadjusted estimate, use the randomization CI.

## Confusing docs
- ?InferenceContinOLS contradicts ?edi_wald about the default SE (F1) and the default randomization statistic (F2). ?edi_wald matches the behaviour.
- ?DesignFixedOptimalBlocks: K-way uses raw (unstandardized) Euclidean distance. Changing weight from g to kg changes the blocks, and nothing warns about units. When B does not divide n, K-way gives block sizes differing by up to 2 (e.g. 5–7 at n = 40, B = 7), although it is called "equal-size" and "reproduces anticlust exactly" (anticlust refuses that case). `greedy` keeps sizes within 1.
- ?DesignFixedOptimal example comment calls `objective = "mahal_dist"` "the default MILP path"; the default objective is "D".
- ?Design `design_formula` ("used to create the design matrix") does not say that it also becomes the inference covariate set unless `model_formula` is given.
