# Findings: fixed-designs (run 2027-01-02)

### F1: `DesignFixedOptimalBlocks(method = "K-way")` is documented as equal-size clustering that "reproduces anticlust::balanced_clustering exactly", but when B does not divide n it returns blocks whose sizes differ by 2 (where anticlust refuses), while `"greedy"` keeps sizes within 1
- Kind: false docs
- Expected (and where the docs say so: help topic or vignette + section): ?DesignFixedOptimalBlocks, `new()` argument `method`: `"K-way"` is "Balanced (equal-size) k-means-style clustering ... It reproduces the centroid algorithm of `anticlust::balanced_clustering` ... exactly". The Description says blocks are "approximately equal-sized", and the constructor checks that B "admits a feasible block-size partition of n". So with n = 40, B = 7 I expected sizes 6/5 (as close to equal as possible), or an error like anticlust gives.
- Observed (exact output, including the exact message text):
  ```
  K-way block sizes: 7 5 5 6 5 7 5
  greedy block sizes: 6 6 5 6 6 6 5
  [1] "The selected method can only be used for equal-sized groups"
  ```
  (The last line is anticlust's answer for the same input.) The page does not say what K-way does when B does not divide n. An earlier run noted this under "Confusing docs". It was never reported as a finding, and the reworded page (changed since the last run) still says "equal-size" and "exactly".
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  suppressMessages(library(EDI))
  set.seed(2027); n <- 40
  X <- data.frame(weight = round(rnorm(n, 25, 3), 1), age = round(rnorm(n, 10, 2)))
  for (m in c("K-way", "greedy")) {
    d <- DesignFixedOptimalBlocks$new(response_type = "continuous", B = 7, method = m, n = n, seed = 3)
    d$add_all_subjects_to_experiment(X); d$assign_w_to_all_subjects()
    cat(m, "block sizes:", table(d$get_block_ids()), "\n")
  }
  print(tryCatch(anticlust::balanced_clustering(as.matrix(X), K = 7), error = function(e) conditionMessage(e)))
  ```
- Workaround used, if any: choose B dividing n (B = 5, 20) or use `method = "greedy"`.

### F2: The `set_m()` error after block ids have been stored names an internal field and reads backwards: "set_m() can only be called when the strata have not yet been set (private$m is not NULL)."
- Kind: useless message
- Expected (and where the docs say so: help topic or vignette + section): ?DesignFixedBlockedCluster, `set_m()`: "It can be called only while no block ids are stored yet: the first `$get_block_ids()` call stores the covariate-derived ids, and `set_m()` errors after that." The message should say that in user terms, e.g. "block ids were already stored by get_block_ids(); set_m() must come before it". The other `set_m()` errors on this class are clear.
- Observed (exact output, including the exact message text):
  ```
  Error in d$set_m(as.integer(X$blk)) :
    set_m() can only be called when the strata have not yet been set (private$m is not NULL).
  ```
  The user cannot see `private$m`. The user also never "set the strata": a getter stored them. `DesignFixedBlocking` gives the same message.
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  suppressMessages(library(EDI))
  set.seed(7)
  X <- data.frame(x = rnorm(40), blk = factor(rep(1:5, each = 8)), cl = factor(rep(1:10, each = 4)))
  d <- DesignFixedBlockedCluster$new(response_type = "continuous", strata_cols = "blk", cluster_col = "cl", n = 40, seed = 3)
  d$add_all_subjects_to_experiment(X)
  invisible(d$get_block_ids())
  d$set_m(as.integer(X$blk))   # same ids as the strata; still errors, with the message above
  ```
- Workaround used, if any: call `set_m()` before any `get_block_ids()` (or not at all).

### F3: ?DesignFixedCluster (and ?edi_wald) say that only OLS and Lin get a cluster-robust SE on a cluster design and that other regression classes treat subjects as independent and warn, but `InferenceContinRobustRegr` and `InferenceContinQuantileRegr` silently use CR1 with cluster df, and `InferenceAllSimpleAverageDiff` uses CR2b
- Kind: false docs
- Expected (and where the docs say so: help topic or vignette + section): ?DesignFixedCluster, "Cluster-aware asymptotic inference": "`InferenceContinOLS` and `InferenceContinLin` use a CR2 (Bell-McCaffrey) cluster-robust standard error ... Other regression-based inference classes still treat subjects as independent in their Wald/score/LR standard errors". "Interim warning": "such a class emits one warning per inference object and procedure family ... OLS and Lin are silent for Wald inference (CR2)". ?edi_wald, `se = "auto"`: "Every other class resolves to its own SE (`"class_default"`) until a robust type for it ships". RobustRegr and QuantileRegr are not in its list of classes that resolve to a CR type.
- Observed (exact output, including the exact message text):
  ```
  InferenceContinRobustRegr : edi_wald(se = "CR1", df = "clusters", information = "not_applicable") | warnings: none
  InferenceAllSimpleAverageDiff : edi_wald(se = "CR2b", df = "bell_mccaffrey", information = "not_applicable") | warnings: none
  InferenceContinQuantileRegr : edi_wald(se = "CR1", df = "clusters", information = "not_applicable") | warnings: none
  ```
  The behaviour looks right, and ?InferenceContinRobustRegr documents CR1 with `df = "clusters"` on cluster designs. But a user who reads the design page expects a naive SE plus a warning, and cannot tell from the design page which classes are already cluster-robust. (?edi_wald does list AverageDiff → CR2b, so only the RobustRegr/QuantileRegr part contradicts ?edi_wald.) For AverageDiff I cross-checked the default CR2b CI on a BlockedCluster design against `clubSandwich::conf_int(lm(y ~ w), vcov = "CR2")`: it matches exactly ([-0.132, 2.75], df 10).
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  suppressMessages(library(EDI))
  set.seed(31)
  sizes <- c(3,4,5,4,2,5,4,3,5,5); cage <- rep(seq_along(sizes), sizes); n <- length(cage)
  X <- data.frame(weight = round(rnorm(n, 25, 3), 1), cage = factor(cage))
  y0 <- 2 + 0.5 * X$weight + rnorm(10, 0, .8)[cage] + rnorm(n)
  d <- DesignFixedCluster$new(response_type = "continuous", cluster_col = "cage", n = n, seed = 8)
  d$add_all_subjects_to_experiment(X); d$assign_w_to_all_subjects()
  d$add_all_subject_responses(y0 + 1.5 * d$get_w())
  for (cls in c("InferenceContinRobustRegr", "InferenceAllSimpleAverageDiff", "InferenceContinQuantileRegr")) {
    inf <- get(cls)$new(d)
    ws <- character()
    ci <- withCallingHandlers(inf$compute_ci(), warning = function(w) { ws <<- c(ws, class(w)[1]); invokeRestart("muffleWarning") })
    cat(cls, ":", format(procedure_used(ci)), "| warnings:", if (length(ws)) ws else "none", "\n")
  }
  ```
- Workaround used, if any: read `procedure_used()` on each result to see which SE was used.

### F4: The leave-one-cluster-out jackknife Wald CI uses a t(G - B) reference on `DesignFixedBlockedCluster` but a normal reference on `DesignFixedCluster`, so with 12 clusters the unblocked design's jackknife CI is too narrow
- Kind: inconsistency
- Expected (and where the docs say so: help topic or vignette + section): ?DesignFixedBlockedCluster, "Jackknife": "the Wald reference is t with (number of clusters - number of blocks) degrees of freedom". An unblocked cluster design is the one-block case, so I expected t(G - 1) = t(11). ?DesignFixedCluster recommends `edi_wald(se = edi_jackknife(unit = "cluster"))` as a cluster-aware route but does not mention a normal reference. ?edi_wald says the jackknife df is `"class_default"`, and asking for `df = "clusters"` is refused.
- Observed (exact output, including the exact message text):
  ```
  95% CI for the treatment effect: [0.2501, 2.435]
  procedure: edi_wald(se = edi_jackknife(unit = "cluster"), df = "class_default", information = "adaptive"), estimate: raw, estimand: conditional, reference: normal
  95% CI for the treatment effect: [-0.09694, 2.381]
  procedure: edi_wald(se = edi_jackknife(unit = "cluster"), df = "class_default", information = "adaptive"), estimate: raw, estimand: conditional, reference: t(10)
  ```
  (The first line is DesignFixedCluster, 12 cages. The second is DesignFixedBlockedCluster, 12 cages in 2 sex blocks.) `df = "clusters"` is refused with: `se = "jackknife" is the class's own SE: df must be "class_default" (its own reference distribution; or "auto"), "normal" or a positive number`. On BlockedCluster, `unit = "block"` also uses a normal reference with 5 blocks.
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  suppressMessages(library(EDI))
  set.seed(31)
  cage <- rep(1:12, each = 4); n <- 48
  X <- data.frame(weight = round(rnorm(n, 25, 3), 1), sex = factor(rep(0:1, each = 24)), cage = factor(cage))
  y0 <- 2 + 0.5 * X$weight + rnorm(12, 0, .8)[cage] + rnorm(n)
  jk <- function(d) {
    d$add_all_subjects_to_experiment(X); d$assign_w_to_all_subjects()
    d$add_all_subject_responses(y0 + 1.5 * d$get_w())
    print(InferenceContinOLS$new(d)$compute_ci(procedure = edi_wald(se = edi_jackknife(unit = "cluster"))))
  }
  jk(DesignFixedCluster$new(response_type = "continuous", cluster_col = "cage", n = n, seed = 8))
  jk(DesignFixedBlockedCluster$new(response_type = "continuous", strata_cols = "sex", cluster_col = "cage", n = n, seed = 8))
  ```
- Workaround used, if any: pass a numeric df (`edi_wald(se = edi_jackknife(unit = "cluster"), df = 11)`; the refusal message says a positive number is accepted), or use the CR2 default / randomization CI.
