# Summary: custom-statistic (EDI 1.0.6, run 2026-12-19)

## Goal
A careful applied statistician wants a design-based randomization test and CI for the difference in 20%-trimmed means, written as an R function and as C++. They want to know that the statistic is called as the docs say, that the p-value follows the stated Phipson–Smyth rule, that the CI inverts the test, that results are reproducible, that the draw-count floors are what the docs say, and that the numbers match an independent reference.

Since the last run (1.0.5), 1.0.6 moved the API to `compute_pval/compute_ci(procedure = edi_randomization(...), control = edi_control(...))` and removed `transform_responses`. Most of my time went to the new and changed options.

## Finished
- End-to-end analysis (`analysis.R`): Bernoulli design, n = 50, t3 errors, unequal arms (22/28). Estimate 0.7803. Two-sided p = 0.0070 (equal to my manual Phipson–Smyth value from `resampled_draws()`), one-sided p = 0.0035. 95% CI [0.2047, 1.3725], 90% CI [0.3369, 1.2619]. The R and C++ statistics give identical draws, p and CI.
- Reference cross-checks:
  - Exact enumeration on a 10-subject `DesignFixediBCRD` (N_W = 252): EDI's exact p (two-sided, greater, less) equals my `combn` enumeration exactly.
  - Untrimmed mean difference: EDI's exact p equals `coin::oneway_test(distribution = "exact")` to all digits (0.007937, and 0.003968 one-sided).
  - Exact CI [0.5998, 2.9479] equals my manual grid inversion [0.60, 2.95], and EDI's p at 6 deltas near the bounds equals mine.
  - Seeded Monte Carlo CI agrees with a manual inversion of the same recorded draws ([0.2020, 1.3725] vs [0.2025, 1.3725]).
  - Matched-pair exact (n = 16) equals my manual enumeration of the pair flips.
  - `statmod` (permp) and `WRS2` are not installed. I used coin and manual enumeration instead.
- Statistic call contract:
  - Called positionally as `fn(y, w, dead)`, 1 + r times per p-value.
  - `w` is a double 0/1 vector and `dead` an integer vector of 1s; `y` is the observed response at delta = 0.
  - Accepted: `(a, b, c)`, `(y, w, ...)`, a 4th argument. A 2-argument function is refused at construction with the documented message.
  - A return of length 0 or 2 is an error (now documented, on the observed data and on the draws). NA, NaN or Inf on the observed data gives a warning and NA.
  - Integer, named and 1x1-matrix returns are fine. An error inside the statistic stops the call. A warning inside it is re-raised once per draw.
- `r` floors:
  - `r` = 1..9 is refused ("Element 1 is not >= 10"); 0, negative, non-integer, NA, Inf and character values are refused by the spec.
  - `"auto"` = 999 for a p-value and 1999 for a CI.
  - The CI needs 2/(r+1) < alpha (r >= 40 at alpha 0.05, r >= 2000 at alpha 0.001).
  - The finite-draw floor is max(10, floor(r/10)), with a warning that gives both counts.
- Reproducibility:
  - `set_seed()` and the spec `seed` give the same draws, and the spec seed overrides `set_seed()`.
  - With a seed, `.Random.seed` is unchanged. Two objects on an unseeded design share the stored session seed and the same draws.
  - The r = 200 draws are the first 200 of the r = 400 draws.
  - 1 vs 2 cores and `edi_control(num_cores = 1)` give identical p and CI.
- C++: a single string, a character vector of lines (old F8 fixed), the 3-argument form with `dead`, an `Rcpp::cppFunction` object, and an RcppXPtrUtils XPtr (only with the Eigen signature, see F2). Compile errors are passed through, and NaN and int returns are handled.
- `enumeration` (auto/exact/monte_carlo), `max_N_W_exact_enumeration`, `permutations` (an n x r matrix, `list(w_mat=)`, logical, 1/2 coding, NA, wrong dimensions), `on_search_failure`, `edi_numerics()` (max_expansions, max_radius_*, ci_search_seed values, pval_cache_resolution, high_precision_confirm), `edi_control()` floors and `na.rm`, `alternative`, `estimand`.
- Designs: Bernoulli, iBCRD, BinaryMatch (all draws respect pairs), Rerandomization (draws are better balanced than complete randomization: 0.086 vs 0.279 mean |imbalance|), KK14. Count responses with delta: the shift is round(round(y·e^-δw)·e^δw'), as documented. Interval-censored survival is refused at construction with a clear message.

## New findings (see findings.md)
F1: `edi_control()` usable-sample floors are ignored. F2: the XPtr signature is undocumented. F3: under exact enumeration the CI error says "raise r". F4: the CI ignores supplied `permutations`. F5: `on_search_failure` has no effect. F6: `transform_responses` is still documented but was removed. F7: the exact-enumeration refusal on matched pairs states the wrong reason and ignores `max_N_W_exact_enumeration`.

## Could not do / not reached
- The Zhang path (known f4) and proportion/incidence responses (covered by earlier runs).
- `InferenceCustomRand/Boot/Asymp` subclasses: not reached this run.
- The meaning of `pval_cache_resolution`: setting 0.5 narrowed the CI from [0.202, 1.373] to [0.248, 1.251], although `?edi_numerics` says these settings "never" change which procedure runs. The value is not documented, so I could not tell whether 0.5 is a legal choice. Logged as a learning, not a finding.

## Guesses / decisions
- I treated `edi_control(min_number_usable_samples, min_fraction_usable_samples)` as applying to the randomization p-value, because `?edi_control` says "each method's default" and records them in the result (F1).
- The XPtr signature (F2) came from the error message, not the docs.
- I reported F5 as new even though known f8 covered the 1.0.5 `ci_search_control$fallback`: 1.0.6 now documents specific behaviour for each value (a classed error, an NA interval), and that behaviour does not happen.
- With supplied Monte Carlo `permutations` that include the realized allocation as a column, EDI keeps it as a draw. Under i.i.d. draws I judged this correct (Phipson–Smyth), so it is not a finding.
- When draws are dropped under exact enumeration, the p-value uses the finite assignments as N_W (0.8898 = b/254, not b/256). This is consistent with the article's "conditions on the draws where the statistic exists", so it is not a finding.

## Known findings re-checked
- `ds-custom-statistic-44358267779-f3` (closed): fixed. `r` = 1..9 is now refused up front ("Assertion on 'r' failed: Element 1 is not >= 10"). The legal-values text of the spec constructor still says "an integer >= 1".
- `ds-custom-statistic-44358267779-f8` (closed): fixed. A character vector of lines compiles.
- `ds-custom-statistic-44358267779-f11` (closed): fixed. A plain n x r matrix works, and 1/2 coding, NA and wrong row counts are refused with clear messages.
- `ds-custom-statistic-44358267779-f2` (closed): `transform_responses` no longer exists ("unused argument"). See new F6 for the stale docs.
- `ds-custom-statistic-46127655814-f1` (open): still reproduces. After the statistic's behaviour changes, the memoized p-value is returned (0.07 instead of 0.005). Now `clear_cache()` fixes it, and `?Inference` ("Extending") documents that users must call it.
- `ds-custom-statistic-46127655814-f2` (open): no longer reproduces in that form. A too-small `r` for the CI is now refused before the search with an explicit "needs r >= 40" message. In the exact-enumeration case that message is itself wrong (new F3).
- `ds-custom-statistic-46127655814-f3` (open): still reproduces. The count-response CI refusal says "The randomization p-value at delta = 0 ... remains available", while `?InferenceRandCustom` says "at delta = 0 or at a chosen delta", and a nonzero delta is accepted.
- `ds-custom-statistic-46127655814-f5` (open): still reproduces. Character returns are coerced silently (p = 0.02), a logical gives estimate 1, a list is accepted, a factor gives estimate 1 and p = 1, and a complex return warns "imaginary parts discarded" once per draw.
- `ds-custom-statistic-46127655814-f6` (open): still in the article ("fewer than 10 draws, or fewer than 10% of `r`"). The code still uses max(10, floor(r/10)).
- `ds-custom-statistic-46127655814-f7` (open): changed. `approximate_randomization_distribution_beta_hat_T()` is no longer the documented route. `resampled_draws()` of a count p-value at delta = 0.4 equals the statistics at that delta.
- `ds-custom-statistic-46127655814-f8` (open): superseded by `on_search_failure`, which still has no effect (new F5). `ci_search_seed` values are now listed in the validator error ('asymp_then_boot', 'boot_then_asymp', 'asymp_only', 'boot_only', 'none').
- `ds-custom-statistic-46127655814-f4` (open): not re-checked.
