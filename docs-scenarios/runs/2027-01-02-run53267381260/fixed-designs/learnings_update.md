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
