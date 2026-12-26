## Covered
- 1.0.7 unified verbs on every fixed-design ordinal class: `compute_estimate/se/ci/pval(procedure = ...)`. The old `compute_asymp_*`, `set_testing_type`, `benchmark_*` and `get_supported_testing_types` are gone. Use `get_supported_values(family, arg, verb)`.
- `edi_wald(se =)` on PO: auto = HC1 (normal reference). class_default and classical = polr SE. HC0 = `sandwich::sandwich(clm)`. HC1 uses n/(n − p) with p counting the cutpoints (8 here). On DesignFixedCluster, auto = CR1 with t(G−1), and CR0a/CR0b/CR1 match `sandwich::vcovCL(type = "HC0", cadjust = FALSE)` × factors exactly.
- `edi_asymp(variance =)`: the default for LR and score is "robust" on PO (p 9.9e-4 vs 1.6e-4 for model), so pass `variance = "model"` to match clm/polr. LR CI (model) = polr profile CI to 4 digits.
- PPO vs `clm(nominal = )` (exact). VGAM's partial-parallel fit was invalid on this data and EDI moved to clm as documented.
- ContRatio = unconditional stacked glm / `VGAM::cratio`, not clogit (F1). AdjCat = `VGAM::acat(parallel = TRUE)`.
- JT exact one-sided = `coin::wilcox_test(distribution = "exact")` (use wilcox_test, not independence_test on raw codes). JT exact = randomization exact on iBCRD.
- Exact randomization enumeration works on DesignFixediBCRD (N_W 924), small DesignFixedBlocking (216) and DesignFixedCluster (48,620). `enumeration = "auto"` uses Monte Carlo above `max_N_W_exact_enumeration` = 10,000.
- InferenceSuite `combined_evidence_weighting` "equal"/"custom" (matches a manual CCT), its input validation, and `formulas = list(~1, ~x)`.
- Separation and constant-y behaviour of every link class (F3, F5).

## Not reached
- DesignFixedBlockedCluster, KK21 / KK21stepwise, sequential non-KK designs (Efron, Atkinson) with ordinal outcomes.
- Missing response values; `missingness_method` with the 1.0.7 verbs.
- Score-interval and Bartlett-approx CI cross-checks; `edi_param_bootstrap()` CI vs a hand-rolled LR-bootstrap.
- Ridit / JT on cluster designs with `edi_wald(se = edi_jackknife(unit = "cluster"))`, which their warning suggests.
- How blocks enter the ordinal model on DesignFixedBlocking (EDI uses the site code as a linear numeric covariate). Try a character `site` column.
- Stereotype class with fewer covariates (it dropped age and female here).

## Workarounds
- `run_all_inference()` still needs `screen = TRUE` or `html = TRUE`. The wide table is `suite$get_results(wide = TRUE)` (a suite method, not on the returned list).
- `DesignFixedBlocking` with unequal site sizes needs `equal_block_sizes = FALSE`. The error says so, and it works.
- To get the model-based (polr) SE/CI, pass `edi_wald(se = "class_default")`. The printed spec of every result (`attr(x, "spec")`) shows what "auto" resolved to.
- The `jackknife_bc` estimate is `compute_estimate(estimate_type = "jackknife_bc")` (not in the Usage line but works). `compute_ci(estimate_type = "jackknife_bc")` is refused because that type has no SE.
- The parametric-bootstrap LR CI at the minimum B = 39 returned NA. B = 199 worked.

## Confusing docs
- ?Inference `get_coefficients()` says it gives the full coefficient vector for model-based classes, but it returns NULL (as does `get_vcov()`) on InferenceOrdinalPropOddsRegr. `get_summary()` shows the treatment row only, yet its header says "HC1 sandwich on every row".
- ?Inference `compute_estimate()`: the Usage line has only `estimate_only`, but the text (and ?Inference `get_supported_estimate_types()`) calls `compute_estimate(estimate_type = ...)`, which works.
- ?InferenceOrdinalContRatioRegr: "conditional logistic regression on the expanded data" (F1).
- InferenceSuite labels the same Mann-Whitney quantity (Ridit −0.235, JT −0.235) as two estimands ("mann whitney effect", "stoch ordering trend"), so estimand-grouped weighting counts it twice.
- Jackknife refusal on `compute_ci(procedure = edi_jackknife())` suggests only bootstrap/asymptotic. `edi_wald(se = "jackknife")` (or `se = edi_jackknife(...)`) works and is not mentioned.
