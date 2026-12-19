# Findings (sequential-designs, run 2026-12-19)

### F1: `?InferenceContinOLS` says its standard errors are the homoskedastic OLS variance, but the default CI and p-value use an HC2 sandwich with Bell-McCaffrey df, so they do not match `lm()`
- Kind: false docs
- Expected (and where the docs say so: help topic or vignette + section): `?InferenceContinOLS` Description: "Standard errors are the closed-form OLS variance under homoskedastic errors (unlike `InferenceContinLin`'s HC2 heteroskedasticity-robust SE)." So `compute_se()`, `compute_ci()` and `compute_pval()` with defaults should equal `summary(lm())` / `confint(lm())`. (The `?Inference` `get_vcov()` entry instead says the default `edi_wald()` is "the sandwich (HC2 ...) on classes whose default Wald SE is one" and that `edi_wald(se = "class_default")` is `vcov(lm())` for this class, so the two pages disagree.)
- Observed: in the trial (Atkinson design, n = 60) `confint(lm)` gave [0.0952, 1.1483], p = 0.0215, while `InferenceContinOLS` gave [0.1416, 1.1018], p = 0.0123. In the repro below, `compute_se()` = 0.7571557 (= `sandwich::vcovHC(type = "HC2")`, 0.7571557), not `lm`'s 0.7587034. `compute_ci()` prints `procedure: edi_wald(se = "HC2", df = "bell_mccaffrey", ...), reference: t(35.78)`; the p-value 0.5505 matches `clubSandwich::coef_test(vcov = "CR2", cluster = 1:n, test = "Satterthwaite")` exactly (df 35.8). `get_summary()` prints "Standard errors: HC2 sandwich on every row (the default edi_wald() ...)". `compute_se(procedure = edi_wald(se = "class_default"))` returns 0.7587034, the `lm` value, and `compute_ci()`/`compute_pval()` with that procedure match `confint(lm)` and `summary(lm)` exactly ([-1.082381, 1.995063], p = 0.5513, t(36)). On a KK design the same class's default is a pair-clustered CR2 sandwich (`se = "CR2b"`, 33 clusters; matches `clubSandwich::coef_test(vcov = "CR2", cluster = pair id, test = "Satterthwaite")`: SE 0.254, df 29.9, p 0.0246). An earlier run (2026-11-18) recorded InferenceContinOLS = lm exactly, so the default changed but the class page did not.
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  suppressMessages({library(EDI); library(sandwich)})
  set.seed(1); n = 40
  X = data.frame(x1 = rnorm(n), x2 = rnorm(n))
  d = DesignSeqOneByOneEfron$new(response_type = "continuous", n = n, seed = 3L)
  for (i in 1:n) d$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
  w = d$get_w(); y = 1 + 0.5 * w + X$x1 + rnorm(n) * (1 + 2 * abs(X$x2))
  d$add_all_subject_responses(y)
  inf = InferenceContinOLS$new(d, verbose = FALSE)
  fit = lm(y ~ w + x1 + x2, data = cbind(X, w = w, y = y))
  print(inf$compute_se())                                   # 0.7572 (HC2), not lm's 0.7587
  c(lm = sqrt(vcov(fit)["w", "w"]), HC2 = sqrt(vcovHC(fit, type = "HC2")["w", "w"]))  # 0.7587, 0.7572
  inf$compute_ci(); confint(fit)["w", ]                     # differ
  inf$compute_se(procedure = edi_wald(se = "class_default"))  # 0.7587 = lm
  ```
- Workaround used, if any: pass `procedure = edi_wald(se = "class_default")` to get the `lm()` analysis; I report the default (HC2) numbers in the trial and cross-checked them against `sandwich`/`clubSandwich`.

### F2: With `n = NULL`, an Inference object built at an interim look silently keeps the interim data after more subjects enroll, and its randomization test/interval then fail with the internal message "non-conformable arguments"
- Kind: useless message
- Expected (and where the docs say so: help topic or vignette + section): `?DesignSeqOneByOne` "Sample size and stopping" says that with `n = NULL` "the class leaves the final sample size unspecified and does not determine when enrollment ends", so an open-enrollment design can be complete (all enrolled outcomes in) at an interim and then grow. `?Inference` `get_design_object()` says it returns "the completed Design object backing this inference object". Either the object should keep using one consistent snapshot for every method, or it should notice that its design has changed and say so (for example "the design has changed since this Inference object was created; build a new one"). `?Design` "Saving and loading" only warns about a frozen snapshot after `saveRDS()`.
- Observed: after enrollment continues from t = 30 to t = 45 (design complete again), `get_design_object()$get_t()` is 45, but `compute_estimate()` and `compute_ci()` still return the t = 30 results (0.9265, [0.2612, 1.592]) with no message; a fresh object gives 0.8834. `compute_pval(procedure = edi_randomization(r = 199))` fails with `Error in draw_t0s(private$subset_permutations(permutations, idx)) : non-conformable arguments` and `compute_ci(procedure = edi_randomization(r = 199))` with `Error in edi_rand_draws_sink_record_ci(private, crossprod(W, r0)) : non-conformable arguments`. (On a KK14 design with the design incomplete, the same stale object's `compute_pval(edi_randomization())` instead says "This experiment is incomplete as all responses aren't recorded yet.", while its estimate and Wald CI still return the old numbers.) So one object mixes the stale snapshot (estimate, Wald) with the live design (randomization draws), and the failure is reported in terms of internals.
- Repro:
  ```r
.libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
suppressMessages(library(EDI))
set.seed(1); X = data.frame(x1 = rnorm(45), x2 = rnorm(45)); y0 = X$x1 + rnorm(45)
d = DesignSeqOneByOneEfron$new(response_type = "continuous", seed = 5L)   # n = NULL: open enrollment
add = function(i) { w = d$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
                    d$add_one_subject_response(i, y0[i] + 0.8 * w) }
for (i in 1:30) add(i)
inf = InferenceContinOLS$new(d, verbose = FALSE)      # interim look, design complete at t = 30
inf$compute_estimate()
for (i in 31:45) add(i)                               # enrollment continues; design complete again
inf$get_design_object()$get_t()                       # 45: the object points at the live design
inf$compute_estimate()                                # still the t = 30 estimate, no warning
inf$compute_ci()                                      # t = 30 interval, no warning
inf$clear_randomization_cache(); inf$set_seed(1)
try(inf$compute_pval(procedure = edi_randomization(r = 199)))
try(inf$compute_ci(procedure = edi_randomization(r = 199)))
InferenceContinOLS$new(d, verbose = FALSE)$compute_estimate()  # the t = 45 estimate differs
  ```
- Workaround used, if any: build a new Inference object at each look (as `analysis.R` does).

