## Covered
- EDI 1.0.6 unified API: `compute_ci/pval/se(procedure = edi_wald()/edi_bootstrap()/edi_jackknife()/edi_randomization()/edi_exact())`, `procedure_used()`, `attr(result, "estimand")`, `get_supported_values()`.
- Randomization p-value for incidence on the 2 x 2 main-effect design (now works). Cross-checked by hand with `edi_randomization(permutations = D)` for both `statistic = "score"` (the default) and `"estimate"`. The redraws keep 50/50 per level of the other factor.
- Every `se` type on RiskDiff, LogRegr and GComp checked against sandwich / clubSandwich (HC2 + Bell-McCaffrey = clubSandwich CR2 Satterthwaite with singleton clusters).
- LogRegr `estimand = marginal_mean_diff / marginal_ratio` vs hand g-computation; GComp refuses marginal estimands.
- Interaction with EDI pieces: the difference of simple effects (RiskDiff per B level on DesignFixedFactorial with `w_precomputed`), and the XOR contrast `C = 1{A==B}` blocked on A with A and B as covariates (2 x coefficient = lm A:B, with an identical HC0 CI).
- Unequal B (`prob_T = 0.3` within A): the main-effect analysis with `equal_block_sizes` TRUE/FALSE. CMH/ExtendedRobins refuse; RiskDiff, Fisher and SimpleAverageDiff work; the LPM estimand becomes precision-weighted.
- `factors` edge inputs (2L, 2+1e-12, NA, "2", c(2,2), TRUE, unnamed vector, duplicate names, Inf, -2); `design_formula` and `missingness_method` on DesignFixedFactorial.

## Not reached
- Continuous or count outcome on the 2 x 2 recipe with the randomization CI and `delta` (rand CI is unsupported for incidence, so this needs a non-binary response).
- Coverage simulation of the XOR-contrast interaction CI and of the unequal-B main effect.
- `get_summary(procedure = edi_bootstrap())` covariate rows (the other factor's effect) on LogRegr; `estimate_type = "jackknife_bc"`.
- `edi_randomization(on_search_failure = )`, `enumeration = "exact"` on a small 2 x 2 (n = 12) where exact enumeration is feasible.
- `get_procedure_validity()` on the main-effect objects; `InferenceSuite` with the new API.

## Workarounds
- Interaction on the RD scale inside EDI: treatment `C = as.integer(A == B)`, `DesignFixedBlocking(strata_cols = "A")`, X containing factor A and factor B, RiskDiff with `edi_wald(se = "HC0", df = "normal")`. Then 2 x the estimate and CI = `lm(y ~ A*B + covs)` with vcovHC HC0.
- For the HC0 interval that the help Descriptions promise, pass `edi_wald(se = "class_default")`; the default is HC2.
- Randomization CI is unsupported for incidence: use the percentile bootstrap (`edi_bootstrap(type = "percentile")`; the default BCa is NA on 2 blocks) or `edi_exact()` on ExactFisher.

## Confusing docs
- `?InferenceIncidRiskDiff` / `?InferenceIncidGCompRiskDiff`: the Description says HC0 and the `se = "auto"` bullet says HC2 (F1).
- About 50 class pages, section "Score randomization test", say "Opt-in (the default statistic is unchanged)"; `?edi_wald` `statistic` says auto = score (F3).
- `?InferenceMarginalEstimand`: the Returns text exposes internals (`EDI_ESTIMAND_SCHEMA`, `unified_api_estimand.R`, private `get_supported_estimands_impl()` overrides).
- `?Design` and `?DesignFixedBlocking` still talk about "1.0.4/1.0.5/1.0.6 changes" and dev builds, which is hard to map to the installed 1.0.6.
- `?Inference` `get_summary()` text is cut off mid-sentence: "two Wald confidence-interval columns at the 95 With any of the unified arguments...". A `%` probably got lost in the Rd.
