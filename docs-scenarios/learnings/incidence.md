# Learnings: incidence

Appended by each weekly docs-only scenario run.

## Run 2026-11-21 (run 44883784401, 8d8c5f78, ok)

## Covered
- iBCRD 75/75, Bernoulli `prob_T = 0.6` and DesignFixedBinaryMatch (75 pairs), each with rare events and with a forced zero cell (`y[w == 1] = 0L`).
- Exact OR: `InferenceIncidExactFisher` (iBCRD: fisher.test; matched: exact MH) for alpha, delta and `pval_epsilon`; `InferenceIncidExactZhang` (Bernoulli/matched, all three `combination_method`s, alpha, delta); `InferenceIncidExactBinomial` (central p at delta != 0). All match fisher.test / mantelhaen.test / exact2x2 / exactci / binom.test.
- RD: Wald, Newcombe, Miettinen-Nurminen, RiskDiff (LPM HC0), BinomialIdentity, GCompRiskDiff, CMH, ExtendedRobins. All checked against DescTools::BinomDiffCI / lm+sandwich / hand formulas.
- RR: LogBinomial, ModifiedPoisson (sandwich), GCompRiskRatio, LogRegr `set_estimand("marginal_ratio")`.
- LogRegr testing types wald/score/gradient/lik_ratio/lik_ratio_bartlett_approx vs glm Rao/LRT/MASS profile; param bootstrap; nonparam bootstrap (BCa, percentile); jackknife SE.
- KK classes on DesignFixedBinaryMatch: CondLogit OneLik/IVWC/GLMM, GEE, KK ModPoisson, KK GComp RD/RR, KK Newcombe. CondLogit matches `clogit(y ~ w + age + female + strata(pid))`.
- InferenceSuite `run_all_inference(methods = c("wald","exact","score","lik_ratio"), compute_conf_intervals = TRUE)` on rare-event and zero-cell data.

## Not reached
- `compute_lik_ratio_bootstrap_two_sided_pval/confidence_interval`, Bayesian bootstrap, m-out-of-n and subsampling on incidence.
- CMH / ExtendedRobins / stratified Fisher on a real `DesignFixedBlocking` (unequal block sizes, a block with no events).
- Sequential designs (KK14, Efron, Atkinson) with incidence: Zhang with both pairs and reservoir, where `combination_method` actually matters.
- A missing covariate value (imputation path) and `model_formula = ~ 1` versus covariate adjustment for LogRegr/GComp.
- Gradient test and Bartlett-approx factor (no installed reference). `exact2x2::uncondExact2x2` could serve as an exact RD/RR reference if EDI ever adds those.

## Workarounds
- On an iBCRD design the randomization p-value is refused (see F7). `InferenceIncidExactFisher`'s exact p is the conditional randomization test for the 2x2 table. On `DesignFixedBernoulli` the default randomization p and `type = "Zhang"` both work.
- The class help pages don't document inherited methods. `ls(obj)` lists them and `formals(obj$method)` gives the signature without reading bodies.
- Rendering help to text: `tools::Rd2txt(utils:::.getHelpFile(utils:::index.search(topic, find.package("EDI"))), out = file)` makes the long R6 pages greppable.
- `run_all_inference()` needs `screen = TRUE` or `html = TRUE` (it errors if both are FALSE). Use `plots = FALSE` in CI.

## Confusing docs
- `?InferenceIncidWald` `$new()` (beyond F10) has long internal-rationale paragraphs ("Pins asymptotic CI dispatch ... SimpleMeanDifference component ... silently wins") under `new()`.
- `?DesignFixediBCRD` says "Before v1.0.6 a .5 tie was rounded up" while the installed version is 1.0.4.
- The randomization-CI error message points to an internal repo file (`R/package_metadata/new_feature_plans/v1_1_0/incidence_randomization_cis.md`).
- `?InferenceIncidGCompRiskRatio`: `delta` "Defaults to 0 for RD and 1 for RR", but the formal default is `NULL`. `?InferenceParamBootstrap`: `compute_param_bootstrap_pval(delta)` has no default, unlike every other p-value method (`delta = 0`).
- The InferenceSuite table labels `InferenceIncidLogRegr` and `InferenceIncidProbitRegr` as "logodds marginal" / "probit marginal", although their default estimand is "conditional". Exact Fisher is "logodds cond".
- Bartlett-approx (`B = 99` default) p-values vary a lot by seed (0.00024 to 0.0021 on the same data), and no page says how big `B` should be.

## Run 2026-12-05 (run 47501632286, 50b927ec, ok)

## Covered
- iBCRD with unequal arms (`prob_T = 0.6`, 90/60), rare events and a zero cell: every RD/OR/RR class, cross-checked against DescTools, lm+HC0, glm, fisher.test and the deviance LRT.
- `set_testing_type("lik_ratio")` on LogRegr, BinomialIdentity, LogBinomial and ModPoisson on zero-cell data, following the separation-warning advice. GComp has no `set_testing_type`.
- `compute_lik_ratio_bootstrap_two_sided_pval` / `_confidence_interval` (LogRegr `model_formula = ~ 1`) on rare and zero-cell data.
- DesignFixedBlocking with `strata_cols = "site"`:
  - equal 3x50 blocks with an integer site and one all-zero block: CMH matches the documented formula, stratified ExactFisher = `mantelhaen.test(exact = TRUE)`;
  - unequal 40/50/60 blocks with a factor site and `equal_block_sizes = FALSE`: CMH and ExtendedRobins refuse at `$new()`.
- DesignSeqOneByOneKK14 (67 pairs + 16 reservoir): Zhang with all three `combination_method`s reproduced by hand at many `delta`s; ExactBinomial (central p at `delta = -1`); matched ExactFisher; all of these also with a zero cell.
- Bernoulli: Zhang CI vs `exact2x2(tsmethod = "minlike")`. EDI's bound is the exact p = 0.05 point; exact2x2's is slightly conservative.
- Bayesian bootstrap (types percentile/basic/wald/bca), m-out-of-n, subsampling, jackknife, and nonparam bootstrap percentile on a 1-event arm.
- Missing covariate (imputation adds an `age_is_missing` column; LogRegr = glm on `get_X_imp()`); `model_formula = ~ 1` and `~ age`.

## Not reached
- ExtendedRobins SE verification: the formula is only "Azriel et al. 2026 Eq. 12-13", which is not in the help page.
- InferenceSuite on DesignFixedBlocking / KK14, and on unequal blocks where CMH/ER refuse.
- `DesignSeqOneByOneSPBR` / `RandomBlockSize` with ExactFisher; KK21 / Efron / Atkinson designs with Zhang.
- `weighting_unit_type` for the Bayesian bootstrap on blocked/matched designs; `bootstrap_type = "resample_blocks"`.
- Whether the Zhang CI ever comes back empty (`exact_ci_empty_acceptance_set`): this needs pairs and a reservoir that point in opposite directions.

## Workarounds
- KK structure: `des$get_block_ids()` gives the pair id, with 0 for reservoir subjects (undocumented getter). `des$get_matching_cluster_ids()` gives singletons unique ids.
- Signatures of inherited resampling methods show as `...` in `formals()`. Render `InferenceNonParamBootstrap`, `InferenceBayesianBootstrap`, `InferenceParamBootstrap` and `InferenceJackknife` with Rd2txt to see the real arguments.
- To get blocks as dummies in the regression classes, pass the site as a factor/character column (an integer code enters linearly; see F3).
- The "percentile" Bayesian-bootstrap p-value equals `2*min(mean(d - mean(d) >= est), mean(d - mean(d) <= est))`.

## Confusing docs
- `?InferenceIncidExtendedRobins` `compute_asymp_confidence_interval()`: the text under a CI method describes the randomization *p-value* contract, plus internal history ("pre-migration old-ladder behavior", "golden test", "stale copy of the old InferenceRand pin").
- `?InferenceIncidCMH`: `compute_asymp_confidence_interval()` opens with "Two-sided randomization p-value ..." before describing the Wald CI. The SE formula says n_B is "the (common) block size", which is right because unequal blocks are refused, but this is stated only on `?DesignFixedBlocking`.
- `?InferenceParamBootstrap`: the LR-bootstrap CI is "seeded with the Wald interval". On separated data that seed is about ±20 000, which explains F7's +514 bound.
- `?DesignFixedBlocking`: the "Before EDI 1.0.6" and "since EDI 1.0.6" notes appear in the installed 1.0.5.

## Run 2026-12-26 (run 51913558291, 7a9736e7, ok)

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
