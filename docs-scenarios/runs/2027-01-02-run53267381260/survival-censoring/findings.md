### F1: `InferenceAllSimpleAverageDiff` is listed as applicable to a right-censored survival design and silently analyzes censoring times as if they were event times
- Kind: accepted bad input
- Expected (and where the docs say so: help topic or vignette + section): `?InferenceAllSimpleAverageDiff` (Description) describes the class as "the unadjusted difference in sample means ... for a continuous response" and never mentions survival or censoring. The "Censored Survival Outcomes" article ("What censoring assumes") says survival methods must handle censoring as noninformative and warns against inventing exact times because "that biases the analysis". A class that ignores the censoring indicator should either refuse a censored survival response or at least warn that every `y_L` of a right-censored subject is being used as an event time. Instead `Design$applicable_inference_class_names()` lists it for a right-censored design, and its refusal message on interval-censored data ("This class only accepts exact and right-censored (y_R = Inf) responses") makes right-censored data sound properly supported.
- Observed (exact output, including the exact message text): with 28 of 60 subjects right-censored at month 8, `"InferenceAllSimpleAverageDiff" %in% des$applicable_inference_class_names()` is `TRUE`. Construction and all verbs run with no warning and return the naive Welch t-test on `ifelse(obs, t_event, cens)`: estimate `1.773667`, CI `0.4176 3.1297`, p `0.01136`. These are exactly `t.test()` on the censoring-times-as-events vector (`1.773667 0.417622 3.129711`). This is a biased mean difference of follow-up times, not a survival estimand, and nothing tells the user.
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  library(EDI)
  set.seed(1)
  n = 60
  des = DesignFixediBCRD$new(n = n, response_type = "survival", verbose = FALSE)
  des$add_all_subjects_to_experiment(data.frame(x = rnorm(n)))
  des$assign_w_to_all_subjects()
  w = des$get_w()
  t_event = round(rexp(n, rate = exp(-2 - 0.7 * w)), 2) + 0.01
  cens = 8                                   # administrative censoring at month 8
  obs = t_event <= cens
  des$add_all_subject_responses(ys = ifelse(obs, t_event, NA),
                                y_Ls = ifelse(obs, NA, cens), y_Rs = ifelse(obs, NA, Inf))
  table(obs)
  "InferenceAllSimpleAverageDiff" %in% des$applicable_inference_class_names()   # TRUE
  inf = InferenceAllSimpleAverageDiff$new(des)           # no warning, no error
  c(inf$compute_estimate(), inf$compute_ci(), p = inf$compute_pval())
  y_naive = ifelse(obs, t_event, cens)                   # censoring times used as event times
  c(mean(y_naive[w == 1]) - mean(y_naive[w == 0]), t.test(y_naive[w == 1], y_naive[w == 0])$conf.int)
  ```
- Workaround used, if any: none needed. Use `InferenceSurvivalRestrictedMeanDiff` for a time-scale mean difference that respects censoring.

### F2: `InferenceSurvivalStratCoxPHRegr` takes its strata only from `model_formula`, so `~ 1` or `~ age` silently fits an unstratified Cox model even though the design records a low-cardinality covariate
- Kind: false docs
- Expected (and where the docs say so: help topic or vignette + section): `?InferenceSurvivalStratCoxPHRegr` Description: "Stratification variables are chosen *automatically* from the recorded low-cardinality (categorical-like) covariates ... no stratification variables are specified explicitly by the caller." The `new()` argument says `model_formula` is an "Optional formula for covariate adjustment ... Use `~ 1` for univariate". So `model_formula = ~ age` should mean "adjust for age, stratify on the recorded `ecog`", and `~ 1` should mean "no covariate adjustment, stratified baseline hazards". If no stratum is used, the user should be told, at least with `verbose = TRUE`, because the class is then an ordinary Cox model.
- Observed (exact output, including the exact message text): the design records `age` and a 3-level `ecog`. `NULL` and `~ age + ecog` give `-0.5888293` (= `coxph(~ w + age + strata(ecog))`). But `~ age` gives `-0.5326058`, which is `coxph(~ w + age)` with no strata, and `~ 1` gives `-0.5656027`, which is `coxph(~ w)` with no strata. The stratified treatment-only fit `coxph(~ w + strata(ecog))` would be `-0.6558747`. With `verbose = TRUE` the only output is "Initialized inference methods for a DesignFixediBCRD design and response type survival.", with no word that stratification was dropped. There is no documented way to ask for strata on a column that is not also a covariate.
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  library(EDI); library(survival)
  set.seed(3)
  n = 80
  X = data.frame(age = round(rnorm(n, 62, 9)), ecog = sample(0:2, n, replace = TRUE))
  des = DesignFixediBCRD$new(n = n, response_type = "survival", verbose = FALSE)
  des$add_all_subjects_to_experiment(X)
  des$assign_w_to_all_subjects()
  w = des$get_w()
  t_ev = round(rexp(n, rate = exp(-2.5 - 0.7 * w + 0.03 * (X$age - 62) + 0.6 * X$ecog)), 1) + 0.1
  obs = t_ev <= 20
  time = ifelse(obs, t_ev, 20)
  des$add_all_subject_responses(ys = ifelse(obs, time, NA), y_Ls = ifelse(obs, NA, time), y_Rs = ifelse(obs, NA, Inf))
  df = data.frame(time, dead = as.integer(obs), w, X)
  for (fm in list(NULL, ~ age + ecog, ~ age, ~ 1)) {
    sc = InferenceSurvivalStratCoxPHRegr$new(des, model_formula = fm, verbose = TRUE)
    cat(format(fm), ":", sc$compute_estimate(), "\n")
  }
  c(strata_ecog_age = unname(coef(coxph(Surv(time, dead) ~ w + age + strata(ecog), data = df, ties = "breslow"))["w"]),
    strata_ecog_only = unname(coef(coxph(Surv(time, dead) ~ w + strata(ecog), data = df, ties = "breslow"))["w"]),
    unstratified_age = unname(coef(coxph(Surv(time, dead) ~ w + age, data = df, ties = "breslow"))["w"]),
    unstratified_none = unname(coef(coxph(Surv(time, dead) ~ w, data = df, ties = "breslow"))["w"]))
  ```
- Workaround used, if any: keep the stratifying column in `model_formula` (`~ age + ecog`, or the default `NULL`). A stratified treatment-only model (`coxph(~ w + strata(ecog))`) cannot be had from this class.

### F3: A response recorded as `y_L = 0, y_R = Inf` (known only to lie in (0, Inf]) is accepted, and `InferenceSurvivalWeibullRegr` then returns `NA` everywhere with reason `model_fit_unavailable`, although that subject adds nothing to the likelihood
- Kind: useless message
- Expected (and where the docs say so: help topic or vignette + section): `?Design` `add_all_subject_responses()` accepts right censoring as "`y_L` = the last known event-free time (pair with `y_Rs = Inf`)" and left censoring as "`0`, stated explicitly", and the storage "accepts any well-formed left-/interval-censored value". `(0, Inf]` is accepted and stored as right-censored at 0 (`has_general_censoring()` is `FALSE`). `?InferenceSurvivalWeibullRegr` says right-censored observations "enter the likelihood via their appropriate survival/density contributions". Here that contribution is log S(0) = 0, so the MLE is the fit without that subject, which is what `InferenceSurvivalCoxPHRegr` effectively does. Otherwise the design, or the class at construction, should reject the response with a message naming the subject and the zero lower bound (exact times of 0 are already rejected: "Exact survival event times must be greater than zero").
- Observed (exact output, including the exact message text): `compute_estimate()` gives `NA` with `InferenceSurvivalWeibullRegr: estimate returned NA (reason: model_fit_unavailable). Inference built on this estimate (standard error, confidence interval, p-value) is NA as well.` The Wald warning tells the user to "call compute_ci(procedure = edi_bootstrap())". Doing that literally gives `[NA, NA]` with `non-estimable: bootstrap_original_estimate_unavailable`. Neither message points to the (0, Inf] record. The `survreg` fit without that subject gives `w` = `0.4895487`, and `InferenceSurvivalCoxPHRegr` on the same design returns a finite estimate (`-0.733703`).
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  library(EDI); library(survival)
  set.seed(4)
  n = 50
  x = rnorm(n)
  des = DesignFixediBCRD$new(n = n, response_type = "survival", verbose = FALSE)
  des$add_all_subjects_to_experiment(data.frame(x = x))
  des$assign_w_to_all_subjects()
  w = des$get_w()
  t_ev = rweibull(n, shape = 1.3, scale = 10 * exp(0.5 * w))
  obs = t_ev <= 15
  time = pmin(t_ev, 15)
  y_L = ifelse(obs, NA, time); y_R = ifelse(obs, NA, Inf)
  i0 = which(!obs)[1]
  y_L[i0] = 0                      # one patient withdrew before any follow-up: known only to be in (0, Inf]
  des$add_all_subject_responses(ys = ifelse(obs, time, NA), y_Ls = y_L, y_Rs = y_R)   # accepted
  des$has_general_censoring()      # FALSE: stored as right-censored at 0
  inf = InferenceSurvivalWeibullRegr$new(des)
  inf$compute_estimate()           # NA, warning "reason: model_fit_unavailable"
  inf$set_seed(1)
  inf$compute_ci(procedure = edi_bootstrap(B = 199, type = "percentile"))  # the warning's advice
  # the (0, Inf] subject adds log S(0) = 0 to the likelihood, so the MLE is the fit without it:
  df = data.frame(time, dead = as.integer(obs), w, x)[-i0, ]
  coef(survreg(Surv(time, dead) ~ w + x, data = df, dist = "weibull"))["w"]
  InferenceSurvivalCoxPHRegr$new(des)$compute_estimate()   # Cox handles the same data
  ```
- Workaround used, if any: drop the subject, or give it a small positive `y_L` (e.g. the first day of follow-up).

### F4: On mixed exact / right / interval / left-censored data, `InferenceSurvivalRestrictedMeanDiff`'s RMST difference differs from the per-arm `interval::icfit()` Turnbull NPMLE integrated as documented (0.8227 vs 0.8198)
- Kind: reference mismatch
- Expected (and where the docs say so: help topic or vignette + section): `?InferenceSurvivalRestrictedMeanDiff` Description, "Left- or interval-censored data": "The survival curve then comes from a Turnbull NPMLE (EDI's native port of `interval::icfit()`) ... Exact events are folded in as degenerate intervals [y, y] ..., right-censored subjects are [y_L, Inf) ... Within a Turnbull interval the curve is ... taken to step down at the interval's left endpoint", and the `tau` argument says "the Turnbull step function is integrated exactly up to tau". That procedure, run with `icfit()` per arm and exact integration of the left-endpoint step function to tau = 18, should reproduce EDI's estimate to rounding.
- Observed (exact output, including the exact message text): EDI `0.8227083`. `icfit` with its default (L, R] intervals gives `0.8198047`, and with right-censored rows closed on the left as documented it also gives `0.8198047`. The per-arm reference RMSTs are `11.62603` (control) and `12.44583` (treated). The difference does not come from EM convergence: `icfitControl(epsilon = 1e-3 / 1e-4 / 1e-6 / 1e-10)` all give 0.8198047. Other seeds give small but nonzero gaps (seed 21: 2.347167 vs 2.346698; seed 22: 0.8375 vs 0.8366). In the trial of `analysis.R` the gap is 2.292599 vs 2.295099 (documented endpoints: 2.285992). On the same data, EDI's Weibull (vs `survreg` interval2), Cox (vs `icenReg::ic_sp`), log-rank and Gehan (vs `interval::ictest`) agree to every printed digit, so only the RMST path is off. No warning is raised.
- Repro:
  ```r
  .libPaths(c("/home/runner/work/_temp/lib", .libPaths()))
  library(EDI); library(interval)
  set.seed(24)
  n = 80
  des = DesignFixediBCRD$new(n = n, response_type = "survival", verbose = FALSE)
  des$add_all_subjects_to_experiment(data.frame(x = rnorm(n)))
  des$assign_w_to_all_subjects()
  w = des$get_w()
  t_ev = round(rweibull(n, 1.3, 14 * exp(0.3 * w)), 1) + 0.1
  cens = round(runif(n, 18, 30), 1)
  y = ifelse(t_ev <= cens, t_ev, NA); yL = ifelse(t_ev <= cens, NA, cens); yR = ifelse(t_ev <= cens, NA, Inf)
  ic = which(!is.na(y) & y > 3)[1:10]                     # 10 progressions seen only at 3-monthly scans
  yL[ic] = 3 * floor(y[ic] / 3); yR[ic] = yL[ic] + 3; y[ic] = NA
  lc = which(!is.na(y))[order(y[!is.na(y)])][1:2]         # 2 already progressed at the first scan
  yL[lc] = 0; yR[lc] = 3; y[lc] = NA
  des$add_all_subject_responses(ys = y, y_Ls = yL, y_Rs = yR)
  rm = InferenceSurvivalRestrictedMeanDiff$new(des, tau = 18)
  edi = rm$compute_estimate()
  # reference: Turnbull NPMLE per arm (interval::icfit), curve stepping down at the left end of each
  # Turnbull interval (as ?InferenceSurvivalRestrictedMeanDiff says), integrated exactly to tau
  L = ifelse(is.na(y), yL, y); R = ifelse(is.na(y), yR, y)
  rmst = function(L, R, tau) { f = icfit(L, R, control = icfitControl(epsilon = 1e-10, maxit = 1e5))
    S = stepfun(f$intmap[1, ], c(1, 1 - cumsum(f$pf))); integrate(S, 0, tau, subdivisions = 5000, rel.tol = 1e-10)$value }
  ref_default = rmst(L[w == 1], R[w == 1], 18) - rmst(L[w == 0], R[w == 0], 18)      # icfit's (L, R] intervals
  rc = is.infinite(R); L2 = ifelse(rc, L - 1e-6, L)                                    # documented [y_L, Inf) for right-censored
  ref_doc = rmst(L2[w == 1], R[w == 1], 18) - rmst(L2[w == 0], R[w == 0], 18)
  c(EDI = edi, icfit_default = ref_default, icfit_documented_endpoints = ref_doc)
  ```
- Workaround used, if any: none. I report EDI's value and note that it disagrees with the hand reference in the 3rd digit.
