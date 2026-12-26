# Learnings: ordinal

Appended by each weekly docs-only scenario run.

## Run 2026-11-21 (run 44883784401, 8d8c5f78, ok)

## Covered
- DesignFixedBernoulli (n = 90, unequal arms 37/53), 5 levels with level 5 empty in the treated arm, 3 covariates.
- Wald and LR CI/p for PO, AdjCat, Cloglog, Probit, Cauchit, ContRatio and Stereotype. Score, gradient and Bartlett-approx too for PO and the other links.
- PPO with `nonparallel` = empty / "base_pain" / c("age","female") / "treatment" (warns) / an unknown name (silently accepted, F2). Also `benchmark_asymp_two_sided_pval_breakdown()`.
- GComp mean-score diff (checked against clm + delta method), JT (asymptotic, exact, rand), Ridit (control/treatment/pooled reference, bogus reference rejected), and InferenceAllSimpleWilcox.
- Resampling: bootstrap (BCa default, percentile, basic), Bayesian bootstrap, jackknife, rand p (two-sided/less, delta), param bootstrap p/CI, LR bootstrap p/CI, subsampling CI.
- Options: alpha (0, 1, 1.5, -0.1), delta, set_testing_type, set_information_preference (affects score tests only, as documented), set_optimization_alg, smart_cold_start_default, and model_formula (~1, ~bp+I(age^2), ~bp*female).
- Response codings: 0-based and negative are rejected; gaps (1,2,4,5,6), shifted (11..15), double and ordered factor work; an unordered factor, character, non-integer or NA is rejected with a clear message. Also K = 2, a constant y (F8) and quasi-separation (F9).
- InferenceSuite with `inference_params` for PPO, and the combined-evidence CCT (F10, F11).

## Not reached
- KK-design ordinal classes: KKCLMM (logit/probit/cloglog/cauchit), KKGEE, KKGLMM, KKCondAdjCatLogitRegr, PairedSignTest.
- Blocking/cluster designs with ordinal outcomes, and sequential designs (cookbook's KK14 example).
- `InferenceSuite` `combined_evidence_weighting = "equal"/"custom"`, `formulas`, `html`/`plots` output.
- Missing covariates (`missingness_method`) with an ordinal outcome.
- The meaning of `delta` in randomization tests for ordinal coefficients, and `transform_responses`.
- Stereotype with several covariates; Bartlett exact on any ordinal class.
- How often the R6 estimate is under-converged (F5) at larger n, and whether `harden = FALSE` on AdjCat/ContRatio changes it.

## Workarounds
- `run_all_inference()` errors unless `screen = TRUE` or `html = TRUE`.
- `compute_param_bootstrap_pval()` has no default for `delta` (documented); pass `delta = 0`.
- Cloglog default BCa bootstrap returns NA with a boundary warning on this data; `type = "percentile"` works, as the message says.
- Sign conventions: the C++ backends `fast_ordinal_*_cpp` use P(Y<=k) = F(alpha_k + x'b), the opposite of the R6 classes and clm. The default lbfgs on the backend often hits `maxit = 100` with `converged = FALSE`; `optimization_alg = "newton_raphson"` converges to clm.
- Without `inf$set_seed()`, Bartlett-approx (Monte-Carlo) p-values differ between fresh objects; call `set_seed()` first.
- Rendering help pages with `tools::Rd2txt(tools::Rd_db("EDI")[["X.Rd"]])` into text files makes grepping docs fast.

## Confusing docs
- ?InferenceOrdinalPropOddsRegr / Cloglog / OrderedProbit / Cauchit have no `$new()` section; the inherited ?Inference constructor lists `harden` and `seed`, which they reject (F4).
- ?InferenceOrdinalPartialProportionalOddsRegr: `des_obj` is described as "A completed DesignSeqOneByOne object", but fixed designs work. The t(n-1) reference is not mentioned (F1).
- ?Inference `get_estimand()`: "conditional" just means "the class's default". InferenceOrdinalGCompMeanDiff (a marginal standardised estimand) reports "conditional", which is misleading.
- ?Inference `get_summary()`: says the full coefficient table is shown when available, but the ordinal regression classes show only the treatment row.
- ?InferenceOrdinalCloglogRegr and ?InferenceOrdinalStereotypeLogitRegr cite "EDI 1.0.5 null study" / "Since EDI 1.0.5", while the installed version is 1.0.4.
- `get_optimization_alg()` returns NULL until `set_optimization_alg()` is called. ?Inference says it returns the optimizer used.
- The JT exact p-value uses two-sided = 2·min(one-sided); coin's exact WMW uses |U - mu|. This convention isn't documented (F12).

## Run 2026-12-05 (run 47501632286, 50b927ec, ok)

## Covered
- KK14 (n = 90) with every KK ordinal class: KKCLMM (logit/probit/cloglog/cauchit), KKGLMM, KKGEE, KKCondAdjCatLogitRegr, PairedSignTest. Cross-checked against clm/clmm (`get_matching_cluster_ids()` as the cluster id), multgee::ordLORgee, survival::clogit on the stacked expansion, and a manual sign test.
- KK CLMM `compute_rand_two_sided_pval(type = "score")` (fast, ~0.3 s vs 34 s at r = 199), `alternative = "less"`, delta ≠ 0 (clear error), `transform_responses` with score (clear error), and `compute_rand_confidence_interval` (not offered, clear error).
- KKGLMM `compute_lik_ratio_*`, `compute_score_two_sided_pval`, `compute_gradient_two_sided_pval` (match clm); `use_rcpp = FALSE` on KKGLMM (broken, F4) and on KKCLMM (works).
- Jackknife (`compute_jackknife_wald_confidence_interval` / `_two_sided_pval` / `compute_jackknife_std_error`) and Bayesian bootstrap on the KK classes.
- DesignFixedBinaryMatch (n = 90, 45 pairs) with all KK ordinal classes plus percentile bootstrap and randomization p.
- GComp: delta method vs clm (default, `~1`, `~age`), gap/shifted/ordered-factor codings, bootstrap, Bayesian bootstrap, jackknife, rand p (also with delta = 0.3), and separation.
- Missing covariates: `missingness_method` = impute / drop_column / error, and `include_is_missing_as_a_new_feature` TRUE/FALSE (`get_X()` shows the `*_is_missing` columns).
- Coding invariance: PO/GComp estimates change with the numeric coding of the levels (part of known F5).

## Not reached
- KK21 / KK21stepwise designs, blocking/cluster designs with ordinal outcomes, and InferenceSuite `combined_evidence_weighting`.
- KK CLMM with a real between-pair variance (simulate a pair random effect so sigma_b is not on the boundary) and compare with clmm. All my data had sigma_b ≈ 0.
- Separation on the KK classes (KKGEE documents `edi_logistic_separation_warning`; untested).
- `ordinal_levels`: only on the abstract Design; check whether any concrete design accepts it.
- PairedSignTest with all pairs tied (documented nonestimable path) and `harden`.

## Workarounds
- The KK designs reject the nonparametric bootstrap (documented). Use DesignFixedBinaryMatch for bootstrap with matched pairs, or the Bayesian bootstrap/jackknife on KK14.
- For a KKGLMM LR test, call `compute_lik_ratio_two_sided_pval()` directly; `set_testing_type()` does not reroute the asymp methods (F3).
- To find which multgee LOR structure KKGEE uses, compare numbers: it matches `LORstr = "uniform"`.
- Printing an R6 *object* (not the generator) lists public method signatures. This is a handy, allowed way to find method names (e.g. that `compute_jackknife_confidence_interval` does not exist; the name is `compute_jackknife_wald_confidence_interval`).

## Confusing docs
- ?InferenceOrdinalKKCondAdjCatLogitRegr: says the stratum is the matched pair with common cut intercepts. The numbers match pair × cut strata (F1).
- ?InferenceOrdinalPairedSignTest: says the nonparametric bootstrap "resamples matched pairs and reservoir subjects". Reservoirs exist only on KK14/KK21, where the bootstrap is not supported ("This method is not supported for DesignSeqOneByOne designs").
- ?InferenceOrdinalGCompMeanDiff: refers to behaviour "before EDI 1.0.6, v1.0.6-TODO-380" while the installed version is 1.0.5.
- ?InferenceOrdinalKKGEE: does not say which `LORstr` is used, or what `compute_asymp_two_sided_pval(delta != 0)` does (it errors with "TO-DO", F5).
- ?Design `$new()`: documents `ordinal_levels`, but concrete designs (DesignFixedBernoulli) reject it, and ?Design is marked internal/abstract.
- ?InferenceOrdinalKKGLMM: `get_supported_testing_types()` lists lik_ratio etc., but `supports("lik_ratio")` is FALSE.

## Run 2026-12-26 (run 51913558291, 7a9736e7, ok)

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
