## Covered
- `ObservationalDesignBlocks` with an incidence outcome (6 unequal clinics). Logit = `glm`. Block jackknife = hand leave-one-clinic-out (SE and bias-corrected estimate). Subsampling CI and p-value, m-out-of-n bootstrap (`m = "auto"`, integer `m`), `get_subsampling_sensitivity()`.
- `ObservationalDesignMatching` built from a real `optmatch::pairmatch` result, reordered so each pair's rows are adjacent. Ordinal PO = `polr`, HC1 = sandwich on `polr` with k = coefficients + cutpoints. Proportion outcome with `InferencePropZeroOneInflatedBetaRegr`, `estimand = "marginal_mean_diff"` (Wald and bootstrap). Invalid pair `w` is now rejected.
- `DesignFixedCluster` with an existing assignment: within-cluster-varying `w` rejected. CR2 = `clubSandwich` (Satterthwaite). Exact randomization enumeration = hand `combn()`. Cluster jackknife and cluster bootstrap.
- Interval-censored survival (visit grid, right-censored after the last visit) on `ObservationalDesignBlocks`: Weibull = `survreg(type = "interval2")`, Cox = `icenReg::ic_sp`. KM-median and RMST refusal messages followed literally.
- A single treated subject (OLS, Lin, AvgDiff, PooledVar) and 3 treated out of 30. Bootstrap with a small treated arm (F2).
- Full `InferenceSuite` on `ObservationalDesignBlocks` (`B = 199`, `r = 99`): about 9 minutes.
- `get_procedure_validity()` on `ObservationalDesign`: says nothing design-specific ("class and design not examined").

## Not reached
- Does the delete-1 jackknife with one treated subject hit the same all-control-refit problem as F2? Do logit and other GLM bootstraps behave like OLS (covariate slope reported) when a resample has no treated?
- `DesignFixedBlockedCluster` with an existing assignment. Unequal allocation per stratum in `DesignFixedBlocking`.
- `ObservationalDesignBlocks` + `InferenceSuite` with `formulas = c(~ 1, ~ .)` and `html = TRUE`.
- `estimand = "marginal_ratio"`, and the marginal estimand on count hurdle / ZIP classes with observational designs.
- Proportion beta-regression cross-check (`betareg` not installed).

## Workarounds
- The CI of a suite result is in the `lower` / `upper` columns, not `value`. Save `suite$get_results()` to RDS right away, because a full suite run takes minutes.
- icenReg formulas need `data =`. Build a data frame for the cross-check.
- For a small treated arm, don't trust the OLS bootstrap. Check `attr(ci, "edi_draws")` and `attr(ci, "diagnostics")$usable_replicates`, or use Wald or jackknife.
- For a cluster bootstrap on observational clustered data: `DesignFixedBlocking(m = cluster, equal_block_sizes = FALSE)` plus `edi_bootstrap(resample = "resample_blocks")`, ignoring that design's randomization procedures.

## Confusing docs
- `?ObservationalDesignBlocks` says the blocks can be clusters and that the bootstrap respects them, but only `resample = "design_default"` is offered. `?edi_wald` (`resample`) says the other two values just need a blocking design.
- The SE label printed for OLS on `DesignFixedCluster` is `"CR2b"`, while `?DesignFixedCluster` says "CR2".
- `?InferenceIncidCMH`: the restriction to equal block sizes shows only through the formula's "(common) block size". `?InferenceSuite` says CMH "works on both blocking and non-blocking designs".
- `edi_wald(se = ...)` labels appear on rank tests (Wilcoxon prints `edi_wald(se = "class_default")`).
