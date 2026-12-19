# Findings: factorial (2 x 2 marketing test, binary purchase)

### F1: `?InferenceIncidRiskDiff` and `?InferenceIncidGCompRiskDiff` say the Wald interval uses the HC0 sandwich "by default", but the default (`procedure = "auto"`) is HC2 (plus a Bell-McCaffrey t reference for RiskDiff)
- Kind: false docs
- Expected (and where the docs say so): `?InferenceIncidRiskDiff`, Description: "standard errors and the Wald CI use the *Huber-White (HC0) sandwich* variance"; its "Wald standard errors" section, Robust-SE tier bullet: "Linear probability model; HC0 is hard-wired today." `?InferenceIncidGCompRiskDiff`, "Wald standard errors", tier bullet: "Delta method on the logistic working fit's HC0 covariance by default". From these, a user expects `compute_ci()` with no arguments to be the HC0 interval (as `sandwich::vcovHC(type = "HC0")` gives).
- Observed: the no-argument `compute_se()`/`compute_ci()`/`compute_pval()` use HC2. RiskDiff also uses a t(195) reference. HC0 is only what `se = "class_default"` gives. The `se = "auto"` bullet lower down on the same pages, and `?edi_wald`, do say HC2, so each page contradicts itself. "HC0 is hard-wired" is also false: HC1–HC3 and `classical` all give different values, and each matches `sandwich`. On the 2 x 2 data (n = 200) with the A main effect:
  ```
  RiskDiff  auto SE 0.064248 (= vcovHC HC2 0.064248), HC0 SE 0.063435
  procedure_used(compute_ci()): edi_wald(se = "HC2", df = "bell_mccaffrey", ...)  reference: t(195)
  compute_ci()                          [0.04325, 0.2967]   (= clubSandwich CR2/Satterthwaite with singleton clusters)
  compute_ci(edi_wald(se="class_default")) [0.04563, 0.2943] (= HC0, normal)
  GCompRiskDiff auto SE 0.0640241 = delta method on vcovHC(glm, "HC2"); HC0 would be 0.063196
  ```
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  library(EDI); library(sandwich)
  set.seed(1); n = 200
  X = data.frame(age = rnorm(n), B = factor(rep(0:1, each = 100)))
  d = DesignFixedBlocking$new(n = n, response_type = "incidence", strata_cols = "B")
  d$add_all_subjects_to_experiment(X); d$assign_w_to_all_subjects()
  w = d$get_w(); y = rbinom(n, 1, 0.3 + 0.15 * w)
  d$add_all_subject_responses(y)
  iR = InferenceIncidRiskDiff$new(d)
  f = lm(y ~ w + age + B, data.frame(y, w, X))
  c(auto = iR$compute_se(), HC0 = sqrt(vcovHC(f, "HC0")["w","w"]), HC2 = sqrt(vcovHC(f, "HC2")["w","w"]))
  print(procedure_used(iR$compute_ci()))
  iG = InferenceIncidGCompRiskDiff$new(d)
  c(auto = iG$compute_se(), HC0 = iG$compute_se(procedure = edi_wald(se = "HC0")),
    HC2 = iG$compute_se(procedure = edi_wald(se = "HC2")))
  ```
- Workaround used, if any: none needed. The numbers are right for HC2. Pass `edi_wald(se = "HC0")` or `"class_default"` to get the HC0 interval the descriptions promise.

### F2: With unequal blocks, `InferenceIncidCMH$new()` / `InferenceIncidExtendedRobins$new()` say "Set equal_block_sizes = FALSE to allow unequal blocks"; doing that only gives a second error saying the class needs equal block sizes
- Kind: false message
- Expected (and where the docs say so): `?DesignFixedBlocking`, argument `equal_block_sizes`, says CMH and ExtendedRobins "still require equal block sizes regardless". The first error message should say that, or at least not send the user to a setting that cannot help these classes. This case comes up in a 2 x 2 factorial whose second factor was randomized with `prob_T = 0.3`, so the main-effect design blocked on B has blocks of 140 and 60.
- Observed: with the default `equal_block_sizes = TRUE`:
  `This design requires equal block sizes but the strata produced unequal block sizes (60, 140) for n = 200 (2 blocks from strata_cols = B). Because strata_cols was named without B_target, all of it is used and the block sizes are determined by the data. Set equal_block_sizes = FALSE to allow unequal blocks, or adjust the strata_cols so that every block has the same size.`
  Following it (`equal_block_sizes = FALSE`): `InferenceIncidCMH requires equal block sizes for blocking designs.` / `InferenceIncidExtendedRobins requires a blocking design with equal block sizes.` On the same design, InferenceIncidRiskDiff's Wald analysis runs under either setting. Its randomization test and bootstrap give the first error under `TRUE` and run under `FALSE`.
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  library(EDI)
  set.seed(4); n = 200
  A = sample(rep(0:1, 100)); B = integer(n)
  for (a in 0:1) { idx = which(A == a); B[idx] = sample(rep(c(1, 0), c(30, 70))) }
  y = rbinom(n, 1, 0.2 + 0.15 * A + 0.10 * A * B)
  for (ebs in c(TRUE, FALSE)) {
    d = DesignFixedBlocking$new(n = n, response_type = "incidence", strata_cols = "B",
                                equal_block_sizes = ebs)
    d$add_all_subjects_to_experiment(data.frame(age = rnorm(n), B = factor(B)))
    d$assign_w_to_all_subjects(w_precomputed = A); d$add_all_subject_responses(y)
    print(tryCatch(InferenceIncidCMH$new(d), error = conditionMessage))
  }
  ```
- Workaround used, if any: used InferenceIncidRiskDiff / ExactFisher / SimpleAverageDiff (with `equal_block_sizes = FALSE` for the resampling procedures). CMH is not available for unequal B allocation.

### F3: About 50 class help pages call the score randomization statistic "Opt-in (the default statistic is unchanged)", but the default `edi_randomization()` uses `statistic = "score"`
- Kind: false docs
- Expected (and where the docs say so): `?InferenceIncidRiskDiff`, `?InferenceIncidLogRegr`, `?InferenceIncidGCompRiskDiff`, `?InferenceContinOLS` (and about 46 more pages), section "Score randomization test": "`compute_pval(procedure = edi_randomization(statistic = "score"))` ... Opt-in (the default statistic is unchanged)". A reader takes the default to be the refit `"estimate"` statistic. `?edi_wald`, argument `statistic`, says the opposite: "`"auto"` is the score statistic wherever the class offers it".
- Observed: on a blocked 2 x 2 main-effect design, `procedure_used()` of a default randomization p-value shows `statistic = "score"` for InferenceIncidRiskDiff, InferenceIncidLogRegr and InferenceContinOLS. `statistic = "estimate"` has to be requested explicitly. The choice matters. With the same 999 permutations supplied (`edi_randomization(permutations = D)`) on my 2 x 2 data, the A main effect gets p = 0.008 under the default/score statistic and p = 0.012 under `statistic = "estimate"`. Both match my hand computation (smaller tail doubled, (1+b)/(1+B)) for their own statistic. So a user who follows the class page and believes they get the refit statistic reports a different p-value.
  ```
  edi_randomization(r = 499, type = "standard", enumeration = "monte_carlo", ..., statistic = "score", ...)
  ```
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  library(EDI); set_num_cores(2)
  set.seed(1); n = 100
  X = data.frame(x = rnorm(n), B = factor(rep(0:1, 50)))
  d = DesignFixedBlocking$new(n = n, response_type = "incidence", strata_cols = "B")
  d$add_all_subjects_to_experiment(X); d$assign_w_to_all_subjects()
  d$add_all_subject_responses(rbinom(n, 1, plogis(-0.5 + 0.5 * d$get_w() + X$x)))
  i = InferenceIncidLogRegr$new(d); i$set_seed(1)
  print(procedure_used(i$compute_pval(procedure = edi_randomization(r = 499))))   # statistic = "score"
  ```
- Workaround used, if any: pass `statistic = "estimate"` explicitly when the refit statistic is wanted.

### F4: `InferenceIncidRiskDiff` (an OLS linear probability model) returns `NULL` from `get_coefficients()` and `get_vcov()`, and its `get_summary()` shows only the treatment row under a header that says "HC2 sandwich on every row"
- Kind: inconsistency
- Expected (and where the docs say so): `?Inference`, `get_coefficients()`: "The same vector for every class that shows a full table: a model-based class whose fit has named coefficients and whose treatment coefficient is identifiable by name"; `NULL` only for "model-free classes such as a log-rank class, and classes whose coefficient names do not identify the treatment". `get_summary()`: "model-based classes show the full coefficient table". InferenceIncidRiskDiff fits `y ~ w + x` by OLS (its Description), so its intercept and covariate rows (here the other factor B) should come back as they do for InferenceIncidLogRegr. In a factorial analysis these rows hold the other factor's adjusted effect, which a user wants to see.
- Observed: on the same blocked 2 x 2 data, InferenceIncidLogRegr gives `(Intercept) treatment age B1` and a 4-row summary, and so does InferenceContinOLS for a continuous response. InferenceIncidRiskDiff gives `get_coefficients()` = `NULL`, `get_vcov()` = `NULL`, and a 1-row table:
  ```
  Standard errors: HC2 sandwich on every row (the default edi_wald(); ...); reference distribution: t(93.48), df = "bell_mccaffrey".
             Estimate Std. Error  t value   Pr(>|t|)  95% lower 95% upper
  treatment 0.2233008 0.09751346 2.289948 0.02427366 0.02967152   0.41693
  ```
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  library(EDI)
  set.seed(1); n = 100
  X = data.frame(age = rnorm(n), B = factor(rep(0:1, 50)))
  d = DesignFixedBlocking$new(n = n, response_type = "incidence", strata_cols = "B")
  d$add_all_subjects_to_experiment(X); d$assign_w_to_all_subjects()
  d$add_all_subject_responses(rbinom(n, 1, 0.3 + 0.2 * d$get_w()))
  iR = InferenceIncidRiskDiff$new(d); iR$compute_estimate()
  print(iR$get_coefficients()); print(is.null(iR$get_vcov())); iR$get_summary()
  iL = InferenceIncidLogRegr$new(d); print(iL$get_coefficients())
  ```
- Workaround used, if any: `lm(y ~ A + B + covariates)` with `sandwich::vcovHC(type = "HC2")` for the other rows. Its treatment row matches EDI to 6 digits.

### F5: `DesignFixedFactorial` rejects a level count that is 2 up to floating-point error with "must be a whole number of levels >= 2 (got 2)"
- Kind: useless message
- Expected (and where the docs say so): `?DesignFixedFactorial`, argument `factors`: "be a whole number of levels >= 2". Refusing `2 + 4e-16` (e.g. `sqrt(2)^2`, or a level count computed as `length(x) / k`) is defensible. But the message should show the offending value at full precision, or say it is not an exact integer, so the user can see what went wrong.
- Observed: `factors$subject must be a whole number of levels >= 2 (got 2).` The message says the value 2 is not a whole number >= 2. The same happens for `list(a = 2 + 1e-12)`.
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  library(EDI)
  tryCatch(DesignFixedFactorial$new(factors = list(subject = sqrt(2)^2), n = 10,
                                    response_type = "incidence"),
           error = conditionMessage)
  ```
- Workaround used, if any: `round()` the level count, or pass an integer (`2L` is accepted).

### F6: `?Inference`, `get_summary()` (a page changed since the last run): a sentence is cut off mid-way ("at the 95 With any of the unified arguments"), probably an unescaped `%` in the Rd
- Kind: false docs
- Expected (and where the docs say so): `?Inference`, method `get_summary()`, Description: a complete sentence about which interval level the two Wald CI columns use and how `alpha` affects them.
- Observed: the rendered help reads: "The table carries two Wald confidence-interval columns at the 95 With any of the unified arguments given, it instead prints a data frame ...". Whatever followed "95" (presumably "% level ...") is missing. So the page never says whether the no-argument table's CI columns follow `alpha` or are fixed at 95%.
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  txt = capture.output(tools::Rd2txt(tools::Rd_db("EDI")[["Inference.Rd"]],
                                     options = list(underline_titles = FALSE)))
  i = grep("confidence-interval columns at the", txt); cat(txt[i + 0:1], sep = "\n")
  ```
- Workaround used, if any: none; I read the column headers ("95% lower/upper") off printed output instead.
