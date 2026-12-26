# Findings: ordinal (EDI 1.0.7)

### F1: ?InferenceOrdinalContRatioRegr says the model is fit by conditional logistic regression on the stacked data, but the estimate is the unconditional stacked-binary ML estimate (glm with a cut factor / VGAM::cratio), not the conditional-logit one.
- Kind: false docs
- Expected (and where the docs say so: help topic or vignette + section): ?InferenceOrdinalContRatioRegr, Description: "a conditional (stratified) continuation-ratio logit model ... Fitting proceeds by `expand_continuation_ratio_data_cpp`'s stacked-binary expansion followed by conditional logistic regression on the expanded data." Conditional logistic regression on that expansion (strata = cut) is `survival::clogit(cont ~ w + x + strata(cut))`, so the estimate should match it.
- Observed: EDI estimate -1.393833 (class SE 0.3715501). `glm(cont ~ factor(cut) + w + ..., binomial)` on the stacked data: -1.393833 (SE 0.3715483). `VGAM::vglm(cratio(parallel = TRUE))`: -1.3938. `survival::clogit(... + strata(cut))`: -1.362956 (SE 0.3669688). EDI matches the unconditional ML fit (the usual continuation-ratio MLE with free cut intercepts) to 7 digits and differs from the conditional-logit fit in the second digit. The numbers are fine, but the description sends a user who cross-checks with clogit to a mismatch.
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  suppressPackageStartupMessages({library(EDI); library(survival)})
  set.seed(2026); n = 90
  X = data.frame(base_pain = round(rnorm(n, 5, 2), 1), age = round(runif(n, 25, 75)), female = rbinom(n, 1, 0.5))
  des = DesignFixedBernoulli$new(response_type = "ordinal", prob_T = 0.6, seed = 11)
  des$add_all_subjects_to_experiment(X); des$assign_w_to_all_subjects(); w = des$get_w()
  lat = -1 * w + 0.35 * (X$base_pain - 5) + 0.01 * (X$age - 50) + rlogis(n)
  y = as.integer(cut(lat, c(-Inf, -1.2, -0.1, 1.0, 2.2, Inf))); y[w == 1 & y == 5] = 4L
  des$add_all_subject_responses(y)
  inf = InferenceOrdinalContRatioRegr$new(des)
  print(c(EDI = inf$compute_estimate()))
  st = do.call(rbind, lapply(1:4, function(j) { k = y >= j
    data.frame(cut = j, cont = as.integer(y[k] > j), w = w[k], X[k, ]) }))
  print(c(glm_unconditional = unname(coef(glm(cont ~ factor(cut) + w + base_pain + age + female, binomial, data = st))["w"]),
          clogit_conditional = unname(coef(clogit(cont ~ w + base_pain + age + female + strata(cut), data = st))["w"])))
  ```
- Workaround used, if any: cross-checked against the stacked `glm` / `VGAM::cratio` instead.

### F2: The error for `edi_asymp(test = "lik_ratio_bartlett_exact")` tells the user to set `testing_type = "lik_ratio_bartlett_approx"`, an argument the 1.0.7 verbs do not have.
- Kind: false message
- Expected (and where the docs say so: help topic or vignette + section): ?edi_wald (procedure specs): the test is chosen with `edi_asymp(test = )`; ?Inference `get_supported_values()` says it "Replaces the 1.0.x `get_supported_testing_types()`". So the message should say `procedure = edi_asymp(test = "lik_ratio_bartlett_approx")`.
- Observed: `Error: InferenceOrdinalPropOddsRegr does not support the lik_ratio_bartlett_exact test: this class has no exact (closed-form) Bartlett correction factor (supports_bartlett_likelihood_ratio_exact() is FALSE), so there is no exact Bartlett-corrected test to compute; see get_supported_values("asymp", "test") for the types this class runs. Use testing_type = "lik_ratio_bartlett_approx" (supported here) instead. (unsupported procedure, reason "...")`. No verb takes `testing_type` (`compute_pval(testing_type = "lik_ratio_bartlett_approx")` would be an unused argument). The message also repeats its whole reason text a second time inside `reason "..."`.
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  library(EDI)
  set.seed(1); n = 60
  des = DesignFixedBernoulli$new(response_type = "ordinal")
  des$add_all_subjects_to_experiment(data.frame(x = rnorm(n)))
  des$assign_w_to_all_subjects()
  des$add_all_subject_responses(sample(1:4, n, replace = TRUE))
  inf = InferenceOrdinalPropOddsRegr$new(des)
  try(inf$compute_pval(procedure = edi_asymp(test = "lik_ratio_bartlett_exact")))
  try(inf$compute_pval(testing_type = "lik_ratio_bartlett_approx"))   # what the message suggests
  ```
- Workaround used, if any: `edi_asymp(test = "lik_ratio_bartlett_approx")`.

### F3: Under quasi-complete separation (every treated patient in the lowest level), `InferenceOrdinalAdjCatLogitRegr`, `InferenceOrdinalContRatioRegr` and `InferenceOrdinalPartialProportionalOddsRegr` return a huge estimate with a narrow finite Wald CI and p = 0, with no warning and `is_nonestimable() == FALSE`; the PO, cloglog, probit and cauchit classes on the same data warn and return NA.
- Kind: inconsistency
- Expected (and where the docs say so: help topic or vignette + section): ?Inference "Perfect predictors among the covariates": "Separation ... can happen by chance, so it is never handled here: classes warn about it but keep the covariates." The cumulative-link classes do this (`edi_logistic_separation_warning`, Wald CI/p NA with reason `ordinal_cumulative_separation`, `is_nonestimable() = TRUE`). The adjacent-category, continuation-ratio and partial-PO classes should warn too, and should not report a Wald CI/p for an MLE that does not exist. PPO with `nonparallel = character(0)` is documented (?InferenceOrdinalPartialProportionalOddsRegr, Description) to use the same fast full-PO solver as the PO class, yet it does not flag what the PO class flags.
- Observed (n = 90, 38 treated all in level 1, control in levels 2-5):
  ```
  InferenceOrdinalPropOddsRegr        est    -66.287  ci [NA, NA]            p NA  nonestimable TRUE   warnings: edi_logistic_separation_warning,edi_wald_unavailable_warning
  InferenceOrdinalAdjCatLogitRegr     est    -49.269  ci [-49.972, -48.566]  p 0   nonestimable FALSE  warnings: (none)
  InferenceOrdinalContRatioRegr       est    -41.888  ci [-42.330, -41.445]  p 0   nonestimable FALSE  warnings: (none)
  InferenceOrdinalCloglogRegr         est    -35.769  ci [NA, NA]            p NA  nonestimable TRUE   warnings: ...separation...
  InferenceOrdinalOrderedProbitRegr   est    -16.047  ci [NA, NA]            p NA  nonestimable TRUE   warnings: ...separation...
  InferenceOrdinalCauchitRegr         est -9.46e+09   ci [NA, NA]            p NA  nonestimable TRUE   warnings: ...separation...
  InferenceOrdinalPartialProportionalOddsRegr est -35.318 ci [-35.782, -34.854] p 0 nonestimable FALSE warnings: (none)
  ```
  The same happens on the trial data with covariates (AdjCat est -69.24, CI [-71.43, -67.05], no warning). A user reporting the AdjCat or CR result would give a "significant" odds ratio of exp(-49) with a ±0.7 interval.
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  library(EDI)
  set.seed(3); n = 90
  X = data.frame(x = rnorm(n))
  des = DesignFixedBernoulli$new(response_type = "ordinal", seed = 5)
  des$add_all_subjects_to_experiment(X); des$assign_w_to_all_subjects(); w = des$get_w()
  y = ifelse(w == 1, 1L, sample(2:5, n, replace = TRUE))   # every treated patient in the lowest level
  des$add_all_subject_responses(y)
  for (cl in c("InferenceOrdinalPropOddsRegr", "InferenceOrdinalAdjCatLogitRegr", "InferenceOrdinalContRatioRegr",
               "InferenceOrdinalCloglogRegr", "InferenceOrdinalOrderedProbitRegr", "InferenceOrdinalCauchitRegr",
               "InferenceOrdinalStereotypeLogitRegr", "InferenceOrdinalPartialProportionalOddsRegr")) {
    inf = get(cl)$new(des); ws = character(0)
    r = withCallingHandlers(list(est = inf$compute_estimate(), ci = inf$compute_ci(), p = inf$compute_pval()),
          warning = function(w) { ws <<- c(ws, class(w)[1]); invokeRestart("muffleWarning") })
    cat(sprintf("%-45s est %10.3f  ci [%9.3f, %9.3f]  p %.3g  nonestimable %s  warnings: %s\n", cl, r$est, r$ci[1], r$ci[2],
        r$p, inf$is_nonestimable(), paste(unique(ws), collapse = ",")))
  }
  ```
- Workaround used, if any: check `table(y, w)` yourself; use the PO class's LR p-value or a randomization test.

### F4: `compute_ci()` rejects an out-of-range `alpha` with a message whose "Legal values" range includes 1 and starts at 2.2e-308, contradicting the alpha = 1 message ("strictly between 0 and 1").
- Kind: false message
- Expected (and where the docs say so: help topic or vignette + section): ?Inference `compute_ci()`: alpha is the significance level of a `1 - alpha` interval; the alpha = 1 error says the legal values are "a number strictly between 0 and 1". All out-of-range values should state the same range. (Related to closed known finding ds-ordinal-44883784401-f7: the alpha = 1 message is fixed, the other ones are not.)
- Observed:
  ```
  invalid `alpha` = 1.   Legal values: a number strictly between 0 and 1.
  invalid `alpha` = 1.5. Element 1 is not <= 1 Legal values: a number in [2.225074e-308, 1].
  invalid `alpha` = 0.   Element 1 is not >= 2.22507e-308 Legal values: a number in [2.225074e-308, 1].
  invalid `alpha` = -0.1. Element 1 is not >= 2.22507e-308 Legal values: a number in [2.225074e-308, 1].
  ```
  The second form says 1 is legal (it is refused) and shows a machine constant instead of "0 (exclusive)"; it also lacks a full stop between the two sentences. `get_summary(alpha = 1.5)` prints column headers "-50% lower" / "-50% upper" and `alpha = 0` prints "100% lower", with the same note.
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  library(EDI)
  set.seed(1); n = 60
  des = DesignFixedBernoulli$new(response_type = "ordinal")
  des$add_all_subjects_to_experiment(data.frame(x = rnorm(n)))
  des$assign_w_to_all_subjects()
  des$add_all_subject_responses(sample(1:4, n, replace = TRUE))
  inf = InferenceOrdinalPropOddsRegr$new(des)
  for (a in c(1, 1.5, 0, -0.1)) try(inf$compute_ci(alpha = a))
  inf$get_summary(alpha = 1.5)
  ```
- Workaround used, if any: none needed.

### F5: With every patient in the same category, `InferenceOrdinalGCompMeanDiff` returns estimate 0, `is_nonestimable() == FALSE` and an NA CI blamed on "sandwich_parts_unavailable"; the PO class on the same data (the GComp working model) returns NA with reason `ordinal_single_category`.
- Kind: inconsistency
- Expected (and where the docs say so: help topic or vignette + section): ?InferenceOrdinalGCompMeanDiff Description: the estimate is built on the proportional-odds working model fit by `fast_ordinal_regression_with_var_cpp`, the same fit as `InferenceOrdinalPropOddsRegr`. That class (after the fix of known finding ds-ordinal-44883784401-f8) marks a single-category response non-estimable with reason `ordinal_single_category`. GComp should say the same (or, if 0 is meant as the estimate, give a reason that names the actual cause).
- Observed:
  ```
  > inf$compute_estimate()            # GComp
  [1] 0
  > inf$compute_ci()
  95% CI for the treatment effect: [NA, NA]
  Warning: ... returned NA (reason: sandwich_parts_unavailable). The standard error it needs is unavailable for this fit ... For a resampling result call compute_ci(procedure = edi_bootstrap()) ...
  > inf$is_nonestimable(); inf$get_nonestimable_reason()
  [1] FALSE
  NULL
  > InferenceOrdinalPropOddsRegr$new(des)$compute_estimate()   # same data
  [1] NA   (reason "ordinal_single_category")
  ```
  Following the warning's advice gives `compute_ci(procedure = edi_bootstrap())` = NA ("bootstrap_degenerate_confidence_interval") and `compute_pval(procedure = edi_bootstrap())` = 1. On the trial covariates (base_pain, age, female; `a6.R` in this folder, `rep(3L, 90)`) the GComp fit also leaked the bare base-R warning "non-empty data for zero-extent matrix" (not seen with the single covariate of the repro).
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  library(EDI)
  set.seed(1); n = 60
  des = DesignFixedBernoulli$new(response_type = "ordinal")
  des$add_all_subjects_to_experiment(data.frame(x = rnorm(n)))
  des$assign_w_to_all_subjects()
  des$add_all_subject_responses(rep(2L, n))
  inf = InferenceOrdinalGCompMeanDiff$new(des)
  print(inf$compute_estimate()); print(inf$compute_ci())
  print(inf$is_nonestimable()); print(inf$get_nonestimable_reason())
  inf2 = InferenceOrdinalPropOddsRegr$new(des); print(suppressWarnings(inf2$compute_estimate())); print(inf2$get_nonestimable_reason())
  ```
- Workaround used, if any: check `table(y)` before fitting.

### F6: Asking for an exact randomization test on a blocked design whose N_W is too large says "DesignFixedBlocking is not one" (of the eligible designs), although the same message lists "blocks ... with a fixed number treated" as eligible and exact enumeration does run on a small DesignFixedBlocking; the real reason (N_W ≈ 2.4e25 > 100,000) is not stated.
- Kind: useless message
- Expected (and where the docs say so: help topic or vignette + section): ?edi_wald `enumeration`: "`"exact"` on a design that cannot be listed, or with N_W above 100,000 (or above `max_N_W_exact_enumeration`, if that is larger), is refused." The refusal should say which condition failed and give N_W, as the parametric-bootstrap `B` refusal does.
- Observed: `Error : InferenceOrdinalPropOddsRegr does not support an exact randomization test: edi_randomization(enumeration = "exact") needs a design whose assignments are equally likely and can be listed (complete randomization, a fair Bernoulli design, blocks or clusters with a fixed number treated, matched pairs) with at most N_W = 100,000 assignments; DesignFixedBlocking is not one. (unsupported procedure, reason "randomization_enumeration_not_available")`. On a 3-site × 4-patient DesignFixedBlocking (N_W = 216) the same call works (`r = 215`, exact), and on an 18-cluster DesignFixedCluster (N_W = 48,620) it works too, so the design class is eligible; only the size is not.
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  suppressPackageStartupMessages(library(EDI))
  set.seed(5)
  Xb = data.frame(site = rep(1:3, c(20, 30, 40)), x = rnorm(90))
  desb = DesignFixedBlocking$new(strata_cols = "site", response_type = "ordinal", seed = 9, equal_block_sizes = FALSE)
  desb$add_all_subjects_to_experiment(Xb); desb$assign_w_to_all_subjects()
  desb$add_all_subject_responses(sample(1:5, 90, replace = TRUE))
  try(InferenceOrdinalPropOddsRegr$new(desb)$compute_pval(procedure = edi_randomization(enumeration = "exact")))
  # small blocked design: works
  Xs = data.frame(site = rep(1:3, each = 4), x = rnorm(12))
  dss = DesignFixedBlocking$new(strata_cols = "site", response_type = "ordinal", seed = 9)
  dss$add_all_subjects_to_experiment(Xs); dss$assign_w_to_all_subjects()
  dss$add_all_subject_responses(c(1L,2L,3L,4L, 2L,2L,3L,5L, 1L,3L,4L,4L))
  InferenceOrdinalPropOddsRegr$new(dss, model_formula = ~ 1)$compute_pval(procedure = edi_randomization(enumeration = "exact"))
  ```
- Workaround used, if any: Monte Carlo randomization (`edi_randomization(r = 999)`).
