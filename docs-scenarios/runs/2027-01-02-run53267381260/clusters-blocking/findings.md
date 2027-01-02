# Findings: clusters-blocking (EDI 1.0.7, run 2027-01-02)

### F1: On `DesignFixedBlockedCluster` the BCa bootstrap interval is `NA`, and its warning says the design's automatic jackknife unit ("cluster") cannot be used on this design, although the cluster jackknife gives a finite SE, CI and p-value on the same object
- Kind: false message
- Expected (and where the docs say so: help topic or vignette + section): `?InferenceJackknife` Details, "BCa acceleration": "The BCa bootstrap interval and p-value of the nonparametric bootstrap take their acceleration from the same jackknife. On the stratified units it is the skewness of the empirical influence values centred within strata ..." and it lists `"cluster"` on `DesignFixedBlockedCluster` as a stratified unit. `?DesignFixedBlockedCluster` *Jackknife* says `unit = "auto"` resolves to `"cluster"` and is computed (NA only when a block holds exactly one treated and one control cluster, which is not the case here). So either the BCa interval should be finite (its acceleration is available), or, if BCa stays unsupported on purpose (the cluster article still says "a BCa bootstrap interval [is] NA with a warning on this design"), the message should give the real reason instead of saying the cluster jackknife cannot be used.
- Observed: `compute_se(procedure = edi_jackknife())` = 1.799 (`unit = "cluster"`), the jackknife-Wald CI is [-1.998, 5.561] with t(18). On the same object `compute_ci(procedure = edi_bootstrap(B = 501, type = "bca"))` returns `[NA, NA]` with:
  `InferenceContinOLS: bootstrap confidence interval (type = "bca") returned NA (reason: jackknife_block_size_gt_one_not_supported). The BCa acceleration uses the design's automatic jackknife unit ("cluster"), which it cannot use on this blocking design. Use type = "percentile" (or another non-BCa type).`
  `compute_pval(procedure = edi_bootstrap(B = 501, type = "bca"))` is NA with the same warning ("bootstrap p-value (type = \"bca\") returned NA ..."). The reason code `jackknife_block_size_gt_one_not_supported` does not match either: no block has a size problem, and the jackknife on that unit ran.
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  library(EDI)
  set_num_cores(2)
  set.seed(1)
  k = c(3, 3, 4, 4, 5, 5); G = sum(k)
  dsch = factor(rep(sprintf("D%d", 1:6), times = k))
  school = factor(rep(sprintf("S%02d", 1:G), times = sample(12:60, G, replace = TRUE)))
  X = data.frame(school = school, district = dsch[as.integer(school)],
                 pretest = round(rnorm(length(school), 50, 10)))
  des = DesignFixedBlockedCluster$new(response_type = "continuous", strata_cols = "district",
                                      cluster_col = "school", seed = 1)
  des$add_all_subjects_to_experiment(X)
  des$assign_w_to_all_subjects()
  w = des$get_w()
  des$add_all_subject_responses(60 + 4 * w + 0.5 * (X$pretest - 50) +
                                rnorm(G, sd = 5)[as.integer(school)] + rnorm(nrow(X), sd = 10))
  inf = InferenceContinOLS$new(des)
  inf$compute_se(procedure = edi_jackknife())            # 1.799, unit = "cluster"
  inf$compute_ci(procedure = edi_wald(se = edi_jackknife()))   # [-1.998, 5.561], t(18)
  inf$set_seed(1)
  inf$compute_ci(procedure = edi_bootstrap(B = 501, type = "bca"))   # [NA, NA] + the warning above
  ```
- Workaround used, if any: percentile cluster bootstrap interval, as the warning suggests.

### F2: When the stratified cluster jackknife on `DesignFixedBlockedCluster` has fewer than 4 within-block df, its warning says the SE is "too unstable for a normal-reference Wald test or interval", although this jackknife uses a t reference, and the CI's printed reason differs from the warning's reason
- Kind: false message
- Expected (and where the docs say so: help topic or vignette + section): `?DesignFixedBlockedCluster` *Jackknife*: "the Wald reference is t with (number of clusters - number of blocks) degrees of freedom, and at least 4 are needed"; `?InferenceJackknife` *Formulas*: stratified units use "the t distribution with sum_h (n_h - 1) degrees of freedom". The NA is documented; the message should describe the t-reference test it refuses, and one call should give one reason.
- Observed: 5 schools in 2 districts (1 + 4). `compute_se(procedure = edi_jackknife())` and `compute_ci(procedure = edi_wald(se = edi_jackknife()))` both warn:
  `... returned NA (reason: jackknife_too_few_deletion_units). The stratified jackknife has 5 deletion units (unit = "cluster") but only sum_h (n_h - 1) = 3 degrees of freedom within strata; at least 4 are needed, so the standard error is too unstable for a normal-reference Wald test or interval. ...`
  The printed CI object then says `non-estimable: standard error is unavailable (jackknife_estimate_unavailable)`, while the SE object says `(jackknife_too_few_deletion_units)`. When the same design has 4 or more df, the interval is printed with `reference: t(df)`, not normal.
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  library(EDI)
  set_num_cores(2)
  set.seed(3)
  k = c(1, 4); G = sum(k)
  dsch = factor(rep(c("D1", "D2"), times = k))
  school = factor(rep(sprintf("S%02d", 1:G), times = sample(12:60, G, replace = TRUE)))
  X = data.frame(school = school, district = dsch[as.integer(school)],
                 pretest = round(rnorm(length(school), 50, 10)))
  des = DesignFixedBlockedCluster$new(response_type = "continuous", strata_cols = "district",
                                      cluster_col = "school", seed = 3)
  des$add_all_subjects_to_experiment(X)
  des$assign_w_to_all_subjects()
  des$add_all_subject_responses(60 + 4 * des$get_w() + rnorm(G, sd = 5)[as.integer(school)] +
                                rnorm(nrow(X), sd = 10))
  inf = InferenceContinOLS$new(des)
  inf$compute_se(procedure = edi_jackknife())                   # reason jackknife_too_few_deletion_units
  inf$compute_ci(procedure = edi_wald(se = edi_jackknife()))    # same warning; printed reason jackknife_estimate_unavailable
  ```
- Workaround used, if any: none needed (the randomization test, as the message suggests).

### F3: `?Design` says that under the design's own seed a fixed design's first redraw is its realized allocation (and that randomization inference skips it for that reason), but on `DesignFixedBlockedCluster` (and `DesignFixedBlocking`) the first redraw differs from the realized allocation
- Kind: false docs
- Expected (and where the docs say so: help topic or vignette + section): `?Design`, *What `seed` guarantees*: "A fixed design applies the seed with `set.seed()` on the global RNG at the start of every draw (`assign_w_to_all_subjects()`, `draw_ws_according_to_design()`), so the same seed always gives the same allocation and a repeated call repeats the first draw"; *Randomization inference and the seed*: "Under the design's own seed a fixed design's first redraw would be its realized allocation again, so that draw is skipped and the reference draws start with the next one."
- Observed: with `seed = 1`, `draw_ws_according_to_design(3)[, 1]` equals `get_w()` on `DesignFixedCluster`, `DesignFixediBCRD` and `DesignFixedBernoulli` (TRUE), but not on `DesignFixedBlockedCluster` or `DesignFixedBlocking` (FALSE; none of the first 3 redraws equals the realized allocation). Repeated `draw_ws_according_to_design()` calls do repeat each other, and two seed-1 designs give the same `w`, so reproducibility holds. What fails is the stated link between assignment and first redraw. So on these designs the "skipped" first draw is a valid draw, not a copy of the realized one, or the skip rule is not what the page says. The page does not say which.
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  library(EDI)
  set_num_cores(2)
  set.seed(1)
  k = c(3, 3, 4, 4, 5, 5); G = sum(k)
  dsch = factor(rep(sprintf("D%d", 1:6), times = k))
  school = factor(rep(sprintf("S%02d", 1:G), times = sample(12:60, G, replace = TRUE)))
  X = data.frame(school = school, district = dsch[as.integer(school)])
  first_redraw_is_realized = function(des) {
    des$add_all_subjects_to_experiment(X)
    des$assign_w_to_all_subjects()
    all(des$draw_ws_according_to_design(3)[, 1] == des$get_w())
  }
  first_redraw_is_realized(DesignFixedCluster$new(response_type = "continuous", cluster_col = "school", seed = 1))   # TRUE
  first_redraw_is_realized(DesignFixedBlockedCluster$new(response_type = "continuous", strata_cols = "district",
                                                         cluster_col = "school", seed = 1))                        # FALSE
  first_redraw_is_realized(DesignFixedBlocking$new(response_type = "continuous", strata_cols = "district",
                                                   equal_block_sizes = FALSE, seed = 1))                           # FALSE
  ```
- Workaround used, if any: none needed; `inf$set_seed()` was used for every randomization result reported.

### F4: On `DesignFixedCluster` the leave-one-cluster-out jackknife-Wald interval uses a normal reference and covers about 0.89–0.90 at nominal 0.95 with 10 schools, while the same deletion on `DesignFixedBlockedCluster` gets a t(G − H) reference
- Kind: inconsistency
- Expected (and where the docs say so: help topic or vignette + section): `?InferenceJackknife` *Formulas* moved the stratified units to a t reference because the normal one under-covered ("on SPBR with about 31 degrees of freedom the normal-reference 95% interval covered 0.930 and the t interval 0.943"). `?DesignFixedBlockedCluster` *Jackknife* uses t(clusters − blocks). The cluster article lists `edi_wald(se = edi_jackknife(unit = "cluster"))` among the procedures that are "cluster-aware on every inference class that offers them", and its checklist recommends cluster-aware procedures when clusters are few. On an unblocked cluster trial, which is the stratified case with one stratum, the analogous reference is t(G − 1). It is accepted from G = 5 (`G - 1` ≥ 4 df), where a normal reference is clearly too narrow.
- Observed: the printed reference is `reference: normal`. Null-effect simulation, 10 schools of 12–60 pupils, ICC ≈ 0.2, `InferenceContinOLS` adjusted for pretest:
  - 600 reps: jackknife-Wald (normal) 0.903; the same SE with t(9) 0.938; CR2 0.942.
  - 16 schools, 400 reps: 0.917 (normal), 0.940 (t(15)), CR2 0.938.
  - The repro below, 300 reps: 0.887 vs CR2 0.933.
  No warning is given. Related to `ds-clusters-blocking-50452265579-f8` (the `"block"` unit on the blocked-cluster design), but this is the design's automatic cluster unit on `DesignFixedCluster`.
- Repro (about 80 s):
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  suppressMessages(library(EDI))
  set_num_cores(2)
  G = 10
  one = function(rep) {
    set.seed(5000 + rep)
    school = factor(rep(sprintf("S%02d", 1:G), times = sample(12:60, G, replace = TRUE)))
    X = data.frame(school = school, pretest = round(rnorm(length(school), 50, 10)))
    des = DesignFixedCluster$new(response_type = "continuous", cluster_col = "school", seed = rep)
    des$add_all_subjects_to_experiment(X); des$assign_w_to_all_subjects()
    des$add_all_subject_responses(60 + 0.5 * (X$pretest - 50) + rnorm(G, sd = 5)[as.integer(school)] +
                                  rnorm(nrow(X), sd = 10))           # true effect 0
    inf = InferenceContinOLS$new(des)
    cj = as.numeric(inf$compute_ci(procedure = edi_wald(se = edi_jackknife(unit = "cluster"))))
    cc = as.numeric(inf$compute_ci())
    c(jackknife = cj[1] <= 0 & 0 <= cj[2], CR2 = cc[1] <= 0 & 0 <= cc[2])
  }
  res = t(sapply(1:300, one))
  colMeans(res)   # jackknife about 0.90, CR2 about 0.94
  # printed reference of the jackknife-Wald: "normal" here, "t(G - H)" for the same deletion on DesignFixedBlockedCluster
  ```
- Workaround used, if any: `edi_wald(se = edi_jackknife(unit = "cluster"), df = G - 1)`, which `?edi_wald` documents for the jackknife SE. The jk_t column above is that interval.
