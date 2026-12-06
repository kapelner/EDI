# Summary: python-kernels (edi_kernels 1.0.5), run 2026-12-06

## What I set out to do
I took the role of a Python user who wants EDI's fitting kernels without R. The data were a simulated two-arm trial: n = 300, about 35% treated (unequal arms), two baseline covariates, one strong-effect and one null-effect scenario, numpy seeds 20261206 and 777. For each model I wanted the treatment estimate, its SE, a 95% Wald CI and a p-value from OLS, logistic, Poisson/NegBin and Cox fits, each cross-checked against statsmodels or lifelines to at least 3 significant digits. I also wanted to exercise the documented layouts and options and the edge cases the docs mention.

## What I finished
- `import edi_kernels` works on this runner. The known SIGILL crash is gone.
- `analysis.py` is the end-to-end script; its output is in `analysis_results.csv`. It makes 50 cross-checks, and all 50 match the reference to 3 significant digits:
  - `fast_ols`: intercept column or not, `fixed_idx`/`fixed_values`, w coded -1/1. The article's claim that the -1/1 coefficient is half the effect holds: 2*b equals the 0/1 b exactly.
  - `ols_hc2_post_fit` against statsmodels HC2.
  - `fast_robust_regression` (method `M`, `j=2`) against `sm.RLM` Huber.
  - `fast_logistic_regression`: irls, lbfgs, integer weights (they act as frequency weights and equal statsmodels `freq_weights`/`var_weights`), `fixed_idx` checked against an offset fit, -1/1 coding of w in X.
  - `fast_probit_regression`, `fast_poisson_regression` (with and without weights) and `fast_neg_bin` (with and without weights, lbfgs and newton_raphson).
  - `fast_coxph_regression`: untied times against PHReg and lifelines, heavily tied times against `PHReg(ties="breslow")`, and `fixed_idx`. Breslow is now documented in the docstring.
  - `fast_stratified_coxph_regression`: 3 strata with ties, plus non-contiguous labels.
  - `fast_logrank_stats` chi2 and the `get_survival_stat_diff` median against lifelines.
- Each estimate, SE and CI pairs with a p-value in [0, 1], and every CI contains its estimate. NegBin with default lbfgs differs from the MLE in the 4th digit (see F1).
- Edge cases and input checks:
  - w coded 1/2, -1/1 or 0/0.5 in the treatment-vector kernels raises `ValueError` naming `w`, with checks on and with `set_checks(False)`, as the README and article say.
  - `dead` coded 1/2 raises the same way.
  - NaN in X/y and length mismatches raise a `ValueError` naming the argument. With checks off, NaN gives nan or zeros with `converged=False`, as documented.
  - `fixed_idx` 0 or out of range raises a helpful "one-based" error, as do duplicate entries and fixing every parameter. Wrong-length warm starts raise.
  - A singular or collinear X gives an all-`nan` vcov, as documented. n == p and n < p give `sigma2_hat = nan` and an all-`nan` vcov.
  - The determinism claim holds.
- 10 new findings (F1 to F10 in findings.md), each with a runnable Python repro (also saved in `repros/`).

## What I could not do, and why
- Count model "Cox-type or count": both were done. I did not reach the zero-inflated/hurdle kernels, the GLMMs, Weibull, or the ordinal kernels.
- `fast_neg_bin` with `fixed_idx`, `warm_start_*`, `warm_start_fisher_info`: not tested.
- `fast_stratified_coxph_regression` with `fixed_idx`: not tested.
- R was not needed. The area is the Python package, and the data were simulated with numpy as the task allows. No EDI R function was used.

## Places I had to guess
- **Weights semantics.** No docstring says whether `weights` are frequency or variance weights. For the binomial and Poisson families the point estimates and SEs equal statsmodels `freq_weights` (and also `var_weights`, which coincide there). For NegBin I compared against a frequency-expanded fit, and it agrees with newton_raphson.
- **RMST restriction time.** I found it by trial and error (see F9).
- **`fixed_idx` base for `fast_poisson_regression`.** The docstring still says only "Optional indices". The error message ("must be one-based indices") settles it. This is already listed under "Confusing docs" in learnings.md, so I did not report it as a finding.
- **Finding-format code fences.** The required format shows R fences, but this area's repros are Python, so I used ```python fences. Each repro is self-contained and simulates its data with a fixed numpy seed.
- **3-digit criterion.** In the analysis table, "matches to 3 digits" means |diff| <= 5e-4 * max(|ref|, 1). I added a stricter 4-digit column for information.

## Known findings re-checked
- `ds-python-kernels-44358267779-f1` (closed): no longer reproduces. `import edi_kernels` works and every kernel I called ran (wheel 1.0.5, Python 3.12). No regression.
- `ds-python-kernels-44358267779-f2` (dismissed): not re-argued. The article and README now agree that `w` is checked, and both claims hold at runtime.
- `ds-python-kernels-44358267779-f3` (dismissed): the docstrings of `fast_coxph_regression` and `fast_stratified_coxph_regression` now state Breslow ties. With heavy ties they match `PHReg(ties="breslow")` to 10 digits.

## Cross-check packages
statsmodels, scipy, lifelines, numpy and pandas were all available. Nothing was missing.
