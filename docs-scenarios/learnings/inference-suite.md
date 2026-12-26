# Learnings: inference-suite

Appended by each weekly docs-only scenario run.

## Run 2026-11-21 (run 44883784401, 8d8c5f78, ok)

## Covered
- Count outcome, `DesignFixediBCRD` (60/60), n = 120, NB-overdispersed counts, 2 covariates. 11 applicable classes; `unavailable_due_to_missing_packages` was empty. Suite class list equals `des$applicable_inference_class_names()`.
- Full default `run_all_inference()` (methods = NULL, CIs off, num_cores = 2): 300 rows, about 6 min. A CI-enabled run with `methods = list(wald, score, lik_ratio, jackknife, rand, bootstrap = c("percentile","bca"))`, r = B = 501: 66 rows, 2.6 min.
- `html = TRUE` (writes the file; `browseURL` fails harmlessly with no browser), `pdf = TRUE`, `save_results_as_JSON = TRUE`, `output_dir = getwd()`, `plots = TRUE` (also leaves an `Rplots.pdf` in a non-interactive session).
- `classes`, `exclude_classes` and their error messages (good: they list the valid names); unknown sentinel; type on an untyped sentinel; `B = 3` guard; `param_boot` CI `B >= 39` guard; `inference_params` with a bad class or argument (good messages); `formulas = c(~1, ~.)` and a character vector of formulas; `combined_evidence_weighting` equal/custom (custom checked by hand against the Cauchy formula: matches); `combined_evidence_estimands`; `basic_bootstrap = TRUE`; `alpha`; `max_secs_per_class`; `model_formula` (ignored, as documented).
- Reproducibility promise: a task's result is identical whether it runs alone or in the full suite, and with num_cores 1 or 2 (after `set.seed(1)`). Holds.
- Suite vs one-by-one: all deterministic rows (wald/jackknife/score/LR/gradient) agree exactly.
- Reference checks: Welch and pooled t, wilcox.test, MASS::glm.nb (LR matches; the Wald SE matches the full observed-information Hessian, not MASS's theta-fixed vcov), quasipoisson (EDI uses z, not t), sandwich HC0 for robust Poisson, pscl hurdle/zeroinfl (NB versions match model SE; the Poisson versions match `sandwich::sandwich(pscl fit)`, as their help says).
- `get_procedure_validity()` and the `regime`/`n_eff`/`size_order`/`rate_basis` columns (hurdle classes use `n_nonzero = 84`).

## Not reached
- `lik_ratio_bartlett_exact`, `exact` (no count class offers it), `param_boot` CIs, `rand_bootstrap` CIs, the slow paths in `EDI_COMPREHENSIVE_SLOW_PATHS` requested explicitly.
- Other designs with the suite: a KK matching design (adds the KK count classes), blocking/cluster designs, unequal `prob_T` (n_eff = smaller arm), a missing covariate, a null effect, small n.
- `inference_params` used to change an estimand (e.g. `estimand = "marginal_mean_diff"`) and how the suite labels and groups it (see F2).
- `combined_evidence_weights` naming a `results` key such as `"Class{wald}"` instead of a class name.
- Whether `max_secs_per_class` works with `num_cores > 1`.

## Workarounds
- To get the list of `methods` sentinels: pass a bogus one (`methods = "walds"`); the error lists them all (`EDI_INFERENCE_SUITE_METHOD_SENTINELS` is not exported).
- `screen = FALSE` alone errors; use `screen = TRUE` inside `capture.output()` for quiet scripts.
- Do not call `set_num_cores()` in a session that runs the suite with `num_cores > 1` (F11).
- NA rows in `results_table`: the reason is in `message` for real failures; rows with NA `pval` and NA `message` are CI-only types with CIs off (F1) or swallowed errors (F7).
- `unname()` values before comparing across classes (RobustPoisson names its outputs "treatment").

## Confusing docs
- `?InferenceSuite` is very long and names internals users cannot see (`inference_class_registry.R`, `infer_inference_requires_blocking_design()`, `is_inference_class_compatible_with_design_metadata()`, TODO numbers, dated change notes like "per user request, 2026-08-19").
- `?InferenceCountPoisson`: the Wald/score/LR/gradient/param_boot p-values are all max(model, jackknife), so on overdispersed data they are all identical and the `se` column (model SE) does not match the reported p or CI. The behaviour is documented, but nothing in the suite table says so; it looks like a bug at first.
- `?DesignFixediBCRD` talks about behaviour "before v1.0.6" in the 1.0.4 install (n = 21 gives 10 treated, as described).
- The suite footer says "Combined evidence against the sharp null" even when it combines weak-null asymptotic tests; the help page itself says that reading is only coherent for randomization procedures.

## Run 2026-12-05 (run 47501632286, 50b927ec, ok)

## Covered
- `DesignFixedBernoulli` with `prob_T = 0.35` (48/72), count outcome, n = 120. `get_inference_procedure_validity(des_obj, ...)` gives `n_min_arm = 48` for asymptotic procedures and `n = 120` for `rand`; hurdle classes show `n_nonzero` even for `rand` rows.
- One suite run with every family (`rand` CI, `rand_bootstrap:percentile`, `bayes_boot:percentile`, `param_boot` CI, `param_boot_direct`, `lik_ratio_bartlett_approx`, `lik_ratio_bartlett_exact`, `bootstrap` percentile and bca), CIs on, `r = B = 199`, `num_cores = 2`: 111 rows in 3.7 min. `lik_ratio_bartlett_exact` produced no rows for any count class (silently dropped from the run).
- Deterministic suite rows vs one-by-one direct calls: exact match for all 11 classes.
- Combined evidence with a p = 1 row (F4); Bayesian-bootstrap p vs CI duality (F5); bootstrap reuse after a new `set_seed()` (F6).
- Article claims: randomization p floor 2/(r+1), bootstrap floor 2/B, randomization falls back to the design seed (all hold); the `prop_acceptable` description is wrong (F3).

## Not reached
- KK design with the suite, blocking/cluster designs, missing covariates (`missingness_method`), null effect, small n.
- `inference_params` changing an estimand; `combined_evidence_weights` keyed by a results name; `max_secs_per_class` with `num_cores > 1`.
- Whether F5 (Bayesian-bootstrap p/CI mismatch) also hits `bayes_boot` types other than percentile, and continuous outcomes.
- Whether F6 (stale bootstrap after `set_seed`) also affects `rand_bootstrap` and `param_boot`.
- The Wilcox `rand_bootstrap` CI (-9.36, 9.36) on counts in 0..8: what it is meant to cover.
- `lik_ratio_bartlett_approx` Monte Carlo variability: the NegBin p was 0.028 in the suite and 0.060 in a direct call, and Poisson's (not jackknife-guarded) was 0.0075 vs 0.0027. Is its seed under the user's control?

## Workarounds
- To see all printed rows of a parallel run, capture stdout to a file: with `num_cores > 1` nothing prints until every task is done.
- With `screen = TRUE` and `num_cores = 1`, rows are written after `\r` progress lines; `print(res)` afterwards gives a clean table.
- Use a fresh inference object for each seed when comparing bootstrap results (F6).

## Confusing docs
- `?print.EDIInferenceSuiteResults` points to the documentation of `run_all_inference_format_pretty_table()`, which does not exist (the function is not exported).
- `?InferenceCountPoisson`: `lik_ratio_bartlett_approx` is the only model-only (not jackknife-guarded) row, so on overdispersed data it is far smaller than the other Poisson rows (0.0075 vs 0.0365). This is documented, but the suite table does not flag it.
- Article `reporting-an-analysis` says "0.00399, which is 2/501: the smallest value the suite's default 501 randomization or bootstrap draws can give". For randomization the floor is 2/502 = 0.00398, as the same article says later.
- The jackknife "not supported" reason for InferenceCountZeroInflatedNegBin is `zero_augmented_poisson_jackknife_not_supported` (it names Poisson for an NB class), and the BCa failure reason for ZIP/ZINB/hurdle Poisson is that same jackknife token.

## Run 2026-12-26 (run 51913558291, 7a9736e7, ok)

## Covered
- EDI 1.0.7 API: `procedures = list(name = edi_wald(), edi_wald(se = edi_jackknife()), "lik_ratio", "score", edi_randomization(r =), edi_bootstrap(type =, B =))`; request names become the `request` column; `quantities`, `basic_bootstrap`, `r`, `B`, `estimand = c(...)`.
- `DesignSeqOneByOneKK14` count design (n = 120): 15 classes incl. KKCondPoissonOneLik, KKGLMM, KKHurdlePoissonOneLik, PoissonKKGEE. 6 requests x 15 classes with CIs: 2.2 min at 2 cores. Default set on 5 classes, p-values only, r = B = 199: 18 s.
- Suite vs one-by-one, including randomization rows: exact. Reproduce a rand row by passing the `seed = <int>` from the long table's `procedure` string to `edi_randomization(seed = )`.
- Reference checks: MASS::glm.nb (estimate, LR), clubSandwich CR2 + Satterthwaite on `des$get_matching_cluster_ids()` (matches the suite's CR2b / Bell-McCaffrey Wald for Poisson on a KK design), glm g-computation for `marginal_mean_diff`.
- Marginal estimands: only InferenceCountPoisson (of Poisson/NegBin/RobustPoisson) offers them; `marginal_ratio` is reported on the log scale (equals the coefficient for a log link).

## Not reached
- Nonparametric bootstrap on a fixed design under 1.0.7 (refused on sequential designs, F1). Bayesian bootstrap runs on KK14: re-check old F5/F6 there.
- `formulas`, `estimate_type = c("raw","jackknife_bc")`, `combined_evidence_weights` keyed by task id `"Class[formula]{request}"`, `html`/`pdf`/JSON under 1.0.7, null effect, a missing covariate, `edi_randomization(enumeration = "exact")` on a small complete-randomization design.
- `on_search_failure = "na"/"error"` for randomization CIs; one-sided `alternative` through the suite (if possible).
- n_eff for NegBin/Poisson on a KK design says `n = 120`, although their Wald uses matched pairs as clusters (64). Is that intended?

## Workarounds
- `screen = FALSE, html = FALSE` errors ("at least one of `screen`/`html` must be TRUE"). Use `screen = TRUE` and redirect output.
- Hurdle-class randomization rows: the p-value uses the score statistic but the CI uses the refit "estimate" statistic (documented under `statistic`). To check the CI against the test, call `compute_pval(delta =, procedure = edi_randomization(statistic = "estimate", seed =))`.
- The design's matched-pair ids for external sandwich checks: `des$get_matching_cluster_ids()`.

## Confusing docs
- Randomization CIs on counts: the rounded log shift makes p(delta) step-shaped and non-monotone (KKHurdlePoisson: p = 0.044 at delta 0.224, 0.092 at 0.3). Several classes' lower bounds sit at about -0.223 = -log(1.25), a rounding step for y = 2. Documented as "approximate", but nothing in the suite flags it.
- `lik_ratio_bartlett_approx` uses B = 99 Monte Carlo draws by default, and the suite's `B` does not change it. On KKCondPoissonOneLik the "corrected" p moved from the LR's 0.301 to 0.109 (suite) and 0.19 to 0.22 (seeds 1, 2, 11). Its validity reference says the factor's noise "is not a function of n" and names an internal file (`inference_ext_bartlett_approx.R`).
- `get_procedure_validity()` references cite internal R file names. `measured_note` is NULL (the help says a note is returned).
- `?Inference` `compute_estimate()` usage shows only `estimate_only`, yet `estimand = ` works.
- `?print.EDIInferenceSuiteResults` still points to the unexported `run_all_inference_format_pretty_table()`.
