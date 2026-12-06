### F1: `InferencePropKKGLMM` with `testing_type = "score"` gives results that depend on call order: computing the CI first returns a half-score, half-Wald interval with no warning, and every later score p-value on that object is `NA`
- Kind: silent NA
- Expected (and where the docs say so: help topic or vignette + section): `?InferencePropKKGLMM` (Description): "likelihood-ratio, score, and Wald tests are all available when the model converges". `?InferenceAsympLik` (`compute_asymp_confidence_interval`): score intervals "are obtained by inverting the corresponding test". The same object and data should give the same p-value whether or not a CI was computed first. If the inversion fails, the class should warn (it does warn, `edi_lik_test_wald_fallback`, when the p-value is computed first).
- Observed (exact output, including the exact message text): on the same data (120 subjects, KK14 design, 9 exact 0s and 10 exact 1s):
  - Order A (p-value, then CI, then p-value): p = 0.4634278431. CI = (-0.460601907, 1.009869397), which is the Wald CI, with the warning "InferencePropKKGLMM: the score confidence interval could not be obtained by test inversion (the inverted interval is implausibly wide), so the returned interval is the Wald interval, NOT a score interval. ..." Then p = 0.4634278431 again.
  - Order B (CI first, on a fresh object): CI = (-0.4546783776, 1.0098693972) with **no warning**. The lower bound is score-inverted, but the upper bound is exactly the Wald upper bound 1.009869397. The next `compute_asymp_two_sided_pval()` returns `NA` with "InferencePropKKGLMM: the score test is unavailable (NA) although the Wald result is finite. Reason: no error message was recorded (the null-restricted refit, score, or log-likelihood evaluation returned a non-finite or unusable value). ..."
  - After order B, score p-values at other `delta` values (0, 0.2, 0.5) are also `NA`. On a fresh object, the same deltas give finite p-values (for example 0.4634 at delta = 0). After `set_information_preference("observed")` or `"auto"`, even the CI is `c(NA, NA)`.
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  suppressPackageStartupMessages(library(EDI)); set_num_cores(2)
  set.seed(7); n = 120
  X = data.frame(age = round(runif(n, 20, 70)), female = rbinom(n, 1, 0.5), sleep = round(rnorm(n, 7, 1), 1))
  des = DesignSeqOneByOneKK14$new(n = n, response_type = "proportion", verbose = FALSE, seed = 11)
  for (i in 1:n) {
    wi = des$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
    mu = plogis(-0.3 + 0.5 * wi - 0.04 * (X$age[i] - 45) + 0.3 * X$female[i])
    yi = rbeta(1, mu * 8, (1 - mu) * 8); u = runif(1)
    if (u < 0.06) yi = 0 else if (u > 0.94) yi = 1
    des$add_one_subject_response(i, yi)
  }
  # order A: p-value, then CI, then p-value -> 0.4634, Wald CI with warning, 0.4634
  a = InferencePropKKGLMM$new(des); a$set_testing_type("score")
  print(c(p = a$compute_asymp_two_sided_pval()), digits = 10)
  print(a$compute_asymp_confidence_interval(), digits = 10)
  print(c(p = a$compute_asymp_two_sided_pval()), digits = 10)
  # order B: CI first (no warning, upper bound = Wald upper bound), then p-value -> NA
  b = InferencePropKKGLMM$new(des); b$set_testing_type("score")
  print(b$compute_asymp_confidence_interval(), digits = 10)
  print(c(p = b$compute_asymp_two_sided_pval()), digits = 10)
  b$set_testing_type("wald"); print(b$compute_asymp_confidence_interval(), digits = 10)
  ```
- Workaround used, if any: compute the score p-value before the CI, or use a new object for each call. Wald and likelihood-ratio work.

### F2: `InferencePropKKGLMM` treats a fractional response as a full Bernoulli likelihood with no dispersion, so its SE equals `glm(binomial)`'s and is 1.86 times the quasi-binomial SE that `InferencePropFractionalLogit` uses on the same data
- Kind: inconsistency
- Expected (and where the docs say so: help topic or vignette + section): `?InferencePropFractionalLogit` (Description) says that for a fractional response the unscaled Bernoulli-based variance "systematically overstates Var(beta_T)", and scales it by an estimated quasi-binomial dispersion. `?InferencePropKKGLMM` presents the class as a proportion-response likelihood (`likelihood_tier = "full"`) with Wald, score and LR tests. It does not say that the [0, 1] response is fed into a Bernoulli likelihood with no dispersion adjustment. It also does not say what a "discordant pair-difference" means when y is a fraction.
- Observed (exact output, including the exact message text): on the F1 data, `InferencePropKKGLMM` gives estimate 0.2746337 and SE 0.3751271 (from `get_summary()`), so p = 0.4641. `glm(y ~ w + age + female + sleep, binomial)` gives estimate 0.2746337, SE 0.3751228, p = 0.4641 (identical up to the 5th digit of the SE). `glm(..., quasibinomial)` and `InferencePropFractionalLogit` on the same design give the same estimate with SE 0.2015 (dispersion 0.2885) and p = 0.1756 / 0.1729. The point estimate is exactly the ordinary logistic fit: the pair and random-intercept structure contributes nothing (`lme4::glmer` puts the random-intercept SD at 4e-05). The LR, gradient and Bartlett tests inherit the same unscaled likelihood: LR p = 0.4638. No warning is given.
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  suppressPackageStartupMessages(library(EDI)); set_num_cores(2)
  set.seed(7); n = 120
  X = data.frame(age = round(runif(n, 20, 70)), female = rbinom(n, 1, 0.5), sleep = round(rnorm(n, 7, 1), 1))
  des = DesignSeqOneByOneKK14$new(n = n, response_type = "proportion", verbose = FALSE, seed = 11)
  y = numeric(n)
  for (i in 1:n) {
    wi = des$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
    mu = plogis(-0.3 + 0.5 * wi - 0.04 * (X$age[i] - 45) + 0.3 * X$female[i])
    yi = rbeta(1, mu * 8, (1 - mu) * 8); u = runif(1)
    if (u < 0.06) yi = 0 else if (u > 0.94) yi = 1
    y[i] = yi; des$add_one_subject_response(i, yi)
  }
  df = data.frame(y = y, w = des$get_w(), X)
  g = InferencePropKKGLMM$new(des); g$get_summary()          # SE 0.3751, p 0.464
  print(coef(summary(suppressWarnings(glm(y ~ w + age + female + sleep, binomial, df))))["w", ])     # SE 0.3751
  print(coef(summary(glm(y ~ w + age + female + sleep, quasibinomial, df)))["w", ])                  # SE 0.2015
  fl = InferencePropFractionalLogit$new(des); fl$compute_asymp_two_sided_pval()                      # 0.173
  ```
- Workaround used, if any: use `InferencePropFractionalLogit` or `InferencePropKKGEE` (the sandwich SE agrees with `geepack::geeglm` to 3 digits) for KK proportion data.

### F3: The documented public method `compute_estimate_with_bootstrap_weights()` errors on every proportion class when you call it, and the message names an internal "Bayesian-bootstrap context" that no help page explains
- Kind: documented option fails
- Expected (and where the docs say so: help topic or vignette + section): `?InferencePropBetaRegr` lists `compute_estimate_with_bootstrap_weights(subject_or_block_weights, estimate_only = FALSE)` as a public method that "Refits the beta model with subject/block-level weights ... and returns the reweighted estimate". `?InferencePropQuantileRegr`, `?InferenceBayesianBootstrap` ("Recomputes the treatment estimate under Bayesian-bootstrap subject-... weights") and `?InferencePropKKQuantileRegrIVWC` ("uniform weights then reproduce the unweighted fit and its standard errors") describe it the same way. `vignette("notation-glossary")` points users to `subject_or_block_weights` on these methods "package-wide". None of them says the method can only be called from inside EDI's own resampling loop.
- Observed (exact output, including the exact message text): `inf$compute_estimate_with_bootstrap_weights(rep(1, n))` gives `Error: No Bayesian-bootstrap context is installed on this inference object.` for `InferencePropBetaRegr`, `InferencePropFractionalLogit`, `InferencePropQuantileRegr`, `InferencePropZeroOneInflatedBetaRegr`, `InferencePropGCompMeanDiff` and `InferencePropKKQuantileRegrIVWC`, even after `compute_estimate()`. No help page or vignette mentions a "Bayesian-bootstrap context" or how to install one, so the documented claims (uniform weights reproduce the fit, the beta squeeze is applied in weighted refits) cannot be checked.
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  suppressPackageStartupMessages(library(EDI)); set_num_cores(2)
  set.seed(1); n = 60
  des = DesignFixedBernoulli$new(n = n, response_type = "proportion", verbose = FALSE)
  des$add_all_subjects_to_experiment(data.frame(x = rnorm(n)))
  des$assign_w_to_all_subjects()
  des$add_all_subject_responses(rbeta(n, 2, 3))
  inf = InferencePropBetaRegr$new(des)
  inf$compute_estimate()
  inf$compute_estimate_with_bootstrap_weights(rep(1, n))
  # Error: No Bayesian-bootstrap context is installed on this inference object.
  ```
- Workaround used, if any: none. I used `compute_bayesian_bootstrap_confidence_interval()` and `approximate_bayesian_bootstrap_distribution_beta_hat_T()` instead, which do not let you choose the weights.

### F4: `InferencePropGCompMeanDiff` does not list `"wald"` in `capabilities()`, although its Wald (sandwich + delta-method) CI and p-value work, so `InferenceSuite$run_all_inference()` reports its CI and p-value as `NA` with status `"ok"` and no message
- Kind: silent NA
- Expected (and where the docs say so: help topic or vignette + section): `?InferencePropGCompMeanDiff` (Description): "Inference uses a Huber-White sandwich-robust covariance ... and the delta method ... to propagate that covariance onto the mean-difference scale". `compute_asymp_confidence_interval()` and `compute_asymp_two_sided_pval()` return finite values. `?InferenceSuite` (`run_all_inference`): one row per class with "estimate, SE, CI, p-value", and a failure "is caught and recorded as that class's `status`/`message`".
- Observed (exact output, including the exact message text): called directly, the class gives est 0.0983, CI (0.0276, 0.1691), p 0.00646. But `gc$supports("wald")` is `FALSE`, and `gc$capabilities()` is `"randomization_test" "nonparametric_bootstrap" "randomization_bootstrap" "randomization_bootstrap_ci" "bayesian_bootstrap" "jackknife"`. In `run_all_inference(methods = "wald", compute_conf_intervals = TRUE)` the GComp row is `method = NA, estimate = 0.09834679, se = 0.03610886, ci_a = NA, ci_b = NA, pval = NA, status = "ok", message = NA`. The same thing happens with `methods = c("wald", "score", "lik_ratio")` on the main data. The Beta row in the same call is complete. The row also gets no weight in the combined-evidence p-value, without any word.
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  suppressPackageStartupMessages(library(EDI)); set_num_cores(2)
  set.seed(2026); n = 150
  X = data.frame(age = round(runif(n, 20, 70)), female = rbinom(n, 1, 0.5))
  des = DesignFixedBernoulli$new(n = n, response_type = "proportion", verbose = FALSE)
  des$add_all_subjects_to_experiment(X); des$assign_w_to_all_subjects(); w = des$get_w()
  mu = plogis(-0.3 + 0.5 * w - 0.02 * (X$age - 45)); y = rbeta(n, mu * 8, (1 - mu) * 8)
  y[sample(n, 5)] = 0; y[sample(n, 8)] = 1
  des$add_all_subject_responses(y)
  gc = InferencePropGCompMeanDiff$new(des)
  print(c(est = gc$compute_estimate(), ci = gc$compute_asymp_confidence_interval(), p = gc$compute_asymp_two_sided_pval()))
  print(gc$supports("wald")); print(gc$capabilities())
  suite = InferenceSuite$new(des)
  res = suite$run_all_inference(screen = TRUE, plots = FALSE, classes = c("InferencePropGCompMeanDiff", "InferencePropBetaRegr"),
                                methods = "wald", compute_conf_intervals = TRUE)
  print(res$results_table[, c("inference_class", "method", "estimate", "se", "ci_a", "ci_b", "pval", "status", "message", "estimand")])
  ```
- Workaround used, if any: call `compute_asymp_confidence_interval()` / `compute_asymp_two_sided_pval()` on the GComp object directly.

### F5: `InferenceSuite` labels the conditional estimands of the beta, fractional-logit and zero-one-inflated beta classes as `"log_odds_ratio_marginal"` and pools them as one estimand, while each object's `get_estimand()` returns `"conditional"`
- Kind: inconsistency
- Expected (and where the docs say so: help topic or vignette + section): `?InferencePropZeroOneInflatedBetaRegr` (Description): the default coefficient is "*conditional on the response falling strictly inside (0, 1)*: it is not, and should not be read as, the effect on the unconditional mean". `?InferencePropBetaRegr` (Estimand): under the default `estimand = "conditional"` the coefficient is the conditional log-odds ratio; the marginal estimand is `"marginal_mean_diff"`. `?InferenceSuite` groups rows by `estimand` for the combined-evidence weights and the CI forest ("Same-Y does not mean same estimand, and that matters for interpretation"). The label should match what the object reports.
- Observed (exact output, including the exact message text): `get_estimand()` returns `"conditional"` for `InferencePropBetaRegr`, `InferencePropFractionalLogit` and `InferencePropZeroOneInflatedBetaRegr` (and also for `InferencePropGCompMeanDiff`, whose estimand is a marginal mean difference). In `results_table` all three regression classes get `estimand = "log_odds_ratio_marginal"` (printed "logodds marginal"), and the summary pools them: "Estimand: logodds marginal (7 inferences): p = 0.000328". On the main data these three "same estimand" rows estimate 0.263 (beta, after the squeeze), 0.360 (fractional logit) and 0.450 (ZOIB, interior-only), which are three different conditional quantities. The GComp row is labelled `"mean_difference"`, while its object says `"conditional"`.
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  suppressPackageStartupMessages(library(EDI)); set_num_cores(2)
  set.seed(2026); n = 150
  X = data.frame(age = round(runif(n, 20, 70)), female = rbinom(n, 1, 0.5))
  des = DesignFixedBernoulli$new(n = n, response_type = "proportion", verbose = FALSE)
  des$add_all_subjects_to_experiment(X); des$assign_w_to_all_subjects(); w = des$get_w()
  mu = plogis(-0.3 + 0.5 * w - 0.02 * (X$age - 45)); y = rbeta(n, mu * 8, (1 - mu) * 8)
  y[sample(n, 5)] = 0; y[sample(n, 8)] = 1
  des$add_all_subject_responses(y)
  cls = c("InferencePropBetaRegr", "InferencePropFractionalLogit", "InferencePropZeroOneInflatedBetaRegr", "InferencePropGCompMeanDiff")
  print(sapply(cls, function(k) get(k)$new(des)$get_estimand()))      # all "conditional"
  res = InferenceSuite$new(des)$run_all_inference(screen = TRUE, plots = FALSE, classes = cls, methods = "wald")
  print(res$results_table[, c("inference_class", "estimate", "estimand")])  # "log_odds_ratio_marginal" x3, "mean_difference"
  ```
- Workaround used, if any: read `get_estimand()` and the help page of each class, not the suite's `estimand` column. Use `combined_evidence_estimands` / `"custom"` weights if the pooling matters.

### F6: Under `estimand = "marginal_mean_diff"`, the parametric-bootstrap methods of `InferencePropBetaRegr` and `InferencePropZeroOneInflatedBetaRegr` return conditional log-odds-scale results, so the "CI" does not even contain the marginal estimate
- Kind: inconsistency
- Expected (and where the docs say so: help topic or vignette + section): `?InferencePropBetaRegr` (Estimand): under `"marginal_mean_diff"` "the reported quantity is instead the g-computation marginal mean difference", and "Standard errors under the marginal estimand use the delta method ... `testing_type` is restricted to `"wald"` whenever the estimand is non-conditional". `?InferenceParamBootstrap`: `compute_param_bootstrap_estimate()` returns `2 * theta_hat - mean(theta_hat_star)`, and the CI reflects quantiles "around the raw estimate". So under the marginal estimand these methods should either work on the mean-difference scale or refuse, as `set_estimand()` does for `testing_type = "lik_ratio"`.
- Observed (exact output, including the exact message text): with no warning or error:
  ```
  conditional estimate: 0.5592003
  conditional param-boot CI: 0.355135 0.7764947
  marginal estimate: 0.1367263  Wald CI: 0.08513354 0.1883192
  marginal param-boot estimate: 0.5682494          <- log-odds scale, not a mean difference
  marginal param-boot CI: 0.355135 0.7764947        <- identical to the conditional CI; excludes the estimate 0.137
  marginal param-boot p (delta = 0): 0.02
  marginal LR-boot p: 0.02
  ZOIB marginal estimate: 0.1367367
  ZOIB marginal param-boot CI: 0.3448533 0.7361835  <- excludes the estimate
  ```
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  suppressPackageStartupMessages(library(EDI)); set_num_cores(2)
  set.seed(2026); n = 150
  X = data.frame(age = round(runif(n, 20, 70)), female = rbinom(n, 1, 0.5))
  des = DesignFixedBernoulli$new(n = n, response_type = "proportion", verbose = FALSE)
  des$add_all_subjects_to_experiment(X); des$assign_w_to_all_subjects(); w = des$get_w()
  mu = plogis(-0.3 + 0.5 * w - 0.02 * (X$age - 45)); y = rbeta(n, mu * 8, (1 - mu) * 8)
  des$add_all_subject_responses(y)
  b = InferencePropBetaRegr$new(des)
  cat("conditional estimate:", b$compute_estimate(), "\n")
  b$set_seed(1); cat("conditional param-boot CI:", b$compute_param_bootstrap_confidence_interval(B = 99), "\n")
  b$set_estimand("marginal_mean_diff")
  cat("marginal estimate:", b$compute_estimate(), " Wald CI:", b$compute_asymp_confidence_interval(), "\n")
  b$set_seed(1); cat("marginal param-boot estimate:", b$compute_param_bootstrap_estimate(B = 99), "\n")
  b$set_seed(1); cat("marginal param-boot CI:", b$compute_param_bootstrap_confidence_interval(B = 99), "\n")
  b$set_seed(1); cat("marginal param-boot p (delta = 0):", b$compute_param_bootstrap_pval(delta = 0, B = 99), "\n")
  b$set_seed(1); cat("marginal LR-boot p:", b$compute_lik_ratio_bootstrap_two_sided_pval(B = 99), "\n")
  z = InferencePropZeroOneInflatedBetaRegr$new(des); z$set_estimand("marginal_mean_diff")
  cat("ZOIB marginal estimate:", z$compute_estimate(), "\n")
  z$set_seed(1); cat("ZOIB marginal param-boot CI:", z$compute_param_bootstrap_confidence_interval(B = 99), "\n")
  ```
- Workaround used, if any: under the marginal estimand, use the Wald (delta-method) CI or the nonparametric bootstrap (`compute_bootstrap_confidence_interval()` gave (-0.037, 0.158) around 0.063 on the main data, which is on the right scale).

### F7: Calling `compute_lik_ratio_bartlett_exact_two_sided_pval()` on `InferencePropBetaRegr`, which does not support that test, returns `NA` with a warning that blames a numerical failure, and the CI method returns `c(NA, NA)` with no warning
- Kind: useless message
- Expected (and where the docs say so: help topic or vignette + section): `?InferenceAsympLik` lists `compute_lik_ratio_bartlett_exact_two_sided_pval()` / `_confidence_interval()` as public methods. `set_testing_type("lik_ratio_bartlett_exact")` on the same object correctly says: "InferencePropBetaRegr does not support testing_type = "lik_ratio_bartlett_exact". Supported values are: wald, score, gradient, lik_ratio, lik_ratio_bartlett_approx". The direct method should give the same clear "not supported" message, as `InferencePropFractionalLogit$compute_score_two_sided_pval()` does ("does not expose a likelihood-test specification").
- Observed (exact output, including the exact message text): `NA` plus "InferencePropBetaRegr: the lik_ratio_bartlett_exact test is unavailable (NA) although the Wald result is finite. Reason: no error message was recorded (the null-restricted refit, score, or log-likelihood evaluation returned a non-finite or unusable value). The NA is returned unchanged; use testing_type = "wald" (or a resampling-based p-value / interval) if you need a result for this estimate." The model fits fine (the LR and approximate-Bartlett tests work). `compute_lik_ratio_bartlett_exact_confidence_interval()` then returns `NA NA` silently. The same misleading "no error message was recorded" text is the warning F1 gets.
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  suppressPackageStartupMessages(library(EDI)); set_num_cores(2)
  set.seed(2026); n = 150
  X = data.frame(age = round(runif(n, 20, 70)))
  des = DesignFixedBernoulli$new(n = n, response_type = "proportion", verbose = FALSE)
  des$add_all_subjects_to_experiment(X); des$assign_w_to_all_subjects(); w = des$get_w()
  des$add_all_subject_responses(rbeta(n, 2 + w, 3))
  b = InferencePropBetaRegr$new(des)
  print(b$get_supported_testing_types())
  print(b$compute_lik_ratio_bartlett_exact_two_sided_pval())        # NA + misleading warning
  print(b$compute_lik_ratio_bartlett_exact_confidence_interval())   # NA NA, silent
  try(b$set_testing_type("lik_ratio_bartlett_exact"))               # clear "does not support" error
  ```
- Workaround used, if any: check `get_supported_testing_types()` first and use `lik_ratio_bartlett_approx`.

### F8: `InferencePropGCompMeanDiff$compute_rand_bootstrap_confidence_interval()` returns bounds on a logit-shift scale for a mean-difference estimand (upper bound 0.89 or 1.45 for a difference of two proportions), while the randomization CI refuses for exactly this reason and its error says the rand-bootstrap CI "remains available"
- Kind: inconsistency
- Expected (and where the docs say so: help topic or vignette + section): `?InferencePropGCompMeanDiff`: the estimand is a marginal mean difference on the [0, 1] response scale, so any CI must lie in [-1, 1] and be on that scale. `compute_rand_confidence_interval()` on the same object refuses: "its estimand is a raw-scale mean difference / rank effect, but the sharp null is imposed as a logit shift, so the inverted delta bounds are not bounds on the estimand. The randomization p-value and the randomization-bootstrap CI remain available." `?InferenceRandBootstrapCI` (`compute_rand_bootstrap_confidence_interval`) also inverts a sharp-null shift test (with a `zero_one_logit_clamp` "logit" transform), so the same objection applies, but it is neither refused nor warned about.
- Observed (exact output, including the exact message text): estimate 0.0983, Wald CI (0.0276, 0.1691). `compute_rand_bootstrap_confidence_interval(B = 99)` gives (0.0893, 0.8875) with no warning. With `type = "studentized"` it gives (0.0893, 1.4537), only with the message "Bootstrap randomization CI upper bound is conservative: p-value at search boundary delta=1.454 is 0.06 >= 0.05. True CI upper bound may extend further right." A mean difference of two proportions cannot exceed 1. The same happens with all responses strictly inside (0, 1): (0.0943, 0.8854). `InferenceSuite$run_all_inference()` reports these rows with status "ok" (GComp `rand_bootstrap` studentized CI (-0.016, 1.538) on the main data). The refusal message also names an internal file ("See TODO-119 in R/package_metadata").
- Repro:
  ```r
.libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
suppressPackageStartupMessages(library(EDI)); set_num_cores(2)
set.seed(2026); n = 150
X = data.frame(age = round(runif(n, 20, 70)), female = rbinom(n, 1, 0.5))
des = DesignFixedBernoulli$new(n = n, response_type = "proportion", verbose = FALSE)
des$add_all_subjects_to_experiment(X); des$assign_w_to_all_subjects(); w = des$get_w()
mu = plogis(-0.3 + 0.5 * w - 0.02 * (X$age - 45)); y = rbeta(n, mu * 8, (1 - mu) * 8)
y[sample(n, 5)] = 0; y[sample(n, 8)] = 1
des$add_all_subject_responses(y)
gc = InferencePropGCompMeanDiff$new(des)
cat("estimate:", gc$compute_estimate(), " Wald CI:", gc$compute_asymp_confidence_interval(), "\n")
gc$set_seed(1); try(gc$compute_rand_confidence_interval(r = 99, show_progress = FALSE))
gc$set_seed(1); print(gc$compute_rand_bootstrap_confidence_interval(B = 99, show_progress = FALSE))
gc$set_seed(1); print(gc$compute_rand_bootstrap_confidence_interval(B = 99, show_progress = FALSE, type = "studentized"))
# interior-only data: same behaviour
des2 = DesignFixedBernoulli$new(n = n, response_type = "proportion", verbose = FALSE)
des2$add_all_subjects_to_experiment(X); des2$overwrite_all_subject_assignments(w)
des2$add_all_subject_responses(pmin(pmax(y, 0.01), 0.99))
gc2 = InferencePropGCompMeanDiff$new(des2); cat("interior estimate:", gc2$compute_estimate(), "\n")
gc2$set_seed(1); try(gc2$compute_rand_confidence_interval(r = 99, show_progress = FALSE))
gc2$set_seed(1); print(gc2$compute_rand_bootstrap_confidence_interval(B = 99, show_progress = FALSE))
  ```
- Workaround used, if any: for GComp, use the Wald (delta-method), nonparametric bootstrap or Bayesian bootstrap CI. Use the randomization p-value only for the test.

### F9: In `InferenceSuite$run_all_inference(num_cores = 2L)`, several CIs and p-values (bootstrap basic/BCa/prepivoted/double/calibrated/symmetric, jackknife CI) come back `NA` with the message "ignoring SIGPIPE signal" and status "ok", although the same calls work when made directly
- Kind: useless message
- Expected (and where the docs say so: help topic or vignette + section): `?InferenceSuite` (`run_all_inference`): one row per class/method with "estimate, SE, CI, p-value", and a failure "is caught and recorded as that class's `status`/`message`". The message should name the real cause, and the status should not be "ok" when the CI is missing because of an internal I/O error.
- Observed (exact output, including the exact message text): the same object gives a basic bootstrap CI (0.128, 0.757) and a jackknife CI (0.101, 0.698) when called directly. In the suite with `methods = c("bootstrap", "jackknife"), B = 99, num_cores = 2L`, the basic, prepivoted, double-bootstrap, calibrated and symmetric rows and the jackknife CI are `NA` with `message` "CI (bootstrap) failed: ignoring SIGPIPE signal", "p-value (bootstrap) failed: ignoring SIGPIPE signal" and "CI (jackknife) failed: ignoring SIGPIPE signal", and `status = "ok"`. It happens both when stdout goes to a file and to a pipe. With fewer tasks (`methods = c("wald", "jackknife", "bayes_boot")`) or `num_cores = 1L` I did not see it. In a five-class run (`r = B = 99`) on the main data, 60+ of 119 rows had this message.
- Repro:
  ```r
.libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
suppressPackageStartupMessages(library(EDI)); set_num_cores(2)
set.seed(2026); n = 150
X = data.frame(age = round(runif(n, 20, 70)), female = rbinom(n, 1, 0.5))
des = DesignFixedBernoulli$new(n = n, response_type = "proportion", verbose = FALSE)
des$add_all_subjects_to_experiment(X); des$assign_w_to_all_subjects(); w = des$get_w()
mu = plogis(-0.3 + 0.5 * w - 0.02 * (X$age - 45)); y = rbeta(n, mu * 8, (1 - mu) * 8)
y[sample(n, 5)] = 0; y[sample(n, 8)] = 1
des$add_all_subject_responses(y)
fl = InferencePropFractionalLogit$new(des)
fl$set_seed(1); print(fl$compute_bootstrap_confidence_interval(B = 99, show_progress = FALSE, type = "basic"))  # works directly
print(fl$compute_jackknife_wald_confidence_interval())                                                       # works directly
res = InferenceSuite$new(des)$run_all_inference(screen = TRUE, plots = FALSE, classes = "InferencePropFractionalLogit",
        methods = c("bootstrap", "jackknife"), B = 99, compute_conf_intervals = TRUE, num_cores = 2L)
print(res$results_table[, c("method", "type", "ci_a", "ci_b", "pval", "status")])
print(unique(res$results_table$message))
  ```
- Workaround used, if any: call the bootstrap and jackknife methods on the inference objects directly, not through the suite.

### F10: `compute_asymp_confidence_interval(alpha = )` on `InferencePropFractionalLogit`, `InferencePropBetaRegr` and `InferencePropZeroOneInflatedBetaRegr` accepts any `alpha`: 1.5 gives a reversed interval, a negative value gives `NaN NaN`, and 0 gives `(-Inf, Inf)`, while GComp and quantile reject the same values
- Kind: accepted bad input
- Expected (and where the docs say so: help topic or vignette + section): `?InferencePropBetaRegr` (`compute_asymp_confidence_interval`): "`alpha`: Two-sided miscoverage rate; the returned interval targets `1 - alpha` coverage", so `alpha` must be in (0, 1). `InferencePropGCompMeanDiff` and `InferencePropQuantileRegr` validate it. All proportion classes should reject out-of-range `alpha` the same way.
- Observed (exact output, including the exact message text):
  ```
  InferencePropFractionalLogit           alpha =  0.0 : -Inf   Inf
  InferencePropFractionalLogit           alpha =  1.5 : 0.5014  0.3024     <- lower > upper
  InferencePropFractionalLogit           alpha = -0.2 : NaN  NaN            (only an R warning "In stats::qnorm(1 - alpha/2) : NaNs produced")
  InferencePropBetaRegr                  alpha =  1.5 : 0.30702  0.07335
  InferencePropZeroOneInflatedBetaRegr   alpha =  1.5 : 0.6414  0.4844
  InferencePropGCompMeanDiff             alpha =  1.5 : ERROR: Assertion on 'alpha' failed: Element 1 is not <= 1.
  InferencePropQuantileRegr              alpha =  1.0 : ERROR: Assertion on 'alpha' failed: Element 1 is not <= 1.
  ```
  The GComp/quantile message for `alpha = 1` ("Element 1 is not <= 1") is false in the same way as the known `tau = 1` message (ds-proportion-44883784401-f3).
- Repro:
  ```r
.libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
suppressPackageStartupMessages(library(EDI)); set_num_cores(2)
set.seed(2026); n = 150
X = data.frame(age = round(runif(n, 20, 70)), female = rbinom(n, 1, 0.5))
des = DesignFixedBernoulli$new(n = n, response_type = "proportion", verbose = FALSE)
des$add_all_subjects_to_experiment(X); des$assign_w_to_all_subjects(); w = des$get_w()
mu = plogis(-0.3 + 0.5 * w - 0.02 * (X$age - 45)); y = rbeta(n, mu * 8, (1 - mu) * 8)
y[sample(n, 5)] = 0; y[sample(n, 8)] = 1
des$add_all_subject_responses(y)
for (k in c("InferencePropFractionalLogit", "InferencePropBetaRegr", "InferencePropZeroOneInflatedBetaRegr",
            "InferencePropGCompMeanDiff", "InferencePropQuantileRegr")) {
  inf = get(k)$new(des)
  for (a in c(0, 1, 1.5, -0.2)) {
    r = tryCatch(format(inf$compute_asymp_confidence_interval(alpha = a), digits = 4), error = function(e) paste("ERROR:", conditionMessage(e)))
    cat(sprintf("%-38s alpha = %4.1f : %s\n", k, a, paste(r, collapse = "  ")))
  }
}
  ```
- Workaround used, if any: none needed; pass a valid `alpha`.

### F11: `InferencePropZeroOneInflatedBetaRegr` with no interior responses (or too few to identify the treatment effect in the beta part) returns an estimate of exactly 0 (or the optimizer's starting value) with an `NA` CI and p-value and no warning
- Kind: silent NA
- Expected (and where the docs say so: help topic or vignette + section): `?InferencePropZeroOneInflatedBetaRegr`: the reported coefficient is the treatment effect in the beta mean submodel "conditional on the response falling strictly inside (0, 1)". With no interior response in one or both arms it is not estimable, so `compute_estimate()` should return `NA` with a warning, as other EDI classes do for non-estimable fits. Related to, but not the same trigger as, known finding ds-proportion-44883784401-f4 (ones but no zeros).
- Observed (exact output, including the exact message text): with all 40 responses exactly 0 or 1: `est 0, ci NA NA, p NA`, no warning. `get_summary()` prints `treatment 0 NA NA NA` and "Note: the most recent fit was flagged non-estimable (model_standard_error_unavailable)". `is_nonestimable()` is `TRUE`, but the 0 is returned as if it were an estimate. With one interior value (in the control arm only) the "estimate" is 1.59e-08. With 2 or 3 interior values (one treated) it is 0.728 or 3.18, with `NA` CI and p and no warning. With `estimand = "marginal_mean_diff"` the estimate is 0.0428 (the raw difference in proportions is 0.0451) and the CI is `NA NA`, also silently.
- Repro:
  ```r
.libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
suppressPackageStartupMessages(library(EDI)); set_num_cores(2)
set.seed(12); n = 40
X = data.frame(x = rnorm(n))
des = DesignFixedBernoulli$new(n = n, response_type = "proportion", verbose = FALSE)
des$add_all_subjects_to_experiment(X); des$assign_w_to_all_subjects(); w = des$get_w()
y = rbinom(n, 1, 0.5)                       # every response is exactly 0 or 1
des$add_all_subject_responses(y)
z = InferencePropZeroOneInflatedBetaRegr$new(des)
print(c(est = z$compute_estimate(), ci = z$compute_asymp_confidence_interval(), p = z$compute_asymp_two_sided_pval()))
print(z$is_nonestimable()); print(z$get_nonestimable_reason())
z$get_summary()
z$set_estimand("marginal_mean_diff")
print(c(est = z$compute_estimate(), ci = z$compute_asymp_confidence_interval()))
print(mean(y[w == 1]) - mean(y[w == 0]))
  ```
- Workaround used, if any: check `is_nonestimable()` after every ZOIB fit, and count interior responses per arm before choosing ZOIB.

### F12: The default `type = NULL` of `compute_bootstrap_confidence_interval()` is undocumented and differs by class: BCa for `InferencePropBetaRegr` (so the default CI is `NA` at moderate B), percentile for fractional logit, GComp and quantile
- Kind: insufficient docs
- Expected (and where the docs say so: help topic or vignette + section): `?InferenceNonParamBootstrap` (`compute_bootstrap_confidence_interval`) shows `type = NULL` in the usage and lists the supported values, but never says what `NULL` selects. It does say that `"bca"` is `NA` "at B of about 100 ... for many datasets" and recommends `type = "percentile"` when a small B is needed. A user who leaves `type` at its default cannot know which interval they get, or that the beta class needs B >= ~500.
- Observed (exact output, including the exact message text): on the same data and seed, the fractional-logit default equals `type = "percentile"` (0.1107, 0.6968). The beta-regression default equals `type = "bca"` (-0.3103, 0.5634), not percentile (-0.2321, 0.6281). With `B = 99` the beta default returns `NA NA` with "InferencePropBetaRegr: BCa adjustment on the boundary at B = 99: the nominal tail is only ~2.5 order statistics; increase B (>= 501 recommended) or use type = "percentile". The returned interval is NA." The message is how you learn that the default is BCa. Following it (B = 501, or `type = "percentile"`) works. GComp and quantile defaults also matched percentile.
- Repro:
  ```r
.libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
suppressPackageStartupMessages(library(EDI)); set_num_cores(2)
set.seed(2026); n = 150
X = data.frame(age = round(runif(n, 20, 70)), female = rbinom(n, 1, 0.5))
des = DesignFixedBernoulli$new(n = n, response_type = "proportion", verbose = FALSE)
des$add_all_subjects_to_experiment(X); des$assign_w_to_all_subjects(); w = des$get_w()
mu = plogis(-0.3 + 0.5 * w - 0.02 * (X$age - 45)); y = rbeta(n, mu * 8, (1 - mu) * 8)
y[sample(n, 5)] = 0; y[sample(n, 8)] = 1
des$add_all_subject_responses(y)
for (k in c("InferencePropFractionalLogit", "InferencePropBetaRegr")) {
  inf = get(k)$new(des)
  g = function(ty, B) { inf$set_seed(3); suppressWarnings(inf$compute_bootstrap_confidence_interval(B = B, show_progress = FALSE, type = ty)) }
  cat(k, "\n  default (type = NULL), B = 501:", g(NULL, 501), "\n  percentile:", g("percentile", 501), "\n  bca:", g("bca", 501),
      "\n  default, B = 99:", g(NULL, 99), "\n")
}
  ```
- Workaround used, if any: always pass `type` explicitly.
