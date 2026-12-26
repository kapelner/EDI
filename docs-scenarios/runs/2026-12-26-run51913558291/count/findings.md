### F1: With `edi_asymp(test = "lik_ratio", variance = "robust")` (the default variance), ZIP, hurdle Poisson and hurdle NB always return the Wald interval instead of the LR interval, although the robust LR p-value is finite at every delta and clearly crosses alpha. The returned interval contradicts the matching p-value and is still labelled `lik_ratio`
- Kind: documented option fails
- Expected (and where the docs say so: help topic or vignette + section): ?InferenceCountZeroInflatedPoisson, Description, "Omitted covariates": "The score, gradient and likelihood-ratio tests and their intervals are therefore recalibrated by default by the sandwich variance at the null-restricted fit". ?edi_wald, `variance` argument: robust LR is supported on `InferenceCountHurdlePoisson`, `InferenceCountZeroInflatedPoisson` and `InferenceCountHurdleNegBin` (robust gradient on the first two). So `compute_ci(procedure = edi_asymp(test = "lik_ratio"))` should invert the robust LR test: the set of delta with `compute_pval(delta, same procedure) >= 0.05`.
- Observed: on a regular n = 200 data set (136 zeros) every class warns `edi_lik_ci_wald_fallback`: "the lik_ratio confidence interval could not be obtained by test inversion (the root search returned no finite bounds), so the returned interval is the Wald interval, NOT a lik_ratio interval." The robust LR p-value is finite on the whole grid and crosses 0.05 twice (ZIP: p = 0.0417 at delta = -2.0, 0.133 at -1.8, 0.108 at -0.2, 0.0320 at 0). So the inverted interval is about [-1.95, -0.05], which excludes 0. EDI returns the HC0 Wald interval [-1.666, 0.0781] (p at its ends: 0.168 and 0.0197), which includes 0, while `compute_pval()` with the same procedure gives p = 0.032. The result's `procedure` still prints `edi_asymp(test = "lik_ratio", ..., variance = "robust")`. Same for HurdlePoisson (lik_ratio robust: CI [-1.3896, 0.0151], p at ends 0.231 / 0.0376; gradient robust: the same Wald CI, p at ends 0.255 / 0.0299) and HurdleNegBin (lik_ratio robust: [-1.5880, 0.1507], p at ends 0.190 / 0.0143). With `variance = "model"` and for the robust score test, the CI ends have p = 0.050 exactly, as they should.
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  library(EDI)
  set.seed(2026); n = 200
  age = round(runif(n, 4, 15), 1); severity = rbinom(n, 1, 0.35); fu = round(runif(n, 0.25, 1), 3)
  w = rbinom(n, 1, 0.4)
  mu = fu * exp(0.6 - 0.5 * w - 0.04 * age + 0.7 * severity)
  y = rnbinom(n, size = 1.2, mu = mu); y[runif(n) < 0.3] = 0
  des = DesignFixedBernoulli$new(response_type = "count", prob_T = 0.4, n = n)
  des$add_all_subjects_to_experiment(data.frame(age, severity, log_fu = log(fu)))
  des$assign_w_to_all_subjects(); des$overwrite_all_subject_assignments(w)
  des$add_all_subject_responses(y)
  inf = InferenceCountZeroInflatedPoisson$new(des)
  pr = edi_asymp(test = "lik_ratio", variance = "robust")
  ci = inf$compute_ci(procedure = pr)   # warns edi_lik_ci_wald_fallback
  ci                                    # [-1.666, 0.0781], labelled lik_ratio
  inf$compute_pval(procedure = pr)      # 0.032: rejects 0, but the CI contains 0
  sapply(c(-2, -1.8, -0.2, 0), function(d) as.numeric(inf$compute_pval(delta = d, procedure = pr)))
  # 0.0417 0.1330 0.1079 0.0320: the test can be inverted
  ```
- Workaround used, if any: none inside EDI. `variance = "model"` or the robust score test give properly inverted intervals.

### F2: On `InferenceCountZeroInflatedNegBin` and `InferenceCountHurdleNegBin`, `edi_wald(se = "HC0"/"HC1")`, even with an explicit `nuisance = "held_fixed"`, returns the full M-estimator sandwich that treats theta as estimated, and HC1 counts log theta in k. `nuisance = "estimated"` is refused with a message saying the class has no separately estimated nuisance parameter
- Kind: false docs
- Expected (and where the docs say so: help topic or vignette + section): ?edi_wald, argument `nuisance`: `"held_fixed"` (default, accepted on every class): "the nuisance parameter is held at its estimate for every se, as sandwich::vcovHC(MASS::glm.nb) does; the HC1 factor is n / (n - p) with p the number of free coefficients". `"estimated"` (the full sandwich over coefficients and log theta, with HC1 factor n/(n - (p + 1))) is "Offered only on InferenceCountNegBin". `InferenceCountNegBin` behaves like that: its HC0 equals `sandwich::vcovHC(glm.nb, "HC0")`, and `nuisance = "estimated"` matches a hand-coded full sandwich (0.28147 vs 0.28147).
- Observed: a hand-coded per-unit-score sandwich of the ZINB / hurdle-NB log-likelihood at the pscl MLE (numerical scores and Hessian in (beta_count, gamma_zero, log theta)) gives:

  | data | EDI HC0 | theta held fixed | theta estimated | EDI HC1 | HC1 fixed n/(n-k) | HC1 est. n/(n-k-1) |
  |---|---|---|---|---|---|---|
  | ZINB, seed 2026, n = 300 | 0.73423 | 0.39771 | 0.73416 | 0.74808 | 0.40451 | 0.74800 |
  | ZINB, seed 11, n = 300 | 0.33448 | 0.32118 | 0.33448 | 0.34078 | 0.32667 | 0.34078 |
  | hurdle NB, seed 2026, n = 200 | 0.38859 | 0.38641 | 0.38859 | 0.39974 | 0.39645 | 0.39974 |
  | hurdle NB, seed 11, n = 300 | 0.26343 | 0.26216 | 0.26343 | 0.26840 | 0.26664 | 0.26840 |

  So EDI's value is the theta-*estimated* sandwich, while `procedure_used()` reports the default (held-fixed) spec, and `get_supported_values("wald", "nuisance", se = "HC0")` returns only `"held_fixed"`. An explicit `edi_wald(se = "HC0", nuisance = "held_fixed")` returns the same 0.7342. `edi_wald(se = "HC0", nuisance = "estimated")` errors: "InferenceCountZeroInflatedNegBin has no separately estimated nuisance parameter whose estimation a sandwich could account for (the class registry offers nuisance = "held_fixed" only; InferenceCountNegBin offers "estimated" for its log theta)". The class does estimate theta. In the first row the two conventions differ by a factor of 1.85 in the SE. The same `se = "HC0"` therefore means "theta fixed" on NegBin and "theta estimated" on ZINB / hurdle NB.
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  library(EDI); library(pscl)
  set.seed(2026); n = 300
  age = round(runif(n, 4, 15), 1); severity = rbinom(n, 1, 0.35); fu = round(runif(n, 0.25, 1), 3)
  w = rbinom(n, 1, 0.4)
  mu = fu * exp(0.6 - 0.5 * w - 0.04 * age + 0.7 * severity)
  y = rnbinom(n, size = 1.2, mu = mu); y[runif(n) < 0.3] = 0
  d = data.frame(age, severity, log_fu = log(fu), w, y)
  des = DesignFixedBernoulli$new(response_type = "count", prob_T = 0.4, n = n)
  des$add_all_subjects_to_experiment(d[, 1:3]); des$assign_w_to_all_subjects()
  des$overwrite_all_subject_assignments(w); des$add_all_subject_responses(y)
  inf = InferenceCountZeroInflatedNegBin$new(des)
  inf$compute_se(procedure = edi_wald(se = "HC0", nuisance = "held_fixed"))   # 0.7342
  try(inf$compute_se(procedure = edi_wald(se = "HC0", nuisance = "estimated"))) # refused
  # hand-coded sandwich at the pscl MLE
  fm = y ~ w + age + severity + log_fu
  z = zeroinfl(fm, data = d, dist = "negbin", control = zeroinfl.control(reltol = 1e-12))
  X = model.matrix(fm, d); p = ncol(X)
  ll = function(par) { b = par[1:p]; g = par[p + 1:p]; th = exp(par[2*p + 1])
    m = exp(drop(X %*% b)); pz = plogis(drop(X %*% g))
    ifelse(y == 0, log(pz + (1 - pz) * dnbinom(0, size = th, mu = m)),
           log(1 - pz) + dnbinom(y, size = th, mu = m, log = TRUE)) }
  jac = function(f, x, h = 1e-5) sapply(seq_along(x), function(j) { e = replace(0 * x, j, h); (f(x + e) - f(x - e)) / (2 * h) })
  par = c(coef(z, "count"), coef(z, "zero"), log(z$theta))
  S = jac(ll, par); H = jac(function(q) colSums(jac(ll, q)), par, 1e-4); H = (H + t(H)) / 2
  k = 2 * p; A = -H
  fixed = solve(A[1:k, 1:k]) %*% crossprod(S[, 1:k]) %*% solve(A[1:k, 1:k])
  est   = solve(A) %*% crossprod(S) %*% solve(A)
  c(theta_fixed = sqrt(fixed[2, 2]), theta_estimated = sqrt(est[2, 2]))   # 0.3977  0.7342
  ```
- Workaround used, if any: none in EDI. For the theta-fixed convention, compute the sandwich by hand as above.

### F3: `get_coefficients()` and `get_vcov()` return `NULL` for `InferenceCountZeroInflatedPoisson` and `InferenceCountHurdlePoisson`, although `get_summary()` prints a full 10-row coefficient table; on `InferenceCountHurdleNegBin`, `get_coefficients()` returns only the 5 count-part values, with different names from the table
- Kind: inconsistency
- Expected (and where the docs say so: help topic or vignette + section): ?Inference, `get_coefficients()`: "The named coefficient vector of the most recent full fit ...: exactly the Estimate column of the get_summary() coefficient table. The same vector for every class that shows a full table". `get_vcov()`: "The covariance matrix of get_coefficients() behind a Wald standard error ... sqrt(diag(get_vcov())) is the Std. Error column of the no-argument get_summary() table".
- Observed: ZIP and hurdle Poisson print a table with rows `conditional:(Intercept)`, `conditional:w`, ..., `zero:log_fu` / `hurdle:log_fu` (column `Value`), but `get_coefficients()` is `NULL` and `get_vcov()` is `NULL`. For hurdle NB the table has the same 10 rows, but `get_coefficients()` gives `(Intercept) treatment age severity log_fu` = `0.1289 -0.7187 0.0076 0.6752 0.6824` (count part only, named `treatment` rather than `conditional:w`), and `get_vcov()` is `NULL`. The table's first column is also headed `Value` on the two-part classes but `Estimate` on Poisson / NegBin.
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  library(EDI)
  set.seed(2026); n = 200
  age = round(runif(n, 4, 15), 1); severity = rbinom(n, 1, 0.35); fu = round(runif(n, 0.25, 1), 3)
  w = rbinom(n, 1, 0.4)
  mu = fu * exp(0.6 - 0.5 * w - 0.04 * age + 0.7 * severity)
  y = rnbinom(n, size = 1.2, mu = mu); y[runif(n) < 0.3] = 0
  des = DesignFixedBernoulli$new(response_type = "count", prob_T = 0.4, n = n)
  des$add_all_subjects_to_experiment(data.frame(age, severity, log_fu = log(fu)))
  des$assign_w_to_all_subjects(); des$overwrite_all_subject_assignments(w)
  des$add_all_subject_responses(y)
  zip = InferenceCountZeroInflatedPoisson$new(des)
  invisible(zip$get_summary())   # full 10-row table
  zip$get_coefficients()         # NULL
  zip$get_vcov()                 # NULL
  hp = InferenceCountHurdlePoisson$new(des); invisible(hp$get_summary()); hp$get_coefficients()  # NULL
  hnb = InferenceCountHurdleNegBin$new(des); invisible(hnb$get_summary())
  hnb$get_coefficients()         # 5 count-part values only
  ```
- Workaround used, if any: read the coefficients from the matrix that `get_summary()` returns, or refit with pscl.

### F4: On a separated ZINB fit, `edi_wald(se = "classical")` returns `NA` with no `nonestimable_reason`, while `se = "class_default"`, which is the same model-based SE for this class, returns a finite 0.2876
- Kind: inconsistency
- Expected (and where the docs say so: help topic or vignette + section): ?InferenceCountZeroInflatedNegBin, "Wald standard errors": the class's own SE is "the model-based SE (inverse information ...)", and "On a zero-part separation ridge or a singular information there is no sandwich: an explicit HC / CR type is NA with the reason and "auto" keeps the model-based SE". `"classical"` is not an HC/CR type. ?edi_wald defines it as "the model-based SE", so it should equal `class_default` (as it does on unseparated ZINB fits: 0.47889 = 0.47889 at seed 2026, n = 300). ?Inference `compute_se()`, Returns: an NA SE carries `attr(, "nonestimable_reason")` saying why.
- Observed: with the warning "the zero-inflation part is separated: 200 of 200 fitted zero probabilities are numerically 0 or 1", `class_default` = 0.2876334, `classical` = `NA` (`edi_wald_unavailable_warning`, "reason: the zero part is on a separation ridge"), and `attr(x, "nonestimable_reason")` is `NULL`. The Wald CI and p-value with `se = "classical"` are also NA, while the default CI uses the same model-based SE and is finite.
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  library(EDI)
  set.seed(2026); n = 200
  age = round(runif(n, 4, 15), 1); severity = rbinom(n, 1, 0.35); fu = round(runif(n, 0.25, 1), 3)
  w = rbinom(n, 1, 0.4)
  mu = fu * exp(0.6 - 0.5 * w - 0.04 * age + 0.7 * severity)
  y = rnbinom(n, size = 1.2, mu = mu); y[runif(n) < 0.3] = 0
  des = DesignFixedBernoulli$new(response_type = "count", prob_T = 0.4, n = n)
  des$add_all_subjects_to_experiment(data.frame(age, severity, log_fu = log(fu)))
  des$assign_w_to_all_subjects(); des$overwrite_all_subject_assignments(w)
  des$add_all_subject_responses(y)
  zinb = InferenceCountZeroInflatedNegBin$new(des)
  a = suppressWarnings(zinb$compute_se(procedure = edi_wald(se = "class_default")))  # 0.2876
  b = suppressWarnings(zinb$compute_se(procedure = edi_wald(se = "classical")))      # NA
  c(as.numeric(a), as.numeric(b)); attr(b, "nonestimable_reason")                     # NULL
  ```
- Workaround used, if any: use `se = "class_default"` (or the default) for the model-based SE.

### F5: ?InferenceCountHurdlePoisson and ?InferenceCountHurdleNegBin define the count model as log E[Y | Y > 0, w, x] = beta_0 + beta_T w + x'gamma, but beta_T is the log ratio of the *untruncated* rate lambda, not of E[Y | Y > 0]
- Kind: false docs
- Expected (and where the docs say so: help topic or vignette + section): ?InferenceCountHurdlePoisson, Description: "a zero-truncated Poisson count submodel for Y_i | Y_i > 0: log E[Y_i | Y_i > 0, w_i, x_i] = beta_0 + beta_T w_i + x_i^T gamma". ?InferenceCountHurdleNegBin says the same, plus Var(Y | Y > 0) = mu + mu^2/theta. Read literally, exp(beta_T) is the ratio of mean visit counts among children with at least one visit.
- Observed: the fitted beta_T is the coefficient of log lambda, the rate of the untruncated Poisson, as in `pscl::hurdle` (the same help page's "Marginal" paragraph even says E[Y | Y > 0] = lambda / (1 - e^{-lambda})). With a treatment-only model, EDI's beta_T = -0.5450, the log ratio of the arms' mean positive counts (the truncated-model fitted E[Y | Y > 0]) is -0.2372, and the log ratio of the implied lambdas is -0.5450. A reader who reports exp(beta_T) = 0.58 as "the ratio of mean visits among children with any visit" overstates the effect: the real ratio is 0.79. The NB page's variance formula for Y | Y > 0 is also the untruncated NB variance.
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  library(EDI)
  set.seed(7); n = 300
  w = rbinom(n, 1, 0.5)
  y = rpois(n, exp(0.2 - 0.6 * w)); y[runif(n) < 0.3] = 0
  des = DesignFixedBernoulli$new(response_type = "count", n = n)
  des$add_all_subjects_to_experiment(data.frame(x = rnorm(n)))
  des$assign_w_to_all_subjects(); des$overwrite_all_subject_assignments(w)
  des$add_all_subject_responses(y)
  inf = InferenceCountHurdlePoisson$new(des, model_formula = ~ 1, model_formula_hurdle = ~ 1)
  b = as.numeric(inf$compute_estimate())
  m1 = mean(y[w == 1 & y > 0]); m0 = mean(y[w == 0 & y > 0])
  c(edi_beta_T = b, log_ratio_E_Y_given_pos = log(m1 / m0))   # -0.545 vs -0.237
  lam = function(m) uniroot(function(l) l / (1 - exp(-l)) - m, c(1e-8, 50))$root
  log(lam(m1) / lam(m0))                                        # -0.545: beta_T is log lambda ratio
  ```
- Workaround used, if any: interpret exp(beta_T) as the ratio of the untruncated Poisson / NB rates, or use `estimand = "marginal_ratio"` (HurdlePoisson only) for a mean-scale effect.

### F6: `InferenceCountHurdleNegBin` reports a diverged count-part fit (log rate ratio 19.95) with a default Wald CI of [17.9, 22.0] and p = 1e-82, with no warning, on a null trial where `InferenceCountHurdlePoisson` correctly warns and returns NA
- Kind: inconsistency
- Expected (and where the docs say so: help topic or vignette + section): ?Inference `compute_se()` / `compute_ci()`: a missing or unusable Wald SE gives NA with a reason, not a number. HurdlePoisson does this on the same data: estimate 17.44, `edi_wald_unavailable_warning`, SE/CI/p all NA. The NB sibling should flag the same non-existent MLE (separation of the count part: only one treated child has a positive count), or at least not give a near-zero p-value. `pscl::hurdle(dist = "negbin")` on these data gives count coefficients of 174, 132, 323 and "NaNs produced".
- Observed: n = 30, true log rate ratio 0, `model_formula = ~ log_fu`. Default (HC1) results: estimate 19.95, SE 1.035, CI [17.92, 21.98], p = 1.0e-82. `is_nonestimable()` is `FALSE`. There are no warnings or messages. The class's own SE (`se = "classical"`) is 18222, which shows the fit diverged, but the default HC0/HC1 sandwich (0.926 / 1.035) hides it. The `get_summary()` table shows the intercept and log_fu SEs of 2.4e4 and 4.4e4 beside the treatment row's 1.04.
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  library(EDI)
  set.seed(5); n = 30
  age = round(runif(n, 4, 15), 1); severity = rbinom(n, 1, 0.35); fu = round(runif(n, 0.25, 1), 3)
  w = rbinom(n, 1, 0.4)
  mu = fu * exp(0.6 - 0.04 * age + 0.7 * severity)          # null: no treatment effect
  y = rnbinom(n, size = 1.2, mu = mu); y[runif(n) < 0.3] = 0
  des = DesignFixedBernoulli$new(response_type = "count", prob_T = 0.4, n = n)
  des$add_all_subjects_to_experiment(data.frame(age, severity, log_fu = log(fu)))
  des$assign_w_to_all_subjects(); des$overwrite_all_subject_assignments(w)
  des$add_all_subject_responses(y)
  h = InferenceCountHurdleNegBin$new(des, model_formula = ~ log_fu)
  h$compute_estimate(); h$compute_ci(); h$compute_pval()     # 19.95, [17.9, 22.0], 1e-82, no warning
  h$compute_se(procedure = edi_wald(se = "classical"))       # 18222
  hp = InferenceCountHurdlePoisson$new(des, model_formula = ~ log_fu)
  hp$compute_ci()                                            # NA NA with edi_wald_unavailable_warning
  ```
- Workaround used, if any: compare with `se = "classical"`; use randomization inference at small n.

