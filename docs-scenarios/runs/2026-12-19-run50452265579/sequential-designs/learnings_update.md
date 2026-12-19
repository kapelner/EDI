## Covered
- n = NULL Efron / Atkinson / KK14 / KK21 trial with three early subjects whose outcomes arrive after enrollment ends (reverse order); interim via complete-case DesignFixedBernoulli.
- InferenceContinOLS default is now HC2 + Bell-McCaffrey df (CR2 by pairs on KK designs); cross-checked with sandwich and clubSandwich; `edi_wald(se = "class_default")` = lm (F1).
- Reusing an Inference object after an n = NULL design grows (F2).
- InferenceSuite on a complete n = NULL KK21 design (13 classes, ~23 s, all ok).
- KK21 / KK21stepwise `condition_on_ws_for_rand_tests = FALSE` under n = NULL (works, ~9 s per CI with r = 99).
- Randomization CI/p duality (p = 0.05 at the CI endpoints) on Efron OLS and KK14 KKOLSOneLik.
- `sequential_imputation = "full"` vs `"incremental"`, `imputation_refit_proportion` validation.
- n = NULL vs n = 60: identical w for Efron and Atkinson under the same seed.

## Not reached
- `get_summary()` coefficient table applies the treatment row's Bell-McCaffrey df to every row (covariate p-values differ from clubSandwich's per-coefficient df, e.g. 0.5687 vs 0.5761); check whether that is intended/documented.
- InferenceAllSimpleAverageDiff vs MeanDiffPooledVar give the same estimate but very different CIs on a KK21 design ([-0.09, 1.11] vs [-0.41, 1.43]); find out which variance AverageDiff uses on KK designs.
- BaiAdjustedTKK14 and TKK21 give identical rows on a KK21 design (still unexplained).
- A pair-preserving interim analysis for KK designs when early outcomes are late.
- Non-continuous responses under n = NULL KK21 (survival with censoring, incidence).

## Workarounds
- Interim with early late outcomes: the replay-first-k workaround fails; use the article's complete-case analysis-only design (asymptotic results only).
- To get the plain lm() analysis from InferenceContinOLS: `procedure = edi_wald(se = "class_default")`.
- Always build a new Inference object after the design changes (F2).

## Confusing docs
- `?InferenceContinOLS` Description says homoskedastic OLS SEs; `?Inference` get_vcov() says the default is the HC2/CR2 sandwich (F1).
- `?DesignSeqOneByOneKK14` burn-in text says "Bernoulli(prob_T)" though the class has no prob_T.
- There is no `Inference$get_X()`; the covariate getter is `get_covariates()`, the design getter is `get_design_object()`.
