## Covered
- EDI 1.0.7's unified verbs (`compute_*(procedure = edi_*())`) across all 12 non-KK incidence classes, on iBCRD 75/75 rare-event and zero-cell data. Unadjusted cross-checks use `model_formula = ~ 1`; adjusted ones use the default formula.
- `edi_wald(se = )`: class_default / classical / HC0 / HC2 / HC3, and explicit `df` (Inf, 30) on GComp RR, checked against the documented log-scale formula.
- Duality of CI vs p-value at the CI bounds for MN, Newcombe, Wald, the score / LR intervals of LogRegr / LogBinomial / BinomialIdentity, and ExactFisher (central CI with a minlike p, as in `fisher.test`).
- `edi_randomization(enumeration = "exact", max_N_W_exact_enumeration = )` on an n = 16 iBCRD: equals the hypergeometric / Fisher p (two-sided and one-sided). Covered for Wald, LogRegr (score and estimate statistics), RiskDiff and Newcombe.
- Zhang on Bernoulli `prob_T = 0.4`: `combination` Fisher / Stouffer, one-sided (a one-sided Stouffer is refused, as documented).
- DesignFixedBinaryMatch, rare and d+ = 0: ExactBinomial, matched ExactFisher (nonzero delta refused), Zhang (pairs only), all 9 KK classes.
- Jackknife units on iBCRD vs Bernoulli; `estimate_type = "jackknife_bc"`; Bayesian bootstrap; parametric-bootstrap LR; bootstrap types percentile / basic / bca / studentized on the RD.
- LogRegr `estimand = "marginal_mean_diff"` / `"marginal_ratio"` vs the GComp classes; InferenceSuite with `procedures = list(...)` and `quantities`.

## Not reached
- CMH / ExtendedRobins / stratified Fisher on DesignFixedBlocking under the new API (including `resample = "within_blocks"`).
- `edi_subsampling()`, `edi_bootstrap(m = "auto")`, `edi_rand_bootstrap()`, `edi_asymp(test = "lik_ratio_bartlett")`, `edi_wald(information = "fisher")` on Probit / LogBinomial.
- Whether `edi_randomization(r = 500, enumeration = "exact")` should refuse or warn: it silently uses all N_W − 1 assignments (the spec shows r = 12869).
- Wald / Newcombe accept `delta` outside [−1, 1] for the RD (Wald p = 0, Newcombe p = 1e-300). MN errors at delta = ±1 with "could not compute a finite score statistic". Decide whether either is a finding.
- The Miettinen-Nurminen class's `edi_wald()` (class_default with a t(148) reference) is not the MN interval. Its SE is undocumented in what I read.

## Workarounds
- In 1.0.7 the old `compute_*_confidence_interval()` methods are gone. Use `inf$get_supported_values(family, arg, verb)` to see which procedures a class accepts, and `procedure_used(result)` to see what ran.
- To test a non-unit RR null, use `InferenceIncidLogRegr$compute_pval(delta = log(RR0), estimand = "marginal_ratio")`; GComp RR refuses any `delta != 0` (F1).
- Zero-cell OR/RR: ExactFisher / Zhang give valid exact CIs with a `-Inf` bound; `edi_randomization()` works for p-values on every class. Every bootstrap fails on these data.
- To turn an `edi_result` into plain numbers for comparison, use `as.numeric(x)`; `attr(x, "nonestimable_reason")` holds the reason.

## Confusing docs
- `?edi_wald` is one long page for all procedure constructors (about 600 lines). The incidence-specific refusals (randomization CI, nonzero delta) are only summarized there as "incidence keeps its 1.0.x refusals".
- `?InferenceIncidGCompRiskRatio` Description: ratio-scale `delta` with default 1 (false, F1).
- The default `model_formula` silently adjusts for every design covariate, even in the RiskDiff / LogRegr defaults. The cookbook does not mention this, and an unadjusted comparison with `lm(y ~ w)` will be off in the third digit.
- InferenceSuite marks separated fits "ok" in the status column while listing them as "left out of the combined p-value" below the table.
