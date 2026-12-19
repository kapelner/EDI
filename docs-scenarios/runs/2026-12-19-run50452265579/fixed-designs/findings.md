# Findings (fixed-designs, run 2026-12-19)

### F1: ?InferenceContinOLS says its standard errors are the homoskedastic closed-form OLS variance, but the default SE (and CI and p-value) is HC2 with a Bell-McCaffrey t reference
- Kind: false docs
- Expected (and where the docs say so: help topic or vignette + section): ?InferenceContinOLS, Description: "Standard errors are the closed-form OLS variance under homoskedastic errors (unlike `InferenceContinLin`'s HC2 heteroskedasticity-robust SE)". (?edi_wald, argument `se`, says the opposite: `"auto"` gives `"HC2"` with the Bell-McCaffrey t reference on `InferenceContinOLS`.)
- Observed (exact output, including the exact message text): `compute_se()` returns 0.6137 with `procedure: edi_wald(se = "HC2", ...)`; `compute_ci()` reports `reference: t(34.13)`. `sqrt(vcov(lm)["w","w"])` = 0.6379 (homoskedastic), `sandwich::vcovHC(type = "HC2")` = 0.613666, and `clubSandwich::coef_test(vcov = "CR2", cluster = 1:n)` gives SE 0.614, df 34.1, p 0.00454, the same as EDI. So EDI does what ?edi_wald says, and ?InferenceContinOLS is out of date. The homoskedastic SE needs `edi_wald(se = "classical")` (0.6379). (Those numbers are from the analysis data, seed 20261219. The repro below uses seed 1 and prints EDI SE 0.4857 = HC2 0.4857256, vs classical 0.4889803.)
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  library(EDI); library(sandwich)
  set.seed(1); n = 40
  X = data.frame(weight = round(rnorm(n, 25, 3), 1), age = sample(6:12, n, TRUE))
  y0 = 20 + 0.8 * X$weight + 0.5 * X$age + rnorm(n, 0, 2)
  d = DesignFixediBCRD$new(response_type = "continuous", n = n, seed = 7)
  d$add_all_subjects_to_experiment(X); d$assign_w_to_all_subjects()
  w = d$get_w(); y = y0 + 2 * w; d$add_all_subject_responses(y)
  inf = InferenceContinOLS$new(d)
  print(inf$compute_se())                       # procedure: edi_wald(se = "HC2", ...)
  f = lm(y ~ w + weight + age, data = cbind(X, w = w, y = y))
  c(classical = sqrt(vcov(f)["w", "w"]), HC2 = sqrt(vcovHC(f, "HC2")["w", "w"]))
  ```
- Workaround used, if any: pass `procedure = edi_wald(se = "classical")` to get the homoskedastic SE; otherwise rely on ?edi_wald.

### F2: ?InferenceContinOLS says the score randomization statistic is opt-in, but `edi_randomization()` with the default `statistic = "auto"` already uses the score statistic
- Kind: false docs
- Expected (and where the docs say so: help topic or vignette + section): ?InferenceContinOLS, section "Score randomization test": "Opt-in (the default statistic is unchanged)." (?edi_wald, argument `statistic`, says the opposite: "`"auto"` is the score statistic wherever the class offers it for this verb and call".)
- Observed (exact output, including the exact message text): `compute_ci(procedure = edi_randomization(r = 499, seed = 1))` on `InferenceContinOLS` returns a result whose procedure reads `edi_randomization(r = 499, type = "standard", enumeration = "monte_carlo", ..., statistic = "score", ...)`. So the default is the score statistic, as ?edi_wald says, and the OLS page is out of date. Users who read the OLS page and want the 1.0.x refit statistic have to pass `statistic = "estimate"` themselves.
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  library(EDI)
  set.seed(1); n = 40
  X = data.frame(weight = round(rnorm(n, 25, 3), 1), age = sample(6:12, n, TRUE))
  y0 = 20 + 0.8 * X$weight + 0.5 * X$age + rnorm(n, 0, 2)
  d = DesignFixediBCRD$new(response_type = "continuous", n = n, seed = 7)
  d$add_all_subjects_to_experiment(X); d$assign_w_to_all_subjects()
  d$add_all_subject_responses(y0 + 2 * d$get_w())
  inf = InferenceContinOLS$new(d)
  ci = inf$compute_ci(procedure = edi_randomization(r = 499, seed = 1))
  procedure_used(ci)      # ... statistic = "score" ...
  ```
- Workaround used, if any: none needed; pass `statistic = "estimate"` for the refit statistic.

### F3: A bootstrap randomization test on `DesignFixedOptimal` with n > 20 prints the design's "exceeds linearization_max_n" solver message once per replicate (199 copies for `B = 199`)
- Kind: useless message
- Expected (and where the docs say so: help topic or vignette + section): ?Inference, "Warnings under the unified verbs": "A resampling call ... runs on an isolated copy of the object, so it raises such a warning once per call, never once per draw". The solver-path message is informative once, when the observed allocation is solved. Repeating it for every replayed draw adds nothing.
- Observed (exact output, including the exact message text): this line is printed B times per `compute_pval()` / `compute_ci()` call with `edi_rand_bootstrap(B = 199)` (398 copies over two calls): `n = 40 exceeds linearization_max_n = 20: solving with the annealing solver (certificate "annealing_converged", not a certified global optimum). A commercial roi_solver ("gurobi"/"cplex") or a larger linearization_max_n extends the exact range.` (It is a message, not a warning, so the once-per-call rule may not formally cover it. The effect on the user is the same: hundreds of identical lines that hide any real warning.)
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  library(EDI)
  set.seed(1); n = 40
  X = data.frame(weight = round(rnorm(n, 25, 3), 1), age = sample(6:12, n, TRUE))
  y0 = 20 + 0.8 * X$weight + 0.5 * X$age + rnorm(n, 0, 2)
  d = DesignFixedOptimal$new(response_type = "continuous", n = n, seed = 7, objective = "mahal_dist")
  d$add_all_subjects_to_experiment(X); d$assign_w_to_all_subjects()   # 1 message: fine
  d$add_all_subject_responses(y0 + 2 * d$get_w())
  inf = InferenceContinOLS$new(d)
  k = 0L
  p = withCallingHandlers(inf$compute_pval(procedure = edi_rand_bootstrap(type = "studentized", B = 49, seed = 11)),
        message = function(m) { k <<- k + 1L; invokeRestart("muffleMessage") })
  k   # 49
  ```
- Workaround used, if any: `solver = "annealing"` (same p = 0.04, 0 messages) or `suppressMessages()` around the inference call.

### F4: With `model_formula`, `get_covariates()` and `get_analysis_data()` still return the design's covariates, not the ones the fit uses
- Kind: inconsistency
- Expected (and where the docs say so: help topic or vignette + section): ?Inference, `get_covariates()`: "Return the processed covariate matrix used by inference extension classes"; `get_analysis_data()`: "the preferred data interface for user-defined R6 inference classes ... covariate columns are appended". ?Inference `new()`, `model_formula`: "If a formula is provided, a new design matrix is constructed from the design's imputed covariates." So once `model_formula` is given, the accessors should return that new matrix, or the docs should say they ignore `model_formula`.
- Observed (exact output, including the exact message text): the design was built with `design_formula = ~ weight` (balance on weight only), and inference with `model_formula = ~ weight + age`. `get_model_formula()` prints `~weight + age`, and `compute_estimate()` = 2.387138, the same as `lm(y ~ w + weight + age)` (2.387138), so the fit uses age. But `colnames(get_covariates())` is `"weight"` and `names(get_analysis_data())` is `"y" "w" "dead" "weight"`: age is missing. A user-defined class built on these accessors (the documented extension route) would silently drop the `model_formula` covariates and disagree with the built-in class on the same object.
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  library(EDI)
  set.seed(1); n = 40
  X = data.frame(weight = round(rnorm(n, 25, 3), 1), age = sample(6:12, n, TRUE))
  y0 = 20 + 0.8 * X$weight + 0.5 * X$age + rnorm(n, 0, 2)
  d = DesignFixedGreedy$new(response_type = "continuous", n = n, seed = 1, design_formula = ~ weight)
  d$add_all_subjects_to_experiment(X); d$assign_w_to_all_subjects()
  w = d$get_w(); y = y0 + 2 * w; d$add_all_subject_responses(y)
  inf = InferenceContinOLS$new(d, model_formula = ~ weight + age)
  print(inf$compute_estimate())                               # 2.387138, uses weight + age
  print(coef(lm(y ~ w + weight + age, data = X))["w"])        # 2.387138
  print(colnames(inf$get_covariates()))                       # "weight" only
  print(names(inf$get_analysis_data()))                       # "y" "w" "dead" "weight"
  ```
- Workaround used, if any: none needed for the built-in classes; an extension class would have to rebuild the matrix from `get_design_object()$get_X_imp()` and `get_model_formula()`.
