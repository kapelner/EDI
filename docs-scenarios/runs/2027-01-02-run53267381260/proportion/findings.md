# Findings: proportion (run 2027-01-02)

### F1: `InferencePropBetaRegr`'s HC0/HC1 sandwich is the full M-estimator sandwich over (beta, log phi), with an HC1 factor that counts phi, although the result says `nuisance = "held_fixed"` and the refusal of `nuisance = "estimated"` claims the class has no separately estimated nuisance parameter
- Kind: inconsistency
- Expected (and where the docs say so: help topic or vignette + section): `?edi_wald`, argument `nuisance`: `"held_fixed"` (default, "accepted on every class"): "the nuisance parameter is held at its estimate for every `se` ... the HC1 factor is n / (n - p) with p the number of free coefficients"; the full sandwich over the coefficients and the nuisance parameter, with HC1 factor n/(n - (p + 1)), is `"estimated"`, "offered only on `InferenceCountNegBin`". `?InferencePropBetaRegr` says phi is jointly estimated by ML. So with the default spec I expected the phi-held-fixed sandwich (bread = inverse of the mean-block observed information, meat = mean-block scores), or else a spec that says the nuisance is estimated.
- Observed: On a 90-subject data set (4 mean coefficients + phi), EDI's `edi_wald(se = "HC0")` SE of the treatment coefficient is 0.2620538, which equals (7 digits) the *full* M-estimator sandwich over (beta, log phi) computed by hand on the squeezed response (0.2620538), not the phi-held-fixed sandwich (0.2585821). `se = "HC1"` is 0.2696511 = full HC0 x sqrt(n/(n-5)) (p = 5 counts phi); the documented held-fixed HC1 with p = 4 would be 0.2645273 (and full with p = 4 would be 0.2680788). `procedure_used()` still prints the default `nuisance = "held_fixed"` (it is left out of the spec at its default), and `edi_wald(se = "HC0", nuisance = "estimated")` is refused with: "InferencePropBetaRegr has no separately estimated nuisance parameter whose estimation a sandwich could account for (the class registry offers nuisance = "held_fixed" only; InferenceCountNegBin offers "estimated" for its log theta)." The numbers are statistically reasonable (it is the usual beta-regression sandwich, close to `sandwich::sandwich(betareg)` = 0.2675, which uses the expected-information bread), but the label and the docs describe a different estimator, and the same default is used by `compute_ci()`/`compute_pval()` (HC1 by `se = "auto"`).
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  library(EDI); library(betareg)
  set.seed(2027); n = 90
  age = round(runif(n, 20, 70)); female = rbinom(n, 1, 0.5)
  w = rep(0L, n); w[sample(n, 36)] = 1L
  mu = plogis(-0.3 + 0.6 * w - 0.02 * (age - 45) + 0.3 * female)
  y = rbeta(n, mu * 8, (1 - mu) * 8); u = runif(n); y[u < 0.06] = 0; y[u > 0.95] = 1
  des = DesignFixedBernoulli$new(n = n, response_type = "proportion", verbose = FALSE)
  des$add_all_subjects_to_experiment(data.frame(age, female)); des$assign_w_to_all_subjects()
  des$overwrite_all_subject_assignments(w); des$add_all_subject_responses(y)
  bt = suppressWarnings(InferencePropBetaRegr$new(des))
  c(HC0 = bt$compute_se(procedure = edi_wald(se = "HC0")), HC1 = bt$compute_se(procedure = edi_wald(se = "HC1")))
  ## hand sandwiches on the squeezed response (EDI's documented squeeze)
  ys = (y * (n - 1) + 0.5) / n; b = betareg(ys ~ w + age + female); X = model.matrix(b)
  scores = function(th) { m = plogis(drop(X %*% th[1:4])); phi = exp(th[5])
    ystar = qlogis(ys); mstar = digamma(m * phi) - digamma((1 - m) * phi)
    cbind(phi * (ystar - mstar) * m * (1 - m) * X,
          phi * (m * (ystar - mstar) + log(1 - ys) - digamma((1 - m) * phi) + digamma(phi))) }
  th = c(coef(b)[1:4], log(coef(b)[5])); S = scores(th)
  J = sapply(1:5, function(j) { e = replace(rep(0, 5), j, 1e-5); (colSums(scores(th + e)) - colSums(scores(th - e))) / 2e-5 })
  Vf = solve(-J); full = Vf %*% crossprod(S) %*% Vf
  A = solve(-J[1:4, 1:4]); held = A %*% crossprod(S[, 1:4]) %*% A
  c(full_HC0 = sqrt(full[2, 2]), full_HC1_p5 = sqrt(full[2, 2] * n / (n - 5)),
    held_HC0 = sqrt(held[2, 2]), held_HC1_p4 = sqrt(held[2, 2] * n / (n - 4)))
  ## EDI: 0.2620538 0.2696511 ; full: 0.2620538 0.2696511 ; held fixed: 0.2585821 0.2645273
  try(bt$compute_se(procedure = edi_wald(se = "HC0", nuisance = "estimated")))
  ```
- Same pattern on `InferencePropZeroOneInflatedBetaRegr`: on this data (HC0 0.1216021, equal to the full (beta, log phi) sandwich of a beta fit to the 80 interior responses), HC1/HC0 squared is 1.168831 = 90/(90-13), i.e. the HC1 factor counts all 13 parameters of the three parts (4 beta + phi + 4 zero + 4 one), again while the spec reports the default `nuisance = "held_fixed"`.
- Workaround used, if any: none needed for the numbers; I treated EDI's beta HC0/HC1 as the full (beta, log phi) sandwich when cross-checking.

### F2: `InferencePropGCompMeanDiff$get_summary()` prints a treatment row that mixes scales: the "Value" is the working model's logit coefficient, while the SE, p-value and CI are for the mean difference, and the z value is their ratio
- Kind: inconsistency
- Expected (and where the docs say so: help topic or vignette + section): `?Inference`, `get_summary()`: "Prints a coefficient summary table (Estimate / Std. Error / statistic / p-value) for the most recent fit"; the header it prints says "HC2 sandwich on the treatment row". `?InferencePropGCompMeanDiff`: the treatment effect is the marginal mean difference (0.088 here), with a delta-method SE. A row should show one quantity with its own SE, statistic, p-value and CI.
- Observed: on the 90-subject data (`compute_estimate()` = 0.08798454, HC2 SE 0.04696239):
  ```
                    Value  Std. Error    z value     Pr(>|z|)   95% lower  95% upper
  treatment    0.37111675 0.046962388  7.9024250 5.498675e-02 -0.00187906 0.17784814
  ```
  0.3711 is the fractional-logit working coefficient of `w` (= `glm(quasibinomial)` coef), 0.04696 is the HC2 SE of the *mean difference*, z = 0.3711/0.04696 = 7.90, but the p-value 0.055 is the mean-difference native p (HC0), which does not match z = 7.9 (that would be p ~ 3e-15), and the 95% CI (-0.0019, 0.178) is the mean-difference HC0 interval, which does not contain the printed "Value". No warning or note.
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  library(EDI)
  set.seed(2027); n = 90
  age = round(runif(n, 20, 70)); female = rbinom(n, 1, 0.5)
  w = rep(0L, n); w[sample(n, 36)] = 1L
  mu = plogis(-0.3 + 0.6 * w - 0.02 * (age - 45) + 0.3 * female)
  y = rbeta(n, mu * 8, (1 - mu) * 8); u = runif(n); y[u < 0.06] = 0; y[u > 0.95] = 1
  des = DesignFixedBernoulli$new(n = n, response_type = "proportion", verbose = FALSE)
  des$add_all_subjects_to_experiment(data.frame(age, female)); des$assign_w_to_all_subjects()
  des$overwrite_all_subject_assignments(w); des$add_all_subject_responses(y)
  gc = InferencePropGCompMeanDiff$new(des)
  gc$compute_estimate()                       # 0.08798454 (mean difference)
  coef(glm(y ~ w + age + female, family = quasibinomial))["w"]   # 0.3711168
  s = gc$get_summary()                        # treatment row: Value 0.3711, SE 0.0470, z 7.90, p 0.055
  ```
- Workaround used, if any: read the estimate, SE, CI and p from `compute_estimate()` / `compute_se()` / `compute_ci()` / `compute_pval()` instead of `get_summary()`.

### F3: On `InferencePropGCompMeanDiff` the default `compute_se()` is the robust HC2 (CR2b on cluster designs), but the default `compute_ci()` / `compute_pval()` use a different procedure (`edi_asymp(test = "native")`, the HC0 delta-method SE), so the default CI is not estimate ± 1.96 × the default SE
- Kind: inconsistency
- Expected (and where the docs say so: help topic or vignette + section): `?edi_wald`, `se = "auto"`: "`"HC2"` on the weighted hat matrix with the normal reference on ... and, through the delta method on their working fit, ... `InferencePropGCompMeanDiff`"; `?InferencePropGCompMeanDiff` "Wald standard errors": `se = "auto"` is `"HC2"`. `get_summary()` also labels the default as "HC2 sandwich ... (the default edi_wald())". On `InferencePropFractionalLogit`, `InferencePropBetaRegr` and the ZOIB class, the default SE, CI and p-value all resolve to the same `edi_wald(se = ...)`.
- Observed: `gc$compute_se()` = 0.04696239 with `edi_wald(se = "HC2")`; `gc$compute_ci()` = (-0.00187906, 0.1778481) and `gc$compute_pval()` = 0.05498675, both with `edi_asymp(test = "native", ...)`; the CI half-width / 1.96 = 0.04584962 = the HC0 SE. `gc$compute_ci(procedure = edi_wald())` gives the HC2 interval (-0.004060051, 0.1800291), p 0.06099789. `capabilities()` now lists `"wald"`. So the same object reports an HC2 SE next to an HC0 CI/p by default, and `get_summary()` prints the HC2 SE with the HC0 p-value and CI (see F2).
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  library(EDI)
  set.seed(2027); n = 90
  age = round(runif(n, 20, 70)); female = rbinom(n, 1, 0.5)
  w = rep(0L, n); w[sample(n, 36)] = 1L
  mu = plogis(-0.3 + 0.6 * w - 0.02 * (age - 45) + 0.3 * female)
  y = rbeta(n, mu * 8, (1 - mu) * 8); u = runif(n); y[u < 0.06] = 0; y[u > 0.95] = 1
  des = DesignFixedBernoulli$new(n = n, response_type = "proportion", verbose = FALSE)
  des$add_all_subjects_to_experiment(data.frame(age, female)); des$assign_w_to_all_subjects()
  des$overwrite_all_subject_assignments(w); des$add_all_subject_responses(y)
  gc = InferencePropGCompMeanDiff$new(des)
  se = gc$compute_se(); ci = gc$compute_ci(); p = gc$compute_pval()
  procedure_used(se); procedure_used(ci)              # edi_wald(se = "HC2") vs edi_asymp(test = "native")
  (ci[2] - ci[1]) / (2 * qnorm(0.975)); se            # 0.04584962 vs 0.04696239
  gc$compute_se(procedure = edi_wald(se = "HC0"))     # 0.04584962
  ```
- Worse on a cluster design (`DesignFixedCluster`, 18 clusters of 2–8, n = 92): `gc$compute_se()` resolves to `edi_wald(se = "CR2b")` = 0.07518635, but `gc$compute_ci()` is still `edi_asymp(test = "native")` = (0.0593, 0.2633), with the warning "the Wald standard error, p-value and confidence interval treat subjects as independent, ignoring within-cluster correlation". The cluster-robust `gc$compute_ci(procedure = edi_wald())` is (-0.0049, 0.3276) and includes 0. So the default interval excludes 0 only because it ignores the clustering the default SE accounts for. (On the same cluster design `InferencePropFractionalLogit` defaults all three verbs to CR2b + Bell-McCaffrey, matching `clubSandwich::coef_test(vcov = "CR2", test = "Satterthwaite")`: SE 0.313, df 10.4.)
  Cluster repro (append to the script below):
  ```r
  set.seed(99); G = 18; sz = sample(2:8, G, replace = TRUE); cl = rep(seq_len(G), sz); n2 = length(cl)
  age2 = round(runif(n2, 20, 70)); wc = rbinom(G, 1, 0.5); wc[1:2] = c(0, 1); w2 = wc[cl]
  mu2 = plogis(-0.2 + 0.7 * w2 - 0.02 * (age2 - 45) + rnorm(G, 0, 0.4)[cl]); y2 = rbeta(n2, mu2 * 6, (1 - mu2) * 6)
  uu = runif(n2); y2[uu < 0.05] = 0; y2[uu > 0.96] = 1
  desc = DesignFixedCluster$new(cluster_col = "cluster", response_type = "proportion", n = n2)
  desc$add_all_subjects_to_experiment(data.frame(cluster = cl, age = age2)); desc$assign_w_to_all_subjects()
  desc$overwrite_all_subject_assignments(w2); desc$add_all_subject_responses(y2)
  gcc = InferencePropGCompMeanDiff$new(desc)
  gcc$compute_se()                          # CR2b 0.0752
  gcc$compute_ci()                          # native, ignores clusters: (0.059, 0.263), warns
  gcc$compute_ci(procedure = edi_wald())    # CR2b + Bell-McCaffrey: (-0.005, 0.328)
  ```
- Workaround used, if any: pass `procedure = edi_wald()` (or an explicit `se`) to every verb.

### F4: With `variance_fallback_methods = character(0)`, every explicit `edi_wald(se = )` type (HC0, HC2, classical) of `InferencePropGCompMeanDiff` is `NA`, although the docs say the HC / CR / classical types go through the delta method "without the fallbacks"
- Kind: documented option fails
- Expected (and where the docs say so: help topic or vignette + section): `?InferencePropGCompMeanDiff`, "Wald standard errors": "Delta method on the working fit's HC0 covariance by default, with model-based fallbacks (variance_fallback_methods); every HC / CR type (and "classical" ...) propagates through the same delta method, without the fallbacks." The constructor doc says an empty vector "always returns `NA` variance" — for the class's own (cascade) SE. An explicit `se = "HC2"` should not depend on the cascade.
- Observed: with `variance_fallback_methods = character(0)`: `compute_se(procedure = edi_wald(se = "HC0"))`, `"HC2"` and `"classical"` are all `NA` with `nonestimable_reason` `variance_cascade_exhausted`, and `compute_ci(procedure = edi_wald(se = "HC0"))` warns "the Wald confidence interval / p-value returned NA (reason: sandwich_design_unavailable). The standard error it needs is unavailable for this fit ...". With `variance_fallback_methods = "model_based"` (no `"robust"` at all) the same calls give HC0 0.04584962, HC2 0.04696239, classical 0.04536991, so the explicit types do not actually need the robust cascade entry — only a non-empty list.
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  library(EDI)
  set.seed(2027); n = 90
  age = round(runif(n, 20, 70)); female = rbinom(n, 1, 0.5)
  w = rep(0L, n); w[sample(n, 36)] = 1L
  mu = plogis(-0.3 + 0.6 * w - 0.02 * (age - 45) + 0.3 * female)
  y = rbeta(n, mu * 8, (1 - mu) * 8); u = runif(n); y[u < 0.06] = 0; y[u > 0.95] = 1
  des = DesignFixedBernoulli$new(n = n, response_type = "proportion", verbose = FALSE)
  des$add_all_subjects_to_experiment(data.frame(age, female)); des$assign_w_to_all_subjects()
  des$overwrite_all_subject_assignments(w); des$add_all_subject_responses(y)
  for (fb in list(character(0), "model_based")) {
    g = InferencePropGCompMeanDiff$new(des, variance_fallback_methods = fb)
    print(sapply(c("HC0", "HC2", "classical"), function(s)
      as.numeric(suppressWarnings(g$compute_se(procedure = edi_wald(se = s))))))
  }
  ## character(0): NA NA NA ; "model_based": 0.04584962 0.04696239 0.04536991
  ```
- Workaround used, if any: keep at least one entry in `variance_fallback_methods` (e.g. `"model_based"`) when you want explicit HC types.

### F5: `?InferencePropGCompMeanDiff` says `se = "classical"` is "the dispersion-1 model-based covariance", but it is the Pearson-dispersion-scaled (quasi-binomial) covariance, as the same page's `variance_fallback_methods` entry says
- Kind: false docs
- Expected (and where the docs say so: help topic or vignette + section): `?InferencePropGCompMeanDiff`, "Wald standard errors", tier bullet: 'every HC / CR type (and "classical", the dispersion-1 model-based covariance) propagates through the same delta method'. The same page, argument `variance_fallback_methods`, `"model_based"`: "multiplied by its Pearson dispersion ... the same covariance `edi_wald(se = "classical")` uses, so the two SEs agree." The two statements contradict each other.
- Observed: `compute_se(procedure = edi_wald(se = "classical"))` = 0.04536991. Hand delta method on `glm(quasibinomial)`: with `vcov(g)` (Pearson dispersion 0.1858) 0.04536988; with dispersion 1, 0.1052443. So the code follows the `variance_fallback_methods` text; the "dispersion-1" phrase is wrong (and would describe an SE 2.3 times larger).
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  library(EDI)
  set.seed(2027); n = 90
  age = round(runif(n, 20, 70)); female = rbinom(n, 1, 0.5)
  w = rep(0L, n); w[sample(n, 36)] = 1L
  mu = plogis(-0.3 + 0.6 * w - 0.02 * (age - 45) + 0.3 * female)
  y = rbeta(n, mu * 8, (1 - mu) * 8); u = runif(n); y[u < 0.06] = 0; y[u > 0.95] = 1
  des = DesignFixedBernoulli$new(n = n, response_type = "proportion", verbose = FALSE)
  des$add_all_subjects_to_experiment(data.frame(age, female)); des$assign_w_to_all_subjects()
  des$overwrite_all_subject_assignments(w); des$add_all_subject_responses(y)
  gc = InferencePropGCompMeanDiff$new(des)
  gc$compute_se(procedure = edi_wald(se = "classical"))      # 0.04536991
  d = data.frame(y, w, age, female); g = glm(y ~ w + age + female, family = quasibinomial, data = d)
  d1 = transform(d, w = 1); d0 = transform(d, w = 0)
  p1 = predict(g, d1, type = "response"); p0 = predict(g, d0, type = "response")
  grad = colMeans(p1 * (1 - p1) * model.matrix(g, data = d1)) - colMeans(p0 * (1 - p0) * model.matrix(g, data = d0))
  c(pearson = sqrt(drop(grad %*% vcov(g) %*% grad)),
    dispersion1 = sqrt(drop(grad %*% (vcov(g) / summary(g)$dispersion) %*% grad)))   # 0.04536988 0.1052443
  ```
- Workaround used, if any: none needed.

### F6: With exact 0s/1s, a randomization p-value at `delta != 0` is refused for `statistic = "score"` with an error about confidence intervals, but is returned silently for the default/`"estimate"` statistic, although the refusal's own reason (0/1 cannot be shifted on the logit scale) applies to both
- Kind: inconsistency
- Expected (and where the docs say so: help topic or vignette + section): `?InferencePropFractionalLogit` (and the beta, ZOIB, quantile, g-comp pages), "Score randomization test": at `delta != 0` the score test is "refused when any response is exactly 0 or 1 (no logit)". The refusal text says the logit-shift sharp null cannot be imposed on exact 0/1 ("they are clamped to about +-36 on the logit scale), so the p-value is flat in delta for those units"). That is a property of the shifted null, not of the statistic, so I expected `compute_pval(delta = 0.3, procedure = edi_randomization())` (which `?edi_wald` says switches to the refit statistic at nonzero delta) to be refused too, or at least to warn; and a p-value refusal to talk about the p-value.
- Observed: on `InferencePropFractionalLogit` with 5 zeros and 5 ones (n = 90):
  - `compute_pval(delta = 0.3, procedure = edi_randomization(r = 199, statistic = "score"))` errors: "Randomization confidence intervals are not supported for InferencePropFractionalLogit when the proportion response contains exact 0 or 1 values: ... The randomization p-value at delta = 0 remains available." I asked for a p-value, not an interval. The message's suggestion `compute_ci(procedure = edi_asymp(test = "score"))` then errors on this class: "InferencePropFractionalLogit does not support likelihood tests."
  - `compute_pval(delta = 0.3, procedure = edi_randomization(r = 199))` and `statistic = "estimate"` both return 0.49 with no warning, on the same clamped-logit shift the other call says is invalid.
  The same pattern holds on `InferencePropBetaRegr`, `InferencePropZeroOneInflatedBetaRegr`, `InferencePropQuantileRegr` and `InferencePropGCompMeanDiff` (the score call gives the identical CI message).
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  library(EDI)
  set.seed(2027); n = 90
  age = round(runif(n, 20, 70)); female = rbinom(n, 1, 0.5)
  w = rep(0L, n); w[sample(n, 36)] = 1L
  mu = plogis(-0.3 + 0.6 * w - 0.02 * (age - 45) + 0.3 * female)
  y = rbeta(n, mu * 8, (1 - mu) * 8); u = runif(n); y[u < 0.06] = 0; y[u > 0.95] = 1
  des = DesignFixedBernoulli$new(n = n, response_type = "proportion", verbose = FALSE)
  des$add_all_subjects_to_experiment(data.frame(age, female)); des$assign_w_to_all_subjects()
  des$overwrite_all_subject_assignments(w); des$add_all_subject_responses(y)
  fl = InferencePropFractionalLogit$new(des); fl$set_seed(3)
  fl$compute_pval(delta = 0.3, procedure = edi_randomization(r = 199))                          # 0.49, silent
  fl$compute_pval(delta = 0.3, procedure = edi_randomization(r = 199, statistic = "estimate"))  # 0.49, silent
  try(fl$compute_pval(delta = 0.3, procedure = edi_randomization(r = 199, statistic = "score"))) # error about CIs
  try(fl$compute_ci(procedure = edi_asymp(test = "score")))   # the suggested alternative: not supported
  ```
- Workaround used, if any: used randomization p-values only at `delta = 0` on data with exact 0/1.

### F7: The g-computation score randomization CI does not carry the documented `rand_score_logit_shift_ci` attribute
- Kind: false docs
- Expected (and where the docs say so: help topic or vignette + section): `?InferencePropGCompMeanDiff`, "Score randomization test", *Score CI*: "[tau(delta_L), tau(delta_U)] is reported (valid under a constant logit shift; the delta interval is kept as the attribute `rand_score_logit_shift_ci`)."
- Observed: on interior-only data (no exact 0/1, so the score CI is offered) `ci = gc$compute_ci(procedure = edi_randomization(r = 199, statistic = "score"))` returns [0.1235, 0.3468] on the mean-difference scale, but `attr(ci, "rand_score_logit_shift_ci")` is `NULL`. `names(attributes(ci))` is `names, class, quantity, spec, estimand, estimate_type, estimand_spec, seed, alpha, control, diagnostics, edi_draws, inference_class, fit`; `attr(ci, "diagnostics")` holds only `draws_meaning`. So the logit-shift interval the mean-difference bounds come from cannot be recovered. (The printed result also says "estimand: conditional" for a mean difference.)
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  library(EDI)
  set.seed(5); n = 60
  age = round(runif(n, 20, 70)); female = rbinom(n, 1, 0.5)
  w = rep(0L, n); w[sample(n, 24)] = 1L
  mu = plogis(-0.3 + 0.8 * w - 0.02 * (age - 45) + 0.3 * female)
  y = rbeta(n, mu * 8, (1 - mu) * 8)                      # all strictly inside (0, 1)
  des = DesignFixedBernoulli$new(n = n, response_type = "proportion", verbose = FALSE)
  des$add_all_subjects_to_experiment(data.frame(age, female)); des$assign_w_to_all_subjects()
  des$overwrite_all_subject_assignments(w); des$add_all_subject_responses(y)
  gc = InferencePropGCompMeanDiff$new(des); gc$set_seed(7)
  ci = gc$compute_ci(procedure = edi_randomization(r = 199, statistic = "score"))
  ci
  attr(ci, "rand_score_logit_shift_ci")     # NULL
  names(attributes(ci))
  ```
- Workaround used, if any: none; the logit-shift interval can be approximated with `InferencePropFractionalLogit`'s score CI on the same draws, but that is not the same object.
