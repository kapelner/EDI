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
