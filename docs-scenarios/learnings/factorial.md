# Learnings: factorial

Appended by each weekly docs-only scenario run.

## Run 2026-11-18 (run 44358267779, 4ce2b712, ok)

## Covered
- Binary (incidence) outcome on the article's 2 x 2 recipe (DesignFixedFactorial for A, then DesignFixedBlocking on A for B), n = 200, plus n = 198 (unequal cells) and n = 40 (zero events in one arm, NA covariates).
- `factors` input validation: 2x2, 3 levels, `list(a=2,b=1)`, unnamed `list(2)`, non-list, character, 2.5, 0.5*4, negatives.
- `get_w_factorial()` before/after assignment, `seed=` reproducibility, `draw_ws_according_to_design()` cell counts on the main-effect design.
- Main-effect classes: IncidRiskDiff, GCompRiskDiff/RiskRatio, CMH, ExtendedRobins, LogRegr (all 3 estimands), ExactFisher, Newcombe, Miettinen-Nurminen, Wald, BinomialIdentityRiskDiff, SimpleAverageDiff; all cross-checked against lm+sandwich / glm / mantelhaen.test / DescTools.
- Bootstrap CI types percentile/studentized/basic/bca and p-value types; jackknife units auto/block/observation; `model_formula = ~ B` and `~ 1`.

## Not reached
- Continuous or count outcome on the 2 x 2 recipe (randomization test should work there; check rand CI with `delta`).
- `prob_T != 0.5` in the B step, `m =` explicit blocks instead of strata_cols, `missingness_method` options, missing responses.
- `InferenceSuite` over the main-effect design; Bayesian bootstrap; `compute_rand_two_sided_pval(type=)` on a Bernoulli design where Zhang is allowed.
- Coverage simulation of the per-factor blocked analysis vs lm with interaction.

## Workarounds
- Binary outcome: no randomization test on these designs (F1); use InferenceIncidExactFisher (`compute_exact_confidence_interval()`, `compute_exact_two_sided_pval_for_treatment_effect()` — the latter name is only in the help Example) or CMH, and `type = "percentile"` bootstraps (default BCa is NA with 2 blocks).
- `model.matrix(glm_fit, newdata)` ignores newdata: build counterfactual matrices with `model.matrix(~ formula, d1)` when hand-checking g-computation SEs.

## Confusing docs
- `?InferenceIncidExactFisher`: lists no exact CI / p-value methods under Methods; method names only discoverable from `capabilities()` and the Example.
- `?InferenceIncidRiskDiff` `compute_rand_two_sided_pval(type=)`: valid values never listed.
- `?DesignFixedBlocking` / `?InferenceRand` refer to "Changed in 1.0.5"/"Before EDI 1.0.5" while installed version is 1.0.4.
- Bootstrap p-value `type` set (`percentile, symmetric, studentized, bootstrap-t, bca`) differs from CI `type` set (adds `basic`, `symmetric-percentile-t`, ...).
- `?DesignFixedFactorial` and the rand-CI error message point to internal `package_metadata/...md` plan files a user cannot read.

## Run 2026-11-28 (run 46127655814, 4adb1f1d, ok)

## Covered
- InferenceSuite on the 2 x 2 main-effect design with `methods = c("wald","exact")` (the default runs 323 rows, ~25 min; always restrict `methods`). `run_all_inference(screen = FALSE, html = FALSE)` errors: one of them must be TRUE.
- Estimand labelling: `get_estimand()`, `get_supported_estimands()`, `set_estimand()` on LogRegr (3 estimands) vs GComp/CMH/RiskDiff (always "conditional"), and the suite's `estimand` column.
- LogRegr marginal SE = delta method with model vcov; GCompRiskDiff SE = delta method with HC0 (both match by hand).
- ExactFisher on DesignFixedBlocking(strata_cols) = `mantelhaen.test(exact=TRUE)`; with `m=` = pooled `fisher.test`.
- `prob_T = 0.3` in the B step, `m =` blocks (+ errors without n / wrong length), `missingness_method` impute/drop_column/error, NA strata value, NA incidence response, unbalanced `w_precomputed`, `n = NULL` with odd n, Bayesian bootstrap, jackknife units incl. `observation_within_block`.
- Coverage sim (300 reps) of RiskDiff/CMH/GComp main effects: 0.93-0.95.

## Not reached
- Continuous or count outcome on the 2 x 2 recipe with rand test and rand CI with `delta` (still untested).
- Main-effect analysis when B was assigned with `prob_T = 0.3` (unequal arms in the B design), and coverage there.
- `equal_block_sizes = FALSE` with unequal cells (n = 198) together with `m =`, and how CMH/ExtendedRobins react.
- `InferenceSuite` `combined_evidence_*` options and `classes=` validation messages.
- `get_procedure_validity()` on the main-effect objects.

## Workarounds
- Interaction: `lm(y ~ A*B + covs)` + `sandwich::vcovHC(type = "HC0")` (RD scale) or `glm` logit; EDI refuses `w` in `model_formula`.
- Fisher with blocks: give the other factor in `X` + `strata_cols`, not `m =`.
- Jackknife on a 2-block design: `unit = "auto"` / `"observation_within_block"`.

## Confusing docs
- `?Inference` `get_estimand()`: "conditional" is a placeholder for "the class default", which is wrong for marginal classes (GComp); the suite uses a different vocabulary (`log_odds_ratio_marginal`, `mean_difference`, `RR`).
- `?InferenceIncidExactFisher`: "per block-defining covariate stratum" quietly excludes `m =` blocks.
- `?Design` `missingness_method = "error"`: "thrown as soon as any missing value is detected", but the design accepts the data and the error fires only at `Inference$new()`.
- The NA-response error points to a web article (`missing-covariates.html`) that is not an installed vignette.

## Run 2026-12-19 (run 50452265579, e2de5c19, ok)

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

## Run 2027-01-02 (run 53267381260, 43174cd4, ok)

## Covered
- EDI is now 1.0.7. Closed findings 44358267779-f1/f2/f3/f4/f6/f7 all verified fixed in the direct verbs.
- `get_procedure_validity()` / `get_inference_procedure_validity()` on the main-effect objects (RiskDiff, GComp, CMH, LogRegr, ExactFisher), with a design object and with a class name, and with `procedure = "rand"` and bad labels.
- `estimate_type = "jackknife_bc"`: `compute_estimate()` matches a hand delete-1 jackknife BC. Every CI/p-value/SE procedure refuses it (F3). The jackknife-Wald is centred on it anyway (F4).
- `get_summary(procedure = edi_bootstrap(type = "percentile"))` on LogRegr: covariate rows (the other factor's effect) have percentile CIs, with SE = SD of the replicates and no p-value.
- `InferenceSuite$run_all_inference(classes =, procedures = list(wald =, rand =, exact = "exact"), max_secs_per_class =)` on the 2 x 2 main-effect design takes about 10 s for 5 classes. The suite refuses the rand p-value for incidence (F5).
- `edi_randomization(enumeration = "exact")` on a 12-subject 2 x 2 (N_W = 400): matches hand enumeration and `coin` exactly. One-sided (`alternative =`) rand p-values with `permutations =`. `delta != 0` for incidence is refused with a clear message.
- The XOR-contrast interaction matches `clubSandwich` CR2/Satterthwaite. A coverage sim (300 reps, n = 200) of the RiskDiff/GComp main effects and the XOR interaction gave 0.93-0.95.
- Seed claims in the changed `?Design`, on DesignFixedFactorial and DesignFixedBlocking: the same seed gives the same w; a repeated `draw_ws_according_to_design()` repeats itself; the global RNG is reset and not restored. On Blocking, `draw(r)[, 1]` depends on r (batched draws).
- DesignFixedFactorial's default `include_is_missing_as_a_new_feature = TRUE` adds an `age_is_missing` column.

## Not reached
- Continuous/count outcome on the 2 x 2 recipe with a rand CI, `delta` and `on_search_failure = "na"/"error"` (still never tested in this area).
- `InferenceSuite` `combined_evidence_weighting = "custom"` / `combined_evidence_estimands` validation; the `formulas = c(~1, ~.)` option.
- Whether the rand two-sided p-value is 2 x min(one-sided) or the |T| rule, on an asymmetric randomization distribution with exact enumeration (my n = 12 example was symmetric).
- The article's new claim that "the nonparametric bootstrap ... is slightly conservative on this design" (DesignFixedFactorial): a coverage check.
- `get_procedure_validity()$measured` contents vs your own coverage sim (the campaign ships RiskDiff on DesignFixedBlocking at n = 200: coverage 0.959).

## Workarounds
- To see which procedures an object can really run, use `inf$capabilities()` / `supports()`, not the `supported` column of `get_procedure_validity()` (F1).
- For rand p-values in a multi-class comparison on incidence, loop over classes with `compute_pval(procedure = edi_randomization())` instead of using `InferenceSuite` (F5).
- `run_all_inference(html = TRUE, output_dir = tempdir())` loses the file when R exits (xdg-open then complains). Use a folder inside the work dir.

## Confusing docs
- `?Design` (changed): the `capabilities()` text talks about "this TODO's implementation", private fields and internal helpers. The Saving section cites `R/EDI/tests/testthat/test-save-load-design.R`, which a user does not have.
- `get_procedure_validity()` `reference` strings cite internal files (`globals.R get_bootstrap_dispatch_policy`, `inference_ext_bartlett_approx.R`). CMH reports `n_eff_rule = "n_strata"`, `n_eff = 2` for a 200-subject trial, which reads as "effective sample size 2".
- `?edi_randomization` never says how the two-sided Monte Carlo p-value is formed. Observed: 2 x min((1 + b)/(1 + r)) one-sided. With `permutations =` on n = 200 it gave 0.00599, where |T| >= |t_obs| gives 0.00899.
- `?DesignFixedFactorial` says `draw_ws_raw()` is specific to this class, but it is not in the Public methods list.
