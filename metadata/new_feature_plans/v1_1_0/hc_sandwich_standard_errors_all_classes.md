# HC0–HC5 Sandwich Standard Errors for Every Applicable Inference Class

> **Release:** v1.1.0-TODO-294 (`../../future_release_plans/release_v1_1_0.md`). Added 2026-12-01 (agent, owner
> request).
>
> **Supersedes:** `heteroskedasticity_robust_standard_errors.md` (v1.1.0-TODO-17b: HC0–HC3 on `InferenceContinOLS` and
> `InferenceIncidRiskDiff` only). Its five TODOs are this plan's TODO-1 to TODO-3 and TODO-9; that file stays as the
> record.
>
> **Unblocks:** `studentized_randomization_test_weak_null.md` (v1.1.0-TODO-289) §2c "Yes after an SE fix": about 30
> classes get the studentized randomization default only once they have a robust SE
> (DECISION-v1.1.0-TODO-289 / -289b). The §2c simulation showed that studentizing with a model-based SE leaves the
> weak-null size at 0.11–0.37 (α = 0.05), and that HC0 itself runs slightly over (0.09–0.105) with 24 treated subjects
> and heavy tails.
>
> **Decided 2026-12-02 (owner):** [DECISION-v1.1.0-TODO-294](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-294).
> The Wald default switches in v1.1.0: HC2 with Bell–McCaffrey df (tier 1), HC2 (tier 2), HC1 (tier 3), CR2 with
> Bell–McCaffrey df where the H_gg blocks exist, else CR1 with t(G − 1) (tier 4); classes with their own robust SE keep
> it. The docs carry the recommendation table (TODO-9).
>
> **Exception decided 2026-12-04 (owner):** `InferenceAllSimpleMeanDiffPooledVar` keeps its pooled (`"classical"`) SE
> as its default; the pooled SE is what the class is ("That's the name of the class!",
> [DECISION-v1.1.0-TODO-295](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-295)). HC / CR
> values stay available per call; `InferenceAllSimpleAverageDiff` is its robust counterpart.
>
> **Architecture (2026-12-04):** follows `unified_procedure_api.md` (v1.1.0-TODO-299, adopted as
> [DECISION-v1.1.0-TODO-5h](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-5h) (d); Phase 1
> foundation built). The SE and df are per-call arguments, `edi_wald(se = , df = )` and the `se =` argument of the
> studentized resampling specs, checked by `edi_validate_call()` against the registry's family schema and
> class-support tables; the constructor `se_type` argument and the `set_se_and_df_types()` setter designed on
> 2026-12-02 / 2026-12-03 are dropped (DECISION-v1.1.0-TODO-299b removes stored settings). Design point 1 maps the
> setter rulings onto per-call rules.

## Why

As of 2026-12-01 (SE audit, studentized plan §2c):

- No class lets the user choose the treatment SE. Robust SEs exist only where a class hard-wires one:
  - **HC2:** `InferenceContinLin` and the KK OLS fits (`robust_post_fit_speedups.cpp`);
  - **HC0:** `InferenceIncidRiskDiff`, `InferenceIncidModifiedPoisson`, `InferenceCountRobustPoisson`, the
    G-computation classes, and the GEE / cluster-sandwich KK classes;
  - **HC1:** only as an n/(n−k) factor inside the zero-augmented Poisson robust score and LR tests, not as a Wald SE.
- HC3, HC4, HC4m and HC5 are not implemented anywhere.
- Every other class reports a model-based SE, including `InferenceContinOLS` (homoskedastic σ²(XᵀX)⁻¹), all the GLMs,
  beta regression and the ordinal models. `InferenceCountZeroInflatedNegBin` attempts a sandwich, but it handles only
  Poisson scores and silently falls back to the model vcov.

Robust SEs are the default reporting standard in economics and political-science RCTs (HC1 in Stata, HC2 in
`estimatr`). They are also the precondition for the studentized randomization default.

## The estimators

All have the form V̂ = B · M · B, with bread B and meat M = Σᵢ ωᵢ sᵢ sᵢᵀ, where sᵢ is unit i's score contribution.
For OLS, B = (XᵀX)⁻¹, sᵢ = xᵢ eᵢ, hᵢᵢ is the leverage, n the sample size and p the number of coefficients.
`sandwich::vcovHC` implements every one of these types, so it is the parity reference.

| Type | ωᵢ (multiplier on eᵢ²) | Reference |
|---|---|---|
| HC0 | 1 | White 1980 |
| HC1 | n / (n − p) | Hinkley 1977; MacKinnon & White 1985 |
| HC2 | 1 / (1 − hᵢᵢ) | MacKinnon & White 1985 |
| HC3 | 1 / (1 − hᵢᵢ)² | MacKinnon & White 1985 (≈ jackknife) |
| HC4 | 1 / (1 − hᵢᵢ)^δᵢ, δᵢ = min(4, n hᵢᵢ / p) | Cribari-Neto 2004 |
| HC4m | 1 / (1 − hᵢᵢ)^δᵢ, δᵢ = min(1, n hᵢᵢ / p) + min(1.5, n hᵢᵢ / p) | Cribari-Neto & da Silva 2011 |
| HC5 | 1 / √((1 − hᵢᵢ)^αᵢ), αᵢ = min(n hᵢᵢ / p, max(4, k n h_max / p)), k = 0.7 | Cribari-Neto, Souza & Vasconcellos 2007 |

Verified 2026-12-03 (TODO-1) against `sandwich:::meatHC` (sandwich 3.1.1) and the papers: all seven rows match
sandwich and the source papers (HC4m with γ = (1, 1.5), HC5 with k = 0.7, both the papers' recommended defaults), and
hand-coded versions equal `vcovHC` to 1e-15 on `lm`, logistic and Poisson `glm` fits. Details EDI follows for parity
with sandwich: p in HC4/HC4m/HC5 is `round(sum(h_ii))` (= the rank, so the same as p for a full-rank fit); HC1 uses
n − p with aliased columns dropped; the HC5 square root applies to the whole factor, i.e. ωᵢ = eᵢ² / (1 − hᵢᵢ)^(αᵢ/2),
and h_max in αᵢ is the largest leverage (not the mean). The 2008 erratum to Cribari-Neto, Souza & Vasconcellos could
not be read (publisher page 403); the HC5 definition above is the one in Cribari-Neto's group's later write-up (UFPE
thesis, §3.8, citing the paper with "errata forthcoming") and in sandwich, so EDI follows those. The parity tests pin
them.

**GLMs.** The same ladder applies, using the working residuals, the IRLS weights W and the leverage of the weighted
hat matrix H = W^½ X (XᵀWX)⁻¹ XᵀW^½. This is what `sandwich::vcovHC.glm` does: the score is sᵢ = xᵢ wᵢ rᵢ (working weight × working residual), i.e. eᵢ =
√wᵢ rᵢ on the rows √wᵢ xᵢ, and the dispersion cancels between bread and meat (quasi-Poisson and Poisson give the same
HC matrices; checked 2026-12-03). For NB, θ is held at its estimate (the
`sandwich` convention); the docs say so.

**Cluster designs (KK pairs, cluster-randomized designs).**
- Use the cluster analogues on the cluster score sums: CR0, CR1 (G/(G − 1) · (n − 1)/(n − p)), CR2 (Bell–McCaffrey)
  and CR3 (≈ cluster jackknife; Mancl–DeRouen for GEE). `InferenceContinOLS` / `InferenceContinLin` already use CR2
  on cluster designs (`cluster_robust_cr2_variance()` in `R/helper_robust_sandwich.R`).
- **CR2 and CR3 need each cluster's full leverage block, not the hat diagonal.** For cluster g, take
  H_gg = X_g B X_gᵀ (for a GLM, W_g^½ X_g (XᵀWX)⁻¹ X_gᵀ W_g^½), an n_g × n_g block that includes the off-diagonal
  h_ij within the cluster. Then adjust the cluster residual vector: CR2 uses ẽ_g = (I − H_gg)^(−½) e_g and CR3 uses
  ẽ_g = (I − H_gg)⁻¹ e_g. The meat is Σ_g X_gᵀ ẽ_g ẽ_gᵀ X_g (for a GLM, X_g and e_g are the
  W^½-weighted design rows and working residuals; **corrected 2026-12-03:** this whitened form does *not* match
  `clubSandwich` for GLMs, which uses Θ_g^½[Θ_g(I − H_gg)Θ_g]^(−½)Θ_g^½ with Θ = V(μ) on raw residuals; 1.6e-3 apart on a
  logit test. **Decided 2026-12-03 (owner):** both are offered, `"CR2a"` = this whitened form and `"CR2b"` =
  clubSandwich's form; `"CR2"` aliases CR2b; see [DECISION-v1.1.0-TODO-294a](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-294a)). The diagonal alone gives HC2/HC3 on clustered data, which is a different
  (and wrong) estimator. CR0 and CR1 need no leverage at all.
  - Cost: one symmetric eigendecomposition of an n_g × n_g block per cluster. For KK designs that is a 2 × 2 block
    per pair and 1 × 1 per reservoir singleton; for cluster-randomized designs n_g can be large, so the bound is
    O(Σ n_g³) and must be documented.
  - Singular I − H_gg: this happens whenever the model has a cluster-level fixed effect (pair dummies, a covariate
    constant within a pair), because H_gg then has an eigenvalue of 1. Follow Bell & McCaffrey, `clubSandwich` and
    the existing `cluster_robust_cr2_variance()`: use the Moore–Penrose inverse (square root), dropping eigenvalues
    below 1e-10 relative. When the whole block is zero (the cluster contributes no information), that cluster contributes zero
    to the meat, as in clubSandwich and today's EDI, and the count is returned (`zero_block_clusters`) and printed by
    `summary()` (decided 2026-12-03, [DECISION-v1.1.0-TODO-294c](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-294c)). A cluster-level
    covariate alone does not make I − H_gg singular; only a cluster dummy (fixed effect) does (TODO-13 finding).
    `clubSandwich`'s CR3 errors on a singular block (it calls `solve()`), so EDI's pseudo-inverse CR3 there has a
    hand-coded golden only. Parity test 1 pins this against `clubSandwich::vcovCR`.
- HC4, HC4m and HC5 have no standard cluster version (their weights are per-unit functions of hᵢᵢ, with no agreed
  block analogue). On cluster designs they are refused with a reason.

**Leverage of 1.** If any hᵢᵢ = 1, HC2 to HC5 are undefined for that unit. Return NA with the classed reason
`"leverage_one"`, mirroring the existing NA-warning contract (DECISION-v1.0.7-TODO-234); never divide by zero.

## Which classes get which types

The tier depends on whether a hat matrix is defined. **In the registry since 2026-12-01:**
`EDI_INFERENCE_ROBUST_SE_PROPERTIES` in `R/EDI/R/inference_class_registry.R` records, for every concrete class (106,
including the legacy IVWC and internal custom classes):
- `robust_se_current`: the SE it reports today;
- `hc_types_supported`: the HC types it can report today, at most the one hard-wired type;
- `hc_types_applicable` and `cr_types_applicable`: what this plan will offer;
- `hc_note`: why;
- `cr_types_supported` (added by TODO-2, empty until TODO-3 / TODO-6): the CR types it can report today, the
  cluster analogue of `hc_types_supported`; `edi_wald(se = )` resolves only to supported types.
- `se_type_default` and `df_type_default` (added by TODO-10): what `edi_wald(se = "auto", df = "auto")` resolves
  to, following DECISION-v1.1.0-TODO-294.
- `cr_type_default` and `cr_df_type_default` (added by TODO-10): the same on a cluster design (a cluster-randomized
  design's clusters, or KK pairs with reservoir subjects as singletons); NA means as on a unit design. All four are
  read only by `edi_unified_wald_auto_se()`; a value the class does not list in `wald_se_types` resolves to
  `"class_default"`.

The registry is the source of truth; this table summarizes it.
`R/EDI/tests/testthat/test-inference-robust-se-properties-registry.R` pins coverage and the vocabularies, and checks
the recorded current SE live for OLS (classical), the risk difference (HC0) and Poisson (classical). When a class
gains an `edi_wald(se = )` value, update its `hc_types_supported` in the same change.

| Tier | Types offered | Classes |
|---|---|---|
| **1. Linear (exact hat matrix)** | HC0–HC5; CR0–CR3 on cluster designs | `InferenceContinOLS`, `InferenceContinLin`, `InferenceIncidRiskDiff` (LPM), `InferenceAllSimpleAverageDiff` and `InferenceAllSimpleMeanDiffPooledVar` (OLS on w alone: HC0 is the unpooled variance with n denominators, HC2 is exactly the Neyman variance, "classical" is the pooled one), `InferenceContinKKOLSOneLik` (+ its legacy IVWC sibling) |
| **2. GLM (weighted hat matrix)** | HC0–HC5; CR0–CR3 on cluster designs | `InferenceIncidLogRegr`, `InferenceIncidProbitRegr`, `InferenceIncidLogBinomial`, `InferenceIncidModifiedPoisson`, `InferenceIncidBinomialIdentityRiskDiff`, `InferenceCountPoisson`, `InferenceCountQuasiPoisson`, `InferenceCountRobustPoisson`, `InferenceCountNegBin`, `InferencePropFractionalLogit`; and through the delta method on their working fit: `InferenceIncidGCompRiskDiff`, `InferenceIncidGCompRiskRatio`, `InferencePropGCompMeanDiff` |
| **3. Likelihood / M-estimator without a hat matrix** | HC0, HC1 (the meat on per-unit scores, × n/(n − p) for HC1); CR0, CR1 on cluster designs. HC2–HC5 refused | `InferencePropBetaRegr`, `InferencePropZeroOneInflatedBetaRegr`, `InferenceCountHurdlePoisson`, `InferenceCountHurdleNegBin`, `InferenceCountZeroInflatedPoisson`, `InferenceCountZeroInflatedNegBin` (fixes its silent Poisson-only fallback), the 8 non-KK ordinal regressions (`PropOdds`, `PartialProportionalOdds`, `AdjCatLogit`, `ContRatio`, `Cloglog`, `Cauchit`, `OrderedProbit`, `StereotypeLogit`), `InferenceOrdinalGCompMeanDiff` (delta method), `InferenceContinRobustRegr` (M-estimator sandwich), `InferenceSurvivalWeibullRegr`, `InferenceSurvivalCoxPHRegr` and `InferenceSurvivalStratCoxPHRegr` (Lin–Wei robust = HC0 type); **settled by TODO-1 (2026-12-03):** `InferenceSurvivalDepCensTransformRegr` (parametric bivariate-normal M-estimator; per-unit scores from `get_dep_cens_transform_score_cpp`; NA when atanh ρ sits at its clamp) |
| **4. Cluster-level only (pair / stratum scores)** | CR0–CR3 where a GLM hat is defined, otherwise CR0, CR1 | `InferenceIncidKKGEE`, `InferencePropKKGEE`, `InferenceCountPoissonKKGEE`, `InferenceOrdinalKKGEE` (CR0 today), `InferenceIncidKKModifiedPoisson`, `InferenceIncidKKGCompRiskDiff`, `InferenceIncidKKGCompRiskRatio`, `InferenceIncidKKCondLogitOneLik`, `InferenceCountKKCondPoissonOneLik`, `InferenceCountKKHurdlePoissonOneLik`, `InferenceContinKKRobustRegrOneLik`, `InferenceSurvivalKKWeibullMarginal`; **random-effects OneLik fits (added 2026-12-02, TODO-11):** `InferenceContinKKGLMM` (CR0–CR3: the LMM has a GLS hat matrix), `InferenceIncidKKCondLogitGLMMOneLik`, `InferenceCountKKGLMM`, `InferencePropKKGLMM`, `InferenceOrdinalKKGLMM`, the 4 `InferenceOrdinalKKCLMM*`, both `InferenceSurvivalGLMMWeibullFrailty*OneLik` (CR0/CR1); **quantile regression on cluster designs (TODO-12):** `InferenceContinKKQuantileRegrOneLik`, `InferencePropKKQuantileRegrOneLik`, and `InferenceContinQuantileRegr` / `InferencePropQuantileRegr` on cluster designs (CR0/CR1, Parente & Santos Silva 2016; their HC axis stays `nid` / `ker` / `iid`); **settled by TODO-1 (2026-12-03):** `InferenceSurvivalKKLWACoxPHOneLik` (CR0 today: pair-summed Breslow score residuals, no G/(G − 1); CR0, CR1), `InferenceSurvivalKKStratCoxPHOneLik` (model-based today; CR0, CR1 once the stratified export takes `cluster`, TODO-20), `InferenceOrdinalKKCondAdjCatLogitRegr` (at most one discordant difference row per pair, so a no-intercept logistic on independent pair rows: CR0–CR3 by pair, H_gg is 1 × 1) |
| **Not applicable** | none; any `se` other than `"auto"` refused | HC types for random-effects models and quantile regression (their cluster types are in tier 4 since 2026-12-02; quantile regression keeps its own `nid` / `ker` / `iid` axis for unit-level SEs); rank / nonparametric / design-based SEs (`AllSimpleWilcox`, `OrdinalRidit`, `OrdinalJonckheereTerpstraTest`, `OrdinalPairedSignTest`, `SurvivalLogRank`, `SurvivalGehanWilcox`, `SurvivalKMDiff`, `SurvivalRestrictedMeanDiff`, `IncidCMH`, `IncidExtendedRobins`, `BaiAdjustedTKK14/21`); closed-form 2×2 intervals (`IncidWald`, `IncidNewcombeRiskDiff`, `IncidMiettinenNurminenRiskDiff`, `IncidKKNewcombeRiskDiff`); exact tests (`IncidExactFisher`, `IncidExactZhang`, `IncidExactBinomial`) |

**Consequence for the studentized randomization test (v1.1.0-TODO-289, §2d of
`studentized_randomization_test_weak_null.md`, 2026-12-02).** Studentizing needs a robust SE, so "Not applicable" here
means:
- `IncidKKNewcombeRiskDiff` studentizes with the paired risk-difference variance (that plan's TODO-7f), not an HC/CR
  type;
- `IncidNewcombeRiskDiff` studentizes with `IncidWald`'s unpooled SE there (that plan's TODO-7e), not here;
- the rank, design-based and quantile classes use their own robust SE (Brunner–Munzel, stratified Neyman, `nid`).
The 16 tier-3 classes that get only HC0/HC1 switch to the studentized default only after that plan's TODO-7d HC1
size check. **Corrected 2026-12-02:** the 9 KK random-effects classes and the two KK quantile classes were first
listed here as keeping the raw estimate; they are tier 4 (TODO-11, TODO-12), so every KK class has a pair-aware
robust SE and waits only on that plan's §2b.

**Why the random-effects fits get a cluster sandwich.** A OneLik GLMM / CLMM / frailty fit integrates each cluster's
random effect out separately (Laplace or adaptive quadrature), so the marginal log-likelihood is a sum over clusters
(KK pairs, reservoir subjects as singletons) and each cluster has its own score U_g(θ̂). The cluster sandwich
B · Σ_g U_g U_gᵀ · B, with B the inverse observed information over all parameters (fixed effects and variance
components), is consistent whether or not the random-effect distribution is right, as for GEE. This is what
`merDeriv::estfun.glmerMod` + `sandwich` computes for `lme4` fits (Wang & Merkle 2018). The treatment coefficient
stays cluster-specific (conditional), so the studentized test controls the projection null. When the variance
component is estimated at its boundary (σ_b = 0), drop its score row and column; the fit is then the GLM and the
sandwich reduces to CR0/CR1 on that GLM.

**Tier 5 (closeout, owner 2026-12-12)** adds no SE types: it is the "Which robust SE?" vignette (TODO-27), written
once tiers 3 and 4 have shipped, because their choices (clusters next to random effects, the quantile-regression
bandwidth) change the advice, not only the coverage.

## Design

1. **API (revised 2026-12-04 for `unified_procedure_api.md`, v1.1.0-TODO-299, adopted as
   [DECISION-v1.1.0-TODO-5h](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-5h) (d); aligned
   with the Phase 1 foundation built the same day).** The SE type and the df are **per-call arguments of the Wald
   spec**, not object state:
   ```r
   inf$compute_ci(procedure = edi_wald(se = "CR2b", df = "imbens_kolesar"))
   inf$compute_pval(procedure = edi_wald(se = "HC3"), alternative = "greater")
   inf$compute_se()                                  # edi_wald(se = "auto", df = "auto")
   inf$compute_se(procedure = edi_wald(se = "class_default"))   # the class's 1.0.x SE
   inf$compute_pval(procedure = edi_randomization(statistic = "studentized", se = "HC2"))
   ```
   - **Superseded (2026-12-04):** the constructor argument `se_type`, the setter `set_se_and_df_types()`, the getters
     `get_se_type()` / `get_df_type()` and the private flag `df_type_user_set` (owner requests 2026-12-02 /
     2026-12-03). DECISION-v1.1.0-TODO-299b removes every stored setting that changes what a call computes, so they
     are never built. The owner's setter rulings carry over as rules on one call: the SE / df pair is still checked
     as a unit (an explicit illegal pair such as `edi_wald(se = "CR1", df = "bell_mccaffrey")` errors, naming both);
     a df left at `"auto"` follows the resolved `se` to its default df (CR1 → `clusters`), which replaces the
     "default df follows the new se_type" rule; the "user-set df that is illegal errors" rule becomes "an explicit
     df that is illegal errors", since nothing persists between calls; the "no-argument setter errors" rule has no
     counterpart (a bare `edi_wald()` is the defaults, by design).
   - **Where `se` appears.** `edi_wald(se = , df = )` for `compute_se()`, `compute_pval()`, `compute_ci()` and
     `get_summary()` (whose β_j rows use the full sandwich matrix, unified plan §7). Every spec whose statistic divides
     by an SE has the same `se =` argument (schema vocabulary `EDI_UNIFIED_SE_VALUES` / `EDI_UNIFIED_SE_ALIASES` in
     `R/EDI/R/unified_api_schema.R`): `edi_bootstrap()` and `edi_rand_bootstrap()` for their studentized types
     (`EDI_UNIFIED_STUDENTIZED_TYPES`) and `edi_randomization(statistic = "studentized")` (v1.1.0-TODO-289); on the
     other types `se` resolves to `"not_applicable"` and is recorded as such. `df` belongs to `edi_wald()` only.
     `get_vcov(procedure = edi_wald(se = ))` returns the full matrix (v1.1.0-TODO-298 part 1).
   - **`se` values** (already in the Phase 1 schema, DECISION-v1.1.0-TODO-299j): `"auto"`, `"class_default"` (the
     SE the class reports in 1.0.x, i.e. the registry's `robust_se_current`), `"classical"` (model-based), `"HC0"`,
     `"HC1"`, `"HC2"`, `"HC3"`, `"HC4"`, `"HC4m"`, `"HC5"` and, on cluster designs, `"CR0a"`, `"CR0b"`, `"CR1"`,
     `"CR2a"`, `"CR2b"`, `"CR3"`, with the aliases `"CR0"` = CR0a and `"CR2"` = CR2b (owner, 2026-12-03); plus
     `"jackknife"` and `"bootstrap"`. The HC / CR names are legal in the schema but supported by no class until this
     plan's tier TODOs ship them. CR0a has no small-sample factor (Liang–Zeger; clubSandwich `"CR0"`,
     `sandwich::vcovCL(type = "HC0", cadjust = FALSE)`); CR0b multiplies it by G/(G − 1) (`vcovCL`'s default).
   - **`df` values:** `"auto"`, `"class_default"`, `"bell_mccaffrey"`, `"imbens_kolesar"`, `"clusters"`,
     `"residual"`, `"normal"`, or a number (`Inf` allowed).
   - **`"auto"`** resolves in the Wald family's resolution hook (`unified_api_family_wald_asymp.R`). As built in
     Phase 1 it resolves to `"class_default"`, which reproduces 1.0.x. TODO-10 changes the rule to the registry's
     `se_type_default` (the DECISION-v1.1.0-TODO-294 tier default) and `df = "auto"` to `df_type_default` for the
     resolved `se`, class by class as each tier ships (rollout in TODO-10). The resolved values are written into the
     result (`procedure_used()`) and printed with it.
   - A type the class's tier does not support is refused with the tier's reason, not a silent fallback.
   - **Argument checks come from the registry** (owner requests 2026-12-02 and 2026-12-04; unified plan §4c). No
     hand-written choice list anywhere:
     - **Schema (class-agnostic):** `edi_wald()` validates `se` / `df` against the Wald family schema; a value outside
       it (`edi_wald(se = NA)`, `se = c("HC2", "HC3")`, a misspelling) raises `edi_invalid_argument` at spec
       construction, with the legal values in the message. The checkmate assertions are generated from the schema.
     - **Class support:** the class-support table's `wald_se_types` / `wald_df_types` entries
       (`unified_api_class_support_generated.R`, written by `R/dev_tests/unified_api_golden/generate_unified_api_class_support.R`)
       list what each class accepts. Today they hold `"class_default"` (plus `"jackknife"` where registered). This
       plan generates them from the robust-SE registry instead: `"class_default"`, `"classical"` (where the class
       has a model-based SE), `hc_types_supported`, and `cr_types_supported` on a cluster design (KK pairs). It uses
       the **supported** fields, not the applicable ones, so a value is accepted only once its tier TODO has shipped
       it. That needs a new registry field, `cr_types_supported` (empty until TODO-3 / TODO-6), next to the existing
       `hc_types_supported`; each tier TODO updates both in the same change.
     - **Design dependence** (CR types only on cluster designs) is a named predicate registered once
       (`requires = "cluster_design"`), evaluated by `edi_validate_call()`, not an inline check.
     - **Pair legality** (design point 4) is a family-level rule of the Wald schema, checked by
       `edi_validate_call()` after `"auto"` resolution, so an explicit illegal pair is refused while an `"auto"` df
       always resolves to a legal one.
     - **Refusals** raise `edi_unsupported_procedure` with a registry-built message: the class, the argument, the
       value, the tier reason from `hc_note` (a bare "must be element of set" would drop it, which test 3 forbids),
       and for pairs both values. A class with no sandwich (the "Not applicable" row) supports only
       `"class_default"` (and `"auto"`, which resolves to it).
   - **Caching (replaces the old "what a switch invalidates" rule).** Nothing is invalidated: results are memoized on
     the resolved spec (unified plan §8), so a call with a different `se` or `df` is a cache miss for exactly what
     reads them and a hit for everything else. Keys: the Wald SE / p-value / CI on (`se`, `df`, `information`); the
     sandwich matrix on `se` (a df-only change reuses it); the studentized bootstrap / randomization-bootstrap pivots
     and the studentized randomization distribution on their spec, which includes `se`. The fit, the point estimate,
     the raw (`"estimate"`) randomization distribution, the percentile bootstrap and the LR / score / gradient tests
     have no `se` in their key, so they are shared across SE types. Returning to an SE type already computed costs
     nothing.
2. **One engine.** Write a C++ kernel `hc_meat_cpp(scores, resid, Xw, bread, type, cluster_ids)`. It returns the meat
   and, for the HC types, the per-unit ω; the bread stays per family.
   - Inputs: `scores` (n × p), the residuals `resid`, the (weighted) design `Xw` (X for OLS, W^½X for a GLM) and the
     family's `bread`. From `Xw` and `bread` the kernel forms what each type needs itself: the diagonal hᵢᵢ for
     HC2–HC5 / HC4m, and the per-cluster blocks H_gg for CR2 / CR3 (see "Cluster designs" above). It never takes a
     precomputed diagonal, so it can't be called with only `h` for a CR2/CR3 request.
   - HC0, HC1, CR0 and CR1 skip the leverage computation entirely.
   - CR2's Bell–McCaffrey df (TODO-8) needs the same per-cluster (I − H_gg)^(−½) matrices; the kernel can return them
     on request, so the df code doesn't recompute them.
   - Tier 3 likelihoods have no hat matrix: they pass `Xw = NULL`, and any type needing leverage is refused there
     (consistent with tier 3 = HC0/HC1 only).
   - Extend `robust_post_fit_speedups.cpp`, which already computes the hat diagonal for HC2 (tier 1).
   - Add a weighted-hat helper for `edi_glm` fits (tier 2).
   - Add per-unit score matrices for the tier 3 and tier 4 fits. **Corrected 2026-12-02 (code audit):** the existing
     analytic scores are totals only (all 72 `get_*_score_cpp` exports return a length-k vector); none returns the
     n × k matrix a sandwich needs. See "C++ machinery" below and TODO-13 to TODO-24.
   - **All of it in C++** (owner, 2026-12-02): meats, breads, hat diagonals and H_gg blocks, per-unit and
     per-cluster scores, working weights, df. Nothing that computes a variance is written in R or rebuilt in R from
     cached pieces. R keeps only argument validation (the registry-driven `edi_validate_call()`), dispatch and caching, and the parity
     references in tests.
   - Compile only touched files with `EDI_UNITY=0`, per CLAUDE.md.
3. **Everything downstream uses it.** The Wald CI and p-value, the studentized bootstrap and randomization-bootstrap
   pivots, and the studentized randomization statistic (v1.1.0-TODO-289) all read the SE named by their spec's `se` (design point 1).
   The randomization statistic's default SE is the same `se_type_default` (DECISION-v1.1.0-TODO-294).
4. **Degrees of freedom.** The `df` argument of `edi_wald()` picks the
   reference distribution of the Wald test and CI; its default follows the resolved `se`
   (DECISION-v1.1.0-TODO-294):
   - **Tier 1, HC2 or CR2 (a or b):** `"bell_mccaffrey"`, the working-independence Bell–McCaffrey / Satterthwaite df
     (Bell & McCaffrey 2002; Pustejovsky & Tipton 2018; clubSandwich `coef_test(test = "Satterthwaite")`,
     `dfadjust::dfadjustSE(IK = FALSE)`), the best-studied small-sample fix for one coefficient (TODO-8). Also
     offered: `"imbens_kolesar"`, Imbens & Kolesár's (2016) df under an estimated equicorrelated working model
     (`dfadjustSE`'s default `IK = TRUE`). Both computed in C++ for CR2a, CR2b and HC2 (owner 2026-12-03,
     [DECISION-v1.1.0-TODO-294b](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-294b)).
   - **Any tier, CR0a / CR0b / CR1 / CR3:** `"clusters"`, t(G − 1) with G the number of clusters (Cameron & Miller 2015).
   - **Tier 1, other HC types or `"classical"`:** `"residual"`, t(n − p), as today.
   - **Tiers 2–3:** `"normal"`, as today.
   - CR2 outside tier 1 (tier-2 GLM clusters, the LMM) uses `"bell_mccaffrey"` where its H_gg blocks exist, else t(G − 1).
   - **User control** (revised 2026-12-04, unified API): `edi_wald(df = )`, per call (design point 1). Accepted values:
     `"auto"`, `"bell_mccaffrey"`, `"imbens_kolesar"`, `"clusters"`, `"residual"`, `"normal"`, a number or `Inf`;
     `"auto"` resolves to the registry's `df_type_default` for the resolved `se` (TODO-10).
   - **Validation** (design point 1): the Wald family schema for the vocabulary; after `"auto"` resolution
     `edi_validate_call()` checks the pairing, refused with `edi_unsupported_procedure` and a reason naming both: `"bell_mccaffrey"` / `"imbens_kolesar"` only
     with HC2, CR2a, CR2b (`"imbens_kolesar"` also refused on weighted fits, where the C++ engine defines it for OLS
     only); `"clusters"` only with a CR type; `"residual"` only on tier 1. A numeric df is accepted with any `se`.
   - Print / summary show both, e.g. `SE: CR2b (clubSandwich form); df: Bell–McCaffrey 6.8`, and the count of
     zero-information clusters when it is above zero (DECISION-v1.1.0-TODO-294c).
   - Test 7 adds the df cases (every legal pair resolves and runs; every illegal explicit pair is refused; `df = "auto"`
     follows `se`; a df-only change reuses the cached sandwich).
5. **Likelihood-based tests: their own argument, robust by default where computable.** LR, score and gradient tests
   keep their own variance argument, `edi_asymp(variance = "model" | "robust")` (DECISION-v1.1.0-TODO-299k; was
   `set_likelihood_test_variance("robust")`), separate from `edi_wald(se = )`. **Decided 2026-12-04 (owner):**
   [DECISION-v1.1.0-TODO-294d](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-294d), robust
   by default wherever the class can compute it: `edi_asymp(variance = "auto")` resolves to `"robust"` on each class
   whose robust likelihood tests exist and pass the n = 50 calibration check, else `"model"`; the result records
   which (TODO-25).
   **Still a non-goal:** coupling `se` to robust LR / score / gradient tests (Kent 1982; Boos 1992). A one-parameter
   robust LR is the LR times V_model / V_robust, so coupling would make those p-values move whenever the Wald SE
   type changes. The docs say `se` affects only SE-based procedures (design point 3's list).

### C++ machinery (code audit, 2026-12-02)

Two read-only audits of the fit code (tiers 1–2, tiers 3–4) found what each fit already exposes. Nothing below is
compiled or run yet. Line numbers are as of 2026-12-02.

- **Exists, single type only:** `ols_hc2_post_fit_cpp` (`robust_post_fit_speedups.cpp:71`, OLS hat diagonal + HC2);
  `glm_sandwich_post_fit_cpp` (`:332`, GLM HC0, raw y − μ residual, right only for canonical links);
  `glm_cluster_sandwich_post_fit_cpp` / `cluster_meat_robust` (`:341` / `:137`, GLM CR0, used by the KK marginal
  classes); `cluster_meat_gcomp` (`gcomp_speedups.cpp:29`, CR0 + delta); `compute_gcomp_logistic_post_fit_hc0`
  (`gcomp_speedups.cpp:366`); the GEE CR0 `BI * Meat * BI` (`fast_gee.cpp:255–312`); the Cox Lin–Wei score residuals
  inside `compute_robust_vcov` (`fast_coxph_regression.cpp:570–678`, CR0 only, unstratified only). The R helpers
  `robust_sandwich_meat_from_residuals` / `robust_sandwich_variance_from_xtwx` and `cluster_robust_cr2_variance()`
  (`helper_robust_sandwich.R:5–170`) move to C++ (TODO-13) and are then deleted.
- **Per-unit scores already computed but thrown away:** the GH engine's per-cluster marginal score in
  `GLMMObjective::operator()` (`_glmm_engine.h:228–265`, summed into `grad`); the Weibull-frailty per-group gradient
  (`fast_weibull_frailty.cpp:37–75`); the Gaussian LMM per-group loop (`fast_gaussian_lmm.cpp:120–180`); the GEE
  per-cluster `sir` (accumulated into `Meat`); `score_g` in `cluster_meat_robust` / `cluster_meat_gcomp`; the Cox
  `U`; robust regression's ψ(r), ψ′ (`fast_robust_regression.cpp:324–341`).
- **Per-unit scores that exist only in R:** `zero_augmented_poisson_score_contributions`
  (`inference_count_zero_augmented_poisson_abstract.R:2278`, hurdle Poisson / ZIP) and the Weibull `U`
  (`inference_survival_KK_weibull_marginal.R:199–206`). Both move to C++.
- **Missing outright:** n × k score matrices for beta, ZOIB, hurdle NegBin, ZINB, the 8 ordinal models, the Clayton
  (log-gamma) frailty and the conditional-Poisson combined fit; working weights / μ from the `_with_var` GLM fitters
  (`variance_result` returns neither) and from NegBin; X′WX from quasi-Poisson; the CLMM Hessian
  (`fast_ordinal_clmm.cpp:353`, computed, not returned); a robust-regression sandwich bread; any quantile-regression
  kernel-density bread or subgradient score; scores for `OrdinalKKGEE` (fit by `multgee`).
- **Not cached:** the design X actually used by `IncidRiskDiff`, `PropFractionalLogit` and the G-computation
  classes (only `best_X_colnames` survives).
- Cluster ids are already available (`compute_cluster_ids_cpp`, `kk_cluster_ids.cpp:49`;
  `design_cluster_ids_for_inference`).

**Common C++ contract.** Every fit that offers robust `se` values returns, at the converged estimate, a `sandwich_parts`
list built in C++: `scores` (n × k per-unit score matrix, all parameters incl. nuisance), `bread` (k × k inverse
information, all parameters), and where a hat matrix exists `Xw` (W^½X) plus `resid_working`. `hc_meat_cpp` takes
that list and the type; it forms h_ii or H_gg itself. A fit computes `sandwich_parts` only when a robust `se`
other than `"classical"` is in force, so the default-path cost of the fits that don't need it is unchanged.

## Tests (each ships with its TODO)

1. **Parity:** for every tier 1–2 class and every type, the SE matches `sandwich::vcovHC(fit, type = …)` on the
   equivalent `lm` / `glm` / `glm.nb` fit to 1e-8 relative. Cluster types match `sandwich::vcovCL` (CR0/CR1) and
   `clubSandwich::vcovCR` (CR2/CR3), where installed, including a design whose I − H_gg is singular (a pair-level
   covariate) and one with unequal cluster sizes. A check that CR2 ≠ HC2 on paired data guards against the engine
   being fed only the diagonal. Tier 3 HC0 matches `sandwich::sandwich()` on `betareg`, `polr`,
   `pscl::hurdle` / `zeroinfl` and `survreg`; HC1 matches HC0 × n/(n − p).
2. **No-op for the old numbers:** `edi_wald(se = "class_default", df = "class_default")` reproduces the current golden
   SEs, CIs and p-values for every class, under the D2 rule (numerical equivalence, owner 2026-10-15) against the
   unified plan's Phase 0 snapshot (`R/dev_tests/unified_api_golden/`); so does `edi_wald(se = <robust_se_current>)`
   naming the same type explicitly (`"classical"` for the model-based classes). The default (`edi_wald()`, all `"auto"`) changes them on purpose (DECISION-v1.1.0-TODO-294); its new goldens come from TODO-10.
   `InferenceContinLin` and the KK OLS classes are unchanged after the engine extraction.
3. **Refusal:** each unsupported type errors with its tier reason. HC4/HC4m/HC5 on cluster designs refuse.
   `leverage_one` gives NA plus the warning.
4. **ZINB:** the new tier 3 sandwich differs from the model vcov on overdispersed data (the silent fallback is gone).
5. **Size:** rerun the studentized plan's harness (`R/dev_tests/studentized_rand_weak_null_prototype/`) with HC0,
   HC2 and HC3 on the count and proportion spread cells at n_T = 24. Expected: HC2/HC3 at or below 0.05 + MC error,
   where HC0 was 0.09–0.105. Tier 3 classes (HC0/HC1 only) run HC1 at n_T = 24 and 48: this is the studentized
   plan's TODO-7d gate.
6. ~~**Python parity** for the classes exposed there.~~ Not applicable in v1.1.0: Python exposes no inference classes ([DECISION-v1.1.0-TODO-294v](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-294v), owner 2026-12-12).
7. **Per-call selection and caching** (revised 2026-12-04, unified API): on OLS, a logit GLM, a tier-3 likelihood and
   a KK class,
   - for every `se` the class accepts and every `df` it allows with it, `compute_se()` / `compute_pval()` /
     `compute_ci()` with `edi_wald(se = , df = )` run, and each result's resolved spec records that `se` and `df`;
   - calls alternating between two SE types return bit-identical results each time, and the studentized
     bootstrap / randomization calls reuse their memoized per-draw SEs on the return (no new draws, checked with a
     draw counter);
   - the point estimate, the raw randomization p-value and the LR test p-value are shared across SE types (cache
     hits, not recomputed);
   - a refused `se`, a CR type on a non-cluster design and an illegal explicit pair raise
     `edi_unsupported_procedure` with the tier / pair reason (a value outside the schema raises
     `edi_invalid_argument`), and leave every cached result as before;
   - `df = "auto"` follows the resolved `se` to its default df; an explicit legal df is honoured; a df-only change
     reuses the cached sandwich matrix;
   - `edi_wald()` with no arguments resolves to `"class_default"` before TODO-10 and to `se_type_default` and its
     default df after it, per class;
   - the `se =` argument of the studentized resampling specs accepts and refuses exactly the values `edi_wald()` does.
   The schema-level bad values (NA, length 2, non-character, misspelt) are covered by the unified plan's §4c test
   (ii) once the new values are in the class-support table; no separate list here.
8. **Golden parity for every (`se`, `df`) combination** (owner request 2026-12-02). One test file per
   tier, named for the behaviour (e.g. `test-robust-se-df-parity-linear.R`; no TODO number in the name), each
   ships with its tier TODO.
   - **What is compared:** for every class × every accepted `se` × every `df` it allows, the SE, the df,
     the t / z statistic, the two-sided p-value and the 95% CI, to 1e-8 relative (df to 1e-6, since
     Satterthwaite-type df are ratios of traces).
   - **Reference per cell:**

     | Tier | `se` | `df` | Reference |
     |---|---|---|---|
     | 1 | `classical` | `residual` | `summary(lm())` |
     | 1 | HC0–HC5, HC4m | `residual` | `sandwich::vcovHC(lm, type = …)`, t(n − p) |
     | 1 | HC2 | `bell_mccaffrey` (default) / `imbens_kolesar` | `dfadjust::dfadjustSE(lm, IK = FALSE)` / `(IK = TRUE)`; second reference for `bell_mccaffrey` `clubSandwich::coef_test(lm, vcov = "CR2", cluster = seq_len(n), test = "Satterthwaite")`, where each unit is its own cluster so CR2 = HC2 |
     | 1 | CR0a, CR0b, CR1 | `clusters` | CR0a: `sandwich::vcovCL(lm, cluster, type = "HC0", cadjust = FALSE)` and `clubSandwich::vcovCR(type = "CR0")`; CR0b: `vcovCL(type = "HC0")` (default `cadjust = TRUE`, the G/(G − 1) factor); CR1: `vcovCL(type = "HC1")` and `clubSandwich::vcovCR(type = "CR1S")`; df G − 1 (`clubSandwich::coef_test(test = "naive-t")`) |
     | 1 | CR2a = CR2b | `bell_mccaffrey` (default) / `imbens_kolesar` | `clubSandwich::vcovCR(type = "CR2")` + `coef_test(test = "Satterthwaite")` (`bell_mccaffrey`); `dfadjust::dfadjustSE(lm, clustervar = , IK = FALSE / TRUE)` (`bell_mccaffrey` / `imbens_kolesar`) |
     | 1 | CR3 | `clusters` | `clubSandwich::vcovCR(type = "CR3")`, df G − 1 |
     | 2 | `classical` | `normal` | `summary(glm())` |
     | 2 | HC0–HC5, HC4m | `normal` | `sandwich::vcovHC(glm, type = …)` (weighted hat matrix) |
     | 2 | CR0a, CR0b, CR1, CR3 | `clusters` | `sandwich::vcovCL(glm)` (CR0a with `cadjust = FALSE`, CR0b, CR1); `clubSandwich::vcovCR(glm, "CR3")` |
     | 2 | CR2b | `bell_mccaffrey` | `clubSandwich::vcovCR(glm, type = "CR2")` + `coef_test(test = "Satterthwaite")` |
     | 2 | CR2a | `bell_mccaffrey` | hand-coded R golden of the whitened form (no package implements it); CR2a = CR2b when Θ = I |
     | 3 | `classical` | `normal` | the reference fit's model vcov (`betareg`, `MASS::polr`, `ordinal::clm`, `pscl::hurdle` / `zeroinfl`, `survival::survreg`, `survival::coxph`) |
     | 3 | HC0, HC1 | `normal` | `sandwich::sandwich()` on the same fits; HC1 = HC0 × n/(n − p); Cox HC0 = `coxph(robust = TRUE)` (Lin–Wei) |
     | 3 | CR0, CR1 | `clusters` | `sandwich::vcovCL()` on the same fits; Cox: `coxph(cluster = )` |
     | 4, LMM | CR0a–CR3 | `clusters` / `bell_mccaffrey` | `clubSandwich::vcovCR(lmer)` + `coef_test` |
     | 4, GLMM / CLMM / frailty | CR0, CR1 | `clusters` | `merDeriv` scores + `sandwich` (Wang & Merkle 2018) on the `lme4` / `ordinal` equivalent |
     | 4, quantile | CR0, CR1 (TODO-12) | `clusters` | an R reference coded from the cluster sandwich of Parente & Santos Silva (2016), exact to 1e-8; plus `quantreg::boot.rq(cluster = )` within MC error (TODO-12's parity) |

     EDI's CR1 is G/(G − 1) · (n − 1)/(n − p), which is `sandwich::vcovCL(type = "HC1")` and clubSandwich's
     `"CR1S"`, not clubSandwich's `"CR1"` (G/(G − 1) only); the test pins this so the convention can't drift.
   - **Data sets** (fixed seeds, stored with the fixtures): heteroskedastic continuous (n = 40, p = 3); a binary
     response for tier 2; one high-leverage point (HC4 / HC4m / HC5 differ from HC3); unequal cluster sizes with few
     clusters (G = 8, so G − 1 and BM df differ visibly from the normal); a pair-level covariate (singular I − H_gg,
     pseudo-inverse); a KK-pair design for tier 4.
   - **Defaults:** for one class per tier, after TODO-10, `edi_wald()` (both `"auto"`) equals the ruled cell
     (DECISION-v1.1.0-TODO-294) of the table above.
   - **Goldens and live parity.** Each cell's reference values are stored in a fixture
     (`tests/testthat/fixtures/robust_se_df_goldens_<tier>.rds`), generated by a script in
     `R/dev_tests/` that records the reference package versions. Every test leg checks EDI against the stored
     goldens, so legs that lack a reference package (the sanitizer legs lack some Suggests) still run. Where the
     reference package is installed, a second block recomputes the reference live
     (`skip_if_not_installed("clubSandwich")`, `"dfadjust"`, `"sandwich"`, `"merDeriv"`), so a change upstream
     shows up as a golden/live disagreement rather than a silent drift.
   - **Suggests:** done 2026-12-03: `dfadjust` and `merDeriv` added to `R/EDI/DESCRIPTION` (`sandwich`,
     `clubSandwich`, `lme4`, `betareg`, `pscl`, `quantreg` were already there). All are installed on the dev machine
     (sandwich 3.1.1, dfadjust 1.1.0, merDeriv 0.2.6).
   - **Python parity:** the same fixtures drive the Python tests for the classes exposed there (test 6).

## TODOs

- [x] TODO-1: Verify the HC4/HC4m/HC5 formulas against `sandwich`, and settle the four "Check" classes (the
  registry fields exist since 2026-12-01; their notes say "Check in v1.1.0-TODO-294 TODO-1").
  - Done 2026-12-03 (agent). Formulas: all of HC0–HC5 match `sandwich:::meatHC` and the papers (hand-coded = `vcovHC`
    to 1e-15 on lm / logit / Poisson); see "The estimators". Check classes, registry updated: `SurvivalKKLWACoxPHOneLik`
    already reports pair-cluster CR0 (= `coxph(cluster = pair)`, live 0.22220 vs naive 0.27493), CR0–CR1;
    `SurvivalKKStratCoxPHOneLik` is model-based (= `coxph(strata(pair))` naive 0.45054; pair-cluster robust 0.47032),
    CR0–CR1; `SurvivalDepCensTransformRegr` is a parametric M-estimator, tier 3 (HC0/HC1, CR0/CR1; at n = 150 the
    HC0 sandwich's median SE 0.157 vs Monte Carlo SD 0.151, NA needed when atanh ρ hits its clamp);
    `OrdinalKKCondAdjCatLogitRegr` keeps at most one discordant difference row per pair, so it is a no-intercept
    logistic regression on independent pair rows (SE = `glm` on those rows to 1e-5), model SE valid, CR0–CR3 by pair
    (not a subject-cluster CR). The tier table's "Check (TODO-1)" row was moved into tiers 3 and 4 the same day. Not checked:
    `InferenceIncidKKCondLogitOneLik` also uses `collect_discordant_pairs_cpp`, so it may likewise be a difference-row
    logistic (CR0–CR3 by pair rather than CR0–CR1); confirm in TODO-6.
- [x] TODO-2: Tier 1: the `hc_meat_cpp` engine, extracted from the Lin/KK OLS HC2 code without changing behaviour
  (golden test). The HC / CR values of `edi_wald(se = , df = )` on OLS, LPM / risk difference and the two simple
  mean-difference classes: the new `cr_types_supported` registry field; the class-support generator
  (`R/dev_tests/unified_api_golden/generate_unified_api_class_support.R`) filling `wald_se_types` /
  `wald_df_types` from `hc_types_supported` / `cr_types_supported` (design point 1); the `cluster_design` predicate and
  the pair-legality rule in the Wald family schema, written once so later tiers only add registry values; each
  class's private Wald implementation takes the resolved `se` / `df` and calls `hc_meat_cpp()` on its
  `sandwich_parts`. **Sequencing with `unified_procedure_api.md`** (v1.1.0-TODO-299): its Phase 1 (schema, validator,
  verbs, `edi_result`) is built, and Phase 2 family (a) (Wald + likelihood tests) is running; the Wald family files
  (`R/EDI/R/unified_api_family_wald_asymp.R`) and the registry fragments belong to that agent and the coordinator
  (`R/dev_tests/unified_api_golden/PHASE2_FILE_OWNERSHIP.md`), so this TODO starts after family (a) closes, or
  hands its schema / predicate changes to the coordinator. Never through a constructor argument or setter
  (DECISION-v1.1.0-TODO-299b). Tests 1–3, 7 and test 8's tier-1 HC rows (with the fixture generator script).
  (Absorbs the old plan's TODO-1 to TODO-3.)
  - Done 2026-12-06 (agent) for `InferenceContinOLS`, `InferenceContinLin`, `InferenceIncidRiskDiff`,
    `InferenceAllSimpleAverageDiff`, `InferenceAllSimpleMeanDiffPooledVar` (`InferenceContinKKOLSOneLik` and its IVWC
    sibling not yet: their SE combines per-part fits). Registry: `cr_types_supported` and `sandwich_fit` (`"ols"`)
    next to `hc_types_supported` (all seven HC, all CR); the class-support table's `wald_se_types` / `wald_df_types`
    come from `edi_unified_wald_registry_support()` (the generator and the live fallback share it; only classes with a
    `sandwich_fit` list the sandwich values, see DECISION-v1.1.0-TODO-294h). Wald family
    (`unified_api_family_wald_asymp.R`): the named predicates `cluster_design` (cluster-randomized clusters, or KK
    pairs with reservoir singletons) and `no_cluster_design` (HC4 / HC4m / HC5), the pair rule
    `edi_unified_wald_check_pair()` after "auto" resolution (see DECISION-v1.1.0-TODO-294g), `df = "auto"` following
    `se` (design point 4), refusals carrying `hc_note`; `se = "auto"` still resolves to `"class_default"` (TODO-10).
    Each class's private `wald_linear_parts()` gives the fitted X, y and the treatment column; the numbers come from
    `fast_ols_with_var_cpp()` (classical), `ols_hc2_setup_cpp()` (bread) and `hc_meat_cpp()` (no C++ change, no new
    export; RiskDiff rebuilds its X from `best_X_colnames` until TODO-16's cached X). The studentized resampling
    specs keep only the class SE until TODO-7. Found and fixed: `compute_se()` of
    `InferenceAllSimpleMeanDiffPooledVar` returned the unpooled SE while its CI / p-value use the pooled one. Tests:
    `test-robust-se-df-parity-linear.R` (tests 1 and 8, 264 cells from `fixtures/robust_se_df_goldens_linear.R`,
    generator `R/dev_tests/robust_se_df_goldens/generate_robust_se_df_goldens_linear.R`, plus live sandwich /
    clubSandwich / dfadjust), `test-robust-se-tier1-class-default-unchanged.R` (test 2 against a golden captured
    before the change), `test-robust-se-per-call-selection-and-refusals.R` (tests 3 and 7). Not done here:
    `get_summary()` β_j rows with the chosen sandwich (unified plan §7 / v1.1.0-TODO-298), Python parity (test 6).
  - 2026-12-06 (agent): the se / df pair rule now follows
    [DECISION-v1.1.0-TODO-294g](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-294g) (design
    point 4 as written): a number (`Inf` included) and `df = "normal"` are accepted with every `se`, including
    `"class_default"` and the jackknife, and give the plain Wald estimate ± q · SE (q from t(df) or the normal) with the
    SE `compute_se()` returns; `"class_default"` / `"auto"` keep the class's own reference distribution; the named rules
    stay refused with the class's own SE. One place in the Wald family (`edi_unified_wald_plain_value()`, shared with
    the sandwich types; `edi_unified_wald_own_se_explicit_df_dispatch()`); a class whose own SE is off the estimate's
    scale would be listed in `EDI_UNIFIED_WALD_OWN_SE_OFF_SCALE` and refused (none found in a survey of every class).
    Test: `test-wald-explicit-df-with-class-or-jackknife-se.R`. Owner decisions:
    [DECISION-v1.1.0-TODO-294i](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-294i) (jackknife
    centre) and, decided 2026-12-06 (owner),
    [DECISION-v1.1.0-TODO-294j](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-294j): (c) the
    two risk-ratio classes build the explicit-df interval on the log scale (log RR ± q · SE / RR, exponentiated);
    Wilcox / Poisson / Poisson KK GEE keep the plain Wald.
- [x] TODO-3: Cluster types CR0–CR3 for tier 1, built on per-cluster leverage blocks H_gg (not the diagonal).
  Test 8's tier-1 CR rows. Generalize `cluster_robust_cr2_variance()` (OLS / Lin), which already does the block eigendecomposition and the
  pseudo-inverse, into the engine; golden test that OLS / Lin CR2 SEs and df are unchanged. Add a parity case with a
  pair-level covariate (singular I − H_gg) against `clubSandwich::vcovCR`. Old plan's TODO-4 (KK OLS pass-through)
  lands here.
  - Done 2026-12-06 (agent), with TODO-2. The block eigendecomposition and pseudo-inverse were already in the engine
    (TODO-13, `cluster_robust_cr2_variance_cpp()` calls `compute_robust_sandwich()`); the tier-1 classes now reach
    CR0a, CR0b, CR1, CR2a, CR2b, CR3 through `edi_wald(se = )` with `hc_meat_cpp()` on the fitted design and the
    design's cluster ids. Golden first: the OLS / Lin CR2 SE and Bell–McCaffrey df on two cluster designs are
    unchanged and equal `edi_wald(se = "CR2")`. Parity: `clubSandwich::vcovCR` + `coef_test(Satterthwaite)` for CR2,
    `sandwich::vcovCL` for CR0a / CR0b / CR1, `clubSandwich` CR3, `dfadjust` IK, on unequal cluster sizes (G = 8),
    16 pairs with a pair-level covariate (I − H_gg regular, per the TODO-13 finding) and the same pairs with pair
    dummies (every I − H_gg singular: CR2 = clubSandwich, CR3 against the hand-coded pseudo-inverse since clubSandwich's
    CR3 errors). KK OLS pass-through (old TODO-4) not done: `InferenceContinKKOLSOneLik` keeps its own SE.
- [x] TODO-4: Tier 2: weighted-hat leverage for `edi_glm`, the `edi_wald(se = )` values on the ten GLM classes (registry
  `hc_types_supported` / `cr_types_supported` plus their private Wald implementations), delta-method propagation
  into the three G-computation classes. Tests 1–3 and test 8's tier-2 rows.
  - Done 2026-12-06 (agent) for `InferenceIncidLogRegr`, `InferenceIncidProbitRegr`, `InferenceIncidLogBinomial`,
    `InferenceIncidModifiedPoisson`, `InferenceIncidBinomialIdentityRiskDiff`, `InferenceCountPoisson`,
    `InferenceCountQuasiPoisson`, `InferenceCountRobustPoisson`, `InferenceCountNegBin` (θ held at its estimate,
    DECISION-v1.1.0-TODO-294f default), `InferencePropFractionalLogit` and the three G-computation classes. Registry:
    `hc_types_supported` = all seven HC types, `cr_types_supported` = all CR types, `sandwich_fit = "glm"`; class-support
    entries re-derived for those 13 classes only. Each class's private `wald_glm_parts()` hands its cached `_with_var`
    fit's C++ `sandwich_parts` (TODO-14 / TODO-15) and the contrast to `edi_unified_wald_glm_sandwich_fit()`
    (`helper_robust_sandwich.R`), which calls `hc_meat_cpp()`: the engine forms the weighted-hat leverage of W^½X and the
    H_gg blocks, so no new C++ and no new export. `InferenceCountRobustPoisson` fits with the non-`_with_var` Poisson
    fitter, so its hook reruns `fast_poisson_regression_with_var_cpp()` from the converged coefficients for the parts
    (the estimate is checked against the class's). G-computation: the post-fit's `sandwich_parts` and `grad_rd` /
    `grad_log_rr` / `grad_md` (TODO-16), cached by the class's full fit, se² = gᵀVg; the risk ratio on the log scale
    (SE = RR · SE(log RR), interval exp(log RR ± q · SE(log RR)), as its class-default Wald). `"classical"` is the
    class's own model SE where that is model-based (so it reproduces `class_default` exactly), the Poisson model SE for
    ModifiedPoisson / RobustPoisson, and the delta method on the dispersion-1 model covariance for G-computation
    ([DECISION-v1.1.0-TODO-294k](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-294k)). Wald
    family: `df = "auto"` is the normal for every HC type on a GLM (HC2's Bell–McCaffrey default stays OLS-only;
    explicit `"bell_mccaffrey"` allowed), Bell–McCaffrey for CR2a / CR2b, G − 1 for CR0a / CR0b / CR1 / CR3;
    `"residual"` / `"imbens_kolesar"` refused. Log-binomial at a boundary MLE: every sandwich type NA with the class's
    reason ([DECISION-v1.1.0-TODO-294l](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-294l)).
    Tests: `test-robust-se-df-parity-glm.R` (tests 1 and 8: 416 cells / 34 cases from
    `fixtures/robust_se_df_goldens_glm.R`, generator `R/dev_tests/robust_se_df_goldens/generate_robust_se_df_goldens_glm.R`,
    live `sandwich` / `clubSandwich` block; NegBin against `sandwich::vcovHC(MASS::glm.nb)` / `vcovCL` / `clubSandwich`
    at 1e-4), `test-robust-se-tier2-class-default-unchanged.R` (test 2 against a golden captured before the change,
    `capture_tier2_class_default_golden.R`), `test-robust-se-glm-per-call-selection-and-refusals.R` (tests 3 and 7).
    Tolerances are 1e-7 (SE) / 1e-6 (p, CI), 1e-5 for the constrained log / identity binomials, not 1e-8: EDI's fitters
    stop at their own convergence tolerance while the references refit `glm()` to ε = 1e-14. Not done here: the
    `edi_wald(nuisance = "estimated")` argument of DECISION-v1.1.0-TODO-294f (the hooks already take `nuisance`;
    the schema argument, registry field and refusals are not built), studentized resampling specs (TODO-7),
    `get_summary()` β rows, Python parity.
  - 2026-12-06 (agent): [DECISION-v1.1.0-TODO-294f](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-294f)
    built: `edi_wald(nuisance = "held_fixed" | "estimated")`, a schema argument of the Wald family (default
    `"held_fixed"`, schema field `print_omit`, so `format.edi_spec()` and every existing `procedure_used()` / refusal text
    is unchanged; the value is in the spec and the memo key). Registry field `wald_nuisance_supported`
    (`robust_se_props(nuisance_supported = )`, validated: needs a `sandwich_fit` and HC0 / HC1), TRUE only for
    `InferenceCountNegBin` (no class inherits from it; `InferenceCountZeroInflatedNegBin` has its own fitter and no
    sandwich yet); read live by the family's `supported_values` hook (`edi_unified_wald_nuisance_values()`), so the
    class-support table did not change. Validation in the family hooks: `pre_validate` refuses `"estimated"` on other
    classes (`wald_nuisance_not_supported`), `post_validate` refuses it with any `se` but HC0 / HC1 after "auto"
    resolution (`wald_nuisance_se_not_supported`: HC2–HC5 / HC4m need leverages, the CR types, `"classical"`,
    `"class_default"` and so `"auto"`, the jackknife). The sandwich memo is keyed `"<se>|nuisance_estimated"`; the
    diagnostics carry `nuisance` only when `"estimated"`. Numbers: `edi_wald_negbin_parts(nuisance = "estimated")`
    hands the fit's (β, log θ) scores and bread to `hc_meat_cpp()`; HC1 is n / (n − k) with k = p + 1 (log θ counted;
    [DECISION-v1.1.0-TODO-294n](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-294n)). Test:
    `test-wald-nuisance-estimated-negbin-full-m-estimator.R` (HC0 / HC1 vs the numDeriv full M-estimator reference
    at 1e-6, held-fixed outputs and spec text unchanged, memo keys, every refusal). Printing choice:
    [DECISION-v1.1.0-TODO-294m](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-294m).
  - 2026-12-06 (agent): [DECISION-v1.1.0-TODO-294k](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-294k)
    built: `gcomp_fractional_logit_post_fit_cpp()` (`src/gcomp_speedups.cpp`) appends the working fit's Pearson
    dispersion φ̂ = Σ (y − μ)² / max(μ(1 − μ), 1e-8) / max(n − p, 1) (`InferencePropFractionalLogit`'s convention) to
    its `sandwich_parts` as `dispersion`; no signature change, no RcppExports regeneration. `edi_wald_gcomp_parts()`
    passes it as `classical_dispersion` for the `"md"` effect only, and `edi_unified_wald_glm_sandwich_fit()` scales
    the delta-method classical variance by it; the two logistic G-computation classes keep dispersion 1. A build
    without it gives `"classical"` NA with reason `gcomp_dispersion_unavailable` (the HC / CR types are unaffected).
    Verified by `Rcpp::sourceCpp` of the edited file swapped into the namespace: every existing element bit-identical
    on the stored golden case and five random cases, φ̂ equal to the R formula. Reference: `helper-robust-se-glm-fixtures.R`
    now takes `vcov(glm(quasibinomial))` for that class's `"classical"` cells; `fixtures/robust_se_df_goldens_glm.R`
    regenerated (only its three `InferencePropGCompMeanDiff` classical cells changed). Test:
    `test-prop-gcomp-classical-se-pearson-dispersion.R`; the value checks skip until the owner rebuilds EDI.
  - 2026-12-06 (agent): [DECISION-v1.1.0-TODO-294l](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-294l)
    built: `InferenceIncidBinomialIdentityRiskDiff`'s `wald_glm_parts()` returns the reason
    `wald_mle_on_parameter_space_boundary` when `edi_binomial_mle_n_on_boundary()` (the rule behind its boundary
    warning) counts a unit on the boundary, so every `edi_wald(se = <"classical", HC, CR>)` value is NA there, as on
    `InferenceIncidLogBinomial`; `se = "class_default"` is unchanged (numbers plus the boundary warning). Test:
    `test-binomial-identity-wald-sandwich-na-at-boundary-mle.R`.
- [ ] TODO-5: Tier 3: per-unit scores and HC0/HC1 for beta, ZOIB, hurdle, ZI (including the ZINB fix), the 8 ordinal
  models, ordinal G-computation, robust regression, Weibull and Cox. Tests 1, 3, 4 and test 8's tier-3 rows.
  - 2026-12-16 (agent), step A (types per call, defaults unchanged): new registry `sandwich_fit` values `"likelihood"`
    (19 classes) and `"m_estimator"` (`InferenceContinRobustRegr`: no `"classical"`, its bread is not a variance), list
    `EDI_ROBUST_SE_TIER3_CLASSES` (the 20 tier-3 classes incl. `InferenceSurvivalDepCensTransformRegr`);
    `hc_types_supported` HC0 / HC1, `cr_types_supported` CR0 / CR0a / CR0b / CR1. Each class has a private
    `wald_likelihood_parts()` hook (`edi_wald_likelihood_parts()`, `helper_robust_sandwich.R`) handing the fit's C++
    per-unit scores over every estimated parameter and its inverse observed information to
    `edi_unified_wald_glm_sandwich_fit(kind = "likelihood" / "m_estimator")` -> `hc_meat_cpp()` (no new C++, no R variance
    code); HC1 = n / (n - k) and CR1 = G / (G - 1) (n - 1) / (n - k) with k every estimated parameter (cutpoints, log phi,
    log theta, zero part: `sandwich(adjust = TRUE)`'s k, DECISION-v1.1.0-TODO-294n's rule since the nuisance estimation is
    in the sandwich; robust regression's scale is held fixed, k = p). Sources: beta (`fast_beta_regression_with_var_cpp()`
    parts, now kept on the cached model), ZOIB (the class fits standardized coordinates; its parts plus the map M are kept
    and the contrast is t(M) e_j), hurdle Poisson / ZIP / ZINB / hurdle NegBin (fit `sandwich_parts`, plan TODO-17), the six
    spec-based ordinals (`get_likelihood_test_spec()$sandwich_parts`, plan TODO-18; cloglog contrast -e_j; PO and cauchit
    through `define_ordinal_cumulative_likelihood_class()`), PPO (every fit backend now records its parameters in the C++
    parameterization: fast PO solver and polr -> `get_ordinal_regression_sandwich_parts_cpp()`, VGAM
    (`ordinal_partial_po_vgam_params()`) and clm nominal effects (`ordinal_partial_po_clm_params()`) ->
    `get_partial_proportional_odds_sandwich_parts_cpp()`), ordinal G-computation (PO parts with the C++ `grad_md`), robust
    regression (plan TODO-19 parts, bread behind the one-line switch `EDI_ROBUST_REGR_HC_BREAD = "bread"`, signed psi',
    DECISION-v1.1.0-TODO-294aa ruled (c): signed by default, |ψ′| by option), Weibull (`get_weibull_regression_general_score_contributions_cpp()` under
    left / interval censoring, else the exact / right-censored export; the fit's vcov now kept), Cox / stratified Cox
    (`get_coxph_score_residuals_cpp()`, strata for the stratified fit on its fitted rows; HC0 = Lin-Wei; a diverged
    nuisance coefficient and the interval-censored Cox fit give NA with the reason), DepCens (unit i's score = the C++ total
    score on that row alone, the likelihood being a sum over subjects; NA when atanh rho is at its clamp). A fit with no
    sandwich (ZINB ridge / singular information, DECISION-v1.1.0-TODO-294af pending; icen Cox; a PPO backend without
    parameters) answers `wald_sandwich_default_unavailable()`: explicit types NA with the reason, `"auto"` keeps
    `"class_default"`, and such a call is kept out of the package-wide resolution cache (`unified_api_verbs.R`).
    `edi_unified_wald_auto_se()`: a tier-3 default equal to `robust_se_current` means the class's own SE (hurdle Poisson /
    ZIP own "HC0" is a count-block sandwich). **The ZINB fix:** its own SE used to try the Poisson-only score sandwich,
    whose parameter count never matches a ZINB fit, and fell back to the model covariance without saying so; the class
    now reports the model SE directly (numbers unchanged) and `se = "HC0" / "HC1"` use the ZINB scores (test 4).
    Class-support declarations (`unified_api_class_support.R`) and the frozen fixture refreshed for the 20 classes;
    `rd_wald_se_tier()` maps the new kinds to tier 3. The studentized resampling specs (TODO-7) accept the tier-3 types
    automatically (checked: `edi_bootstrap(type = "studentized", se = "HC1")` runs on beta, Cox, robust regression and PO;
    `test-studentized-resampling-se-per-replicate-sandwich.R` 423 pass). `get_summary()` / `get_vcov()`: the hooks name
    the fit's parameters (coefficients by the table's names, nuisance parameters by placeholders), so beta, ZOIB, hurdle
    NegBin, robust regression, Weibull and Cox give the full coefficient sandwich (`get_vcov()` with the HC1 default
    would otherwise have refused); the no-argument table's header now says "on the treatment row" when the sandwich
    cannot be aligned with the other rows (tiers 3-4; it said "every row" regardless). Weibull / DepCens keep their full
    inverse information as `sandwich_vcov` (a `vcov` field would be read by `edi_full_fit_pieces()` as the coefficient
    covariance). Cox's `"auto"` keeps its own Wald also at a diverged nuisance coefficient or when its own SE is not
    estimable (its own reason then reaches the user).
  - 2026-12-16 (agent), step B (TODO-10's tier-3 flip, its own change): `se_type_default` / `df_type_default` = HC1 /
    `"normal"`, `cr_type_default` / `cr_df_type_default` = CR1 / `"clusters"` on all 20 classes (including those whose own SE
    is a sandwich: DECISION-v1.1.0-TODO-294an pending). NEWS sentence added to the v1.1.0 robust-SE entry. Would move (not
    regenerated): the unified-API verbs golden (`R/dev_tests/unified_api_golden/unified_api_golden_verbs.rds`) default
    Wald SE / CI / p-value rows of the 20 classes (unit and KK designs) and their no-argument `get_summary()` treatment row;
    the comprehensive-suite CSV Wald columns and calibration baselines of the same classes; no Python fixture.
  - Tests: `test-robust-se-df-parity-likelihood-tier.R` (tests 1, 3, 4, test 8's tier-3 rows and the defaults; live
    references, no stored goldens fixture yet: estfun + vcov on `pscl::hurdle` / `zeroinfl`, `MASS::polr`, `survreg`;
    `coxph(robust = TRUE)` / `coxph(cluster = )`; `sandwich::sandwich(rlm(method = "M"))`; numDeriv references where the
    package convention differs: betareg (its vcov is the expected information), cauchit (polr stops short), interval-censored
    Weibull (estfun sign bug), PPO nominal effects (clm vcov), DepCens; the bisquare signed bread coded in R; the
    adjacent-category / continuation-ratio / stereotype C++ scores with a numDeriv bread). Updated: registry, rd-section,
    default-is-ruled, per-call, print and get-summary tests. Not done: a stored goldens fixture + generator for tier 3
    (test 8's "goldens and live parity"), and the studentized plan's TODO-7d tier-3 HC1 size runs.
  - 2026-12-16 (agent): test 8's goldens leg for tier 3 done: `fixtures/robust_se_df_goldens_likelihood.R` (92 cells, 37
    cases, 18 classes, plus each case's analysis data), generator
    `R/dev_tests/robust_se_df_goldens/generate_robust_se_df_goldens_likelihood.R` (needs sandwich, betareg, pscl, MASS,
    ordinal, survival, numDeriv), test `test-robust-se-df-goldens-likelihood-tier.R` (no reference package in its first
    block; second block recomputes live), designs + reference code in `helper-robust-se-likelihood-tier-goldens.R`, shared
    pieces in `helper-robust-se-tier3-4-goldens.R`. References are independent of EDI: package fits or R-coded likelihoods
    maximized by the generator (the live test takes the cauchit / interval Weibull / DepCens parameters and the
    adjacent-category / continuation-ratio C++ scores and ZOIB fit from EDI). Left out: stereotype (phi at its boundary),
    bisquare MM (EDI's own S-scale), ZINB (NA, separation ridge), DepCens on KK pairs (rho at clamp). 1089 pass; with the
    reference packages hidden 1057 pass, 1 skip (the nonparallel PPO case needs VGAM, a fit backend).
  - Owner decision pending: [DECISION-v1.1.0-TODO-294an](../../future_release_plans/PENDING_DECISIONS.md#DECISION-v1.1.0-TODO-294an) (tier-3 classes whose own SE is already a sandwich: default HC1, as built, or keep their own SE?).
- [ ] TODO-6: Tier 4: CR0–CR3 / CR0–CR1 for the KK GEE, marginal, G-computation, conditional and robust-regression
  classes. CR2/CR3 only where the class can supply the weighted design W^½X and its bread to form the H_gg blocks;
  the rest get CR0/CR1. Test 8's tier-4 GEE / marginal / G-computation rows.
  - 2026-12-16 (agent), step A (types per call, defaults unchanged): new registry `sandwich_fit = "cluster"` (tier 4)
    for 15 classes; each has a private `wald_cluster_parts()` hook returning its fit's C++ `sandwich_parts` (via
    `edi_wald_cluster_parts()`, `helper_robust_sandwich.R`) and, where its score rows are not the design's subjects,
    one cluster id per row; `edi_unified_wald_glm_sandwich_fit(kind = "cluster")` hands them to `hc_meat_cpp()`
    (CR types only; no `"classical"`, no HC type; `theta_rho` for the GEE working covariance). CR0a-CR3:
    `InferenceIncidKKGEE`, `InferencePropKKGEE`, `InferenceCountPoissonKKGEE` (whitened GEE rows, TODO-21),
    `InferenceIncidKKModifiedPoisson` (Poisson `_with_var` refit from the converged coefficients),
    `InferenceIncidKKGCompRiskDiff` / `RiskRatio` (post-fit parts, delta method, log scale for the ratio),
    `InferenceIncidKKCondLogitOneLik` (settled the TODO-1 open point: the combined fit is a logistic on independent
    rows, one difference row per discordant pair plus reservoir rows, so CR0-CR3 by row; registry
    `cr_types_applicable` widened) and `InferenceOrdinalKKCondAdjCatLogitRegr` (clustered by the pair of each
    difference row). CR0a / CR0b / CR1: `InferenceOrdinalKKGEE` (native GEE parts; NA with the fit's reason when the
    fit is refused, DECISION-v1.1.0-TODO-294ag), `InferenceCountKKCondPoissonOneLik` / `InferenceCountKKHurdlePoissonOneLik`
    (`kk_glm_cluster_sandwich_parts_cpp()` / `kk_glmm_cluster_sandwich_parts_cpp()`, TODO-21),
    `InferenceContinKKRobustRegrOneLik` (stacked rows, signed-psi' bread behind the one-line switch
    `EDI_KK_ROBUST_REGR_CR_BREAD`, DECISION-v1.1.0-TODO-294aa ruled (c): signed by default, |ψ′| by option), `InferenceSurvivalKKWeibullMarginal` (its own
    SE was CR0a all along; registry `robust_se_current` corrected from "classical" to "CR0"),
    `InferenceSurvivalKKLWACoxPHOneLik` and `InferenceSurvivalKKStratCoxPHOneLik` (`get_coxph_score_residuals_cpp()`,
    TODO-20; the stale "takes no cluster argument" registry note fixed). Any class whose own fit recorded its SE or
    estimate as not estimable gives every CR type NA with that reason. `edi_unified_wald_auto_se()`: on a tier-4 class a
    default equal to its `robust_se_current` resolves to `"class_default"` (before, the GEE's own "CR0" would have
    resolved to CR0a with t(G - 1), and to a refused type on a design without clusters). Class-support declarations
    (`unified_api_class_support.R`) re-derived for the 15 classes, frozen fixture refreshed; `rd_wald_se_tier()` knows
    "cluster" = tier 4. Not in TODO-6: the bootstrap-weighted refit of the KK robust regression keeps its OLS HC2
    replicate SE (the resampling `se` is TODO-7's; DECISION-v1.1.0-TODO-294aj); TODO-7's studentized specs now list the
    tier-4 CR types too (they read `wald_se_types`), its per-replicate test passes. Tests:
    `test-robust-se-df-parity-cluster-tier.R` (231 expectations: every class x CR type vs a reference: R-coded whitened
    GEE sandwich at the class's fit; `sandwich::vcovCL` / `clubSandwich::vcovCR` / `coef_test` on `glm()` for the
    marginal Poisson, the G-computation delta method and the conditional logits' own rows; R-coded per-unit scores for
    the conditional Poisson and hurdle; R-coded bisquare / Huber pieces for the robust regression; `survreg(cluster =)`,
    `coxph(cluster =)`, `coxph(strata(), cluster =)` for the survival classes; the ordinal GEE's robust covariance;
    refusals; the default per class) plus the updated registry / class-support / per-call tests. References are live
    (skipped without `sandwich` / `clubSandwich` / `survival`); no stored goldens fixture yet for this tier. Wiring audit:
    the `run_isolated_weighted_refit -> weighted_refit_impl` findings were an artefact of lazy component installation
    (the slot is set when the component installs, v1.1.0-TODO-333); the audit now skips that target while
    `compute_estimate_with_bootstrap_weights()` is still a lazy stub.
  - 2026-12-16 (agent), step B (TODO-10's tier-4 flip, its own change): `cr_type_default` / `cr_df_type_default` =
    CR2b / `"bell_mccaffrey"` on the eight classes with CR2, CR1 / `"clusters"` on the other six; `se_type_default`
    stays `robust_se_current` (own SE on designs without pairs). `InferenceCountPoissonKKGEE` keeps its own Wald by
    default (DECISION-v1.1.0-TODO-334 pending). NEWS entry extended. Would move (not regenerated): the unified-API verbs
    golden (`R/dev_tests/unified_api_golden/unified_api_golden_verbs.rds`) rows of these 14 classes' default Wald
    SE / CI / p-value on KK designs, the comprehensive-suite CSV Wald columns and calibration baselines of the same
    classes; no Python fixture (Python has no inference classes).
  - 2026-12-16 (agent): test 8's goldens leg for tier 4 done: `fixtures/robust_se_df_goldens_cluster.R` (58 cells, 13
    cases, 13 classes), generator `R/dev_tests/robust_se_df_goldens/generate_robust_se_df_goldens_cluster.R` (needs
    sandwich, clubSandwich, survival, multgee), test `test-robust-se-df-goldens-cluster-tier.R`, helper
    `helper-robust-se-cluster-tier-goldens.R`. Independent references replace the live test's EDI-built ones: GEE fitted in
    R with `fast_gee.cpp`'s exchangeable moment estimator, conditional Poisson and conditional logit / adjacent-category
    rows rebuilt from data + pairs and fitted in R / glm(), ordinal KK GEE vs `multgee::ordLORgee` (new; the live test only
    compares it with its own SE). Left out: KK hurdle Poisson and KK robust regression (no EDI-independent reference). 648
    pass; with the reference packages hidden 640 pass, 1 skip.
  - Owner decisions pending: [DECISION-v1.1.0-TODO-294ah](../../future_release_plans/PENDING_DECISIONS.md#DECISION-v1.1.0-TODO-294ah)
    (G over the units in the likelihood, as built, or every KK unit),
    [DECISION-v1.1.0-TODO-294ai](../../future_release_plans/PENDING_DECISIONS.md#DECISION-v1.1.0-TODO-294ai) (CR types
    only, as built, or also `"classical"`),
    [DECISION-v1.1.0-TODO-294aj](../../future_release_plans/PENDING_DECISIONS.md#DECISION-v1.1.0-TODO-294aj) (KK robust
    regression weighted-refit replicate SE).
  - Decided 2026-12-24 (owner): split: `InferenceCountKKGLMM` defaults to max(model SE, one-step jackknife) again; KK conditional
    Poisson and hurdle Poisson keep CR1 + t(G - 1); see
    [DECISION-v1.1.0-TODO-294ak](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-294ak).
- [ ] TODO-7: The `se =` argument (same vocabulary and `"auto"` resolution as `edi_wald()`, design point 1) on
  `edi_bootstrap()` (studentized, bootstrap-t, symmetric-percentile-t; Bayesian wald / studentized / bootstrap-t),
  `edi_rand_bootstrap()` (studentized, symmetric-percentile-t) and `edi_randomization(statistic = "studentized")`:
  the worker hooks receive the resolved `se` as an argument (the unified plan's rule for per-call settings, its §10)
  and the memoized draws are keyed on it. The schema already carries `se` on these specs (resolving to
  `"class_default"` for the studentized types, `"not_applicable"` otherwise); this TODO adds the HC / CR values to
  their class support. Test 5. Then update `studentized_randomization_test_weak_null.md` §2c, moving each class from "Yes after an SE fix"
  to "Yes".
  - 2026-12-16 (agent), built for `edi_bootstrap()` and `edi_rand_bootstrap()`; `edi_randomization(statistic =
    "studentized")` gets the same `se` hooks but its statistic is still the studentized plan's TODO-2, so it stays
    refused. **Class support:** the `se` values of the studentized types are exactly `edi_wald()`'s `wald_se_types`
    (generated from the robust-SE registry), less `"jackknife"` (`edi_unified_studentized_se_values()` /
    `edi_unified_studentized_se_types()`), so every tier's types reach these specs in the change that ships them for
    `edi_wald()`; nothing lists a class. Today: the 18 tier 1-2 classes with a `sandwich_fit` (the five OLS classes,
    the ten GLM classes, the three G-computation classes; `InferenceCountNegBin` without the jackknife) take
    `"classical"`, HC0-HC5 / HC4m (unit designs) and CR0a / CR0b / CR1 / CR2a / CR2b / CR3 (cluster and pair designs),
    with `edi_wald()`'s named predicates (`cluster_design`, `no_cluster_design`) as value predicates of both families.
    **Flow:** the family dispatch hook hands the resolved `se` to the computation for that call only
    (`edi_with_studentized_se()`, private field `unified_studentized_se`, restored on exit); the worker hooks take it as
    an argument (`bootstrap_replication_stats(se_type = )`, `run_rand_bootstrap_iteration_with_se(se_type = )`) and
    compute each replicate's SE with `edi_studentized_replicate_se()`: `"class_default"` reads `s_beta_hat_T` as in 1.0.x,
    every other value runs the class's sandwich implementation (`edi_unified_wald_sandwich_fit()`, numbers from
    `hc_meat_cpp()`, no R variance code) on that replicate's fit, after clearing the worker's sandwich memo. A replicate's
    CR clusters are its own (`edi_resampling_draw_cluster_ids()`: a KK / matching draw's `m_vec_b`; a cluster design's
    contiguous drawn clusters), so a cluster drawn twice counts twice. The observed SE is the same type on the object's
    fit (`infer_original_se()`, memoized with the `edi_wald()` sandwich). Bootstrap-randomization draws under a sandwich
    type use one fresh subset per draw (`edi_brt_null_statistics()`, no warm starts carried between replicates); the
    class's own C++ fast paths keep `"class_default"`. **Memo:** the unified memo keys the resolved spec (so each `se` is
    its own entry); the internal bootstrap statistics cache appends `::se_type=<se>` for a sandwich type and keeps the
    1.0.x key for `"class_default"`. **`"auto"`:** still `"class_default"`. The resolver is built
    (`edi_unified_studentized_auto_se()`, through `edi_unified_wald_auto_se()`, the `edi_wald()` resolver) behind one
    switch, `EDI_UNIFIED_STUDENTIZED_SE_AUTO_FOLLOWS_WALD = FALSE`: DECISION-v1.1.0-TODO-299ar makes the resampling
    `"auto"` flip its own commit with golden regeneration and a calibration subset run, so it is not flipped in this
    change (the test checks both settings). **Refusals** (`edi_unified_studentized_refuse_unsupported()`, before
    resolution): a type the class does not list (with `hc_note` and "not shipped yet" where applicable), a sandwich `se`
    on a type that divides by no SE, any sandwich `se` on the Bayesian bootstrap (weighted refits; see
    [DECISION-v1.1.0-TODO-294ac](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-294ac)), and
    `se = "jackknife"`, which used to be accepted and silently ignored (checked: same interval as `"class_default"`;
    [DECISION-v1.1.0-TODO-294ad](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-294ad)); after
    resolution, an estimand whose sandwich the class does not compute. A studentized bootstrap-randomization p-value
    whose observed sandwich SE is NA returns NA instead of the 1.0.x silent fallback to the percentile test
    ([DECISION-v1.1.0-TODO-294ae](../../future_release_plans/PENDING_DECISIONS.md#DECISION-v1.1.0-TODO-294ae)). Docs:
    the `se` paragraph of `edi_wald()`'s roxygen (not regenerated). Files: `unified_api_family_bootstrap.R` (helpers and
    hooks), `unified_api_family_randomization.R`, `unified_api_family_wald_asymp.R` (`edi_unified_studentized_se_types()`,
    replicate cluster ids in `edi_unified_wald_cluster_ids()`), `inference_all_abstract.R` (field),
    `inference_all_abstract_non_param_boot.R`, `inference_all_abstract_rand_bootstrap.R`,
    `inference_all_abstract_rand_bootstrap_ci.R`. Test: `test-studentized-resampling-se-per-replicate-sandwich.R` (426
    expectations, 0 failures: per-replicate SE = `sandwich::vcovHC` for OLS / logit on unit designs, `vcovCL` /
    `clubSandwich::vcovCR` with the replicate's clusters on a cluster design, a pair design and a `DesignFixedBinaryMatch`
    draw, the same for bootstrap-randomization draws; the interval equals the pivot formula with the named SE; memo and
    engine-call counts per `se`; `"class_default"` / `"auto"` equal goldens captured from the tree before this change on
    four cases; refusals). Updated `test-robust-se-per-call-selection-and-refusals.R` (794, 0 failures); 12 related files
    green (2250 expectations, 0 failures). **Test 5** (`R/dev_tests/studentized_rand_weak_null_prototype/harness_hc_types.R`,
    `res_hc/`): size at n_T = 24 with HC0 / HC2 / HC3 from the worker hook, Poisson 0.075 / 0.070 / 0.065, quasi-Poisson
    0.08 (all three), robust Poisson 0.085 (all three), NegBin 0.04, fractional logit 0.07, against 0.17-0.20 for the
    model SE; HC2 / HC3 no better than HC0 in the permutation test (written up in the studentized plan's §2c, which now
    lists the tier 1-2 classes under "Yes"). Not done: the tier-3 HC1 runs at n_T = 24 and 48 (the studentized plan's
    TODO-7d gate) wait for TODO-5; the `"auto"` flip commit (with its goldens); the studentized randomization statistic
    (studentized plan TODO-2).
  - 2026-12-16 (agent, second pass), the three open pieces:
    **(1) Tier-3 HC1 size runs** (studentized plan TODO-7d, first pass at n_T = 24 and 48): `harness_hc_types.R` now
    runs several (job, n_T) cells in one R process, takes `HC_HARNESS_SE` / `_NT` / `_BUDGET_S` / `_TAG` /
    `_SEED_OFFSET`, n = 4 n_T, checkpoints every 5 data sets, and reports observed-SE failures; `jobs.csv` gained
    `InferenceOrdinalGCompMeanDiff` (48) and `InferenceContinRobustRegr` (49). One 2-core process, r = 39, 720 s per
    cell at n_T = 24 (118-400 data sets, MC SE 0.011-0.023) and 560 s at n_T = 48 (60-176, MC SE 0.016-0.039). HC1 size
    at n_T = 24 / 48: beta 0.068 / 0.028, PO 0.048 / 0.045, PPO 0.049 / 0.054, adjacent-category 0.027 / 0.100, ordered
    probit 0.055 / 0.012, ordinal G-computation 0.065 / 0.049 (pass; class SE 0.11-0.29); cauchit 0.210 / 0.146 and
    robust regression 0.125 / 0.100 (fail; DECISION-v1.1.0-TODO-294at). HC0 = HC1 exactly in a permutation test (one
    constant factor). No dropped draws. Written into the studentized plan's §2c (table), §2d and TODO-7d; the six
    passing classes moved to "Yes". Not run: hurdle / ZI / ZOIB / continuation-ratio / stereotype / cloglog (no
    weak-null cell on the harness), the n_min grid and power cell. Per-cell CSVs stay gitignored (`res_hc/job_*.csv`).
    **(2) Studentized randomization statistic:** studentized plan TODO-2 is not built
    (`edi_randomization(statistic = "studentized")` still raises
    `randomization_studentized_statistic_not_yet_available`); its `se` hooks exist, so this piece stays gated on TODO-2.
    **(3) The `"auto"` flip:** prepared, not applied: the switch stays `FALSE` in the tree and the flip (switch to TRUE
    plus the NEWS sentence) is a patch, because the ruled calibration subset has no studentized resampling cell to
    measure it and the owner's tooling commits the working tree periodically (it committed this TODO's test edits in
    `1ff120f8`), so a TRUE switch would land without its golden commit; see
    [DECISION-v1.1.0-TODO-294ar](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-294ar). Tests pass
    under both settings (the per-replicate file sets the switch each way; with it forced on, 18 bootstrap /
    rand-bootstrap / unified-API files were run; the one parity test that compared the default studentized interval
    to the 1.0.x method, `test-unified-api-family-bootstrap-resample-and-registry.R`, now names
    `se = "class_default"`). A resolved `"auto"` is cached with the call, so the switch must stay a load-time constant
    (the test builds fresh objects per setting). Would move with the flip (not regenerated): 350 of the 566 studentized-type rows of
    `R/dev_tests/unified_api_golden/unified_api_golden_verbs.rds` (312 status ok; HC2 on 16 tier 1-2 classes, HC1 on
    19 tier-3 classes, `"classical"` on `InferenceAllSimpleMeanDiffPooledVar`, numerically its own pooled SE); the
    comprehensive-suite CSV columns of the studentized / bootstrap-t / symmetric-percentile-t bootstrap and the
    studentized / symmetric-percentile-t randomization-bootstrap procedures of the same classes and of the tier-4 KK
    classes on KK designs; no calibration baseline (none uses these procedures); no Python fixture. Tests:
    `test-studentized-resampling-se-per-replicate-sandwich.R` gained tier 3 (beta: each bootstrap and
    bootstrap-randomization replicate's HC0 / HC1 equals `edi_wald(se = )` refitted on that replicate's rows; the pivot
    formula; HC2 refused), tier 4 (KK GEE on `DesignFixedBinaryMatch` pairs: CR1 / CR2b pivots, CR1 / CR0a replicate
    ratio, HC refused) and the `"auto"` resolution after the flip on both (HC1 for beta, the class's CR default for the
    GEE); 460 expectations with the switch off, 441 with it on, 0 failures.
  - Decided 2026-12-22 (owner): add a bootstrap-t cell to the calibration fast tier, run it off and on, then flip; see [DECISION-v1.1.0-TODO-294ar](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-294ar).
  - 2026-12-23 (agent): **resampling `se = "auto"` flipped** (`EDI_UNIFIED_STUDENTIZED_SE_AUTO_FOLLOWS_WALD = TRUE`).
    Calibration (`studentized_boot_se_auto_calibration.R`, bootstrap-t, B = 199, `~ .`, null, off -> on on the same data;
    size at 0.05): n = 50 (323 replicates, 239 p-values for the GEE) OLS 0.043 -> 0.050, logit 0.077 -> 0.053, beta
    0.056 -> 0.062, KK GEE 0.025 -> 0.029; n = 200 (160) 0.044 -> 0.044, 0.056 -> 0.050, 0.063 -> 0.069, 0.069 -> 0.069. 6 of
    323 logit intervals at n = 50 become NA (HC2 on near-separated resamples, wider than the stability cap). Goldens: 312 of
    the 566 non-Bayesian studentized cases moved (HC1 138, HC2 124, `"classical"` 50), all still ok; the other rows are
    untouched (`recapture_studentized_se_auto_flip.R`). `InferenceAllSimpleMeanDiffPooledVar`'s bootstrap intervals
    do move: `"class_default"` divides each resample by the unpooled SE, `"classical"` by the pooled one. Separately, 72 of
    the 566 cases already differ from the stored golden with the switch off (older drift, not examined, not spliced).
    Not regenerated: the comprehensive-suite CSVs.
  - Owner decision pending: [DECISION-v1.1.0-TODO-294at](../../future_release_plans/PENDING_DECISIONS.md#DECISION-v1.1.0-TODO-294at) (cauchit and robust regression fail the tier-3 HC1 size gate: keep `"estimate"`, add a minimum-n rule, or try another SE?).
  - Decided 2026-12-22 (owner): refuse a sandwich `se` on the studentized Bayesian bootstrap in v1.1.0, as built; weighted sandwiches move to v1.2.0-TODO-293; see [DECISION-v1.1.0-TODO-294ac](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-294ac).
  - Decided 2026-12-22 (owner): refuse `se = "jackknife"` on the studentized resampling specs in v1.1.0, as built; a per-replicate jackknife SE moves to v1.2.0-TODO-294; see [DECISION-v1.1.0-TODO-294ad](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-294ad).
  - Owner decision pending: [DECISION-v1.1.0-TODO-294ae](../../future_release_plans/PENDING_DECISIONS.md#DECISION-v1.1.0-TODO-294ae) (studentized bootstrap-randomization with an NA observed sandwich SE: NA, as built, or the percentile fallback?).
- [x] TODO-8 (required since DECISION-v1.1.0-TODO-294; was optional): `edi_wald(df = )` (design point 4): Bell–McCaffrey df for HC2 / CR2 on tier 1 (the default there), t(G − 1) for CR0 / CR1, the existing references
  elsewhere. `bell_mccaffrey` (default) and `imbens_kolesar` (Imbens–Kolesár) per DECISION-v1.1.0-TODO-294b, both computed in the C++
  engine (TODO-13). Parity: `clubSandwich::coef_test(..., test = "Satterthwaite")` and
  `dfadjust::dfadjustSE(IK = FALSE)` for `bell_mccaffrey`, `dfadjustSE(IK = TRUE)` for `imbens_kolesar`. Test 8's `bell_mccaffrey`, `imbens_kolesar` and
  `clusters` rows for every tier already shipped.
  - Done, checked 2026-12-12 (agent). `edi_wald(df = )` takes `"auto"`, `"class_default"`, `"bell_mccaffrey"`,
    `"imbens_kolesar"`, `"clusters"`, `"residual"`, `"normal"` or a number (`unified_api_family_wald_asymp.R`: schema,
    `edi_unified_wald_default_df()`, pair rule `edi_unified_wald_check_pair()`). `"auto"` gives Bell–McCaffrey for HC2
    on tier 1 and for CR2a / CR2b (tiers 1–2), t(G − 1) for CR0a / CR0b / CR1 / CR3, residual for `"classical"` / other
    HC on tier 1, normal for HC on tier 2, the class's own reference for `"class_default"` / the jackknife. Both
    `df_bell_mccaffrey` and `df_imbens_kolesar` (and `df_clusters`) come from the C++ engine (`robust_sandwich_engine.cpp`,
    `bell_mccaffrey_df()`). Parity: `test-robust-se-df-parity-linear.R` (goldens + live vs `clubSandwich::coef_test(test =
    "Satterthwaite")`, `dfadjust::dfadjustSE(IK = FALSE / TRUE)`, 3214 expectations) and `test-robust-se-df-parity-glm.R`
    (tier-2 rows incl. the CR2b Satterthwaite and hand-coded CR2a df, 3798). Also green with NOT_CRAN=true:
    `test-wald-explicit-df-with-class-or-jackknife-se.R` (567), `test-unified-api-wald-df-not-applicable-to-compute-se.R`
    (12), `test-robust-se-per-call-selection-and-refusals.R` (785), `test-robust-se-glm-per-call-selection-and-refusals.R`
    (275), `test-robust-sandwich-engine-parity.R` (169); 0 failures. Tiers 3–4 df rows ship with TODO-5 / TODO-6 /
    TODO-11 / TODO-12; `df_type_default` in the registry is TODO-10's.
- [ ] TODO-9: Docs. The `edi_wald()` spec page documents `se` and `df` (the vocabulary, `"auto"`, the pairing rules);
  each class page lists its tier, its accepted and refused `se` values and its defaults (generated from the registry,
  with the unified plan's TODO-10 Rd work, regenerated once in its Phase 4). The "Which robust SE?" vignette is
  TODO-27 (tier 5, closeout; moved there by the owner 2026-12-12).
  Each class's help page states its default `se` and `df` (and links the TODO-27 vignette once it exists); every result prints its resolved
  `se` / `df`.
  Python parity: not applicable in v1.1.0 (DECISION-v1.1.0-TODO-294v); `ols_hc2_post_fit`'s docstring is updated.
  - 2026-12-12 (agent), partial: the `edi_wald()` spec page (`edi_wald.Rd`, roxygen in
    `unified_api_family_wald_asymp.R`) now documents the full `se` vocabulary (`"auto"`, `"class_default"`,
    `"classical"`, HC0–HC5 / HC4m, CR0a/CR0–CR3 with the CR0b / CR1 / CR2a / CR2b conventions, the jackknife,
    `"bootstrap"` not yet accepted), the `"auto"` resolution written for after TODO-10 (HC2 + Bell–McCaffrey on tier 1,
    HC2 + normal on the ten tier-2 GLM classes, PooledVar `"classical"` + residual df per DECISION-v1.1.0-TODO-295,
    class default elsewhere until its tier ships), which classes support the sandwich types, the 294l / 294p boundary
    NA, that `se` changes only SE-based procedures; `df` (each rule with its references, the `"auto"` pairing, the
    pair-legality rules, explicit df per 294g / 294j / 294o); `nuisance` (HC1 k = p held fixed, p + 1 estimated, 294n).
    Not regenerated yet (one roxygenize after TODO-10 lands). Still open: the per-class pages listing tier, accepted
    / refused `se` and defaults (with the unified plan's TODO-10 Rd work); confirming every result's print shows the resolved `se` /
    `df` (`procedure_used()` and the Wald diagnostics record them; print not audited);
    Python parity. (The NEWS entry moved to TODO-10, owner 2026-12-12.)
  - 2026-12-12 (agent), per-class pages done in source (not regenerated: one roxygenize after all agents finish):
    `rd_wald_se_section()` (end of `R/EDI/R/inference_small_sample_doc.R`) renders a "Wald standard errors" section
    that `rd_small_sample_section()` appends to every class page carrying its `@eval` tag (the 88 public classes; the
    legacy IVWC classes, `InferenceRandCustom` and `InferenceSuite` have no such tag). Per class it shows the
    robust-SE tier (1-4 or none; labelled so it is not confused with the inference registry's likelihood tier),
    the class's own SE (`robust_se_current`), the accepted `se` values (with the cluster-design / unit-only
    restrictions), the refused ones (split into "applies, waits for tier 3 / 4 or the class's sandwich" and the
    rest), what `se = "auto"` / `df = "auto"` give on unit and on cluster / KK-pair designs, the accepted `df`, and
    the `df = "auto"` pairing for each explicit sandwich type; it links `edi_wald()`, not a vignette. Nothing is
    hand-listed: it reads `EDI_INFERENCE_ROBUST_SE_PROPERTIES`, `EDI_UNIFIED_CLASS_SUPPORT` (`wald_se_types`,
    `wald_df_types`, capabilities) and calls `edi_unified_wald_auto_se()` (with the design's cluster status supplied,
    the one fit-time input) and `edi_unified_wald_default_df()`, so TODO-10's and the tier TODOs' changes flow in
    at the next roxygenize. The tier is derived (`rd_wald_se_tier()`: `sandwich_fit` "ols" / "glm", else the
    applicable types), since the registry has no tier field. Test:
    `test-rd-wald-se-section-matches-registry.R` (OLS, logit, PooledVar, proportional odds; every tagged class
    renders; tier derivation pinned; checkRd clean). Still open from TODO-9: the result print audit and Python parity.
  - 2026-12-12 (agent), Python parity audit: `edi_kernels` exposes raw model-fitting kernels only. It has no
    inference classes, no `edi_wald()` or other procedure spec, no `se` / `df` / `nuisance` argument, and does not bind
    the sandwich engine (`robust_sandwich_engine.cpp` is not in `python/cmake/edi_core_sources.cmake`; TODO-13 defers
    it). So test 6's "classes exposed there" is empty. The one robust-SE function is `ols_hc2_post_fit` (HC2 on
    unweighted OLS, `z_vals` = coefficient / SE, no df, 1 − h clamped at eps). Its docstring (`python/cpp/bindings_continuous.cpp`
    and `python/src/edi_kernels/_core.pyi`) now places it in R's vocabulary: the `"HC2"` type, R's tier-1 default
    pairs it with the Bell–McCaffrey df that Python does not compute, a leverage-1 unit is finite here and NA in
    `edi_wald(se = "HC2")`, and nothing else of `se` / `df` / `nuisance` exists in Python. `python/CHANGELOG.md`
    Unreleased → Documentation has the entry. The installed `_core` keeps the old runtime docstring until the next
    wheel build (none run). Tests against the existing editable install in `~/.venvs/edi-py`:
    `test_ols_hc2_post_fit.py` 6, `test_input_checks.py` 598, `test_binding_defaults_match_r.py` 6 passed; no new test
    (docs only). The docstring's "default on InferenceContinOLS / InferenceContinLin from EDI 1.1.0" sentence follows
    TODO-10's tier-1 rule; recheck it if that rule changes.
  - Decided 2026-12-12 (owner): R-only for v1.1.0; Python parity (test 6 and this TODO's item) not applicable; see [DECISION-v1.1.0-TODO-294v](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-294v).
  - 2026-12-12 (agent), result print audit. Every display path checked on InferenceContinOLS (unit and cluster),
    InferenceIncidLogRegr, InferenceCountNegBin (`nuisance = "estimated"`), PooledVar and InferenceOrdinalPropOddsRegr
    (own SE). `print()` / `format()` of an `edi_result` (compute_se / compute_pval / compute_ci) and `procedure_used()`
    already showed the resolved spec, never `"auto"` (`se = "HC2"` / `"CR2b"` / `"classical"` / `"class_default"` /
    `edi_jackknife(...)`, `df = "bell_mccaffrey"` / `"normal"` / `"residual"` / a number, `"not_applicable"` on
    compute_se()), and `nuisance` only when `"estimated"` (294m). Gap fixed: the numeric df of a df rule was not
    printed; `format.edi_result()` (`R/EDI/R/unified_api_result.R`, helper `edi_result_wald_reference()`) now appends
    `reference: t(30.16)` / `normal` to an `edi_wald()` result whose df is a rule, from `attr(, "diagnostics")$df`, else
    the test statistic's df (so the class's own p-value prints `reference: t(37)`). `get_summary(procedure = )` already
    showed the resolved spec and the treatment's df number (its note). The no-argument `get_summary()` header line is
    DECISION-v1.1.0-TODO-294u's (TODO-10's agent). Test: `test-wald-result-print-shows-resolved-se-df-and-nuisance.R`
    (417 expectations; the printed se / df are checked against `procedure_used()` and the diagnostics, not hard-coded).
    Not changed, owner decisions raised:
  - Decided 2026-12-12 (owner): the class's own Wald records its reference df so its CI prints it; see [DECISION-v1.1.0-TODO-294w](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-294w).
  - 2026-12-12 (agent), DECISION-v1.1.0-TODO-294w (b) implemented: the class-default / jackknife-Wald branch of the
    Wald dispatch (`unified_api_family_wald_asymp.R`, its final return; helper `edi_unified_wald_own_reference_diag()`)
    records `df_type = "class_default"` and `df` (Inf = normal) in the diagnostics. The p-value takes its validated test
    statistic's df; the interval takes the class's reference df (`cached_values$df`, or the jackknife summary's df; Inf
    when not finite) only when the class's interval equals estimate -/+ q * SE with that reference, so an interval with
    no single t / normal reference records nothing and prints as before. Checked: OLS `t(37)` and jackknife `normal`,
    InferenceIncidLogRegr / InferenceCountQuasiPoisson `normal`; InferenceCountPoisson (design-conservative union),
    InferenceIncidGCompRiskRatio (log scale) and PooledVar's own Wald record nothing, on interval and p-value alike.
    Test: the print test gained one block (462 expectations in all). Green with NOT_CRAN=true:
    `test-wald-explicit-df-with-class-or-jackknife-se.R` 567, `test-robust-se-tier2-class-default-unchanged.R` 292,
    `test-unified-api-verbs-dispatch-to-existing-procedures.R` 45, `test-unified-api-family-wald-asymp-one-sided-pvalues.R`
    112, `test-unified-api-family-wald-asymp-variance-and-registry.R` 525, `test-information-provenance-labels.R` 250,
    `test-robust-se-tier1-class-default-unchanged.R` 261, `test-unified-api-family-exact-jackknife-model-free-and-jackknife.R`
    453, `test-unified-api-missing-se-returns-na-with-reason.R` 84; 0 failures.
  - Decided 2026-12-12 (owner): InferenceSuite gets a key of the resolved se / df under its table, and its se row follows the request's se (built 2026-12-16); see [DECISION-v1.1.0-TODO-294x](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-294x).
  - 2026-12-16 (agent), DECISION-v1.1.0-TODO-294x built (`R/EDI/R/inference_suite.R` only). The wide view carries
    each task's resolved `se` / `df` as an attribute (`se_df`, from `run_all_inference_task_se_df()`: the `se` / `df`
    arguments of `procedure_used()` of the task's p-value, else CI, result, `"not_applicable"` dropped, plus
    `reference: t(<df>)` / `normal` from `edi_result_wald_reference()`; the `procedure` text when the `result` column is
    gone), so its columns are unchanged. `run_all_inference_build_display_table()` returns `se_df_key` (one entry per
    class / request in table order, `"<class> / <request>"`; requests with no SE, such as a randomization test, left
    out) and the text table (`print()`), the live `screen = TRUE` table (`run_all_inference_print_live_se_df_key()`,
    after the cov mod key) and the HTML report (`<h2>SE / df key</h2>` after the cov mod key) print it under the table;
    column widths and caps untouched. The `se` row of a request whose spec is an `edi_wald()` (the jackknife request
    included) is `compute_se(procedure = edi_unified_se_spec_of(<task spec>))` (`run_all_inference_se_row_spec()`);
    other requests, and a request the class does not offer, keep `compute_se(procedure = edi_wald())`
    (DECISION-v1.1.0-TODO-294as pending). Roxygen (`run_all_inference()` `screen` / `quantity = "se"`,
    `print.EDIInferenceSuiteResults()`) describes the key; parse-checked, not regenerated. Test:
    `test-inference-suite-se-df-key-and-request-se-row.R` (7 tests, 76 expectations: wald + hc1 on OLS / PooledVar,
    randomization omitted, a KK21 design with CR1 / CR2b, the HTML report, a hand-built table with no key, a request the
    class does not offer, the jackknife; key text checked against `procedure_used()` / `format()` of each result, `se`
    rows against `compute_se()` of the request). No existing print / golden test pinned the old `se` row; the
    reference tests of the display builder, pretty / HTML tables, live cov key and print / summary, and the suite tests
    listed in the hand-off, pass unchanged. With this, nothing in TODO-9 is open but the one roxygenize (the edi_wald
    page, the per-class "Wald standard errors" sections and this key's docs); the vignette link waits on TODO-27.
  - Owner decision pending: [DECISION-v1.1.0-TODO-294as](../../future_release_plans/PENDING_DECISIONS.md#DECISION-v1.1.0-TODO-294as) (the suite's `se` row of a Wald request the class does not offer: the class's default SE, as built, or refused?).
- [ ] TODO-10: Apply the owner's ruling on the default SE (DECISION-v1.1.0-TODO-294, decided 2026-12-02:
  switch the Wald default in v1.1.0).
  - Record the ruling as a new registry field, `se_type_default`, in `EDI_INFERENCE_ROBUST_SE_PROPERTIES`
    (`robust_se_props()` gains the argument), one value per concrete class: HC2 for tiers 1–2, HC1 for tier 3, CR2
    for tier 4 where `cr_types_applicable` has it, else CR1. Ruled exception: `InferenceAllSimpleMeanDiffPooledVar`
    gets `"classical"` with `df_type_default` `"residual"` (DECISION-v1.1.0-TODO-295); the registry test pins it as
    the one tier-1 class whose default is not HC2. Classes with their own robust SE (the "Not applicable"
    row: `nid`, Neyman, DeLong, pair jackknife, KM) get their `robust_se_current`; classes with no SE at all get
    `NA`. A companion field `df_type_default` records the reference (design point 4).
  - `se = "auto"` resolves through this field and nowhere else (replacing Phase 1's `"auto"` → `"class_default"`): the Wald family's resolution hook reads it for `edi_wald()` and the resampling families' hooks for
    the `se =` argument of the studentized resampling specs (including the studentized randomization statistic's
    default, v1.1.0-TODO-289); no class hardcodes the rule.
  - The registry test pins it: every `se_type_default` is `NA` or a member of that class's `hc_types_applicable` ∪
    `cr_types_applicable` ∪ `"classical"` / `robust_se_current`; and for a sample of classes (OLS, a logit GLM, a
    tier-3 likelihood, a KK class), `compute_se()` with `edi_wald()` equals `compute_se()` with
    `edi_wald(se = <se_type_default>)`.
  - **Unified-API Phase 5 flip 2 lands here** ([DECISION-v1.1.0-TODO-299ar](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-299ar)): the tier 3–4
    switches (with v1.1.0-TODO-55, CR2 on cluster designs) and the resampling families' studentized `se = "auto"`
    (with TODO-7) are each their own commit, so every golden change traces to one ruling (unified plan R6), followed
    by a calibration subset run; path audits and benchmarks at the release run.
  - **Rollout:** a class switches to its ruled default in the same change that ships the type (TODO-2 to TODO-6,
    TODO-11, TODO-12); until then its `se_type_default` stays `robust_se_current`, so `"auto"` never names an
    unsupported type. The registry test also checks `se_type_default` ∈ the accepted set at all times.
  - **Goldens:** regenerate, once per tier change, the fixtures that pin defaults (testthat goldens, Python parity
    fixtures, the comprehensive-suite CSVs, the calibration baselines). Fixtures that exist to pin `lm` / `glm` /
    `sandwich` parity pass `edi_wald(se = "classical")` or `se = "class_default"` (or the type they compare) explicitly and are not regenerated.
    The diff of each regeneration is reviewed: only SE-based columns (design point 3) may move.
  - NEWS (v1.1.0): the default change per tier, the classes affected, and `edi_wald(se = "class_default")` to get the old
    numbers. (Owns the NEWS entry; moved here from TODO-9 by the owner 2026-12-12.)
  - Progress 2026-12-12 (agent): tiers 1-2 flipped. The registry has `se_type_default` / `df_type_default` plus
    `cr_type_default` / `cr_df_type_default` (cluster and KK-pair designs) for every class (`robust_se_props()` sets
    the rollout value, the class's own `robust_se_current`, NA for `"none"`); the 18 classes with a `sandwich_fit` get
    HC2 (tier 1 with `"bell_mccaffrey"`, tier 2, including the three G-computation classes, with `"normal"`) and on
    cluster / pair designs CR2b with `"bell_mccaffrey"`; `InferenceAllSimpleMeanDiffPooledVar` gets `"classical"` /
    `"residual"` on unit designs and its own Wald (`cr_type_default` `"pooled"`, so `"class_default"`, with its
    cluster-independence warning) on cluster designs (DECISION-v1.1.0-TODO-295; numbers unchanged, except that with
    one subject in an arm `"classical"` is defined where its own Wald returned NA). `edi_unified_wald_auto_se()` is the only reader:
    a default the class does not list in `wald_se_types`, a non-raw `estimate_type` and a non-`"conditional"`
    estimand (the sandwich path computes the fitted contrast, not a per-call marginal estimand) resolve to
    `"class_default"`; an explicit `information` ("fisher" / "observed") also keeps `"class_default"`.
    `InferenceAllSimpleAverageDiff` per DECISION-v1.1.0-TODO-294t (c): `se_type_default` `"unpooled"` (its own Welch
    interval) on unit designs, CR2b + `"bell_mccaffrey"` on cluster / pair designs. The no-argument `get_summary()`
    per DECISION-v1.1.0-TODO-294u (d): `edi_summary_default_robust_table()` gives every coefficient row the default
    sandwich covariance (the engine's full `hc_meat_cpp()` matrix, already returned for v1.1.0-TODO-298), the treatment
    row from the default verbs, and a header line naming the SE type and df
    (`test-get-summary-default-robust-se-every-row.R`: OLS vs `sandwich::vcovHC` HC2 and clubSandwich CR2, logit vs
    `vcovHC` HC2, unchanged classes). Tests: `test-robust-se-default-is-ruled-robust-type.R` (registry pins, and on every tier-1 /
    tier-2 class and unit / cluster / pair design `edi_wald()` and the no-procedure verbs equal the named type);
    the tier-1 / tier-2 class-default goldens now pin `se = "class_default"` only (not regenerated: their numbers did
    not change). `InferenceCountRobustPoisson`'s sandwich parts now repeat its covariate-dropped warning on every call
    (DECISION-v1.0.7-TODO-235), as its own Wald did. NEWS entry written. Still open: the resampling families'
    studentized `se = "auto"` still resolves to `"class_default"` (they accept no sandwich type until TODO-7);
    Python parity fixtures, the comprehensive-suite CSVs and the calibration baselines are not regenerated; tiers 3-4
    flip with their tier TODOs.
  - Decided 2026-12-12 (owner): `InferenceAllSimpleAverageDiff` keeps its Welch interval on unit designs, CR2 + Bell-McCaffrey on cluster / pair designs; see [DECISION-v1.1.0-TODO-294t](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-294t).
  - Decided 2026-12-12 (owner): every row of the no-argument `get_summary()` table uses the default Wald sandwich (HC2 / CR2), with a header naming the SE type; see [DECISION-v1.1.0-TODO-294u](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-294u).
- [ ] TODO-11 (added 2026-12-02): Tier 4 random-effects fits. Per-cluster scores of the marginal likelihood for
  `InferenceContinKKGLMM`, `InferenceIncidKKCondLogitGLMMOneLik`, `InferenceCountKKGLMM`, `InferencePropKKGLMM`,
  `InferenceOrdinalKKGLMM`, the 4 `InferenceOrdinalKKCLMM*` and both `InferenceSurvivalGLMMWeibullFrailty*OneLik`;
  CR0/CR1 (CR0–CR3 for the LMM via its GLS hat matrix). Handle the boundary variance component as above. Parity:
  `merDeriv` + `sandwich` on the `lme4` equivalent, and `clubSandwich::vcovCR` for the LMM: test 8's tier-4 LMM and
  GLMM / CLMM / frailty rows.
  - 2026-12-16 (agent), step A (types per call, defaults unchanged): registry `sandwich_fit = "cluster"` and
    `cr_types_supported` for the 11 classes (`EDI_ROBUST_SE_RANDOM_EFFECT_CLASSES`); each has a private
    `wald_cluster_parts()` hook on the plan TODO-22 exports (no new C++; `EDI.so` of 13:48 already had them):
    `edi_wald_random_effect_parts()` (`helper_robust_sandwich.R`) lays the G cluster scores (`score_g`) on the n fitted
    rows so CR1 = G / (G - 1) (n - 1) / (n - k) counts the rows, as the other tier-4 classes
    (DECISION-v1.1.0-TODO-294aq pending), k = the parameters left in the sandwich; `edi_wald_lmm_gls_parts()` hands the
    LMM's GLS pieces (Xw, whitened residuals, `bread_gls`, `theta` / `theta_rho`). Types: CR0a / CR0b / CR1 for
    `InferenceCountKKGLMM` (Poisson, 40 adaptive nodes), `InferencePropKKGLMM` (clogit + GLMM), `InferenceOrdinalKKGLMM`,
    the 4 CLMMs (the fit's own Hessian as information, 60 nodes, one node without pairs), both frailty OneLik classes
    (log-normal: 30 adaptive nodes; log-gamma: the Clayton export, pairs + singletons); CR0a-CR3 (with Bell-McCaffrey for
    CR2) for `InferenceContinKKGLMM` (GLS sandwich, both variance components held at their estimates = clubSandwich on
    `lmer(REML = FALSE)`; CR2b with the fitted exchangeable covariance per TODO-22's finding; CR2a offered too) and for
    `InferenceIncidKKCondLogitGLMMOneLik`, which has no random effect since v1.0.5 (its fit is the reservoir-logit
    logistic on independent rows, InferenceIncidKKCondLogitOneLik's likelihood): its parts are
    `fast_logistic_regression_with_var_cpp()`'s at the class's coefficients, each row its own cluster (registry
    `cr_types_applicable` widened from CR0-CR1). The treatment coefficient stays conditional. Boundary variance component:
    as built by TODO-22 (DECISION-v1.1.0-TODO-294am pending): the exports hold the last parameter at its estimate at
    |log sigma| >= 5 (Clayton log theta <= -5 or at 6) or on a non-PD information; seen on the smoke data (InferencePropKKGLMM
    fits log sigma = -8, its clamp, and the sandwich is then the fixed-effects one). The LMM's GLS sandwich holds both
    variance components anyway. Weighted (bootstrap case-weight) refits: the exports are unweighted, so a sandwich on
    such a fit is refused with a reason (`sandwich_weighted_fit_unsupported` for the reservoir logit; elsewhere the
    weighted estimate differs from the cached unweighted fit, so `sandwich_fit_differs_from_class_fit`); the Bayesian
    bootstrap keeps the class's own SE (plan TODO-7). The KK hurdle-Poisson GLMM class was done by TODO-6
    (`kk_glmm_cluster_sandwich_parts_cpp()`); no other class uses `hurdle_poisson_glmm_cluster_sandwich_parts_cpp()`.
    Class-support declarations and the frozen fixture refreshed for the 11 classes.
  - 2026-12-16 (agent), step B (TODO-10's tier-4 flip for these classes, its own hunks; patch saved as
    `todo11_stepB.patch` in the agent's scratch dir): the flip loop no longer skips them, so `cr_type_default` /
    `cr_df_type_default` = CR2b / `"bell_mccaffrey"` for `InferenceContinKKGLMM` and
    `InferenceIncidKKCondLogitGLMMOneLik`, CR1 / `"clusters"` for the other nine; `se_type_default` stays their own SE
    (designs without pairs). NEWS sentence added to the v1.1.0 robust-SE entry. Would move (not regenerated): the
    unified-API verbs golden (`R/dev_tests/unified_api_golden/unified_api_golden_verbs.rds`) default Wald SE / CI /
    p-value rows of these 11 classes on KK designs (and their no-argument `get_summary()` treatment row), the
    comprehensive-suite CSV Wald columns and calibration baselines of the same classes; no Python fixture.
  - Tests: `test-robust-se-df-parity-random-effects-tier.R` (133 expectations, live references: clubSandwich
    CR0 / CR1S / CR2 / CR3 and Satterthwaite df on `lmer(REML = FALSE)` to 2e-4 (two ML optimizers); `sandwich::vcovCL` /
    clubSandwich on `glm()` of the reservoir-logit rows to 1e-6; merDeriv `estfun` + full observed `vcov` on
    `glmer(nAGQ = 25)` to 5e-3 (25 vs 40 adaptive nodes, lme4's finite-difference Hessian); numDeriv cluster sandwiches
    of R-coded GH likelihoods (CLMM logit, clogit + GLMM, Clayton) or the kernels' per-cluster negative log-likelihood
    (ordinal GLMM, log-normal frailty) to 1e-4; refusals; the default per the registry); updated
    `test-robust-se-df-parity-cluster-tier.R` (the "cluster" class set) and `test-robust-se-default-is-ruled-robust-type.R`.
    Not done: a stored goldens fixture for this tier (test 8's "goldens and live parity"); the CLMM probit / cauchit /
    cloglog links are smoke-checked only.
  - Owner decision pending: [DECISION-v1.1.0-TODO-294aq](../../future_release_plans/PENDING_DECISIONS.md#DECISION-v1.1.0-TODO-294aq) (n in CR1: the fitted rows, as built, or the clusters?).
  - 2026-12-16 (agent), test 8 goldens leg for the random-effects tier: generator
    `R/dev_tests/robust_se_df_goldens/generate_robust_se_df_goldens_random_effects.R`, fixture
    `R/EDI/tests/testthat/fixtures/robust_se_df_goldens_random_effects.R`, helper
    `helper-robust-se-random-effects-tier-goldens.R`, test `test-robust-se-df-goldens-random-effects-tier.R`. 28 cells,
    8 cases, 8 classes (the CLMM probit / cauchit / cloglog links left out: the live test only smoke-checks them).
    References are independent of EDI (lmer + clubSandwich, glm + sandwich / clubSandwich, glmer(nAGQ = 25) +
    merDeriv, and R-coded likelihoods maximized by the generator with numDeriv sandwiches; rows, groups and pairs
    rebuilt in R from the data). Regenerating needs lme4, clubSandwich, sandwich, merDeriv, numDeriv, MASS, survival.
    Test: 318 pass / 0 fail / 1 skip with the reference packages hidden, 326 / 0 / 0 with them installed. EDI matches
    every reference far inside the live tolerances (about 1e-9 relative; Clayton 5e-7). Not ticked: decisions 294am /
    294aq are pending.
- [x] TODO-12 (added 2026-12-02): Cluster-robust quantile-regression SE (Parente & Santos Silva 2016: cluster-summed
  subgradient scores, kernel-density bread) as CR0/CR1 for `InferenceContinKKQuantileRegrOneLik`,
  `InferencePropKKQuantileRegrOneLik`, and the non-KK quantile classes on cluster designs. Parity: `quantreg`'s
  cluster bootstrap (`boot.rq` with `cluster =`) within MC error. Hagemann's (2017) wild gradient bootstrap is the
  small-G alternative, kept for later. Test 8's tier-4 quantile row.
  - Defaults per [DECISION-v1.1.0-TODO-294z](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-294z)
    (owner 2026-12-16): Gaussian kernel, Hall-Sheather bandwidth, interpolated points scored τ; the uniform kernel
    must be selectable by the user. Documentation required in this TODO: the quantile classes' help pages and the
    `edi_wald()` page state the default kernel and how to pick the uniform one, and cite both references:
    `quantreg::summary.rq(se = "ker")` (Koenker 2005) for the Gaussian kernel, Stata's `qreg2` (Machado, Parente &
    Santos Silva) / Parente & Santos Silva (2016) for the uniform one.
  - 2026-12-16 (agent), step A (types per call, defaults unchanged): registry `sandwich_fit = "cluster"`,
    `cr_types_supported` CR0 / CR0a / CR0b / CR1 and a new field `wald_density_supported` (TRUE on the four classes;
    `robust_se_props(density_supported = )`, validated: needs `sandwich_fit` "cluster") for
    `InferenceContinQuantileRegr`, `InferencePropQuantileRegr`, `InferenceContinKKQuantileRegrOneLik`,
    `InferencePropKKQuantileRegrOneLik`; HC axis unchanged (own `nid`, no HC type, no `"classical"`, no CR2 / CR3).
    Hook `private$wald_cluster_parts(density = NULL)` (shared `QuantileRegrSharedPrivate` and the
    `KKQuantileRegrOneLik` component, its contract in `contracts_mixins.R`) calls `edi_quantile_wald_cluster_parts()`
    (`helper_matching.R`): refits the class's own full fit, takes TODO-23's C++ pieces at it and hands scores + bread to
    `edi_unified_wald_glm_sandwich_fit(kind = "cluster")` -> `hc_meat_cpp()`; non-KK rows are the design's subjects
    (design clusters or KK pairs), the KK stacked rows each their own cluster (DECISION-v1.1.0-TODO-294ah pending).
    **User option (per call, unified API §10):** `edi_wald(density_kernel = "gaussian" | "uniform", density_bandwidth =
    "hall_sheather" | "bofinger")`, the `nuisance` pattern: defaults accepted everywhere and left out of the printed
    spec, a non-default value refused on other classes (`wald_density_not_supported`) and with a non-CR `se`
    (`wald_density_se_not_supported`); memo key `se|density_<kernel>_<bandwidth>`; diagnostics record the kernel /
    bandwidth on these classes; `get_vcov()` / `get_summary()` pass it through. Class support and the frozen
    fixture updated for the four classes; `test-robust-se-df-parity-cluster-tier.R`'s tier-4 class list extended.
    Docs: new `@section Cluster-robust standard errors` on `InferenceContinQuantileRegr` (inherited by the other
    three): default Gaussian / Hall-Sheather as `quantreg::summary.rq(se = "ker")` (Koenker 2005), how to pick
    `density_kernel = "uniform"` (Stata `qreg2`, Machado, Parente & Santos Silva; Parente & Santos Silva 2016) and
    `density_bandwidth = "bofinger"`, Powell (1991) for the bread; `edi_wald()` `@param density_kernel,density_bandwidth`
    with the same content and references (not roxygenized).
  - 2026-12-16 (agent), step B (TODO-10's flip for these classes): `cr_type_default` / `cr_df_type_default` = CR1 /
    `"clusters"` (the generic tier-4 loop), `se_type_default` stays `nid` (own SE on designs without clusters). NEWS
    sentence added to the v1.1.0 robust-SE entry. Test `test-quantile-regr-cluster-robust-se-parente-santos-silva.R`
    (506 expectations, 0 failures): every class x kernel x bandwidth x CR type = an R coding of Parente & Santos
    Silva at the class's fit to 1e-8 (cluster-randomized, KK-pair and stacked rows), df G - 1; CR1 within 40% of
    `quantreg::boot.rq(cluster = )` (R = 400; the Gaussian bread runs 5-30% above the wild gradient bootstrap at
    cluster sizes 2-5); refusals; defaults; plumbing. Would move (not regenerated): the unified-API verbs golden rows
    and comprehensive-suite CSV Wald columns / calibration baselines of these four classes on cluster and KK designs
    (default Wald SE / CI / p-value and the no-argument `get_summary()` table, now CR1 + t(G - 1)); the Rd files
    (`edi_wald.Rd`, the four class pages) at the next roxygenize.
  - Decided 2026-12-16 (owner): rename the options to `quantile_kernel` / `quantile_bandwidth`; see [DECISION-v1.1.0-TODO-294al](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-294al).
  - 2026-12-16 (agent): renamed per DECISION-v1.1.0-TODO-294al (b): `edi_wald(quantile_kernel = , quantile_bandwidth = )`
    (same values and behaviour); registry field `wald_quantile_options_supported` (`robust_se_props(quantile_options_supported
    = )`); refusal reasons `wald_quantile_option_not_supported` / `wald_quantile_option_se_not_supported`; memo key
    `se|quantile_<kernel>_<bandwidth>`; diagnostics `quantile_kernel` / `quantile_bandwidth`; roxygen, NEWS and tests
    follow (the notes above keep the old names as history). Also removed a `match.arg()` from the family file (the
    static check in `test-unified-api-family-wald-asymp-variance-and-registry.R`). Done.
  - 2026-12-16 (agent): test 8's goldens leg for the quantile row done: `fixtures/robust_se_df_goldens_quantile.R` (72
    cells: 4 classes, 6 cases x 2 kernels x 2 bandwidths x CR0a / CR0b / CR1), generator
    `R/dev_tests/robust_se_df_goldens/generate_robust_se_df_goldens_quantile.R` (needs quantreg), test
    `test-robust-se-df-goldens-quantile.R`, helper `helper-robust-se-quantile-goldens.R`; rows rebuilt in R, coefficients
    from `quantreg::rq.fit`, never EDI's. 741 pass. The first block still needs quantreg (the classes' own fitter).

C++ machinery TODOs (added 2026-12-02 from the code audit; owner: all in C++, no R computation). Each lands
before, or together with, the tier TODO that uses it; each ships a golden test of its `scores` against
`numDeriv::jacobian` of the per-unit log-likelihood (or `sandwich::estfun` on the reference fit) and of `colSums(scores)`
against the existing total `get_*_score_cpp`, to 1e-8.

- [x] TODO-13 (engine written 2026-12-03 in `R/EDI/src/robust_sandwich_engine.{h,cpp}`, compiled into the owner's
  rebuild 2026-12-03; `tests/testthat/test-robust-sandwich-engine-parity.R` passes against the installed package, 169
  expectations. Done 2026-12-03: the OLS / Lin CR2 callers use `cluster_robust_cr2_variance_cpp()` and the RiskDiff /
  RobustPoisson / ModifiedPoisson callers use `robust_sandwich_variance_from_xtwx_cpp()`; the R helpers in
  `helper_robust_sandwich.R` are deleted (the `RobustSandwichSource` component now wraps the C++ ports); the ports test
  now checks them against clubSandwich CR2 + Satterthwaite df and `sandwich::vcovHC(HC0)` (before the deletion they
  matched the R helpers to 1e-10); the RiskDiff golden, ModifiedPoisson, RobustPoisson, reproducibility-digest and
  registry/component tests pass. Done 2026-12-06: `ols_hc2_post_fit_precomputed_cpp` (and so `ols_hc2_post_fit_cpp`),
  `glm_sandwich_post_fit_cpp` and `glm_cluster_sandwich_post_fit_cpp` in `robust_post_fit_speedups.cpp` now form their
  meat / hat / cluster sums through `edi_sandwich::compute_robust_sandwich` (HC2, HC0, CR0a); `cluster_meat_robust` is
  gone; signatures, return lists and error messages unchanged, no `RcppExports` change. The engine gained two opt-in
  `SandwichInput` fields, defaults leaving `hc_meat_cpp` unchanged: `hat` (precomputed leverage) and
  `one_minus_h_floor` (> 0 keeps `ols_hc2_post_fit_cpp`'s clamp of 1 − h at eps, finite instead of NA). Golden test
  written first, `tests/testthat/test-robust-post-fit-sandwich-golden.R` + `fixtures/robust_post_fit_sandwich_golden.R`
  (pre-fold outputs: high-leverage OLS, a leverage-one dummy unit at the exact fit and at r_1 = 0.3, logistic / Poisson
  HC0, CR0 with unequal sizes, a singleton and unsorted ids, all-singleton clusters). Verified by `sourceCpp` + namespace
  swap under `load_all(compile = FALSE)`: golden, engine parity (169) and the caller / guard tests pass; results move
  ≤ 1.6e-15 relative, except the non-dummy variances of the r_1 = 0.3 leverage-one case, which are cancellation noise
  (the old source alone moves them 2% under `-ffp-contract=off`), so that case is checked normwise. Compiled for real
  by the owner's next unity build. Python: `ols_hc2_post_fit_result` (the `EDI_CORE_ONLY` sibling the wheel binds)
  keeps its own HC2 loop until the engine joins `python/cmake/edi_core_sources.cmake`, which happens only when a Python
  binding for the engine is written (that list holds bound files only); deferred by design. Extended 2026-12-03 per the
  owner's rulings:
  CR0a / CR0b, CR2a / CR2b (DECISION-v1.1.0-TODO-294a), `bell_mccaffrey` / `imbens_kolesar` df (294b), zero-contribution rule for an all-zero
  block (294c); all done 2026-12-03 under `sourceCpp`, 169 expectations pass, parity ≤ 1e-12 except Poisson GLM
  CR2b / CR3 vs clubSandwich at ~1e-8 (clubSandwich mixes the last-IRLS-step bread with final-fit weights; test
  tolerance 1e-7 there). Signature: `hc_meat_cpp(scores, resid, Xw, bread, type, cluster_ids, contrast, theta,
  df_type, unweighted_ols, ...)`; `theta` = V(μ)/prior weight is required for CR2b on weighted fits;
  `imbens_kolesar` is OLS-only (dfadjust defines it only there) and refused on weighted fits; without clusters it
  equals `bell_mccaffrey`):
  `hc_meat_cpp` (design point 2) in a new `robust_sandwich_engine.cpp`: HC0–HC5, HC4m, CR0–CR3 from
  `sandwich_parts`, the H_gg blocks with the pseudo-inverse square root, and the Bell–McCaffrey / t(G − 1) df
  (TODO-8). Port `cluster_robust_cr2_variance()`, `robust_sandwich_meat_from_residuals` and
  `robust_sandwich_variance_from_xtwx` into it, golden-test that OLS / Lin / RiskDiff numbers are unchanged, then
  delete the R versions. Fold `ols_hc2_post_fit_cpp`, `glm_sandwich_post_fit_cpp` and
  `glm_cluster_sandwich_post_fit_cpp` onto it. Blocks TODO-2, TODO-3.
  - Accepted 2026-12-06 (owner): in `test-robust-post-fit-sandwich-golden.R`, the contrived leverage-1 OLS HC2 case
    (1 − h floored at machine eps) compares the whole covariance matrix within 1e-12 × its largest entry instead of
    element by element. Its off-target entries are cancellation noise (recompiling the unchanged old code moved them
    2.4%; the fold-in's summation order up to ~50%); the meaningful pieces (that coefficient's SE and z, the
    coefficients, the bread, the hat values) stay checked element by element. Passes on the owner's unity build.
- [x] TODO-14: GLM fitters return the converged working weights, μ and the working residual. Extend `variance_result`
  (`glm_regression_rcpp.h:79`) so every `_with_var` fitter (logit, probit, Poisson, quasi-Poisson, log / identity
  binomial, fractional logit) fills `sandwich_parts`; quasi-Poisson returns X′WX. Non-canonical links (probit,
  log-binomial, identity-binomial) build scores as x_i (y − μ) μ′ / V, not y − μ. Blocks TODO-4.
  - Done 2026-12-06 (agent). New header `src/glm_sandwich_parts.h` (Rcpp-free) builds, at the returned b, the list
    `sandwich_parts` = `family`, `link`, `X` (as fitted), `param_idx` (1-based free columns), `mu`, `variance` (V(μ),
    the engine's `theta`), `working_weights`, `resid_working` ((y − μ)/μ′), `resid_whitened` (√w × that, the engine's
    `resid`), `Xw`, `scores` (x_i (y − μ) μ′ / V), `XtWX`, `bread`; `variance_result()` gained an overload that
    appends it. Every `_with_var` fitter appends it after its existing elements (probit in log space as its fitter;
    log / identity binomial from the fitter's clamped μ, success path only; quasi-Poisson's `XtWX` / `bread` are the
    dispersion-1 ones). No exported signature changed, no `RcppExports` regeneration needed. Always returned, not
    opt-in: [DECISION-v1.1.0-TODO-294e](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-294e).
    Test `tests/testthat/test-glm-fitters-sandwich-parts.R` (976 expectations): the old elements equal the pre-change
    golden (`fixtures/glm_sandwich_parts_golden.R`, generator in `R/dev_tests/glm_sandwich_parts_golden/`;
    bit-identical old vs new build side by side under `sourceCpp`), and the engine's HC0 / HC3 on the parts equal
    `sandwich::sandwich()` / `vcovHC(type = "HC3")` on the matching `glm()` to 1e-6 for all seven fits.
  - Decided 2026-12-06 (owner): always returned, no opt-in argument; see [DECISION-v1.1.0-TODO-294e](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-294e).
- [x] TODO-15: NegBin: per-unit scores in (β, log θ) and the full joint bread from `fast_neg_bin_internal`, so the
  sandwich is the full M-estimator one (θ not held fixed); W = μ/(1 + μ/θ) returned for the β-block hat matrix used by
  HC2–HC5. Blocks TODO-4.
  - Done 2026-12-06 (agent). `NBLogLik::score_contributions()` gives the n × (p + 1) per-unit scores;
    `fast_neg_bin_with_var_cpp()$sandwich_parts` has `scores` and `bread` (= the free block of `vcov`, the inverse
    observed information) over `param_idx` (log θ dropped where `vcov` drops it: fixed, or at the Poisson boundary),
    `information`, `theta_hat`, and the θ-fixed β-block pieces `beta_param_idx`, `mu`, `variance`, `working_weights`
    (μ/(1 + μ/θ)), `resid_working`, `resid_whitened`, `Xw`, `XtWX_beta`, `bread_beta`. Tested: the engine's HC0 on
    `scores` / `bread` equals a numDeriv-derived full M-estimator sandwich (per-unit `jacobian` of `dnbinom(log = TRUE)`,
    bread `solve(-hessian)`) to 1e-6; column sums equal `get_negbin_regression_score_cpp()`; the β-block HC0 / HC3
    equal `sandwich` on the `negative.binomial(θ̂)` glm (= `sandwich(glm.nb)`'s θ-fixed convention) to 1e-4 (EDI's
    L-BFGS β sits ~1e-5 from the IRLS optimum). The plan's "The estimators" says θ fixed, this TODO says full:
    [DECISION-v1.1.0-TODO-294f](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-294f).
  - Decided 2026-12-06 (owner): both; default θ held fixed (matches `sandwich::vcovHC(glm.nb)`), full M-estimator via `edi_wald(nuisance = "estimated")` on HC0 / HC1; see [DECISION-v1.1.0-TODO-294f](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-294f).
- [x] TODO-16: Cache the design X actually fitted (after column dropping) in C++ results for `IncidRiskDiff`,
  `PropFractionalLogit` and the G-computation fits, and return the logistic G-computation `sandwich_parts` so the
  delta method reads a selectable vcov (`gcomp_speedups.cpp`). Blocks TODO-4.
  - Done 2026-12-06 (agent). `fast_ols_with_var_cpp()` (IncidRiskDiff's fitter) ends every result with `X_fit`;
    `PropFractionalLogit` fits through `fast_logistic_regression_with_var_cpp()`, whose `sandwich_parts$X` is the X
    fitted (TODO-14); `gcomp_logistic_post_fit_cpp()`, `gcomp_logistic_cluster_post_fit_cpp()` and
    `gcomp_fractional_logit_post_fit_cpp()` append `grad_rd` / `grad_log_rr` (`grad_md`), the delta-method gradients
    (se² = gᵀVg for any vcov V), and `sandwich_parts` (built from `mu_hat` as the post-fit's bread and meat, `X` =
    `X_fit`). Tested: the engine's HC0 (CR0a for the cluster export) on those parts reproduces each `vcov` to 1e-12 and
    the gradients reproduce `se_rd` / `se_log_rr` / `se_md`. No R class changed (the RiskDiff R Wald path is untouched).
- [x] TODO-17: Tier 3 per-unit score matrices in C++: beta, ZOIB, hurdle NegBin (count block + zero-part logistic,
  joining the two bread pieces at `fast_hurdle_negbin.cpp:758/763` into one block-diagonal bread), ZINB, and a C++ port
  of `zero_augmented_poisson_score_contributions` (hurdle Poisson / ZIP; then delete the R version). Blocks TODO-5.
  - 2026-12-16 (agent): done. New Rcpp-free header `src/likelihood_sandwich_parts.h` builds the tier-3
    `sandwich_parts` list: `model`, `available`, `param_idx` (1-based into the fit's full parameter vector: the
    parameters its vcov covers, fixed ones dropped), `scores` (n x k per-unit log-likelihood scores, times the case
    weight on weighted fits), `information` (observed, over `param_idx`) and `bread` (its inverse = that block of
    vcov); `available = FALSE` plus `reason` when there is none. Appended (not opt-in, as
    DECISION-v1.1.0-TODO-294e) by `fast_beta_regression_with_var_cpp()` (new `BetaRegression::score_contributions`,
    (beta, log phi)), `fast_zero_one_inflated_beta_cpp()` (built in the R export so the Python binding's shared
    result is unchanged; (beta, log phi, gamma0, gamma1)), `fast_hurdle_negbin_cpp()` / `_with_var_cpp()` (new
    `TruncatedNegBinCount::score_contributions` plus the logistic zero-part scores; bread = blockdiag(count free
    block, log theta dropped where the fit drops it, zero-part `hurdle_vcov` / inverse `hurdle_fisher_information`)),
    `fast_zinb_cpp()` (new `ZeroInflatedNegBin::score_contributions`, the ZIP-limit scores for a reduced ZIP fit; bread
    = the `vcov` block in the original basis; not available on a zero-part separation ridge or a singular information)
    and `fast_zero_augmented_poisson_cpp()`. The R `zero_augmented_poisson_score_contributions()` is ported to
    `zap_score_contributions()` / the export `zero_augmented_poisson_score_contributions_cpp(params, X, Xzi, y,
    is_hurdle, weights)` with the same guards, its three callers (sandwich vcov, hurdle count-block SE, the robust
    likelihood tests' `score_contributions` hook) switched, the R version deleted; `RcppExports` regenerated. No
    estimator, default or registry change (wiring is TODO-5). Tests, run under `sourceCpp` + namespace swap with
    `load_all(compile = FALSE)`: `tests/testthat/test-likelihood-fits-sandwich-parts-scores-and-bread.R` (90
    expectations: scores = `numDeriv::jacobian` of per-unit log-likelihoods to 1e-7, `colSums` = the exported total
    scores to 1e-8, bread = vcov block to 1e-12 and inverse numDeriv Hessian to 1e-5 (ZINB 1e-4), engine HC0 on the
    parts, weights / fixed parameters, `sandwich::estfun` on `betareg`, `pscl::hurdle`, `pscl::zeroinfl` (Poisson
    and negbin) to 1e-4) and `tests/testthat/test-zero-augmented-poisson-score-contributions-native-port.R` (47: the
    C++ port equals the former R code verbatim to 1e-14 incl. the exp cap / 1e-15 floors, numDeriv, input checks).
    Compiled for real by the owner's next build.
  - Owner decision pending: [DECISION-v1.1.0-TODO-294af](../../future_release_plans/PENDING_DECISIONS.md#DECISION-v1.1.0-TODO-294af)
    (ZINB HC0 / HC1 on a separated zero part or a singular information: no sandwich (as built), or a ridge-limit /
    pseudo-inverse one?).
- [x] TODO-18: The 8 ordinal models (PO, PPO, AdjCat, ContRatio, Cloglog, Cauchit, OrderedProbit, Stereotype):
  per-unit scores in (β, cutpoints[, γ]) next to each `get_*_score_cpp`; Ordinal G-computation reuses the PO scores,
  and its delta gradient moves from the R finite difference (`inference_ordinal_gcomp.R:9`) to C++. Blocks TODO-5.
  - 2026-12-16 (agent): Done. One export per model next to its `get_*_score_cpp`, each returning the list
    `scores` (n × k per-unit log-likelihood gradients, case weights applied, columns in the kernel's `params` order),
    `bread` (`covariance_from_information()` of `information`, the fits' vcov inverse), `information` (observed),
    `params`, `n_alpha` / `n_beta` / `n_gamma`, `parameterization`: `get_ordinal_regression_sandwich_parts_cpp`,
    `get_ordinal_{probit,cauchit,cloglog}_regression_sandwich_parts_cpp` (shared `fixed_link_ordinal_sandwich_parts()`
    in `ordinal_fixed_link_internal.h`, on the new `FixedOrdinalRegression::score_contributions()`),
    `get_adjacent_category_logit_sandwich_parts_cpp`, `get_continuation_ratio_regression_sandwich_parts_cpp` (subjects,
    not expanded rows, are the units), `get_stereotype_logit_sandwich_parts_cpp` (α, β, γ) and
    `get_partial_proportional_odds_sandwich_parts_cpp(X_parallel, X_nonparallel, y, params, link)` (new
    `PartialProportionalOddsLikelihood` in `ordinal_fixed_link_helpers.h`, in `ordinal::clm`'s nominal
    parameterization α_k + x_np'γ_k − x_par'β, the one `ordinal_partial_po_information()` uses). All in the kernels'
    native parameterization: the cloglog kernel's β is minus the reported one, so TODO-5 flips that sign. Each
    class's `get_likelihood_test_spec()` gained `sandwich_parts(fit)` (PO, probit, cauchit via
    `ordinal_cumlink_likelihood_test_spec(sandwich_parts_fn = )`; cloglog, AdjCat, ContRatio, Stereotype). Not wired:
    the PPO class (it fits through VGAM / clm and has no spec); TODO-5 maps its fit into `params` as
    `ordinal_partial_po_vgam_observed_se()` already does. G-computation: `gcomp_ordinal_proportional_odds_post_fit_cpp()`
    returns the analytic `grad_md` in [α, β]; the class's `compute_md_gradient()` now returns it (signature kept,
    `base_step` ignored), and TODO-5 pairs it with the PO sandwich parts. Class SE / Wald CI / p-value vs the old
    finite difference on six data sets (n = 40–200): max relative difference 1.4e-8 (FD error). Test
    `tests/testthat/test-ordinal-sandwich-parts-scores-bread.R` (137 expectations, 0 failures, against the owner's
    08:56 build, which already contains this code): scores = `numDeriv::jacobian` of the per-unit log-likelihood to
    1e-8, colSums = `get_*_score_cpp` to 1e-10, information = −`get_*_hessian_cpp` to 1e-12, bread at the fit = the
    fit's `vcov` to 1e-8, scores = `sandwich::estfun(MASS::polr)` for logit / probit / cauchit / cloglog to 1e-8; PPO
    information = `ordinal_partial_po_information()` to 1e-10 and bread = `vcov(ordinal::clm(nominal = ))` to 1e-6
    (`estfun.clm` refuses nominal effects).
- [x] TODO-19: Robust regression (`fast_robust_regression.cpp`): return ψ(r), ψ′ and the M-estimator bread
  (X′ diag(ψ′) X / σ)⁻¹, and per-unit scores x_i ψ(r_i); used by `ContinRobustRegr` and `ContinKKRobustRegrOneLik`
  (which today falls back to the OLS HC2). Blocks TODO-5, TODO-6.
  - 2026-12-16 (agent): Done. New `robust_regression_sandwich_parts()` (core-safe, outside the Rcpp block) and
    `fast_robust_regression_cpp()` (when not `estimate_only`) appends `sandwich_parts` after its old elements:
    `method`, `psi_function` (huber / bisquare), `tuning_constant`, `scale` (σ held fixed: the MAD of the last IRLS
    iteration for "M", the S scale for "MM", i.e. rlm's `s`), `X`, `param_idx` (free columns), `residuals`, `u` = r/σ,
    `psi`, `psi_prime`, `scores` (x_i ψ(r_i/σ) = `sandwich::estfun(rlm)`), `information` (X′ diag(ψ′) X / σ), `bread`
    (its inverse) and `bread_abs_psi_prime` (the same with |ψ′|, which is what `sandwich::bread.rlm` uses). No
    signature change, no `RcppExports` change, `RobustModelResult` untouched (the Python binding mirrors its layout).
    No `Xw`: tier 3, so the engine refuses HC2-HC5 on these parts. The classes cache the fit with its parts as
    `private$cached_values$robust_regr_mod` (with `j_treat`), `InferenceContinRobustRegr` in `shared()` and
    `InferenceContinKKRobustRegrOneLik` in `fit_combined()` (the stacked rows: one per pair difference and per
    reservoir unit); their own SEs are unchanged. The KK class's bootstrap-weighted path (`fit_weighted_combined()`)
    still computes its SE with `ols_hc2_post_fit_cpp`; switching it is TODO-6's. Test
    `tests/testthat/test-robust-regression-sandwich-parts.R` (73 expectations, run under the `sourceCpp` swap): Huber
    scores / bread / HC0 / HC1 equal `sandwich::estfun` / `bread` / `sandwich` on `MASS::rlm(method = "M")` to 1e-8 (the
    fits agree to 1e-10 at tol 1e-13); MM checked against the formulas at EDI's own (b, σ) and against `sandwich`
    evaluated on the rlm object with EDI's solution put in (1e-10), and loosely (1e-3) against rlm's own MM fit; column
    sums of the scores ≈ 0. Existing robust-regression tests pass under the swap. For the bisquare the signed and |ψ′|
    breads differ (ψ′ < 0 for 2.10 < |u| < 4.685), so tier-3 "HC0 matches `sandwich::sandwich()`" holds only for the
    |ψ′| bread: decided 2026-12-22 (owner): offer both, signed ψ′ by default and |ψ′| by an option; see
    [DECISION-v1.1.0-TODO-294aa](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-294aa).
- [x] TODO-20: Survival: the Weibull AFT per-unit score in C++ (shared by `SurvivalWeibullRegr` and
  `SurvivalKKWeibullMarginal`, replacing the R `U`); Cox returns the Lin–Wei score residuals `U` from
  `compute_robust_vcov`, and the stratified Cox export gains `cluster` / score-residual support (the strata loop
  already exists). Blocks TODO-5, TODO-6.
  - 2026-12-16 (agent): machinery done, verified under `sourceCpp` + namespace swap (`load_all(compile = FALSE)`);
    compiled for real by the owner's next build. No class wiring, registry or default changes (those are TODO-5 /
    TODO-6). Weibull (`fast_weibull_regression.cpp`): new internal exports
    `get_weibull_regression_score_contributions_cpp(X, y, dead, params)` (exact / right-censored; the case-weighted
    likelihood's `weighted_score_rows` at unit weights) and
    `get_weibull_regression_general_score_contributions_cpp(X, y, y_L, y_R, params)` (exact, right-, left- and
    interval-censored; new `WeibullAFTLikelihoodGeneral::score_contributions`), each the n × (p + 1) matrix of
    d log L_i / d [β, log σ]. `SurvivalKKWeibullMarginal` now takes its scores from the first and its CR0a sandwich from
    `hc_meat_cpp()`; the R `U` / `rowsum` / `crossprod` are gone; its SE equals the old R formula to 1e-10 (tested).
    `SurvivalWeibullRegr` has no robust SE path yet, so nothing in it changed; TODO-5 uses the general export (it
    supports `y_L` / `y_R`). Cox (`fast_coxph_regression.cpp`): the residual loop of `compute_robust_vcov` is now
    `compute_cox_score_residuals()` (same arithmetic; an optional per-stratum row map returns rows in input order
    across strata); `fast_coxph_regression_cpp(cluster = )` additionally returns `vcov_model` (inverse information)
    and `score_residuals` (n × p); `fast_stratified_coxph_regression_cpp()` gained a trailing `cluster` argument with
    the same behaviour (`vcov` = the Lin–Wei sandwich summed over strata, plus `vcov_model`, `score_residuals`);
    without `cluster` both return exactly what they did. New internal export
    `get_coxph_score_residuals_cpp(X, y, dead, beta, strata = NULL, weights = NULL)`. Both fitters now refuse a
    `cluster` of the wrong length (before, the unstratified one read out of bounds). `RcppExports` regenerated.
    Tests: `tests/testthat/test-weibull-per-unit-scores.R` (numDeriv jacobian of the per-unit log-likelihood at and
    off the MLE, colSums vs the total score functions to 1e-8, `sandwich::estfun` / `sandwich()` / `survreg(cluster =)`
    parity, general vs fast path, KK marginal golden) and
    `tests/testthat/test-cox-score-residuals-and-stratified-cluster-vcov.R` (`residuals(coxph(ties = "breslow"),
    type = "score")` with tied times, weighted rows, colSums vs `get_coxph_score_cpp()` /
    `get_stratified_coxph_score_cpp()`, `coxph(robust = TRUE)`, `coxph(cluster = )`, `coxph(... + strata(s), cluster =
    id)` incl. weights and the KK pair / reservoir layout); 29 and 28 expectations pass, as do the existing Cox /
    KK strat Cox / KK LWA / Weibull-marginal / Weibull general-censoring tests. Finding for TODO-5's parity test: `sandwich::estfun()` on an
    `interval2` `survreg` (sandwich 3.1.1, survival 3.8.12) has the wrong sign in the log(scale) column on
    interval-censored rows (that column sums to −2.0, not 0, at survreg's own MLE; numDeriv agrees with EDI), so the
    interval-censored Weibull HC0 cannot be checked against `sandwich::sandwich(survreg)`; use a numDeriv reference.
    The registry note for `SurvivalKKStratCoxPHOneLik` (`inference_class_registry.R`, "takes no cluster argument") is
    now stale; left for TODO-6.
- [x] TODO-21: Cluster fits: GEE returns the per-cluster score sums `sir` and `Xw` (`fast_gee.cpp`);
  `cluster_meat_robust` and `cluster_meat_gcomp` return `score_g`; conditional logit and conditional Poisson combined
  fits return per-unit scores (`fast_cpoisson_combined.cpp`). Blocks TODO-6.
  - 2026-12-16 (agent): done. `gee_pairs_singletons_cpp()` / `_weighted_cpp()` append `sandwich_parts` (rows in input
    order): `scores` (per-row Xw_i e_i, summing within a cluster to its `sir`), `score_g` (G x p, clusters in ascending
    id order), `cluster_ids`, `Xw` = V_g^(-1/2) D_g and `resid_whitened` = V_g^(-1/2) (y_g - mu_g) (symmetric inverse
    square root of the exchangeable working covariance V_g = diag(sqrt v) R(alpha) diag(sqrt v), so Xw'Xw is the fit's
    information and the engine's CR2a / CR3 are Kauermann-Carroll / Mancl-DeRouen), `variance` (V(mu) / weight),
    `theta_rho` (= alpha), `information`, `bread`, `param_idx`. `cluster_meat_robust` no longer exists (folded into the
    engine by TODO-13); `gcomp_logistic_cluster_post_fit_cpp()$sandwich_parts` gains `score_g` and `cluster_ids`. The
    conditional-logit combined fit already had per-row scores (its `fast_logistic_regression_with_var_cpp()`
    `sandwich_parts`, TODO-14). The conditional-Poisson combined likelihood's per-unit scores come from the new
    `kk_glm_cluster_sandwich_parts_cpp()` in `kk_cluster_sandwich.cpp`, which reuses that file's binomial / Poisson row
    scores (the same likelihood as `fast_cpoisson_combined.cpp`, totals checked against
    `get_cpoisson_combined_score_cpp()`), so `fast_cpoisson_combined.cpp` is unchanged; the same file gained
    `kk_glmm_cluster_sandwich_parts_cpp()` for the KK hurdle class (log sigma held fixed when the information is not
    positive definite). Engine: `hc_meat_cpp(theta_rho = )` (new trailing argument, default 0 = unchanged): CR2b's
    Theta_g becomes the GEE working covariance, which is what `clubSandwich::vcovCR()` does on `geepack::geeglm()`
    (found while checking: clubSandwich's geeglm CR2 is the engine's CR2b form with that block Theta, to 1e-15; with
    the diagonal V(mu) it is 3e-3 off). `RcppExports` regenerated. Test
    `tests/testthat/test-cluster-fit-sandwich-parts-scores.R` (48 expectations, all pass under the `sourceCpp` swap of
    the four touched files with `load_all(compile = FALSE)`): GEE colSums = the fit's score (1e-8), rowsum = `score_g`,
    Xw'Xw = information, CR0 = the fit's vcov, the parts = an R coding at the fit's (beta, alpha), `score_g` = D_g'V_g^-1 r_g;
    geepack (fixed working correlation) beta and san.se; clubSandwich geeglm CR0 / CR2 / CR3 and its Satterthwaite df =
    the engine on the coded pieces (1e-8 / 1e-6); G-computation `score_g` and CR0; the conditional-Poisson parts = numDeriv
    of the per-unit log-likelihood (1e-8), colSums = `get_cpoisson_combined_score_cpp()`, information =
    -`get_cpoisson_combined_hessian_cpp()`; the GLMM parts = `kk_glmm_cluster_scores_cpp()`. Compiled for real by the
    owner's next build.
- [x] TODO-22: GH-engine per-cluster scores: store the per-group gradient in `GLMMObjective::operator()`
  (`_glmm_engine.h:228–265`), which covers Poisson, logistic, ordinal, clogit+GLMM, hurdle-Poisson GLMM and CLMM in
  one change; mirror it in the Weibull-frailty and Gaussian-LMM loops; add Clayton (log-gamma) per-pair scores
  (`fast_survival_models_optim.cpp:524`). Exclude the σ-penalty gradient, and drop the σ row when σ̂ is at the
  boundary. Return the CLMM Hessian (`fast_ordinal_clmm.cpp:353`) as its bread, and the Gaussian LMM's GLS `Xw`
  for its CR2 / CR3. Blocks TODO-11.
  - 2026-12-16 (agent): done (C++ only; no class, registry or `edi_wald()` change, that is TODO-11). Finding:
    `glmm::GLMMObjective` is used only by the CLMM; Poisson, logistic, ordinal GLMM, clogit + GLMM, hurdle-Poisson,
    Weibull frailty, Clayton and the LMM each have their own objective, so the capture went into each. Every
    objective now has `set_score_capture(&S)`: when set, its own `operator()` writes each cluster's log-likelihood
    score as a row of S (the shared `glmm_sandwich::ClusterScoreCapture` parks the running gradient per cluster, so
    the penalty terms never enter a row; logistic / clogit / LMM / Clayton record their per-cluster terms directly).
    The optimizer never sets it: the hot path gains a pointer test per cluster and its arithmetic is unchanged.
    Every fit's output is bit-identical to the installed `EDI.so` (all 9 kernels, `identical()` on every common
    field); Poisson GLMM fit n = 450, 41 interleaved reps: median 0.845 s old source vs 0.807 s new (machine load
    ~19, so noise; no slowdown). New post-fit exports (all at given `params`, unweighted), each returning
    `glmm_cluster_sandwich_parts.h`'s list (`model`, `available` / `reason`, `score_g` over `param_idx`,
    `cluster_ids`, `information`, `bread`, `param_idx`, `sigma_fixed`, `sigma_fixed_reason`, `score_g_full`,
    `total_score`): `poisson_glmm_`, `logistic_glmm_`, `ordinal_glmm_`, `clogit_plus_glmm_` (rows: discordant pairs,
    then concordant groups; `cluster_source`), `hurdle_poisson_glmm_` (positive-count part), `weibull_frailty_`,
    `clayton_weibull_aft_` (pairs then singletons; `cluster_source`), `gaussian_lmm_cluster_sandwich_parts_cpp()`
    and `fast_ordinal_clmm_sandwich_parts_cpp(information = )`. The CLMM fit now also returns `information` (the
    Hessian behind `ssq_b_T`) and `information_param_idx`, which the parts export takes as its bread (no second
    numerical Hessian). The LMM export adds the GLS pieces `Xw` = V_g^(-1/2) X_g, `resid_working`, `bread_gls` =
    (X'V^-1 X)^-1, `row_cluster_ids`, `row_order`, and `theta` (v_e + v_b) / `theta_rho` (v_b / (v_e + v_b)):
    `hc_meat_cpp("CR2b", theta = , theta_rho = )` on them equals `clubSandwich::vcovCR(lmer, "CR2")` to 2e-15 and
    `"CR3"` its CR3 (CR2a, the symmetric-whitening form, differs from clubSandwich's by ~5e-4 relative when V_g is
    not proportional to I). The variance-component row (always the last parameter) is dropped at |log sigma| >= 5
    (Clayton: log theta <= -5 or at its clamp 6) or when the full information is not positive definite: owner
    decision pending: [DECISION-v1.1.0-TODO-294am](../../future_release_plans/PENDING_DECISIONS.md#DECISION-v1.1.0-TODO-294am)
    (when is the variance-component row dropped?). `RcppExports` regenerated. Test
    `tests/testthat/test-random-effect-cluster-sandwich-parts.R` (248 expectations, all pass under the `sourceCpp`
    swap with `load_all(compile = FALSE)`): per family, scores vs `numDeriv::jacobian` of each cluster's marginal
    log-likelihood with the same quadrature (R-coded adaptive / plain GH, or the kernel's own neg-loglik on the
    cluster's rows) at and off the MLE to 1e-6, colSums vs the kernel's total score to 1e-8 and ~0 at the fit,
    information vs the kernel's Hessian / the fit's information, bread vs the fit's vcov / `ssq_b_T`; Poisson scores
    vs `merDeriv::estfun.glmerMod` (nAGQ = 25, both adaptive) to 1e-4, LMM scores vs `merDeriv::estfun.lmerMod` to
    1e-5; the hurdle scores equal `kk_glmm_cluster_scores_cpp()` (family 1) to 1e-8; boundary drops. Existing kernel
    tests still pass under the swap (`test-gaussian-lmm-hessian-prealloc.R:87` fails with and without this change:
    a warm/cold log sigma_b gap at the boundary, pre-existing). Compiled for real by the owner's next build.
- [x] TODO-23: Quantile regression in C++: the Powell kernel-density bread with the Hall–Sheather / Bofinger bandwidth
  and the subgradient scores x_i (τ − 1{r_i < 0}), for the cluster sandwich (Parente & Santos Silva 2016); parity with
  `quantreg::summary.rq(se = "ker")` for the unit-level case. Blocks TODO-12.
  - 2026-12-16 (agent): Done. New Rcpp-free header `src/quantile_sandwich_parts.h` and export
    `quantile_regr_sandwich_parts_cpp(X, y, beta, tau, hs = TRUE, kernel = "gaussian", weights = NULL, alpha = 0.05,
    zero_tol = sqrt(eps))` in the new `src/fast_quantile_sandwich.cpp`. At the given coefficients it returns
    `residuals`, `scores` (n × p, w_i x_i (τ − 1{r_i < 0}); a residual with |w_i r_i| ≤ zero_tol counts as not
    negative), `density` f_i, `information` Σ f_i x̃_i x̃_iᵀ, `bread` (its inverse), `meat_iid` = τ(1 − τ) X̃ᵀX̃,
    `vcov_ker` = bread · meat_iid · bread, `bandwidth_tau` (`bandwidth.rq`, halved into (0, 1)), `bandwidth` (residual
    scale, × min(sd, IQR/1.34)), `scale`, `n_zero_resid`, `available` / `reason`. `kernel = "gaussian"` is quantreg's
    `"ker"`; `"uniform"` is Powell's / Parente & Santos Silva's (`qreg2`). Weights follow `summary.rq` (x̃ = w x,
    u = w r). Cluster sandwich = `hc_meat_cpp(scores, bread = bread, type = "CR0", cluster_ids = )` (TODO-12's job).
    Reachable from the fits: `InferenceContinQuantileRegr` / `InferencePropQuantileRegr` (shared private `shared()` and
    the bootstrap-weights refit) and the KK quantile OneLik classes (`shared_combined_likelihood()` and the weighted
    stacked refit) record `cached_values$quantile_sandwich_inputs` (X as fitted, y, coefficients, j_treat, weights) via
    `.cache_quantile_sandwich_inputs()`; `edi_quantile_regr_sandwich_parts(private, hs, kernel)`
    (`R/helper_matching.R`) calls the C++ on it and names the pieces. No class's SE, registry or default changed (their
    SE stays `nid` → `iid` through `summary.rq`; no class had a `ker` path to reuse). `RcppExports` regenerated by
    `compileAttributes`. Test `tests/testthat/test-quantile-regr-kernel-sandwich-parts.R` (138 expectations, all pass
    under `sourceCpp` + namespace swap with `load_all(compile = FALSE)`): `vcov_ker` = `summary.rq(se = "ker")$cov` to
    1e-8 for hs = TRUE / FALSE, τ ∈ {0.25, 0.5, 0.7}, weighted fits and a halved bandwidth at τ = 0.05; scores = the
    subgradient formula to 1e-14; the engine's CR0 on the pieces = an R coding of Parente & Santos Silva's
    Â⁻¹B̂Â⁻¹/n to 1e-8 (G = 8 unequal clusters, both kernels, both bandwidths); the four classes' cached pieces match
    `summary.rq(se = "ker")` at their own coefficients. Compiled for real by the owner's next build (new `.cpp`: the
    next `configure` puts it in a unity group). Kernel / bandwidth / zero-residual defaults for TODO-12: see below.
  - Decided 2026-12-16 (owner): Gaussian kernel (`quantreg` `se = "ker"`) by default, uniform (`qreg2`) as a documented option, Hall-Sheather, interpolated points scored τ; see [DECISION-v1.1.0-TODO-294z](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-294z).
- [x] TODO-24: `OrdinalKKGEE`: its fit comes from `multgee::ordLORgee`. Compute the per-cluster GEE scores and bread
  in C++ from the returned coefficients and association structure, or replace the fit with an EDI C++ ordinal GEE;
  decide in this TODO (raise a DECISION if it means replacing `multgee`). Blocks TODO-6 for this class.
  - Decided 2026-12-16 (owner): replace multgee with an EDI C++ ordinal GEE; see [DECISION-v1.1.0-TODO-294y](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-294y).
  - 2026-12-16 (agent): done. New `R/EDI/src/fast_ordinal_lor_gee.cpp`, export `ordinal_lor_gee_cpp(X, y, cluster_id,
    start, tol = 1e-10, maxit = 100, ipfp_tol = 1e-13, ipfp_maxit = 10000, phi)`: multgee's model for clusters of size
    ≤ 2 (cumulative logit on the category indicators, one uniform log local odds ratio φ = the linear-by-linear
    Poisson MLE of the pairs' K × K table, pair covariance by IPF, Fisher scoring with multgee's step criterion),
    returning the coefficients (multgee's parameterization), robust and naive covariance, linear predictors, φ, and
    `sandwich_parts` = `scores` (n × p per-subject parts, summing within a pair to U_g = D_g'V_g⁻¹(y_g − π_g)),
    `score_g` (G × p), `cluster_ids`, `bread` (= naive I0⁻¹), `information`; no hat matrix, so CR0 / CR1 only.
    `hc_meat_cpp(scores, NULL, NULL, bread, "CR0", cluster_ids)` = the robust covariance (1e-10). The class fits
    with it (`inference_ordinal_KK_combined.R`, `fit_ordinal_gee_mod()`; caches `ordinal_gee_sandwich_parts`);
    multgee is gone from the class and its required-packages entry, and stays in Suggests for the parity tests.
    Parity: vs multgee run to convergence 6e-13 to 5e-10 (coefficients and robust SEs; residual = gnm's φ precision);
    vs multgee at its defaults (the old class numbers) coefficients 1e-6 to 2.2e-5, robust SEs 3.5e-7 to 9e-6
    relative (multgee stops at a 1e-3 relative step); given multgee's start, tolerances and φ, its iterations to 1e-15.
    Test `tests/testthat/test-ordinal-lor-gee-multgee-parity-and-cluster-scores.R` (196 expectations, incl. the class
    on KK designs with covariates and `~ 1`); the existing OrdinalKKGEE tests pass (separation 46, rank-deficient
    fallback 3, Bayesian bootstrap disabled 4, recorded NA reasons 19, weighted-refit bulk 13). Verified by
    `sourceCpp` + namespace swap; compiled for real by the owner's next build. Not done here: wiring CR0 / CR1 into
    `edi_wald()` (TODO-6).
  - Decided 2026-12-16 (owner): converge tightly; see [DECISION-v1.1.0-TODO-294ab](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-294ab).
  - Decided 2026-12-16 (owner): refuse the fit when the pairs' table is perfectly ordered (built 2026-12-16); see [DECISION-v1.1.0-TODO-294ag](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-294ag).
  - 2026-12-16 (agent): both rulings built. 294ag: `ordinal_lor_gee_cpp()` no longer bounds φ; when the pairs'
    table is perfectly ordered it returns `list(available = FALSE, unavailable_reason = "association_infinite", phi =
    NA, levels, pair_table)` (no error; `phi_at_bound` removed; every full fit now carries `available = TRUE`,
    `unavailable_reason = NA`). The class records NA with reason `ordinal_kk_gee_association_infinite` (one
    `edi_nonestimable_estimate_warning`, advice text in `edi_nonestimable_estimate_detail()`); the QR-candidate loop
    stops at the first refusal (the association does not depend on the predictors); randomization returns NA
    (`randomization_observed_statistic_unavailable`), the jackknife NA (`jackknife_original_estimate_unavailable`),
    and refused leave-one-out / bootstrap replicates are NA draws like other failed fits (tested). Also fixed: IPF
    divided 0 / 0 when the pair table had an empty category in one position (φ came back as the bracket start, -1;
    found by the golden jackknife replicate below). 294ab: multgee-era goldens compared at 1e-4 —
    `testthat_bulk/test-kk-gee-parity.R` (was 1e-8); the 53 unified-API verbs-golden cases of the class rerun: 19
    ok cases moved (estimate / Wald CI / p 2.5e-6 to 9.5e-6, jackknife 9e-6 to 8.7e-5, randomization draws up to
    2.0e-4 relative) and were spliced into the local, gitignored `unified_api_golden_verbs.rds` (meta$recaptures
    entry); `1d85c51cd64450c5` (jackknife unit = "cluster" on KK14, old NA, now refused) is unrelated and was left.
    Separation tests rewritten for the refusal. Tests: parity/scores file 203, separation 53, recorded NA reasons
    19, rank-deficient 3, kk-gee-parity bulk 34, weighted-refit bulk 13, all pass (`sourceCpp` + namespace swap).
- [ ] TODO-25 (added 2026-12-04, DECISION-v1.1.0-TODO-294d): Robust likelihood tests by default wherever computable.
  - For every likelihood class whose per-unit scores exist (HurdlePoisson and ZIP today; the rest as TODO-17 to
    TODO-22 land), build the robust score / LR / gradient through the v1.1.0-TODO-174 machinery
    (`score_contributions` in `get_likelihood_test_spec()`, the sandwich information from the C++ scores and bread),
    behind `edi_asymp(variance = "robust")`. The robust score follows Kent (1982) / Boos (1992); the robust LR is the
    LR rescaled by V_model / V_robust for the one tested parameter; the robust gradient (Lemonte 2013,
    doi:10.1016/j.spl.2012.10.008) is slated for v1.2.0 (v1.2.0-TODO-272, `../v1_2_0/robust_gradient_test.md`), so in
    v1.1.0 the gradient test stays `"model"` by default on every class.
  - The Bartlett-corrected LR variants have no robust form and stay model-based on every class
    (`likrat_correction_bartlett.md` TODO-8); so will the planned modified score / gradient and r* unless a robust
    version is established.
  - Calibration gate per class and statistic: null size at n = 50 and 200, `~1` and `~.`, on the calibration-study
    DGPs; a statistic that passes gets `"robust"` as its `variance = "auto"` resolution in the registry (a new
    per-class, per-test field, e.g. `likelihood_variance_default`), one that fails stays `"model"` with the reason
    recorded. Robust p-values that are NA (degenerate small-sample fits) fall back to model-based with a recorded
    reason, never silently.
  - First classes: ZIP (DECISION-v1.1.0-TODO-174b; check the n = 50 `~.` NA share), the Weibull family
    (DECISION-v1.0.7-TODO-159, after TODO-20), then the other tier-3 likelihoods.
  - Prune the accepted ZIP `~1` rows of DECISION-v1.1.0-TODO-216 and the Weibull / Weibull frailty `~1` rows of
    v1.0.7 TODO-159 / TODO-160 (DECISION-v1.0.7-TODO-159) one procedure at a time when the matching robust default
    passes and the next campaign confirms those cells. Rows for a procedure that still uses model-based inference
    remain in force until its own robust default qualifies.
  - NEWS: the default change per class and `edi_asymp(variance = "model")` for the old numbers.
  - **Unified-API Phase 5 flip 3 lands here** ([DECISION-v1.1.0-TODO-299ar](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-299ar)): the
    `variance = "auto"` switch is its own commit (unified plan R6), followed by a calibration subset run; path audits
    and benchmarks at the release run.
  - 2026-12-16 (agent): tier-3 scope done; random-effects classes (their scores are TODO-22) and ZINB remain, so not
    ticked. **Step A** (`variance = "robust"` per call, "auto" unchanged): the TODO-174 machinery
    (`inference_ext_likelihood_test_memoization.R`) now takes the per-unit scores from `spec$score_contributions(fit)`
    or, if absent, `spec$sandwich_parts(fit)$scores`, with the HC1 meat scale n / (n - k) by default (rows with a
    nil score not counted). New `score_contributions` at the null fit: Weibull (`get_weibull_regression_[general_]score_contributions_cpp`),
    Cox / stratified Cox (`get_coxph_score_residuals_cpp`, Lin-Wei), cloglog (the negated kernel scores, matching the
    spec's negated score); the 6 other ordinal specs use their `sandwich_parts`. Beta, ZOIB and hurdle NegBin (count
    part) have no C++ per-unit export at given parameters, so their contributions are the C++ total score on each unit
    (`edi_score_contributions_by_unit()`, dispatch only; checked equal to the fit's `sandwich_parts$scores` for beta).
    ZINB is left out: its per-unit scores exist only inside `fast_zinb_cpp()`'s `sandwich_parts` over the free
    parameters, not for the fixed tested coefficient at a null fit; it needs a C++ export of the scores at given
    parameters (follow-up). New per-class, per-test registry `EDI_LIKELIHOOD_TEST_VARIANCE_PROPERTIES`
    (`inference_class_registry.R`: `robust_tests`, `likelihood_variance_default`, `variance_default_reason`);
    `edi_asymp(variance = "auto")` resolves per test from it (`edi_unified_lik_variance_default(inf, support, test)`),
    `post_validate` refuses `"robust"` on a test not in `robust_tests` (the gradient on the new classes:
    `robust_gradient_not_available`, "planned for EDI v1.2.0"); class-support declarations of the 13 new classes list
    `likelihood_test_variances = c("model", "robust")` (frozen fixture refreshed for those entries only). NA fallback:
    a robust p-value that is NA falls back to the model-based one on p-value calls only (never inside a CI inversion),
    recorded in `cached_values$likelihood_test_variance_fallback` and reported as the result's
    `diagnostics$variance_used = "model"` plus `variance_fallback_reason`; an available robust p-value reports
    `variance_used = "robust"`. NEWS bullet "Robust score and likelihood-ratio tests on more likelihood classes".
  - **Calibration gate** (`R/dev_tests/calibration/robust_likelihood_variance_calibration.R`, one 2-core process,
    9900 s time box, rep-outer so all cells share the count; output in the agent scratchpad): calibration-study data
    (p = 5, the class's CAL_DGP_BY_CLASS model, effect 0), DesignFixedBernoulli, n = 50 / 200, `~1` / `~.`, 1672
    replicates (784-839 finite for hurdle NegBin `~.`, whose model-based fits are NA in 51%; MC SE <= 0.008, about
    0.005 at 1672). Gate: the calibration study's level (0.10 at n = 50, 0.0625 at n = 200), failed when the one-sided
    95% Clopper-Pearson lower bound exceeds it. Null size, robust (model) for score / LR:
    | class | n50 `~1` | n50 `~.` | n200 `~1` | n200 `~.` |
    |---|---|---|---|---|
    | ZIP | .042 (.146) / .047 (.151) | .048 (.108) / .046 (.097) | .047 (.175) / .048 (.178) | .054 (.061) / .054 (.060) |
    | HurdleNegBin | .041 (.050) / .052 (.062) | .054 (.060) / .022 (.035) | .046 (.051) / .048 (.054) | .047 (.052) / .027 (.032) |
    | Beta | .044 (.054) / .051 (.064) | .049 (.072) / .057 (.081) | .062 (.069) / .063 (.072) | .048 (.053) / .051 (.054) |
    | ZOIB | .032 (.054) / .039 (.064) | .011 (.072) / .017 (.081) | .056 (.069) / .060 (.072) | .038 (.053) / .040 (.054) |
    | PropOdds | .041 (.047) / .042 (.052) | .038 (.062) / .042 (.069) | .057 (.059) / .057 (.059) | .055 (.063) / .057 (.066) |
    | OrderedProbit | .041 (.049) / .042 (.053) | .038 (.066) / .042 (.070) | .059 (.061) / .059 (.062) | .060 (.065) / .060 (.066) |
    | Cauchit | .036 (.045) / .043 (.056) | .044 (.062) / .077 (.108) | .054 (.057) / .055 (.059) | .051 (.055) / .058 (.063) |
    | Cloglog | .042 (.053) / .045 (.056) | .042 (.070) / .056 (.083) | .051 (.051) / .051 (.052) | .057 (.069) / .060 (.072) |
    | AdjCat | .044 (.049) / .047 (.055) | .038 (.065) / .045 (.071) | .057 (.059) / .058 (.059) | .058 (.065) / .060 (.066) |
    | ContRatio | .044 (.054) / .045 (.054) | .047 (.072) / .048 (.074) | .053 (.054) / .054 (.054) | .059 (.062) / .059 (.062) |
    | Stereotype | not identified with `~1` | .032 (.102) / .037 (.098) | not identified | .053 (.077*) / .053 (.076*) |
    | Weibull | .072 (.094) / .038 (.063) | .065 (.103) / .036 (.077) | .060 (.080*) / .054 (.071) | .059 (.059) / .052 (.053) |
    | CoxPH | .054 (.042) / .051 (.042) | .075 (.079) / .069 (.078) | .049 (.048) / .049 (.048) | .063 (.056) / .062 (.053) |
    | StratCoxPH (no strata) | .054 (.042) / .051 (.042) | .076 (.064) / .077 (.065) | .049 (.048) / .049 (.048) | .059 (.051) / .060 (.050) |
    (* = model-based cell fails the gate.) Every robust cell passes. Robust NA -> model fallback share: hurdle NegBin
    `~.` 7-17%, ZIP n = 50 `~.` 6% (DECISION-v1.1.0-TODO-174b's check: NA share small, fallback recorded), stereotype
    n = 50 `~.` 2%, else < 0.2%. HurdlePoisson not rerun (DECISION-v1.1.0-TODO-174). Finding outside this TODO:
    hurdle NegBin `~.` gives NA model-based score / LR p-values in about 51% of replicates at both n.
  - **Step B** (its own hunks, so it can be committed alone): `EDI_LIKELIHOOD_TEST_VARIANCE_PROPERTIES` sets
    `"robust"` for the score and LR of all 14 classes above besides HurdlePoisson (which keeps robust for all three);
    gradient stays `"model"`; Bartlett stays model-based. NEWS sentence added to the v1.1.0 robust-SE entry. Would move
    (not regenerated): the unified-API golden verbs fixture (`unified_api_golden_verbs.rds`) and its CSV/golden
    expectations for `edi_asymp()` score / LR (and their CIs) on these 13 classes and ZIP; the comprehensive_tests /
    calibration-study rows of those procedures; path audits / benchmarks at the release run. Step A alone moves only
    hurdle Poisson / ZIP robust results that were NA (now the model-based p-value) and adds `variance_used` to robust
    results' diagnostics. Prune the accepted ZIP `~1` rows (DECISION-v1.1.0-TODO-216) and the Weibull `~1` rows
    (DECISION-v1.0.7-TODO-159) once the next campaign confirms the robust defaults.
  - Tests: `tests/testthat/test-robust-likelihood-tests-tier3-score-and-lr.R` (82 expectations, 0 failures: robust
    score and LR equal a Boos / Kent reference from the per-unit scores to 1e-8 on proportional odds, cloglog, beta,
    Weibull and Cox with `~1` / `~.`; beta per-unit scores = the fit's `sandwich_parts`; robust ~ model at n = 2000 on a
    correct model; refusals; "auto" per the registry; the NA fallback and its diagnostics).
  - Owner decisions pending: [DECISION-v1.1.0-TODO-294ap](../../future_release_plans/PENDING_DECISIONS.md#DECISION-v1.1.0-TODO-294ap)
    (Cox robust default although not better than model-based).
  - Decided 2026-12-23 (owner): keep the hurdle Poisson / ZIP robust gradient, and make it ZIP's default too; see
    [DECISION-v1.1.0-TODO-294ao](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-294ao).
  - 2026-12-18 (agent): ZINB and the random-effects classes added (step A only); not ticked (defaults pending).
    (1) Native per-unit scores at given parameters replace the "C++ total score on each unit" route
    (`edi_score_contributions_by_unit()`, now removed): `get_beta_regression_score_contributions_cpp()`,
    `get_zero_one_inflated_beta_score_contributions_cpp()`, `get_hurdle_negbin_count_score_contributions_cpp()` (count
    part, zero rows for y = 0; the spec needs no zero-part scores, its robust block is the count part), each the
    kernel's own `score_contributions()`; `RcppExports` edited by hand. They equal the old route and sum to the class
    score at the null fit, equal the fits' `sandwich_parts$scores` at the MLE (ZOIB: on the raw kernel's fit, since
    the class's sandwich_parts are in standardized coordinates) to 1e-8, and the robust score / LR equal the Boos /
    Kent reference to 1e-8 (unchanged from the old route). (2) ZINB: `zinb_score_contributions_cpp()` (aligned
    copies, every parameter incl. the fixed tested one; `poisson_limit` for a reduced ZIP fit). The spec's
    `score_contributions` mirrors `boundary_information()`: a pinned log theta (Poisson boundary) or zero part
    (zero-inflation-off boundary) gets zero score columns and leaves the HC1 n / (n - k)
    ([DECISION-v1.1.0-TODO-294au](../../future_release_plans/PENDING_DECISIONS.md#DECISION-v1.1.0-TODO-294au));
    on a zero-part separation ridge (ridge-limit fits) or with non-finite parameters it returns NULL, so the robust
    p-value is NA and falls back to the model-based one with the reason (DECISION-v1.1.0-TODO-294af left open).
    Registry entry (`robust_tests` score / LR, all defaults "model") added after the step-B loop; class-support
    declaration `c("model", "robust")`, frozen fixture refreshed for that entry. (3) Random effects:
    `InferenceCountKKGLMM`, `InferenceOrdinalKKGLMM`, `InferenceContinKKGLMM` (GLS scores of the fixed effects, both
    variance components held, as its Wald CR types), `InferencePropKKGLMM` (clogit + GLMM) and both
    `InferenceSurvivalGLMMWeibullFrailty*OneLik`. Each spec's `robust_cluster_parts(fit)` is the class's
    `wald_cluster_parts(params = )` at the null fit (new optional argument), and `edi_robust_cluster_pieces()`
    (`inference_ext_likelihood_test_memoization.R`) turns those parts into cluster score sums, the kept parameters
    and the CR1 factor read off `hc_meat_cpp()` (CR1 meat over CR0a meat on the same rows). So the robust tests follow
    the Wald CR sandwich's as-built rules in one place: which variance-component row is dropped
    ([DECISION-v1.1.0-TODO-294am](../../future_release_plans/PENDING_DECISIONS.md#DECISION-v1.1.0-TODO-294am)) and
    CR1's n = the fitted rows ([DECISION-v1.1.0-TODO-294aq](../../future_release_plans/PENDING_DECISIONS.md#DECISION-v1.1.0-TODO-294aq));
    a ruling on either changes both. Defaults stay "model"; registry entries and class-support declarations added
    (fixture refreshed for those 6 entries). Not covered: `InferenceIncidKKCondLogitGLMMOneLik` (reservoir logit, no
    random effect; its parts are a refit, not scores at given parameters: needs logistic per-row scores at given
    parameters), the 4 CLMMs (no likelihood tests). NEWS sentence added to the robust score / LR bullet.
    Tests: `test-robust-likelihood-tests-native-per-unit-scores.R` (64 expectations, 0 failures, under the
    `sourceCpp` swap), `test-robust-likelihood-tests-random-effects-cluster-scores.R` (53, 0 failures: cluster sums =
    class score on the kept parameters to 1e-8 on all 6 classes; robust score / LR = Boos / Kent with the CR1 factor
    written out, 1e-8; "auto" = model; gradient refused; NA fallback). Rerun, 0 failures: the tier-3 robust test (96),
    class-support declared (347), wald-asymp variance and registry (533), ZIP score-contributions port (47),
    likelihood-tier parity (740), sandwich-parts scores (84), random-effects parity (133) and goldens (326), robust-SE
    default (1741), likelihood-test memoization (25), paired overrides (9), likelihood mixin contracts (16). Needs the
    owner's rebuild: the four new exports are not in the installed `EDI.so` (the new test files skip, or the classes
    error on `variance = "robust"`, until then).
  - ZINB calibration gate (`robust_likelihood_variance_calibration.R`, new `--classes` option, 2026-12-18, one 2-core
    process, 1643-1672 replicates per cell, same DGP / design / gate as above). Null size, robust (model) for score / LR;
    robust cells include the model-based fallback rows (separation-ridge fits, share in brackets):
    | class | n50 `~1` | n50 `~.` | n200 `~1` | n200 `~.` |
    |---|---|---|---|---|
    | ZINB | .102 (.136*) / .045 (.079) [38%] | .124* (.177*) / .107 (.151*) [55%] | .061 (.068) / .048 (.055) [28%] | .050 (.071) / .044 (.063) [10%] |
    (* = fails the gate.) Robust LR passes all four cells; robust score fails n = 50 `~.` (CP lower .111 > .10). On
    the replicates with a robust p-value (no fallback) the robust size is .075 / .026 / .061 / .045 (score) and
    .001 / .026 / .042 / .039 (LR) in the same cell order; the failure comes from the fallback rows, where the
    model-based tests are oversized (score .21 at n = 50 `~.`): every fallback in a 160-replicate check was a
    separation-ridge null fit (DECISION-v1.1.0-TODO-294af). Step B not applied: patch `zinb_stepB.patch` in the
    agent's scratch dir (robust default for the ZINB LR only, score stays "model" with the reason; test expectation
    updated; checked: 64 expectations, 0 failures).
  - Still to run: calibration cells for the random-effects classes (the script's DesignFixedBernoulli has no pairs;
    they need a KK design cell), and their step B after 294am / 294aq are ruled.
  - Owner decision pending: [DECISION-v1.1.0-TODO-294au](../../future_release_plans/PENDING_DECISIONS.md#DECISION-v1.1.0-TODO-294au)
    (ZINB robust tests at a boundary null fit: hold the pinned parameters, as built, or no robust p-value?).

## References

Every entry was checked on 2026-12-02 against Crossref and the publisher page (and IDEAS/RePEc and arXiv where they
exist), with its DOI, arXiv id and RePEc handle recorded for the roxygen `@references`. Where no arXiv id or RePEc
handle is listed, none was found.

- White, H. (1980). A heteroskedasticity-consistent covariance matrix estimator and a direct test for
  heteroskedasticity. *Econometrica* 48(4), 817–838. doi:10.2307/1912934. RePEc: [RePEc:ecm:emetrp:v:48:y:1980:i:4:p:817-38](https://econpapers.repec.org/RePEc:ecm:emetrp:v:48:y:1980:i:4:p:817-38).
- MacKinnon, J. G. and White, H. (1985). Some heteroskedasticity-consistent covariance matrix estimators with improved
  finite sample properties. *Journal of Econometrics* 29(3), 305–325. doi:10.1016/0304-4076(85)90158-7. RePEc: [RePEc:eee:econom:v:29:y:1985:i:3:p:305-325](https://econpapers.repec.org/RePEc:eee:econom:v:29:y:1985:i:3:p:305-325).
- Long, J. S. and Ervin, L. H. (2000). Using heteroscedasticity consistent standard errors in the linear regression
  model. *The American Statistician* 54(3), 217–224. doi:10.1080/00031305.2000.10474549.
- Cribari-Neto, F. (2004). Asymptotic inference under heteroskedasticity of unknown form. *Computational Statistics &
  Data Analysis* 45(2), 215–233. doi:10.1016/S0167-9473(02)00366-3. RePEc: [RePEc:eee:csdana:v:45:y:2004:i:2:p:215-233](https://econpapers.repec.org/RePEc:eee:csdana:v:45:y:2004:i:2:p:215-233).
- Cribari-Neto, F., Souza, T. C. and Vasconcellos, K. L. P. (2007). Inference under heteroskedasticity and leveraged
  data. *Communications in Statistics — Theory and Methods* 36(10), 1877–1888. doi:10.1080/03610920601126589. Erratum: *CSTM* 37(20), 3329–3330 (2008), doi:10.1080/03610920802109210.
- Cribari-Neto, F. and da Silva, W. B. (2011). A new heteroskedasticity-consistent covariance matrix estimator for the
  linear regression model. *AStA Advances in Statistical Analysis* 95(2), 129–146. doi:10.1007/s10182-010-0141-2. RePEc: [RePEc:spr:alstar:v:95:y:2011:i:2:p:129-146](https://econpapers.repec.org/RePEc:spr:alstar:v:95:y:2011:i:2:p:129-146).
- Bell, R. M. and McCaffrey, D. F. (2002). Bias reduction in standard errors for linear regression with multi-stage
  samples. *Survey Methodology* 28(2), 169–181. No DOI; Statistics Canada catalogue no. 12-001-X20020029058.
- Imbens, G. W. and Kolesár, M. (2016). Robust standard errors in small samples: some practical advice. *Review of
  Economics and Statistics* 98(4), 701–712. doi:10.1162/REST_a_00552. RePEc: [RePEc:tpr:restat:v:98:y:2016:i:4:p:701-712](https://econpapers.repec.org/RePEc:tpr:restat:v:98:y:2016:i:4:p:701-712). Working paper: NBER w18478, doi:10.3386/w18478.
- Zeileis, A. (2004). Econometric computing with HC and HAC covariance matrix estimators. *Journal of Statistical
  Software* 11(10). (The `sandwich` package: the parity reference.) doi:10.18637/jss.v011.i10. RePEc: [RePEc:jss:jstsof:v:011:i10](https://econpapers.repec.org/RePEc:jss:jstsof:v:011:i10).
- Lin, D. Y. and Wei, L. J. (1989). The robust inference for the Cox proportional hazards model. *JASA* 84(408),
  1074–1078. doi:10.1080/01621459.1989.10478874.
- Wang, T. and Merkle, E. C. (2018). merDeriv: derivative computations for linear mixed effects models with
  application to robust standard errors. *Journal of Statistical Software, Code Snippets* 87(1). doi:10.18637/jss.v087.c01.
- Parente, P. M. D. C. and Santos Silva, J. M. C. (2016). Quantile regression with clustered data. *Journal of
  Econometric Methods* 5(1), 1–15. doi:10.1515/jem-2014-0011. RePEc: [RePEc:bpj:jecome:v:5:y:2016:i:1:p:1-15:n:5](https://econpapers.repec.org/RePEc:bpj:jecome:v:5:y:2016:i:1:p:1-15:n:5).
- Hagemann, A. (2017). Cluster-robust bootstrap inference in quantile regression models. *JASA* 112(517), 446–456. doi:10.1080/01621459.2016.1148610. arXiv: [1407.7166](https://arxiv.org/abs/1407.7166). RePEc: [RePEc:taf:jnlasa:v:112:y:2017:i:517:p:446-456](https://econpapers.repec.org/RePEc:taf:jnlasa:v:112:y:2017:i:517:p:446-456).
- Cluster-robust types (added 2026-12-02):
  - Liang, K.-Y. and Zeger, S. L. (1986). Longitudinal data analysis using generalized linear models. *Biometrika*
    73(1), 13–22. (CR0.) doi:10.1093/biomet/73.1.13.
  - Kauermann, G. and Carroll, R. J. (2001). A note on the efficiency of sandwich covariance matrix estimation.
    *JASA* 96(456), 1387–1396. (CR2-type bias correction for GEE.) doi:10.1198/016214501753382309.
  - Mancl, L. A. and DeRouen, T. A. (2001). A covariance estimator for GEE with improved small-sample properties.
    *Biometrics* 57(1), 126–134. (CR3-type for GEE.) doi:10.1111/j.0006-341X.2001.00126.x. RePEc: [RePEc:bla:biomet:v:57:y:2001:i:1:p:126-134](https://econpapers.repec.org/RePEc:bla:biomet:v:57:y:2001:i:1:p:126-134).
  - Pustejovsky, J. E. and Tipton, E. (2018). Small-sample methods for cluster-robust variance estimation and
    hypothesis testing in fixed effects models. *Journal of Business & Economic Statistics* 36(4), 672–683. (CR2 with
    Satterthwaite / Bell–McCaffrey df; `clubSandwich`.) doi:10.1080/07350015.2016.1247004. arXiv: [1601.01981](https://arxiv.org/abs/1601.01981). RePEc: [RePEc:taf:jnlbes:v:36:y:2018:i:4:p:672-683](https://econpapers.repec.org/RePEc:taf:jnlbes:v:36:y:2018:i:4:p:672-683). Corrigendum: *JBES* 41(2), 650–652 (2023), doi:10.1080/07350015.2023.2174123.
- Leverage-based jackknife (HC3 lineage): Hinkley, D. V. (1977). Jackknifing in unbalanced situations.
  *Technometrics* 19(3), 285–292. doi:10.1080/00401706.1977.10489550.
- Choosing a default `se_type`, and what else a robust variance touches (added 2026-12-02; DOIs checked against
  Crossref the same day):
  - Samii, C. and Aronow, P. M. (2012). On equivalencies between design-based and regression-based variance
    estimators for randomized experiments. *Statistics & Probability Letters* 82(2), 365–370. (HC2 equals the
    Neyman variance.) doi:10.1016/j.spl.2011.10.024. RePEc: [RePEc:eee:stapro:v:82:y:2012:i:2:p:365-370](https://econpapers.repec.org/RePEc:eee:stapro:v:82:y:2012:i:2:p:365-370).
  - Cameron, A. C. and Miller, D. L. (2015). A practitioner's guide to cluster-robust inference. *Journal of Human
    Resources* 50(2), 317–372. (CR1 with G − 1 df; few-cluster fixes.) doi:10.3368/jhr.50.2.317. RePEc: [RePEc:uwp:jhriss:v:50:y:2015:i:2:p:317-372](https://econpapers.repec.org/RePEc:uwp:jhriss:v:50:y:2015:i:2:p:317-372).
  - Freedman, D. A. (2006). On the so-called "Huber sandwich estimator" and "robust standard errors". *The
    American Statistician* 60(4), 299–302. (A sandwich SE is valid for the fitted coefficient's probability limit,
    which under misspecification may not be the effect wanted.) doi:10.1198/000313006X152207.
  - U.S. Food and Drug Administration (2023). *Adjusting for Covariates in Randomized Clinical Trials for Drugs and
    Biological Products: Guidance for Industry.* May 2023, docket FDA-2019-D-0934. (Asks for a variance estimator
    robust to model misspecification.) No DOI.
  - Kent, J. T. (1982). Robust properties of likelihood ratio tests. *Biometrika* 69(1), 19–27. (Robust LR /
    score tests; why `se` stays separate from them, design point 5.) doi:10.1093/biomet/69.1.19.
  - Boos, D. D. (1992). On generalized score tests. *The American Statistician* 46(4), 327–333. (Sandwich-based
    score test.) doi:10.1080/00031305.1992.10475921.
- Software: Lang, M. (2017). checkmate: fast argument checks for defensive R programming. *The R Journal* 9(1),
  437–445. (`edi_wald()` argument validation.) doi:10.32614/RJ-2017-028.
- Weak-null use of the SEs: see the references of `studentized_randomization_test_weak_null.md` (Neyman 1923/1990;
  Lin 2013; Zhao & Ding 2021; Bai, Romano & Shaikh 2022).
- [x] TODO-26 (added 2026-12-06, owner: fold in): Make the class-default SEs follow the 294k / 294l rulings.
  - `InferencePropGCompMeanDiff`: scale the own `"model_based"`, `"model_based_fd"` and strong-clip model-based
    fallback covariances (`variance_fallback_methods`, `model_based_covariance_matrix()`) by the Pearson dispersion
    φ̂ that the C++ G-computation post-fit returns, so they equal `edi_wald(se = "classical")`
    ([DECISION-v1.0.6-TODO-371](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.0.6-TODO-371),
    v1.0.7-TODO-155).
  - `InferenceIncidBinomialIdentityRiskDiff`: the own adjusted Wald (`se = "class_default"`) is NA at a boundary MLE
    with reason `wald_mle_on_parameter_space_boundary`, as `edi_wald()` SE types and log-binomial already are
    ([DECISION-v1.0.7-TODO-7b](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.0.7-TODO-7b),
    v1.0.7-TODO-7 part (c)).
  - `InferenceIncidLogBinomial`: when LR inversion fails on a boundary-MLE fit, the LR interval is NA with a reason
    (pointing to the parametric-bootstrap LR) instead of the warned Wald fallback; interior fits unchanged
    ([DECISION-v1.0.7-TODO-7a](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.0.7-TODO-7a),
    v1.0.7-TODO-7 part (b)).
  - Tests first; NEWS under "Changes that alter results".
  - 2026-12-06 (agent): built, pure R (φ̂ from the existing C++ post-fit). (1) `resolve_effect_variance()` takes the
    post-fit's `sandwich_parts$dispersion` and scales every model-based entry by it (strong-clip entries too, same φ̂);
    without it the model-based entries are skipped. Test `test-prop-gcomp-model-based-fallback-se-dispersion-scaled.R`
    ("model_based" SE = `edi_wald(se = "classical")` to 1e-10 on the unit / cluster / pair fixtures; was 2.7–3.5x the
    sandwich SE there). (2) `edi_binomial_identity_wald_unavailable_at_boundary()` (overrides of the class's
    `compute_wald_*` and `compute_asymp_*` privates, either estimand); treatment-only fits exempt (the separate
    exact-zero / exact-one arm rule). Test `test-binomial-identity-own-wald-na-at-boundary-mle.R`. (3)
    `finalize_inverted_ci()` asks the class hook `inverted_ci_wald_fallback_withheld()`; on
    `InferenceIncidLogBinomial` it withholds the LR Wald fallback at a boundary MLE (reason
    `lik_ratio_ci_inversion_failed_at_boundary_mle`, warning `edi_lik_ci_wald_fallback_withheld`). Test
    `test-log-binomial-lr-ci-no-wald-fallback-at-boundary-mle.R`. Updated to the new rules:
    `test-robust-se-tier2-class-default-unchanged.R` (identity pair CI / p-values NA; golden kept as captured),
    `test-binomial-identity-wald-sandwich-na-at-boundary-mle.R`, bulk `test-proportion-gcomp-sandwich-asymptotic-inference.R`.
  - Done 2026-12-12 (agent check): code and tests committed in 5a573456, with the 294p (identity-binomial treatment-only exemption for every SE type) and 294s (log-binomial: no Wald fallback for any inverted likelihood CI at a boundary MLE) extensions; the three test files pass with NOT_CRAN=true (22 / 55 / 46 expectations, 0 failures).

- [ ] TODO-27 (added 2026-12-12, owner): Tier 5, closeout: the "Which robust SE?" vignette, which users must read to
  know what they get (owner, 2026-12-02). Write it after tiers 3 and 4 ship (TODO-5, TODO-6, TODO-11, TODO-12 and
  their C++ TODOs), since tier 4 changes the advice, not only which classes take which types. There is no inference
  vignette yet: pick its home with the v1.1.0-TODO-299 unified API docs. Contents (moved from TODO-9):
  - the default per tier and why (the DECISION-v1.1.0-TODO-294 ruling), and that it differs from `summary(lm())`;
  - the recommendation table: HC2 + Bell–McCaffrey df for a linear model in an experiment (Samii & Aronow 2012; Lin
    2013; Imbens & Kolesár 2016); HC3 for small-n general regression (MacKinnon & White 1985; Long & Ervin 2000);
    HC4 / HC4m / HC5 for high-leverage designs (Cribari-Neto 2004; Cribari-Neto, Souza & Vasconcellos 2007;
    Cribari-Neto & da Silva 2011); CR2 + Bell–McCaffrey df on clusters, or CR1 with t(G − 1) (Bell & McCaffrey
    2002; Cameron & Miller 2015; Pustejovsky & Tipton 2018); a robust sandwich for GLM / likelihood fits in trials,
    biased downward at small n (FDA 2023; Kauermann & Carroll 2001), estimating the fitted coefficient's limit,
    which under misspecification may not be the wanted effect (Freedman 2006);
  - HC1 is Stata's `robust`; `"classical"` reproduces `lm` / `glm`;
  - `se` changes only SE-based procedures (design point 3), not LR / score / gradient or exact tests.
  - the per-tier coverage, generated from `EDI_INFERENCE_ROBUST_SE_PROPERTIES` (as the per-class help sections are),
    not hand-written.
  Then link it from the `edi_wald()` page and every class page (TODO-9), and add its Python counterpart.
