# Real Newcombe Intervals for `InferenceIncidKKNewcombeRiskDiff`

> **Release:** v1.1.0-TODO-303 (`../../future_release_plans/release_v1_1_0.md`; was v1.0.7-TODO-64). Owner ruling
> [DECISION-v1.0.7-TODO-64](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.0.7-TODO-64) (2026-12-04):
> implement real Newcombe intervals, keep the class name, in v1.1.0. Open:
> [DECISION-v1.0.7-TODO-64b](../../future_release_plans/PENDING_DECISIONS.md#DECISION-v1.0.7-TODO-64b).
>
> **Related:** [DECISION-v1.0.7-TODO-22](../../future_release_plans/PENDING_DECISIONS.md#DECISION-v1.0.7-TODO-22)
> (this class's Wald test is oversized at n = 50 because the small reservoir's Wald variance is biased low; option (d)
> there is this plan). The non-KK sibling `InferenceIncidNewcombeRiskDiff` (`inference_incidence_newcombe_univ.R`)
> already uses Newcombe's independent Method 10 via `newcombe_independent_ci_cpp` (`src/newcombe_speedups.cpp`).

## Why

The class (`R/EDI/R/inference_incidence_KK_newcombe_ivwc_univ.R`) estimates the risk difference from two parts:
- the matched pairs, theta_m = p10 - p01, with Wald variance (p10 + p01 - (p10 - p01)^2) / m;
- the reservoir, theta_r = pRT - pRC, with Wald variance pRT(1 - pRT)/nRT + pRC(1 - pRC)/nRC.

It pools them by inverse-variance weighting (IVWC): theta = w_m theta_m + w_r theta_r, w_j proportional to 1 / V_j,
with SE sqrt(V_m V_r / (V_m + V_r)). The name promises Newcombe's Wilson-score intervals. The ruling is to make the
method match the name. Newcombe intervals exist for each part separately: paired Method 10 (Newcombe 1998b) for the
pairs and independent Method 10 (Newcombe 1998a) for the reservoir. There is no standard way to inverse-variance
combine two Wilson-type intervals, which are asymmetric. That combination is the design question below.

## Design question: how to combine the two intervals

Each part j gives an estimate theta_j and a Newcombe interval [L_j, U_j], usually asymmetric around theta_j.

### Option A: symmetric variance from the half-width, then Wald IVWC
V_j = ((U_j - L_j) / (2 z))^2, then today's IVWC formulas unchanged.
- Simplest, and keeps the class's point-estimate and SE structure.
- Throws away the asymmetry, which is the main reason Wilson intervals cover better near 0 and 1. The final interval
  is again a symmetric Wald interval, so it would likely keep much of the small-n undercoverage.

### Option B (recommended): MOVER combination with weights from the backed-out variances
Use the method of variance estimates recovery (MOVER; Zou and Donner 2008) for a linear combination of parameters
that each have their own interval. With weights w_j fixed:
- theta = w_m theta_m + w_r theta_r
- L = theta - sqrt( sum_j w_j^2 (theta_j - L_j)^2 )
- U = theta + sqrt( sum_j w_j^2 (U_j - theta_j)^2 )

This is exactly how Newcombe's independent Method 10 combines two Wilson intervals (weights +1 and -1), so applying
it one level up is the natural extension. Weights: w_j proportional to 1 / V_j with V_j from Option A's half-width
formula. Unlike the Wald variance, the Wilson-derived V_j is never 0 when a part has all or no events, so neither
part can take all the weight just because its sample is degenerate (the Wald weights can).
- Keeps each part's asymmetry in the final interval.
- Handles the small-reservoir case (DECISION-v1.0.7-TODO-22) better than a Wald variance, because the Wilson
  interval is wide when nRT and nRC are small.
- Still treats the estimated weights as fixed (the noise in the weights is ignored), as today.
- SE for `compute_se()`: report the symmetric sqrt( sum_j w_j^2 V_j ) and document that the CI is not
  estimate +- z SE.

### Option C: invert a stratified score test
Treat the pairs and the reservoir as two strata with a common risk difference and invert a combined score statistic
(Miettinen-Nurminen / Mantel-Haenszel style). This is principled, and its test and CI are consistent by construction.
But it is not "Newcombe" (it replaces Newcombe's intervals rather than combining them), needs a constrained null fit
per delta and a root search, and is clearly more work. Record it as the fallback if Option B fails calibration.

### Option D: weights by part size instead of estimated variance
w_m proportional to m and w_r proportional to the effective reservoir size, then MOVER as in B. This removes the
weight noise DECISION-v1.0.7-TODO-22 identified, but it is not inverse-variance weighting, so the estimate is less
efficient when the parts have very different variances. Worth computing in the calibration step as a comparison
row, not as the default.

**Recommendation:** Option B. It is the closest to the class's name and to how the non-KK sibling works, it keeps
the IVWC point estimate, and it is a closed form (no root search).

## Consequences for the other procedures

- **Point estimate:** changes slightly, because the weights now come from Wilson-derived variances instead of Wald
  variances. NEWS entry.
- **p-value:** a test consistent with the CI. With B, the asymptotic p-value is the smallest alpha at which the
  MOVER interval excludes 0. This needs a 1-D root search in alpha, each step recomputing two Wilson intervals
  (cheap). The alternative, a Wald p-value from the symmetric SE, would disagree with the CI, which is the problem
  v1.0.7-TODO-21 had to fix elsewhere. Recommend the inverted p-value.
- **Bootstrap / randomization paths** (`compute_weighted_estimate_ivwc()` and the `w_info` row weights): they need
  only the point estimate. Compute the weights with the same Wilson-derived variances at the weighted proportions,
  so the observed statistic and the replicates use one estimator.
- **Edge cases:**
  - Empty reservoir, or one reservoir arm empty: use the matched part alone.
  - No pairs (m = 0): use the reservoir part alone (that is the sibling's independent Method 10).
  - Pairs with no discordant pair: paired Method 10 still gives a finite interval.
  - Both parts unusable: non-estimable, as today.

## Implementation steps (C++ first, per the numerical-machinery rule)

1. **Paired Method 10 kernel.** Add `newcombe_paired_ci_internal(n11, n10, n01, n00, alpha)` next to the independent
   one in `src/newcombe_speedups.cpp`, `EDI_CORE_ONLY`-safe, with an Rcpp wrapper `newcombe_paired_ci_cpp`. It
   includes Newcombe's phi correction for the correlation of the paired proportions.
   Test: compare against Newcombe (1998b)'s worked examples and an existing CRAN implementation (to be picked when
   implementing). Native test in `cpp_tests/` if a target fits.
2. **MOVER combination kernel.** Add `kk_newcombe_mover_combine(theta_m, L_m, U_m, theta_r, L_r, U_r, alpha)`, which
   returns the estimate, weights, SE and CI, plus the alpha-inversion p-value. Both go in C++. R only validates and
   dispatches.
3. **Rewire the class.** Point `shared_combined()` and `compute_weighted_estimate_ivwc()` at the new kernels. They
   replace `pool_estimates_ivwc()` for this class only, because the other IVWC classes keep their Wald pooling.
   Handle the edge cases above.
4. **Python binding** for both kernels, if the Python package exposes the Newcombe kernels (check
   `python/CMakeLists.txt` and the stubs), with a pytest golden against R.
5. **Docs.** Rewrite the roxygen (drop "Despite the class name, the components use Wald variances"; describe the
   parts, MOVER and the inverted p-value; cite Newcombe 1998a/b and Zou and Donner 2008). NEWS and
   `python/CHANGELOG.md` entries noting that results change.
6. **Calibration.**
   - Re-run the DECISION-v1.0.7-TODO-22 repro grid: KK14, KK21 and KK21stepwise; n = 50 and 200; null and an
     alternative; 400+ replicates on the campaign seeds.
   - Report size, coverage and interval width for B, with A and D as comparison rows, next to the current Wald
     numbers (0.105 / 0.1225 / 0.1225 size at n = 50).
   - Then refresh the class's accepted calibration rows and `calibration_study_truths.csv` if needed.
7. **Close out.** Re-measure the n = 50 rows accepted under DECISION-v1.0.7-TODO-22 (e) and tighten or prune them. If the
   excess left after MOVER matters, Option C or an Agresti-Caffo-type reservoir adjustment is the next step.

## Status

- 2026-12-12: the owner chose Option B and ruled that DECISION-v1.0.7-TODO-22 does not wait
  ([DECISION-v1.0.7-TODO-64b](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.0.7-TODO-64b);
  DECISION-v1.0.7-TODO-22 itself was ruled (e) on 2026-12-11). Steps 1-3 and 5 are done, and step 6 has a first
  small-scale run. Step 4 (Python) and the native check wait for the owner's build. Details and the null-size table are in
  v1.1.0-TODO-303's status line. Headline: n = 50 size 0.068-0.083 with MOVER vs 0.118-0.138 for the old Wald pooling;
  n = 200 0.053-0.087 vs 0.073-0.093.

## Done when

- Both kernels are in C++ with tests: the paired kernel matches the reference examples to 1e-8, and the MOVER
  kernel matches a hand computation.
- The class reports MOVER intervals and inverted p-values, and the bootstrap and randomization paths use the same
  estimator.
- The calibration rows in step 6 are recorded in this plan, and n = 50 size on all three KK designs is inside the
  fast-tier gate's band, or the owner has ruled on what to do instead.
- Roxygen, NEWS and CHANGELOG are updated, and Rd files are regenerated at the release gate.

## References

- Newcombe, R. G. (1998a). Interval estimation for the difference between independent proportions: comparison of
  eleven methods. *Statistics in Medicine* 17, 873-890.
- Newcombe, R. G. (1998b). Improved confidence intervals for the difference between binomial proportions based on
  paired data. *Statistics in Medicine* 17, 2635-2650.
- Zou, G. Y. and Donner, A. (2008). Construction of confidence limits about effect measures: a general approach.
  *Statistics in Medicine* 27, 1693-1702.
