### F1: A sequential design silently accepts an arrival whose covariate columns differ by name from the earlier subjects' (renamed, extra or missing column): it adds a new covariate that is NA for every earlier subject, which changes later assignments and the final estimate, with no warning
- Kind: accepted bad input
- Expected (and where the docs say so: help topic or vignette + section): article "Running a Sequential Trial", section "Before the first subject: create the design and save it", bullet **Fix the covariate list**: "Every arrival must be a one-row data frame with the same columns, of the same types, measured before assignment." A wrong *type* is now refused with a clear error that names the column ("covariate 'k' of subject 11 is numeric (2.5) but was entered as integer for the earlier subjects, and it cannot be converted. Enter it as integer."). I expected a column whose *name* does not match (a typo such as `Age` for `age` on the second machine, an extra column, or a dropped column) to be refused the same way, leaving the design unchanged.
- Observed (exact output, including the exact message text): no error, warning or message. With the column renamed `age` -> `Age` at subject 11 after the restore, `get_X_raw()` gains a new column `Age` (NA for subjects 1-10 and 12-20), and subject 11's `age` becomes NA:
  ```
          age      bmi      Age
  10 67.76863 31.96072       NA
  11       NA 27.61386 55.66604
  [1] "age"            "bmi"            "Age"            "age_is_missing"
  ```
  Continued to n = 20 with the correct layout, this changed 5 of the 20 assignments compared with the same trial where subject 11 had correct column names. The `InferenceContinOLS` estimate also changed, from 0.2317 (equal to `lm(y ~ w + age + bmi)`) to 0.3854, because the model now includes the spurious `Age` column and `age_is_missing`. An extra column (`extra = 1`) behaves the same way: it is added as a covariate that is NA for every other subject, `extra_is_missing` enters the model, and 3 later assignments change. A dropped column (`bmi` left out) is silently treated as a missing value, `bmi_is_missing` is added, and 3 later assignments change. The trial log gives no sign that anything happened.
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  suppressMessages(library(EDI))
  set.seed(4); n = 20
  X = data.frame(age = rnorm(n, 50, 10), bmi = rnorm(n, 27, 4))
  d = DesignSeqOneByOneAtkinson$new(response_type = "continuous", n = n, seed = 9)
  for (i in 1:10) d$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
  f = tempfile(fileext = ".rds"); saveRDS(d, f, version = 2)
  d = readRDS(f)                                   # "another machine"
  x11 = X[11, ]; names(x11)[1] = "Age"             # same data, column name typed differently
  d$add_one_subject_to_experiment_and_assign(x11)  # no error, no warning
  print(as.data.frame(d$get_X_raw())[10:11, ])     # new column Age; age NA for subject 11
  colnames(d$get_X())                              # "age" "bmi" "Age" "age_is_missing"
  ```
  (The save/restore is not needed to trigger it. It also happens in one session, but the multi-machine setting is where a renamed column is most likely to appear.)
- Workaround used, if any: before each enrollment, check `identical(names(x_new), names(des$get_X_raw()))` (after the first subject) and stop if it fails.

### F2: `?Inference` and `vignette("reproducibility")` document a `seed` argument on the inference constructor, but no applicable concrete inference class accepts it ("unused argument (seed = 2)")
- Kind: false docs
- Expected (and where the docs say so: help topic or vignette + section): `?Inference`, method `Inference$new()`, Usage lists `seed = NULL` and Arguments says "`seed`: Integer seed for reproducibility." `vignette("reproducibility")`, section "Randomization inference reuses the design's own draw mechanism": "the inference object's `set_seed()` (or constructor `seed`) if set". Section "An inference object's own seed": "`set_seed()` on an inference object (or its constructor's `seed`) governs that object's resampling". I expected `InferenceContinOLS$new(des, seed = 2L)` to work the same as `inf$set_seed(2L)`. (`?Inference` is listed as changed since the last run.)
- Observed (exact output, including the exact message text): `Error in initialize(...) : unused argument (seed = 2)`. Every class in `d$applicable_inference_class_names()` for a continuous `DesignSeqOneByOneBernoulli` design gives the same error (7 of 7: InferenceAllSimpleAverageDiff, InferenceAllSimpleMeanDiffPooledVar, InferenceAllSimpleWilcox, InferenceContinLin, InferenceContinOLS, InferenceContinQuantileRegr, InferenceContinRobustRegr). The concrete pages (e.g. `?InferenceContinOLS`) do not list `seed` in `$new()`, so the abstract page and the vignette contradict them. `set_seed()` works as documented.
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  suppressMessages(library(EDI))
  set.seed(1); n = 20; x = data.frame(x1 = rnorm(n))
  d = DesignSeqOneByOneBernoulli$new(response_type = "continuous", n = n, seed = 1)
  for (i in 1:n) d$add_one_subject_to_experiment_and_assign(x[i, , drop = FALSE])
  d$add_all_subject_responses(rnorm(n))
  for (cl in d$applicable_inference_class_names())
    cat(cl, ":", tryCatch({ get(cl)$new(d, verbose = FALSE, seed = 2L); "accepted" },
                          error = function(e) conditionMessage(e)), "\n")
  ```
- Workaround used, if any: construct without `seed`, then call `inf$set_seed(2L)`.

### F3: A seeded sequential design resumed in a session whose `RNGkind()` is not the default (e.g. `"L'Ecuyer-CMRG"`) silently continues with different assignments than an uninterrupted run, although the docs say a reload continues exactly "with no user code"
- Kind: false docs
- Expected (and where the docs say so: help topic or vignette + section): `?Design`, "Saving and loading", *Save and reload*: "A seeded sequential design saved with `saveRDS()` keeps its seed, so after `readRDS()` the next assignments are exactly those of an uninterrupted run, with no user code." `vignette("reproducibility")`, "What a design's `seed` guarantees": "The seed is stored in the design, so a design saved with `saveRDS()` and reloaded with `readRDS()` continues exactly as an uninterrupted run would, with no extra code." Article "Running a Sequential Trial", **Set `seed`**: "the seed fixes the whole allocation ... whatever else the R session does in between". None of these says that the generator kind must be the same. The default `RNGkind()` appears only under "Reproducing a documented example", which is about reproducing the package's own examples. Because the design stores the seed and seeds each subject itself, I expected it either to use a fixed generator kind or to record the kind and warn when it differs.
- Observed (exact output, including the exact message text): no warning or message. A design saved at t = 20 and resumed under `RNGkind("L'Ecuyer-CMRG")` gives different assignments for subjects 21-40: 9 of 20 differ for `DesignSeqOneByOneBernoulli`, 8 for Efron, 14 for PocockSimon and 6 for KK14. With the default generator in the resuming session, 0 differ. `sample.kind = "Rounding"` and `normal.kind = "Box-Muller"` did not change the allocation; only the uniform generator kind did. `"L'Ecuyer-CMRG"` is common on machines that run parallel simulations (`parallel::mclapply` workflows, `.Rprofile` settings), which is exactly the "different machines" setting the article describes.
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  suppressMessages(library(EDI))
  set.seed(12); n = 40; X = data.frame(x1 = rnorm(n))
  u = DesignSeqOneByOneBernoulli$new(response_type = "continuous", n = n, seed = 5L)
  for (i in 1:n) u$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])   # uninterrupted
  a = DesignSeqOneByOneBernoulli$new(response_type = "continuous", n = n, seed = 5L)
  for (i in 1:20) a$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
  f = tempfile(fileext = ".rds"); saveRDS(a, f, version = 2)
  # second machine: its .Rprofile / a parallel workflow uses RNGkind("L'Ecuyer-CMRG")
  RNGkind("L'Ecuyer-CMRG")
  b = readRDS(f)
  for (i in 21:n) b$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])     # no warning
  sum(b$get_w() != u$get_w())   # 9 of the 20 resumed assignments differ
  RNGkind("default"); b2 = readRDS(f)
  for (i in 21:n) b2$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
  sum(b2$get_w() != u$get_w())  # 0 under the default generator
  ```
- Workaround used, if any: save `RNGkind()` in the trial file next to the design, and call `RNGkind("default", "default", "default")` (or the saved kinds) before each enrollment.

### F4: A `DesignFixedOptimal(objective = "custom")` built from a C++ *source string* does not recompile after `readRDS()` in a new session, contrary to `?Design`; both custom forms fail with the bare message "external pointer is not valid" instead of the promised clear error
- Kind: documented option fails
- Expected (and where the docs say so: help topic or vignette + section): `?Design`, "Saving and loading", *Known non-serializable case*: a design built from a raw `cppXPtr()` "cannot be safely reloaded ... This is detected on first use after reload and raises a clear error rather than failing silently; supply `custom_objective` as a C++ source string instead of a pre-built `cppXPtr()` object if you need this design to survive a save/reload cycle - that form recompiles itself automatically the first time it is used post-reload." `?DesignFixedOptimal`, argument `custom_objective`: "A source string is compiled through the same `cppXPtr` mechanism and retained so parallel workers can recompile locally."
- Observed (exact output, including the exact message text): with the documented source-string form, saved after `assign_w_to_all_subjects()` and reloaded in a fresh `Rscript`, both `d$draw_ws_according_to_design(1)` and `d$assign_w_to_all_subjects()` stop with `external pointer is not valid`, on the first call and on every later call. Attaching `Rcpp`, `RcppXPtrUtils` and `RcppEigen` first does not help. With the `cppXPtr()` form the error is the same bare `external pointer is not valid`. That is an error, not a silent failure, but it does not name the design, the `custom_objective`, or the source-string remedy that `?Design` describes. The realized `w` survives the reload, and `InferenceContinOLS` on the reloaded design works (estimate 0.0403, CI [-1.871, 1.951]). Compilation itself works: in the saving session, both forms assign without error.
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  suppressMessages(library(EDI))
  src = "double f(const Eigen::MatrixXd& X, const Eigen::VectorXd& w) {
    Eigen::VectorXd s = 2.0 * w - Eigen::VectorXd::Ones(X.rows());
    return (X.transpose() * s).squaredNorm();
  }"
  set.seed(3); n = 14; X = data.frame(x1 = rnorm(n), x2 = rnorm(n))
  f = tempfile(fileext = ".rds")
  d = DesignFixedOptimal$new(n = n, response_type = "continuous", objective = "custom",
                             custom_objective = src, seed = 9L)   # C++ *source string* form
  d$add_all_subjects_to_experiment(X); d$assign_w_to_all_subjects()
  saveRDS(d, f, version = 2)
  # reload in a genuinely fresh R session
  res = system2(file.path(R.home("bin"), "Rscript"), c("-e", shQuote(paste0(
    '.libPaths(c("/home/runner/work/_temp/lib", .libPaths())); suppressMessages(library(EDI)); ',
    'd = readRDS("', f, '"); tryCatch(d$draw_ws_according_to_design(1), ',
    'error = function(e) cat("ERROR:", conditionMessage(e), "\\n"))'))), stdout = TRUE, stderr = TRUE)
  cat(grep("ERROR", res, value = TRUE), sep = "\n")   # ERROR: external pointer is not valid
  ```
- Workaround used, if any: none that keeps the design object usable for redraws. Rebuild the design from the saved covariates and `custom_objective` source in the new session, and keep the reloaded object only for `get_w()` and asymptotic inference.
