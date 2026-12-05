# Findings: incidence (EDI 1.0.5), run 2026-12-05

### F1: On zero-cell data, `InferenceIncidLogRegr` with `set_testing_type("lik_ratio")` (the remedy its own separation warning recommends) returns a likelihood-ratio CI of `c(NA, NA)` with no warning, although the profile-likelihood interval exists and is one-sided `(-Inf, -2.14)`
- Kind: silent NA
- Expected: The separation warning from `compute_estimate()` says "Wald standard errors, p-values and confidence intervals are not meaningful here. Consider a likelihood-ratio test (set_testing_type("lik_ratio"))". After you follow that advice, the LR interval should be the profile-likelihood set `{b : 2(l_max - l_prof(b)) <= qchisq(.95, 1)}`. With no events in the treated arm, that set is `(-Inf, upper)`, the same shape as `InferenceIncidExactFisher`'s exact CI `(-Inf, -1.59)` on the same kind of data. If EDI cannot compute it, it should at least warn, as it does elsewhere with `edi_procedure_na_warning`.
- Observed: `compute_asymp_confidence_interval()` returns
  ```
   2.5% 97.5%
     NA    NA
  ```
  with no warning or message. The LR p-value from the same object is finite (0.000164) and matches `anova`/deviance difference of `glm` to all digits (1.30517e-06 on the run's main data set). The hand-profiled upper bound is -2.1422 (repro), and the lower bound is -Inf.
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  library(EDI)
  set.seed(2026)
  n = 150
  X = data.frame(age = round(rnorm(n, 40, 12)), site = rep(1:3, each = 50))
  des = DesignFixediBCRD$new(n = n, response_type = "incidence", prob_T = 0.6, seed = 11)
  des$add_all_subjects_to_experiment(X)
  des$assign_w_to_all_subjects()
  w = des$get_w()
  y = rbinom(n, 1, 0.15); y[w == 1] = 0L          # no infections in the vaccine arm
  des$add_all_subject_responses(y)
  inf = InferenceIncidLogRegr$new(des)
  inf$compute_estimate()                 # separation warning recommends set_testing_type("lik_ratio")
  inf$set_testing_type("lik_ratio")
  inf$compute_asymp_confidence_interval()   # c(NA, NA), no warning
  inf$compute_asymp_two_sided_pval()        # finite LRT p-value 0.000164
  # reference: profile-likelihood upper bound for the w coefficient
  df = data.frame(y, w, X)
  g1 = suppressWarnings(glm(y ~ w + age + site, binomial, df))
  prof = function(b) deviance(suppressWarnings(glm(y ~ age + site + offset(b * w), binomial, df))) - deviance(g1) - qchisq(.95, 1)
  c(-Inf, uniroot(prof, c(-4, 0))$root)     # -Inf -2.142203
  ```
- Workaround used, if any: For the OR I used `InferenceIncidExactFisher`'s exact CI. I computed the profile bound by hand with `glm(..., offset = b * w)`. (`MASS`-style `confint(glm)` gives `NA 116.9` here, so it is not a usable reference either.)

### F2: The separation warning of `InferenceIncidGCompRiskDiff` / `InferenceIncidGCompRiskRatio` tells the user to call `set_testing_type("lik_ratio")`, but these classes have no `set_testing_type` method (calling it gives "attempt to apply non-function"), and their help page says they offer no likelihood-ratio test
- Kind: false message
- Expected: `?InferenceIncidGCompRiskRatio` (Description) says "`likelihood_tier = "none"` means that this class does not provide likelihood-ratio or score tests". A warning raised by these classes should only suggest remedies they offer, such as the randomization, bootstrap or exact routes.
- Observed: `compute_estimate()` warns (class `edi_logistic_separation_warning`):
  `InferenceIncidGCompRiskRatio: fitted probabilities numerically 0 or 1 occurred (90 of 150 subject(s)); ... Consider a likelihood-ratio test (set_testing_type("lik_ratio")), a randomization test (compute_rand_two_sided_pval()), an exact incidence method, or fewer covariates.`
  Then `is.null(inf$set_testing_type)` is `TRUE`, and `inf$set_testing_type("lik_ratio")` fails with `Error: attempt to apply non-function`. `InferenceIncidGCompRiskDiff` behaves the same way. (The second suggestion, `compute_rand_two_sided_pval()`, is refused on this iBCRD design too; see known finding f7.) The RR estimate reported with the warning is 2.7e-11, and its Wald CI (1e-10 scale) and p = 0 are those already covered by known f9.
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  library(EDI)
  set.seed(2026)
  n = 150
  X = data.frame(age = round(rnorm(n, 40, 12)), site = rep(1:3, each = 50))
  des = DesignFixediBCRD$new(n = n, response_type = "incidence", prob_T = 0.6, seed = 11)
  des$add_all_subjects_to_experiment(X)
  des$assign_w_to_all_subjects()
  w = des$get_w()
  y = rbinom(n, 1, 0.15); y[w == 1] = 0L
  des$add_all_subject_responses(y)
  inf = InferenceIncidGCompRiskRatio$new(des)
  inf$compute_estimate()     # warning: 'Consider a likelihood-ratio test (set_testing_type("lik_ratio")) ...'
  is.null(inf$set_testing_type)               # TRUE: the method does not exist
  try(inf$set_testing_type("lik_ratio"))      # Error: attempt to apply non-function
  inf2 = InferenceIncidGCompRiskDiff$new(des)
  inf2$compute_estimate()    # same advice
  try(inf2$set_testing_type("lik_ratio"))     # same error
  ```
- Workaround used, if any: None in-class. For the RR I used `InferenceIncidExactFisher` (OR) and the Newcombe / Miettinen-Nurminen RD intervals.

### F3: On a `DesignFixedBlocking` design, an integer site code (1..3) used as the blocking column enters `InferenceIncidRiskDiff` / `InferenceIncidLogRegr` as a single linear term, although their help pages say a "few-level integer" blocking column enters as dummies
- Kind: false docs
- Expected: `?InferenceIncidRiskDiff`, section "Blocking designs", says: "Whether the blocks enter the regression therefore depends on how they were supplied: not at all with `m=`; as dummies when the blocking column is a factor/character (or few-level integer) covariate; as a single linear term when it is numeric." The same paragraph is in `?InferenceIncidLogRegr`, `?InferenceIncidLogBinomial`, `?InferenceIncidModifiedPoisson`, `?InferenceIncidBinomialIdentityRiskDiff` and `?InferenceIncidGCompRiskDiff`/`RiskRatio`. `?DesignFixedBlocking` (`strata_cols`) also treats an integer column with at most 10 values as categorical, one stratum per value ("Changed in 1.0.5").
- Observed: EDI's estimate equals the fit with `site` as a linear term, not the fit with `factor(site)`:
  ```
           EDI lm_factor_site lm_linear_site
    -0.2015685     -0.2029829     -0.2015685
            EDI glm_factor_site glm_linear_site
      -1.812035       -1.889996       -1.812035
  ```
  The same holds for the HC0 SE and p-value (main data: EDI p = 0.0033434, `lm(y ~ w + age + site)` 0.0033434, `lm(y ~ w + age + factor(site))` 0.0034126). With a non-monotone site effect, the "adjusted for site" model does not adjust for the blocks the user randomized within.
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  library(EDI)
  set.seed(2026)
  n = 150
  X = data.frame(age = round(rnorm(n, 40, 12)), site = rep(1:3, each = 50))   # integer site code 1..3
  des = DesignFixedBlocking$new(strata_cols = "site", response_type = "incidence", n = n, seed = 5)
  des$add_all_subjects_to_experiment(X)
  des$assign_w_to_all_subjects()
  w = des$get_w()
  y = rbinom(n, 1, ifelse(w == 1, 0.05, c(0.10, 0.40, 0.15)[X$site]))   # non-monotone site effect
  des$add_all_subject_responses(y)
  df = data.frame(y, w, X)
  rd = InferenceIncidRiskDiff$new(des)
  lr = InferenceIncidLogRegr$new(des)
  c(EDI = rd$compute_estimate(),
    lm_factor_site = unname(coef(lm(y ~ w + age + factor(site), df))["w"]),
    lm_linear_site = unname(coef(lm(y ~ w + age + site, df))["w"]))
  c(EDI = lr$compute_estimate(),
    glm_factor_site = unname(coef(glm(y ~ w + age + factor(site), binomial, df))["w"]),
    glm_linear_site = unname(coef(glm(y ~ w + age + site, binomial, df))["w"]))
  ```
- Workaround used, if any: Supply the site as a factor or character column (see the factor-site check in analysis.R) to get dummies.

### F4: The help pages of `InferenceIncidCMH`, `InferenceIncidExtendedRobins` and `InferenceIncidWald` say an incidence randomization p-value "does not refuse" and comes "from the randomization draws", but on a `DesignFixedBlocking` design every one of them refuses it, and `type = "Zhang"` (the method the error recommends) is also refused
- Kind: false docs
- Expected: `?InferenceIncidExtendedRobins`, `compute_asymp_confidence_interval()`: "for incidence responses it does not refuse outright; the default p-value comes from the randomization draws". `?InferenceIncidCMH` has the same wording ("By default the p-value comes from the randomization draws"), and so does `?InferenceIncidWald` `compute_rand_two_sided_pval()` ("For incidence responses the default p-value comes from the randomization draws"). `?DesignFixedBlocking`, "How inference accounts for the blocks", lists "randomization inference (re-draws within blocks)" and `InferenceIncidCMH` among the block-aware routes. None of these pages says the p-value is refused on blocking (or iBCRD) designs.
- Observed: For all three classes, `compute_rand_two_sided_pval(r = 199)` gives `Error in core_fn(...): Randomization tests are not supported for incidence. Use Zhang method.` Following the message with `type = "Zhang"` gives `Error in private$assert_no_incidence_only_randomization_args(...): Randomization type dispatch is only supported for incidence outcomes.`, although the outcome is incidence. (Known finding f7 covers this message pair on iBCRD. What is new here is the blocking design and the class pages that promise the opposite, in pages changed since the last run.)
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  library(EDI)
  set.seed(2026)
  n = 150
  X = data.frame(age = round(rnorm(n, 40, 12)), site = rep(1:3, each = 50))
  des = DesignFixedBlocking$new(strata_cols = "site", response_type = "incidence", n = n, seed = 5)
  des$add_all_subjects_to_experiment(X)
  des$assign_w_to_all_subjects()
  w = des$get_w()
  y = rbinom(n, 1, ifelse(w == 1, 0.04, c(0.10, 0.20, 0.30)[X$site]))
  des$add_all_subject_responses(y)
  for (cls in c("InferenceIncidCMH", "InferenceIncidExtendedRobins", "InferenceIncidWald")) {
    inf = get(cls)$new(des); inf$set_seed(1)
    cat(cls, "\n")
    try(inf$compute_rand_two_sided_pval(r = 199, show_progress = FALSE))
    try(inf$compute_rand_two_sided_pval(r = 199, show_progress = FALSE, type = "Zhang"))
  }
  ```
- Workaround used, if any: The stratified exact test from `InferenceIncidExactFisher` (exact conditional MH, which equals `mantelhaen.test(exact = TRUE)`) is the conditional randomization test for the blocked 2x2xK table.

### F5: The Bayesian-bootstrap defaults contradict each other: the default ("percentile") 95% CI for the log OR is (-6.43, -1.36), well clear of 0, while the default ("percentile") two-sided p-value for H0: 0 is 0.056, although none of the 501 draws is >= 0
- Kind: inconsistency
- Expected: `?InferenceBayesianBootstrap` gives `"percentile"` as the default `type` of both `compute_bayesian_bootstrap_confidence_interval()` and `compute_bayesian_bootstrap_two_sided_pval()`, and does not define either further. A user reading the same label on both expects the p-value to be below 0.05 exactly when the 95% interval excludes `delta`. For a percentile p-value with all 501 draws below 0, that gives 2/(B+1), about 0.004.
- Observed: CI `-6.431296 -1.364877`, p-value `0.05588822`, and `sum(draws >= 0) == 0`. The p-value equals `2 * min(mean(d - mean(d) >= est), mean(d - mean(d) <= est))`, the mean-shifted test, which is the dual of the *basic* interval (`type = "basic"` gives `-4.27 0.79`, which contains 0), not of the percentile interval. `?InferenceNonParamBootstrap` does describe its `"percentile"` p-value as "shifts the bootstrap distribution to be centred at `delta`". Under the same name, though, the default CI and default p-value of one class reach opposite conclusions at the 5% level, and the Bayesian page does not say so.
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  library(EDI)
  set.seed(44); n = 150
  X = data.frame(age = round(rnorm(n, 40, 12)))
  des = DesignFixedBernoulli$new(n = n, response_type = "incidence", prob_T = 0.5, seed = 2)
  des$add_all_subjects_to_experiment(X); des$assign_w_to_all_subjects(); w = des$get_w()
  y = rbinom(n, 1, ifelse(w == 1, 0.02, 0.12)); des$add_all_subject_responses(y)
  inf = InferenceIncidLogRegr$new(des)
  inf$set_seed(1); inf$compute_bayesian_bootstrap_confidence_interval(B = 501, show_progress = FALSE)  # -6.43 -1.36 (default type "percentile")
  inf$set_seed(1); inf$compute_bayesian_bootstrap_two_sided_pval(B = 501, show_progress = FALSE)       # 0.0559 (default type "percentile")
  inf$set_seed(1); dd = inf$approximate_bayesian_bootstrap_distribution_beta_hat_T(B = 501, show_progress = FALSE)
  sum(dd >= 0)                                   # 0 of 501 draws are >= 0
  est = inf$compute_estimate()
  2 * min(mean(dd - mean(dd) >= est), mean(dd - mean(dd) <= est))   # 0.0559: the p-value is the mean-shifted ("basic") test
  ```
- Workaround used, if any: Report the Bayesian-bootstrap CI only. Use the exact Fisher / Zhang p-value for the test.

### F6: On rare-event data with one event in the vaccine arm, the jackknife of `InferenceIncidLogRegr` (and `InferenceIncidModifiedPoisson`) silently keeps the separated leave-one-out replicate: the bias-corrected jackknife estimate becomes +18.2 for a log OR of -2.82, and the jackknife-Wald CI is (-25.0, 61.3), with no warning
- Kind: inconsistency
- Expected: The same object's subsampling and m-out-of-n methods recognise the same degenerate draws ("a treatment arm with no events ... or a separated logistic fit. A degenerate draw's log ratio sits where the fitter stopped (about +/-20), not in the sampling law the pivot needs") and return `NA` with an `edi_procedure_na_warning`. The bootstrap CI likewise returns `NA` with reason `bootstrap_extreme_confidence_interval`. `?InferenceJackknife` says nothing about separated replicates, so the jackknife should at least warn when a replicate fit is separated.
- Observed (no warning or message from any of these calls):
  ```
  compute_estimate()                           -2.819056
  compute_jackknife_std_error()                22.02141
  compute_jackknife_bias_estimate()           -20.99646
  compute_jackknife_estimate()                 18.1774     # sign flipped
  compute_jackknife_wald_confidence_interval() -24.98377 61.33857
  compute_jackknife_wald_two_sided_pval()      0.4091206
  ```
  `InferenceIncidModifiedPoisson` on the same data gives jackknife estimate 15.81 and CI (-22.27, 53.88), also silently. A plain `glm` leave-one-out ranges from -18.99 to -2.69, and its single extreme replicate (the one that deletes the only treated event) drives the SE. On the same object, `compute_bootstrap_two_sided_pval(type = "percentile")` also returns 0.7505 without a warning, although 188 of its 501 draws are below -15, while the matching percentile CI is refused with a warning. (Known f8 is the same pattern for the *parametric* bootstrap. This one is the jackknife and nonparametric-bootstrap p-value.)
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  library(EDI)
  set.seed(44); n = 150
  X = data.frame(age = round(rnorm(n, 40, 12)))
  des = DesignFixedBernoulli$new(n = n, response_type = "incidence", prob_T = 0.5, seed = 2)
  des$add_all_subjects_to_experiment(X); des$assign_w_to_all_subjects(); w = des$get_w()
  y = rbinom(n, 1, ifelse(w == 1, 0.02, 0.12)); des$add_all_subject_responses(y)
  table(w, y)                                    # exactly 1 infection among vaccinated
  inf = InferenceIncidLogRegr$new(des)
  inf$compute_estimate()                         # -2.82, no warning
  inf$compute_jackknife_std_error()              # about 22, no warning
  inf$compute_jackknife_estimate()               # +18.18, no warning
  inf$compute_jackknife_wald_confidence_interval()   # about (-25, 61), no warning
  inf$set_seed(1)
  inf$compute_subsampling_confidence_interval(B = 501, show_progress = FALSE)  # NA + warning naming separated draws
  inf$set_seed(1)
  inf$compute_bootstrap_two_sided_pval(B = 501, type = "percentile", show_progress = FALSE)  # 0.75, no warning
  df = data.frame(y, w, X)
  loo = sapply(1:n, function(i) coef(suppressWarnings(glm(y ~ w + age, binomial, df[-i, ])))["w"])
  range(loo)                                     # -18.99 -2.69: one separated replicate
  ```
- Workaround used, if any: Use a risk-difference class (Newcombe jackknife: estimate -0.140, CI (-0.228, -0.052)) or the exact OR methods.

### F7: On zero-cell data, `compute_lik_ratio_bootstrap_confidence_interval()` of `InferenceIncidLogRegr` returns `c(NA, 514.3)` for the log OR. Its warning says the interval "returned NA", the upper bound of +514 is absurd (exact upper bound -0.62), and the interval contains 0 although the same class's bootstrap LR p-value at 0 is 0.01
- Kind: inconsistency
- Expected: `?InferenceParamBootstrap`, `compute_lik_ratio_bootstrap_confidence_interval()`: the method "Inverts `compute_lik_ratio_bootstrap_two_sided_pval`", so the interval should exclude every value that p-value rejects, including 0 (p = 0.01 = 2/(B+1) < 0.05). With no events in the treated arm, the sensible answer is `(-Inf, u)` with `u < 0`, or `c(NA, NA)` if the bound cannot be found, which is what the warning claims. Following the warning ("A larger B may help") should change something.
- Observed:
  ```
      2.5%    97.5%
        NA 514.3297
  Warning: InferenceIncidLogRegr: parametric-bootstrap likelihood-ratio confidence interval returned NA (reason: lik_ratio_bootstrap_ci_bound_not_found). No value within the search radius had a bootstrap p-value below alpha = 0.05, or the p-values there were NA. A larger B may help.
  ```
  `B = 499` gives exactly the same `NA 514.3297` and the same warning. `compute_lik_ratio_bootstrap_two_sided_pval(B = 199)` = 0.01. Reference: `fisher.test` exact log-OR CI `(-Inf, -0.6229)`. The 514 is presumably the end of a bisection seeded with the separated Wald interval (about ±20 000), since the page says the search is "seeded with the Wald interval". It is reported as a finite upper bound and nothing marks it as unreliable.
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  library(EDI)
  set.seed(2026)
  n = 150
  X = data.frame(age = round(rnorm(n, 40, 12)))
  des = DesignFixediBCRD$new(n = n, response_type = "incidence", prob_T = 0.6, seed = 11)
  des$add_all_subjects_to_experiment(X)
  des$assign_w_to_all_subjects()
  w = des$get_w()
  y = rbinom(n, 1, 0.15); y[w == 1] = 0L          # no infections among the 90 vaccinated
  des$add_all_subject_responses(y)
  table(w, y)
  inf = InferenceIncidLogRegr$new(des, model_formula = ~ 1)
  inf$num_cores = 2L
  inf$set_seed(1)
  inf$compute_lik_ratio_bootstrap_confidence_interval(B = 199, show_progress = FALSE)   # NA 514.3 + warning "returned NA"
  inf$set_seed(1)
  inf$compute_lik_ratio_bootstrap_confidence_interval(B = 499, show_progress = FALSE)   # same, despite "A larger B may help"
  inf$set_seed(1)
  inf$compute_lik_ratio_bootstrap_two_sided_pval(B = 199, show_progress = FALSE)        # 0.01: rejects 0
  log(fisher.test(table(factor(w, 1:0), factor(y, 1:0)))$conf.int)                      # -Inf -0.6229
  ```
- Workaround used, if any: Use `InferenceIncidExactFisher$compute_exact_confidence_interval()`.
