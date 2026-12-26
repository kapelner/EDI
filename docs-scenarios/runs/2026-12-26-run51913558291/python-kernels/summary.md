# Summary: python-kernels, run 2026-12-26 (edi_kernels 1.0.7, Python 3.12.16)

## What I set out to do
I took the role of a Python user who wants EDI's fitting kernels without R. On simulated two-arm trials (numpy, fixed seeds, about 40% treated, a strong-effect and a null scenario) I fitted covariate-adjusted OLS, logistic/probit, Poisson/NegBin and Cox/Weibull models. For each I read off the treatment estimate, SE, 95% Wald CI and p-value, and cross-checked them against statsmodels / lifelines to 3 digits. The previous runs had already covered legacy-API cross-checks broadly. So I focused on what changed since then: the new `api="canonical"` keyword (zero-based `fixed_idx`/`j`/`j_treat`, canonical result keys, a DeprecationWarning on legacy calls), which the README and the article describe and the `.pyi` stub declares on every kernel.

## What I finished
- `analysis.py` (output in `analysis_output.txt`) runs 42 estimate+SE cross-checks across the two scenarios. 38 agree with statsmodels/lifelines to 3 or more digits, most of them to 6. The 4 disagreements are exactly the rows that exercise F1 and F3. Every CI contains its estimate and every p-value is in [0, 1].
  - OLS: canonical keys, legacy `ssq_b_2`, the article's `XtWX` recipe, w coded -1/1 (the "half effect" claim holds), HC2 with canonical `j_treat=1`, canonical `fixed_idx=[3]`.
  - Logistic: irls/lbfgs, `weights` (= statsmodels freq_weights), no intercept column. Probit.
  - Poisson with and without weights. NegBin with lbfgs and newton_raphson.
  - Cox: lifelines without ties and statsmodels PHReg(breslow) with heavy ties. Log-rank chi2 equals lifelines. Weibull AFT against lifelines WeibullAFTFitter.
- A 17-kernel sweep of canonical `fixed_idx=[k]` against legacy `fixed_idx=[k+1]`. 14 kernels agree. The three survival kernels do not (F1).
- `j`, `j_treat` and `j_T` under both APIs, including out-of-range and negative values (F4). The defaults `j=2`/`j_treat=2` under canonical still select the treatment column.
- A survey of canonical result keys over 20 kernels (F5, F8).
- Invalid `api` values (`'Canonical'`, `None`, `'zero'`) raise a clear `ValueError: api must be 'legacy' or 'canonical'`. `api` is keyword-only, as the stub says. Legacy calls, including an explicit `api="legacy"`, emit the documented DeprecationWarning, and it is visible under the default warning filters.
- Edge cases:
  - The input checks work: NaN in X, mismatched lengths, negative weights, `dead` coded 1/2. A bool `dead` or bool treatment column is accepted and gives the same result as 0/1.
  - Perfect separation (F7).
  - Cox with no events returns `nan` with `converged=False`. It is flagged, so I did not count it as a finding.
  - OLS with n < p or n = p gives an all-nan covariance.
  - 0-indexed ordinal y gives the same fit as 1-indexed, although the README says y must be 1-indexed.
- Extra reference checks:
  - `fast_ordinal_regression` agrees with statsmodels OrderedModel to 4 digits.
  - `newcombe_independent_ci` agrees with statsmodels `method="newcomb"` to 5 digits.
  - `mn_ci`/`mn_pvalue` disagree with statsmodels `confint_proportions_2indep(method="score", correction=True)` in the 3rd digit at a nonzero delta. I computed the Miettinen–Nurminen statistic by hand (restricted MLE, N/(N-1) correction), and EDI matches it to 6 digits at every delta. `mn_ci` also inverts `mn_pvalue` exactly. So the difference is on the statsmodels side and is not reported.
  - The probit SE differs from statsmodels GLM-IRLS in the 3rd digit because the kernel uses observed information, as its docstring says. It equals `sm.Probit` exactly.
  - NegBin: statsmodels' default fit stops about 1e-5 short of the MLE. EDI equals a tightened Newton fit.

## New findings (details in findings.md)
F1: canonical `fixed_idx` is not converted in the Cox, stratified Cox and Weibull kernels, so they silently fix the treatment. F2: the canonical error message says "one-based". F3: the README's no-intercept advice is wrong for Weibull AFT and gives a badly biased estimate. F4: an out-of-range `j` gives a silent `nan`. F5: canonical coefficient keys are not common (`params`/`beta`). F6: `help()` and the docstrings never mention `api`. F7: perfect separation reports `converged=True`. F8: canonical ordinal `covariance` is not aligned with `coefficients`. F9: the cloglog ordinal kernel's sign convention is opposite to its siblings and undocumented.

## What I could not do, and why
- I did not test the GLMM/LMM group-size > 2 "silently corrupts memory" warning, or the zero-inflated/hurdle kernels against statsmodels, for lack of time.
- No R was used. The task area is the Python package, so the findings' repros are Python scripts that need only numpy (statsmodels only for the optional reference lines). The required R `.libPaths()` opening line does not apply, and I noted that at the top of findings.md.

## Where I had to guess
- I read "canonical `fixed_idx`" as zero-based for every kernel that has `fixed_idx`, as both the README and the article say "throughout". F1 rests on that reading.
- For Weibull, I assumed the README's "survival kernels take X with NO intercept column" covers `fast_weibull_regression_general`, because the comment heads the whole Survival block, which includes the Weibull calls.
- For the defaults `j=2` / `j_treat=2` under canonical, the docs are silent. I accepted "still means the treatment column" as intended and only mention it in F6.
- I counted `converged=False` with `nan` for Cox with zero events as adequately flagged, and did not report it.
- For F7, I judged that `converged=True` with no warning under complete separation is worth reporting, because the article tells users to rely on `converged`.

## Known findings re-checked
- `ds-python-kernels-44358267779-f1` (SIGILL on import): closed and still fixed. 1.0.7 imports and runs.
- `ds-python-kernels-47619556342-f1` (NegBin lbfgs stops early): **no longer reproduces** on my data. Weighted lbfgs reaches a gradient norm of 4e-10 and equals newton_raphson and a row-expanded statsmodels fit (0.432121 vs 0.432126).
- `ds-python-kernels-47619556342-f2` (y range not checked): still reproduces. Logistic with y coded 1/2 and Poisson with negative counts return coefficients around 1e11–1e12 with no error.
- `ds-python-kernels-47619556342-f3` (Cox accepts negative times): behaves differently now. Negative times are still accepted without a check, but the fit equals the fit on the unshifted times (5 iterations), not the old 18.42 / SE 1331.
- `ds-python-kernels-47619556342-f4` (optimization_alg not validated): still reproduces. Logistic `'foo'` and Poisson `'LBFGS'` are accepted silently.
- `ds-python-kernels-47619556342-f5` (article's `ssq_b_j` claim): still reproduces. The article's Task 3 text still says the result "also has an `ssq_b_j` field ... `nan`".
- `ds-python-kernels-47619556342-f6` (log-rank needs int arrays): still reproduces (pybind TypeError for float `dead`/`w`), now also under `api="canonical"`.
- `ds-python-kernels-47619556342-f7` (all-zero weights): still reproduces. b = 0, `converged=True`, SE 14206.
- `ds-python-kernels-47619556342-f8` (Cox `min_eigenvalue_information` is nan): still reproduces. The real minimum eigenvalue is 34.8. The same `nan` also appears in `fast_robust_regression` and `fast_weibull_regression_general` results.
- `ds-python-kernels-47619556342-f9` (RMST tau undocumented): still reproduces. The `get_survival_stat_diff` docstring does not mention tau.
- `ds-python-kernels-47619556342-f10` (one-arm w gives nan): still reproduces. `wilcox_hl_point_estimate`, `get_survival_stat_diff` and the log-rank `beta_hat` return `nan` silently.
- `ds-python-kernels-44358267779-f2`, `-f3` (dismissed): not re-argued. The README now states Breslow ties, and Cox with ties matches PHReg(breslow).

## Cross-check packages
statsmodels, scipy, lifelines, pandas and numpy were all available. Nothing was missing.
