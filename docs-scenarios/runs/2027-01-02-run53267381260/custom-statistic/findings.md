# Findings: custom-statistic (EDI 1.0.7, run 2027-01-02)

### F1: `edi_randomization()` says `r` may be any integer >= 1, but `InferenceRandCustom$compute_pval()` then refuses r = 1..9 with a bare checkmate assertion that names neither the class nor the reason
- Kind: inconsistency
- Expected: `?edi_wald` (edi_randomization) validation message: "Legal values: auto, an integer >= 1"; `?InferenceRandCustom`: "Use `r >= 10`". The compute_ci refusal for a too-small `r` is a good model: it names the class, the verb, the rule and the legal values ("InferenceRandCustom$compute_ci(): invalid `r` = 9. ... needs r >= 40 ... Legal values: an integer >= 40."). The p-value refusal should be as explicit, and the spec's "Legal values" should not advertise values the class refuses.
- Observed: `edi_randomization(r = 5)` is accepted; `inf$compute_pval(procedure = edi_randomization(r = 5))` errors with `Assertion on 'r' failed: Element 1 is not >= 10.` (class `simpleError`, not `edi_invalid_argument` as the CI refusal and the spec refusals are).
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  library(EDI)
  print(tryCatch(edi_randomization(r = 0), error = conditionMessage))   # "... Legal values: auto, an integer >= 1."
  set.seed(1)
  des = DesignFixedBernoulli$new(n = 20, response_type = "continuous", verbose = FALSE)
  des$add_all_subjects_to_experiment(data.frame(x = rnorm(20)))
  des$assign_w_to_all_subjects()
  des$add_all_subject_responses(rnorm(20) + des$get_w())
  inf = InferenceRandCustom$new(des, custom_randomization_statistic_function =
    function(y, w, dead) mean(y[w == 1], trim = 0.2) - mean(y[w == 0], trim = 0.2))
  e1 = tryCatch(inf$compute_pval(procedure = edi_randomization(r = 5)), error = identity)
  print(class(e1)); print(conditionMessage(e1))   # simpleError, "Assertion on 'r' failed: Element 1 is not >= 10."
  e2 = tryCatch(inf$compute_ci(procedure = edi_randomization(r = 5)), error = identity)
  print(class(e2)); print(conditionMessage(e2))   # edi_invalid_argument, explicit message
  ```
- Workaround used, if any: use r >= 10 (p-value) and r >= 2/alpha (CI).

### F2: A statistic with a fourth required argument is accepted by the constructor, although the constructor checks the argument count and the docs say the function is called as `fn(y, w, dead)`; it then fails on first use with a bare R error
- Kind: accepted bad input
- Expected: article "The statistic function": "EDI calls the function as `fn(y, w, dead)`, so it must accept all three arguments"; the constructor already refuses `function(y, w)` ("must accept three arguments (y, w, dead) or `...`; it has 2"), so a function that cannot be called with three arguments (`function(y, w, dead, trim)` without a default) should be refused the same way at construction.
- Observed: `InferenceRandCustom$new()` succeeds; `compute_estimate()` then errors with `argument "trim" is missing, with no default` (class `evalError`), with no mention of the statistic contract.
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  library(EDI)
  set.seed(1)
  des = DesignFixedBernoulli$new(n = 20, response_type = "continuous", verbose = FALSE)
  des$add_all_subjects_to_experiment(data.frame(x = rnorm(20)))
  des$assign_w_to_all_subjects()
  des$add_all_subject_responses(rnorm(20) + des$get_w())
  print(tryCatch(InferenceRandCustom$new(des, custom_randomization_statistic_function = function(y, w) 1),
                 error = conditionMessage))        # refused: "... it has 2."
  inf = InferenceRandCustom$new(des, custom_randomization_statistic_function =
    function(y, w, dead, trim) mean(y[w == 1], trim = trim) - mean(y[w == 0], trim = trim))
  print(class(inf))                                  # accepted
  print(tryCatch(inf$compute_estimate(), error = function(e) c(class(e)[1], conditionMessage(e))))
  ```
- Workaround used, if any: give the extra argument a default (`trim = 0.2`), which works.

### F3: On an `InferenceCustomBoot` subclass, `get_supported_values("bootstrap", "type", "ci")` lists `"wald"`, `"symmetric"` and `"centered"`, but `compute_ci()` refuses all three as unsupported
- Kind: inconsistency
- Expected: `?Inference`, `get_supported_values()`: "The values of one choice argument of a procedure spec that this object accepts for a verb: exactly the values the verbs' argument check accepts". `vignette("extending-edi")` says the `InferenceCustomBoot` shell gives "the bootstrap p-value and confidence-interval methods".
- Observed: the getter returns 13 types ending in `"wald" "symmetric" "centered"`; `compute_ci(procedure = edi_bootstrap(type = "wald"))` (and `"symmetric"`, `"centered"`) fails with `InfTMBoot does not support this bootstrap procedure: edi_bootstrap(type = "wald") for compute_ci(); the class registry lists "percentile", "basic", "studentized", "bootstrap-t", "symmetric-percentile-t", "bca", "prepivoted", "double-bootstrap", "calibrated", "smoothed". (unsupported procedure, reason "bootstrap_type_not_supported")`. So the getter and the refusal message, both said to read the class registry, give different lists.
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  library(EDI); library(R6)
  set.seed(1)
  des = DesignFixedBernoulli$new(n = 30, response_type = "continuous", verbose = FALSE)
  des$add_all_subjects_to_experiment(data.frame(x = rnorm(30)))
  des$assign_w_to_all_subjects()
  des$add_all_subject_responses(rnorm(30) + des$get_w())
  InferenceCustomBoot = getFromNamespace("InferenceCustomBoot", "EDI")   # as in vignette("extending-edi")
  InfTMBoot = R6Class("InfTMBoot", inherit = InferenceCustomBoot, lock_objects = FALSE, public = list(
    fit = function(estimate_only = FALSE) {
      d = self$get_analysis_data()
      list(estimate = mean(d$y[d$w == 1], trim = 0.2) - mean(d$y[d$w == 0], trim = 0.2))
    }))
  ib = InfTMBoot$new(des)
  print(ib$get_supported_values("bootstrap", "type", "ci"))
  for (ty in c("percentile", "wald", "symmetric", "centered")) {
    res = tryCatch({ ib$compute_ci(procedure = edi_bootstrap(type = ty, B = 49, seed = 5)); "accepted" },
                   edi_unsupported_procedure = function(e) paste("REFUSED:", conditionMessage(e)))
    cat(sprintf("%-12s %s\n", ty, substr(res, 1, 70)))
  }
  ```
- Workaround used, if any: use only the types the refusal message lists (percentile, basic, bca worked).

### F4: `edi_numerics(pval_cache_resolution =)` silently changes the randomization CI into one that does not invert the test (bounds with p = 0.002 or p = 0.25), and the documented legal value 0 is refused at use with an internal assertion
- Kind: documented option fails
- Expected: `?edi_numerics`: "Settings that change how a procedure converges, never which procedure runs"; the validator's message says "Legal values: auto, a number in [0, Inf]". Any legal value should give (up to the search tolerance) the set of deltas not rejected by `compute_pval()` with the same spec; 0 should be accepted. What the entry means and which values are sensible is not documented (it is lumped in with "The other 1.0.x `ci_search_control` entries").
- Observed (same data, same `edi_randomization(r = 999, seed = 3)`):
  ```
  pval_cache_resolution = auto  CI [0.1021, 1.6284]  p at bounds 0.048 0.044
  pval_cache_resolution = 0.01  CI [0.1049, 1.6256]  p at bounds 0.050 0.046
  pval_cache_resolution = 0.5   CI [-0.2524, 1.2511]  p at bounds 0.008 0.252
  pval_cache_resolution = 5     CI [-2.5019, 2.5003]  p at bounds 0.002 0.002
  ```
  No warning in any case. At 0.5 the interval drops deltas with p = 0.25 and keeps deltas with p = 0.008; at 5 it is just the symmetric search limits. `pval_cache_resolution = 0` passes `edi_numerics()` but `compute_ci()` fails with `Assertion on 'ctrl$pval_cache_resolution' failed: Element 1 is not >= 2.22045e-16.`
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  library(EDI)
  set.seed(20270102)
  n = 50
  des = DesignFixedBernoulli$new(n = n, response_type = "continuous", verbose = FALSE)
  des$add_all_subjects_to_experiment(data.frame(x = rnorm(n)))
  des$assign_w_to_all_subjects()
  w = des$get_w()
  des$add_all_subject_responses(10 + rt(n, df = 2) + w)
  inf = InferenceRandCustom$new(des, custom_randomization_statistic_function =
    function(y, w, dead) mean(y[w == 1], trim = 0.2) - mean(y[w == 0], trim = 0.2))
  spec = edi_randomization(r = 999, seed = 3)
  for (res in list("auto", 0.01, 0.5, 5)) {
    ci = inf$compute_ci(procedure = spec, control = edi_control(numerics = edi_numerics(pval_cache_resolution = res)))
    p_lo = inf$compute_pval(delta = ci[1], procedure = spec)
    p_hi = inf$compute_pval(delta = ci[2], procedure = spec)
    cat(sprintf("pval_cache_resolution = %-5s CI [%.4f, %.4f]  p at bounds %.3f %.3f\n", format(res), ci[1], ci[2], p_lo, p_hi))
  }
  print(tryCatch(edi_numerics(pval_cache_resolution = -1), error = conditionMessage))  # "Legal values: auto, a number in [0, Inf]."
  print(tryCatch(inf$compute_ci(procedure = spec, control = edi_control(numerics = edi_numerics(pval_cache_resolution = 0))),
                 error = conditionMessage))
  ```
- Workaround used, if any: leave `pval_cache_resolution = "auto"`.

### F5: The `compute_ci()` refusal for `alpha = 0` gives "Legal values: a number in [2.225074e-308, 1]", but `alpha = 1` is then refused as not "strictly between 0 and 1"
- Kind: false message
- Expected: `?Inference`, `compute_ci()`: "`alpha`: Significance level (the interval has level `1 - alpha`)". Both refusals should state the same legal range (the open interval (0, 1), which is what the `alpha = 1` refusal says); the first message names a machine constant and includes 1, which is not legal.
- Observed:
  ```
  InferenceRandCustom$compute_ci(): invalid `alpha` = 0. Element 1 is not >= 2.22507e-308 Legal values: a number in [2.225074e-308, 1].
  InferenceRandCustom$compute_ci(): invalid `alpha` = 1. Legal values: a number strictly between 0 and 1.
  ```
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  library(EDI)
  set.seed(1)
  des = DesignFixedBernoulli$new(n = 30, response_type = "continuous", verbose = FALSE)
  des$add_all_subjects_to_experiment(data.frame(x = rnorm(30)))
  des$assign_w_to_all_subjects()
  des$add_all_subject_responses(rnorm(30) + des$get_w())
  inf = InferenceRandCustom$new(des, custom_randomization_statistic_function =
    function(y, w, dead) mean(y[w == 1], trim = 0.2) - mean(y[w == 0], trim = 0.2))
  for (a in c(0, 1)) print(tryCatch(inf$compute_ci(alpha = a, procedure = edi_randomization(r = 99, seed = 1)),
                                    error = conditionMessage))
  ```
- Workaround used, if any: none needed (use 0 < alpha < 1).
