# Summary: survival-censoring, EDI 1.0.6 (2026-12-19)

## Goal
An 80-patient oncology trial (time to progression, `DesignFixediBCRD`, 40/40, covariates age and ECOG), simulated with base R and fixed seeds. Progression times follow a Weibull distribution with shape 1.3 and a true time ratio of about 1.8. Times are rounded to 0.1 month, so there are ties. Patients still progression-free are right-censored by staggered entry and a month-24 close (59 events, 21 censored). A second version of the same patients turns 10 progressions into interval-censored ones (found at 3-monthly scans) and 2 into left-censored ones (`y_L = 0`, found at the first scan). A third data set is a null n = 12 trial with heavy ties. A careful statistician wants three things from this: the hazard ratio (Cox), the time ratio (Weibull AFT) and a model-free contrast (log-rank, median difference, RMST); each with a CI and p-value that is valid under each censoring type; and agreement with `survival`, `icenReg` and `interval`.

## Done (all with cross-checks; "exact" means agreement to 6 or more digits)
- Input layouts: `ys` / `y_Ls` / `y_Rs` with exact, right (`Inf`), interval and left (`0`) rows. `get_effective_time()` / `get_effective_dead()` reproduce the (y, dead) layout. The `dead` layout is only an input of the exported `fast_coxph_regression(X, y, dead)` and `fast_weibull_regression(y, dead, X)`; both match `coxph` / `survreg` exactly. `add_all_subject_responses(deads = )` is not an argument ("unused argument").
- Cox, right-censored: estimate, Wald (`se = "class_default"`), HC0 (= `coxph(robust = TRUE)`), HC1 (= HC0 × sqrt(n/(n − p))), and model-variance LR and score tests all exact against `coxph(ties = "breslow")`. Robust LR/score match my hand Kent/Boos statistics only after an undocumented n/(n − p) factor (F1). `get_summary()` checked.
- Weibull, right-censored: estimate, Wald, HC0 (= `survreg(robust = TRUE)`) and model LR exact against `survreg`. The default L-BFGS now agrees, so known f1 is fixed. On interval-censored data: Wald and LR exact against `survreg(type = "interval2")`. HC0 equals my hand sandwich (0.1499233 vs 0.1499231), whereas `survreg(robust = TRUE)` gives 0.15196 because its dfbeta residuals differ on interval rows. That makes `survreg` an unsuitable reference there, not an EDI bug.
- Log-rank: `edi_asymp(test = "log_rank")` exact against `survdiff`. On interval-censored data, exact against `interval::ictest(scores = "logrank1")` (p = 0.0003241755).
- Cox, interval-censored: the estimate equals `icenReg::ic_sp(model = "ph")` (-1.09555). Its SE comes from a bootstrap, so I compared it only roughly (0.321 vs 0.318). Listing and refusal problems are in F2.
- RMST: right-censored Wald equals `survfit(rmean = tau)` exactly, for both a user `tau` and the default tau (min of the arms' maximum times). On interval-censored data the estimate equals my hand Turnbull integral (`icfit`, step at the left endpoint): 3.784676. Bootstrap percentile, BCa at default B (1999, 1.8 s), jackknife-Wald, Bayesian bootstrap and randomization p all run. The randomization CI is refused with a clear message. A `tau` beyond the shorter arm's follow-up is refused with a clear message.
- KM median difference: the estimate matches `survfit` medians. The MOVER/Wald CI is NA with a clear warning when a Brookmeyer-Crowley bound is not reached. On interval-censored data the bootstrap CI works. The bootstrap p is NA with 3 non-finite replicates, with a warning, and `control = edi_control(na.rm = TRUE)` fixes it. The jackknife gives NA with a clear warning.
- Small n = 12 null trial: the exact-enumeration score randomization test (`enumeration = "exact"`, N_W = 924) equals my hand enumeration (0.8874459). Cox, Weibull and RMST are exact against `survival`. The Weibull score randomization CI runs.

## Not done / why
- InferenceSuite, frailty, KK and DepCens classes, and blocking designs: no time (the 80-minute budget).
- Bartlett-corrected LR and the parametric LR bootstrap: not reached this run.
- `survRM2` is not installed, so RMST was checked against `survival::survfit(rmean = )` and a hand Turnbull integral instead.

## Guesses / decisions
- The robust likelihood tests' formula: I assumed Boos (1992) / Kent (1982) with the null-fit sandwich (as documented). EDI matches it only with an n/(n − p) factor, with p counting log σ for Weibull (F1).
- HC1 on Cox/Weibull: I assumed n/(n − p) with p = number of coefficients. This matches.
- Interval censoring for the RMST hand check: I followed the help page ("step down at the interval's left endpoint").
- `DesignFixediBCRD`'s jackknife "block" unit: I treated it as a labelling inconsistency (F5) because the number equals leave-one-out.
- The internal helpers whose help pages exist (`km_median_ci_by_arm_cpp`, `get_survival_stat_diff`, ...) are not exported, so I did not use them (`EDI:::` is off limits). I did not log a finding for this.

## Known findings re-checked
- `ds-survival-censoring-44358267779-f1` (closed): fixed. The default Weibull fit equals `survreg` to 7 digits (0.6205746).
- `ds-survival-censoring-44358267779-f3` (closed): fixed. An exact time 0 is now rejected at `add_all_subject_responses()` with a helpful message that suggests left-censoring.
- `ds-survival-censoring-44358267779-f4` (closed): behaves differently. The KM native CI and p-value are now both NA (consistent) with a warning. The bootstrap p is NA while the bootstrap CI is finite, but the warning explains why and `edi_control(na.rm = TRUE)` works.
- `ds-survival-censoring-44358267779-f5` (closed): regressed. Reported again as new finding F2 (the listing still advertises score/gradient/LR on interval-censored Cox).
- `ds-survival-censoring-44358267779-f6` (closed): not seen. None of the messages I hit pointed to internal documents.
- `ds-survival-censoring-44358267779-f9` (closed): fixed. The interval-censored Cox Wald CI is identical under `set.seed(1)` and `set.seed(999)` (-1.72529, -0.4658103).
- `ds-survival-censoring-46127655814-f1` (open): obsolete in this API. The test is now chosen per call (`edi_asymp(test = )`), and Weibull LR with `variance = "model"` equals the `survreg` LR exactly.
- `ds-survival-censoring-46127655814-f2` (open): appears fixed. `?InferenceSurvivalWeibullRegr` now documents `new()` (including `optimization_alg` and `convergence_tol`) and the methods.
- `ds-survival-censoring-46127655814-f3` (open): still reproduces. `compute_pval(edi_asymp(test = "lik_ratio_bartlett_approx"))` on Cox says "supports_bartlett_likelihood_ratio_approx() is FALSE", and that method is not on the object (`names(cox)`).
