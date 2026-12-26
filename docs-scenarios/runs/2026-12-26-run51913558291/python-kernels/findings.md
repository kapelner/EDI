# Findings: python-kernels (edi_kernels 1.0.7, run 2026-12-26)

All repros are Python. They run in a fresh interpreter (`/home/runner/work/_temp/venv/bin/python`) and only need numpy (plus statsmodels where stated). The R `.libPaths()` line does not apply: the task is the Python package, and no R is used.

### F1: With `api="canonical"`, `fast_coxph_regression`, `fast_stratified_coxph_regression` and `fast_weibull_regression_general` still read `fixed_idx` as 1-based, so they silently fix the wrong coefficient (here the treatment effect)
- Kind: documented option fails
- Expected: README "Usage": "Public kernels accept `api="canonical"` for zero-based `fixed_idx`, `j`, and `j_treat`". Article "EDI from Python", "Differences to watch" > Indexing: "Pass `api="canonical"` to use zero-based positions throughout." So with X = [w, x1], canonical `fixed_idx=[1]` should fix x1, the same fit as legacy `fixed_idx=[2]`. 14 other kernels do exactly this: fast_ols, fast_robust_regression, logistic, probit, log/identity binomial, Poisson, neg_bin, truncated negbin, beta, ordinal, gaussian_lmm, zinb and zero_augmented_poisson.
- Observed: canonical `fixed_idx=[1]` fixes coefficient 0 (the treatment `w`) at the given value. Canonical `fixed_idx=[2]` is accepted, although with 2 parameters it is out of range for a zero-based index, and it fixes x1. No warning is given. Output of the repro:
  ```
  legacy    fixed_idx=[2]: [ 0.4467 -0.3   ]
  canonical fixed_idx=[1]: [-0.3    -0.2363]     <- treatment fixed at -0.3
  canonical fixed_idx=[2]: [ 0.4467 -0.3   ]     <- accepted, behaves 1-based
  strat legacy [ 0.4198 -0.3   ]
  strat canonical [-0.3    -0.2347]
  weibull legacy [-0.4726  0.3    -0.0118]
  weibull canonical [0.3    0.2693 0.0787]
  ols same: True
  ```
  I found this with a 17-kernel sweep: for each kernel, canonical `fixed_idx=[k]` against legacy `fixed_idx=[k+1]`. Only these three kernels disagree.
  A canonical-API user who fixes a nuisance coefficient (e.g. a profile likelihood or score test for the treatment) gets the treatment held fixed instead, with plausible-looking numbers.
- Repro:
  ```python
  import warnings, numpy as np, edi_kernels as ek
  warnings.simplefilter("ignore", DeprecationWarning)
  rng = np.random.default_rng(99)
  n = 300
  w = (rng.random(n) < 0.5).astype(float); x1 = rng.normal(size=n)
  Xi = np.column_stack([np.ones(n), w, x1])            # draw order kept from the full test
  yc = 1 + 0.5 * w + 0.3 * x1 + rng.normal(size=n)
  X = np.asfortranarray(Xi[:, 1:])                      # survival: no intercept
  t = rng.exponential(np.exp(-(0.5 * w - 0.3 * x1))); cens = rng.exponential(3, n)
  dead = (t <= cens).astype(float); y = np.minimum(t, cens)
  fv = np.array([-0.3])
  print("legacy    fixed_idx=[2]:", np.round(ek.fast_coxph_regression(X, y, dead, fixed_idx=np.array([2]), fixed_values=fv, api="legacy")["coefficients"], 4))
  print("canonical fixed_idx=[1]:", np.round(ek.fast_coxph_regression(X, y, dead, fixed_idx=np.array([1]), fixed_values=fv, api="canonical")["coefficients"], 4))
  print("canonical fixed_idx=[2]:", np.round(ek.fast_coxph_regression(X, y, dead, fixed_idx=np.array([2]), fixed_values=fv, api="canonical")["coefficients"], 4))
  strata = (np.arange(n) % 2).astype(np.int32)
  for api, k in [("legacy", 2), ("canonical", 1)]:
      print("strat", api, np.round(ek.fast_stratified_coxph_regression(X, y, dead, strata, fixed_idx=np.array([k]), fixed_values=fv, api=api)["coefficients"], 4))
  yex = np.where(dead == 1, y, np.nan); yL = np.where(dead == 0, y, np.nan); yR = np.where(dead == 0, np.inf, np.nan)
  for api, k in [("legacy", 2), ("canonical", 1)]:
      f = ek.fast_weibull_regression_general(X, yex, yL, yR, fixed_idx=np.array([k]), fixed_values=np.array([0.3]), api=api)
      print("weibull", api, np.round(f["params"], 4))
  # compare: fast_ols does convert (canonical [2] == legacy [3])
  a = ek.fast_ols(Xi, yc, fixed_idx=np.array([3]), fixed_values=np.array([0.3]), api="legacy")["b"]
  b = ek.fast_ols(Xi, yc, fixed_idx=np.array([2]), fixed_values=np.array([0.3]), api="canonical")["coefficients"]
  print("ols same:", np.allclose(a, b))
  ```
- Workaround used, if any: for these three survival kernels, pass the legacy 1-based index even under `api="canonical"`, or use `api="legacy"`.

### F2: Under `api="canonical"`, an out-of-range `fixed_idx` raises "fixed_idx entries must be one-based indices", which contradicts the zero-based convention the user asked for
- Kind: false message
- Expected: README "Usage": canonical `fixed_idx` is zero-based. The error should say "zero-based" (or give the valid range 0..p-1).
- Observed: `fast_ols(X, y, fixed_idx=np.array([4]), fixed_values=..., api="canonical")` with 4 columns raises `ValueError: fixed_idx entries must be one-based indices within the parameter vector`. The same text appears for `fast_coxph_regression(..., fixed_idx=np.array([-1]), api="canonical")`. A user who follows the message and switches to one-based indices gets a different coefficient fixed, with no error (canonical `[k]` fixes column k, zero-based, in fast_ols).
- Repro:
  ```python
  import numpy as np, edi_kernels as ek
  rng = np.random.default_rng(1)
  n = 50
  X = np.column_stack([np.ones(n), rng.binomial(1, 0.5, n), rng.normal(size=n), rng.normal(size=n)])
  y = X @ [1, 0.5, 0.2, -0.1] + rng.normal(size=n)
  try:
      ek.fast_ols(X, y, fixed_idx=np.array([4]), fixed_values=np.array([0.0]), api="canonical")
  except ValueError as e:
      print(e)
  ```
- Workaround used, if any: none needed; read the message as "index out of range".

### F3: The README tells users to give `fast_weibull_regression_general` an X with no intercept column, but the kernel adds no intercept, so following the README fits a no-intercept AFT and the treatment estimate is badly biased
- Kind: false docs
- Expected: README "Usage" > "Survival" code block, first comment: "# survival kernels take X with NO intercept column -- the baseline hazard/log-scale absorbs it." The block then calls `fast_weibull_regression_general(X, y_exact, y_L, y_R, ...)` with `X = [w, x1]`. The `fast_weibull_regression_general` docstring only says "A numeric matrix of predictors" and "'params' = [beta, log_sigma]", so it says nothing about an intercept.
- Observed: with X = [w, x1] (README layout), `params` has length 3 = [beta_w, beta_x1, log_sigma], and there is no intercept anywhere. Simulated Weibull AFT (true log-time intercept 1.0, w effect 0.5, sigma 0.7), seed 31, n = 250:
  ```
  lifelines WeibullAFTFitter: w 0.442103 (se 0.113529), x1 -0.330566 (0.054640), Intercept 0.985020, rho_ 0.407195
  ek, no intercept (README):  params [ 1.56494 -0.18603  0.11044]          se [0.15175 0.06404 0.05141]
  ek, with intercept column:  params [ 0.98502  0.4421  -0.33057 -0.40719] se [0.07188 0.11353 0.05464 0.06235]
  ```
  With an intercept column, the fit matches lifelines to 5 digits (log_sigma = -log rho). Without one, as the README says, the treatment estimate is 1.565 instead of 0.442 and `converged=True`. Nothing warns.
- Repro:
  ```python
  import warnings, numpy as np, edi_kernels as ek
  warnings.simplefilter("ignore", DeprecationWarning)
  rng = np.random.default_rng(31)
  n = 250
  w = (rng.random(n) < 0.5).astype(float); x1 = rng.normal(size=n)
  logT = 1.0 + 0.5 * w - 0.3 * x1 + 0.7 * np.log(rng.exponential(size=n))
  T = np.exp(logT); C = rng.exponential(6, n)
  dead = T <= C; y = np.minimum(T, C)
  yex = np.where(dead, y, np.nan); yL = np.where(~dead, y, np.nan); yR = np.where(~dead, np.inf, np.nan)
  for lab, X in [("README layout, no intercept", np.column_stack([w, x1])),
                 ("with intercept column", np.column_stack([np.ones(n), w, x1]))]:
      f = ek.fast_weibull_regression_general(X, yex, yL, yR, api="canonical")
      print(lab, np.round(f["params"], 5), f["converged"])
  # reference (optional): lifelines WeibullAFTFitter gives w = 0.442103, Intercept = 0.985020
  ```
- Workaround used, if any: add a column of ones to X for the Weibull kernel. Keep it intercept-free for the Cox kernels.

### F4: An out-of-range variance index `j` (larger than the number of coefficients) is accepted by `fast_robust_regression`, `fast_log_binomial_regression_with_var`, `fast_identity_binomial_regression_with_var` and `fast_hurdle_negbin`, which return `ssq_b_j = nan` with no error or warning, under both APIs
- Kind: silent NA
- Expected: README "Input checks": "Every kernel checks its inputs ... and raises `ValueError` naming the bad argument". The lower bound is checked (`argument 'j' must be >= 1; found 0`), and `ols_hc2_post_fit` checks the upper bound (`treatment column index is out of bounds`), so an index past the last column should raise too.
- Observed (X with 3 columns): legacy `j=4` or `j=100` and canonical `j=3` or `j=100` all return `ssq_b_j = nan` silently in all four kernels. The coefficients are fine, so the `nan` looks like a numerical failure rather than a typo in `j`. Also, for a negative `j` under `api="canonical"` the message is `ValueError: j must be a nonnegative integer index below 2147483647`. The upper bound in that message is INT_MAX, not the number of coefficients.
- Repro:
  ```python
  import warnings, numpy as np, edi_kernels as ek
  warnings.simplefilter("ignore", DeprecationWarning)
  rng = np.random.default_rng(5)
  n = 300
  w = (rng.random(n) < 0.5).astype(float); x1 = rng.normal(size=n)
  X = np.column_stack([np.ones(n), w, x1])
  yc = 1 + 0.5 * w + 0.3 * x1 + rng.normal(size=n)
  ylow = rng.binomial(1, 0.15 + 0.1 * w).astype(float)
  ynb = rng.negative_binomial(3, 3 / (3 + np.exp(0.3 + 0.4 * w))).astype(float)
  for api, j in [("legacy", 4), ("canonical", 3)]:
      print(api, j,
            ek.fast_robust_regression(X, yc, method="M", j=j, api=api)["ssq_b_j"],
            ek.fast_log_binomial_regression_with_var(X, ylow, j=j, api=api)["ssq_b_j"],
            ek.fast_identity_binomial_regression_with_var(X, ylow, j=j, api=api)["ssq_b_j"],
            ek.fast_hurdle_negbin(X, ynb, X, j=j, api=api)["ssq_b_j"])
  try:
      ek.ols_hc2_post_fit(X, yc, np.linalg.lstsq(X, yc, rcond=None)[0], j_treat=3, api="canonical")
  except ValueError as e:
      print("hc2 for comparison:", e)
  try:
      ek.fast_robust_regression(X, yc, method="M", j=-1, api="canonical")
  except ValueError as e:
      print(e)
  ```
- Workaround used, if any: check `0 <= j < X.shape[1]` yourself, or read the variance from `covariance` where the kernel returns one.

### F5: `api="canonical"` does not give common result keys. The coefficient vector is `coefficients` in most kernels, `params` in `fast_weibull_regression_general`, `fast_zinb(_with_var)` and `fast_zero_augmented_poisson(_with_var)`, and `beta` in `gee_pairs_singletons`. `fast_hurdle_negbin` keeps its legacy `fisher_information` key next to `information`
- Kind: inconsistency
- Expected: README "Usage": "Public kernels accept `api="canonical"` for ... common result keys. Canonical results use `coefficients`, `covariance`, and `information` where available." Article "Differences to watch" > Return values says the same. A coefficient vector is available in every one of these fits, so a canonical user expects `fit["coefficients"]` everywhere.
- Observed (`sorted(fit.keys())` with `api="canonical"`):
  ```
  fast_ols / logistic / poisson / neg_bin / coxph / gaussian_lmm: 'coefficients', 'covariance', 'information' (or 'design_crossproduct')
  fast_weibull_regression_general: 'params', 'covariance', 'information', 'observed_information', 'hessian', ... (no 'coefficients')
  fast_zinb_with_var / fast_zero_augmented_poisson_with_var: 'params', 'covariance', 'information', ... (no 'coefficients')
  gee_pairs_singletons: 'beta', 'alpha', 'covariance', 'information', ... (no 'coefficients')
  fast_hurdle_negbin: 'coefficients', 'fisher_information', 'information', 'hurdle_fisher_information', ... (legacy name kept, no 'covariance')
  ```
  `fit["coefficients"]` raises `KeyError` for the Weibull, ZINB, ZAP and GEE kernels under the canonical API.
- Repro:
  ```python
  import numpy as np, edi_kernels as ek
  rng = np.random.default_rng(5)
  n = 300
  w = (rng.random(n) < 0.5).astype(float); x1 = rng.normal(size=n)
  X = np.column_stack([np.ones(n), w, x1])
  yc = 1 + 0.5 * w + 0.3 * x1 + rng.normal(size=n)
  mu = np.exp(0.3 + 0.4 * w + 0.2 * x1)
  yp = rng.poisson(mu).astype(float); ynb = rng.negative_binomial(3, 3 / (3 + mu)).astype(float)
  gid = (np.repeat(np.arange(n // 2), 2) + 1).astype(np.int32)
  t = rng.exponential(np.exp(-0.5 * w)); c = rng.exponential(3, n); d = t <= c; y = np.minimum(t, c)
  fits = {
      "ols": ek.fast_ols(X, yc, estimate_only=False, api="canonical"),
      "weibull": ek.fast_weibull_regression_general(X, np.where(d, y, np.nan), np.where(~d, y, np.nan), np.where(~d, np.inf, np.nan), api="canonical"),
      "zinb_with_var": ek.fast_zinb_with_var(X, X, ynb, api="canonical"),
      "zap_with_var": ek.fast_zero_augmented_poisson_with_var(X, yp, X, False, api="canonical"),
      "gee": ek.gee_pairs_singletons(X, yc, gid, "gaussian", api="canonical"),
      "hurdle_negbin": ek.fast_hurdle_negbin(X, ynb, X, api="canonical"),
  }
  for k, f in fits.items():
      print(k, "coefficients" in f, "covariance" in f, "fisher_information" in f, sorted(f.keys()))
  ```
- Workaround used, if any: `f.get("coefficients", f.get("params", f.get("beta")))`.

### F6: `help()` and the docstrings of every kernel say nothing about the new `api` argument. They still describe `fixed_idx`/`j`/`j_treat` as 1-based and the result keys as `b`/`XtWX`/`vcov`, so a user who works from `help()` cannot find out what `api="canonical"` changes
- Kind: insufficient docs
- Expected: README "Usage": "Full per-argument documentation for every function is available via `help(edi_kernels.<function>)` -- every kernel has a real docstring with a `Parameters` section". The `api` keyword is in `__init__.pyi` (`*, api: Literal['legacy', 'canonical'] = 'legacy'`). Every legacy call emits `DeprecationWarning: ... Pass api='canonical' for zero-based indices and canonical result keys.`
- Observed: no public kernel docstring mentions `api`, "canonical" (as an API) or "zero-based". The signature line at the top of each docstring is the `_core` one, without `api` (it ends `estimate_only: bool = True) -> dict`). The `fast_ols` docstring still says "fixed_idx : 1-based indices" and "Returns: 'b' and ... 'XtWX' ... 'vcov'". Under `api="canonical"` the keys are actually `coefficients`, `design_crossproduct` and `covariance`. The `ssq_b_2` key, named for the 1-based position, is still returned under the zero-based API, and no docstring says so. For `fast_probit_regression` the canonical `information` is the *expected* information (legacy `XtWX`), while `covariance` is the inverse of `observed_information`. So `inv(fit['information'])` gives a different SE from `fit['covariance']` (diag 0.022842 vs 0.022851 in a test fit), and nothing under the canonical names says so. Which keys get renamed (`information` vs `fisher_information`, `params` kept: see F5) and the defaults of `j=2` / `j_treat=2` under canonical are documented nowhere. Testing shows the defaults still pick the treatment column, i.e. they act as canonical 1.
- Repro:
  ```python
  import edi_kernels as ek, pydoc
  names = [f for f in dir(ek) if f.startswith(("fast_", "ols_", "gee_", "mn_", "newcombe", "wilcox", "get_surv"))]
  hits = [f for f in names if any(s in pydoc.render_doc(getattr(ek, f), renderer=pydoc.plaintext) for s in ("api=", "api :", "zero-based"))]
  print(len(names), "kernels; docstrings documenting api/zero-based:", hits)
  print(ek.fast_ols.__doc__.splitlines()[0][-110:])   # signature line shown by help(): no api
  ```
- Workaround used, if any: worked out the canonical behaviour by comparing `api="legacy"` and `api="canonical"` outputs kernel by kernel.

### F7: `fast_logistic_regression` on perfectly separated data returns a log-odds ratio of 44 with `converged=True`, `hit_iteration_cap=False` and no warning
- Kind: accepted bad input
- Expected: the article ("Differences to watch" > Return values) tells Python users to "Check `fit.keys()` and `fit["converged"]` before using a fit". So `converged` is the documented signal that a fit can be used. Under complete separation the MLE does not exist, and statsmodels (the reference the docstring names) warns `Perfect separation or prediction detected, parameter may not be identified`. The R side's `glm` warns "fitted probabilities numerically 0 or 1 occurred".
- Observed: `coefficients [-22.203  44.406  -0.   ] converged True hit_cap False se(w) 17151.7 warnings: []`. The docstring mentions no separation check or flag.
- Repro:
  ```python
  import warnings, numpy as np, edi_kernels as ek
  rng = np.random.default_rng(2026); n = 60
  w = (rng.random(n) < 0.5).astype(float); x1 = rng.normal(size=n)
  X = np.column_stack([np.ones(n), w, x1])
  y = w.copy()                          # outcome perfectly predicted by treatment
  with warnings.catch_warnings(record=True) as rec:
      warnings.simplefilter("always")
      f = ek.fast_logistic_regression(X, y, api="canonical")
  print("coefficients", np.round(f["coefficients"], 3), "converged", f["converged"], "hit_cap", f["hit_iteration_cap"],
        "se(w)", round(float(np.sqrt(f["covariance"][1, 1])), 1), "warnings:", [str(r.message) for r in rec])
  # statsmodels on the same data emits PerfectSeparationWarning ("Perfect separation or prediction detected ...")
  ```
- Workaround used, if any: check for separation yourself, e.g. look for fitted `mu` all at 0/1 or an SE above 1e3.

### F8: Under `api="canonical"`, the ordinal kernels return `coefficients` (betas only, length p) and a `covariance` over the full parameter vector (thresholds first, (K-1+p) x (K-1+p)), so `covariance[j, j]` is not the variance of `coefficients[j]`
- Kind: inconsistency
- Expected: README "Usage": canonical results use the common keys `coefficients` and `covariance`. Every other canonical kernel tested (fast_ols, logistic, Poisson, neg_bin, Cox, gaussian_lmm) gives a `covariance` indexed like `coefficients`, so `sqrt(covariance[j, j])` is the SE of `coefficients[j]`.
- Observed (K = 3, X = [w, x1]): `fast_ordinal_regression` coefficients `[2.0939 0.7386]`, covariance shape `(4, 4)`, `sqrt(covariance[0,0]) = 0.1972`. That is the SE of the first threshold. The treatment SE is `sqrt(ssq_b_j) = 0.3261`, which matches statsmodels OrderedModel (w = 2.09388, se 0.32611). The same holds for the probit, cloglog and cauchit ordinal kernels. A canonical user who reads `sqrt(covariance[0,0])` for the treatment gets an SE that is 40% too small (0.197 instead of 0.326), and no error.
- Repro:
  ```python
  import numpy as np, edi_kernels as ek
  rng = np.random.default_rng(8); n = 200
  X = np.column_stack([rng.binomial(1, .5, n).astype(float), rng.normal(size=n)])   # treatment w in column 0
  eta = X @ [0.8, 0.5]
  y = (1 + (eta + rng.logistic(size=n) > 0) + (eta + rng.logistic(size=n) > 1.5)).astype(float)   # K = 3, 1-indexed
  for name in ["fast_ordinal_regression", "fast_ordinal_probit_regression", "fast_ordinal_cloglog_regression", "fast_ordinal_cauchit_regression"]:
      f = getattr(ek, name)(X, y, api="canonical")
      b, V = f["coefficients"], f["covariance"]
      print(name, "| coefficients", np.round(b, 4), "| covariance shape", V.shape,
            "| sqrt(covariance[0,0]) =", round(float(np.sqrt(V[0, 0])), 4), "| params", np.round(f["params"], 4),
            "| sqrt(ssq_b_j) =", round(float(np.sqrt(f["ssq_b_j"])), 4) if "ssq_b_j" in f else None)
  # reference: statsmodels OrderedModel gives w = 2.09388, se 0.32611
  ```
- Workaround used, if any: index `covariance` with `K - 1 + j`, or use `params` (thresholds first) together with `covariance`.

### F9: `fast_ordinal_cloglog_regression` uses the opposite sign convention from its logit, probit and cauchit siblings, and its docstring does not state the model, so the direction of the treatment effect cannot be read from the docs
- Kind: inconsistency
- Expected: `fast_ordinal_regression`'s docstring states `logit(P(Y <= k)) = alpha_k - x^T beta`, so beta > 0 means higher categories. The cloglog docstring says only "Fast proportional-odds (cloglog link) ordinal regression via Newton-Raphson/L-BFGS". A user would assume the same `alpha_k - x^T beta` form across the link family (the README lists them side by side as interchangeable links).
- Observed: on the same data, where higher eta gives higher categories (repro of F8), the treatment coefficient is +2.0939 (logit), +1.1829 (probit) and +2.6262 (cauchit), but **-1.2339** (cloglog). The cloglog kernel therefore fits `F(alpha_k + x^T beta)` or a reversed-category form. Nothing in its docstring, the README or the article says which, so the sign of a reported treatment effect flips with the link.
- Repro:
  ```python
  import numpy as np, edi_kernels as ek
  rng = np.random.default_rng(8); n = 200
  X = np.column_stack([rng.binomial(1, .5, n).astype(float), rng.normal(size=n)])
  eta = X @ [0.8, 0.5]                    # positive effect: treated subjects land in HIGHER categories
  y = (1 + (eta + rng.logistic(size=n) > 0) + (eta + rng.logistic(size=n) > 1.5)).astype(float)
  print("mean y: treated %.2f control %.2f" % (y[X[:, 0] == 1].mean(), y[X[:, 0] == 0].mean()))
  for name in ["fast_ordinal_regression", "fast_ordinal_probit_regression", "fast_ordinal_cauchit_regression", "fast_ordinal_cloglog_regression"]:
      print(name, np.round(getattr(ek, name)(X, y, api="canonical")["coefficients"], 4))
  print(ek.fast_ordinal_cloglog_regression.__doc__.split("Parameters")[0][-200:])
  ```
- Workaround used, if any: flip the sign of the cloglog coefficients to compare them with the other links.
