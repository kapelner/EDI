# Findings: simulation-framework (run 2026-12-05)

### F1: For `response_type = "incidence"`, `SimulationFramework` scores the risk-ratio classes (`InferenceIncidGCompRiskRatio`, `InferenceIncidModifiedPoisson`) against the logit-scale `betaT`, so their coverage is 0 even under the null and their MSE is meaningless
- Kind: inconsistency
- Expected (and where the docs say so: help topic or vignette + section): `?SimulationFramework` Details says coverage is "proportion of reps where beta_T lies inside the CI" and `make_estimand_fn` says the default ground truth passes through an "is_mean_diff gate". After the fix of the known risk-difference case (`ds-simulation-framework-44883784401-f10`) the risk-difference classes (`InferenceIncidRiskDiff`, `InferenceIncidGCompRiskDiff`, `InferenceIncidMiettinenNurminenRiskDiff`) are now scored against a marginal risk difference (true_estimand 0.1975 at betaT = 1). The risk-ratio classes should get a ground truth on their own scale too (risk ratio 1 / log risk ratio 0 under the null, the marginal RR / log RR under the alternative), or the report should mark their coverage/MSE as not available. The help page says nothing about which classes get which truth.
- Observed (exact output, including the exact message text): no warning. At betaT = 0, `InferenceIncidGCompRiskRatio` estimates are about 1 (a risk ratio, CI about 0.77 to 1.27) but `true_estimand` is 0, so coverage = 0.000 and MSE = 0.995. At betaT = 1, `InferenceIncidModifiedPoisson` estimates a log risk ratio of about 0.33 (CI 0.11 to 0.55) but `true_estimand` is 1 (the logit-scale betaT), so coverage = 0.000; `InferenceIncidGCompRiskRatio` has true_estimand 1 against an RR of about 1.40, coverage 0.167. The RD class in the same run gets true_estimand 0.1975 and coverage 0.95. Summary rows (asymp_ci):
  ```
    betaT                     inference         MSE  coverage
  1     0  InferenceIncidGCompRiskRatio 0.994921259 0.0000000
  3     0 InferenceIncidModifiedPoisson 0.013552971 1.0000000
  5     0        InferenceIncidRiskDiff 0.003271570 1.0000000
  7     1  InferenceIncidGCompRiskRatio 0.189591167 0.1666667
  9     1 InferenceIncidModifiedPoisson 0.461917067 0.0000000
  11    1        InferenceIncidRiskDiff 0.004443174 0.9500000
  ```
  With 200 reps at n = 200 the same pattern holds (GCompRiskRatio coverage 0.000 at betaT = 0 and 0.165 at betaT = 1; ModifiedPoisson 0.000 at betaT = 1).
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  library(EDI)
  s = SimulationFramework$new(response_type = "incidence",
    design_classes_and_params = list(DesignFixediBCRD = list()),
    inference_classes_and_params = list(InferenceIncidGCompRiskRatio = list(),
                                        InferenceIncidModifiedPoisson = list(),
                                        InferenceIncidRiskDiff = list()),
    inference_types_and_params = list(asymp_ci = list(), asymp_pval = list()),
    n = 200L, p = 2L, betaT = c(0, 1), Nrep_W = 60L, seed = 5L, num_cores = 1L,
    results_filename = tempfile(fileext = ".csv"), continue_from_last_result_row = FALSE, verbose = FALSE)
  s$run()
  rp = SimulationFrameworkReport$new(s)
  sm = as.data.frame(rp$summarize())
  print(sm[sm$inference_type == "asymp_ci", c("betaT", "inference", "MSE", "coverage")])
  r = as.data.frame(rp$get_results()); r = r[r$inference_type == "asymp_ci", ]
  print(aggregate(cbind(estimate, ci_lo, ci_hi, true_estimand) ~ betaT + inference, data = r, FUN = mean))
  ```
- Workaround used, if any: read only `power`/`size` for these classes (their p-values test the right null), or run them in a separate simulation with a `make_estimand_fn` that returns the marginal (log) risk ratio. `make_estimand_fn` overrides the truth for every class in the run, so RD and RR classes cannot share one run.

### F2: For `response_type = "survival"`, `betaT` multiplies each subject's Weibull *shape*, which gives crossing hazards, yet every survival class (Cox log HR, Weibull AFT, RMST/KM differences) is scored against `betaT`; the docs only say the effect is "log-multiplicative", so a planner cannot tell what effect size they are powering for
- Kind: inconsistency
- Expected (and where the docs say so: help topic or vignette + section): `?SimulationFramework` Details: "Treatment effects are applied per-subject: additive on the linear/logit/ordinal scale, log-multiplicative for count and survival"; `betaT`: "log-multiplicative for 'count' and 'survival'"; coverage = "proportion of reps where beta_T lies inside the CI". A reader takes this to mean `betaT` is a log hazard ratio or a log time ratio, so that `InferenceSurvivalCoxPHRegr` (or `InferenceSurvivalWeibullRegr`) estimates `betaT` and its coverage is near 95%. The planning-a-study article points to `?SimulationFramework` for "outcome types beyond these two".
- Observed (exact output, including the exact message text): no warning. With a constant `y_linear_model = log(1.5)`, `betaT = log(2)`, `prob_censoring = 0`, n = 4000, separate Weibull fits per arm give control shape 1.48 / scale 2.01 and treated shape 3.00 / scale 2.00. So the shape is `exp(y_linear_model + betaT * w)` and the scale is `k_survival`, which the help page calls a "scale" while it calls `survival_clamp` a "minimum Weibull shape". The Cox log HR on the same data is 0.219, not log(2) = 0.693. In the default DGP (linear `y_linear_model` from X), shapes differ by subject and times range from about 1e-12 to about 10,000. With n = 100, 100 reps, betaT = c(0, 0.5), DesignFixediBCRD, the asymp_ci / asymp_pval summary is:
  ```
     betaT                           inference      MSE coverage  power   size  mean estimate
  1    0.0          InferenceSurvivalCoxPHRegr 6.37e-02     0.92     NA 0.0800   0.0148
  4    0.0 InferenceSurvivalRestrictedMeanDiff 5.69e+03     0.98     NA 0.0200  -7.78
  6    0.5          InferenceSurvivalCoxPHRegr 2.13e-01     0.61 0.0900     NA   0.111
  8    0.5            InferenceSurvivalLogRank 2.26e-01     0.24 0.0800     NA   0.0577
  10   0.5        InferenceSurvivalWeibullRegr 9.64e-01     0.50 0.1800     NA  -0.282
  ```
  "Power" at betaT = 0.5 (0.09 for Cox) is about the same as the size at betaT = 0 (0.08), and the Weibull AFT estimate has the opposite sign to the Cox estimate, so the coverage, MSE and power columns do not describe any effect a trialist would name.
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  library(EDI); library(survival)
  gen = function(state, rep) { X = data.frame(x1 = rnorm(state$n)); list(X = X, y_linear_model = rep(log(1.5), state$n)) }
  s = SimulationFramework$new(response_type = "survival",
    design_classes_and_params = list(DesignFixediBCRD = list()),
    inference_classes_and_params = list(InferenceSurvivalCoxPHRegr = list()),
    inference_types_and_params = list(asymp_ci = list(), asymp_pval = list()),
    n = 4000L, p = 1L, betaT = log(2), Nrep_W = 1L, seed = 3L, num_cores = 1L, keep_all_intermediate_data = TRUE,
    prob_censoring = 0, custom_replication_data_generator = gen,
    results_filename = tempfile(fileext = ".csv"), continue_from_last_result_row = FALSE, verbose = FALSE)
  s$run()
  des = s$get_all_intermediate_data()[[1]]$designs[[1]]
  y = des$get_effective_time(); w = des$get_w()
  for (a in 0:1) { f = survreg(Surv(y[w == a]) ~ 1, dist = "weibull")
    cat("arm", a, "shape", 1 / f$scale, "scale", exp(coef(f)), "\n") }   # shape 1.5 vs 3.0, scale 2 vs 2
  r = as.data.frame(SimulationFrameworkReport$new(s)$get_results())
  print(r[r$inference_type == "asymp_ci", c("estimate", "ci_lo", "ci_hi", "true_estimand")])  # 0.181 (CI 0.115 to 0.247) vs truth 0.693
  ```
- Workaround used, if any: none inside the framework. Use `custom_apply_treatment_and_noise` to generate proportional-hazards data with a known log HR, or read only `size` for survival classes.

### F3: For `response_type = "count"` and `"proportion"`, the mean-difference class `InferenceAllSimpleMeanDiffPooledVar` is scored against the log-scale / logit-scale `betaT` (proportion coverage 0.000), although incidence risk-difference classes now get a risk-difference ground truth
- Kind: inconsistency
- Expected (and where the docs say so: help topic or vignette + section): `?SimulationFramework` (`make_estimand_fn`: the default truth passes an "is_mean_diff gate"). For incidence, the run now gives `InferenceIncidRiskDiff` a marginal risk-difference truth (0.1975 at betaT = 1, see F1). By the same logic a count mean difference should be scored against the marginal mean-count difference, or its coverage/MSE should be NA.
- Observed (exact output, including the exact message text): no warning. betaT = 0.5, n = 100, 100 reps: the mean-difference estimate averages 1.020 while `true_estimand` = 0.5, so MSE = 0.723 (mostly squared bias; Poisson regression in the same run has MSE 0.018). Coverage is still 0.88 only because the CI is wide.
  ```
    betaT                           inference    estimate true_estimand covers
  2   0.5 InferenceAllSimpleMeanDiffPooledVar  1.02020000           0.5   0.88
  4   0.5               InferenceCountPoisson  0.51983145           0.5   0.95
  ```
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  library(EDI)
  s = SimulationFramework$new(response_type = "count",
    design_classes_and_params = list(DesignFixediBCRD = list()),
    inference_classes_and_params = list(InferenceAllSimpleMeanDiffPooledVar = list(), InferenceCountPoisson = list()),
    inference_types_and_params = list(asymp_ci = list(), asymp_pval = list()),
    n = 100L, p = 2L, betaT = c(0, 0.5), Nrep_W = 100L, seed = 9L, num_cores = 1L,
    results_filename = tempfile(fileext = ".csv"), continue_from_last_result_row = FALSE, verbose = FALSE)
  s$run()
  rp = SimulationFrameworkReport$new(s)
  r = as.data.frame(rp$get_results()); r = r[r$inference_type == "asymp_ci", ]
  r$covers = r$ci_lo <= r$true_estimand & r$true_estimand <= r$ci_hi
  print(aggregate(cbind(estimate, true_estimand, covers) ~ betaT + inference, data = r, FUN = mean))
  sm = as.data.frame(rp$summarize()); print(sm[sm$inference_type == "asymp_ci", c("betaT", "inference", "MSE", "coverage")])
  # proportion: same class, coverage 0
  s2 = SimulationFramework$new(response_type = "proportion",
    design_classes_and_params = list(DesignFixediBCRD = list()),
    inference_classes_and_params = list(InferenceAllSimpleMeanDiffPooledVar = list(), InferencePropBetaRegr = list()),
    inference_types_and_params = list(asymp_ci = list(), asymp_pval = list()),
    n = 50L, p = 2L, betaT = 0.5, Nrep_W = 60L, seed = 4L, num_cores = 1L,
    results_filename = tempfile(fileext = ".csv"), continue_from_last_result_row = FALSE, verbose = FALSE)
  s2$run()
  r2 = as.data.frame(SimulationFrameworkReport$new(s2)$get_results()); r2 = r2[r2$inference_type == "asymp_ci", ]
  r2$covers = r2$ci_lo <= r2$true_estimand & r2$true_estimand <= r2$ci_hi
  print(aggregate(cbind(estimate, true_estimand, covers) ~ inference, data = r2, FUN = mean))
  ```
- Workaround used, if any: use `make_estimand_fn` in a separate run that contains only mean-difference classes.

### F4: Non-integer `n`, `Nrep_W` and `Nrep_Y_w` are accepted and silently truncated (`n = 30.5` runs n = 30, `Nrep_W = 2.9` runs 2 replications), although `Nrep_W = 0` is rejected with "must be a positive integer"
- Kind: silent change of your input
- Expected (and where the docs say so: help topic or vignette + section): `?SimulationFramework` arguments: `n` "Integer scalar or vector"; `Nrep_W` "Positive integer"; `Nrep_Y_w` "Positive integer". The constructor already checks `Nrep_W` ("Nrep_W must be a positive integer" for 0 and -1), so 2.5 / 2.9 should fail the same check, or the rounding should be reported.
- Observed (exact output, including the exact message text): no error, warning or message. `Nrep_W = 2.5` and `Nrep_W = 2.9` both produce 2 result rows. `n = 30.5` with `Nrep_Y_w = 1.5` runs with `n` recorded as 30 and one response draw per w:
  ```
  Nrep_W = 2.5 -> reps run: 2
  Nrep_W = 2.9 -> reps run: 2
       rep     n    estimate
     <int> <int>       <num>
  1:     1    30  0.45378811
  2:     2    30  0.54875461
  3:     3    30 -0.05955742
  ```
  A planner who computes `Nrep_W` from the article's formula (`R = 1.96^2 * 0.8 * 0.2 / h^2`, which is not an integer) and forgets `ceiling()` gets fewer replications than they asked for, without being told.
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  library(EDI)
  for (nw in c(2.5, 2.9)) {
    s = SimulationFramework$new(response_type = "continuous",
      design_classes_and_params = list(DesignFixediBCRD = list()),
      inference_classes_and_params = list(InferenceContinOLS = list()),
      inference_types_and_params = list(asymp_pval = list()),
      n = 30.5, p = 2L, betaT = 0.5, Nrep_W = nw, Nrep_Y_w = 1.5, seed = 1L, num_cores = 1L,
      results_filename = tempfile(fileext = ".csv"), continue_from_last_result_row = FALSE, verbose = FALSE)
    s$run()
    r = SimulationFrameworkReport$new(s)$get_results()
    cat("Nrep_W =", nw, "-> rows:", nrow(r), " n recorded:", unique(r$n), "\n")
  }
  tryCatch(SimulationFramework$new(response_type = "continuous", Nrep_W = 0L,
           results_filename = tempfile(fileext = ".csv"), verbose = FALSE), error = function(e) conditionMessage(e))
  ```
- Workaround used, if any: pass integers (`as.integer(ceiling(R))`).
