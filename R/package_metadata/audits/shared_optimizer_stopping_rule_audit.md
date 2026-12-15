# Shared optimizer stopping rule audit (v1.1.0-TODO-325)

Audit only: no package source was changed. Run 2026-12-15 by Claude against the loadable working-tree build
(`pkgload::load_all("R/EDI", compile = FALSE)`, `src/EDI.so` of 2026-12-15 01:43), 2 cores. Scripts and raw CSVs are
listed at the end.

## 1. When `converged = TRUE` is set

All code is in `R/EDI/src/_helper_functions_core.h`. `optimize_fixed_likelihood(fun, params, fixed_spec, maxit, tol,
optimization_alg, default_alg, ...)` and `optimize_likelihood(...)` (no fixed parameters) dispatch on the normalized
algorithm name; the `tol` they receive is whatever the kernel passes (see the inventory for each kernel's default).

Notation: f is the objective (the negative log-likelihood, a sum over rows), g its gradient over the free parameters,
H its Hessian over the free parameters, and lambda^2 = g' H^-1 g, the squared Newton decrement (computed on the
column-equilibrated matrix in `newton_decrement()`; no verdict when H is not finite or not numerically positive
definite, D_min <= 1e-13 D_max). lambda is the gradient in standard-error units: to first order the distance from the
point to the MLE in the Mahalanobis metric of the information, so `max_j |theta_j - theta_hat_j| / SE_j <= lambda`.

The shared rule (`newton_decrement_within_tol()`):

    lambda^2 <= tol * (2 |f| + 0.1)        i.e.  lambda <= sqrt(2 tol |f|)  (for |f| >> 0.05)

This is glm()'s relative deviance test transplanted to the decrement. It is scale invariant in the parameters (the
reason it was added for v1.0.6-TODO-117/118), but its threshold grows with |f|, and |f| grows linearly with n (and with
the data's scale for continuous responses), so the accepted distance from the MLE in SE units grows like sqrt(n):

| tol | \|f\| = 100 | 1,000 | 10,000 | 100,000 |
|---|---|---|---|---|
| 1e-6 (negbin `eps_g`, mixed-model `eps_g`, ordinal-link `tol`, beta/ZOIB fixed) | lambda <= 0.014 | 0.045 | 0.14 | 0.45 |
| 1e-8 (most other `tol` defaults) | 0.0014 | 0.0045 | 0.014 | 0.045 |
| 1e-9 (Cox, dep-cens, Clayton `reltol`) | 0.00045 | 0.0014 | 0.0045 | 0.014 |

### 1a. `optimization_alg = "lbfgs"` (`optimize_likelihood_lbfgs()`)

LBFGSpp (RcppNumerical) runs with `epsilon = epsilon_rel = tol`, `past = 1`, `delta = tol`, `max_iterations = maxit`,
strong-Wolfe backtracking, `max_linesearch = 100`. LBFGSpp itself stops when

1. `||g|| <= tol` or `||g|| <= tol * ||x||` (gradient, absolute or relative to the parameter norm), or
2. `|f_{k-1} - f_k| <= tol * max(|f_k|, |f_{k-1}|, 1)` (relative objective decrease over one iteration), or
3. `k >= maxit` (cap), or it throws (line-search failure, non-finite start).

EDI then decides:

- `||g|| < tol` (absolute): `converged = TRUE`, point returned as is.
- otherwise `lbfgs_finish_with_newton_decrement(fun, fit, g, tol, fallback = (niter < maxit), max_steps = maxit - niter)`:
  at most min(50, maxit - niter) passes of
  - lambda^2 on the observed Hessian (the functor's `hessian()`, else a central difference of the gradient), falling back
    to `expected_hessian()` when the observed one is not PD;
  - **no verdict** (H unusable): `converged = fallback && ||g|| <= 0.05 * max(1, |f|)` and stop;
  - **`lambda^2 <= tol (2|f| + 0.1)`: `converged = TRUE` and stop without moving**;
  - else one damped Newton step (halving from 1 to 1e-4, strict decrease of f required; no acceptance: stop, not
    converged), then `converged = TRUE` if `||g|| < tol`.
- an exception in the finish keeps the L-BFGS point with `converged = (niter < maxit) && ||g|| <= 0.05 max(1, |f|)`.
- a non-finite value or point is never converged; it is then retried by the Newton finish from the start point
  (kept only if that converges).

In practice criterion 2 fires first (|f| in the hundreds to hundreds of thousands, `delta = tol` relative), and the
decrement test then accepts the point without a single Newton step whenever lambda <= sqrt(2 tol |f|). That is the
early stop the TODO describes. The 5%-of-|f| gradient fallback is far looser still, but only applies when H is not PD.

### 1b. `optimization_alg = "newton_raphson"` (`optimize_likelihood_newton_then_lbfgs()`)

Damped Newton (`optimize_likelihood_newton_impl()`), up to `maxit` iterations:

- at each iterate, `||g|| < tol` (absolute): `converged = TRUE`, return;
- observed Hessian, FullPivLU solve (singular or non-finite: leave the loop); halving line search to 1e-4 with strict
  decrease (no acceptance: leave the loop as "stalled");
- **step-size exit** `||t * step|| < tol`: gradient re-evaluated, `converged = ||g|| < tol ||
  newton_stalled_at_optimum() || decrement rule`, where `newton_stalled_at_optimum()` is
  `||g|| < min(1e-4, 10 tol max(1, lambda_max(H)))`;
- loop exits (singular, stalled, cap): `converged = ||g|| < tol || (stalled && newton_stalled_at_optimum()) ||
  decrement rule` at the returned point.

If that is not converged, L-BFGS (1a) restarts from the Newton point and its result is returned when converged or
lower. Because the normal Newton exit is the step-size test after quadratic convergence (the step is the distance to
the optimum), Newton fits end at machine precision in practice; the relative decrement rule only decides the
"stalled"/"singular"/cap exits.

### 1c. Kernel-level overrides seen in the inventory

- `fast_beta_regression.cpp`: `beta_regression_newton_polish()` after every fit; `converged` is re-decided as
  `sqrt(lambda^2) <= 1e-6` on the observed Hessian (the model the TODO cites; already in the loaded build).
- `fast_ordinal_glmm.cpp`, `fast_ordinal_clmm.cpp`: the multistart winner is re-run at `tol = min(eps_g, 1e-10)` and then judged by the projected gradient, with damped Newton on the active set (v1.1.0-TODO-265); measured accuracy is ~1e-8 SE.
- `fast_hurdle_poisson_glmm.cpp`: Newton steps with the adaptive-quadrature centres fixed, recentred up to 5 times (v1.1.0-TODO-324, under concurrent edit).
- `fast_weibull_regression.cpp`: `edi_weibull_newton_polish()` on the weighted paths only (absolute `||g|| < tol`).
- `fast_coxph_regression.cpp`: `cox_weighted_newton_polish()` on weighted fits only; the unweighted Newton path is
  Cox's own.
- `fast_survival_models_optim.cpp` (dep-cens): squared-hinge Newton polish of the transformation step.
- `fast_location_scale_aft_regression_cpp` (robust-regression helper): Newton only, no `optimization_alg`.

## 2. Inventory: kernels on the shared optimizers

Every call site of `optimize_fixed_likelihood()`, `optimize_likelihood()`, `optimize_likelihood_lbfgs()` and the
Newton drivers outside `_helper_functions_core.h` (grep of `R/EDI/src`, 2026-12-15). "tol passed" is the value the
kernel hands the optimizer at its Rcpp default; "C++ alg" the export's default `optimization_alg`; "class alg" what
the calling classes use by default (`get_optimization_dispatch_policy()`: default `newton_raphson`, overridden to
`lbfgs` for the classes listed there). The R callers pass the C++ defaults for `tol`/`eps_g` (the KK GLMM mixins pass
`eps_g = 1e-6`, `maxit = 300` explicitly; `.fit_clayton_weibull_aft` passes `reltol = 1e-9`).

| Kernel (file) | Export(s) | tol passed (default) | C++ alg | Calling classes (class default alg) |
|---|---|---|---|---|
| Negative binomial (`fast_negbin_regression.cpp`) | `fast_neg_bin{,_weighted,_with_var}_cpp` | `eps_g` 1e-6 | lbfgs | `InferenceCountNegBin` (lbfgs) |
| Beta (`fast_beta_regression.cpp`) | `fast_beta_regression{,_weighted,_with_var}_cpp` | 1e-6 fixed + own polish (lambda <= 1e-6) | lbfgs | `InferencePropBetaRegr` (lbfgs), ZOIB start |
| ZOIB (`fast_zero_one_inflated_beta.cpp`) | `fast_zero_one_inflated_beta_cpp` | 1e-6 fixed, maxit 1500 | lbfgs | `InferencePropZeroOneInflatedBetaRegr` (newton_raphson; one path forces it) |
| Proportional odds (`fast_ordinal_regression.cpp`) | `fast_ordinal_regression{,_weighted,_with_var}_cpp` | 1e-6 | lbfgs | `InferenceOrdinalPropOddsRegr` (lbfgs), KK CLMM/GLMM starts |
| Ordinal probit / cloglog / cauchit (`ordinal_fixed_link_internal.h`) | `fast_ordinal_{probit,cloglog,cauchit}_regression{,_with_var}_cpp` | 1e-6 | lbfgs | `InferenceOrdinalOrderedProbitRegr`, `...CloglogRegr`, `...CauchitRegr` (lbfgs) |
| Adjacent category (`fast_adjacent_category_logit.cpp`) | `fast_adjacent_category_logit{,_with_var}_cpp`; internal refit at tol 1e-8 NR | 1e-8 | lbfgs | `InferenceOrdinalAdjCatLogitRegr` (lbfgs) |
| Continuation ratio (`fast_continuation_ratio_regression.cpp`) | `fast_continuation_ratio_regression{,_weighted,_with_var}_cpp` | 1e-8 | lbfgs | `InferenceOrdinalContRatioRegr` (lbfgs) |
| Stereotype (`fast_stereotype_logit.cpp`) | `fast_stereotype_logit{,_with_var}_cpp`, profile loglik | 1e-8, staged multistart | newton_raphson | `InferenceOrdinalStereotypeLogitRegr` (newton_raphson) |
| Weibull AFT (`fast_weibull_regression.cpp`) | `fast_weibull_regression_cpp`, `..._general_cpp` | 1e-8 (+ weighted-path polish) | lbfgs | `InferenceSurvivalWeibullRegr` (lbfgs), KK Weibull marginal, frailty starts |
| Location-scale AFT (same file) | `fast_location_scale_aft_regression_cpp` | 1e-8 | Newton only | robust-regression helper |
| Cox PH (`fast_coxph_regression.cpp`) | `fast_coxph_regression{,_prebuilt}_cpp`, `fast_stratified_coxph_regression_cpp` | 1e-9 | newton_raphson (own Newton; L-BFGS branch uses the shared driver) | `InferenceSurvivalCoxPHRegr`, `...StratCoxPHRegr`, KK strat Cox (newton_raphson; `fast_coxph_regression()` R helper defaults lbfgs) |
| Dep-cens transform, Clayton-Weibull (`fast_survival_models_optim.cpp`) | `fast_dep_cens_transform_optim_cpp`, `fast_clayton_weibull_aft_optim_cpp` | `reltol` 1e-9 | lbfgs | `InferenceSurvivalDepCensTransformRegr`, `InferenceSurvivalGLMMWeibullFrailtyLoggamma*` (lbfgs) |
| ZIP / hurdle Poisson (`fast_zero_augmented_poisson.cpp`) | `fast_zero_augmented_poisson_cpp` | 1e-8 | lbfgs | ZIP / hurdle-Poisson classes (`InferenceCountZeroAugmentedPoissonAbstract` family) |
| ZINB (`fast_zinb.cpp`) | `fast_zinb_cpp` (+ reduced/boundary refits) | 1e-8 + own near-stationary rules | lbfgs | ZINB class (same family) |
| Hurdle NB / truncated NB (`fast_hurdle_negbin.cpp`) | `fast_hurdle_negbin{,_with_var}_cpp`, `fast_truncated_negbin_count_cpp` | 1e-8 | lbfgs | `InferenceCountHurdleNegBin`, hurdle-Poisson count part |
| Poisson / logistic / probit GLM (L-BFGS or NR branch only) | `fast_poisson_regression*_cpp`, `fast_logistic_regression*_cpp`, `fast_probit_regression*_cpp` | 1e-8 | irls (shared driver only for lbfgs / newton_raphson) | GLM classes default irls: not on the shared driver by default |
| Logistic / Poisson GLMM (`_glmm_engine.h`, `fast_logistic_glmm.cpp`, `fast_poisson_glmm.cpp`) | `fast_logistic_glmm_cpp`, `fast_poisson_glmm_cpp` | `eps_g` 1e-6, multistart | lbfgs | `InferenceCountKKGLMM` (newton_raphson), other `*KKGLMM` (lbfgs) |
| Hurdle-Poisson GLMM (`fast_hurdle_poisson_glmm.cpp`) | `fast_hurdle_poisson_glmm_cpp`, `fast_kk_combined_hurdle_poisson_cpp` | `eps_g` 1e-6 / `tol` 1e-8 | lbfgs | `InferenceCountKKHurdlePoisson{IVWC,OneLik}`, `...KKCondPoissonOneLik` (lbfgs) |
| Ordinal GLMM / CLMM (`fast_ordinal_glmm.cpp`, `fast_ordinal_clmm.cpp`) | `fast_ordinal_glmm_cpp`, `fast_ordinal_clmm_cpp` | `eps_g` 1e-6, then polish at min(eps_g, 1e-10) | lbfgs | `InferenceOrdinalKKGLMM`, `...KKGEE`, `InferenceOrdinalKKCLMM*` (lbfgs) |
| Weibull frailty (`fast_weibull_frailty.cpp`) | `fast_weibull_frailty_cpp` | `eps_g` 1e-6 | lbfgs | `InferenceSurvivalGLMMWeibullFrailtyNormal{IVWC,OneLik}` (lbfgs) |
| Gaussian LMM (`fast_gaussian_lmm.cpp`) | `fast_gaussian_lmm_cpp` | `eps_g` 1e-6 | lbfgs | `InferenceContinKKGLMM` (lbfgs) |
| Conditional logit + GLMM (`fast_clogit_plus_glmm.cpp`) | `fast_clogit_plus_glmm_cpp` | `eps_g` 1e-5 | lbfgs | `InferencePropKKGLMM`, `...KKGEE`, `InferenceIncidKKCondLogitGLMM*` (lbfgs) |
| Conditional Poisson combined (`fast_cpoisson_combined.cpp`) | `fast_cpoisson_combined_with_var_cpp` | 1e-8 | newton_raphson (no alg argument) | `InferenceCountKKCondPoissonOneLik`, KK hurdle-Poisson |
| KK21 Weibull t-statistic (`kk21_weights.cpp`, `kk21_stepwise_survival.cpp`) | internal | caller's tol | newton_raphson | `DesignSeqOneByOneKK21*` survival weights |
- `fast_zinb.cpp`: extra acceptance rules (`accept_zinb_near_stationary_gradient()`, gradient below max(100 tol, 1e-5);
  scaled-basis refinement; boundary refits). Under concurrent edit (v1.1.0-TODO-326).

## 3. Measurements

### Method

For each kernel, seeded data at n = 50, 500, 5000 (3 seeds each) plus one **stress** cell (3 seeds) with a large
objective: n = 20,000 (50,000 for the cheap GLM / ordinal / Weibull kernels) and, where the model has one, a large
scale: count means near exp(4)-exp(5) with NB size 20-50, beta precision 1,000, light censoring, an LMM response x1000.
Data generators are in `shared_optimizer_stopping_rule_audit_files/kernels.R` (treatment w, two N(0, 1) covariates;
pairs for the clustered kernels). Each kernel was fitted at its own default `tol`/`eps_g` with `optimization_alg =
"lbfgs"` and `"newton_raphson"` (where offered). At the returned point theta:

- (a) `gnorm` = ||g||, from the kernel's own exported score (`get_*_score_cpp`);
- (b) lambda = sqrt(g' I^-1 g), I the kernel's exported observed information (`get_*_hessian_cpp`; a central
  difference of the score for the Gaussian LMM and probit);
- (c) theta_tight: R-level full Newton iterations with the same exported score and Hessian from theta until
  lambda < 1e-11 (machine precision; quadratic convergence, at most 40 steps). Reported: `max_j |theta_j -
  theta_tight_j| / SE_j` over all parameters (dSE), with SE from I(theta_tight)^-1, and the same for the treatment
  coefficient alone (dT).
- ZINB and the location-scale AFT have no score export: theta_tight is a kernel refit at tol 1e-14, Newton, warm
  started (twice), and lambda the first-order equivalent sqrt(d' I d).
- Ordinal CLMM is measured with the ordinal GLMM's score/Hessian (same model and parameter layout for the logit link;
  checked: score 1e-9 at the CLMM optimum). The conditional-logit + GLMM kernel is measured on the conditional-logit
  block (treatment, covariate) only: in matched-pair data the GLMM part's sigma runs off towards the `max_abs_log_sigma`
  cap (concordant pairs), so its intercept and log sigma are not identified and I is singular there.
- "steps" = R Newton steps from theta until lambda <= 1e-6 (the cost of a fix); "Newton s / fit s" = the time of one
  exported Hessian against the time of the whole default fit, stress cell, medians.

768 fits in all; all `converged = TRUE` (no fit was flagged non-converged). Raw rows: `all_results.csv`.

### Worst case per kernel (max over 3 seeds), L-BFGS (the class default for most of these kernels)

dSE = max over all parameters of |theta - theta_tight| / SE; dT = the treatment coefficient only.

| Kernel (tol) | dSE n=50 | n=500 | n=5000 | stress | dT stress | lambda stress | gnorm stress | steps to lambda <= 1e-6 | Newton s / fit s (stress) |
|---|---|---|---|---|---|---|---|---|---|
| Gaussian LMM (1e-6) | 5.0e-3 | 1.2e-2 | **8.5e-2** | **2.5e-1** | 2.2e-1 | 3.9e-1 | 15 | 2 | 0.14 / 0.19 (numeric H) |
| Hurdle Poisson (1e-8) | 2.7e-4 | 8.0e-4 | 1.2e-3 | **1.3e-1** | 3.9e-2 | 1.8e-1 | 24 | 2 | 0.015 / 0.39 |
| ZIP (1e-8) | 2.9e-4 | 8.3e-4 | 2.2e-3 | **9.7e-2** | 5.1e-2 | 1.2e-1 | 90 | 2 | 0.010 / 0.32 |
| Poisson GLM, lbfgs branch (1e-8) | 2.1e-5 | 1.9e-4 | 2.8e-3 | **8.2e-2** | 4.2e-2 | 1.2e-1 | 210 | 2 | 0.001 / 0.011 |
| Weibull frailty (1e-6) | 7.2e-4 | 2.5e-2 | **6.6e-2** | **6.9e-2** | 1.6e-2 | 7.4e-2 | 5.9 | 2 | 0.50 / 1.55 |
| Proportional odds (1e-6) | 1.4e-3 | 1.7e-2 | **5.8e-2** | 3.7e-2 | 2.9e-2 | 6.1e-2 | 6.7 | 2 | 0.028 / 0.18 |
| Cond. logit + GLMM, clogit block (1e-5) | 4.9e-3 | 4.5e-3 | **5.6e-2** | 1.8e-2 | 1.8e-2 | 2.2e-2 | 0.75 | 2 | 0.52 / 2.6 |
| Ordinal cloglog (1e-6) | 6.1e-4 | 1.6e-3 | 2.0e-2 | 2.8e-2 | 1.5e-2 | 4.0e-2 | 7.8 | 2 | 0.018 / 0.22 |
| Negative binomial (1e-6) | 9.7e-3 | 4.9e-3 | 1.6e-3 | 2.7e-2 | 1.0e-2 | 3.4e-2 | 31 | 2 | 0.007 / 0.11 |
| Poisson GLMM (1e-6) | 6.6e-4 | 2.8e-4 | 1.7e-3 | 1.9e-2 | 3.7e-3 | 2.0e-2 | 6.7 | 2 | 0.14 / 20.5 |
| ZOIB (1e-6 fixed) | (I not PD, 1 seed) | 4.6e-3 | 1.8e-5 | 1.8e-2 | 4.9e-5 | 2.9e-2 | 1.2 | 2 | 0.024 / 2.0 |
| Adjacent category (1e-8) | 6.4e-4 | 1.2e-3 | 3.0e-3 | 1.8e-2 | 9.0e-3 | 2.4e-2 | 2.0 | 2 | 0.048 / 0.55 |
| ZINB (1e-8; kernel-refit reference) | 4.2e-4 (dT) | 1.5e-3 | 5.9e-3 | 1.3e-2 | 3.4e-3 | 3.1e-2 | n/a | n/a | n/a |
| Logistic GLMM (1e-6) | 2.4e-4 | 2.5e-3 | 6.6e-3 | 1.2e-2 | 1.6e-3 | 1.6e-2 | 0.95 | 2 | 0.24 / 6.8 |
| Truncated NB (1e-8) | 2.0e-4 | 6.1e-4 | 1.7e-3 | 1.2e-2 | 1.2e-2 | 1.3e-2 | 4.0 | 1 | 0.003 / 2.2 |
| Stereotype, lbfgs (1e-8) | (I not PD) | 9.5e-4 (+1 seed I not PD) | 1.1e-2 | 9.5e-3 | 6.6e-3 | 1.7e-2 | 1.0 | 2 | 0.26 / 1.3 |
| Ordinal cauchit (1e-6) | 2.1e-3 | 1.2e-2 | 5.9e-3 | 9.9e-3 | 3.9e-3 | 2.9e-2 | 5.7 | 2 | 0.029 / 0.25 |
| Hurdle-Poisson GLMM (1e-6) | 3.5e-3 | 3.7e-3 | 6.3e-3 | 7.8e-3 | 4.6e-3 | 9.9e-3 | 1.3 | see note | 0.11 / 3.6 |
| Continuation ratio (1e-8) | 1.5e-4 | 1.1e-3 | 2.0e-3 | 6.5e-3 | 5.1e-3 | 9.6e-3 | 0.86 | 1 | 0.031 / 0.19 |
| Ordinal probit (1e-6) | 1.3e-3 | 2.1e-3 | 1.6e-3 | 4.3e-3 | 1.0e-3 | 8.5e-3 | 1.7 | 2 | 0.034 / 0.14 |
| Clayton-Weibull (1e-9) | 9.1e-5 | 1.5e-4 | 8.4e-4 | 3.1e-3 | 1.3e-3 | 5.7e-3 | 0.90 | 1 | 0.046 / 0.24 |
| Weibull general (1e-8) | 6.7e-5 | 2.7e-4 | 1.1e-4 | 2.5e-3 | 1.1e-3 | 3.7e-3 | 1.4 | 1 | 0.002 / 0.066 |
| Dep-cens transform (1e-9) | (I not PD, 2 seeds) | 5.2e-4 | 2.0e-3 | 4.1e-4 | 4.1e-6 | 6.4e-4 | 0.095 | 1 | 0.31 / 4.2 |
| Weibull AFT (1e-8) | 5.7e-5 | 5.8e-4 | 2.8e-4 | 1.6e-3 | 4.7e-4 | 2.0e-3 | 0.60 | 1 | 0.003 / 0.062 |
| Logistic GLM, lbfgs branch (1e-8) | 3.6e-5 | 2.8e-4 | 5.7e-4 | 1.1e-3 | 2.1e-4 | 1.5e-3 | 0.17 | 1 | 0.001 / 0.13 |
| Probit GLM, lbfgs branch (1e-8) | 1.1e-4 | 1.6e-4 | 4.4e-4 | 1.2e-3 | 6.4e-4 | 1.6e-3 | 0.26 | 1 | 0.034 / 0.11 |
| Stratified Cox, lbfgs (1e-9) | 2.4e-5 | 1.3e-5 | 5.6e-6 | 8.2e-7 | 7.2e-7 | 1.1e-6 | 1.2e-4 | 1 | 0.036 / 0.14 |
| Cox, lbfgs (1e-9) | 2.4e-5 | 1.1e-5 | 1.7e-6 | 7.8e-7 | 1.2e-7 | 7.9e-7 | 1.1e-4 | 1 | 0.019 / 0.090 |
| Ordinal GLMM (own tight polish) | 1.1e-7 | 2.8e-9 | 2.5e-8 | 9.5e-8 | 5.2e-8 | 1.4e-7 | 7.7e-6 | 0 | 4.0 / 44.6 |
| Ordinal CLMM (own tight polish) | 2.6e+2 (sigma boundary, 1 seed) | 8.9e-10 | 6.5e-8 | 1.3e-8 | 1.3e-8 | 1.6e-8 | 4.5e-7 | 0 | 3.3 / 51 |
| Beta (own polish, lambda <= 1e-6) | 3.5e-13 | 9.6e-13 | 9.3e-12 | 3.8e-9 | 2.3e-11 | 2.0e-9 | 2.0e-7 | 0 | 0.029 / 0.97 |
| Cond. Poisson combined (Newton) | 1.3e-11 | 1.3e-13 | 6.0e-13 | 4.2e-12 | 3.3e-13 | 4.6e-12 | 3.4e-9 | 0 | - |
| Location-scale AFT (Newton) | 1.7e-10 | 2.5e-15 | 7.3e-15 | 2.0e-14 | 1.4e-14 | 3.1e-14 | 5.9e-12 | 0 | - |

### Newton (`optimization_alg = "newton_raphson"`) worst cases

Newton ends at 1e-6 SE or better in every kernel and cell **except where Newton did not converge and the L-BFGS
fallback (1b) returned its point**, which then carries the L-BFGS error:

| Kernel | Cell | dSE (Newton requested) | What happened |
|---|---|---|---|
| Negative binomial | stress | 2.7e-2 (gnorm 31) | identical to the L-BFGS fit: the Newton run failed and the L-BFGS fallback was returned |
| ZINB | stress, and n=5000 seed 2 | 1.3e-2, 4.9e-3 | same (ZINB returns its L-BFGS / boundary-refit point) |
| Cond. logit + GLMM | n=5000 | 5.6e-2 | same |
| Weibull frailty | n=500, 5000 | 2.3e-2, 1.5e-2 | same; stress Newton reached 1e-9 |
| Dep-cens transform | n=5000 | 3.4e-3 | same |
| Clayton-Weibull | n=500, 5000 | 5.0e-4, 8.4e-4 | same |
| Hurdle-Poisson GLMM | n=500-5000 | not measurable | the kernel's gradient (1e-6) and the exported `get_hurdle_poisson_glmm_score_cpp` (0.1-0.6) disagree: the export evaluates fixed Gauss-Hermite nodes, the fit uses recentred adaptive quadrature, so they are different objectives. The L-BFGS rows agree with each other and are kept. Re-measure after v1.1.0-TODO-324 lands. |

All other kernels' Newton fits: dSE <= 5e-6 (Cox, cauchit, Weibull, Poisson GLMM, Gaussian LMM, stereotype, ordinal
CLMM at stress: 1e-6 to 5e-6), most at 1e-9 to 1e-14.

### Fits reported converged where I is not positive definite at the returned point

17 fits (all n <= 500, counting both algorithms) where I is singular or indefinite at the returned or polished point:
stereotype (n=50 all seeds; n=500 seed 2), ZOIB (n=50 seed 1), dep-cens (n=50 seeds 1, 3; gnorm 4e-3 to 1.4e-2),
hurdle-Poisson GLMM (n=50 seed 2), ZINB (n=50 seed 2); plus the two ordinal CLMM n=50 seed-2 fits (sigma at the
boundary; the R Newton iteration walked along the flat sigma direction, hence "dSE 255", which is not an error of the
kernel). These reach `converged = TRUE`
through the absolute `||g|| < tol` test, the `newton_stalled_at_optimum()` test, a kernel's own rule, or the L-BFGS
"no verdict" fallback (`||g|| <= 0.05 max(1, |f|)`). They are boundary or weakly identified fits; the stopping rule is
not the cause, but the 5%-of-|f| fallback is loose enough to call nearly anything converged there.

### Lowering `tol` alone does not fix L-BFGS (tol sweep)

L-BFGS at n = 5000 and the stress cell (2 seeds), tol = default / 1e-10 / 1e-12 (`tolsweep.csv`), max lambda:

| Kernel | default n=5000 / stress | 1e-10 | 1e-12 | time, stress default -> 1e-12 |
|---|---|---|---|---|
| Gaussian LMM | 9.1e-2 / 3.0e-1 | 3.6e-4 / 3.4e-3 | 2.8e-5 / 1.0e-4 | 0.19 s -> 0.42 s |
| ZIP | 2.0e-3 / 1.2e-1 | 2.4e-4 / 1.9e-5 | 2.1e-5 / 7.4e-8 | 0.12 -> 0.20 |
| Weibull frailty | 9.5e-2 / 1.0e-2 | 4.0e-4 / 1.8e-4 | 3.1e-5 / 4.2e-5 | 2.0 -> 2.6 |
| Proportional odds | 9.0e-2 / 6.1e-2 | 1.4e-4 / 7.3e-4 | 7.9e-6 / 1.2e-4 | 0.11 -> 0.14 |
| Negative binomial | 2.6e-3 / 3.3e-2 | 2.9e-4 / 3.3e-4 | 1.2e-4 / 2.4e-4 | 0.09 -> 0.06 |
| Hurdle-Poisson GLMM | 6.8e-3 / 8.1e-3 | 5.2e-4 / 1.2e-3 | 7.2e-5 / 2.8e-4 | 4.4 -> 2.0 |
| Logistic GLMM | 7.4e-3 / 1.6e-2 | 2.3e-4 / 1.5e-5 | 1.7e-6 / 2.2e-7 | 14.6 -> 56.9 |

Even at tol = 1e-12 L-BFGS leaves 1e-4 to 3e-4 SE in several kernels (its relative-decrease stop and line search hit
rounding on |f| ~ 1e5 before the gradient is small), and the logistic GLMM costs 4x. Every measured point, including
the stress cells, reached lambda <= 1e-6 in at most 2 full Newton steps from the reported L-BFGS point (the
hurdle-Poisson GLMM excepted, see above), so lambda <= 1e-6 is attainable in double precision for these models.

## 4. Diagnosis

- The early stop is the acceptance test, not L-BFGS: at LBFGSpp's relative-decrease stop, `lbfgs_finish_with_newton_decrement()`
  computes the decrement, finds lambda^2 <= tol (2|f| + 0.1), and accepts **without taking the Newton step it has
  already computed**. The accepted error is lambda <= sqrt(2 tol |f|), which grows like sqrt(n) and with the data
  scale: worst observed 0.25 SE (Gaussian LMM, response x1000, n = 20,000, eps_g 1e-6), 0.13 SE (hurdle Poisson,
  large counts), 0.058 SE at an ordinary n = 5000 (proportional odds, tol 1e-6).
- Kernels whose default tolerance is 1e-6 (negbin, all ordinal links but adjacent category / continuation ratio, all
  mixed models, ZOIB) are the worst at ordinary n; at the stress scale the 1e-8 kernels with large |f| (ZIP, hurdle,
  Poisson) catch up.
- Newton is accurate whenever it converges itself; its errors are the L-BFGS fallback's.
- The kernels that already polish (beta: lambda <= 1e-6; ordinal GLMM/CLMM: tight restart + projected gradient; the
  Newton-only kernels) sit at 1e-8 SE or better.
- For small n the error is negligible (<= 0.01 SE at n = 50, <= 0.025 SE at n = 500), so this matters for large
  samples, large counts, scaled responses, and for anything compared at tight tolerance (golden tests, cross-engine
  parity, nested refits in score/LR tests and CI inversion).

## 5. Recommendation

**Replace the relative acceptance by a scale-free one, lambda <= 1e-6, and let the existing Newton finish take the
steps.** Concretely (all in `_helper_functions_core.h`, one place):

1. `newton_decrement_within_tol()` becomes `sqrt(lambda^2) <= kDecrementTolSE` with `kDecrementTolSE = 1e-6`, decoupled
   from the kernel's `tol` (which keeps steering LBFGSpp's own stops and the absolute gradient shortcut). This is
   exactly the beta kernel's `kBetaPolishDecrementTol` rule, which is then redundant and can be dropped there.
   `lbfgs_finish_with_newton_decrement()` already takes damped Newton steps when the test fails, so L-BFGS fits gain
   1-2 Newton steps and nothing else changes structurally.
2. Rounding guard: stop also when a full Newton step no longer lowers lambda (`flat_but_better` logic from the beta
   polish), and accept such a plateau as converged only if lambda <= 1e-4 (report it). No measured fit needed this.
3. The absolute `||g|| < tol` shortcut should require lambda <= 1e-6 too (or be dropped): it is not scale free
   (a gradient of 1e-8 is far from the MLE when the information is tiny). It cost nothing in the measurements, but it
   is the same class of rule.
4. H not positive definite: no "converged" from the 5%-of-|f| gradient fallback. Return `converged = FALSE` unless the
   kernel recognises a boundary optimum and judges it itself (projected gradient / KKT on the free subspace, as the
   ordinal CLMM/GLMM and ZINB boundary refits already do). Kernels that legitimately end on a boundary (variance
   components at 0 or at the `max_abs_log_sigma` cap, NB theta -> infinity, zero inflation -> 0) must keep their own
   boundary logic; the shared rule only judges interior points. This affects the 17 small-n fits above, which would
   be reported non-converged (and so nonestimable) unless their kernel handles the boundary.

Alternatives considered:

- **Lower per-kernel `tol`** (e.g. 1e-10 or 1e-12 for L-BFGS): does not reach 1e-6 SE (tol sweep: 1e-4 SE left at
  1e-12), costs up to 4x on the logistic GLMM, and stays non-scale-free. Not recommended.
- **Shared Newton polish only after L-BFGS** (the beta fix generalised, leaving the decrement rule as is): the same
  numbers as the recommendation for L-BFGS fits, but Newton's stalled/singular exits would still be accepted at the
  relative threshold. The recommendation covers both with one change.
- **tol_se = 1e-8 instead of 1e-6**: also attainable on every measured case (the R polish reached 1e-11), about one
  extra Newton step; buys nothing statistically. 1e-6 SE already puts every reported number far below any printed
  precision and matches the beta precedent.

### Cost

- Iterations: <= 2 extra full Newton steps per L-BFGS fit in every measured kernel (1 for most at n <= 5000); 0 for
  Newton fits and the already-polished kernels.
- Time: one step costs one Hessian plus 1-2 objective evaluations. Measured Hessian/fit ratios at the stress size give
  +1% (Poisson GLMM), +5-15% (ZIP, hurdle, negbin, logistic GLMM, truncated NB), +20-35% (adjacent category,
  proportional odds, continuation ratio, ordinal links), up to ~+65% for the Weibull frailty (one Hessian = 0.5 s
  against a 1.55 s fit). At n <= 500 the absolute cost is below a millisecond for the GLM-type kernels. Resampling
  refits (bootstrap, and randomization replicates, which never chain warm starts per the 2026-11-19 ruling) each pay
  the same 1-2 Hessians on top of their L-BFGS run, so the relative cost above applies per replicate; this is the
  place to watch, measured per class before merging.
- Kernels with a numerical Hessian in the finish (probit / logistic L-BFGS objectives, `objective_hessian_for_convergence()`
  central differences): the decrement itself is then accurate to ~1e-7 relative; 1e-6 SE is still attainable (probit
  measured at 1e-9 after Newton), but the plateau guard in item 2 is the safety net.

### What moves, and by how much

Every point estimate on an L-BFGS path moves to the MLE, by at most the dSE in the table: <= 0.01 SE at n = 50,
<= 0.025 SE at n = 500, <= 0.085 SE at n = 5000 (Gaussian LMM; 0.058 proportional odds, 0.066 Weibull frailty,
0.056 cond. logit GLMM), up to 0.25 SE in the stress cells. Newton-default classes (stereotype, Cox, ZOIB class path,
cond. Poisson, KK21 Weibull) move only where Newton fell back to L-BFGS (negbin / ZINB / frailty / clogit-GLMM rows above).

- **Wald tests and Wald CIs**: z moves by about dT (the treatment coefficient's shift in SE units; the SE itself moves by
  O(lambda^2), negligible). CI endpoints move by dT x SE. At n <= 500 this is <= 0.015 SE (p-value changes in the third
  significant digit at most near p = 0.05); at n = 5000 up to 0.085 SE for the LMM.
- **Likelihood-ratio tests and profile-likelihood CI inversion**: each fit's objective is too high by about
  lambda^2 / 2, so the LR statistic 2 (f_null - f_full) moves by lambda_null^2 - lambda_full^2: < 0.01 at n = 5000 and
  up to ~0.06 in the worst stress cell (0.25^2), with no controlled sign (a null fit stopped early inflates the
  statistic). Profile-CI endpoints move by roughly that amount / (2 z) SE, smaller than the Wald shift. The constrained
  refits that CI inversion and score tests run are fits on the same optimizer, so today each carries its own early
  stop; the fix makes the inverted CI a smooth function of the boundary value (now jagged at the 1e-3 to 1e-2 SE level
  at n >= 500, which can cost root-finder iterations and make bracketing slightly non-monotone).
- **Score (Rao) tests**: computed at the constrained null fit; an early stop leaves nuisance parameters off by up to
  lambda_0 SE, which contaminates the score in the tested direction by up to about lambda_0 in standardized units.
  Same size as the Wald shift.
- **Golden / parity tests**: tests that compare an L-BFGS-default class with an external engine (`glm.nb`, `polr`,
  `vglm`, `survreg`, `zeroinfl`, `glmer`, `clmm`, at tolerance 1e-3 to 1e-6) move closer to the reference and some
  tolerances can be tightened. Tests pinned to EDI's own earlier output (`tests/testthat/fixtures/*frozen*`, the
  calibration reference CSVs, tolerance 0 to 1e-8) will fail for every L-BFGS-default class with n large enough that
  the shift exceeds the tolerance: expect most of the negbin, ordinal (proportional odds, probit, cloglog, cauchit,
  adjacent category, continuation ratio), Weibull, ZIP/hurdle and KK GLMM/frailty/LMM fixtures to need re-pinning
  under DECISION-v1.1.0-TODO-321h, in one batch with the change.
- **Calibration / comprehensive tests**: estimates move by <= 0.025 SE at the campaign sizes (n <= 500 for most cells),
  far inside Monte Carlo error; no size or coverage verdict should change.

### Where I is not available or not PD

- Every kernel on the shared driver has an analytic Hessian or reaches one through `objective_hessian_for_convergence()`
  (central differences), so lambda is always computable; the Gaussian LMM export has only a score (the audit used a
  numerical Jacobian) but the in-kernel functor has a Hessian.
- Not PD at the returned point: boundary or weakly identified fits (variance -> 0 or the log-sigma cap; NB theta ->
  infinity; zero inflation -> 0; stereotype scores phi_k tied; dep-cens / ZOIB / stereotype at n = 50). The rule
  should give no verdict there (as now) but must not fall back to the 5%-of-|f| gradient test: the kernel either
  certifies a boundary optimum on its free subspace or the fit is not converged.
- The conditional-logit + GLMM kernel in KK matched data is the standing example: sigma heads for the cap, I is
  singular in (intercept, log sigma), and only the conditional-logit block is identified. Judging lambda on the
  identified block (as this audit did) is the right rule for it.


## 6. After the ruling (DECISION-v1.1.0-TODO-325, implemented 2026-12-15)

The scale-free rule (converged iff lambda <= convergence_tol = 1e-6 on the observed Hessian; flagged rounding plateau
<= 1e-4; no verdict, so not converged, where H is not positive definite) was measured with the same grid
(`full_after.R`; GLMM / frailty kernels L-BFGS only), against the build of 2026-12-15 17:04, whose
`_helper_functions_core.h` already carried the new driver at its default. Raw rows: `after/res_*.csv`; table:
`summ_after.R`. Two later driver refinements (a flat-within-rounding full Newton step that lowers the gradient is
accepted inside Newton too; the Newton plateau needs three full steps not below 0.9x the previous lambda) and the
kernel-level boundary certifications (negative binomial Poisson limit on the coefficient block; conditional logit +
GLMM at the log-sigma cap on the conditional-logit block) were added after that build and are not in these rows.

Worst max |theta - theta_hat| / SE per cell, before / after. "Total fit s" sums the fit times of the 24-48 fits per
row; the after runs shared 2 cores with three other jobs on a machine at load 40-55 (the before runs did not), so the
time column is not a like-for-like cost comparison (see the per-class timing below for that).

| kernel | alg | n=50 before/after | n=500 | n=5000 | stress | max dSE after (all cells) | non-converged before/after | total fit s before/after |
|---|---|---|---|---|---|---|---|---|
| adjcat | lbfgs | 6.4e-04 / 3.6e-08 | 1.2e-03 / 5.0e-07 | 3.0e-03 / 3.8e-08 | 1.8e-02 / 2.5e-07 | 5.0e-07 | 0 / 0 | 1.8 / 14.2 |
| adjcat | newton_raphson | 6.5e-12 / 6.5e-12 | 6.6e-08 / 6.6e-08 | 1.0e-07 / 1.0e-07 | 8.1e-08 / 8.1e-08 | 1.0e-07 | 0 / 0 | 1.6 / 15.4 |
| beta | lbfgs | 3.5e-13 / 3.5e-13 | 9.6e-13 / 9.6e-13 | 9.3e-12 / 9.3e-12 | 3.8e-09 / 3.8e-09 | 3.8e-09 | NA / NA | NA / NA |
| beta | newton_raphson | 3.3e-13 / 3.3e-13 | 9.3e-13 / 9.3e-13 | 1.0e-11 / 1.0e-11 | 7.5e-09 / 6.3e-06 | 6.3e-06 | 0 / 1 | 2.5 / 15.7 |
| clayton | lbfgs | 9.1e-05 / 1.2e-08 | 1.5e-04 / 1.8e-07 | 8.4e-04 / 1.3e-08 | 3.1e-03 / 5.8e-07 | 5.8e-07 | 0 / 0 | 0.9 / 4.2 |
| clayton | newton_raphson | 9.1e-05 / 6.5e-09 | 5.0e-04 / 1.1e-07 | 8.4e-04 / 1.3e-08 | 1.5e-06 / 1.5e-06 | 1.5e-06 | 0 / 0 | 2.1 / 8.3 |
| clogit_glmm | lbfgs | 4.9e-03 / 3.5e-03 | 4.5e-03 / 2.1e-07 | 5.6e-02 / 1.7e-04 | 1.8e-02 / 4.3e-04 | 3.5e-03 | NA / NA | NA / NA |
| contratio | lbfgs | 1.5e-04 / 7.2e-10 | 1.1e-03 / 2.0e-08 | 2.0e-03 / 1.1e-08 | 6.5e-03 / 1.1e-07 | 1.1e-07 | 0 / 0 | 0.7 / 8.1 |
| contratio | newton_raphson | 6.3e-11 / 6.3e-11 | 2.4e-10 / 2.4e-10 | 3.1e-11 / 3.1e-11 | 6.0e-11 / 6.0e-11 | 2.4e-10 | 0 / 0 | 0.9 / 11.3 |
| cox | lbfgs | 2.4e-05 / 5.9e-11 | 1.1e-05 / 1.6e-07 | 1.7e-06 / 1.3e-07 | 7.8e-07 / 7.8e-07 | 7.8e-07 | 0 / 0 | 0.4 / 2.0 |
| cox | newton_raphson | 3.7e-08 / 3.7e-08 | 1.1e-11 / 1.1e-11 | 2.5e-06 / 2.5e-06 | 4.6e-13 / 4.6e-13 | 2.5e-06 | 0 / 0 | 0.3 / 2.1 |
| cpoisson | default | 1.3e-11 / 1.3e-11 | 1.3e-13 / 1.3e-13 | 6.0e-13 / 6.0e-13 | 4.2e-12 / 4.2e-12 | 1.3e-11 | 0 / 0 | 0.1 / 0.2 |
| dep_cens | lbfgs | - / - | 5.2e-04 / 6.7e-08 | 2.0e-03 / 4.4e-07 | 4.1e-04 / 5.0e-08 | 4.4e-07 | 0 / 2 | 13.9 / 68.2 |
| dep_cens | newton_raphson | - / - | 9.8e-13 / 9.8e-13 | 3.4e-03 / 2.3e-07 | 7.9e-05 / 1.5e-09 | 2.3e-07 | 0 / 2 | 21.6 / 81.9 |
| gaussian_lmm | lbfgs | 5.0e-03 / 8.0e-08 | 1.2e-02 / 2.3e-07 | 8.5e-02 / 3.0e-10 | 2.5e-01 / 6.1e-08 | 2.3e-07 | 0 / 0 | 0.7 / 3.2 |
| hurdle_pois | lbfgs | 2.7e-04 / 1.0e-08 | 8.0e-04 / 2.5e-08 | 1.2e-03 / 4.0e-09 | 1.3e-01 / 3.4e-08 | 3.4e-08 | 0 / 0 | 1.4 / 7.4 |
| hurdle_pois | newton_raphson | 5.6e-10 / 5.6e-10 | 5.9e-09 / 5.9e-09 | 6.6e-08 / 6.6e-08 | 3.1e-08 / 3.1e-08 | 6.6e-08 | 0 / 0 | 0.7 / 3.1 |
| hurdle_pois_glmm | lbfgs | - / - | 3.7e-03 / 4.1e-07 | 6.3e-03 / 2.2e-07 | 7.8e-03 / 5.5e-07 | 5.5e-07 | 0 / 1 | 14.3 / 55.9 |
| logistic_glmm | lbfgs | 2.4e-04 / 7.8e-08 | 2.5e-03 / 1.7e-08 | 6.6e-03 / 4.3e-07 | 1.2e-02 / 8.8e-08 | 4.3e-07 | 0 / 0 | 27.7 / 336.8 |
| logistic_lbfgs | lbfgs | 3.6e-05 / 1.5e-10 | 2.8e-04 / 5.9e-10 | 5.7e-04 / 2.5e-09 | 1.1e-03 / 3.4e-09 | 3.4e-09 | 0 / 0 | 0.5 / 5.7 |
| logistic_lbfgs | newton_raphson | 6.2e-10 / 6.2e-10 | 3.0e-15 / 3.0e-15 | 4.7e-15 / 4.7e-15 | 1.9e-14 / 1.9e-14 | 6.2e-10 | 0 / 0 | 0.1 / 1.1 |
| ls_aft | default | 1.7e-10 / 1.7e-10 | 2.5e-15 / 2.5e-15 | 7.3e-15 / 7.3e-15 | 2.0e-14 / 2.0e-14 | 1.7e-10 | 0 / 0 | 0.7 / 1.4 |
| negbin | lbfgs | 9.7e-03 / 6.0e-10 | 4.9e-03 / 2.9e-07 | 1.6e-03 / 2.9e-08 | 2.7e-02 / 3.6e-12 | 2.9e-07 | 0 / 0 | 0.4 / 3.4 |
| negbin | newton_raphson | 2.5e-08 / 2.5e-08 | 2.9e-08 / 2.9e-08 | 3.1e-13 / 3.1e-13 | 2.7e-02 / 3.6e-12 | 2.9e-08 | 0 / 0 | 2.1 / 7.5 |
| ord_cauchit | lbfgs | 2.1e-03 / 2.2e-07 | 1.2e-02 / 8.2e-11 | 5.9e-03 / 3.0e-07 | 9.9e-03 / 3.5e-13 | 3.0e-07 | 0 / 0 | 0.7 / 10.1 |
| ord_cauchit | newton_raphson | 6.9e-10 / 6.9e-10 | 3.2e-07 / 3.2e-07 | 1.2e-06 / 1.2e-06 | 2.3e-06 / 1.0e-06 | 1.2e-06 | 0 / 0 | 1.0 / 16.8 |
| ord_cloglog | lbfgs | 6.1e-04 / 9.4e-08 | 1.6e-03 / 1.6e-07 | 2.0e-02 / 6.0e-07 | 2.8e-02 / 6.5e-14 | 6.0e-07 | 0 / 0 | 0.7 / 8.9 |
| ord_cloglog | newton_raphson | 3.3e-08 / 3.3e-08 | 5.3e-11 / 5.3e-11 | 1.4e-11 / 1.4e-11 | 5.6e-11 / 5.6e-11 | 3.3e-08 | 0 / 0 | 0.9 / 8.2 |
| ord_probit | lbfgs | 1.3e-03 / 3.0e-09 | 2.1e-03 / 4.3e-08 | 1.6e-03 / 3.3e-08 | 4.3e-03 / 4.8e-08 | 4.8e-08 | 0 / 0 | 0.5 / 6.5 |
| ord_probit | newton_raphson | 1.1e-09 / 1.1e-09 | 1.0e-10 / 1.0e-10 | 7.1e-11 / 7.1e-11 | 2.7e-10 / 2.7e-10 | 1.1e-09 | 0 / 0 | 0.7 / 7.3 |
| ordinal_clmm | lbfgs | 2.6e+02 / 2.6e+02 | 8.9e-10 / 4.5e-07 | 6.5e-08 / 2.6e-07 | 1.3e-08 / 7.0e-09 | 2.6e+02 | 0 / 0 | 190.9 / 328.1 |
| ordinal_glmm | lbfgs | 1.1e-07 / 1.0e-07 | 2.8e-09 / 6.3e-09 | 2.5e-08 / 1.6e-09 | 9.5e-08 / 3.0e-08 | 1.0e-07 | 0 / 0 | 181.3 / 695.7 |
| poisson_glmm | lbfgs | 6.6e-04 / 7.3e-09 | 2.8e-04 / 3.5e-07 | 1.7e-03 / 4.6e-07 | 1.9e-02 / 2.2e-08 | 4.6e-07 | 0 / 0 | 60.1 / 233.5 |
| poisson_nr | lbfgs | 2.1e-05 / 1.4e-07 | 1.9e-04 / 9.3e-10 | 2.8e-03 / 2.4e-08 | 8.2e-02 / 3.5e-07 | 3.5e-07 | 0 / 0 | 0.1 / 1.0 |
| poisson_nr | newton_raphson | 5.6e-08 / 5.6e-08 | 1.5e-07 / 1.5e-07 | 9.7e-08 / 9.7e-08 | 5.0e-07 / 5.0e-07 | 5.0e-07 | 0 / 0 | 0.1 / 1.6 |
| probit_lbfgs | lbfgs | 1.1e-04 / 3.7e-07 | 1.6e-04 / 6.3e-07 | 4.4e-04 / 2.7e-07 | 1.2e-03 / 4.5e-08 | 6.3e-07 | 0 / 0 | 0.4 / 5.3 |
| probit_lbfgs | newton_raphson | 1.2e-09 / 1.2e-09 | 2.3e-09 / 2.3e-09 | 1.9e-10 / 1.9e-10 | 1.6e-09 / 1.6e-09 | 2.3e-09 | 0 / 0 | 0.2 / 1.7 |
| propodds | lbfgs | 1.4e-03 / 1.7e-07 | 1.7e-02 / 2.4e-08 | 5.8e-02 / 1.7e-07 | 3.7e-02 / 7.6e-09 | 1.7e-07 | 0 / 0 | 0.6 / 6.9 |
| propodds | newton_raphson | 2.7e-10 / 2.7e-10 | 2.0e-09 / 2.0e-09 | 1.2e-09 / 1.2e-09 | 6.8e-10 / 6.8e-10 | 2.0e-09 | 0 / 0 | 0.8 / 9.3 |
| stereotype | lbfgs | - / - | - / - | 1.1e-02 / 1.1e-09 | 9.5e-03 / 6.8e-07 | 6.8e-07 | 0 / 0 | 5.1 / 32.3 |
| stereotype | newton_raphson | - / - | - / - | 9.0e-08 / 9.0e-08 | 3.3e-06 / 3.3e-06 | 3.3e-06 | 0 / 0 | 9.7 / 51.9 |
| strat_cox | lbfgs | 2.4e-05 / 5.9e-11 | 1.3e-05 / 7.2e-13 | 5.6e-06 / 1.8e-07 | 8.2e-07 / 6.7e-07 | 6.7e-07 | 0 / 0 | 0.5 / 4.6 |
| strat_cox | newton_raphson | 3.7e-08 / 3.7e-08 | 1.7e-11 / 1.7e-11 | 1.1e-06 / 1.1e-06 | 9.6e-11 / 9.6e-11 | 1.1e-06 | 0 / 0 | 0.4 / 3.0 |
| trunc_negbin | lbfgs | 2.0e-04 / 1.3e-08 | 6.1e-04 / 4.0e-08 | 1.7e-03 / 1.1e-07 | 1.2e-02 / 7.7e-07 | 7.7e-07 | 0 / 0 | 7.3 / 41.5 |
| trunc_negbin | newton_raphson | 1.3e-05 / 1.7e-10 | 1.6e-08 / 1.6e-08 | 1.9e-06 / 1.9e-06 | 4.6e-08 / 4.6e-08 | 1.9e-06 | 0 / 0 | 7.8 / 35.6 |
| weibull | lbfgs | 5.7e-05 / 1.1e-09 | 5.8e-04 / 1.3e-08 | 2.8e-04 / 4.3e-09 | 1.6e-03 / 1.2e-08 | 1.3e-08 | 0 / 0 | 0.2 / 2.0 |
| weibull | newton_raphson | 5.9e-08 / 5.9e-08 | 8.7e-11 / 8.7e-11 | 2.9e-11 / 2.9e-11 | 3.0e-06 / 2.7e-06 | 2.7e-06 | 0 / 0 | 0.3 / 3.3 |
| weibull_frailty | lbfgs | 7.2e-04 / 8.2e-08 | 2.5e-02 / 1.5e-10 | 6.6e-02 / 1.5e-10 | 6.9e-02 / 5.7e-07 | 5.7e-07 | 0 / 0 | 6.9 / 33.6 |
| weibull_general | lbfgs | 6.7e-05 / 8.7e-10 | 2.7e-04 / 4.0e-09 | 1.1e-04 / 1.4e-10 | 2.5e-03 / 4.7e-08 | 4.7e-08 | 0 / 0 | 0.2 / 2.4 |
| weibull_general | newton_raphson | 3.6e-09 / 3.6e-09 | 7.5e-08 / 7.5e-08 | 2.8e-08 / 2.8e-08 | 2.7e-06 / 1.3e-06 | 1.3e-06 | 0 / 0 | 0.4 / 4.0 |
| zinb | lbfgs | - / - | 1.5e-03 / 5.5e-07 | 5.9e-03 / 7.3e-09 | 1.3e-02 / 1.5e-08 | 5.5e-07 | 0 / 0 | 1.7 / 6.9 |
| zinb | newton_raphson | 7.2e-06 / - | 2.8e-04 / 2.7e-08 | 4.9e-03 / 2.4e-08 | 1.3e-02 / 1.5e-08 | 2.7e-08 | 0 / 0 | 3.6 / 12.7 |
| zip | lbfgs | 2.9e-04 / 8.9e-09 | 8.3e-04 / 2.9e-08 | 2.2e-03 / 4.5e-08 | 9.7e-02 / 2.6e-10 | 4.5e-08 | 0 / 0 | 1.1 / 8.5 |
| zip | newton_raphson | 2.0e-11 / 2.0e-11 | 2.4e-10 / 2.4e-10 | 4.0e-13 / 4.0e-13 | 4.2e-08 / 4.2e-08 | 4.2e-08 | 0 / 0 | 0.8 / 3.9 |
| zoib | lbfgs | - / - | 4.6e-03 / 5.0e-07 | 1.8e-05 / 2.9e-06 | 1.8e-02 / 5.6e-07 | 2.9e-06 | 0 / 0 | 7.2 / 48.5 |
| zoib | newton_raphson | - / - | 3.7e-09 / 3.7e-09 | 6.1e-08 / 6.1e-08 | 9.0e-05 / 9.0e-05 | 9.0e-05 | 0 / 1 | 2.6 / 28.0 |

Every L-BFGS row except the conditional logit + GLMM is now <= 7.7e-7 SE (target <= ~1e-5 met); Newton rows are
unchanged where Newton converged itself (the step-size exit already ended at 1e-6 SE or better) and now also <= 1e-6
where it used to fall back to L-BFGS (negative binomial stress 2.7e-2 -> 3.6e-12; Weibull frailty Newton not rerun).

Fits no longer reported converged (all were non-PD or boundary cases the audit listed in section 3, plus one new
class of case):

- dep-cens transform n = 50 seeds 1 and 3 (information not PD; both algorithms), hurdle-Poisson GLMM n = 50 seed 2
  (lambda 0.13, not PD at the point): expected under the ruling.
- ZOIB Newton, stress seed 1: lambda 1.25e-4, just above the 1e-4 plateau bound (before: the same point, reported
  converged). Beta Newton, stress seed 2: lambda 8.9e-6 (its own polish could not take the last step); both should be
  rechecked with the Newton flat-step refinement, which was added for exactly this case.
- Conditional logit + GLMM, 9 of 12 cells: in KK matched data log sigma sits at the max_abs_log_sigma cap, the full
  information is singular, and the shared rule gives no verdict. Fixed in `fast_clogit_plus_glmm.cpp` (block
  certification on the conditional-logit block, the audit's own measurement rule); re-measurement:
  `after/res_clogit_glmm_blockfix.csv` (see v1.1.0-TODO-325 progress).

## Files

`R/package_metadata/audits/shared_optimizer_stopping_rule_audit_files/`: `load.R` (load_all, compile = FALSE),
`harness.R` (measurement), `kernels.R` (data generators and kernel adapters), `full.R` (the n / stress grid; one
argument selects kernels), `tolsweep.R`, `summ.R`, and the outputs `all_results.csv` (768 fits) and `tolsweep.csv`; after the ruling: `full_after.R`, `summ_after.R`, `after/res_*.csv`.
Run from the repo root as `taskset -c 0,1 nice Rscript R/package_metadata/audits/shared_optimizer_stopping_rule_audit_files/full.R`.
The full grid took about 2.5 core-hours (the GLMM / frailty Newton fits at n = 20,000 dominate).
