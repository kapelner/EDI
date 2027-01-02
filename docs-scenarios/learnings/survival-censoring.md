# Learnings: survival-censoring

Appended by each weekly docs-only scenario run.

## Run 2026-11-18 (run 44358267779, 4ce2b712, ok)

## Covered
- `add_all_subject_responses(ys, y_Ls, y_Rs)` with mixed exact/right/interval/left (`y_L = 0`) data; `add_one_subject_response()` on `DesignSeqOneByOneBernoulli`, including overwrite (warns) and a lone `y_L` (error).
- Validation of 12 malformed response inputs: all rejected clearly except `y = 0` (F3).
- `des$clone(deep = TRUE)` before adding responses gives two designs with identical `w`: one right-censored, one interval-censored.
- Cox (Wald/LR/score, `delta`), Weibull, LogRank, KMDiff and RMST (`tau` default and user-set) vs `survival`, all matching except Weibull with L-BFGS (F1).
- Interval-censored path: Cox vs `icenReg::ic_sp`; LogRank and GehanWilcox vs `interval::ictest`; RMST and median vs hand-integrated `icfit` (all match). Weibull vs `survreg(type = "interval2")`.
- Weibull score test on interval-censored data vs a hand-computed numerical score test (matches).
- Randomization p (including Weibull `delta`), Weibull randomization CI on interval-censored data, bootstrap pct/BCa, Bayesian-bootstrap refusal, randomization-CI refusals.
- `fast_coxph_regression(X, y, dead)` and `fast_weibull_regression(y, dead, X, use_rcpp = TRUE/FALSE)`.
- `InferenceSuite` on right-censored and interval-censored designs (F8).

## Not reached
- Bartlett-corrected LR (`compute_lik_ratio_bartlett_*`) and the parametric LR bootstrap CI on right-censored Cox/Weibull vs a reference.
- Frailty/GLMM Weibull and KK survival classes; `InferenceSurvivalDepCensTransformRegr` vs a reference.
- `model_formula` with factor covariates, and missing covariates, on survival designs.
- Blocking designs with survival (RMST SE conservativeness claim).
- Small-n coverage of the interval-censored Cox SE (icenReg bootstrap); how many `bs_samples` EDI uses is undocumented.
- Recheck whether Newton-Raphson Weibull score/gradient NA on interval-censored data ("null-restricted refit failed") reproduces on other seeds.

## Workarounds
- Weibull: `inf$set_optimization_alg("newton_raphson")` gives exact `survreg` agreement (F1).
- KMDiff p-value NA: use `compute_bootstrap_two_sided_pval(na.rm = TRUE)` or the randomization p (F4).
- `survreg` interval2 coding of EDI data: `Surv(ifelse(y_L == 0, NA, y_L), ifelse(is.infinite(y_R), NA, y_R), type = "interval2")`, with exact times as L = R.
- `InferenceSuite$run_all_inference(screen = FALSE, plots = FALSE)` errors ("at least one of `screen`/`html` must be TRUE"); use `screen = TRUE`.
- Interval-censored Cox Wald results depend on the global RNG: call `set.seed()` before the first `compute_asymp_*` call (F9).

## Confusing docs
- `?InferenceSurvivalCoxPHRegr` and `?Design` (`applicable_inference_class_names`) talk about `testing_type = "wald"` as if it were a constructor argument; it is set with `set_testing_type()`, which neither page names.
- `?Inference` `set_optimization_alg`: "Valid values are configured by the concrete inference class", but no class page lists them.
- The article says "BCa needs B of at least 501", yet RMST BCa at B = 199 returns an interval silently while Cox BCa at B = 199 returns NA with a warning.
- `?InferenceSurvivalRestrictedMeanDiff` says RMST uses "trapezoidal integration of the step-function KM curve", yet the results equal `survfit`'s exact step-function area (rectangles). The wording is misleading, not the numbers.
- The task's "dead" layout appears only in backend functions and the notation glossary, not in the `Design` API.

## Run 2026-11-28 (run 46127655814, 4adb1f1d, ok)

## Covered
- Cox all four testing types vs `coxph` (Wald, hand-rolled profile LR CI, score at the restricted fit, LR at `delta = -0.5`), with a 3-level factor covariate. All exact.
- Weibull score/gradient vs a hand-computed observed-information score and gradient statistic (exact). `get_supported_information_preferences()` is `auto`/`observed` (it resolves to observed).
- `set_testing_type()` dispatch through `compute_asymp_*`. It works for Cox but not for Weibull (F1).
- Bartlett exact / approx / best-available on Cox and Weibull (F3). Parametric LR bootstrap p for Cox and Weibull (both return 2/(B+1) for a strong effect). Weibull parametric-bootstrap refusal on interval-censored data (clear message).
- `model_formula` variants (`~age`, `~ecog`, `~age*ecog`, `~1`, `~log(age)+I(age^2)`) on Cox and Weibull vs references. All match.
- `missingness_method` `"drop_column"` (drops the column; matches `coxph` without it), `"impute"`, and `"error"` (clear message, raised at inference construction, not at `add_all_subjects_to_experiment`).
- `DesignFixedBlocking(strata_cols = "ecog", equal_block_sizes = FALSE)` with a null effect: Cox, StratCox (auto-strata = `coxph(strata(ecog))`), RMST asymptotic / bootstrap / randomization, LogRank.
- KMDiff MOVER CI reproduced by hand from `survfit`'s Brookmeyer-Crowley limits.
- `InferenceSurvivalGehanWilcox` estimate = mean of S(t-)·martingale residual (reproduced by hand); p = `survdiff(rho = 1)`.
- LogRank estimate = mean martingale-residual difference using Breslow/Nelson-Aalen (not coxph's default Efron).

## Not reached
- `InferenceSuite` (F8 recheck); frailty, KK and DepCens classes on right-censored data.
- A reference for the Weibull Bartlett-approx p-value (e.g. a parametric simulation of E[LR] by hand).
- The KMDiff asymptotic p-value formula (undocumented how it is formed from the lopsided MOVER interval).
- Weibull `compute_lik_ratio_bootstrap_confidence_interval()` and `compute_rand_confidence_interval()` on right-censored data with covariates.
- Sequential designs with `add_one_subject_response()` mixing censoring types; small n (< 30) with many ties.

## Workarounds
- For Weibull LR/score/gradient, call `compute_lik_ratio_*` / `compute_score_*` / `compute_gradient_*` directly. `compute_asymp_*` is always Wald (F1).
- `get_covariates()` reports the design's covariates even when `model_formula` selects fewer, so check `model_formula` effects against the reference fit instead.
- `DesignFixedBlocking` with a factor stratum: unequal strata need `equal_block_sizes = FALSE`, exactly as the error says.

## Confusing docs
- `?Design` documents `include_is_missing_as_a_new_feature = FALSE`, but every concrete design (`DesignFixediBCRD`, `DesignFixedBlocking`, `DesignSeqOneByOne*`, ...) defaults to `TRUE`. So `"impute"` silently adds an `age_is_missing` column, and the argument's only description is "Flag for missingness indicators".
- The `?InferenceSurvivalLogRank` description says "The p-value uses the classic log-rank score statistic", but `compute_asymp_two_sided_pval()` is a Wald test on the martingale-residual difference (0.001423 vs `survdiff`'s 0.001599). The log-rank p is `compute_asymp_log_rank_two_sided_pval_for_treatment_effect()`. The method entry says this, the class description does not.
- `?InferenceSurvivalRestrictedMeanDiff` and `?InferenceSurvivalLogRank` describe behaviour "before EDI 1.0.6" and cite internal TODO ids (v1.0.6-TODO-380, -417), while `packageVersion("EDI")` reports 1.0.5.
- `?InferenceAsympLik` says `get_supported_testing_types()` governs `set_testing_type()`, but Cox lists no Bartlett type and Weibull lists only `lik_ratio_bartlett_approx`, while all six `compute_lik_ratio_bartlett_*` methods exist on both objects (the unsupported ones return NA with a misleading warning, F3).

## Run 2026-12-19 (run 50452265579, e2de5c19, ok)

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

## Run 2027-01-02 (run 53267381260, 43174cd4, ok)

## Covered
- One-sided `alternative = "less"/"greater"` on Cox (Wald, LR, score), Weibull (Wald; signed-root LR on interval data), log-rank and RMST. All match hand references.
- `edi_wald(information = "fisher")` is refused on Cox and Weibull (the registry lists only "adaptive"/"observed"). `edi_wald(se = "class_default", df = 10)` gives the plain t(10) Wald interval.
- StratCox vs `coxph(strata(ecog))` (Wald, LR, HC1); `model_formula` variants (F2); `optimization_alg = "newton_raphson"`.
- DepCens on right-censored data (Wald, LR; randomization refusal message).
- `add_one_subject_response()` on `DesignSeqOneByOneBernoulli` mixing exact and interval/left rows, then Weibull = `survreg` interval2.
- Edge responses: `y_L == y_R`, `y_L = Inf`, `y = Inf`, `y_L < 0` are rejected; `(0, Inf]` is accepted (F3).
- `InferenceAllSimpleAverageDiff` is "applicable" to right-censored survival designs (F1).
- RMST on mixed exact/right/interval/left data vs per-arm `interval::icfit` (F4); Gehan vs `ictest(scores = "wmw")`.

## Not reached
- Frailty (`InferenceSurvivalGLMMWeibullFrailty*`) and KK survival classes (`KKRankRegr*`, `KKWeibullMarginal`, `KKStratCox*`): their code changed in this cycle, but they need KK/matched designs. Start with `DesignSeqOneByOneKK21` and survival responses.
- `InferenceSuite$run_all_inference()` on an interval-censored 80-subject design did not finish within about 4.5 min at 2 cores. Time it on a smaller n, or find out which class is slow.
- KMDiff median on interval data vs a hand Turnbull median; RMST per-arm values (there is no getter, so F4 could only be checked on the difference).
- A DepCens reference (e.g. a hand bivariate-normal likelihood with `optim`).

## Workarounds
- Cross-checking Cox with `coxph`: use `ties = "breslow"` and round the times (or pass `coxph.control(timefix = FALSE)`). `coxph` merges times that differ by floating-point noise (e.g. `round(t, 1) + 0.1` vs `round(30 - entry, 1)`), while EDI does not, which gives a spurious 3rd-digit mismatch.
- `DesignFixediBCRD$assign_w_to_all_subjects()` draws from the global RNG: call `set.seed()` before building a second design that must share `w`.
- StratCox: keep the stratifying column in `model_formula`, or it is silently dropped (F2).

## Confusing docs
- `?InferenceSurvivalStratCoxPHRegr`: strata are "chosen automatically from the recorded covariates", but they are really drawn from the `model_formula` columns (F2).
- `?InferenceSurvivalRestrictedMeanDiff` documents right-censored rows as `[y_L, Inf)`, which differs from `icfit`'s default `(L, R]`. Neither convention reproduces EDI's interval-data RMST (F4).
- The Fisher-information refusal message ends with "Use the class's resampling methods instead", although the natural fix is `information = "observed"`/`"adaptive"`, which the same message lists.
