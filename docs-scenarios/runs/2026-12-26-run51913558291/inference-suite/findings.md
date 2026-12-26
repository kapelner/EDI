# Findings: inference-suite (EDI 1.0.7)

### F1: On a sequential KK14 design the suite records every bootstrap refusal as "nonparametric_bootstrap is refused for this design (count response)", blaming the response type, while the real reason (a sequential design cannot be resampled) is only in the direct call's error
- Kind: useless message
- Expected (`?InferenceSuite`, `procedures`: "one a class does not offer on this design is recorded as `status = "refused"` with the reason"): the row's `message` gives the reason. The direct call gives it well: "compute_ci(procedure = edi_bootstrap()) cannot run on a DesignSeqOneByOneKK14 design. The nonparametric bootstrap and the randomization bootstrap resample subjects, which does not reproduce a sequential (DesignSeqOneByOne) design ... DesignSeqOneByOneBernoulli is the only exception."
- Observed: in `res$results`, all 15 classes' `boot` rows have `status = "refused"`, `reason = "not_offered"`, `message = "nonparametric_bootstrap is refused for this design (count response)"`. A count response is not the reason (the same classes bootstrap a count outcome on a fixed design, per the earlier runs on `DesignFixediBCRD`). Also the ZINB separation warning in the same table says "Consider randomization or bootstrap inference" on this design where the bootstrap is refused for every class.
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  library(EDI)
  set.seed(2026)
  n = 120
  X = data.frame(age = round(rnorm(n, 50, 10)), sev = rbinom(n, 1, 0.4))
  des = DesignSeqOneByOneKK14$new(response_type = "count", n = n, seed = 11)
  for (i in 1:n) des$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
  w = des$get_w()
  des$add_all_subject_responses(rnbinom(n, mu = exp(0.5 + 0.35 * w + 0.02 * (X$age - 50) + 0.5 * X$sev), size = 3))
  suite = InferenceSuite$new(des)
  set.seed(1)
  res = suite$run_all_inference(screen = TRUE, plots = FALSE, classes = "InferenceCountPoisson",
                                procedures = list(boot = edi_bootstrap(type = "percentile", B = 199)))
  unique(res$results[res$results$quantity %in% c("pval", "ci"), c("status", "reason", "message")])
  # direct call, for comparison: the informative message
  inf = InferenceCountPoisson$new(des, verbose = FALSE)
  tryCatch(inf$compute_ci(procedure = edi_bootstrap(type = "percentile", B = 199, seed = 1)),
           error = function(e) conditionMessage(e))
  ```
- Workaround used, if any: call the class directly to learn the real reason; use `edi_bootstrap(weights = "bayesian")`, which runs on this design.

### F2: With several `estimand` values, the live `screen = TRUE` table labels every row with the first estimand ("log rate ratio cond"), including the marginal mean-difference and marginal-ratio rows, while `print(res)` labels them correctly; the SE / df key cannot tell the estimands apart either
- Kind: inconsistency
- Expected (`?InferenceSuite`, `screen`; `?print.EDIInferenceSuiteResults`: "the same table `screen = TRUE` prints during the call itself", rows sorted by `estimand`): the live rows carry their own estimand, as `print(res)` and `get_results(wide = TRUE)` do.
- Observed (num_cores = 1, and the same with num_cores = 2): live table rows
  `Poisson ~. log rate ratio cond 0.144 0.139 ...`, `Poisson ~. log rate ratio cond 0.368 0.292 ...`, `Poisson ~. log rate ratio cond 0.144 0.114 ...`. The 0.368 row is the marginal mean difference (`get_results(wide = TRUE)$estimand == "marginal_mean_diff"`), the third is `marginal_ratio`. `print(res)` shows `marginal mean Δ` and `marginal ratio` for them. The key prints two lines both called `Poisson / wald` (`se = "CR2b"` and `se = "class_default"`) without the estimand, so a reader cannot tell which SE belongs to which row. The progress bar also counts the 3 estimand tasks of 1 class as "Classes 3/3".
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  library(EDI)
  set.seed(2026)
  n = 120
  X = data.frame(age = round(rnorm(n, 50, 10)), sev = rbinom(n, 1, 0.4))
  des = DesignSeqOneByOneKK14$new(response_type = "count", n = n, seed = 11)
  for (i in 1:n) des$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
  w = des$get_w()
  des$add_all_subject_responses(rnbinom(n, mu = exp(0.5 + 0.35 * w + 0.02 * (X$age - 50) + 0.5 * X$sev), size = 3))
  suite = InferenceSuite$new(des)
  set.seed(3)
  res = suite$run_all_inference(screen = TRUE, plots = FALSE, num_cores = 1L,
    classes = "InferenceCountPoisson", procedures = list(wald = edi_wald()),
    estimand = c("conditional", "marginal_mean_diff", "marginal_ratio"))
  print(res)
  suite$get_results(wide = TRUE)[, c("estimand", "estimate", "se")]
  ```
- Workaround used, if any: read the estimand from `print(res)` or `get_results(wide = TRUE)`, not from the live table.

### F3: Under `estimand = "marginal_mean_diff"`, a randomization p-value at `delta != 0` silently tests a log-scale shift, not a difference in means, although `?edi_estimand` says the shift is additive for a difference and on the estimate's scale
- Kind: false docs
- Expected (`?edi_estimand`, Details: "The estimand also sets the scale of the randomization families' sharp-null shift (additive for a difference, multiplicative for a ratio, logit for an odds ratio), so `delta`, randomization p-values and interval bounds are on the estimate's scale"): `compute_pval(delta = d, estimand = "marginal_mean_diff", procedure = edi_randomization())` tests a mean difference of `d`; at `d` equal to the point estimate the p-value should be near 1. Otherwise (as `?edi_wald` Details says: "count ... responses shift additively after the log transform ... whatever the estimand", and the CI refusal says "The randomization ... p-values at delta = 0 remain available") a nonzero `delta` should be refused like the CI is.
- Observed: the marginal mean difference is 0.3677 (matches g-computation from `glm(poisson)`: 0.36766). With `delta = 0.3677` the p-value is 0.292 (the conditional/log-scale test at the same delta gives 0.272); with `delta = 0.1442` (the log rate ratio) it is 0.764. So `delta` is read as a log rate ratio, without a warning, while the CI for the same estimand is refused: "Randomization confidence intervals are not supported for InferenceCountPoisson under estimand = "marginal_mean_diff": the interval inverts a sharp-null shift on the response-transformation scale (logit for proportion, log for count), so its bounds are not on the scale of the marginal estimand. Use edi_wald() or edi_bootstrap(), or estimand = "conditional". ..." The two help pages contradict each other. (The message also suggests `edi_bootstrap()`, which this KK14 design refuses for every class, see F1.)
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  library(EDI)
  set.seed(2026)
  n = 120
  X = data.frame(age = round(rnorm(n, 50, 10)), sev = rbinom(n, 1, 0.4))
  des = DesignSeqOneByOneKK14$new(response_type = "count", n = n, seed = 11)
  for (i in 1:n) des$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
  w = des$get_w()
  des$add_all_subject_responses(rnbinom(n, mu = exp(0.5 + 0.35 * w + 0.02 * (X$age - 50) + 0.5 * X$sev), size = 3))
  p = InferenceCountPoisson$new(des, verbose = FALSE); p$num_cores = 1L
  est_md = as.numeric(p$compute_estimate(estimand = "marginal_mean_diff")); est_md   # 0.3677
  rp = function(d, e) as.numeric(p$compute_pval(delta = d, estimand = e,
          procedure = edi_randomization(r = 499, seed = 1, statistic = "estimate")))
  rp(est_md, "marginal_mean_diff")   # 0.292, expected near 1
  rp(est_md, "conditional")          # 0.272 (log-scale shift)
  rp(0.1442261, "marginal_mean_diff")# 0.764
  tryCatch(p$compute_ci(estimand = "marginal_mean_diff", procedure = edi_randomization(r = 499, seed = 1)),
           error = function(e) conditionMessage(e))
  ```
- Workaround used, if any: use randomization only at `delta = 0` for marginal estimands; use Wald for their intervals.

### F4: A request that a class refuses entirely (no p-value, no CI) is reported with task `status = "ok"`, and `summary()` says "refused: 0" although the long table has refused calls
- Kind: inconsistency
- Expected (`?InferenceSuite`, `procedures`: "one a class does not offer on this design is recorded as `status = "refused"` with the reason"; `?summary.EDIInferenceSuiteResults`: "counts by `status`"): a request whose every call was refused counts as refused in the wide `status` and in `summary()`.
- Observed: for `InferenceAllSimpleWilcox` with `jk` and `lr`, and `InferenceCountNegBin` with `jk`, the wide view has `pval = NA`, `pval_status = "refused"`, `ci_status = "refused"` but `status = "ok"`; `table(res$results$status)` gives `ok 18, refused 6`, while `summary(res)` prints `ok: 6`, `refused: 0`. In the main 15-class run, 33 p-value calls and 36 CI calls were refused (every `boot` request, see F1) and `summary()` said `ok: 90`, `refused: 0`. Only the estimate (and the default SE) of those rows ran.
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  library(EDI)
  set.seed(2026)
  n = 120
  X = data.frame(age = round(rnorm(n, 50, 10)), sev = rbinom(n, 1, 0.4))
  des = DesignSeqOneByOneKK14$new(response_type = "count", n = n, seed = 11)
  for (i in 1:n) des$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
  w = des$get_w()
  des$add_all_subject_responses(rnbinom(n, mu = exp(0.5 + 0.35 * w + 0.02 * (X$age - 50) + 0.5 * X$sev), size = 3))
  suite = InferenceSuite$new(des)
  set.seed(1)
  res = suite$run_all_inference(screen = TRUE, plots = FALSE, num_cores = 1L,
    classes = c("InferenceCountNegBin", "InferenceAllSimpleWilcox"),
    procedures = list(wald = edi_wald(), jk = edi_wald(se = edi_jackknife()), lr = "lik_ratio"))
  W = suite$get_results(wide = TRUE)
  W[, c("inference_class", "request", "pval", "pval_status", "ci_status", "status")]
  table(res$results$status)   # ok 18, refused 6
  summary(res)                # ok: 6, refused: 0
  ```
- Workaround used, if any: count refusals from `pval_status` / `ci_status` or the long table's `status`.

