### F1: With `n = NULL`, `get_y()` is silently shorter than `get_t()` / `get_w()`: it stops at the last subject whose outcome has been recorded, so pending outcomes of the most recent enrollees are not shown as `NA`
- Kind: inconsistency
- Expected (and where the docs say so: help topic or vignette + section): `?Design` `get_y()` "A numeric vector of subject responses"; `get_w()` and `get_X()` return one entry/row per enrolled subject (t of them), and with `n` set `get_y()` has one entry per planned subject with `NA` for pending ones. With `n = NULL` the natural expectation is one entry per enrolled subject (length `get_t()`), `NA` where the outcome is still pending. Nothing in the docs says the length depends on which outcomes have come in.
- Observed: with 6 subjects enrolled and outcomes only for subjects 2 and 4, `get_w()` has length 6, `get_X()` 6 rows, but `get_y()` is `NA 5.5 NA 7.5` (length 4). In my trial's interim look (t = 35 enrolled, 24 outcomes known), `which(is.na(d$get_y()))` returned only `3 7 15`, hiding the 8 pending outcomes of subjects 28-35, so a count of "outcomes still pending" from `get_y()` is wrong (3 instead of 11). With `n = 10` the same calls give `get_y()` of length 10 and `get_w()` of length 10 (padded with `NA`), while `get_X()` has 6 rows: a third convention.
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  library(EDI)
  d = DesignSeqOneByOneEfron$new(response_type = "continuous", n = NULL, seed = 1)
  set.seed(1)
  for (i in 1:6) d$add_one_subject_to_experiment_and_assign(data.frame(x = rnorm(1)))
  d$add_one_subject_response(2, 5.5)
  d$add_one_subject_response(4, 7.5)
  d$get_t()            # 6
  length(d$get_w())    # 6
  nrow(d$get_X())      # 6
  d$get_y()            # NA 5.5 NA 7.5   (length 4, subjects 5 and 6 missing)
  sum(is.na(d$get_y()))  # 2, but 4 outcomes are pending
  ```
- Workaround used, if any: pad it myself: `y = d$get_y(); length(y) = d$get_t()`.

### F2: `get_matching_cluster_ids(m_vec = )` accepts a match vector of the wrong length, a "pair" with three members, non-integer and negative ids, all without a word
- Kind: accepted bad input
- Expected (and where the docs say so: help topic or vignette + section): `?DesignSeqOneByOneKK14`, `get_matching_cluster_ids()`: "`m_vec` Optional integer match vector, one entry per subject: the pair id, or `0` / `NA` for an unmatched subject", "the two members of matched pair `k` share id `k`", "Returns: An integer vector of length `n`." A vector that is not one entry per subject, or whose "pair" has three members, is not a match vector and should be refused (the help recommends these ids for clustering SEs and cross-checks, where a wrong vector silently gives wrong clusters).
- Observed (design with 7 enrolled subjects):
  - `m_vec = c(1, 1, 0)` returns `1 1 2` (length 3, not 7), no warning.
  - `m_vec = c(1, 1, 1, 0, 0, 0, 0)` returns `1 1 1 2 3 4 5`: a three-member "pair", no warning.
  - `m_vec = c(1.5, 1.5, 0, 0, 0, 0, 0)` returns `1 1 2 3 4 5 6` (non-integer id silently renumbered).
  - `m_vec = c(-1, -1, 0, 0, 0, 0, 0)` returns `1 2 3 4 5 6 7` (the negative "pair" silently split into two singletons).
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  library(EDI)
  d = DesignSeqOneByOneKK14$new(response_type = "continuous", n = NULL, lambda = 1, seed = 5)
  xs = data.frame(a = c(1, 2, 3, 1, 5, 6, 7), b = c(1, 0, 2, 1, 4, 1, 3))
  for (i in 1:7) d$add_one_subject_to_experiment_and_assign(xs[i, , drop = FALSE])
  d$get_matching_cluster_ids()                                   # 3 2 1 4 1 2 3 (fine)
  d$get_matching_cluster_ids(m_vec = c(1, 1, 0))                 # 1 1 2  (wrong length accepted)
  d$get_matching_cluster_ids(m_vec = c(1, 1, 1, 0, 0, 0, 0))     # 1 1 1 2 3 4 5 (3-member pair)
  d$get_matching_cluster_ids(m_vec = c(1.5, 1.5, 0, 0, 0, 0, 0)) # 1 1 2 3 4 5 6
  d$get_matching_cluster_ids(m_vec = c(-1, -1, 0, 0, 0, 0, 0))   # 1 2 3 4 5 6 7
  ```
- Workaround used, if any: none needed; I only use the default (`m_vec` omitted).

### F3: `DesignSeqOneByOne$add_one_subject()` is documented to enroll the subject *and draw its assignment*, but it draws none; the design is then silently corrupted (later assignments return `NA` under `n = NULL`; with `n` set the trial is reported complete with an `NA` assignment and inference fails with an internal message)
- Kind: false docs
- Expected (and where the docs say so: help topic or vignette + section): `?DesignSeqOneByOne`, method `add_one_subject()`: "Add subject-specific measurements for the next subject entrant. ... Returns: Called for its side effect of enrolling the subject and drawing its assignment". So after `add_one_subject(x)` the subject should have a 0/1 assignment, or, if the method only enrolls, the docs should say so, say how to assign (`assign_wt()` does not do it, see below), and later assignments should not be affected.
- Observed:
  - After `add_one_subject(data.frame(x = 1))`: `get_t()` is 1 but `get_w()` is empty (`n = NULL`) or `NA NA NA NA` (`n = 4`). `print_current_subject_assignment()` prints "Subject number 1 is assigned to NA via design DesignSeqOneByOneEfron".
  - Calling `assign_wt()` next returns `0` but stores nothing (`get_w()` still empty).
  - `n = NULL`: the next three `add_one_subject_to_experiment_and_assign()` calls each return `NA` (no warning), while `get_w()` afterwards is `1 1 1` (length 3 for t = 4): the returned and stored assignments disagree.
  - `n = 4`: later assignments work, `get_w()` is `NA 1 1 1`, `check_experiment_completed()` returns `TRUE` after all 4 responses, and `InferenceContinOLS$new(d)$compute_estimate()` fails with "NA/NaN/Inf in foreign function call (arg 1)", which does not say that subject 1 has no assignment.
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  library(EDI)
  d = DesignSeqOneByOneEfron$new(response_type = "continuous", n = NULL, seed = 2)
  d$add_one_subject(data.frame(x = 1))
  d$get_t(); d$get_w()                 # 1, integer(0)/empty
  d$assign_wt(); d$get_w()             # returns 0, w still empty
  d$print_current_subject_assignment() # "... assigned to NA ..."
  for (x in 2:4) print(d$add_one_subject_to_experiment_and_assign(data.frame(x = x)))  # NA NA NA
  d$get_t(); d$get_w()                 # 4, 1 1 1

  d4 = DesignSeqOneByOneEfron$new(response_type = "continuous", n = 4, seed = 2)
  d4$add_one_subject(data.frame(x = 1))
  for (x in 2:4) d4$add_one_subject_to_experiment_and_assign(data.frame(x = x))
  d4$get_w()                           # NA 1 1 1
  for (i in 1:4) d4$add_one_subject_response(i, i + 0.5)
  d4$check_experiment_completed()      # TRUE
  InferenceContinOLS$new(d4)$compute_estimate()  # Error: NA/NaN/Inf in foreign function call (arg 1)
  ```
- Workaround used, if any: use only `add_one_subject_to_experiment_and_assign()` (as the articles do).

### F4: `InferenceBaiAdjustedTKK14` and `InferenceBaiAdjustedTKK21` are documented to differ in their pair distance (plain squared Euclidean vs KK21's covariate-weighted distance), but they return identical estimates, CIs and p-values to every digit, even when KK21's weights are 0.94 / 0.06 and the noise covariate has 10x the scale; `TKK21` also runs silently on a KK14 design, which has no covariate weights
- Kind: false docs
- Expected (and where the docs say so: help topic or vignette + section): `?InferenceBaiAdjustedTKK14` Description: "The two leaves differ only in how pair distance is defined during matching: this class (KK14) uses the plain squared Euclidean distance sum_j (x_{1j} - x_{2j})^2 ..., unlike KK21's covariate-weighted distance." `?InferenceBaiAdjustedTKK21` Description: "this class (KK21) uses the design's covariate-weighted squared distance sum_j w_j (x_{1j} - x_{2j})^2, where w_j are the design's `covariate_weights`". With x2 on a 10x larger scale and weights (0.94, 0.06), the unweighted and weighted distances order the pairs very differently, so the pair-of-pairs variance (and the CI/p) should differ. (Also, if "during matching" means the design's own matching, the KK14 page's "plain squared Euclidean distance" contradicts `?DesignSeqOneByOneKK14`, which matches on the Mahalanobis distance.) The matching-on-the-fly article lists both classes as distinct options.
- Observed: on an n = NULL KK21 design (80 subjects, 34 pairs, final weights 0.94 0.06):
  ```
                           2.5%       97.5%
  TKK14 0.8047952318 0.3279224654 1.281667998 0.0009405310874
  TKK21 0.8047952318 0.3279224654 1.281667998 0.0009405310874
  ```
  Same with `convex_flag = TRUE` (both 0.7823971 [0.3071828, 1.257611], p 0.001251381). On a KK14 design of the same data, `InferenceBaiAdjustedTKK21$new()` runs without a word and again equals TKK14 (0.791895 [0.3245065, 1.259284]). The same identity held on my 60-patient trial under both KK14 and KK21 (e.g. KK21: 1.902656 [0.7867918, 3.01852], p 0.0008319868 for both).
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  library(EDI)
  set.seed(321)
  n = 80
  X = data.frame(x1 = rnorm(n), x2 = rnorm(n, 0, 10))   # x1 prognostic, x2 noise on a large scale
  y0 = 3 * X$x1 + rnorm(n)
  d = DesignSeqOneByOneKK21$new(response_type = "continuous", n = NULL, seed = 4)
  for (i in 1:n) { w = d$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
                   d$add_one_subject_response(i, y0[i] + w) }
  round(d$get_covariate_weights(), 3)                     # 0.94 0.06
  b14 = InferenceBaiAdjustedTKK14$new(d); b21 = InferenceBaiAdjustedTKK21$new(d)
  r14 = c(b14$compute_estimate(), b14$compute_ci(), b14$compute_pval())
  r21 = c(b21$compute_estimate(), b21$compute_ci(), b21$compute_pval())
  rbind(r14, r21); identical(r14, r21)                    # TRUE
  d14 = DesignSeqOneByOneKK14$new(response_type = "continuous", n = NULL, seed = 4)
  for (i in 1:n) { w = d14$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
                   d14$add_one_subject_response(i, y0[i] + w) }
  InferenceBaiAdjustedTKK21$new(d14)$compute_ci()         # runs; equals TKK14 on d14
  ```
- Workaround used, if any: none; I report `InferenceContinKKOLSOneLik` as the primary KK analysis.
