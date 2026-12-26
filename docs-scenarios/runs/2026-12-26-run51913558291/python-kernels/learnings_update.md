## Covered
- edi_kernels is now 1.0.7. Get the version with `importlib.metadata.version('edi_kernels')`; there is no `__version__`.
- The new `api="canonical"` keyword:
  - result keys `coefficients`/`covariance`/`information`, and `design_crossproduct` for OLS
  - zero-based `fixed_idx`: a 17-kernel sweep of canonical `[k]` vs legacy `[k+1]`; only Cox, stratified Cox and Weibull fail (F1)
  - `j`/`j_treat`/`j_T` under canonical, including the defaults and out-of-range values
  - invalid `api` strings, and the DeprecationWarning on legacy calls
- `analysis.py`: 42 estimate+SE cross-checks (strong and null scenario) for OLS, HC2, logistic, probit, Poisson, NegBin, Cox (ties and no ties), Weibull AFT and the log-rank test. All agree except the F1/F3 rows.
- `fast_ordinal_regression` vs statsmodels OrderedModel (agrees). 0-indexed y gives the same fit as 1-indexed.
- `mn_ci`/`mn_pvalue` vs a hand-computed Miettinen–Nurminen statistic: exact. `newcombe_independent_ci` vs statsmodels `newcomb`: exact.
- Perfect separation in logistic regression (F7). Cox with zero events gives `nan` with `converged=False`.

## Not reached
- The GLMM/LMM group-size > 2 memory-corruption warning (run it in a subprocess).
- `fast_zinb*`, `fast_zero_augmented_poisson*` and `fast_hurdle_negbin` against statsmodels. In a no-zero-inflation simulation the zero part went to about ±20 (boundary), so check the `*_at_boundary` flags.
- Does the stratified Cox / Weibull / Weibull-frailty `fixed_idx` bug (F1) also affect `fast_weibull_frailty`, `fast_clayton_weibull_aft_optim` and `fast_dep_cens_transform_optim` under canonical?
- The ordinal kernels' `ssq_b_j` / canonical `covariance` offset for K > 3, and `fast_stereotype_logit`, `fast_adjacent_category_logit` and `fast_continuation_ratio_regression` under canonical.
- `warm_start_fisher_info` on any kernel. Interval-censored Weibull against lifelines `fit_interval_censoring`.

## Workarounds
- Under `api="canonical"`, the Cox, stratified Cox and Weibull kernels still need 1-based `fixed_idx` (F1).
- Weibull AFT needs an explicit intercept column, despite the README. `params` = [intercept, betas..., log_sigma], and log_sigma = -(lifelines `rho_` Intercept).
- Ordinal canonical `covariance` is over [thresholds..., betas], so the treatment SE is `sqrt(covariance[K-1+j, K-1+j])` or `sqrt(ssq_b_j)`.
- For the probit SE reference use `sm.Probit` (observed information), not GLM-IRLS. For the NegBin reference use `sm.NegativeBinomial(...).fit(method="newton", tol=1e-12)`; the default stops about 1e-5 short of the MLE.
- Never write `cat > file` without a heredoc in a Bash call. It blocks on stdin until the 2-minute timeout.

## Confusing docs
- `help()`/docstrings never mention `api` and still describe legacy 1-based indices and legacy keys (F6). Only the README "Usage" paragraph, the article's "Differences to watch" and `__init__.pyi` mention it.
- README "Survival" block: "survival kernels take X with NO intercept column" is true for Cox but false for Weibull AFT (F3).
- README "Ordinal": "y is 1-INDEXED ... not 0-indexed", yet 0-indexed y fits identically, so the claim is stricter than the behaviour.
- `fast_ordinal_cloglog_regression`'s docstring states no model, and its sign is opposite to the logit/probit/cauchit siblings (F9).
- `fast_ols` docstring: "estimate_only=True ... skip computing XtWX", but `XtWX` (canonical `design_crossproduct`) is returned anyway.
- Canonical probit: `information` is the expected information but `covariance` is the inverse of the observed information.
