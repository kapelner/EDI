# Robust Gradient Test (`edi_asymp(test = "gradient", variance = "robust")`)

> **Release:** v1.2.0-TODO-272 (`../../future_release_plans/release_v1_2_0.md`). Added 2026-12-04 (Claude, owner
> request), slated for v1.2.0 by the owner the same day.
>
> **Why now:** [DECISION-v1.1.0-TODO-294d](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-294d)
> (owner, 2026-12-04) makes the likelihood tests robust by default wherever a class can compute it. The robust score
> and LR roll out in v1.1.0 (`../v1_1_0/hc_sandwich_standard_errors_all_classes.md` TODO-25); the gradient test, the
> least studied of the three, stays model-based by default until this plan supplies a robust form that passes the
> same small-n calibration gate.
>
> **Builds on:** `../v1_1_0/unified_procedure_api.md` (`edi_asymp(test, variance)`), the v1.1.0-TODO-174 robust
> likelihood-test machinery, the HC plan's per-unit C++ scores (its TODO-17 to TODO-22), and
> `../v1_1_0/gradient_correction_lemonte.md` (Bartlett-type corrected gradient under a correct model).

## Status

Planning only: no derivation or simulation has started. A quick literature search (2026-12-04, abstracts only,
full texts not yet read) found that a robust gradient statistic **already exists** (Lemonte 2013, below), so the
statistic itself is not new. What EDI needs and the literature does not appear to cover: validity under
randomization (design-based) inference, matched-pair and cluster designs, small-sample (leverage) corrections,
one-sided signed roots and CI inversion. Confirm against the full texts before relying on any of it.

## The gradient test

Terrell (2002) proposed the gradient statistic for H0: θ = θ0 in a parametric model,

    S = U(θ̃)ᵀ (θ̂ − θ̃),

with U the score, θ̂ the unrestricted MLE and θ̃ the restricted MLE. It needs neither the expected nor the observed
information, and under a correctly specified model it is asymptotically equivalent to the LR, Wald and score
statistics (χ² with as many df as restrictions). Terrell noted that S is not transparently non-negative, though it
must be asymptotically. Lemonte's book (2016) collects its theory: local power, Bartlett-type corrections, and
chapters on misspecification and on a bounded-influence gradient-type test.

In EDI the gradient test is one of the `edi_asymp(test = )` values (`"gradient"`), with a planned Bartlett-type
corrected version (`new_feature_plans/v1_1_0/gradient_correction_lemonte.md`, as `edi_asymp(test =
"gradient_modified*")`) and a signed root, sign(β̂ − δ)√S, for one-sided p-values (DECISION-v1.1.0-TODO-299a).

## Why EDI needs a robust version

- **Omitted covariates are the normal case.** The owner's point (2026-12-04): every `~1` fit, and in practice every
  fit, leaves covariates out, observed or not. Under such misspecification the model-based statistics are no longer
  χ²: EDI's calibration study shows Weibull AFT `~1` at size 0.074–0.088 and zero-inflated Poisson `~1` at 0.13–0.17
  for the score / LR / gradient tests, while sandwich-based tests are near nominal (DECISION-v1.0.7-TODO-159,
  DECISION-v1.1.0-TODO-216).
- **The ruling covers all three tests.** `edi_asymp(variance = "auto")` resolves to `"robust"` per class and per
  test once the robust test exists and passes an n = 50 calibration check
  (`../v1_1_0/hc_sandwich_standard_errors_all_classes.md` TODO-25). A test that fails stays model-based. Until this
  plan lands, the gradient test is model-based by default.

## What is known (to read in full)

- **Lemonte (2013), "On the gradient statistic under model misspecification", Statistics & Probability Letters 83(1),
  390–398, doi:10.1016/j.spl.2012.10.008.** States that the gradient statistic had only been studied under a correct
  model, proposes a robust gradient statistic under misspecification, derives its asymptotic null distribution, and
  reports Monte Carlo experiments. Not yet read: the exact form of the statistic, which variance estimator it uses
  and whether it handles nuisance parameters by partialling out.
- **Lemonte (2016), *The Gradient Test: Another Likelihood-Based Test*, Academic Press.** Chapters on the gradient
  statistic under misspecification and on a robust gradient-type bounded-influence test (robust to outliers, a
  different sense of "robust").
- **Queiroz and Lemonte (2020), J. Statist. Comput. Simul.:** robust Wald, score and gradient statistics for the
  location-scale family under misspecification; the usual tests are size-distorted and the robust ones perform well.
  Relevant to EDI's Weibull AFT (a location-scale model on the log scale).
- **Robust score and LR:** Kent (1982), robust LR as the LR times a variance ratio; Boos (1992), the generalized
  score test with a sandwich variance. EDI's v1.1.0-TODO-174 machinery implements both for HurdlePoisson and ZIP.
- **Viraswami & Reid (1996), "Higher-order asymptotics under model misspecification", Canadian Journal of
  Statistics 24(2), 263–278, doi:10.2307/3315632:** higher-order expansions when the model is wrong, with alternative
  statistics robust to O(n^-3/2); the 1998 note (CJS 26(1), 161–168, doi:10.2307/3315681) does the LR and an adjusted
  LR for a scalar parameter. The natural template for a higher-order robust gradient (item 4).

## A derivation sketch to check against Lemonte

Scalar parameter of interest β (the treatment effect), nuisance λ, pseudo-true value θ* under misspecification.
Per observation, let H = −E ∂²ℓ/∂θ∂θᵀ and J = E[u uᵀ] at θ*, so the MLE has sandwich variance H⁻¹JH⁻¹/n and the
model-based variance is H⁻¹/n. Write V_model = (H⁻¹)_ββ/n and V_robust = (H⁻¹JH⁻¹)_ββ/n.

Under H0: β = β0 with restricted estimate θ̃ = (β0, λ̃), a first-order expansion gives

    U_β(θ̃) ≈ n H_ββ·λ (β̂ − β0),   with   H_ββ·λ = H_ββ − H_βλ H_λλ⁻¹ H_λβ = 1 / (H⁻¹)_ββ,

so S = U_β(θ̃)(β̂ − β0) ≈ (β̂ − β0)² / V_model. Under misspecification (β̂ − β0)² / V_robust → χ²₁, so

    S_R = S · V_model / V_robust → χ²₁,

the same rescaling as Kent's robust LR in one dimension. For one tested parameter, then, the robust LR, robust
score and this robust gradient differ only in where the statistic is evaluated, and agree to first order. Check
whether this coincides with Lemonte's statistic for a scalar hypothesis; for several restrictions the rescaling
is not a scalar, and the limit is a weighted sum of χ²₁ unless the statistic is built as a quadratic form in the
sandwich.

Open choices even in the scalar case: evaluate V_model and V_robust at θ̂ or at θ̃ (the gradient test's appeal is
using θ̃ for U and θ̂ for the direction); expected or observed H (EDI's `information = "adaptive"`); and whether
S_R inherits S's possible negativity in finite samples (the rescaling keeps the sign).

## Work items

1. **Settle the form.** Read Lemonte (2013, 2016) and Queiroz and Lemonte (2020); state the robust gradient
   statistic for one coefficient with nuisance parameters, and the evaluation point of each piece. Implement it in
   C++ (owner rule: numerical machinery lives in C++) behind `edi_asymp(test = "gradient", variance = "robust")`.
2. **Design-based validity in randomized experiments.** EDI's main use is randomized trials. Under the
   randomization (finite-population) distribution, is the robust gradient test asymptotically valid for the weak
   null (average effect δ), as the HC2-studentized Lin estimator is (Lin 2013; Wu and Ding 2021)? Is its variance
   estimate conservative for the Neyman variance? This is the open theoretical question, and it ties into EDI's
   studentized randomization test (v1.1.0-TODO-289) and the advisor's planned `edi_randomization(statistic =
   "gradient")`.
3. **Matched pairs and clusters.** A cluster-robust gradient statistic from cluster-summed scores, for KK
   matched-pair designs and cluster randomization; small-G behaviour and a df or CR2-type correction, by analogy
   with Bell and McCaffrey (2002) and Pustejovsky and Tipton (2018).
4. **Small-sample corrections.** HC0-type sandwiches are biased downward at small n (Kauermann and Carroll 2001).
   Leverage-adjusted (HC2 / HC3-type) robust gradient statistics for GLMs, and a Bartlett-type correction of S_R:
   Lemonte's Bartlett-type corrections assume a correct model, so a correction under misspecification looks open.
5. **One-sided tests and CIs.** The signed robust root sign(β̂ − δ)√S_R: its O(n^-1/2) skewness under
   misspecification and whether a mean-and-skewness correction is cheap; CI inversion over δ (one restricted fit
   per δ), interval monotonicity, and EDI's Brent inversion (`brent_ci_inversion.md`).
6. **Models EDI needs.** Censored and interval-censored Weibull AFT, Cox partial likelihood (a gradient test from
   the partial-likelihood score, robust through Lin–Wei score residuals), zero-inflated and hurdle counts, ordinal
   cumulative-link models.

## Simulation study

Reuse EDI's calibration study DGPs (`R/package_tests/calibration/`): the `~1` vs `~.` cells that exposed the
problem (Weibull, ZIP, HurdlePoisson), plus logistic and Poisson GLMs; n = 50, 200, 1000; Bernoulli, blocked and KK
matched-pair designs; null size and power at the study's effect sizes. Compare model-based and robust score, LR and
gradient, and Wald with HC1 / HC2 / CR2, using fresh seeds (the calibration study's `--reps 1:R` reuses campaign
seeds). The n = 50 rows are this plan's default gate, the same gate as the HC plan's TODO-25.

## TODOs

- [ ] TODO-1: Read Lemonte (2013, 2016) and Queiroz and Lemonte (2020); write the robust gradient statistic for one
  coefficient with nuisance parameters into this plan (item 1), and check the derivation sketch against it.
- [ ] TODO-2: C++ implementation behind `edi_asymp(test = "gradient", variance = "robust")` for the classes that have
  per-unit scores (HurdlePoisson, ZIP, then each class as the HC plan's TODO-17 to TODO-22 land): registry support
  per class, one-sided signed root (§4b of the unified plan), NA with a recorded reason when the sandwich is
  degenerate. Parity: a hand-coded R reference on the same fits to 1e-8.
- [ ] TODO-3: Cluster-robust version from cluster-summed scores for KK matched pairs and cluster designs (item 3).
- [ ] TODO-4: Simulation study above; per class, `"robust"` becomes the gradient test's `variance = "auto"`
  resolution only where it passes the n = 50 gate (DECISION-v1.1.0-TODO-294d), else it stays `"model"` with the
  reason in the registry.
- [ ] TODO-5: Small-sample variants (item 4: leverage-adjusted, Bartlett-type under misspecification) if TODO-4
  shows the plain robust gradient oversized at n = 50.
- [ ] TODO-6: CI inversion through EDI's Brent inversion and the signed root's one-sided behaviour (item 5).
- [ ] TODO-7: Design-based validity for the weak null (item 2): theory and a randomization-distribution simulation;
  if it holds, offer the robust gradient as a studentized randomization statistic.
- [ ] TODO-8: Docs and NEWS: which classes get a robust gradient by default, and `edi_asymp(variance = "model")` for
  the old numbers.

## Open questions before starting

- Does Lemonte (2013) already treat nuisance parameters and give the scalar rescaling above? If so, item 1 is
  implementation only.
- Has anyone studied the gradient test, robust or not, under randomization inference? (Not found in the quick
  search; needs a proper search, including the econometrics literature on design-based inference.)
- Is the robust gradient test worth a default slot at all, given that for one parameter it agrees with the robust
  score and LR to first order? Its case would rest on small-sample behaviour (item 4) or computational convenience
  (no information matrix at θ̃).

## References

- Terrell, G. R. (2002). The gradient statistic. *Computing Science and Statistics* 34, 206–215.
- Lemonte, A. J. (2013). On the gradient statistic under model misspecification. *Statistics & Probability Letters*
  83(1), 390–398. doi:10.1016/j.spl.2012.10.008.
  https://www.sciencedirect.com/science/article/abs/pii/S016771521200380X ;
  https://ideas.repec.org/a/eee/stapro/v83y2013i1p390-398.html
- Lemonte, A. J. (2016). *The Gradient Test: Another Likelihood-Based Test*. Academic Press.
  https://shop.elsevier.com/books/the-gradient-test/lemonte/978-0-12-803596-2
- Queiroz, F. F. and Lemonte, A. J. (2020). On hypothesis testing inference in location-scale models under model
  misspecification. *Journal of Statistical Computation and Simulation*.
  https://www.bohrium.com/paper-details/on-hypothesis-testing-inference-in-location-scale-models-under-model-misspecification/812640543199723522-1139
- Kent, J. T. (1982). Robust properties of likelihood ratio tests. *Biometrika* 69(1), 19–27.
- Boos, D. D. (1992). On generalized score tests. *The American Statistician* 46(4), 327–333.
- Kauermann, G. and Carroll, R. J. (2001). A note on the efficiency of sandwich covariance matrix estimation.
  *JASA* 96, 1387–1396.
- Bell, R. M. and McCaffrey, D. F. (2002). Bias reduction in standard errors for linear regression with multi-stage
  samples. *Survey Methodology* 28, 169–181.
- Pustejovsky, J. E. and Tipton, E. (2018). Small-sample methods for cluster-robust variance estimation and
  hypothesis testing in fixed effects models. *JBES* 36, 672–683.
- Lin, W. (2013). Agnostic notes on regression adjustments to experimental data. *Annals of Applied Statistics* 7,
  295–318.
- Wu, J. and Ding, P. (2021). Randomization tests for weak null hypotheses in randomized experiments. *JASA* 116,
  1898–1913.
- Lemonte, A. J. and Ferrari, S. L. P. (2012). Local power and size properties of the LR, Wald, score and gradient
  tests in dispersion models. *Statistical Methodology* 9(5), 537–554. doi:10.1016/j.stamet.2012.03.001
  (arXiv:1102.4371).
- Viraswami, K. and Reid, N. (1996). Higher-order asymptotics under model misspecification. *Canadian Journal of
  Statistics* 24(2), 263–278. doi:10.2307/3315632.
