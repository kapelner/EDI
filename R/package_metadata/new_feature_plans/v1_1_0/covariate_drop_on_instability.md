# Covariate Drop on Numerical Instability: One Implementation, User-Settable

> **Release:** v1.1.0-TODO-277 (`../../future_release_plans/release_v1_1_0.md`), moved 2026-11-29 from v1.0.7-TODO-213
> by owner ruling. Owner request 2026-11-29: "audit the codebase to make sure the numerically unstable -> drop
> covariate loop is standard throughout and has one implementation with arguments the user can specify." This file is
> the audit (written 2026-11-29, agent) plus a design proposal. No package code was changed by it.
>
> **Subsumes:** v1.0.7-TODO-200 (the ~40-fit walk per draw on `tanf`), moved into v1.1.0-TODO-277 the same day. Its
> "Done when" becomes step M2 below.
>
> **Ruled 2026-11-29 (owner), [DECISION-v1.0.7-TODO-213](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.0.7-TODO-213):**
> every agent recommendation, with all steps in v1.1.0:
> - Choice 1 (a): one constructor argument on every inference class, `covariate_drop = edi_covariate_drop_control(...)`
>   (also accepting `FALSE`), plus `get_covariate_drop_info()`.
> - Choice 2 (a): default `order = "diagnostic"`, `step = "implicated"`; `order = "reverse_design"` with bisection
>   available.
> - Choice 3 (a): the new defaults may change current results, in one step (M6) with NEWS, calibration slices and a
>   corpus refresh; GLM / incidence / count families first.
> - Choice 4: all of M1-M7 in v1.1.0 (not the M1-M2-in-v1.0.7 split). Until then v1.0.7 ships today's walk, including
>   the no-intercept endpoint and the per-draw re-walk; the `tanf` corpus timeouts stay cited to v1.1.0-TODO-277.
>
> **Depends on / related:**
> - v1.0.7-TODO-251 / v1.0.7-TODO-254 / DECISION-v1.0.7-TODO-254: exact rank deficiency already goes through one
>   helper, `edi_reduce_preserve_cols()` (`R/EDI/R/helper_model_matrix.R`), in design order. This plan is about the
>   other kind of drop: the fit runs but fails, diverges or does not converge.
> - DECISION-v1.0.7-TODO-235 (RobustPoisson point fit drops covariates through the hardened routine, warns on every
>   call) and DECISION-v1.0.7-TODO-240 (CoxPH: a diverged *nuisance* coefficient does not make the treatment effect
>   NA). Both are rulings this plan must keep.
> - v1.0.7-TODO-253 (a `tol` for the rank kernel) is independent.

## 1. What the audit found, in one paragraph

There is one shared routine, `private$fit_with_hardened_qr_column_dropping()` (`inference_all_abstract.R` L1499),
called from 53 sites in 37 files, but it is not one *policy*: every site passes its own `fit_ok()` predicate, so the
trigger (error, `converged`, |coef| cap of 10, 15, 25, 50 or 1e4, SE checks or none) differs per class; about half the
sites pass `required_cols = 2L`, which lets the walk drop the **intercept** and end at a no-intercept treatment-only
model, while the others pass `c(1, 2)`; and the walk's order (design order, last column first, one per refit) ignores
which coefficient diverged. Next to it sit at least five hand-rolled loops with other orders (largest |coef| in the
g-computation classes, reverse QR pivot in the negbin wrappers, correlation-threshold ladders in the KK classes, a
treatment-only jump in hurdle / gcomp / KK marginal), with their own warnings or none. Point fits and resampling draws
disagree: the randomization draws usually reuse the point fit's columns, but bootstrap draws rerun the walk from the
full design on every draw, with no cache.

## 2. Measurements (2026-11-29, `load_all(compile = FALSE)`, one core)

Script: synthetic Bernoulli design, n = 600, 30 standard-normal covariates, binary outcome completely separated by one
covariate (`y = 1{x_s + 0.3 w > 0}`), 9 randomization draws, 9 percentile-bootstrap draws. Fits counted by tracing the
C++ fit entry points in the namespace. (Scratch script, not committed: `drop_walk_timing.R`.)

| Case | Point fit | Covariates kept | Estimate | Rand fits / draw | Boot fits / draw | Boot time (B = 9) |
|---|---|---|---|---|---|---|
| `InferenceIncidLogRegr`, no separation (control) | 1 fit | 30 | 0.497 | 1.0 | 0.9 | 0.24 s |
| `InferenceIncidLogRegr`, separator is the **first** covariate | 31 fits | **0** | **0.550** | 1.0 | **28.8** | 5.04 s |
| `InferenceIncidLogRegr`, separator is the **last** covariate | 2 fits | **29** | **0.792** | 1.0 | 2.7 | 0.36 s |
| `InferenceIncidLogRegr`, separator = x1 + x2 + x3 | 29 fits | 2 | 0.809 | 3.7 | 27.0 | 6.68 s |
| `InferenceIncidProbitRegr`, separator first | 31 fits | 0 | 0.343 | 2.3 | 28.8 | 1.29 s |
| `InferenceIncidGCompRiskDiff` (drops largest \|coef\|), separator first | 2 fits | 29 | 0.133 (RD) | 1.0 | 1.8 | 0.47 s |

Read-off:

- **Column order alone decides the model.** The same data with the separating column moved from first to last gives
  a treatment-only fit (est 0.550) or a 29-covariate fit (est 0.792). The walk drops 29 innocent covariates before it
  reaches the one that diverged. The g-computation loop, which drops the largest |coef| first, drops exactly that
  one column in 2 fits.
- **Bootstrap draws rerun the walk:** 28.8 fits per draw instead of 0.9 (32x), because the reusable bootstrap worker
  calls `compute_estimate()` on each resample from the full design (`compute_bootstrap_worker_estimate_via_compute_
  treatment_estimate`, `inference_all_abstract_non_param_boot.R` L1975). This is the `tanf` cost of v1.0.7-TODO-200
  (44 columns, 0.2-0.37 s per logistic fit there, 228 s for B = 49).
- **Randomization draws mostly reuse the point fit's columns** (`best_X_colnames`, e.g.
  `inference_incidence_logit.R` L119-166), so they cost 1 fit per draw. But when the point fit fails outright,
  `best_X_colnames` stays NULL and every draw falls back to `compute_estimate()`, i.e. the full walk per draw.
  This is the `tanf` randomization cost (252 s for r = 49).
- **The walk ends without the intercept when `required_cols = 2L`.** Checked directly by calling the routine with a
  `fit_ok` that always fails, on a 3-covariate design: with `required_cols = 2L` the attempts are
  `1+T+x1+x2+x3 | 1+T+x1+x2 | 1+T+x1 | 1+T | T`, so the last refit has no intercept; with `c(1L, 2L)` it ends at
  `1+T`. 26 call sites pass `2L`; three of them carry the comment `# intercept and treatment`
  (`inference_incidence_logit.R` L347, `inference_incidence_probit.R` L259, `inference_incidence_log_binomial.R`
  L603), which is not what `2L` does.
- **A failing call refits the full design twice** once a rank certificate exists: the same run with `c(1L, 2L)`
  shows `1+T+x1+x2+x3` attempted twice. The certificate (`bootstrap_qr_rank_certificate`) is set by any full-rank
  call, so the fast path's full fit and the regular first fit repeat. One wasted fit per failing call.
- The count families (Poisson, robust Poisson, negbin, modified Poisson) did not trigger on this design (a continuous
  zero region is not separation for a log link), so no count row is given; the laryngoscope corpus case of
  DECISION-v1.0.7-TODO-235 is the count example (13 of 19 covariates dropped by the walk).

## 3. Inventory

Collected 2026-11-29 by reading the code (trail / grep, three read-only sweeps; the key claims re-checked by hand) plus
the runs in section 2. Line numbers are those of the working tree that day; `R/EDI/R/` is left off. "BB" is
`compute_estimate_with_bootstrap_weights()`, the weighted refit that Bayesian / weighted bootstrap draws use; "gm" is
the class's `generate_mod()` / `shared()`, which serves the point fit **and** every nonparametric-bootstrap draw
(the reusable worker calls `compute_estimate()` on the resample). "Rand" = randomization draws; most classes override
`compute_treatment_estimate_during_randomization_inference()` to refit on the point fit's `best_X_colnames` with no
walk.

### 3.1 The shared routine

`private$fit_with_hardened_qr_column_dropping(X_full, fit_fun, fit_ok, required_cols = 1L, implicit_intercept = FALSE)`
(`inference_all_abstract.R` L1499-1650):

- Rank step through `edi_reduce_preserve_cols()` (with a revalidated `hardened_qr_keep_hint`).
- Fit the rank set; if `fit_ok()` fails, drop removable columns **cumulatively, one per refit, in reverse design
  order** (`removable = rev(setdiff(keep, required_cols))`), until `fit_ok()` passes; then warn once per object
  (`warn_hardened_column_drop()` -> `edi_warn_covariate_dropped_once()`, silent in resampling).
- If nothing passes it returns the last attempt (the required-columns-only fit) **without warning**.
- `required_cols` is a set of indices: `2L` protects the treatment only (the intercept is dropped last), the default
  `1L` protects the intercept only (the treatment is dropped last).
- No fit budget, no warm start of its own (each `fit_fun` chooses), no cache of the instability keep set.
- `harden = FALSE`: one fit on all columns, errors caught to NULL (not raised, despite the `@param harden` text).

Reached from 53 call sites in 37 files. Classes: every class in the tables below.

### 3.2 Sites on the shared routine: GLM-type families

| file:line | path | required | drop trigger (`fit_ok` fails when) | if nothing passes |
|---|---|---|---|---|
| inference_incidence_logit.R:53 | BB | 2L | NULL; non-finite b; any \|b\| > 50 (`max_abs_reasonable_coef`, ctor arg). No convergence / SE check | NA (nonestimable) |
| inference_incidence_logit.R:345 | gm | 2L (comment says "intercept and treatment") | same; + finite SE when not estimate-only | NA |
| inference_incidence_probit.R:50 / :257 | BB / gm | 2L / 2L | finite b, \|b\| <= 10 (ctor arg); gm also SE > 0 | NA |
| inference_incidence_modified_poisson.R:80 / :350 | BB / gm | 2L | finite, \|b\| <= 25, `converged` not FALSE, \|Xb\| <= 25; gm also sandwich SE > 0 | NA |
| inference_incidence_risk_diff.R:157 | BB | 1:2 | non-finite treatment coef | NA |
| inference_incidence_risk_diff.R:278 | gm | **none (1L: treatment droppable)** | finite treatment coef; SE > 0 | last attempt (intercept-only, beta_T NA) |
| inference_incidence_binomial_identity.R:44 / :317 | BB / gm (gm also serves Rand) | 2L | finite b, converged, fitted p in [0, 1]; gm also SE > 0. No cap | NA |
| inference_incidence_log_binomial.R:47 / :601 | BB / gm (+Rand) | 2L (comment wrong) | finite, \|b\| <= 25, converged; gm also eta <= 1e-6, finite SE | NA |
| inference_count_poisson.R:540 / :937 | BB / gm | 2L | BB: finite treatment coef only; gm: + converged, SE > 0 | accepted as is |
| inference_count_quasipoisson.R:138 / :292 | BB / gm | 2L / **none (1L)** | BB: finite b[2]; gm: + converged, SE > eps | accepted as is |
| inference_count_negbin.R:138 / :497 | BB / gm | 2L | fit_fun returns NULL on non-convergence; finite treatment coef; gm SE > 0 | BB: unhardened weighted Poisson `glm`; gm: accepted |
| inference_count_robust_poisson.R:97 | BB (on `point_fit_cols`) | c(1,2) | finite b[2] only | NA |
| inference_count_robust_poisson.R:364 | point refit (DECISION-v1.0.7-TODO-235, landed 2026-11-29), only when the full point fit gives a non-finite b[2] | c(1,2) | finite b[2] and no \|b\| > 15 (`POISSON_WARM_START_COEF_EDGE`, a new trigger) | NULL, NA keeps its reason. Keep set stored as `point_fit_cols` and inherited by Wald, Rand, bootstrap workers and BB; warns on **every call** (`every_call = TRUE`) |
| inference_continuous_ols.R:370 | gm | 2L | finite b[2] only | NA |
| inference_continuous_robust_regr.R:315 | gm, first fit only | treatment | finite treatment coef, SE > 0; later fits reuse the columns | accepted |
| inference_proportion_beta.R:248 / :562 | BB / gm | 2L | finite b[2]; gm also max \|b\| <= 100 (literal) | BB: `lm.wfit` on logit(y); gm: accepted |
| inference_proportion_fractional_logit.R:198 / :268 | BB / gm | 2L | finite b[2]; gm \|b\| <= 100 (literal), SE > 0 | NA / accepted |
| inference_proportion_gcomp.R:653 | gm (+Rand, workers) | 2L | all b finite | NULL, then treatment-only refit (L1104, also when only the SE failed), warns `treatment_only_fallback` |
| inference_proportion_zero_one_inflated_beta.R:849 | gm | 2L | finite treatment coef only (sets the warm start inside `fit_fun`, so rejected attempts overwrite it) | accepted |

### 3.3 Sites on the shared routine: survival, ordinal, KK

| file:line | path | required | drop trigger | if nothing passes |
|---|---|---|---|---|
| inference_survival_weibull.R:478 | gm | 2L | NULL / not converged; **\|b[2]\| > 5 (literal)**; SE > 0 | accepted (downstream checks finiteness only) |
| inference_survival_dep_cens_transform.R:623 | gm | c(1,2) | NULL; \|b[2]\| > 1e4; SE | accepted; NULL -> labelled NA |
| inference_survival_KK_strat_cox.R:665 | combined lik | 1L (treatment) | not converged, \|b\| > 1e4, 0 < SE <= 1e4 | accepted if non-NULL (L703) |
| inference_survival_KK_lwa_cox_one_lik_abstract.R:322 | combined lik | 1L | same | accepted (L345) |
| inference_survival_GLMM_weibull_frailty_normal.R:260 / :300 / :508 | pairs / reservoir / combined | c(1,2) / 1L / c(1,2) | non-finite beta, SE > 0 (no cap); combined: + converged, \|b\| and SE <= 1e4 | NA for that half / accepted |
| inference_survival_KK_weibull_marginal.R:272 | shared | 2L | \|beta_T\| > 1e4, SE > 0; C++ NULL on non-convergence then `survreg` with no check | accepted |
| inference_ordinal_ordered_probit.R:547 | cumulative-link classes (probit, PO, cauchit, cloglog) | 1L, implicit | non-finite b1; `converged` **only for PO**; SE. No cap | accepted |
| inference_ordinal_stereotype_logit.R:526 | stereotype | 1L, implicit | not converged, \|b1\| > 10, information not PD, SE | NA (re-checked L571) |
| inference_ordinal_stereotype_logit.R:1081 | continuation ratio | 1L, implicit | non-finite b1; SE. No cap, no convergence | accepted |
| inference_ordinal_adj_cat_logit.R:133 | gm | 1L, implicit | \|b1\| > 1e4; SE | accepted |
| inference_ordinal_partial_proportional_odds.R:406 | gm | 1L, implicit | non-finite beta; SE. No cap | NA (re-checked L418) |
| inference_ordinal_KK_clmm_abstract.R:596 | `use_rcpp = FALSE` only | c(1,2), implicit | non-finite beta; SE; clmm -> clm inside `fit_fun` | NA |
| inference_ordinal_KK_cond_logit_abstract.R:53 | shared | 1L | \|b1\| > 10, SE always | accepted (the final check omits the cap) |
| inference_incidence_KK_cond_logit.R:382 | combined lik | `j_beta_T` | extreme treatment coef, information ill-conditioned | NA with warning (L417) |
| inference_mixin_kk_glmm_shared.R:150 | candidate builder | w | `.is_usable_glmm_fit(se = TRUE)` always | candidates = last X; w-only only when the fit is NULL |
| KK "candidates" (`fit_ok = TRUE`, rank step only): inference_survival_KK_strat_cox.R:170/191, inference_survival_KK_lwa_cox_ivwc_abstract.R:170/187, inference_survival_KK_rank_regr_ivwc_abstract.R:134/148, inference_mixin_kk_gee_shared.R:323/353 | see 3.4 | | | |

### 3.4 Hand-rolled loops (not on the shared routine)

| file:line | trigger | order / step | endpoint | warns | draws |
|---|---|---|---|---|---|
| helper_gcomp.R:304-400 `gcomp_fit_logistic_with_sandwich` (incidence gcomp, KK gcomp) | non-finite or \|coef\| > 25, bad IRLS weights, post-fit error (a fit **error** returns NULL with no drop) | **largest \|coef\|**, one per refit, re-running the rank step each time | NULL, then caller's treatment-only refit (helper_gcomp.R:1025) | yes (`edi_warn_gcomp_covariate_drop`) | gm path per draw |
| inference_incidence_gcomp_abstract.R:291-354 `weighted_gcomp_fit` | warm, then cold retry, then drop | largest \|coef\| | treatment-only | silent (draws) | keep set restored after each draw |
| inference_proportion_gcomp.R:935, :1016 (BB, bootstrap worker) | non-finite coef | largest \|coef\| | 1:2 fallback (harden-gated), else NA | silent | per draw; **ignores `harden`** |
| inference_incidence_KK_marginal.R:318-326 | fit NULL | all at once to `X[, 1:2]` | NA | **silent** | per draw |
| inference_count_hurdle.R:886-894 (hurdle NB) | fit NULL | all at once, both parts | NA | **silent** (docs L1080 say so) | per draw |
| inference_count_KK_cond_poisson.R:1344-1362, :1418-1435 (KK hurdle-Poisson) | NULL, not converged, non-finite b_T | all at once to (1, j_treat) | NA | not warned; `model_fit_fallback` in `get_summary()` | per draw, unrecorded in BB |
| inference_count_KK_cond_poisson.R:2251-2265 (KK combined) | NULL / non-finite / SE | drops *data halves*, not covariates (combined -> pairs-only -> reservoir-only) | NA | silent | QR keep cached |
| helper_glm_fit.R:1497-1513, :1576-1594 `fast_negbin_regression()` / `_with_var()` (exported; no internal caller) | **error only** | reverse QR pivot of covariates, one per refit | `stop()` | silent; result does not say which columns remain | n/a |
| KK candidate ladders: strat_cox L160-200, lwa_cox_ivwc L160-219, rank_regr_ivwc L126-160, GEE mixin L309-372 | each candidate is fit until one passes the class check (converged where checked, \|b\| <= 1e4, 0 < SE <= 1e4) | rank set, then `drop_highly_correlated_cols()` at 0.99, 0.95, 0.90, 0.85, 0.80, 0.70 ... 0.10 (GEE tries the unreduced design first) | strat_cox: w-only refit; lwa / rank_regr: NA for that half; GEE / GLMM: the intended w-only candidate is **dead code** (`!("w" %in% ...)` can never be TRUE, mixin_kk_gee_shared.R:368, mixin_kk_glmm_shared.R:163) | silent | per draw; rank_regr caches candidates; GLMM rebuilds them (a full glmmTMB fit) per draw |
| inference_survival_GLMM_weibull_frailty_loggamma.R:258-280, :364-412, :815-868 | non-finite beta, SE <= 0 | rank step, then correlation 0.99, 0.9, 0.7 (**not gated by `harden`**) | IVWC reservoir: NA; OneLik: w-only appended, else NA | silent | per draw (L283-310 `design_matrix_candidates` is dead code) |
| inference_count_zero_augmented_poisson_abstract.R:583, :2042 | before the fit | 0.999 correlation, rank, aliased-on-positive-rows (warns) | no failure-driven drop: cold retry, "independent components" recovery, else NA | aliased drops only | keep sets cached and revalidated (L1268) |
| helper_robust_regression.R:113-120 `robust_survreg_with_surv_object` | before the fit, always | 0.99 correlation and rank drop on a matrix **that includes w** | caller returns NULL if w was dropped | silent | — |
| inference_all_abstract.R:1347 `create_design_matrix()` | before every fit, `harden = TRUE` | `drop_highly_correlated_cols(0.999)` | — | silent | cached |

### 3.5 Classes with no instability drop (NA, or an engine fallback, on failure)

`InferenceSurvivalCoxPHRegr` (C++ then `survival::coxph`; nuisance divergence handled per DECISION-v1.0.7-TODO-240),
`InferenceSurvivalStratCoxPHRegr`, the KK CLMM classes on the default `use_rcpp = TRUE` path, the KK cond-logit GLMM
classes (NA with warning), `InferenceOrdinalGCompMeanDiff`, all quantile-regression classes, zero-inflated /
zero-augmented Poisson, the KK strat-Cox matched half, the loggamma Clayton matched half.

### 3.6 The `harden` flag

- Root `Inference$initialize(harden = TRUE)`; `assertFlag` only when asserts are on.
- Exposed as a constructor argument by 17 initializers (OLS, Lin, Poisson, QuasiPoisson, LogRegr, Probit,
  ModifiedPoisson, LogBinomial, FractionalLogit, PropGCompMeanDiff, AdjCat, PPO, stereotype, continuation ratio,
  KK CondAdjCat, the KK CLMM abstract, KK MeanDiff IVWC, KK pass-through); hard-coded `TRUE` by 4 (AverageDiff,
  SimpleWilcox, MeanDiffPooledVar, KK Wilcox IVWC); left out by about 80 (it stays TRUE and cannot be set): among them
  NegBin, RobustPoisson, RobustRegr, RiskDiff, binomial identity, CoxPH, Weibull, hurdle, zero-inflated, beta, ZOIB,
  every KK GEE / GLMM / Cox / cond-logit class, and the four exported KK CLMM leaves (the abstract has it, the leaves
  do not). `InferenceSuite` can pass it only to classes whose `initialize` declares it.
- What it switches: the 0.999 correlation drop, the rank step, the instability walk, the treatment-only fallbacks,
  fast unhardened fit paths, and "record nonestimable and return NA" vs `stop()` in about 30 resampling sites
  (inverted in `helper_gcomp.R` L685).
- The `@param harden` text claims "progressive correlation-threshold dropping" (only the KK ladders do that) and that
  with `FALSE` failures "surface as an error" (the shared routine catches them to NULL).
- No package option exists for any of this; the only `options()` are `edi.run_asserts`, `EDI.validate_inference_
  contracts`, `EDI.mirai_stall_timeout_secs` and the CI timeout pair.

## 4. Inconsistencies

1. **Endpoint without an intercept (26 sites).** `required_cols = 2L` lets the walk drop the intercept last, so the
   final attempt is `y ~ 0 + treatment`. Sites that read `b[2]` reject it by accident; sites that index the treatment
   by `match(2L, keep)` can accept and report it: binomial identity (both paths), log-binomial (both), the modified
   Poisson and Poisson BB draws, ZOIB, the robust-regression path. Two gm sites (`risk_diff.R:278`,
   `quasipoisson.R:292`) pass no `required_cols`, so the treatment is the last column dropped. Their BB paths use
   `1:2` / `2L`, so point and draws differ in what they protect.
2. **Order-dependent results.** Section 2: moving the separating covariate from first to last changes the
   LogRegr estimate from 0.550 (treatment-only, 31 fits) to 0.792 (29 covariates, 2 fits). The gcomp loop, which drops
   the largest |coef|, ends at 29 covariates in 2 fits on the same data. Two orders coexist for the same kind of
   failure, plus reverse-QR-pivot (negbin wrappers), all-at-once (hurdle, KK marginal, KK hurdle-Poisson) and
   correlation ladders (KK, loggamma; two different ladders, 12 steps vs 3).
3. **Thresholds.** \|coef\| caps of 5 (Weibull, a literal), 10 (probit, stereotype, KK cond-logit), 15 (Poisson
   boundary, RobustPoisson only), 25 (modified Poisson, log-binomial, gcomp, KK marginal), 50 (logit, KK GLMM
   cond-logit), 100 (beta, fractional logit, literals, point fit only), 1e4 (most KK / survival / ordinal), none
   (Poisson, quasi-Poisson, negbin, OLS, robust regression, ZOIB, cumulative-link, PPO, CR, frailty halves, loggamma).
   Some cap only the treatment coefficient, others every coefficient. Convergence is required by some sites and not
   others in the same family (Poisson gm yes, Poisson BB no; PO yes, other cumulative links no).
4. **Point fit vs draws.** Every BB site skips the SE check (fine) but also often the convergence check its gm path
   has. Nonparametric bootstrap draws rerun the full walk on each resample (28.8 fits per draw in section 2 vs 0.9
   clean) and may land on a different model than the point fit; randomization draws reuse `best_X_colnames`, except
   when the point fit failed, when each draw runs the whole walk (`tanf`). RobustPoisson now pins draws to
   `point_fit_cols` (DECISION-v1.0.7-TODO-235); no other class does.
5. **No caching, no budget.** The walk has no fit cap. With p removable covariates it costs up to p + 1 fits per call
   and per draw (44 on `tanf`, v1.0.7-TODO-200). The rank certificate makes a failing call fit the full design twice.
   The GLMM mixin rebuilds its candidates (a full glmmTMB fit) on every draw.
6. **Silent drops and silent failures.** The shared routine warns only when a reduced fit passed; when nothing passed
   it returns the last (required-only, possibly non-converged or diverged) fit with no warning, and 13 callers accept
   it unchecked (KK strat Cox L703, LWA Cox one-lik L345, frailty normal L531, KK Weibull marginal L289, Weibull,
   adjacent-category, cumulative-link, continuation-ratio, KK cond-logit ordinal L81, and the gm paths of Poisson,
   quasi-Poisson, negbin, beta, fractional logit, ZOIB, robust regression). The hurdle NB, KK marginal, KK
   hurdle-Poisson and weighted gcomp treatment-only jumps, every KK candidate ladder, the loggamma ladder, the negbin
   wrappers and `robust_survreg_with_surv_object` drop without a warning.
7. **Warning modes.** Once per object (shared routine, gcomp) vs once per call (RobustPoisson, which suppresses the
   shared routine's warning by setting `cached_values$covariate_dropped_warned = TRUE` around the call).
8. **Duplicated implementations.** At least seven drop loops (shared routine, gcomp logistic, weighted gcomp, proportion
   gcomp x 2, negbin x 2, the four KK candidate ladders, loggamma, three all-at-once fallbacks).
9. **Smaller bugs found on the way** (read, not run unless noted):
   - `gcomp_select_covariate_to_drop(X_curr, coef_hat)` indexes coefficients of the rank-reduced fit by the columns of
     the unreduced design (helper_gcomp.R L340 / L365 / L379, inference_incidence_gcomp_abstract.R L337): after a rank
     drop it can pick the wrong covariate.
   - Dead treatment-only candidates in the GEE and GLMM mixins (always-FALSE test).
   - `proportion_gcomp.R` L1104 switches to the treatment-only model when only the SE failed, changing a valid point
     estimate to get a variance.
   - `robust_survreg_with_surv_object` can drop `w` itself.
   - `harden` cannot be set on ~80 classes, and its doc does not match its behaviour.
   - ZOIB overwrites its warm start with rejected attempts.
   These are listed for the migration (M1 / M5), not filed separately; each gets a test when its site moves.

## 5. Design: one helper

### 5.1 The helper

```r
# R/EDI/R/helper_covariate_drop.R (new)
edi_fit_with_covariate_drop(
	X_full,                 # full design, design order, colnames set
	fit_fun,                # function(X_fit, keep) -> fit object or NULL; errors are caught
	diagnose,               # function(fit, X_fit, keep) -> list(ok, reason, unstable_cols)
	required_cols,          # integer; ALWAYS includes the intercept when X has one (c(1L, 2L))
	control = edi_covariate_drop_control(),   # the user's settings (section 6)
	implicit_intercept = FALSE,
	cache = NULL,           # an environment slot on the inference object (section 5.5)
	self = NULL, private = NULL               # for the warning
)
# returns list(fit, X, keep, dropped, reason, n_fits, status = "full" | "reduced" | "required_only" | "failed")
```

It does, in order:

1. **Rank step:** `edi_reduce_preserve_cols(X_full, required_cols, ...)`, unchanged (DECISION-v1.0.7-TODO-254).
   Rank drops stay silent and are not counted against `max_dropped`.
2. **Cache step** (section 5.5): if a keep set is cached and still valid, fit it first.
3. **Full fit** on the rank set; `diagnose()` it.
4. **Drop walk** (sections 5.2 to 5.4) while `!ok`, within `max_dropped` and `max_fits`.
5. **Endpoint** (section 5.4).
6. **Warning** (section 5.6), and record `dropped` / `reason` on the object for `get_*` accessors and NA reasons.

`fit_with_hardened_qr_column_dropping()` becomes a thin wrapper that maps `fit_ok` to `diagnose` so the 53 call
sites keep working during migration.

### 5.2 Trigger predicates

One shared default diagnostic, `edi_fit_diagnose_default(fit, X_fit, keep, control)`, returns `ok = FALSE` with a
`reason` when, in this order:

| reason | test |
|---|---|
| `fit_error` | `fit_fun` returned NULL or errored (control conditions are re-thrown, as today) |
| `not_converged` | `fit$converged` is present and not TRUE |
| `coef_not_finite` | any coefficient non-finite |
| `coef_diverged` | any \|coef\| > `control$max_abs_coef` |
| `se_unusable` | the treatment SE is needed (`!estimate_only`) and is non-finite, <= 0, or > `control$max_abs_se` |
| `information_singular` | the information / Hessian is supplied and its reciprocal condition number < `control$min_rcond` |

`unstable_cols` names the columns the test implicates: the non-finite or capped coefficients, or for an SE / singular
information failure, the columns with the largest diagonal of the inverse information (largest variance inflation).

Classes keep a hook for family-specific checks, composed with the default, never replacing it:
`diagnose = edi_fit_diagnose_default + private$fit_extra_diagnostic` (for example the Poisson separation boundary,
`POISSON_WARM_START_COEF_EDGE = 15`, which becomes the Poisson family's default `max_abs_coef` instead of a separate
trigger; or the CoxPH rule of DECISION-v1.0.7-TODO-240 that only the treatment coefficient decides estimability,
expressed as `coef_scope = "treatment"`).

Thresholds: today the cap is 10 (probit, KK cond-logit ordinal), 15 (Poisson boundary), 25 (modified Poisson,
log-binomial, gcomp, KK marginal), 50 (logit, KK GLMM cond-logit) or 1e4 (most KK / survival / ordinal). They are on
different scales (log-odds, log-rate, log-hazard, probit z), so one number for all families is wrong; the proposal is a
per-family default table (`edi_covariate_drop_family_defaults`) that reproduces today's values, which a user can
override with one number.

### 5.3 Drop order

Recommended default: **`order = "diagnostic"`**: drop the covariate the diagnostic implicates (the largest
|coef| among the diverged ones; for an SE / singular-information failure, the largest variance inflation), ties
broken by reverse design order; when the fit gave no usable coefficients at all (`fit_error`), fall back to reverse
design order.

Why:

- It removes the cause instead of the bystanders. In section 2 it ends at 29 covariates in 2 fits where the design-order
  walk ends at 0 covariates in 31 fits, on the same data.
- It makes the result invariant to column order, which the design-order walk is not (estimate 0.550 vs 0.792 from
  moving one column).
- It is what the g-computation loops already do (`gcomp_select_covariate_to_drop()`, `helper_gcomp.R` L34), so one
  family's results do not move.
- Design order (DECISION-v1.0.7-TODO-254) is the right rule for *exact* rank deficiency, where every column of a
  dependent set is equally redundant and the user's order is the only principled tie-break. Divergence is different:
  one column causes it.

Alternatives kept as settings: `"reverse_design"` (today's walk), `"all"` (straight to the required columns, the hurdle
style).

### 5.4 Step strategy and endpoint

- **Step:** with `order = "diagnostic"`, drop *all* currently implicated columns in one step (`step = "implicated"`),
  then refit; one step is usually enough (2 fits in section 2). With `order = "reverse_design"`, use **bisection**
  over the prefix length: fit with the first half of the removable columns, keep halving toward the largest prefix
  that passes. This needs O(log2 p) fits (about 6 for p = 44 on `tanf` instead of up to 44) and returns the same
  answer as the one-at-a-time walk whenever "passes" is monotone in the prefix (it is not guaranteed; the walk itself is
  not monotone either, and the plan records the bisection's choice as the definition).
- **Caps:** `max_dropped` (default `Inf`, i.e. down to the required columns) and `max_fits` (default 10). The fit
  budget bounds every draw; it is the "bounded number of fits" of v1.0.7-TODO-200's Done-when (now in v1.1.0-TODO-277).
- **Endpoint:** the required-columns fit (intercept plus treatment, plus strata or random-effect structure the class
  requires), as DECISION-v1.0.7-TODO-235 ruled for RobustPoisson. `fallback = "required_only"` (default) or
  `fallback = "na"` (return NA with reason `covariate_drop_exhausted` instead of a treatment-only fit). If the
  required-only fit also fails, the result is NA with the last `reason`, never an error under `harden = TRUE`.
- **The intercept is always required** when the design has one: `required_cols = 2L` stops being accepted (assert),
  fixing the no-intercept endpoint.

### 5.5 Caching across resampling draws

The point fit's final keep set is stored on the object (`private$covariate_drop_state`: `keep` colnames, `dropped`,
`reason`, the `control` it ran under, and a design fingerprint: `ncol`, colnames). Every resampling draw
(randomization, bootstrap worker, Bayesian bootstrap, jackknife) starts from that keep set:

1. Fit the cached keep set (1 fit).
2. **Revalidate cheaply:** if it passes `diagnose()`, done. Do not try to add columns back.
3. If it fails, the draw does its own bounded walk from the cached set (never from the full design), within
   `max_fits`; draws never warn and never update the cache.
4. If the point fit itself failed (no keep set), draws use the required-only set directly instead of re-walking the
   full design every draw (the `tanf` randomization cost).

This also makes point and draws use the same model, which DECISION-v1.0.7-TODO-235 already requires for
RobustPoisson (`point_fit_cols`) and the logit / probit randomization path does through `best_X_colnames`. The
existing `hardened_qr_keep_hint` (rank sets, v1.0.7-TODO-251) stays separate; the two caches answer different
questions.

`control$cache_in_draws = TRUE` (default). `FALSE` gives the "each draw re-selects its model" bootstrap, which
some users may want for a bootstrap that includes model selection; it then still runs under `max_fits`.

### 5.6 Warning convention

One `edi_covariate_dropped_warning` (class unchanged, fields `dropped`, `reason`, `diverged`, plus new `n_fits`,
`order`) **once per public call** (the `every_call = TRUE` mode DECISION-v1.0.7-TODO-235 introduced), silent inside
resampling. Draws that had to drop beyond the cached set are counted and reported once per call as a field of that
warning (`n_draws_reduced`), not as separate warnings. Rank drops stay silent (DECISION-v1.0.7-TODO-254's not-identified
warning is unchanged). `control$warn = FALSE` turns the warning off for users who set the policy deliberately.

RobustPoisson today suppresses the routine's own once-per-object warning by temporarily setting
`cached_values$covariate_dropped_warned = TRUE` and warns itself; with the helper's `warn` mode that workaround goes.

### 5.7 Interaction with `edi_reduce_preserve_cols()`

- Step 1 calls it; nothing in it changes.
- Rank drops are recorded separately (`rank_dropped`) and do not count toward `max_dropped`.
- After an instability drop the remaining set is a subset of a full-rank set, so it is full rank; no second rank step.
- The 0.999 correlation drop in `create_design_matrix()` (`harden = TRUE`) and the KK correlation ladders are a third
  mechanism (near-collinearity by a threshold). The plan keeps the 0.999 drop as is for now and folds the KK ladders
  into the helper as `order = "correlation"` in M5 (or retires them if `diagnostic` covers their cases; decided by the
  M5 test results).

## 6. User-facing arguments

EDI's convention (checked 2026-11-29): robustness settings are **constructor arguments** of the inference class
(`harden`, `max_abs_reasonable_coef`, `max_abs_reasonable_se`, `optimization_alg`, `smart_cold_start_default`), and
the v1.0.7-TODO-237 owner ruling moved `sequential_imputation` from a global option to constructor arguments with a
`c("a", "b")` choice vector and `assertChoice` validation. There is no package-option mechanism for model behaviour
(the only `options()` are asserts, contracts and CI timeouts). The proposal follows that.

One new constructor argument on the root `Inference$initialize()` (inherited by every class, passed through by the
classes that re-declare `initialize`), plus a constructor function for its value:

```r
InferenceIncidLogRegr$new(des, covariate_drop = edi_covariate_drop_control(order = "diagnostic", max_dropped = 5))
# or a shorthand:
InferenceIncidLogRegr$new(des, covariate_drop = FALSE)   # never drop for instability; NA with a reason instead

edi_covariate_drop_control(
	drop = TRUE,                     # FALSE: no instability drops (rank drops still happen under harden)
	order = c("diagnostic", "reverse_design", "all"),
	step = c("auto", "one", "bisect", "implicated"),   # auto: implicated for diagnostic, bisect for reverse_design
	max_dropped = Inf,               # covariates (not counting rank drops)
	max_fits = 10L,                  # per call and per draw
	max_abs_coef = NULL,             # NULL = the family default table (today's values)
	max_abs_se = NULL,
	min_rcond = NULL,
	fallback = c("required_only", "na"),
	cache_in_draws = TRUE,
	warn = TRUE
)
```

- `harden = FALSE` keeps meaning "no hardening at all" and implies `covariate_drop = FALSE`.
- The existing per-class `max_abs_reasonable_coef` / `max_abs_reasonable_se` constructor arguments stay (they also
  gate NA results); when given they become that class's `max_abs_coef` / `max_abs_se` default unless the control
  sets them. Deprecation is out of scope.
- `InferenceSuite` passes it through `inference_params` like any constructor argument (it checks names against the
  class's `initialize` formals, so every class that re-declares `initialize` must add `covariate_drop`; a structural
  test enforces it, as for `harden`).
- An accessor `get_covariate_drop_info()` returns the stored state (kept, dropped, reason, n_fits).

Why a control object and not five flat arguments: about 80 concrete initializers re-declare their argument lists
(the `harden` audit found 17 that expose it, 4 that hard-code it and ~80 that drop it), so one argument is one edit
per initializer instead of five, and later fields need no signature changes.

## 7. Migration plan

| Step | What | Results change? |
|---|---|---|
| M1 | Fix the endpoint: every `required_cols = 2L` site that has an intercept passes `c(1L, 2L)` (26 sites), and the two gm sites with no `required_cols` (`risk_diff.R:278`, `quasipoisson.R:292`) get `c(1L, 2L)`; the routine warns (reason `treatment_only_fallback` / `covariate_drop_exhausted`) when it returns a fit that did not pass; remove the duplicate full fit after a rank certificate. Tests: the walk never fits a no-intercept or no-treatment model; an exhausted walk warns. | Only where the walk reached the last step (the no-intercept fit replaced by intercept + treatment); NEWS entry. |
| M2 (= v1.0.7-TODO-200) | Cache: store the point fit's keep set in the shared routine and start every draw (bootstrap worker included) from it; a failed point fit makes draws use the required-only set. Add `max_fits` (default 10). Test counts fits on synthetic separated data (section 2 design): bootstrap fits / draw <= 2. Rerun the `tanf` corpus rows. | Bootstrap CIs on data that needed a drop (draws now use the point fit's model, as randomization draws already do). Point estimates unchanged. |
| M3 | New `helper_covariate_drop.R` with `edi_fit_with_covariate_drop()`, the default diagnostic and the family defaults table reproducing today's thresholds; `fit_with_hardened_qr_column_dropping()` becomes its wrapper with `order = "reverse_design"`, `step = "one"` so the walk itself is unchanged. Golden tests on the section-2 cases pin it. | None (refactor). |
| M4 | User arguments: `covariate_drop` on the root initializer and every re-declaring initializer, `edi_covariate_drop_control()`, `get_covariate_drop_info()`, roxygen, structural test that every exported class accepts it. | None while defaults equal M3's. |
| M5 | Move the hand-rolled loops onto the helper: g-computation (incidence, KK, proportion; `order = "diagnostic"` already, so no change), hurdle / KK marginal treatment-only jumps (`order = "all"`), negbin wrappers in `helper_glm_fit.R` (exported; they keep their signature and call the helper), the KK correlation ladders, RobustPoisson's point refit and its warning workaround. | Small: unify triggers (e.g. negbin wrappers today trigger on error only, not on divergence). Each class's NEWS line names it. |
| M6 | Switch the default to `order = "diagnostic"`, `step = "implicated"` (if the owner rules so). Rerun calibration slices for the classes whose results move, refresh the crash-corpus baseline. | Yes, wherever an instability drop happens today: fewer covariates dropped, column-order invariant. |
| M7 | Docs: rewrite `@param harden` (it claims "progressive correlation-threshold dropping" and "errors when FALSE"; neither holds in general) and add a "Covariate dropping" section to the Inference help page. | None. |

M1 and M2 are bug fixes and fit v1.0.7 as they are. M3-M5 are a refactor and M4 is new API; per the entry rule they
need the owner's exception or go to v1.1.0. M6 changes results and needs the owner's ruling.

## 8. Owner decisions

All in [DECISION-v1.0.7-TODO-213](../../future_release_plans/PENDING_DECISIONS.md#DECISION-v1.0.7-TODO-213): API name
and location, default order and step, whether the defaults may change current results, and release placement.
