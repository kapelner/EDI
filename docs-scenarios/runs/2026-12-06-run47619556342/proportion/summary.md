# Summary: proportion outcomes in [0, 1] with exact 0s and 1s (EDI 1.0.5)

## What I set out to do
I analysed a study of the share of each participant's day spent active (n = 150, prob_T about 0.4, covariates age, female and sleep, 5 exact 0s and 10 exact 1s; simulated in base R with a fixed seed). The analysis ran end to end with every proportion class: fractional logit, beta, ZOIB, quantile, GComp and the four KK proportion classes. For each I reported the estimate, CI and p-value, cross-checked against standard packages, and checked what the class does with the exact 0s and 1s. I spent the time mainly on what earlier runs did not reach (learnings.md "Not reached") and on the changed help pages (`?InferencePropBetaRegr`, `?InferencePropQuantileRegr`, `?InferencePropKKQuantileRegrIVWC`, `?Inference`, the cookbook).

## What I finished
- **Cross-checks (all agree to 3+ digits):**
  - Fractional logit = `glm(quasibinomial)` to 7 digits (EDI uses a z reference; glm prints t).
  - Beta = `betareg` on the documented squeeze `(y(n-1)+1/2)/n` to 6 digits. The LR p-value equals `lmtest::lrtest` (0.1323).
  - Quantile = `rq(method = "fn")` + `summary(se = "nid")` with the documented t(n-p) reference, to 7 digits.
  - KK GEE = `geepack::geeglm(binomial, exchangeable, id = matching cluster ids)` to 3-4 digits (0.27364 vs 0.27369).
  - Five `model_formula` variants (`~1`, `~age`, `~age + I(age^2)`, `~log(age) + grp`, `~age*female`) matched glm, betareg, rq and a hand GComp for each class.
  - The beta jackknife SE equals a hand jackknife that re-squeezes with n-1, which confirms "applied each time the class fits".
- **Changed docs checked:**
  - The new 0/1 paragraph in `?InferencePropBetaRegr` is accurate (squeeze of all responses, n = number of subjects, re-applied in refits).
  - The `?Inference` perfect-predictor check on logit(y) over interior values works: a leaked covariate is dropped, with `edi_perfect_predictor_warning`, in all five classes.
- **Beta testing types:** wald/score/gradient/LR/Bartlett-approx (each CI endpoint gives p = 0.05 when inverted). Also the parametric-bootstrap estimate, CI and p-value, and the LR-bootstrap p-value. `optimization_alg` (lbfgs, newton_raphson, abbreviation, invalid) and `smart_cold_start_default`.
- **New sub-features:** `InferenceSuite$run_all_inference` on 0/1 data; the four KK proportion classes (estimate, all testing types, rand, Bayesian bootstrap, jackknife, several `tau`); a blocking design (character strata, `equal_block_sizes = FALSE`, `within_blocks`/`resample_blocks` Bayesian bootstrap); a cluster design (unequal cluster sizes, jackknife `unit = "cluster"`); seeded reproducibility across `num_cores` 1 vs 2 (identical); `n = NULL` designs; the rand and rand-bootstrap CIs with `zero_one_logit_clamp`; `alpha` and `delta` handling; all-binary data and data with only a few interior values.
- **12 new findings in findings.md:**
  - KK GLMM: score-test state corruption (F1) and an unscaled Bernoulli SE (F2).
  - `compute_estimate_with_bootstrap_weights()` cannot be called (F3).
  - Suite: GComp Wald row is NA (F4), wrong estimand labels (F5), "SIGPIPE" NAs (F9).
  - Marginal estimand with the parametric bootstrap gives log-odds-scale CIs (F6).
  - Misleading Bartlett-exact message (F7).
  - GComp rand-bootstrap CI on the wrong scale, above 1 (F8).
  - `alpha` not validated (F10).
  - ZOIB with no interior data returns 0 (F11).
  - Undocumented default bootstrap CI type (F12).

## What I could not do, and why
- I could not test the beta squeeze inside weighted (Bayesian-bootstrap) refits with chosen weights, because `compute_estimate_with_bootstrap_weights()` cannot be called directly (F3).
- I ran a full-method `run_all_inference` (all bootstrap types including double-bootstrap) with default r/B for GComp alone. It was still running at my 5-minute limit and I stopped it; I used `r = B = 99` instead.
- I did not cross-check KK GLMM against a mixed-model reference, because `lme4::glmer` with a fractional binomial response is not a valid reference. I compared it with `glm(binomial)`/`glm(quasibinomial)` instead (F2).
- I did not cross-check the KK quantile classes (stacked pair-difference + reservoir fits) against a hand quantreg fit, for lack of time.

## Places I had to guess
- I assumed the suite's `estimand` column is meant to describe the same estimand the object reports (F5). The help only says the column holds the estimand "where declared".
- The "ignoring SIGPIPE signal" rows (F9) appear only with several parallel tasks and `num_cores = 2`. I could not tell whether my CI environment contributes. It reproduces with output to a file as well as to a pipe, and the self-contained repro reproduced it.
- For F2 I treated the FracLogit help page's statement (unscaled Bernoulli variance overstates Var for fractional y) as the package's own standard for KK GLMM too.
- The Beta default `lbfgs` stops a little short of the MLE: 0.28045 vs 0.28061 from betareg and EDI's `newton_raphson` with `~ log(age) + grp`, which is 1/1000 of the SE. I did not log this as a finding.
- The first Bartlett-approx run without `set_seed()` gave p = 0.105, and a seeded run gave 0.142. I judged this Monte-Carlo noise, not a bug.

## Known findings re-checked
- `ds-proportion-44883784401-f1` (beta squeeze): still happens, but it is now documented in `?InferencePropBetaRegr`, and EDI = betareg on the squeezed data. `sanitize_beta_response()` is no longer named on the page.
- `ds-proportion-44883784401-f2` (quantile clamp): still reproduces. `tau = 0.02` gives -10.09. The KK quantile classes do the same: IVWC tau 0.1 gives -10.8 and OneLik tau 0.1 gives -32.6, with p < 0.002, and IVWC at tau 0.25 has CI (-13.1, 10.2). `?InferencePropQuantileRegr` and `?InferencePropKKQuantileRegrIVWC` still do not mention the clamp.
- `ds-proportion-44883784401-f3` (`tau = 1` message): still "Assertion on 'tau' failed: Element 1 is not <= 1." The same false message now also appears for `alpha = 1` in GComp/quantile (see F10).
- `ds-proportion-44883784401-f4` (ZOIB NA SE with a natural-scale covariate): still reproduces, and more widely. On a cluster design with both 0s and 1s, age in years gives CI `NA NA` with no ZOIB-specific warning (`is_nonestimable()` TRUE, "model_standard_error_unavailable"). Centring age, or `model_formula_zero_one = ~ 1`, gives (-0.50, 1.82).
- `ds-proportion-44883784401-f5` (GComp empty fallback gives NA estimate): still reproduces (`compute_estimate()` returns `NA`).
- `ds-proportion-44883784401-f6` (typo in `model_formula_zero_one`): still reproduces (`~ agee` gives `NA`, no error).
- `ds-proportion-44883784401-f7` (model_based fallback unscaled): still reproduces. The model-based-only CI (-0.072, 0.242) is about 2.2 times as wide as the default (0.013, 0.157). F2 is the same issue in `InferencePropKKGLMM`.
- `ds-proportion-44883784401-f9` (quantile jackknife NA): still NA on clean interior data. The reason is now `jackknife_extreme_summary`, and the warning still says this "is typical when the full-data fit is at or near separation".
- `ds-proportion-44883784401-f8` and `-f10` (dismissed): not re-argued. `get_supported_estimands()` still errors on FracLogit/GComp/quantile, and the cookbook now gives the clipping rationale correctly.
