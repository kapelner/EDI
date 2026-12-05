# Findings

### F1: The NA warning from `compute_lik_ratio_bartlett_exact_two_sided_pval()` on InferenceCountNegBin tells the user to set `testing_type = "wald"`, an argument the method does not take, and blames a numerical failure when the class simply has no exact Bartlett factor
- Kind: false message
- Expected (and where the docs say so: help topic or vignette + section): `?InferenceSuite`, `methods` -> `"lik_ratio_bartlett_exact"`: "degrades to `NA` for classes without an exact Bartlett factor". `?InferenceCountNegBin` (Small-sample behaviour) says an object reports such a procedure as unavailable through `get_supported_testing_types()`, which here omits `lik_ratio_bartlett_exact`. So the NA is expected, but the warning should say the class has no exact Bartlett correction and should not point to a nonexistent argument.
- Observed (exact output, including the exact message text):
  ```
  [1] NA
  Warning message:
  InferenceCountNegBin: the lik_ratio_bartlett_exact test is unavailable (NA) although the Wald result is finite. Reason: no error message was recorded (the null-restricted refit, score, or log-likelihood evaluation returned a non-finite or unusable value). The NA is returned unchanged; use testing_type = "wald" (or a resampling-based p-value / interval) if you need a result for this estimate. Suppress with suppressWarnings(expr, classes = "edi_lik_test_unavailable_warning").
  > names(formals(inf$compute_lik_ratio_bartlett_exact_two_sided_pval))
  [1] "delta"
  > inf$compute_lik_ratio_bartlett_exact_two_sided_pval(testing_type = "wald")
  Error : unused argument (testing_type = "wald")
  ```
  Following the message literally fails. The "Reason" describes a failed refit or score evaluation, but nothing failed: the class has no exact Bartlett factor.
- Repro:
  ```r
.libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
library(EDI)
set.seed(20261205)
n = 120
X = data.frame(age = round(rnorm(n, 50, 10)), prior = rpois(n, 3))
des = DesignFixedBernoulli$new(n = n, response_type = "count", prob_T = 0.35, seed = 11)
des$add_all_subjects_to_experiment(X)
des$assign_w_to_all_subjects()
w = des$get_w()
des$add_all_subject_responses(rnbinom(n, mu = exp(0.2 - 0.5 * w + 0.15 * X$prior), size = 2))
inf = InferenceCountNegBin$new(des)
inf$get_supported_testing_types()          # no "lik_ratio_bartlett_exact"
inf$compute_lik_ratio_bartlett_exact_two_sided_pval()   # NA + warning
names(formals(inf$compute_lik_ratio_bartlett_exact_two_sided_pval))  # only "delta": no testing_type
try(inf$compute_lik_ratio_bartlett_exact_two_sided_pval(testing_type = "wald"))
  ```
- Workaround used, if any: used `compute_lik_ratio_bartlett_approx_two_sided_pval()` / `compute_asymp_two_sided_pval()` instead.

### F2: InferenceCountNegBin advertises jackknife inference (`capabilities()` lists `"jackknife"`, `get_procedure_validity()` says `supported = TRUE`), but its help page says jackknife is not supported, and every jackknife call returns NA with a "not supported" warning
- Kind: inconsistency
- Expected (and where the docs say so: help topic or vignette + section): `?InferenceCountNegBin` Description: "*Jackknife inference is not supported* ... `compute_jackknife_estimate()` and related methods report explicit non-estimability". `?get_inference_procedure_validity` says `supported` is decided from capabilities, and that "a specific design or object can rule out more"; on a fitted object, `get_procedure_validity()` should then report `supported = FALSE` for jackknife, as it already does for `lik_ratio_bartlett_exact` on the same object.
- Observed (exact output, including the exact message text):
  ```
  > "jackknife" %in% inf$capabilities()
  [1] TRUE
    procedure supported     regime
  4 jackknife      TRUE asymptotic
  > inf$compute_jackknife_wald_two_sided_pval()
  [1] NA
  Warning message:
  InferenceCountNegBin: this procedure is not supported by InferenceCountNegBin (negbin_jackknife_not_supported); returning NA.
  ```
  Because of this, the suite also schedules a jackknife task for NegBin (see the suite run in analysis.R).
- Repro:
  ```r
.libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
library(EDI)
set.seed(20261205)
n = 120
X = data.frame(age = round(rnorm(n, 50, 10)), prior = rpois(n, 3))
des = DesignFixedBernoulli$new(n = n, response_type = "count", prob_T = 0.35, seed = 11)
des$add_all_subjects_to_experiment(X)
des$assign_w_to_all_subjects()
w = des$get_w()
des$add_all_subject_responses(rnbinom(n, mu = exp(0.2 - 0.5 * w + 0.15 * X$prior), size = 2))
inf = InferenceCountNegBin$new(des)
"jackknife" %in% inf$capabilities()                       # TRUE
v = inf$get_procedure_validity()$expectation
v[v$procedure == "jackknife", c("procedure", "supported", "regime")]   # supported TRUE
inf$compute_jackknife_wald_two_sided_pval()               # NA + "not supported" warning
  ```
- Workaround used, if any: none; the NegBin jackknife row is ignored.

### F3: The "Reporting an Analysis" article describes `prop_acceptable = 0.05` rerandomization as keeping "only the 5% with the smallest Mahalanobis imbalance", but the design picks the best of 20 draws, and about 37% of its allocations lie outside that best 5%
- Kind: false docs
- Expected (and where the docs say so: help topic or vignette + section): article `reporting-an-analysis` section 1 says "candidate assignments with 30 treated and 30 control are drawn by complete randomization, and only the 5% with the smallest Mahalanobis imbalance in the covariate means are kept", and in "Which interval is which" it says the randomization test redraws "from the accepted rerandomization assignments". `?DesignFixedRerandomization` says the opposite: `prop_acceptable` "makes every allocation the one with the _lowest_ M(w) among k = round(1/prop_acceptable) independent base draws (best of k). ... Best of k is not the base law truncated at its `prop_acceptable` quantile: a best-of-k draw lies above that quantile with probability (1 - prop_acceptable)^k ~ e^-1". The same article's own methods paragraph (section 3) describes best-of-20, so the article contradicts itself.
- Observed (exact output, including the exact message text): over 200 design seeds, the share of realized allocations with M(w) above the 5% quantile of M(w) under complete randomization is `[1] 0.37`. That matches e^-1, as the help page says; under "keep the best 5%" it would be 0.
- Repro:
  ```r
.libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
suppressMessages(library(EDI))
# Article "Reporting an Analysis", section 1: "only the 5% with the smallest Mahalanobis
# imbalance ... are kept". If so, every realized allocation has M(w) below the 5% quantile
# of M(w) under complete randomization.
set.seed(20261117)
n = 60
X = data.frame(age = round(rnorm(n, 45, 12)), bmi = round(rnorm(n, 27, 4), 1), male = rbinom(n, 1, 0.5))
Xm = as.matrix(X); Sinv = solve(cov(Xm))
M = function(w) { d = colMeans(Xm[w == 1, ]) - colMeans(Xm[w == 0, ]); drop(t(d) %*% Sinv %*% d) }
q05 = quantile(replicate(20000, M(sample(rep(0:1, each = n / 2)))), 0.05)
Mreal = sapply(1:200, function(s) {
  des = DesignFixedRerandomization$new(n = n, response_type = "continuous", prop_acceptable = 0.05,
                                       objective = "mahal_dist", seed = s, verbose = FALSE)
  des$add_all_subjects_to_experiment(X); des$assign_w_to_all_subjects(); M(des$get_w())
})
mean(Mreal > q05)   # 0 under "keep the best 5%"; about exp(-1) = 0.37 under best-of-20
  ```
- Workaround used, if any: none needed; the help page is right. A methods section copied from section 1 of the article would describe the design wrongly.

### F4: A single row with p = 1 (InferenceAllSimpleWilcox's randomization test, whose observed HL estimate is 0) forces the Combined Evidence p-value to about 1 (0.9996) even when every other row has p between 0.025 and 0.08, with no warning
- Kind: inconsistency
- Expected (and where the docs say so: help topic or vignette + section): `?InferenceSuite` (Combined Evidence interpretation caveat) presents `combined_evidence$pval` as "evidence that *some* legitimate way of looking for a treatment effect on this outcome found one", and warns only that a miscalibrated *small* p can dominate. A valid p = 1 (here a randomization test whose statistic has no power on tied counts) should not cancel the other rows. If it does (in the Cauchy combination, tan((0.5 - 1) * pi) = -Inf), the run should warn, clip p, or leave that row out of the combination. The docs say nothing about this.
- Observed (exact output, including the exact message text): with 8 rows (Wilcox wald 0.0855, Wilcox rand 1.000, and six Poisson/NegBin/RobustPoisson rows between 0.025 and 0.08): `Estimand: HL shift (2 inferences): p = 0.9998`, `Estimand: log rate ratio marginal (6 inferences): p = 0.0429`, overall `p =    1` (`$pval 0.9995977`, `$stat -791.179`). With `combined_evidence_weighting = "equal"`: `p = 0.999`. Leaving out the Wilcox class: `p = 0.0429`. In the full 111-row run (98 usable rows, 41 of them significant at 0.05), the combined p was 0.999. No warning or message.
- Repro:
  ```r
.libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
library(EDI)
set.seed(20261205)
n = 120
X = data.frame(age = round(rnorm(n, 50, 10)), prior = rpois(n, 3))
des = DesignFixedBernoulli$new(n = n, response_type = "count", prob_T = 0.35, seed = 11)
des$add_all_subjects_to_experiment(X)
des$assign_w_to_all_subjects()
w = des$get_w()
des$add_all_subject_responses(rnbinom(n, mu = exp(0.2 - 0.5 * w + 0.01 * (X$age - 50) + 0.15 * X$prior), size = 2))
suite = InferenceSuite$new(des)
set.seed(1)
cls = c("InferenceAllSimpleWilcox", "InferenceCountPoisson", "InferenceCountNegBin", "InferenceCountRobustPoisson")
res = suite$run_all_inference(screen = TRUE, plots = FALSE, classes = cls,
                               methods = c("wald", "rand"), r = 99, output_dir = tempdir())
res$results_table[, c("inference_class", "method", "estimate", "pval")]
res$combined_evidence[c("pval", "stat")]
set.seed(1)
res2 = suite$run_all_inference(screen = TRUE, plots = FALSE, classes = cls,
                                methods = c("wald", "rand"), r = 99, output_dir = tempdir(),
                                combined_evidence_weighting = "equal")
res2$combined_evidence[c("pval", "stat")]
set.seed(1)
res3 = suite$run_all_inference(screen = TRUE, plots = FALSE, classes = cls[-1],
                                methods = c("wald", "rand"), r = 99, output_dir = tempdir())
res3$combined_evidence[c("pval", "stat")]
  ```
- Workaround used, if any: `exclude_classes = "InferenceAllSimpleWilcox"` or `combined_evidence_estimands` without `"hodges_lehmann_shift"`.

### F5: The Bayesian-bootstrap percentile p-value contradicts its own percentile CI: on the same object and seed, the 95% CI covers 0 but p < 0.05 (down to the 2/B floor)
- Kind: inconsistency
- Expected (and where the docs say so: help topic or vignette + section): `?InferenceBayesianBootstrap` documents `type = "percentile"` for both `compute_bayesian_bootstrap_two_sided_pval()` and `compute_bayesian_bootstrap_confidence_interval()`. A percentile p-value and percentile CI from the same Dirichlet-weight draws should agree on whether 0 is rejected at 5%: if the 2.5% to 97.5% draw quantiles straddle 0, at least about 2.5% of draws lie on each side, so p >= about 0.05. The nonparametric bootstrap on the same object behaves like that (CI -0.869 to 0.028, p = 0.0503).
- Observed (exact output, including the exact message text): InferenceCountZeroInflatedNegBin, B = 199:
  ```
  seed 1  95% CI -0.803 0.082  covers 0: TRUE   p = 0.0302
  seed 2  95% CI -0.856 0.046  covers 0: TRUE   p = 0.0603
  seed 3  95% CI -0.768 0.061  covers 0: TRUE   p = 0.0101
  seed 4  95% CI -0.792 -0.01  covers 0: FALSE   p = 0.0402
  seed 5  95% CI -0.784 0.019  covers 0: TRUE   p = 0.0402
  seed 6  95% CI -0.745 0.017  covers 0: TRUE   p = 0.0101
  ```
  4 of 6 seeds disagree. The suite table shows the same thing: ZINB `bayes_boot:percentile` CI (-0.799, 0.032) with p = 0.0101; AverageDiff CI (-1.127, -0.002) with p = 0.080; ZIP CI (-0.797, -0.038) with p = 0.131.
- Repro:
  ```r
.libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
library(EDI)
set.seed(20261205)
n = 120
X = data.frame(age = round(rnorm(n, 50, 10)), prior = rpois(n, 3))
des = DesignFixedBernoulli$new(n = n, response_type = "count", prob_T = 0.35, seed = 11)
des$add_all_subjects_to_experiment(X)
des$assign_w_to_all_subjects()
w = des$get_w()
des$add_all_subject_responses(rnbinom(n, mu = exp(0.2 - 0.5 * w + 0.01 * (X$age - 50) + 0.15 * X$prior), size = 2))
for (s in 1:6) {
  inf = InferenceCountZeroInflatedNegBin$new(des); inf$num_cores = 1L; inf$set_seed(s)
  ci = suppressWarnings(inf$compute_bayesian_bootstrap_confidence_interval(alpha = 0.05, B = 199, type = "percentile", show_progress = FALSE))
  p = suppressWarnings(inf$compute_bayesian_bootstrap_two_sided_pval(B = 199, type = "percentile", show_progress = FALSE))
  cat("seed", s, " 95% CI", round(ci, 3), " covers 0:", ci[1] < 0 & ci[2] > 0, "  p =", round(p, 4), "\n")
}
# same check for the nonparametric percentile bootstrap: CI and p agree
inf = InferenceCountZeroInflatedNegBin$new(des); inf$num_cores = 1L; inf$set_seed(1)
suppressWarnings(c(inf$compute_bootstrap_confidence_interval(B = 199, type = "percentile", show_progress = FALSE),
  p = inf$compute_bootstrap_two_sided_pval(B = 199, type = "percentile", show_progress = FALSE)))
  ```
- Workaround used, if any: none. I do not report the Bayesian-bootstrap rows.

### F6: After `set_seed(2)` on an inference object that already computed a bootstrap or Bayesian-bootstrap CI under `set_seed(1)`, the next call returns the old seed-1 interval instead of drawing with the new seed
- Kind: documented option fails
- Expected (and where the docs say so: help topic or vignette + section): vignette `reproducibility`, "An inference object's own seed": "`set_seed()` on an inference object ... governs that object's resampling: the randomization draws above and the bootstrap". Reuse of the bootstrap distribution is documented only "Without an inference seed". For randomization draws the cache is "keyed on `r`, the effective seed", so a new seed gives new draws. A fresh object with `set_seed(2)` gives a different interval, so the same object after `set_seed(2)` should give that interval too.
- Observed (exact output, including the exact message text):
  ```
                              2.5%       97.5%
  bayes_seed1           -0.8185200  0.01040943
  bayes_after_set_seed2 -0.8185200  0.01040943
  bayes_fresh_seed2     -0.8446015 -0.08833703
  boot_seed1            -0.8765393 -0.09639898
  boot_after_set_seed2  -0.8765393 -0.09639898
  boot_fresh_seed2      -0.8313743 -0.04142339
  ```
  No message says the cached draws were reused. An analyst who reruns a sensitivity check with a new seed on the same object gets the same numbers back.
- Repro:
  ```r
.libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
library(EDI)
set.seed(20261205)
n = 120
X = data.frame(age = round(rnorm(n, 50, 10)), prior = rpois(n, 3))
des = DesignFixedBernoulli$new(n = n, response_type = "count", prob_T = 0.35, seed = 11)
des$add_all_subjects_to_experiment(X)
des$assign_w_to_all_subjects()
w = des$get_w()
des$add_all_subject_responses(rnbinom(n, mu = exp(0.2 - 0.5 * w + 0.01 * (X$age - 50) + 0.15 * X$prior), size = 2))
bb = function(i) i$compute_bayesian_bootstrap_confidence_interval(B = 199, type = "percentile", show_progress = FALSE)
nb = function(i) i$compute_bootstrap_confidence_interval(B = 199, type = "percentile", show_progress = FALSE)
a = InferenceCountPoisson$new(des); a$num_cores = 1L
a$set_seed(1); bb1 = bb(a); nb1 = nb(a)
a$set_seed(2); bb2 = bb(a); nb2 = nb(a)        # same object, new seed
b = InferenceCountPoisson$new(des); b$num_cores = 1L
b$set_seed(2); bbf = bb(b); nbf = nb(b)        # fresh object, seed 2
rbind(bayes_seed1 = bb1, bayes_after_set_seed2 = bb2, bayes_fresh_seed2 = bbf,
      boot_seed1 = nb1, boot_after_set_seed2 = nb2, boot_fresh_seed2 = nbf)
  ```
- Workaround used, if any: construct a new inference object for each seed.

### F7: The printed suite table labels both `param_boot` (bootstrap-calibrated LR test) and `param_boot_direct` (direct parametric bootstrap of the coefficient) as `param boot`, so the two rows cannot be told apart
- Kind: inconsistency
- Expected (and where the docs say so: help topic or vignette + section): `?InferenceSuite`, `methods`: `"param_boot_direct"` is "distinct from `"param_boot"` above, which is a bootstrap-calibrated likelihood-ratio _test_, not a direct estimate". `?print.EDIInferenceSuiteResults` says the print gives "a readable table". Other sentinels get distinct short labels (`LR ≈Bartlett`, `rand boot (%ile)`, `boot (bca)`).
- Observed (exact output, including the exact message text):
  ```
  <EDIInferenceSuiteResults> 2 class(es) -- Design: Bernoulli Fixed (response: count), n = 120
  ...
  Neg Bin         ~.       log rate …  -0.435    0.198     4.00e-02   param boot      0.50    ok
  Neg Bin         ~.       log rate …  -0.435    0.198     4.00e-02   param boot      0.50    ok
  ```
  while `results_table$method` is `param_boot` / `param_boot_direct`. In the full run with CIs, the two rows had different CIs ((-0.823, -0.039) and (-0.778, -0.072) for NegBin), and only the row order distinguishes them.
- Repro:
  ```r
.libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
library(EDI)
set.seed(20261205)
n = 120
X = data.frame(age = round(rnorm(n, 50, 10)), prior = rpois(n, 3))
des = DesignFixedBernoulli$new(n = n, response_type = "count", prob_T = 0.35, seed = 11)
des$add_all_subjects_to_experiment(X)
des$assign_w_to_all_subjects()
w = des$get_w()
des$add_all_subject_responses(rnbinom(n, mu = exp(0.2 - 0.5 * w + 0.01 * (X$age - 50) + 0.15 * X$prior), size = 2))
suite = InferenceSuite$new(des)
set.seed(1)
res = suite$run_all_inference(screen = TRUE, plots = FALSE, output_dir = tempdir(), classes = "InferenceCountNegBin",
                              methods = c("param_boot", "param_boot_direct"), B = 49)
res$results_table[, c("method", "pval")]
print(res)
  ```
- Workaround used, if any: read `res$results_table$method` instead of the printed table.

