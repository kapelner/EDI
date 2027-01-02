# Findings (EDI 1.0.7, factorial area, run 2027-01-02)

### F1: `get_procedure_validity()` on a fitted object says the randomization test is not supported (`rand` row missing by default, `supported = FALSE` when asked), although `supports("randomization_test")` is TRUE, the test runs, and the same lookup by design class name says `supported = TRUE`
- Kind: inconsistency
- Expected (and where the docs say so: help topic or vignette + section): `?Inference`, `get_procedure_validity()`: "Look up what EDI's validity registry says about the inference procedures this object supports by default". `?get_inference_procedure_validity` Details: the object method is "the same lookup on a fitted object, including the realised effective sample size". "Which procedures a class supports is decided from its capabilities only; a specific design or object can rule out more." The object does not rule out the randomization test: it runs. So the `rand` row (regime `finite_sample`, size order `exact`) should be listed with `supported = TRUE`. It is the only finite-sample procedure the object has.
- Observed: on a `DesignFixedFactorial` (and on the `DesignFixedBlocking` main-effect design of the 2 x 2 recipe), `InferenceIncidRiskDiff$get_procedure_validity()` lists only `wald, jackknife, bayes_boot, bootstrap`. `get_procedure_validity(procedure = "rand")` and `get_inference_procedure_validity(d, "InferenceIncidRiskDiff", "rand")` return `rand  FALSE  finite_sample`. `get_inference_procedure_validity("DesignFixedFactorial", "InferenceIncidRiskDiff")` (class name, no data) lists `wald, rand, rand_bootstrap, jackknife, bayes_boot, bootstrap`, all `TRUE`. Meanwhile `inf$supports("randomization_test")` is `TRUE` and `compute_pval(procedure = edi_randomization(r = 199))` returns p = 0.15. The same happens for `InferenceIncidGCompRiskDiff` and `InferenceIncidCMH` (their `capabilities()` include `randomization_test` and `randomization_bootstrap`; neither is in the validity table).
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  library(EDI); set_num_cores(2)
  set.seed(1); n = 40
  d = DesignFixedFactorial$new(n = n, response_type = "incidence", factors = list(subject_line = 2), verbose = FALSE)
  d$add_all_subjects_to_experiment(data.frame(age = rnorm(n))); d$assign_w_to_all_subjects()
  d$add_all_subject_responses(rbinom(n, 1, 0.3))
  inf = InferenceIncidRiskDiff$new(d, verbose = FALSE)
  inf$get_procedure_validity()$expectation[, c("procedure", "supported", "regime")]   # no rand row
  inf$get_procedure_validity(procedure = "rand")$expectation[, c("procedure", "supported")]  # rand FALSE
  inf$supports("randomization_test")                                                  # TRUE
  inf$set_seed(1); inf$compute_pval(procedure = edi_randomization(r = 199))           # works
  get_inference_procedure_validity("DesignFixedFactorial", "InferenceIncidRiskDiff")$expectation[, c("procedure", "supported")]  # rand TRUE
  ```
- Workaround used, if any: used `supports()` / `capabilities()` to decide which procedures to run and ignored the validity table's `supported` column.

### F2: `?Inference` says `get_procedure_validity()` always returns `measured = NULL` ("no measured calibration values are shipped yet"), but on a `DesignFixedBlocking` it returns a 6-row calibration table
- Kind: false docs
- Expected (and where the docs say so: help topic or vignette + section): `?Inference`, `get_procedure_validity()`, Returns: "A list with `expectation` ..., `measured` (`NULL`: no measured calibration values are shipped yet) and `measured_note`." (`?get_inference_procedure_validity` Value instead describes a calibration table from "the latest complete calibration campaign shipped with EDI".)
- Observed: `InferenceIncidRiskDiff$new(d)$get_procedure_validity()$measured` on a `DesignFixedBlocking` is a `data.frame` of 6 obs. of 22 variables (campaign `2026-11-15-e36c7710`, size 0.041 / coverage 0.959 at n = 200), and `measured_note` is `NULL`. On a `DesignFixedFactorial` it is `NULL` with a note. So the two help pages contradict each other, and the method page is wrong.
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  library(EDI); set_num_cores(2)
  set.seed(2); n = 200
  B = rep(0:1, n / 2); A = integer(n)
  for (b in 0:1) { i = which(B == b); A[sample(i, length(i) / 2)] = 1L }
  y = rbinom(n, 1, 0.2 + 0.1 * A)
  d = DesignFixedBlocking$new(n = n, response_type = "incidence", strata_cols = "B", verbose = FALSE)
  d$add_all_subjects_to_experiment(data.frame(B = factor(B), age = rnorm(n)))
  d$assign_w_to_all_subjects(w_precomputed = A); d$add_all_subject_responses(y)
  v = InferenceIncidRiskDiff$new(d, verbose = FALSE)$get_procedure_validity()
  dim(v$measured); v$measured_note
  ```
- Workaround used, if any: none needed; read `measured` when it is not NULL.

### F3: `estimate_type = "jackknife_bc"` is listed by `get_supported_estimate_types()` and accepted by `compute_estimate()`, but every `compute_ci()` / `compute_pval()` / `compute_se()` procedure refuses it, including the jackknife-Wald whose own interval is built on that estimate
- Kind: documented option fails
- Expected (and where the docs say so: help topic or vignette + section): `?Inference`, `compute_ci()` / `compute_pval()` / `compute_se()` / `get_summary()` arguments: "`estimate_type`: `"auto"` or one of `$get_supported_estimate_types()`". `get_supported_estimate_types()`: "The point-estimate types this object can be requested with the verbs' `estimate_type` argument", and it returns `"raw" "jackknife_bc"` for `InferenceIncidRiskDiff`. `?edi_wald` `df`: the jackknife-Wald estimate is "the bias-corrected jackknife estimate". So at least `procedure = edi_wald(se = edi_jackknife())` should accept `estimate_type = "jackknife_bc"`.
- Observed (main-effect design of the 2 x 2 recipe, `InferenceIncidRiskDiff`):
  - `compute_ci(estimate_type = "jackknife_bc")`: `edi_wald(se = "class_default", df = "class_default", information = "not_applicable") is not available under estimate_type = "jackknife_bc": that type has no standard error of its own (class registry).`
  - `compute_ci(estimate_type = "jackknife_bc", procedure = edi_wald(se = edi_jackknife()))`: `edi_wald(se = edi_jackknife(unit = "observation_within_block"), df = "class_default", ...) is not available under estimate_type = "jackknife_bc": that type has no standard error of its own (class registry).` The SE asked for is the jackknife, which is this type's own SE.
  - `edi_wald(se = "HC2")`: "the sandwich SE describes the raw least-squares fit only"; `edi_bootstrap()` / `edi_randomization()`: "that estimate is itself a resampling estimate".
  - `compute_se(estimate_type = "jackknife_bc")` is refused the same way. `get_summary(estimate_type = "jackknife_bc")` prints the estimate with SE, p-value and CI all `NA`.
  None of the messages names a procedure that would work.
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  library(EDI); set_num_cores(2)
  set.seed(3); n = 60
  B = rep(0:1, n / 2); A = integer(n)
  for (b in 0:1) { i = which(B == b); A[sample(i, length(i) / 2)] = 1L }
  age = rnorm(n); y = rbinom(n, 1, plogis(-1 + A + age))
  d = DesignFixedBlocking$new(n = n, response_type = "incidence", strata_cols = "B", verbose = FALSE)
  d$add_all_subjects_to_experiment(data.frame(B = factor(B), age = age))
  d$assign_w_to_all_subjects(w_precomputed = A); d$add_all_subject_responses(y)
  inf = InferenceIncidRiskDiff$new(d, verbose = FALSE)
  inf$get_supported_estimate_types()                      # "raw" "jackknife_bc"
  inf$compute_estimate(estimate_type = "jackknife_bc")    # works
  tr = function(e) tryCatch(e, error = conditionMessage)
  tr(inf$compute_ci(estimate_type = "jackknife_bc"))
  tr(inf$compute_ci(estimate_type = "jackknife_bc", procedure = edi_wald(se = edi_jackknife())))
  tr(inf$compute_pval(estimate_type = "jackknife_bc", procedure = edi_wald(se = edi_jackknife())))
  tr(inf$compute_se(estimate_type = "jackknife_bc"))
  ```
- Workaround used, if any: `compute_ci(procedure = edi_wald(se = edi_jackknife()))` with the default `estimate_type`. It is centred on the bias-corrected estimate anyway (F4).

### F4: The jackknife-Wald interval and p-value are centred on the jackknife bias-corrected estimate, but the result is labelled `estimate: raw` (`attr(, "estimate_type") == "raw"`), and that centre is not `compute_estimate()`
- Kind: inconsistency
- Expected (and where the docs say so: help topic or vignette + section): `?edi_wald` `df` says the jackknife-Wald estimate is "the bias-corrected jackknife estimate". The result's printed `estimate:` field and its `estimate_type` attribute should then say `jackknife_bc`. If they say `raw`, the interval should be centred on the raw estimate. Taken with F3, a user cannot ask for the bias-corrected interval explicitly, and cannot tell that the default one is bias-corrected.
- Observed (n = 60 repro): raw estimate 0.2620601, jackknife_bc 0.2608769, jackknife SE 0.1226417. `compute_ci(procedure = edi_wald(se = edi_jackknife()))` = `[0.01538, 0.5064]`, midpoint 0.2608769 (= bc ± t(58)·SE exactly; raw ± t·SE would be [0.01657, 0.5076]). It prints `estimate: raw` and `attr(ci, "estimate_type")` is `"raw"`. `compute_pval()` with the same procedure = 0.03767 = 2·pt(-|bc/SE|, 58), while the raw value would give 0.03684.
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  library(EDI); set_num_cores(2)
  set.seed(3); n = 60
  B = rep(0:1, n / 2); A = integer(n)
  for (b in 0:1) { i = which(B == b); A[sample(i, length(i) / 2)] = 1L }
  age = rnorm(n); y = rbinom(n, 1, plogis(-1 + A + age))
  d = DesignFixedBlocking$new(n = n, response_type = "incidence", strata_cols = "B", verbose = FALSE)
  d$add_all_subjects_to_experiment(data.frame(B = factor(B), age = age))
  d$assign_w_to_all_subjects(w_precomputed = A); d$add_all_subject_responses(y)
  inf = InferenceIncidRiskDiff$new(d, verbose = FALSE)
  raw = inf$compute_estimate(); bc = inf$compute_estimate(estimate_type = "jackknife_bc")
  ci = inf$compute_ci(procedure = edi_wald(se = edi_jackknife()))
  c(raw = raw, bc = bc, ci_mid = mean(ci)); attr(ci, "estimate_type"); ci
  ```
- Workaround used, if any: none; report the jackknife-Wald interval as centred on the bias-corrected estimate.

### F5: `InferenceSuite$run_all_inference()` refuses every randomization p-value for an incidence response ("randomization procedures are not run for incidence responses"), while the same class's `compute_pval(procedure = edi_randomization())` runs it on the same design
- Kind: inconsistency
- Expected (and where the docs say so: help topic or vignette + section): `?InferenceSuite`, `run_all_inference()`, `procedures`: a named list such as `list(rand = edi_randomization(r = 999))` runs that procedure for each class. The page says nothing about incidence responses being excluded. `?Inference` / the factorial article: `compute_pval(procedure = edi_randomization())` works on these designs, and `inf$supports("randomization_test")` is TRUE. (Known finding `ds-factorial-44358267779-f1`, now closed, was the direct-verb version of this refusal. The direct verb is fixed; the suite still refuses.)
- Observed: direct call `inf$compute_pval(procedure = edi_randomization(r = 199))` gives `p-value (two.sided, H0: effect = 0): 0.02`. In the suite, the `pval` row has `status = "refused"`, `value = NA`, message `randomization procedures are not run for incidence responses`. The same happens for RiskDiff, GCompRiskDiff, CMH and LogRegr on the 2 x 2 main-effect `DesignFixedBlocking`. (The `ci` refusal, "randomization CIs are disabled for incidence responses", does match the direct verb.)
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  library(EDI); set_num_cores(2)
  set.seed(4); n = 80
  d = DesignFixedFactorial$new(n = n, response_type = "incidence", factors = list(subject_line = 2), verbose = FALSE)
  d$add_all_subjects_to_experiment(data.frame(age = rnorm(n))); d$assign_w_to_all_subjects()
  d$add_all_subject_responses(rbinom(n, 1, 0.2 + 0.3 * d$get_w()))
  inf = InferenceIncidRiskDiff$new(d, verbose = FALSE)
  inf$set_seed(1); print(inf$compute_pval(procedure = edi_randomization(r = 199)))   # works
  set.seed(1)
  res = InferenceSuite$new(d)$run_all_inference(screen = FALSE, html = TRUE, plots = FALSE, output_dir = tempdir(),
          classes = "InferenceIncidRiskDiff", procedures = list(rand = edi_randomization(r = 199)))
  r = res$results; r[r$quantity %in% c("pval", "ci"), c("quantity", "value", "status", "message")]
  ```
- Workaround used, if any: call `compute_pval(procedure = edi_randomization())` on each class directly.
