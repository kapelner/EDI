# Findings: custom-statistic (run 2026-12-19, EDI 1.0.6)

### F1: `edi_control(min_number_usable_samples =, min_fraction_usable_samples =)` are accepted and recorded on the result but have no effect on the `InferenceRandCustom` randomization p-value
- Kind: documented option fails
- Expected (and where the docs say so: help topic or vignette + section): `?edi_control` documents `min_number_usable_samples, min_fraction_usable_samples` as "Usable-replicate floors ('auto': each method's default). Recorded in the result's spec." `?InferenceRandCustom` gives the default floor for this method, max(10, floor(r/10)). Setting a floor should change it: raising it to 200 with 91 of 400 finite draws should give `NA`, and lowering it (2 and 0.001) with 30 of 400 finite draws should give a p-value. If the randomization p-value does not use these floors, the docs should say so, or the value should be refused.
- Observed: the p-value is the same (0.02173913, 91 finite draws) with the default, with `min_number_usable_samples = 200` and with `min_fraction_usable_samples = 0.9`. `attr(p, "control")` stores the requested 200 / 0.9, so the result claims a floor that was not applied. With the floors lowered, 30 of 400 finite still gives `NA` and the warning "Only 30 of 400 null-distribution draws gave a finite statistic; at least 40 are needed." No warning or error says the settings were ignored.
- Repro:
  ```r
.libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
library(EDI)
set.seed(42); n = 50
des = DesignFixedBernoulli$new(n = n, response_type = "continuous", verbose = FALSE)
des$add_all_subjects_to_experiment(data.frame(x1 = rnorm(n)))
des$assign_w_to_all_subjects(); w_obs = des$get_w()
des$add_all_subject_responses(rt(n, df = 3) + w_obs)
tm = function(y, w) mean(y[w == 1], trim = 0.2) - mean(y[w == 0], trim = 0.2)
# finite on about 1/4 of the draws (deterministic given the draws)
stat = function(y, w, dead) if (all(w == w_obs) || all(w[1:2] == 1)) tm(y, w) else NA
inf = InferenceRandCustom$new(des, custom_randomization_statistic_function = stat)
for (ctl in list(edi_control(),
                 edi_control(min_number_usable_samples = 200),
                 edi_control(min_fraction_usable_samples = 0.9))) {
  p = inf$compute_pval(procedure = edi_randomization(r = 400, seed = 1), control = ctl)
  cat("p =", as.numeric(p), " finite draws =", sum(is.finite(resampled_draws(p))),
      " recorded floors =", attr(p, "control")$min_number_usable_samples,
      attr(p, "control")$min_fraction_usable_samples, "\n")
}
# Lowering the floors does not help either: 30 of 400 finite -> NA, "at least 40 are needed"
stat4 = function(y, w, dead) if (all(w == w_obs) || all(w[1:4] == 1)) tm(y, w) else NA
inf4 = InferenceRandCustom$new(des, custom_randomization_statistic_function = stat4)
p4 = inf4$compute_pval(procedure = edi_randomization(r = 400, seed = 1),
        control = edi_control(min_number_usable_samples = 2, min_fraction_usable_samples = 0.001))
print(as.numeric(p4))
  ```
- Workaround used, if any: none; filter draws by hand from `resampled_draws()` if a different floor is needed.

### F2: `?InferenceRandCustom` accepts an `RcppXPtrUtils::cppXPtr()` statistic "with a recorded Eigen signature" but never says which signature; the documented `(NumericVector y, IntegerVector w)` form is refused as an XPtr, and the error points to an internal header
- Kind: insufficient docs
- Expected (and where the docs say so: help topic or vignette + section): `?InferenceRandCustom`, Description: the C++ statistic is "a function of `(NumericVector y, IntegerVector w)` or `(NumericVector y, IntegerVector w, IntegerVector dead)` ... using the same convention as `DesignFixedOptimal`'s `custom_objective`", and "You can also supply ... an external pointer from `RcppXPtrUtils::cppXPtr()` with a recorded Eigen signature." A user should be able to write a working XPtr from the help alone. The "same convention as `DesignFixedOptimal`" reference adds to the confusion, because that convention (`?DesignFixedOptimal`, `custom_objective`) is `double f(const Eigen::MatrixXd& X, const Eigen::VectorXd& w)`.
- Observed: an XPtr built with the documented Rcpp signature is refused with: "custom_randomization_statistic_cpp has signature (Rcpp::NumericVector y, Rcpp::IntegerVector w) but the required calling convention is (const Eigen::VectorXd&, const Eigen::VectorXd&); see user_compiled_fns.h." An integer Eigen `w` (`Eigen::VectorXi`) is refused in the same way. Only `double f(const Eigen::VectorXd& y, const Eigen::VectorXd& w)` works, and a 3-argument `(VectorXd, VectorXd, VectorXd)` form is also accepted, although the message lists only the 2-argument one. `user_compiled_fns.h` is not a documented or installed user-facing file.
- Repro:
  ```r
.libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
library(EDI)
set.seed(42); n = 50
des = DesignFixedBernoulli$new(n = n, response_type = "continuous", verbose = FALSE)
des$add_all_subjects_to_experiment(data.frame(x1 = rnorm(n)))
des$assign_w_to_all_subjects(); w = des$get_w()
des$add_all_subject_responses(rt(n, df = 3) + w)
body_ = "{ double s1=0,s0=0; int n1=0,n0=0; for (int i=0;i<y.size();i++){ if(w[i]==1){s1+=y[i];n1++;} else {s0+=y[i];n0++;} } return s1/n1-s0/n0; }"
# The signature the help documents for the statistic ("(NumericVector y, IntegerVector w)"), as an XPtr:
xp1 = RcppXPtrUtils::cppXPtr(paste("double f(Rcpp::NumericVector y, Rcpp::IntegerVector w)", body_))
try(InferenceRandCustom$new(des, custom_randomization_statistic_cpp = xp1))
# The DesignFixedOptimal custom_objective convention the help points to uses Eigen::VectorXd w; an integer Eigen w:
xp2 = RcppXPtrUtils::cppXPtr(paste("double f(const Eigen::VectorXd& y, const Eigen::VectorXi& w)", body_), depends = "RcppEigen")
try(InferenceRandCustom$new(des, custom_randomization_statistic_cpp = xp2))
# Only this one works, and its signature is written nowhere in the help:
xp3 = RcppXPtrUtils::cppXPtr(paste("double f(const Eigen::VectorXd& y, const Eigen::VectorXd& w)", body_), depends = "RcppEigen")
inf = InferenceRandCustom$new(des, custom_randomization_statistic_cpp = xp3)
inf$compute_estimate()
  ```
- Workaround used, if any: I read the required signature from the error message.

### F3: Under `enumeration = "exact"`, the randomization-CI error tells the user to raise `r` (e.g. "needs r >= 2000"), but `r` is silently replaced by N_W - 1, so doing what the message says gives the same error
- Kind: false message
- Expected (and where the docs say so: help topic or vignette + section): `?edi_randomization` (`enumeration`): with `"exact"` the test uses every assignment, so `r` = N_W - 1 is fixed by the design. If the design has too few assignments to reach `alpha` (2/N_W >= alpha), the message should say so and offer a real fix (a larger `alpha`, or `enumeration = "monte_carlo"`). At the least, an explicit `r` that will be ignored should be refused or warned about.
- Observed: on a 10-subject `DesignFixediBCRD` (N_W = 252), `compute_ci(alpha = 0.001, procedure = edi_randomization(enumeration = "exact"))` errors with "invalid `r` = 251. edi_randomization() for compute_ci(alpha = 0.001) needs r >= 2000: ... Legal values: an integer >= 2000." Following the message (`r = 2000L` with `enumeration = "exact"`) gives exactly the same error, still quoting `r` = 251. An explicit `r` under `"exact"` is also dropped without a word for p-values (`edi_randomization(enumeration = "exact", r = 100)` reports `r = 251` in `procedure_used()`).
- Repro:
  ```r
.libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
library(EDI)
tm = function(y, w, dead) mean(y[w == 1], trim = 0.2) - mean(y[w == 0], trim = 0.2)
set.seed(11); n = 10
des = DesignFixediBCRD$new(n = n, response_type = "continuous", verbose = FALSE)
des$add_all_subjects_to_experiment(data.frame(x = rnorm(n)))
des$assign_w_to_all_subjects(); w = des$get_w()
des$add_all_subject_responses(round(rexp(n) + 1.2 * w, 1))
inf = InferenceRandCustom$new(des, custom_randomization_statistic_function = tm)
try(inf$compute_ci(alpha = 0.001, procedure = edi_randomization(enumeration = "exact")))
# do what the message says:
try(inf$compute_ci(alpha = 0.001, procedure = edi_randomization(enumeration = "exact", r = 2000L)))
# explicit r silently replaced for the p-value too:
print(procedure_used(inf$compute_pval(procedure = edi_randomization(enumeration = "exact", r = 100L))))
  ```
- Workaround used, if any: drop `enumeration = "exact"` and pass `r = 2000L` (Monte Carlo draws). For this small design that gives only a conservative interval, because N_W = 252 cannot reject at 0.001 anyway.

### F4: `compute_ci(procedure = edi_randomization(permutations = P))` ignores the supplied draws: the interval comes from seed-generated draws, so it does not invert the p-values computed with the same `permutations`, while `procedure_used()` and `resampled_draws()` of the CI claim the supplied draws were used
- Kind: documented option fails
- Expected (and where the docs say so: help topic or vignette + section): `?edi_randomization` documents `permutations` ("Optional pre-drawn assignment matrix") for the family, and `?InferenceRandCustom` says "The randomization CI inverts the two-sided rule". The CI with `permutations = P` should be the set of `delta` not rejected by `compute_pval(delta, procedure = edi_randomization(permutations = P))`, and it should not depend on `seed`, because every draw is supplied.
- Observed: with my own 200 fair-Bernoulli draws, the CI is [0.1858, 1.3401]. EDI's p-values with the same draws are 0.0597 at delta = 0.17 and 0.0697 at 0.18 (not rejected, yet outside the CI), and 0.0498 at 1.32 and 0.0398 at 1.34 (rejected, yet inside the CI). A manual grid inversion of these draws gives [0.1675, 1.30]. Adding `seed = 99` changes the "permutation" CI to [0.2802, 1.3536], exactly the CI from `edi_randomization(r = 200L, seed = 99)` with no permutations. Even so, the CI result prints `permutations = 0,1,1,0,...` in its spec, and `resampled_draws(ci)` returns the statistics of the supplied draws. Turning off `mc_enable` / `pval_cache_enable` in `edi_numerics()` does not change this. Without `permutations` the CI does agree with the inversion of its own seeded draws (checked: [0.2020, 1.3725] vs manual [0.2025, 1.3725]).
- Repro:
  ```r
.libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
library(EDI)
tm = function(y, w, dead) mean(y[w == 1], trim = 0.2) - mean(y[w == 0], trim = 0.2)
set.seed(42); n = 50
des = DesignFixedBernoulli$new(n = n, response_type = "continuous", verbose = FALSE)
des$add_all_subjects_to_experiment(data.frame(x1 = rnorm(n)))
des$assign_w_to_all_subjects(); w = des$get_w()
y = rt(n, df = 3) + w; des$add_all_subject_responses(y)
set.seed(5); Pm = matrix(rbinom(n * 200, 1, 0.5), n, 200)   # my own 200 draws (fair Bernoulli, as the design)
inf = InferenceRandCustom$new(des, custom_randomization_statistic_function = tm)
ci = inf$compute_ci(procedure = edi_randomization(permutations = Pm))
print(as.numeric(ci))                                        # 0.1858 1.3401
# EDI's own p-values with the same permutations, at points inside / outside that CI:
for (d in c(0.17, 0.18, 1.32, 1.34))
  cat("delta", d, " p =", as.numeric(inf$compute_pval(delta = d, procedure = edi_randomization(permutations = Pm))), "\n")
# 0.17 and 0.18 are not rejected (p 0.0597, 0.0697) but lie outside the CI;
# 1.32 and 1.34 are rejected (p 0.0398) but lie inside it.
# The CI depends on the seed although all draws are supplied:
print(as.numeric(inf$compute_ci(procedure = edi_randomization(permutations = Pm, seed = 99))))
print(as.numeric(inf$compute_ci(procedure = edi_randomization(r = 200L, seed = 99))))
  ```
- Workaround used, if any: invert the p-value by hand on a grid of `delta`, calling `compute_pval(delta = d, procedure = edi_randomization(permutations = P))`.

### F5: `edi_randomization(on_search_failure = "na" / "error")` has no effect on the `InferenceRandCustom` CI: a failed search always raises a plain `simpleError` (never `edi_rand_ci_search_failed`, never `NA`), and an unbracketed search returns the search limits as a finite interval
- Kind: documented option fails
- Expected (and where the docs say so: help topic or vignette + section): `?edi_randomization`, `on_search_failure`: "What a randomization confidence interval returns when its search cannot bracket the interval ...: `"fallback"` (default) the Wald or asymptotic interval the search was seeded with ...; `"na"` an `NA` interval; `"error"` an error of class `edi_rand_ci_search_failed`." `get_supported_values("randomization", "on_search_failure", "ci")` lists all three for this class.
- Observed: (a) With a statistic for which every delta is rejected, all three values give the same plain error, class `simpleError`: "Randomization CI search could not find any shift delta with randomization p-value >= alpha (best p = 0.00995 at delta = 0.8304); the test rejects every delta tried, ...". There is no `NA` interval for `"na"` and no `edi_rand_ci_search_failed` class for `"error"`. (b) With a statistic that ignores the shift (p = 1 at both search limits), all three values return the finite interval [-7.8, 9.461], the search limits, with only a message that the bounds are "conservative". (The search limits come from the custom class's mean-difference start, since the class has no Wald interval to fall back to.) The value is recorded as `on_search_failure = "error"` in the printed spec. Related to known finding `ds-custom-statistic-46127655814-f8` (1.0.5 `ci_search_control$fallback` had no effect). The 1.0.6 docs now promise specific behaviour for each value, and none of it happens.
- Repro:
  ```r
.libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
library(EDI)
tm = function(y, w) mean(y[w == 1], trim = 0.2) - mean(y[w == 0], trim = 0.2)
set.seed(42); n = 50
des = DesignFixedBernoulli$new(n = n, response_type = "continuous", verbose = FALSE)
des$add_all_subjects_to_experiment(data.frame(x1 = rnorm(n)))
des$assign_w_to_all_subjects(); w_obs = des$get_w()
des$add_all_subject_responses(rt(n, df = 3) + w_obs)
# (a) search cannot find any non-rejected delta
always_extreme = function(y, w, dead) if (all(w == w_obs)) 1e6 else tm(y, w)
inf = InferenceRandCustom$new(des, custom_randomization_statistic_function = always_extreme)
for (o in c("fallback", "na", "error")) {
  res = tryCatch(inf$compute_ci(procedure = edi_randomization(r = 200L, seed = 1, on_search_failure = o)),
                 error = function(e) e)
  cat(o, "->", class(res)[1], "\n")
}
# (b) search cannot bracket either bound (p = 1 at both search limits)
const = InferenceRandCustom$new(des, custom_randomization_statistic_function = function(y, w, dead) 1)
for (o in c("fallback", "na", "error")) {
  res = suppressMessages(tryCatch(const$compute_ci(procedure = edi_randomization(r = 200L, seed = 1, on_search_failure = o)),
                                  error = function(e) e))
  cat(o, "->", if (inherits(res, "error")) class(res)[1] else paste(round(as.numeric(res), 3), collapse = ", "), "\n")
}
  ```
- Workaround used, if any: catch any error with `tryCatch()`, and check the "conservative" messages by hand to detect an unbracketed interval.

### F6: `?InferenceRandCustom` and the article still document `transform_responses` ("the default `transform_responses = "none"`"; `"log"` or `"logit"` "selects the multiplicative or logit-scale shift explicitly ... on continuous responses too"), but 1.0.6 has removed the argument everywhere and offers no other way to choose the shift scale
- Kind: false docs
- Expected (and where the docs say so: help topic or vignette + section): `?InferenceRandCustom`, section "The scale of `delta` by response type": "A nonzero `delta` tests the sharp null ... on the `transform_responses` scale ... Under the default `transform_responses = "none"`: ... `transform_responses = "log"` or `"logit"` selects the multiplicative or logit-scale shift explicitly (on continuous responses too ...)". The article "Randomization Tests with Your Own Test Statistic", section "Other response types", says the same. A user who follows this should be able to test a multiplicative sharp null on a positive continuous outcome.
- Observed: `?edi_randomization` (Details) says "1.0.x `transform_responses` is removed". `InferenceRandCustom$new(..., transform_responses = "log")` and `compute_pval(..., transform_responses = "log")` fail with "unused argument (transform_responses = "log")". `edi_randomization(transform_responses = "log")` fails with "edi_randomization() has no argument transform_responses." The replacement that `?Inference` hints at (`estimand` "also sets the scale of the randomization families' sharp-null shift") is not available here either: `estimand = "marginal_ratio"` gives 'InferenceRandCustom does not support estimand = "marginal_ratio"; the class registry lists: "conditional".' On a continuous response the shift is always additive (checked from the `y` the statistic receives).
- Repro:
  ```r
.libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
library(EDI)
tm = function(y, w, dead) mean(y[w == 1], trim = 0.2) - mean(y[w == 0], trim = 0.2)
set.seed(42); n = 50
des = DesignFixedBernoulli$new(n = n, response_type = "continuous", verbose = FALSE)
des$add_all_subjects_to_experiment(data.frame(x1 = rnorm(n)))
des$assign_w_to_all_subjects(); w = des$get_w()
des$add_all_subject_responses(exp(rnorm(n) + 0.5 * w))
try(InferenceRandCustom$new(des, custom_randomization_statistic_function = tm, transform_responses = "log"))
inf = InferenceRandCustom$new(des, custom_randomization_statistic_function = tm)
try(inf$compute_pval(delta = 0.3, procedure = edi_randomization(r = 99L), transform_responses = "log"))
try(edi_randomization(r = 99L, transform_responses = "log"))
try(inf$compute_pval(delta = 0.3, procedure = edi_randomization(r = 99L), estimand = "marginal_ratio"))
  ```
- Workaround used, if any: for a multiplicative null on a positive outcome, log the responses before `add_all_subject_responses()` and test an additive shift on the log scale.

### F7: Exact enumeration on a matched-pair design above 100,000 assignments is refused with messages that misstate the reason ("DesignFixedBinaryMatch is not one"; "the class registry lists "monte_carlo""), and raising `max_N_W_exact_enumeration`, which the docs say lifts the limit, does not help
- Kind: false message
- Expected (and where the docs say so: help topic or vignette + section): `?edi_randomization`, `enumeration`: matched pairs can be listed; "`"exact"` on a design that cannot be listed, or with N_W above 100,000 (or above `max_N_W_exact_enumeration`, if that is larger), is refused." So with N_W = 2^17 = 131,072 and `max_N_W_exact_enumeration = 200000L` the exact test should run, as it does on the same design with n = 16 (where EDI's exact p 0.40625 equals my manual enumeration of the 2^8 pair flips). Without the larger limit, the refusal should name the real reason: N_W = 131,072 is above 100,000.
- Observed: n = 34, default limit: "InferenceRandCustom does not support an exact randomization test: ... needs a design whose assignments are equally likely and can be listed (..., matched pairs) with at most N_W = 100,000 assignments; DesignFixedBinaryMatch is not one." The message does not give N_W and says the design type is the problem. With `max_N_W_exact_enumeration = 200000L`: "InferenceRandCustom does not support this randomization procedure: edi_randomization(enumeration = "exact") for compute_pval(); the class registry lists "monte_carlo". (reason "randomization_enumeration_not_supported")". This contradicts the n = 16 run, where the same class enumerates exactly.
- Repro:
  ```r
.libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
library(EDI)
tm = function(y, w, dead) mean(y[w == 1], trim = 0.2) - mean(y[w == 0], trim = 0.2)
mk = function(n) { set.seed(7); X = data.frame(x1 = rnorm(n), x2 = rnorm(n))
  d = DesignFixedBinaryMatch$new(n = n, response_type = "continuous", verbose = FALSE)
  d$add_all_subjects_to_experiment(X); d$assign_w_to_all_subjects(); w = d$get_w()
  d$add_all_subject_responses(2 * X$x1 + rt(n, 3) + 0.8 * w); d }
# n = 16 (N_W = 2^8): exact works, and matches a manual enumeration of the pairs
d16 = mk(16); i16 = InferenceRandCustom$new(d16, custom_randomization_statistic_function = tm)
p16 = i16$compute_pval(procedure = edi_randomization(enumeration = "exact"))
y = d16$get_y(); w = d16$get_w(); pid = d16$get_block_ids(); e = tm(y, w)
G = as.matrix(expand.grid(rep(list(0:1), 8)))
T = apply(G, 1, function(g) { ww = w; for (k in 1:8) { ix = which(pid == sort(unique(pid))[k]); if (g[k] == 1) ww[ix] = 1 - ww[ix] }; tm(y, ww) })
cat("EDI exact:", as.numeric(p16), " manual:", min(1, 2 * min(sum(T >= e - 1e-12), sum(T <= e + 1e-12)) / length(T)), "\n")
# n = 34 (N_W = 2^17 = 131072): the message says the design "is not one" of the listable designs
d34 = mk(34); i34 = InferenceRandCustom$new(d34, custom_randomization_statistic_function = tm)
try(i34$compute_pval(procedure = edi_randomization(enumeration = "exact")))
# ?edi_randomization: refused only "with N_W above 100,000 (or above max_N_W_exact_enumeration, if that is larger)"
try(i34$compute_pval(procedure = edi_randomization(enumeration = "exact", max_N_W_exact_enumeration = 200000L)))
  ```
- Workaround used, if any: Monte Carlo draws (`r = 9999L`), or enumerate the pair flips by hand and pass them as `permutations` (n x N_W matrix).

