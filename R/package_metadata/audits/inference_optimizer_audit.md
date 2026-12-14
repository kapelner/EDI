# Numerical optimization in the 88 public inference classes

Audit of 2026-12-14. Read-only code audit, done by five parallel read-only agents (one per response family) and spot-checked by hand
(rows marked ✔ were re-read in the source). Nothing was compiled or run, so claims about runtime behaviour (e.g. "returns
NA") are inferred from code. The 88 classes are the exports minus the 14 legacy IVWC classes, `InferenceSuite` and
`InferenceRandCustom`. Related work: v1.1.0-TODO-3 (solver diagnostics), `optimizer_diagnostics_report.md`.

## Summary

| What the point estimate needs | Classes |
|---|---|
| Closed form (no optimizer) | 24 |
| Root-finding only (`uniroot` inside `fisher.test`) | 1 |
| Linear programming (`quantreg::rq`) | 4 |
| Iterative optimizer / estimating-equation solver | 59 |

Of the 59 iterative classes:

- **24 honour `optimization_alg`.** Switching between `"lbfgs"` and `"newton_raphson"` changes the fit.
- **3 honour it on some paths only**: HurdleNegBin, GLMMWeibullFrailtyLoggammaOneLik and IncidKKModifiedPoisson.
- **28 ignore it.** The public `$set_optimization_alg()` setter still validates and stores the value, clears the cache and changes
  the unified-API state key, but no kernel reads it.
- **4 GEE classes** have no algorithm choice, so the option means nothing for them.

### How the option is wired

- **Validation.** `$set_optimization_alg()` (`inference_all_abstract.R:783`) validates through `.normalize_optimizer_algorithm()`
  (`helper_glm_fit.R:134`). Valid values are `"lbfgs"` and `"newton_raphson"`, plus `"irls"` when `allow_irls = TRUE`.
- **Per-class defaults.** These come from `get_optimization_dispatch_policy()` (`globals.R:1220`): `"newton_raphson"` unless a regex override
  matches.
- **The policy is only read when a class calls the setter.** `Inference$initialize` never does, so `private$optimization_alg`
  stays `NULL` (`inference_all_abstract.R:1157`) and the kernel's own default runs. Only about 12 constructors call it.
- **KK classes bypass the policy.** `init_kk_passthrough()` / `init_kk_glmm_shared()` set `"lbfgs"` whenever the
  value is still `NULL` ✔.
- **"newton_raphson" means different things in different kernels.**
  - In `optimize_fixed_likelihood()` (`src/_helper_functions_core.h:2015`) it means damped Newton with an L-BFGS fallback
    (`optimize_likelihood_newton_then_lbfgs`), never pure Newton.
  - In the logistic and probit kernels, anything other than `"lbfgs"` runs IRLS / Fisher scoring.
  - Only the Poisson kernel has a separate Newton path.

## Table

Abbreviations:

- **NR→LBFGS**: damped Newton with L-BFGS fallback.
- **IRLS**: iteratively reweighted least squares / Fisher scoring.
- **GH*k***: *k*-node Gauss–Hermite quadrature.
- **honoured / ignored**: whether `optimization_alg` reaches the kernel.
- **R fallback**: the `use_rcpp = FALSE` or failure path.

### Continuous and all-response (13)

| Class | Optimizes? | Default algorithm (kernel) | Alternatives, `optimization_alg` | Notes |
|---|---|---|---|---|
| AllSimpleAverageDiff | no | — | — | |
| AllSimpleMeanDiffPooledVar | no | — | — | |
| AllSimpleWilcox | no (Hodges–Lehmann median) | — | — | asymptotic CI calls `wilcox.test(conf.int=TRUE)` (uniroot) |
| BaiAdjustedTKK14 / TKK21 | no (estimate) | — | `convex_flag` | variance pairs come from `nbpMatching::nonbimatch` (combinatorial matching); with `convex_flag` the estimate depends on it too |
| ContinKKGLMM | yes | L-BFGS, `fast_gaussian_lmm_cpp` (policy) | NR→LBFGS, **honoured**; `use_gls_fast_path`; R fallback glmmTMB | no glmmTMB rescue on C++ failure (v1.1.0-TODO-304); null fits two-start (v1.1.0-TODO-167) |
| ContinKKOLSOneLik | no (`lm.fit`) | — | — | |
| ContinKKQuantileRegrOneLik | LP | `quantreg::rq` "br" simplex | `tau` | |
| ContinKKRobustRegrOneLik | yes | IRLS bisquare, `fast_robust_regression_cpp` | `method` "MM"/"M" (Huber), `maxit`, `acc`, `start_with_ols`; R fallback `MASS::rlm`; ignored | see finding 1; MASS MM→M fallback is sticky for the object |
| ContinLin | no (`lm.fit`) | — | `harden` | |
| ContinOLS | no (LDLT → QR) | — | `harden` | |
| ContinQuantileRegr | LP | `rq` "br" simplex | `tau` | |
| ContinRobustRegr | yes | IRLS bisquare, `fast_robust_regression_cpp` (maxit 50) | `method`; R fallback `MASS::rlm`; ignored | no `maxit`/`acc` exposed; no non-convergence check found (unlike the KK sibling) |

### Count and proportion (20)

| Class | Optimizes? | Default algorithm (kernel) | Alternatives, `optimization_alg` | Notes |
|---|---|---|---|---|
| CountHurdleNegBin | yes | L-BFGS count part + L-BFGS logistic hurdle, `fast_hurdle_negbin_cpp` | not a constructor arg; setter reaches only the LR/score null refits | chain L-BFGS → NR → extra starts; Bayesian bootstrap via glmmTMB |
| CountHurdlePoisson | yes | NR→LBFGS, `fast_zero_augmented_poisson_cpp` | **honoured**; R fallback glmmTMB | falls back to fitting the two parts separately |
| CountKKCondPoissonOneLik | yes | Newton / Fisher scoring, `fast_cpoisson_combined_with_var_cpp` (no algorithm arg) | ignored (its policy entry `lbfgs` is dead) | Bayesian bootstrap used `stats::optim` BFGS; **fixed 2026-12-15**: native weighted refit (see Addendum) |
| CountKKGLMM | yes | NR→LBFGS, `fast_poisson_glmm_cpp` GH60 (policy) | **honoured**; R fallback glmmTMB | multistart over log σ; **accepts `"irls"` but the kernel rejects it** ✔ (finding 3) |
| CountKKHurdlePoissonOneLik | yes | **`stats::optim(method="BFGS")`** in R | ignored ✔: `if (alg == "newton_raphson") "BFGS" else "BFGS"` (`inference_count_KK_cond_poisson.R:1276`) | `use_rcpp` only checks that glmmTMB is installed |
| CountNegBin | yes | L-BFGS, `fast_neg_bin_cpp` (policy) | **honoured** | weighted-bootstrap refit always L-BFGS |
| CountPoisson | yes | IRLS + step-halving, `fast_poisson_regression_cpp` | ignored (policy `irls` entry dead; IRLS is the kernel default) | |
| CountPoissonKKGEE | yes | GEE Fisher scoring + moment α, `gee_pairs_singletons_cpp` | R fallback `geepack::geeglm`; n/a | |
| CountQuasiPoisson | yes | IRLS | ignored (policy dead) | |
| CountRobustPoisson | yes | IRLS | ignored (policy dead) | |
| CountZeroInflatedNegBin | yes | NR→LBFGS, `fast_zinb_cpp` | **honoured**; R fallback glmmTMB | ZIP-reduced fallback; cold L-BFGS re-check |
| CountZeroInflatedPoisson | yes | NR→LBFGS | **honoured**; R fallback glmmTMB | multistart candidates always use L-BFGS |
| PropBetaRegr | yes | L-BFGS, `fast_beta_regression_cpp` (policy) | **honoured** | |
| PropFractionalLogit | yes | IRLS, `fast_logistic_regression_cpp` | ignored (policy dead); `harden=FALSE` estimate-only uses `glm.fit` | |
| PropGCompMeanDiff | yes | IRLS (logistic) then closed-form standardisation | ignored (policy dead) | |
| PropKKGEE | yes | GEE Fisher scoring | R fallback geepack; n/a | |
| PropKKGLMM | yes | L-BFGS, `fast_clogit_plus_glmm_cpp` GH20 | **honoured** | single start |
| PropKKQuantileRegrOneLik | LP | `rq` "br" simplex | `tau` | |
| PropQuantileRegr | LP | `rq` **"fn"** (Frisch–Newton interior point) | `tau` | roxygen says "br" (finding 9) |
| PropZeroOneInflatedBetaRegr | yes | L-BFGS, `fast_zero_one_inflated_beta_cpp` | ignored (never passed) | |

### Incidence (23)

| Class | Optimizes? | Default algorithm (kernel) | Alternatives, `optimization_alg` | Notes |
|---|---|---|---|---|
| IncidBinomialIdentityRiskDiff | yes | bounded IRLS + line search + Newton/KKT check, `fit_constrained_binomial_cpp_impl` | ignored (no algorithm arg) | warm/cold/feasible-start retries |
| IncidCMH | no | — | `se_est_num_vectors` (Monte Carlo SE) | |
| IncidExactBinomial | no | — | — | Clopper–Pearson CI |
| IncidExactFisher | root-finding | uniroot inside `fisher.test` / `mantelhaen.test` (conditional MLE and CI) | — | |
| IncidExactZhang | no (estimate) | — | `combination_method` | CI: bisection, started from a point found by `stats::optimize` + a grid |
| IncidExtendedRobins | no | — | — | |
| IncidGCompRiskDiff / RiskRatio | yes | IRLS logistic | ignored | covariate-drop loop |
| IncidKKCondLogitGLMMOneLik | yes | **`stats::glm.fit` IRLS** in R ✔ | constructor arg accepted, ignored (policy `lbfgs` dead) | same stacked likelihood as KKCondLogitOneLik, which uses C++ L-BFGS (finding 4) |
| IncidKKCondLogitOneLik | yes | L-BFGS, `fast_logistic_regression_with_var_fit` (KK default) | setter **honoured** ("newton_raphson" runs IRLS) | QR walk + solver diagnostics (v1.1.0-TODO-3) |
| IncidKKGCompRiskDiff / RiskRatio | yes | IRLS logistic | ignored | |
| IncidKKGEE | yes | GEE Fisher scoring | R fallback geepack; n/a | |
| IncidKKModifiedPoisson | yes | IRLS (point fit); **L-BFGS for bootstrap refits** ✔ | setter only reaches the bootstrap | finding 5 |
| IncidKKNewcombeRiskDiff | no | — | — | p-value by bisection |
| IncidLogBinomial | yes | bounded IRLS + KKT, log link | ignored | no logbin/glm fallback |
| IncidLogRegr | yes | IRLS (policy) | "irls" / "lbfgs" / "newton_raphson" (= IRLS), **honoured** | |
| IncidMiettinenNurminenRiskDiff | no (estimate) | — | — | constrained MLE by 60-step bisection (a closed-form cubic exists); CI by bisection |
| IncidModifiedPoisson | yes | IRLS | ignored (policy dead) | parametric bootstrap draws `rpois` for a binary outcome |
| IncidNewcombeRiskDiff | no | — | — | p-value by `uniroot` |
| IncidProbitRegr | yes | IRLS (policy) | "lbfgs" **honoured**; "newton_raphson" runs the same IRLS | |
| IncidRiskDiff | no (OLS) | — | — | |
| IncidWald | no | — | — | |

### Ordinal (19)

The shared path `ordinal_fit_scaled()` runs L-BFGS (tol 1e-14) when the value is NULL or `"lbfgs"`. With `"newton_raphson"` it runs NR→LBFGS
and then an R-side L-BFGS refit if that fails. None of the 19 constructors takes `optimization_alg`.

| Class | Optimizes? | Default algorithm (kernel) | Alternatives, `optimization_alg` | Notes |
|---|---|---|---|---|
| OrdinalAdjCatLogitRegr | yes | L-BFGS, `fast_adjacent_category_logit_cpp` | setter **honoured** | single-start null refit |
| OrdinalCauchitRegr | yes | L-BFGS | **honoured** | single-start null |
| OrdinalCloglogRegr | yes | L-BFGS + 4-start full multistart | **honoured** | 2-start null |
| OrdinalContRatioRegr | yes | L-BFGS | **honoured** | 2-start null |
| OrdinalGCompMeanDiff | yes | L-BFGS (PO kernel) then closed form | **honoured** (no policy entry, so an argument-less setter call gives NR) | |
| OrdinalJonckheereTerpstraTest | no | — | — | exact p by enumeration |
| OrdinalKKCLMM, KKCLMMProbit, KKCLMMCauchit, KKCLMMCloglog | yes | L-BFGS multistart on GH20 → refit at GH60 → L-BFGS polish → Newton polish, `fast_ordinal_clmm_cpp` | ignored; R fallback `ordinal::clmm` (then `clm`) | Newton retry hard-coded |
| OrdinalKKCondAdjCatLogitRegr | yes | L-BFGS conditional logit, `fast_logistic_regression_with_var_fit` | ignored (`clogit_helper` never passes it) | QR walk + solver diagnostics |
| OrdinalKKGEE | yes | `multgee::ordLORgee` (Fisher scoring, unverified) | n/a | |
| OrdinalKKGLMM | yes | L-BFGS multistart + polish, `fast_ordinal_glmm_cpp` **GH20** | **honoured**; R fallback `clmm` nAGQ 20 | KKCLMM uses GH60 (v1.0.6-TODO-13); GH20 was shown to miss the MLE at σ≈2 |
| OrdinalOrderedProbitRegr | yes | L-BFGS | **honoured** | |
| OrdinalPairedSignTest | no | — | — | |
| OrdinalPartialProportionalOddsRegr | yes | L-BFGS PO kernel if `nonparallel` is empty; else `VGAM::vglm` → `clm(nominal)` → `polr` | honoured on the fast path only | |
| OrdinalPropOddsRegr | yes | L-BFGS, `fast_ordinal_regression_cpp` | **honoured** | |
| OrdinalRidit | no | — | — | |
| OrdinalStereotypeLogitRegr | yes | NR→LBFGS (kernel default), deterministic multistart, `fast_stereotype_logit_cpp` | ignored | multistart null refit |

### Survival (13)

The Cox kernel `cox_fit` (`src/fast_coxph_regression.cpp:564`) has its own Newton–Raphson (at most 10 step-halvings) or
`cox_lbfgs`. It handles ties by Breslow only.

| Class | Optimizes? | Default algorithm (kernel) | Alternatives, `optimization_alg` | Notes |
|---|---|---|---|---|
| SurvivalCoxPHRegr | yes | C++ Newton–Raphson (hard-coded), Breslow | ignored; R fallback `survival::coxph`; interval censoring → `icenReg::ic_sp` | null refits use `survival::coxph.fit`, not C++ (finding 7) |
| SurvivalDepCensTransformRegr | yes | L-BFGS, `fast_dep_cens_transform_optim_cpp`, up to 8 starts | ignored | `stats::optim` BFGS only for the feasibility pre-check |
| SurvivalGehanWilcox | no | — | — | interval censoring → `interval::ictest` (NPMLE) |
| SurvivalGLMMWeibullFrailtyLoggammaOneLik | yes | L-BFGS (3 starts), `fast_clayton_weibull_aft_optim_cpp` | the point fit ignores it, refits honour it | fallback `stats::optim` BFGS → Nelder–Mead (finding 6) |
| SurvivalGLMMWeibullFrailtyNormalOneLik | yes | L-BFGS on a GH20 marginal likelihood, `fast_weibull_frailty_cpp` (policy) | **honoured** | |
| SurvivalKKLWACoxPHOneLik | yes | L-BFGS (KK default, not the policy) | setter **honoured** | cluster-robust SE |
| SurvivalKKStratCoxPHOneLik | yes | L-BFGS (KK default) | setter **honoured** | |
| SurvivalKKWeibullMarginal | yes | L-BFGS + Newton polish, `fast_weibull_regression_cpp` | ignored; fallback `survreg` | |
| SurvivalKMDiff | no | — | — | interval censoring → Turnbull (`interval::icfit`) |
| SurvivalLogRank | no | — | — | interval censoring → `interval::ictest` |
| SurvivalRestrictedMeanDiff | no | — | `tau` | interval censoring → Turnbull |
| SurvivalStratCoxPHRegr | yes | C++ Newton–Raphson (hard-coded) ✔ | constructor default `"lbfgs"` is stored and **ignored** | `get_optimization_alg()` reports the wrong algorithm (finding 2) |
| SurvivalWeibullRegr | yes | L-BFGS + Newton polish (policy) | **honoured** on all censoring types | |

## Findings, most important first

1. ✔ **The C++ `"MM"` robust regression is not MM-estimation.**
   - `fast_robust_regression_cpp` runs bisquare IRLS from a least-squares start, with the scale fixed at the MAD of the
     starting residuals. There is no LQS or S-estimator start, so it is not high-breakdown.
   - `MASS::rlm(method = "MM")`, the `use_rcpp = FALSE` path, does use an S-start.
   - So under the same label, ContinRobustRegr and ContinKKRobustRegrOneLik compute a different estimator depending on `use_rcpp`.
2. ✔ **SurvivalStratCoxPHRegr reports the wrong algorithm.**
   - Its constructor default is `"lbfgs"`, but every fit hard-codes `"newton_raphson"` (`inference_survival_strat_cox.R:732,756,929`).
   - So `get_optimization_alg()` says L-BFGS while the fits run Newton–Raphson.
   - Its policy entry never takes effect.
3. ✔ **CountKKGLMM accepts `"irls"` but its kernel rejects it.**
   - The constructor calls `set_optimization_alg(..., allow_irls = TRUE)` (`inference_count_KK_combined.R:140`).
   - The C++ normalizer throws on `"irls"`, so each fit would be marked nonestimable (from reading the code; not run).
4. ✔ **Two classes fit the same likelihood with different solvers.**
   - IncidKKCondLogitGLMMOneLik fits with R `glm.fit` (IRLS) and ignores its own `optimization_alg`.
   - IncidKKCondLogitOneLik fits the same stacked likelihood with C++ L-BFGS.
5. **Different optimizers inside one class:**
   - IncidKKModifiedPoisson: IRLS for the point fit, but L-BFGS for bootstrap refits ✔ (`private$optimization_alg %||% "irls"` sees the KK
     default `"lbfgs"`).
   - GLMMWeibullFrailtyLoggammaOneLik: the point fit always uses L-BFGS, while its null and bootstrap refits honour the setting.
   - HurdleNegBin: the reverse; the setting reaches only the null refits.
6. **Base-R optimizers still in use:**
   - **As the point estimate:**
     - CountKKHurdlePoissonOneLik: `stats::optim` BFGS ✔.
     - IncidKKCondLogitGLMMOneLik: `glm.fit`.
   - **As fallbacks:**
     - LoggammaOneLik: BFGS → Nelder–Mead.
     - DepCens: BFGS, for the feasibility check only.
   - **In Bayesian-bootstrap refits:**
     - CountKKCondPoissonOneLik: BFGS. **Fixed 2026-12-15** (see Addendum).
     - The ordinal `polr` surrogates (see 8).
     - The four zero-augmented count classes: glmmTMB, used even when `use_rcpp = TRUE`.
   - **Dead code:** `.fit_dep_cens_transform_model` (`helper_survival_fits.R:118`) has no callers.
7. **Null refits for score/LR tests can use a different solver from the full fit.**
   - CoxPHRegr and StratCoxPHRegr: the full fit is C++ Newton, the null refits use `survival::coxph.fit` with an offset.
   - Ordinal null refits differ in robustness:
     - single start: PropOdds, Probit, Cauchit, AdjCat;
     - several starts: Cloglog, ContRatio, Stereotype.
8. ✔ **Some Bayesian-bootstrap refits fit a different model.**
   - OrdinalAdjCatLogitRegr, OrdinalStereotypeLogitRegr and OrdinalKKCondAdjCatLogitRegr weight-refit a proportional-odds `MASS::polr`
     surrogate (`weighted_ordinal_bootstrap_surrogate_fit`, `globals.R:180`), not their own model.
   - Cauchit, Cloglog and Probit use `polr` with the matching link.
9. **Policy table drift.**
   - About 12 entries do nothing:
     - The five `irls` entries: Poisson, QuasiPoisson, RobustPoisson, FractionalLogit, PropGComp.
     - IncidModifiedPoisson.
     - KKCondPoissonOneLik, KKHurdlePoissonOneLik and IncidKKCondLogitGLMMOneLik (their kernels ignore the value).
     - LoggammaOneLik and StratCoxPH.
   - The six ordinal `lbfgs` entries only match the kernel default by coincidence: nothing reads them at construction.
   - So the `tune_EDI_for_this_machine` optimizer axis measures nothing for those classes.
   - Docs disagree with code: PropQuantileRegr's roxygen says "br" but the code uses "fn"; StratCoxPH's roxygen says "survival::coxph.fit",
     which is only its fallback.
10. **The setter is a silent no-op on 28 of the 59 iterative classes, plus the 4 GEE classes.** It still clears the cache and changes the unified-API
    state key (`unified_api_verbs.R:515`), so results look recomputed when nothing changed.

## Not verified

- Internals of external solvers: multgee, glmmTMB's control list, `icenReg::ic_sp`, `interval::icfit`.
- Whether the GEE kernel step-halves.
- Whether the parallel stereotype distribution kernel (hard-codes `"lbfgs"`) is called from R.
- Runtime confirmation of finding 3.

## Addendum 2026-12-15: CountKKCondPoissonOneLik weighted refit

The table row and finding 6 named this site but gave no location, so it was not picked up as a work item.

- **Where.** `compute_weighted_combined_estimate()` in `R/EDI/R/inference_count_KK_cond_poisson.R` (the Bayesian-bootstrap
  refit, reached from `compute_estimate_with_bootstrap_weights()` when the weights are not constant). It ran
  `stats::optim(method = "BFGS", maxit = 300, reltol = 1e-8)` over the R closures `private$weighted_cpoisson_neg_loglik` /
  `private$weighted_cpoisson_score`, and ignored optim's convergence code.
- **Objective.** Each matched pair's conditional-binomial term is weighted by the mean of its two rows' (max-normalised)
  bootstrap weights; each reservoir row's Poisson term by its own weight.
- **Fix.** `fast_cpoisson_combined_with_var_cpp()` (`src/fast_cpoisson_combined.cpp`) takes a trailing optional `weights`
  (pair weights then reservoir weights; `NULL` = unweighted, bit-identical to before). A weighted fit runs
  `fast_cpoisson_combined_weighted_internal()`, which minimises the weighted objective with the shared
  `optimize_fixed_likelihood()` (damped Newton on the weighted Fisher information, then L-BFGS). The class keeps the
  `get_fit_warm_start_for_length()` / `set_fit_warm_start()` warm start. A failed or non-converged native fit is NA with
  reason `kk_cpoisson_weighted_fit_failed`; no other engine is tried. The R closures were deleted.
- **Test.** `R/package_tests/testthat_bulk/test-kk-cond-poisson-onelik-weighted-bootstrap-refit-native.R` (golden against
  optim on a verbatim copy of the old objective, integer-weight replication, unweighted identity).


## Addendum 2026-12-15: IncidKKCondLogitIVWC Bayesian-bootstrap refit (last `stats::glm.fit` in package code)

Not in the table above: IncidKKCondLogitIVWC is one of the 14 legacy IVWC classes.

- **Where.** `compute_weighted_estimate_ivwc()` in `R/EDI/R/inference_incidence_KK_cond_logit.R`. Its local
  `weighted_logit()` fitted the discordant-pair conditional logit (pair weights) and the reservoir logistic fit (subject
  weights) with `stats::glm.fit(weights =, family = quasibinomial())`. It took the variance as `chol2inv()` of the QR R
  factor (no dispersion) and pooled the two parts by inverse variance.
- **Fix.** `fast_logistic_regression_weighted_cpp(tol = 1e-10)` on the positive-weight rows. `edi_classify_fit(require_variance =
  TRUE)` decides convergence and conditioning and gives the inverse-information variance. A part whose positive-weight rows
  are separated (`edi_binary_data_separated()`) is rejected before the fit. A failed part is `NULL`, so
  `kk_ivwc_pool_halves()` pools what is left. No other engine is tried, and no kernel changed.
- **Behaviour change.** glm.fit reported `converged = TRUE` on separated parts, at coefficients of 10-40 or more with
  variances up to 1e15, and the old code pooled them. Once in a while it also "converged" to |coef| ~ 1e14 on a part that
  was not separated (IRLS divergence). The native path rejects both. In a 2 x 500-draw stress test (KK14, n = 40 and 100),
  the old code pooled such a fit in 300 of the 500 n = 40 draws and in 62 of the 500 n = 100 draws (60 separated, 2
  diverged). Of those draws, 100 at n = 40 are now NA, because both parts were separated. On draws where both engines
  accept both parts, the pooled estimates differ by at most 7e-4 (n = 40) and 3e-4 (n = 100). That gap is glm.fit's
  variance, which it takes at the next-to-last iterate (up to 1.6e-3 relative off the exact inverse information); the
  native coefficients agree with an exact Newton reference to about 2e-8.
- **Test.** `R/package_tests/testthat_bulk/test-kk-cond-logit-ivwc-bayesian-bootstrap-native-weighted-logit-matches-glm-fit.R`.
