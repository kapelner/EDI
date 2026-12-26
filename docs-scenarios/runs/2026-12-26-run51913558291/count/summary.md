# Summary: count outcomes (EDI 1.0.7), run 2026-12-26

## Goal
A simulated asthma-program trial: n = 200 children, Bernoulli(0.4) assignment (85 treated / 115 control), emergency visits over unequal follow-up (0.25–1 year), NB counts (theta = 1.2) plus 30% structural zeros (68% zeros, max 7), true log rate ratio −0.5. A careful applied statistician would want: the rate ratio adjusted for follow-up and baseline covariates; a model that handles overdispersion and excess zeros; robust SEs; LR/score tests; design-based (randomization/bootstrap) checks; and agreement with glm / MASS::glm.nb / pscl / sandwich. Because the API changed a lot since the last run (unified `compute_estimate/se/pval/ci` verbs with `edi_wald()` / `edi_asymp()` / ... procedure specs), I concentrated on the new procedure vocabulary: `se` types, `df`, `information`, `nuisance`, `variance`, `get_vcov()`, `get_coefficients()`.

## Done (all cross-checks to ≥ 3 digits unless noted)
- All 8 fixed-design classes: estimates equal glm / glm.nb / pscl to ≥ 6 digits. ZINB on the n = 200 data agrees with pscl only to 2 digits (−0.8280 vs −0.8245), but both fits are on a separated zero-part ridge (documented). On 4 unseparated data sets (n = 300) they agree to 5 digits.
- `edi_wald(se = )`: on Poisson, QuasiPoisson and RobustPoisson, `classical` and HC0, HC1, HC2, HC3, HC4, HC5, HC4m equal `sandwich::vcovHC` / `summary(glm)` to 7 digits. On NegBin, HC0–HC4m equal `vcovHC(glm.nb)`. NegBin `classical` equals my observed-information SE in (beta, log theta). NegBin `nuisance = "estimated"` (HC0/HC1) equals a hand-coded full M-estimator sandwich (0.28147 / 0.28579). `get_vcov(edi_wald(se = "HC3"))` equals the full `vcovHC` matrix.
- ZIP and hurdle Poisson: `classical` = pscl `vcov`, HC0 = `sandwich::sandwich(pscl)`, HC1 = HC0·sqrt(n/(n−k)). ZINB and hurdle NB: HC0/HC1 equal a hand-coded sandwich with theta *estimated*, against the docs (F2).
- `df`: `bell_mccaffrey` with HC2 on a GLM, numeric df, `class_default` (Poisson union with the jackknife), `normal`. `residual`, `clusters` without CR, and CR on a non-cluster design are refused with clear messages. `information = "fisher"` is refused on NegBin and accepted on Poisson (with the note "equal by theory").
- Cluster-randomized design (`DesignFixedCluster`, 24 schools of 4–15 children): Poisson and NB CR0a, CR0b, CR1, CR2b, CR3 equal `sandwich::vcovCL` / `clubSandwich::vcovCR` to ≥ 4 digits. The default CR2b + Bell-McCaffrey df equals `clubSandwich::coef_test(Satterthwaite)` (df 19.64, p 0.5215). CR1 + t(G−1) checked by hand.
- `edi_asymp(test = lik_ratio/score/gradient, variance = model/robust)` on ZIP, ZINB, HurdlePoisson and HurdleNegBin. Model-variance LR p equals the pscl LR test exactly (ZIP 0.030615, HP 0.051838, HNB 0.091226). With model variance and for the robust score test, the CIs invert their own tests (p = 0.050 at both ends). The robust LR (and robust hurdle-Poisson gradient) CI does not (F1). Robust gradient on HurdleNegBin is refused as documented, and robust variance on NegBin is refused.
- Marginal estimands: HurdlePoisson `marginal_mean_diff` / `marginal_ratio` equal a hand-coded g-computation plus delta-method SE with the pscl sandwich (−0.52799 / 0.12767; −1.08932 / 0.28057). Poisson and ZIP marginal estimands run. NegBin, ZINB, HurdleNegBin and RobustPoisson refuse them (documented).
- Randomization (score and estimate statistics), percentile bootstrap and parametric-bootstrap LR p on Poisson, NegBin, ZIP and HurdlePoisson. Two objects with the same `set_seed()` give identical bootstrap CIs.
- Small-n null (n = 30, 8 treated) across all 8 classes: HurdleNegBin gives a confident wrong answer with no warning (F6).

## Final analysis (analysis.R)
The NB rate ratio is 0.342 (95% HC2 CI 0.196–0.597, p = 0.00016). The randomization p is 0.01 (r = 199). The percentile bootstrap CI for the log RR is [−1.85, −0.50]. The count-part RR among non-structural zeros is ZIP 0.45 / ZINB 0.44, and the hurdle count-part RR is about 0.49–0.50. The hurdle-Poisson marginal (unconditional-mean) RR is 0.34 (0.19–0.58).

## Could not do / guesses
- **Offset/exposure:** EDI has none (cookbook-count says it is planned). Decision: use log(follow-up) as an ordinary covariate in both EDI and the references, so the cross-checks compare like with like. With a true offset, glm gives w = −1.0352 (vs −1.0617).
- HC1 for the two-part classes: I guessed k = number of coefficients for the Poisson versions (this matched) and k + 1 for the NB versions (this matched EDI, but contradicts the `nuisance` docs; see F2).
- I did not reach: KK sequential count classes, blocking designs, Bartlett corrections, subsampling / m-out-of-n, studentized bootstrap types with `se =`, or InferenceSuite.
- All cross-check packages were available (MASS, pscl, sandwich, clubSandwich, numDeriv, glmmTMB). countreg is not installed (not needed).

## Known findings re-checked
- `ds-count-47501632286-f1` (open): still reproduces. `model_formula = ~ age + severity + stats::offset(log_fu)` is accepted and fitted as a covariate named `stats::offset(log_fu)` (coefficient 0.278).
- `ds-count-47501632286-f2` (open): still reproduces. `InferenceCountHurdlePoisson$new(des, model_formula_hurdle = ~ offset(log_fu))` errors with "model_formula_zero contains an offset() term"; HurdleNegBin names `model_formula_hurdle` correctly.
- `ds-count-44883784401-f4` (closed): plain `offset()` is still refused in model_formula and in the zero/hurdle formulas, so no regression.
- `ds-count-47501632286-f5` (open): no longer applies through the unified verb. `compute_pval(procedure = edi_param_bootstrap(B = 99))` works with the default `delta = 0`. I did not test the old `compute_param_bootstrap_pval()`.
- `ds-count-44883784401-f2` / `-f3` (closed): `get_summary()` on ZIP and the hurdle classes now labels the SE ("HC1 sandwich on the treatment row ...") and HurdleNegBin shows finite SEs with the hurdle part. No regression. See F3 for the getters.
