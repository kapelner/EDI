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

Verify each formula against `sandwich:::meatHC` before coding (TODO-1); the parity tests pin them.

**GLMs.** The same ladder applies, using the working residuals, the IRLS weights W and the leverage of the weighted
hat matrix H = W^½ X (XᵀWX)⁻¹ XᵀW^½. This is what `sandwich::vcovHC.glm` does. For NB, θ is held at its estimate (the
`sandwich` convention); the docs say so.

**Cluster designs (KK pairs, cluster-randomized designs).**
- Use the cluster analogues on the cluster score sums: CR0, CR1 (G/(G − 1) · (n − 1)/(n − p)), CR2 (Bell–McCaffrey)
  and CR3 (≈ cluster jackknife; Mancl–DeRouen for GEE). `InferenceContinOLS` / `InferenceContinLin` already use CR2
  on cluster designs (`cluster_robust_cr2_variance()` in `R/helper_robust_sandwich.R`).
- **CR2 and CR3 need each cluster's full leverage block, not the hat diagonal.** For cluster g, take
  H_gg = X_g B X_gᵀ (for a GLM, W_g^½ X_g (XᵀWX)⁻¹ X_gᵀ W_g^½), an n_g × n_g block that includes the off-diagonal
  h_ij within the cluster. Then adjust the cluster residual vector: CR2 uses ẽ_g = (I − H_gg)^(−½) e_g and CR3 uses
  ẽ_g = (I − H_gg)⁻¹ e_g. The meat is Σ_g X_gᵀ ẽ_g ẽ_gᵀ X_g (for a GLM, X_g and e_g are the
  W^½-weighted design rows and working residuals, matching `clubSandwich`). The diagonal alone gives HC2/HC3 on clustered data, which is a different
  (and wrong) estimator. CR0 and CR1 need no leverage at all.
  - Cost: one symmetric eigendecomposition of an n_g × n_g block per cluster. For KK designs that is a 2 × 2 block
    per pair and 1 × 1 per reservoir singleton; for cluster-randomized designs n_g can be large, so the bound is
    O(Σ n_g³) and must be documented.
  - Singular I − H_gg: this happens whenever the model has a cluster-level fixed effect (pair dummies, a covariate
    constant within a pair), because H_gg then has an eigenvalue of 1. Follow Bell & McCaffrey, `clubSandwich` and
    the existing `cluster_robust_cr2_variance()`: use the Moore–Penrose inverse (square root), dropping eigenvalues
    below 1e-10 relative. Return NA (`"leverage_one"`) only when the whole block is zero, i.e. the cluster
    contributes no information. Parity test 1 pins this against `clubSandwich::vcovCR`.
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
  cluster analogue of `hc_types_supported`; `set_se_type()` and the constructor accept only supported types.
- `se_type_default` (added by TODO-10): what `se_type = NULL` resolves to, following DECISION-v1.1.0-TODO-294.

The registry is the source of truth; this table summarizes it.
`R/EDI/tests/testthat/test-inference-robust-se-properties-registry.R` pins coverage and the vocabularies, and checks
the recorded current SE live for OLS (classical), the risk difference (HC0) and Poisson (classical). When a class
gains `se_type`, update its `hc_types_supported` in the same change.

| Tier | Types offered | Classes |
|---|---|---|
| **1. Linear (exact hat matrix)** | HC0–HC5; CR0–CR3 on cluster designs | `InferenceContinOLS`, `InferenceContinLin`, `InferenceIncidRiskDiff` (LPM), `InferenceAllSimpleAverageDiff` and `InferenceAllSimpleMeanDiffPooledVar` (OLS on w alone: HC0 is the unpooled variance with n denominators, HC2 is exactly the Neyman variance, "classical" is the pooled one), `InferenceContinKKOLSOneLik` (+ its legacy IVWC sibling) |
| **2. GLM (weighted hat matrix)** | HC0–HC5; CR0–CR3 on cluster designs | `InferenceIncidLogRegr`, `InferenceIncidProbitRegr`, `InferenceIncidLogBinomial`, `InferenceIncidModifiedPoisson`, `InferenceIncidBinomialIdentityRiskDiff`, `InferenceCountPoisson`, `InferenceCountQuasiPoisson`, `InferenceCountRobustPoisson`, `InferenceCountNegBin`, `InferencePropFractionalLogit`; and through the delta method on their working fit: `InferenceIncidGCompRiskDiff`, `InferenceIncidGCompRiskRatio`, `InferencePropGCompMeanDiff` |
| **3. Likelihood / M-estimator without a hat matrix** | HC0, HC1 (the meat on per-unit scores, × n/(n − p) for HC1); CR0, CR1 on cluster designs. HC2–HC5 refused | `InferencePropBetaRegr`, `InferencePropZeroOneInflatedBetaRegr`, `InferenceCountHurdlePoisson`, `InferenceCountHurdleNegBin`, `InferenceCountZeroInflatedPoisson`, `InferenceCountZeroInflatedNegBin` (fixes its silent Poisson-only fallback), the 8 non-KK ordinal regressions (`PropOdds`, `PartialProportionalOdds`, `AdjCatLogit`, `ContRatio`, `Cloglog`, `Cauchit`, `OrderedProbit`, `StereotypeLogit`), `InferenceOrdinalGCompMeanDiff` (delta method), `InferenceContinRobustRegr` (M-estimator sandwich), `InferenceSurvivalWeibullRegr`, `InferenceSurvivalCoxPHRegr` and `InferenceSurvivalStratCoxPHRegr` (Lin–Wei robust = HC0 type) |
| **4. Cluster-level only (pair / stratum scores)** | CR0–CR3 where a GLM hat is defined, otherwise CR0, CR1 | `InferenceIncidKKGEE`, `InferencePropKKGEE`, `InferenceCountPoissonKKGEE`, `InferenceOrdinalKKGEE` (CR0 today), `InferenceIncidKKModifiedPoisson`, `InferenceIncidKKGCompRiskDiff`, `InferenceIncidKKGCompRiskRatio`, `InferenceIncidKKCondLogitOneLik`, `InferenceCountKKCondPoissonOneLik`, `InferenceCountKKHurdlePoissonOneLik`, `InferenceContinKKRobustRegrOneLik`, `InferenceSurvivalKKWeibullMarginal`; **random-effects OneLik fits (added 2026-12-02, TODO-11):** `InferenceContinKKGLMM` (CR0–CR3: the LMM has a GLS hat matrix), `InferenceIncidKKCondLogitGLMMOneLik`, `InferenceCountKKGLMM`, `InferencePropKKGLMM`, `InferenceOrdinalKKGLMM`, the 4 `InferenceOrdinalKKCLMM*`, both `InferenceSurvivalGLMMWeibullFrailty*OneLik` (CR0/CR1); **quantile regression on cluster designs (TODO-12):** `InferenceContinKKQuantileRegrOneLik`, `InferencePropKKQuantileRegrOneLik`, and `InferenceContinQuantileRegr` / `InferencePropQuantileRegr` on cluster designs (CR0/CR1, Parente & Santos Silva 2016; their HC axis stays `nid` / `ker` / `iid`) |
| **Check (TODO-1)** | decide per class | `InferenceSurvivalDepCensTransformRegr`, `InferenceSurvivalKKLWACoxPHOneLik`, `InferenceSurvivalKKStratCoxPHOneLik`, `InferenceOrdinalKKCondAdjCatLogitRegr` (stacked rows of one subject are correlated: needs a subject-cluster CR, not HC) |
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
     and, on cluster designs, `"CR0"` to `"CR3"`.
   - A type the class's tier does not support errors with the tier's reason, not a silent fallback.
   - `get_se_type()` reports the type in force, and the result/print method shows it.
   - `set_se_type(se_type)` (owner request 2026-12-02) changes it at will on an existing object, with the same
     validation as the constructor; `NULL` goes back to the registry's `se_type_default` (TODO-10). It returns
     `invisible(self)`, so calls chain. It follows the `set_likelihood_test_variance()` pattern
     (`inference_all_abstract_asymp_lik.R:180`): validate first, so a refused type leaves the object unchanged;
     do nothing if the type is unchanged; otherwise switch and invalidate what depends on the SE.
   - Defined once on the shared base, not per class. A class whose registry entry accepts no `se_type` (the "Not
     applicable" row) errors with its `hc_note`, the same as the constructor.
   - **Argument checks use checkmate, driven by the registry** (owner request 2026-12-02). The constructor and the
     setter share one private helper, so they accept and refuse exactly the same values:
     ```r
     check_se_type = function(se_type){
       # 1. vocabulary: rejects NA, non-character, length != 1 and misspellings, for every class
       checkmate::assertChoice(se_type, c("classical", EDI_HC_SE_TYPES, EDI_CR_SE_TYPES), null.ok = TRUE)
       if (is.null(se_type)) return(edi_se_type_default(class(self)[1]))
       # 2. this class on this design: the registry's accepted set
       accepted = edi_se_types_accepted(class(self)[1], private$des_obj)
       if (!se_type %in% accepted) stop(class(self)[1], " does not accept se_type = \"", se_type, "\": ",
         edi_se_type_refusal_reason(class(self)[1], se_type, private$des_obj), call. = FALSE)
       se_type
     }
     ```
     - Step 1 runs on every class, including the "Not applicable" ones, so `set_se_type(NA)` or
       `set_se_type(c("HC2", "HC3"))` fails with checkmate's message everywhere, as the shared-method argument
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
   - Add per-unit score extraction for the tier 3 likelihoods; most already have analytic scores for the score tests.
   - Compile only touched files with `EDI_UNITY=0`, per CLAUDE.md.
3. **Everything downstream uses it.** The Wald CI and p-value, the studentized bootstrap and randomization-bootstrap
   pivots, and the studentized randomization statistic (v1.1.0-TODO-289) all read the SE of the `se_type` in force.
   The randomization statistic's default SE is the same `se_type_default` (DECISION-v1.1.0-TODO-294).
4. **Degrees of freedom.** A `df_type` argument (and `set_df_type()`, validated like `set_se_type()`) picks the
   reference distribution of the Wald test and CI; its default follows the `se_type` in force
   (DECISION-v1.1.0-TODO-294):
   - **Tier 1, HC2 or CR2:** `"bell_mccaffrey"`, the Bell–McCaffrey df (Imbens & Kolesár 2016; Pustejovsky & Tipton
     2018 for CR2), the best-studied small-sample fix for one coefficient (TODO-8).
   - **Any tier, CR0 / CR1:** `"clusters"`, t(G − 1) with G the number of clusters (Cameron & Miller 2015).
   - **Tier 1, other HC types or `"classical"`:** `"residual"`, t(n − p), as today.
   - **Tiers 2–3:** `"normal"`, as today.
   - CR2 outside tier 1 (tier-2 GLM clusters, the LMM) uses Bell–McCaffrey df where its H_gg blocks exist, else
     t(G − 1).
5. **Likelihood-based tests are unchanged.** LR, score and gradient tests keep their own variance contract. The
   existing zero-augmented `set_likelihood_test_variance("robust")` stays separate and is documented as such.
   **Non-goal:** coupling `se_type` to robust LR / score / gradient tests (Kent 1982; Boos 1992). A one-parameter
   robust LR is the LR times V_model / V_robust, so coupling would make those p-values move whenever the Wald SE
   type changes. The docs say `se_type` affects only SE-based procedures (design point 3's list).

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
7. **Switching** (`set_se_type()`): on OLS, a logit GLM, a tier-3 likelihood and a KK class,
   - `set_se_type(t)` after construction gives the same SE, CI and p-values as constructing with `se_type = t`, for
     every type the class accepts;
   - switching away and back returns bit-identical results, and the second switch back reuses the cached
     per-draw SEs (no new draws, checked with a draw counter);
   - the point estimate, the raw randomization p-value and the LR test p-value are unchanged by a switch and not
     recomputed;
   - a refused type errors and leaves `get_se_type()` and every cached result as before;
   - `set_se_type(NULL)` restores `se_type_default`;
   - the constructor and the setter accept and refuse the same values (one helper), and a CR type on a
     non-cluster design is refused with its reason.
   Also add `set_se_type()` to `test-inference-args-reject-na.R` and
   `test-inference-args-reject-nonscalar-nonfinite.R`, which call every shared method with a bad argument.

## TODOs

- [ ] TODO-1: Verify the HC4/HC4m/HC5 formulas against `sandwich`, and settle the four "Check" classes (the
  registry fields exist since 2026-12-01; their notes say "Check in v1.1.0-TODO-294 TODO-1").
- [ ] TODO-2: Tier 1: the `hc_meat_cpp` engine, extracted from the Lin/KK OLS HC2 code without changing behaviour
  (golden test). `se_type` on OLS, LPM / risk difference and the two simple mean-difference classes, together with
  `set_se_type()` / `get_se_type()` on the shared base (later tiers inherit them), with the registry-driven
  checkmate validation and the new `cr_types_supported` registry field. Tests 1–3 and 7.
  (Absorbs the old plan's TODO-1 to TODO-3.)
- [ ] TODO-3: Cluster types CR0–CR3 for tier 1, built on per-cluster leverage blocks H_gg (not the diagonal).
  Generalize `cluster_robust_cr2_variance()` (OLS / Lin), which already does the block eigendecomposition and the
  pseudo-inverse, into the engine; golden test that OLS / Lin CR2 SEs and df are unchanged. Add a parity case with a
  pair-level covariate (singular I − H_gg) against `clubSandwich::vcovCR`. Old plan's TODO-4 (KK OLS pass-through)
  lands here.
- [ ] TODO-4: Tier 2: weighted-hat leverage for `edi_glm`, `se_type` on the ten GLM classes, delta-method propagation
  into the three G-computation classes. Tests 1–3.
- [ ] TODO-5: Tier 3: per-unit scores and HC0/HC1 for beta, ZOIB, hurdle, ZI (including the ZINB fix), the 8 ordinal
  models, ordinal G-computation, robust regression, Weibull and Cox. Tests 1, 3, 4.
- [ ] TODO-6: Tier 4: CR0–CR3 / CR0–CR1 for the KK GEE, marginal, G-computation, conditional and robust-regression
  classes. CR2/CR3 only where the class can supply the weighted design W^½X and its bread to form the H_gg blocks;
  the rest get CR0/CR1.
- [ ] TODO-7: Wire `se_type` into the studentized bootstrap, randomization-bootstrap and randomization statistics.
  Test 5. Then update `studentized_randomization_test_weak_null.md` §2c, moving each class from "Yes after an SE fix"
  to "Yes".
- [ ] TODO-8 (required since DECISION-v1.1.0-TODO-294; was optional): `df_type` and `set_df_type()` (design point
  4): Bell–McCaffrey df for HC2 / CR2 on tier 1 (the default there), t(G − 1) for CR0 / CR1, the existing references
  elsewhere. Parity: `clubSandwich::coef_test(..., test = "Satterthwaite")` for CR2 and Imbens & Kolesár's
  `dfadjust` (where installed) for HC2.
- [ ] TODO-9: Docs. Roxygen for `se_type` and `set_se_type()` on every class, with its tier and the refused types. A short "Which robust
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
  `merDeriv` + `sandwich` on the `lme4` equivalent, and `clubSandwich::vcovCR` for the LMM.
- [ ] TODO-12 (added 2026-12-02): Cluster-robust quantile-regression SE (Parente & Santos Silva 2016: cluster-summed
  subgradient scores, kernel-density bread) as CR0/CR1 for `InferenceContinKKQuantileRegrOneLik`,
  `InferencePropKKQuantileRegrOneLik`, and the non-KK quantile classes on cluster designs. Parity: `quantreg`'s
  cluster bootstrap (`boot.rq` with `cluster =`) within MC error. Hagemann's (2017) wild gradient bootstrap is the
  small-G alternative, kept for later.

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
  437–445. (`set_se_type()` validation.) doi:10.32614/RJ-2017-028.
- Weak-null use of the SEs: see the references of `studentized_randomization_test_weak_null.md` (Neyman 1923/1990;
  Lin 2013; Zhao & Ding 2021; Bai, Romano & Shaikh 2022).
