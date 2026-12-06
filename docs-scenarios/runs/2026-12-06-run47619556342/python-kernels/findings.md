# Findings: python-kernels (edi_kernels 1.0.5, run 2026-12-06)

This area is the Python package, so every repro is a Python script. Run it with
`/home/runner/work/_temp/venv/bin/python`. It uses only numpy-simulated data with a fixed seed. The same scripts are in `repros/`.

### F1: `fast_neg_bin` with its default optimizer (`lbfgs`) stops with a gradient norm of 0.13 but reports `converged=True`, and the weighted treatment estimate is off from the MLE in the 3rd significant digit
- Kind: reference mismatch
- Expected: The `fast_neg_bin` docstring says `eps_g : float, default 1e-6  Convergence tolerance for the gradient`. A fit that reports `converged=True` should therefore have a gradient norm near 1e-6 and should match the statsmodels `NegativeBinomial` MLE to 3+ digits. The README speed table puts `fast_neg_bin` next to statsmodels `NegativeBinomial` as the same model.
- Observed (n = 300, integer frequency weights 1..3):
  ```
  {} b_w = 0.42737 se = 0.07454 converged = True gradient_norm = 0.12547760555223542
  {'eps_g': 1e-10} b_w = 0.42764 se = 0.07453 converged = True gradient_norm = 0.00017599422292021715
  {'optimization_alg': 'newton_raphson'} b_w = 0.42764 se = 0.07453 converged = True gradient_norm = 2.3946758063091495e-07
  statsmodels (frequency-expanded) b_w = 0.42764 se = 0.07453
  ```
  With the defaults the estimate rounds to 0.427 where the MLE is 0.428. In `analysis.py` the default lbfgs fit was the only kernel/option that missed statsmodels in the 4th digit, in 3 of 4 NegBin fits: 0.423744 vs 0.424093, 0.062618 vs 0.062885, and with weights 0.007881 vs 0.007938 (a relative error of 0.7%, i.e. a mismatch at 3 significant digits). With `newton_raphson` every one of them matches. Even `eps_g=1e-10` stops at a gradient norm of 1.8e-4 and still reports `converged=True`, so `eps_g` does not act as a gradient-norm tolerance. Without weights on the same data the default fit also stops early (gradient_norm 0.0105, b_w 0.424927 against the MLE 0.424890; this agrees to 3 digits but not 4).
- Repro:
  ```python
  import numpy as np, edi_kernels as ek, statsmodels.api as sm
  rng = np.random.default_rng(20261206)
  n = 300
  w = rng.binomial(1, 0.35, n).astype(float)
  x1 = rng.normal(size=n); x2 = rng.normal(size=n)
  X = np.column_stack([np.ones(n), w, x1, x2])
  _ = rng.poisson(np.exp(0.3 + 0.5 * w + 0.2 * x1))          # (Poisson outcome, unused here)
  wt = rng.integers(1, 4, n).astype(float)                    # integer frequency weights 1..3
  mu = np.exp(0.3 + 0.5 * w + 0.2 * x1)
  y = rng.negative_binomial(3.0, 3.0 / (3.0 + mu)).astype(np.int32)
  for kw in [{}, {"eps_g": 1e-10}, {"optimization_alg": "newton_raphson"}]:
      f = ek.fast_neg_bin(X, y, weights=wt, **kw)
      print(kw, "b_w =", round(f["b"][1], 5), "se =", round(np.sqrt(f["ssq_b_2"]), 5),
            "converged =", f["converged"], "gradient_norm =", f["gradient_norm"])
  idx = np.repeat(np.arange(n), wt.astype(int))
  r = sm.NegativeBinomial(y[idx], X[idx]).fit(disp=0, method="newton", maxiter=200)
  print("statsmodels (frequency-expanded) b_w =", round(r.params[1], 5), "se =", round(r.bse[1], 5))
  ```
- Workaround used: `optimization_alg="newton_raphson"`. Its result matches statsmodels to 6 digits.

### F2: `fast_logistic_regression`, `fast_probit_regression` and `fast_poisson_regression` accept a response outside its range (binary `y` coded 1/2 or -1/1, negative counts) and return nonsense, sometimes with `converged=True`
- Kind: accepted bad input
- Expected: The docstrings say `y : Numeric vector of binary (0/1) responses` (logistic, probit) and `Numeric vector of non-negative integer count responses` (Poisson). The README "Input checks" section says "Every kernel checks its inputs before calling the C++ solver and raises `ValueError` naming the bad argument". It also says that before the checks were added, a 1/2 coding "gave a silent `nan` or a sign-flipped estimate". `fast_neg_bin` does check its count response (`ValueError: fast_neg_bin(): argument 'y' must be >= 0; found -1`), but its siblings do not.
- Observed:
  ```
  logistic y=1/2, irls : {'b': array([6.440e+11, 1.792e+11]), 'converged': False, 'num_iter': 100, 'ssq_b_2': 685714285.7142854}
  logistic y=1/2, lbfgs: {'b': array([6.97375358e+30, 3.70812863e+30]), 'converged': True, 'num_iter': 3, 'ssq_b_2': 685714285.7142857}
  logistic y=-1/1      : {'b': array([-0.78015856,  1.53393036]), 'converged': True, 'num_iter': 5, 'ssq_b_2': 0.316399286987522}
  probit   y=1/2       : {'b': array([6.65417465e+00, 5.01296489e-09]), 'converged': True, 'num_iter': 24, 'ssq_b_2': 104156283.96673577}
  poisson  y=-count    : {'b': array([-6.37428572e+11, -1.77371431e+11]), 'converged': False, 'num_iter': 100, 'ssq_b_2': 685714285.7142857}
  neg_bin  y=-count    : ValueError: fast_neg_bin(): argument 'y' must be >= 0; found -1
  ```
  The -1/1 logistic fit and the 1/2 probit and lbfgs-logistic fits report `converged=True` with finite-looking numbers and no warning. The same happens with `set_checks(True)`, the default.
- Repro:
  ```python
  import numpy as np, edi_kernels as ek
  rng = np.random.default_rng(1)
  n = 60
  w = rng.binomial(1, 0.4, n); d = rng.binomial(1, 0.7, n)
  X = np.column_stack([np.ones(n), w]).astype(float)
  keep = ("b", "converged", "num_iter", "ssq_b_2")
  show = lambda f: {k: f[k] for k in keep}
  print("logistic y=1/2, irls :", show(ek.fast_logistic_regression(X, d + 1.0)))
  print("logistic y=1/2, lbfgs:", show(ek.fast_logistic_regression(X, d + 1.0, optimization_alg="lbfgs")))
  print("logistic y=-1/1      :", show(ek.fast_logistic_regression(X, 2.0 * d - 1)))
  print("probit   y=1/2       :", show(ek.fast_probit_regression(X, d + 1.0)))
  print("poisson  y=-count    :", show(ek.fast_poisson_regression(X, -d.astype(float))))
  try:
      ek.fast_neg_bin(X, -d.astype(np.int32))
  except ValueError as e:
      print("neg_bin  y=-count    : ValueError:", e)
  ```
- Workaround used: recode y to 0/1 yourself before the call.

### F3: `fast_coxph_regression` accepts negative survival times. With the default `smart_cold_start=True` it does 0 iterations and returns a log hazard ratio of 18.42 (SE 1331); with `smart_cold_start=False` the same data fit fine
- Kind: accepted bad input
- Expected: The docstring says `y : Numeric vector of survival/censoring times`. Times are non-negative; statsmodels `PHReg` raises `ValueError: endog must be non-negative`. The README promises that every kernel raises `ValueError` naming the bad argument. Since the Cox partial likelihood depends only on the order of the times, a fit could also legitimately go ahead, as `smart_cold_start=False` shows. Either way, the result should not depend on the starting-value heuristic.
- Observed:
  ```
  default {'coefficients': array([18.42068074]), 'converged': False, 'num_iter': 0} has vcov: True
  smart_cold_start=False {'coefficients': array([0.03116446]), 'converged': True, 'num_iter': 3} has vcov: True
  10 - t  {'coefficients': array([0.03116453]), 'converged': True, 'num_iter': 4} has vcov: True
  ```
  The default fit also returns `vcov = [[1770947.7]]` and `fisher_information = [[5.6e-07]]`. 18.42 is ln(1e8), i.e. the starting value. No error or warning is raised; only `converged=False` gives it away.
- Repro:
  ```python
  import numpy as np, edi_kernels as ek
  rng = np.random.default_rng(1)
  n = 60
  w = rng.binomial(1, 0.4, n); d = rng.binomial(1, 0.7, n).astype(float); t = rng.exponential(1, n)
  X = w.reshape(-1, 1).astype(float)
  for lab, kw in [("default", {}), ("smart_cold_start=False", {"smart_cold_start": False})]:
      f = ek.fast_coxph_regression(X, -t, d, **kw)
      print(lab, {k: f[k] for k in ("coefficients", "converged", "num_iter")}, "has vcov:", "vcov" in f)
  f = ek.fast_coxph_regression(X, 10 - t, d)   # same ordering, all positive
  print("10 - t ", {k: f[k] for k in ("coefficients", "converged", "num_iter")}, "has vcov:", "vcov" in f)
  ```
- Workaround used: none needed for real data. Shifting or checking the times first avoids it.

### F4: An unknown `optimization_alg` string is silently replaced by the default in `fast_logistic_regression`, `fast_probit_regression` and `fast_coxph_regression`, while `fast_poisson_regression` rejects `'foo'` but accepts `'LBFGS'` and `''`
- Kind: inconsistency
- Expected: The logistic, probit and Poisson docstrings say `optimization_alg : str, default "irls"  Optimization algorithm ("irls" or "lbfgs")`. The README "Input checks" says the checks cover "choices such as `reference`, `requested_stat`, `method`, `family` and `link`" and raise `ValueError` naming the argument. `fast_robust_regression(method="foo")` does that (`argument 'method' must be one of 'M', 'MM'; not 'foo'`). A typo such as `"LBFGS"` should either work everywhere or be rejected everywhere.
- Observed:
  ```
  logistic  'LBFGS'           accepted  num_iter= 5  b_w=-0.0824636724   (same as 'irls'; 'lbfgs' gives 9 iterations)
  logistic  'foo'             accepted  num_iter= 5  b_w=-0.0824636724
  probit    'foo'             accepted  num_iter= 6  b_w=-0.0560620989
  poisson   'LBFGS'           accepted  num_iter= 8  b_w=-0.0542278850   (same as 'lbfgs')
  poisson   'foo'             ValueError: optimization_alg must be one of 'irls', 'lbfgs', or 'newton_raphson'
  poisson   ''                accepted  num_iter= 6  b_w=-0.0542268633
  coxph     'irls'            accepted  num_iter= 3                      (Cox has no IRLS)
  coxph     'foo'             accepted  num_iter= 3
  ```
  So `"LBFGS"` runs L-BFGS for Poisson but IRLS for logistic, with no message. Poisson's error lists `'newton_raphson'`, which its docstring does not mention. The Poisson error also does not follow the README's "`<function>(): argument '<name>' ...`" message format. `fast_neg_bin(optimization_alg="foo")` raises `optimization_alg must be one of 'lbfgs' or 'newton_raphson'`.
- Repro:
  ```python
  import numpy as np, edi_kernels as ek
  rng = np.random.default_rng(5)
  n = 40
  w = rng.binomial(1, 0.5, n).astype(float); x = rng.normal(size=n)
  yb = rng.binomial(1, 0.5, n).astype(float)
  X = np.column_stack([np.ones(n), w, x])
  kern = {"logistic": lambda a: ek.fast_logistic_regression(X, yb, optimization_alg=a),
          "probit":   lambda a: ek.fast_probit_regression(X, yb, optimization_alg=a),
          "poisson":  lambda a: ek.fast_poisson_regression(X, yb, optimization_alg=a),
          "coxph":    lambda a: ek.fast_coxph_regression(X[:, 1:], np.abs(x) + 0.1, np.ones(n), optimization_alg=a)}
  for name, f in kern.items():
      for alg in ["irls", "lbfgs", "newton_raphson", "LBFGS", "foo", ""]:
          try:
              r = f(alg)
              b = r.get("b", r.get("coefficients"))
              print(f"{name:9s} {alg!r:17s} accepted  num_iter={r['num_iter']:2d}  b_w={b[1] if name != 'coxph' else b[0]:.10f}")
          except ValueError as e:
              print(f"{name:9s} {alg!r:17s} ValueError: {e}")
  ```
- Workaround used: spell the algorithm exactly in lower case and check `num_iter` to see which one ran.

### F5: The article says the `fast_logistic_regression` result "also has an `ssq_b_j` field, but this kernel leaves it as `nan`"; there is no such key, and the result now carries `vcov` and `ssq_b_2`
- Kind: false docs
- Expected: article "EDI from Python", Task 3: "The result also has an `ssq_b_j` field, but this kernel leaves it as `nan`, so do not read the variance from there". The same article ("Everything else is R only", last bullet) says Python has `_with_var`-type variance output only for the log-/identity-binomial, ZINB and ZAP kernels, and that for the others you "compute the standard error from the information matrix". The README and the 1.0.5 docstring instead say `estimate_only=False` returns `vcov` and `ssq_b_2` for OLS, logistic, probit, Poisson and NegBin, and that "those keys [ssq_b_j] are not returned".
- Observed:
  ```
  ['XtWX', 'b', 'converged', 'gradient_norm', 'hit_iteration_cap', 'mu', 'neg_loglik', 'num_iter', 'score', 'ssq_b_2', 'vcov']
  False 0.22835418597856383 0.22835418597856383
  ```
  `fit["ssq_b_j"]` raises `KeyError`. `ssq_b_2` exists and equals `inv(XtWX)[1, 1]`. The article and the README/docstrings disagree on what the kernel returns.
- Repro:
  ```python
  import numpy as np, edi_kernels as ek
  rng = np.random.default_rng(2026)
  n = 80
  X = np.column_stack([np.ones(n), rng.binomial(1, 0.5, n), rng.normal(50, 10, n)])
  event = rng.binomial(1, 1 / (1 + np.exp(-(-3 + 0.05 * X[:, 2] + X[:, 1])))).astype(float)
  fit = ek.fast_logistic_regression(X, event)          # as in the article, Task 3
  print(sorted(fit.keys()))
  print("ssq_b_j" in fit, fit.get("ssq_b_2"), np.linalg.inv(fit["XtWX"])[1, 1])
  ```
- Workaround used: read `fit["vcov"][1, 1]` (or `ssq_b_2`).

### F6: `fast_logrank_stats` and `fast_gehan_wilcox_stats` raise a pybind `TypeError` for a float 0/1 `dead`/`w` array, which the other survival kernels accept
- Kind: inconsistency
- Expected: The docstrings say `dead`/`w` are "0/1 vectors". `get_survival_stat_diff`, `wilcox_hl_point_estimate` and `fast_coxph_regression` all accept float64 0/1 arrays. The article reads its trial data with `np.genfromtxt`, which gives float64 `w` and `dead` columns. The README promises a `ValueError` naming the bad argument.
- Observed:
  ```
  get_survival_stat_diff    float64 arrays  -> -0.3793526153532001
  fast_coxph_regression     float64 arrays  -> [0.551498]
  fast_logrank_stats        float64 arrays  -> TypeError: fast_logrank_stats(): incompatible function arguments. The following argument types are supported:
  fast_logrank_stats        int64 arrays    -> 4.115914249039875
  fast_gehan_wilcox_stats   float64 arrays  -> TypeError: fast_gehan_wilcox_stats(): incompatible function arguments. The following argument types are supported:
  fast_gehan_wilcox_stats   int64 arrays    -> 2.9009937005891646
  ```
  The TypeError goes on to print the full C++ signature (`dead: collections.abc.Sequence[typing.SupportsInt | typing.SupportsIndex]`). It does not name the argument or say "cast to int".
- Repro:
  ```python
  import numpy as np, edi_kernels as ek
  rng = np.random.default_rng(3)
  n = 50
  t = rng.exponential(1.0, n)
  dead = rng.binomial(1, 0.7, n).astype(float)   # float 0/1, e.g. as np.genfromtxt reads a CSV
  w = rng.binomial(1, 0.5, n).astype(float)
  for name, f in [("get_survival_stat_diff", lambda d, ww: ek.get_survival_stat_diff(t, d, ww, "median")),
                  ("wilcox_hl_point_estimate", lambda d, ww: ek.wilcox_hl_point_estimate(t, ww)),
                  ("fast_coxph_regression", lambda d, ww: ek.fast_coxph_regression(ww.reshape(-1, 1), t, d)["coefficients"]),
                  ("fast_logrank_stats", lambda d, ww: ek.fast_logrank_stats(t, d, ww)["score"]),
                  ("fast_gehan_wilcox_stats", lambda d, ww: ek.fast_gehan_wilcox_stats(t, d, ww)["score"])]:
      for lab, d, ww in [("float64 arrays", dead, w), ("int64 arrays", dead.astype(np.int64), w.astype(np.int64)),
                         ("int32 arrays", dead.astype(np.int32), w.astype(np.int32))]:
          try:
              print(f"{name:25s} {lab:15s} ->", f(d, ww))
          except Exception as e:
              print(f"{name:25s} {lab:15s} -> {type(e).__name__}: {str(e).splitlines()[0]}")
  ```
- Workaround used: `.astype(np.int32)` on `dead` and `w`.

### F7: With all-zero `weights`, `fast_logistic_regression` and `fast_poisson_regression` return b = 0 with `converged=True` and a finite SE of 31725 instead of an error or the documented all-`nan` vcov
- Kind: accepted bad input
- Expected: The docstrings say `weights : Optional nonnegative row weights`. They also say that `vcov` is "the inverse of the information matrix XtWX ... (all nan if singular)". With every weight 0 there is no data and XtWX is (numerically) the zero matrix, so the call should raise `ValueError`, or at least return `converged=False` and an all-`nan` vcov. Negative weights are rejected (`argument 'weights' must be >= 0.0`), but all-zero weights are not.
- Observed:
  ```
  logistic b = [0. 0. 0.] converged = True max|XtWX| = 4.000000000000002e-09 se_w = 31725.00086660626
  poisson b = [0. 0. 0.] converged = True max|XtWX| = 3.9999999999999994e-09 se_w = 31725.00086660627
  ```
  The same "tiny XtWX, finite huge vcov, `converged=True`" pattern appears for complete separation in logistic regression (y = w): b_w = 44.4, SE about 21000, `converged=True`, and no warning. statsmodels warns `PerfectSeparationWarning`.
- Repro:
  ```python
  import numpy as np, edi_kernels as ek
  rng = np.random.default_rng(5)
  n = 40
  w = rng.binomial(1, 0.5, n).astype(float); x = rng.normal(size=n)
  yb = rng.binomial(1, 0.5, n).astype(float)
  X = np.column_stack([np.ones(n), w, x])
  for name, f in [("logistic", ek.fast_logistic_regression), ("poisson", ek.fast_poisson_regression)]:
      r = f(X, yb, weights=np.zeros(n))
      print(name, "b =", r["b"], "converged =", r["converged"], "max|XtWX| =", np.abs(r["XtWX"]).max(),
            "se_w =", np.sqrt(r["ssq_b_2"]))
  ```
- Workaround used: none. Check the weights before the call.

### F8: `fast_coxph_regression` and `fast_stratified_coxph_regression` always return `min_eigenvalue_information = nan`, even for a well-conditioned converged fit, and the docstrings do not say so
- Kind: silent NA
- Expected: Either the minimum eigenvalue of the returned `fisher_information`, or a docstring note like the one `fast_robust_regression` has ("'min_eigenvalue_information' (always nan: the IRLS kernel never sets it)"). The Cox docstrings have no Returns section at all.
- Observed:
  ```
  True nan 36.6070277335512
  True nan 35.60639579649597
  ```
  (converged, returned `min_eigenvalue_information`, actual smallest eigenvalue of the returned `fisher_information`)
- Repro:
  ```python
  import numpy as np, edi_kernels as ek
  rng = np.random.default_rng(11)
  n = 200
  X = np.column_stack([rng.binomial(1, 0.5, n), rng.normal(size=n)]).astype(float)
  t = rng.exponential(np.exp(-0.5 * X[:, 0])); d = rng.binomial(1, 0.8, n).astype(float)
  f = ek.fast_coxph_regression(X, t, d)
  s = ek.fast_stratified_coxph_regression(X, t, d, rng.integers(0, 2, n).astype(np.int32))
  print(f["converged"], f["min_eigenvalue_information"], np.linalg.eigvalsh(f["fisher_information"]).min())
  print(s["converged"], s["min_eigenvalue_information"], np.linalg.eigvalsh(s["fisher_information"]).min())
  ```
- Workaround used: `np.linalg.eigvalsh(fit["fisher_information"]).min()`.

### F9: `get_survival_stat_diff(..., "restricted_mean")` does not say up to which time tau the mean is restricted, and it takes no tau argument; the value changes several-fold with tau
- Kind: insufficient docs
- Expected: An RMST difference cannot be read without its restriction time. The docstring says only "requested_stat is 'median' (...) or 'restricted_mean'". The README benchmarks it against lifelines `utils.restricted_mean_survival_time`, which requires `t=`.
- Observed: By trial and error, the kernel's value equals lifelines with tau = the smaller of the two arms' largest observed times. That rule is not written anywhere I was allowed to read.
  ```
  edi_kernels 0.083524   lifelines tau=max(t)                 0.034696
  edi_kernels 0.083524   lifelines tau=min of per-arm max(t)  0.083524
  edi_kernels 0.083524   lifelines tau=tau = 2                0.125310
  ```
- Repro:
  ```python
  import numpy as np, edi_kernels as ek
  from lifelines import KaplanMeierFitter
  from lifelines.utils import restricted_mean_survival_time as rmst
  rng = np.random.default_rng(42)
  n = 200
  w = rng.binomial(1, 0.4, n).astype(np.int32)
  t = rng.exponential(1, n); d = rng.binomial(1, 0.7, n).astype(np.int32)
  ek_val = ek.get_survival_stat_diff(t, d, w, "restricted_mean")
  k1 = KaplanMeierFitter().fit(t[w == 1], d[w == 1]); k0 = KaplanMeierFitter().fit(t[w == 0], d[w == 0])
  for lab, tau in [("max(t)", t.max()), ("min of per-arm max(t)", min(t[w == 1].max(), t[w == 0].max())), ("tau = 2", 2.0)]:
      print(f"edi_kernels {ek_val:.6f}   lifelines tau={lab:22s} {rmst(k1, t=tau) - rmst(k0, t=tau):.6f}")
  ```
- Workaround used: matched lifelines with tau = min over arms of the largest observed time.

### F10: With a treatment vector that has only one arm (all `w` = 1), the two-sample kernels return `nan` with no error or warning
- Kind: silent NA
- Expected: The README's input checks are meant to stop bad treatment vectors with a `ValueError` naming `w`. A `w` with no control subjects passes the "0/1" check, but no two-sample contrast exists, so the call should raise, e.g. "`w` must contain both 0 and 1". Instead the result is `nan`, which silently ends up in downstream tables.
- Observed (with `warnings.simplefilter("error")`, so no warning was emitted):
  ```
  fast_logrank_stats -> {'score': 0.0, 'var_score': nan, 'beta_hat': nan, 'se_beta_hat': nan, 'n_treat': 50, 'n_control': 0}
  fast_gehan_wilcox_stats -> {'score': 0.0, 'var_score': nan, 'beta_hat': nan, 'se_beta_hat': nan, 'n_treat': 50, 'n_control': 0}
  get_survival_stat_diff median -> nan
  get_survival_stat_diff restricted_mean -> nan
  wilcox_hl_point_estimate -> nan
  ```
- Repro:
  ```python
  import warnings; warnings.simplefilter("error")      # turn any warning into an error, so none can pass unseen
  import numpy as np, edi_kernels as ek
  rng = np.random.default_rng(42)
  n = 50
  t = rng.exponential(1, n); d = rng.binomial(1, 0.7, n).astype(np.int32); y = rng.normal(size=n)
  w1 = np.ones(n, dtype=np.int32)                      # everybody treated: no control arm
  for name, f in [("fast_logrank_stats", lambda: ek.fast_logrank_stats(t, d, w1)),
                  ("fast_gehan_wilcox_stats", lambda: ek.fast_gehan_wilcox_stats(t, d, w1)),
                  ("get_survival_stat_diff median", lambda: ek.get_survival_stat_diff(t, d, w1, "median")),
                  ("get_survival_stat_diff restricted_mean", lambda: ek.get_survival_stat_diff(t, d, w1, "restricted_mean")),
                  ("wilcox_hl_point_estimate", lambda: ek.wilcox_hl_point_estimate(y, w1))]:
      try:
          print(name, "->", f())
      except Exception as e:
          print(name, "->", type(e).__name__, e)
  ```
- Workaround used: check that both arms are present before calling.
