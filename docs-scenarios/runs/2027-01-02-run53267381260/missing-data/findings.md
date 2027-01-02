# Findings: missing-data (run 2027-01-02)

### F1: A covariate with a large offset passes the new centred rank test and is kept, but `InferenceContinOLS` then fits it on the uncentred scale: the estimate and SE are wrong in the 3rd significant digit, and for larger offsets EDI silently reproduces the fit without that column.
- Kind: reference mismatch
- Expected (and where the docs say so: help topic or vignette + section): `?Inference`, section "Linearly dependent covariate columns are dropped without warning": "The rank test runs on a centred, unit-norm copy of the columns, so large covariate units or offsets do not by themselves get a column dropped." A kept column should therefore enter the fit, and the OLS treatment estimate and SE should equal the exact least-squares solution (for example `lm` on the centred column), because OLS is invariant to shifting a covariate. `?create_model_matrix_from_features` (Details) describes the same centred copy.
- Observed: the rank test keeps the column (`get_covariates()` lists `code` at every offset), but the estimate drifts away from the exact value once offset/sd reaches about 1e7. From 1e9 on it equals the fit *without* the column (`lm(y ~ w + x1)` gives 0.60806503). There is no warning or message at any offset.
  ```
  offset 0e+00: EDI 0.60739301 (se 0.20066356)  ref 0.60739301 (se 0.20066356)  cols x1,code
  offset 1e+06: EDI 0.60739301 (se 0.20066356)  ref 0.60739301 (se 0.20066356)  cols x1,code
  offset 1e+07: EDI 0.60737641 (se 0.20069062)  ref 0.60739301 (se 0.20066356)  cols x1,code
  offset 1e+08: EDI 0.60788976 (se 0.19985188)  ref 0.60739301 (se 0.20066356)  cols x1,code
  offset 1e+09: EDI 0.60806241 (se 0.19956901)  ref 0.60739301 (se 0.20066356)  cols x1,code
  offset 1e+10: EDI 0.60806500 (se 0.19956475)  ref 0.60739301 (se 0.20066356)  cols x1,code
  ```
  With a realistic registry code (farm IDs 100000001 to 100000060), EDI gives 0.60456654 where the exact fit gives 0.60458904 (the 5th digit differs). Plain `lm()` on the raw column drops it as aliased (coefficient `NA`), so EDI, raw `lm` and centred `lm` give three different answers for the same model.
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  library(EDI)
  set.seed(20270102); n = 60
  x1 = rnorm(n, 6.5, 0.5); z = round(rnorm(n), 2)
  set.seed(5); w = sample(rep(0:1, 30)); y = 3 + 0.8 * w + 0.6 * (x1 - 6.5) + rnorm(n, 0, 0.6)
  for (off in c(0, 1e7, 1e8, 1e9)) {
    d = DesignFixediBCRD$new(response_type = "continuous")
    d$add_all_subjects_to_experiment(data.frame(x1 = x1, code = off + z))
    d$assign_w_to_all_subjects(w_precomputed = w)
    d$add_all_subject_responses(y)
    i = InferenceContinOLS$new(d)
    ref = coef(summary(lm(y ~ w + x1 + z)))["w", 1:2]   # exact: OLS is shift-invariant
    cat(sprintf("offset %.0e  EDI %.8f se %.8f | exact %.8f se %.8f | kept: %s\n", off,
      i$compute_estimate(), i$compute_se(procedure = edi_wald(se = "classical", df = "residual")),
      ref[1], ref[2], paste(colnames(i$get_covariates()), collapse = ",")))
  }
  ```
  Output of this repro:
  ```
  offset 0e+00  EDI 0.91554862 se 0.16170871 | exact 0.91554862 se 0.16170871 | kept: x1,code
  offset 1e+07  EDI 0.91537663 se 0.16174291 | exact 0.91554862 se 0.16170871 | kept: x1,code
  offset 1e+08  EDI 0.91757274 se 0.16130539 | exact 0.91554862 se 0.16170871 | kept: x1,code
  offset 1e+09  EDI 0.91783423 se 0.16125318 | exact 0.91554862 se 0.16170871 | kept: x1,code
  ```
- Workaround used, if any: centre such a column before passing it to the design (for example `code - min(code)`). `InferenceContinLin`, which centres covariates, was not checked exhaustively.

### F2: With `sequential_imputation = "incremental"`, inference on a finished sequential trial uses the stale arrival-time imputations, so the same subjects, assignments and outcomes give a different treatment estimate depending on `imputation_refit_proportion`. The docs do not say what the final analysis matrix is.
- Kind: insufficient docs
- Expected (and where the docs say so: help topic or vignette + section): `?DesignSeqOneByOne` ("Missing covariate values", and the argument `sequential_imputation`) describes `"incremental"` only as a way to impute "as subjects arrive" for the assignment rule: "fast, but earlier subjects keep their imputed values between refits". Nothing says whether the analysis after enrollment re-imputes from all n subjects, or whether the inference classes reuse the arrival-time matrix. Against that, the missing-covariates article ("What 'impute' uses") and `?Design` (`missingness_method = "impute"`) promise that "the same covariates always give the same imputed values". A user would expect the refit proportion, described as a speed setting, to affect at most the assignments, not the analysis of a fixed allocation.
- Observed: `InferenceContinOLS` uses whatever `get_X_imp()` holds after the last arrival. For subjects who arrived after the last refit, those values are predictions from forests grown on the first subjects only. With identical covariates, seed, assignments (`identical(w)` is TRUE) and outcomes, the estimate changes with `imputation_refit_proportion`:
  ```
  refit 0.25  same w as full: TRUE   estimate 0.474036  (full: 0.474036)  max |x1_imp - full x1_imp| = 0.000
  refit 0.5   same w as full: FALSE  estimate 0.629778  (full: 0.474036)  max |x1_imp - full x1_imp| = 0.244
  refit 1     same w as full: TRUE   estimate 0.477467  (full: 0.474036)  max |x1_imp - full x1_imp| = 0.318
  refit 100   same w as full: FALSE  estimate 0.427804  (full: 0.474036)  max |x1_imp - full x1_imp| = 0.612
  ```
  (Refit 0.25 matches `"full"` only because t = 60 happens to be a refit point.) On the farm data (Atkinson, seed 7), refit 1 and refit 100 gave the same `w` but estimates of 0.83090 and 0.83366, while a one-shot `edi_missranger()` of all 60 rows gives 0.85251. There is no documented way to ask for a final full re-imputation before inference. `"full"` does match a one-shot `edi_missranger(cbind(X, indicators), seed = 7)` at every t, and Efron (which only stores the setting) also ends with the one-shot imputation.
- Repro:
  ```r
.libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
library(EDI)
set.seed(1); n = 60
X = data.frame(x1 = rnorm(n), x2 = rnorm(n)); X$x3 = X$x1 + rnorm(n, 0, .5)
X$x1[sample(n, 9)] = NA; X$x3[sample(n, 9)] = NA
y0 = 1 + X$x2 + rnorm(n)
fit = function(...) {
  d = DesignSeqOneByOneAtkinson$new(response_type = "continuous", n = n, seed = 7, ...)
  for (t in 1:n) d$add_one_subject_to_experiment_and_assign(X[t, , drop = FALSE])
  d$add_all_subject_responses(y0 + 0.5 * d$get_w())
  list(w = d$get_w(), est = InferenceContinOLS$new(d)$compute_estimate(), Ximp = as.data.frame(d$get_X_imp()))
}
f = fit(sequential_imputation = "full")
for (p in c(0.25, 0.5, 1, 100)) {
  r = fit(sequential_imputation = "incremental", imputation_refit_proportion = p)
  cat(sprintf("refit %-5g same w as full: %-5s  estimate %.6f  (full: %.6f)  max |x1_imp - full x1_imp| = %.3f\n",
      p, identical(r$w, f$w), r$est, f$est, max(abs(r$Ximp$x1 - f$Ximp$x1))))
}
  ```
- Workaround used, if any: use `sequential_imputation = "full"` when the final covariate-adjusted analysis matters (about 4 s instead of 1 s for 60 farms here), or refit the analysis yourself with `lm` on a one-shot `edi_missranger()` imputation.

