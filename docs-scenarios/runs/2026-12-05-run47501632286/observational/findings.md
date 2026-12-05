# Findings: observational (run 2026-12-05)

### F1: On `ObservationalDesignMatching` the Bayesian bootstrap gives Dirichlet weights to single subjects and ignores the pairs, although the help page says it keeps them, so its spread is about 4 times too large
- Kind: false docs
- Expected (and where the docs say so: help topic or vignette + section): `?ObservationalDesignMatching`, Description, "Why not just `ObservationalDesignBlocks` with block size 2?": "several `Inference` components (jackknife, nonparametric bootstrap, Bayesian bootstrap, exchangeable-resampling-unit selection) branch on it to use pair-preserving resampling". `?InferenceBayesianBootstrap` (`compute_estimate_with_bootstrap_weights`) says that for matching designs the weights "may instead be ... pair-, or matched-set-level weights". So the Bayesian bootstrap should weight pairs, as it does on `DesignFixedBinaryMatch` with the same pairs.
- Observed: With a strong pair effect, the SD of the Bayesian-bootstrap distribution on `ObservationalDesignMatching` is 0.262. That matches hand Dirichlet weights on subjects (0.258). `DesignFixedBinaryMatch` with the same data and pairs gives 0.067, which matches hand weights on pairs (0.066). The nonparametric bootstrap does keep the pairs on both designs (0.0686 on each). There is no warning. The Bayesian-bootstrap CI and p-value on `ObservationalDesignMatching` are therefore much too conservative. In the main analysis (118 propensity-score-matched pairs) the Bayesian-bootstrap 95% CI was [1.078, 1.703], against [1.129, 1.629] for the pair bootstrap and [1.124, 1.624] for the paired t-test.
  ```
       obs_matching_BB       binarymatch_BB  obs_matching_NPboot
            0.26173610           0.06672987           0.06856444
    binarymatch_NPboot    hand_pair_weights hand_subject_weights
            0.06856444           0.06630549           0.25766608
  ```
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  library(EDI)
  set.seed(11); P <- 100; n <- 2*P; pid <- rep(1:P, each = 2)
  pe <- rnorm(P, sd = 2)                            # strong pair effect
  w <- as.vector(sapply(1:P, function(k) sample(0:1)))
  y <- pe[pid] + 0.5*w + rnorm(n, sd = 0.5); X <- data.frame(x = rnorm(n))
  mk <- function(d) { d$add_all_subjects_to_experiment(X); d$assign_w_to_all_subjects(w_precomputed = w); d$add_all_subject_responses(y); d }
  obs <- mk(ObservationalDesignMatching$new(response_type = "continuous", n = n))
  bm  <- mk(DesignFixedBinaryMatch$new(n = n, response_type = "continuous", m = pid))
  bb_sd <- function(d) { i <- InferenceAllSimpleAverageDiff$new(d); i$num_cores <- 1L; i$set_seed(1)
    sd(i$approximate_bayesian_bootstrap_distribution_beta_hat_T(B = 2000, show_progress = FALSE)) }
  np_sd <- function(d) { i <- InferenceAllSimpleAverageDiff$new(d); i$num_cores <- 1L; i$set_seed(1)
    sd(i$approximate_bootstrap_distribution_beta_hat_T(B = 2000, show_progress = FALSE)) }
  wmd <- function(wt) sum(wt*y*w)/sum(wt*w) - sum(wt*y*(1-w))/sum(wt*(1-w))
  set.seed(2); rdir <- function(k) { g <- rexp(k); g/sum(g) }
  c(obs_matching_BB = bb_sd(obs), binarymatch_BB = bb_sd(bm),
    obs_matching_NPboot = np_sd(obs), binarymatch_NPboot = np_sd(bm),
    hand_pair_weights = sd(replicate(2000, wmd(rep(rdir(P), each = 2)))),
    hand_subject_weights = sd(replicate(2000, wmd(rdir(n)))))
  ```
- Workaround used, if any: Use the nonparametric bootstrap (`compute_bootstrap_confidence_interval`) or the pair jackknife, which do keep the pairs. `weighting_unit_type = "resample_blocks"` is rejected on this design (see F2).

### F2: `ObservationalDesignMatching` says it is a matching design, but every inference class that uses the pairs refuses it, so the only asymptotic intervals available ignore the pairing
- Kind: inconsistency
- Expected (and where the docs say so: help topic or vignette + section): `?ObservationalDesignMatching` presents the class as the observational counterpart of `DesignFixedBinaryMatch` ("the same relationship `DesignFixedBinaryMatch` has to `DesignFixed`"). It reports `is_matching_design() == TRUE` and `capabilities()` includes `"matching"`. A matched-pairs analysis (paired difference, pair-stratified Cox, pair random effects) should therefore be available, as it is for `DesignFixedBinaryMatch` with the same pairs. If it is not, the help page should say so. `?InferenceSurvivalStratCoxPHRegr`, "Matched designs", promises a warning at construction on a matched design. It sends the user to `InferenceSurvivalKKStratCoxPHOneLik`.
- Observed: `applicable_inference_class_names()` on `ObservationalDesignMatching` leaves out every pair-aware class that is offered for `DesignFixedBinaryMatch`: `InferenceBaiAdjustedTKK14/21`, `InferenceContinKKGLMM`, `InferenceContinKKOLSOneLik`, `InferenceContinKKQuantileRegrOneLik` and `InferenceContinKKRobustRegrOneLik`. For survival, `InferenceSurvivalKKStratCoxPHOneLik` is missing too. Constructing these classes on the design errors with, e.g., "InferenceBaiAdjustedTKK14 requires a KK matching-on-the-fly design (DesignSeqOneByOneKK14) or DesignFixedBinaryMatch." Every class that remains computes an unpaired interval. With a strong pair effect, the 95% CI from `InferenceAllSimpleAverageDiff` is [-0.164, 1.314]. On the same data, the paired interval from `DesignFixedBinaryMatch` + Bai is [0.407, 0.743], and `t.test(paired = TRUE)` gives [0.398, 0.752]. `InferenceSurvivalStratCoxPHRegr` on `ObservationalDesignMatching` gives no warning that it ignores the pairs (0 warnings). On `DesignFixedBinaryMatch` it warns: "... ignores the matched pairs of this design; it is NOT coxph(... + strata(pair)). Use InferenceSurvivalKKStratCoxPHOneLik ...". The class that warning recommends also refuses `ObservationalDesignMatching`. Only the jackknife, the nonparametric bootstrap and `InferenceIncidCMH` use the pairs.
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  library(EDI)
  set.seed(11); P <- 60; n <- 2*P; pid <- rep(1:P, each = 2)
  w <- as.vector(sapply(1:P, function(k) sample(0:1)))
  y <- rnorm(P, sd = 2)[pid] + 0.5*w + rnorm(n, sd = 0.5); X <- data.frame(x = rnorm(n))
  mk <- function(d) { d$add_all_subjects_to_experiment(X); d$assign_w_to_all_subjects(w_precomputed = w); d$add_all_subject_responses(y); d }
  obs <- mk(ObservationalDesignMatching$new(response_type = "continuous", n = n))
  bm  <- mk(DesignFixedBinaryMatch$new(n = n, response_type = "continuous", m = pid))
  obs$is_matching_design()
  setdiff(bm$applicable_inference_class_names(), obs$applicable_inference_class_names())
  for (cl in c("InferenceBaiAdjustedTKK14", "InferenceContinKKOLSOneLik", "InferenceContinKKGLMM"))
    print(tryCatch({ get(cl)$new(obs); "constructed" }, error = function(e) conditionMessage(e)))
  i <- InferenceAllSimpleAverageDiff$new(obs); i$num_cores <- 1L
  i$compute_asymp_confidence_interval()                       # unpaired: [-0.164, 1.314]
  b <- InferenceBaiAdjustedTKK14$new(bm); b$num_cores <- 1L
  b$compute_asymp_confidence_interval()                       # paired, same data: [0.407, 0.743]
  t.test(y[w == 1][order(pid[w == 1])], y[w == 0][order(pid[w == 0])], paired = TRUE)$conf.int
  # survival: no "ignores the matched pairs" warning on the observational class
  set.seed(1); ys <- rexp(n)
  so <- ObservationalDesignMatching$new(response_type = "survival", n = n)
  so$add_all_subjects_to_experiment(X); so$assign_w_to_all_subjects(w_precomputed = w); so$add_all_subject_responses(ys)
  invisible(InferenceSurvivalStratCoxPHRegr$new(so))         # silent
  tryCatch(InferenceSurvivalKKStratCoxPHOneLik$new(so), error = function(e) conditionMessage(e))
  ```
- Workaround used, if any: For a paired interval, load the same data into `DesignFixedBinaryMatch(m = pid)`. Its randomization procedures must then be ignored, because the data were not randomized. Otherwise use the pair jackknife or the pair bootstrap on `ObservationalDesignMatching`.

### F3: The refusal messages of `InferenceContinKKOLSOneLik` and `InferenceContinKKRobustRegrOneLik` name only `DesignSeqOneByOneKK14`, but both classes also accept `DesignFixedBinaryMatch`
- Kind: false message
- Expected (and where the docs say so: help topic or vignette + section): An error message that lists the designs the class accepts. Its sibling classes do this: `InferenceContinKKGLMM`: "... (DesignSeqOneByOneKK14 or subclass) or DesignFixedBinaryMatch." and `InferenceContinKKQuantileRegrOneLik`: "... (DesignSeqOneByOneKK14) or DesignFixedBinaryMatch."
- Observed: `InferenceContinKKOLSOneLik$new(<ObservationalDesignMatching>)` gives "InferenceContinKKOLSOneLik requires a KK matching-on-the-fly design (DesignSeqOneByOneKK14 or subclass)." But `InferenceContinKKOLSOneLik$new(<DesignFixedBinaryMatch>)` constructs fine and returns an estimate. `InferenceContinKKRobustRegrOneLik` gives the same incomplete message. `DesignFixedBinaryMatch` is not a `DesignSeqOneByOneKK14` subclass. A user who has fixed, existing pairs would wrongly conclude that the class cannot be used for them.
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  library(EDI)
  set.seed(1); n <- 40; X <- data.frame(x = rnorm(n)); w <- rep(c(1, 0), n/2); y <- rnorm(n) + w
  mk <- function(d) { d$add_all_subjects_to_experiment(X); d$assign_w_to_all_subjects(w_precomputed = w); d$add_all_subject_responses(y); d }
  obs <- mk(ObservationalDesignMatching$new(response_type = "continuous", n = n))
  bm  <- mk(DesignFixedBinaryMatch$new(n = n, response_type = "continuous", m = rep(1:(n/2), each = 2)))
  for (cl in c("InferenceContinKKOLSOneLik", "InferenceContinKKRobustRegrOneLik", "InferenceContinKKQuantileRegrOneLik"))
    print(tryCatch({ get(cl)$new(obs); "ok" }, error = function(e) conditionMessage(e)))
  inherits(bm, "DesignSeqOneByOneKK14")                       # FALSE
  InferenceContinKKOLSOneLik$new(bm)$compute_estimate()       # works anyway
  ```
- Workaround used, if any: none needed.

### F4: Rejecting `weighting_unit_type` on a design outside the four listed blocking classes, the error names a nonexistent argument `bootstrap_type` and calls the design not a blocking design, though it reports `is_blocking_design() == TRUE`
- Kind: useless message
- Expected (and where the docs say so: help topic or vignette + section): `?InferenceBayesianBootstrap`, `weighting_unit_type`: `"within_blocks"` / `"resample_blocks"` are "Only legal for blocking-style designs that support block-aware weighting: DesignFixedBlocking, DesignFixedOptimalBlocks, DesignSeqOneByOneSPBR, and DesignFixedBlockedCluster". The error should name the argument the user passed (`weighting_unit_type`). It should also say that `ObservationalDesignBlocks` / `ObservationalDesignMatching` are not supported, rather than that the design is not a blocking design.
- Observed: `Error: bootstrap_type can only be set for blocking designs: DesignFixedBlocking, DesignFixedOptimalBlocks, DesignSeqOneByOneSPBR, DesignFixedBlockedCluster`. The method has no `bootstrap_type` argument. On the same object, `des$is_blocking_design()` is `TRUE` and `des$capabilities()` includes `"blocking"`. `?ObservationalDesignBlocks` says its blocks act "exactly as they do for DesignFixedBlocking". So a user has no way to choose whole-block (cluster) Bayesian-bootstrap weights for observational clustered data, which that page names as a use case ("repeated measurements within site").
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  library(EDI)
  set.seed(1); m <- rep(1:6, each = 8); n <- length(m)
  d <- ObservationalDesignBlocks$new(response_type = "continuous", m = m)
  d$add_all_subjects_to_experiment(data.frame(x = rnorm(n)))
  d$assign_w_to_all_subjects(w_precomputed = rep(0:1, n/2)); d$add_all_subject_responses(rnorm(n))
  d$is_blocking_design(); d$capabilities()
  i <- InferenceAllSimpleAverageDiff$new(d); i$num_cores <- 1L
  tryCatch(i$approximate_bayesian_bootstrap_distribution_beta_hat_T(B = 50, show_progress = FALSE,
           weighting_unit_type = "resample_blocks"), error = function(e) conditionMessage(e))
  ```
- Workaround used, if any: Use the default weighting, which on `ObservationalDesignBlocks` matched within-block weights, or use the jackknife with `unit = "block"`.

### F5: The constructor `seed` of the observational designs has no effect on bootstrap resampling, although `?ObservationalDesign` says it does
- Kind: false docs
- Expected (and where the docs say so: help topic or vignette + section): `?ObservationalDesign`, Arguments, `seed`: "Integer seed for reproducibility. ... `seed` only affects RNG-dependent behavior inherited from `Design` unrelated to treatment assignment (e.g. imputation, bootstrap resampling)." So two designs built with `seed = 1` should give the same bootstrap interval, and `seed = 1` vs `seed = 2` should differ.
- Observed: `seed` does make imputation reproducible (the same imputed BMI value both times). The bootstrap ignores it. Two `ObservationalDesignBlocks` objects with `seed = 1` give different percentile CIs: [0.6713, 1.7421] and [0.7379, 1.7843]. Plain `ObservationalDesign(seed = 1)` gives [0.6171, 1.6930] and [0.6303, 1.7173]. Under the same global `set.seed(9)`, `seed = 1` and `seed = 2` give identical intervals ([0.6226, 1.7077] both): the bootstrap uses only the global RNG. Only the inference object's `set_seed(1)` makes the interval reproducible.
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  library(EDI)
  set.seed(3); m <- rep(1:4, c(15, 22, 9, 30)); n <- length(m); X <- data.frame(x = rnorm(n)); w <- rbinom(n, 1, .4); y <- w + rnorm(n)
  mk <- function(seed) { d <- ObservationalDesignBlocks$new(response_type = "continuous", m = m, seed = seed)
    d$add_all_subjects_to_experiment(X); d$assign_w_to_all_subjects(w_precomputed = w); d$add_all_subject_responses(y); d }
  bci <- function(d) { i <- InferenceAllSimpleAverageDiff$new(d); i$num_cores <- 1L
    i$compute_bootstrap_confidence_interval(B = 199, type = "percentile", show_progress = FALSE) }
  rbind(bci(mk(1)), bci(mk(1)))                             # differ
  set.seed(9); a <- bci(mk(1)); set.seed(9); b <- bci(mk(2)); rbind(a, b)   # identical
  ```
- Workaround used, if any: Call `inf$set_seed()` on the inference object (as the article does) before each resampling call.

### F6: On `ObservationalDesignBlocks` with fewer than 5 blocks, the jackknife's NA warning tells the user to run a randomization test, which this design refuses
- Kind: false message
- Expected (and where the docs say so: help topic or vignette + section): Advice that works on the design at hand. `?ObservationalDesignBlocks` and `?ObservationalDesign` say randomization inference is unavailable without a randomization mechanism.
- Observed: `compute_jackknife_wald_confidence_interval(unit = "block")` with 4 blocks returns `c(NA, NA)` and warns: "... The jackknife has only 4 deletion units (unit = "block"); at least 5 are needed. ... Use a randomization test (compute_rand_two_sided_pval()) or the model-based standard error. ..." Following that literally, `compute_rand_two_sided_pval(r = 199)` errors: "Randomization inference is not available for this design (no randomization mechanism to draw a fresh assignment from). Use asymptotic inference, plain nonparametric/Bayesian bootstrap, or a concrete design subclass with a randomization mechanism." On this design the warning should instead point to `unit = "observation_within_block"` (the automatic unit, which works) or the bootstrap.
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  library(EDI)
  set.seed(3); m <- rep(1:4, c(15, 22, 9, 30)); n <- length(m); w <- rbinom(n, 1, .4); y <- w + rnorm(n)
  d <- ObservationalDesignBlocks$new(response_type = "continuous", m = m)
  d$add_all_subjects_to_experiment(data.frame(x = rnorm(n))); d$assign_w_to_all_subjects(w_precomputed = w); d$add_all_subject_responses(y)
  i <- InferenceAllSimpleAverageDiff$new(d); i$num_cores <- 1L
  i$compute_jackknife_wald_confidence_interval(unit = "block")   # NA + warning recommending a randomization test
  tryCatch(i$compute_rand_two_sided_pval(r = 199, show_progress = FALSE), error = function(e) conditionMessage(e))
  ```
- Workaround used, if any: Use the default `unit = "auto"` (observation within block, t on 72 df). Its interval matched `est ± qt(.975, 72) * se` exactly.

### F7: After `overwrite_all_subject_assignments()` on a design that already has an inference object, that object keeps returning results for the old `w`, with no warning, and the docs do not say this
- Kind: insufficient docs
- Expected (and where the docs say so: help topic or vignette + section): `?Design`, `overwrite_all_subject_assignments()`, is described only as "For analysis on already-completed experimental data". Correcting a miscoded treatment column after a first look is a normal step when analyzing someone else's data. Either the existing inference object picks up the new `w`, or it errors or warns that it is stale, or the help page says to build a new inference object. `?Inference` says only that the class "takes a completed Design object".
- Observed: The estimate is 1.16918 before the overwrite. `d$get_w()` then equals the new `w`. The same inference object still returns 1.16918 and the old CI [0.2865, 2.0519]. A freshly built inference object returns -1.16918. Nothing tells the user that the first object is out of date. The same happens on `ObservationalDesignMatching` (0.576 vs the correct -0.576).
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  library(EDI)
  set.seed(1); n <- 20; w1 <- rep(c(1, 0), n/2); w2 <- 1 - w1; y <- rnorm(n) + w1
  d <- ObservationalDesign$new(response_type = "continuous", n = n)
  d$add_all_subjects_to_experiment(data.frame(x = rnorm(n)))
  d$assign_w_to_all_subjects(w_precomputed = w1); d$add_all_subject_responses(y)
  i <- InferenceAllSimpleAverageDiff$new(d); i$num_cores <- 1L
  i$compute_estimate()                                   # 1.16918
  d$overwrite_all_subject_assignments(w2)                # correct a coding error in w
  all(d$get_w() == w2)                                   # TRUE: design updated
  i$compute_estimate()                                   # still 1.16918 (stale), no message
  i$compute_asymp_confidence_interval()                  # interval for the old w
  InferenceAllSimpleAverageDiff$new(d)$compute_estimate()  # -1.16918 with a fresh object
  ```
- Workaround used, if any: Build a new inference object after any change to the design.

