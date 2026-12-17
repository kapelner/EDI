# Studentized Randomization Test for the Weak Null (Wu & Ding 2021)

> **Release:** v1.1.0-TODO-289 (`../../future_release_plans/release_v1_1_0.md`). Added 2026-12-01 (agent, owner
> request). Theme fit: v1.1.0 is "inference quality"; this adds a studentized statistic to the existing
> `RandomizationTest` component.
>
> **Decided 2026-12-01 (owner):** `"studentized"` is the **default** in v1.1.0 for every in-scope class (§2), a
> documented exception to the 1.x rule that defaults reproduce the prior release; out-of-scope classes keep
> `"estimate"`. See [DECISION-v1.1.0-TODO-289](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-289).
>
> **Used by:** `inference_advisor.md` (v1.1.0-TODO-290): the studentized test is the advisor's choice when the
> data cannot rule out heterogeneous effects.
>
> **Builds on / related:**
> - `../v1_0_5/randomization_ci_construction_audit.md` §B.4 and its TODO-2: the audit that first flagged that a
>   sharp-null randomization interval for the *average* effect can under-cover under heterogeneous effects, and named
>   the studentized statistic as the principled fix. This plan is that fix.
> - `../v1_3_0/missing_theoretical_design_classes_literature_audit.md` row 45 ("**check** that the studentized
>   statistic is the default"): answered here. It is not; today every randomization p-value uses the raw estimate.
> - `../v2_0_0/rerandomization_criterion_variants.md` §D and `../v1_4_0/treatment_covariate_moderation.md`: both
>   assume a studentized FRT exists to call. They should use this plan's argument.
> - v1.1.0-TODO-288 / [DECISION-v1.1.0-TODO-288a](../../future_release_plans/PENDING_DECISIONS.md#DECISION-v1.1.0-TODO-288a)
>   (the stress study's `hetero_arm` weak-null cell): that cell is this plan's natural calibration target.
> - `hc_sandwich_standard_errors_all_classes.md` (v1.1.0-TODO-294, superseding `heteroskedasticity_robust_standard_errors.md`):
>   supplies the robust SEs (HC0–HC5, CR0–CR3) this statistic needs.
> - `brent_ci_inversion.md`: the studentized CI loses the affine-shift reuse (§4), so its cost rides on the search.
>
> **Architecture (2026-12-04):** follows `unified_procedure_api.md` (v1.1.0-TODO-299, adopted as
> [DECISION-v1.1.0-TODO-5h](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-5h) (d); Phase 1
> foundation built). The statistic and its SE are arguments of the randomization spec,
> `edi_randomization(statistic = , se = )`, passed to `compute_pval()` / `compute_ci()`; no new argument on the
> removed `compute_rand_*` methods, and no stored SE type (the HC plan's setter is dropped). Arguments are checked by
> `edi_validate_call()` against the registry's family schema and class-support tables, and `"auto"` resolves in the
> randomization family's hook (`R/EDI/R/unified_api_family_randomization.R`).

## Why

EDI's randomization test is exact under the **sharp** null `y_i(1) - y_i(0) = δ` for every unit, for any statistic.
Analysts usually care about the **weak** null: the *average* effect is δ. When effects are heterogeneous, the sharp
null is false even if the average effect is zero, and a randomization test on the raw estimate can then reject far
too often. The classic case is unequal arm sizes with unequal arm variances: the permutation distribution of the
difference in means has the wrong variance, and size can be well above α at any n.

Wu & Ding (2021) show that studentizing fixes this. Divide the estimate by a Neyman-type (unpooled, conservative)
standard error, both on the observed assignment and on every permuted one. Then:

- under the sharp null the test is still **finite-sample exact** (any statistic is), and
- under the weak null it controls the **large-sample** Type I error **conservatively**, whatever the effect
  heterogeneity.

So it is never worse than the current statistic on exactness and strictly better on robustness. That makes it the
natural choice whenever the analyst cannot rule out heterogeneous effects, which is most of the time. Zhao & Ding
(2021) extend the result to covariate-adjusted (Lin-type) statistics studentized with a robust (HC2) SE. Chung &
Romano (2013) give the general studentized permutation-test theory; DiCiccio & Romano (2017) the regression case.

## Advantages over the estimate-only statistic

| | Raw estimate `τ̂` (today) | Studentized `τ̂ / se(τ̂)` |
|---|---|---|
| Sharp null (every unit effect = δ) | exact at any n | exact at any n (same guarantee) |
| Weak null (average effect = δ, unit effects vary) | **no guarantee**; size can be well above α at any n, worst when arm sizes and arm variances both differ | size ≤ α asymptotically (conservative), whatever the heterogeneity |
| Constant effect, equal arm sizes | valid | valid; power essentially the same (asymptotically equivalent) |
| What the p-value means | "no effect for anyone" | "no effect for anyone" exactly, and "no average effect" approximately |
| Agreement with the Wald / Neyman interval | can disagree in large samples | agrees asymptotically: same estimand, same variance |
| Inverted CI | covers a constant effect; can under-cover the average effect (Ding, Feller & Miratrix 2016) | covers the average effect asymptotically, and a constant effect exactly |
| Cost | one estimate per draw | one estimate + one SE per draw (O(n) more for the mean difference); model classes lose the affine-shift CI shortcut |

Why the raw statistic fails: its permutation distribution has variance about `S²_T/n_C + S²_C/n_T` (the arms'
variances swapped onto the other arm's size), while its actual sampling variance is about `S²_T/n_T + S²_C/n_C`.
When `n_T ≠ n_C` and `S²_T ≠ S²_C` these differ, so the reference distribution is too narrow in one direction. Dividing
by the unpooled SE on both sides makes both distributions approximately N(0, 1) (conservatively, because the Neyman
SE overestimates under heterogeneity), so the mismatch cancels.

In short, the studentized test keeps the one property users rely on (exactness under the sharp null) and adds a second
one they usually assume they already have (validity for the average effect).

## What exists today

- `compute_rand_two_sided_pval()` (`R/EDI/R/inference_all_abstract_rand.R:704`, `inference_all_abstract_rand_ci.R:98`)
  and `compute_randomization_pval_from_draws()` (`inference_all_abstract_rand.R:65`) compare the raw estimate from
  `compute_treatment_estimate_during_randomization_inference()` with its null draws. No standard error is involved.
  For `InferenceAllSimpleAverageDiff` (and its abstract parent) that is `mean(yT) - mean(yC)` (`inference_all_average_diff.R:140`).
- The randomization **bootstrap** already has a studentized type (`inference_all_abstract_rand_bootstrap.R:661`,
  `compute_brt_null_statistics_with_se`, `compute_two_sided_brt_pval_studentized`). Its per-draw (estimate, SE)
  machinery, including the C++ mean-difference path, the reusable worker and the NA/zero-SE rules, is what this plan
  reuses. It is a different procedure (resample, then reassign), not the Wu–Ding FRT.

## Design

### 1. API (default changes for in-scope classes)

`edi_randomization(statistic = "auto", se = "auto", ...)` (revised 2026-12-04 for the unified API), passed as
`procedure` to `compute_pval()` and `compute_ci()`: `inf$compute_pval(procedure = edi_randomization(statistic =
"studentized", se = "HC3"))`. `statistic = "auto"` resolves per class in the randomization family's hook: `"studentized"` for
the in-scope classes of §2, else the class's 1.0.x statistic (`"estimate"`, or `"class_statistic"` where the class has
its own, e.g. the KK Wilcoxon statistic, DECISION-v1.1.0-TODO-299j). `edi_randomization(statistic = "estimate")`
reproduces the v1.0.x numbers (D2 rule, against the unified plan's Phase 0 snapshot of
`compute_rand_two_sided_pval()` / `compute_rand_confidence_interval()`), and the NEWS entry says so. The spec's
`statistic` values (Phase 1 schema) are `"estimate"`, `"score"` and `"studentized"`, plus `"class_statistic"` as a
resolved-only value; `"score"` is today's `type = "score"` on the KK CLMM classes (DECISION-v1.1.0-TODO-267), so the
naming question this paragraph used to leave open is settled by the spec: `type` keeps `"standard"` (1.0.x
`type = NULL`) and `"Zhang"`. `"studentized"` is in the schema but no class supports it yet; this plan adds it to the
class-support table per §2. `se` (same values as `edi_wald(se = )`, HC plan design point 1) is read only by
`"studentized"`, where `"auto"` resolves to `"class_default"` until the HC plan's TODO-10 switches it to
`se_type_default`; on the other statistics it resolves to `"not_applicable"`. `"studentized"` uses `T = (τ̂ - δ) / se(τ̂)` on the observed assignment and `T_b = (τ̂_b - δ) / se_b` on every
draw, with the draw's own SE.

New capability `"randomization_studentized"` (registry + `capabilities()`), listed only for classes in the scope of
§2. A class outside it refuses `statistic = "studentized"` with a reason, rather than silently studentizing with an SE
that gives no weak-null guarantee. Python wrapper gets the same argument (parity test).

**Always state the statistic and the null (added 2026-12-02, owner request).** Wherever a randomization p-value or
CI is shown (`print()`, `summary()`, the results table, `InferenceSuite` output), print one line naming the
statistic, its SE type and the null it controls, for both settings, so a user who expected the textbook raw test can
see what ran. The line comes from the registry, not hand-written per class:
- statistic and SE type: `statistic` in force, plus the SE that §2d says the statistic uses (`HC2`, `CR2`, `nid`,
  `unpooled Neyman`, `Brunner–Munzel`, `pair jackknife`, …);
- null: the class's estimand tag (`EDI_INFERENCE_ESTIMAND_TAGS`) mapped to a short null label. Average-effect
  classes get "ATE = 0" (or "average risk difference = 0", "marginal log RR = 0", …). Group B, Cox, Weibull and the
  logrank family get "limiting <model> coefficient = 0 (projection null)". Group C gets its named functional
  ("P(Y₁ > Y₀) + ½P(=) = ½", "equal τ-quantiles"). RMST gets "RMST₁(τ) = RMST₀(τ)". The line adds
  "depends on the censoring distribution" where §2a group D says so.
- guarantee: "asymptotically, exact under the sharp null" for `"studentized"`, and "exact under the sharp null only"
  for `"estimate"`.

Examples:
```
Randomization test: studentized (HC2); controls H0: ATE = 0 asymptotically, exact under the sharp null.
Randomization test: studentized (CR1, KK pairs); controls H0: limiting log-OR coefficient = 0 (projection null) asymptotically, exact under the sharp null.
Randomization test: estimate (raw difference in means); exact under the sharp null H0: y_i(1) = y_i(0) + delta for all i only.
```
On a KK21 / KK21stepwise design, where §2b keeps `"estimate"`, the line says why ("studentized not offered on this
design: see ?edi_randomization"). The `edi_result` carries the same information: its resolved spec (`statistic`,
`se`, via `procedure_used()`), `test_statistic(result)` (the observed T and the reference draws' summary;
DECISION-v1.1.0-TODO-299m names the accessors) and a `null_label` attribute, so
scripts can read it without parsing text. Test 8.

### 2. Which SE, which classes (scope)

The guarantee needs a SE that is consistent for (an upper bound on) the Neyman randomization variance, not a
model-based pooled SE.

| Class family | Statistic | SE | Theory |
|---|---|---|---|
| Simple mean difference (continuous, proportion, count, incidence as risk difference) | `ȳ_T - ȳ_C` | unpooled `sqrt(s_T²/n_T + s_C²/n_C)` | Wu & Ding 2021 |
| OLS / Lin regression adjustment (continuous) | adjusted coefficient | HC2 | Zhao & Ding 2021 |
| Blocking / stratified designs | stratum-weighted difference | stratified Neyman SE | Wu & Ding 2021 (stratified) |
| Clustered assignment | cluster-total contrast | cluster-level Neyman SE | Wu & Ding 2021 (clustered) |
| Matched pairs (KK, pair designs) | mean pair difference | pair-difference SE | **check** before listing (pairs are strata of size 2; confirm the paper's stratified result covers them) |
| Nonlinear estimands (log OR, log HR, quantile, rank-based) | — | — | **out of scope in v1.1.0**: the weak null is not an average-effect null and no weak-null result is established for a model SE. Refuse. |
| Sequential / adaptive designs (Efron coin, KK sequential, RAR) | — | — | **report-only**: sharp-null exactness holds via design replay; weak-null validity is not established. Allow, but flag in the result and the docs. |

Before listing any class, verify that its `get_standard_error()` is the unpooled/robust form named above; if it is
pooled (homoskedastic), add a private `get_weak_null_standard_error()` instead of changing the public SE.

### 2a. Per-class table (planned; nothing ships until this TODO lands)

The 88 public inference classes (exports minus the 14 legacy IVWC classes, `InferenceSuite` and
`InferenceRandCustom`), from the installed registry on 2026-12-01 (`EDI_INFERENCE_ESTIMAND_TAGS`,
`get_effective_capabilities()`). Status:

- **Yes:** gets `"studentized"`, which becomes its default.
- **Check:** expected yes; TODO-1 must confirm the theory or the SE first. Default stays `"estimate"` until confirmed.
- **No:** refuses `"studentized"`; keeps `"estimate"` (exact under the sharp null only).
- **—:** has no randomization test at all.

**Yes (14):**

| Class | Response | Weak-null SE | Theory |
|---|---|---|---|
| `InferenceAllSimpleAverageDiff` | continuous, incidence, count, proportion, ordinal (scores) | unpooled Neyman | Wu & Ding |
| `InferenceAllSimpleMeanDiffPooledVar` | same | unpooled Neyman (**not** its own pooled SE) | Wu & Ding |
| `InferenceContinOLS` | continuous | HC2 | Zhao & Ding |
| `InferenceContinLin` | continuous | HC2 | Zhao & Ding |
| `InferenceIncidRiskDiff` | incidence | unpooled Neyman | Wu & Ding |
| `InferenceIncidWald` | incidence | unpooled Neyman | Wu & Ding |
| `InferenceIncidNewcombeRiskDiff` | incidence | unpooled Neyman | Wu & Ding |
| `InferenceIncidMiettinenNurminenRiskDiff` | incidence | unpooled Neyman | Wu & Ding |
| `InferenceIncidBinomialIdentityRiskDiff` | incidence | HC2 / unpooled | Wu & Ding; Zhao & Ding with covariates |
| `InferenceIncidCMH` | incidence | stratified Neyman | Wu & Ding (stratified) |
| `InferenceIncidExtendedRobins` | incidence (blocking designs) | stratified Neyman | Wu & Ding (stratified) |
| `InferenceIncidGCompRiskDiff` | incidence | sandwich / delta-method | Zhao & Ding (outcome-model adjustment) |
| `InferencePropGCompMeanDiff` | proportion | sandwich / delta-method | Zhao & Ding (outcome-model adjustment) |
| `InferenceOrdinalGCompMeanDiff` | ordinal (scores) | sandwich / delta-method | Zhao & Ding (outcome-model adjustment) |

The three G-computation classes have the randomization test but no randomization CI except `InferenceIncidGCompRiskDiff`;
the studentized default applies to the p-value only for the other two. `InferenceAllSimpleAverageDiff` on survival
responses with censoring is **No** (the mean of censored times is not the average effect).

**Check (8), matched-pair or non-mean estimators** (the KK ones follow §2b):

| Class | Why "check" |
|---|---|
| `InferenceBaiAdjustedTKK14`, `InferenceBaiAdjustedTKK21` | KK matched pairs; the Bai-Romano-Shaikh adjusted SE is the natural weak-null SE for pairs, but the sequential KK assignment's replay distribution needs the theory confirmed |
| `InferenceContinKKOLSOneLik`, `InferenceIncidKKGCompRiskDiff` | KK designs (pairs + reservoir); weak-null theory for the combined pair/reservoir estimator not established |
| `InferenceContinKKGLMM`, `InferenceIncidKKNewcombeRiskDiff` | **Revised 2026-12-02 (§2d):** both get a pair-aware SE (`ContinKKGLMM`: CR0–CR3 on the LMM, v1.1.0-TODO-294 TODO-11; KK Newcombe: the paired risk-difference variance, TODO-7f), so both wait only on §2b. Superseded wording: no plan supplies one |
| `InferenceContinRobustRegr`, `InferenceContinKKRobustRegrOneLik` | tagged `mean_difference`, but an M-estimator targets a location shift, which differs from the average effect under heterogeneity |

The other 63 classes have nonlinear or non-average estimands. They are not all "No": each group below tests a
different null, which the class's help page must name. Every class tags `adjusts_for_covariates = TRUE` in the
registry, but that only means it *can* adjust; whether a call is adjusted depends on whether covariates are passed,
so group A's status depends on the call.

**A. Marginal ratios of arm means (16) — Check, likely Yes. Null: average effect 0** (same as the mean
difference). Unadjusted, each estimand is a smooth, strictly monotone function of the two arm means (OR = 1 ⇔
p₁ = p₀), so the weak null is the mean-difference weak null and a delta-method / sandwich SE gives the Wu & Ding
guarantee. With covariates, the collapsible log-link and G-computation estimators (log RR, log rate ratio, RR) still
target the marginal ratio under randomization; the non-collapsible ones (logit, probit, beta, fractional logit)
target a conditional coefficient and fall back to group B's null.

| Classes | SE | Covariates passed |
|---|---|---|
| `InferenceIncidLogRegr`, `InferenceIncidProbitRegr`, `InferencePropFractionalLogit` | sandwich (HC0/HC2) | → group B null |
| `InferencePropBetaRegr` | sandwich (HC0/HC1 only: likelihood tier, §2d) | → group B null |
| `InferenceIncidLogBinomial`, `InferenceIncidModifiedPoisson`, `InferenceCountPoisson`, `InferenceCountQuasiPoisson`, `InferenceCountRobustPoisson`, `InferenceCountNegBin` | sandwich | still average-effect null (log link, collapsible) |
| `InferenceIncidGCompRiskRatio` | delta-method / sandwich | still average-effect null (marginal by construction) |
| `InferenceIncidKKGEE`, `InferencePropKKGEE`, `InferenceCountPoissonKKGEE`, `InferenceIncidKKModifiedPoisson`, `InferenceIncidKKGCompRiskRatio` | GEE / pair-cluster sandwich | as above, **and** subject to the KK design question (§2b) |

To move to Yes: prove (or cite) that the class's SE is consistent for the randomization variance of its estimator
(TODO-1), and pass plan test 3 on that estimand.

**B. Conditional / non-collapsible coefficients (26) — Yes. Null: the working model's limiting treatment
coefficient is 0** (the "projection" null). **Corrected 2026-12-01 (§2c finding 2):** this section first said the gain
was validity under the distributional null (y(1), y(0) equal in distribution given covariates). That null is already
handled by the raw statistic: under it w is independent of (x, y), so any permutation test is exact (confirmed: every
*dist* cell ≤ 0.055). What a sandwich-studentized statistic adds is validity when the coefficient's limit is 0 but the
arms still differ, e.g. in spread (DiCiccio & Romano 2017; Rosenblum & van der Laan 2009 for the robust-SE argument);
the randomization test keeps sharp-null exactness. The help page must say it tests the
projection null, **not** "average effect 0". Two conditions before a class switches: it has a sandwich SE (several GLMM/CLMM
classes report only a model-based SE; add one or leave the class on `"estimate"`), and its KK subset clears §2b.
**Update 2026-12-02 (§2d):** the 9 random-effects classes in this group (the KK GLMM / CLMM and
`IncidKKCondLogitGLMMOneLik`) get a CR0/CR1 cluster sandwich on per-cluster marginal-likelihood scores
(v1.1.0-TODO-294 TODO-11; CR0–CR3 for `ContinKKGLMM`), so they stay in group B and wait on §2b. The non-KK
likelihood-tier classes get HC0/HC1 only and switch after TODO-7d.

| Family | Classes |
|---|---|
| conditional logit (KK) | `InferenceIncidKKCondLogitOneLik`, `InferenceIncidKKCondLogitGLMMOneLik` |
| hurdle / zero-inflated | `InferenceCountHurdlePoisson`, `InferenceCountHurdleNegBin`, `InferenceCountZeroInflatedPoisson`, `InferenceCountZeroInflatedNegBin`, `InferencePropZeroOneInflatedBetaRegr` |
| KK conditional count / proportion | `InferenceCountKKCondPoissonOneLik`, `InferenceCountKKHurdlePoissonOneLik`, `InferenceCountKKGLMM`, `InferencePropKKGLMM` |
| ordinal link models | `InferenceOrdinalPropOddsRegr`, `InferenceOrdinalPartialProportionalOddsRegr`, `InferenceOrdinalAdjCatLogitRegr`, `InferenceOrdinalKKCondAdjCatLogitRegr`, `InferenceOrdinalContRatioRegr`, `InferenceOrdinalCloglogRegr`, `InferenceOrdinalCauchitRegr`, `InferenceOrdinalOrderedProbitRegr`, `InferenceOrdinalStereotypeLogitRegr`, `InferenceOrdinalKKGEE`, `InferenceOrdinalKKGLMM`, `InferenceOrdinalKKCLMM`, `InferenceOrdinalKKCLMMCloglog`, `InferenceOrdinalKKCLMMCauchit`, `InferenceOrdinalKKCLMMProbit` |

**Default (decided 2026-12-01, owner,
[DECISION-v1.1.0-TODO-289b](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-289b)):** a group B
class defaults to `"studentized"` once it has a sandwich SE and, if it is a KK class, once its design clears §2b. Until
both hold it keeps `"estimate"`. Its help page names the projection null (§2c finding 2).

**C. Quantiles and ranks (8) — Check. Null and statistic named per class:**

| Classes | Weak null | Studentized statistic and SE | Theory |
|---|---|---|---|
| `InferenceContinQuantileRegr`, `InferencePropQuantileRegr` (no covariates) | equal arm quantiles at level τ | difference of sample quantiles / kernel-density SE (Hall–Sheather bandwidth) | Chung & Romano 2013 |
| same, with covariates; `InferenceContinKKQuantileRegrOneLik`, `InferencePropKKQuantileRegrOneLik` | group B null | quantile-regression coefficient / `rq` "nid" sandwich SE | as group B; KK subset also §2b |
| `InferenceAllSimpleWilcox`, `InferenceOrdinalRidit`, `InferenceOrdinalJonckheereTerpstraTest` (two arms = Mann–Whitney) | P(Y₁ > Y₀) + ½P(Y₁ = Y₀) = ½ | Brunner–Munzel statistic (Mann–Whitney effect / its rank-based SE) | Brunner & Munzel 2000; Chung & Romano 2013 |
| `InferenceOrdinalPairedSignTest` | median of pair differences 0 | studentized sign statistic | Chung & Romano 2013 (one-sample) |

Risk: the quantile SE is unstable at small n; the studentized test must still be exact under the sharp null (it is,
for any statistic), so instability costs power, not validity. To move to Yes: pass plan test 3 with the named null.
`InferenceAllSimpleWilcox` reports a Hodges–Lehmann shift; its studentized test would test the Mann–Whitney null,
not "shift = 0", and the help page must say so.

**D. Censored survival (13) — Check (revised 2026-12-02; was "No"). Keep `"estimate"` until each row is verified.**

*Correction (agent, 2026-12-02).* This group first said censoring rules studentizing out. That holds for Wu & Ding's
finite-population theorem, which has no censoring, but not for the superpopulation studentized-permutation results,
which cover right-censored two-sample data, including **unequal censoring between arms**: Janssen & Mayer (2001),
Brendel, Janssen, Mayer & Pauly (2014), Ditzhaus & Friedrich (2020), and for RMST Ditzhaus, Yu & Xu (2023). Horiguchi &
Uno (2020) show the *unstudentized* RMST permutation test fails under unequal censoring, which is exactly the
weak-null failure studentizing repairs. (References verified 2026-12-02; whether each theorem's conditions
cover our estimators is TODO-7g.) What censoring changes is *which* null
is controlled, and the conditions:
- **Conditions:** censoring independent of the event time within each arm (given covariates for the regression
  classes). Informative censoring voids every weak-null guarantee (the raw test stays exact only under a sharp null on both
  event and censoring times). The SE must be consistent for the
  estimator's variance with arm-specific censoring (KM / Greenwood per arm, or the Lin–Wei robust sandwich).
- **Estimands whose limit does not depend on censoring:** RMST to τ, survival at t, KM median, provided τ / t lies
  within both arms' follow-up. The null is censoring-free, the cleanest case.
- **Estimands whose limit does depend on censoring:** a Cox coefficient under non-proportional hazards (the
  Struthers–Kalbfleisch limit), Weibull / AFT under misspecification, and the logrank / Gehan functionals (their
  weights involve the at-risk process, so the censoring pattern). The controlled null is "that censoring-dependent
  functional = 0", a projection null as in group B. It is censoring-free only when the model holds (PH for Cox).

| Classes | Statistic / SE | Null controlled | Status |
|---|---|---|---|
| `InferenceSurvivalRestrictedMeanDiff` | RMST difference / per-arm KM (Greenwood-type) SE | RMST₁(τ) = RMST₀(τ) | **Check, likely Yes** (Ditzhaus, Yu & Xu 2023) |
| `InferenceSurvivalKMDiff` | KM median difference / per-arm KM-quantile SE | equal medians | Check (median SE unstable at small n, as for quantiles) |
| `InferenceSurvivalLogRank`, `InferenceSurvivalGehanWilcox` | studentized weighted logrank (variance estimated without assuming equal hazards) | weighted hazard-difference functional = 0 | Check (Janssen & Mayer 2001; Brendel et al. 2014; Ditzhaus & Friedrich 2020) |
| `InferenceSurvivalCoxPHRegr`, `InferenceSurvivalStratCoxPHRegr` | Cox coefficient / Lin–Wei robust (HC0/HC1) | limiting partial-likelihood coefficient = 0 (censoring-dependent unless PH) | Check, after v1.1.0-TODO-294 |
| `InferenceSurvivalWeibullRegr` | coefficient / score sandwich (HC0/HC1) | limiting coefficient = 0 (censoring-dependent unless the model holds) | Check, after v1.1.0-TODO-294 |
| `InferenceSurvivalKKLWACoxPHOneLik`, `InferenceSurvivalKKStratCoxPHOneLik`, `InferenceSurvivalKKWeibullMarginal`, `InferenceSurvivalGLMMWeibullFrailtyLoggammaOneLik`, `InferenceSurvivalGLMMWeibullFrailtyNormalOneLik` | coefficient / pair-cluster sandwich (CR0/CR1) | as the row above, conditional on pairs | Check, after v1.1.0-TODO-294 **and** §2b |
| `InferenceSurvivalDepCensTransformRegr` | — | — | No: dependent censoring is modelled, and whether a sandwich is valid with the copula parameter estimated is unsettled (registry note) |

To move a row to Yes, run plan test 3 with an arm-dependent censoring DGP: equal RMST (or the named functional),
unequal event-time spread, and unequal censoring rates (TODO-7g).

**— (3): no randomization test:** `InferenceIncidExactFisher`, `InferenceIncidExactZhang`,
`InferenceIncidExactBinomial` (exact conditional tests).

Not counted: the 14 legacy IVWC classes (follow their `*OneLik` sibling; never public) and `InferenceRandCustom`
(the user supplies the statistic and can studentize it). Regenerate this table from the registry when TODO-1 is done
and pin it with a test that compares the `randomization_studentized` capability list with the "Yes" rows.

### 2c. Checks run 2026-12-01 (plan TODO-7b, first pass)

Two checks, against the installed EDI 1.0.5 (no compile). Harness, job list and raw results:
`R/package_tests/studentized_rand_weak_null_prototype/` (`harness.R`, `jobs.csv`, `results_2026-12-01.csv`).

**1. SE audit (static, all 64 classes of the Yes list and groups A–C).** No class has a constructor argument that
switches its treatment SE to a sandwich; robust SEs exist only where a class computes one by construction.

**2. Weak-null size simulation.** n = 96 (24 treated, 72 control, complete randomization), 200 replicates × 49
permutations per cell, α = 0.05, sharp-null reference at δ = 0. MC SE ≈ 0.015, so > 0.085 is oversized. Three
statistics per cell: **raw** (class estimate), **own** (estimate / the class's own SE), **sand** (an external
sandwich analogue: glm HC0, `betareg` / `polr` sandwich, `rq` "nid", Brunner–Munzel). DGPs: *spread* = same target
functional, the small arm much noisier (Poisson vs NB(size 0.4) with equal means; Beta(φ 40) vs Beta(φ 1.2) at mean
0.5; N(0,1) vs N(0,9); a symmetric ordinal widening; for incidence, opposite covariate slopes with equal margins);
*dist* = y(1), y(0) drawn independently from the same conditional law (sharp null false, distributional null true).
A cell counts as a null for the class only when its big-sample pseudo-true value is < 0.4 SE at n = 96.

| Class | DGP | raw | own | sand | Reading |
|---|---|---|---|---|---|
| `AllSimpleAverageDiff` (unpooled SE) | cont spread | 0.145 | **0.060** | — | studentizing fixes it |
| `AllSimpleMeanDiffPooledVar` (pooled SE) | cont spread | 0.145 | 0.145 | — | pooled SE fixes nothing: must use the unpooled SE |
| `CountPoisson` | cnt spread | 0.220 | 0.220 | 0.090 | model SE fails; HC0 borderline |
| `CountQuasiPoisson` | cnt spread | 0.185 | 0.160 | 0.065 | model SE fails; sandwich fixes |
| `CountRobustPoisson` (own = HC0) | cnt spread | 0.240 | 0.105 | 0.105 | HC0 helps but still over at n_T = 24, heavy tail: needs HC2/HC3 |
| `CountNegBin` | cnt spread | 0.180 | 0.180 | **0.050** | sandwich fixes |
| `PropBetaRegr` | prop spread | 0.200 | 0.200 | 0.085 | sandwich fixes (borderline) |
| `PropFractionalLogit` | prop spread | 0.225 | 0.225 | **0.045** | sandwich fixes |
| `IncidLogRegr`, `IncidProbitRegr`, `IncidModifiedPoisson` | inc spread | 0.055–0.065 | 0.03–0.055 | 0.02–0.03 | equal margins: raw already fine (as theory says) |
| `IncidLogBinomial` | inc spread | 0.125 | 0.130 | 0.080 | not a clean null (pseudo-true 0.25 SE; boundary fits); inconclusive |
| `OrdinalPropOddsRegr` | ord spread | 0.200 | 0.130 | **0.045** | model SE fails; `polr` sandwich fixes |
| `OrdinalCauchitRegr` | ord spread | 0.515 | 0.370 | — | model SE fails badly |
| `OrdinalOrderedProbitRegr`, `OrdinalAdjCatLogitRegr` | ord spread | 0.110 | 0.110–0.115 | — | model SE fails |
| `OrdinalPartialProportionalOddsRegr` | ord spread | 0.205 | 0.140 | — | model SE fails |
| `ContinQuantileRegr` (own = nid) | cont spread | 0.305 | **0.050** | 0.050 | **works now** |
| `PropQuantileRegr` (own = nid) | prop spread | 0.600 | **0.055** | 0.075 | **works now** |
| `AllSimpleWilcox` (own = HL-CI-width SE) | cont spread | 0.320 | 0.130 | **0.065** (BM) | own SE fails; Brunner–Munzel works |
| `OrdinalRidit` (own = DeLong) | ord spread | 0.125 | **0.065** | 0.065 (BM) | **works now** |
| `OrdinalJonckheereTerpstraTest` (own = null-variance U) | ord spread | 0.080 | 0.080 | **0.040** (BM) | own SE fails; BM works |
| every class run on a *dist* DGP (Poisson, logit, hurdle, ZI, ZOIB, 7 ordinal) | dist | 0.025–0.055 | 0.025–0.055 | — | raw already valid under the distributional null |

Not testable here: hurdle / zero-inflated, `OrdinalContRatioRegr` and `OrdinalStereotypeLogitRegr` under *spread*
(pseudo-true 1–4.5 SE away from 0: that DGP is an alternative for those models; their rejection rates are power);
`IncidGCompRiskRatio` studentized (ratio-scale SE, harness did not centre it); `OrdinalCloglogRegr` (the installed
build fails to load it: "private method contract mismatch", matching the uncommitted edits to
`inference_ordinal_cloglog.R`); every KK class (§2b).

**Findings.**

1. **Studentizing works whenever the SE is robust, and only then.** With a sandwich / unpooled / nid / DeLong /
   Brunner–Munzel SE every true-null cell is at or near 0.05 (worst 0.09); with a model-based SE studentizing changes
   little (0.11–0.37). The owner's gate "default only once the class has a sandwich SE" (DECISION-v1.1.0-TODO-289b)
   is exactly the right condition, and it applies to the "Yes" list too.
2. **Correction to group B's rationale.** Under the distributional null the raw statistic is already valid (all
   *dist* cells ≤ 0.055): when y(1) and y(0) have the same conditional law, w is independent of (x, y) and any
   permutation test is exact. What studentizing adds in group B is validity for the weaker null "the working model's
   limiting treatment coefficient is 0" while the arms differ otherwise (e.g. in spread): the *ord spread* row
   (raw 0.20 → sandwich 0.045). The owner's ruling stands; its stated benefit is this one, not the distributional
   null.
3. **HC0 is borderline at n_T = 24 with heavy tails** (0.09–0.105). Use HC2 (or HC3) for GLM-type classes, as for
   Lin.
4. **Binary outcomes gain little unadjusted**: under the weak null the two arms' margins are equal, so the raw test is
   already valid; the gain is for counts, proportions, continuous, ordinal and quantile/rank estimands.

**Status after the checks** (supersedes the §2a statuses where they differ; refined again by §2d):

| Status | Classes |
|---|---|
| **Yes, ready now** (robust SE in place; default `"studentized"`) | `AllSimpleAverageDiff`, `ContinLin` (HC2), `IncidRiskDiff` (HC0), `IncidWald`, `IncidMiettinenNurminenRiskDiff`, `IncidCMH`, `IncidGCompRiskDiff`, `PropGCompMeanDiff`, `IncidModifiedPoisson`, `ContinQuantileRegr`, `PropQuantileRegr`, `OrdinalRidit`; moved from "Yes after an SE fix" on 2026-12-16 (v1.1.0-TODO-294 TODO-7, the SE fix landed: the resampling worker hooks compute any of the class's `edi_wald()` sandwich types per replicate, `se = "HC2"` / `"HC3"` / CR types): `AllSimpleMeanDiffPooledVar` (HC2 = the unpooled SE), `ContinOLS` (HC2), `IncidBinomialIdentityRiskDiff`, `CountRobustPoisson` (HC2 / HC3), group A `IncidLogRegr`, `IncidProbitRegr`, `PropFractionalLogit`, `IncidLogBinomial`, `CountPoisson`, `CountQuasiPoisson`, `CountNegBin` (all seven HC types and the CR types); moved 2026-12-16 after the tier-3 HC1 size runs above (TODO-7d; HC1 from v1.1.0-TODO-294 plan TODO-5): `PropBetaRegr`, `OrdinalPropOddsRegr`, `OrdinalPartialProportionalOddsRegr`, `OrdinalAdjCatLogitRegr`, `OrdinalOrderedProbitRegr`, `OrdinalGCompMeanDiff` (HC1; n_min grid not run). The statistic itself is TODO-2 (not built), so the default switch still waits on TODO-2 and TODO-8 |
| **Yes after an SE fix** (default switches when the fix lands; the fixes are `hc_sandwich_standard_errors_all_classes.md`, v1.1.0-TODO-294; the tier 1-2 classes moved to "Yes" 2026-12-16, six tier-3 classes the same day after TODO-7d) | `IncidNewcombeRiskDiff` (**has no SE**: add the unpooled one, TODO-7e). Tier 3 with HC1 in place (2026-12-16) but not "Yes": **failed the TODO-7d size gate** `OrdinalCauchitRegr` (HC1 0.21 / 0.15 at n_T = 24 / 48) and `ContinRobustRegr` (0.125 / 0.10; DECISION-v1.1.0-TODO-294at); **size not measurable on the harness cells** (no weak-null cell: the *spread* DGP is an alternative for them, or the pseudo-true is unmeasured) `CountHurdleNegBin`, `CountZeroInflatedNegBin` (its HC1 now uses the negative-binomial scores, no longer the silent model-vcov fallback), `PropZeroOneInflatedBetaRegr`, `OrdinalContRatioRegr`, `OrdinalStereotypeLogitRegr`, `OrdinalCloglogRegr` |
| **Yes with a different statistic** | `AllSimpleWilcox`, `OrdinalJonckheereTerpstraTest`: studentize with Brunner–Munzel, not the class's own SE |
| **Yes for the sandwich part already present, null check pending** | `CountHurdlePoisson`, `CountZeroInflatedPoisson` (count-block sandwich exists; no *spread* null was constructible for them, *dist* passes); `IncidGCompRiskRatio` (delta-HC0 exists; rerun centred on log RR) |
| **KK (§2b)** | every KK class, incl. those with a GEE / cluster sandwich already (`IncidKKGEE`, `PropKKGEE`, `CountPoissonKKGEE`, `IncidKKModifiedPoisson`, `IncidKKGCompRiskRatio`, `OrdinalKKGEE`, KK quantile); `IncidExtendedRobins` (its own docs say its SE is anti-conservative on pairs) |
| **Blocked** | `OrdinalCloglogRegr` (rerun once the installed build loads it) |

**Rerun 2026-12-16 with EDI's own sandwich types** (v1.1.0-TODO-294 TODO-7, HC plan test 5;
`harness_hc_types.R`, results `res_hc/job_<job>_nT24.csv`): same cells, n = 96, n_T = 24, 200 replicates × 49
permutations, the statistic estimate / SE with the SE from the resampling worker hook
(`edi_studentized_replicate_se()`, the class's sandwich implementation) for HC0, HC2 and HC3. MC SE ≈ 0.015-0.02;
no draw dropped (non-finite SE) in any cell.

| Class (cell) | raw | own | HC0 | HC2 | HC3 |
|---|---|---|---|---|---|
| `CountPoisson` (cnt spread) | 0.190 | 0.195 | 0.075 | 0.070 | 0.065 |
| `CountQuasiPoisson` (cnt spread) | 0.180 | 0.175 | 0.080 | 0.080 | 0.080 |
| `CountRobustPoisson` (cnt spread) | 0.175 | 0.085 (= HC0) | 0.085 | 0.085 | 0.085 |
| `CountNegBin` (cnt spread) | 0.170 | 0.170 | 0.040 | 0.040 | 0.040 |
| `PropFractionalLogit` (prop spread) | 0.200 | 0.200 | 0.070 | 0.070 | 0.070 |

Reading: every sandwich type brings the model-SE size (0.17-0.20) down to 0.04-0.085, at or within about 2 MC SE of
0.05. HC2 and HC3 are no better than HC0 here: in a permutation test the observed statistic and every permuted one
are studentized by the same type, and with n = 96 and three coefficients the leverage factors (1 - h_ii)^(-1/2) or
^(-1) are nearly the same on every permutation (h_ii ≈ 3/96), so the ranks barely move (on four of the five cells
the rejection rate did not move at all). Finding 3's 0.09-0.105 for HC0 came from the external glm
HC0 on other seeds; this run puts HC0 at 0.075-0.085 on the same cells. So HC2 / HC3 remain the right default
for the Wald interval (normal / t reference), but they do not by themselves fix a residual oversize of the
randomization test at n_T = 24; `CountRobustPoisson` and `CountQuasiPoisson` (0.08-0.085) are the borderline cells.

**Tier-3 HC1 size runs 2026-12-16** (TODO-7d, v1.1.0-TODO-294 plan TODO-7; `harness_hc_types.R` with
`HC_HARNESS_SE=HC0,HC1`, `HC_HARNESS_NT=24,48`; per-cell results `res_hc/job_<job>_nT<n_T>[_b].csv`, gitignored). The
tier-3 classes with a constructible weak null, on the §2c *spread* cells: `prop_spread` (beta regression), `ord_spread`
(the ordinal regressions and the ordinal G-computation, whose mean scores are equal across the arms), `cont_spread`
(robust regression: both arms symmetric about 0, so the M-estimator's location shift is 0; new job 49; ordinal
G-computation is new job 48). n = 4 n_T (control arm 3x, the n_min rule of TODO-7), complete randomization, r = 39
permutations per data set (the smallest r whose two-sided p-value can reach 0.05), alpha = 0.05, wall-clock budget
720 s per cell at n_T = 24 and 330 s (plus a 230 s top-up run with new seeds, pooled) at n_T = 48, so the number of data
sets differs by cell; the 2026-12-01 pseudo-true values of these cells are within 0.2 SE of 0 at n = 96 (robust
regression and G-computation: 0 by symmetry). Statistic estimate / SE with the SE from the resampling worker hook
(`edi_studentized_replicate_se()`); "class SE" is `"class_default"`. No null draw was dropped and no observed SE failed
in any cell. HC0 and HC1 give identical rejection rates by construction: within a permutation test n and k are fixed,
so HC1 = HC0 times one constant on the observed and every permuted statistic, and the ranks do not change (the same
holds for CR0b / CR1 against CR0a on a fixed cluster structure).

| class | n_T | data sets | raw | class SE | HC0 | HC1 | MC SE (HC1)† | dropped draws mean / max | observed-SE failures |
|---|---|---|---|---|---|---|---|---|---|
| `ContinRobustRegr` | 24 | 400 | 0.448 | 0.438 | 0.125 | 0.125 | 0.017 | 0.000 / 0.000 | 0 |
| `ContinRobustRegr` | 48 | 90 | 0.489 | 0.489 | 0.100 | 0.100 | 0.032 | 0.000 / 0.000 | 0 |
| `OrdinalAdjCatLogitRegr` | 24 | 257 | 0.132 | 0.128 | 0.027 | 0.027 | 0.014 | 0.000 / 0.000 | 0 |
| `OrdinalAdjCatLogitRegr` | 48 | 60 | 0.200 | 0.200 | 0.100 | 0.100 | 0.039 | 0.000 / 0.000 | 0 |
| `OrdinalCauchitRegr` | 24 | 400 | 0.537 | 0.362 | 0.210 | 0.210 | 0.020 | 0.000 / 0.000 | 0 |
| `OrdinalCauchitRegr` | 48 | 82 | 0.549 | 0.378 | 0.146 | 0.146 | 0.039 | 0.000 / 0.000 | 0 |
| `OrdinalGCompMeanDiff` | 24 | 400 | 0.210 | 0.147 | 0.065 | 0.065 | 0.012 | 0.000 / 0.000 | 0 |
| `OrdinalGCompMeanDiff` | 48 | 122 | 0.197 | 0.139 | 0.049 | 0.049 | 0.020 | 0.000 / 0.000 | 0 |
| `OrdinalOrderedProbitRegr` | 24 | 400 | 0.140 | 0.133 | 0.055 | 0.055 | 0.011 | 0.000 / 0.000 | 0 |
| `OrdinalOrderedProbitRegr` | 48 | 81 | 0.136 | 0.111 | 0.012 | 0.012 | 0.024 | 0.000 / 0.000 | 0 |
| `OrdinalPartialProportionalOddsRegr` | 24 | 226 | 0.212 | 0.168 | 0.049 | 0.049 | 0.014 | 0.000 / 0.000 | 0 |
| `OrdinalPartialProportionalOddsRegr` | 48 | 74 | 0.230 | 0.176 | 0.054 | 0.054 | 0.026 | 0.000 / 0.000 | 0 |
| `OrdinalPropOddsRegr` | 24 | 145 | 0.193 | 0.159 | 0.048 | 0.048 | 0.018 | 0.000 / 0.000 | 0 |
| `OrdinalPropOddsRegr` | 48 | 112 | 0.286 | 0.223 | 0.045 | 0.045 | 0.021 | 0.000 / 0.000 | 0 |
| `PropBetaRegr` | 24 | 118 | 0.195 | 0.212 | 0.068 | 0.068 | 0.023 | 0.000 / 0.000 | 0 |
| `PropBetaRegr` | 48 | 176 | 0.165 | 0.165 | 0.028 | 0.028 | 0.016 | 0.000 / 0.000 | 0 |

† MC SE = sqrt(p (1 - p) / data sets) at the larger of the HC1 rate and 0.05.

Reading (gate: size <= 0.05 + 2 MC SE):
- **Pass at n_T = 24 and 48:** `PropBetaRegr`, `OrdinalPropOddsRegr`, `OrdinalPartialProportionalOddsRegr`,
  `OrdinalAdjCatLogitRegr`, `OrdinalOrderedProbitRegr`, `OrdinalGCompMeanDiff`. HC1 brings the model-SE size
  (0.11-0.29) to 0.01-0.07, except the adjacent-category logit at n_T = 48 (0.10 on 60 data sets, MC SE 0.039, inside
  the gate but imprecise; 0.027 at n_T = 24 on 257). They move to "Yes" below. Their n_min (the full {10, 15, 20, 30, 48} grid with the power
  cell of TODO-7) is not measured yet; n_T = 24 is the smallest size checked.
- **Fails: `OrdinalCauchitRegr`**, 0.21 at n_T = 24 (MC SE 0.020) and 0.15 at n_T = 48 (MC SE 0.039; gate 0.128);
  class SE 0.36-0.38, raw 0.54-0.55. The sandwich cuts the oversize by more than half but the test stays well above
  0.05; the cauchit fit's heavy-tailed estimates on this cell (also seen 2026-12-01) are the likely cause. Keeps
  `"estimate"`.
- **Fails at n_T = 24: `ContinRobustRegr`**, HC1 0.125 (MC SE 0.017; class SE 0.44, raw 0.45); 0.10 at n_T = 48 (MC
  SE 0.032), formally inside the gate (0.114) but not clearly at 0.05. Keeps `"estimate"`; minimum-n rule for the
  owner ([DECISION-v1.1.0-TODO-294at](../../future_release_plans/PENDING_DECISIONS.md#DECISION-v1.1.0-TODO-294at)).
- Not run (no weak-null cell constructible here, as on 2026-12-01: the *spread* DGP is an alternative for the hurdle /
  zero-inflated models, `OrdinalContRatioRegr` and `OrdinalStereotypeLogitRegr`; ZOIB has only a *dist* cell;
  `OrdinalCloglogRegr`'s *spread* pseudo-true is unmeasured, asymmetric link): `CountHurdlePoisson`,
  `CountHurdleNegBin`, `CountZeroInflatedPoisson`, `CountZeroInflatedNegBin`, `PropZeroOneInflatedBetaRegr`,
  `OrdinalContRatioRegr`, `OrdinalStereotypeLogitRegr`, `OrdinalCloglogRegr`. Their HC1 now exists; their size gate
  stays open.

### 2d. Re-audit against the robust-SE registry (2026-12-02)

The registry now records, per class, the SE it reports today (`robust_se_current`), the HC types it computes
(`hc_types_supported`), and the HC / CR types `hc_sandwich_standard_errors_all_classes.md` (v1.1.0-TODO-294) can give
it (`hc_types_applicable`, `cr_types_applicable`; `EDI:::EDI_INFERENCE_ROBUST_SE_PROPERTIES`). Crossing those with
§2a–§2c gives the table below. **It supersedes the §2c status table.** `hc_types_supported` is hand-maintained until
v1.1.0-TODO-294's parity tests pin it; "ready now" still rests on the §2c simulations, not on the registry.

| Studentized test | n | Classes and the SE the statistic uses |
|---|---|---|
| **Ready now** | 12 | `AllSimpleAverageDiff`, `IncidWald`, `IncidMiettinenNurminenRiskDiff` (unpooled Neyman); `ContinLin` (HC2); `IncidRiskDiff`, `IncidModifiedPoisson` (HC0, → HC2 when v1.1.0-TODO-294 lands); `IncidGCompRiskDiff`, `PropGCompMeanDiff` (delta-HC0); `IncidCMH` (stratified Neyman); `ContinQuantileRegr`, `PropQuantileRegr` (`nid`); `OrdinalRidit` (DeLong) |
| **After v1.1.0-TODO-294, HC2/HC3 available** | 12 | `AllSimpleMeanDiffPooledVar` (HC2 = unpooled Neyman), `ContinOLS`, `IncidBinomialIdentityRiskDiff`, `CountRobustPoisson`, `IncidLogRegr`, `IncidProbitRegr`, `IncidLogBinomial`, `PropFractionalLogit`, `CountPoisson`, `CountQuasiPoisson`, `CountNegBin` (tiers 1–2, all seven HC types); `IncidGCompRiskRatio` (delta-HC0 today; its log-RR null rerun is still pending) |
| **After v1.1.0-TODO-294, HC0/HC1 only** | 16 | `PropBetaRegr`, `OrdinalGCompMeanDiff`, `CountHurdlePoisson`, `CountHurdleNegBin`, `CountZeroInflatedPoisson`, `CountZeroInflatedNegBin`, `PropZeroOneInflatedBetaRegr`, the 8 non-KK ordinal regressions (`PropOdds`, `PartialProportionalOdds`, `AdjCatLogit`, `ContRatio`, `Cloglog`, `Cauchit`, `OrderedProbit`, `StereotypeLogit`), `ContinRobustRegr` (also still the §2a estimand check). Likelihood tier: no hat matrix, so no HC2+. **Gate: TODO-7d.** 2026-12-16: HC0 / HC1 shipped on all 16 (v1.1.0-TODO-294 plan TODO-5) and the TODO-7d runs at n_T = 24 / 48 (§2c) **pass** `PropBetaRegr`, `OrdinalPropOddsRegr`, `OrdinalPartialProportionalOddsRegr`, `OrdinalAdjCatLogitRegr`, `OrdinalOrderedProbitRegr`, `OrdinalGCompMeanDiff` (now "ready" for the HC1 statistic once TODO-2 ships), **fail** `OrdinalCauchitRegr`, `ContinRobustRegr` (keep `"estimate"`), and cannot be run on the harness's cells for the other 8 (gate open) |
| **Different statistic** | 2 | `AllSimpleWilcox`, `OrdinalJonckheereTerpstraTest`: Brunner–Munzel |
| **Borrowed SE** | 1 | `IncidNewcombeRiskDiff`: closed-form interval, no SE of its own, and v1.1.0-TODO-294 rates it not applicable. The statistic studentizes with `IncidWald`'s unpooled Neyman SE (same estimand, p̂₁ − p̂₀). **TODO-7e** |
| **KK, pair-aware robust SE available; waits on §2b** | 29 | `BaiAdjustedTKK14`, `BaiAdjustedTKK21` (Bai–Romano–Shaikh); `ContinKKOLSOneLik` (reports HC2 today, **must studentize with CR2** on pairs); `IncidKKGEE`, `PropKKGEE`, `CountPoissonKKGEE`, `IncidKKModifiedPoisson`, `IncidKKGCompRiskDiff`, `IncidKKGCompRiskRatio` (CR0 today, CR2/CR3 after v1.1.0-TODO-294); `OrdinalKKGEE`, `IncidKKCondLogitOneLik`, `OrdinalKKCondAdjCatLogitRegr`, `ContinKKRobustRegrOneLik` (CR0/CR1 after v1.1.0-TODO-294; the last also has the estimand check); `CountKKCondPoissonOneLik`, `CountKKHurdlePoissonOneLik` (already robust: `jackknife_max` = max(model SE, delete-one-matched-set jackknife SE), a pair-cluster jackknife close to CR3 and conservative); `OrdinalPairedSignTest` (studentized sign statistic); `IncidExtendedRobins` (its design SE is anti-conservative on pairs: use CR2 or the pair jackknife instead); the 9 random-effects classes `ContinKKGLMM` (CR0–CR3: the LMM has a GLS hat matrix), `CountKKGLMM` (already robust: pair jackknife), `PropKKGLMM`, `OrdinalKKGLMM`, `OrdinalKKCLMM`, `OrdinalKKCLMMCloglog`, `OrdinalKKCLMMCauchit`, `OrdinalKKCLMMProbit`, `IncidKKCondLogitGLMMOneLik` (CR0/CR1 on per-cluster scores of the marginal likelihood, v1.1.0-TODO-294 TODO-11; projection null); `ContinKKQuantileRegrOneLik`, `PropKKQuantileRegrOneLik` (`nid` ignores the pairing: Parente & Santos Silva 2016 pair-cluster sandwich, v1.1.0-TODO-294 TODO-12); `IncidKKNewcombeRiskDiff` (paired risk-difference variance from the discordant pairs, TODO-7f) |
| **Censored survival: Check** | 13 | group D, revised 2026-12-02 (was "No"). Studentized permutation tests are asymptotically valid on right-censored data with arm-dependent censoring (Janssen & Mayer 2001; Ditzhaus, Yu & Xu 2023 for RMST); the null is censoring-free for RMST / survival at t / median, censoring-dependent for Cox, Weibull and the logrank family. `DepCensTransformRegr` stays No. Gate: TODO-7g (KK ones also §2b) |
| **No randomization test** | 3 | `IncidExactFisher`, `IncidExactZhang`, `IncidExactBinomial` |

Total 88. Changes from §2a–§2c:
1. **Group B keeps its random-effects classes** (corrected 2026-12-02; a first draft of this section dropped them). A
   OneLik GLMM / CLMM fit integrates each pair's random effect out separately, so each pair (and each reservoir
   subject) contributes its own marginal-likelihood score; summing scores per cluster with the observed information
   as bread is a valid cluster sandwich (`merDeriv` + `sandwich` for `lme4`). They get CR0/CR1 (CR0–CR3 for the LMM)
   from v1.1.0-TODO-294 TODO-11 and wait on §2b like the other KK classes.
2. **The KK quantile classes** get a pair-cluster quantile sandwich (Parente & Santos Silva 2016; v1.1.0-TODO-294
   TODO-12), and `IncidKKNewcombeRiskDiff` the paired risk-difference variance (TODO-7f). No KK class is left without
   a pair-aware robust SE.
3. **16 classes get HC0/HC1 at best.** §2c finding 3 showed HC0 oversized at n_T = 24 (0.09–0.105); HC1 is HC0 times
   n/(n − p), a small correction. Their default switch is gated on TODO-7d.
4. **`PropBetaRegr`** gets HC0/HC1, not HC2 (§2a group A said "HC0/HC2"; betareg has no hat matrix in our fit).
5. **`IncidNewcombeRiskDiff`** gets its SE here (TODO-7e), not from v1.1.0-TODO-294.
6. **KK classes studentize with the cluster SE** (CR2, or the pair jackknife), never a per-subject HC type, which would
   ignore the pairing. `ContinKKOLSOneLik`'s HC2 and `IncidExtendedRobins`' design SE are replaced for the statistic.
7. **`CountKKCondPoissonOneLik` and `CountKKHurdlePoissonOneLik` already have a robust SE** (the pair jackknife), so
   they wait only on §2b, not on v1.1.0-TODO-294.

**Which HC tier gives the weak-null property.** All of them, asymptotically. The Wu & Ding guarantee (exact under the
sharp null, asymptotically conservative under the weak null) needs an SE that is consistent for, or conservative for,
the estimator's randomization variance under heterogeneous effects. Every HC0–HC5 / HC4m and CR0–CR3 sandwich is; the
model-based ("classical") SE is not (§2c: 0.11–0.37 at α = 0.05). The tier decides two other things:
- **The null tested.** A collapsible estimand (identity / log link, G-computation, unadjusted contrasts) tests the
  average effect. A non-collapsible coefficient (logit, probit, beta, fractional logit with covariates; every tier 3
  model) tests the projection null: the working model's limiting treatment coefficient is 0.
- **Small-sample quality.** HC2 is exactly the Neyman variance for the difference in means; Lin + HC2 is conservative
  (Zhao & Ding 2021); HC3 is more conservative still. HC0 was oversized at n_T = 24 (0.09–0.105, §2c finding 3), and
  HC1 only rescales it. So tiers 1–2 (HC2/HC3 available) are on firm ground. Tier 3 (HC0/HC1 only) is asymptotically
  valid but gated on TODO-7d.

The statistic uses the SE named by the spec's `se` (HC plan design point 1; an argument of each call, not object
state). `se = "auto"` resolves to the same registry `se_type_default` as `edi_wald(se = "auto")`, so a bare
randomization call and a bare Wald call studentize with the same SE. Its default is the one DECISION-v1.1.0-TODO-294 ruled on 2026-12-02 (HC2
on tiers 1–2, HC1 on tier 3, CR2 or else CR1 on clusters), which is the second column below. A user who sets a
non-robust type (`"classical"`) gets a studentized statistic without the weak-null guarantee; print/summary say so
(§1, "Always state the statistic and the null").

| Tier (v1.1.0-TODO-294) | SE for the statistic | Null controlled | Classes | When |
|---|---|---|---|---|
| **1. Linear** | HC2 (= Neyman); HC3 if a conservative SE is wanted | average effect | `AllSimpleAverageDiff`, `AllSimpleMeanDiffPooledVar`, `ContinOLS`, `ContinLin`, `IncidRiskDiff` | `AllSimpleAverageDiff` (Neyman), `ContinLin`, `IncidRiskDiff` now; `PooledVar`, `OLS` after v1.1.0-TODO-294 |
| **2. GLM, collapsible** (identity / log link, G-computation) | HC2/HC3; delta method for G-computation | average effect (marginal RD / RR / rate ratio) | `IncidBinomialIdentityRiskDiff`, `IncidLogBinomial`, `IncidModifiedPoisson`, `CountPoisson`, `CountQuasiPoisson`, `CountRobustPoisson`, `CountNegBin`, `IncidGCompRiskDiff`, `IncidGCompRiskRatio`, `PropGCompMeanDiff` | `ModifiedPoisson`, `GCompRiskDiff`, `PropGCompMeanDiff` now (HC0); the rest after v1.1.0-TODO-294 (`GCompRiskRatio` also after its log-RR rerun) |
| **2. GLM, non-collapsible** | HC2/HC3 | average effect unadjusted; projection null with covariates | `IncidLogRegr`, `IncidProbitRegr`, `PropFractionalLogit` | after v1.1.0-TODO-294 |
| **3. Likelihood** | HC1 (HC0/HC1 only) | projection null (`OrdinalGCompMeanDiff`: average effect on the score scale) | `PropBetaRegr`, `PropZeroOneInflatedBetaRegr`, `OrdinalGCompMeanDiff`, `CountHurdlePoisson`, `CountHurdleNegBin`, `CountZeroInflatedPoisson`, `CountZeroInflatedNegBin`, the 8 non-KK ordinal regressions, `ContinRobustRegr`† | after v1.1.0-TODO-294 TODO-5 **and** TODO-7d |
| **3. Likelihood, censored** | Lin–Wei robust / score sandwich (HC0/HC1) | limiting coefficient = 0; censoring-dependent unless the model holds (PH for Cox) | `SurvivalCoxPHRegr`, `SurvivalStratCoxPHRegr`, `SurvivalWeibullRegr` | Check: after v1.1.0-TODO-294 TODO-5 and TODO-7g |
| **4. Cluster (KK pairs)** | CR2/CR3 or the pair jackknife; CR0/CR1 (CR1 preferred) where no hat matrix | average effect (GEE, OLS, G-computation) or projection null (conditional models), conditional on the pairs | CR0–CR3: `ContinKKOLSOneLik`, `IncidKKGEE`, `PropKKGEE`, `CountPoissonKKGEE`, `IncidKKModifiedPoisson`, `IncidKKGCompRiskDiff`, `IncidKKGCompRiskRatio`. CR0/CR1: `OrdinalKKGEE`, `IncidKKCondLogitOneLik`, `OrdinalKKCondAdjCatLogitRegr`, `ContinKKRobustRegrOneLik`†. Pair jackknife: `CountKKCondPoissonOneLik`, `CountKKHurdlePoissonOneLik`, `CountKKGLMM`. Marginal-likelihood cluster sandwich (TODO-11): `ContinKKGLMM` (CR0–CR3), `PropKKGLMM`, `OrdinalKKGLMM`, the 4 `OrdinalKKCLMM*`, `IncidKKCondLogitGLMMOneLik` (CR0/CR1). Pair-cluster quantile sandwich (TODO-12): `ContinKKQuantileRegrOneLik`, `PropKKQuantileRegrOneLik` | §2b (TODO-7c): KK14 expected yes; KK21 / KK21stepwise open. CR0/CR1-only classes also need the TODO-7d check |
| **4. Cluster, censored** | pair-cluster score sandwich (CR0/CR1) | as tier 3 censored, conditional on the pairs | `SurvivalKKLWACoxPHOneLik`, `SurvivalKKStratCoxPHOneLik`, `SurvivalKKWeibullMarginal`, `SurvivalGLMMWeibullFrailtyLoggammaOneLik`, `SurvivalGLMMWeibullFrailtyNormalOneLik` | Check: after v1.1.0-TODO-294, TODO-7g and §2b |
| **Not applicable, own robust SE** | that SE | as named per class (§2a group C) | stratified Neyman: `IncidCMH`, `IncidExtendedRobins` (on KK pairs: CR2 or the pair jackknife instead). Unpooled Neyman: `IncidWald`, `IncidMiettinenNurminenRiskDiff`, `IncidNewcombeRiskDiff` (borrowed, TODO-7e). `nid`: `ContinQuantileRegr`, `PropQuantileRegr`. DeLong / Brunner–Munzel: `OrdinalRidit`, `AllSimpleWilcox`, `OrdinalJonckheereTerpstraTest`. Pair-based: `BaiAdjustedTKK14`, `BaiAdjustedTKK21`, `OrdinalPairedSignTest`, `IncidKKNewcombeRiskDiff` (paired RD variance, TODO-7f). Censored, per-arm KM: `SurvivalRestrictedMeanDiff`, `SurvivalKMDiff`; studentized weighted logrank: `SurvivalLogRank`, `SurvivalGehanWilcox` | mostly now; Wilcox / JT after Brunner–Munzel; Newcombe after TODO-7e; KK ones after §2b; survival ones after TODO-7g |
| **No** | — | raw estimate only (sharp null) | `SurvivalDepCensTransformRegr` (sandwich validity with the copula parameter estimated is unsettled); the 3 exact tests have no randomization test at all | — |

† M-estimator: its location-shift estimand differs from the average effect under heterogeneity; §2a estimand check
still open. Legacy IVWC classes follow their `*OneLik` sibling. Once TODO-2 lands, pin this table with a registry test:
each class's `randomization_studentized` capability and default must match its row, and its SE for the statistic
must be one its registry `hc_types_applicable` / `cr_types_applicable` / `robust_se_current` allows (extends plan
test 1).

### 2b. The KK design question (gates every KK class above)

Studentizing needs the treatment's randomization law to be the same whatever the outcomes are, so that, conditional on
the design's structure, the experiment is a stratified one (pairs + reservoir) and the Wu & Ding / paired arguments
apply. The code answers this per design:

- **KK14 (`DesignSeqOneByOneKK14`):** matching uses only covariates and arrival order, never `y`
  (`design_seq_one_by_one_KK14.R`). The pair/reservoir structure does not depend on `w` under any null. Conditional on
  it, assignment is a sign flip within pairs plus Bernoulli in the reservoir, a stratified experiment. Expected
  **Yes**, with the stratified (pairs-as-strata) Neyman SE; the remaining check is that the theory covers strata of
  size 2 (it needs the pair-difference variance, which is conservative by the usual Imai 2008 argument).
- **KK21 (`DesignSeqOneByOneKK21`):** the covariate weights that define the distance are regressions of the **observed
  responses** on each covariate (`compute_weights()`). The code comment above `duplicate()` notes this is harmless
  under the sharp null (`y` is fixed, so the weights and pairs do not depend on the assignment path). Under the weak
  null `y` depends on `w`, so the pairs do too, and the conditioning argument fails. **Open**: needs new theory or a
  simulation showing size control; until then KK21 classes keep `"estimate"`.
- **KK21 stepwise:** its weights condition on `w` directly (`design_seq_one_by_one_KK21_stepwise.R:235`), so it is no
  better than KK21. **Open**, same treatment.

So the KK classes switch per design, not per class: studentized on KK14 once checked, raw estimate on KK21 /
KK21stepwise until the open question is settled.

### 3. Null draws

Under impute-then-permute (`y - δ w_obs + δ w_b`, already pinned by `test-rand-null-construction.R`), recompute both
the estimate and the SE on every draw. Reuse the BRT per-draw (estimate, SE) path: the C++ kernel for the mean
difference (add the unpooled SE to it; O(n) per draw), the reusable worker for model classes. Draws whose SE is
non-finite or zero follow the BRT studentized rules (`na.rm`, the classed NA reason, the warning once per call).

The sequential Monte Carlo early-stop path and the Phipson–Smyth `(1 + b)/(1 + n)` rule apply unchanged to `T_b`.
Cache keys for the randomization distribution are the resolved spec (unified plan §8), which includes `statistic`
and, for the studentized statistic, `se` (any call can name a different one), so a studentized and a raw
distribution, or two studentized ones with different SE types, never share a cache entry (same failure family as the stale worker cache bugs of v1.0.5).

### 4. Confidence intervals

Inverting the studentized test gives an interval for the **average** effect that is asymptotically valid under
heterogeneity and exact under a constant effect. The affine-shift reuse
(`../v1_0_5/randomization_ci_affine_shift_reuse.md`: `t0_b(δ) = t0_b(0) + δ(1 - c_b)`) applies to the numerator
only; the SE of each draw changes with δ, so each δ in the search needs its own draws (or a per-draw SE that is
quadratic in δ, which holds for the unpooled mean-difference SE and can be precomputed: `s²` of `y - δ w_obs + δ w_b`
within each arm is a quadratic in δ). Implement the quadratic form for the mean difference; fall back to fresh draws
for model classes and let `brent_ci_inversion.md` bound the number of δ evaluations.

### 5. Procedure regime

In `EDI_INFERENCE_PROCEDURE_REGIME`, the studentized randomization p-value is `finite_sample` for the sharp null and
`asymptotic` for the weak null. Record both, so calibration verdicts (v1.1.0-TODO-288) treat a sharp-null size
failure as a bug and a small-n weak-null miss as a documented threshold.

## Tests (each ships with its TODO)

1. **Old numbers on request, new default where ruled:** `statistic = "estimate"` reproduces the v1.0.x golden
   p-values and CIs for every class; for the "Yes" classes the default equals `statistic = "studentized"`; for every
   other class the default equals `"estimate"`.
2. **Sharp-null exactness:** n = 10 CRD, full enumeration; the studentized p-value's null distribution is
   super-uniform exactly (`P(p <= α) <= α` for every α on the grid).
3. **Weak-null size (the headline):** CRD, `n_T = 20`, `n_C = 80`, `y(1) ~ N(0, 4²)`, `y(0) ~ N(0, 1)` (zero average
   effect, heterogeneous). Over 2,000 replicates the raw-estimate test's size at α = 0.05 is well above 0.05; the
   studentized test's is at most 0.05 + MC error. Same for Lin with a covariate, and for a blocked design.
4. **Reference parity:** the mean-difference studentized p-value matches a hand-coded reference (explicit loop over
   `permutations`) to the bit, for supplied permutations.
5. **CI:** the studentized interval covers the average effect at ≥ nominal (minus MC error) in test 3's setting;
   the raw interval does not. The quadratic-SE shortcut equals fresh draws for the mean difference.
   **Shape of p(δ)** (added 2026-12-02): the studentized p-value has to recompute the SE at every δ, so it need
   not be monotone on either side of the estimate, and a bisection can stop at the wrong crossing. With the draws
   held fixed (supplied `permutations`, or one seed), evaluate p(δ) on a dense grid of 200 points spanning twice
   the reported interval, for the mean difference, one tier-2 GLM (logit) and one tier-3 likelihood class.
   Check that:
   - p(δ) is unimodal: non-decreasing up to its peak and non-increasing after it, allowing one Monte Carlo step
     (1/(1 + B)) of slack;
   - {δ : p(δ) > α} is a single interval;
   - the bisection endpoints agree with the grid scan to within one grid step.
   A class that fails the unimodality check gets a grid-scan fallback for its CI and a note on its help page.
6. **Refusal:** an out-of-scope class refuses `"studentized"` with its reason; capability lists agree with the
   registry.
7. **Cache separation:** a raw p-value, then a studentized one, then a raw one on the same object return the
   first-call values.
8. **Statistic and null are always stated:** for every class with a randomization test, under each allowed
   `statistic`, `print()` and `summary()` contain the statistic / SE / null line of §1, and the result's resolved
   `statistic` / `se` and its `null_label` attribute match the registry (§2d SE, estimand tag → null label). A
   class whose estimand tag has no null label fails the test, so a new class cannot ship without one.

## TODOs

- [ ] TODO-1: Verify each in-scope class's SE form (§2 table), the matched-pairs coverage of the stratified theorem,
  and the rerandomization extension cited in `../v2_0_0/rerandomization_criterion_variants.md` §D (Zhao & Ding 2024)
  before relying on it. Write the verified class list into this plan.
- [ ] TODO-2: The studentized statistic behind `edi_randomization(statistic = "studentized", se = )`: the
  `randomization_studentized` capability, `"studentized"` in the in-scope classes' class-support entries (generated
  from the capability by `R/package_tests/unified_api_golden/generate_unified_api_class_support.R`), the
  `statistic = "auto"` rule in the randomization family's hook, the refusal path (`edi_unsupported_procedure`), the
  worker hooks taking the resolved `statistic` / `se` as arguments, and the memoization key (§1, §3); tests 1, 6, 7.
  The spec arguments already exist (unified plan Phase 1). Phase 2 family (c) (randomization + bootstrap-randomization)
  owns `unified_api_family_randomization.R` while it runs (`R/package_tests/unified_api_golden/PHASE2_FILE_OWNERSHIP.md`),
  so this TODO starts after family (c) closes or routes its hook change through the coordinator; never as a new
  argument on the `compute_rand_*` methods that v1.1.0 removes (DECISION-v1.1.0-TODO-299b).
- [ ] TODO-3: Mean-difference kernel: unpooled SE per draw in C++ (targeted compile only, `EDI_UNITY=0`); tests 2,
  3, 4.
- [ ] TODO-4: Lin/OLS with HC2, blocking, clustering (after `heteroskedasticity_robust_standard_errors.md` lands HC2);
  test 3's Lin and blocked cases.
- [ ] TODO-5: CI inversion with the quadratic-SE shortcut (§4); test 5.
- [ ] TODO-6: Procedure regime entries (§5); add a weak-null studentized cell to the stress study once
  DECISION-v1.1.0-TODO-288a is ruled.
- [ ] TODO-7: Docs: the `statistic` / `se` arguments on the `edi_randomization()` spec page, a "sharp null or weak null?" paragraph in the inference vignette that
  recommends `"studentized"` when heterogeneous effects cannot be ruled out, NEWS entry, Python parity. Also:
  - The print / summary line of §1 (statistic, SE type, null, guarantee), the estimand-tag → null-label map in the
    registry, and the p-value attributes; test 8.
  - A vignette paragraph **"When to use `statistic = "estimate"`"** (added 2026-12-02, owner request). Draft:

    > The studentized statistic is the default because it is never less valid than the raw estimate: both are exact
    > under the sharp null, and only the studentized one also controls the weak null (average effect zero) when
    > effects differ across units. Choose `statistic = "estimate"` when:
    > - **You must match other software or a published analysis.** The textbook Fisher randomization test, `ri2`,
    >   Stata's `ritest` and `coin` permute the raw estimate; EDI's studentized p-value will differ from theirs on
    >   the same data.
    > - **Your question is the sharp null itself**, "the treatment affects no unit" (or "shifts every unit by δ"),
    >   and not "the average effect is zero". The raw test is exact for that question and is the classical choice.
    > - **The sample is very small and the SE is unstable**, chiefly for the quantile, median and KM-median classes,
    >   small binary samples and the HC0/HC1-only likelihood classes: fewer than **n_min** units per arm, where n_min
    >   is the per-family cutoff in the table below. Under the sharp null both tests stay exact; below n_min the
    >   studentized test loses its weak-null size control or a material share of power, so its advantage is gone.
    >
    > In every other case keep the default.

    **n_min is measured, not guessed** (TODO-7d for the HC0/HC1 likelihood classes, TODO-7b for the quantile, median
    and binary classes). For each family, run the §2c harness over n_T ∈ {10, 15, 20, 30, 48} (control arm 3×), with
    (a) the *spread* weak-null DGP and (b) a constant-shift alternative of power ≈ 0.8 for the raw test at n_T = 48.
    n_min is the smallest n_T at which the studentized test has weak-null size ≤ 0.05 + 2 MC SE **and** power
    ≥ 0.9 × the raw test's. The vignette prints the resulting per-family table. A family that passes at n_T = 10
    gets no cutoff, and the bullet drops it. If no family needs one, the bullet goes away.
    **Dropped draws** (added 2026-12-02): every row of the TODO-7b / TODO-7d tables also reports the share of null
    draws dropped because the SE was non-finite or zero (§3), as the mean over simulated data sets and the
    largest single-data-set share, for both the observed SE and the null draws. A data set whose *observed* SE
    fails can't be studentized at all; count those separately. These columns show whether a family's small-n size
    or power problem comes from SE failure (HC3 leverage near 1, `nid` density near 0, an empty binary arm)
    rather than from the reference distribution. The output always states which statistic ran and which null it
    > controls.

    Cite Wu & Ding (2021) and Chung & Romano (2013) there; mention that `compute_estimate()` is unaffected by
    `statistic` (it always reports the class's own estimate).
- [ ] TODO-7b (first pass done 2026-12-01, §2c: SE audit + size simulation; remaining: the SE fixes listed in §2c, the GComp RR rerun on the log scale, cloglog once it loads): Groups A–C of §2a: verify each class's SE (sandwich / delta-method / Brunner–Munzel / kernel-density),
  add a sandwich SE where a group B class lacks one, and run plan test 3 against each group's stated null; move
  classes from Check to Yes as they pass. Each help page names the null its studentized test controls.
  Also run the n_min grid of TODO-7 (n_T ∈ {10, 15, 20, 30, 48}, weak-null size and constant-shift power against
  the raw test) for the quantile (`nid`), KM-median and binary families, and record each family's n_min. Each
  table row carries the dropped-draw columns of TODO-7 (mean and maximum share of null draws with a non-finite or
  zero SE, and the count of data sets whose observed SE failed).
- [ ] TODO-7c: §2b: settle the KK question per design (KK14 by the stratified argument; KK21 and KK21stepwise by
  theory or a weak-null size simulation with response-dependent matching weights). Run it with the cluster SE each
  KK class will use (§2d: CR2 or the pair jackknife), not a per-subject HC type.
- [ ] TODO-7d: HC1 small-sample gate for the 16 likelihood-tier classes of §2d (HC0/HC1 only). Once v1.1.0-TODO-294
  TODO-5 lands their sandwiches, rerun the §2c harness with HC1 over the n_T grid of TODO-7's n_min rule
  ({10, 15, 20, 30, 48}; *spread* weak null plus a constant-shift power cell), which also yields this family's n_min.
  Report the dropped-draw columns of TODO-7 in every row (mean and maximum share of null draws with a non-finite or
  zero SE, and the count of data sets whose observed SE failed). A
  class whose size is within 0.05 + 2 MC SE switches to `"studentized"`; one that is oversized keeps `"estimate"`, and
  the owner decides whether to add a minimum-n rule for its default (raise a DECISION then, with the numbers).
  - 2026-12-16 (agent, v1.1.0-TODO-294 plan TODO-7), first pass at n_T = 24 and 48 only (the *spread* weak null; no
    power cell, no n_T = 10 / 15 / 20 / 30, so no n_min yet): results and design in §2c ("Tier-3 HC1 size runs").
    Pass: `PropBetaRegr`, `OrdinalPropOddsRegr`, `OrdinalPartialProportionalOddsRegr`, `OrdinalAdjCatLogitRegr`,
    `OrdinalOrderedProbitRegr`, `OrdinalGCompMeanDiff` (moved to "Yes" in §2c / §2d). Fail: `OrdinalCauchitRegr`,
    `ContinRobustRegr` (keep `"estimate"`;
    [DECISION-v1.1.0-TODO-294at](../../future_release_plans/PENDING_DECISIONS.md#DECISION-v1.1.0-TODO-294at)). No
    weak-null cell on the harness for the hurdle / zero-inflated classes, ZOIB, continuation-ratio, stereotype and
    cloglog: still open, and they need a DGP built for each model's projection null. Dropped draws: none in any cell,
    no observed-SE failure. HC0 = HC1 in a permutation test (constant factor), so TODO-7d's HC0 / HC1 question is one
    column. MC SE 0.011-0.023 on most n_T = 24 cells, 0.016-0.039 at n_T = 48 (fewer data sets in the time box).
  - Owner decision pending: [DECISION-v1.1.0-TODO-294at](../../future_release_plans/PENDING_DECISIONS.md#DECISION-v1.1.0-TODO-294at) (cauchit and robust regression fail the tier-3 HC1 size gate: keep `"estimate"` as their randomization default, add a minimum-n rule, or try another SE?).
- [ ] TODO-7e: `IncidNewcombeRiskDiff`: studentize with the unpooled Neyman SE of p̂₁ − p̂₀ (the `IncidWald` SE),
  computed per draw; the class's reported Newcombe interval is unchanged. Plan test 3 on the incidence cells.
- [ ] TODO-7f: `IncidKKNewcombeRiskDiff`: studentize with the paired risk-difference variance from the discordant-pair
  counts (Newcombe 1998 paired method; Tango 1998), with the reservoir's unpooled two-sample variance added for the
  combined estimator. It is the KK analogue of TODO-7e. Waits on §2b.
- [ ] TODO-7g: Censored survival (§2a group D). Check that the cited studentized-permutation theorems (bibliography verified 2026-12-02) cover each class's estimator and SE (Janssen & Mayer 2001;
  Brendel et al. 2014; Ditzhaus & Friedrich 2020; Ditzhaus, Yu & Xu 2023) and run plan test 3 with arm-dependent
  censoring: equal RMST (resp. the named functional), unequal event-time spread, unequal censoring rates. RMST first.
  Each help page names its null and says whether that null depends on the censoring distribution. A row that passes
  takes the studentized default by the same rule as the other classes (DECISION-v1.1.0-TODO-289 / 289b).
- [ ] TODO-8: Make `"studentized"` the default for the "Yes" classes and for each group B class as it gains a
  sandwich SE (DECISION-v1.1.0-TODO-289b; KK classes per §2b; the class list is §2d; censored survival per TODO-7g;
  `SurvivalDepCensTransformRegr` stays on `"estimate"`) (DECISION-v1.1.0-TODO-289, decided 2026-12-01):
  NEWS entry under "changed defaults" naming the classes and `edi_randomization(statistic = "estimate")` as the way back; update every
  test and reference CSV that pins a randomization p-value or CI of those classes (comprehensive_tests, calibration
  truths, benchmark reports), regenerating rather than loosening.
  - Decided 2026-12-13 (owner): on these classes the studentized default takes precedence over the score default of
    DECISION-v1.1.0-TODO-300w; score stays the default elsewhere; see [DECISION-v1.1.0-TODO-299ap](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-299ap).
  - **Unified-API Phase 5 flip 4 lands here** ([DECISION-v1.1.0-TODO-299ar](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-299ar)): the default
    switch is its own commit (unified plan R6), resolved in `edi_unified_auto_randomization_statistic()` before the
    score rule, followed by a calibration subset run; path audits and benchmarks at the release run. Enumeration treats
    the studentized statistic as not cheap unless its per-assignment SE is closed form (R6).

## References

Every entry was checked on 2026-12-02 against Crossref and the publisher page (and IDEAS/RePEc and arXiv where they
exist), with its DOI, arXiv id and RePEc handle recorded for the roxygen `@references`. Where no arXiv id or RePEc
handle is listed, none was found.

- Wu, J. and Ding, P. (2021). Randomization tests for weak null hypotheses in randomized experiments. *Journal of
  the American Statistical Association* 116(536), 1898–1913. doi:10.1080/01621459.2020.1750415.
  arXiv: [1809.07419](https://arxiv.org/abs/1809.07419).
  RePEc: [RePEc:taf:jnlasa:v:116:y:2021:i:536:p:1898-1913](https://ideas.repec.org/a/taf/jnlasa/v116y2021i536p1898-1913.html).
- Zhao, A. and Ding, P. (2021). Covariate-adjusted Fisher randomization tests for the average treatment effect.
  *Journal of Econometrics* 225(2), 278–294. doi:10.1016/j.jeconom.2021.04.007. arXiv:
  [2010.14555](https://arxiv.org/abs/2010.14555). RePEc:
  [RePEc:eee:econom:v:225:y:2021:i:2:p:278-294](https://econpapers.repec.org/RePEc:eee:econom:v:225:y:2021:i:2:p:278-294).
- Chung, E. and Romano, J. P. (2013). Exact and asymptotically robust permutation tests. *Annals of Statistics*
  41(2), 484–507. doi:10.1214/13-AOS1090. arXiv: [1304.5939](https://arxiv.org/abs/1304.5939).
- DiCiccio, C. J. and Romano, J. P. (2017). Robust permutation tests for correlation and regression coefficients.
  *Journal of the American Statistical Association* 112(519), 1211–1220. doi:10.1080/01621459.2016.1202117. RePEc: [RePEc:taf:jnlasa:v:112:y:2017:i:519:p:1211-1220](https://econpapers.repec.org/RePEc:taf:jnlasa:v:112:y:2017:i:519:p:1211-1220).
- Rosenblum, M. and van der Laan, M. J. (2009). Using regression models to analyze randomized trials: asymptotically
  valid hypothesis tests despite incorrectly specified models. *Biometrics* 65(3), 937–945. doi:10.1111/j.1541-0420.2008.01177.x. RePEc: [RePEc:bla:biomet:v:65:y:2009:i:3:p:937-945](https://econpapers.repec.org/RePEc:bla:biomet:v:65:y:2009:i:3:p:937-945).
- Brunner, E. and Munzel, U. (2000). The nonparametric Behrens–Fisher problem: asymptotic theory and a small-sample
  approximation. *Biometrical Journal* 42(1), 17–25. doi:10.1002/(SICI)1521-4036(200001)42:1<17::AID-BIMJ17>3.0.CO;2-U.
- Imai, K. (2008). Variance identification and efficiency analysis in randomized experiments under the matched-pair
  design. *Statistics in Medicine* 27(24), 4857–4873. doi:10.1002/sim.3337.
- Ding, P., Feller, A. and Miratrix, L. (2016). Randomization inference for treatment effect variation. *JRSS-B*
  78(3), 655–671. doi:10.1111/rssb.12124. arXiv: [1412.5000](https://arxiv.org/abs/1412.5000). RePEc: [RePEc:bla:jorssb:v:78:y:2016:i:3:p:655-671](https://econpapers.repec.org/RePEc:bla:jorssb:v:78:y:2016:i:3:p:655-671).
- Censored data (group D; added 2026-12-02; every entry below verified against Crossref / publisher / RePEc 2026-12-02):
  - Janssen, A. and Mayer, C.-D. (2001). Conditional studentized survival tests for randomly censored models.
    *Scandinavian Journal of Statistics* 28(2), 283–293. doi:10.1111/1467-9469.00237. RePEc: [RePEc:bla:scjsta:v:28:y:2001:i:2:p:283-293](https://econpapers.repec.org/RePEc:bla:scjsta:v:28:y:2001:i:2:p:283-293).
  - Brendel, M., Janssen, A., Mayer, C.-D. and Pauly, M. (2014). Weighted logrank permutation tests for randomly right
    censored life science data. *Scandinavian Journal of Statistics* 41(3), 742–761. doi:10.1111/sjos.12059. RePEc: [RePEc:bla:scjsta:v:41:y:2014:i:3:p:742-761](https://econpapers.repec.org/RePEc:bla:scjsta:v:41:y:2014:i:3:p:742-761).
  - Ditzhaus, M. and Friedrich, S. (2020). More powerful logrank permutation tests for two-sample survival data.
    *Journal of Statistical Computation and Simulation* 90(12), 2209–2227. doi:10.1080/00949655.2020.1773463. arXiv: [1807.05504](https://arxiv.org/abs/1807.05504).
  - Horiguchi, M. and Uno, H. (2020). On permutation tests for comparing restricted mean survival time with small
    sample from randomized trials. *Statistics in Medicine* 39(20), 2655–2670. doi:10.1002/sim.8565.
  - Ditzhaus, M., Yu, M. and Xu, J. (2023). Studentized permutation method for comparing two restricted mean survival
    times with small sample from randomized trials. *Statistics in Medicine* 42(13), 2226–2240. doi:10.1002/sim.9720. arXiv: [2102.10186](https://arxiv.org/abs/2102.10186).
  - Lin, D. Y. and Wei, L. J. (1989). The robust inference for the Cox proportional hazards model. *JASA* 84(408),
    1074–1078. doi:10.1080/01621459.1989.10478874.
  - Struthers, C. A. and Kalbfleisch, J. D. (1986). Misspecified proportional hazard models. *Biometrika* 73(2),
    363–369. doi:10.1093/biomet/73.2.363.
- Cluster SEs for the KK classes (added 2026-12-02):
  - Parente, P. M. D. C. and Santos Silva, J. M. C. (2016). Quantile regression with clustered data. *Journal of
    Econometric Methods* 5(1), 1–15. doi:10.1515/jem-2014-0011. RePEc: [RePEc:bpj:jecome:v:5:y:2016:i:1:p:1-15:n:5](https://econpapers.repec.org/RePEc:bpj:jecome:v:5:y:2016:i:1:p:1-15:n:5).
  - Hagemann, A. (2017). Cluster-robust bootstrap inference in quantile regression models. *JASA* 112(517), 446–456. doi:10.1080/01621459.2016.1148610. arXiv: [1407.7166](https://arxiv.org/abs/1407.7166). RePEc: [RePEc:taf:jnlasa:v:112:y:2017:i:517:p:446-456](https://econpapers.repec.org/RePEc:taf:jnlasa:v:112:y:2017:i:517:p:446-456).
  - Newcombe, R. G. (1998). Improved confidence intervals for the difference between binomial proportions based on
    paired data. *Statistics in Medicine* 17(22), 2635–2650. doi:10.1002/(SICI)1097-0258(19981130)17:22<2635::AID-SIM954>3.0.CO;2-C.
  - Tango, T. (1998). Equivalence test and confidence interval for the difference in proportions for the paired-sample
    design. *Statistics in Medicine* 17(8), 891–908. doi:10.1002/(SICI)1097-0258(19980430)17:8<891::AID-SIM780>3.0.CO;2-B.
  - Wang, T. and Merkle, E. C. (2018). merDeriv: derivative computations for linear mixed effects models with
    application to robust standard errors. *Journal of Statistical Software, Code Snippets* 87(1). doi:10.18637/jss.v087.c01.
- Methods named in the class table and the SE choices (added 2026-12-02):
  - Neyman, J. (1923/1990). On the application of probability theory to agricultural experiments. Essay on
    principles. Section 9. Translated by D. M. Dabrowska and T. P. Speed. *Statistical Science* 5(4), 465–472. doi:10.1214/ss/1177012031.
  - Lin, W. (2013). Agnostic notes on regression adjustments to experimental data: reexamining Freedman's critique.
    *Annals of Applied Statistics* 7(1), 295–318. doi:10.1214/12-AOAS583. arXiv: [1208.2301](https://arxiv.org/abs/1208.2301).
  - Bai, Y., Romano, J. P. and Shaikh, A. M. (2022). Inference in experiments with matched pairs. *JASA* 117(540),
    1726–1737. doi:10.1080/01621459.2021.1883437. RePEc: [RePEc:taf:jnlasa:v:117:y:2022:i:540:p:1726-1737](https://econpapers.repec.org/RePEc:taf:jnlasa:v:117:y:2022:i:540:p:1726-1737). Working paper: cemmap CWP19/19, doi:10.1920/wp.cem.2019.1919.
  - Bell, R. M. and McCaffrey, D. F. (2002). Bias reduction in standard errors for linear regression with multi-stage
    samples. *Survey Methodology* 28(2), 169–181. No DOI; Statistics Canada catalogue no. 12-001-X20020029058.
  - Hall, P. and Sheather, S. J. (1988). On the distribution of a studentized quantile. *JRSS-B* 50(3), 381–391. doi:10.1111/j.2517-6161.1988.tb01735.x.
  - Hauck, W. W. and Donner, A. (1977). Wald's test as applied to hypotheses in logit analysis. *JASA* 72(360a),
    851–853. (Near separation, the SE grows with the coefficient, so the studentized ratio stays bounded; §3.)
    doi:10.1080/01621459.1977.10479969.
  - DeLong, E. R., DeLong, D. M. and Clarke-Pearson, D. L. (1988). Comparing the areas under two or more correlated
    receiver operating characteristic curves: a nonparametric approach. *Biometrics* 44(3), 837–845. doi:10.2307/2531595.
  - Hodges, J. L. and Lehmann, E. L. (1963). Estimates of location based on rank tests. *Annals of Mathematical
    Statistics* 34(2), 598–611. doi:10.1214/aoms/1177704172.
  - Greenwood, M. (1926). The natural duration of cancer. *Reports on Public Health and Medical Subjects* 33, 1–26.
    London: HMSO. No DOI. Printed title: "A report on the natural duration of cancer" (Ministry of Health); pages 1–26 from secondary sources.
  - Phipson, B. and Smyth, G. K. (2010). Permutation p-values should never be zero: calculating exact p-values when
    permutations are randomly drawn. *Statistical Applications in Genetics and Molecular Biology* 9(1), Article 39. doi:10.2202/1544-6115.1585. RePEc: [RePEc:bpj:sagmbi:v:9:y:2010:i:1:n:39](https://econpapers.repec.org/RePEc:bpj:sagmbi:v:9:y:2010:i:1:n:39).
  - Zhao, A. and Ding, P. (2024). No star is good news: a unified look at rerandomization based on p-values from
    covariate balance tests. *Journal of Econometrics* 241(1), 105724. (Cited for TODO-1's rerandomization extension.) doi:10.1016/j.jeconom.2024.105724. arXiv: [2112.10545](https://arxiv.org/abs/2112.10545). RePEc: [RePEc:eee:econom:v:241:y:2024:i:1:s0304407624000708](https://econpapers.repec.org/RePEc:eee:econom:v:241:y:2024:i:1:s0304407624000708).
