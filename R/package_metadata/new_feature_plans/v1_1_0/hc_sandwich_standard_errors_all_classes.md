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
`"leverage_one"`, mirroring the existing NA-warning contract (DECISION-v1.0.7-TODO-182); never divide by zero.

## Which classes get which types

The tier depends on whether a hat matrix is defined. **In the registry since 2026-12-01:**
`EDI_INFERENCE_ROBUST_SE_PROPERTIES` in `R/EDI/R/inference_class_registry.R` records, for every concrete class (106,
including the legacy IVWC and internal custom classes):
- `robust_se_current`: the SE it reports today;
- `hc_types_supported`: the HC types it can report today, at most the one hard-wired type;
- `hc_types_applicable` and `cr_types_applicable`: what this plan will offer;
- `hc_note`: why;
- `cr_types_supported` (added by TODO-2, empty until TODO-3 / TODO-6): the CR types it can report today, the
  cluster analogue of `hc_types_supported`; `set_se_and_df_types()` and the constructor accept only supported types.
- `se_type_default` (added by TODO-10): what `se_type = NULL` resolves to, following DECISION-v1.1.0-TODO-294.

The registry is the source of truth; this table summarizes it.
`R/EDI/tests/testthat/test-inference-robust-se-properties-registry.R` pins coverage and the vocabularies, and checks
the recorded current SE live for OLS (classical), the risk difference (HC0) and Poisson (classical). When a class
gains `se_type`, update its `hc_types_supported` in the same change.

| Tier | Types offered | Classes |
|---|---|---|
| **1. Linear (exact hat matrix)** | HC0–HC5; CR0–CR3 on cluster designs | `InferenceContinOLS`, `InferenceContinLin`, `InferenceIncidRiskDiff` (LPM), `InferenceAllSimpleAverageDiff` and `InferenceAllSimpleMeanDiffPooledVar` (OLS on w alone: HC0 is the unpooled variance with n denominators, HC2 is exactly the Neyman variance, "classical" is the pooled one), `InferenceContinKKOLSOneLik` (+ its legacy IVWC sibling) |
| **2. GLM (weighted hat matrix)** | HC0–HC5; CR0–CR3 on cluster designs | `InferenceIncidLogRegr`, `InferenceIncidProbitRegr`, `InferenceIncidLogBinomial`, `InferenceIncidModifiedPoisson`, `InferenceIncidBinomialIdentityRiskDiff`, `InferenceCountPoisson`, `InferenceCountQuasiPoisson`, `InferenceCountRobustPoisson`, `InferenceCountNegBin`, `InferencePropFractionalLogit`; and through the delta method on their working fit: `InferenceIncidGCompRiskDiff`, `InferenceIncidGCompRiskRatio`, `InferencePropGCompMeanDiff` |
| **3. Likelihood / M-estimator without a hat matrix** | HC0, HC1 (the meat on per-unit scores, × n/(n − p) for HC1); CR0, CR1 on cluster designs. HC2–HC5 refused | `InferencePropBetaRegr`, `InferencePropZeroOneInflatedBetaRegr`, `InferenceCountHurdlePoisson`, `InferenceCountHurdleNegBin`, `InferenceCountZeroInflatedPoisson`, `InferenceCountZeroInflatedNegBin` (fixes its silent Poisson-only fallback), the 8 non-KK ordinal regressions (`PropOdds`, `PartialProportionalOdds`, `AdjCatLogit`, `ContRatio`, `Cloglog`, `Cauchit`, `OrderedProbit`, `StereotypeLogit`), `InferenceOrdinalGCompMeanDiff` (delta method), `InferenceContinRobustRegr` (M-estimator sandwich), `InferenceSurvivalWeibullRegr`, `InferenceSurvivalCoxPHRegr` and `InferenceSurvivalStratCoxPHRegr` (Lin–Wei robust = HC0 type); **settled by TODO-1 (2026-12-03):** `InferenceSurvivalDepCensTransformRegr` (parametric bivariate-normal M-estimator; per-unit scores from `get_dep_cens_transform_score_cpp`; NA when atanh ρ sits at its clamp) |
| **4. Cluster-level only (pair / stratum scores)** | CR0–CR3 where a GLM hat is defined, otherwise CR0, CR1 | `InferenceIncidKKGEE`, `InferencePropKKGEE`, `InferenceCountPoissonKKGEE`, `InferenceOrdinalKKGEE` (CR0 today), `InferenceIncidKKModifiedPoisson`, `InferenceIncidKKGCompRiskDiff`, `InferenceIncidKKGCompRiskRatio`, `InferenceIncidKKCondLogitOneLik`, `InferenceCountKKCondPoissonOneLik`, `InferenceCountKKHurdlePoissonOneLik`, `InferenceContinKKRobustRegrOneLik`, `InferenceSurvivalKKWeibullMarginal`; **random-effects OneLik fits (added 2026-12-02, TODO-11):** `InferenceContinKKGLMM` (CR0–CR3: the LMM has a GLS hat matrix), `InferenceIncidKKCondLogitGLMMOneLik`, `InferenceCountKKGLMM`, `InferencePropKKGLMM`, `InferenceOrdinalKKGLMM`, the 4 `InferenceOrdinalKKCLMM*`, both `InferenceSurvivalGLMMWeibullFrailty*OneLik` (CR0/CR1); **quantile regression on cluster designs (TODO-12):** `InferenceContinKKQuantileRegrOneLik`, `InferencePropKKQuantileRegrOneLik`, and `InferenceContinQuantileRegr` / `InferencePropQuantileRegr` on cluster designs (CR0/CR1, Parente & Santos Silva 2016; their HC axis stays `nid` / `ker` / `iid`); **settled by TODO-1 (2026-12-03):** `InferenceSurvivalKKLWACoxPHOneLik` (CR0 today: pair-summed Breslow score residuals, no G/(G − 1); CR0, CR1), `InferenceSurvivalKKStratCoxPHOneLik` (model-based today; CR0, CR1 once the stratified export takes `cluster`, TODO-20), `InferenceOrdinalKKCondAdjCatLogitRegr` (at most one discordant difference row per pair, so a no-intercept logistic on independent pair rows: CR0–CR3 by pair, H_gg is 1 × 1) |
| **Not applicable** | none; `se_type` refused | HC types for random-effects models and quantile regression (their cluster types are in tier 4 since 2026-12-02; quantile regression keeps its own `nid` / `ker` / `iid` axis for unit-level SEs); rank / nonparametric / design-based SEs (`AllSimpleWilcox`, `OrdinalRidit`, `OrdinalJonckheereTerpstraTest`, `OrdinalPairedSignTest`, `SurvivalLogRank`, `SurvivalGehanWilcox`, `SurvivalKMDiff`, `SurvivalRestrictedMeanDiff`, `IncidCMH`, `IncidExtendedRobins`, `BaiAdjustedTKK14/21`); closed-form 2×2 intervals (`IncidWald`, `IncidNewcombeRiskDiff`, `IncidMiettinenNurminenRiskDiff`, `IncidKKNewcombeRiskDiff`); exact tests (`IncidExactFisher`, `IncidExactZhang`, `IncidExactBinomial`) |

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

## Design

1. **API.** `initialize(..., se_type = NULL)` on every tier 1–4 class.
   - `NULL` means the registry's `se_type_default` (TODO-10), the ruled default of DECISION-v1.1.0-TODO-294.
   - Accepted values: `"classical"` (model-based), `"HC0"`, `"HC1"`, `"HC2"`, `"HC3"`, `"HC4"`, `"HC4m"`, `"HC5"`
     and, on cluster designs, `"CR0a"`, `"CR0b"`, `"CR1"`, `"CR2a"`, `"CR2b"`, `"CR3"`, with the aliases `"CR0"` =
     CR0a and `"CR2"` = CR2b (owner, 2026-12-03). CR0a has no small-sample factor (Liang–Zeger; clubSandwich `"CR0"`,
     `sandwich::vcovCL(type = "HC0", cadjust = FALSE)`); CR0b multiplies it by G/(G − 1) (`vcovCL`'s default).
   - A type the class's tier does not support errors with the tier's reason, not a silent fallback.
   - `get_se_type()` reports the type in force, and the result/print method shows it.
   - `set_se_and_df_types(se_type = self$get_se_type(), df_type = self$get_df_type())` changes either or both at will on an existing
     object (owner requests 2026-12-02 / 2026-12-03: one setter, so the SE / df pair is checked as a unit and never
     passes through an illegal intermediate state, e.g. CR2b + `bell_mccaffrey` → CR1 + `clusters` in one call).
     Same validation as the constructor. Defaults are the current state (owner, 2026-12-03), and the current state
     of a fresh object is the registry default, so:
     - `se_type` omitted: keep the current SE type. `set_se_and_df_types(df_type = "imbens_kolesar")` changes only
       the df.
     - `df_type` omitted: keep the current df (so HC2 + `imbens_kolesar` → CR2b keeps `imbens_kolesar`). If the
       current df was **set by the user** (constructor or setter, not `NULL`) and is illegal with the new `se_type`,
       the call errors and changes nothing (owner, 2026-12-03): `set_se_and_df_types("CR1")` after the user chose
       CR2b + `bell_mccaffrey` fails, naming both, and the user passes the df too
       (`set_se_and_df_types("CR1", "clusters")`). If the current df is only the **default** (never set, or reset
       with `NULL`), it follows the new `se_type` to its default df, so moving from the default CR2b +
       `bell_mccaffrey` to CR1 gives `clusters` without an error. A private flag `df_type_user_set` records which
       case holds. A df passed explicitly is never replaced: an illegal explicit pair errors.
     - `NULL` for either means the registry default (`se_type_default`, and the default df for the resolved
       `se_type`, TODO-10), so `set_se_and_df_types(NULL, NULL)` restores the defaults.
     - `get_se_type()` / `get_df_type()` always return the resolved values, never `NULL`.
     - Calling it with neither argument (`set_se_and_df_types()`) is an error (owner, 2026-12-03): "specify
       se_type, df_type or both". Checked first with `missing(se_type) && missing(df_type)`, before any other
       validation, so nothing changes.
     It returns `invisible(self)`, so calls chain. It
     follows the `set_likelihood_test_variance()` pattern (`inference_all_abstract_asymp_lik.R:180`): validate the
     pair first, so a refused pair leaves the object unchanged; do nothing if both are unchanged; if only the df
     changed, invalidate only the Wald p-value / CI caches; otherwise invalidate what depends on the SE. There are no
     separate `set_se_type()` / `set_df_type()` methods.
   - Defined once on the shared base, not per class. A class whose registry entry accepts no `se_type` (the "Not
     applicable" row) errors with its `hc_note`, the same as the constructor.
   - **Argument checks use checkmate, driven by the registry** (owner request 2026-12-02). The constructor and the
     setter share one private helper, so they accept and refuse exactly the same values:
     ```r
     check_se_and_df_types = function(se_type, df_type){
       # 1. vocabulary: rejects NA, non-character, length != 1 and misspellings, for every class
       checkmate::assertChoice(se_type, c("classical", EDI_HC_SE_TYPES, EDI_CR_SE_TYPES), null.ok = TRUE)
       checkmate::assertChoice(df_type, EDI_DF_TYPES, null.ok = TRUE)  # bell_mccaffrey, imbens_kolesar, clusters, residual, normal
       if (is.null(se_type)) se_type = edi_se_type_default(class(self)[1])
       # 2. this class on this design: the registry's accepted set
       accepted = edi_se_types_accepted(class(self)[1], private$des_obj)
       if (!se_type %in% accepted) stop(class(self)[1], " does not accept se_type = \"", se_type, "\": ",
         edi_se_type_refusal_reason(class(self)[1], se_type, private$des_obj), call. = FALSE)
       # 3. the pair (design point 4)
       if (is.null(df_type)) df_type = edi_df_type_default(class(self)[1], se_type)
       if (!edi_df_type_allowed(class(self)[1], se_type, df_type)) stop("df_type = \"", df_type,
         "\" cannot be used with se_type = \"", se_type, "\": ", edi_df_type_refusal_reason(se_type, df_type), call. = FALSE)
       list(se_type = se_type, df_type = df_type)
     }
     ```
     - Step 1 runs on every class, including the "Not applicable" ones, so `set_se_and_df_types(NA)` or
       `set_se_and_df_types(c("HC2", "HC3"))` fails with checkmate's message everywhere, as the shared-method argument
       tests expect.
     - Step 2 is not a bare `assertChoice(se_type, accepted)`: checkmate's "Must be element of set" message
       would drop the tier reason that test 3 requires. The refusal text comes from the registry's `hc_note`.
     - `edi_se_types_accepted()` reads the registry: `"classical"` (where the class has a model-based SE) and
       `robust_se_current`, plus `hc_types_supported`, plus `cr_types_supported` on a cluster design (KK
       pairs) only. It uses the **supported** fields, not the applicable ones, so a type is accepted only once
       its tier TODO has shipped it. That needs a new registry field, `cr_types_supported` (empty until TODO-3 /
       TODO-6), next to the existing `hc_types_supported`; each tier TODO updates both in the same change.
     - `edi_se_type_default()` reads `se_type_default` (TODO-10).
   - **What a switch invalidates.** Only what reads the SE: the Wald SE, CI and p-value; the studentized
     bootstrap and randomization-bootstrap pivots; the studentized randomization distribution and its inverted CI.
     The fit, the point estimate, the raw (`"estimate"`) randomization distribution, the percentile bootstrap and
     the LR / score / gradient tests stay cached. The resampling caches that store per-draw SEs are keyed by
     `se_type` instead of being cleared, so switching back to a type already computed costs nothing; the same
     key rule as `statistic` in the studentized plan §3.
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
     cached pieces. R keeps only argument validation (`check_se_and_df_types()`), dispatch and caching, and the parity
     references in tests.
   - Compile only touched files with `EDI_UNITY=0`, per CLAUDE.md.
3. **Everything downstream uses it.** The Wald CI and p-value, the studentized bootstrap and randomization-bootstrap
   pivots, and the studentized randomization statistic (v1.1.0-TODO-289) all read the SE of the `se_type` in force.
   The randomization statistic's default SE is the same `se_type_default` (DECISION-v1.1.0-TODO-294).
4. **Degrees of freedom.** A `df_type` argument (constructor and `set_se_and_df_types()`) picks the
   reference distribution of the Wald test and CI; its default follows the `se_type` in force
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
   - **User control** (added 2026-12-03): `initialize(..., se_type = NULL, df_type = NULL)`, the one setter
     `set_se_and_df_types(se_type = self$get_se_type(), df_type = self$get_df_type())` (design point 1), and `get_se_type()` / `get_df_type()`, all on the
     shared base. Accepted
     `df_type` values: `"bell_mccaffrey"`, `"imbens_kolesar"`, `"clusters"`, `"residual"`, `"normal"`; `NULL`
     resolves to the registry's `df_type_default` for the `se_type` in force (TODO-10).
   - **Validation** (one private helper `check_se_and_df_types(se_type, df_type)`, sketched in design point 1,
     shared by the constructor and the setter): step 1 checkmate on both
     (`assertChoice(se_type, …, null.ok = TRUE)`, `assertChoice(df_type, <the five values>, null.ok = TRUE)`) on every
     class; step 2 the class / design check of `se_type` (above); step 3 the pairing, refused with a reason naming
     both: `"bell_mccaffrey"` / `"imbens_kolesar"` only with HC2, CR2a,
     CR2b (`"imbens_kolesar"` also refused on weighted fits if the C++ engine reports it is defined for OLS only);
     `"clusters"` only with a CR type; `"residual"` only on tier 1.
   - **Pair semantics:** see design point 1 (omitted arguments keep the current state; a user-set df that is illegal
     for a changed `se_type` errors, a default df follows it to the new default; `NULL` = registry default). An illegal explicit pair errors with both names and
     leaves the object unchanged (no silent reset).
   - Print / summary show both, e.g. `SE: CR2b (clubSandwich form); df: Bell–McCaffrey 6.8`, and the count of
     zero-information clusters when it is above zero (DECISION-v1.1.0-TODO-294c).
   - Test 7 adds the df cases (setter = constructor for every legal pair; every illegal pair refused with no state
     change; `df_type = NULL` follows `se_type`; a df-only change leaves the SE caches untouched).
5. **Likelihood-based tests are unchanged.** LR, score and gradient tests keep their own variance contract. The
   existing zero-augmented `set_likelihood_test_variance("robust")` stays separate and is documented as such.
   **Non-goal:** coupling `se_type` to robust LR / score / gradient tests (Kent 1982; Boos 1992). A one-parameter
   robust LR is the LR times V_model / V_robust, so coupling would make those p-values move whenever the Wald SE
   type changes. The docs say `se_type` affects only SE-based procedures (design point 3's list).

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

**Common C++ contract.** Every fit that offers an `se_type` returns, at the converged estimate, a `sandwich_parts`
list built in C++: `scores` (n × k per-unit score matrix, all parameters incl. nuisance), `bread` (k × k inverse
information, all parameters), and where a hat matrix exists `Xw` (W^½X) plus `resid_working`. `hc_meat_cpp` takes
that list and the type; it forms h_ii or H_gg itself. A fit computes `sandwich_parts` only when an `se_type`
other than `"classical"` is in force, so the default-path cost of the fits that don't need it is unchanged.

## Tests (each ships with its TODO)

1. **Parity:** for every tier 1–2 class and every type, the SE matches `sandwich::vcovHC(fit, type = …)` on the
   equivalent `lm` / `glm` / `glm.nb` fit to 1e-8 relative. Cluster types match `sandwich::vcovCL` (CR0/CR1) and
   `clubSandwich::vcovCR` (CR2/CR3), where installed, including a design whose I − H_gg is singular (a pair-level
   covariate) and one with unequal cluster sizes. A check that CR2 ≠ HC2 on paired data guards against the engine
   being fed only the diagonal. Tier 3 HC0 matches `sandwich::sandwich()` on `betareg`, `polr`,
   `pscl::hurdle` / `zeroinfl` and `survreg`; HC1 matches HC0 × n/(n − p).
2. **No-op for the old numbers:** `se_type = <robust_se_current>` (`"classical"` for the model-based classes) with
   the matching `df_type` reproduces the current golden SEs, CIs and p-values for every class. The default
   (`NULL`) changes them on purpose (DECISION-v1.1.0-TODO-294); its new goldens come from TODO-10.
   `InferenceContinLin` and the KK OLS classes are unchanged after the engine extraction.
3. **Refusal:** each unsupported type errors with its tier reason. HC4/HC4m/HC5 on cluster designs refuse.
   `leverage_one` gives NA plus the warning.
4. **ZINB:** the new tier 3 sandwich differs from the model vcov on overdispersed data (the silent fallback is gone).
5. **Size:** rerun the studentized plan's harness (`R/package_tests/studentized_rand_weak_null_prototype/`) with HC0,
   HC2 and HC3 on the count and proportion spread cells at n_T = 24. Expected: HC2/HC3 at or below 0.05 + MC error,
   where HC0 was 0.09–0.105. Tier 3 classes (HC0/HC1 only) run HC1 at n_T = 24 and 48: this is the studentized
   plan's TODO-7d gate.
6. **Python parity** for the classes exposed there.
7. **Switching** (`set_se_and_df_types()`): on OLS, a logit GLM, a tier-3 likelihood and a KK class,
   - `set_se_and_df_types(t)` after construction gives the same SE, CI and p-values as constructing with `se_type = t`, for
     every type the class accepts;
   - switching away and back returns bit-identical results, and the second switch back reuses the cached
     per-draw SEs (no new draws, checked with a draw counter);
   - the point estimate, the raw randomization p-value and the LR test p-value are unchanged by a switch and not
     recomputed;
   - a refused type errors and leaves `get_se_type()` and every cached result as before;
   - `set_se_and_df_types()` with no arguments errors and changes nothing;
   - `set_se_and_df_types(NULL, NULL)` restores `se_type_default` and its default df; `set_se_and_df_types(df_type = …)`
     changes only the df (SE caches untouched); an omitted df keeps its value; a user-set df that is illegal with
     the new `se_type` errors with no state change, while a default df follows the new type to its default; an
     explicit illegal df errors;
   - the constructor and the setter accept and refuse the same values (one helper), and a CR type on a
     non-cluster design is refused with its reason.
   Also add `set_se_and_df_types()` (both arguments) to `test-inference-args-reject-na.R` and
   `test-inference-args-reject-nonscalar-nonfinite.R`, which call every shared method with a bad argument.
8. **Golden parity for every (`se_type`, `df_type`) combination** (owner request 2026-12-02). One test file per
   tier, named for the behaviour (e.g. `test-robust-se-df-parity-linear.R`; no TODO number in the name), each
   ships with its tier TODO.
   - **What is compared:** for every class × every accepted `se_type` × every `df_type` it allows, the SE, the df,
     the t / z statistic, the two-sided p-value and the 95% CI, to 1e-8 relative (df to 1e-6, since
     Satterthwaite-type df are ratios of traces).
   - **Reference per cell:**

     | Tier | `se_type` | `df_type` | Reference |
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
   - **Defaults:** for one class per tier, `se_type = NULL, df_type = NULL` equals the ruled cell
     (DECISION-v1.1.0-TODO-294) of the table above.
   - **Goldens and live parity.** Each cell's reference values are stored in a fixture
     (`tests/testthat/fixtures/robust_se_df_goldens_<tier>.rds`), generated by a script in
     `R/package_tests/` that records the reference package versions. Every test leg checks EDI against the stored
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
- [ ] TODO-2: Tier 1: the `hc_meat_cpp` engine, extracted from the Lin/KK OLS HC2 code without changing behaviour
  (golden test). `se_type` on OLS, LPM / risk difference and the two simple mean-difference classes, together with
  `set_se_and_df_types()` / `get_se_type()` / `get_df_type()` on the shared base (later tiers inherit them), with the registry-driven
  checkmate validation and the new `cr_types_supported` registry field. Tests 1–3, 7 and test 8's tier-1 HC rows
  (with the fixture generator script).
  (Absorbs the old plan's TODO-1 to TODO-3.)
- [ ] TODO-3: Cluster types CR0–CR3 for tier 1, built on per-cluster leverage blocks H_gg (not the diagonal).
  Test 8's tier-1 CR rows. Generalize `cluster_robust_cr2_variance()` (OLS / Lin), which already does the block eigendecomposition and the
  pseudo-inverse, into the engine; golden test that OLS / Lin CR2 SEs and df are unchanged. Add a parity case with a
  pair-level covariate (singular I − H_gg) against `clubSandwich::vcovCR`. Old plan's TODO-4 (KK OLS pass-through)
  lands here.
- [ ] TODO-4: Tier 2: weighted-hat leverage for `edi_glm`, `se_type` on the ten GLM classes, delta-method propagation
  into the three G-computation classes. Tests 1–3 and test 8's tier-2 rows.
- [ ] TODO-5: Tier 3: per-unit scores and HC0/HC1 for beta, ZOIB, hurdle, ZI (including the ZINB fix), the 8 ordinal
  models, ordinal G-computation, robust regression, Weibull and Cox. Tests 1, 3, 4 and test 8's tier-3 rows.
- [ ] TODO-6: Tier 4: CR0–CR3 / CR0–CR1 for the KK GEE, marginal, G-computation, conditional and robust-regression
  classes. CR2/CR3 only where the class can supply the weighted design W^½X and its bread to form the H_gg blocks;
  the rest get CR0/CR1. Test 8's tier-4 GEE / marginal / G-computation rows.
- [ ] TODO-7: Wire `se_type` into the studentized bootstrap, randomization-bootstrap and randomization statistics.
  Test 5. Then update `studentized_randomization_test_weak_null.md` §2c, moving each class from "Yes after an SE fix"
  to "Yes".
- [ ] TODO-8 (required since DECISION-v1.1.0-TODO-294; was optional): `df_type` (constructor and `set_se_and_df_types()`, design point
  4): Bell–McCaffrey df for HC2 / CR2 on tier 1 (the default there), t(G − 1) for CR0 / CR1, the existing references
  elsewhere. `bell_mccaffrey` (default) and `imbens_kolesar` (Imbens–Kolesár) per DECISION-v1.1.0-TODO-294b, both computed in the C++
  engine (TODO-13). Parity: `clubSandwich::coef_test(..., test = "Satterthwaite")` and
  `dfadjust::dfadjustSE(IK = FALSE)` for `bell_mccaffrey`, `dfadjustSE(IK = TRUE)` for `imbens_kolesar`. Test 8's `bell_mccaffrey`, `imbens_kolesar` and
  `clusters` rows for every tier already shipped.
- [ ] TODO-9: Docs. Roxygen for `se_type`, `df_type` and `set_se_and_df_types()` on every class, with its tier and the refused types. A short "Which robust
  SE?" section in the inference vignette, which users must read to know what they get (owner, 2026-12-02):
  - the default per tier and why (the DECISION-v1.1.0-TODO-294 ruling), and that it differs from `summary(lm())`;
  - the recommendation table: HC2 + Bell–McCaffrey df for a linear model in an experiment (Samii & Aronow 2012; Lin
    2013; Imbens & Kolesár 2016); HC3 for small-n general regression (MacKinnon & White 1985; Long & Ervin 2000);
    HC4 / HC4m / HC5 for high-leverage designs (Cribari-Neto 2004; Cribari-Neto, Souza & Vasconcellos 2007;
    Cribari-Neto & da Silva 2011); CR2 + Bell–McCaffrey df on clusters, or CR1 with t(G − 1) (Bell & McCaffrey
    2002; Cameron & Miller 2015; Pustejovsky & Tipton 2018); a robust sandwich for GLM / likelihood fits in trials,
    biased downward at small n (FDA 2023; Kauermann & Carroll 2001), estimating the fitted coefficient's limit,
    which under misspecification may not be the wanted effect (Freedman 2006);
  - HC1 is Stata's `robust`; `"classical"` reproduces `lm` / `glm`;
  - `se_type` changes only SE-based procedures (design point 3), not LR / score / gradient or exact tests.
  Each class's help page states its default `se_type` and `df_type` and links that section; print/summary show
  both. NEWS entry: the default change, the classes affected, and `se_type = "classical"` to get the old numbers.
  Python parity.
- [ ] TODO-10: Apply the owner's ruling on the default `se_type` (DECISION-v1.1.0-TODO-294, decided 2026-12-02:
  switch the Wald default in v1.1.0).
  - Record the ruling as a new registry field, `se_type_default`, in `EDI_INFERENCE_ROBUST_SE_PROPERTIES`
    (`robust_se_props()` gains the argument), one value per concrete class: HC2 for tiers 1–2, HC1 for tier 3, CR2
    for tier 4 where `cr_types_applicable` has it, else CR1. Classes with their own robust SE (the "Not applicable"
    row: `nid`, Neyman, DeLong, pair jackknife, KM) get their `robust_se_current`; classes with no SE at all get
    `NA`. A companion field `df_type_default` records the reference (design point 4).
  - `se_type = NULL` resolves through this field and nowhere else. The constructor, `get_se_type()`, print/summary,
    and the studentized randomization statistic's default (v1.1.0-TODO-289) all read it; no class hardcodes the
    rule.
  - The registry test pins it: every `se_type_default` is `NA` or a member of that class's `hc_types_applicable` ∪
    `cr_types_applicable` ∪ `"classical"` / `robust_se_current`; and for a sample of classes (OLS, a logit GLM, a
    tier-3 likelihood, a KK class), a fit with `se_type = NULL` reports the same SE as one with
    `se_type = <se_type_default>`.
  - **Rollout:** a class switches to its ruled default in the same change that ships the type (TODO-2 to TODO-6,
    TODO-11, TODO-12); until then its `se_type_default` stays `robust_se_current`, so `NULL` never names an
    unsupported type. The registry test also checks `se_type_default` ∈ the accepted set at all times.
  - **Goldens:** regenerate, once per tier change, the fixtures that pin defaults (testthat goldens, Python parity
    fixtures, the comprehensive-suite CSVs, the calibration baselines). Fixtures that exist to pin `lm` / `glm` /
    `sandwich` parity pass `se_type = "classical"` (or the type they compare) explicitly and are not regenerated.
    The diff of each regeneration is reviewed: only SE-based columns (design point 3) may move.
  - NEWS (v1.1.0): the default change per tier, the classes affected, and `se_type = "classical"` to get the old
    numbers.
- [ ] TODO-11 (added 2026-12-02): Tier 4 random-effects fits. Per-cluster scores of the marginal likelihood for
  `InferenceContinKKGLMM`, `InferenceIncidKKCondLogitGLMMOneLik`, `InferenceCountKKGLMM`, `InferencePropKKGLMM`,
  `InferenceOrdinalKKGLMM`, the 4 `InferenceOrdinalKKCLMM*` and both `InferenceSurvivalGLMMWeibullFrailty*OneLik`;
  CR0/CR1 (CR0–CR3 for the LMM via its GLS hat matrix). Handle the boundary variance component as above. Parity:
  `merDeriv` + `sandwich` on the `lme4` equivalent, and `clubSandwich::vcovCR` for the LMM: test 8's tier-4 LMM and
  GLMM / CLMM / frailty rows.
- [ ] TODO-12 (added 2026-12-02): Cluster-robust quantile-regression SE (Parente & Santos Silva 2016: cluster-summed
  subgradient scores, kernel-density bread) as CR0/CR1 for `InferenceContinKKQuantileRegrOneLik`,
  `InferencePropKKQuantileRegrOneLik`, and the non-KK quantile classes on cluster designs. Parity: `quantreg`'s
  cluster bootstrap (`boot.rq` with `cluster =`) within MC error. Hagemann's (2017) wild gradient bootstrap is the
  small-G alternative, kept for later. Test 8's tier-4 quantile row.

C++ machinery TODOs (added 2026-12-02 from the code audit; owner: all in C++, no R computation). Each lands
before, or together with, the tier TODO that uses it; each ships a golden test of its `scores` against
`numDeriv::jacobian` of the per-unit log-likelihood (or `sandwich::estfun` on the reference fit) and of `colSums(scores)`
against the existing total `get_*_score_cpp`, to 1e-8.

- [ ] TODO-13 (engine written 2026-12-03 in `R/EDI/src/robust_sandwich_engine.{h,cpp}`, compiled into the owner's
  rebuild 2026-12-03; `tests/testthat/test-robust-sandwich-engine-parity.R` passes against the installed package, 169
  expectations. Done 2026-12-03: the OLS / Lin CR2 callers use `cluster_robust_cr2_variance_cpp()` and the RiskDiff /
  RobustPoisson / ModifiedPoisson callers use `robust_sandwich_variance_from_xtwx_cpp()`; the R helpers in
  `helper_robust_sandwich.R` are deleted (the `RobustSandwichSource` component now wraps the C++ ports); the ports test
  now checks them against clubSandwich CR2 + Satterthwaite df and `sandwich::vcovHC(HC0)` (before the deletion they
  matched the R helpers to 1e-10); the RiskDiff golden, ModifiedPoisson, RobustPoisson, reproducibility-digest and
  registry/component tests pass. Remaining: fold the three single-type C++ sandwiches onto the engine (needs a targeted
  compile; golden test first, since `ols_hc2_post_fit_cpp` clamps 1 − h at eps where the engine returns NA), and add
  the file to `python/cmake/edi_core_sources.cmake` only when a Python binding for it is written (that list holds
  bound files only). Extended 2026-12-03 per the owner's rulings:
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
- [ ] TODO-14: GLM fitters return the converged working weights, μ and the working residual. Extend `variance_result`
  (`glm_regression_rcpp.h:79`) so every `_with_var` fitter (logit, probit, Poisson, quasi-Poisson, log / identity
  binomial, fractional logit) fills `sandwich_parts`; quasi-Poisson returns X′WX. Non-canonical links (probit,
  log-binomial, identity-binomial) build scores as x_i (y − μ) μ′ / V, not y − μ. Blocks TODO-4.
- [ ] TODO-15: NegBin: per-unit scores in (β, log θ) and the full joint bread from `fast_neg_bin_internal`, so the
  sandwich is the full M-estimator one (θ not held fixed); W = μ/(1 + μ/θ) returned for the β-block hat matrix used by
  HC2–HC5. Blocks TODO-4.
- [ ] TODO-16: Cache the design X actually fitted (after column dropping) in C++ results for `IncidRiskDiff`,
  `PropFractionalLogit` and the G-computation fits, and return the logistic G-computation `sandwich_parts` so the
  delta method reads a selectable vcov (`gcomp_speedups.cpp`). Blocks TODO-4.
- [ ] TODO-17: Tier 3 per-unit score matrices in C++: beta, ZOIB, hurdle NegBin (count block + zero-part logistic,
  joining the two bread pieces at `fast_hurdle_negbin.cpp:758/763` into one block-diagonal bread), ZINB, and a C++ port
  of `zero_augmented_poisson_score_contributions` (hurdle Poisson / ZIP; then delete the R version). Blocks TODO-5.
- [ ] TODO-18: The 8 ordinal models (PO, PPO, AdjCat, ContRatio, Cloglog, Cauchit, OrderedProbit, Stereotype):
  per-unit scores in (β, cutpoints[, γ]) next to each `get_*_score_cpp`; Ordinal G-computation reuses the PO scores,
  and its delta gradient moves from the R finite difference (`inference_ordinal_gcomp.R:9`) to C++. Blocks TODO-5.
- [ ] TODO-19: Robust regression (`fast_robust_regression.cpp`): return ψ(r), ψ′ and the M-estimator bread
  (X′ diag(ψ′) X / σ)⁻¹, and per-unit scores x_i ψ(r_i); used by `ContinRobustRegr` and `ContinKKRobustRegrOneLik`
  (which today falls back to the OLS HC2). Blocks TODO-5, TODO-6.
- [ ] TODO-20: Survival: the Weibull AFT per-unit score in C++ (shared by `SurvivalWeibullRegr` and
  `SurvivalKKWeibullMarginal`, replacing the R `U`); Cox returns the Lin–Wei score residuals `U` from
  `compute_robust_vcov`, and the stratified Cox export gains `cluster` / score-residual support (the strata loop
  already exists). Blocks TODO-5, TODO-6.
- [ ] TODO-21: Cluster fits: GEE returns the per-cluster score sums `sir` and `Xw` (`fast_gee.cpp`);
  `cluster_meat_robust` and `cluster_meat_gcomp` return `score_g`; conditional logit and conditional Poisson combined
  fits return per-unit scores (`fast_cpoisson_combined.cpp`). Blocks TODO-6.
- [ ] TODO-22: GH-engine per-cluster scores: store the per-group gradient in `GLMMObjective::operator()`
  (`_glmm_engine.h:228–265`), which covers Poisson, logistic, ordinal, clogit+GLMM, hurdle-Poisson GLMM and CLMM in
  one change; mirror it in the Weibull-frailty and Gaussian-LMM loops; add Clayton (log-gamma) per-pair scores
  (`fast_survival_models_optim.cpp:524`). Exclude the σ-penalty gradient, and drop the σ row when σ̂ is at the
  boundary. Return the CLMM Hessian (`fast_ordinal_clmm.cpp:353`) as its bread, and the Gaussian LMM's GLS `Xw`
  for its CR2 / CR3. Blocks TODO-11.
- [ ] TODO-23: Quantile regression in C++: the Powell kernel-density bread with the Hall–Sheather / Bofinger bandwidth
  and the subgradient scores x_i (τ − 1{r_i < 0}), for the cluster sandwich (Parente & Santos Silva 2016); parity with
  `quantreg::summary.rq(se = "ker")` for the unit-level case. Blocks TODO-12.
- [ ] TODO-24: `OrdinalKKGEE`: its fit comes from `multgee::ordLORgee`. Compute the per-cluster GEE scores and bread
  in C++ from the returned coefficients and association structure, or replace the fit with an EDI C++ ordinal GEE;
  decide in this TODO (raise a DECISION if it means replacing `multgee`). Blocks TODO-6 for this class.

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
    score tests; why `se_type` stays separate from them, design point 5.) doi:10.1093/biomet/69.1.19.
  - Boos, D. D. (1992). On generalized score tests. *The American Statistician* 46(4), 327–333. (Sandwich-based
    score test.) doi:10.1080/00031305.1992.10475921.
- Software: Lang, M. (2017). checkmate: fast argument checks for defensive R programming. *The R Journal* 9(1),
  437–445. (`set_se_and_df_types()` validation.) doi:10.32614/RJ-2017-028.
- Weak-null use of the SEs: see the references of `studentized_randomization_test_weak_null.md` (Neyman 1923/1990;
  Lin 2013; Zhao & Ding 2021; Bai, Romano & Shaikh 2022).
