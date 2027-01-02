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
