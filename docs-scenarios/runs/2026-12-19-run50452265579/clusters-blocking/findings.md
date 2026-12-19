# Findings

### F1: On `DesignFixedBlockedCluster`, the jackknife-Wald test with `unit = "observation_within_block"` ignores the clusters (null p = 0.006) but raises no `edi_cluster_independence_warning` or any other warning
- Kind: inconsistency
- Expected (and where the docs say so): the cluster article ("Which inference respects the clustering") says "A Wald, score, likelihood-ratio or parametric-bootstrap result that treats subjects as independent says so with a warning of class `edi_cluster_independence_warning`". `?DesignFixedBlockedCluster` (*Jackknife*) itself says `unit = "observation_within_block"` "deletes single subjects, ignoring the clusters, so it is not a cluster-robust variance here". `?edi_wald` (`unit`) lists it as a legal unit on every blocking design, and `get_supported_values("jackknife", "unit")` offers it on this design. So I expected either a refusal or the cluster-independence warning that the class-default Wald SE gets on the same design.
- Observed: with a true effect of 0, 24 schools in 6 districts, ICC about 0.2: CR2 SE 2.487; `edi_jackknife(unit = "observation_within_block")` SE 1.158 (less than half); the jackknife-Wald p-value is 0.005935 on t(882) df. No warning of any class. `InferenceAllSimpleAverageDiff` with `se = "class_default"` on the same design does warn (`edi_cluster_independence_warning`). The other units on this design (`"auto"`, `"cluster"`, `"observation"`) return NA with an `edi_procedure_na_warning`. Only this one returns a number that ignores the clusters, and it does so silently.
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  library(EDI)
  set.seed(1)
  counts = c(3, 3, 4, 4, 5, 5); G = sum(counts)
  size = sample(12:60, G, replace = TRUE)
  school = factor(rep(sprintf("S%02d", 1:G), times = size))
  district = factor(rep(rep(paste0("D", 1:6), times = counts), times = size))
  X = data.frame(school, district, pretest = rnorm(length(school), 50, 10))
  des = DesignFixedBlockedCluster$new(response_type = "continuous", strata_cols = "district",
                                      cluster_col = "school", seed = 1)
  des$add_all_subjects_to_experiment(X)
  des$assign_w_to_all_subjects()
  w = des$get_w()
  y = 200 + 0 * w + rnorm(G, sd = 8)[as.integer(school)] + rnorm(length(school), sd = 15)  # null effect
  des$add_all_subject_responses(y)
  inf = InferenceContinOLS$new(des)
  withCallingHandlers({
    print(inf$compute_se())                                                        # CR2: 2.487
    print(inf$compute_se(procedure = edi_jackknife(unit = "observation_within_block")))   # 1.158
    print(inf$compute_pval(procedure = edi_wald(se = edi_jackknife(unit = "observation_within_block"))))  # 0.0059
  }, warning = function(w) cat("WARNING:", class(w)[1], conditionMessage(w), "\n"))   # nothing printed
  inf2 = InferenceAllSimpleAverageDiff$new(des)   # for contrast: this one warns
  withCallingHandlers(print(inf2$compute_pval(procedure = edi_wald(se = "class_default", df = "class_default"))),
    warning = function(w) cat("WARNING:", class(w)[1], "\n"))
  ```
- Workaround used, if any: use `unit = "block"` (leave-one-district-out; it matches a hand-coded leave-one-district-out SE, 2.321818 vs 2.322), CR2, randomization or the cluster bootstrap.

### F2: `compute_ci(procedure = edi_randomization())` on `InferenceAllSimpleAverageDiff` raises `edi_cluster_independence_warning` on cluster designs, and the warning names that same randomization interval as the cluster-aware alternative
- Kind: false message
- Expected (and where the docs say so): `?DesignFixedCluster` (*Interim warning*): "Randomization, bootstrap and jackknife routes do not warn." The cluster article ("Running the analysis") says of this class: "Its randomization test is still cluster-aware and gives no warning." The warning's own text lists `compute_ci(procedure = edi_randomization())` as a cluster-aware alternative.
- Observed: `compute_pval(procedure = edi_randomization(r = 500))` gives no warning (p = 0.7385), but `compute_ci(procedure = edi_randomization(r = 500))` on the same object returns `[-8.109, 10.79]` together with: `InferenceAllSimpleAverageDiff on a cluster design: the Wald standard error, p-value and confidence interval treat subjects as independent, ignoring within-cluster correlation, so they may be too narrow (p-values too small). Cluster-aware alternatives: compute_pval(procedure = edi_randomization()) / compute_ci(procedure = edi_randomization()), ...`. Following that advice reproduces the warning. The randomization CI's procedure stays `edi_randomization(...)`, so this is not a fallback to Wald. Presumably the search's starting bracket comes from the class-default (independence) Wald interval. The same happens on `DesignFixedBlockedCluster` (4 districts x 4 schools), with exact enumeration on `DesignFixedCluster`, and on a fresh object. `InferenceContinOLS` does not warn for the same randomization CI.
- Repro:
  ```r
.libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
library(EDI)
set.seed(3)
G = 12; size = sample(12:60, G, replace = TRUE)
school = factor(rep(sprintf("S%02d", 1:G), times = size))
X = data.frame(school, pretest = rnorm(length(school), 50, 10))
des = DesignFixedCluster$new(response_type = "continuous", cluster_col = "school", seed = 11)
des$add_all_subjects_to_experiment(X)
des$assign_w_to_all_subjects()
w = des$get_w()
des$add_all_subject_responses(200 + 5 * w + rnorm(G, sd = 8)[as.integer(school)] + rnorm(length(school), sd = 15))
inf = InferenceAllSimpleAverageDiff$new(des); inf$set_seed(5)
h = function(expr) withCallingHandlers(print(expr), warning = function(w) cat(">> WARNING", class(w)[1], ":", conditionMessage(w), "\n\n"))
h(inf$compute_pval(procedure = edi_randomization(r = 500)))   # no warning (as documented)
h(inf$compute_ci(procedure = edi_randomization(r = 500)))     # edi_cluster_independence_warning
  ```
- Workaround used, if any: `suppressWarnings(..., classes = "edi_cluster_independence_warning")` around the randomization CI, or use `InferenceContinOLS`.

### F3: `edi_randomization(enumeration = "exact")` is refused on `DesignFixedBlockedCluster` even when every block treats a fixed number of clusters and N_W is small (1296)
- Kind: documented option fails
- Expected (and where the docs say so): `?edi_wald`, argument `enumeration`: exact enumeration is used for designs whose "assignments are equally likely and can be listed (complete randomization, a fair Bernoulli design, blocks or clusters with a fixed number treated, matched pairs ...)". With 4 districts of 4 schools each and `prob_T = 0.5`, every district treats exactly 2 schools (checked over 5000 `draw_ws_according_to_design()` redraws). All assignments are equally likely and N_W = 6^4 = 1296. The same request works on `DesignFixedBlocking` (4 blocks of 4, N_W = 1296) and on `DesignFixedCluster` (12 schools, N_W = 924; there it matches my hand enumeration over `combn(12, 6)`: 0.4913 vs 0.491342).
- Observed: `InferenceContinOLS does not support an exact randomization test: edi_randomization(enumeration = "exact") needs a design whose assignments are equally likely and can be listed (complete randomization, a fair Bernoulli design, blocks or clusters with a fixed number treated, matched pairs) with at most N_W = 100,000 assignments; DesignFixedBlockedCluster is not one. (unsupported procedure, reason "randomization_enumeration_not_available")`. The message's own list ("blocks or clusters with a fixed number treated") describes this design. `enumeration = "auto"` silently falls back to Monte Carlo. No help page says that blocked-cluster designs are excluded. (With odd school counts per district the rounding is random and the assignments are not equally likely. That refusal is reasonable, but it is not what happens here.)
- Repro:
  ```r
.libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
library(EDI)
set.seed(1)
# 4 districts x 4 schools: 2 of 4 schools treated per district, N_W = choose(4,2)^4 = 1296
G = 16; size = sample(12:60, G, replace = TRUE)
school = factor(rep(sprintf("S%02d", 1:G), times = size))
district = factor(rep(rep(paste0("D", 1:4), each = 4), times = size))
X = data.frame(school, district, pretest = rnorm(length(school), 50, 10))
des = DesignFixedBlockedCluster$new(response_type = "continuous", strata_cols = "district",
                                    cluster_col = "school", seed = 1)
des$add_all_subjects_to_experiment(X); des$assign_w_to_all_subjects()
des$add_all_subject_responses(200 + rnorm(G, sd = 8)[as.integer(school)] + rnorm(length(school), sd = 15))
inf = InferenceContinOLS$new(des); inf$set_seed(1)
tryCatch(inf$compute_pval(procedure = edi_randomization(enumeration = "exact")), error = function(e) conditionMessage(e))
# the same check passes on DesignFixedBlocking (4 blocks of 4) and on DesignFixedCluster (12 clusters):
Xb = data.frame(x = rnorm(16), b = factor(rep(1:4, each = 4)))
db = DesignFixedBlocking$new(response_type = "continuous", strata_cols = "b", seed = 1)
db$add_all_subjects_to_experiment(Xb); db$assign_w_to_all_subjects(); db$add_all_subject_responses(rnorm(16))
InferenceAllSimpleAverageDiff$new(db)$compute_pval(procedure = edi_randomization(enumeration = "exact"))
  ```
- Workaround used, if any: Monte Carlo randomization (`r = 1999`). An exact test could be hand-coded by enumerating the assignments within each district.

### F4: On a cluster design, `InferenceContinOLS` with `edi_wald(se = "class_default")` returns the CR2 SE, but the article and `?edi_wald` say it is the model-based SE that treats pupils as independent
- Kind: false docs
- Expected (and where the docs say so): cluster article ("Which inference respects the clustering"): "`InferenceContinOLS`, `InferenceContinLin` and `InferenceAllSimpleAverageDiff` switch to a CR2 ... standard error ... Their own non-robust standard error, `edi_wald(se = "class_default")`, still treats subjects as independent." `?edi_wald` (`se`): "`"class_default"`: the class's own SE ... the model-based SE (`InferenceContinOLS`)". `?InferenceContinOLS` (*Wald standard errors*): "The class's own SE (`se = "class_default"`): the model-based SE (inverse information, or the homoskedastic least-squares SE)". The same section also says "Reports the homoskedastic sigma^2 (X'X)^-1 SE today (CR2 only on cluster designs)", so the page contradicts itself.
- Observed: `compute_se(edi_wald(se = "class_default"))` = 3.18, which is clubSandwich's CR2 (3.180176). `lm()`'s classical SE is 1.206169, and EDI's `se = "classical"` gives 1.206. `compute_pval(edi_wald(se = "class_default", df = "class_default"))` uses t(18.35), the Bell-McCaffrey df. No warning. For `InferenceAllSimpleAverageDiff` on the same design, `class_default` really is the independence SE (1.201) and warns, so "class_default" means different things in the two classes the article groups together. A user who follows the article to get the naive SE for a "what if we ignored clustering" comparison gets the CR2 SE instead.
- Repro:
  ```r
.libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
library(EDI)
suppressPackageStartupMessages(library(clubSandwich))
set.seed(2)
G = 24; size = sample(12:60, G, replace = TRUE)
school = factor(rep(sprintf("S%02d", 1:G), times = size))
X = data.frame(school, pretest = rnorm(length(school), 50, 10))
des = DesignFixedCluster$new(response_type = "continuous", cluster_col = "school", seed = 1)
des$add_all_subjects_to_experiment(X); des$assign_w_to_all_subjects(); w = des$get_w()
y = 200 + 0 * w + 0.8 * (X$pretest - 50) + rnorm(G, sd = 8)[as.integer(school)] + rnorm(length(school), sd = 15)
des$add_all_subject_responses(y)
fit = lm(y ~ w + pretest, data = X)
cat("lm classical SE:", sqrt(vcov(fit)["w", "w"]), "  clubSandwich CR2 SE:", sqrt(vcovCR(fit, school, "CR2")["w", "w"]), "\n")
inf = InferenceContinOLS$new(des)
withCallingHandlers({
  print(inf$compute_se(procedure = edi_wald(se = "class_default")))   # documented: model-based SE; observed: CR2
  print(inf$compute_se(procedure = edi_wald(se = "classical")))
  print(inf$compute_pval(procedure = edi_wald(se = "class_default", df = "class_default")))
}, warning = function(w) cat("WARNING:", class(w)[1], "\n"))
  ```
- Workaround used, if any: use `se = "classical"` for the model-based SE.

### F5: On a cluster design, OLS Wald inference with `se = "HC0"`–`"HC3"` or `"classical"` ignores the clusters without any warning, and `InferenceAllSimpleAverageDiff$compute_se(se = "class_default")` does not warn while its `compute_ci()` does
- Kind: inconsistency
- Expected (and where the docs say so): cluster article: "A Wald, score, likelihood-ratio or parametric-bootstrap result that treats subjects as independent says so with a warning of class `edi_cluster_independence_warning`". `?DesignFixedCluster` (*Interim warning*): the warning covers "SEs, p-values and CIs". `?edi_wald` refuses HC4/HC4m/HC5 on cluster designs, which shows the package does check what a cluster design needs, but HC0–HC3 and classical are accepted silently.
- Observed (no effect, 24 schools, ICC about 0.22): CR2 p = 0.6439 on t(18.35). `se = "HC2"` gives p = 0.2149 on t(792.4) (BM df computed as if pupils were independent). `se = "classical"` gives p = 0.2156 on t(814). `se = "HC1"` gives CI `[-3.858, 0.8692]`. None of these warns. On another data set (true effect 6, 6 districts, DesignFixedCluster, OLS on treatment + district + pretest) the gap was p = 0.167 (CR2) vs 6.0e-05 (classical) vs 1.0e-04 (HC2), again silent. `?DesignFixedCluster` says "OLS and Lin are silent for Wald inference (CR2)", which reads as covering the CR2 default only. Separately, `InferenceAllSimpleAverageDiff$compute_se(procedure = edi_wald(se = "class_default"))` returns the independence SE 1.201 with no warning. The warning appears only on the next `compute_ci()`.
- Repro:
  ```r
.libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
library(EDI)
set.seed(2)
G = 24; size = sample(12:60, G, replace = TRUE)
school = factor(rep(sprintf("S%02d", 1:G), times = size))
X = data.frame(school, pretest = rnorm(length(school), 50, 10))
des = DesignFixedCluster$new(response_type = "continuous", cluster_col = "school", seed = 1)
des$add_all_subjects_to_experiment(X); des$assign_w_to_all_subjects(); w = des$get_w()
y = 200 + 0 * w + rnorm(G, sd = 8)[as.integer(school)] + rnorm(length(school), sd = 15)   # no effect, ICC ~ 0.22
des$add_all_subject_responses(y)
inf = InferenceContinOLS$new(des)
h = function(expr) withCallingHandlers(print(expr), warning = function(w) cat(">> WARNING:", class(w)[1], "\n"))
h(inf$compute_pval())                                        # CR2
h(inf$compute_pval(procedure = edi_wald(se = "HC2")))        # ignores clusters, no warning
h(inf$compute_pval(procedure = edi_wald(se = "classical")))  # ignores clusters, no warning
h(inf$compute_ci(procedure = edi_wald(se = "HC1")))          # no warning
h(tryCatch(inf$compute_se(procedure = edi_wald(se = "HC4")), error = function(e) conditionMessage(e)))  # HC4 is refused on cluster designs
# InferenceAllSimpleAverageDiff: compute_se with its independence SE does not warn; compute_ci does
s = InferenceAllSimpleAverageDiff$new(des)
h(s$compute_se(procedure = edi_wald(se = "class_default")))
h(s$compute_ci(procedure = edi_wald(se = "class_default", df = "class_default")))
  ```
- Workaround used, if any: on cluster designs use only the default (CR2) or an explicit CR type.

### F6: `DesignFixedBlockedCluster$assign_w_to_all_subjects()` fails with the internal R error "missing value where TRUE/FALSE needed" when a cluster ID is NA, and a missing strata value is reported as "a cluster spans more than one block" without naming the cluster or the NA
- Kind: useless message
- Expected (and where the docs say so): the cluster article checklist: "Make it a factor or character column with no missing values". `DesignFixedCluster` enforces this with a clear message ("Cluster IDs cannot be missing."), and `?DesignFixedCluster` says it errors "if any are missing". The blocked variant should give the same kind of message. A missing value in `strata_cols` should be reported as such, or at least the error should name the offending cluster.
- Observed: blocked-cluster design with one NA in `school`: `missing value where TRUE/FALSE needed` (base-R internals). The unblocked `DesignFixedCluster` on the same `X`: `Cluster IDs cannot be missing.` With one NA in `district` (school known): `Clusters must be nested within blocks (a cluster spans more than one block).` That is technically true after the NA becomes its own block, but it names no cluster or row and does not mention the missing district, so in a 900-pupil file the user cannot locate the problem.
- Repro:
  ```r
.libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
library(EDI)
set.seed(1)
G = 12; size = sample(10:30, G, replace = TRUE)
school = factor(rep(sprintf("S%02d", 1:G), times = size))
district = factor(rep(rep(c("D1", "D2", "D3"), each = 4), times = size))
X = data.frame(school, district, pretest = rnorm(length(school), 50, 10))
X$school[5] = NA                     # one pupil with a missing school ID
des = DesignFixedBlockedCluster$new(response_type = "continuous", strata_cols = "district", cluster_col = "school")
des$add_all_subjects_to_experiment(X)
tryCatch(des$assign_w_to_all_subjects(), error = function(e) print(conditionMessage(e)))
# the unblocked design gives a clear message for the same input:
des2 = DesignFixedCluster$new(response_type = "continuous", cluster_col = "school")
des2$add_all_subjects_to_experiment(X)
tryCatch(des2$assign_w_to_all_subjects(), error = function(e) print(conditionMessage(e)))
# one pupil with a missing district (school known): the error blames cluster nesting, names no cluster and does not mention the NA
X2 = data.frame(school, district, pretest = rnorm(length(school), 50, 10)); X2$district[7] = NA
des3 = DesignFixedBlockedCluster$new(response_type = "continuous", strata_cols = "district", cluster_col = "school")
des3$add_all_subjects_to_experiment(X2)
tryCatch(des3$assign_w_to_all_subjects(), error = function(e) print(conditionMessage(e)))
  ```
- Workaround used, if any: check `anyNA()` on the cluster and strata columns before building the design.

### F7: `?DesignFixedCluster`, `?edi_wald` and the cluster article say only OLS, Lin and the simple mean difference get a cluster-robust default Wald SE, but `InferenceContinRobustRegr` and `InferenceContinQuantileRegr` also default to CR1 with t(G - 1) on cluster designs
- Kind: false docs
- Expected (and where the docs say so): `?DesignFixedCluster` (*Cluster-aware asymptotic inference*): "Other regression-based inference classes still treat subjects as independent in their Wald/score/LR standard errors". `?edi_wald` (`se = "auto"`): after listing the least-squares and GLM classes, "Every other class resolves to its own SE (`"class_default"`) until a robust type for it ships (planned for EDI v1.1.0)". Cluster article checklist: "For a Wald interval, use `InferenceContinOLS` or `InferenceContinLin`, which are cluster-robust on these designs."
- Observed: on `DesignFixedCluster` (and on `DesignFixedBlockedCluster`), `compute_ci()` with the default procedure on both classes reports `edi_wald(se = "CR1", df = "clusters", ...)`, reference t(23), with no warning. The class pages (`?InferenceContinRobustRegr`, *Wald standard errors*) do say CR1 with `df = "clusters"` is the default on cluster designs, so the class pages and the cross-cutting pages disagree. The numbers are right: EDI's M-estimator estimate (6.42297) matches `MASS::rlm(method = "M")` (6.422917), and its CR0a SE 2.232317 matches a hand-coded Huber cluster sandwich (2.232298). Only the overview docs are wrong. A reader who trusts them would wrongly avoid these classes, or would expect a warning that never comes.
- Repro:
  ```r
.libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
library(EDI)
set.seed(2)
G = 24; size = sample(12:60, G, replace = TRUE)
school = factor(rep(sprintf("S%02d", 1:G), times = size))
X = data.frame(school, pretest = rnorm(length(school), 50, 10))
des = DesignFixedCluster$new(response_type = "continuous", cluster_col = "school", seed = 1)
des$add_all_subjects_to_experiment(X); des$assign_w_to_all_subjects(); w = des$get_w()
des$add_all_subject_responses(200 + 5 * w + rnorm(G, sd = 8)[as.integer(school)] + rnorm(length(school), sd = 15))
for (cl in c("InferenceContinRobustRegr", "InferenceContinQuantileRegr")) {
  inf = get(cl)$new(des)
  withCallingHandlers(print(inf$compute_ci()), warning = function(w) cat("WARNING:", class(w)[1], "\n"))
}
# both print procedure edi_wald(se = "CR1", df = "clusters"), reference t(23), and give no warning
  ```
- Workaround used, if any: none needed; read the class page's "Wald standard errors" section rather than the design page.

### F8: On `DesignFixedBlockedCluster`, the leave-one-block-out jackknife-Wald test that EDI's warning points users to uses a normal reference with only 5 degrees of freedom, and rejects a true null 10–12.5% of the time at nominal 5%
- Kind: inconsistency
- Expected (and where the docs say so): the `edi_procedure_na_warning` for `unit = "auto"`/`"cluster"` on this design says "use unit = "block" (leave-one-block-out)". `?DesignFixedBlockedCluster` (*Jackknife*) says `"block"` "is computed only with at least 5 blocks". `?InferenceJackknife` (*Formulas*) says the jackknife-Wald is `NA` below 4 degrees of freedom, and that the stratified units switched to a t reference in 1.0.6 because the normal reference under-covered with about 31 df (0.930). The unstratified `"block"` unit keeps the normal reference even at 5 df (6 blocks), where the gap is far larger. A test that EDI computes and recommends should hold its size roughly, or use t(G - 1) as the stratified units do (and as `df = "clusters"` does for CR types).
- Observed: null-effect simulation, 24 schools of 12–60 pupils in 6 districts (3, 3, 4, 4, 5, 5 schools), ICC about 0.2. The block jackknife-Wald p < 0.05 in 0.100 of 1000 replicates (MC SE 0.0095), against 0.045 for the default CR2. The 95% jackknife interval covered 0.900. Passing `df = 5` (t(G - 1)) brings the rejection rate to 0.064. The standalone repro below (400 replicates, about 2 minutes) gives jk_normal 0.1250, jk_t5 0.0575, CR2 0.0525. No warning about few deletion units is raised.
- Repro:
  ```r
.libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
library(EDI)
set_num_cores(2)
one = function(rep) {
  set.seed(5000 + rep)
  counts = c(3, 3, 4, 4, 5, 5); G = sum(counts)            # 24 schools in 6 districts
  size = sample(12:60, G, replace = TRUE)
  school = factor(rep(sprintf("S%02d", 1:G), times = size))
  district = factor(rep(rep(paste0("D", 1:6), times = counts), times = size))
  X = data.frame(school, district, pretest = round(rnorm(length(school), 50, 10)))
  u = rnorm(G, sd = 8)
  des = DesignFixedBlockedCluster$new(response_type = "continuous", strata_cols = "district",
                                      cluster_col = "school", seed = rep)
  des$add_all_subjects_to_experiment(X); des$assign_w_to_all_subjects()
  y = 200 + 0 * des$get_w() + 0.8 * (X$pretest - 50) + u[as.integer(school)] + rnorm(length(school), sd = 15)  # null
  des$add_all_subject_responses(y)
  inf = InferenceContinOLS$new(des)
  c(jk_normal = unclass(inf$compute_pval(procedure = edi_wald(se = edi_jackknife(unit = "block"))))[1],
    jk_t5     = unclass(inf$compute_pval(procedure = edi_wald(se = edi_jackknife(unit = "block"), df = 5)))[1],
    cr2       = unclass(inf$compute_pval())[1])
}
R = t(sapply(1:400, one))
colMeans(R < 0.05)    # nominal 0.05; Monte Carlo SE about 0.011
  ```
- Workaround used, if any: report CR2 (default) or randomization. If a block jackknife is wanted, pass `edi_wald(se = edi_jackknife(unit = "block"), df = <number of blocks - 1>)`.

### F9: In `InferenceSuite`, a jackknife-Wald request on a class without a jackknife reports that class's CR1 Wald SE as the request's SE, with status "ok"
- Kind: silent change of your input
- Expected (and where the docs say so): `?InferenceSuite`, `run_all_inference(procedures = )`: "Every class gets the calls of every request; one a class does not offer on this design is recorded as `status = "refused"` with the reason." `InferenceContinQuantileRegr$compute_se(procedure = edi_wald(se = edi_jackknife()))` called directly is refused ("does not support the jackknife ... reason "jackknife_not_supported""), and `get_supported_values("wald", "se")` has no `"jackknife"`.
- Observed: request `jkw = edi_wald(se = edi_jackknife())` on `DesignFixedCluster`. For `InferenceContinOLS` the `se` row is the cluster jackknife (3.283903, procedure `edi_wald(se = edi_jackknife(unit = "cluster"))`). For `InferenceContinQuantileRegr` the `pval` and `ci` rows are `refused` ("this class does not offer jackknife"), but the `se` row is `3.7521344` with status `ok` and no reason. Its `result` is `edi_wald(se = "CR1", ...)`, the class's default CR1 SE, not a jackknife. In `get_results(wide = TRUE)` the row shows `se = 3.752134` next to `pval_status = refused`, `ci_status = refused` and overall `status = ok`. A reader comparing jackknife SEs across classes gets a CR1 SE without any sign.
- Repro:
  ```r
.libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
library(EDI)
set.seed(2)
G = 24; size = sample(12:60, G, replace = TRUE)
school = factor(rep(sprintf("S%02d", 1:G), times = size))
X = data.frame(school, pretest = rnorm(length(school), 50, 10))
des = DesignFixedCluster$new(response_type = "continuous", cluster_col = "school", seed = 1)
des$add_all_subjects_to_experiment(X); des$assign_w_to_all_subjects(); w = des$get_w()
des$add_all_subject_responses(200 + 5 * w + rnorm(G, sd = 8)[as.integer(school)] + rnorm(length(school), sd = 15))
print(InferenceContinQuantileRegr$new(des)$get_supported_values("wald", "se"))   # no "jackknife"
suite = InferenceSuite$new(des)
invisible(capture.output(suite$run_all_inference(classes = c("InferenceContinQuantileRegr", "InferenceContinOLS"),
  procedures = list(jkw = edi_wald(se = edi_jackknife())), plots = FALSE, screen = TRUE, output_dir = tempdir())))
long = suite$get_results()
print(long[, c("inference_class", "quantity", "value", "lower", "upper", "status", "reason", "message")])
wide = suite$get_results(wide = TRUE)
print(wide[, c("inference_class", "estimate", "se", "pval", "pval_status", "ci_lower", "ci_upper", "ci_status", "status", "message")])
  ```
- Workaround used, if any: check `procedure_used(long$result[[i]])` for every row of the long table rather than trusting `request` and `status`.

### F10: `compute_pval()`/`compute_ci()` with `procedure = edi_jackknife()` says the jackknife "is not offered ... on this object" and points to the bootstrap, although the jackknife p-value and CI are offered through `edi_wald(se = edi_jackknife())`
- Kind: useless message
- Expected (and where the docs say so): the cluster article: "Jackknife (`compute_se(procedure = edi_jackknife())`, and the jackknife-Wald interval and p-value with `procedure = edi_wald(se = edi_jackknife())`)". The error for the shorthand should point to that spelling. The cluster-independence warning also tells users to call "compute_pval() / compute_ci() with procedure = edi_wald(se = edi_jackknife(unit = "cluster"))", so a user who shortens it to `edi_jackknife()` hits this message.
- Observed: `InferenceContinOLS does not support this jackknife procedure: edi_jackknife() is not offered for compute_pval() on this object. Use the nonparametric bootstrap (compute_ci(procedure = edi_bootstrap())) or asymptotic inference instead. (unsupported procedure, reason "jackknife_not_for_compute_pval")`. The same wording appears for `compute_ci()`. `compute_pval(procedure = edi_wald(se = edi_jackknife(unit = "cluster")))` on the same object returns a p-value. `InferenceSuite` records the same message for every class when the jackknife is requested this way.
- Repro:
  ```r
.libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
library(EDI)
set.seed(2)
G = 24; size = sample(12:60, G, replace = TRUE)
school = factor(rep(sprintf("S%02d", 1:G), times = size))
X = data.frame(school, pretest = rnorm(length(school), 50, 10))
des = DesignFixedCluster$new(response_type = "continuous", cluster_col = "school", seed = 1)
des$add_all_subjects_to_experiment(X); des$assign_w_to_all_subjects(); w = des$get_w()
des$add_all_subject_responses(200 + 5 * w + rnorm(G, sd = 8)[as.integer(school)] + rnorm(length(school), sd = 15))
inf = InferenceContinOLS$new(des)
tryCatch(inf$compute_pval(procedure = edi_jackknife(unit = "cluster")), error = function(e) conditionMessage(e))
# ...but the jackknife p-value IS offered on this object, through edi_wald():
inf$compute_pval(procedure = edi_wald(se = edi_jackknife(unit = "cluster")))
  ```
- Workaround used, if any: `edi_wald(se = edi_jackknife(unit = ...))`.

### F11: `edi_randomization(permutations = )` on a cluster design accepts assignment columns that vary within schools (and ignore the districts), and runs the test against them without any warning
- Kind: accepted bad input
- Expected (and where the docs say so): the cluster article says the randomization test is cluster-aware because "the reference distribution is built from `draw_ws_according_to_design()`, so it re-randomizes whole schools, exactly as the trial did". `?edi_wald` describes `permutations` only as "Optional pre-drawn assignment matrix". The same kind of input passed through `assign_w_to_all_subjects(w_precomputed = )` is refused on this design ("w_precomputed must give every subject in a cluster the same assignment; it varies within 24 cluster(s) ..."). So I expected the supplied matrix to be checked against the cluster (and block) structure, or at least a warning.
- Observed: 500 pupil-level reshuffles of `w`, none of them constant within schools ("0 of 500"), are accepted silently. On null data the p-value is 0.3512974, against 0.762475 from 500 genuine design draws passed the same way. The resulting test is no longer the cluster randomization test the docs promise, and nothing says so. Also, `print()` of either result writes the entire 933 x 500 matrix into the `procedure:` line (about 541,000 characters; a 1296-column matrix filled a 3.5 MB console log here).
- Repro:
  ```r
.libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
library(EDI)
set.seed(1)
G = 16; size = sample(12:60, G, replace = TRUE)
school = factor(rep(sprintf("S%02d", 1:G), times = size))
district = factor(rep(rep(paste0("D", 1:4), each = 4), times = size))
X = data.frame(school, district, pretest = rnorm(length(school), 50, 10))
des = DesignFixedBlockedCluster$new(response_type = "continuous", strata_cols = "district",
                                    cluster_col = "school", seed = 1)
des$add_all_subjects_to_experiment(X); des$assign_w_to_all_subjects(); w = des$get_w()
des$add_all_subject_responses(200 + 0 * w + rnorm(G, sd = 8)[as.integer(school)] + rnorm(length(school), sd = 15))
inf = InferenceContinOLS$new(des)
# pupil-level reshuffles of w: they break the schools and the districts, so no such assignment can come from this design
set.seed(3); W_bad = replicate(500, sample(w))
cat("columns constant within every school:", sum(apply(W_bad, 2, function(v) all(tapply(v, school, function(s) length(unique(s))) == 1))), "of 500\n")
withCallingHandlers({
  p_bad  = inf$compute_pval(procedure = edi_randomization(permutations = W_bad, r = 500))
  p_good = inf$compute_pval(procedure = edi_randomization(permutations = des$draw_ws_according_to_design(500), r = 500))
}, warning = function(w) cat("WARNING:", conditionMessage(w), "\n"))
cat("p with cluster-breaking permutations:", unclass(p_bad), "   p with design draws:", unclass(p_good), "\n")
# a further oddity: printing either result dumps the whole n x r permutation matrix into the "procedure:" line
nchar(paste(capture.output(print(p_bad)), collapse = "\n"))
  ```
- Workaround used, if any: build `permutations` only from `des$draw_ws_according_to_design()` or a hand enumeration within districts, and check `tapply(v, school, ...)` yourself. Note for checking: the two-sided randomization p is "the smaller tail doubled" (`?InferenceRand`). With that convention, a full hand enumeration of the 1296 blocked assignments passed as `permutations` reproduces EDI's p exactly (0.7370856).

