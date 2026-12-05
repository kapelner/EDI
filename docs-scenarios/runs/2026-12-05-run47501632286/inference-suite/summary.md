# Summary: InferenceSuite and reporting an analysis (count outcome)

## Goal
I simulated a finished two-arm trial: n = 120, `DesignFixedBernoulli` with unequal allocation `prob_T = 0.35` (48 treated, 72 control), two covariates (age, prior count), and an overdispersed NB count outcome with true log rate ratio -0.5. The analyst wants every applicable inference method side by side, a justified choice of the method to report, and a check that the suite agrees with running the classes one by one. A careful applied statistician would want: an estimate on a known scale (log rate ratio), a CI that contains it, a valid p-value, the effective sample size (here the smaller arm), and a primary procedure chosen for its validity rather than for its p-value.

## What I finished
- Discovery: 11 applicable classes, the same as `des$applicable_inference_class_names()`; `unavailable_due_to_missing_packages` was empty.
- `get_inference_procedure_validity()`: given a Design object it correctly switches to `n_eff_rule = n_min_arm` (n_eff = 48) for asymptotic procedures, and keeps `n` (120) for `rand`. Given the class-name string it uses `n`, and the `"@prob_T=0.2"` label gives `n_min_arm`, as documented.
- One suite run covering every method family, including families earlier runs had not reached: `rand` CIs, `rand_bootstrap`, `bayes_boot`, `param_boot` CI, `param_boot_direct`, `lik_ratio_bartlett_approx` and `lik_ratio_bartlett_exact`, with `compute_conf_intervals = TRUE`, `r = B = 199` and `num_cores = 2`. It produced 111 rows in 3.7 min. `print()` and `summary()` were exercised. All p-values are in [0, 1], and every finite CI contains its estimate.
- Suite vs one by one: for all 11 classes, every deterministic row (wald, jackknife, score, LR, gradient, estimate) matches the direct calls exactly (difference 0). Resampling rows and the Monte Carlo Bartlett rows differ, as expected, because the suite seeds each task separately. The suite also schedules jackknife and BCa tasks that the class cannot run (NA rows with a reason in `message`).
- Reference checks: Poisson estimate = `glm(poisson)` (-0.430947). NegBin estimate and SE = `MASS::glm.nb` (-0.435075, 0.19804); p is 0.02807 vs 0.02803 (EDI uses the full Hessian, as an earlier run noted). The Wilcox Wald row equals `wilcox.test(exact = FALSE, conf.int = TRUE)` (p 0.08553, same CI).
- Article claims tested: the randomization p floor is 2/(r+1) (0.01 at r = 199) and the bootstrap floor is 2/B (0.01005); both confirmed. Randomization draws fall back to the design seed when no inference seed is set (identical p under different `set.seed()`); confirmed. The article's description of `prop_acceptable` rerandomization is wrong (F3).
- Reported analysis: `InferenceCountNegBin`, because the counts are overdispersed and NB fits that, and Poisson's model SE does not. Primary: the randomization test (`regime = finite_sample`, `size_order = exact`, basis theory). The `procedure-trust` vignette says "If a finite-sample procedure fits your question, prefer it", and every asymptotic NegBin cell here is "assumed default", with n_eff = 48. Result: log RR -0.435 (RR 0.65), randomization 95% CI (-0.825, 0.115), p = 0.050 (r = 999, inference seed 2026). Sensitivity: Wald CI (-0.823, -0.047), p = 0.028; LR CI (-0.831, -0.047), p = 0.028. The sharp-null randomization test is borderline, while the weak-null asymptotic tests reject. I would report that disagreement, as the article recommends.

## New findings (findings.md)
F1: the Bartlett-exact warning points to a nonexistent `testing_type` argument. F2: NegBin advertises jackknife but does not support it. F3: the article misdescribes rerandomization. F4: one p = 1 row pushes the Combined Evidence p to about 1. F5: the Bayesian-bootstrap percentile p contradicts its own CI. F6: a new `set_seed()` is ignored for bootstrap draws cached on the object. F7: `param_boot` and `param_boot_direct` print with the same label.

## Could not do / not reached
- No KK, blocking or cluster design; no missing covariates; no null-effect or small-n run (time).
- `max_secs_per_class` with `num_cores > 1`, `inference_params` estimand changes, `combined_evidence_weights` keyed by a results name: not reached.
- I could not reproduce the suite's resampling rows one by one exactly. The help says each task's seed is "derived from it and the task's name", but not how, so there was nothing to compare exactly; I compared ranges only.
- HTML/PDF/JSON outputs: not exercised in this run (earlier runs covered them).

## Guesses
- I took the randomization CI for NegBin to be test inversion on the log scale. The not-supported message for AverageDiff/Wilcox says the search "inverts a log shift of the count response". I did not verify that beyond seeing that the CI contains the estimate.
- I judged the Wilcox `rand` p = 1 to be valid but powerless (the HL estimate is 0 on tied counts, so every draw has |T*| >= |T|), not a bug.
- The Wilcox `rand_bootstrap` CI (-9.36, 9.36) is wider than any possible shift for counts in 0..8. I did not report it, because I could not tell from the docs what that interval is meant to cover.

## Known findings re-checked
- `ds-inference-suite-44883784401-f2`: still reproduces. NegBin, Poisson, ZIP and hurdle Poisson are labelled `log_rate_ratio_marginal`; ZINB and hurdle NB are `log_rate_ratio_conditional`; `InferenceCountNegBin$get_estimand()` is `"conditional"`.
- `ds-inference-suite-44883784401-f5`: changed. `summary()` now prints `classes: 11` (correct), but then `ok: 111` (rows). The print header still says "2 class(es)" for 1 class with 2 rows (F7 repro).
- `ds-inference-suite-44883784401-f7`: still reproduces. The `rand` rows of AverageDiff, PooledVar, Wilcox, QuasiPoisson and RobustPoisson have `ci_a = ci_b = NA`, `status = "ok"` and `message = NA`.
- `ds-inference-suite-44883784401-f8`: still reproduces, now also for InferenceAllSimpleAverageDiff and InferenceAllSimpleWilcox. The message says "estimate is on the raw response scale" and cites "TODO-119 in R/package_metadata/future_release_plans/release_v1_0_5.md".
- `ds-inference-suite-44883784401-f13` (closed): no regression seen. The NegBin score p is 0.0232659 both in the CI-on suite and in a direct call with no CI computed first.
- `ds-inference-suite-44883784401-f11`: avoided (`set_num_cores()` not called); `num_cores = 2L` in the suite worked.
- Not re-checked: f1, f3, f4, f6, f9, f10 (dismissed), f12.

## Docs gap noted but not filed
`?print.EDIInferenceSuiteResults` sends readers to `run_all_inference_format_pretty_table()`'s "own documentation", and `?InferenceSuite` names `cct_combine_pvalues()`. Neither is exported or documented. This is the same kind of gap as the dismissed f10, so I did not file it.
