### F1: `Inference$cache_size()` returns three values (`entries`, `pool_objects`, `bytes`), but `?Inference` documents a two-element vector `entries`, `bytes`
- Kind: false docs
- Expected (and where the docs say so: help topic or vignette + section): `?Inference`, method `cache_size()`, "Returns: A named numeric vector: ‘entries’, ‘bytes’." So code that reads `cache_size()[2]` as the byte count should get bytes.
- Observed (exact output, including the exact message text): on a fresh object and on one restored with `readRDS()`:
  ```
       entries pool_objects        bytes
             3            0        57352
  ```
  `cache_size()[2]` is `pool_objects` (0), not bytes. Also, `compute_estimate()` on its own leaves `entries` at 0 (only bytes grow), even though the "Extending" section says the unified verbs, `compute_estimate()` included, "memoize each result".
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  library(EDI)
  set.seed(1)
  des = DesignFixedBernoulli$new(n = 20, response_type = "continuous")
  des$add_all_subjects_to_experiment(data.frame(x = rnorm(20)))
  des$assign_w_to_all_subjects()
  des$add_all_subject_responses(rnorm(20))
  inf = InferenceContinOLS$new(des)
  inf$compute_estimate(); print(inf$cache_size())   # entries 0
  inf$compute_ci();       print(inf$cache_size())   # entries 1
  f = tempfile(); saveRDS(inf, f); print(readRDS(f)$cache_size())
  length(inf$cache_size())   # 3, documented as 2
  ```
- Workaround used, if any: index the result by name (`cache_size()["bytes"]`).

### F2: On a sequential design with `n = NULL`, `get_y()` is only as long as the highest-indexed recorded response (length 0 before any response), not `get_t()`, so subjects at the end whose outcomes are still pending do not show up as `NA`
- Kind: inconsistency
- Expected (and where the docs say so: help topic or vignette + section): `?Design` `get_y()` "Returns: A numeric vector of subject responses", one per subject like `get_w()` (length `get_t()`). That is what happens with `n` set: pending outcomes are `NA`. The article "Running a Sequential Trial" has users record outcomes "whenever [they] arrive" over many saved sessions, so a user who reloads the trial file and wants the pending subjects naturally uses `which(is.na(des$get_y()))`.
- Observed (exact output, including the exact message text): 6 subjects enrolled, one response recorded for subject 4:
  ```
  n = NULL  no responses: length(get_y()) 0  get_t 6  length(get_w) 6
     after response for subject 4: get_y() = NA NA NA 1.5
     after restore: get_y() = NA NA NA 1.5  get_w() = 0 1 1 1 0 1
  n = 6  no responses: length(get_y()) 6  get_t 6  length(get_w) 6
     after response for subject 4: get_y() = NA NA NA 1.5 NA NA
  ```
  With `n = NULL`, `which(is.na(get_y()))` gives 1 2 3 and misses subjects 5 and 6. Nothing warns, and `get_y()` and `get_w()` cannot be put side by side (`cbind`, `data.frame(w, y)` errors or recycles). `check_experiment_completed()` correctly returns `FALSE`.
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  library(EDI)
  set.seed(1); X = data.frame(x = rnorm(6))
  for (nn in list(NULL, 6)) {
    des = DesignSeqOneByOneEfron$new(response_type = "continuous", n = nn, seed = 1)
    for (t in 1:6) des$add_one_subject_to_experiment_and_assign(X[t, , drop = FALSE])
    cat("n =", if (is.null(nn)) "NULL" else nn, " no responses: length(get_y())", length(des$get_y()),
        " get_t", des$get_t(), " length(get_w)", length(des$get_w()), "\n")
    des$add_one_subject_response(4, 1.5)
    cat("   after response for subject 4: get_y() =", des$get_y(), "\n")
    f = tempfile(); saveRDS(des, f); des = readRDS(f)
    cat("   after restore: get_y() =", des$get_y(), " get_w() =", des$get_w(), "\n")
  }
  ```
- Workaround used, if any: pad it yourself: `y = des$get_y(); length(y) = des$get_t(); which(is.na(y))`.
