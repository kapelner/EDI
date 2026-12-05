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
