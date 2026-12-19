## Covered
- EDI 1.0.6 unified verbs: `compute_ci/pval/se(procedure = edi_wald(se = ...) / edi_asymp(test = , variance = ) / edi_bootstrap() / edi_jackknife() / edi_randomization(statistic = "score"))` on Cox, Weibull, LogRank, KMDiff and RMST.
- Cox/Weibull `edi_wald(se = "HC0"/"HC1")`: HC0 equals `coxph(robust = TRUE)` / `survreg(robust = TRUE)` on right-censored data; HC1 = HC0 × sqrt(n/(n − p)).
- `edi_asymp(variance = "model")` vs `"robust"` for LR and score (the robust versions carry an n/(n − p) factor, F1). The robust gradient test is refused with a clear message.
- Weibull HC0 on interval-censored data vs a hand sandwich (EDI is right; `survreg(robust = TRUE)` differs on interval rows).
- Exact-enumeration randomization (`enumeration = "exact"` auto at N_W = 924) vs a hand enumeration of the martingale-residual score statistic.
- `fast_coxph_regression` / `fast_weibull_regression` with the (y, dead) layout; RMST default tau = min of the arms' maximum times; a `tau` beyond follow-up is refused.
- KMDiff/RMST on interval-censored data: bootstrap, BCa (B = 1999 in about 2 s), Bayesian bootstrap (runs, F4), jackknife-Wald, `edi_control(na.rm = TRUE)`.

## Not reached
- InferenceSuite under the new API; frailty, KK and DepCens classes; blocking designs with survival.
- Bartlett LR and `edi_param_bootstrap()` under the new API (the Bartlett false message, known f3, still stands).
- `edi_asymp(information = "fisher")` on Cox/Weibull, and `alternative = "less"/"greater"` one-sided survival p-values.
- Robust (`variance = "robust"`) LR/score on interval-censored Weibull vs a hand computation.
- `edi_wald(df = <number>)` on survival classes; `edi_subsampling()` and `edi_rand_bootstrap()` on survival data.
- Whether `edi_jackknife()` mislabels its unit on other non-blocking designs (Bernoulli, sequential), as F5 does on iBCRD.

## Workarounds
- Textbook Cox/Weibull LR and score p-values: pass `edi_asymp(test = "lik_ratio", variance = "model")`. The default `variance = "auto"` is the Kent/Boos robust version, which loses much power on Weibull with a strong effect (p = 0.008 vs 5e-5).
- `coxph`/`survreg` model-based Wald numbers: `edi_wald(se = "class_default")`. Plain `edi_wald()` is HC1 on Cox/Weibull.
- KMDiff bootstrap p-value NA from non-finite replicates: `compute_pval(..., control = edi_control(na.rm = TRUE))`. The warning says "na.rm = TRUE" but not that it goes in `edi_control()`.
- Comparing EDI's printed spec: `format(procedure_used(x))` gives the resolved procedure string.

## Confusing docs
- `?edi_wald` (`se = "auto"`, and the tier list) vs the Cox/Weibull class pages: tier 3 HC0/HC1 is missing from `?edi_wald` (F6).
- `?InferenceSurvivalKMDiff` / `?InferenceSurvivalRestrictedMeanDiff` vs the "Censored Survival Outcomes" article: they disagree on both `edi_wald()` (F3) and the Bayesian bootstrap (F4) on interval-censored data.
- `?Design` `add_all_subject_responses()` still says "most survival ‘Inference’ classes still only accept exact/right-censored data", while the article lists six that accept interval censoring.
- Help pages exist for unexported internals (`km_median_ci_by_arm_cpp`, `get_survival_stat_diff`, `get_restricted_mean_se_diff`), via `tools::Rd_db`. `get_survival_stat_diff(..., "restricted_mean")` has no `tau` argument and does not say which horizon it uses.
- `DesignFixediBCRD` is internally "a single implicit block", which leaks into the jackknife units (F5).
