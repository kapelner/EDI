# Findings: continuous (run 2026-12-19, EDI 1.0.6 with the unified `compute_*(procedure = edi_*())` verbs)

### F1: The OLS and robust-regression help pages say the class's own SE drives the Wald interval, but the default `edi_wald()` resolves to a different sandwich SE (HC2 for OLS, HC1 + normal for robust)
- Kind: false docs
- Expected (and where the docs say so: help topic or vignette + section): `?InferenceContinOLS` Description: "Standard errors are the closed-form OLS variance under homoskedastic errors (unlike `InferenceContinLin`'s HC2 heteroskedasticity-robust SE)". Its "Wald standard errors" section also says the class "Reports the homoskedastic sigma^2 (X'X)^-1 SE today". `?InferenceContinRobustRegr` Description: "Coefficient standard errors come from the C++ backend's own M-estimator asymptotic variance (`ssq_b_j`); confidence intervals and p-values use that standard error with residual degrees of freedom n - p".
- Observed (exact output, including the exact message text): with the default procedure, `InferenceContinOLS$compute_se()` returns the HC2 SE (0.8326430 = `sandwich::vcovHC(fit, "HC2")`), not the classical SE (0.8825786). `procedure_used()` prints `edi_wald(se = "HC2", df = "not_applicable", ...)`. `compute_ci()` uses `edi_wald(se = "HC2", df = "bell_mccaffrey")`. So the default OLS SE is the same HC2 as Lin, the opposite of the "unlike InferenceContinLin" sentence. For robust regression the default `compute_ci()` uses `edi_wald(se = "HC1", df = "normal")` and gives `[-1.369, 0.59]`. The interval the description promises (own M-estimator SE, t(n-p)) is only available with `se = "class_default"`: `[-1.321, 0.5419]`, reference t(56). The "se = auto" bullet of each page's own "Wald standard errors" section does describe the real default, so each page contradicts itself.
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  library(EDI); library(sandwich)
  set.seed(1); n = 60
  X = data.frame(x1 = rnorm(n), x2 = rnorm(n))
  des = DesignFixedBernoulli$new(n = n, response_type = "continuous")
  des$add_all_subjects_to_experiment(X); des$assign_w_to_all_subjects()
  w = des$get_w(); y = 1 + w + X$x1 + rnorm(n) * (1 + 2 * w); y[1:2] = y[1:2] + 15
  des$add_all_subject_responses(y)
  fit = lm(y ~ w + x1 + x2, data.frame(y, w, X))
  ols = InferenceContinOLS$new(des)
  se = ols$compute_se()
  c(EDI_default = se, classical = sqrt(vcov(fit)["w", "w"]), HC2 = sqrt(vcovHC(fit, "HC2")["w", "w"]))
  procedure_used(se)
  rob = InferenceContinRobustRegr$new(des)
  ci = rob$compute_ci(); procedure_used(ci)
  ci; rob$compute_ci(procedure = edi_wald(se = "class_default"))
  ```
- Workaround used, if any: pass `edi_wald(se = "classical")` (OLS) or `edi_wald(se = "class_default")` (robust) to get the SE the description promises.

### F2: The OLS (and Lin) "score", "gradient" and "lik_ratio" tests are all the classical Wald t² referred to χ²(1); none is the Gaussian score or likelihood-ratio statistic with sigma² re-estimated under the null
- Kind: reference mismatch
- Expected (and where the docs say so: help topic or vignette + section): `?InferenceContinOLS`: "`likelihood_tier = "full"`: Wald, score, gradient, and likelihood-ratio tests are all available". `?edi_wald` (`information`): "The score test uses the information at the null fit (the treatment coefficient fixed at `delta`, the other parameters re-estimated)". For the Gaussian linear model with sigma² unknown, the LR statistic is n·log(RSS0/RSS1) and the score statistic is n·(RSS0 − RSS1)/RSS0. These are three different numbers.
- Observed (exact output, including the exact message text): all three p-values are identical (`0.02346574 0.02346574 0.02346574`). `test_statistic()` for "lik_ratio" gives `5.133693`, which is exactly the squared classical t statistic of `summary(lm())` (`classical_t2 = 5.13369338`). Reference values: LR stat 5.197 (p = 0.02262), score p = 0.02727. The score, gradient and LR CIs are the same z-based classical Wald interval (est ± 1.95996 × classical SE). On the 70-subject trial: p = 0.513097 for all three tests, against manual LR p = 0.4980 and score p = 0.4987. `InferenceContinLin` shows the same pattern (0.547345 for all three = classical t² on the Lin fit), and so does `InferenceContinKKOLSOneLik` on a KK21 design (5.261662e-05 for all three).
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  library(EDI)
  set.seed(1); n = 40
  X = data.frame(x1 = rnorm(n))
  des = DesignFixedBernoulli$new(n = n, response_type = "continuous")
  des$add_all_subjects_to_experiment(X); des$assign_w_to_all_subjects()
  w = des$get_w(); y = 0.8 * w + X$x1 + rnorm(n)
  des$add_all_subject_responses(y)
  ols = InferenceContinOLS$new(des)
  sapply(c("score", "gradient", "lik_ratio"), function(t) ols$compute_pval(procedure = edi_asymp(test = t)))
  test_statistic(ols$compute_pval(procedure = edi_asymp(test = "lik_ratio")))$statistic
  x1 = X$x1; f1 = lm(y ~ w + x1); f0 = lm(y ~ x1); R1 = sum(resid(f1)^2); R0 = sum(resid(f0)^2)
  c(LR_stat = n * log(R0 / R1), LR_p = pchisq(n * log(R0 / R1), 1, lower.tail = FALSE),
    score_p = pchisq(n * (R0 - R1) / R0, 1, lower.tail = FALSE),
    classical_t2 = summary(f1)$coef["w", 3]^2)
  ```
- Workaround used, if any: none. Use `edi_wald(se = "classical")` (t reference) instead, since the "likelihood" tests add nothing.

### F3: The error for an unsupported Bartlett test tells the user to set `testing_type`, an argument that no longer exists
- Kind: false message
- Expected (and where the docs say so: help topic or vignette + section): `?edi_wald`: the test is chosen with `edi_asymp(test = )`. `testing_type` is a 1.0.x name that appears nowhere in the current usage sections.
- Observed (exact output, including the exact message text): `Error: InferenceContinOLS does not support the lik_ratio_bartlett_exact test: this class has no exact (closed-form) Bartlett correction factor (supports_bartlett_likelihood_ratio_exact() is FALSE), so there is no exact Bartlett-corrected test to compute; see get_supported_values("asymp", "test") for the types this class runs. Use testing_type = "lik_ratio_bartlett_approx" (supported here) instead. (unsupported procedure, ...)`. It also names an internal method, `supports_bartlett_likelihood_ratio_exact()`.
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  library(EDI)
  set.seed(1); n = 40
  des = DesignFixedBernoulli$new(n = n, response_type = "continuous")
  des$add_all_subjects_to_experiment(data.frame(x1 = rnorm(n))); des$assign_w_to_all_subjects()
  des$add_all_subject_responses(rnorm(n))
  ols = InferenceContinOLS$new(des)
  ols$compute_pval(procedure = edi_asymp(test = "lik_ratio_bartlett_exact"))
  ```
- Workaround used, if any: `edi_asymp(test = "lik_ratio_bartlett_approx")` works.

### F4: The score randomization CI is documented to return infinite ends when r is too small to reject, but it errors instead
- Kind: false docs
- Expected (and where the docs say so: help topic or vignette + section): `?InferenceContinOLS`, "Score randomization test", *Score CI*: "the interval is solved exactly with no search: the hull of the accepted delta, with infinite ends when the test cannot reject (2/(r + 1) >= alpha)". The same text is in the robust page.
- Observed (exact output, including the exact message text): `Error: InferenceContinOLS$compute_ci(): invalid `r` = 19. edi_randomization() for compute_ci(alpha = 0.05) needs r >= 40: the smallest attainable two-sided randomization p-value is 2 / (r + 1), and with r = 19 it is not below alpha, so no shift can be rejected and the interval would be unbounded. Legal values: an integer >= 40.` The error itself is clear, but the documented `c(-Inf, Inf)` never happens.
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  library(EDI)
  set.seed(1); n = 40
  des = DesignFixedBernoulli$new(n = n, response_type = "continuous")
  des$add_all_subjects_to_experiment(data.frame(x1 = rnorm(n))); des$assign_w_to_all_subjects()
  des$add_all_subject_responses(rnorm(n) + des$get_w())
  ols = InferenceContinOLS$new(des); ols$set_seed(1)
  ols$compute_ci(procedure = edi_randomization(r = 19, statistic = "score"))
  ```
- Workaround used, if any: use r >= 40.

### F5: Six of the ten bootstrap CI types that `get_supported_values("bootstrap", "type", "ci")` offers are documented nowhere, and two of them ("prepivoted" and "calibrated") return identical intervals
- Kind: insufficient docs
- Expected (and where the docs say so: help topic or vignette + section): `?edi_wald` (the `edi_bootstrap()` `type` argument) says only "The interval / p-value type of the family ('"auto"': the class's 1.0.x default)". `?InferenceNonParamBootstrap` discusses only "bca" and "percentile". No help page or vignette defines "basic", "symmetric-percentile-t", "prepivoted", "double-bootstrap", "calibrated" or "smoothed". It does not say how many inner resamples the nested types use, nor whether "bootstrap-t" is an alias of "studentized" (they give identical intervals).
- Observed (exact output, including the exact message text): `ols$get_supported_values("bootstrap","type","ci")` lists all ten types. With B = 99, "prepivoted" and "calibrated" both give `[0.2924047, 1.3424347]`, and "double-bootstrap" gives `[0.417195, 1.467225]`. From the docs alone a user cannot tell what each interval is or why two names give the same answer. The nested types are also very slow on non-closed-form classes (Lin, B = 299: more than 9 minutes; B = 49: 18 s), and that cost is not documented either.
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  library(EDI)
  set.seed(1); n = 50
  des = DesignFixedBernoulli$new(n = n, response_type = "continuous")
  des$add_all_subjects_to_experiment(data.frame(x1 = rnorm(n))); des$assign_w_to_all_subjects()
  des$add_all_subject_responses(rnorm(n) + des$get_w())
  ols = InferenceContinOLS$new(des); ols$set_seed(1)
  ols$get_supported_values("bootstrap", "type", "ci")
  sapply(c("prepivoted", "calibrated", "double-bootstrap", "smoothed"),
         function(t) c(ols$compute_ci(procedure = edi_bootstrap(type = t, B = 99))))
  ```
- Workaround used, if any: none. I used only percentile, BCa and studentized for reporting.

### F6: `InferenceContinKKQuantileRegrIVWC` with covariates reports a wrong-sign, highly "significant" effect (−4.87, p = 1e-9; −31.7 at tau = 0.75) when the reservoir is too small to identify its regression; the pairs alone give +3.69
- Kind: reference mismatch
- Expected (and where the docs say so: help topic or vignette + section): `?InferenceContinKKQuantileRegrIVWC`: an inverse-variance-weighted combination of the matched-pair quantile regression and the reservoir quantile regression. An IVW combination must lie between its components. A reservoir fit with no residual degrees of freedom (4 subjects, intercept + treatment + 3 covariates) has no usable SE and should be dropped, as happens without the outliers, or the result marked nonestimable. `?Inference` ("Linearly dependent covariate columns") says the treatment-not-identified case warns. It does not say the estimate is then still reported with a normal-theory CI.
- Observed (exact output, including the exact message text): KK21 trial, n = 70: 33 pairs, 4 reservoir subjects, 3 outliers. `compute_estimate()` = `-4.874796`, CI `[-6.446, -3.304]`, p `1.183e-09`; tau = 0.75: `-31.67065`. Warning: `InferenceContinKKQuantileRegrIVWC: the treatment effect is not identified from the covariates: the treatment column lies in the span of the other columns (a covariate set is aliased with the treatment). Dropped column 5 (columns are kept in design order), and the estimate depends on which columns were kept.` Reference values on the same data: median regression of the within-pair differences, `quantreg::rq` = 3.694 (tau 0.75: 6.618); `InferenceContinKKQuantileRegrOneLik` = 3.482; the same class with `model_formula = ~ 1` = 3.933; every other KK continuous class = +3.4 to +5.6; the randomization p of this same class = 0.22. The reported −4.87 lies outside the pair component and outside every sibling estimate, so the unidentified reservoir fit, with a near-zero SE, is dominating the combination. Without the 3 outliers the same design gives the pairs-only value (2.397935), so the reservoir is dropped only sometimes.
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  library(EDI); library(quantreg)
  set.seed(2026); n = 70
  X = data.frame(age = round(rnorm(n, 50, 10)), sbp = rnorm(n, 130, 15), smoker = rbinom(n, 1, .3))
  set.seed(77); eps = rnorm(n, sd = 2); eps[c(5, 17, 44)] = eps[c(5, 17, 44)] + c(25, -20, 30)  # three outliers
  des = DesignSeqOneByOneKK21$new(response_type = "continuous", n = n, lambda = 0.2, t_0_pct = 0.25)
  for (i in 1:n) {
    wi = des$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
    des$add_one_subject_response(i, 5 + 3 * wi + 0.2 * X$age[i] - 0.05 * X$sbp[i] + 1.5 * X$smoker[i] + eps[i])
  }
  ids = des$get_matching_cluster_ids(); table(table(ids))   # 4 singletons, 33 pairs
  inf = InferenceContinKKQuantileRegrIVWC$new(des)
  inf$compute_estimate(); inf$compute_ci(); inf$compute_pval()
  InferenceContinKKQuantileRegrIVWC$new(des, tau = 0.75)$compute_estimate()
  InferenceContinKKQuantileRegrOneLik$new(des)$compute_estimate()
  InferenceContinKKQuantileRegrIVWC$new(des, model_formula = ~ 1)$compute_estimate()
  w = des$get_w(); y = des$get_y(); Xm = as.matrix(X)
  pr = split(seq_len(n), ids); pairs = pr[lengths(pr) == 2]
  yd = sapply(pairs, function(p) y[p[w[p] == 1]] - y[p[w[p] == 0]])
  Xd = t(sapply(pairs, function(p) Xm[p[w[p] == 1], ] - Xm[p[w[p] == 0], ]))
  Xd = Xd[, apply(Xd, 2, function(v) length(unique(v)) > 1), drop = FALSE]
  sapply(c(0.5, 0.75), function(tau) coef(rq(yd ~ Xd, tau = tau))[1])
  ```
- Workaround used, if any: use `InferenceContinKKQuantileRegrOneLik`, or the IVWC class with `model_formula = ~ 1`. Do not trust the IVWC class when the reservoir has no more subjects than model columns.
