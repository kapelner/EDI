# Learnings: proportion

Appended by each weekly docs-only scenario run.

## Run 2026-11-21 (run 44883784401, 8d8c5f78, ok)

## Covered
- All five non-KK proportion classes on one data set with exact 0s and 1s, cross-checked against: `glm(quasibinomial)` (frac logit), `betareg` (beta), `gamlss(BEINF)` (ZOIB conditional and marginal_mean_diff), `rq(method = "fn")` + `summary(se = "nid")` (quantile), and glm + HC0 delta method (GComp). All match to 3–7 digits once you know the boundary handling.
- Beta regression: every supported testing type, cross-checked (LR via `lmtest::lrtest` and an offset profile; score vs a hand-computed observed-information score test). Also `set_information_preference`, and `marginal_mean_diff` vs a hand delta method.
- ZOIB: `model_formula_zero_one` with `~1`, `~age`, `~female` (treatment is always added); zeros-only, ones-only and no-boundary data; separation in the zero part.
- Quantile: tau from 0.03 to 0.97, plus invalid tau (0, 1, 1.5, NA, length 2).
- GComp: `variance_fallback_methods` (empty, `robust`, `model_based`, `model_based_fd`, invalid) and `prob_clip_eps` validation.
- Response validation on the design: out-of-range, NA and 1+1e-12 are all rejected clearly.
- Resampling: rand p, bootstrap CI and p, jackknife, Bayesian bootstrap for all five classes (B = r = 199, about 15 s in total).
- Small n (20, 24), a null effect, and `prob_T = 1/3`.

## Not reached
- `InferenceSuite$run_all_inference` on proportion data with 0/1, and the sequential KK14 path from the cookbook.
- The KK proportion classes: `InferencePropKKGEE`, `InferencePropKKGLMM`, `InferencePropKKQuantileRegrIVWC` / `OneLik`.
- Beta / ZOIB `compute_param_bootstrap_*` and `compute_lik_ratio_bootstrap_*`; subsampling and m-out-of-n bootstrap.
- Blocking or cluster designs with proportion outcomes; `optimization_alg` / `smart_cold_start_default` options of the beta class.
- Whether ZOIB `compute_estimate_with_bootstrap_weights` (separate fits, per the docs) biases the bootstrap CI: on the main data the bootstrap CI (0.504, 0.844) was shifted left of the Wald CI (0.525, 0.879).
- GComp: what happens when the robust variance is non-finite and the cascade silently falls to the unscaled model-based SE (F7).

## Workarounds
- To control `w` from base R: `des$overwrite_all_subject_assignments(w)` after `add_all_subjects_to_experiment()`.
- Beta regression with 0/1 data: EDI = `betareg` on `(y*(n-1)+0.5)/n`. Quantile regression: EDI = `rq` on `qlogis(pmin(pmax(y, .Machine$double.eps), 1-.Machine$double.eps))`.
- ZOIB NA SE: centre/scale covariates, or set `model_formula_zero_one = ~ 1`.
- GComp with an empty fallback: use `compute_estimate(estimate_only = TRUE)` for the point estimate.
- Wrapping a constructor in your own `tryCatch` that returns a string, then calling `$compute_estimate()`, gives "$ operator is invalid for atomic vectors". That is your own bug, not EDI's.

## Confusing docs
- `?InferencePropBetaRegr` names `sanitize_beta_response()`, but it has no help page and is not exported.
- `vignette("cookbook-proportion")` says fractional logit needs open-interval data; `?InferencePropFractionalLogit` says [0, 1] (the help page is right).
- `?InferencePropQuantileRegr` says y is "constrained to (0, 1)" but does not say what happens to 0/1 (they are clamped).
- `?InferencePropGCompMeanDiff`: `des_obj` is documented as "A completed `DesignSeqOneByOne` object", but a `DesignFixedBernoulli` works.
- `?InferencePropZeroOneInflatedBetaRegr`: it is not stated that treatment is always added to a user-supplied `model_formula_zero_one`.
- The error for NA responses points to a web article (`missing-covariates.html`) that is not among the installed vignettes.

## Run 2026-12-06 (run 47619556342, 83bc422f, ok)

## Covered
- Beta: all supported testing types on 0/1 data, with each CI endpoint inverted back to p = 0.05. Also `compute_param_bootstrap_estimate/_confidence_interval/_pval`, `compute_lik_ratio_bootstrap_two_sided_pval` (about 2 s at B = 99), `optimization_alg` (lbfgs is the default; newton_raphson matches betareg exactly) and `smart_cold_start_default`.
- Beta squeeze in refits: the jackknife SE equals a hand jackknife that re-squeezes with n-1 per leave-one-out fit.
- `estimand = "marginal_mean_diff"` for beta and ZOIB, with Wald and nonparametric bootstrap CIs (fine) and the parametric bootstrap (wrong scale, F6).
- KK14 design with 0/1 data: `InferencePropKKGEE` (matches geepack exchangeable with `id = get_matching_cluster_ids()`), `InferencePropKKGLMM` (every testing type), and `InferencePropKKQuantileRegrIVWC` / `OneLik` at tau 0.1/0.25/0.5/0.9. Also rand p, Bayesian bootstrap and jackknife on each. The nonparametric bootstrap is refused on KK (documented).
- `InferenceSuite$run_all_inference` with `methods = c("wald", "score", "lik_ratio")` and with all methods (`r = B = 99`), plus `html = TRUE`, `classes =` and `combined_evidence` (NA with < 2 rows, documented).
- Blocking design (`strata_cols = "site"` character, `equal_block_sizes = FALSE`): character strata enter as dummies (FL = glm with site). Bayesian bootstrap `weighting_unit_type` `within_blocks` / `resample_blocks`.
- Cluster design (`DesignFixedCluster`, unequal cluster sizes): every class warns that the Wald SE ignores clustering. Jackknife auto = `unit = "cluster"`.
- Perfect-predictor check (`?Inference`): a covariate equal to logit(y) on interior values is dropped with `edi_perfect_predictor_warning` in all five classes.
- `model_formula` variants (`~1`, polynomial, `log()` + factor, interaction), all cross-checked.
- `alpha` in {0, 1, 1.5, -0.2} (F10), `delta = estimate` gives p = 1, and `alpha` nesting.
- All-binary responses, and only 1–5 interior values (ZOIB F11). Percent-coded y is rejected clearly.
- Seeded reproducibility: identical bootstrap, rand, Bayesian-bootstrap and param-boot results at `num_cores` 1 vs 2.
- All `compute_bootstrap_two_sided_pval` types (percentile, symmetric, studentized, bootstrap-t, bca), `compute_m_out_of_n_bootstrap_*` and `compute_subsampling_*` for beta, GComp and FracLogit on 0/1 data. All values are in range and consistent with the Wald results.
- `zero_one_logit_clamp` of `compute_rand_bootstrap_confidence_interval`. The rand CI refuses FracLogit/ZOIB with 0/1, and refuses GComp always.

## Not reached
- Cross-check of the KK quantile classes against a hand quantreg fit on pair differences plus reservoir.
- `InferencePropKKGLMM` with `max_abs_reasonable_coef` / `max_abs_log_sigma`, and what "discordant pair" means for fractional y.
- `formulas =`, `combined_evidence_weighting = "custom"`, and `save_results_as_JSON` in the suite.
- `compute_subsampling_sensitivity()`, `select_optimal_b_subsampling()` and `select_optimal_m_out_of_n_bootstrap()`.
- DesignFixedBlockedCluster; DesignSeqOneByOneSPBR with proportion responses.
- Whether the "ignoring SIGPIPE signal" suite failures (F9) depend on the number of tasks or on time.

## Workarounds
- The default `compute_bootstrap_confidence_interval()` of InferencePropBetaRegr is BCa: use B >= 501 or `type = "percentile"`.
- KK GLMM score test: compute the p-value before the CI, or use a fresh object (F1).
- The suite's GComp row has an NA CI/p: call `compute_asymp_*` on the object directly (F4).
- Run long suite calls with `nohup ... > file &` and read the RDS of `results_table`. Printed wide tables are unreadable.

## Confusing docs
- `?InferenceNonParamBootstrap`: `type = NULL` is not explained, and it means BCa for beta but percentile for others (F12).
- `?InferencePropKKGLMM`: describes a conditional-logit term for "discordant pair-differences" without saying what that means for a fractional response, or that the likelihood is Bernoulli with no dispersion (F2).
- `?InferenceBayesianBootstrap` / class pages: `compute_estimate_with_bootstrap_weights()` is documented as public, but only works inside EDI's own loop (F3).
- `?InferenceSuite`: the `estimand` column's vocabulary (`log_odds_ratio_marginal`, `mean_difference`, ...) is not documented and does not match `get_estimand()` (F5).
- The GComp rand-CI refusal message names an internal file ("See TODO-119 in R/package_metadata").

## Run 2027-01-02 (run 53267381260, 43174cd4, ok)

## Covered
- New unified verbs on all five non-KK classes: `compute_se/ci/pval(procedure = edi_wald(se = ...))`, with `procedure_used()` / `attr(x, "spec")$args$se` to see what `"auto"` resolved to. The defaults are FL HC2, Beta HC1, ZOIB HC1, Quantile class_default (nid), and GComp HC2 for the SE but `edi_asymp(native)` (HC0) for the CI/p.
- FL: all HC types vs `sandwich::vcovHC`, and CR0/CR1/CR2/CR3 + Bell-McCaffrey df vs `vcovCL` / `clubSandwich` on `DesignFixedCluster` (18 unequal clusters, with 0/1). All match to 6+ digits.
- Beta HC0/HC1 = full (beta, log phi) M-estimator sandwich with the observed-information bread; the HC1 factor is n/(n-5) (F1). Beta classical = observed information (differs from `betareg`'s default expected-information SE in the 3rd digit).
- ZOIB HC0 = full sandwich of the interior-only beta fit; its HC1 counts all 13 parameters.
- GComp: HC0–HC3/classical vs a hand delta method; `variance_fallback_methods` = `character(0)` / `"model_based"` / `"robust"` combined with explicit `se`.
- `edi_asymp(test = score/lik_ratio/gradient/lik_ratio_bartlett, variance = auto/model/robust)` on beta. `auto` is robust for score/LR and model for gradient; robust gradient and robust Bartlett are refused clearly.
- Score randomization (`statistic = "score"`) p at delta = 0 with 0/1, and score/estimate randomization CIs on interior-only data, on all classes.
- One-sided Wald p-values (they sum to 1). GComp's default refuses one-sided, but `procedure = edi_wald()` works.
- Small n = 24 (strong effect, zeros only), a null effect with n = 120, and a cluster design.

## Not reached
- Whether `DesignFixedCluster` accepts singleton clusters, and if so the quantile CR0 = `summary.rq(se = "ker")` claim in `?edi_wald` (`quantile_kernel`).
- `quantile_kernel = "uniform"` / `quantile_bandwidth = "bofinger"` against a hand Parente–Santos Silva sandwich.
- A hand check of the robust (Boos) score and Kent-rescaled LR p-values of beta (EDI: 0.7093 / 0.7099 on the main data).
- `edi_randomization(enumeration = "exact")` at small n, `permutations =`, and `on_search_failure = "na"/"error"`.
- `information = "fisher"` vs `"observed"` on beta and ZOIB, and `df = <number>` with class_default.
- `InferenceSuite` with the new API, and the KK classes under the new verbs.

## Workarounds
- The old `compute_asymp_*` / `compute_bootstrap_*` method names are gone from the help pages. Use `compute_ci(procedure = edi_bootstrap(B = , type = ))`, `edi_randomization(r = , statistic = )`, `edi_asymp(test = , variance = )` and `edi_param_bootstrap(B = )`.
- The GComp default CI/p is not Wald HC2. Pass `procedure = edi_wald()` to get CIs consistent with `compute_se()` (and cluster-robust on cluster designs).
- Don't use GComp `get_summary()` for the treatment row (F2). Use the verbs.

## Confusing docs
- `?InferencePropFractionalLogit` Description still says SEs are "model-based (non-robust/non-sandwich)", but `se = "auto"` is HC2 (its Wald section says so). The two sections read as contradictory.
- `?edi_wald` `se = "auto"` says classes not in its list (e.g. beta, ZOIB) resolve to `"class_default"`, while `?InferencePropBetaRegr` / ZOIB say `"auto"` is HC1. The code follows the class pages.
- `?edi_wald` `type = "auto"` is "the class's 1.0.x default", which is not spelled out anywhere (BCa for beta, percentile for FL).
- The randomization refusal at delta ≠ 0 talks about confidence intervals and suggests `edi_asymp(test = "score")` even on classes that have no likelihood tests (FL, GComp, quantile).
- The printed GComp results say "estimand: conditional" although the quantity is a marginal mean difference.
