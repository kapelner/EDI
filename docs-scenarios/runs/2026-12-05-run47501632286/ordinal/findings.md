# Findings (ordinal, run 2026-12-05)

### F1: `InferenceOrdinalKKCondAdjCatLogitRegr` conditions on matched pair × cut, not on the matched pair as its help page says, so it estimates a different (and much less informative) model than documented.
- Kind: false docs
- Expected (and where the docs say so: help topic or vignette + section): ?InferenceOrdinalKKCondAdjCatLogitRegr, Description: the model is `alpha_j + beta_T W_i + X_i'gamma` with cut-specific intercepts alpha_j, and "the matched-pair identity becomes the conditioning stratum, so the pair's shared nuisance intercept is conditioned out exactly as in a single binary conditional-logit KK model". That is `clogit(yb ~ w + x + factor(cut) + strata(pair))` on the stacked expansion.
- Observed: EDI's estimate equals, to every printed digit, a conditional logit with strata = pair × cut (a separate nuisance intercept per pair and per cut, no common alpha_j), and not the documented pair-stratum fit. On the scenario data (KK14, n = 90, 42 pairs): EDI 0.09043 (SE 0.48364) = clogit strata(pair:cut) 0.09043 (SE 0.48364); clogit strata(pair) + factor(cut) gives -0.28739 (SE 0.31321). In the repro (true effect +0.8): the pair×cut fit with both covariates diverges (clogit -35.3, not converged), EDI warns `dropped covariate(s) column 3 and refit ...` and reports -0.6520 = clogit(w + x1, strata pair×cut) -0.651965. The documented pair-stratum fit gives +0.5619. Only pairs whose two members border the same cut carry information, so the SE is about 50% larger and the sign can flip.
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  library(EDI); library(survival)
  set.seed(1)
  n = 80
  X = data.frame(x1 = rnorm(n), x2 = rnorm(n))
  des = DesignSeqOneByOneKK14$new(n = n, response_type = "ordinal")
  for (i in 1:n) {
    w = des$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
    des$add_one_subject_response(i, 1L + sum(runif(1) > plogis(c(-1, 0, 1, 2) - 0.8 * w - X$x1[i])))
  }
  y = des$get_y(); w = des$get_w(); cl = des$get_matching_cluster_ids()
  # stacked adjacent-category expansion: Y = j contributes (cut j-1, yb = 1) and (cut j, yb = 0)
  ex = do.call(rbind, lapply(seq_len(n), function(i) rbind(
    if (y[i] > 1) data.frame(w = w[i], x1 = X$x1[i], x2 = X$x2[i], cl = cl[i], cut = y[i] - 1, yb = 1),
    if (y[i] < 5) data.frame(w = w[i], x1 = X$x1[i], x2 = X$x2[i], cl = cl[i], cut = y[i], yb = 0))))
  inf = InferenceOrdinalKKCondAdjCatLogitRegr$new(des)
  inf$compute_estimate()                                                                   # -0.6520 (+ covariate-dropped warning)
  coef(clogit(yb ~ w + x1 + strata(interaction(cl, cut)), data = ex))["w"]                 # -0.6520  (pair x cut strata)
  coef(clogit(yb ~ w + x1 + x2 + factor(cut) + strata(cl), data = ex))["w"]                # +0.5619  (documented: pair strata)
  ```
- Workaround used, if any: none inside EDI; fit the documented pair-stratum model with `survival::clogit` and `get_matching_cluster_ids()`. Either the docs should say strata = pair × cut (and that alpha_j is not estimated), or the fit should use the pair as stratum.

### F2: `InferenceOrdinalKKCondAdjCatLogitRegr` with `model_formula = ~ 1` returns an NA estimate, CI and p-value with no warning, although the treatment-only model is estimable.
- Kind: silent NA
- Expected (and where the docs say so: help topic or vignette + section): ?InferenceOrdinalKKCondAdjCatLogitRegr `$new()`: `model_formula` is "Optional formula for covariate adjustment", so `~ 1` (no adjustment) should fit the treatment-only model. The sibling KK classes (KKCLMM, KKGLMM, KKGEE) and InferenceOrdinalPropOddsRegr all return a finite estimate with `~ 1` on the same design. The same conditional fit done with `survival::clogit(yb ~ w + strata(interaction(pair, cut)))` gives a finite -0.693.
- Observed: `compute_estimate()` returns `NA`, `compute_asymp_confidence_interval()` returns `NA NA`, `compute_asymp_two_sided_pval()` returns `NA`. No warning or message (even with `verbose = TRUE`). `is_nonestimable()` is TRUE with reason `"ordinal_cond_clogit_fit_unavailable"`. On the scenario data, `~ age` gives a finite 0.139, so only the zero-covariate case fails.
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  library(EDI)
  set.seed(1)
  n = 80
  X = data.frame(x1 = rnorm(n), x2 = rnorm(n))
  des = DesignSeqOneByOneKK14$new(n = n, response_type = "ordinal")
  for (i in 1:n) {
    w = des$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
    des$add_one_subject_response(i, 1L + sum(runif(1) > plogis(c(-1, 0, 1, 2) - 0.8 * w - X$x1[i])))
  }
  inf0 = InferenceOrdinalKKCondAdjCatLogitRegr$new(des, model_formula = ~ 1)
  inf0$compute_estimate()                 # NA, no warning
  inf0$compute_asymp_confidence_interval() # NA NA
  inf0$get_nonestimable_reason()          # "ordinal_cond_clogit_fit_unavailable"
  InferenceOrdinalKKCLMM$new(des, model_formula = ~ 1)$compute_estimate()  # finite
  ```
- Workaround used, if any: keep at least one covariate in the formula.

### F3: On `InferenceOrdinalKKGLMM`, `set_testing_type("lik_ratio")` is accepted and `get_testing_type()` reports "lik_ratio", but `compute_asymp_two_sided_pval()` / `compute_asymp_confidence_interval()` still return the Wald results; `supports("lik_ratio")` also says FALSE although the LR methods work.
- Kind: inconsistency
- Expected (and where the docs say so: help topic or vignette + section): ?InferenceAsympLik `$set_testing_type()`: "Sets the asymptotic testing method used by p-values and CIs". ?InferenceOrdinalKKGLMM Description: likelihood-ratio, score, Wald and gradient tests "are available when use_rcpp = TRUE". On InferenceOrdinalPropOddsRegr, `set_testing_type("lik_ratio")` switches `compute_asymp_two_sided_pval()` to the LR p-value. On KKGLMM the setter should either switch the asymp methods or reject the value, as the Wald-only KK classes do ("does not support testing_type ... Supported values are: wald").
- Observed: (repro) Wald p 0.09919678. After `set_testing_type("lik_ratio")`, `get_testing_type()` is "lik_ratio" but `compute_asymp_two_sided_pval()` still gives 0.09919678 and the CI is still the Wald (-0.1289, 1.4945). `compute_lik_ratio_two_sided_pval()` gives 0.09744563 and the LR CI is (-0.1243, 1.5076). The PO class on the same design gives LR p 0.09744281. `get_supported_testing_types()` lists wald/score/gradient/lik_ratio/lik_ratio_bartlett_approx, but `supports("lik_ratio")` is FALSE. On the scenario data, `compute_lik_ratio_two_sided_pval()` (0.3547794) and the LR CI (-1.109858, 0.395048) match `ordinal::clm` LR/profile (0.3547794; -1.109863, 0.395049), so the LR machinery is correct. Only the dispatch and capability report are wrong.
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  library(EDI)
  set.seed(1)
  n = 80
  X = data.frame(x1 = rnorm(n), x2 = rnorm(n))
  des = DesignSeqOneByOneKK14$new(n = n, response_type = "ordinal")
  for (i in 1:n) {
    w = des$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
    des$add_one_subject_response(i, 1L + sum(runif(1) > plogis(c(-1, 0, 1, 2) - 0.8 * w - X$x1[i])))
  }
  inf = InferenceOrdinalKKGLMM$new(des)
  inf$compute_asymp_two_sided_pval()        # 0.09919678 (Wald)
  inf$set_testing_type("lik_ratio"); inf$get_testing_type()   # "lik_ratio"
  inf$compute_asymp_two_sided_pval()        # 0.09919678 -- still Wald
  inf$compute_lik_ratio_two_sided_pval()    # 0.09744563
  inf$supports("lik_ratio")                 # FALSE
  po = InferenceOrdinalPropOddsRegr$new(des); po$set_testing_type("lik_ratio"); po$compute_asymp_two_sided_pval()  # 0.09744281
  ```
- Workaround used, if any: call `compute_lik_ratio_two_sided_pval()` / `compute_lik_ratio_confidence_interval()` (and the score/gradient equivalents) directly.

### F4: `InferenceOrdinalKKGLMM$new(use_rcpp = FALSE)`, documented as fitting by `glmmTMB`'s Laplace approximation, always gives an NA estimate with the installed glmmTMB, because it calls `glmmTMB::cumulative`, which glmmTMB does not export.
- Kind: documented option fails
- Expected (and where the docs say so: help topic or vignette + section): ?InferenceOrdinalKKGLMM Description and `$new()`: with `use_rcpp = FALSE` the random intercept is integrated "by glmmTMB's Laplace approximation", and only the likelihood tests are disabled.
- Observed: `compute_estimate()` returns `NA`, `get_nonestimable_reason()` is `"kk_glmm_fit_failed"`, and the console gets repeated lines `GLMM FIT ERROR: 'cumulative' is not an exported object from 'namespace:glmmTMB'` (4 times in the repro, 17 times in the scenario script, which also called the CI and p). No R warning is raised. glmmTMB 1.1.15.2 is installed. With `use_rcpp = FALSE`, InferenceOrdinalKKCLMM (the `ordinal::clmm` path) works on the same design.
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  library(EDI)
  set.seed(1)
  n = 80
  X = data.frame(x1 = rnorm(n), x2 = rnorm(n))
  des = DesignSeqOneByOneKK14$new(n = n, response_type = "ordinal")
  for (i in 1:n) {
    w = des$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
    des$add_one_subject_response(i, 1L + sum(runif(1) > plogis(c(-1, 0, 1, 2) - 0.8 * w - X$x1[i])))
  }
  inf2 = InferenceOrdinalKKGLMM$new(des, use_rcpp = FALSE)
  inf2$compute_estimate()          # NA, prints "GLMM FIT ERROR: 'cumulative' is not an exported object from 'namespace:glmmTMB'"
  inf2$get_nonestimable_reason()   # "kk_glmm_fit_failed"
  packageVersion("glmmTMB")        # 1.1.15.2
  ```
- Workaround used, if any: keep `use_rcpp = TRUE`, or use `InferenceOrdinalKKCLMM$new(use_rcpp = FALSE)` (the `ordinal::clmm` path).

### F5: `compute_asymp_two_sided_pval(delta = 0.2)` on `InferenceOrdinalKKCLMM` and `InferenceOrdinalKKGEE` stops with the bare message "TO-DO".
- Kind: useless message
- Expected (and where the docs say so: help topic or vignette + section): ?InferenceAbstractKKOrdinalCLMM `$compute_asymp_two_sided_pval()`, `delta`: "only 0 is supported, and a nonzero value returns NA (or errors when assertions are enabled)". So NA is expected, or an error that says only delta = 0 is supported, as `compute_rand_two_sided_pval(delta = 0.5)` on the same object does ("tests only delta = 0: there is no sharp null ..."). ?InferenceOrdinalKKGEE says nothing about delta. InferenceOrdinalKKGLMM accepts delta = 0.2 and returns a p-value.
- Observed: `Error in c1$compute_asymp_two_sided_pval(delta = 0.2) : TO-DO` (KKCLMM). The same `TO-DO` error comes from KKGEE.
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  library(EDI)
  set.seed(1)
  n = 80
  X = data.frame(x1 = rnorm(n), x2 = rnorm(n))
  des = DesignSeqOneByOneKK14$new(n = n, response_type = "ordinal")
  for (i in 1:n) {
    w = des$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
    des$add_one_subject_response(i, 1L + sum(runif(1) > plogis(c(-1, 0, 1, 2) - 0.8 * w - X$x1[i])))
  }
  c1 = InferenceOrdinalKKCLMM$new(des); c1$compute_estimate()
  try(c1$compute_asymp_two_sided_pval(delta = 0.2))   # Error: TO-DO
  g1 = InferenceOrdinalKKGEE$new(des); g1$compute_estimate()
  try(g1$compute_asymp_two_sided_pval(delta = 0.2))   # Error: TO-DO
  ```
- Workaround used, if any: test a shifted null by checking whether `delta` lies inside the Wald CI.

