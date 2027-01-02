# Learnings: fixed-designs

Appended by each weekly docs-only scenario run.

## Run 2026-11-18 (run 44358267779, 4ce2b712, ok)

## Covered
- Rerandomization: obj_val_cutoff and prop_acceptable; mahal_dist and abs_sum_diff; prob_T 0.3/0.4 (pure-R path); odd n = 41; tight-cutoff error; both/neither/invalid-objective errors; scale invariance; seed reproducibility across 1 and 2 cores; checked that every draw satisfies M(w) <= cutoff.
- Greedy: defaults, abs_sum_diff, n_iter = 50/200, prob_T = 0.3, invalid n_iter/prob_T; the claimed equality with GreedyDOptimal (holds without ties, fails with ties: F3).
- Optimal: mahal_dist/D via annealing (auto above n = 20), abs_sum_diff MILP timing (n = 16, 24 fast; n = 40 hangs: F4), get_optimization_diagnostics (scale: F5), mirror coin fields, refusal of rand test, bootstrap randomization CI.
- iBCRD (0.5, 0.4), Bernoulli, BinaryMatch, PairSwitching (n % 4 error); n = NULL on 8 classes (F6).
- Inference: InferenceContinOLS (asymp, rand CI/p) matches lm; PooledVar matches t.test; randomization CI coverage over 150 reps per design.

## Not reached
- DesignFixedBlocking (strata_cols, B_target, exact_num_blocks, equal_block_sizes = FALSE, user m), BlockedCluster, Cluster, Factorial, OptimalBlocks.
- DesignFixedOptimal objective "A" with interest = "all"/formula, prior_precision scalar/matrix, standardize_covariates = FALSE, custom C++ objective, solver_args (linearization_max_n, n_chains, brt_solver), Dinkelbach path.
- GreedyDOptimal "A"/prior_precision; BinaryMatch mahal_match = FALSE, match_objective = "squared_distance", user m.
- Missing covariates (missingness_method, include_is_missing_as_a_new_feature) in fixed designs; design_formula with interactions.
- Does F1 also affect other "All*" classes, or other procedure pairs (e.g. bootstrap p-value then asymp)?
- Is the size inflation in F2 present for OLS or for larger prop_acceptable?

## Workarounds
- Seeded fixed designs call set.seed() on the global RNG at assignment, so generate outcomes BEFORE building the design. Otherwise your later rnorm() can repeat your covariate draws (I got a perfect fit this way).
- Compute asymptotic results before randomization p-values, or use a new inference object per procedure (F1).
- Use solver = "annealing" for DesignFixedOptimal abs_sum_diff with n > ~24 (F4).
- Always pass n = nrow(X) (F6).
- `diff(ci)` keeps the "97.5%" name. unname() before naming in c(), or column names get mangled.

## Confusing docs
- ?DesignFixedRerandomization: no guidance on choosing obj_val_cutoff for a target acceptance rate. prop_acceptable's "large-draw limit" caveat hides that the observed assignment is always an r = 1 draw (F2).
- ?DesignFixedOptimal: "always [MILP] for abs_sum_diff" with no size caveat or time limit (F4); the diagnostics' objective_value scale is undocumented (F5).
- Help for compute_rand_bootstrap_confidence_interval was not found from ?DesignFixedOptimal; I had to find the method name via ls() on the inference object.
- The error message for a randomization test on DesignFixedOptimal suggests asymptotic and plain bootstrap but not the bootstrap randomization test that ?DesignFixedOptimal says is available.

## Run 2026-11-28 (run 46127655814, 4adb1f1d, ok)

## Covered
- DesignFixedBlocking: `strata_cols` (continuous, categorical-integer, both), `preferred_num_bins_for_continuous_covariate = 4`, `B_target` (2/3/4/5/7/8/14/20), `exact_num_blocks`, `equal_block_sizes = FALSE`, user `m` (with and without `n`), `summarize_blocks()`, `prob_T = 0.4`.
- DesignFixedOptimal: A-optimality with `interest = ~weight`, `"weight"` and `"all"`; `prior_precision` scalar and matrix (wrong dimension and negative errors); `standardize_covariates = FALSE`; `solver_args` (`n_chains`, `max_iter`, `milp_time_limit`, unknown-key and `roi_solver` validation); `mirror_coin = FALSE`; exact MILP/Dinkelbach vs annealing at n = 16; `prob_T = 0.25/0.4`; custom-objective argument validation; bootstrap-randomization CI and p.
- GreedyDOptimal with `prior_precision` 5/100/1e4 (draws differ from the no-prior design as documented); Greedy `design_formula = ~ weight + age + I(weight^2)`.
- Missing covariates: `missingness_method` impute/drop_column/error × `include_is_missing_as_a_new_feature` for Rerandomization, Greedy, Optimal and BinaryMatch.
- `w_precomputed` validation (2/0 coding, wrong length, logical); a null effect with Rerandomization `prop_acceptable` at `prob_T = 0.4`.
- Bootstrap CI and p across all fixed designs at `n = NULL` vs `n = 40`.

## Not reached
- BlockedCluster, Cluster, Factorial, OptimalBlocks; custom C++ objective compile and run; `brt_solver` / `brt_max_iter`.
- Size or coverage of the bootstrap-randomization CI for DesignFixedOptimal (a single null data set gave p = 0.02 for the unadjusted mean difference: worth a size simulation).
- Do other covariate-free designs (Bernoulli at `n = NULL` was fine) or blocking-capable classes share F4's block-id bug in the jackknife or the m-out-of-n bootstrap?
- iBCRD `capabilities()` lists "blocking" only when `n` is given: is it treated as one block?

## Workarounds
- For blocking on a continuous covariate with ties at the bin edges, quantile bins cannot be equal-sized: use `m = rep(1:K, each = n/K)[rank(x, ties.method = "first")]` with `n = n`.
- Pass `n = nrow(X)` to DesignFixediBCRD before using any bootstrap (F4).
- A BCa boundary warning at small B returns NA. The default B = 501, or `type = "percentile"`, fixes it, as the warning says.
- Bootstrap draws use the global RNG: `set.seed()` right before the inference call makes results reproducible.

## Confusing docs
- ?DesignFixedBlocking: the default `B_target` is given two ways (largest divisor ≤ floor(sqrt(n)) with `n` known, floor(sqrt(n)) with `n = NULL`), and the "always satisfies equal_block_sizes" claim only concerns divisibility. Quantile bins on real data rarely give equal sizes.
- ?DesignFixedOptimal: for `objective = "D"`, `objective_value` is w'Pw (≈ n_T²/n + imbalance), the minimized form, not s(w); "other objectives report the solver's value" leaves this to guesswork.
- ?DesignFixedGreedy / ?DesignFixedGreedyDOptimal point to internal files (`fix_design_hierarchy.md`, `package_metadata/...`) that users cannot read.
- ?Design `missingness_method` says it applies "when building the model matrix for inference", but it also determines the covariates that the balance criteria (rerandomization, greedy, optimal) use.

## Run 2026-12-19 (run 50452265579, e2de5c19, ok)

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

## Run 2027-01-02 (run 53267381260, 43174cd4, ok)

## Covered
- OptimalBlocks K-way with the new `dist = "mahal"` default: scale invariance, single covariate `mahal` = `euclidean`, equality with `anticlust::balanced_clustering` on whitened (`mahal`) or raw (`euclidean`) covariates, factor + constant covariate, ompr = K-way at n = 12, BRT replay time (~2 s for B = 199).
- DesignFixedBlockedCluster: mice-in-cages with sex strata; unequal cluster sizes with prob_T = 1/3; the nested-cluster error; all `set_m()` rules; every jackknife `unit`; CR2 equal to clubSandwich; cluster bootstrap; randomization CI.
- DesignFixedCluster (n = NULL, unequal cages, CR2 vs clubSandwich, `model_formula` with the cluster column) and DesignFixedFactorial (odd n, `get_w_factorial`, >2 cells refused).
- DesignFixedOptimal `objective = "custom"`: cppXPtr vs source string (identical draws), what X the function sees (raw covariates, no intercept), signature/R-function refusals, prob_T = 0.4, BRT.
- Size at τ = 0 (200 reps): Optimal + BRT 0.040, Rerand prop_acceptable 0.040. 60-rep width/coverage Monte Carlo over 9 designs.
- BRT CI is exactly shift-equivariant; it agrees with `compute_pval(delta = τ)`.

## Not reached
- Optimal BRT coverage at τ ≠ 0 with B ≥ 999 and ≥ 300 reps (0.883 in 60 reps at B = 99, probably Monte Carlo granularity).
- Custom C++ objective returning NaN/Inf or throwing; custom objective with `mirror_coin`.
- OptimalBlocks `bootstrap_type` other than within-blocks; OptimalBlocks with missing covariates.
- Jackknife `unit = "block"` reference (normal with 5 blocks) on OptimalBlocks/BlockedCluster: is it deliberate?

## Workarounds
- Cluster jackknife on DesignFixedCluster uses a normal reference; pass a numeric `df = G - 1` to `edi_wald()` (`df = "clusters"` is refused).
- Use B ≥ 999 for `edi_rand_bootstrap` when checking coverage: at B = 99 p-values move in steps of 0.02.
- Check `procedure_used(result)` to see which SE a class actually used on a cluster design; the design pages are out of date.

## Confusing docs
- ?DesignFixedOptimal `custom_objective`: "X is the design's model matrix" does not say that it has no intercept and is not standardized (observed: raw covariate columns only).
- ?DesignFixedCluster "Cluster-aware asymptotic inference" lists only OLS/Lin as cluster-robust; RobustRegr/QuantileRegr (CR1) and AverageDiff (CR2b) are too (F3).
- ?DesignFixedOptimalBlocks requires B when n = NULL ("requires B when n is not supplied"), while the generic `n` docs suggest n = NULL is always resolved from X_all.
