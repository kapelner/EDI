# Summary: survival-censoring (EDI 1.0.7, survival 3.8.12)

## What I set out to do
I simulated an 80-patient 1:1 oncology trial (`DesignFixediBCRD`) with base R and fixed seeds. Covariates are age and ECOG (0/1/2). Time to progression is Weibull proportional hazards (true HR 0.50), recorded at 0.1-month resolution, so there are ties. Accrual runs over 12 months with administrative censoring at month 30 and about 10% dropout. The outcomes were entered in two layouts:
- A. exact + right-censored (`ys`, `y_Ls`, `y_Rs = Inf`): 57 events, 23 censored.
- B. the same trial with 10 progressions seen only at 3-monthly scans (`y_L`/`y_R` interval) and 2 left-censored at the first scan (`y_L = 0`, `y_R = 3`).

A careful applied statistician would want: an adjusted HR (Cox) with CI and p; a time ratio (Weibull AFT) that uses the interval rows as intervals; a model-free contrast (log-rank, RMST at a prespecified tau, median difference); a randomization check; and everything cross-checked against `survival`.

## What I finished (all numbers in `analysis_out.txt`, produced by `analysis.R`)
- Cox, layout A: log HR −0.7349. Wald CI with the class's own SE (`edi_wald(se = "class_default")`) is [−1.2883, −0.1816], p 0.00924. LR CI [−1.2940, −0.1824], p 0.00924. Score p 0.00814. One-sided "less" p 0.00462. `edi_wald(df = 10)` t-interval. The default `edi_wald()` (HC1) CI is [−1.3201, −0.1497]. All match `coxph(ties = "breslow")` and its robust variance to every printed digit.
- Weibull, layout A: log time ratio 0.5078, Wald CI [0.1233, 0.8923], p 0.00963. LR CI [0.1195, 0.9115], p 0.0115. One-sided p matches. Agrees with `survreg` (Wald and hand profile LR CI).
- Log-rank p 0.1274 (= `survdiff`). Gehan p 0.1941 (= `survdiff(rho = 1)`). Randomization p 0.15 (r = 999).
- RMST at the default tau (26.9, = the smaller arm maximum, as documented) and at tau = 24: 2.4629, CI [−1.158, 6.084], p 0.1825, plus a one-sided p. KM median difference 4.9. All match `summary(survfit, rmean =)`.
- Stratified Cox with the default formula = `coxph(~ w + age + strata(ecog))` for Wald, LR and HC1. `optimization_alg = "newton_raphson"` gives the same fit.
- DepCens on layout A runs (Wald, LR). Randomization is refused with a clear message. I found no reference package for the bivariate log-normal model.
- Layout B: Weibull (Wald, LR CI/p, one-sided signed-root LR) = `survreg(type = "interval2")` exactly. Cox estimate = `icenReg::ic_sp` exactly (the SE is icenReg's bootstrap, so only approximately comparable). Log-rank = `interval::ictest(scores = "logrank1")`, p 0.1385. Gehan = `ictest(scores = "wmw")`. RMST bootstrap percentile CI and randomization p run. The RMST estimate itself disagrees with `icfit` (F4).
- `add_one_subject_response()` on a `DesignSeqOneByOneBernoulli`, mixing `y` and (`y_L`, `y_R`) one subject at a time: stored correctly, and the Weibull fit equals `survreg` interval2.
- The `dead` layout: `fast_coxph_regression(X, y, dead)` with both optimizers, and `fast_weibull_regression(y, dead, X)`, which equals `survreg` to 8 digits. `get_effective_dead()` / `get_effective_time()` reproduce my `dead` and `time`.
- Edge inputs: `y_L == y_R`, `y_L = Inf`, `y = Inf` and `y_L < 0` are rejected with clear messages. `(0, Inf]` is accepted (F3).

## New findings (see findings.md)
F1 SimpleAverageDiff silently analyzes censored times. F2 StratCox strata depend on `model_formula`, contrary to the docs. F3 Weibull NA on a `(0, Inf]` record, with unhelpful advice. F4 RMST reference mismatch on mixed interval data.

## Could not do / why
- `InferenceSuite$new(des_ic)$run_all_inference(screen = TRUE)` on the 80-subject interval-censored design did not finish within the 280 s per-call limit (2 cores), so it was killed and I have no output. I cannot tell whether this is slowness (Turnbull bootstraps in several classes) or a hang, so it is not logged as a finding.
- Frailty and KK survival classes (they need matched/KK designs): not reached in the time box, although their code changed.
- There is no reference for DepCens (no installed package fits a bivariate log-normal dependent-censoring model).
- Cox on interval data: the SE comes from icenReg's internal bootstrap. The number of `bs_samples` is undocumented, so the SE is comparable only approximately (EDI 0.312 vs my icenReg 100-sample bootstrap 0.325).

## Places I had to guess
- Which function is "the Cox p-value": I used `edi_wald(se = "class_default")` to compare with `summary(coxph)`, because plain `edi_wald()` is HC1 (known f6).
- The RMST reference convention on interval data: I tried icfit's default (L, R], the documented [y_L, Inf) for right-censored rows, closed intervals, and left- versus right-end steps. None reproduces EDI (F4).
- An early apparent Cox mismatch (−0.73396 vs −0.73492) was floating-point near-ties: `coxph`'s `timefix = TRUE` merged event and censoring times that differed by about 1e-15. EDI equals `coxph(control = coxph.control(timefix = FALSE))` exactly. Not an EDI bug. I rounded times in the simulation.

## Known findings re-checked
- `ds-survival-censoring-50452265579-f2` (open): still reproduces. On layout B, `get_supported_values("asymp", "test")` for Cox lists `score`, `gradient`, `lik_ratio`, and `get_supported_values("wald", "se")` lists HC0/HC1. LR then errors ("Cox partial-likelihood inference is not supported for left-/interval-censored survival data") and HC0 gives NA (`sandwich_not_available_for_interval_censored_cox`).
- `ds-survival-censoring-50452265579-f6` (open): still reproduces. Plain `edi_wald()` on Cox, Weibull and StratCox resolves to `se = "HC1"`.
- `ds-survival-censoring-44358267779-f1` (closed): no regression. Default-L-BFGS Weibull equals `survreg` to 7 digits on right- and interval-censored data.
- `ds-survival-censoring-44358267779-f3` (closed): an exact `y = 0` is still rejected by the design's docs and checks. The related (0, Inf] case is new (F3).
- `ds-survival-censoring-46127655814-f2` (open): now different. `?InferenceSurvivalWeibullRegr` documents `new()` (with `optimization_alg`, `convergence_tol`) and `compute_estimate()` again, but the page still shows internal text (`supports_rand_pval_for_incidence()` mentions `private$should_use_design_randomization_for_incidence()`, and it names the internal `weighted_weibull_bootstrap_surrogate_fit()`).
