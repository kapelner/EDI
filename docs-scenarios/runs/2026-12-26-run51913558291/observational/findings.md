### F1: On `ObservationalDesignBlocks`, `edi_bootstrap(resample = "resample_blocks")` and `resample = "within_blocks"` are refused, so clustered observational data (which the help page names as a use case) has no cluster bootstrap, while `DesignFixedBlocking` with the same `m` offers both
- Kind: documented option fails
- Expected (and where the docs say so: help topic or vignette + section): `?edi_wald`, argument `resample`: "`"auto"`, `"design_default"`, `"within_blocks"` or `"resample_blocks"` ...; the last two need a blocking design." `ObservationalDesignBlocks` reports `is_blocking_design() == TRUE`. `?ObservationalDesignBlocks` (Description) says the blocks are a resampling structure for data that is "matched/stratified/clustered (e.g. matched case-control sets, repeated measurements within site)". For clusters, resampling whole blocks is the right bootstrap, and `?InferenceJackknife` already deletes whole blocks by default on this design ("right for matched sets and clusters"). So at least `resample = "resample_blocks"` should be offered, as it is on `DesignFixedBlocking`.
- Observed: `get_supported_values("bootstrap", "resample", "ci")` gives only `"design_default"` on `ObservationalDesignBlocks`, but `"design_default" "within_blocks" "resample_blocks"` on `DesignFixedBlocking(m = clinic)` with the same data. Requesting it gives:
  `InferenceIncidLogRegr does not support this bootstrap procedure: edi_bootstrap(resample = "resample_blocks") for compute_ci(); the class registry lists "design_default". (unsupported procedure, reason "blocking_design_resample_not_met")`
  On the full analysis data (6 clinics, 150 patients, covariates age, sev, female; `analysis.R`), the same data in `DesignFixedBlocking` gives a block-bootstrap CI `[0.2461, 0.8169]`. The shorter repro below uses fewer covariates, so its numbers differ, but the refusal is the same. The default bootstrap on the observational design gives `[-0.2155, 1.382]`, and the default jackknife (whole clinics deleted) gives `[0.3145, 0.741]`. So the design's two resampling procedures treat the blocks differently, as clusters in the jackknife and as strata in the bootstrap, and the user cannot pick the matching bootstrap. The reason `blocking_design_resample_not_met` is also odd for a design that reports itself as blocking. (Related to, but not the same as, known finding `ds-observational-47501632286-f4`, which is about the Bayesian bootstrap's `weighting_unit_type` message.)
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  library(EDI)
  set.seed(4242)
  sizes = c(30, 22, 18, 40, 15, 25); n = sum(sizes); clinic = rep(1:6, sizes)
  X = data.frame(age = round(rnorm(n, 55, 10)), sev = rnorm(n))
  w = rbinom(n, 1, plogis(0.6 * X$sev)); yb = rbinom(n, 1, plogis(-1 + 0.8 * w + 0.5 * X$sev))
  db = ObservationalDesignBlocks$new(response_type = "incidence", m = clinic)
  db$add_all_subjects_to_experiment(X); db$assign_w_to_all_subjects(w_precomputed = w); db$add_all_subject_responses(yb)
  il = InferenceIncidLogRegr$new(db); il$num_cores = 1L
  db$is_blocking_design()                                   # TRUE
  il$get_supported_values("bootstrap", "resample", "ci")    # "design_default" only
  try(il$compute_ci(procedure = edi_bootstrap(B = 199, type = "percentile", resample = "resample_blocks")))
  dfb = DesignFixedBlocking$new(n = n, response_type = "incidence", m = clinic, equal_block_sizes = FALSE, prob_T = 0.5)
  dfb$add_all_subjects_to_experiment(X); dfb$assign_w_to_all_subjects(w_precomputed = w); dfb$add_all_subject_responses(yb)
  il2 = InferenceIncidLogRegr$new(dfb); il2$num_cores = 1L
  il2$get_supported_values("bootstrap", "resample", "ci")   # all three
  il2$compute_ci(procedure = edi_bootstrap(B = 199, type = "percentile", resample = "resample_blocks"))
  ```
- Workaround used, if any: load the observational data into `DesignFixedBlocking(m = , equal_block_sizes = FALSE)` only to get the block bootstrap, and ignore that design's randomization procedures, which would be invalid here. Or use the default leave-one-block-out jackknife.

### F2: `InferenceContinOLS` bootstrap replicates that contain no treated subject report a covariate's slope as the treatment effect and are counted as usable, so the percentile CI and the bootstrap p-value are silently wrong when the treated arm is small
- Kind: inconsistency
- Expected (and where the docs say so: help topic or vignette + section): a resample with no treated subject cannot estimate the treatment effect, so that replicate should be non-finite: dropped from the CI and counted against `usable_replicates`. `InferenceAllSimpleAverageDiff` does this on the same data. Its warning reads "returned NA because 358 of 999 bootstrap replicates were non-finite ... The bootstrap confidence interval drops non-finite replicates". `?ObservationalDesign` sends users of non-randomized data to "plain nonparametric bootstrap", and on observational data the treated arm is often small.
- Observed: n = 30, 3 treated, `y = 1 + 2 w + 50 x1 + e`. The Wald CI is `[1.153, 3.865]`. `compute_ci(procedure = edi_bootstrap(type = "percentile", B = 999))` gives `[1.385, 50.15]` with `attr(, "diagnostics")$usable_replicates = 999`. 40 of the 999 draws in `attr(, "edi_draws")` are about 50, the slope of `x1` (`coef(lm(y ~ x1))` = 50.2). The bootstrap p-value is `0.08008`. There is no warning. With 1 treated of 30 the share is about 35% (70 of 199 draws above 25) and the CI is `[0.8533, 50.5]`. The Wald path on the same 1-treated data correctly refuses (`reason: leverage_one`), and its warning tells the user to "call compute_ci(procedure = edi_bootstrap())", which leads straight to this wrong interval.
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  library(EDI)
  set.seed(11)
  n = 30; X = data.frame(x1 = rnorm(n)); w = rep(0L, n); w[c(3, 7, 19)] = 1L
  y = 1 + 2 * w + 50 * X$x1 + rnorm(n)
  d1 = ObservationalDesign$new(response_type = "continuous")
  d1$add_all_subjects_to_experiment(X); d1$assign_w_to_all_subjects(w_precomputed = w); d1$add_all_subject_responses(y)
  i = InferenceContinOLS$new(d1); i$num_cores = 1L; i$set_seed(1)
  i$compute_ci()                                                   # Wald [1.153, 3.865]
  r = i$compute_ci(procedure = edi_bootstrap(type = "percentile", B = 999)); r   # [1.385, 50.15]
  attr(r, "diagnostics")$usable_replicates                         # 999
  sum(attr(r, "edi_draws") > 25)                                   # 40 draws equal the x1 slope
  i$compute_pval(procedure = edi_bootstrap(type = "percentile", B = 999))        # 0.08
  ```
- Workaround used, if any: none inside EDI for OLS. `InferenceAllSimpleAverageDiff` flags such replicates correctly. With a small arm, use Wald or jackknife SEs, or check `attr(, "edi_draws")` for values far from the estimate.

