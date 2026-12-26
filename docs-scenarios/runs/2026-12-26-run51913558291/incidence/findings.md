# Findings: incidence (EDI 1.0.7), run 2026-12-26

### F1: `?InferenceIncidGCompRiskRatio` says `delta` is on the ratio scale with `delta = 1` as the no-effect default, but `compute_pval(delta = 1)` (or any `delta != 0`, e.g. 0.5) is refused, and `delta = 0` (the formal default) is what tests RR = 1
- Kind: false docs
- Expected (and where the docs say so: help topic or vignette + section): `?InferenceIncidGCompRiskRatio`, Description: "The estimate, its confidence intervals and `delta` are on the *ratio* scale (`delta = 1`, the default, is no effect)". `?edi_wald`, argument `df`: on the g-computation risk-ratio classes "the p-value tests log RR = log delta". So `compute_pval(delta = 1)` should test RR = 1 and `compute_pval(delta = 0.5)` should test RR = 0.5 (Wald on the log scale: p = 0.0817 on the data below, from `glm(poisson)` + `vcovHC(type = "HC2")`).
- Observed (exact output, including the exact message text): `compute_pval(delta = 1)` errors:
  `InferenceIncidGCompRiskRatio does not support a nonzero delta: delta = 1 for estimand "conditional": the estimate is on a ratio scale, where delta is not a shift of the sharp null on the real line; delta = 0 tests no effect. (unsupported procedure, reason "delta_not_a_real_line_shift")`.
  `delta = 0.5` gives the same error. `compute_pval()` (formal default `delta = 0`) returns 0.00222947, which is the Wald p-value for RR = 1 (log RR = 0), not for "RR = 0" as the ratio-scale docs would imply. So the docs' scale and default for `delta` are both wrong, and a non-inferiority / non-unit null (RR = 0.5) cannot be tested with this class at all. (Workaround: `InferenceIncidLogRegr$compute_pval(delta = log(0.5), estimand = "marginal_ratio")` works and returns 0.0797.)
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  library(EDI)
  set.seed(2026)
  n = 150
  X = data.frame(age = round(rnorm(n, 45, 12)), female = rbinom(n, 1, 0.5))
  des = DesignFixediBCRD$new(response_type = "incidence", n = n, seed = 1)
  des$add_all_subjects_to_experiment(X)
  des$assign_w_to_all_subjects()
  w = des$get_w()
  set.seed(77); y = rbinom(n, 1, ifelse(w == 1, 0.04, 0.20))
  des$add_all_subject_responses(y)
  inf = InferenceIncidGCompRiskRatio$new(des, model_formula = ~ 1)
  inf$compute_estimate()            # 0.2 (ratio scale)
  inf$compute_pval()                # 0.00222947 = test of RR = 1, although delta = 0
  try(inf$compute_pval(delta = 1))  # error: "delta = 0 tests no effect"
  try(inf$compute_pval(delta = 0.5))# same error
  # reference for RR = 0.5
  g = glm(y ~ w, family = poisson)
  2 * pnorm(-abs(coef(g)[2] - log(0.5)) / sqrt(sandwich::vcovHC(g, type = "HC2")[2, 2]))  # 0.0817
  ```
- Workaround used, if any: `InferenceIncidLogRegr` with `estimand = "marginal_ratio"` and `delta = log(0.5)`.

### F2: On zero-cell data the `edi_wald_unavailable_warning` of `InferenceIncidLogBinomial` and `InferenceIncidModifiedPoisson` tells the user to call `compute_ci(procedure = edi_bootstrap())`, which then also returns NA; for LogBinomial the stated reason (`sandwich_design_unavailable`) is not the actual cause
- Kind: useless message
- Expected (and where the docs say so: help topic or vignette + section): a warning's remedy should work for the situation it reports. When a treatment arm has no events, every bootstrap resample also has no events in that arm, so the log-RR bootstrap cannot work. The estimate warning of LogBinomial gets this right ("Use an exact test and interval (InferenceIncidExactFisher) or a risk difference"); the Wald warning should give the same cause and remedy (or none). The reason should be `log_binomial_arm_without_events`, which is the reason the same object records on its estimate.
- Observed (exact output, including the exact message text): `InferenceIncidLogBinomial$compute_ci()` warns
  `InferenceIncidLogBinomial: the Wald confidence interval / p-value returned NA (reason: sandwich_design_unavailable). The standard error it needs is unavailable for this fit, and no other procedure is substituted. For a resampling result call compute_ci(procedure = edi_bootstrap()) / compute_pval(procedure = edi_bootstrap()).`
  Doing exactly that, `compute_ci(procedure = edi_bootstrap(seed = 1))`, returns `c(NA, NA)`, reason `bootstrap_original_estimate_unavailable`, warning "bootstrap confidence interval returned NA". For `InferenceIncidModifiedPoisson` the Wald warning (reason `modified_poisson_separation`) gives the same bootstrap advice. `compute_ci(procedure = edi_bootstrap(seed = 1))` then gives `c(NA, NA)` (`bootstrap_too_few_finite_estimates`), and `compute_pval(procedure = edi_bootstrap(seed = 1, B = 199, type = "percentile"))` gives NA with "199 of 199 bootstrap replicates were non-finite". (The class's own separation warning, "Consider a randomization test or an exact incidence method", is correct: `edi_randomization()` gives p = 0.002.)
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  library(EDI)
  set.seed(2026)
  n = 150
  X = data.frame(age = round(rnorm(n, 45, 12)), female = rbinom(n, 1, 0.5))
  des = DesignFixediBCRD$new(response_type = "incidence", n = n, seed = 1)
  des$add_all_subjects_to_experiment(X)
  des$assign_w_to_all_subjects()
  w = des$get_w()
  set.seed(77); y = rbinom(n, 1, ifelse(w == 1, 0.04, 0.20)); y[w == 1] = 0L   # zero events in the vaccine arm
  des$add_all_subject_responses(y)
  lb = InferenceIncidLogBinomial$new(des, model_formula = ~ 1)
  lb$compute_ci()                                       # NA NA, warning: reason sandwich_design_unavailable, "call compute_ci(procedure = edi_bootstrap())"
  lb$compute_ci(procedure = edi_bootstrap(seed = 1))    # NA NA (bootstrap_original_estimate_unavailable)
  mp = InferenceIncidModifiedPoisson$new(des, model_formula = ~ 1)
  mp$compute_ci()                                       # NA NA, same bootstrap advice
  mp$compute_ci(procedure = edi_bootstrap(seed = 1))    # NA NA (bootstrap_too_few_finite_estimates)
  mp$compute_pval(procedure = edi_bootstrap(seed = 1, B = 199, type = "percentile"))  # NA, 199 of 199 replicates non-finite
  ```
- Workaround used, if any: `InferenceIncidExactFisher` (exact OR CI `(-Inf, -1.8407)` = `fisher.test`) and `compute_pval(procedure = edi_randomization())`.

### F3: On a `DesignFixediBCRD` design, `edi_jackknife(unit = "observation")` is listed by `get_supported_values()` but returns NA, with a message that calls the design a one-block "blocking design" and says `unit = "block"` needs at least 5 blocks, yet `unit = "block"` (what `"auto"` picks) runs and gives the ordinary leave-one-out SE
- Kind: inconsistency
- Expected (and where the docs say so: help topic or vignette + section): `?edi_wald`, argument `unit`: "A unit the design does not have is refused ... and left out of `get_supported_values("jackknife", "unit")`: `"block"` / `"observation_within_block"` need a blocking design". Complete randomization is not a blocking design, so on iBCRD the plain leave-one-subject-out unit `"observation"` should work, as it does on `DesignFixedBernoulli`. `"block"` / `"observation_within_block"` should be refused and left out of the supported list.
- Observed (exact output, including the exact message text): on iBCRD, `get_supported_values("jackknife", "unit", "se")` returns `"observation" "block" "observation_within_block"`. `compute_se(procedure = edi_jackknife(unit = "observation"))` returns `NA` (reason `jackknife_block_size_gt_one_not_supported`) and warns:
  `jackknife returned NA (reason: jackknife_block_size_gt_one_not_supported). Deletion unit "observation" is not supported on this blocking design because its blocks hold more than one subject; use unit = "observation_within_block" (leave-one-subject-out within blocks); unit = "block" needs at least 5 blocks and this design has 1.`
  But `edi_jackknife()` resolves to `unit = "block"` and returns 0.643105 for `InferenceIncidLogRegr` (and 0.0578566 for `InferenceIncidWald` / `InferenceIncidRiskDiff`). These are exactly the ordinary leave-one-subject-out jackknife SEs computed by hand with `glm` (0.6431049) and with the RD (0.05785664), so "block" means "observation" here, against the message's own "needs at least 5 blocks and this design has 1". The printed spec of every jackknife result on iBCRD (`edi_jackknife(unit = "block")`, also inside `edi_wald(se = "jackknife")`) therefore names a deletion unit that was not used. On `DesignFixedBernoulli` with the same data the supported list is just `"observation"`, and it works (0.510253 = manual).
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  library(EDI)
  set.seed(2026)
  n = 150
  X = data.frame(age = round(rnorm(n, 45, 12)), female = rbinom(n, 1, 0.5))
  des = DesignFixediBCRD$new(response_type = "incidence", n = n, seed = 1)
  des$add_all_subjects_to_experiment(X)
  des$assign_w_to_all_subjects()
  w = des$get_w()
  set.seed(77); y = rbinom(n, 1, ifelse(w == 1, 0.04, 0.20))
  des$add_all_subject_responses(y)
  inf = InferenceIncidLogRegr$new(des, model_formula = ~ 1)
  inf$get_supported_values("jackknife", "unit", "se")            # "observation" "block" "observation_within_block"
  inf$compute_se(procedure = edi_jackknife(unit = "observation")) # NA + warning "blocking design ... has 1" block
  se_b = inf$compute_se(procedure = edi_jackknife()); se_b; procedure_used(se_b)   # 0.643105, unit = "block"
  loo = sapply(1:n, function(i) coef(glm(y[-i] ~ w[-i], family = binomial))[2])
  sqrt((n - 1) / n * sum((loo - mean(loo))^2))                    # 0.6431049: plain leave-one-out
  ```
- Workaround used, if any: use `unit = "auto"` / `"block"` / `"observation_within_block"` on iBCRD; all three give the leave-one-out SE.

### F4: The `alpha` validation messages of `compute_ci()` contradict each other: for `alpha = 0` or `1.5` they say the legal range is `[2.225074e-308, 1]`, but `alpha = 1` is then refused as not "strictly between 0 and 1"
- Kind: false message
- Expected (and where the docs say so: help topic or vignette + section): `?Inference` `compute_ci()`: "`alpha`: Significance level (the interval has level `1 - alpha`)", so the legal range is the open interval (0, 1). Every refusal should state that same range.
- Observed (exact output, including the exact message text):
  `compute_ci(alpha = 0)`: `InferenceIncidWald$compute_ci(): invalid `alpha` = 0. Element 1 is not >= 2.22507e-308 Legal values: a number in [2.225074e-308, 1].`
  `compute_ci(alpha = 1.5)`: `invalid `alpha` = 1.5. Element 1 is not <= 1 Legal values: a number in [2.225074e-308, 1].`
  `compute_ci(alpha = 1)` (a value the two messages above call legal): `invalid `alpha` = 1. Legal values: a number strictly between 0 and 1.`
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  library(EDI)
  set.seed(2026)
  n = 150
  X = data.frame(age = round(rnorm(n, 45, 12)), female = rbinom(n, 1, 0.5))
  des = DesignFixediBCRD$new(response_type = "incidence", n = n, seed = 1)
  des$add_all_subjects_to_experiment(X)
  des$assign_w_to_all_subjects()
  w = des$get_w()
  set.seed(77); des$add_all_subject_responses(rbinom(n, 1, ifelse(w == 1, 0.04, 0.20)))
  inf = InferenceIncidWald$new(des)
  try(inf$compute_ci(alpha = 0))    # "Legal values: a number in [2.225074e-308, 1]"
  try(inf$compute_ci(alpha = 1.5))  # same range, which includes 1
  try(inf$compute_ci(alpha = 1))    # "Legal values: a number strictly between 0 and 1"
  ```
- Workaround used, if any: none needed (use 0 < alpha < 1).
