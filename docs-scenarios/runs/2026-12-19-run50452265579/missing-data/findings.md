### F1: When `missingness_method = "drop_column"` removes every covariate, `InferenceContinOLS` and `InferenceContinLin` quietly become the unadjusted difference in means, with no warning or message.
- Kind: silent change of your input
- Expected (and where the docs say so: help topic or vignette + section): `?Design` `missingness_method` `"drop_column"` says "the remaining complete columns are used as-is". It says nothing about the case where no column is left. Since known finding `ds-missing-data-44358267779-f5` was fixed, covariate-using *designs* warn in this case ("Missingness method "drop_column" removed all covariates used for assignment: ... Consider setting missingness_method = "impute"."). I expected the covariate-adjusted *inference* classes to warn the same way, because a user who asked for an adjusted estimate gets an unadjusted one.
- Observed: `des$get_X()` is 40 x 0. `InferenceContinOLS$new(des)` and `InferenceContinLin$new(des)` construct with no warning and no message. Both estimates are 0.438829, which is exactly `mean(y[w==1]) - mean(y[w==0])`. The CI printout (`edi_wald(se = "HC2", df = "bell_mccaffrey", ...)`, `t(38)`) is the only hint that there are no covariates. On the farm data (3 covariates, each with some NA, n = 58), OLS and Lin both gave 3.238617 [1.302651, 5.174583], the plain difference in means.
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  suppressMessages(library(EDI))
  set.seed(1); n = 40
  X = data.frame(x1 = rnorm(n), x2 = rnorm(n))
  w = rep(0:1, n / 2); y = 1 + w + 2 * X$x1 + rnorm(n)
  X$x1[3] = NA; X$x2[7] = NA            # every covariate has one NA
  des = DesignFixediBCRD$new(n = n, response_type = "continuous", missingness_method = "drop_column")
  des$add_all_subjects_to_experiment(X)
  des$assign_w_to_all_subjects(w_precomputed = w)
  des$add_all_subject_responses(y)
  dim(des$get_X())                      # 40 x 0: no covariates left
  inf = InferenceContinOLS$new(des)     # no warning, no message
  inf$compute_estimate(); inf$compute_ci()
  inf_lin = InferenceContinLin$new(des) # no warning, no message
  inf_lin$compute_estimate()
  mean(y[w == 1]) - mean(y[w == 0])     # identical: the "adjusted" fit is the unadjusted difference
  ```
- Workaround used, if any: check `ncol(des$get_X()) > 0` yourself before reading an "adjusted" result, or use `"impute"`.

### F2: The missing-covariates article says `missingness_method = "error"` stops when the inference class is constructed, but the error now comes earlier, from `add_all_subjects_to_experiment()`, even for a design that never uses the covariates.
- Kind: false docs
- Expected (and where the docs say so: help topic or vignette + section): article "Missing Covariate Values and Imputation", section "The three options". The table says `"error"`: "Inference stops with an error naming the incomplete columns". The text says "with `"error"`, constructing an inference class stops", and the example wraps `InferenceContinOLS$new(make_design("error"))` in `tryCatch`. That example still prints an error only because `make_design()` already fails inside the `tryCatch`.
- Observed: on the article's own data, `DesignFixediBCRD$new(..., missingness_method = "error")$add_all_subjects_to_experiment(X)` fails with: `Missing values detected in covariates for subject 3 (bmi); subject 8 (bmi); subject 15 (bmi); subject 22 (bmi); subject 30 (bmi); and 1 more subjects. Set missingness_method = "impute" or "drop_column" to handle missing data automatically.` After that, `get_t()` is 0. So no subject is enrolled. Even an unadjusted analysis (`InferenceAllSimpleAverageDiff`) of a covariate-free iBCRD design is impossible, although that analysis never reads the covariates. (`?Design` "as soon as any missing value is detected" does match this behaviour. The article does not.)
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  suppressMessages(library(EDI))
  set.seed(1); n = 40
  X = data.frame(age = round(rnorm(n, 50, 10)), bmi = round(rnorm(n, 28, 4), 1))
  w = sample(rep(0:1, each = n / 2)); y = 10 + 2 * w + 0.1 * X$age + 0.5 * X$bmi + rnorm(n)
  X$bmi[c(3, 8, 15, 22, 30, 37)] = NA
  des = DesignFixediBCRD$new(n = n, response_type = "continuous", missingness_method = "error", verbose = FALSE)
  r = tryCatch(des$add_all_subjects_to_experiment(X), error = function(e) conditionMessage(e))
  r            # refused here, at enrollment, not at Inference$new()
  des$get_t()  # 0
  ```
- Workaround used, if any: none needed. I read the refusal as "fix the data before enrollment".

### F3: After an `"error"` refusal at enrollment, or whenever responses are entered before any subject is added, `add_all_subject_responses()` fails with the internal assertion "Assertion on 'ys' failed: Must have length 0, but has length 10." instead of saying that no subjects have been added.
- Kind: useless message
- Expected (and where the docs say so: help topic or vignette + section): `?DesignFixedRerandomization` / `?DesignFixediBCRD` `n`: "Assigning before the subjects are added needs `n` (a covariate-free design such as iBCRD or Bernoulli can then assign without `X`)". So a design can have assignments and 0 subjects, which is exactly the state an `"error"` refusal leaves behind. A response vector of length n should then be refused with a message such as "no subjects have been added yet; call add_all_subjects_to_experiment() first", the way inference says "This experiment is incomplete as all n subjects haven't arrived yet."
- Observed: `Error in des$add_all_subject_responses(y) : Assertion on 'ys' failed: Must have length 0, but has length 10.` "Must have length 0" reads as if responses must be empty. It does not name the actual cause (no subjects enrolled because of the NA covariate).
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  suppressMessages(library(EDI))
  set.seed(3); n = 10
  X = data.frame(x1 = rnorm(n)); X$x1[2] = NA; y = rnorm(n)
  des = DesignFixediBCRD$new(n = n, response_type = "continuous", missingness_method = "error")
  try(des$add_all_subjects_to_experiment(X))   # refused (documented)
  des$assign_w_to_all_subjects()               # allowed without subjects (documented for iBCRD)
  des$get_t()                                  # 0 subjects
  try(des$add_all_subject_responses(y))
  # Error: Assertion on 'ys' failed: Must have length 0, but has length 10.
  ```
- Workaround used, if any: add subjects first (a complete `X`). Then the same responses are accepted.

### F4: In `DesignFixedBlockedCluster`, a single `NA` in a `strata_cols` column makes assignment fail with "Clusters must be nested within blocks (a cluster spans more than one block)", which blames the clustering instead of the missing stratum value.
- Kind: useless message
- Expected (and where the docs say so: help topic or vignette + section): `?DesignFixedBlockedCluster` says nothing about an `NA` in `strata_cols`. Its `missingness_method` (default `"impute"`) is described only as "How to handle missing values in covariates". Under `"error"`, the same data give a clear message: `Missing values detected in covariates for subject 2 (zone). ...`. Under `"impute"` and `"drop_column"`, I expected either the stratum to be imputed or dropped, or an error naming the subject and stratum column with the `NA`.
- Observed: under `"impute"` and under `"drop_column"`, `assign_w_to_all_subjects()` fails with `Error in private$draw_ws_raw(1) : Clusters must be nested within blocks (a cluster spans more than one block).` Every village in the data lies within one zone. The only "spanning" is that the farm with `zone = NA` is put in a separate NA block. Neither the column nor the subject is named, and the user is pointed at a cluster/block nesting problem they do not have. (If a whole village has `zone = NA`, the design runs and makes the NA a block of its own, which is the same treatment of `NA` as `DesignFixedBlocking` had in known finding `ds-missing-data-46127655814-f1`.)
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  suppressMessages(library(EDI))
  set.seed(1); n = 60
  X = data.frame(x1 = rnorm(n), village = factor(rep(1:12, each = 5)),
                 zone = factor(rep(c("A", "B", "C"), each = 20)))   # villages nested in zones
  X$zone[2] = NA                                                     # one farm's zone not recorded
  des = DesignFixedBlockedCluster$new(n = n, response_type = "continuous", cluster_col = "village",
                                      strata_cols = "zone", missingness_method = "impute", seed = 2)
  des$add_all_subjects_to_experiment(X)
  try(des$assign_w_to_all_subjects())
  # Error : Clusters must be nested within blocks (a cluster spans more than one block).
  table(X$village, X$zone, useNA = "ifany")[1:4, ]   # village 1 is entirely in zone A apart from the NA
  ```
- Workaround used, if any: fill the stratum from the cluster's other members before passing the data (a farm's zone is fixed by its village), or use `missingness_method = "error"` to get a message that names the subject.

### F5: `assign_w_to_all_subjects(w_precomputed = )` takes an allocation whose treated count differs from the design's `round(n * prob_T)` without a word, and randomization inference then draws its reference from a law that cannot produce the realized allocation (the usual state after dropping subjects with missing outcomes).
- Kind: accepted bad input
- Expected (and where the docs say so: help topic or vignette + section): `?DesignFixediBCRD` description: the number of treated subjects "is fixed at exactly n_T = round(n · prob_T)". `?DesignFixedRerandomization` `prob_T`: "Every draw has exactly `round(n * prob_T)` treated subjects". The missing-covariates article ("What EDI does not handle: missing outcomes") tells the user to "declare the design that matches them (for example, `DesignFixediBCRD` with the observed number treated)". A `w_precomputed` with a different treated count is not an allocation the declared design can make. I expected an error or at least a warning, as other invalid `w_precomputed` values get one (`NA` gives "w_precomputed must not contain NA.").
- Observed: no error, warning or message. With 54 complete cases (30 treated, 24 control) and the default `prob_T = 0.5`, the design records 30 treated, while its randomization draws have 27 treated. The randomization p-value of the same difference in means is 0.407 under `prob_T = 0.5` and 0.384 under `prob_T = 30/54` (r = 1999, same seed). The estimates are identical, so the user has no sign that the reference distribution is wrong. (`DesignFixedRerandomization` similarly accepts a `w_precomputed` whose M(w) = 2.77 is far above `obj_val_cutoff = 0.01`. The docs present `w_precomputed` as a way to skip a costly search, so that case may be intended, but it is not documented that no check is made.)
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  suppressMessages(library(EDI))
  set.seed(5); n = 60
  x = rnorm(n); w = sample(rep(0:1, each = 30)); y = 1 + 0.5 * w + x + rnorm(n)
  y[which(w == 0)[1:6]] = NA                 # six control outcomes never reported
  cc = which(!is.na(y)); table(w[cc])        # 24 control, 30 treated
  fit = function(p) {
    des = DesignFixediBCRD$new(n = length(cc), response_type = "continuous", prob_T = p)
    des$add_all_subjects_to_experiment(data.frame(x = x[cc]))
    des$assign_w_to_all_subjects(w_precomputed = w[cc])   # no warning that 30 != round(54 * p)
    des$add_all_subject_responses(y[cc])
    inf = InferenceAllSimpleAverageDiff$new(des)
    c(prob_T = p, nT_law = round(length(cc) * p), nT_realized = sum(des$get_w()),
      est = inf$compute_estimate(),
      rand_p = inf$compute_pval(procedure = edi_randomization(r = 1999, seed = 1)))
  }
  rbind(fit(0.5), fit(30 / 54))
  #      prob_T nT_law nT_realized       est rand_p
  # [1,] 0.5000     27          30 0.3660826  0.407
  # [2,] 0.5556     30          30 0.3660826  0.384
  ```
- Workaround used, if any: set `prob_T = mean(w[cc])` yourself, as the article advises.
