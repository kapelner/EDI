# Findings: survival-censoring (EDI 1.0.6)

### F1: The robust (`variance = "robust"`) score and likelihood-ratio tests multiply the null-fit sandwich by an undocumented small-sample factor n/(n − p), so they cannot be reproduced from the documented formula
- Kind: insufficient docs
- Expected (and where the docs say so: help topic or vignette + section): `?edi_wald`, argument `variance`: "‘"robust"’ (the sandwich variance at the null-restricted fit, from the per-unit scores: the generalized score test of Boos 1992 and the likelihood ratio rescaled by the model-based over the robust variance of the tested coefficient, Kent 1982)". Nothing says an HC1-type factor is applied. Because `variance = "auto"` resolves to `"robust"` for the Cox and Weibull score and LR tests, this is what `edi_asymp(test = "lik_ratio")` returns by default, including in the "Censored Survival Outcomes" article example.
- Observed: on n = 80 right-censored data, the plain Boos/Kent statistics computed from the null-fit sandwich (I⁻¹ (Σ UᵢUᵢᵀ) I⁻¹, the Lin-Wei dfbeta sandwich for Cox) do not match EDI. They match only after the robust variance is multiplied by n/(n − p), where p = 3 for Cox (w, age, ecog) and p = 5 for Weibull (intercept, w, age, ecog, log σ):
  ```
  Cox   LR robust:   EDI 0.00016519 | Kent factor 1: 0.00012317 | factor 80/77: 0.00016519
  Cox   score robust: EDI 0.000142651 | Boos factor 1: 0.000105791 | factor 80/77: 0.000142651
  Weib  LR robust:   EDI 0.00836793 | Kent factor 1: 0.00646575 | factor 80/75: 0.00837158
  Weib  score robust: EDI 0.000369396 | Boos factor 1: 0.000235327 | factor 80/75: 0.000369532
  ```
  The model-variance versions (`variance = "model"`) match `coxph`/`survreg` exactly (Cox LR 0.000131837, score 0.000113377; Weibull LR 4.80878e-05). Also worth knowing: on these data (true time ratio ≈ 1.8) the default robust Weibull LR p-value is 0.0084, against 4.8e-05 for the ordinary LR test, because the null-fit sandwich is inflated by the omitted treatment effect. The Weibull help page does not say that its "lik_ratio" test is the Kent-rescaled one by default.
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  suppressMessages({library(EDI); library(survival)})
  set.seed(20261219); n = 80
  X = data.frame(age = round(rnorm(n, 62, 9)), ecog = sample(0:2, n, TRUE, prob = c(.4, .4, .2)))
  des = DesignFixediBCRD$new(n = n, response_type = "survival", verbose = FALSE, seed = 11)
  des$add_all_subjects_to_experiment(X); des$assign_w_to_all_subjects(); w = des$get_w()
  t_ev = round(rweibull(n, 1.3, 10 * exp(0.6 * w - 0.02 * (X$age - 62) - 0.3 * X$ecog)), 1) + 0.1
  fu = round(24 - runif(n, 0, 12), 1); obs = t_ev <= fu
  des$add_all_subject_responses(ys = ifelse(obs, t_ev, NA), y_Ls = ifelse(obs, NA, fu), y_Rs = ifelse(obs, NA, Inf))
  time = ifelse(obs, t_ev, fu); dead = as.integer(obs); df = data.frame(time, dead, w, X)
  cox = InferenceSurvivalCoxPHRegr$new(des)
  p_edi = cox$compute_pval(procedure = edi_asymp(test = "score", variance = "robust"))
  ref0 = coxph(Surv(time, dead) ~ age + ecog, data = df, ties = "breslow")
  sc = coxph(Surv(time, dead) ~ w + age + ecog, data = df, ties = "breslow", init = c(0, coef(ref0)), iter.max = 0)
  U = colSums(residuals(sc, "score")); Ii = vcov(sc); Vr = crossprod(residuals(sc, "dfbeta"))[1, 1]
  c(edi = p_edi,
    boos_documented = pchisq(U[1]^2 * Ii[1, 1]^2 / Vr, 1, lower.tail = FALSE),
    boos_times_n_over_n_minus_p = pchisq(U[1]^2 * Ii[1, 1]^2 / (Vr * n / (n - 3)), 1, lower.tail = FALSE))
  # edi 0.000142651; documented formula 0.000105791; with n/(n-p) 0.000142651
  ```
- Workaround used, if any: use `edi_asymp(test = ..., variance = "model")` for the textbook tests (exact `survival` agreement), or apply n/(n − p) by hand.

### F2: On left-/interval-censored data, `InferenceSurvivalCoxPHRegr` still advertises score / gradient / likelihood-ratio tests (and HC0/HC1 sandwich SEs), all of which then fail; the help page says only Wald is listed (regression of closed `ds-survival-censoring-44358267779-f5`)
- Kind: inconsistency
- Expected (and where the docs say so: help topic or vignette + section): `?InferenceSurvivalCoxPHRegr`, Description: "On that path ‘get_supported_values("asymp", "test")’ returns only ‘"wald"’. Use ‘procedure = edi_wald()’ with the asymptotic methods. Direct score, gradient, likelihood-ratio, and Bartlett tests and intervals raise an error for such data." Same page, Wald standard errors: HC0 "Not for the interval-censored (icenReg-type) fit, which keeps its own SE". `?Inference` `get_supported_values()`: "exactly the values the verbs' argument check accepts, read from the class registry ... and from the object's design and data where support depends on" them.
- Observed: on a design where `has_general_censoring()` is TRUE:
  ```
  get_supported_values("asymp", "test")  -> "score" "gradient" "lik_ratio"
  supports("likelihood_tests")           -> TRUE
  compute_pval(edi_asymp(test = "lik_ratio")) -> Error: "Cox partial-likelihood inference is not supported for left-/interval-censored survival data. Use procedure = edi_wald() with compute_pval() / compute_ci()."
  compute_pval(edi_asymp(test = "native"))    -> Error: "... the class registry lists "score", "gradient", "lik_ratio". (unsupported procedure, reason "asymp_test_not_supported")"
  get_supported_values("wald", "se")     -> "class_default" "classical" "HC0" "HC1" "jackknife"
  compute_ci(edi_wald(se = "HC0"))       -> [NA, NA] + warning "(reason: sandwich_not_available_for_interval_censored_cox)"
  ```
  The listing is the same as on right-censored data, so it does not depend on the data as documented. The "native" error then points the user to the three tests that all fail on these data. The refusals themselves are clear. The listing is the problem: code that picks tests from `get_supported_values()` breaks.
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  suppressMessages(library(EDI))
  set.seed(20261219); n = 80
  X = data.frame(age = round(rnorm(n, 62, 9)), ecog = sample(0:2, n, TRUE, prob = c(.4, .4, .2)))
  des = DesignFixediBCRD$new(n = n, response_type = "survival", verbose = FALSE, seed = 11)
  des$add_all_subjects_to_experiment(X); des$assign_w_to_all_subjects(); w = des$get_w()
  t_ev = round(rweibull(n, 1.3, 10 * exp(0.6 * w - 0.02 * (X$age - 62) - 0.3 * X$ecog)), 1) + 0.1
  fu = round(24 - runif(n, 0, 12), 1); obs = t_ev <= fu
  y = ifelse(obs, t_ev, NA); yL = ifelse(obs, NA, fu); yR = ifelse(obs, NA, Inf)
  ic = which(obs)[1:10]                         # 10 progressions seen only at 3-monthly scans
  y[ic] = NA; yL[ic] = 3 * floor(t_ev[ic] / 3); yR[ic] = yL[ic] + 3
  des$add_all_subject_responses(ys = y, y_Ls = yL, y_Rs = yR)
  des$has_general_censoring()   # TRUE
  cox = InferenceSurvivalCoxPHRegr$new(des)
  print(cox$get_supported_values("asymp", "test"))      # docs: only "wald" on this path
  print(cox$supports("likelihood_tests"))
  print(tryCatch(cox$compute_pval(procedure = edi_asymp(test = "lik_ratio")), error = conditionMessage))
  print(tryCatch(cox$compute_pval(procedure = edi_asymp(test = "native")), error = conditionMessage))
  print(cox$get_supported_values("wald", "se"))
  print(cox$compute_ci(procedure = edi_wald(se = "HC0")))
  ```
- Workaround used, if any: use `edi_wald()` (class default SE), `edi_bootstrap()` or `edi_jackknife()` on interval-censored Cox data.

### F3: `?InferenceSurvivalKMDiff` and `?InferenceSurvivalRestrictedMeanDiff` say `edi_wald()` returns the bootstrap interval and p-value on left-/interval-censored data, but both classes stop with an error
- Kind: false docs
- Expected (and where the docs say so: help topic or vignette + section): `?InferenceSurvivalKMDiff`, Description: "inference on that path relies entirely on the nonparametric bootstrap: ‘$compute_ci(procedure = edi_wald())’ and ‘$compute_pval(procedure = edi_wald())’ return the bootstrap interval and p-value there." `?InferenceSurvivalRestrictedMeanDiff`, Description: "On left- or interval-censored data, which have no analytic standard error, they return the nonparametric bootstrap interval and p-value." (The "Censored Survival Outcomes" article says the opposite, that `edi_wald()` "stop[s] with an error that names `edi_bootstrap()`", and the article is what happens.)
- Observed:
  ```
  Error: InferenceSurvivalKMDiff does not support this Wald procedure: edi_wald(se = "class_default", df = "class_default", information = "not_applicable") for compute_ci() on this object's data: it needs a response with no left- or interval-censored rows (a Turnbull NPMLE contrast has no analytic standard error). There is no default procedure on these data; choose one: edi_bootstrap() (what the 1.0.x compute_asymp_*() returned silently here), edi_wald(se = edi_jackknife()). Use the class's resampling methods instead. (unsupported procedure, reason "no_interval_censoring_not_met")
  ```
  (the same for `InferenceSurvivalRestrictedMeanDiff$compute_pval(procedure = edi_wald())`).
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  suppressMessages(library(EDI))
  set.seed(20261219); n = 80
  X = data.frame(age = round(rnorm(n, 62, 9)), ecog = sample(0:2, n, TRUE, prob = c(.4, .4, .2)))
  des = DesignFixediBCRD$new(n = n, response_type = "survival", verbose = FALSE, seed = 11)
  des$add_all_subjects_to_experiment(X); des$assign_w_to_all_subjects(); w = des$get_w()
  t_ev = round(rweibull(n, 1.3, 10 * exp(0.6 * w - 0.02 * (X$age - 62) - 0.3 * X$ecog)), 1) + 0.1
  fu = round(24 - runif(n, 0, 12), 1); obs = t_ev <= fu
  y = ifelse(obs, t_ev, NA); yL = ifelse(obs, NA, fu); yR = ifelse(obs, NA, Inf)
  ic = which(obs)[1:10]                         # 10 progressions seen only at 3-monthly scans
  y[ic] = NA; yL[ic] = 3 * floor(t_ev[ic] / 3); yR[ic] = yL[ic] + 3
  des$add_all_subject_responses(ys = y, y_Ls = yL, y_Rs = yR)
  des$has_general_censoring()   # TRUE
  km = InferenceSurvivalKMDiff$new(des); km$set_seed(1)
  rm = InferenceSurvivalRestrictedMeanDiff$new(des, tau = 18); rm$set_seed(1)
  print(tryCatch(km$compute_ci(procedure = edi_wald()), error = conditionMessage))
  print(tryCatch(rm$compute_pval(procedure = edi_wald()), error = conditionMessage))
  ```
- Workaround used, if any: `compute_ci(procedure = edi_bootstrap(B = 199, type = "percentile"))`, as the error says. RMST's `edi_wald(se = edi_jackknife())` also works.

### F4: The "Censored Survival Outcomes" article says the Bayesian bootstrap is refused with an error for the median and RMST classes on interval-censored data, but both run it (as their help pages say)
- Kind: false docs
- Expected (and where the docs say so: help topic or vignette + section): article "Censored Survival Outcomes", section "Median and restricted mean survival differences", list "Other differences from right-censored data": "**The Bayesian bootstrap is refused**, with an error, because the Turnbull fit (`interval::icfit()`) takes no weights. Use the ordinary bootstrap." The help pages say otherwise: `?InferenceSurvivalKMDiff` "The Bayesian bootstrap ... refits the case-weighted Turnbull NPMLE on each Dirichlet draw for left- or interval-censored data", and `?InferenceSurvivalRestrictedMeanDiff` says the same.
- Observed: both return a finite interval, with no error or warning:
  ```
  95% CI for the treatment effect: [1.913, 12.22]
  procedure: edi_bootstrap(type = "percentile", B = 99, ..., weights = "bayesian", ...)
  95% CI for the treatment effect: [1.689, 6.718]
  ```
  (`InferenceSurvivalLogRank` does refuse it, which matches its help page.)
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  suppressMessages(library(EDI))
  set.seed(20261219); n = 80
  X = data.frame(age = round(rnorm(n, 62, 9)), ecog = sample(0:2, n, TRUE, prob = c(.4, .4, .2)))
  des = DesignFixediBCRD$new(n = n, response_type = "survival", verbose = FALSE, seed = 11)
  des$add_all_subjects_to_experiment(X); des$assign_w_to_all_subjects(); w = des$get_w()
  t_ev = round(rweibull(n, 1.3, 10 * exp(0.6 * w - 0.02 * (X$age - 62) - 0.3 * X$ecog)), 1) + 0.1
  fu = round(24 - runif(n, 0, 12), 1); obs = t_ev <= fu
  y = ifelse(obs, t_ev, NA); yL = ifelse(obs, NA, fu); yR = ifelse(obs, NA, Inf)
  ic = which(obs)[1:10]                         # 10 progressions seen only at 3-monthly scans
  y[ic] = NA; yL[ic] = 3 * floor(t_ev[ic] / 3); yR[ic] = yL[ic] + 3
  des$add_all_subject_responses(ys = y, y_Ls = yL, y_Rs = yR)
  des$has_general_censoring()   # TRUE
  km = InferenceSurvivalKMDiff$new(des); km$set_seed(1)
  rm = InferenceSurvivalRestrictedMeanDiff$new(des, tau = 18); rm$set_seed(1)
  print(km$compute_ci(procedure = edi_bootstrap(B = 99, type = "percentile", weights = "bayesian")))
  print(rm$compute_ci(procedure = edi_bootstrap(B = 99, type = "percentile", weights = "bayesian")))
  ```
- Workaround used, if any: none needed. I relied on the help pages.

### F5: On `DesignFixediBCRD`, `edi_jackknife()` reports `unit = "block"` while it actually deletes one subject at a time, and an explicit `unit = "observation"` returns NA with a message calling the design a "blocking design"
- Kind: inconsistency
- Expected (and where the docs say so: help topic or vignette + section): `?edi_wald`, argument `unit`: "‘"block"’ / ‘"observation_within_block"’ need a blocking design ... and left out of ‘get_supported_values("jackknife", "unit")’"; "On a blocking design whose blocks hold more than one subject, the unit-level units give an ‘NA’ SE". `?DesignFixediBCRD` describes complete randomization (its single implicit block is an implementation detail "so that shared blocking/matching machinery ... treats the whole sample as one block"). On a completely randomized design I expected the leave-one-out jackknife to be `unit = "observation"`, and "block" not to be offered.
- Observed: `get_supported_values("jackknife", "unit")` gives `"observation" "block" "observation_within_block"`. `compute_se(edi_jackknife())` gives 0.3221, labelled `edi_jackknife(unit = "block")`. That equals my hand leave-one-subject-out jackknife SE (0.3221128); leaving out the one block would leave no data. `compute_se(edi_jackknife(unit = "observation"))` gives `NA` with: "InferenceSurvivalCoxPHRegr: jackknife returned NA (reason: jackknife_block_size_gt_one_not_supported). Deletion unit "observation" is not supported on this blocking design because its blocks hold more than one subject; use unit = "block" (leave-one-block-out)." The same `unit = "block"` label appears on `edi_wald(se = edi_jackknife())` for RMST and on the interval-censored Cox jackknife.
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  suppressMessages(library(EDI))
  set.seed(20261219); n = 80
  X = data.frame(age = round(rnorm(n, 62, 9)), ecog = sample(0:2, n, TRUE, prob = c(.4, .4, .2)))
  des = DesignFixediBCRD$new(n = n, response_type = "survival", verbose = FALSE, seed = 11)
  des$add_all_subjects_to_experiment(X); des$assign_w_to_all_subjects(); w = des$get_w()
  t_ev = round(rweibull(n, 1.3, 10 * exp(0.6 * w - 0.02 * (X$age - 62) - 0.3 * X$ecog)), 1) + 0.1
  fu = round(24 - runif(n, 0, 12), 1); obs = t_ev <= fu
  y = ifelse(obs, t_ev, NA); yL = ifelse(obs, NA, fu); yR = ifelse(obs, NA, Inf)
  ic = which(obs)[1:10]                         # 10 progressions seen only at 3-monthly scans
  y[ic] = NA; yL[ic] = 3 * floor(t_ev[ic] / 3); yR[ic] = yL[ic] + 3
  des$add_all_subject_responses(ys = y, y_Ls = yL, y_Rs = yR)
  des$has_general_censoring()   # TRUE
  d2 = DesignFixediBCRD$new(n = n, response_type = "survival", verbose = FALSE, seed = 11)
  d2$add_all_subjects_to_experiment(X); d2$overwrite_all_subject_assignments(w)
  d2$add_all_subject_responses(ys = ifelse(obs, t_ev, NA), y_Ls = ifelse(obs, NA, fu), y_Rs = ifelse(obs, NA, Inf))
  cox = InferenceSurvivalCoxPHRegr$new(d2)
  print(cox$get_supported_values("jackknife", "unit"))
  print(cox$compute_se(procedure = edi_jackknife()))                     # labelled unit = "block"
  print(cox$compute_se(procedure = edi_jackknife(unit = "observation")))  # NA + warning about blocks
  library(survival); df = data.frame(time = ifelse(obs, t_ev, fu), dead = as.integer(obs), w, X)
  loo = sapply(1:n, function(i) coef(coxph(Surv(time, dead) ~ w + age + ecog, data = df[-i, ], ties = "breslow"))["w"])
  cat("hand leave-one-out jackknife SE:", sqrt((n - 1) / n * sum((loo - mean(loo))^2)), "\n")
  ```
- Workaround used, if any: use `edi_jackknife()` (auto). It gives the correct leave-one-out SE despite its label.

### F6: `?edi_wald` says every class outside the least-squares and GLM tiers resolves `se = "auto"` to its own SE and refuses sandwich types, but Cox and Weibull resolve `edi_wald()` to HC1 and accept HC0/HC1
- Kind: inconsistency
- Expected (and where the docs say so: help topic or vignette + section): `?edi_wald`, argument `se`, bullet `"auto"`: after listing the tier-1 and tier-2 classes, "Every other class resolves to its own SE (‘"class_default"’) until a robust type for it ships (planned for EDI v1.1.0 ...)". Same argument, later: "The sandwich types (‘"classical"’, HC, CR) are supported per class, in tiers: tier 1 on ... tier 2 on ... Other classes refuse them with the registry's reason." The class pages (`?InferenceSurvivalCoxPHRegr` / `?InferenceSurvivalWeibullRegr`, "Wald standard errors") instead describe a tier 3 with HC0/HC1 and `se = "auto"` giving "HC1". The two pages contradict each other.
- Observed: `compute_ci(procedure = edi_wald())` on Cox gives `[-1.703, -0.4898]` with `procedure: edi_wald(se = "HC1", df = "normal", ...)`, not `coxph`'s model-based `[-1.6737, -0.5188]`; on Weibull it gives `edi_wald(se = "HC1", ...)`. The class pages are what happens. Someone reading only `?edi_wald` expects the default Wald interval to equal `confint(coxph())`, and on these data it does not (the HC0 value does equal `coxph(robust = TRUE)` exactly).
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  suppressMessages({library(EDI); library(survival)})
  set.seed(20261219); n = 80
  X = data.frame(age = round(rnorm(n, 62, 9)), ecog = sample(0:2, n, TRUE, prob = c(.4, .4, .2)))
  des = DesignFixediBCRD$new(n = n, response_type = "survival", verbose = FALSE, seed = 11)
  des$add_all_subjects_to_experiment(X); des$assign_w_to_all_subjects(); w = des$get_w()
  t_ev = round(rweibull(n, 1.3, 10 * exp(0.6 * w - 0.02 * (X$age - 62) - 0.3 * X$ecog)), 1) + 0.1
  fu = round(24 - runif(n, 0, 12), 1); obs = t_ev <= fu
  des$add_all_subject_responses(ys = ifelse(obs, t_ev, NA), y_Ls = ifelse(obs, NA, fu), y_Rs = ifelse(obs, NA, Inf))
  cox = InferenceSurvivalCoxPHRegr$new(des); wb = InferenceSurvivalWeibullRegr$new(des)
  print(cox$compute_ci(procedure = edi_wald()))   # ?edi_wald: "Every other class resolves to its own SE"
  print(wb$compute_ci(procedure = edi_wald()))
  df = data.frame(time = ifelse(obs, t_ev, fu), dead = as.integer(obs), w, X)
  print(confint(coxph(Surv(time, dead) ~ w + age + ecog, data = df, ties = "breslow"))["w", ])
  ```
- Workaround used, if any: pass `edi_wald(se = "class_default")` to get the `coxph`/`survreg` model-based Wald results.

