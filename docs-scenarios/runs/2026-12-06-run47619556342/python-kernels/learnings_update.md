## Covered
- edi_kernels 1.0.5 imports and runs on this runner (the SIGILL is fixed). analysis.py makes 50 cross-checks against statsmodels/lifelines in a strong and a null scenario, and all 50 agree to 3 digits.
- Covered against references:
  - fast_ols: intercept or not, fixed_idx/fixed_values, w coded -1/1. The "half effect" claim holds.
  - ols_hc2_post_fit (j_treat 1-based) and fast_robust_regression M with j=2 (j works now and matches sm.RLM Huber SE).
  - logistic: irls, lbfgs, weights, fixed_idx. Also probit, Poisson with weights, and NegBin with weights.
  - Cox: no ties, heavy ties (Breslow), fixed_idx, stratified. Log-rank and KM median.
- `weights` in logistic, Poisson and NegBin behave as frequency weights: they equal statsmodels freq_weights and a row-expanded fit.
- Input checks:
  - w/dead coded 1/2, -1/1 or 0.5 raise ValueError, even with set_checks(False).
  - fixed_idx 0, out of range, duplicated, or fixing all parameters raise clear errors. So do fixed_idx without fixed_values and wrong-length warm starts.
  - A singular X gives an all-nan vcov.
- New findings: the lbfgs NegBin stops early (F1); y range is not checked (F2); Cox takes negative times (F3); optimization_alg is not validated (F4); the article's ssq_b_j claim is false (F5); log-rank needs int arrays (F6); all-zero weights pass (F7); Cox min_eigenvalue is always nan (F8); the RMST tau is undocumented (F9); a one-arm w gives silent nan (F10).

## Not reached
- Zero-inflated/hurdle kernels (`fast_zinb*`, `fast_zero_augmented_poisson*`, `fast_hurdle_negbin`) against statsmodels, especially whether their lbfgs fits stop early like fast_neg_bin (F1).
- GLMM/LMM kernels (`fast_gaussian_lmm`, `fast_logistic_glmm`), including the README's warning that a group size > 2 "silently corrupts memory". Run that in a subprocess.
- Weibull AFT (`fast_weibull_regression_general`) against lifelines WeibullAFTFitter, including the interval-censoring layout.
- The ordinal kernels against statsmodels OrderedModel, and the 1-indexed y requirement (what does 0-indexed y do?).
- `fast_neg_bin` and the stratified Cox with fixed_idx; `warm_start_fisher_info` on any kernel.
- mn_ci/mn_pvalue/newcombe_independent_ci against a reference (statsmodels `confint_proportions_2indep(method="score")`).

## Workarounds
- fast_neg_bin: pass `optimization_alg="newton_raphson"` to get the MLE. The default lbfgs reports converged=True while far from it.
- fast_logrank_stats / fast_gehan_wilcox_stats: cast dead and w with `.astype(np.int32)`. float64 0/1 arrays raise a pybind TypeError.
- RMST: get_survival_stat_diff restricts at tau = min over arms of the largest observed time. lifelines `restricted_mean_survival_time(km, t=tau)` then matches exactly.
- Cox minimum eigenvalue: compute `np.linalg.eigvalsh(fit["fisher_information"]).min()` yourself.
- Do not `np.round()` a whole result dict when printing it. `converged` is a bool, and np.round on it raises a numpy UFuncTypeError that looks like a kernel bug. It cost me 10 minutes.

## Confusing docs
- Article "EDI from Python" Task 3 and its "Everything else is R only" bullet still describe 1.0.4. They say the variance comes only from XtWX and that there is an `ssq_b_j` key. 1.0.5 returns `vcov` and `ssq_b_2` (F5).
- The `fast_coxph_regression` docstring lists `fixed_values` and `warm_start_fisher_info` twice in Parameters. It has no Returns section, so the key names (`coefficients`, `fisher_information`, `neg_ll` rather than `neg_loglik`) come only from the article or from `fit.keys()`.
- The estimate_only docstrings for logistic and probit say "return only coefficients", but `b`, `mu`, `XtWX`, `score`, `neg_loglik`, `converged` and the rest are all still returned. Only `vcov`/`ssq_b_2` go away.
- The Poisson optimization_alg error lists `'newton_raphson'`, which the Poisson docstring does not mention ("irls" or "lbfgs").
- No docstring says whether `weights` are frequency or variance weights.
