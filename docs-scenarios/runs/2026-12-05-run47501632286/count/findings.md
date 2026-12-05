# Findings: count (EDI 1.0.5 as installed)

### F1: `stats::offset(log_fu)` in `model_formula` passes the new offset guard and is silently fitted as an ordinary covariate with an estimated coefficient
- Kind: accepted bad input
- Expected (and where the docs say so: help topic or vignette + section): vignette("cookbook-count"), "Where to go next": EDI has no offset argument. `offset(log_fu)` is now rejected with "offsets are not supported yet (they would be ignored). Remove offset() from the formula." (the fix for known finding ds-count-44883784401-f4). The namespaced spelling `stats::offset(log_fu)` means the same thing in `glm()`, so it should be rejected the same way.
- Observed: no error, warning or message. The estimate (-0.7974299) equals the fit with `log_fu` as a free covariate (`glm(y ~ w + age + log_fu)` gives -0.7974299), not the offset fit (`glm(y ~ w + age + offset(log_fu))` gives -0.791123). `get_model_formula()` echoes `~age + stats::offset(log_fu)`, so the user believes an offset was used.
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  library(EDI)
  set.seed(2026)
  n <- 200
  X <- data.frame(age = round(runif(n, 4, 12), 1), fu = runif(n, 0.25, 1))
  X$log_fu <- log(X$fu)
  des <- DesignFixedBernoulli$new(n = n, prob_T = 0.4, response_type = "count", verbose = FALSE)
  des$add_all_subjects_to_experiment(X)
  des$assign_w_to_all_subjects()
  w <- des$get_w()
  y <- rnbinom(n, mu = X$fu * exp(0.3 - 0.5 * w + 0.05 * X$age), size = 0.8)
  des$add_all_subject_responses(y)
  try(InferenceCountPoisson$new(des, model_formula = ~ age + offset(log_fu)))   # error (good)
  inf <- InferenceCountPoisson$new(des, model_formula = ~ age + stats::offset(log_fu))  # accepted
  inf$compute_estimate()
  inf$get_model_formula()
  d <- data.frame(X, w = w, y = y)
  coef(glm(y ~ w + age + offset(log_fu), poisson, d))["w"]  # true offset fit
  coef(glm(y ~ w + age + log_fu, poisson, d))["w"]          # equals EDI's estimate
  ```
- Workaround used, if any: none needed; I used `log_fu` as an ordinary covariate on purpose and said so.

### F2: `InferenceCountHurdlePoisson`'s offset error names `model_formula_zero`, an argument its constructor does not have; the offending argument is `model_formula_hurdle` (`InferenceCountHurdleNegBin` names it correctly)
- Kind: false message
- Expected (and where the docs say so: help topic or vignette + section): ?InferenceCountHurdlePoisson, `$new()` Usage: the argument is `model_formula_hurdle`. The error should name the argument the user passed.
- Observed: HurdlePoisson: `Error : model_formula_zero contains an offset() term; offsets are not supported yet (they would be ignored). Remove offset() from the formula.` HurdleNegBin, same input: `Error : model_formula_hurdle contains an offset() term; ...` (correct).
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  library(EDI)
  set.seed(1)
  n <- 100
  X <- data.frame(age = runif(n, 4, 12), log_fu = log(runif(n, 0.25, 1)))
  des <- DesignFixedBernoulli$new(n = n, response_type = "count", verbose = FALSE)
  des$add_all_subjects_to_experiment(X)
  des$assign_w_to_all_subjects()
  y <- rpois(n, 1); y[rbinom(n, 1, 0.3) == 1] <- 0L
  des$add_all_subject_responses(y)
  try(InferenceCountHurdlePoisson$new(des, model_formula = ~ age,
        model_formula_hurdle = ~ age + offset(log_fu)))
  try(InferenceCountHurdleNegBin$new(des, model_formula = ~ age,
        model_formula_hurdle = ~ offset(log_fu)))
  ```
- Workaround used, if any: none.

### F3: `compute_lik_ratio_bartlett_exact_*()` on Poisson and NegBin returns `NA` with a warning that blames a failed refit ("no error message was recorded ... returned a non-finite or unusable value"), when the real cause is that the exact Bartlett test is not implemented for the class
- Kind: useless message
- Expected (and where the docs say so: help topic or vignette + section): ?InferenceCountPoisson, "Small-sample behaviour": "an object can still report a procedure (for example a Bartlett correction) as unavailable through `get_supported_testing_types()`". `get_supported_testing_types()` leaves out `lik_ratio_bartlett_exact`, and `set_testing_type("lik_ratio_bartlett_exact")` gives a clear error. The method itself, which `ls(inf)` lists and which ?InferenceAsympLik documents, should say the same thing ("not supported by this class"), or at least not point to a numerical failure.
- Observed: `compute_lik_ratio_bartlett_exact_two_sided_pval()` gives `NA`, and the only warning is: `InferenceCountPoisson: the lik_ratio_bartlett_exact test is unavailable (NA) although the Wald result is finite. Reason: no error message was recorded (the null-restricted refit, score, or log-likelihood evaluation returned a non-finite or unusable value). The NA is returned unchanged; use testing_type = "wald" ...`. The same happens for InferenceCountNegBin. `compute_lik_ratio_bartlett_exact_confidence_interval()` then gives `c(NA, NA)` with no further warning. On the same data the plain LR p-value is a well-behaved 0.012, so nothing failed numerically.
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  library(EDI)
  set.seed(5)
  n <- 120
  X <- data.frame(age = runif(n, 4, 12))
  des <- DesignFixedBernoulli$new(n = n, response_type = "count", verbose = FALSE)
  des$add_all_subjects_to_experiment(X)
  des$assign_w_to_all_subjects()
  w <- des$get_w()
  des$add_all_subject_responses(rpois(n, exp(0.2 - 0.5 * w + 0.05 * X$age)))
  for (cls in c("InferenceCountPoisson", "InferenceCountNegBin")) {
    inf <- get(cls)$new(des)
    print(inf$get_supported_testing_types())                  # no bartlett_exact
    print(inf$compute_lik_ratio_two_sided_pval())              # finite
    print(inf$compute_lik_ratio_bartlett_exact_two_sided_pval())        # NA + misleading warning
    print(inf$compute_lik_ratio_bartlett_exact_confidence_interval())   # NA NA, silent
    print(try(inf$set_testing_type("lik_ratio_bartlett_exact")))        # clear "does not support"
  }
  ```
- Workaround used, if any: used `compute_lik_ratio_bartlett_approx_*()` (B = 99 and 499).

### F4: On `DesignFixedBlocking`, the jackknife warning for `unit = "observation"` tells the user to use `unit = "block"`, which then also returns `NA` (too few blocks); the unit that works, and that `"auto"` uses, is `"observation_within_block"`
- Kind: useless message
- Expected (and where the docs say so: help topic or vignette + section): ?InferenceJackknife, "Deletion units": on `DesignFixedBlocking` the automatic unit is `"observation_within_block"` (one subject, grouped by stratum), and leave-one-block-out needs at least 5 blocks. A stratified trial usually has few strata, so the message should point to `"observation_within_block"` (or `"auto"`).
- Observed: `unit = "observation"`: `InferenceCountPoisson: jackknife returned NA (reason: jackknife_block_size_gt_one_not_supported). Deletion unit "observation" is not supported on this blocking design because its blocks hold more than one subject; use unit = "block" (leave-one-block-out).` Doing exactly that (`unit = "block"`) gives: `compute_jackknife_std_error() returned NA (reason: jackknife_too_few_deletion_units). The jackknife has only 4 deletion units (unit = "block"); at least 5 are needed. ...` `unit = "observation_within_block"` and `"auto"` give a finite SE (0.2472), which matched my manual stratified (JKn) jackknife to 7 digits.
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  library(EDI)
  set.seed(77)
  n <- 150
  clinic <- sample(c("A", "B", "C", "D"), n, replace = TRUE, prob = c(.4, .3, .2, .1))
  X <- data.frame(clinic = clinic, prior = rpois(n, 1.5))
  des <- DesignFixedBlocking$new(strata_cols = "clinic", response_type = "count",
                                 equal_block_sizes = FALSE, verbose = FALSE)
  des$add_all_subjects_to_experiment(X)
  des$assign_w_to_all_subjects()
  w <- des$get_w()
  des$add_all_subject_responses(rnbinom(n, mu = exp(0.2 - 0.4 * w + 0.3 * X$prior), size = 1))
  inf <- InferenceCountPoisson$new(des, model_formula = ~ clinic + prior)
  inf$compute_jackknife_std_error(unit = "observation")   # NA, says use "block"
  inf$compute_jackknife_std_error(unit = "block")         # NA, too few units
  inf$compute_jackknife_std_error(unit = "observation_within_block")  # finite
  ```
- Workaround used, if any: `unit = "auto"` / `"observation_within_block"`.

### F5: `compute_param_bootstrap_pval()` has no default for `delta`, unlike every other p-value method in the same class (all default to `delta = 0`), so the natural call errors
- Kind: inconsistency
- Expected (and where the docs say so: help topic or vignette + section): every other `compute_*_two_sided_pval()` on InferenceCountPoisson / NegBin (asymp, wald, score, lik_ratio, lik_ratio_bootstrap, bartlett, jackknife) documents `delta = 0`. ?InferenceParamBootstrap, `compute_param_bootstrap_pval()` Usage shows a bare `delta`.
- Observed: `inf$compute_param_bootstrap_pval()` gives `Error in assertNumeric(delta, len = 1, finite = TRUE, any.missing = FALSE) : argument "delta" is missing, with no default`. The error names an internal checkmate call. With `delta = 0` it works (p = 0.01 = 2/(B+1) here).
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  library(EDI)
  set.seed(5)
  n <- 120
  des <- DesignFixedBernoulli$new(n = n, response_type = "count", verbose = FALSE)
  des$add_all_subjects_to_experiment(data.frame(age = runif(n, 4, 12)))
  des$assign_w_to_all_subjects()
  w <- des$get_w()
  des$add_all_subject_responses(rpois(n, exp(0.2 - 0.5 * w)))
  inf <- InferenceCountPoisson$new(des)
  inf$compute_lik_ratio_bootstrap_two_sided_pval(B = 39)   # delta defaults to 0
  try(inf$compute_param_bootstrap_pval(B = 39))            # error: delta missing
  inf$compute_param_bootstrap_pval(delta = 0, B = 39)
  ```
- Workaround used, if any: pass `delta = 0`.

### F6: `InferenceCountKKGLMM` with `testing_type = "lik_ratio_bartlett_approx"` gives a 95% CI that excludes 0 while the matching p-value for H0: beta_T = 0 is 0.069; the CI is not the inversion of its own test
- Kind: inconsistency
- Expected (and where the docs say so: help topic or vignette + section): ?InferenceAsympLik / ?InferenceCountPoisson: the Bartlett-corrected likelihood-ratio interval is a test-inversion interval, so `p(delta) = alpha` at its bounds and 0 lies inside the CI exactly when p(0) > alpha. On InferenceCountPoisson and InferenceCountNegBin it is: p at both bounds = 0.0500. On KKGLMM the `wald`, `lik_ratio` and `score` types also satisfy this. Known finding ds-count-44883784401-f6 (this testing type failed outright) is fixed, so this is new behaviour of the now-working path.
- Observed (KKGLMM, n = 60, KK14):
  ```
  wald                       CI -0.92438 0.04682  p0 0.07656  p@lower 0.0500  p@upper 0.0500
  lik_ratio                  CI -0.91840 0.02227  p0 0.06228  p@lower 0.0500  p@upper 0.0500
  score                      CI -0.90277 0.02522  p0 0.06407  p@lower 0.0500  p@upper 0.0500
  lik_ratio_bartlett_approx  CI -0.91272 -0.00617  p0 0.06858  p@lower 0.0330  p@upper 0.0472
  ```
  The direct `compute_lik_ratio_bartlett_approx_*(B = 99)` calls give the same numbers. The Bartlett p-value (0.069) is larger than the plain LR p (0.062), so its CI should be wider than the LR CI, yet its upper bound is lower (-0.006 vs 0.022) and it rejects 0. No warning is given.
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  library(EDI)
  set.seed(4); n <- 60; X <- data.frame(age = runif(n, 4, 12))
  des <- DesignSeqOneByOneKK14$new(n = n, response_type = "count", verbose = FALSE)
  for (k in 1:n) {
    wk <- des$add_one_subject_to_experiment_and_assign(X[k, , drop = FALSE])
    des$add_one_subject_response(k, rpois(1, exp(0.3 - 0.4 * wk)))
  }
  inf <- InferenceCountKKGLMM$new(des)
  for (tt in c("lik_ratio", "lik_ratio_bartlett_approx")) {
    inf$set_testing_type(tt)
    ci <- inf$compute_asymp_confidence_interval()
    cat(tt, "CI", ci, " p(0)", inf$compute_asymp_two_sided_pval(),
        " p(lower)", inf$compute_asymp_two_sided_pval(delta = ci[1]),
        " p(upper)", inf$compute_asymp_two_sided_pval(delta = ci[2]), "\n")
  }
  ```
- Workaround used, if any: report the `lik_ratio` result for KKGLMM.

### F7: With `missingness_method = "drop_column"`, naming the dropped covariate in `model_formula` gives "not present in the available covariates", which does not say the column was dropped because it has missing values
- Kind: useless message
- Expected (and where the docs say so: help topic or vignette + section): ?Design, `missingness_method`: `"drop_column"` drops any covariate with a missing value. When the user then names that covariate in `model_formula`, the error should say it was dropped for missingness (and suggest `"impute"`), not that it is absent. The user did supply `age`.
- Observed: `Error: model_formula contains variables not present in the available covariates: age.` The default formula silently uses `prior fu log_fu` (which is the documented behaviour and matched `glm(y ~ w + prior + fu + log_fu)` exactly).
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  library(EDI)
  set.seed(9)
  n <- 100
  X <- data.frame(age = runif(n, 4, 12), prior = rpois(n, 1.5))
  X$age[sample(n, 10)] <- NA
  des <- DesignFixedBernoulli$new(n = n, response_type = "count", verbose = FALSE,
                                  missingness_method = "drop_column")
  des$add_all_subjects_to_experiment(X)
  des$assign_w_to_all_subjects()
  des$add_all_subject_responses(rpois(n, 1))
  InferenceCountPoisson$new(des)$compute_estimate()              # works, age dropped
  try(InferenceCountPoisson$new(des, model_formula = ~ age + prior))  # "not present"
  ```
- Workaround used, if any: dropped `age` from the formula, or used `missingness_method = "impute"`.
