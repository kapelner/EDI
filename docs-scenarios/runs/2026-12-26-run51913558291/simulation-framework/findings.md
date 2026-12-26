# Findings: simulation-framework (run 2026-12-26)

### F1: `SimulationFrameworkReport$new(<file>)` tests CI coverage against 1 - 0.05 even though the results file records the alpha each CI was built at (`alpha` column), so correctly calibrated 90% intervals get `coverage_pval` ≈ 0.002
- Kind: inconsistency
- Expected (and where the docs say so: help topic or vignette + section): `?SimulationFrameworkReport`, `$new()` argument `alpha`: "Coverage (and `coverage_pval`, the test of coverage = 1 - alpha) always uses the alpha the confidence intervals were built at, the framework's, whatever `alpha` is given here." `?SimulationFramework` (`inference_procedures`) lists `alpha` as a column of the long results, and the file does carry `alpha = 0.1` on every CI row. So the report has what it needs to test coverage against the level the intervals were built at, in file mode as well. The same help line adds "When loading from a file, defaults to `0.05` and is used for both." That sentence documents the behaviour. But it conflicts with "always uses the alpha the confidence intervals were built at", and it predates the `alpha` column now written to the file. A user who reloads a results file to report on it gets coverage flagged as miscalibrated without any warning.
- Observed: framework run at `alpha = 0.10` (CI rows have `alpha = 0.1`). The same results give these summaries:
  - `SimulationFrameworkReport$new(sim)`: coverage 0.9067, `coverage_pval` 0.773 (= `binom.test(272, 300, 0.90)`).
  - `SimulationFrameworkReport$new(sim, alpha = 0.05)`: power/size at 0.05, coverage_pval still 0.773 (correct, as documented).
  - `SimulationFrameworkReport$new("out/alpha10.csv")`: coverage 0.9067, `coverage_pval` 0.00197 (= `binom.test(272, 300, 0.95)`), and size/power also at 0.05. No message says that the file's CIs are 90% intervals.
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  library(EDI)
  f = tempfile(fileext = ".csv")
  sim = SimulationFramework$new(response_type = "continuous",
    design_classes_and_params = list(DesignFixediBCRD = list()),
    inference_classes_and_params = list(InferenceContinOLS = list()),
    n = 50L, p = 2L, betaT = 0, alpha = 0.10, Nrep_W = 200L,
    inference_procedures = list(wald = edi_wald()),
    results_filename = f, continue_from_last_result_row = FALSE, seed = 11L, num_cores = 1L, verbose = FALSE)
  sim$run()
  unique(na.omit(SimulationFrameworkReport$new(sim)$get_results()$alpha))       # 0.1 recorded per CI row
  cols = c("coverage", "n_cov", "coverage_pval", "size")
  as.data.frame(SimulationFrameworkReport$new(sim)$summarize())[, cols]        # coverage_pval vs 0.90
  as.data.frame(SimulationFrameworkReport$new(f)$summarize())[, cols]          # coverage_pval vs 0.95, no warning
  ```
- Workaround used, if any: pass `alpha =` explicitly when reporting from a file (`SimulationFrameworkReport$new(f, alpha = 0.10)` gives the correct 0.773). It can only be the same alpha for size and coverage.

### F2: A bare procedure-kind string in `inference_procedures` (`"wald"`, `"rand"`, `"exact"`, `"bootstrap"`) works only when its list name equals the kind; under any other name every call is recorded as `status = "refused"`, `reason = "not_offered"`, with the internal message "attempt to apply non-function", silently and even with `stop_on_error = TRUE`
- Kind: documented option fails
- Expected (and where the docs say so: help topic or vignette + section): `?SimulationFramework`, `inference_procedures`: "a named list of procedure specs (`edi_wald()`, ...; or a bare `InferenceSuite` procedure kind such as `"wald"`, `"exact"`, `"bootstrap"`, `"rand"`, shorthand for the class's default procedure of that kind ...). ... The list names are the request names". The list name is documented as just a label for the `request` column, so `list(w = "wald")` should run the class's Wald test under the request name `w`. If it cannot, it should be refused when the object is built, as an unknown kind (`list(foo = "waldo")`) already is.
- Observed: (InferenceContinOLS on DesignFixediBCRD, which offers all of these procedures)
  - `list(w = "wald")`, `list(rr = "rand")`, `list(boot = "bootstrap")`, `list(xx = "exact")`: every pval/ci row has `status = "refused"`, `reason = "not_offered"`, `message = "attempt to apply non-function"`, `procedure = NA`. `summarize()` then reports `power = NA`, `n_pow = 0`, `coverage = NA`, `n_cov = 0`. There is no warning or error, `get_errors()` is empty, and the default `stop_on_error = TRUE` does not stop the run.
  - `list(wald = "wald")`, `list(bootstrap = "bootstrap")`, `list(jackknife = "jackknife")` and the unnamed `list("wald", "rand")` all work (`status = "ok"`).
  - The long kind names work under any list name: `list(r = "randomization")`, `list(sub = "subsampling")` are `ok`.
  - `"refused"/"not_offered"` is also wrong on its face: the same class runs `edi_bootstrap()` under the name `boot`, and `inf$compute_pval(procedure = "bootstrap")` directly.
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  library(EDI)
  run = function(procs) {
    sim = SimulationFramework$new(response_type = "continuous",
      design_classes_and_params = list(DesignFixediBCRD = list()),
      inference_classes_and_params = list(InferenceContinOLS = list()),
      n = 50L, p = 2L, betaT = 0.7, Nrep_W = 2L, inference_procedures = procs,
      results_filename = tempfile(fileext = ".csv"), continue_from_last_result_row = FALSE,
      seed = 3L, num_cores = 1L, verbose = FALSE)      # stop_on_error = TRUE (default)
    sim$run()
    r = as.data.frame(SimulationFrameworkReport$new(sim)$get_results())
    unique(r[!is.na(r$request), c("request", "quantity", "status", "reason", "message")])
  }
  run(list(wald = "wald"))        # status ok
  run(list(w = "wald"))           # refused / not_offered / "attempt to apply non-function"
  run(list(boot = "bootstrap"))   # same
  run(list(r = "randomization"))  # ok: the long kind name works under any list name
  ```
- Workaround used, if any: use `edi_*()` spec objects (`list(boot = edi_bootstrap())`), or name the element exactly after the short kind.

### F3: The framework's default `B_boot = 201` is below what its default bootstrap (BCa) needs, so a default bootstrap request returns non-finite results in ~9% of replications at n = 50. At `num_cores > 1` the BCa warning is not passed on, so `summarize()` drops those replications without any message
- Kind: silent NA
- Expected (and where the docs say so: help topic or vignette + section): `?SimulationFramework`: `B_boot` "Bootstrap resamples per CI / p-value call ... Default `201`". `inference_procedures = NULL` "runs `wald`, `exact`, `bootstrap` and `rand`", and the bootstrap is "CI and p-value of the class's default bootstrap type (`edi_bootstrap()`)", which resolves to `type = 'bca'`. The BCa code itself warns at B = 201: "BCa adjustment on the boundary at B = 201: the nominal tail is only ~5.1 order statistics; increase B (>= 501 recommended) or use type = "percentile". The returned p-value is NA." So the documented defaults conflict. When some replications cannot be estimated, a planner should at least be told: dropping them changes which replications coverage and power are computed on.
- Observed: n = 50, 100 reps, `inference_procedures = list(bootstrap = "bootstrap", wald = "wald")`, default `B_boot`, `num_cores = 2`. Bootstrap `ci_status` is `nonest` ("the call returned a non-finite value") in 8/100 (AverageDiff) and 9/100 (ContinOLS) replications; Wald is 100/100 ok. Zero warnings reach the caller at `num_cores = 2` (counted with `withCallingHandlers`). At `num_cores = 1` the BCa boundary warning is raised. `summarize()` reports `n_cov = 92` / `91` and `n_pow = 92` / `91` with no note.
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  library(EDI)
  sim = SimulationFramework$new(response_type = "continuous",
    design_classes_and_params = list(DesignFixediBCRD = list()),
    inference_classes_and_params = list(InferenceAllSimpleAverageDiff = list()),
    n = 50L, p = 2L, betaT = 0.7, Nrep_W = 60L,                 # B_boot left at its default 201
    inference_procedures = list(bootstrap = edi_bootstrap()),
    results_filename = tempfile(fileext = ".csv"), continue_from_last_result_row = FALSE,
    seed = 3L, num_cores = 2L, verbose = FALSE, stop_on_error = FALSE)
  nw = 0
  withCallingHandlers(sim$run(), warning = function(w) { nw <<- nw + 1; invokeRestart("muffleWarning") })
  nw                                                            # 0 warnings at num_cores = 2
  rp = SimulationFrameworkReport$new(sim)
  table(as.data.frame(rp$get_results(wide = TRUE))$ci_status)   # some "nonest"
  as.data.frame(rp$summarize())[, c("coverage", "n_cov", "power", "n_pow")]   # n_cov < 60, no message
  ```
- Workaround used, if any: request `edi_bootstrap(type = "percentile")` (as the help example does), or raise `B_boot` to at least 501. Check `n_cov` / `n_pow` against `Nrep_W`.
