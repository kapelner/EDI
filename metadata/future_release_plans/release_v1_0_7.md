# Release Scope: v1.0.7

> **Status: APPROVED 2026-11-25 (owner).** Follow-up release for the unfinished implementation and
> investigations moved out of v1.0.6. Entries whose implementation is complete and only await CI,
> a build, regenerated results or release verification remain in [v1.0.6](release_v1_0_6.md).
>
> **Counts at the split:** 180 unchecked TODOs, numbered 1–180.
> **Depends on:** v1.0.6. Existing owner-approved exceptions to the fixes-only rule remain in scope.

Both releases were split and renumbered on 2026-11-25 at the owner's request.
The [migration table](todo_migration_2026_11_25.csv) maps every original entry to its current release and number.
Fully qualified TODO citations use the new numbers. Unqualified TODO references in carried-over historical
notes retain their original meaning (including references inherited from v1.0.5/v1.1.0); use the migration table
for old v1.0.6 numbers. `DECISION-*` identifiers are stable historical keys and were not renamed.
Each entry has a `todo-N` link anchor and a comment recording its pre-split number.

An unresolved investigation moves even when its initial calibration screen still needs statistical
confirmation: that is not CI confirmation of an implemented fix. Partially completed entries move when
substantive work remains (for example the harness, subset-copy ZIP failure and duplication backlog);
their completed steps and evidence are preserved and must not be implemented again.

## Entry rule

A TODO belongs in v1.0.7 only if all three hold:

1. It fixes one of these:
   - wrong output;
   - a crash or a hang;
   - a false `converged = TRUE`;
   - an NA where a value is defined;
   - output that depends on call history or draw order;
   - a performance regression introduced by v1.0.5.
2. It adds no user-facing API and changes no default beyond the D2 numerical-equivalence rule. A fix that corrects
   wrong output may move results; it says so in NEWS.
3. Its fix is known, or its investigation is bounded (a named experiment with a stop condition).

Everything else stays in v1.1.0: new methods, options, capabilities, small-sample corrections (Bartlett, Firth,
bootstrap-calibrated tests), performance work that is not a v1.0.5 regression, and refactors. Calibration rows that
were accepted with a TODO ("oversized at n = 50") enter v1.0.7 only if triage finds a bug behind them.

## Gates (lighter than v1.0.5)

Run only the gates that the merged changes require.

| Gate | When | What |
|---|---|---|
| G1 build | any C++ change | User-run build. Agents compile touched files only (`EDI_UNITY=0`, see `CLAUDE.md`). |
| G2 timing | only if a kernel or a resampling loop changes, or for the GLMM warm-start regression fix (v1.0.7-TODO-5) | Quiet host (1-min load < 1.0), the affected benchmark sections only, compared with `R/benchmark/compare_benchmark_runs.R` against the v1.0.6 reports. |
| G3 parity | always | Untouched classes reproduce v1.0.6 under D2 on the parity fixtures. Touched classes: every change is listed and explained. |
| G4 results | touched classes only | Regenerate the comprehensive-test slices and the calibration fast tier for the touched classes; no full regeneration. |
| G5 CI | always | All required checks green at the release SHA; sanitizer/valgrind jobs too if C++ changed. |
| G6 docs | always | Roxygen and Rd regenerated with 0 warnings; NEWS lists every fix and every moved result. |
| G7 CRAN | always | `release.md` checklist (win-builder, mac-builder, reverse dependencies, `cran-comments.md`). |


The original [triage tables](release_v1_0_6.md#historical-triage-of-v110-todos-that-came-from-v105-approved-2026-11-10) remain in v1.0.6 as historical context.

## Implementation TODOs

Descriptions and dated progress notes are carried over from the original checklist. Historical bare TODO
numbers retain their pre-split meaning; the migration table and each entry's provenance comment identify the old number.

<a id="todo-1"></a>
<!-- pre-split-id: 1.0.6/1; 2026-11-25 -->

- [x] TODO-1 (moved 2026-11-10 from `release_v1_1_0.md → TODO-74`, owner approval of the v1.0.6 triage; originally added 2026-10-23, user decision; moved here first because
  v1.0.5 is closed; split out of `release_v1_0_5.md → TODO-128`):
  **The Bayesian jackknife depends on call history.** *(reproducibility
  fix; small numeric change)*
  - Problem: `approximate_bayesian_jackknife_distribution_beta_hat_T()`
    (`R/EDI/R/inference_all_abstract_bayesian_bootstrap.R`, the BCa
    acceleration for the Bayesian bootstrap) refits on
    `self$duplicate(make_fork_cluster = FALSE)`, so the leave-one-out refits
    inherit whatever warm-start state earlier calls left on the object.
    v1.0.5 TODO-128 fixed this for the ordinary jackknife (reused-worker
    cache keyed by operation; log-binomial workers seeded from the full-data
    fit), but that fix does not reach this path. A user's Bayesian BCa
    interval or p-value can therefore change with what ran before it.
  - Evidence (2026-10-23, installed EDI built 2026-10-22 19:33 UTC, before
    patch 14): simulated n = 100, three covariates, 100 folds; fresh object
    vs. the same object after a Bayesian bootstrap CI, a BCa bootstrap CI, a
    jackknife estimate and an LR CI, with `bayes_jack_distr_cache` cleared
    before recomputing. `InferenceCountHurdleNegBin` identical for `~1` and
    `~.`; `InferenceIncidLogBinomial` `~1` max |diff| 1.7e-13, `~.`
    **3.4e-7**. On `pte_example` the six-class harness mix with the cache
    reused was 2,166 / 2,166 identical to cold, so those data do not
    trigger it.
  - Work:
    1. Recheck with patch 14 built (it was compiling at 2026-10-23 12:20
       IDT). If converged log-binomial fits make the folds start-independent,
       the difference may vanish without an R change; record the result.
    2. If it remains: make the refits independent of prior state, mirroring
       TODO-128, e.g. seed `inf_work` from the full-data fit (`cached_mod`)
       or clear its inherited warm-start state before the loop. Check other
       classes whose Bayesian-bootstrap dispatch policy is warm.
    3. Test: the Bayesian jackknife (and the Bayesian BCa CI built from it)
       on a fresh object equals the one computed after the calls above, for
       log-binomial `~1` and `~.` (≤ 1e-8, ideally identical). Extend
       `test-log-binomial-jackknife-history-independence.R` or add a sibling.
    4. Add `bayes_jack_distr_cache` to `REUSED_RESAMPLING_CACHES` in
       `R/dev_tests/comprehensive_tests.R` and repeat the harness
       identity check (cold vs. reuse, `fork=FALSE`).
  - Default change: only where results currently depend on history (the
    fresh-object result should stay bit-identical); note in NEWS if any
    fresh-object output moves.
  - Pointers: `release_v1_0_5.md → TODO-128` (2026-10-23 note);
    `../audits/further_optimizations.md` (draw reuse).
  - 2026-12-03: on current R sources and the existing binary, 100/100 leave-one-out fits
    were finite and warm-history vs fresh differences were zero for both formulas after
    the four prior procedures above. Added the focused history and finite BCa acceleration
    regression (24 expectations passed) and enabled the Bayesian jackknife cache in the
    serial comprehensive path. The full cold/reuse harness comparison remains open.
  - Verified 2026-12-14 on installed EDI 1.0.6. The call-history regression passed for `~1` and `~.`.
    The serial `cars` incidence slice for `InferenceIncidLogBinomial` (`FixedBernoulli`, `prob_T = 0.5`,
    null effect, replicate 1, treatment-only inference under both design formulas) matched all 26 Bayesian
    bootstrap and jackknife rows with `COMPREHENSIVE_REUSE_RESAMPLING_DRAWS=0` and `=1`, including the
    full stored results, statuses, and error annotations. The broader slice reached its time limit in the
    covariate-adjusted Bayesian bootstrap.
  - Seeded public calls restore their internal caches before the harness can retain them. To exercise the
    cache restore directly, ran the BCa helpers through the same serial `safe_call()` on the 100-subject
    call-history fixture, using its fixed bootstrap distribution. The Bayesian jackknife cache survived
    only with reuse enabled. The BCa interval, BCa p-value, jackknife estimate, and jackknife-based Wald
    interval were finite and identical in both modes for `~1` and `~.` (maximum absolute difference 0).

<a id="todo-2"></a>
<!-- pre-split-id: 1.0.6/2; 2026-11-25 -->

- [x] TODO-2 (moved 2026-11-10 from `release_v1_1_0.md → TODO-157`, owner approval of the v1.0.6 triage; originally added 2026-10-25, owner decision at G4-C R4A of v1.0.5):
  **RMST randomization-bootstrap: per-draw tau, and a possible
  uncensored-only CI.** v1.0.5 refuses every
  `compute_rand_bootstrap_confidence_interval*` type for
  `InferenceSurvivalRestrictedMeanDiff` (the survival shift is a log-time
  ratio, not the RMST difference). Two follow-ups:
  - Per-draw tau: with the default horizon, each null draw recomputes tau as
    the smaller arm's maximum follow-up (~10 in R4 vs ~4 observed), so the
    studentized pivot's SE is ~1.85x too large. Hold tau at the observed
    value in every draw (fast kernel `fast_survival_stats.cpp` `rmst_tau` arg
    plus the R slow path). This also affects the rand-bootstrap p-value at
    delta = 0; measure its null rejection (5% CP rule) before and after.
    Needs a rebuild.
  - Uncensored-only CI (optional): with no censoring, the RMST difference at
    a fixed tau is the mean difference of z = min(y, tau), so the sharp null
    "z shifted by delta" is invertible. It needs its own statistic (the mean
    difference of the pre-truncated z, with no re-truncation and no tau
    recompute) and an additive transform, not the log path. Validate the
    coverage with an R4-style study before enabling. The censored case stays
    refused.
  - Pointer: `release_v1_0_5.md → G4-C batch failures, R4A`.
  - **Scope in v1.0.7:** the per-draw tau fix only. The uncensored-only CI stays in `release_v1_1_0.md → TODO-157`.
  - Verified 2026-12-03: v1.0.6 TODO-69 (`abd7e49d`) already supplies the observed horizon to both the native
    bootstrap statistic and the R refits. Both paths cap it at the shorter arm support within a draw.
    The existing horizon and native-kernel test files passed all 22 expectations on the installed build.
    On the R4 null variant (identical exponential event rates, arm-specific censoring at 4 and 10,
    n = 200, 460 paired replicates, B = 199), using the observed horizon raised percentile rejection
    from 1/460 to 27/460 and studentized rejection from 25/460 to 26/460. Both fixed-horizon exact
    95% intervals contain 0.05 (0.0390–0.0843 and 0.0373–0.0817). The matched common-censoring control
    at time 10 gave 18/460 and 17/460 under either horizon rule. All p-values were finite.

<a id="todo-3"></a>
<!-- pre-split-id: 1.0.6/3; 2026-11-25 -->

- [x] TODO-3 (moved 2026-11-10 from `release_v1_1_0.md → TODO-160`, owner approval of the v1.0.6 triage; originally added 2026-10-26, owner decision at G4-C R2 of v1.0.5: defer
  from 1.0.5): **Stereotype logit: scale-driven usability gate and silent
  covariate dropping.** Found by the v1.0.5 R2 null study
  (`todo8_stereotype_null_study.R`, 400 seeds per cell). Neither fix changes
  the n = 100, K = 5 Type-I excess (12.9%; 11.5% with 41 starts, ungated),
  which is documented as a small-sample limitation in the class roxygen.
  - (a) `stereotype_fit_is_usable()` (`inference_ordinal_stereotype_logit.R`,
    ~L290) rejects a fit when the unscaled `rcond(information_free)` <=
    sqrt(eps). That measures covariate scale, not ill-conditioning (scaled
    rcond of rejected vs kept fits 0.021 vs 0.025); 30-38% of fits come out
    non-estimable, and at n = 50 the gate flatters the result (rejected seeds
    13.3%, kept 4.6%, ungated 5.8%). Fix: scale the information matrix (e.g.
    to a correlation-scale D^-1/2 I D^-1/2) before the rcond test.
  - (b) The QR column-dropping fallback silently drops covariate x1 in 33/248
    (n = 100) and 27/280 (n = 50) results, leaving a treatment-only model
    whose LR is non-regular at the null. Fix: warn, or refuse the fit,
    instead of dropping silently.
  - Acceptance: rerun R2 (both cells); report the non-estimable rate and the
    Type-I error with and without the gate; no silent column drops.
  - Pointer: `release_v1_0_5.md → G4-C R2`.
  - 2026-12-03: the information check now uses the correlation scale. A fixture verifies that it accepts
    a positive-definite matrix with widely different diagonal scales and still refuses near-collinearity.
    The existing hardened walk warns for model-reducing drops beyond the QR rank set, and the class
    refuses a treatment-only fallback for three or more categories with an explicit reason.
    R2 refits used seeds 1001–1400 in both cells, with the old raw gate, the new scaled gate and with
    the condition-number threshold disabled while keeping the positive-definiteness guard. All
    three variants gave the same counts. At n = 50, K = 3, all 400 estimates and p-values were
    finite and 29 rejected (7.25%; exact 95% interval 4.91–10.25%). At n = 100, K = 5, six estimates
    were refused with `stereotype_treatment_only_fit_not_identified`, one other LR p-value was
    unavailable, and 45/393 rejected (11.45%; exact interval 8.48–15.02%). Every returned estimate
    retained x1. The documented small-sample LR limitation remains. Five targeted test files
    passed 73 expectations under guarded source loading using the existing native library.

<a id="todo-4"></a>
<!-- pre-split-id: 1.0.6/5; 2026-11-25 -->

- [x] TODO-4 (moved 2026-11-10 from `release_v1_1_0.md → TODO-165`, owner approval of the v1.0.6 triage; originally added 2026-11-08, owner; follow-up of v1.0.5 TODO-190; v1.1.0-TODO-178 folded in 2026-12-04, owner confirmation): **`InferenceIncidLogBinomial`: tighten the full-data fit when a subject sits at fitted probability exp(X b) = 1.**
  - Found by: the v1.0.5 TODO-190 agent (2026-11-08). In 4 of 1600 calibration fits (all n = 50, `~.`), the C++ fit (`src/fast_log_binomial_regression.cpp`, TODO-128 active-set / KKT gate) stops with the nuisance score off zero: rep 31 at prob_T 0.5 has x2 score 0.037, and Nelder-Mead reaches the same log-likelihood at x2 = 0.46476 vs the kernel's 0.46442. The KKT check in `edi_log_binomial_kkt_terms()` then rejects the null fit near the estimate, the gradient p-value there is `NA`, gradient CI inversion cannot start, and v1.0.5 substitutes the LR interval (with the `edi_lik_ci_lik_ratio_fallback` warning).
  - Related: the same KKT gate also passed a non-optimal warm-started null fit where the binding set changes (v1.0.5 TODO-181 leftover, worked around by a cold refit in `fit_null`).
  - Fix: tighten boundary convergence in the kernel with a KKT score check along the binding face, verified per translation unit.
  - Completion criterion (owner approved 2026-12-14): the full-data KKT score residual is at most `1e-6` at boundary MLEs on the v1.0.5-TODO-190 study grid (200 reps x n 50 / 200 x prob_T 0.5 / 0.2 x `~1` / `~.`), and the four original substitution fixtures produce gradient intervals. The remaining gradient endpoint case is tracked in [v1.0.7-TODO-7](#todo-7).
  - 2026-12-01 (agent, v1.0.7-TODO-10 triage): v1.1.0-TODO-178's remaining score excess comes from these boundary fits. In fast-tier run 43312471393 (`~.`, a NA Wald marking a boundary MLE), score size is 0.17-0.19 at boundary fits and 0.04-0.06 at interior fits at n = 50, and 0.10 vs 0.04-0.05 at n = 200. By the triage rule it is placed with this TODO; recheck the TODO-178 cells once this fix lands.
  - **Folded in 2026-12-04 from v1.1.0-TODO-178** (owner confirmed the v1.0.7-TODO-10 triage placement): `InferenceIncidLogBinomial` score / gradient / LR miscalibrated at prob_T = 0.2, n = 50. Its original entry, kept as written:
    - Why: accepted rows score ~. size 0.255, gradient ~. coverage 0.88, lik_ratio ~. coverage 0.895, n = 50 prob_T 0.2; unequal allocation prob_T = 0.2 (about 10 treated at n = 50), shrinking with n (the n = 200 cell passes); 2026-11-06 run (before the v1.0.5 TODO-181 KKT boundary score). Re-run 2026-11-10 (installed build with the KKT score, 1000 reps, n = 50): score ~. size 0.106 / coverage 0.906 at prob_T 0.2 and 0.087 / 0.918 at prob_T 0.5 (still above nominal; size row tightened 0.255 -> 0.13); gradient and LR are now nominal (0.053-0.060), and their 3 coverage rows were pruned; `~1` score 0.071 at prob_T 0.2 (passes). What is left is the score test at n = 50. Documented in the class's roxygen ("Small samples") for now.
    - Investigate first: re-run on the build with the KKT score (v1.0.5 TODO-181); share of fits at exp(Xb) = 1; overlap with v1.0.5 TODO-179 (Wald) and v1.0.7 TODO-4 (boundary full fit; was v1.1 TODO-165). Since 2026-11-09 the Wald test is NA at boundary MLEs (v1.0.5 TODO-179; leftovers in TODO-189), and LR CIs there no longer fall back to Wald for lack of a feasible null start.
    - Fix (candidates): likely covered by v1.0.7 TODO-4 / v1.0.5 TODO-181; otherwise a boundary-aware reference distribution.
    - Done when: the cell passes the fast-tier gate at nominal and its accepted rows (reason starting `v1.1 TODO-178`) in `R/dev_tests/calibration/calibration_fast_tier_accepted.csv` are pruned; or, if it is an inherent property, the owner rules so and the rows stay with a reason saying why.
    - **Triage 2026-11-10:** `release_v1_0_7.md → TODO-10` checks this first; a bug found there moves the fix to v1.0.6, otherwise it stays here.
    - **Triage 2026-12-01 (agent, v1.0.7-TODO-10):** **the excess is the boundary (exp(X b) = 1) fits.** This class returns a Wald NA exactly at boundary MLEs, so a NA Wald in a rep marks a boundary fit. Split by that marker (same run, `~.`, n = 50, prob_T 0.2 / 0.5): boundary share 37% / 35%, score size 0.192 / 0.168 at boundary fits and 0.057 / 0.043 at interior fits. At n = 200: boundary share 31% / 31%, score size 0.105 / 0.104 at boundary and 0.036 / 0.052 interior. LR (0.08-0.10 at boundary vs 0.03-0.05 interior) and gradient follow the same split. Source: fast-tier run 43312471393 (2026-11-12, 1000 null reps per cell); sizes are given as n = 50 -> n = 200. SE ratio = RMS of (CI half-width / 1.96) over sd(estimate), using the class's own CI for that test. Placement: per the triage table's rule ("if it is the exp(Xb) = 1 fits, it goes with 165"), the score part goes with v1.0.7-TODO-4 (was v1.1.0-TODO-165), where a pointer has been added. This entry stays here until the owner confirms the move.
    - **2026-11-16:** the full calibration study (campaign 2026-11-15-e36c7710) also fails it on Blocking and SeqOneByOneSPBR (score size 0.148-0.153, prob_T 0.2, n = 50). Accepted rows added to `R/dev_tests/calibration/calibration_study_accepted.csv`. The n = 1000 excess is a separate item: `release_v1_0_7.md` TODO-23.
    - Status 2026-12-02 (Claude, v1.1.0-TODO-5 step 1): not resolved or advanced. Step 1 (`expanded_estimate_report.md` TODO-2..5, `estimate_type`) concerns point-estimate bias corrections, changes no test, and wrote no code (gated on [DECISION-v1.1.0-TODO-5a](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-5a)). The corrections-track item that could reach these score / LR / gradient rows is v1.1.0-TODO-5 step 3 (Cordeiro-Ferrari score, Lemonte gradient and Bartlett LR corrections), though the 2026-12-01 triage traces this excess to boundary fits, which those expansions do not cover.
  - Done when (added with the fold-in): besides the criterion above, rerun the former v1.1.0-TODO-178 cells (score `~.`, n = 50 and 200, prob_T 0.2 and 0.5) and prune the 7 accepted rows whose reason starts `v1.0.7-TODO-4 (was v1.1.0-TODO-178)` (2 in `calibration_fast_tier_accepted.csv`, 5 in `calibration_study_accepted.csv`) once they pass; any interior-fit excess left over goes back to v1.1.0 (corrections track, v1.1.0-TODO-5 step 3). The n = 1000 excess stays with v1.0.7-TODO-23.
  - Status 2026-12-03 (agent): kernel fix written; it needs the owner's build, and the score criterion is not met yet.
    - **Cause, found on rep 31 @ 0.5:** the MLE holds two y = 1 rows on the bound (multipliers 1.004 and 0.037; the
      0.037 is the "x2 score" above). The kernel held only one. The second row sat 3.5e-4 inside the bound, where
      the observed-Newton check scaled its decrement by t (2 - t) ~ 0 for a step that row blocks, and glm's
      deviance tolerance (6e-5 in log-likelihood at n = 50) accepted the point 1.3e-5 short. Rep 81 was the
      same tolerance acceptance with one bound row, and rep 30 is a degenerate vertex: four bound rows of rank 2.
    - **Changes:** `R/EDI/src/fast_log_binomial_regression.cpp`:
      (1) `observed_newton_confirms_convergence()` skips the decrement test when a not-yet-held row blocks the
      step (`t_feasible < 1`) or when rows are held (`at_bound`, passed from the KKT gate), so such points must
      pass the increment test. Interior points are unaffected.
      (2) In observed-Newton mode, a blocked step starts its line search just short of the blocking row's bound,
      so that row is held from the next iteration on.
      (3) `observed_newton_step()`'s `t_feasible` ignores rows already within `kActiveMargin`, since they are
      held and their leftover increment is rounding. A first version without (3) hung on rep 43 @ 0.2 (zero
      step, infinite halving), so the line search also guards `step > 0`.
      `R/EDI/R/inference_incidence_log_binomial.R`: the KKT multiplier fit in `edi_binomial_bound_kkt_core()` is
      now true NNLS (new `edi_nnls_lawson_hanson()`). The old loop failed on linearly dependent bound rows
      (rep 30).
    - **Grid (kernel swap via `Rcpp::sourceCpp`, under `load_all(compile = FALSE)`):** the full TODO-190 grid of
      200 reps x n 50 / 200 x prob_T 0.5 / 0.2 x `~1` / `~.` (1,600 fits). **No LR substitution fires (was 4).**
      Every interior fit is bit-identical to the old kernel. The new full-data log-likelihood is never lower than
      the old one and is higher in 116 boundary fits. All fits converge, and 2 reps are non-estimable under both
      kernels. The four former reps give genuine gradient intervals.
    - **Not met:** "nuisance score 0 to 1e-6 at boundary MLEs". The largest KKT residual |s - X_A' lambda| at
      boundary fits is 1.9e-4 to 4.0e-4 (n = 50) and 5.6e-4 to 7.9e-4 (n = 200); the 90th percentile is 7e-5 to
      3.8e-4. Those numbers follow from the kernel's relative tolerance (default `tol = 1e-6`, accepting a step of
      10 tol). Reaching 1e-6 would need a tighter tolerance on the boundary branch (e.g. `tol^2`-scale steps after
      the active set settles), which was not tried in this pass.
    - **Tests:** with the swap, 29 binomial test files pass unchanged. `test-log-binomial-gradient-ci-lik-ratio-substitution-warning.R`
      now detects the fix: its three tests that need a substitution to fire skip on a fixed binary, and a new test
      checks that the four reps invert the gradient test themselves. On the installed binary the file still
      passes 22 / skips 1. `test-log-binomial-wald-na-at-boundary-mle.R` fails 1 expectation on the installed
      build and under `load_all` with the old kernel, so that failure is not from this change (filed as
      v1.0.7-TODO-228).
    - **Left:** owner build, then rerun the grid natively. Then the score-residual tightening, the former
      v1.1.0-TODO-178 calibration cells, and pruning the 7 accepted rows. The LR substitution in
      `compute_gradient_confidence_interval_impl()` stays as a safety net; the grid never triggers it.
  - Verified 2026-12-06: all four historical fixtures invert the gradient test on the rebuilt EDI.
    The targeted file passed 19 assertions and skipped three scenarios that require the old behavior.
    The native grid and calibration checks remain open.
  - Checked 2026-12-07 (agent): same result on an `EDI_UNITY=0` build of 3b40f987
    (`test-log-binomial-gradient-ci-lik-ratio-substitution-warning.R` 19 pass / 3 skip). Not done here: the native
    TODO-190 grid (its script is not in the repository), the score-residual tightening, the former v1.1.0-TODO-178
    cells and the 7 accepted rows.
  - Verified 2026-12-14 with a separately compiled log-binomial translation unit (`EDI_UNITY=0`) loaded over
    installed EDI. The full-data log-binomial kernel now checks the score along the binding face before
    reporting convergence. On the 1,600-fit grid, all 294 public boundary fits had a nonnegative KKT
    certificate with maximum residual `9.04e-7`. The raw kernel had the same convergence count as the
    installed baseline, and the coefficients of interior fits agreed within `1.02e-10`.
    The four historical gradient interval fixtures and the constrained-MLE reference passed.
  - The public grid had two non-estimable fits from the same no-events arm. The one pre-existing gradient-to-LR
    substitution in rep 140 is documented in [v1.0.7-TODO-7](#todo-7), part (d).
  - In 1,000 fast-tier null replicates per cell, the adjusted score test rejected `46/965` and `49/996`
    at `n = 50` and `38/1000` and `55/1000` at `n = 200` (`prob_T = 0.2` and `0.5`, respectively).
    The accepted `n = 50`, `prob_T = 0.2` score interval covered in `911/954` finite intervals.
    Both accepted metrics passed the nominal fast-tier tests. The five corresponding calibration-study
    size cells (`n = 50`, `prob_T = 0.2`, 1,000 null replicates per design) were below the study's `0.10`
    size gate. Rejections over finite p-values were `77/953` for Bernoulli, `82/967` for Blocking,
    `81/968` for SPBR, `76/971` for Optimal, and `81/969` for iBCRD. Removed the seven accepted rows.

<a id="todo-5"></a>
<!-- pre-split-id: 1.0.6/6; 2026-11-25 -->

- [x] TODO-5 (moved 2026-11-10 from `release_v1_1_0.md → TODO-167`, owner approval of the v1.0.6 triage; originally added 2026-11-09, owner; found by the v1.0.5 TODO-62 benchmark regression check): **GLMM / CLMM kernels run the full log-sigma multistart even when given `warm_start_params`.**
  - Why: v1.0.5 TODO-31 (e706c6f6) made `fast_logistic_glmm_cpp` (`src/fast_logistic_glmm.cpp` ~L521-565) and `fast_ordinal_clmm_cpp` (`src/fast_ordinal_clmm.cpp` ~L107-144) screen 5 log-sigma starts, and `fast_poisson_glmm_cpp` (`src/fast_poisson_glmm.cpp` ~L414-472) 5 sigma starts x 2 beta starts, keeping the best objective. The screening also runs when the caller passes a warm start, so warm starts save nothing: on the benchmark pairs fixture, warm-started at the optimum, logistic 46 ms vs 47 ms cold, CLMM 88 ms vs 79 ms cold (2026-11-09 probe, installed EDI). Bootstrap, randomization and CI-search refits that warm-start therefore pay about 5x per refit.
  - Fix: when `warm_start_params` is supplied (and finite, length-checked), start from it alone, optionally plus one cold start, and keep the better objective; keep the full screen for cold fits. Verify per file (no full build).
  - Done when: warm-started refits at the optimum cost about one single-start fit; cold-fit results unchanged bit for bit; resampling results unchanged or with the change explained (a warm start can land in a different mode than the screen, so check on the TODO-31 sigma-collapse datasets).
  - 2026-12-03: source shortcut for a supplied stationary interior start. Logistic and Poisson use
    the free gradient or the Newton-decrement rule. CLMM uses the projected-gradient acceptance
    threshold inside the variance bounds and starts directly on the requested quadrature rule.
    Boundary and nonstationary starts still run the variance screen. The installed-library baseline
    on a 200-row paired fixture (seed 1203, eight interleaved repeats) was 31/24 ms for logistic,
    57/16 ms for Poisson, and 77/57 ms for CLMM (cold/warm). Source diff checks passed.
    Pending native verification: repeat the timings, check cold result identity, and compare the
    sigma-collapse and resampling fixtures before closing.
  - Status 2026-12-03 (agent): verified natively on the owner's 20:03 build, which contains commit `9b32ece7`.
    On the same 200-row paired fixture, a warm start at the cold optimum now takes 1 iteration in all three kernels
    (cold fits take 13 logistic, 9 Poisson and 21 CLMM iterations). Median times on a loaded 2-core run were
    72/21 ms (logistic), 112/14 ms (Poisson) and 178/13 ms (CLMM), cold/warm. Warm and cold parameters agree to
    6e-5 (logistic), 1e-5 (Poisson) and exactly (CLMM). Cold fits are unchanged bit for bit by construction:
    the shortcut is reached only when `warm_start_params` is supplied, and the cold branch is textually unchanged.
    Resampling is unchanged. A bootstrap or randomization parent's fit is not stationary on a redrawn data set,
    so those refits still run the screen. The sigma-collapse and resampling reference files pass on the build:
    logistic glmer / cold-start collapse (14), CLMM ordinal-agreement / sigma collapse (38), CLMM Newton
    retry (9), count joint optimum / Newton sigma collapse (11), count randomization refit (13) and shared
    weighted bootstrap (14). The new test
    `R/dev_tests/testthat_bulk/test-glmm-clmm-warm-start-at-optimum-skips-variance-screen.R` checks the
    one-iteration acceptance for all three kernels, and checks that a nonstationary warm start still screens
    and reaches the cold optimum (21 expectations pass). G2 timing still runs at release time.

<a id="todo-6"></a>
<!-- pre-split-id: 1.0.6/7; 2026-11-25 -->

- [x] TODO-6 (moved 2026-11-10 from `release_v1_1_0.md → TODO-169`, owner approval of the v1.0.6 triage; originally added 2026-11-09, owner; found computing the v1.2.0 TODO-36 calibration-study truths): **`InferenceIncidModifiedPoisson` with `~1` returns NA at large n.**
  - Why: on the study's incidence generator (5 covariates, beta_T at the n = 200 power50 effect, `DesignFixedBernoulli`, prob_T 0.5, seed 4242) `compute_estimate()` gives 0.249 / 0.257 / 0.256 at n = 200 / 2000 / 5000, then NA at n = 10000 and 20000 with non-estimable reason `model_fit_unavailable`: no error, no warning. `~.` on the same data is fine at n = 20000 (0.206). In `calibrate_study_truths.R` (8 fits of n = 20000 per cell) `~1` failed in 9 of 12 cells, so those power cells have no true value and their non-null coverage goes untested.
  - Investigate first: which fit step reports `model_fit_unavailable` above ~10^4 rows for the treatment-only model (an iteration cap, a convergence tolerance that does not scale with n, or a sandwich-variance step); whether `InferenceIncidKKModifiedPoisson` shares it.
  - Done when: `~1` returns a finite estimate at n = 10000 / 20000 / 50000 on that generator, agreeing with `glm(..., family = poisson)` plus sandwich SEs to 1e-6; a regression test at n = 20000; the truths re-run with the ModifiedPoisson `~1` cells usable.
  - 2026-11-28 (agent): root-caused; already fixed by the Poisson kernel's v1.0.6-TODO-118 change (2026-11-20), no new code. Cause: the IRLS loop in `fast_poisson_internal()` (`fast_poisson_regression.cpp`) leaves through its step-size rule (|step| < 1e-8) while |score| is still about |X'WX step|, which grows with n (1e-5 to 9e-5 at n = 20000). The old rule `converged = (|score| < 1e-8)` therefore called a correct fit unconverged, `edi_reasonable_glm_coefficients()` rejected it, and `generate_mod()` cached `modified_poisson_fit_unavailable` without a warning. It was not an iteration cap or the sandwich step. The v1.0.6-TODO-118 Newton-decrement fallback now classes these fits as converged. Evidence: on the exact `calibrate_study_truths.R` seeds (12 incidence cells x 8 fits, n = 20000, `~1`), 43 of 96 fits have |score| >= 1e-8 and so would have failed the old rule. The per-cell counts match the 2026-11-09 CSV's `k_ok` exactly (e.g. 50/power50/0.5: 6 of 8 fail, k_ok = 2). Under the current `EDI.so` all 96 are finite. At n = 10000 / 20000 / 50000 the estimate matches `glm(poisson)` within 7e-12 / 6e-9 / 6e-9. `InferenceIncidKKModifiedPoisson` does not share the NA: its `fit_modified_poisson()` never checks `converged`. Regression test: `R/dev_tests/testthat_bulk/test-incid-modified-poisson-treatment-only-large-n-converged-fit.R` (n = 20000, in the stalled regime, checks the estimate, the HC0 sandwich SE and the Wald CI against glm to 1e-6; 0.7 s). Still open: re-run `calibrate_study_truths.R --only InferenceIncidModifiedPoisson` on the installed EDI (needs a build that includes v1.0.6-TODO-118) and commit the CSV. Tick this item after that run.
  - Done 2026-11-29: `calibrate_study_truths.R --only InferenceIncidModifiedPoisson` re-run on the installed EDI. All 24
    ModifiedPoisson rows now have `k_ok` = 8 of 8 (the 12 `~1` rows had 2 to 7); `~.` truths are unchanged, `~1` truths
    move by at most 0.011; the other 1,512 rows are identical. The first attempt exposed a script bug: with `--only`,
    jobs for response types with no matching class failed in `fit_job()`, and the error objects from `mclapply`
    corrupted the merged rows, so every ModifiedPoisson truth came back NA. Fixed in `calibrate_study_truths.R` (those
    jobs are dropped before the fits).

<a id="todo-7"></a>
<!-- pre-split-id: 1.0.6/9; 2026-11-25 -->

- [x] TODO-7 (moved 2026-11-10 from `release_v1_1_0.md → TODO-189`, owner approval of the v1.0.6 triage; originally added 2026-11-09, owner; follow-up of v1.0.5 TODO-179): **Boundary MLEs of the constrained binomial classes: what is left after Wald became NA for `InferenceIncidLogBinomial`.**
  - Done in v1.0.5 TODO-179 (2026-11-09, the "make Wald NA at the boundary (with LR suggested)" idea): `InferenceIncidLogBinomial` returns NA for the Wald p-value and CI when the full-data MLE has a linear predictor within 1e-8 + 1e-6 of 0, with warning class `edi_wald_mle_boundary_unavailable` and `procedure_failure_reason[["wald"]]`; `fit_null` got a strictly feasible last-resort start, so the LR interval at those fits no longer falls back to Wald (526 -> 75 of 1000 at n = 50). Study cell (Bernoulli, `~.`, p = 5, 1000 null reps): Wald NA in 68% (n = 50) / 66% (n = 200) of reps; Wald size over the rest 0.041 / 0.047, coverage 0.959 / 0.953.
  - (a) LR is still oversized at boundary MLEs: size 0.085 (n = 50) / 0.078 (n = 200) in boundary reps vs 0.048 / 0.044 interior; LR coverage 0.924 / 0.934. Candidates: parametric-bootstrap-calibrated LR (`compute_lik_ratio_bootstrap_*`, already supported) as the recommended boundary procedure, or a chi-bar-squared reference.
  - (b) 75 of 1000 LR CIs at n = 50 (7 at n = 200) still fall back to Wald: one null refit at a single delta fails (non-converged) while neighbouring deltas succeed. Overlaps TODO-165 (kernel boundary convergence). Either fix the kernel or let the root search step past one failed refit; and decide whether a Wald fallback under the LR label should itself be NA at a boundary MLE.
  - (c) `InferenceIncidBinomialIdentityRiskDiff` (identity link, bounds at mu = 0 and 1, same TODO-128 warning and `edi_binomial_bound_kkt_core()`) was NOT changed: its Wald path is the generic `StandardModelCache` one, and the identity-link boundary needs its own decision (two-sided bounds; `~1` boundary is a 0% or 100% arm, where the SE is already 0). Measure its boundary share and Wald size in the study cell first. `InferenceIncidRiskDiff` (unpooled Wald, v1.1 TODO-179) does not have this boundary.
  - (d) Gradient interval at a change in the binding constraints (owner moved this from [v1.0.7-TODO-4](#todo-4) on
    2026-12-14). Reproduce with the v1.0.5-TODO-190 fixture in
    `test-log-binomial-gradient-ci-lik-ratio-substitution-warning.R`, using `n = 50`, `prob_T = 0.5`, rep 140,
    and `~.`. The full-data KKT residual was `3.73e-10`. A nearby-start retry recovered the null fit at
    `delta ≈ 0.002299`, and the gradient p-value still dropped from about `0.08457` to `0.04167` across the
    active-set change. Under [DECISION-v1.1.0-TODO-311h](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-311h), a
    collapsed deterministic bracket must supply an endpoint with a finite p-value within `1e-3` of alpha.
    If a jump leaves the upper endpoint outside that tolerance, gradient inversion reports it unavailable.
    Log-binomial inference returns the classed LR substitution when LR inversion produces finite bounds.
    The rep 140 regression checks the warning and the LR profile statistic at both substituted bounds.
    The smooth rep 2 fixture checks that the gradient p-values at both returned bounds are within `1e-3` of alpha.
  - Accepted rows (2026-11-12): the 2 `InferenceIncidLogBinomial` score `~.` n = 50 prob_T 0.5 rows (size 0.09, coverage 0.915; boundary MLEs) that cited a bare `TODO-179` now cite this TODO.
  - Done when: (b) and (c) are each fixed or ruled honest by the owner, the LogBinomial / BinomialIdentity accepted calibration rows say which, and part (d) has a documented and tested inversion rule. Part (a) closes under v1.0.7-TODO-13 / v1.1.0-TODO-189.
  - **Scope in v1.0.7:** parts (b), (c), and (d). Part (a) is triaged in v1.0.7-TODO-13. Its fix, if any, stays in v1.1.0-TODO-189.
  - 2026-12-03: the native LR root search now tries quarter points when the midpoint refit fails, keeping
    the bracket from successful fits. The quadratic-profile regression returns NA bounds on the old build;
    native verification on the new source remains.
    The installed-build probe used 400 Bernoulli null replicates each at n = 50 and n = 200, with five
    Gaussian covariates, logistic probabilities, and identical data across models. For adjusted identity
    fits, 358 and 321 had fitted probabilities on the boundary (margin 1e-8 + 1e-6). Adjusted Wald
    rejected 49/358 and 23/321 at the boundary, versus 3/42 and 2/79 in the interior. Unadjusted
    fits had no boundaries and rejected 17/400 and 22/400. Adjusted log-binomial LR returned
    warned Wald fallback intervals in 64/321 and 3/270 boundary fits, even though Wald p-values were NA.
  - Decided 2026-12-06 (owner): (b) withhold the LR interval (NA, reason) instead of the Wald fallback at a boundary
    MLE; see [DECISION-v1.0.7-TODO-7a](COMPLETED_DECISIONS.md#DECISION-v1.0.7-TODO-7a).
  - Decided 2026-12-06 (owner): (c) NA at a boundary MLE, covered by DECISION-v1.1.0-TODO-294l and folded into the HC
    plan; see [DECISION-v1.0.7-TODO-7b](COMPLETED_DECISIONS.md#DECISION-v1.0.7-TODO-7b).
  - Checked 2026-12-07 (agent), `EDI_UNITY=0` build of 3b40f987: both rulings are in the code (LR interval NA with
    reason `lik_ratio_ci_inversion_failed_at_boundary_mle`; identity Wald NA at a boundary MLE with covariates) and
    their tests pass: `test-log-binomial-lr-ci-no-wald-fallback-at-boundary-mle.R` 21,
    `test-binomial-identity-own-wald-na-at-boundary-mle.R` 46, `test-binomial-identity-wald-sandwich-na-at-boundary-mle.R`
    93, `test-log-binomial-boundary-mle-warning.R` 25, `test-binomial-identity-lik-ratio-ci-root-finding-failure-fallback-reference.R`
    7. `test-log-binomial-wald-na-at-boundary-mle.R` still fails 1 expectation (v1.0.7-TODO-228). Left: the
    accepted calibration rows must say which ruling covers them (done-when).
  - Verified 2026-12-14. The log-binomial LR boundary refusal, identity-binomial Wald boundary refusals,
    likelihood-ratio inversion references, and both gradient interval cases passed their focused tests.
    The adjusted identity-binomial Wald fast-tier cell (`n = 50`, `prob_T = 0.2`) rejected `29/600` finite
    p-values and covered `571/600` finite intervals over 1,000 null replicates. Both nominal checks passed and
    the two adjusted fast-tier exceptions were removed. The adjusted Wald study rows record the boundary
    ruling and retain their existing v1.1.0-TODO-175 follow-up.
    The adjusted log-binomial score fast-tier cell (`n = 50`, `prob_T = 0.5`) rejected `49/996` finite p-values
    and covered `946/993` finite intervals over 1,000 null replicates. Both nominal checks passed and the two
    historical score exceptions for this TODO were removed.

<a id="todo-8"></a>
<!-- pre-split-id: 1.0.6/10; 2026-11-25 -->

- [x] TODO-8 (moved 2026-11-10 from `release_v1_1_0.md → TODO-190`, owner approval of the v1.0.6 triage; originally added 2026-11-09, owner; found by bulk CI run 42638595069): **`fast_clogit_plus_glmm_cpp()` stops short of a zero random-intercept variance and still reports `converged = TRUE`.**
  - Found by: `R/dev_tests/testthat_bulk/test-prop-kk-glmm-weighted-refit-reference.R`, failing since the v1.0.5 pair-grouping fix (`b1e96231`, TODO-173), which made the kernel fit one random intercept per matched pair instead of one per row. On that test's `InferencePropKKGLMM` fixture (n = 80, KK14, proportion response, `~ x1 + x2`) with block bootstrap weights, the weighted optimum is at sigma = 0: a weighted `glm()` gives beta_T 0.07979 (negative log-likelihood 93.2709), and `glmmTMB` (Laplace) and `lme4::glmer(nAGQ = 20)` agree, both flagging a singular fit. EDI's L-BFGS (`optimize_fixed_likelihood()`, `optimization_alg = "lbfgs"`, `max_abs_log_sigma = 8`) stops after 11 iterations at log sigma = -3.81 with negative log-likelihood 93.2794 and gradient norm 0.22, yet reports `converged = TRUE`, giving 0.08168 (2.4% off). The unweighted fit on the same data agrees with `glmer` to 0.2% (0.11855 vs 0.11878).
  - Interim: the test's tolerance was loosened from 1e-3 to 0.03 (2026-11-09), with a comment pointing here.
  - Investigate first: why `converged` is TRUE at gradient norm 0.22 (a function-change stop that fires on the flat log-sigma direction?); whether other kernels that share `optimize_fixed_likelihood()` with a log-variance parameter (continuous/count KK GLMM, the GLMM Weibull frailty classes) stop short the same way near sigma = 0.
  - Fix (candidates): gate `converged` on the gradient norm; when log sigma runs toward `-max_abs_log_sigma`, refit with sigma fixed at 0 (the plain GLM) and keep the better likelihood; or profile sigma out at the boundary.
  - Done when: on that fixture the weighted estimate matches the weighted `glm()` / `glmer(nAGQ = 20)` value to 1e-4 relative, `converged` is FALSE whenever the gradient norm is above tolerance, and the test's tolerance is back at 1e-3.
  - Note (coordinator 2026-11-21): the rand warm-start chaining study found `InferencePropKKGLMM` fits depend on the
    start by up to 1e-2 (base-start worker 0.39643 vs observed 0.39727 on the original data); same symptom. The
    v1.0.6-TODO-117 / v1.0.6-TODO-118 shared convergence rule (`_helper_functions_core.h`, owner build pending) may already gate
    `converged` here; re-check this fixture after the build.
  - Status 2026-12-03 (agent): re-checked on the owner's 20:03 build; fixed by the shared v1.0.6-TODO-117 /
    v1.0.6-TODO-118 convergence rule, with no new code. On the test fixture the weighted kernel fit now runs
    14 iterations to log sigma -4.80, with gradient norm 2.2e-3, almost all of it along the flat log-sigma
    direction at the sigma = 0 boundary. It gives beta_T 0.216823, against 0.216826 from a weighted `glm()`
    (rel. 1.3e-5) and 0.216826 from `glmmTMB` (rel. 1.3e-5). The fixture's reference value moved from 0.0798
    to 0.2168 after later grouping changes. The weighted optimum is still at sigma about 0. On "`converged` is
    FALSE whenever the gradient norm is above tolerance": the kernels now use the shared rule (raw gradient
    <= eps_g, or the Newton decrement within tolerance). This fit reports TRUE at a point that matches the
    `glm()` optimum, so the flag is not a false convergence. That it passed by the decrement rule is inferred
    from the gradient size, not traced. The 0.22-gradient early stop no longer occurs.
    `test-prop-kk-glmm-weighted-refit-reference.R` is back at tolerance 1e-3, and all 6 expectations pass.

<a id="todo-9"></a>
<!-- pre-split-id: 1.0.6/11; 2026-11-25 -->

- [x] TODO-9 (moved 2026-11-10 from `release_v1_1_0.md → TODO-192`, owner approval of the v1.0.6 triage; originally added 2026-11-10, owner; from v1.0.5 TODO-1's closing, `finished_features/v1_0_5/reusable_bootstrap.md` TODO-6): **Realistic proportion data for `tune_EDI_for_this_machine()`.**
  - Problem: the tuner's proportion fixture is noiseless. `inference_migration_complete_design()` (`local_machine_tuning_synthetic_fixtures.R`) sets `y = pmin(0.95, pmax(0.05, plogis(linpred)))` with no noise and no exact 0s or 1s (`edi_tuning_synthetic_experiment()` adds zero mass only for zero-inflated/hurdle count classes). Every proportion fit recovers the true coefficient 0.55 exactly, the precision parameter diverges, and jackknife summaries are degenerate (ZOIB: every warm-started fold returns 0.55, SE ~4e-9; NA at n = 50 and 1000). ZOIB's zero/one submodel is never exercised.
  - Effect on the tuner: warm vs cold timings are distorted. The 2026-11-10 ZOIB jackknife A/B (`scratch/v1_0_5_g2_outputs/zoib_jackknife_ab_2026-11-10/`) gave warm start ON 0.76 s vs OFF 10.6 s at n = 200 and 13.0 vs 248 s at n = 1000 (14-19x), likely inflated because cold fits chase a diverging precision. The correctness gate also cannot verify cells whose summary is NA. Applies to every proportion class the tuner times.
  - Fix: add real noise to the proportion response (e.g. a beta draw around `plogis(linpred)` with a fixed precision, seeded as now) and, for classes with a zero/one part (ZOIB), a small share of exact 0s and 1s, the way count classes get structural zeros. Keep the fixtures deterministic per seed. Check every other caller of `inference_migration_complete_design()` (migration goldens) before changing it, or add a separate tuning-only generator.
  - Done when: proportion fits on the tuning fixture give finite, non-degenerate jackknife summaries at n = 50, 200 and 1000; ZOIB's zero/one part is fitted; the ZOIB jackknife A/B is re-measured and recorded; affected golden tests pass or are deliberately updated.
  - 2026-12-03: the existing interior recipe has seeded logit-scale noise. The tuner now opts the
    ZOIB class into about 7.5% exact zeros and 7.5% exact ones, sampled after assignment; the default
    migration recipe consumes the same draws as before. The focused tuner test passed 40 expectations.
    At n = 50, 200, 1000 the ZOIB jackknife estimates and Wald intervals were finite, and all six
    warm/cold intervals had positive width. A one-core, seed 20260821, two-repetition interleaved
    check with current R sources and the existing native library gave warm/cold median seconds of
    0.662/0.582, 0.651/1.347, and 6.269/24.146. At n = 1000 the estimates were 0.51384/0.51646.
    These wall times include first calls and reflect the local machine load.
    The ZOIB migration test passed all 89 expectations with both pre-change and current R
    fixture functions in clean source-loaded sessions. The earlier failed scratch run had
    left its forced cold policy active before running the golden.

<a id="todo-10"></a>
<!-- pre-split-id: 1.0.6/13; 2026-11-25 -->

- [x] TODO-10 (added 2026-11-10, owner approval of the v1.0.6 triage): **Triage the v1.0.5-born calibration and
  test-size TODOs that stay in `release_v1_1_0.md`.** For each, run the check in the historical "Triage first" table in `release_v1_0_6.md` and record
  the result in both files. A bug found moves its fix here as a new TODO; honest small-sample or misspecification
  behaviour stays in v1.1.0 (corrections work, TODO-5 there) with a dated note.
  - `release_v1_1_0.md` TODO-159 (cloglog param bootstrap conservative), TODO-178 (log-binomial score at prob_T 0.2;
    run with TODO-5 here), TODO-189 (a) (LR oversized at boundary MLEs), TODO-174 (hurdle Poisson `~1`).
  - `release_v1_1_0.md` TODO-170 (added 2026-11-11, owner; Stereotype gradient / LR at n = 50, size about 0.085): take
    the reps that reject in the 2026-11-09 local n = 50 run (`run_calibration_fast_tier.R`, both prob_T; saved at
    `~/edi_regen/stereotype_fast_tier_20261111/n50_n200_run20261109/n50/rows.csv`), refit the null
    model from many starts (e.g. 20 random plus the current cold starts) and recompute the LR and gradient statistics.
    Stop condition: if a fair share of the rejections (say >= 20%) go away, the null refit misses the global mode and
    the fix (a better multistart in `fit_null`) comes here as a new TODO; if not, record that the excess is a
    small-sample property and TODO-170 stays in v1.1.0. The same check covers the score test (TODO-168).
  - Calibration rows oversized at n = 50 or prob_T = 0.2: TODO-168, 171, 172, 173, 175, 176, 177, 179, 180, 181, 182, 183,
    184, 185, 186, 187, 188. Per class: SE vs sd(estimate), share of boundary or non-converged fits, a variance
    collapsing to 0.
  - Done when: every listed TODO has a dated triage result and a placement.
  - **Status 2026-12-01 (agent): done.** Each of the 22 listed v1.1.0 TODOs now has a `**Triage 2026-12-01 (agent, v1.0.7-TODO-10):**` line with its numbers and placement.
    - **Data:** fast-tier run 43312471393 (2026-11-12, 1000 null reps per cell, n = 50 and 200, both prob_T; per-cell table in the session scratchpad `triage10_fast_tier.csv`); campaign `2026-11-15-e36c7710` stats for v1.1.0-TODO-174; and two local checks on the installed EDI (3 cores, a few minutes each).
    - **Bug found (1):** v1.1.0-TODO-159's check turned up the cloglog parametric-bootstrap sign bug, filed and fixed as **v1.0.7-TODO-216** (R only, uncommitted, regression test added). The conservatism TODO-159 is about is not that bug: it is the +1 p-value's ceiling of about 4% at B = 99-199, plus a small-sample tail effect at n = 50. That part stays in v1.1.0.
    - **Moved by the triage rule (1):** v1.1.0-TODO-178. Its score excess is all at boundary (exp(X b) = 1) fits: size 0.17-0.19 there against 0.04-0.06 at interior fits at n = 50. Pointer added to v1.0.7-TODO-4 (was v1.1.0-TODO-165). Owner confirmed the move 2026-12-04; the entry now lives under v1.0.7-TODO-4.
    - **Stays in v1.1.0 (20):**
      - v1.1.0-TODO-170 / 168, null-refit multistart: 0 of 167 LR rejections go away, and only 4 of 210 score rejections are on reps with a better null fit.
      - v1.1.0-TODO-174: `~.` is nominal at n = 1000 (0.051, 33 cells), so `~1` is misspecification.
      - v1.1.0-TODO-189 (a): the LR boundary excess reproduces and no bug was found.
      - The 16 per-class rows: no boundary, runaway or zero-variance fits beyond 0.3% (Cauchit at prob_T 0.2). The SE ratio is 0.83-0.98 at n = 50 and 0.92-1.01 at n = 200, an honest small-sample shortfall.
    - **Not checked:** the HC variant for ContinLin / KKRobustRegr (v1.1.0-TODO-172/173); the LR `~.` excess in v1.1.0-TODO-159; the DepCens parametric-bootstrap offset logged in v1.0.7-TODO-216 (checked 2026-12-01: a second bug, censoring times not drawn from the model; fixed there).

<a id="todo-11"></a>
<!-- pre-split-id: 1.0.6/14; 2026-11-25 -->

- [ ] TODO-11 (added 2026-11-10, owner; **exception to the entry rule above**: a repository-layout refactor with no
  package code, API or result change): **Repository layout cleanup.**
  - Plan: `../new_feature_plans/v1_0_7/repository_layout_cleanup.md`.
  - What changes:
    - Project-wide material in `metadata/` (plans, releases, audits, contracts, dataset catalogs) moves to
      a root `metadata/`.
    - R-only notes (~10 files) move to `R/metadata/`.
    - `R/dev_tests/` stays under `R/`, renamed (name to be decided).
    - The coverage-floor gate moves to `scripts/`, and `benchmark_model_fits_python.py` moves to `python/benchmark/`.
    - No root `tests/`, and no C++ moves (that is the v4.0.0 `core/` step).
  - Order: its own commit, after the 2026-11-10 per-release subfolder reorganization of the plan folders is
    committed.
  - Gates: G5 (every touched workflow green, scheduled ones via `workflow_dispatch`) and G6 (roxygen paths changed,
    so regenerate Rd). G1 only if C++ header comments are updated, since that recompiles their includers.
  - Includes the two C++ header comments left stale on 2026-11-10 (owner, 2026-11-11):
    - `R/EDI/src/na_real_core.h` L19 gives `metadata/finished_features/unity_build_collision_audit.md`.
    - `R/EDI/src/RNG.h` L17-18 gives `metadata/new_feature_plans/sexp_removal_rcppeigen_conversion_spec.md`,
      which was already wrong before 2026-11-10 (the plan is in `finished_features/`).
    - Point both at their final location after this TODO's move: `metadata/finished_features/v1_0_0/…`.
    - Make the edit with the other header-comment updates, in a change that goes with a user-run build (G1), since a
      header edit recompiles every file that includes it.
  - Done when: the plan's Verification section passes and its TODO-1..6 are ticked.
  - Decided 2026-12-23: Rename `R/package_tests/` to `R/dev_tests/`. See [DECISION-v1.0.7-TODO-11a](COMPLETED_DECISIONS.md#DECISION-v1.0.7-TODO-11a).
  - Decided 2026-12-23: Keep the R dataset scripts beside the catalogs in root `metadata/`. See [DECISION-v1.0.7-TODO-11b](COMPLETED_DECISIONS.md#DECISION-v1.0.7-TODO-11b).
  - Implemented in the working tree. Internal doc links, the R and Python coverage-floor checks, benchmark-gate
    tests, the NA audit, the runtime-tier and internal-surface smoke tests, the calibration fast-tier planner,
    and real-data catalog lookup passed at the new paths. The workflow and roxygen gates and the native header
    reference edits remain open.

<a id="todo-12"></a>
<!-- pre-split-id: 1.0.6/15; 2026-11-25 -->

- [x] TODO-12 (added 2026-11-10, owner; **exception to the entry rule above**: new test infrastructure with no package
  code, API or result change): **Native C++ test suite for the R-free core.**
  - Plan: `../new_feature_plans/v1_0_7/native_cpp_test_suite.md`.
  - Phase 1 (this release):
    - A CMake/CTest suite in a root `cpp_tests/` (moves to `core/tests/` at v4.0.0) that builds the `EDI_CORE_ONLY`
      sources from `R/EDI/src`, sharing the Python build's source list.
    - Optimizer edge cases in `_helper_functions_core.h`, and the Cox descent guard and backward sum.
    - ASan/UBSan builds and time-boxed libFuzzer harnesses.
    - One new CI job, not required until it has a green streak.
  - Not here: thread-count determinism of design draws. The design kernels have no R-free path yet, so that waits for
    a v1.1.0 refactor (next to `release_v1_1_0.md` TODO-48).
  - Agent builds are whitelisted in `CLAUDE.md` (owner, 2026-11-10) for each test target's minimal file subset only; location decided: `cpp_tests/`.
  - Gates: G5 (the new job green). G1 does not apply: the R package build is unchanged.
  - Status 2026-11-29 (agent): plan TODO-2 done. The `cpp_tests/` scaffold and the shared
    `python/cmake/edi_core_sources.cmake` source list are in, and the smoke test passes plain and under ASan/UBSan.
    Next: TODO-3 (optimizer), TODO-4 (Cox), TODO-5 (sanitizers and fuzz) and TODO-6 (CI job).
  - Status 2026-11-29 (agent, later): plan TODO-3 to TODO-5 done. Targets A and B pass, also under ASan/UBSan, and
    two fuzz harnesses (Cox, logistic) have seed corpora. The suite found two optimizer defects (v1.0.7-TODO-207)
    and one Cox defect (v1.0.7-TODO-208). Left: TODO-6, the CI job.
  - Status 2026-11-29 (agent, latest): v1.0.7-TODO-208 fixed. Plan TODO-6 job written
    (`.github/workflows/cpp-tests.yml`), not yet run on GitHub. Left: its first green run, then promotion to a
    required check after a green streak.
  - Status 2026-12-03 (agent): still open, and nothing to do from a working tree. The workflow is on
    `origin/dev-1.0.6`, but GitHub does not know it yet (`gh run list --workflow cpp-tests.yml` returns 404). It
    triggers only on pushes and PRs to `main`, and `workflow_dispatch` needs the file on the default branch. Its
    first run will be the dev-1.0.6 to `main` merge (or a PR to `main`). Tick after that run is green; promotion
    to a required check follows the green streak.
  - Closed 2026-12-15. The [first green run on `main`](https://github.com/kapelner/EDI/actions/runs/49417435442)
    tested `b0c41456`. The GCC full-core build and CTest, Clang ASan/UBSan tests and committed-corpus replay,
    and the separate 60-second fuzz searches all passed. Required-check promotion follows a few weeks green
    and an always-run gate or removal of the path filter.

<a id="todo-13"></a>
<!-- pre-split-id: 1.0.6/16; 2026-11-25 -->

- [x] TODO-13 (added 2026-11-11, owner; opened with the accepted calibration rows it covers; bounded investigation
  under entry rule 3 — if it finds no bug, move it to v1.1.0 as a small-sample item): **`InferenceCountZeroInflatedNegBin`
  / `InferenceCountZeroInflatedPoisson`: likelihood and Wald tests oversized at n = 50.**
  - Why: nightly calibration fast tier 2026-11-09 (run 42583252947, commit `749977ab`, 1000 reps, synthetic count DGP,
    `DesignFixedBernoulli`) failed 20 cells with no accepted rows:
    - ZINB, both prob_T: all four tests with `~.` (size 0.100-0.144; score worst, 0.131 / 0.144; Wald 0.121 / 0.137),
      score `~1` (0.117 / 0.113), and Wald `~1` at prob_T 0.2 (0.094).
    - ZIP: every test at prob_T 0.2, both formulas (0.084-0.118; Wald worst), and Wald `~.` at prob_T 0.5 (0.093).
    - At n = 200 both classes pass, but are still somewhat high (worst size 0.074 / 0.072).
    - Accepted rows (reason starting `v1.0.7 TODO-13`) are in
      `R/dev_tests/calibration/calibration_fast_tier_accepted.csv`.
  - Suspicious, so possibly a bug, not only small n: ZINB Wald `~.` at prob_T 0.5 is 0.137, while most other count
    classes are near nominal in the same cell. v1.0.5 TODO-169 / TODO-185 found saturated zero-inflation fits (a flat
    zero-inflation ridge with a near-singular nuisance information) behind the CI-inversion failures.
  - Investigate (bounded): on the installed build, re-run the fast tier for both classes at n = 50 / 100 / 200 (1000 reps).
    - For the rejecting reps, record the share of fits with the zero-inflation probability at 0 or 1, theta at its
      bound (ZINB), and a near-singular information.
    - Compare the SE with sd(estimate).
    - Stop when the excess is attributed either to boundary or ridge fits (a bug: fix the fit or the information, as in
      TODO-169/185) or to a smooth small-sample effect (move to v1.1.0: bootstrap-calibrated or Bartlett-type
      correction).
  - Done when: the cells pass the fast-tier gate at nominal and the `v1.0.7 TODO-13` rows are pruned; or the owner
    rules the excess inherent, and the rows stay with a reason saying why. A "Small samples" roxygen note is added to
    both classes if any rows remain at release.
  - Status 2026-12-02 (agent, uncommitted): investigated; no bug found, no package change. The excess is boundary-fit
    small-sample behaviour, details and evidence in the decision below.
    - Run: current tree (`load_all(compile = FALSE)`), the fast tier's own data and seeds (`cal_gen_X()`, `cal_gen_y()`
      with `count_zip` / `count_zinb`, the `cal_run_rep()` seed formula, effect 0), Fixed:Bernoulli prob_T 0.5 / 0.2,
      `~1` / `~.`, n = 50 / 100 / 200, 1000 replicates per cell (24,000 fits per class pair, about 15 min on 3 cores).
      Per fit: estimate, SE, Wald / score / LR / gradient p-values (direct calls), zero-part coefficients, log theta.
    - Size (worst of the four tests) at n = 50 / 100 / 200: ZINB `~.` 0.5 0.140 / 0.082 / 0.071, `~.` 0.2 0.115 / 0.088 /
      0.075, `~1` 0.2 0.116 / 0.091 / 0.064, `~1` 0.5 0.119 / 0.076 / 0.071; ZIP `~.` 0.2 0.125 / 0.084 / 0.058, `~.` 0.5
      0.095 / 0.081 / 0.058, `~1` 0.2 0.111 / 0.080 / 0.058, `~1` 0.5 0.069 / 0.083 / 0.072. Fit errors: 0-5 per 1000.
    - Cause: fits whose zero part is separated (EDI reports its coefficients NA with an
      `edi_zero_part_separation_warning`; 3-41% of n = 50 fits, 0-14% at n = 200) and ZINB fits with theta at its cap
      (9-19% at n = 50, under 1% at n = 200). At n = 50 these reject 0.07-0.48 (mostly 0.11-0.21), interior fits mostly
      0.04-0.10. On a
      checked separated fit EDI agrees with `pscl::zeroinfl`, so the fit is the (non-regular) MLE, not a failed fit;
      no ridge / near-singular-information pattern of the v1.0.5 TODO-169 / 185 kind (zero-part |coef| > 8 in under 1%
      of fits). SE vs SD of the estimate at n = 50 (ZINB `~.` 0.5): mean SE 0.381 vs SD 0.510 overall, 0.388 vs 0.446 in
      interior fits; at n = 200 0.200 vs 0.209.
    - "Suspicious" ZINB Wald `~.` 0.5: 0.140 at n = 50 (interior fits 0.099, theta-at-cap 0.136, separated 0.196), 0.072 /
      0.066 at n = 100 / 200: boundary fits plus a small-sample SE deficit, not a separate defect.
    - Left over at n = 200 (not boundary): ZIP `~1` 0.5 LR / gradient 0.071 / 0.072 is the known `~1` omitted-covariate
      effect (DECISION-v1.1.0-TODO-216 / DECISION-v1.1.0-TODO-174b); ZINB score 0.056-0.075 in every cell, also in
      interior fits, while ZINB Wald / LR / gradient are 0.046-0.066 (worth a v1.1.0 look; no NEW TODO opened, it is in
      the decision's recommendation).
    - Not done (needs the ruling): the Done-when items. Scripts and per-fit CSVs: `/tmp/claude-1000/w/` (`zi_study.R`, `zi_analyze.R`, `zi_n{50,100,200}.csv`).
  - Decided 2026-12-11 (owner): accept the measured boundary exceptions. See [DECISION-v1.0.7-TODO-13](COMPLETED_DECISIONS.md#DECISION-v1.0.7-TODO-13).
    Retained all 39 fast-tier entries at their existing thresholds and documented the limitation in both classes.
    Penalized fits or bootstrap calibration and the exception rows are tracked by [v1.1.0 TODO-308](release_v1_1_0.md#todo-308).

<a id="todo-14"></a>
<!-- pre-split-id: 1.0.6/17; 2026-11-25 -->

- [ ] TODO-14 (added 2026-11-11, owner; **exception to the entry rule above**: calibration-study infrastructure with no
  package change, like TODO-14/15): **Stop clearly passing null cells early in calibration campaigns.**
  - Why: TODO-21 (was v1.0.5 TODO-203) made campaigns class-major and Amendment E sized shards from measured costs, but the remaining
    time is the fits themselves. Campaign `2026-11-11-9d2edc5c` predicted about 14,700 core-hours of screening, so
    about 11 days of screening plus 1-2 days of confirmation on 16 free runners. Most null cells sit far inside their bound
    long before 1000 replicates.
  - Idea: two looks per null unit (one class with all its procedures, one design, one n), for example at 500 and 1000
    replicates. At the first look, a unit stops if every test in it (size for each procedure and formula, plus
    coverage from the same replicates) is clearly inside its bound; borderline units run to 1000 as today. Rough saving:
    30-50% of null work, several days per campaign.
  - Decided 2026-12-11 (owner): simulate before activation. See [DECISION-v1.0.6-TODO-17](COMPLETED_DECISIONS.md#DECISION-v1.0.6-TODO-17).
  - Where: `R/dev_tests/calibration/plan_calibration_study.R` and `calibration_study_plan_common.R` (units, looks),
    `analyze_calibration_study.R` / `convergence_calibration_study.R` (p-values, weighting), `calibration_gates.md`.
  - Done when: the rule is written into `calibration_gates.md` with its power check, the planner stops units at the first
    look, a synthetic-campaign test shows no change in false-flag rate and the agreed power, and one campaign completes
    with it.
  - Status 2026-12-11: the synthetic study selected a first-look margin of 0.005, using the detection-retention
    criteria in [calibration_gates.md](../new_feature_plans/v1_0_5/calibration_gates.md#two-look-null-screening-prototype).
    It emits replicate counts and stopped flags for a synthetic campaign. TODO remains open for validation with
    campaign-like dependence and finite-result yields, planner/reporting integration and a completed campaign.
  - Status 2026-12-18 (agent): everything but the campaign is done. The `--campaign-like` validation (shared
    within-unit draws, finite-result loss, 1,000- and 5,000-replicate confirmation tiers) is in
    `simulate_calibration_two_look.R` and written up in `calibration_gates.md`. The largest-n pilot is wired into
    `plan_calibration_study.R` (`--early-stop-largest-null` / `EARLY_STOP_LARGEST_NULL=1`, `cal_plan_early_stop()`),
    `analyze_calibration_study.R` (stopped tests get p = 1, README line) and `convergence_calibration_study.R`
    (`early_stopped`, `includes_early_stop`), and tested in `test-calibration-slow-unit-replicate-cap.R`. No campaign on
    `calibration-results` has run with the pilot yet (the three running ones do not set it). Left: start one campaign
    with `EARLY_STOP_LARGEST_NULL=1` and tick when it completes. Agents do not launch campaigns.
  - Rechecked 2026-12-22: the synthetic planner and analyzer tests pass. The three December campaign
    plans in the local `origin/calibration-results` archive carry no early-stop column.

<a id="todo-15"></a>
<!-- pre-split-id: 1.0.6/18; 2026-11-25 -->

- [x] TODO-15 (added 2026-11-12, owner; **exception to the entry rule above**: the owner placed it in v1.0.6 although a
  studentized or reduced-model bootstrap is a small-sample correction that the rule sends to v1.1.0; found by v1.0.5
  TODO-18's true-null study, runbook R3): **Percentile and smoothed randomization-bootstrap p-values are
  anti-conservative when the model has many covariates per observation.**
  - Evidence (R3, `~/edi_regen/batch_20261023T144230Z/r3_todo18_smoothed_brt/`, diamonds n = 148, Bernoulli, B = 101,
    500 cases): `InferenceContinOLS` `~.` (24 columns) percentile 14.2%, smoothed 13.4%; `InferenceCountPoisson` `~.`
    7.6% / 7.6% (rerun 2026-10-25). Same data with `~1`: nominal; OLS Wald 4.15%. Mechanism: a resample holds about 94
    distinct rows of 148, so each refit overfits and the null SD is about 0.71 of the true SD (replica), predicting
    about 16.5% rejection. Smoothing is not involved (paired discordance <= 2.4%). A milder small-n version: the
    TODO-18 permanent test's fixture (`InferenceAllSimpleAverageDiff`, count, n = 60, B = 51) rejects about 11% for
    both variants.
  - Candidate fixes, to compare on the two R3 cells and the small-n fixture: (a) default or fall back to
    `type = "studentized"` when the class exposes an SE and p / n is large; (b) refit the null draws with a reduced model;
    (c) warn above a p / n threshold and point to studentized / model-based tests. (a) and (b) move default output, so
    they need an owner decision and a NEWS entry.
  - Done when: the chosen fix brings both R3 cells to the R3 rule (Holm, >= 500 finite) or the warning is in place
    with its threshold justified by the same study; the "many covariates" paragraph of the
    `compute_rand_bootstrap_two_sided_pval()` docs (`inference_all_abstract_rand_bootstrap.R`) is updated to match.
  - 2026-12-03: chose the warning. OLS and Poisson unstudentized tests warn once per object when
    fitted design columns / observations is at least 0.10. The cutoff lies between the intermediate
    13/148 model (8.8%) and full 24/148 model (16.2%). It is a caution threshold for these fits.
    Re-ran the R3 diamonds cells with the study's seed scheme and 520 finite cases each. Full-model
    percentile / smoothed / studentized rejection counts were 52/41/16 for OLS and 29/29/27 for Poisson.
    Percentile rejection was 33 and 27 for OLS and 23 and 23 for Poisson in the 13- and 5-column models.
    The OLS full-model percentile and smoothed excess remained after one-sided exact tests with Holm
    adjustment across cells. The smaller models and studentization did not show excess. The n = 60,
    B = 51 count mean-difference check rejected 22/20/22 of 520. The warning, its once-per-object
    behavior, unchanged p-values and studentized bypass passed the focused test. Roxygen, Rd and NEWS
    describe the warning.

<a id="todo-16"></a>
<!-- pre-split-id: 1.0.6/19; 2026-11-25 -->

- [x] TODO-16 (moved 2026-11-12 from `release_v1_0_5.md → TODO-196`, owner decision; originally added 2026-11-10, owner;
  **exception to the entry rule above**: it ships new data to users rather than fixing a bug; the owner moved it here so
  v1.0.5 does not wait for a complete calibration campaign): **Ship the measured size / coverage / bias per design x
  class x procedure x n from the latest complete campaign inside the package (with campaign id and EDI commit), and
  surface it next to the expected rate.** GATED on the first complete calibration campaign (`2026-11-09-8c32d060` or
  its successor under TODO-21's class-major order). Plan:
  `new_feature_plans/v1_0_5/inference_validity_user_visibility.md`, section 3. The consumer hook already exists:
  `edi_procedure_validity_measured()` in `R/EDI/R/inference_validity_lookup.R` returns `NULL` until this lands
  (v1.0.5 TODO-197).
  - **Status 2026-12-01 (agent): partly done; the gate still holds.**
    - **Gate:** campaign `2026-11-15-e36c7710` is not complete. `status.txt` says `running`; the README at wave 61 (2026-11-30) reports 97% of replicates, 20,864 of 21,226 cells complete and 12 classes in progress.
    - **Done: the refresh script** `R/dev_tests/calibration/export_calibration_measured.R` (new, uncommitted). It turns a campaign folder (`campaign.env`, `status.txt`, `stats/tests.csv.gz`, `stats/est.csv.gz`) into `R/EDI/inst/extdata/calibration_measured.csv.gz`, plus a `.dcf` sidecar holding the campaign id, EDI commit, status and analysis commit.
      - It refuses a campaign that is not `complete` unless `--allow-incomplete` is given.
      - It writes counts (reps, rej, reps_ci, cov, n_est) plus bias and SD, one row per (response type, design label with `@prob_T`, class, procedure, formula, n, effect). Readers compute the intervals.
      - It prefers the confirmation stage (fresh replicates) over the screen, so flagged cells are not biased by the screen's selection.
      - Null effect only by default; `--effects` adds the power effects.
    - **Dry run** on the running campaign, written to scratch only and not shipped: 39,826 null rows, 0.3 MB gzipped (117,848 rows / 1.0 MB with all effects); keys unique; 3,990 rows from the confirmation stage. Spot check: ContinLin, Bernoulli@prob_T=0.2, n = 50, Wald `~.` gives 855 / 5000 = 0.171, matching v1.1.0-TODO-173's figure.
    - **Left, after the campaign completes:**
      1. Run the script for real.
      2. Have `edi_procedure_validity_measured()` read the shipped table, matching design label, class, procedure and the nearest campaign n at or below `n_eff`. Choose that rule, and say whether `~1` or `~.` is shown.
      3. Show the measured value next to the expected rate in plan sections 1, 2 and 4.
      4. Add a release-checklist line to refresh the table.
      5. Write tests.
  - Status 2026-12-03 (agent): **gate lifted, items 1, 2, 4 and 5 done; item 3 left.** Campaign
    `2026-11-15-e36c7710` is `complete` on `calibration-results`.
    1. Exported: `R/EDI/inst/extdata/calibration_measured.csv.gz` (39,826 null rows, 0.35 MB) and
       `calibration_measured.csv.dcf` (campaign id, EDI commit e36c7710, analysis commit).
    2. `edi_procedure_validity_measured()` (`R/EDI/R/inference_validity_lookup.R`) reads the table once per
       session and returns every campaign row for the requested design key, class and procedure. Both formulas
       and all three n are returned rather than one picked, with size and coverage plus exact 95% intervals,
       bias / SD, `campaign` and `edi_commit`. `closest_n` marks, per formula, the largest campaign n at or
       below the realised `n_eff` (the smallest n when `n_eff` is below all). Returning both formulas avoided
       choosing between them. `measured_note` now appears only when no row matches. Roxygen and the Rd
       `\value` entry were updated by hand to match.
    4. `release.md` has a line to refresh the table (every release).
    5. `test-inference-procedure-validity-lookup.R` was updated and extended: counts, Clopper-Pearson bounds,
       `closest_n`, campaign id and the no-row note. 66 expectations pass under `load_all(compile = FALSE)`.
       NEWS has an entry under New features.
    Left: item 3, showing the measured value next to the expected rate in plan sections 1
    (`run_all_inference()` columns) and 2 (help-page section). Section 4 (the lookup) is done.
  - Status 2026-12-06 (agent): **item 3 implemented; left unticked for the owner's review of three judgment calls.**
    - `run_all_inference()`: long and wide results gain `measured_n`, `measured_size` (+ `_lower` / `_upper`, exact
      95%), `measured_coverage` (+ bounds) and `measured_campaign` ("2026-11-15-e36c7710 (EDI e36c7710)"), right after
      `n_eff`, on estimate rows. The cell matches design key, response type, class, procedure and formula (`~1` without
      covariates, `~.` with any), at the largest campaign n not above the number of subjects. `NA` when there is no cell.
      Code: `edi_inference_validity_measured_columns()` and `EDI_INFERENCE_SUITE_MEASURED_COLUMNS` in
      `R/EDI/R/inference_validity_lookup.R`, wired in `inference_suite.R`. Check: ContinLin Wald `~.` on
      Bernoulli@prob_T=0.2, n = 50, shows 0.171 [0.161, 0.182], coverage 0.829.
    - Help pages: `rd_ss_measured_lines()` (`R/EDI/R/inference_small_sample_doc.R`) adds to every class's
      "Small-sample behaviour" section a per-procedure table: median (range) of null size and coverage at n = 50 and
      n = 1000 over the campaign's design x formula x response-type cells, with the campaign id, EDI commit and
      replicate counts, pointing to `get_inference_procedure_validity()` for per-design cells. Read from the shipped
      table at Rd generation, so R CMD check needs no network. The 88 class Rd files were updated by a one-off script
      producing the same lines as the helper (roxygen not run; `tools::checkRd` clean). `man/InferenceSuite.Rd`'s
      `run_all_inference()` value text was not hand-edited: it already lags the v1.1.0-TODO-299 roxygen, and the next
      roxygen run picks up the new columns from the roxygen `@return`.
    - Tests: new `testthat_bulk/test-run-all-inference-measured-calibration-columns.R` (5 tests, 54 expectations,
      including a sync check of three Rd files against the helper). It passes, as do the lookup test (66) and the
      small-sample section test (650), under `load_all(compile = FALSE)`. NEWS has a bullet under New features.
  - Decided 2026-12-11 (owner): Both views match on recorded subject counts. The suite shows the campaign sample size and formula category. The help tables stay compact and the lookup retains the per-design campaign rows.
    See [DECISION-v1.0.7-TODO-16](COMPLETED_DECISIONS.md#DECISION-v1.0.7-TODO-16). Both focused test files passed with the working R sources and existing native library.

<a id="todo-17"></a>
<!-- pre-split-id: 1.0.6/20; 2026-11-25 -->

- [x] TODO-17 (moved 2026-11-12 from `release_v1_0_5.md → TODO-202`, owner decision, so v1.0.5 does not wait on the
  calibration campaign; originally added 2026-11-10, from the calibration study; enters under the entry rule as a
  bounded investigation of possible wrong output, confirmed or closed by the campaign's confirmation stage):
  **`InferenceContinKKGLMM`'s randomization test is oversized on the KK and matching designs.** A randomization test
  should hold its level at every n (finite-sample regime, gate level 0.05), but in campaign `2026-11-09-8c32d060`
  (simulated at `8c32d060`, screen stage, n = 50, null, 1,000 replicates per cell) `rand` rejects at 0.072 on
  `DesignSeqOneByOneKK21` (`~ .`; `~ 1` 0.060), 0.069 on `DesignSeqOneByOneKK14` (`~ .`), 0.058 / 0.059 on
  `DesignFixedBinaryMatch` and 0.060 / 0.067 on `DesignSeqOneByOneKK21stepwise`: pooled 0.062 over its 8 cells (about
  3.5 SE above 0.05 once the shared replicates of the two formulas are allowed for). The count, proportion and ordinal
  `KKGLMM` siblings pool to 0.047 / 0.052 / 0.053 on the same designs, so it is specific to the continuous class. Weaker
  signal to check at the same time: every other continuous class's `rand` on the KK / matching designs pools to 0.054
  (110 cells; the classes share replicates, so the SE of 0.0007 understates the noise), against 0.051 on the other
  designs. Investigate: (1) whether the randomization reference distribution re-runs the sequential KK matching (and the
  fixed matching) for each draw, rather than permuting within the observed pairs/reservoir; (2) whether the KKGLMM
  continuous statistic used by `compute_bootstrap_worker_estimate` / the randomization worker matches the observed
  statistic (the KK Wilcox class had exactly this mismatch, fixed 2026-10-12); (3) the p-value convention ((1 + #) / (1
  + r)) and r. Confirm first: the cell is provisional until the campaign's confirmation stage, and n = 200 / 1000 will
  show whether it is a finite-n effect (it should not be for an exact test). Reproduce with `run_calibration_study.R
  --response-type continuous --design DesignSeqOneByOneKK21 --n 50 --effect null --only InferenceContinKKGLMM`. Any
  calibration-row acceptance for these cells cites this TODO.
  - 2026-12-03: the abandoned campaign had 496/8,000 rejections at n = 50. The complete successor
    lists the same eight screen counts, 426/8,000 at n = 200 and 447/8,000 at n = 1000, with no
    class failures. Its n = 50 counts alone are therefore not fresh confirmation.
  - The old fast statistic inherited variance components fitted with the observed treatment and could
    differ from the fresh full fit by up to 0.0052 on the fixed matching probe. The observed and both
    redraw routes now compute GLS from a treatment-free variance fit. The cache is reused only for
    the same outcomes, nuisance covariates, groups, and optimizer, including when explicit redraws
    change the groups. The tests compare both fixed and redrawn groups against dense GLS. This
    refits variance per draw if a nonzero null shift changes the outcomes.
  - Targeted independent nulls (study DGP, reps 12001–12300, n = 50, `~.`, r = 501): FixedBinaryMatch
    rejected 14/300, KK14 23/300, KK21 16/300, and KK21stepwise 19/300. All exact 95% intervals
    contain 0.05. The old tail-count rule on the same new draws would reject 14, 24, 17 and 24.
    All draws were finite. Five draws in each of the first four replicates per design matched fresh
    statistics, and the public p-values matched the explicit tail counts. The GLS reference, lmer
    reference, and migration files passed using guarded source loading.
  - Pending: confirmation in a campaign using the revised statistic.
  - Status 2026-12-03 (agent, second pass): no change. The fix and the targeted null study are in. The only
    open item is a calibration campaign (or a confirmation-stage rerun of the eight KK / matching cells) on a
    build with the revised statistic, which agents do not launch. Owner to run, e.g.
    `run_calibration_study.R --response-type continuous --design DesignSeqOneByOneKK21 --n 50 --effect null --only InferenceContinKKGLMM`
    per design. Tick when the pooled size is within its Monte Carlo interval of 0.05.
  - Closed 2026-12-22 on the revised statistic in campaign `2026-12-16-07f89a8a`, wave 20
    (results commit `2d95db5`). All eight n = 50 cells completed 1,000 reps apiece and passed without an
    acceptance. Size ranged from 0.043 to 0.054, pooled 392/8,000 (0.049), and each cell's exact 95% interval
    contains 0.05. The mixed-group GLS regression now also checks a finite public p-value with enough draws
    to meet the current minimum.

<a id="todo-18"></a>
<!-- pre-split-id: 1.0.6/23; 2026-11-25 -->

- [ ] TODO-18 (added 2026-11-15, owner; found by the first scheduled-mode run of the nightly argument-combination job,
  `.github/workflows/nightly.yml` `argument-combinations`): **finish the public argument-combination harness for every
  registry target, then make the ALL sweep gating.**
  - Why it went unseen: the pre-push hook's drift check (`R/dev_tests/drift_artifacts.sh`) generates and executes
    only the curated smoke targets (`default_smoke_target_filter`, two targets; the committed results CSV has two
    rows). The harness's own unit tests (`R/dev_tests/smoke_test_*public_argument*.R`) are run by nothing (no
    hook, workflow or bulk shard) and have rotted: `smoke_test_run_public_argument_combinations.R` fails on HEAD with
    "Runner did not preserve skipped_slow cases". Nothing had ever executed the other ~1,190 registry targets.
  - Fixed 2026-11-15 (smoke tests green and wired into pre-push via `R/dev_tests/run_harness_smoke_tests.sh`, ~20 s,
    beside the comprehensive smoke tier; the two ~200 s comprehensive-suite smoke tests stay out):
    - Lazy-component stubs (`function(...)`, `install_lazy_inference_component`) hid the real methods from
      `public_api_inventory.R` and `extract_checkmate_argument_contracts.R`, so most inference methods had no
      argument contracts (about 3,900 contract rows restored; the curated smoke target had silently vanished).
    - `capture_call()` assigned the method's result with `<<-` inside `tryCatch`, so every case returned NULL and
      every output invariant checked NULL.
    - `assertBootstrapArgs()` (EDI's wrapper) was not recognized, so `B` and `min_number_usable_samples` had no domain;
      an assertion on an expression (`assertCount(as.integer(max_expansions))`) produced a bogus argument name.
    - The slow-path rule skipped every case of any resampling target below nightly, even `B = 5`; it is now per case.
    - Bare `<fixture>` placeholders were passed as literal strings; a string argument with a default got the
      fixture id; an all-NA result with EDI's explaining warning was an invariant failure.
    - `run_public_workflow_coverage.R`: likelihood families now use `InferenceContinOLS` (the simple mean difference
      lost them in the hierarchy split); `ObservationalDesign*` classes are covered.
  - Still open (one-class sweep of `InferenceAllSimpleAverageDiff`, 444 cases after the fixes: 64 errors, 164
    invariant failures): randomization and randomization-bootstrap CIs on incidence, unsupported by design, counted as
    errors instead of constraints (60); `pval_in_0_1` and `ci_ordered` failures on bootstrap p-values and CIs (about
    65; check whether NA without a warning, or a real EDI bug); `distribution_length_valid` on the
    `approximate_*_distribution` methods (30); `initialize` called without `des_obj` (4).
  - Found so far (one class, `InferenceAllSimpleAverageDiff`: 35 errors, 106 invariant failures, nearly all harness
    defects): invariants attached to methods they do not fit (`pval_in_0_1` on a jackknife p-value,
    `distribution_length_valid` on randomization p-values and distributions, `ci_length_2` on rand CIs that errored);
    string arguments filled with the fixture id (`testing_type = "fixed_bernoulli_continuous_smoke"`); `initialize`
    called without `des_obj`; randomization CIs on incidence, deliberately disabled since 2026-08-27, counted as
    unexpected errors instead of a constraint. Design classes with no fixture of their own (e.g.
    `DesignFixedFactorial`) used to abort the whole run; since 2026-11-15 they are recorded as `unsupported`.
  - Until done: the nightly gates on the curated targets and runs ALL report-only (warning plus step summary, failure
    CSVs in the artifact). Triage that artifact: fix harness defects in the generator, fixtures and invariants; file
    real EDI bugs as their own TODOs.
  - Done when: a scheduled ALL sweep has zero unexpected errors and invariant failures, design classes have fixtures
    (no `unsupported` from missing receivers), and the ALL step's `continue-on-error` is removed.
  - Status 2026-12-03 (agent, bounded pass): the last nightly that ran the job (45985043096, 2026-11-27,
    `4adb1f1d`) reported "0 unexpected error(s), 0 invariant failure(s)". That count is not real. The ALL sweep
    died at 11:37 with `Error in .Call(_EDI_fast_hurdle_negbin_cpp, ...): reached elapsed time limit`,
    `Execution halted`, so no results were written and the summary counted an empty CSV. The per-case
    timeout in `capture_call()` (`R/dev_tests/run_public_argument_combinations.R`) was set inside a
    `tryCatch` and cleared only by `on.exit`, so a limit error could escape the case. It now clears the limit in
    the error handler, has an outer guard that records any escaping limit error as the case's error, and
    clears the limit after the call. A pure-R slow case stopped cleanly before and after the change. The exact
    C++-interrupt path from the log was not reproduced locally, so this fix is plausible, not proven. Harness
    smoke tests: 16/16 pass. The `nightly.yml` summary step now says when the sweep step failed that
    its counts may be the gate step's. Everything in "Still open" above remains; the next
    scheduled ALL sweep after a push to `main` will show whether it now runs to the end.
  - Status 2026-12-18 (agent): it did not. Nightly 50009148987 (2026-12-17, `07f89a8a`) halted the ALL sweep the
    same way, this time in `fast_neg_bin_cpp` after 2 h: 28,172 cases planned, only the gate step's 274 results
    written, and the summary again showed 0 / 0. Root cause, reproduced with a standalone Rcpp loop: a limit
    that expires in compiled code fires inside `Rcpp::checkUserInterrupt()`, which runs R's check under
    `R_ToplevelExec`. The error is printed there (the `Error in .Call(...)` line in the log) and never reaches any
    `tryCatch(error =)`. Rcpp then re-raises it as an `interrupt` condition, which only an `interrupt =` handler
    catches, so Rscript halts. `capture_call()` now catches `interrupt` in both layers and records it as the case's
    error ("reached elapsed time limit" when past the limit, else "interrupted"). Verified with the same Rcpp loop:
    the case is recorded and the script carries on. Harness smoke tests: 16/16 pass. The same escape
    probably explains the comprehensive watchdog's note that the limit error "can escape every tryCatch".
    Everything in "Still open" remains; the next scheduled ALL sweep should run to the end.
  - Status 2026-12-18 (agent, one-class sweep run locally): `InferenceAllSimpleAverageDiff`, nightly tier, scratch
    outputs, against the owner's 15:52 build. 671 cases ran to the end: 404 ok, 146 unsupported, 121 errors and
    **0 invariant failures**. The 2026-11-15 "Still open" categories are gone: no incidence randomization-CI errors,
    no `pval_in_0_1` / `ci_ordered` / `distribution_length_valid` failures. The 121 errors were three groups:
    - 110 x "b must satisfy 5 <= b <= 4": `edi_subsampling()` at its default size on the 8-subject smoke fixtures, where
      `max(5, p + 2) <= b <= n_units / 2` is empty. A real EDI bug (a data-dependent failure raised as an error).
      Fixed in `resampling_centered_pivot_for_inference()` (`inference_ext_exchangeable_resampling_units.R`): with the
      default size and an empty range, the result is NA with reason `subsampling_too_few_units` /
      `m_out_of_n_too_few_units` and a warning pointing to the Wald and randomization tests. The bootstrap is not
      named, because at n = 8 it is NA too: some resamples leave an arm empty. An explicit out-of-range size is still
      an error. Test `tests/testthat/test-subsampling-default-size-too-few-units-is-classed-na.R` (8 pass); NEWS: Bug
      fixes.
    - 7 x the documented refusal of `edi_rand_bootstrap()` at a nonzero delta on incidence. New harness constraint
      `constraint_rand_bootstrap_incidence_nonzero_delta` marks these `unsupported`.
    - 4 x `initialize` generated without `des_obj`. New constraint `constraint_initialize_requires_des_obj` marks them
      `invalid_registry`.
    Regenerating the cases confirms the 11 are now classified, with no other status changes. Harness smoke tests
    16/16. Left: an ALL sweep on `main` that runs to the end (the `capture_call()` interrupt fix above), then triage
    of the other targets the same way; the Done-when is unchanged.
  - Rechecked 2026-12-22: all 16 harness smoke tests pass. Scheduled run 50763270606 skipped this job because
    the relevant code was unchanged. The nightly now starts with fresh results and separates the curated
    summary from the ALL summary so an interrupted ALL sweep cannot report the curated counts.
  - 2026-12-23: the nightly design-method sweep uses a receiver of the requested class for all 27 registered
    concrete designs, including observational designs with supplied exposure. Enrollment calls start with an empty
    design, single-response calls pass a scalar, and mutating cases use independent receivers. The design-only
    sweep against the installed package ran 357 cases: 256 passed, 25 constructor cases were classified as
    invalid registry entries, and 76 errors remain (56 stale `transform_y` signatures, 18 `set_m` calls,
    and two blocked-cluster `add_all_subject_matched_pair_ids` calls). Verify the full scheduled sweep after
    fixing those remaining registry and fixture-state cases.
  - Follow-up 2026-12-23: resolved the design-only sweep. The contract extractor now requires assertions to
    refer to a formal argument and records the `transform_y` callback. Block setters use the correct
    receiver state and the blocked-cluster fixture's randomization strata. Constructors run through
    `$new()` with fixture defaults and the arguments under test. The 27-design sweep produced 341 passing
    cases and 19 unsupported cases with explicit reasons, with zero unexpected errors or invariant failures.
    All 16 harness smoke tests passed. The 671-case `InferenceAllSimpleAverageDiff` sweep had seven
    bootstrap calls exceed the local three-second cap. All seven passed on retry with the nightly limit
    (4.1–7.3 seconds each). The full scheduled ALL sweep and its gating change remain open.

<a id="todo-19"></a>
<!-- pre-split-id: 1.0.6/24; 2026-11-25 -->

- [ ] TODO-19 (added 2026-11-15, agent, owner request to allowlist the remaining path-audit gaps with TODO citations;
  found by `R/dev_tests/compare_path_audits.R` after the 2026-11-12 path-audit gap regeneration batch): **trace why 29
  nonestimability-defaults rows that HEAD's `path_audits_nonestimability_defaults.csv` still lists are gone from every
  canonical results CSV.** None of these (class, function_run) pairs is in any `comprehensive_tests_results_nc_1_*.csv`,
  nor in the pre-merge backups from 2026-11-03 on, and fresh runs of the current runner do not emit them (the 2026-11-12
  KKGEE / KKGLMM slices have no nonparametric-bootstrap rows), so the batch did not remove them. They are allowlisted as
  `row_removed` under this TODO (`todo24_v106_*` rows in `path_audits_regression_allowlist.csv`):
  - Bartlett LR p-value: `InferenceCountHurdlePoisson`, `InferenceOrdinalPropOddsRegr`, `InferenceOrdinalStereotypeLogitRegr`.
  - `InferenceOrdinalKKGEE` (bootstrap basic / BCa CIs and p-values, symmetric p-value, m-out-of-n, subsampling) and
    `InferenceOrdinalKKGLMM` (bootstrap CIs, m-out-of-n CI, `compute_rand_two_sided_pval` with and without delta = 0.5;
    the current runner emits only the `(custom)` rand p-value for it).
  - `InferenceOrdinalAdjCatLogitRegr` studentized bootstrap CI.
  - `compute_rand_confidence_interval` (and `(custom)`): `InferencePropKKQuantileRegrOneLik` (the release_v1_1_0.md TODO-25
    stopgap makes it fail loudly), `InferenceSurvivalCoxPHRegr`, `InferenceSurvivalStratCoxPHRegr`,
    `InferenceSurvivalKKLWACoxPHOneLik`, `InferenceSurvivalKKStratCoxPHOneLik`.
  - For each, find the change that stopped the runner emitting it (registry exclusion, support gate, a NEWS 1.0.5 refusal)
    and either cite that change in the allowlist row or restore the method. A pair the package still advertises but the
    runner skips is a harness gap, not an accepted change.
  - Done when: every `todo24_v106_*` allowlist row cites its real cause (or is removed because the rows came back), and the
    defaults CSV is regenerated without those rows.
  - Audit 2026-12-03: the six canonical files still omit the 29 pairs above. Nine other pairs covered by the old broad
    regexes have observations, including 900 ordinary KKGEE randomization p-values. Replaced those broad exceptions with
    exact method sets and recorded the originating changes. The five plain randomization-CI refusals are deliberate scale
    checks (`c289adfa9` for Cox and v1.1.0 TODO-25 for KK quantile). The 20 Bartlett and ordinal resampling omissions are
    timing-gated coverage gaps (`553ad5f4`, `9a91ce91`, `6a9aa13b`, `f594f18a`, `e748f16f`). The four custom Cox omissions
    shared the plain-CI capability gate (`71d12184`). The runner now allows the standalone mean-difference interval on those
    Cox design objects and checks the custom object's own capability. On a 30-subject survival fixture the updated branch
    emitted both custom results, including finite CI bounds of 0.00746 and 1.27300, using a pre-existing package and an R
    callable for the custom statistic.
  - Regenerated the defaults with the production classifier from all six canonical files (4,421,422 attempts, 3,439
    class/procedure pairs, counting rule `2026-10-23`). The 29 stale rates are gone. Leave this item open for canonical
    coverage of the 24 runnable pairs. The timing-gated cases need filtered `bartlett`, `bootstrap`, and `rand` reruns with
    `COMPREHENSIVE_FORCE_SLOW_PATHS=1`. The Cox cases need `rand_custom` reruns of the corrected harness, whose standard
    custom-statistic setup compiles C++ source. Rerun and merge by case and provenance before retiring the coverage exceptions.
  - Status 2026-12-03 (agent, second pass): no change. What is left is filtered comprehensive_tests reruns
    (`COMPREHENSIVE_FORCE_SLOW_PATHS=1` for the bartlett / bootstrap / rand slices; `rand_custom` for the Cox
    classes) and a merge into the canonical CSVs. Agents may not launch those runs, so this waits for an owner
    or CI run.
  - Rechecked 2026-12-22: removed the obsolete broad ordinal resampling exception that reappeared in the
    2026-12-07 merge (353d7f3d). The two class-specific entries still name the exact timing-gated procedures.
    Four exact rules now also recognize their legacy method names. Against the pre-regeneration defaults
    at `0c7cb355^`, this accounts for 12 already-explained removals and leaves 31 other worsenings visible.

<a id="todo-20"></a>
<!-- pre-split-id: 1.0.6/25; 2026-11-25 -->

- [ ] TODO-20 (added 2026-11-15, agent; owner accepted these into `comprehensive_results_audit_baseline.csv` the same day):
  **investigate the 90 results-audit findings accepted after the 2026-11-12 path-audit gap regeneration batch.** Most are
  rows the batch made visible for the first time: `InferencePropGCompMeanDiff` (26 low_coverage, 17 pval_miscalibration;
  its proportion rows were regenerated on all seven designs), the AllSimple proportion rows moved out of
  `..._filtered_class-Inference_AllSimpleAverageDiff_..._AllSimpleWilcox.csv` into the main CSV (AverageDiff 6 + 4,
  Wilcox 5, MeanDiffPooledVar 2), and ordinal `InferenceOrdinalKKGLMM` (3 + 12) / `InferenceOrdinalKKGEE` (3). The rest
  (CountKKGLMM 2, IncidKKGCompRiskDiff 4, ContinKKRobustRegrOneLik 2, and one each for CountKKHurdlePoissonOneLik,
  IncidKKCondLogitOneLik, IncidKKGEE, OrdinalContRatioRegr) sit in files the batch did not touch; check whether they are
  borderline FDR calls moved by the larger number of tests corrected together. The same baseline rewrite dropped 31
  findings that no longer occur. Also look at KKGLMM on KK21stepwise: the 2026-11-12 rerun turned 169 diamonds results
  into NA (`numeric_instability`) with none going the other way.
  - Already tracked elsewhere: `InferenceContinKKRobustRegrOneLik` (`release_v1_1_0.md` TODO-172, Wald oversized at
    n = 50) and `InferenceIncidKKCondLogitOneLik` (`release_v1_1_0.md` TODO-177, gradient test oversized); fold their
    findings into those TODOs rather than re-investigating them here.
  - Done when: each class above has a cause (real miscalibration with its own TODO, or an accepted limitation in NEWS /
    roxygen), and the baseline rows are re-justified or removed.
  - Audit 2026-12-03: comparing `5e250fbd` with its parent by key recovers exactly 90 additions and 31 removals. All 90
    still reproduce on the six canonical files. Removing the newly exposed class/response groups and recomputing
    Benjamini–Hochberg on the remaining candidates leaves all 12 untouched-file findings flagged (adjusted p-values
    0.000082–0.02281). The additional tests alone do not explain those findings.
    - Proportion G-computation: all 7,200 nonparametric and 9,000 Bayesian studentized null intervals were invalid,
      as were the corresponding p-values. The rows predate the SE fix (v1.0.6 TODO-88). Its focused regression passes
      90 assertions and the four stale results are now covered by explicit expiry rules. Subsampling and m-out-of-n
      had 7,150 failed attempts apiece but both returned finite intervals on current `~1` and `~.` fixtures. BCa and
      jackknife mixtures of valid and invalid bounds and the remaining finite coverage deviations need a matched-case
      rerun. The variance fallback question is already tracked in [TODO-155](#todo-155).
    - AllSimple proportion: AverageDiff's worst coverage is concentrated in 136–140 invalid calls out of 690
      attempts per bootstrap variant. Its two Wald aliases and MeanDiffPooledVar's two Wald aliases cover 97.5% with
      no invalid intervals. Wilcox's jackknife had 998/998 invalid intervals because it is unsupported for the
      Hodges–Lehmann estimate. The runner now consults the jackknife capability and a stale-row rule covers those
      placeholders. Its two Wald aliases cover 97.1% and the historical randomization intervals cover 98.1–98.4%;
      both plain and custom randomization intervals are now refused for this response by the respective registries.
    - Ordinal KK: KKGEE's custom p-value rejects 66/1,350 at .05, but 43 p-values equal one at `r = 151`, including
      41/450 under FixedBinaryMatch. The continuous-uniform diagnostic is picking up upper-end mass. Its Wald and
      asymptotic aliases share a 58/816 rejection count. KKGLMM's Bayesian percentile and Wald CIs cover 77.6% and
      84.8% over 362 attempts, with 33 invalid attempts per method. On diamonds/KK21stepwise, the 2026-11-12 records
      contain 435 `numeric_instability` rows spanning 23 methods, including 16 point estimates and 123 jackknife
      calls. The old overlapping rows required to isolate the original 169 transitions are absent from the current
      snapshots. Refit this slice alongside the scaling investigation in [TODO-53](#todo-53).
    - Untouched groups: the two CountKKGLMM p-values both reject 8/38, and CountKKHurdlePoissonOneLik rejects 6/38.
      The incidence KK CondLogit, KK G-computation and KK GEE findings are upper-tail deviations with observed size
      0–0.04 in 50 attempts each. The ordinal continuation-ratio finding is similarly driven by the upper tail
      with 30/512 rejections. Repeat these small slices using the original design and p-value support before treating
      the continuous-uniform departures as size defects. The continuous robust BRT CIs cover 41/51. Routed those
      and the conditional-logit BRT p-value to v1.1.0 TODO-172 and TODO-177 respectively, alongside the distinct
      Wald and gradient evidence already tracked there.
  - Kept the baseline findings pending case-matched regenerated results. The audit counts unavailable or invalid
    intervals as misses, so use attempt and invalid counts alongside conditional coverage when rerunning a cell.
  - Status 2026-12-03 (agent, second pass): no change. Every remaining step is a case-matched comprehensive_tests
    rerun of the named slices, which agents may not launch. It waits for an owner or CI run, then the baseline
    rows are re-justified or removed.
  - Rechecked 2026-12-22: 66 of the original 90 exact finding keys remain in the committed acceptance
    ledger (33 interval coverage, 33 p-value calibration). Replaying the audit against the six current local
    canonical files produced 3,070 findings, none sharing an exact key with the 3,842 ledger entries.
    The result files now use unified procedure labels, e.g. `compute_pval:wald` where the ledger uses
    `compute_wald_two_sided_pval`. Match procedure labels and case provenance before concluding that an
    original finding disappeared. The accepted ledger has not been regenerated.

<a id="todo-21"></a>
<!-- pre-split-id: 1.0.6/27; 2026-11-25 -->

- [x] TODO-21 (added 2026-11-16, agent, owner request; found by calibration campaign 2026-11-15-e36c7710, confirmation
  pending): **`InferenceIncidKKCondLogitGLMMOneLik`: likelihood-ratio and score tests oversized at n = 50 on matched
  designs, and the LR test disagrees with its own CI.** Null, `~.`, n = 50: LR size 0.188 (BinaryMatch), 0.198 (KK21),
  0.180 (KK21stepwise), against a 0.10 cap, while LR CI coverage is 0.99-1.00; score size 0.286 (BinaryMatch).
  - Why it looks like a bug, not small-sample noise: a test that rejects 19% of the time paired with an interval that
    covers the null 99-100% of the time means the CI is not the inversion of the test (compare TODO-26). Check whether
    the LR p-value and the LR CI use the same null fit (`fit_null`) and the same reference distribution; the model was
    rewritten in v1.0.4 (conditional logit on discordant pairs plus a reservoir logit, TODO-187).
  - Done when: the cause is found; either fixed (the cells pass the calibration gate) or accepted with a reason and rows
    in `R/dev_tests/calibration/calibration_study_accepted.csv` citing this TODO.
  - Cause found and fixed 2026-11-27 (agent): a bug, not small-sample behaviour. The model has no variance component
    any more (stacked `glm.fit`, clogit on discordant pairs + reservoir logit). During LR / score CI inversion the
    null refits are warm-started from the previous one (`InferenceExtLikelihoodTestMemoization` wrapper). Near a
    quasi-separated profile (BinaryMatch rep 1: 12 discordant pairs, delta = -6.58) `glm.fit` jumped to |coef| ~ 1e15,
    exact neg_loglik 1.9e15, yet reported `converged = TRUE` (binomial's clamped mu makes its deviance stationary).
    That fit passed `edi_null_refit_usable()`, seeded every later refit, and its delta = 0 refit was memoized in the
    eval cache, so the p-value computed after the CI (the harness order) was exactly 0 while a fresh object gave
    0.23. Fix in `fit_clogit_reservoir_logit()` (`inference_incidence_KK_cond_logit_glmm_abstract.R`): a fit counts
    only when it is a stationary point of the exact likelihood (max |score| <= 1e-4 sum(wt)); otherwise glm.fit's cold
    start is used. Harness re-run, n = 50, null, `~.`, reps 1-100 (before -> after): BinaryMatch LR size 0.119 (8 p = 0)
    -> 0.015, score 0.318 (14 p = 0) -> 0.015, LR CIs finite 48 -> 62; after the fix KK21 LR 0.091 / score 0.039 / LR
    CI coverage 0.93, KK21stepwise LR 0.080 / CI coverage 0.94. KK21 LR p fresh vs after-CI: 0 of 79 differ.
    Test `test-incid-kk-cond-logit-glmm-null-refit-divergence.R` (fails on the installed pre-fix build); NEWS entry.
  - Still open: confirm the four affected cells at the standard thresholds in the next campaign. Residual, minor: 3 of 79 KK21 score p-values still differ fresh vs after the score CI
    (e.g. 0.105 vs 0.132), flat directions of quasi-separated null fits; no size effect seen (0.038 vs 0.039).
  - Status 2026-12-02 (agent, uncommitted): targeted confirmation on independent seeds passes all 4 accepted cells.
    `run_calibration_study.R` on the working tree (`pkgload::load_all(compile = FALSE)` wrapper; the installed `EDI.so`,
    no `R/EDI/src` change pending), null, n = 50, reps 6001:8000 (2,000 replicates; the campaign drew 1..~1,000 and
    10001+, so these are fresh draws), levels from `analyze_calibration_study.R` with an empty accepted file (cap 0.10 /
    0.90 at n = 50). Size (MCSE) / n finite / CI coverage:

    | cell | `~.` LR | `~.` score | `~.` gradient | `~.` Wald | `~1` LR / score |
    |---|---|---|---|---|---|
    | FixedBinaryMatch | 0.056 (0.007) / 1232 / 0.976 | 0.031 (0.005) / 1228 / 0.981 | 0.064 (0.008) / 998 / 0.980 | 0.000 / 836 / 1.000 | 0.059 / 0.031 |
    | SeqOneByOneKK21 | 0.082 (0.007) / 1438 / 0.950 | 0.057 (0.006) / 1435 / 0.964 | 0.098 (0.008) / 1331 / 0.952 | 0.008 / 1091 / 0.992 | 0.062 / 0.054 |
    | SeqOneByOneKK21stepwise | 0.089 (0.007) / 1491 / 0.944 | 0.063 (0.006) / 1490 / 0.958 | 0.114 (0.009) / 1382 / 0.957 | 0.007 / 1097 / 0.993 | 0.056 / 0.051 |

    The 4 accepted cells (LR on all three designs, score on BinaryMatch; accepted levels 0.225-0.36) are all under the
    0.10 cap (one-sided binomial p >= 0.59), down from 0.18-0.29 in the campaign; coverage 0.94-0.98. Not covered by an
    accepted row: KK21stepwise `~.` gradient 0.114 is 1.6 MCSE above the cap (p = 0.052, not a gate failure at this n;
    KK21 0.098), which the next campaign may screen. Yield of `~.` at n = 50 is 42-75% (Wald 42-55%): the documented
    few-discordant-pairs nonestimability (`joint_likelihood_nonestimable`, |coef| bound; ~12 discordant pairs for 6
    parameters), not this bug; checked on 8 NA replicates. The `~.` Wald is very conservative there (size 0.000-0.008),
    since only fits away from separation survive.
  - Decided 2026-12-11 (owner): removed the four acceptance rows so the next campaign uses the standard thresholds.
    Keep this TODO open until that campaign confirms the affected cells. See [DECISION-v1.0.7-TODO-21](COMPLETED_DECISIONS.md#DECISION-v1.0.7-TODO-21).
  - Closed 2026-12-22. In campaign `2026-12-16-07f89a8a`, wave 20 (results commit `2d95db5`), all four
    previously accepted n = 50 cells completed 1,000 reps and passed the standard gate without an acceptance.
    LR size was 0.060 / 0.091 / 0.075 on BinaryMatch / KK21 / KK21stepwise, and BinaryMatch score size was
    0.035. Coverage was 0.933–0.968. The null-refit divergence regression also passed on checkout sources.

<a id="todo-22"></a>
<!-- pre-split-id: 1.0.6/28; 2026-11-25 -->

- [x] TODO-22 (added 2026-11-16, agent, owner request; found by calibration campaign 2026-11-15-e36c7710, confirmation
  pending): **`InferenceIncidKKNewcombeRiskDiff`: Wald size 0.159, coverage 0.841 at n = 50 on
  `DesignSeqOneByOneKK21stepwise`** (`~.` and `~1` identical; cap 0.10 / 0.90). Not seen on the other KK designs at
  n = 50 so far.
  - Investigate first: the KK21stepwise match/reservoir split at n = 50 (few pairs or a tiny reservoir) and how the
    Newcombe hybrid interval combines the two parts; whether n = 200 passes.
  - Done when: fixed, or accepted as small-sample with a reason and calibration_study_accepted.csv rows citing this TODO.
  - Investigated 2026-11-27 (agent): not a bug and not KK21stepwise-specific. Reproduced on the campaign seeds (400
    reps, null, n = 50): Wald size KK14 0.105, KK21 0.1225, KK21stepwise 0.1225; mean SE 0.126 vs SD of the estimate
    0.149-0.159. Cause: the ~10-subject reservoir (~5 per arm) has a plug-in binomial variance that is biased low and
    correlated with its estimate (reservoir alone rejects 16-22%), and inverse-variance weighting gives it extra weight
    exactly then; the matched part alone is near nominal (0.055-0.088). KK21 designs leave smaller reservoirs (mean 10
    vs 12 on KK14). n = 200 passes (0.047-0.067, 150 reps). Agresti-Caffo-adjusted components give 0.040-0.058 at
    n = 50. No code changed; method choice overlaps v1.1.0-TODO-303 (was v1.0.7-TODO-64).
  - Decided 2026-12-11 (owner): Accepted and documented the measured n = 50 Wald exceptions. The four KK21stepwise rows retain their levels. The treatment-only KK14 and KK21 size exceptions use 0.155 and 0.175, respectively. The Newcombe method remains in v1.1.0 TODO-303.
    See [DECISION-v1.0.7-TODO-22](COMPLETED_DECISIONS.md#DECISION-v1.0.7-TODO-22).

<a id="todo-23"></a>
<!-- pre-split-id: 1.0.6/29; 2026-11-25 -->

- [x] TODO-23 (added 2026-11-16, agent, owner request; found by calibration campaign 2026-11-15-e36c7710, confirmation
  pending): **`InferenceIncidLogBinomial`: score test oversized at n = 1000**, not only at n = 50 (`release_v1_1_0.md`
  TODO-178 and this file's TODO-9 cover n = 50). Null, `~.`, n = 1000: size 0.086-0.091 and coverage 0.911-0.916 on
  `DesignFixedBlocking` (prob_T 0.2), `DesignFixedRerandomization` (0.2), `DesignSeqOneByOneBernoulli` (0.5) and
  `DesignSeqOneByOneiBCRD` (0.2); level 0.0525 (rate rule, order unknown).
  - Why it matters: an excess that does not shrink by n = 1000 is not small-sample anti-conservatism. Suspects: the
    boundary-MLE active-set handling of the null fit (the 2026-11-07 cold-refit fix in `get_likelihood_test_spec()`
    `fit_null`; the profile score p-value is discontinuous where the binding set changes), or a score variance that
    ignores the boundary.
  - Done when: the cause is found and the n = 1000 cells pass, or the owner accepts them with a reason and rows citing
    this TODO.
  - Accepted rows completed 2026-11-21 (coordinator, owner request): 2 confirmed score size cells had no row after wave 24 of campaign 2026-11-15-e36c7710; added citing this TODO, level = the worse of the screening and confirmation values + 3 SE.
  - **Investigated 2026-11-27 (agent): link misspecification at a boundary MLE, not a code bug; the campaign's
    numbers are stale and HEAD is much worse.** Harness reproduction (`cal_study_run_rep()`, campaign seeds 1..R, source
    tree under `load_all(compile = FALSE)`, identical to the installed build on 60 reps; scripts in the session
    scratchpad `t23/harness.R`, `sim.R`, `diag.R`). Null rejection at 0.05:

    | cell (`~.`) | reps | score | LR | gradient | Wald finite | campaign score / LR / gradient, Wald finite |
    |---|---|---|---|---|---|---|
    | FixedBernoulli@0.5, n = 1000 | 200 | 0.318 | 0.215 | 0.192 | 1% | (not flagged) / 0.058 / 0.049, 46% |
    | FixedBlocking@0.2, n = 1000 | 150 | 0.242 | 0.180 | 0.128 | 1% | 0.088 / 0.075 / 0.064, 46% |
    | FixedBernoulli@0.5, n = 200 | 300 | 0.130 | 0.090 | 0.061 | 3% | campaign LR 0.066 |

    `~1` stays nominal (Bernoulli n = 1000: 0.035 for all four tests). The excess grows with n.
    - Cause: the study draws incidence from a LOGISTIC model (`cal_gen_y()`: `plogis(-0.5 + eta)`, eta ~ N(0, 1)), so
      the log-link `~.` model is misspecified, and with Gaussian covariates its MLE sits on exp(X b) <= 1 in almost
      every n = 1000 fit (null fit: median 2 binding rows). Which rows bind depends on the covariate extremes, so the
      estimator is non-regular: RMSE of beta_T_hat 0.074 vs 0.057 for `~1`, and no model-based variance matches it.
      Same covariates and design with correctly specified log-link data (`exp(-1.5 + 0.3 eta)`, interior; own seeds): score 0.055, LR
      0.050, gradient 0.055, Wald 0.052 (200 reps). The kernel fits are correct: full and null negative log-likelihoods
      match a `constrOptim` refit to 1e-4.
    - Why the campaign looked milder: SHA e36c7710 predates the kernel fixes v1.0.6-TODO-162 / v1.0.6-TODO-203 and
      v1.0.7-TODO-47. Then about 54% of `~.` fits were reported at the boundary (Wald finite in 46% of reps), and
      infeasible cold starts dropped covariates. Since those fixes the full `~.` MLE is reached, which exposes the
      misspecification. The score is worse than LR / gradient at boundary null fits (face-restricted information,
      binding set selected from the data). That is the same pattern as v1.1.0-TODO-178 at n = 50.
    - A sandwich variance does not fix it: a hand-computed sandwich score (KKT ignored) rejected 0.22-0.25. So
      `set_likelihood_test_variance("robust")` (v1.1.0-TODO-174) is not a remedy here.
    - Consequence: the next campaign on HEAD will fail the current accepted score rows (levels 0.105-0.12) and newly
      flag LR / gradient at n = 1000 and probably n = 200. `InferenceIncidBinomialIdentityRiskDiff` likely shows the
      same thing (not checked).
    - No package change.
  - Decided 2026-11-27 (owner): (a), give the log-binomial class log-link calibration data via `CAL_DGP_BY_CLASS` (same fix as v1.0.7-TODO-169); see [DECISION-v1.0.7-TODO-23](COMPLETED_DECISIONS.md#DECISION-v1.0.7-TODO-23).
  - Status 2026-11-27 (agent, ruling implemented; no R/EDI change): `CAL_DGP_BY_CLASS` maps `InferenceIncidLogBinomial`
    to the new dgp `incidence_log` (`calibration_fast_tier_common.R`): P(y = 1) = min(exp(-1.2 + 0.2 eta), 0.9). Null
    probabilities: mean 0.34, maximum 0.71 over 200,000 study subjects, so the cap never binds under the null. Effects
    rescaled by 3.114 (`CAL_DGP_SIGN_EFFECT_SCALE`): the class's `~.` null SD x sqrt(n) on these data is 2.705 against
    the logit baseline's 4.343, and the log risk ratio moves 0.2 per unit effect (new `CAL_DGP_STUDY_EFFECT_SCALE`; the
    pre-push / fast-tier sign effect uses 2.3, RR 2, since 3.114 put the sign replicate's gradient CI endpoint on the
    boundary and failed the endpoint check). The cap binds only at n = 50 power50 /
    power80 (12% / 66% of treated subjects); decided 2026-11-28 (owner): keep the cap;
    see [DECISION-v1.0.7-TODO-23b](COMPLETED_DECISIONS.md#DECISION-v1.0.7-TODO-23b). The class's 48 rows of `calibration_study_truths.csv` were recomputed
    (`calibrate_study_truths.R --only InferenceIncidLogBinomial`; no other row changed): `~.` truths now equal the log
    risk ratio (n = 200 power50: 0.376 vs 0.375). Not mapped: `InferenceIncidModifiedPoisson` / `KKModifiedPoisson`
    (Poisson working model with sandwich SEs, no exp(X b) <= 1 constraint, no calibration flag), the G-computation
    risk-ratio classes (logistic outcome model, i.e. the default data's own), `InferenceIncidBinomialIdentityRiskDiff`
    (identity link: would need its own dgp, outside this ruling).
    - Verified with `run_calibration_study.R` (`load_all(compile = FALSE)`, 400 reps, campaign seeds, MCSE ~0.011),
      level 0.05, size of score / LR / gradient / Wald:

      | cell | formula | log-link data (new) | logistic data (old; reps) |
      |---|---|---|---|
      | FixedBernoulli@0.5, n = 1000 | `~.` | 0.060 / 0.060 / 0.060 / 0.060 | 0.318 / 0.215 / 0.192 / - (200) |
      | FixedBernoulli@0.5, n = 1000 | `~1` | 0.052 / 0.052 / 0.052 / 0.052 | 0.035 (all four) |
      | FixedBlocking@0.2, n = 1000 | `~.` | 0.068 / 0.065 / 0.065 / 0.063 | 0.242 / 0.180 / 0.128 / - (150) |
      | FixedBlocking@0.2, n = 1000 | `~1` | 0.060 / 0.058 / 0.058 / 0.058 | - |
      | FixedBernoulli@0.5, n = 200 | `~.` | 0.058 / 0.062 / 0.062 / 0.049 | 0.130 / 0.090 / 0.061 / - (300) |
      | FixediBCRD@0.2, n = 50 | `~.` | 0.107 / 0.049 / 0.051 / 0.025 | campaign score 0.134 |

      FixedBernoulli@0.5 n = 200 power50, coverage of the new truths: 0.944 / 0.943 / 0.950 / 0.932 (`~.`), 0.953-0.955
      (`~1`); power 0.59-0.63. The n = 50 score excess at prob_T 0.2 is the small-sample one of v1.1.0-TODO-178.
    - Accepted rows (`calibration_study_accepted.csv`): the 28 n = 1000 score rows citing this TODO were removed (they
      were levels 0.105-0.12 for logistic data; keeping them would hide a failure on the new data from the
      confirming campaign). The n = 50 FixediBCRD@0.2 score size row now cites v1.1.0-TODO-178, level 0.155 (0.107 + 3
      SE). No fast-tier row cited this TODO.
    - Stays open until a campaign on the new data confirms the n = 200 / 1000 cells pass.
  - Status 2026-12-02 (agent, uncommitted): targeted confirmation on independent seeds; the n = 1000 cells pass on the
    log-link data. Working tree under `load_all(compile = FALSE)` (installed `EDI.so`, no `R/EDI/src` change pending),
    `run_calibration_study.R`, null, reps 6001:8000 (2,000 fresh replicates, not the campaign's 1..~1,000 or 10001+, nor
    the 1..400 of the 2026-11-27 check), procedures Wald / score / LR / gradient (rand left out for time). Level from
    `analyze_calibration_study.R` (rule `unknown` at the largest n: 0.0525 / 0.9475). Size (MCSE ~0.005), score / LR /
    gradient / Wald:

    | cell, n = 1000 | `~.` | `~.` coverage | `~1` |
    |---|---|---|---|
    | FixedBlocking@0.2 | 0.050 / 0.052 / 0.052 / 0.049 | 0.948-0.951 | 0.048-0.051 |
    | SeqOneByOneBernoulli@0.5 | 0.048 / 0.047 / 0.048 / 0.047 | 0.953 | 0.047-0.048 |
    | SeqOneByOneiBCRD@0.2 | 0.055 / 0.051 / 0.052 / 0.053 | 0.945-0.949 | 0.043-0.050 |

    Every one-sided binomial p against 0.0525 is >= 0.32 (worst: iBCRD@0.2 `~.` score 0.055, p = 0.32). Wald finite in
    99.5% of `~.` replicates. Not run (time): FixedRerandomization@0.2 and FixedBernoulli@0.5 n = 1000, FixedBernoulli
    n = 200, and the n = 50 prob_T 0.2 score rows (v1.1.0-TODO-178). No accepted row cites this TODO, so nothing to prune;
    it stays open for the campaign unless the owner rules otherwise.
  - Decided 2026-12-11 (owner): keep this TODO open until the next campaign confirms the affected cells.
    See [DECISION-v1.0.7-TODO-21](COMPLETED_DECISIONS.md#DECISION-v1.0.7-TODO-21).
  - Status 2026-12-15 (agent): campaign 2026-12-14-b0c41456 is the first on the log-link data. Compared with
    2026-11-15-e36c7710 (logistic data), `~.` n = 50 LR / gradient rose above 0.075 in 17-19 cells and the score
    dropped below it in 27. **Not a regression in the fits: the change comes from the data-generating process
    this ruling changed.** No package change.
    - Pooled over designs, `~.` null size of LR / gradient / score in the new campaign: n = 50 0.075 / 0.075 / 0.082,
      n = 200 0.062 / 0.062 / 0.057, n = 1000 0.055 / 0.055 / 0.054. `~1` stays at 0.043-0.055. The excess shrinks
      with n, and the campaign marks the class "pass so far". The 0.075 cut was the comparison's own and is not
      the gate.
    - Same code and same seeds, two kinds of data (installed EDI built after b0c41456, FixedBlocking@0.5, n = 50,
      `~.`, harness `cal_study_*` helpers, reps 1:400 log-link and 1:200 logistic). Size of LR / gradient / score:
      log-link data 0.083 / 0.088 / 0.088 (boundary full MLE in 60% of reps), logistic data 0.036 / 0.031 / 0.107
      (boundary in 96%). The swap from LR / gradient to score is the data. The campaign row is 0.088 / 0.089 / 0.095.
    - The fits are true maxima. An nloptr SLSQP multi-start reference (scratchpad `lb/diag.R`) matches EDI's full
      and null negative log-likelihoods within 6.5e-6 in every rep, and EDI is never below it. The LR statistic
      agrees within 1.4e-5, and no rep changes its decision at 0.05 on either kind of data.
    - Where the excess sits (log-link data): reps with a boundary full MLE reject at 0.123 (LR) / 0.128 (gradient) /
      0.141 (score). Interior reps reject at 0.025 / 0.031 / 0.013. The reference LR shows the same split (0.117 /
      0.025), so this is the chi-squared reference failing at a boundary MLE at small n. That is
      v1.1.0-TODO-189 (a), a method change. On these data the boundary share is still about 60% at n = 50, because
      7 coefficients are fitted to 50 subjects.
    - Separate finding, filed as [v1.0.7-TODO-271](#todo-271): in 14 / 400 reps (3.5%) the null fit at delta = 0
      returns unconverged, so LR, gradient and score are all NA. That is the 2-4% missing p-values in both
      campaigns. None of the 14 would reject (reference p 0.06-0.89), so dropping them raises the LR size from
      0.080 to 0.083.
  - Closed 2026-12-22. In campaign `2026-12-16-07f89a8a`, wave 20 (results commit `2d95db5`), the four
    original n = 1000 adjusted score cells completed and passed without an acceptance (size 0.046–0.058,
    coverage 0.942–0.954). Across n = 200 and 1000, all 528 planned score, LR, gradient and Wald cells
    completed without a size or coverage flag on the log-link data.

<a id="todo-24"></a>
<!-- pre-split-id: 1.0.6/31; 2026-11-25 -->

- [x] TODO-24 (added 2026-11-16, agent, owner request; found by the algorithm-audit re-review of drift issue #8, row L,
  unverified): **Cluster-robust Cox SE: `compute_robust_vcov` still builds risk-set sums by forward subtraction.**
  - Where: `src/fast_coxph_regression.cpp` `compute_robust_vcov` (from ~L544). `r_exp` and `r_x_exp` start at the
    stratum's grand total and subtract each subject that leaves the risk set (~L575-585); `safe_r` clamps the remainder
    at 1e-100.
  - Why it is suspect: commit 96b34122 (2026-10-23) removed this exact pattern from the sibling
    `compute_cox_neg_ll_only` (now ~L105-140), because when one subject dominates `exp(eta - max)` the remainder after
    it leaves is rounding noise. There the line-search objective came out as -509 instead of +363.7 and Newton accepted
    a diverging step. `compute_cox_ll_grad_hess_fast` (~L151) already sums backwards. The same cancellation here would
    corrupt `dk/R_k` and `e_k`, so the Lin-Wei score residuals and the cluster-robust SE. Reached only when `cluster`
    is given (~L897). This is the open half of algorithm-audit catalog note I-6.
  - Investigate first (bounded): build a stratum where one subject dominates (a large-|eta| outlier that leaves the
    risk set early) and compare the cluster-robust SE with `survival::coxph(..., ties = "breslow", cluster = )` with
    and without the outlier. Stop condition: they agree to 1e-6 (the suspicion is wrong; close this with the evidence)
    or they disagree (the bug is real).
  - Fix if confirmed: accumulate `r_exp` / `r_x_exp` in reverse, as `compute_cox_ll_grad_hess_fast` does, and make the
    repro a regression test against `survival::coxph`.
  - Done when: the repro's cluster-robust SE matches `survival::coxph` to 1e-6 with a regression test, or the
    investigation shows no error; NEWS notes any change to cluster-robust Cox SEs.
  - Confirmed 2026-12-03: on the 80-subject clustered fixture plus an early event with covariate 40, the installed
    kernel misses the `coxph` SE tolerance by reaching a maximum absolute SE gap of 1.73e-6. At covariate 80 its
    cluster covariance is infinite with essentially unchanged fitted coefficients. At that imbalance `coxph`'s
    robust residuals also lose precision; the almost-certain early event contributes effectively zero information, so
    the outlier-free fit is the reference. The source now accumulates backward with a moving risk-set maximum and
    expresses the cumulative hazard in that same scale. An R translation matches independently computed event-wise
    scores to 3.6e-15 and reference covariance to 3.6e-7 across covariate values 0, 40, 80 and 150. Extended the
    existing clustered-Cox test with the fitted-kernel cases and added NEWS. Leave open until the new native code
    passes the regression on an authorized build.
  - Status 2026-12-03 (agent): verified natively. The owner's 20:03 unity build compiled the 18:47 source
    of `fast_coxph_regression.cpp`. On it, `R/EDI/tests/testthat/test-coxph-robust-vcov.R` passes 7/7, including
    "a dominant early Cox event leaves stable clustered standard errors" (the old kernel gave an infinite
    covariance at covariate 80). The neighbouring cluster suites also pass:
    `test-coxph-kernel-tied-times-breslow-cluster-robust-vcov-optimizers-and-fixed-reference.R` (23),
    `test-cox-cluster-constrained-sandwich-reference.R` (68) and
    `test-survival-kk-classes-match-stratified-cox-cluster-cox-and-cluster-survreg-references.R` (8). NEWS already
    has the entry.

<a id="todo-25"></a>
<!-- pre-split-id: 1.0.6/32; 2026-11-25 -->

- [x] TODO-25 (added 2026-11-16, agent, owner request; found by the algorithm-audit re-review of drift issue #8, row E,
  unverified): **Randomization tie tolerance scales with the largest replicate, so one blown-up refit can inflate
  p-values.**
  - Where: `R/inference_all_abstract_rand.R` `rand_tie_tolerance` (~L34): `tol = EDI_TIE_REL_TOL * max(|t|,
    max|t0s|)` over the finite draws, used by `rand_tail_counts`, so by the stored-distribution p-value, the affine
    reuse branch and the sequential-MC band.
  - Why it is suspect: one finite but blown-up replicate (a near-separated or near-zero-denominator refit returning
    about 1e7 when typical |t| is about 1) sets the scale for every draw. With `EDI_TIE_REL_TOL = sqrt(eps)` that is a
    tie window of about 0.15, so draws near t count in both tails and p moves toward 1. The error is conservative, not
    anti-conservative, and has not been seen in practice.
  - Investigate first (bounded): count how often a class's randomization draws contain a replicate more than 1e3
    times the median |t0s|, across the calibration-study and comprehensive_tests result runs, and on any hit compare p
    with the current scale against p with a robust scale. Stop condition: no class produces such outliers (close with
    the evidence), or one does (fix).
  - Fix candidate: scale by a high quantile of |t0s| (e.g. the 0.99 quantile) together with |t| instead of the max.
    This keeps the unit invariance and the both-tails tie rule that the TODO-112 reproducibility fix and the
    InferenceOrdinalRidit n = 12 enumeration case need. Re-run those tests.
  - Done when: an outlier-replicate regression test shows p unchanged by a single 1e7 draw, and the TODO-112 and ridit
    tie tests still pass; or the investigation shows no class produces such draws and this is closed with the evidence.
  - Fixed and verified 2026-12-03: an enumerated 12-subject OLS fixture with one covariate nearly collinear with
    two reassigned treatment columns produces finite draws more than 6.2 million times the median absolute draw.
    The old tie window gave p = 0.9394. The lower empirical 99th percentile gives p = 0.9113, matching independent
    QR fits on all 924 assignments. Historical result CSVs contain scalar p-values rather than the draws, so they
    cannot measure the frequency of this defect. A single 1e7 draw already in the upper tail leaves both counts
    unchanged across three response scales. The original max is retained with at most two finite draws to
    preserve roundoff ties in short prefixes. Five focused files passed 134 assertions, including exact Ridit
    enumeration, affine reuse, sequential Monte Carlo, and ordinal CLMM score tests. NEWS added.

<a id="todo-26"></a>
<!-- pre-split-id: 1.0.6/33; 2026-11-25 -->

- [x] TODO-26 (added 2026-11-16, agent, owner request; carries out `new_feature_plans/v1_1_0/cross_platform_reproducibility.md`
  TODO-6): **Optimizer design draws change when the columns of X are reordered, because near-ties are broken by
  rounding and an unstable sort.**
  - Measured 2026-11-15 (1,000 seeded draws each, X vs `X[, perm]`, no code change). Continuous X: 0 draws changed
    in every design. Discrete X:
    - Greedy: 570-767 of 1,000 changed;
    - PairSwitching: 556;
    - GreedyDOptimal: 766;
    - Rerandomization: 0.
    The cause is best-vs-runner-up ties decided by rounding, plus a `std::sort` of bound keys that is not stable. Its
    order differs between libstdc++ and libc++, so the draws also differ across platforms.
  - Fix (C++): a `constexpr` copy of `EDI_TIE_REL_TOL` (`sqrt(eps)`, the R-side tie rule of cross-platform TODO-3).
    Candidates within `tol * max(1, |best|)` count as tied, and the lowest index wins. Use `std::stable_sort`, and
    accept a rerandomization criterion within `tol` of its threshold. Files:
    - `greedy_pairwise_swap_engine.h`
    - `design_fixed_greedy.cpp`
    - `optimal_design_search.cpp`
    - `design_optimal_annealing_search.cpp`
    - `rerandomization_helpers.cpp`
  - Needs a build (owner); agents compile only the touched files (CLAUDE.md).
  - This changes seed-pinned draws once. NEWS records it as a documented default change; bundle it with any other
    draw change in the same release.
  - Done when all of these pass:
    - a discrete-X digest case in `test-cross-platform-reproducibility-digests.R`;
    - an X-vs-`X[, perm]` invariance test (both fail today);
    - the plan's two constructed fixtures: two exactly tied swaps, and a rerandomization criterion 1 ulp from its
      threshold;
    - the same-binary and cross-platform digests, after the fixture is regenerated once.
  - Source and regressions prepared 2026-12-03. The shared swap search finds the exact minimum first, includes its
    tolerance window in pruning and chooses the lowest subject-index pair inside that window. The pair-constrained
    search uses its pair index. Improvements below the tolerance are treated as flat. Annealing proposals near zero
    use the same neutral step and RNG consumption on either side of zero; ties among chains use the first chain.
    Rerandomization applies the tolerance in public objective units on both cutoff samplers and uses the first best-of-k
    draw within tolerance. NEWS and affected help pages cover the draw change.
  - On the installed pre-change binary, reordering the discrete covariates changed 45/64 Greedy, 29/64 GreedyDOptimal
    and 49/64 pair-switching draws, with identical pair IDs. The absolute-difference rerandomization kernel rejects a
    threshold one ulp below the objective. An independent exhaustive R reference with the new swap rule gave 0/64
    changes for all three swap designs, and reproduced their existing continuous digests. The four discrete reference
    digests are in the fixture, along with permutation and one-ulp regression cases. Keep open for an authorized
    native run of those cases, fixture confirmation and cross-platform digest comparison.
  - Status 2026-12-03 (agent): native run done on the owner's 20:03 unity build, which compiled the 18:47-18:54
    design sources. `R/EDI/tests/testthat/test-cross-platform-reproducibility-digests.R` passes 155/155:
    discrete-X column-reordering invariance (4), seed-pinned digests against the committed fixture, including
    the four discrete cases (135), registry coverage (8) and the overwrite guard (8).
    `test-rerandomization-objective-and-draw-paths-reference.R` passes 78/78, including "a cutoff one ulp below
    the objective selects the same first allocation". Still open: (a) the plan's constructed fixture with two
    exactly tied swaps has no dedicated test (the discrete-X cases exercise exact ties, but none checks the
    lowest-index rule directly); (b) the cross-platform digest comparison, which needs the nightly
    reproducibility legs (macOS / Windows) on a build with this change.
  - (a) done 2026-12-07 (agent, uncommitted): the engine-level test already existed (`cpp_tests/optimizer`, "A one-ulp
    tie in a swap round is resolved by subject index", added 2026-12-03); built natively (`test_optimizer`, `-j2`,
    out-of-tree) it passes (4 assertions; the target 114). New design-level test with the plan's constructed
    fixture, `tests/testthat/test-optimizer-design-exact-tie-one-ulp-invariance.R` (6 pass): every covariate row
    twice (exact ties), one covariate moved by one ulp, and Greedy, GreedyDOptimal and pair-switching draws are
    identical; a large change to the same covariate does move them. Not shown failing on a pre-change build (none is
    installed). Left: (b).
  - Done 2026-12-18 (agent): (b) passed. The nightly reproducibility legs ran the cross-platform digest test on
    a9242ad5 (run 49807297159, 2026-12-16) and 07f89a8a (run 50009148987, 2026-12-17). Both commits include the tie
    change and its tests (4801d85d). The digests include DesignFixedGreedy, DesignFixedGreedyDOptimal and
    DesignFixedMatchingGreedyPairSwitching. In both runs, the comparison job reported 5 of 5 legs (macOS, macOS
    OpenMP, Ubuntu, Ubuntu native, Windows) and "All legs agree".

<a id="todo-27"></a>
<!-- pre-split-id: 1.0.6/34; 2026-11-25 -->

- [x] TODO-27 (added 2026-11-16, agent, owner request; found by `test-same-binary-determinism-registry.R`,
  cross-platform TODO-2): **`InferenceBaiAdjustedTKK14` / `KK21` give last-bit different results on the same binary,
  depending on memory alignment.**
  - Cause, verified: the estimate is `d_bar = mean_cpp(y_matched_diffs)`, and `mean_cpp` (`_helper_functions.cpp:65`)
    is `Eigen::Map<VectorXd>::mean()`. Eigen's vectorized reduction adds scalars one at a time until the pointer is
    packet-aligned, so the order of the sum depends on where R allocated the vector. The same 17 numbers gave two
    different means (in the last bit) across 300 fresh copies.
  - Affects every non-resampling output (estimate, summary, asymptotic CI and p-value): seen in 3 of 3 runs, on both
    the rerun and the 1-vs-4-core comparisons. Any `Eigen::Map` reduction (`sum`, `mean`, `dot`, `squaredNorm`) on
    memory R allocated has the same property; Bai is where the sweep saw it.
  - Fix: a fixed-order reduction (a plain scalar loop, or a pairwise sum with a fixed block size) for `mean_cpp`,
    `sum_cpp` and similar helpers. Then grep `src/` for `Map<...>` reductions that feed reported results.
    `scripts/check_thread_determinism.py` could flag them.
  - Needs a build (owner). NEWS: Bai results may move in the last bit.
  - Done when: the Bai entries are removed from `SAME_BINARY_KNOWN_FAILURES` and the same-binary test passes 3 runs
    in a row.
  - Source and regression prepared 2026-12-03. `mean_cpp` and `var_cpp`, both used by matched and reservoir summaries,
    now sum in fixed index order. There is no standalone `sum_cpp`. On the installed binary, 900 fresh copies of
    the same 17 seed-1203 normals produced two distinct means. With a scalar R translation substituted for the two
    helpers, both Bai classes passed three bit-identical reruns and one-versus-four-worker comparisons, including
    randomization, and the helper file passed 12 assertions. The test's Bai exceptions are removed. Source review
    also found direct mapped reductions in `fast_scale_cols.cpp`, `ols_distr_parallel.cpp`, the Greedy and
    rerandomization kernels, and likelihood/GEE expressions. Those paths are outside the demonstrated Bai failure;
    other apparent hits use owning Eigen copies or reduce integer-valued outcomes. NEWS added. Keep open for three
    full same-binary sweeps and the helper test with the updated native build.
  - Status 2026-12-03 (agent): partly verified natively on the owner's 20:03 build, which compiled the 19:00
    `_helper_functions.cpp`. 900 fresh copies of the 17 seed-1203 normals now give one distinct `mean_cpp`
    and one distinct `var_cpp`, equal to the sequential sum. The helper test
    `test-mean-var-cpp-empty-and-singleton-edge-cases-reference.R` passes 12/12. The same-binary sweep was
    restricted to the two Bai classes, since the full sweep needs at least 4 cores and agents are capped at 2.
    Using the test file's own helpers, three separate processes each gave identical reruns and identical 1- vs
    2-core results, and the three processes agreed with each other. Left: three full
    `test-same-binary-determinism-registry.R` runs (1 vs 4 cores, `NOT_CRAN=true`) by the owner or CI. Tick when
    they pass.
  - Done 2026-12-18 (agent): CI ran the full `test-same-binary-determinism-registry.R` four times, all passing:
    the `ubuntu-latest-release` and `ubuntu-latest-release-native` reproducibility legs of nightly runs 49807297159
    (2026-12-16) and 50009148987 (2026-12-17). Each runner has 4 cores and the test passed every expectation, so
    the 1-vs-4-core comparison was not skipped. The macOS and Windows legs skip it by design (Linux only).

<a id="todo-28"></a>
<!-- pre-split-id: 1.0.6/36; 2026-11-25 -->

- [ ] TODO-28 (added 2026-11-16, agent, owner request; found by nightly run 43877847174): **Make KK21 and KK21stepwise
  assignments robust to last-bit floating-point differences across platforms.**
  - What was seen: with the digest test's old response (`y = x1`, an exact covariate), KK21 `w_md5` differed on every
    platform: `7f556fdd…` locally, `170b0370…` (Ubuntu), `621678d5…` (Ubuntu native), `67159e0a…` (both macOS legs),
    `065fd247…` (Windows). Within each leg it did not change with the thread count.
  - Cause of that case: the test input, not EDI. With y equal to a covariate the weight regressions fit perfectly, so
    the weights were ratios of rounding noise (learning l-66ee65e3, 2026-11-16). The test now uses a response with
    real residual variance, and the four fixture rows were rewritten.
  - What remains for this TODO: on real data KK21 still makes two floating-point decisions per step in `assign_wt()`
    (`R/EDI/R/design_seq_one_by_one_KK21.R`): the nearest reservoir subject under the weighted distance
    (`compute_weighted_sqd_distances_cpp()`), and whether it is below the λ-quantile of the bootstrapped distances
    (`compute_bootstrapped_weighted_sqd_distances_cpp()` plus `stats::quantile`). A near-tie still flips on last-bit
    differences (libm, BLAS, FMA contraction on native and Apple arm64 builds), so cross-platform identity is likely
    but not guaranteed.
  - 2026-11-16: nightly run 43896129262 (commit `c9f0a7d6`, new response) passed on all five legs and in the
    cross-leg comparison, so KK21 and KK21stepwise now match the fixture everywhere and need no exemption.
  - Investigate first (bounded): measure how often real
    decisions are near-ties (per-step margins between the smallest and second-smallest distance, and between the
    smallest distance and the cutoff) on the calibration datasets. Close this TODO as "not needed" if the chance of a
    flip per draw is negligible, and document that KK21 is reproducible across platforms except at exact near-ties.
  - Fix, if needed:
    1. Round the normalized weights to a fixed relative grid.
    2. Round each weighted distance and the cutoff to a grid, and compare the rounded values.
    3. Break exact ties by subject index (`which(... == min(...))[1]` already does this once values are equal).

    Rounding makes a split rare, not impossible: the chance per decision is about the cross-platform error divided by
    the grid step, so pick a step 1e4-1e6 times the measured error. The fix changes KK21 draws everywhere, so it needs
    a NEWS entry, regenerated fixture rows and the KK21 comprehensive and calibration slices (gate G4).
  - Done when: either closed after the investigation, or the fix lands and all five nightly legs agree with the
    fixture on both designs.
  - Investigation 2026-12-03 (agent): **the fix is needed, but only for discrete covariates.** The two distance
    kernels were wrapped to record every KK21 matching decision, then 25 seeds x n = 200 were run per cell on the
    installed build. Continuous response; covariates either continuous (3 normal / exponential + 1 binary) or
    discrete (binomial(3), binary, 1-4 uniform). Measured: the relative margin between the nearest and
    second-nearest reservoir distance, and between the nearest distance and the lambda-quantile cutoff.
    - Continuous X (KK21 and KK21stepwise, 3,250 decisions each): no margin below 1e-6. Smallest nonzero
      nearest-neighbour margin 3.9e-4 (stepwise 2.9e-5); smallest cutoff margin 7.8e-4 (6.0e-4). A last-bit flip
      is negligible here, which matches the five green nightly legs on the continuous-X fixture.
    - Discrete X (both designs, 3,250 decisions each): besides exact ties (1,360 nearest-neighbour, 333 cutoff,
      which are deterministic), 1.8% of nearest-neighbour decisions and 4.7% of cutoff decisions have a margin
      in (0, 1e-12). The smallest is 1.1e-16, i.e. mathematically equal values that rounding split by one ulp. With
      about 130 decisions per n = 200 draw, almost every draw holds several such coin-flips, so cross-platform
      identity of KK21 / KK21stepwise draws on discrete covariates is not reliable.
    - Fix (not applied): compare with `EDI_TIE_REL_TOL` (`helper_math.R`), as v1.0.7-TODO-26 does for the
      optimizer designs. Reservoir distances within `tol * max(1, d_min)` of the minimum count as tied (the first
      index wins), and the match needs `d_min < cutoff - tol * max(1, cutoff)`, so near-equality is treated like
      exact equality (no match, as `<` does today). Continuous-X draws stay identical, since their margins are
      >= 2.9e-5 against tol = 1.5e-8. Not applied because the same decision is duplicated in the new C++
      randomization replay (`src/kk21_replay.cpp`, lines ~250 and the lambda-quantile branch; v1.0.7-TODO-226,
      added 2026-12-03) and its `engine = "r"` twin. All three must change together, and the replay's
      bit-identity tests must be rerun. That is a coordinated three-path change to code that landed today, so it
      is left for a session that owns TODO-226's files. It
      then needs a discrete-X digest row for KK21 / KK21stepwise, NEWS (draws move on discrete covariates) and
      an owner build. Measurement script: `margins.R` in this session's scratchpad (wraps
      `compute_weighted_sqd_distances_cpp` / `compute_bootstrapped_weighted_sqd_distances_cpp`).
  - Fix applied 2026-12-18 (agent, uncommitted until the owner's build): both paths changed together.
    `assign_wt()` (`design_seq_one_by_one_KK21.R`, also used by KK21stepwise and the `engine = "r"` replay) and
    `kk21_replay_draws_cpp()` (`src/kk21_replay.cpp`, via `edi_search::objective_relative_tolerance` from
    `design_objective_tolerance.h`) treat reservoir distances within `EDI_TIE_REL_TOL * d_min` of the minimum as tied
    (the first reservoir subject wins). They match only if `d_min < cutoff - EDI_TIE_REL_TOL * cutoff`. The tolerance is
    relative, not `tol * max(1, d)`: nearest-neighbour squared distances are often well below 1, and an absolute
    1.5e-8 window there could merge genuinely different continuous distances. Roxygen, the Rd and NEWS (Changes that
    alter results) describe it.
    - Verified without a relink: `load_all(compile = FALSE)` on the owner's 15:52 `EDI.so`, with the edited replay
      `sourceCpp`'d against that `EDI.so` and assigned into the namespace. `engine = "r"` and `"cpp"` give identical
      draws on discrete and continuous X for both designs. `test-kk21-stepwise-replay-randomization-uses-replay-pairs.R`
      (all 7 tests, including both C++-vs-R identity tests) passes, as does
      `test-kk21-replay-pairs-depend-only-on-responses-and-cutoff.R`. The same harness on HEAD's R and C++ also passes,
      so the harness is sound. (A first harness that compiled the distance kernels itself disagreed at HEAD too,
      because of FMA contraction; see learning l-0c9ad0f2.)
    - New regression: 4 discrete columns, response depending on them, n = 40. On the old code, reordering the
      columns changed the allocation at 4 of the first 12 seeds (KK21 at 7 and 12, stepwise at 9 and 11). On the new
      code it changed none in 150 seeds x 2 designs. `test-cross-platform-reproducibility-digests.R` gained "KK21
      allocations and draws are invariant to reordering discrete covariate columns" (seeds 7 and 9: fails 2/4 on the
      old code, passes on the new) and `DesignSeqOneByOneKK21.discrete` / `KK21stepwise.discrete` cases (`w_seq_md5`,
      `w_md5`; 4 fixture rows added, no existing row changed, so the continuous-X KK21 digests are unchanged).
      All 5 tests of that file pass (147 expectations in the digest test).
    - Left: the owner's build with the new `kk21_replay.cpp`, then the five nightly reproducibility legs agreeing with
      the new fixture rows (Done when). The KK21 comprehensive / calibration slices (gate G4) only move on discrete
      covariates.
  - Rechecked 2026-12-21: the digest suite passes with checkout R sources and the existing library
    (`pkgload::load_all(compile = FALSE)`). The installed library predates the edited replay kernel,
    so this confirms the local allocation fixture and leaves native replay and cross-platform CI verification open.
  - Rechecked 2026-12-22: the owner's 11:14 build includes the native tie tolerance. The digest suite and
    both replay regressions pass, including a new discrete-covariate parity check for KK21 and KK21stepwise
    with observed and shifted-null outcomes. Bounded the native tie scan by the minimum's index and moved it
    into the match branch. That final scan change needs a build, followed by cross-platform CI.
  - Rechecked 2026-12-23 (agent):
    - The two KK21 decisions above are done. Nightly 51289336714 (commit `b957024d`, which has the final scan) passed on
      all five legs and in the cross-leg comparison. The uploaded digests of `KK21`, `KK21stepwise` and their
      `.discrete` cases (`w_md5`, `w_seq_md5`) are the fixture values on every leg.
    - Found: the KK14 rule had the same defect, and KK21 / KK21stepwise use it until `2 * (p + 2)` responses are in
      (`assign_wt()` in `design_seq_one_by_one_KK14.R`; branch 1 of `kk21_replay.cpp`). It compared raw distances.
      Differences of integer covariates are exact, but on a decimal grid (0.1, 0.2, ...) they are rounded, so equal
      Mahalanobis distances split by an ulp. Kernel simulation, 9,800 decisions per covariate type: nearest and second
      nearest differ by a relative (0, 1e-12) in 412 decisions (4.2%) on a 0.1 grid, 3 on integers, 0 on normal X.
      Dividing every covariate by 10, which leaves Mahalanobis distances unchanged, changed the pairs in 11 of 30
      data sets (n = 40), for KK14 and for KK21 without responses.
    - Fix, uncommitted: both places use the same relative tolerance, with the cutoff test written
      `T_min < cutoff * (1 - EDI_TIE_REL_TOL)`; `cutoff - tol * cutoff` is NaN at `lambda = 1`, where the cutoff is
      infinite. Continuous X is unaffected: over 19,600 decisions the smallest margins are 1.6e-5 (nearest) and
      2.8e-5 (cutoff) against a tolerance of 1.5e-8. Roxygen, Rd and NEWS updated.
    - Tests: a rescaling-invariance test and a `DesignSeqOneByOneKK14.decimal` case (2 new fixture rows, no existing row
      changed) in `test-cross-platform-reproducibility-digests.R`; a C++-vs-R replay test on KK14-rule near-ties in
      `test-kk21-stepwise-replay-randomization-uses-replay-pairs.R`, which fails with the old C++ kernel.
    - Left: the owner's build with the new `kk21_replay.cpp` (until then the installed C++ replay and the R rule can
      disagree on such ties), then the five nightly legs agreeing on the `KK14.decimal` rows. The gate G4 slices for the
      KK designs are not rerun.
  - Second, independent check 2026-12-23 (agent), on the installed build (2026-12-23 01:33), which has the KK21 fix
    (commit `444db56f`) but not the KK14 one:
    - Nightly 51151339880 (`602c6f98`) is a second run where all five legs and the cross-leg comparison passed. In the
      leg CSVs of both runs every KK21 / KK21stepwise digest equals the fixture at every thread count tried.
    - The digest test file, the stepwise replay file and
      `test-kk21-replay-pairs-depend-only-on-responses-and-cutoff.R`, run before the KK14 test cases above were
      complete, had no failures and no skips.
    - Perturbation, n = 60, live R allocation: distances multiplied by 1 + u, |u| <= 4e-16, bit-equal distances kept
      equal. Integer covariates: with the tolerance set to 0 the allocation changed for 45 of 60 seeds (KK21) and 38 of
      50 (KK21stepwise); with it, 0 of 60 and 0 of 50. Reordering the columns changed 7 and 7 without it, 0 and 0 with
      it. Normal covariates (22 and 23 seeds): the tolerance changed no allocation.
    - KK14 rule without its fix, two covariates on a 0.1 grid, 40 seeds: 153 of 3,118 decisions were near-ties (relative
      margin below 1e-12), and the perturbation changed 2 allocations. Integer covariates gave none in 9,360. This
      confirms the KK14 finding above, so the item stays open for that build and nightly.
  - KK14 fix checked 2026-12-23 (agent), new `kk21_replay.cpp` compiled alone and swapped into the namespace:
    - R rule and C++ replay give identical assignments and pairs for KK21 and KK21stepwise on 0.1-grid near-ties, at
      `lambda` 0.5 and 1 (2 data sets each, 20 draws per case).
    - The new `KK14.decimal` digests are right: the old rule on the same covariates in integers (exact differences)
      gives these two digests. On the 0.1 grid the old rule gave two others, so seeded assignments on such covariates
      do change for existing users; NEWS says so.
  - Rebuilt-package check 2026-12-23 (agent): the owner's 23:32 build of commit `860396c5` has the KK14 fix in both the R
    rule and the C++ replay. Against that installed package, with no kernel swap, the digest file (186 expectations), the
    stepwise replay file (2,331, including the KK14 near-tie parity test) and the three KK14 bulk files pass with no
    failures or skips. The owner's build is therefore done. Left: five nightly legs agreeing on the `KK14.decimal` rows
    in a run on `860396c5` or later, and the gate G4 slices for the KK designs.

<a id="todo-29"></a>
<!-- pre-split-id: 1.0.6/37; 2026-11-25 -->

- [x] TODO-29 (added 2026-11-17, agent, owner request; noticed by the 2026-11-17 algorithm-research triage of run
  43925959437 while reviewing the ridit findings, unverified): **Ridit DeLong SE returns 0, not NA, when an arm
  has a single subject.**
  - Where: `src/fast_ridit_analysis.cpp` `ridit_delong_se_from_scores` (~L117: `if (n_t < 2 || n_c < 2) return 0.0;`)
    and its R twin `R/inference_ordinal_ridit.R` `ridit_delong_se` (~L12: `return(0)`), which
    `InferenceOrdinalRidit` uses for `s_beta_hat_T` (~L284).
  - Why it is wrong: the DeLong structural-components variance is var(V10)/n_T + var(V01)/n_C; with one subject in an arm
    that arm's sample variance (denominator n - 1) is undefined, not zero. Returning 0 makes the Wald z infinite, so the
    asymptotic p-value is 0 and the CI has zero width whatever the data: wrong output, where `NA` (as already returned for
    an empty arm) is the defined answer.
  - Investigate first (bounded): confirm with a 1-vs-k ordinal dataset that `InferenceOrdinalRidit`'s asymptotic
    p-value and CI come out as 0 / a point. Stop condition: they do (fix), or a downstream guard already turns SE = 0
    into NA (close with the evidence).
  - Fix: return `NA_real_` in both functions for n_T < 2 or n_C < 2, so the existing NA path (as for an empty arm)
    applies; keep the two in step. Add a regression test for n_T = 1 and n_C = 1; NEWS: ridit asymptotic results become
    NA instead of p = 0 when an arm has one subject.
  - Done when: both functions return NA for a single-subject arm, the regression test passes, and the ridit
    randomization / bootstrap paths (which do not use this SE) are unchanged.
  - Verified the downstream Wald guard on the checkout with 1 treated/9 control and 9 treated/1 control.
    The estimates were finite (−1/3 and 1/3), and both the p-value and both CI endpoints were NA in each case.

<a id="todo-30"></a>
<!-- pre-split-id: 1.0.6/38; 2026-11-25 -->

- [x] TODO-30 (added 2026-11-17, agent, owner request; found by the 2026-11-17 algorithm-research triage of run
  43925959437 and checked against the code): **Remove the unreachable `robust_negbinreg` fallback in KK21stepwise count
  weights.**
  - Dead path: `DesignSeqOneByOneKK21stepwise` count weights never reach `compute_weights_KK21stepwise_count`
    (`R/design_seq_one_by_one_KK21_stepwise.R` ~L349): the dispatcher returns `kk21_stepwise_negbin_weights_cpp` when
    `!count_use_speedup` (~L283) and the continuous-weights path when `count_use_speedup` (~L268) first, and nothing
    else calls the method. Its body is the only caller of `robust_negbinreg` (`R/helper_robust_regression.R` ~L233,
    `MASS::glm.nb` with a column-drop retry).
  - Entry rule: this is a cleanup, not a wrong-output fix, so keep it to what changes nothing users see. Remove
    `compute_weights_KK21stepwise_count` and any test that calls it directly
    (`R/dev_tests/testthat_bulk/test-kk21-stepwise-design-count-and-ordinal-weight-selection-reference.R`,
    `...-compute-weights-dispatcher-speedup-branches-reference.R`: keep their dispatcher assertions). Do **not** delete
    `robust_negbinreg` itself in v1.0.6: it is exported (`NAMESPACE`, `man/robust_negbinreg.Rd`), so deleting it is a
    user-facing API change. Instead mark it deprecated (`.Deprecated()` pointing at `fast_negbin_regression_with_var`,
    roxygen `@keywords internal` / deprecation note) and schedule its removal for v1.1.0.
  - Registries: regenerate the `R/dev_tests` CSVs that list the removed method or the deprecation
    (`comprehensive_suite_*`, `public_api_inventory.csv`, `public_argument_*`, `coverage_gap_registry.csv`) and keep
    `test-robust-negbinreg-column-drop-retry-reference.R` passing (it tests the still-exported function).
  - Inventory: drop the `robust_negbinreg` row's dead-code verdict once removed (or mark it deprecated), per
    `metadata/audits/algorithm_inventory.csv` (check 4 flags a row whose symbol disappears).
  - Done when: `compute_weights_KK21stepwise_count` is gone, KK21stepwise count weights are unchanged (same seeds give
    bit-identical designs), `robust_negbinreg` still works with a deprecation warning, the registries and inventory are
    current, and NEWS records the deprecation.
  - 2026-12-03: removed the private fallback and deprecated the exported helper without changing its
    fit. The replacement is documented in NEWS and removal is scheduled under v1.1.0-TODO-297.
    The three focused files passed 66 expectations; six seeded assignments and pair structures
    were bit-identical before and after, across both count speed settings. Updated the algorithm
    inventory and coverage note. The full generated registry refresh remains open.
  - Status 2026-12-03 (agent): the registry item needs no regeneration. `compute_weights_KK21stepwise_count` was
    a private method, and it appears in no generated CSV (`grep` over `R/dev_tests/*.csv` and `*.R`: only a
    comment in the dispatcher test). `robust_negbinreg` is still exported, so its `public_api_inventory.csv` and
    contract rows stay valid. `coverage_gap_registry.csv` and `algorithm_inventory.csv` already carry the
    deprecation. Any remaining drift in the generated CSVs is regenerated by the pre-push hook
    (`drift_artifacts.sh regenerate`) on the next push. All "Done when" items are met.

<a id="todo-31"></a>
<!-- pre-split-id: 1.0.6/39; 2026-11-25 -->

- [x] TODO-31 (added 2026-11-17, agent, owner request; found by the 2026-11-17 algorithm-research triage of run
  43925959437 and checked against the code): **Rename `invert_gradient_ci_uniroot`: it never calls `uniroot`.**
  - The private `InferenceExtCIInversion` method (`R/inference_ext_ci_inversion.R` ~L150) builds the gradient-test
    p-value function and inverts it with `pval_invert_ci_cpp` (C++ Wald-seeded exponential bracketing, then bisection,
    with the TODO-174 jump guard). The name says Brent / `uniroot`, which misled the algorithm inventory (its
    log-binomial row said Brent until 2026-11-17).
  - Rename to `invert_gradient_ci_bisection` (or another name the owner prefers). It is a private R6 method, so no
    user-facing change. Touches: the definition and its roxygen mention (`inference_ext_ci_inversion.R` ~L9, ~L150);
    callers `inference_continuous_KK_ols_one_lik.R` ~L139, `inference_incidence_log_binomial.R` ~L392,
    `inference_all_abstract_asymp_lik.R` ~L317; tests `R/EDI/tests/testthat/test-ext-ci-inversion.R` and
    `R/dev_tests/testthat_bulk/test-asymp-lik-gradient-ci-inversion-guards-reference.R` (+ the comment in
    `...-compute-likelihood-test-two-sided-pval-unavailable-reason-reference.R`); regenerate
    `R/dev_tests/testthat_bulk/fixtures/inference_component_registry_baseline.csv`, which lists method names.
    `grep -rn invert_gradient_ci_uniroot R/ python/` must come back empty except history.
  - Done when: the method is renamed everywhere, the registry baseline is regenerated, and all affected tests pass with
    results unchanged (a pure rename).

<a id="todo-32"></a>
<!-- pre-split-id: 1.0.6/40; 2026-11-25 -->

- [x] TODO-32 (added 2026-11-17, agent, owner approved; from the algorithm-research triage of run 43925959437, finding
  `clmm-ordinal-mixed-fit#43925959437.1`, see `audits/research_triage_drafts.md`): **KK CLMM/GLMM Bayesian-bootstrap
  replicates: check clmm's per-observation weight semantics**
  - Step 1 (bounded): for one KK ordinal dataset and one Bayesian-bootstrap weight draw, evaluate clmm's weighted
    -logLik and a direct sum_g w_g log integral (same theta, 20-node GH) and compare; also compare replicate
    beta_hat_T between the two objectives over 200 draws at n in {50, 200}.
  - Done when: either the objectives agree (close as not a bug) or they differ and the owner rules on the intended
    weighting; if a fix is ordered, add w_g to GLMMObjective/OrdinalGLMMObjective, switch the callers, and report
    replicate CI coverage plus per-replicate time vs clmm.
  - 2026-12-03: paired ordinal-logit simulations with 20-node quadrature and one
    normalized exponential weight per pair show different objectives. At the first
    fitted n = 50 draw, adaptive `clmm` negative log-likelihood was 39.137, a direct
    row-powered likelihood was 39.140, and a group-powered likelihood was 44.038 at
    the same parameters. At n = 200 the values were 201.467, 201.420 and 211.801.
    Across 200 draws at each size, 195 and 199 paired fits were usable; median absolute
    changes in the treatment coefficient under group weights were 0.179 and 0.056
    (max 2.951 and 0.229). This distinguishes weighting within the random-effect
    integral from weighting the integrated pair likelihood.
  - Decided 2026-12-11 (owner): use one weight per bootstrap pair on its integrated log-likelihood. See
    [DECISION-v1.0.7-TODO-32](COMPLETED_DECISIONS.md#DECISION-v1.0.7-TODO-32). v1.0.7 documents the current row-weighted CLMM objective.
    The native implementation and calibration are tracked in [v1.1.0 TODO-309](release_v1_1_0.md#todo-309).

<a id="todo-33"></a>
<!-- pre-split-id: 1.0.6/41; 2026-11-25 -->

- [x] TODO-33 (added 2026-11-17, agent, owner approved; from the algorithm-research triage of run 43925959437, finding
  `monte-carlo-test-inversion-ci#43925959437.1`, see `audits/research_triage_drafts.md`): **Quantile IVWC Zhang CI:
  reservoir randomization p-value does not vanish as |delta| grows**
  - Check whether compute_rand_pval_reservoir tests H0: effect = delta. Unit test on a Bernoulli design (m = 0, all
    subjects in the reservoir) and on a KK fixture: evaluate p_R(delta) on a grid out to +/-20 SE and record whether
    it falls below alpha on both sides; then run 200 reps of the IVWC quantile rand CI at n = 100 and record coverage
    and the share of bounds hitting the bracket edge. Stop condition: if p_R stays above alpha on one side, fix by
    subtracting delta*w_obs before permuting (standard form) and re-run the coverage check; if not, close with the
    numbers. Only if the current form is kept, the one-shot affine breakpoint inversion
    (closed_form_ci_from_affine_null_draws, c_b = 1) becomes a v1.1.0 speed item.
  - Done when: the reservoir p-value is shown valid or fixed, with coverage within MC error of 95%.
  - Fixed 2026-12-03: the reservoir had subtracted `delta * w_perm`, shifting every randomized treatment
    coefficient by the same amount as the observed one. It now subtracts `delta * w_obs` once and permutes
    only the treatment column. The no-match fixture uses KK14 with `lambda = 0` to get true Bernoulli assignments
    through the supported public design interface. At the two ends of its ±20 SE grid the old reservoir p-values
    were 0.02 and 0.99, and the upper CI was infinite. The corrected p-values are 0.01 and 0.01, also on the
    23-pair KK14 fixture. Proportion logit-scale checks likewise reject both large shifts. The three focused test
    files pass 76 assertions, including current migration parity. NEWS and help updated.
  - At n = 100 and `r = 99`, 192/200 corrected no-match intervals cover the true shift of 0.5 (exact Monte Carlo
    interval 0.923–0.983), with no nonfinite or starting-bracket-edge bounds. On the first 40 identical seeds the
    old code has an infinite bound in 40/40 no-match and 26/40 matched intervals. The 200 matched cases at `r = 99`
    cover 197/200 (exact Monte Carlo interval 0.957–0.997), again with no nonfinite or starting-bracket-edge bounds.
    Enumerating the Fisher null over two independent uniform 100-point p-value grids gives 95.97% coverage at nominal
    95%, inside that interval. At the package default of `r = 501`, the matched coverage is 193/200 (exact Monte Carlo
    interval 0.929–0.986), with 200 finite intervals and no starting-bracket-edge hits. The study uses the same `rq`
    solver through its matrix API, checked against the full CI entry point.

<a id="todo-34"></a>
<!-- pre-split-id: 1.0.6/43; 2026-11-25 -->

- [ ] TODO-34 (added 2026-11-17, agent, owner request; from the dead code behind three rejected findings of the
  algorithm-research triage of run 43925959437, see the Rejected section of `audits/research_triage_drafts.md`; each
  "no caller" claim was checked against the code on 2026-11-17): **Remove three dead C++ code paths.**
  - `compute_coxph_rand_bootstrap_cpp` (`src/fast_coxph_regression.cpp` ~L1135; finding
    `resampling-refit-loop#43925959437.2`): no caller in R or C++, and only a reference test calls it
    (`R/dev_tests/testthat_bulk/test-rand-bootstrap-statistic-kernels-coxph-jt-and-km-diff-reference.R` ~L28). It
    is exported (`NAMESPACE` L147) but documented `@keywords internal` (`man/compute_coxph_rand_bootstrap_cpp.Rd`).
    Delete it, its export, Rd page and test case, and add a NEWS line (an exported internal kernel is removed).
    - Owner decision pending: [DECISION-v1.0.6-TODO-43](PENDING_DECISIONS.md#DECISION-v1.0.6-TODO-43) (delete `compute_coxph_rand_bootstrap_cpp` outright, or deprecate it first?).
  - `newcombe_paired_ci_cpp` (`src/newcombe_speedups.cpp` ~L113; finding `risk-difference-ci#43925959437.2`): not
    exported, `@keywords internal`, no R caller (`InferenceIncidKKNewcombeRiskDiff` computes its matched part with its
    own Wald variance, `inference_incidence_KK_newcombe_ivwc_univ.R` ~L140-148). Only
    `test-proportion-interval-and-distance-matrix-kernels-reference.R` ~L45-47 calls it. Delete it, its Rd page, the
    `@seealso` link at ~L99 and those test lines. Its paired phi (~L127-128) is also the uncorrected definition the
    finding flags, so it must not be wired in as it stands.
  - `TruncatedNegBinCount::expected_hessian` (`src/fast_hurdle_negbin.cpp` ~L474; finding
    `zero-inflated-count-mle#43925959437.3`): nothing calls `.expected_hessian(` on a truncated-NB object (the Newton
    path uses `hessian_for_opt` → `hessian`, `_helper_functions_core.h` ~L1397). Delete the method and its
    `one_row` helper loop. Also check whether `has_expected_hessian` (`_helper_functions_core.h` ~L1390-1395) has any
    user left; it had none on 2026-11-17, so delete it too if that still holds.
  - Regenerate `RcppExports` (compileAttributes, at the end of the batch, not mid-way) and the `R/dev_tests`
    registries that list the two kernels (`comprehensive_suite_*`, `coverage_gap_registry.csv`,
    `public_api_inventory.csv`, `public_argument_*`). Mark or drop the two rows in
    `metadata/audits/algorithm_inventory.csv` (~L621, ~L949) so the inventory check stays clean. Compile only
    the touched `.cpp` files (CLAUDE.md targeted-compile rule).
  - Done when: `grep -rn` finds none of the three symbols outside history, the hurdle-NB, Cox and Newcombe tests pass
    with unchanged results, and the registries, inventory and NEWS are current.
  - 2026-12-03: removed the private Newcombe routine, wrapper, registration,
    documentation, profiler case and dedicated assertions, plus the unused
    `has_expected_hessian` trait. Retained the hurdle-NB expected Hessian: the
    current separate `has_expected_hessian_method` trait reaches it as the
    fallback when the observed Newton decrement is unusable. The exported Cox
    helper awaits the owner decision. Native verification and generated registry
    refresh remain open.
  - Checked 2026-12-07 (agent), `EDI_UNITY=0` build of 3b40f987: `newcombe_paired_ci_cpp` and `has_expected_hessian`
    are gone from `R/EDI` (only a historical note in `coverage_gap_registry.csv` row 76 names the former). Native
    tests pass: proportion-interval kernels 28, Cox/JT/KM rand-bootstrap kernels 9, hurdle-NB pscl agreement 29 and
    boundary rescue 7, KK Newcombe golden 34 and IVWC compound 19. `test-incid-newcombe-hybrid-wilson-score-reference.R`
    fails 1 (line 149 expects the old "contains missing values" message; the unified API now says "invalid `delta` =
    NA"), unrelated to this removal.
  - Rechecked 2026-12-21: the current KK Newcombe MOVER implementation uses
    `newcombe_paired_ci_at_z` for the matched component. The restored
    `newcombe_paired_ci_cpp` wrapper is documented and tested against an R reference in
    `test-kk-newcombe-risk-diff-mover-interval.R`. The current registry entries for
    that test refer to live coverage. Hurdle-NB now also calls its expected
    Hessian directly to return expected information. The exported Cox helper
    is still used by the reference tests and the subprocess time-limit test
    `test-openmp-region-time-limit.R`. If the owner chooses removal, migrate
    that subprocess test to a supported kernel that exercises the same path.
  - 2026-12-22: staged the compatibility-preserving deprecation. The exported R wrapper raises a
    `deprecatedWarning` and delegates to the same registered native routine. Cox, Jonckheere–Terpstra,
    and KM reference checks pass against the existing library. NEWS and the help page are updated.
    The eventual removal and migration of the subprocess test remain open.

<a id="todo-35"></a>
<!-- pre-split-id: 1.0.6/52; 2026-11-25 -->

- [x] TODO-35 (added 2026-11-17, agent, owner request; found by the numerical-robustness review audit, merged as a
  skipped failing test): **Ratio annealing can return an infeasible allocation.** The A-optimal "ratio" annealing
  kernel (`R/EDI/src/design_optimal_annealing_search.cpp:77`) scores a chain's random start as (w'Hw+1)/(n_T-w'Pw)
  without checking the denominator is positive, so an infeasible start with a negative objective beats every feasible
  allocation and `annealing_solve_A_ratio` returns it (its own `f_exact` scores it Inf). Score non-positive
  denominators as Inf and redraw infeasible starts. The failing test is
  `R/dev_tests/testthat_bulk/test-annealing-ratio-infeasible-start-not-returned.R` (skipped, citing this TODO);
  done when the fix lands and the skip is removed.
  - 2026-12-03: the start, swap and exact scoring paths use the same denominator guard.
    Chains redraw infeasible starts within a bounded budget and the solver refuses
    when every chain fails to find a feasible point. The regression is unskipped,
    with an all-infeasible case added. Native rebuild and test execution remain open.
  - Status 2026-12-03 (agent): verified natively on the owner's 20:03 unity build, which compiled the 18:54
    `design_optimal_annealing_search.cpp`. `test-annealing-ratio-infeasible-start-not-returned.R` (unskipped)
    passes 7/7, including the all-infeasible refusal. The neighbouring annealing suites also pass: objective
    guards (9), ratio objective (5) and the brute-force optimum / plumbing reference (40).

<a id="todo-36"></a>
<!-- pre-split-id: 1.0.6/68; 2026-11-25 -->

- [x] TODO-36 (added 2026-11-17, agent, owner request; from GitHub issue #25, the NEWS and version audit): *(ticked by the TODO audit 2026-12-03: CITATION.cff:5; codemeta.json:6; R/EDI/DESCRIPTION:4; python/CITATION.cff:5; CLAUDE.md:150; scripts/sync_version.py; .github/scripts/audits/news_version.py:6)*
  **Version numbers disagree across files.** `CITATION.cff` and `codemeta.json` say 1.0.2; `python/CITATION.cff`,
  `python/README.md` and `python/README_PYPI.md` say 1.0.5; `R/EDI/DESCRIPTION` says 1.0.4. Bring the R-side
  files to the R version. Decide whether the Python package versions independently (it has its own `py-v*` tags
  and `.postN` rule); if so, make `.github/scripts/audits/news_version.py` compare the Python files with the
  latest `py-v*` tag instead of DESCRIPTION, with a unit test. The audit's other finding (no NEWS section newer
  than 1.0.4) is fixed: `NEWS.md` now has `# EDI (development version)`.
  - Fixed in `460bfe32`: DESCRIPTION supplies the shared base version and Python keeps its packaging-only
    `.postN` suffix. The checkout passes `sync_version.py --check` and both version-audit unit-test files.

<a id="todo-37"></a>
<!-- pre-split-id: 1.0.6/74; 2026-11-25 -->

- [ ] TODO-37 (added 2026-11-17, agent, owner request; found by the cluster-and-factorial article agent): **The
  jackknife silently returns `c(NA, NA)` on `DesignFixedBlockedCluster`.**
  `compute_jackknife_wald_confidence_interval()` gives `NA, NA` with no warning for `unit = "auto"`,
  `"cluster"` and `"observation"`; only `unit = "block"` works. The cause is
  `jackknife_block_size_gt_one_unsupported()` (`R/inference_all_abstract_jackknife.R`, see its ~L164 comment).
  Meanwhile `edi_cluster_independence_warning` tells users to call `unit = "cluster"`, which on this design gives
  `NA` without a word. Repro: build the `blocked-cluster` design from
  `vignettes/articles/cluster-and-factorial-experiments.Rmd`, then
  `InferenceContinOLS$new(des_b)$compute_jackknife_wald_confidence_interval(unit = "cluster")`.
  Fix: make `unit = "cluster"` (and `"auto"`, which should resolve to it) work on blocked cluster designs by
  deleting one cluster at a time, or, if that is not valid here, error or warn with the unit that works
  instead of returning `NA` silently, and make the cluster-independence warning name a unit that works on the
  design at hand. Add a test for each unit on this design. Update the article's stated limitation when fixed.
  Update 2026-11-18 (v1.0.6-TODO-62 agent): not fixed (cluster-unit jackknife on blocked designs still unimplemented),
  but `mark_jackknife_nonestimable_if_block_unsupported()` now warns and names `unit = "block"`, and the BCa CI that
  hits the same refusal now warns too. `cluster-and-factorial-experiments.Rmd` text updated to "with a warning".
  - Also reported by the docs-scenario audit: ds-clusters-blocking-44358267779-f3 (2026-11-18, on
    `DesignFixedBlockedCluster` the advice runs in a circle: the cluster-independence warning recommends the
    jackknife with `unit = "cluster"`, which is NA and says to use `unit = "block"`, which is NA with 4 units
    and says to use "the model-based standard error", the SE the first warning called too narrow; the reason
    "blocks hold more than one subject" does not explain refusing leave-one-cluster-out). Filed here rather than as
    a new entry because this entry's fix (make the warning name a unit that works on the design) covers it; the
    "model-based SE" advice of the too-few-units message must also not be given on a cluster design.
  Investigated 2026-11-21 (agent): not changed. On a blocking
  design `jackknife_block_size_gt_one_unsupported()` (`inference_all_abstract_non_param_boot.R` ~L1332) refuses
  every unit except block / permuted_block / observation_within_block / pair / matched_set, so `unit = "cluster"`
  (and `"auto"`) on `DesignFixedBlockedCluster` is refused before any layout is built.
  - Owner decision pending: [DECISION-v1.0.6-TODO-74](PENDING_DECISIONS.md#DECISION-v1.0.6-TODO-74) (implement a stratified delete-one-cluster jackknife, change the advice, or both?).
  - 2026-12-22: corrected the warning chain for blocked-cluster designs. The independence warning recommends the block
    jackknife only when enough blocks exist. Refusal and small-sample warnings now suggest cluster-aware procedures.
    Tests cover four and six blocks and the auto, cluster, observation, and block units.
  - 2026-12-23 (agent): stays open only for DECISION-v1.0.6-TODO-74, still unruled (not in `COMPLETED_DECISIONS.md`;
    DECISION-v1.1.0-TODO-218 is a separate open question about `"block"`). The 2026-12-22 fixes are in commit
    `444db56f` and in the installed build (built 2026-12-22 22:54 UTC). On that build, `InferenceContinOLS` with 4 and 6
    blocks: `"auto"`, `"cluster"` and `"observation"` give NA with a warning for the SE, Wald CI and p-value; `"block"`
    is NA with a warning at 4 blocks and finite at 6; the warnings name `"block"` only at 6 blocks and never the
    model-based SE. Explicit BCa (CI and p-value) is NA and points to `type = "percentile"`, which runs, as do the default
    bootstrap and the randomization test. The independence warning's advice also follows the block count.
    The bulk warning test file passed on that build. Two gaps: `"observation_within_block"` returns an SE on this
    design with no warning although it ignores clusters (only the help page says so), and the recommended `"block"`
    interval uses a normal reference, covering 0.88 to 0.92 with 6 to 12 blocks and a constant effect. A simulation of
    both jackknives is now in the decision's section. The article now says these units return `NA`.
    Remaining: the owner's ruling, then the implementation if (a) or (c).

<a id="todo-38"></a>
<!-- pre-split-id: 1.0.6/80; 2026-11-25 -->

- [x] TODO-38 (added 2026-11-17, agent, owner request; found by the custom-randomization-statistic article agent): *(ticked by the TODO audit 2026-12-03: R/EDI/R/inference_rand_custom.R:288; R/EDI/R/inference_rand_custom.R:188; R/dev_tests/testthat_bulk/test-rand-custom-null-shift-scale-by-response-type.R)*
  **`InferenceRandCustom` with a nonzero `delta` tests an incoherent hypothesis for count and survival responses
  (probably proportion too).** The null template removes `delta` on the log scale (multiplicatively; rounded for
  counts), then the custom fast path (`R/inference_rand_custom.R` ~L186, `y + delta * wj`) adds it back
  additively, so the hypothesis at `delta != 0` is a hybrid. Count and proportion CIs are refused, but survival
  runs and returns an interval, e.g. (-1.71, 1.04) on this fixture:
  ```r
  set.seed(3); n=40; ds=DesignFixedBernoulli$new(n=n,response_type="survival",verbose=FALSE)
  ds$add_all_subjects_to_experiment(data.frame(x1=rnorm(n))); ds$assign_w_to_all_subjects()
  t=rexp(n); c=runif(n)<.25; ds$add_all_subject_responses(ys=ifelse(c,NA,t), y_Ls=ifelse(c,t,NA), y_Rs=ifelse(c,Inf,NA))
  seen=list(); f=function(y,w,dead){seen[[length(seen)+1]]<<-y; mean(y[w==1])-mean(y[w==0])}
  o=InferenceRandCustom$new(ds, custom_randomization_statistic_function=f); o$set_seed(1)
  o$compute_rand_two_sided_pval(r=20, delta=1, show_progress=FALSE)
  cbind(t, w=ds$get_w(), y=seen[[2]])[c(3,6),]  # 4.255 -> 4.255/e+1 = 2.565 ; 0.763 -> 0.763/e = 0.281
  o$compute_rand_confidence_interval(r=200, show_progress=FALSE)  # returns numbers
  ```
  For count, `response_type = "count"` with Poisson responses: a treated y = 5 becomes 3 (round(5/e) + 1) and a
  control 6 becomes 7. Fix: apply the shift on one scale consistently (the template's), or refuse nonzero `delta`
  for these types in `InferenceRandCustom`; add a test that the imputed null responses are on one scale.
  Re-check the count and proportion CI refusal and its message after this change (see TODO-72).
  - Verified the v1.0.6-TODO-207 fix with the custom null-shift regression. Explicit log shifts use positive counts
    under v1.0.7-TODO-70. With zero counts, the default p-value matches a two-step rounded multiplicative reference.
    Count and proportion CIs explain the scale mismatch and point to the corresponding built-in help topics.

<a id="todo-39"></a>
<!-- pre-split-id: 1.0.6/88; 2026-11-25 -->

- [x] TODO-39 (added 2026-11-17, agent, owner request; found by the edi-from-python article agent):
  **`min_eigenvalue_information` is always NaN in Cox regression, in R and Python.** In
  `R/EDI/src/fast_coxph_regression.cpp` the field is NaN-initialized (`CoxFitResult`, ~L261), copied (~L512) and
  returned (~L691-895), but nothing ever computes it. Its comment says it is "computed only when !converged"
  (optimizer_diagnostics_report.md TODO-1), so the non-converged fallback path was meant to fill it and doesn't.
  Fix: compute the minimum eigenvalue of the observed information at the returned beta on that path (or remove
  the field everywhere); add a test with a non-converging fit that checks it is finite. C++ change: needs a
  targeted compile to verify and an owner rebuild.
  - 2026-12-03: the shared R/Python core evaluates the observed information at
    the returned coefficients only on a finite nonconverged fit and returns its
    smallest eigenvalue. Both test suites now compare against independent
    Breslow risk-set covariance sums. Syntax and diff checks pass; native builds
    and regression execution remain open.
  - Status 2026-12-03 (agent): R side verified natively on the owner's 20:03 build, which compiled the 18:47
    `fast_coxph_regression.cpp`. In `test-coxph-kernel-tied-times-breslow-cluster-robust-vcov-optimizers-and-fixed-reference.R`,
    "a capped Cox fit reports the information eigenvalue at the returned coefficients" passes (the file passes
    23/23). Left: the Python test (`python/tests/test_fast_coxph_regression.py`) on a rebuilt wheel. The
    `edi-py` venv has an editable `edi_kernels` install whose native module would have to be rebuilt, which is
    a full core build that agents do not run. Tick after the owner's next Python build passes that test.
  - Verified 2026-12-07 (agent, owner-approved build): done. Fresh `edi_kernels` wheel built from 3b40f987 (Python
    3.14.10, non-editable install into a scratch venv): `test_nonconverged_fit_reports_information_at_returned_coefficients`
    passes and the whole `python/tests` suite passes (847). R side on an `EDI_UNITY=0` install of the same tree:
    `test-coxph-kernel-tied-times-breslow-cluster-robust-vcov-optimizers-and-fixed-reference.R` 23 pass.

<a id="todo-40"></a>
<!-- pre-split-id: 1.0.6/89; 2026-11-25 -->

- [ ] TODO-40 (added 2026-11-17, agent, owner request; found by the edi-from-python article agent): **The Python
  API's conventions are inconsistent.** Index arguments are mixed: `j_T` and the Clayton `pair_idx` are 0-based,
  while `fixed_idx`, `j` and `j_treat` are 1-based. Return-value keys differ between kernels: the GLM kernels
  return `b`/`XtWX`, Cox returns `coefficients`/`vcov`. `vignettes/articles/edi-from-python.Rmd` documents both
  as they are. Fix: decide one convention for the Python layer (0-based indices and one key set are the natural
  Python choice), translate at the binding layer so the C++ and R stay unchanged, deprecate the old forms with a
  warning for a release, and update the stub, README, CHANGELOG and the article. Breaking for Python users, so
  schedule with a minor version bump.
  - Inventory 2026-12-03 found 40 affected signatures among 64 public stubs. Existing Python input checking and
    variance post-processing both consume the current index base, so the explicit conversion has to happen before
    both. A review of result dictionaries confirmed that a common coefficient key is feasible and that covariance,
    information and the raw OLS normal equations need distinct keys.
  - Owner decision pending: [DECISION-v1.0.7-TODO-40a](PENDING_DECISIONS.md#DECISION-v1.0.7-TODO-40a) (select the Python index migration and minor release).
  - Owner decision pending: [DECISION-v1.0.7-TODO-40b](PENDING_DECISIONS.md#DECISION-v1.0.7-TODO-40b) (confirm the canonical result keys).
  - 2026-12-22: staged the opt-in transition with `api = "canonical"`. Explicit `fixed_idx`, `j`, and
    `j_treat` are converted before validation and variance post-processing. Canonical results distinguish
    coefficients, covariance, information, and the raw OLS crossproduct. Legacy calls keep their old
    semantics with a deprecation warning. Public type stubs, documentation and focused parity tests are in.
    The default switch and its minor release are still open.

### Test dimensions the v1.0.6 vignettes exposed
The agents writing the new pkgdown articles found 22 bugs (v1.0.6-TODO-36 / v1.0.7-TODO-37 / v1.0.6-TODO-37 / v1.0.6-TODO-38 / v1.0.6-TODO-39 / v1.0.6-TODO-40 / v1.0.6-TODO-41 / v1.0.7-TODO-38 / v1.0.6-TODO-42 / v1.0.6-TODO-43 / v1.0.6-TODO-44 / v1.0.6-TODO-45 / v1.0.6-TODO-46 / v1.0.6-TODO-47 / v1.0.6-TODO-48 / v1.0.7-TODO-39 / v1.0.7-TODO-40 / v1.0.6-TODO-49 / v1.0.6-TODO-50 / v1.0.6-TODO-51 / v1.0.6-TODO-52 / v1.0.6-TODO-53) that the testthat suite, the
comprehensive suite, the argument-combination harness and the audit jobs had all missed. They were not wrong numbers
on canonical inputs. They were silent `NA`s, messages and docs that say something false, documented options that crash
(`n = NULL`, unequal blocks, interval censoring), and code outside the registry (`InferenceRandCustom`, the Python
kernels). checkmate did not catch them because the inputs are legal; the downstream code is what fails. These five
TODOs add the missing dimensions.

<a id="todo-41"></a>
<!-- pre-split-id: 1.0.6/97; 2026-11-25 -->

- [ ] TODO-41 (added 2026-11-18, agent, owner request): **Option-matrix (data-shape) tests.** Pairwise coverage, per
  design and inference family, over the non-default but documented settings the canonical fixtures never use:
  `n = NULL` (sequential designs, analyzed mid-stream and at the end), unequal block / cluster sizes, censoring type
  (none / right / interval), a missing response or covariate, and effect size (null vs. strong enough that 0 is
  outside the bootstrap distribution). Each cell must either succeed with finite output or fail with a clear,
  correct error; a silent `NA` is a failure (shares the rule with v1.0.6-TODO-54). Build on the existing
  argument-combination harness (`R/dev_tests/generate_public_argument_combinations.R`,
  `public_argument_combination_fixtures.R`): its axes come from checkmate contracts, which only see argument types,
  so add data-shape axes to the fixtures rather than a new harness. Would have caught v1.0.6-TODO-36 / v1.0.7-TODO-37 / v1.0.6-TODO-38 / v1.0.6-TODO-39 / v1.0.6-TODO-40 / v1.0.6-TODO-49 / v1.0.6-TODO-50. Also cover `InferenceRandCustom` with R and C++ statistics returning one value, several values and `NA`
  (v1.0.6-TODO-42 / v1.0.6-TODO-43 / v1.0.6-TODO-44).
  Status 2026-11-18 (agent, uncommitted): implemented in the argument-combination harness. New entry point
  `R/dev_tests/run_public_argument_data_shape_matrix.R` (`EDI_DATA_SHAPE_LOAD_ALL=1` runs against source);
  fixtures, generator (greedy pairwise covering array: 1,812 legal cells -> 177, 0 pairs uncovered), constraints,
  invariants and runner edited; results gain `output_outcome` (finite / warned_na / recorded_na / silent_na /
  clear_error / unclear_error / ...), `na_reason` and `known_todo`. Full run: 1,346 cases, ~5 min on 2 workers;
  491 fail, 431 map to open TODOs (-73: 42, -74: 13, -76: 98, -77: 238, -81: 4, -82: 4, -83: 25, -90: 5, -91: 2).
  ~60 new failures, not yet filed (repros in the agent report): KK14/KK21 crash when `design_formula` names a covariate
  still constant among enrolled subjects; BCa bootstrap and jackknife silent NA on `DesignFixedBlocking` with the
  strata column in `design_formula`; no separation warning in `InferenceIncidLogRegr`; C++ custom statistic refused
  on incidence even at `delta = 0`; all-NA custom statistic gives NA with no warning; KMDiff silent NA on right-censored
  data; several smaller NA-without-warning paths. Open: wire into `run_public_argument_combination_nightly.R`, commit a
  baseline `public_argument_combination_data_shape_*.csv`. TODO-78 is not exercised (responses added in order).
  Fix 2026-11-18 (coordinator): `run_public_argument_combinations.R` read an empty `receiver_args` back as logical NA,
  which `%||%` doesn't replace, so any filtered run with no `InferenceRandCustom` rows failed every case with
  "non-character argument". Now coerced to "" before `args_from_signature()`; one-cell matrix rerun clean (20 finite, 1
  warned_na) and the runner smoke test passes.
  - Status 2026-12-03 (agent): the two open items are done (uncommitted), and one triage item is left. A full matrix
    rerun (source tree via `EDI_DATA_SHAPE_LOAD_ALL=1`, 2 cores, ~45 min on a loaded host) gave 1,346 cases: 899
    finite, 88 warned NA, 291 clear errors, 68 unsupported, and **27 failing**, down from 491 on 2026-11-18. Of the 27,
    23 map to v1.0.7-TODO-37 (blocked-cluster jackknife Wald). The other 4 are `strong_effect_detected` invariant
    failures on finite p-values: IncidLogRegr asymptotic (Blocking), OrdinalPropOddsRegr asymptotic (BlockedCluster,
    unequal sizes, missing covariate), ContinLin rand (Cluster, unequal) and CountKKCondPoissonOneLik rand (KK21,
    missing covariate). These look like power shortfalls of the "strong" fixture on clustered / small cells, not
    wrong output, and still need a look before they get an allowlist row with a TODO. None of the ~60 "new failures"
    listed on 2026-11-18 recur. Wiring: `.github/workflows/nightly.yml` gains a report-only step "Run the data-shape
    option matrix" after the argument-combination sweep; it writes the failure count to the step summary and
    uploads the four `public_argument_combination_data_shape_*.csv` with the argument-combination artifact.
    Baseline: those four CSVs were written to `R/dev_tests/` (1.5 MB in total; owner to decide whether to commit
    them or keep only the summary and failures). Left: triage the 4 strong-effect cells, then make the step gating
    once a scheduled run matches the baseline.
  - Triaged 2026-12-07 (agent, uncommitted; current tree, `load_all(compile = FALSE)`): all four reproduce. One is a
    defect, filed as v1.0.7-TODO-258 (KK conditional Poisson randomization draws diverge) and listed in
    `data_shape_known_issues()`. The other three are fixture properties, not wrong output: quasi-separation
    (IncidLogRegr Wald on blocking, PropOdds randomization on blocked-cluster) and a 10-cluster exact test
    (ContinLin randomization on cluster). Numbers in DECISION-v1.0.7-TODO-41. Left: that ruling, then gating.
  - Owner decision pending: [DECISION-v1.0.7-TODO-41](PENDING_DECISIONS.md#DECISION-v1.0.7-TODO-41) (change the fixture, skip the check on separated fits, or accept the three cells?).
  - Rechecked 2026-12-22: a fresh 28-case run of the four fixture IDs with checkout R sources reproduced
    one failure, the blocked-cluster jackknife refusal already tracked by TODO-37. None of the four
    strong-effect invariant failures recurred. The nightly previously reused checked-in result rows by
    case ID; it now clears its data-shape CSVs before running, so the next full report will reflect fresh calls.

### Silent fallbacks and out-of-bounds reads in the C++ kernels
Found 2026-11-18 by the v1.0.6-TODO-59 agent while writing the Python input checks. The Python wrappers now block
all three, but direct callers of the R `_cpp` functions and of `edi_kernels._core` are still exposed. A fourth
report (`fast_robust_regression` silently running MM for any `method` other than `"M"`) was checked by the
coordinator and is not a bug: `fast_robust_regression.cpp` ~L78 throws on anything but `"M"`/`"MM"`, and the
2026-11-17 `_core` build raises for `method = "bogus"`.

<a id="todo-42"></a>
<!-- pre-split-id: 1.0.6/102; 2026-11-25 -->

- [x] TODO-42 (added 2026-11-18, agent, owner request; minor): **An unknown `requested_stat` makes the survival
  stat kernels return `NA` silently.** `get_survival_stat_for_group_result_at_tau()` (`R/EDI/src/fast_survival_stats.cpp`
  ~L157-176) handles `"median"` and `"restricted_mean"` and otherwise falls through to `return NA_REAL;`, so
  `get_survival_stat_diff(..., requested_stat = "mean")` (Python) or a typo from R returns `NA` with no error. Fix:
  throw `std::invalid_argument` naming the accepted values on any other string; test from R (`_cpp`) and Python
  (`_core`). Needs a targeted compile and a wheel rebuild.
  The shared parser is in place and the R regression passed against the rebuilt R package.
  The Python regression passed against the rebuilt extension.

<a id="todo-43"></a>
<!-- pre-split-id: 1.0.6/103; 2026-11-25 -->

- [x] TODO-43 (added 2026-11-18, agent, owner request; minor): **An unknown `family` in `gee_pairs_singletons`
  silently becomes gaussian.** Both `R/EDI/src/fast_gee.cpp` ~L322-324 (`gee_pairs_singletons_weighted_cpp`) and
  `python/cpp/bindings_incidence.cpp` ~L63-65 default to `GEEFamily::GAUSSIAN` and only switch on `"binomial"` /
  `"poisson"`, so `"Binomial"`, `"logit"` or a typo fits a linear model with no warning. Fix: accept exactly
  `"gaussian"`, `"binomial"`, `"poisson"` and throw otherwise, in both places (better: one shared parse helper in the
  core so the two can't drift); test both. Check the R callers pass one of the three. Needs a targeted compile and a
  wheel rebuild.
  Both bindings use the strict parser in the shared fitter, and all current R call sites pass one of the accepted
  names. Both R entry points and all three Python regression cases passed against the rebuilt binaries.

<a id="todo-44"></a>
<!-- pre-split-id: 1.0.6/104; 2026-11-25 -->

- [x] TODO-44 (added 2026-11-18, agent, owner request): **`fast_lbeta` and the vector `fast_pchisq_upper` read past
  the end of a shorter second array.** In `python/cpp/bindings_fast_math.cpp` (~L41 `fast_pchisq_upper`, ~L96
  `fast_lbeta`) the loop runs over the first argument's size and indexes the second (`df[i]`, `b[i]`) without
  checking its length, so a shorter `df`/`b` is undefined behavior (garbage or a crash), not an error. Python-only
  bindings; the v1.0.6-TODO-59 wrappers now reject mismatched lengths, but `_core` is still exposed. Fix: check
  `a.size() == b.size()` (or broadcast a length-1 second argument, numpy-style) and throw otherwise; sweep the rest of
  `bindings_fast_math.cpp` for the same pattern; add a `_core` test. Needs a wheel rebuild.
  Both vector overloads now check lengths before indexing. The other fast-math vector loops each read a single
  input vector. Both new `_core` regressions passed against the rebuilt Python extension.

### Argument-check gaps beyond assertNumeric

<a id="todo-45"></a>
<!-- pre-split-id: 1.0.6/105; 2026-11-25 -->

- [x] TODO-45 (added 2026-11-18, agent, owner request; follow-up to v1.0.6-TODO-58): **472 (class, method) pairs in
  91 Inference classes have no argument check and return `NA` for an `NA` argument instead of erroring.**
  v1.0.6-TODO-58 could only tighten existing `assertNumeric` calls; these methods have none. A sweep calling every
  exported class's `compute_*confidence_interval` / `compute_*pval` with `alpha`, `delta` or `pval_epsilon = NA`
  (2,061 calls: 1,589 error, 472 return) is saved as `R/dev_tests/sweep_na_argument_guards.R`. Worst offenders,
  all class-level overrides: `compute_wald_two_sided_pval` (86), `compute_asymp_confidence_interval` (43),
  `compute_asymp_two_sided_pval` (39), score / gradient / lik-ratio p-values incl. the Bartlett variants (35-42
  each), jackknife Wald (10 + 10), e.g. `inference_continuous_ols.R` ~L246. Also the G-computation risk-ratio
  subsampling / m-out-of-n paths (private `compute_rr_*`) and the dependent-censoring randomization stubs, which are
  the 10 pairs in the `na_arg_unguarded` allowlist of `R/EDI/tests/testthat/test-inference-args-reject-na.R` (now
  citing this TODO). Output is `NA`, not a wrong number, so this is a clarity fix. Fix: prefer one shared argument
  check at the dispatch layer the overrides go through (or a helper each override calls first) over 400+ per-method
  asserts; then empty `na_arg_unguarded` and extend that test to the override methods. Re-run the sweep to confirm 0
  returns.
  - Fixed 2026-12-04. The shared check runs before eager R6 method bodies and their lazily installed counterparts.
    It preserves method formals, closure environments and omitted defaults, and follows EDI's assertion setting.
    The extended sweep resolves lazy method signatures and found zero accidental returns across 2,739 calls.
    The focused file passed all 5,602 assertions. The broader mixin test reported a separate private-state registry
    mismatch for `max_abs_reasonable_coef` on the working tree.

### Follow-ups and other findings filed 2026-11-18
Bugs and leads found while fixing the TODOs above (each entry says which fix found it), plus v1.0.6-TODO-99 from the
docs-claims audit.

<a id="todo-46"></a>
<!-- pre-split-id: 1.0.6/139; 2026-11-25 -->

- [x] TODO-46 (added 2026-11-18, agent; found by the v1.0.6-TODO-87 agent): **The C++ stratified Cox fit with zero
  events reports `converged = TRUE` at a nonzero coefficient.** Repro: KK14 survival design, seed 2, n = 40, every
  matched subject censored (`y_L = 5 + i/100, y_R = Inf`): `fast_stratified_coxph_regression_cpp(..., estimate_only =
  TRUE)` returns coef (-1.64, -0.10) with `converged = TRUE` (looks like a leftover start value), so
  `InferenceSurvivalKKStratCoxPHIVWC$compute_estimate(estimate_only = TRUE)` returns -1.642 while the SE path returns
  NA. Fix: in `R/EDI/src` (zero events -> not converged; needs the owner's targeted compile) and/or an R-side
  zero-events guard on the matched half.

<a id="todo-47"></a>
<!-- pre-split-id: 1.0.6/142; 2026-11-25 -->

- [x] TODO-47 (added 2026-11-18, agent; found by the v1.0.6-TODO-85 agent): **Bootstrap subset copies made outside an
  active resampling operation inherit the parent's warm start**, so results depend on the fit path. E.g. the outer
  loop of `ci_calibrated_bootstrap()` runs after the inner bootstrap's `on.exit` cleared the operation, and the copy
  keeps `fit_warm_start`/`fit_warm_start_fisher`. Warm vs cold: BinomialIdentityRiskDiff on Blocking 0.0034 vs 0.128
  (warm matches `optim`, loglik -35.10; the cold start drops a covariate column and lands elsewhere), LogBinomial on
  Cluster 0.0037 vs -0.081, ZIP on Blocking -0.19 vs 0.16. Two parts: (1) a policy for warm starts in subset copies
  (and set the resampling operation in the calibrated outer loop); (2) the cold-start/column-reduction failure in
  the identity-binomial (and LogBinomial, ZIP) fits. The public bootstrap path is unaffected.
  Status 2026-11-18 (agent, uncommitted): (1) policy, R only, verified: `bootstrap_subset_inference()` copies made
  outside an operation now follow `edi_warm_start_dispatch_policy(class, "non_param_boot", n)` like `duplicate()`
  does inside one, and `ci_calibrated_bootstrap()`'s outer loop sets the operation (restoring the caller's). Subset
  copies never chain, so the likelihood_concave gate (2026-11-16 learning) has nothing to add. (2) Cold-start
  failures, identity and log binomial: the OLS smart start is infeasible (mu outside [0,1] / eta > 0), its loglik is
  -Inf, and the kernel returns converged = FALSE after 1 iteration, so the class silently drops covariates. Fix in
  `R/EDI/src/fast_log_binomial_regression.cpp` (`pull_infeasible_start_into_support()`, both weighted and unweighted
  impls): move the start 90% of the way to the first boundary toward the intercept-only point; feasible starts
  untouched. NEEDS THE OWNER'S TARGETED COMPILE (EDI_UNITY=0). Emulated: IdentityRiskDiff 0.003385 (optim agrees),
  LogBinomial 0.003662 (glm log-link same loglik); 400-dataset sweeps: 66 identity and 6 log old failures now
  converge. After the compile, update 6 bulk tests that encoded the old failure (listed in the agent report:
  binomial-identity null-fit golden CI 0.4780708 -> 0.4585320, four guard tests whose fixtures relied on the kernel
  failing, log-binomial KKT golden p-values drift <= 2.4e-6). Test
  `test-bootstrap-subset-warm-start-policy-and-binomial-infeasible-start.R` (2 tests skip until compiled). (3) ZIP not
  fixed: owner decision (zero-part separation; LBFGS candidate from pscl's start, separation detection, or leave to
  v1.1.0's multistart work). Optional: raise the binomial kernels' default maxit (100); ~12 of 400 log cases need ~125.
  - Status 2026-12-03 (agent): verified natively on the owner's 20:03 build, which contains
    `pull_infeasible_start_into_support()` (committed 2026-11-26). Run in the package environment,
    `R/EDI/tests/testthat/test-bootstrap-subset-warm-start-policy-and-binomial-infeasible-start.R` passes all
    four tests (225 expectations) with nothing skipped: the subset-copy policy (12), the restored resampling
    operation (3), cold fits from an infeasible OLS start reaching the MLE (206), and IdentityRiskDiff keeping
    every covariate (4). The updated bulk tests also pass: identity weighted-refit nonestimable (12) and guard
    (7), identity null-fit infeasible start (11), log-binomial fit-unavailable guards (23) and log-binomial
    boundary KKT score (34). Item (3), ZIP, was split out to v1.0.6-TODO-103
    (DECISION-v1.0.6-TODO-152, ruled 2026-11-19). The optional maxit increase is not done and is not a criterion.

<a id="todo-48"></a>
<!-- pre-split-id: 1.0.6/148; 2026-11-25 -->

- [x] TODO-48 (added 2026-11-18, agent; found by the v1.0.6-TODO-98 agent): **`InferenceSurvivalWeibullRegr` smoothed
  bootstrap randomization test on plain right-censored data returns NA** (30 of 31 null draws NA at delta = 0 and
  0.3): the smoothing noise is additive on raw time, so `y + noise` goes negative (min -0.40). Repro: n = 40 Bernoulli,
  `t = rexp(n)`, `dead = rbinom(n, 1, .7)`, `ys = ifelse(dead == 1, t, NA)`, `y_Ls = ifelse(dead == 1, NA, t)`,
  `y_Rs = ifelse(dead == 1, NA, Inf)`; `set.seed(9); InferenceSurvivalWeibullRegr$new(des)$compute_rand_bootstrap_two_sided_pval(B = 31, transform_responses = "log", type = "smoothed")`.
  Likely fix: log-scale noise for survival (also in the C++ kernels' noise_mat handling, so a targeted compile); check
  the other survival classes' smoothed BRT on right-censored data too.
  - Status 2026-12-03 (agent): fixed in R; no C++ change. The repro gave NA (22 of 31 draws non-finite) on the
    installed build. Survival smoothing noise is now multiplicative: `add_rand_bootstrap_smooth_noise()` returns
    `y * exp(e)`, with the bandwidth `sd(log y) / sqrt(n)` taken from a new private
    `rand_bootstrap_smooth_bandwidth()` that both the p-value and CI generators use. The C++ survival kernels
    still add `noise_mat`, so `rand_bootstrap_draw_matrices(draws, y0)` gives them the additive equivalent
    `y0[i_b] * expm1(e)`; the CoxPH, RMST and KK Weibull-marginal callers pass `y0_full`. Files:
    `R/EDI/R/inference_all_abstract_rand_bootstrap.R`, `inference_all_abstract_rand_bootstrap_ci.R`,
    `inference_survival_coxph.R`, `inference_survival_rmst.R`, `inference_survival_KK_weibull_marginal.R`,
    `contracts_mixins.R` (component method list), the roxygen and `man/InferenceRandBootstrap.Rd`, and NEWS
    ("Changes that alter results"). Verified under `load_all(compile = FALSE)`: the repro now gives p = 0.75
    (delta 0) and 0.125 (delta 0.3). Weibull, CoxPH and RMST are all finite. On the same noisy draws the fast
    kernels match the R path (CoxPH 2e-8, RMST 4e-16). New test
    `R/dev_tests/testthat_bulk/test-survival-smoothed-rand-bootstrap-multiplicative-noise-right-censored.R`
    (14 pass). Existing suites pass: count-support (70, with its survival assertion updated to the
    multiplicative rule), noise-mat plumbing (7), Weibull kernel reference (10), general-censoring refusal (60),
    na_rm paths (36), smoothed lazy-assignment core-count invariance (4).

### Divergent near-clones from the code-duplication audit
Found 2026-11-18 by the first local run of the code-duplication audit (`.github/scripts/audits/code_duplication.py`),
which ranks near-identical code whose copies differ in a few lines. Suspects only: none confirmed with a repro yet.

<a id="todo-49"></a>
<!-- pre-split-id: 1.0.6/155; 2026-11-25 -->

- [x] TODO-49 (added 2026-11-18, owner request): **The Python bindings default `smart_cold_start` differently for
  logistic and probit**: `python/cpp/bindings_binary.cpp` ~L255-284 `fast_logistic_regression` defaults
  `smart_cold_start = false`, ~L335-364 `fast_probit_regression` defaults `true`. Check both against the R `_cpp`
  defaults and the R classes' usage, make them consistent (an rpy-parity question), and update `_core.pyi`, the
  v1.0.6-TODO-59 rules table if it mentions defaults, and `python/CHANGELOG.md`.
  - Verified parity for both R kernel variants and the Python binding and stub: logistic defaults to `FALSE` and
    probit to `TRUE`. The shipped R class policy agrees. The existing defaults were documented and pinned.

### Perfect predictors among the covariates
A covariate (or set of covariates) that predicts the response exactly, given treatment, is almost always leakage in
a randomized experiment (the outcome or a post-treatment variable in `X`). Decided (owner, 2026-11-18): "perfect
predictor" means zero residual variance (to a relative tolerance) in the fit of `y` on `w` plus the covariates, not
`y` on the covariates alone: with `y = x + tau w` exactly and `tau != 0`, `x` alone does not fit perfectly but
`w + x` does.

<a id="todo-50"></a>
<!-- pre-split-id: 1.0.6/159; 2026-11-25 -->

- [x] TODO-50 (added 2026-11-18, owner request): **KK21 / KK21stepwise covariate weights for perfect predictors.**
  Today a covariate that predicts the responses so far exactly has residual variance 0, so the stepwise kernel
  (`kk21_weights.cpp`) skips it and gives it weight 0, and the non-stepwise kernel gives it eps: matching ignores the
  most useful covariate (seen with `y = x1` in the cross-platform digest test). Rule (owner, 2026-11-18): if only
  perfect predictors remain, split the weight uniformly across them; if there are other covariates, give the perfect
  ones 90% uniformly and spread the other 10% over the rest by their usual weights (make 90% a named, documented
  constant). Guard: call a covariate perfect only when its fit has enough residual degrees of freedom (e.g. >= 5);
  early responses fit `[1, w, x_j]` exactly by saturation, so below the guard use the equal-weights fallback
  (v1.0.6-TODO-74). Implementation (owner, 2026-11-18): in C++, where the stepwise kernel skips a zero-residual
  candidate today (`kk21_weights.cpp`, the `sigma2 <= 0` `continue`, ~L168-290): detect perfect predictors there and
  apply the uniform / 90-10 rule in the kernel (and the same handling in the non-stepwise kernel, which gives eps),
  rather than in R's `assign_wt`. Needs the owner's targeted compile (`EDI_UNITY=0`); the Python bindings compile the
  same kernel, so note it in `python/CHANGELOG.md`. Check seeded allocations are unchanged on data with no perfect
  predictor.
  - Status 2026-12-03 (agent): implemented in C++; needs the owner's build to verify natively.
    `R/EDI/src/kk21_weights.cpp` has named constants `KK21_PERFECT_PREDICTOR_SHARE = 0.9`,
    `KK21_PERFECT_PREDICTOR_REL_SSE = 1e-10` (relative to the residual SS before the covariate) and
    `KK21_PERFECT_PREDICTOR_MIN_DF = 5`, plus `kk21_apply_perfect_predictor_rule()`.
    `kk21_continuous_weights_cpp` marks a covariate perfect when its `[1, x_j]` fit leaves SSE <= 1e-10 * SST
    with n - 2 >= 5. `kk21_stepwise_continuous_weights_cpp` marks every candidate at a step whose fit leaves
    SSE <= 1e-10 * c with df >= 5, then stops. The rule only runs when something is perfect. The randomization
    replay (`kk21_replay.cpp`) calls the same two functions, so it follows automatically. Verified by kernel
    swap (`Rcpp::sourceCpp` of the three pieces, assigned into the namespace). No-perfect weights are
    `identical()` for both kernels, and seeded KK21 / KK21stepwise allocations are identical on 6/6 noisy
    seeds each. With `y = x1` all 6 seeds change (matched pairs 281 -> 268 and 277 -> 269 over 6 x n = 100).
    The n = 6 guard keeps the old weights. New test
    `R/dev_tests/testthat_bulk/test-kk21-weights-perfect-predictor-share.R`: 10 pass with the swap;
    without it, the two rule tests skip on the installed binary. The dispatcher reference test passes 44.
    NEWS ("Changes that alter results") and `python/CHANGELOG.md` are updated. Other response types'
    kernels (logistic, negbin, beta, survival, ordinal) are not covered by this rule. Owner, after the build:
    rerun the new test (no skips) and
    `R/EDI/tests/testthat/test-cross-platform-reproducibility-digests.R`; its KK21 rows use a response with
    residual variance, so they should not move.
  - Verified 2026-12-06: The rebuilt EDI passed all 10 perfect-predictor assertions and all 155 local reproducibility digest assertions.

<a id="todo-51"></a>
<!-- pre-split-id: 1.0.6/164; 2026-11-25 -->

- [x] TODO-51 (added 2026-11-18, agent; from v1.0.6-TODO-110): **The Weibull C++ kernel (`fast_weibull_regression_cpp`)
  fails to converge on unscaled covariates** (lbfgs and newton both hit `maxit = 100` on `survival::colon`; survreg
  needs 5 iterations). v1.0.6-TODO-110 added an R-side standardized retry after a failure. Cleaner: standardize
  columns inside the kernel (and/or raise maxit), mapping results back. Needs the owner's targeted compile and would
  change results for fits that converge today (within optimizer tolerance); check other C++ GLM kernels for the same
  conditioning problem. Also untested: the retry on interval-censored unscaled data.
  - Status 2026-12-03 (agent): already fixed in the kernel by v1.0.6-TODO-112 (`make_weibull_column_scaling()` /
    `fit_weibull_aft_with_column_scaling()` in `fast_weibull_regression.cpp`). Badly scaled columns are
    standardized inside the fit and mapped back, for the right-censored, general-censoring and BRT paths. On
    the installed build with the colon repro (n = 594), lbfgs converges in 19 iterations and newton in 20 on
    raw data, age x 1000 and age + 1e5. Coefficients match `survreg` to 2e-12 relative, and log-likelihoods to
    1e-12. Interval-censored data (event / interval / left / right mix, raw and age + 1e5) converge in 18 and
    match `survreg(Surv(type = "interval2"))` to 3e-13. New regression test
    `R/dev_tests/testthat_bulk/test-weibull-kernel-unscaled-covariates-matches-survreg.R` (30 pass). The
    other kernels' conditioning is tracked by v1.0.7-TODO-52 (rank check) and v1.0.7-TODO-53 (ordinal GLMM /
    CLMM).

<a id="todo-52"></a>
<!-- pre-split-id: 1.0.6/171; 2026-11-25 -->

- [x] TODO-52 (added 2026-11-18, agent, owner request; found by the fitter-scaling probe that followed v1.0.6-TODO-112): **The shared design-matrix rank check silently drops an innocent column at large covariate offsets.**
  `drop_linearly_dependent_cols` (`R/EDI/R/helper_model_matrix.R` ~L89-110, called from `create_design_matrix`,
  `R/EDI/R/inference_all_abstract.R` ~L1260) takes `min()` of `matrix_rank_cpp(M, tol = 1e-7)`
  (`R/EDI/src/fast_matrix_rank.cpp`, Eigen ColPivHouseholderQR threshold) and R's `qr()` rank. Once the smallest
  singular value ratio drops below about 1e-8 (age + 3e4 or more on the colon data), the Eigen rank is 10 against R's 11
  and the last pivot column (`surg`) is dropped with no warning: `InferenceContinOLS` gives 167.94 against `lm`'s 163.77
  (`fast_ols_cpp` itself is correct). Affects every class built on `create_design_matrix` (OLS, Lin, robust and
  quantile regression, proportion quantile, g-computation, ...). Center/scale before the rank test or use a
  scale-invariant tolerance, and warn whenever a column is dropped. Repro data for all of these: `survival::colon`, `etype == 2`, `rx` in Obs/Lev+5FU, complete cases (n = 594), X = cbind(1, w, age, sex, obstruct, perfor, adhere, nodes, differ, extent, surg); variants: raw, `scale()`d, age x 1000, age + 1e5.
  - Status 2026-12-03 (agent): the wrong-output half is fixed in R. `drop_linearly_dependent_cols()`
    (`R/EDI/R/helper_model_matrix.R`) runs both its rank test and its pivot on a new `edi_rank_test_scaled_copy()`:
    nonconstant columns are centred when there is an intercept and scaled to unit norm, and constant columns become
    1 (or stay 0). It returns columns of the original `M`, and the `required_cols` path does the same. On the colon
    repro, raw / scaled / age x 1000 / age + 3e4 / age + 1e5 all keep 11/11 columns, and `InferenceContinOLS`
    gives 163.7719 = `lm` in every variant. Exactly collinear columns are still dropped at any offset. New test
    `R/dev_tests/testthat_bulk/test-design-matrix-rank-check-scale-invariant.R` passes 11 (on the old
    function it fails 2). In the existing rank-cleanup reference
    (`test-drop-linearly-dependent-cols-and-create-model-matrix-rank-cleanup-and-passthrough-reference.R`, 122
    pass), one assertion that encoded the scale-dependent rule changed: an independent 1e-9-magnitude column is now
    kept, as `lm()` keeps it. OLS weighted bootstrap (10), KK CLMM predictors (10) and KK GLMM GLS (17) also pass.
    NEWS entry added.
  - Decided 2026-12-04 (owner): no warning on a dropped column; the docs say columns are dropped without warning (done: `Inference` help section, `?EDI`); see [DECISION-v1.0.7-TODO-52](COMPLETED_DECISIONS.md#DECISION-v1.0.7-TODO-52).
  - Status 2026-12-04 (Claude): done. The scale fix is verified (status above); the "warn whenever a column is dropped"
    part is replaced by the owner's ruling (silent, documented). Roxygen edited in `inference_all_abstract.R`, `EDI.R` and
    `helper_model_matrix.R`; the Rd files regenerate at the next roxygenize / pre-push. The same scale fix for the
    direct callers of `edi_reduce_preserve_cols()` is tracked in v1.0.7-TODO-253.

<a id="todo-53"></a>
<!-- pre-split-id: 1.0.6/174; 2026-11-25 -->

- [x] TODO-53 (added 2026-11-18, agent, owner request; found by the fitter-scaling probe that followed v1.0.6-TODO-112): **The ordinal GLMM and CLMM classes return NA on ordinary data.** `InferenceOrdinalKKGLMM` returns NA on the
  raw colon data (y = quartiles of `time`) while the scaled fit gives -0.026; `InferenceOrdinalKKCLMM` returns NA at
  age x 1000 (its kernel `fast_ordinal_clmm_cpp` stops with treatment 0 and gradient norm 325). Kernels:
  `fast_ordinal_glmm_cpp` (K/C variants `converged = FALSE`, objective 793/786 vs 778.47 scaled) and
  `fast_ordinal_clmm_cpp`, both L-BFGS (see the L-BFGS stopping-rule TODO above). Find why the classes return NA
  rather than a fit or an informative non-estimable reason, fix the scaling, and compare with `ordinal::clmm`. Repro data for all of these: `survival::colon`, `etype == 2`, `rx` in Obs/Lev+5FU, complete cases (n = 594), X = cbind(1, w, age, sex, obstruct, perfor, adhere, nodes, differ, extent, surg); variants: raw, `scale()`d, age x 1000, age + 1e5.
  The probe ran these through KK designs with `private$X` overridden to keep the matching fixed across variants,
  because KK14 matching is itself scale-dependent.
  - Status 2026-12-03 (agent): fixed in R. On the installed build the raw colon variant already fits: both kernels
    converge to nll 778.2961 and beta_T 0.34933 (later kernel work). Age x 1000 and age + 1e5 still failed in both
    kernels (`converged = FALSE`, gradient norm 10-71), so on a FixedBinaryMatch design both classes returned NA
    (CLMM at age + 1e5 survived through its `ordinal` fallback). These were honest non-estimable results, not
    silent NAs. Fix: centring or scaling a covariate column moves only the cutpoints and that column's own
    coefficient, never beta_T. So `glmm_predictors_df()` (`inference_mixin_kk_glmm_shared.R`, all KK GLMM
    classes) and `clmm_predictors_df_from_design()` (`inference_ordinal_KK_clmm_abstract.R`) now pass the
    covariates through a new `edi_standardize_badly_scaled_covariates()` (`helper_model_matrix.R`). It
    standardizes only columns with sd > 100, sd < 0.01 or |mean| > 100 max(1, sd), so ordinary covariates and
    their fits are unchanged bit for bit. All variants now give -0.2673433 (GLMM) / -0.2673448 (CLMM), and
    `ordinal::clmm(nAGQ = 20)` gives -0.2673433. New test
    `R/dev_tests/testthat_bulk/test-ordinal-kk-glmm-clmm-badly-scaled-covariates-estimable.R` (11 pass;
    without the helper, 3 of the 6 variant fits are NA). KK GLMM / CLMM suites pass: predictors-df (10), candidate
    hardening (14), ordinal deferred fit / Wald / likelihood / polish (35), count golden (42), continuous golden
    (42). NEWS entry added. The kernels themselves still stop short on such columns when called directly; the
    v1.1.0 L-BFGS stopping-rule work covers that.

### Code-duplication audit backlog

<a id="todo-54"></a>
<!-- pre-split-id: 1.0.6/193; 2026-11-25 -->

- [x] TODO-54 (added 2026-11-19, owner request): **Merge the code-duplication audit's "refactor" clones into shared
  helpers.** The weekly code-duplication audit (`.github/workflows/audit-code-duplication.yml`; verdicts in
  `code-duplication/verdicts.json` on the `audit-notes` branch) judges near-clones as `intentional`, `refactor` or
  `divergence_bug`. Merge each `refactor` clone set into one shared helper. Rule: results must stay bit-identical,
  proved by before/after output (same seed, `identical()`) on every class or kernel that calls the merged code; any
  difference is a divergence bug, not a refactor, and gets its own TODO. Later weekly runs add their `refactor`
  verdicts to this list (append the decision id, family id and files). Citing a decision id here keeps the audit from
  re-listing it while this TODO is open; once a clone is merged its family disappears from the scan. Then tick the
  item. Items marked [C++] need a C++ change: agents write the patch and verify it with targeted compiles only where
  per-file objects exist (never a full build); otherwise the owner builds. First CI run 2026-11-18 (run 44358232233,
  `4ce2b712`): 32 judged (20 refactor, 3 divergence_bug, 9 intentional), 365 not yet judged.
  The rebuilt R library matched the pre-install binary exactly across 340 seeded calls, including matching failure
  results. A fresh source audit on 2026-11-26 found none of the 138 tracked families under their original IDs.
  All four Python GEE tests passed against the rebuilt extension, including the negative cluster label regression (dc61886c3).
  - `code-duplication-da35f9c8f` (`dup-1adb37d8ab20`): `R/EDI/R/inference_incidence_KK_gcomp_abstract.R:534-614` vs `R/EDI/R/inference_incidence_gcomp_abstract.R:622-701` (coordinate with v1.0.6-TODO-138, same function) -- DONE (agent, uncommitted; bit-identical): `fit_logistic_with_sandwich()` in both classes is now a thin wrapper over `gcomp_fit_logistic_with_sandwich()` (`helper_gcomp.R`); each class passes its clamp and post-fit (HC0 vs KK cluster) as arguments
  - `code-duplication-d6b10061f` (`dup-440466dd6dc0`): `R/EDI/R/design_abstract.R:405-498` vs `R/EDI/R/design_fixed_abstract.R:89-187` -- DONE (2026-11-25): fixed designs now inherit the shared `add_all_subject_responses()` body; the fixed-sample assertion still runs at the same point. Before/after `identical()` on 120 cases across four fixed/sequential designs and six response types, including ordinal levels, censoring, and errors.
  - `code-duplication-d4e38d855` (`dup-47b3c5848e6a`): `R/EDI/R/inference_survival_gehan_wilcox.R:220-329` vs `R/EDI/R/inference_survival_log_rank.R:199-317` -- DONE (agent, uncommitted)
  - `code-duplication-d23a10708` (`dup-4ca7ca9c9237`): `R/EDI/R/inference_ordinal_ordered_probit.R:100-186` vs `R/EDI/R/inference_ordinal_proportional_odds.R:134-217` -- DONE (agent, uncommitted)
  - `code-duplication-dcdb7e599` (`dup-51b70d0e54ad`): `R/EDI/R/inference_incidence_KK_cond_logit_glmm_abstract.R:367-427` vs `R/EDI/R/inference_proportion_KK_combined.R:164-224` -- DONE (agent, uncommitted)
  - `code-duplication-dfe6e2293` (`dup-53e9eeb69c5d`): `R/EDI/R/inference_incidence_KK_gcomp_abstract.R:863-970` vs `R/EDI/R/inference_incidence_gcomp.R:16-151` -- DONE (agent, uncommitted; bit-identical): `incidence_kk_gcomp_generic_alias_overrides` is now `modifyList(incidence_gcomp_generic_alias_overrides, ...)` with only `compute_rand_two_sided_pval` re-pinned to `InferenceRandCI`
  - `code-duplication-de10bd6b1` (`dup-6af874290f8f`): `R/EDI/R/simulations_framework.R:3393-3441` vs `R/EDI/R/simulations_framework.R:3446-3494` -- DONE (agent, uncommitted)
  - `code-duplication-db001874c` (`dup-847f2d57f083`): `R/EDI/R/inference_incidence_KK_gcomp_abstract.R:259-462` vs `R/EDI/R/inference_incidence_gcomp_abstract.R:296-515` (coordinate with v1.0.6-TODO-138) -- DONE (agent, uncommitted; bit-identical): `default_null_value()` and the eleven `compute_rr_*()` privates live once in `gcomp_incid_rr_private_methods` (`helper_gcomp.R`), added to both classes' `private` lists
  - `code-duplication-d7e6ac7c3` (`dup-86f70c0a1fbe`): `R/EDI/R/inference_ordinal_cauchit.R:8-80` vs `R/EDI/R/inference_ordinal_ordered_probit.R:2-76` -- DONE (agent, uncommitted)
  - `code-duplication-d24d11c40` (`dup-8fdf724fbd87`): `R/EDI/R/simulations_framework.R:2110-2146` vs `R/EDI/R/simulations_framework.R:2157-2194` -- DONE (agent, uncommitted)
  - `code-duplication-d1b25b18a` (`dup-a82df7b209aa`): `R/EDI/R/inference_continuous_quantile_regr.R:50-261` vs `R/EDI/R/inference_proportion_quantile_regr.R:54-262` -- DONE (agent, uncommitted)
  - `code-duplication-d593b90a9` (`dup-e88368769f0c`): `R/EDI/R/inference_incidence_KK_gcomp_abstract.R:400-427` vs `R/EDI/R/inference_incidence_KK_gcomp_abstract.R:439-462` (coordinate with v1.0.6-TODO-138) -- DONE (agent, uncommitted; bit-identical): the four subsampling / m-out-of-n RR privates delegate to `gcomp_rr_resampling_two_sided_pval()` / `gcomp_rr_resampling_confidence_interval()` (`helper_gcomp.R`), parameterized by family
  - `code-duplication-dc93f6357` (`dup-fb4cd2ec3279`): `R/EDI/R/inference_all_abstract_asymp_lik_std_mod_cache.R:183-232` vs `R/EDI/R/inference_incidence_risk_diff.R:217-273` -- DONE (agent, uncommitted)
  - `code-duplication-dc1588975` (`dup-01e154dfbad0`) [C++]: `R/EDI/src/gcomp_speedups.cpp:175-276` vs `R/EDI/src/gcomp_speedups.cpp:384-490` -- DONE (agent, uncommitted; verified by kernel swap): `compute_gcomp_logistic_post_fit()` is now a template taking the meat as a functor; HC0 and cluster exports both call it
  - `code-duplication-d1a5a5abe` (`dup-5997356561a2`) [C++]: `R/EDI/src/fast_ordinal_cauchit_regression.cpp:100-387` vs `R/EDI/src/fast_ordinal_cloglog_regression.cpp:108-386` -- DONE (agent, uncommitted; verified by kernel swap): one template `edi_ordinal::fixed_link_ordinal_internal<Model>()` (+ shared score/Hessian templates) in new header `R/EDI/src/ordinal_fixed_link_internal.h`, shared with probit; the cloglog validation-order drift is kept as an explicit policy flag (bit-identical), not fixed
  - `code-duplication-da540c45e` (`dup-7640a4a65caa`) [C++]: `R/EDI/src/fast_hurdle_poisson_glmm.cpp:32-72` vs `R/EDI/src/fast_poisson_glmm.cpp:36-82` -- DONE: shared the quadrature and soft-barrier helpers. Rebuilt R kernel results match exactly.
  - `code-duplication-d4d992420` (`dup-b4945bb7ace9`) [C++]: `R/EDI/src/fast_gaussian_lmm.cpp:636-663` vs `R/EDI/src/fast_gaussian_lmm.cpp:683-710` -- DONE (agent, uncommitted; verified by kernel swap): static `build_lmm_data()` in the same file
  - `code-duplication-dd690bfdc` (`dup-b82ef667e0cb`) [C++]: `R/EDI/src/kk_compound_distr_parallel.cpp:25-112` vs `R/EDI/src/kk_compound_distr_parallel.cpp:126-211` -- DONE (agent, uncommitted; verified by kernel swap): static inline `compound_beta_hat()` in the same file
  - `code-duplication-d730a0bdd` (`dup-b84f50f38a71`) [C++]: `R/EDI/src/fast_ordinal_cauchit_regression.cpp:177-387` vs `R/EDI/src/fast_ordinal_probit_regression.cpp:179-381` -- DONE (agent, uncommitted; verified by kernel swap): same shared template as the cauchit/cloglog item; probit's NaN guard on ssq_b_j and its missing K<2 early return are kept as explicit policy flags (bit-identical), not unified
  - `code-duplication-dee72312b` (`dup-be7f39dede8f`) [C++]: `R/EDI/src/fast_cpoisson_combined.cpp:87-124` vs `R/EDI/src/fast_cpoisson_combined.cpp:346-395` -- DONE (agent, uncommitted; verified by kernel swap): the Newton loop now calls `cpoisson_combined_score_info_cpp_impl()` (new `want_info` flag skips the info on the warm-start iteration)
  Added 2026-11-20 from run 44511244843 (`0231668c`, 2026-11-19): the run's 67 refactor verdicts not yet cited here
  (issue #61). Eight are flagged as possible divergence bugs and should be checked before merging.
  - `code-duplication-d0008dd06` (`dup-cf2587a46833`): `R/EDI/R/inference_count_hurdle.R:80-236` vs `R/EDI/R/inference_count_zero_inflated.R:97-268` -- DONE (2026-11-25): share the estimand-aware estimate, CI and p-value bodies for hurdle Poisson and ZIP, retaining both public APIs. Before/after `identical()` on 48 seeded cases covering estimates, every supported test type, marginal-to-conditional switching and warnings.
  - `code-duplication-d045a2ebb` (`dup-4b61e21df5c8`): `R/EDI/R/inference_ordinal_adj_cat_logit.R:44-64` vs `R/EDI/R/inference_ordinal_ordered_probit.R:251-271` -- DONE (2026-11-25): adjacent-category logit now uses the existing weighted ordinal surrogate helper with its own retained-column cache field. Before/after `identical()` on 54 cases across adjacent-category logit, ordered probit and cauchit, including weighted-fit cache fields and warnings.
  - `code-duplication-d0bee2d47` (`dup-40a8fc9297a9`) [C++]: `R/EDI/src/fast_gehan_wilcox.cpp:1-110` vs `R/EDI/src/fast_logrank.cpp:1-98` -- DONE: shared survival rank kernel with compile-time Peto–Prentice weighting. Before/after Gehan–Wilcoxon and log-rank kernel results are identical on tied survival data.
  - `code-duplication-d0bf7a47c` (`dup-73dca8787a4c`): `R/EDI/R/inference_incidence_binomial_identity.R:628-668` vs `R/EDI/R/inference_proportion_beta.R:368-407` -- DONE: shared the degrees-of-freedom and marginal mean contrast code. Kept the distinct SE rules already required by v1.0.6-TODO-161. Verified with the joint 108-case matrix/estimand comparison.
  - `code-duplication-d0f32f7c4` (`dup-ae89fd0f2d50`): `R/EDI/R/inference_count_hurdle.R:581-605` vs `R/EDI/R/inference_proportion_zero_one_inflated_beta.R:470-494` -- DONE: one component matrix builder preserves formula handling and retained-column order. Joint 108-case before/after comparison with d0bf7a47c was identical.
  - `code-duplication-d114b8d9b` (`dup-89aa9d2539e0`) [C++]: `R/EDI/src/sample_mode.cpp:40-93` vs `R/EDI/src/sample_mode.cpp:94-143` -- DONE: integer and logical mode use one typed helper. Factor attributes, NA sentinels and the first-occurrence tie break are preserved in source. Rebuilt R kernel results match exactly.
  - `code-duplication-d1564c4c6` (`dup-abd094cd763e`): `R/EDI/R/inference_ordinal_adj_cat_logit.R:5-66` vs `R/EDI/R/inference_ordinal_cloglog.R:52-109` -- POSSIBLE DIVERGENCE BUG, check before merging (own TODO if confirmed): cloglog `initialize` has no `harden` argument; adjacent-category logit has one -- DONE for the weighted-fit clone: shared the surrogate helper and kept each constructor’s documented hardening interface. Before/after identical on 36 weighted-fit cases.
  - `code-duplication-d1d0200db` (`dup-7df0544df4d2`): `R/EDI/R/inference_all_abstract_rand_ci.R:559-594` vs `R/EDI/R/inference_incidence_exact_zhang.R:73-106` -- DONE: shared the Zhang dispatch after the entry points’ distinct validations. 20 seeded before/after cases identical, including nonzero-delta refusals.
  - `code-duplication-d1f2bef91` (`dup-b02d9fd25b94`) [C++]: `R/EDI/src/fast_wilcox_hl.cpp:340-356` vs `R/EDI/src/fast_wilcox_hl.cpp:381-397` -- DONE: R Wilcoxon HL estimate delegates to the existing portable grouping and estimate implementation. Rebuilt R kernel results match exactly.
  - `code-duplication-d2067ea8e` (`dup-4387d08426f4`): `R/EDI/R/inference_count_KK_cond_poisson.R:831-877` vs `R/EDI/R/inference_count_KK_cond_poisson.R:1795-1841` -- DONE: one cache-preserving conservative p-value helper. The supported OneLik entry points were identical on 18 seeded cases including cache fields. The IVWC bodies use the same helper but those tests are not exposed by its contract.
  - `code-duplication-d22d0b43d` (`dup-bf70b2e02e63`): `R/EDI/R/inference_all_abstract_rand_bootstrap.R:1024-1072` vs `R/EDI/R/inference_all_abstract_rand_bootstrap.R:1159-1212` -- DONE: shared fresh-subset bootstrap preparation and kept scalar and studentized statistics separate. 12 before/after draws identical in both modes, including survival, smoothing and malformed draws.
  - `code-duplication-d27b99ba5` (`dup-9319feaf81b4`): `R/EDI/R/inference_all_KK_quantile_regr_ivwc_abstract.R:163-172` vs `R/EDI/R/inference_all_KK_quantile_regr_ivwc_abstract.R:175-184` -- DONE: shared the result handling after the two QR paths. Both focused matrix-helper test files passed with existing native kernels.
  - `code-duplication-d2c14e342` (`dup-117b65d30af8`): `R/EDI/R/inference_incidence_KK_gcomp_abstract.R:1024-1064` vs `R/EDI/R/inference_incidence_KK_marginal_abstract.R:66-110` -- DONE: share covariate naming and design-versus-inference cluster cache logic. Both focused cache and covariate-name test files passed.
  - `code-duplication-d2c94a819` (`dup-018bf5078750`): `R/EDI/R/inference_ext_likelihood_test_memoization.R:192-206` vs `R/EDI/R/inference_ext_likelihood_test_memoization.R:207-221` -- DONE: shared exact and approximate Bartlett adjustment around their selected factor. Memoization regression file passed against the installed kernels.
  - `code-duplication-d2cb1831f` (`dup-32b5d56ba802`) [C++]: `R/EDI/src/fast_logistic_glmm.cpp:380-405` vs `R/EDI/src/fast_logistic_glmm.cpp:439-461` -- DONE: three logistic GLMM testing entry points use one checked data builder. Rebuilt R kernel results match exactly.
  - `code-duplication-d32feefe2` (`dup-ee0fda8e5b7b`) [C++]: `R/EDI/src/kk21_weights.cpp:493-599` vs `R/EDI/src/kk21_weights.cpp:972-1076` -- do with v1.0.7-TODO-66, which must edit both Newton loops anyway -- DONE: shared the existing theta update. The sign correction stays in v1.0.7-TODO-66 and now has one update site. Rebuilt R kernel results match exactly.
  - `code-duplication-d37d994cc` (`dup-0cae3844f40b`): `R/EDI/R/inference_ext_m_out_of_n_bootstrap.R:64-114` vs `R/EDI/R/inference_ext_prw_subsampling.R:59-109` -- v1.0.6-TODO-139 merged only the p-value and CI setups -- DONE: common draw/refit/debug path, preserving replacement, RNG restoration and deadlines. Eight seeded before/after comparisons per method identical. Timeout contract tests passed.
  - `code-duplication-d3f8794a9` (`dup-e19765984523`): `R/EDI/R/inference_survival_GLMM_weibull_frailty_loggamma.R:654-701` vs `R/EDI/R/inference_survival_KK_lwa_cox_one_lik_abstract.R:99-142` -- DONE: one CI and p-value dispatch, preserving each model’s Wald fit. Shared dispatch comparisons and the KK LWA Cox migration golden passed.
  - `code-duplication-d4062d188` (`dup-82f8a493e070`): `R/EDI/R/inference_continuous_KK_ols_one_lik.R:112-168` vs `R/EDI/R/inference_survival_GLMM_weibull_frailty_loggamma.R:654-696` -- POSSIBLE DIVERGENCE BUG, check before merging (own TODO if confirmed): OLS one-lik `compute_asymp_confidence_interval` `testing_type` switch has no default, returns NULL -- DONE for the common p-value dispatch. The old missing CI default is already fixed by v1.0.6-TODO-208. OLS uses its own CI inversion routines, which remain separate.
  - `code-duplication-d41dc9935` (`dup-a34c2117a793`) [C++]: `R/EDI/src/fast_ordinal_cauchit_regression.cpp:1-47` vs `R/EDI/src/fast_ordinal_probit_regression.cpp:1-47` -- DONE: shared the unweighted fixed-link adapter for ordinal cauchit and probit. Rebuilt R kernel results match exactly.
  - `code-duplication-d48f0b621` (`dup-5b31a3214560`): `R/EDI/R/inference_all_abstract_rand.R:770-785` vs `R/EDI/R/inference_all_abstract_rand.R:790-805` -- DONE in 6166f9b5: the duplicate branches already call the central shift path. No additional source edit.
  - `code-duplication-d4c0c7f7a` (`dup-c48486186648`) [C++]: `R/EDI/src/fast_gaussian_lmm.cpp:565-583` vs `R/EDI/src/fast_gaussian_lmm.cpp:636-652` -- DONE: Gaussian LMM GLS, score and Fisher share checked input, group remapping and optional weights. Rebuilt R kernel results match exactly.
  - `code-duplication-d4ceca027` (`dup-d1a3e796a967`): `R/EDI/R/inference_incidence_exact_binomial.R:30-93` vs `R/EDI/R/inference_indicidence_exact_fisher.R:21-77` -- POSSIBLE DIVERGENCE BUG, check before merging (own TODO if confirmed): exact-binomial design check runs always, exact-Fisher only under `should_run_asserts()` -- DONE for argument validation: shared argument normalization, response and censoring checks. The Fisher constructor already rejects unsupported designs unconditionally, so the differing internal gate does not expose a public bypass. Four exact-binomial/Fisher guard test files passed.
  - `code-duplication-d54d5e887` (`dup-c59fc462a58f`) [C++]: `R/EDI/src/fast_gehan_wilcox.cpp:85-168` vs `R/EDI/src/fast_logrank.cpp:76-156` -- DONE: same shared survival rank kernel as d0bee2d47. Rebuilt R kernel results match exactly.
  - `code-duplication-d56b63aab` (`dup-d3f4295c00b8`): `R/EDI/R/inference_incidence_log_binomial.R:262-291` vs `R/EDI/R/inference_incidence_modified_poisson.R:188-199` -- DONE: shared the coefficient/convergence screening, preserving the model-specific probability and predictor checks. Modified Poisson predicate test passed.
  - `code-duplication-d5e5b1877` (`dup-5e66d7d6a084`): `R/EDI/R/inference_continuous_quantile_regr.R:230-352` vs `R/EDI/R/inference_proportion_quantile_regr.R:54-172` -- partly done: `code-duplication-d1b25b18a` merged the privates; the public skeleton is still copied -- DONE: shared the point-estimate and Wald method bodies after the previously merged private fits. Both quantile refit reference files passed.
  - `code-duplication-d63139ea4` (`dup-ccaf9d863fdd`): `R/EDI/R/design_fixed_greedy.R:159-178` vs `R/EDI/R/design_fixed_greedy_d_optimal.R:296-313` -- DONE: shared the treated-count validation and covariate-free draws. 24 seeded before/after draw matrices were identical across both designs and allocation settings.
  - `code-duplication-d6a11e876` (`dup-27d58e66d0f8`): `R/EDI/R/inference_incidence_KK_gcomp_abstract.R:410-437` vs `R/EDI/R/inference_incidence_KK_gcomp_abstract.R:449-472` -- re-detection of `code-duplication-d593b90a9` (DONE); should drop off the next scan -- DONE: alias of the already merged d593b90a9 family.
  - `code-duplication-d6c8eb597` (`dup-80086ada1649`): `R/EDI/R/inference_incidence_KK_gcomp_abstract.R:901-1012` vs `R/EDI/R/inference_incidence_gcomp.R:16-155` -- re-detection of `code-duplication-dfe6e2293` (DONE); should drop off the next scan -- DONE: alias of the already merged dfe6e2293 family.
  - `code-duplication-d6e5fae59` (`dup-1d2fe9089c45`): `R/EDI/R/inference_all_abstract_asymp_lik_std_mod_cache.R:23-69` vs `R/EDI/R/inference_survival_strat_cox.R:239-271` -- DONE: reused the common likelihood switches, preserving the early Wald path, per-class input checks and original fallbacks. Dispatch/Bartlett routing reference passed.
  - `code-duplication-d708f1f8e` (`dup-b60c9f7798cf`): `R/EDI/R/inference_ordinal_ordered_probit.R:176-225` vs `R/EDI/R/inference_ordinal_stereotype_logit.R:1337-1386` -- DONE: share the ordinal leaf override declaration and preserve each class’s specific methods. Both generators loaded under the original registry contracts.
  - `code-duplication-d79480795` (`dup-bd767b3b1e90`): `R/EDI/R/inference_count_KK_cond_poisson.R:1007-1031` vs `R/EDI/R/inference_count_KK_cond_poisson.R:1070-1093` -- DONE: share the weighted/unweighted matched contribution across likelihood, score and Hessian, keeping each reservoir formula and result type. Focused derivative reference passed.
  - `code-duplication-d7bfd0139` (`dup-8500784fdfc4`) [C++]: `R/EDI/src/fast_adjacent_category_logit.cpp:393-415` vs `R/EDI/src/fast_adjacent_category_logit.cpp:479-508` -- DONE: adjacent-category estimate and variance wrappers share outcome mapping and fitting. Rebuilt R kernel results match exactly.
  - `code-duplication-d7d618301` (`dup-e8c35417c731`) [C++]: `R/EDI/src/fast_gee.cpp:307-351` vs `R/EDI/src/fast_gee.cpp:354-392` -- family parse overlaps v1.0.7-TODO-43; the group sort is not covered there -- DONE: R GEE wrappers share group sorting, grouped fit and output conversion. The existing family parsing behavior is unchanged pending v1.0.7-TODO-43. Rebuilt R kernel results match exactly.
  - `code-duplication-d8450dc93` (`dup-38ee54497f68`) [C++]: `R/EDI/src/fast_logistic_regression.cpp:386-512` vs `R/EDI/src/fast_probit_regression.cpp:438-612` -- DONE: shared fit argument conversion, estimates, weighted results, and fixed-coefficient variance reporting across the GLM wrappers. Rebuilt R kernel results match exactly.
  - `code-duplication-d872ec3dd` (`dup-03478b9e1cf3`): `R/EDI/R/inference_count_hurdle.R:110-153` vs `R/EDI/R/inference_count_zero_inflated.R:358-393` -- DONE for the common count estimate: ZINB shares the conditional cache update with Hurdle/ZIP. Its conditional-only estimand contract stays in place. ZINB fit and reason reference passed.
  - `code-duplication-d89e34e9e` (`dup-348cb26a7183`) [C++]: `R/EDI/src/fast_continuation_ratio_regression.cpp:330-364` vs `R/EDI/src/fast_continuation_ratio_regression.cpp:391-433` -- DONE: continuation-ratio weighted and unweighted wrappers share result assembly while preserving the weighted-only field and field order. Rebuilt R kernel results match exactly.
  - `code-duplication-d8aa199fe` (`dup-37d956f7bdfa`): `R/EDI/R/inference_count_KK_cond_poisson.R:760-812` vs `R/EDI/R/inference_count_KK_cond_poisson.R:1750-1799` -- DONE: shared interval assembly and cache restoration. Six seeded before/after OneLik comparisons were identical.
  - `code-duplication-d8f5eab74` (`dup-b026b3ce7998`) [C++]: `R/EDI/src/fast_hurdle_poisson_glmm.cpp:595-663` vs `R/EDI/src/fast_hurdle_poisson_glmm.cpp:664-730` -- DONE: weighted and unweighted hurdle GLMM likelihood/score/Hessian wrappers share checked positive-count data construction. Rebuilt R kernel results match exactly.
  - `code-duplication-d912e6d2b` (`dup-6eab11b3bbec`) [C++]: `R/EDI/src/fast_log_binomial_regression.cpp:562-629` vs `R/EDI/src/fast_log_binomial_regression.cpp:804-868` -- DONE: weighted and unweighted constrained-binomial fits share result finalization and retain their separate working and effective weights. Rebuilt R kernel results match exactly.
  - `code-duplication-d913fbe2c` (`dup-405743f65354`): `R/EDI/R/inference_ordinal_cauchit.R:137-206` vs `R/EDI/R/inference_ordinal_cloglog.R:287-358` -- DONE: shared full-fit orchestration, design matrix, and cache handling while preserving cloglog’s multistart and treatment sign. 54 seeded before/after comparisons across the cumulative-link classes passed.
  - `code-duplication-d9607a7c1` (`dup-9e2c0a9f8178`): `R/EDI/R/inference_incidence_KK_gcomp_abstract.R:116-272` vs `R/EDI/R/inference_incidence_gcomp_abstract.R:123-301` -- DONE: shared six public RD wrappers and the randomization estimate; RR, cluster-cache, and marginal randomization reference tests passed.
  - `code-duplication-daf376ace` (`dup-1f433f508026`): `R/EDI/R/inference_incidence_modified_poisson.R:441-486` vs `R/EDI/R/inference_incidence_probit.R:376-421` -- DONE: shared class composition. The generator declarations, public and private method definitions, and both fit reference files match.
  - `code-duplication-db5595975` (`dup-3fa266e6a729`) [C++]: `R/EDI/src/fast_log_binomial_regression.cpp:376-441` vs `R/EDI/src/fast_log_binomial_regression.cpp:618-689` -- POSSIBLE DIVERGENCE BUG, check before merging (own TODO if confirmed): unweighted log-binomial IRLS takes `warm_start_weights` but never reads it -- DONE: shared constrained-binomial IRLS retains the current unweighted behavior. The warm-weight divergence is tracked in v1.0.7-TODO-127. Rebuilt R kernel results match exactly.
  - `code-duplication-db621c738` (`dup-a61a70528060`) [C++]: `R/EDI/src/fast_log_binomial_regression.cpp:460-581` vs `R/EDI/src/fast_log_binomial_regression.cpp:709-819` -- DONE: shared the weighted and unweighted constrained-binomial IRLS loop, retaining their own likelihood arithmetic and warm-start behavior. Rebuilt R kernel results match exactly.
  - `code-duplication-db68b8e31` (`dup-eb77e907ec3a`): `R/EDI/R/inference_count_zero_inflated.R:120-174` vs `R/EDI/R/inference_count_zero_inflated.R:341-387` -- DONE: both estimates use za_cached_conditional_estimate(); their initializers forward to the same base constructor. Count-family reference tests passed.
  - `code-duplication-dba30f68d` (`dup-21b487f963fb`): `R/EDI/R/inference_all_KK_quantile_regr_one_lik_abstract.R:85-134` vs `R/EDI/R/inference_continuous_KK_ols_one_lik.R:62-137` -- DONE: OLS and quantile OneLik share weighted estimation and cache handling with robust OneLik. All 72 seeded outputs and cache snapshots match.
  - `code-duplication-dbc57fae3` (`dup-0bea0bb60720`): `R/EDI/R/contracts_mixins.R:3318-3364` vs `R/EDI/R/design_component_registry.R:183-224` -- DONE: one dependency resolver preserves design and inference diagnostics. Registry snapshots and focused dependency tests passed.
  - `code-duplication-dbec652e7` (`dup-395b2ca21302`): `R/EDI/R/contracts_mixins.R:3206-3245` vs `R/EDI/R/design_component_registry.R:241-279` -- DONE: shared body-reference traversal and declaration validation, retaining inference super and forbidden references. All 83 component snapshots match.
  - `code-duplication-dc61886c3` (`dup-7bf412e7eaca`) [C++]: `R/EDI/src/fast_gee.cpp:322-336` vs `python/cpp/bindings_incidence.cpp:63-87` -- overlaps v1.0.7-TODO-43 (one shared GEE family parse) -- DONE: one core fit entry point sorts rows, groups labels, and parses the family for both bindings. Unknown-family rejection remains under TODO-43. R results match exactly on the rebuilt library, and all four rebuilt Python binding tests passed.
  - `code-duplication-dc78d3281` (`dup-c8291bff0887`): `R/EDI/R/design_abstract.R:410-493` vs `R/EDI/R/design_fixed_abstract.R:89-174` -- DONE: same family and verification as `code-duplication-d6b10061f` above
  - `code-duplication-dc91e2221` (`dup-27fab88a45dc`): `R/EDI/R/inference_all_abstract_asymp_lik_std_mod_cache.R:12-69` vs `R/EDI/R/inference_incidence_log_binomial.R:101-157` -- DONE: same shared likelihood p-value dispatch as the other standard-model branch. The focused dispatch comparisons passed.
  - `code-duplication-dd45c2fa8` (`dup-11b5cd15f2d7`): `R/EDI/R/inference_ordinal_cauchit.R:134-206` vs `R/EDI/R/inference_ordinal_ordered_probit.R:57-129` -- DONE: same shared cumulative-link full-fit helpers and 54-case verification as d913fbe2c.
  - `code-duplication-dd9c46373` (`dup-18a4061ca2d7`) [C++]: `R/EDI/src/fast_logistic_regression.cpp:434-511` vs `R/EDI/src/fast_poisson_regression.cpp:465-540` -- DONE: shared variance calculation and reporting; documented inputs and fitted-mean fields remain model-specific. Rebuilt R kernel results match exactly.
  - `code-duplication-ddad98657` (`dup-bf285fb350be`): `R/EDI/R/inference_all_abstract_rand.R:447-475` vs `R/EDI/R/inference_mixin_kk_gee_shared.R:173-200` -- DONE: shared observed-statistic, sequential Monte Carlo, and randomization p-value calculation. GEE already accepts alternatives and does not participate in the affine-cache optimization. All 12 seeded p-values match.
  - `code-duplication-dde2683cb` (`dup-d14222627cd9`): `R/EDI/R/inference_all_abstract_asymp_lik_std_mod_cache.R:145-183` vs `R/EDI/R/inference_continuous_KK_ols_one_lik.R:355-375` -- DONE: shared memoized likelihood p-values and failure recording while preserving the base-only support guard. OLS golden and independent likelihood-test references passed.
  - `code-duplication-ddf23fa3c` (`dup-1ba380677ef3`) [C++]: `R/EDI/src/fast_hurdle_negbin.cpp:125-138` vs `R/EDI/src/fast_hurdle_negbin.cpp:146-163` -- DONE: common negative-binomial truncated moment and intercept starts. Rebuilt R kernel results match exactly.
  - `code-duplication-de22418b2` (`dup-a7f3006dc4c4`): `R/EDI/R/inference_incidence_binomial_identity.R:649-698` vs `R/EDI/R/inference_proportion_beta.R:391-438` -- DONE: one delta-method cache helper with model-specific marginal functionals and failure codes. The seeded comparisons and marginal failure branch tests passed.
  - `code-duplication-de5860b48` (`dup-fd52b678b440`): `R/EDI/R/inference_incidence_binomial_identity.R:530-611` vs `R/EDI/R/inference_proportion_beta.R:153-237` -- DONE: shared estimand-aware cache and inference dispatch. All 50 seeded conditional/marginal outputs match and dispatch references passed.
  - `code-duplication-de67677f3` (`dup-0803feaefbb3`) [C++]: `R/EDI/src/fast_logistic_regression.cpp:392-466` vs `R/EDI/src/fast_poisson_regression.cpp:425-497` -- DONE: shared GLM fit input and result helpers. Same patch as d8450dc93. Rebuilt R kernel results match exactly.
  - `code-duplication-de783d17e` (`dup-1ece871a8c89`): `R/EDI/R/helper_matching.R:90-133` vs `R/EDI/R/helper_matching.R:146-169` -- DONE: matching and Lin matching use one structural-cache implementation with their own fields and kernels. All 120 cache and output snapshots match.
  - `code-duplication-de7e2b41e` (`dup-8f3ba82e1352`) [C++]: `R/EDI/src/robust_post_fit_speedups.cpp:296-339` vs `R/EDI/src/robust_post_fit_speedups.cpp:343-385` -- DONE: one sandwich post-fit implementation with separate cluster and row-wise meat callbacks. Rebuilt R kernel results match exactly.
  - `code-duplication-de9e00e72` (`dup-f24385724a76`): `R/EDI/R/inference_incidence_KK_gcomp_abstract.R:271-472` vs `R/EDI/R/inference_incidence_gcomp_abstract.R:300-517` -- re-detection of `code-duplication-db001874c` (DONE); should drop off the next scan
  - `code-duplication-ded18c68a` (`dup-6ca3192b49a2`) [C++]: `R/EDI/src/kk21_weights.cpp:1136-1181` vs `R/EDI/src/kk21_weights.cpp:1241-1287` -- DONE: shared stepwise selection for beta, negative-binomial and ordinal fits. Retained their failure handling, with the negative-binomial difference tracked in v1.0.7-TODO-238. Rebuilt R kernel results match exactly.
  - `code-duplication-df3056dcc` (`dup-3e3efd5c256a`) [C++]: `R/EDI/src/fast_log_binomial_regression.cpp:415-485` vs `R/EDI/src/fast_log_binomial_regression.cpp:659-734` -- DONE: same shared weighted/unweighted constrained-binomial IRLS loop as db621c738. Rebuilt R kernel results match exactly.
  - `code-duplication-df815ccee` (`dup-953983a5b28c`): `R/EDI/R/inference_proportion_gcomp.R:724-732` vs `R/EDI/R/inference_proportion_gcomp.R:737-745` -- DONE: one symmetric eigenvalue-flooring helper with explicit inversion. All 32 matrix outputs match.
  - `code-duplication-df90f4d8c` (`dup-281eb5818608`) [C++]: `R/EDI/src/fast_hurdle_poisson_glmm.cpp:595-651` vs `R/EDI/src/fast_hurdle_poisson_glmm.cpp:731-783` -- DONE: the model and likelihood/score/Hessian wrappers use one portable positive-row filter and subset builder. The fit keeps its early insufficient-data return. Rebuilt R kernel results match exactly.
  Added 2026-11-23 from run 45037204796 (`9186e6a5`, 2026-11-22): the run's 51 refactor verdicts (issue #61); its two
  divergence_bug verdicts are v1.0.7-TODO-170 and v1.0.7-TODO-171. Fourteen of the 51 are flagged as possible divergence
  bugs and should be checked before merging.
  - `code-duplication-d03e1cc0f` (`dup-62427e559c21`): `R/EDI/R/inference_continuous_lin.R:442-491` vs `R/EDI/R/inference_continuous_ols.R:476-522` -- DONE: shared Gaussian likelihood/spec construction and fixed-coefficient refits. Eight seeded workflows match.
  - `code-duplication-d07d94f12` (`dup-781c3eba4ee9`): `R/EDI/R/inference_mixin_kk_passthrough.R:118-142` vs `R/EDI/R/inference_mixin_kk_passthrough.R:164-182` -- DONE: serial, parallel, and debug refits share sample setup and estimation. The debug-only refresh is preserved and produced the same estimates on the fixtures. All 144 before/after draw results match.
  - `code-duplication-d1421e1c6` (`dup-ad22cc9e05e1`) [C++]: `R/EDI/src/rerandomization_helpers.cpp:57-69` vs `R/EDI/src/rerandomization_helpers.cpp:71-82` -- DONE: forced-balance and fixed-count randomization use one shuffle loop and preserve the RNG sequence. Rebuilt R kernel results match exactly.
  - `code-duplication-d14868fe3` (`dup-7dda27e13bf2`): `R/EDI/R/inference_count_zero_augmented_poisson_abstract.R:242-256` vs `R/EDI/R/inference_count_zero_augmented_poisson_abstract.R:272-286` -- DONE: common BCa rejection and named-NA interval handling. The CI signatures match the base CI APIs, while p-values continue forwarding their fraction argument. Both focused bootstrap files passed.
  - `code-duplication-d15664876` (`dup-9428ea78e32b`): `R/EDI/R/inference_ordinal_cauchit.R:93-137` vs `R/EDI/R/inference_ordinal_ordered_probit.R:471-514` -- DONE: one likelihood specification with the original warm-start policy per link. All 18 seeded null-fit comparisons match. Cauchit policy differences tracked in v1.0.7-TODO-243.
  - `code-duplication-d20db4083` (`dup-ee84d31f8808`) [C++]: `R/EDI/src/fast_log_binomial_regression.cpp:518-582` vs `R/EDI/src/fast_log_binomial_regression.cpp:801-872` -- DONE: the preparation block is shared in the constrained-binomial IRLS kernel, as in db621c738. Rebuilt R kernel results match exactly.
  - `code-duplication-d2164341b` (`dup-7ba91e25902b`) [C++]: `R/EDI/src/fast_log_binomial_regression.cpp:604-812` vs `R/EDI/src/fast_log_binomial_regression.cpp:894-1082` -- DONE: the IRLS body and fit finalization are shared as in db621c738. Rebuilt R kernel results match exactly.
  - `code-duplication-d286f6d5e` (`dup-74fed185bef1`) [C++]: `R/EDI/src/fast_gaussian_lmm.cpp:403-420` vs `R/EDI/src/fast_gaussian_lmm.cpp:572-590` -- DONE: Gaussian LMM model fitting and derivative wrappers share contiguous group remapping. Their input coercion and weights remain at the boundary. Rebuilt R kernel results match exactly.
  - `code-duplication-d2c92521f` (`dup-753e9d723d07`) [C++]: `R/EDI/src/fast_logistic_regression.cpp:634-712` vs `R/EDI/src/fast_poisson_regression.cpp:496-571` -- DONE: same shared variance calculation and reporting as dd9c46373. Rebuilt R kernel results match exactly.
  - `code-duplication-d2e855eb9` (`dup-cca84c6e9584`): `R/EDI/R/inference_count_KK_combined.R:310-339` vs `R/EDI/R/inference_ordinal_KK_combined.R:562-588` -- DONE: shared backend dispatch and native fit initialization. Preserved count-specific jackknife SE inflation. Six seeded workflows match. The behavior difference is tracked in v1.0.7-TODO-244.
  - `code-duplication-d33781699` (`dup-fd8056940861`): `R/EDI/R/inference_ordinal_cloglog.R:67-107` vs `R/EDI/R/inference_ordinal_ordered_probit.R:268-301` -- DONE: same shared ordinal weighted fit and seeded tests as the preceding weighted-surrogate family.
  - `code-duplication-d3a37242b` (`dup-1bc99d4593d2`) [C++]: `R/EDI/src/kk21_weights.cpp:678-727` vs `R/EDI/src/kk21_weights.cpp:826-879` -- DONE: shared univariate covariate scoring loop and OLS fallback; each model keeps its own response transform and score. Rebuilt R kernel results match exactly.
  - `code-duplication-d3c08cd80` (`dup-16edf232d0b4`): `R/EDI/R/inference_continuous_lin.R:141-202` vs `R/EDI/R/inference_continuous_ols.R:154-216` -- DONE: Lin and OLS share the weighted fit, existing native/QR fallback, and cache update. All 64 weighted refits match.
  - `code-duplication-d517ba962` (`dup-be0576598be3`): `R/EDI/R/inference_continuous_KK_robust_regr_ivwc.R:210-247` vs `R/EDI/R/inference_survival_GLMM_weibull_frailty_loggamma.R:324-374` -- DONE: common IVWC cache checks and pooling with the original model-specific SE behavior. All 30 seeded workflows match.
  - `code-duplication-d5284f092` (`dup-30a5f25e14cd`): `R/EDI/R/inference_survival_strat_cox.R:676-689` vs `R/EDI/R/inference_survival_strat_cox.R:690-702` -- DONE: one native fit/context cache updater. All 12 seeded stratified Cox workflows match.
  - `code-duplication-d5867314f` (`dup-78103d4c1c9b`): `R/EDI/R/inference_incidence_KK_gcomp_abstract.R:360-541` vs `R/EDI/R/inference_incidence_gcomp_abstract.R:411-598` -- DONE: common coefficient check, standardization, effect inference, and cache fill. All 24 seeded snapshots match.
  - `code-duplication-d586bfb11` (`dup-21f4a388433b`): `R/EDI/R/inference_continuous_KK_ols_one_lik.R:112-147` vs `R/EDI/R/inference_survival_KK_lwa_cox_one_lik_abstract.R:99-121` -- DONE: shared alpha validation and Wald CI setup, with overloads preserving each likelihood inversion. Both migration golden files passed.
  - `code-duplication-d58a41a25` (`dup-c894cf6d2f0f`): `R/EDI/R/inference_all_average_diff.R:258-289` vs `R/EDI/R/inference_all_simple_wilcox.R:428-459` -- DONE: shared Gaussian null simulation and retained model-specific fitting. Twelve simulations and their final RNG states match exactly.
  - `code-duplication-d590bf12e` (`dup-1bde054f4a23`): `R/EDI/R/inference_incidence_KK_cond_logit.R:867-899` vs `R/EDI/R/inference_survival_GLMM_weibull_frailty_loggamma.R:344-373` -- DONE: same common IVWC fit and pool helper as d517ba962. The conditional-logit path retains its own match refresh and residual degrees of freedom.
  - `code-duplication-d5df38ede` (`dup-23b0189638cd`): `R/EDI/R/inference_ordinal_cauchit.R:278-344` vs `R/EDI/R/inference_ordinal_proportional_odds.R:250-317` -- DONE: one cumulative-link class declaration. The proportional-odds override and cauchit default complexity are retained; see TODO-191 for the cauchit warm-start policy.
  - `code-duplication-d5e145b6f` (`dup-74e315bcd22f`) [C++]: `R/EDI/src/fast_coxph_regression.cpp:1174-1244` vs `R/EDI/src/fast_weibull_regression.cpp:835-915` -- DONE: shared the survival bootstrap draw loop. The Cox and Weibull coefficients, including smoothed replicates, match exactly on the rebuilt package.
  - `code-duplication-d61b1e65d` (`dup-7a3c5e76926c`) [C++]: `R/EDI/src/fast_zero_augmented_poisson.cpp:156-168` vs `R/EDI/src/fast_zero_augmented_poisson.cpp:173-188` -- DONE: one diagonal-block accumulator for both ZIP Hessian observation branches. Rebuilt R kernel results match exactly.
  - `code-duplication-d6bd896f0` (`dup-5be91e2d8c8c`): `R/EDI/R/inference_ordinal_cauchit.R:139-208` vs `R/EDI/R/inference_ordinal_cloglog.R:290-361` -- DONE: same cumulative-link full-fit merge and verification as d913fbe2c.
  - `code-duplication-d6dd4bb22` (`dup-4a855c5b3ea6`) [C++]: `R/EDI/src/fast_ordinal_clmm.cpp:120-153` vs `R/EDI/src/fast_poisson_glmm.cpp:415-444` -- DONE: one multistart fitter for Poisson, logistic, and ordinal mixed models. The CLMM still retains all finite candidates for polishing. Rebuilt R kernel results match exactly.
  - `code-duplication-d7d373540` (`dup-8cf00df7147b`): `R/EDI/R/inference_ordinal_cauchit.R:136-208` vs `R/EDI/R/inference_ordinal_ordered_probit.R:57-129` -- DONE: one full-fit routine with explicit warm-start accessor per link, as in dd45c2fa8.
  - `code-duplication-d7f65f74b` (`dup-34bf68e1fb0d`): `R/EDI/R/inference_incidence_KK_gcomp_abstract.R:116-280` vs `R/EDI/R/inference_incidence_gcomp_abstract.R:123-309` -- DONE: same paired GComp public wrappers and randomization merge as d9607a7c1.
  - `code-duplication-d84d305f3` (`dup-0ce60a39bcff`): `R/EDI/R/inference_continuous_KK_ols_one_lik.R:47-137` vs `R/EDI/R/inference_continuous_KK_robust_regr_one_lik.R:48-130` -- DONE: same point and weighted estimators across the stacked OLS and robust workflows, with 72 seeded comparisons.
  - `code-duplication-d853f318a` (`dup-2b57c27e00a4`): `R/EDI/R/inference_survival_strat_cox.R:649-691` vs `R/EDI/R/inference_survival_strat_cox.R:749-790` -- DONE: one prebuilt Cox fit helper with the original fallback and cache labels retained. All 12 seeded workflows match. The behavior difference is tracked in v1.0.7-TODO-245.
  - `code-duplication-d9383b909` (`dup-2d175b52b684`): `R/EDI/R/inference_survival_GLMM_weibull_frailty_loggamma.R:336-374` vs `R/EDI/R/inference_survival_GLMM_weibull_frailty_normal.R:359-395` -- DONE: one IVWC fit and pooling algorithm. The existing normal-frailty NULL match-data guard remains separate. All 30 seeded scenarios match.
  - `code-duplication-d971fa2d0` (`dup-d8550248d5a0`) [C++]: `R/EDI/src/fast_survival_models_optim.cpp:650-659` vs `R/EDI/src/fast_survival_models_optim.cpp:661-670` -- DONE: one fixed-parameter failure result builder retaining the exception reason and objective re-evaluation. Rebuilt R kernel results match exactly.
  - `code-duplication-d97d93309` (`dup-738f7c904be2`) [C++]: `R/EDI/src/fast_logistic_glmm.cpp:380-406` vs `R/EDI/src/fast_logistic_glmm.cpp:410-435` -- DONE: same shared logistic GLMM testing data builder as d2cb1831f. Rebuilt R kernel results match exactly.
  - `code-duplication-d9966a006` (`dup-faf67873824e`) [C++]: `R/EDI/src/_helper_functions_core.h:1859-1890` vs `R/EDI/src/_helper_functions_core.h:1891-1921` -- DONE: one fixed-parameter preparation and result expansion helper for both curvature-based optimizers. Rebuilt R kernel results match exactly.
  - `code-duplication-da55699c9` (`dup-a8d3d55a6f41`): `R/EDI/R/inference_survival_GLMM_weibull_frailty_normal.R:345-367` vs `R/EDI/R/inference_survival_KK_strat_cox.R:267-289` -- DONE: shared IVWC cache and match-data setup. The normal-frailty cache shortcut is retained because it records SE on every fit. All 30 seeded scenarios match.
  - `code-duplication-dab3ec8ba` (`dup-568f77559618`): `R/EDI/R/inference_ext_m_out_of_n_bootstrap.R:62-112` vs `R/EDI/R/inference_ext_prw_subsampling.R:57-107` -- DONE: the common subsampling and m-out-of-n draw/refit path and its tests are recorded in the earlier matching family.
  - `code-duplication-dac68e91d` (`dup-e4bb88b1e488`): `R/EDI/R/inference_class_registry.R:3149-3163` vs `R/EDI/R/inference_class_registry.R:3169-3186` -- DONE: one checked generator lookup for both registry traversals. Whole-registry guard tests passed.
  - `code-duplication-db1a1593e` (`dup-4be9360a3eb0`): `R/EDI/R/inference_all_abstract_non_param_boot.R:2440-2456` vs `R/EDI/R/inference_all_abstract_non_param_boot.R:2567-2582` -- DONE: shared finite BCa jackknife values, stratum alignment, and gate checks. Seeded BCa regression tests passed.
  - `code-duplication-dc2e938b7` (`dup-c430dcafd64e`): `R/EDI/R/inference_ordinal_adj_cat_logit.R:8-72` vs `R/EDI/R/inference_ordinal_stereotype_logit.R:334-394` -- DONE: adjacent-category and stereotype use the same weighted surrogate, with stereotype’s existing coefficient guard and diagnostic handling. Focused guard tests passed.
  - `code-duplication-dc38e164b` (`dup-46f330704001`): `R/EDI/R/inference_ordinal_ordered_probit.R:30-84` vs `R/EDI/R/inference_ordinal_proportional_odds.R:80-139` -- DONE: same cumulative-link fit orchestration, preserving model-specific catch/retry and fit checks. Both likelihood and fit output comparisons passed.
  - `code-duplication-dc67f77bd` (`dup-795fe533cf12`): `R/EDI/R/inference_all_abstract_rand.R:482-516` vs `R/EDI/R/inference_mixin_kk_gee_shared.R:176-207` -- DONE: same shared randomization p-value workflow and verification as ddad98657.
  - `code-duplication-dc6d70509` (`dup-b5ece4323f44`): `R/EDI/R/design_abstract.R:417-518` vs `R/EDI/R/design_fixed_abstract.R:90-191` -- DONE: same design response ingestion family and 120 seeded comparisons as d6b10061f.
  - `code-duplication-dd01a78e4` (`dup-1afcc07d3228`) [C++]: `R/EDI/src/fast_logistic_regression.cpp:647-713` vs `R/EDI/src/fast_probit_regression.cpp:605-670` -- DONE: same shared GLM variance reporter as d8450dc93. Rebuilt R kernel results match exactly.
  - `code-duplication-ddc856d68` (`dup-a646215cf3fb`) [C++]: `R/EDI/src/_helper_functions_core.h:283-317` vs `R/EDI/src/_helper_functions_core.h:334-360` -- DONE: the row-major Eigen map uses the existing weighted cross-product path. Reference tests and seeded kernel comparisons passed.
  - `code-duplication-ddddf4f3d` (`dup-d9617a3cac16`) [C++]: `R/EDI/src/fast_poisson_regression.cpp:459-528` vs `R/EDI/src/fast_probit_regression.cpp:514-623` -- DONE: shared fit marshaling and common results in d8450dc93. Rebuilt R kernel results match exactly.
  - `code-duplication-de147f919` (`dup-02d020585d2c`): `R/EDI/R/inference_survival_coxph.R:358-378` vs `R/EDI/R/inference_survival_coxph.R:388-408` -- DONE: shared Cox general-censoring guard and Wald cache preparation. General-censoring and native-reference tests passed.
  - `code-duplication-deb78240f` (`dup-5241962b7a38`): `R/EDI/R/inference_continuous_KK_ols_one_lik.R:397-479` vs `R/EDI/R/inference_continuous_KK_robust_regr_one_lik.R:366-429` -- DONE: one stacked design and rank-reduction routine. Fit diagnostics remain model-specific. The 72 seeded snapshots match.
  - `code-duplication-deea3181d` (`dup-26172419b01d`): `R/EDI/R/inference_count_poisson.R:950-962` vs `R/EDI/R/inference_incidence_risk_diff.R:321-332` -- DONE: shared finite treatment-coefficient check. Kept each model’s convergence and SE policy. The perfect-fit risk-difference regression and Poisson reference tests passed.
  - `code-duplication-df6297951` (`dup-b204ea6df4fc`): `R/EDI/R/inference_incidence_KK_combined.R:82-117` vs `R/EDI/R/inference_proportion_KK_combined.R:66-106` -- DONE: binomial KK GEE classes share override declarations and backend wiring. The constructor-specific geepack check is preserved. Randomization alternatives and GEE references passed.
  - `code-duplication-df6be3096` (`dup-15964dd92780`): `R/EDI/R/inference_count_KK_cond_poisson.R:846-882` vs `R/EDI/R/inference_count_KK_cond_poisson.R:927-956` -- DONE: the KK hurdle and conditional Poisson OneLik confidence intervals and p-values share dispatch. The focused migration and conservative-test references passed.
  - `code-duplication-dfa2f5560` (`dup-6e848545caae`): `R/EDI/R/inference_count_poisson.R:309-344` vs `R/EDI/R/inference_count_poisson.R:436-470` -- DONE: one model-plus-design CI procedure and one p-value procedure shared across the four Poisson likelihood paths. The design-conservative reference suite passed.
  - `code-duplication-dfe3bfba7` (`dup-f1e6c6e01c40`) [C++]: `R/EDI/src/fast_log_binomial_regression.cpp:558-629` vs `R/EDI/src/fast_log_binomial_regression.cpp:843-919` -- DONE: same shared constrained-binomial IRLS implementation as db621c738. Rebuilt R kernel results match exactly.
  - `code-duplication-dfee4a016` (`dup-4f9b19023d97`) [C++]: `R/EDI/src/fast_weibull_regression.cpp:447-535` vs `R/EDI/src/fast_weibull_regression.cpp:640-736` -- DONE: shared estimate-only, information, and covariance output for exact/right-censored and general-censoring Weibull fits. Seeded and independent references passed.

<a id="todo-55"></a>
<!-- pre-split-id: 1.0.6/197; 2026-11-25 -->

- [ ] TODO-55 (added 2026-11-19, agent, owner request; found by the Phase 0 algorithm-research bench run 44048167550,
  finding `beta-regression-mle#43925959437.1`): **Every `betareg` call in EDI fails, so the beta fits silently fall
  back to OLS on logit(y).** All three call sites pass `betareg::betareg.control(start = list(phi = ...))`. In betareg
  3.2.6 `start` must be the full parameter vector (mean coefficients and precision), so a bare `phi` makes `optim`
  stop with "initial value in 'vmmin' is not finite" on any data; reproduced on a plain n = 200 dataset, where the
  same call without `start` fits normally. Affected:
  (1) `InferencePropZeroOneInflatedBeta$compute_estimate_with_bootstrap_weights()`
  (`inference_proportion_zero_one_inflated_beta.R` ~L286-296): the error is swallowed by `tryCatch`, so every
  Bayesian-bootstrap replicate of the ZOIB conditional estimate is the `lm.wfit` fallback on `logit(y_mid)`, a
  different estimator from the point estimate, with no warning;
  (2) and (3) the `betareg` fallbacks of the beta-regression wrappers in `helper_glm_fit.R` (~L1193 and ~L1284),
  reached when `fast_beta_regression_cpp` fails; they warn "betareg fallback failed" and use OLS on logit(y).
  Fix: drop `start`, or pass a complete start (mean coefficients from the logit-OLS fit, then `phi`); check the
  betareg version range EDI supports. Test: a small fixture with exact 0s/1s where the bootstrap replicate's
  estimate matches a direct weighted `betareg` fit, and a forced-fallback test for each `helper_glm_fit.R` path.
  Then rerun the Phase 0 bench spec for `beta-regression-mle#43925959437.1`, whose current side is this code (see
  v1.1.0-TODO-197).
  - Fixed 2026-12-07 (agent, uncommitted): `start` dropped at all three call sites, and the two `helper_glm_fit.R`
    fallbacks' `b` no longer carries `(phi)` (both choices: DECISION-v1.0.7-TODO-55). New test
    `testthat_bulk/test-betareg-calls-fit-without-partial-start.R` (10 pass; 8 fail on the old code): the ZOIB bootstrap replicate matches a direct weighted `betareg` fit, and each forced fallback
    matches `betareg`'s coefficients, phi and variance. `test-fast-beta-regression-cpp-fallback-chain-reference.R`
    updated to match. NEWS under "Changes that alter results". Remaining: rerun the
    Phase 0 bench spec for `beta-regression-mle#43925959437.1` (CI).
  - Owner decision pending: [DECISION-v1.0.7-TODO-55](PENDING_DECISIONS.md#DECISION-v1.0.7-TODO-55) (drop `start` as built, or a complete start; `b` without `(phi)`?).
  - Decided 2026-12-14 (owner): delete the unused ZOIB wrapper (done in a0609284); see [DECISION-v1.0.6-TODO-197](COMPLETED_DECISIONS.md#DECISION-v1.0.6-TODO-197).
  - 2026-12-22: updated Phase 0 spec `beta-regression-mle--43925959437-1.json` to match the fallback that
    uses betareg’s default start. The local eight-block ABBA rerun matched the coefficients within 6.16e-11
    and measured a candidate/current median time ratio of 0.0250 (95% interval 0.0230–0.0274). The fallback
    regression passed on checkout R sources.

<a id="todo-56"></a>
<!-- pre-split-id: 1.0.6/198; 2026-11-25 -->

- [x] TODO-56 (added 2026-11-19, agent, owner request; found by the Rd audit, PR #65): **The published reference page
  of `InferenceIncidKKCondLogitGLMMOneLik` shows `Warning: number of rows of result is not a multiple of vector length
  (arg 1)`.** That is R's recycling warning from `cbind`/`rbind` or a matrix fill whose pieces have different lengths,
  raised somewhere in the example's fit (KK14, n = 10, two covariates, Bernoulli(0.5) responses; the clogit plus
  reservoir-logit path since v1.0.5-TODO-187). A silent recycling usually means a vector built with the wrong length
  (for example per-pair versus per-subject, or the reservoir rows dropped from one piece), so the estimate may be
  wrong, not just noisy. Find the call (`options(warn = 2)` on the example, then `traceback()`), fix the lengths, and
  add a test that the example's data fit without warnings and match a direct `survival::clogit` + `glm` fit. Check
  the IVWC sibling, which shares the abstract class.
  - Fixed the reservoir-only branch: a length-zero intercept column is bound when there are no discordant pairs.
    A seeded 10-subject KK14 regression checks the fit against the reservoir-only binomial `glm`. The existing
    mixed pair/reservoir and IVWC references pass in the same bulk test file.

<a id="todo-57"></a>
<!-- pre-split-id: 1.0.6/199; 2026-11-25 -->

- [x] TODO-57 (added 2026-11-19, agent, owner request; found by the Rd audit, PR #65): **The `InferenceSuite`
  example's `\donttest` block takes about 138 s.** `R CMD check --as-cran` runs `\donttest` examples, and CRAN asks for
  examples that finish in seconds (the audit flags anything over 60 s). Shrink the example (fewer classes, smaller n,
  a subset of procedures, or no resampling), or move the full run to a vignette and keep a short call that shows the
  API. Done when the Rd audit reports the block under 60 s and the page still shows a meaningful result.
  The Rd audit runner measured 0.876 s for the full block. The example returns two successful Wald rows.

<a id="todo-58"></a>
<!-- pre-split-id: 1.0.6/200; 2026-11-25 -->

- [x] TODO-58 (added 2026-11-19, agent, owner request; found by the Rd audit, PR #65, which runs each complete
  example block under up to 5 seeds): **Examples that warn under some seeds.** EDI's warnings are correct in each case;
  the examples use data too small or settings too coarse for what they show:
  (1) `InferenceIncidBinomialIdentityRiskDiff` (seeds 2, 5) and `InferenceIncidLogBinomial` (seed 2): boundary MLE
  warning; `InferenceIncidLogBinomial` (seeds 4, 5): covariate dropped and refit;
  (2) `InferenceIncidKKGEE` (seed 4): fitted probabilities 0 or 1, separation, sandwich SE degenerate;
  (3) `InferenceSurvivalKMDiff` (seeds 1, 5): control arm has no usable response or its median is not reached;
  (4) `SimulationFramework` (all 5 seeds, `InferenceContinOLS` BCa at B = 50) and `SimulationFrameworkReport`
  (seeds 2, 4, BCa at B = 201): BCa adjustment on the boundary, p-value NA;
  (5) `tune_EDI_for_this_machine` (all 5 seeds): `InferenceIncidLogRegr` drops covariate `z` and reports separation.
  Fix the example data, not the warnings: larger n or a less extreme design for (1)-(3); `type = "percentile"` or
  B >= 501 for (4) where the run time allows; for (5), less separable synthetic incidence data in the tuner's fixture
  (coordinate with the proportion-fixture item in this file, which edits the same generator family). Done when every
  example runs warning-free under the audit's 5 seeds, or a warning that is the point of the example is wrapped in
  `suppressWarnings(..., classes = ...)` with a comment saying why.
  - Status 2026-12-03 (agent): each listed page's full `\examples` (with `\donttest`, extracted by
    `tools::Rd2ex`) was rerun under `set.seed(1:5)` on the installed build. Items (1), (2), (3), (5) and
    `SimulationFrameworkReport` were already warning-free (earlier example rewrites). `SimulationFramework` no longer
    hit the BCa warning but instead warned `edi_treatment_not_identified_warning` from the legacy
    `InferenceContinKKOLSIVWC` in seeds 2-5; n = 40 did not cure it. The example now uses
    `InferenceContinKKOLSOneLik` (the IVWC classes are legacy and stay out of public examples), changed in the roxygen
    (`R/EDI/R/simulations_framework.R` L312) and in `man/SimulationFramework.Rd`. All seven pages now run with 0
    warnings under all 5 seeds.

### Code bugs found by the source-comment-rot fixes, 2026-11-19
The source-comment-rot decisions fixed in 21e0679a rewrote these comments to describe the current code. The code
itself still needs a look.

<a id="todo-59"></a>
<!-- pre-split-id: 1.0.6/223; 2026-11-25 -->

- [x] TODO-59 (added 2026-11-19, owner; audit decision `source-comment-rot-d06973fef`): **`fast_beta_regression`
  reports the observed Hessian as `fisher_information`.** `R/EDI/src/fast_beta_regression.cpp` sets `fit.XtWX =
  fun.hessian(params)`, the exact observed Hessian of the negative log-likelihood, and `vcov` inverts it, while
  `BetaRegression::expected_hessian()` is never called. The old docs said expected (working-weights) information.
  - Decide which is intended. If expected information: call `expected_hessian()` for `fisher_information` and keep
    the observed one under `observed_information`, as the other likelihood kernels do. If observed: delete the dead
    `expected_hessian()`.
  - Done when: the label matches the matrix, the unused code is gone, and a test compares both matrices with a
    numerical Hessian on a small fixture. Changing the matrix behind `vcov` changes SEs, so it needs a NEWS bullet.
  - Status 2026-12-03 (agent): resolved as "observed", with no result change. The roxygen rewritten in 21e0679a
    already documents `fisher_information` as the observed information that `vcov` inverts, so label and matrix
    agree. The premise that `expected_hessian()` is dead is wrong: the shared convergence rule in
    `_helper_functions_core.h` (`has_expected_hessian_method`, ~L1421-1438) calls it through SFINAE for the
    Newton-decrement check when the observed Hessian is not PD. Deleting it would change convergence, so it stays,
    with a comment in `fast_beta_regression.cpp` saying where it is used (comment-only C++ edit). New test
    `R/dev_tests/testthat_bulk/test-beta-regression-fisher-information-is-observed-hessian.R` (4 pass on the
    installed build): `fisher_information` matches a numerical Hessian of the beta negative log-likelihood in
    (beta, log phi) to 1e-4, `vcov` is its inverse, and it differs from the expected information. No SE changes,
    so no NEWS. If the owner would rather have `fisher_information` mean expected information everywhere (as in the
    other likelihood kernels), that is a later, result-moving change.

<a id="todo-60"></a>
<!-- pre-split-id: 1.0.6/224; 2026-11-25 -->

- [x] TODO-60 (added 2026-11-19, owner; `source-comment-rot-d77150edf`): **`fast_log_pnorm` is a constant for every
  x <= -8.** It returns -35.0496 there (and -6.661e-16 for x >= 8), with no asymptotic lower tail; log Phi(-10) is
  about -53.2. Censored-normal likelihoods that call it (`fast_survival_models_optim.cpp`) get no gradient far into
  the lower tail.
  - Replace the clamp with the standard asymptotic tail (log Phi(x) = log(phi(x)/|x|) + log of the Mills-ratio
    series, or `R::pnorm(x, 0, 1, 1, 1)` where R is available); this overlaps v1.1.0-TODO-50's erfcx item
    (`normal-cdf-quantile#43925959437.1`), so take whichever lands first.
  - Done when: |fast_log_pnorm(x) - pnorm(x, log.p = TRUE)| < 1e-12 relative on x in [-40, 8], with a test.
  - Done 2026-11-28 (agent, owner request): the fix landed in e8054fe8 (`fast_erfc.h:94-106`: `log1p` for x >= 0,
    `log(0.5*erfc)` down to -20, then the Mills-ratio series in log space). It is compiled into the current `EDI.so` and
    the installed build, and `tests/testthat/test-dep-cens-transform-fast-pnorm.R` (relative error < 1e-12 on [-40, 8],
    monotone, +/-Inf) passes 10/10 under `load_all(compile = FALSE)`. This also does the `fast_log_pnorm` half of
    v1.1.0-TODO-22's tail-branch item; `pnorm_fast` is still open there. No probit-specific tail test was added: probing
    one found a separate bug, the probit L-BFGS path (`optimization_alg = "lbfgs"`) ending at `neg_ll = NaN`,
    `converged = FALSE` and a wrong slope (0.924 vs glm 0.676) when misfits sit far in the tails, while IRLS matches glm.
    Likely cause (not verified): the generalized residual divides by `1 - pnorm_fast(eta)`, which is 0 beyond about 8.3. Tracked as
    v1.0.7-TODO-250.

<a id="todo-61"></a>
<!-- pre-split-id: 1.0.6/225; 2026-11-25 -->

- [x] TODO-61 (added 2026-11-19, owner; `source-comment-rot-d4adc9b4d`): **`prob_clip_eps` assert accepts 0.5.**
  `R/EDI/R/inference_incidence_gcomp_abstract.R` checks `assertNumber(prob_clip_eps, lower = 0, upper = 0.5)`
  (inclusive), while a separate `stop()` rejects `>= 0.5`. Behavior is correct; tighten the assert (e.g.
  `upper = 0.5 - .Machine$double.eps`) and drop the redundant `stop()`, keeping the error message.
  - Done when: one check, and a test that 0.5 errors.
  - Consolidated validation into one guard with a strict upper bound. The focused regression rejects 0.5 and accepts
    the nearest representable value below it for both incidence g-computation constructors.

<a id="todo-62"></a>
<!-- pre-split-id: 1.0.6/226; 2026-11-25 -->

- [x] TODO-62 (added 2026-11-19, owner; `source-comment-rot-d6554d59d`): **`edi_tuning_verify_parallel_deviation`
  cannot detect a serial-vs-parallel difference.** `R/EDI/R/local_machine_tuning_correctness.R` fits the same class
  on two identical seeded experiments without setting or varying the core count, so both fits run under the same
  core setting.
  - Run one fit with one core and the other with `num_cores`, restoring the setting afterward, and compare.
  - Done when: a test plants a core-count-dependent estimator and the check flags it.

<a id="todo-63"></a>
<!-- pre-split-id: 1.0.6/227; 2026-11-25 -->

- [x] TODO-63 (added 2026-11-19, owner; `source-comment-rot-de20927dd`): **`bootstrap_match_indices.cpp` cannot be
  compiled under `EDI_CORE_ONLY`.** It includes `<RcppEigen.h>` unconditionally and has no `#ifdef EDI_CORE_ONLY`
  guard, although `bootstrap_m_indices_internal` has no R dependency. Apply the guard pattern of
  `bootstrap_indices.cpp` (core function outside, Rcpp wrapper inside `#ifndef EDI_CORE_ONLY`).
  - Verified by compiling this translation unit alone in both portable and R modes. The R RNG regression passed
    against the installed package.

<a id="todo-65"></a>
<!-- pre-split-id: 1.0.6/229; 2026-11-25 -->

- [x] TODO-65 (added 2026-11-19, owner; `source-comment-rot-d8959b19b`): **`InferencePropQuantileRegr`'s
  Bayesian-bootstrap refits use a different solver from its main fit.** The point and variance fits use
  `method = "fn"`, but the weighted `quantreg::rq()` in the shared `compute_quantile_estimate_with_bootstrap_weights`
  (`R/EDI/R/inference_continuous_quantile_regr.R`) uses the default `"br"`, so replicates and the original estimate
  come from different solvers.
  - Pass `private$quantile_full_method` (when not `NA`) to the weighted `rq()` call, so each class uses one solver.
  - Done when: the proportion class's weighted fit uses "fn", the continuous class is unchanged, and a test checks
    that unit weights reproduce the point estimate.

<a id="todo-66"></a>
<!-- pre-split-id: 1.0.6/236; 2026-11-25 -->

- [x] TODO-66 (added 2026-11-19, owner; from the algorithm-research triage of run 44358397244, finding
  `kk21-covariate-weights#44358397244.1`, checked against the code; CHANGES RESULTS): **KK21 negative-binomial theta
  Newton step has the wrong sign.**
  - `univariate_negbin_tstat` (`R/EDI/src/kk21_weights.cpp:570`) and `multivariate_negbin_tstat` (`:1045`) update
    `theta_new = theta - score / info`, but `info` there is the negative second derivative of the log-likelihood (the
    same expression as `MASS::theta.ml`'s `i`), so the Newton step is `theta + score / info`. As written each step
    moves away from the MLE and theta walks to the [0.01, 1000] clamp. The R reference in
    `R/EDI/tests/testthat/test-kk21-negbin-fast-digamma.R:37` copies the wrong sign, so the test cannot catch it.
  - Fix: flip the sign at both sites and in the test reference; optionally step on log(theta) or add step-halving
    (as `fastglm_nb` does) so theta stays positive without the clamp.
  - Test: on a fixture, theta-hat matches `MASS::theta.ml(y, fitted(MASS::glm.nb(...)))` to tolerance and is not at a
    clamp, for both the univariate and multivariate paths.
  - Changes KK21 count-design weights (the `count_use_speedup = FALSE` negbin path): add a NEWS bullet and rerun the
    KK21 count weight comparisons and the affected dev_tests CSVs.
  - Done when: both sites fixed, the theta.ml test passes, NEWS notes the changed weights.
  - 2026-12-03: both paths now share one theta-update helper. Corrected the sign there;
    replaced the mirrored R iteration with comparisons to independent MASS fits using
    an interior `theta.ml` solution. Added NEWS. Native test execution and result
    regeneration remain open.
  - Status 2026-12-03 (agent): verified natively. The fix is in `fc14c6d9` (10:13), which the owner's 20:03 build
    contains. `R/EDI/tests/testthat/test-kk21-negbin-fast-digamma.R` passes 16/16, including "KK21 count weights use
    the interior negative-binomial dispersion optimum" (theta matches `MASS::theta.ml` to 1e-5, away from the
    clamps). All three "Done when" items hold. Regenerating the KK21 count rows of the comprehensive /
    calibration CSVs falls under release gate G4 (touched classes only) and is not done here.

### Bugs found by the algorithm-audit re-review of drift issue #55, 2026-11-20
The 2026-11-20 re-review of the 26 drifted algorithm-audit rows (`new_feature_plans/v1_0_5/algorithm_choice_audit.md`,
"Re-review log", entry "2026-11-20: drift issue #55") kept every row's decision but found these. Only TODO-271 and
TODO-273 were confirmed by reading the code; the rest are suspected and need a reproducer first.

<a id="todo-67"></a>
<!-- pre-split-id: 1.0.6/323; 2026-11-25 -->

- [x] TODO-67 (added 2026-11-21, owner; found by the v1.0.6-TODO-173 agent): **`InferenceOrdinalKKGEE` separation
  rule can blank the SE of a fit that is not separated.** The same false alarm v1.0.6-TODO-173 fixed for the binary
  and proportion KK GEE: `R/EDI/R/inference_ordinal_KK_combined.R` (~L284-295) makes the sandwich SE, the asymptotic
  p-value and the CI NA whenever one subject's largest |cumulative logit| reaches qlogis(1 - 1e-8)
  (`edi_logistic_n_fitted_extreme`). One high-leverage point can get there without any separation.
  `edi_binary_data_separated()` (`helper_robust_sandwich.R`) does not carry over as is: for a cumulative-logit model
  existence of the MLE depends on all cumulative splits jointly (they share the slope), so the exact check needs a
  different formulation; find and cite the right condition before coding it.
  - First reproduce: a non-separated ordinal KK GEE fixture with one extreme covariate value whose SE comes back NA,
    confirmed non-separated independently (e.g. `MASS::polr` / `ordinal::clm` converging with bounded coefficients,
    or an LP check on each cumulative split).
  - Fix: keep the |eta| test as the cheap first screen and blank the SE only when an exact check for the
    cumulative-logit model confirms separation (as v1.0.6-TODO-173 did), or, if no practical exact check exists,
    document the rule as a heuristic and when it misfires.
  - Done when: the rule fires only on separated fits (or the docs say it is a heuristic), with a test on a separated
    and a non-separated high-leverage fixture; NEWS bullet if results change.
  - Fixed 2026-12-04. An extreme fitted logit triggers a joint separation check on the fitted predictor set.
    In [McCullagh's cumulative model](https://doi.org/10.1111/j.2517-6161.1980.tb01109.x), the category probability
    is the difference between two cumulative probabilities. A separating direction moves every finite upper bound
    up and every finite lower bound down weakly, with at least one strict move. Observed middle categories enforce
    ordered cutpoint increments, so the adjacent constraints suffice. This detects marginal-model separation
    without asserting convergence of the working-correlation GEE iteration. The seed-1 fixture has a fitted
    cumulative logit of magnitude 24.65 and finite reference `ordinal::clm` coefficients. Wald inference remains
    finite on it and still refuses known separated cases. Both focused files pass (78 assertions).

<a id="todo-68"></a>
<!-- pre-split-id: 1.0.6/324; 2026-11-25 -->

- [x] TODO-68 (added 2026-11-21, owner; found by the v1.0.6-TODO-175 agent): **Rerandomization `mahal_dist` with a
  constant covariate column ranks draws differently on the two paths.** With `objective = "mahal_dist"` and a
  constant column kept by the design formula (e.g. `~ x1 + I(x2^0)`), the `prop_acceptable` path stays finite
  because `ensure_S_inv_current()` (`R/EDI/R/design_fixed_rerandomization.R` ~L277) adds a 1e-6 ridge to a singular
  covariance and ranks by that ridged Mahalanobis distance, while the cutoff path `rerandomization_search_cpp`
  (`R/EDI/src/rerandomization_helpers.cpp` ~L203-210) falls back to the abs objective when its Cholesky fails. So the
  same design and data are filtered by different criteria depending on whether `prop_acceptable` or
  `obj_val_cutoff` is set. (The abs_sum_diff paths were made consistent by v1.0.6-TODO-175.)
  - Decide the rule: drop zero-variance columns before forming the covariance (the Mahalanobis distance of the rest
    is then well defined and the constant column contributes nothing, matching the abs fix), or use the same ridge,
    or the same abs fallback, on both paths. Dropping the column is the cleanest; the `abs(det(S)) < 1e-10` test is
    also scale dependent and should go with it.
  - Done when: both paths score a draw identically on a fixture with a constant column (and on one with collinear
    columns), with a test; NEWS bullet under "Changes that alter results" if allocations change.
  - Status 2026-12-03 (agent): fixed in R with the rule the entry calls cleanest (drop the columns). There is no
    C++ change. `rerand_mahal_columns()` (`R/EDI/R/design_fixed_rerandomization.R`) keeps the nonconstant columns,
    reduced to a linearly independent set (pivoted QR on centred, unit-norm columns, so the test is
    scale-invariant). `ensure_S_inv_current()` inverts the covariance of those columns only and records them, and
    a new private `mahal_X()` hands the same columns to every path: `compute_objective_vals_cpp()`
    (prop_acceptable), `rerandomization_search_cpp()` (C++ cutoff path, whose Cholesky now succeeds),
    `generate_rerandomized_w_batch()` and `compute_obj()`. The ridge stays only as a last resort. Collinear
    columns are already removed upstream by the design matrix, so the formula cases reach this with a constant
    column only; the helper handles both. Verified under `load_all(compile = FALSE)` on `~ x1 + I(x2^0)` with
    cutoff 0.05: the C++ path used to accept only draws with Mahalanobis(x1) <= 0.0006 (the abs fallback,
    abs <= cutoff / 2). It now accepts draws up to 0.048, the same criterion as the odd-n R path (max 0.049).
    New test `R/dev_tests/testthat_bulk/test-rerandomization-mahal-constant-column-same-criterion-every-path.R`
    (7 pass). Existing rerandomization suites pass: objective and draw paths (78), constant covariate column (10),
    prop_acceptable realized law (6), search kernel (9), cutoff too tight (2), and
    `test-cross-platform-reproducibility-digests.R` (155, so digests are unchanged). Roxygen, Rd and NEWS updated.

<a id="todo-69"></a>
<!-- pre-split-id: 1.0.6/424; 2026-11-25 -->

- [x] TODO-69 (added 2026-11-23, owner; the optional item left open by v1.0.6-TODO-171): **Logistic IRLS runs the
  plain pass even when it is bound to fail.** `fast_logistic_regression_impl` (`R/EDI/src/fast_logistic_regression.cpp`
  ~L430-434) always runs `run_irls(false)` first and, when that pass does not converge, reruns the whole fit from the
  same start with step halving (`run_irls(true)`). The plain pass comes first so that every fit that converged before
  stays bit-identical (the comment at ~L216-225). But a fit that will not converge (separation, or a far warm start)
  pays for two full IRLS runs, up to 2 x maxit iterations, and that cost lands on every resampling draw of such data.
  Callers include the logistic classes, `fast_gee.cpp` and `fast_hurdle_negbin.cpp`.
  - Measure first: how often the plain pass fails in practice (separated KK / bootstrap / randomization draws, far warm
    starts) and what the second pass costs there; if it is rare or cheap, close this with the numbers.
  - Options: (a) stop the plain pass early as soon as a step raises the negative log-likelihood (the case the
    safeguarded pass exists for) and switch to the safeguarded pass from that point, or from the start, keeping
    converged fits that never saw a rise bit-identical; (b) skip the plain pass when a cheap screen predicts failure
    (e.g. the fitted |eta| separation screen on the warm start); (c) reuse the plain pass's best iterate as the
    safeguarded pass's start instead of restarting.
  - Done when: non-converging fits take about one pass of work, every fit that converges today returns bit-identical
    coefficients (sweep as in v1.0.6-TODO-171: far warm starts, separation, maxit 1..100), with a test and a timing
    note; NEWS bullet only if any result changes.
  - Closed on the measurement option 2026-12-04. With n = 100 and n = 1,000, 500 ordinary fits, 500 bootstrap
    refits and 500 permutation refits each had zero first-pass failures in an R reproduction of the unweighted
    IRLS iteration. Installed native diagnostics (positive step halvings or a failed returned pass) likewise
    observed zero retries. In 500 deliberately quasi-separated KK fixtures the mirror flagged 15 and native
    diagnostics observed 14. Arbitrary perturbations of the warm start by 3 or 10 coefficient units gave 987
    observed retries in 1,000 stress fits. Their full native calls averaged 0.38–0.49 ms at n = 100 and
    3.01–3.27 ms at n = 1,000, including both passes. The mirror and native diagnostics agreed on 2,999 of 3,000
    fixtures. The measured cost does not justify risking the bit-identical successful-fit contract for this optional
    optimization.

### custom-statistic docs-scenario findings, run 44358267779, 2026-11-20
The docs-scenario audit (`.github/workflows/audit-docs-scenarios.yml`, run 44358267779, 2026-11-18) followed the
custom-statistic article and help pages against installed 1.0.4. Findings and repros:
`git show origin/audit-notes:docs-scenarios/runs/2026-11-18-run44358267779/custom-statistic/findings.md`. The docs half of
f2 and f11 was fixed in f6d20e4d; f1, f5 and f6 (the null shift re-added on the wrong scale) are handled in a separate
entry.

<a id="todo-70"></a>
<!-- pre-split-id: 1.0.6/277; 2026-11-25 -->

- [x] TODO-70 (added 2026-11-20, coordinator, owner request; ds-custom-statistic-44358267779-f2): **`transform_responses`
  accepts any string.** `"bogus"`, `"sqrt"` and `"identity"` silently act as `"none"` (additive shift); `"logit"` is
  accepted on a continuous response with negative values. Fix: `match.arg(transform_responses, c("none", "log",
  "logit"))` in every public entry point that takes it (`compute_rand_two_sided_pval`, `compute_rand_confidence_interval`,
  `approximate_randomization_distribution_beta_hat_T`, in `inference_all_abstract_rand.R` /
  `inference_all_abstract_rand_ci.R`), and refuse `"log"`/`"logit"` when the response is outside the transform's domain
  (y <= 0 for log; y outside [0, 1] for logit) with a message naming the offending values. Test: each bad value errors;
  the three valid values still give today's results.

<a id="todo-71"></a>
<!-- pre-split-id: 1.0.6/278; 2026-11-25 -->

- [x] TODO-71 (added 2026-11-20, coordinator, owner request; ds-custom-statistic-44358267779-f3): **`r` from 1 to 9 gives a
  silent NA p-value.** The argument check is `r >= 1`, but at least `max(10, floor(r/10))` finite reference statistics
  are required, so r < 10 always returns NA (and `compute_rand_confidence_interval(r = 9)` returns `NA NA`) with no
  warning. The same silent NA happens whenever too many draws are non-finite. Fix: require `r >= 10` in the argument
  check, and warn (naming the number of finite draws and the minimum) whenever the NA comes from too few finite draws.
  Test: r = 9 errors; r = 200 with a statistic that is non-finite on most draws warns.

<a id="todo-72"></a>
<!-- pre-split-id: 1.0.6/279; 2026-11-25 -->

- [x] TODO-72 (added 2026-11-20, coordinator, owner request; ds-custom-statistic-44358267779-f4): **The RandCustom CI
  refusal for count and proportion responses names a CI the class does not have.** The message says "the randomization
  p-value and the randomization-bootstrap CI remain available", but `InferenceRandCustom` has no bootstrap CI (its help and
  `capabilities()` list only the randomization test and CI), and it ends with a pointer to an internal TODO that is not
  shipped. Fix: name only what this class can call (the randomization p-value) and point to the built-in classes for the
  response type; drop the internal pointer. Re-check this message after the null-shift scale fix (the separate f1/f5/f6
  entry), which may make the count and proportion randomization CI valid and the refusal unnecessary.
  - The refusal points to the null p-value and the help for a built-in model for each response type. The focused
    regression checks both messages.

<a id="todo-73"></a>
<!-- pre-split-id: 1.0.6/280; 2026-11-25 -->

- [x] TODO-73 (added 2026-11-20, coordinator, owner request; ds-custom-statistic-44358267779-f8): **Multi-line C++ source
  gets "not a character".** `custom_randomization_statistic_cpp = c("double f(...,", "...) { return 1; }")` errors with
  "... not a character", although it is one. Fix: accept a character vector by `paste(x, collapse = "\n")`; keep the error
  for non-character input, and say what it actually got (`class(x)`, `length(x)`). Also document the two other accepted
  input kinds the message lists (a compiled Rcpp function from `Rcpp::cppFunction()`, an `RcppXPtrUtils::cppXPtr()`
  pointer), which the help does not mention. Test: the two-line source compiles and gives the same p-value as the
  one-string form.
  - The compiled regression confirmed identical estimates and p-values for both source forms.

<a id="todo-74"></a>
<!-- pre-split-id: 1.0.6/281; 2026-11-25 -->

- [x] TODO-74 (added 2026-11-20, coordinator, owner request; ds-custom-statistic-44358267779-f10): **An
  `InferenceCustomRand` subclass whose `fit()` calls a user helper returns NA p-values and CIs with 2 cores, silently.**
  With `set_num_cores(1)` (or the helper inlined into `fit()`) the same class gives 0.274, matching `InferenceRandCustom`.
  The helper is a global-environment function not exported to the worker processes, so every worker fit errors, the
  errors are swallowed and every draw is NA. Two fixes, both needed: (1) export the subclass's free variables (or the
  enclosing environment of `fit`) to the workers, or run user-defined `fit()` in the main session as `InferenceRandCustom`
  does for its R statistic; (2) never turn all-failed worker draws into a silent NA: warn with the first worker error
  message. Test: the repro from the finding gives the 1-core p-value with 2 cores; a `fit()` that always errors in workers
  warns with its message.
  - Done 2026-11-27. Cause confirmed: the persistent fork cluster's `.GlobalEnv` is a snapshot from `set_num_cores()`,
    and R serializes `.GlobalEnv` by reference, so a later global helper is missing on the workers ("could not find
    function"). (1) New `collect_user_global_dependencies()` (inference_custom_extensions.R) walks the instance's
    user-written methods (enclosing chain reaches `.GlobalEnv` before a namespace) and the global functions they call,
    recursively; `par_lapply()` merges them into `export_list` (fork) and assigns them into the daemon's global env
    (mirai). This covers every resampling path that uses `par_lapply()`, so the `InferenceCustomAsymp` /
    `InferenceCustomBoot` variants too. (2) `approximate_randomization_distribution_beta_hat_T()` keeps each draw's
    error and warns "all r randomization draws failed; k raised an error. First error: ..." when no draw is finite.
    Verified under `load_all(compile = FALSE)`: the finding's repro gives 0.2757243 at 2 cores, r = 1000 (1-core value
    0.2757243; was NA); with the export disabled the warning names `could not find function "tm"`. Test:
    `tests/testthat/test-custom-rand-fit-global-helper-parallel.R`. The bootstrap path still reports only
    "bootstrap_too_few_finite_estimates" without the first worker error (not changed here).

<a id="todo-75"></a>
<!-- pre-split-id: 1.0.6/282; 2026-11-25 -->

- [x] TODO-75 (added 2026-11-20, coordinator, owner request; ds-custom-statistic-44358267779-f11): **Malformed
  `permutations` input is accepted or fails with an unrelated error.** A bare n x r matrix gives "$ operator is invalid
  for atomic vectors"; `list(w_mat = P)` with fewer than r columns gives "subscript out of bounds"; draws of the wrong
  length (40 rows for n = 50) are recycled and return a p-value; 1/2-coded draws return NA. The format is now documented
  (f6d20e4d: a list with `w_mat`, an n x r 0/1 matrix, optional `m_mat`). Fix: validate in one helper used by every
  entry point that takes `permutations`: accept a bare matrix as `list(w_mat = .)`; require n rows, at least r columns,
  values in {0, 1}, no NA; and say which rule failed. Test: each malformed case errors with its rule; the valid list still
  gives 0.304 on the finding's repro.

### Docs-scenario findings, run 44358267779, 2026-11-20
The docs-scenario audit (`.github/workflows/audit-docs-scenarios.yml`, run 44358267779, 2026-11-18) also followed the
sequential-designs, fixed-designs, clusters-blocking, factorial, survival-censoring and missing-data articles and help
pages against installed 1.0.4. Findings and repros: `git show
origin/audit-notes:docs-scenarios/runs/2026-11-18-run44358267779/<area>/findings.md`; "Repro: <area> F<k>" below
names the block in that file. Findings an existing entry already covers are cited there instead: sequential-designs
f1/f2/f6 (v1.0.6-TODO-39 / v1.0.6-TODO-38 / v1.0.6-TODO-40), clusters-blocking f1 and factorial f6 (v1.0.6-TODO-36), clusters-blocking f3
(v1.0.7-TODO-37), survival-censoring f1 (v1.0.6-TODO-112, verified fixed on HEAD 2026-11-20) and fixed-designs f2
(cited at v1.0.6-TODO-168, which did not fix it, and filed as v1.0.6-TODO-181). Code locations marked "suspected"
were found by reading, not by running a fix.

<a id="todo-76"></a>
<!-- pre-split-id: 1.0.6/303; 2026-11-25 -->

- [x] TODO-76 (added 2026-11-20, coordinator, owner request; ds-factorial-44358267779-f1,
  ds-factorial-44358267779-f2): **Randomization tests refuse every incidence analysis on `DesignFixedFactorial` and
  `DesignFixedBlocking` although `supports("randomization_test")` is TRUE, and the "Use Zhang method" advice then
  fails.** Every incidence class tried (RiskDiff, AverageDiff, LogRegr, GCompRiskDiff, CMH, NewcombeRiskDiff) stops with
  "Randomization tests are not supported for incidence. Use Zhang method." (`R/EDI/R/inference_all_abstract_rand.R`
  ~L427, guarded by `supports_rand_pval_for_incidence()` ~L326; same text in `inference_mixin_kk_gee_shared.R` ~L153),
  while `supports("randomization_test")` is TRUE. Following the advice, `type = "Zhang"` errors "Randomization type
  dispatch is only supported for incidence outcomes." on an incidence outcome
  (`assert_no_incidence_only_randomization_args()`, `R/EDI/R/inference_all_abstract_rand_ci.R` ~L463-466, which
  fires whenever `type` is non-NULL on this path), and GCompRiskDiff / NewcombeRiskDiff give "unused argument (type =
  "Zhang")"; `InferenceIncidExactZhang` is not applicable to these designs. The factorial article says these designs
  work with every inference class and uses `compute_rand_two_sided_pval()` on the blocked main-effect design. Fix: (1)
  make `supports("randomization_test")` return what `supports_rand_pval_for_incidence()` returns, so capabilities and
  the suite agree; (2) say in the refusal why the plain permutation test is not offered for incidence on this design
  and name what works here (e.g. `InferenceIncidExactFisher` / CMH), mentioning Zhang only when the design is
  Zhang-eligible; (3) fix the `type` guard message so it names the real reason (Zhang/Fisher dispatch needs a
  Zhang-eligible design) and list the valid `type` values in the roxygen; (4) state the incidence restriction in the
  factorial article and `?DesignFixedFactorial`. Test: on both
  designs `supports()` and the method agree; the refusal names a class that runs; `type = "Zhang"` on a non-eligible
  design gives the new message. Repro: factorial F1, F2.
  Investigated 2026-11-21 (agent): not changed; the ruling decides the shape of every part.
  - Decided 2026-12-03 (owner): (a) allow the plain randomization test at delta = 0 for incidence, on every design ("open it on all designs"); see [DECISION-v1.0.6-TODO-303](COMPLETED_DECISIONS.md#DECISION-v1.0.6-TODO-303).
  - Done 2026-12-03 (Claude; R only, no rebuild, Rd not regenerated): `supports_rand_pval_for_incidence()` returns TRUE and
    the refusal in `compute_rand_two_sided_pval()` is gone (`inference_all_abstract_rand.R`); nonzero delta is still refused
    by `edi_stop_nonzero_delta_unsupported()`. The "does not refuse outright" comments are corrected. Test:
    `R/EDI/tests/testthat/test-incidence-randomization-pval-all-designs.R` (Blocking, iBCRD, Factorial, Efron, urn); the
    old refusal test (`test-rand-two-sided-pval-incidence-non-zhang-eligible-unsupported-guard-reference.R`) is deleted
    and the urn case in `test-rand-pval-and-rand-bootstrap-ci-incidence-not-supported-guards-reference.R` flipped.
    Still open: part (4), the factorial article and `?DesignFixedFactorial` (no restriction to state now; check they
    show a working incidence example).
  - Also reported by the docs-scenario audit: ds-incidence-44883784401-f7 (2026-11-21, the same refusal and failing
    `type = "Zhang"` advice on `DesignFixediBCRD`). Extends the scope: run the test on iBCRD too, and correct the
    "does not refuse outright" sentence in the @description of `InferenceIncidWald` (`inference_incid_wald.R:51-56`),
    `InferenceIncidRiskDiff` (`inference_incidence_risk_diff.R:55-60`), `inference_all_average_diff.R:445-447`,
    `inference_incidence_extended_robins.R:56-58` and `inference_incidence_cmh.R:67`. The guard lines above have
    drifted: `inference_all_abstract_rand.R:326-347,427`, `inference_all_abstract_rand_ci.R:476-479`.
  - Status 2026-12-03 (agent, second pass): part (4) checked. Neither `vignettes/articles/cluster-and-factorial-experiments.Rmd`
    nor `?DesignFixedFactorial` states an incidence restriction, and the article's line 388 ("works with every
    inference class") is now true at delta = 0. Neither shows an incidence example, which is not needed to be
    correct. `R/EDI/tests/testthat/test-incidence-randomization-pval-all-designs.R` passes 17/17 under
    `load_all(compile = FALSE)` (Blocking, iBCRD, Factorial, Efron, urn). Left open only for the stale Rd: the
    corrected `@description` sentences in the five incidence classes are not in `man/` until roxygen runs (release
    gate G6). Tick at that regeneration.
  - Verified 2026-12-06: The regenerated help pages reflect the draw-based default and the explicit Zhang option.
    The all-designs incidence regression passed all 17 assertions against the rebuilt EDI.

<a id="todo-77"></a>
<!-- pre-split-id: 1.0.6/304; 2026-11-25 -->

- [x] TODO-77 (added 2026-11-20, coordinator, owner request; ds-factorial-44358267779-f3): **On the 2 x 2 main-effect
  design (`DesignFixedBlocking` with 2 blocks) the default BCa bootstrap CI and p-value and every jackknife unit return
  NA, and the warnings recommend a randomization test that errors for incidence.** BCa gives NA with
  "bootstrap_bca_jackknife_too_few_deletion_units" (only 2 blocks); its message also says "the bootstrap itself
  resamples only those units", which contradicts the help (the default bootstrap resamples subjects within blocks; the
  percentile CI is a sensible 0.151 to 0.370). The jackknife gives NA for `"auto"`/`"block"` (2 units) and for
  `"observation"` ("not supported on this blocking design because its blocks hold more than one subject; use unit =
  "block""), so it sends the user to the unit that just failed. Both messages say to use a randomization test, which
  errors for incidence (v1.0.7-TODO-76). Fix: (1) on a design that resamples within blocks, compute the BCa
  acceleration from a leave-one-subject-out (within-block) jackknife instead of leave-one-block-out, or fall back to
  the percentile/BC interval with a warning that says so; (2) correct the "resamples only those units" sentence; (3)
  make the jackknife and BCa advice name a procedure that runs for the response type at hand (shared with
  v1.0.7-TODO-37's message fix); (4) the help's "the jackknife (resample within blocks)" must match what happens.
  Test: the finding's repro gives a finite default bootstrap CI or a warning whose advice runs; no jackknife message
  points to a unit that also fails. Repro: factorial F3.
  Investigated 2026-11-21 (agent): not changed. Part (2) is in `edi_warn_bca_jackknife_unavailable()` (`inference_all_abstract_non_param_boot.R`
  ~L2664: "the bootstrap itself resamples only those units"), and parts (2)-(3) depend on the advice chosen for
  v1.0.7-TODO-37 / v1.0.7-TODO-76 (which procedures run for incidence on these designs), so they are best done together after
  those rulings.
  - Decided 2026-12-11 (owner): A two-block fixed blocking design refuses explicit BCa with a classed warning and points to the separately selectable percentile bootstrap. Keep within-block BCa gated on this design until its acceleration is qualified.
    See [DECISION-v1.0.6-TODO-304](COMPLETED_DECISIONS.md#DECISION-v1.0.6-TODO-304).
  - The focused regression verifies one classed warning per BCa result, finite percentile CIs and p-values,
    and finite within-block BCa CIs at three and four blocks. The factorial F3 replay at B = 999 returned one
    classed refusal per BCa result, a percentile CI of (0.140, 0.488) and a percentile p-value of 0.002.
    On F3, the 80 within-block deletion estimates and acceleration (0.008732406362) matched direct
    leave-one-subject-out OLS and independent stratum centering to 1e-12.
  - The offline validation in `R/dev_tests/calibration/probe_two_block_bca.R` used 2,000 data replicates per
    cell and 999 resamples per replicate. Both strata had 1:1 allocation and the risk difference adjusted for
    stratum and age. The common-event null used control risks 0.15 and 0.35. The sparse cells used risks 0.02
    and 0.05 and a true risk difference of 0.05. Counts covered are out of available BCa intervals, or out of
    all 2,000 replicates for percentile.

    | n | Event setting | Available BCa CIs and p-values | BCa CIs covering truth | Percentile CIs covering truth |
    |---:|:---|---:|---:|---:|
    | 24 | Common | 2,000 | 1,883 | 1,881 |
    | 80 | Common | 2,000 | 1,895 | 1,892 |
    | 200 | Common | 2,000 | 1,887 | 1,889 |
    | 24 | Sparse | 1,949 | 1,237 | 1,304 |
    | 80 | Sparse | 1,927 | 1,739 | 1,829 |
    | 200 | Sparse | 2,000 | 1,886 | 1,906 |

    The common-event null rejected 127, 107 and 114 times, respectively, at the 5% level. The sparse n = 24
    and n = 80 cases had 63.5% and 90.2% coverage even among available BCa intervals. Keep the refusal in
    place. The separately selectable percentile bootstrap also undercovered on these sparse fixtures.
  - Done 2026-12-18 (agent): the remaining parts.
    - (2) The "the bootstrap itself resamples only those units" sentence is gone from the package. (4) The help no
      longer says "the jackknife (resample within blocks)" anywhere.
    - (3) The unit = "observation" refusal on a blocking design (`mark_jackknife_nonestimable_if_block_unsupported()`,
      `inference_all_abstract_non_param_boot.R`) sent the user to unit = "block", which also fails on 2 blocks (fewer
      than `EDI_JACKKNIFE_MIN_DELETION_UNITS` = 5). It now names unit = "observation_within_block" there (with the
      block count and the minimum), and offers both units only when there are enough blocks. On a 2-block OLS fixture,
      within-block gave SE 0.256 / p 0.0015 while "block" gave NA. New test
      `test-jackknife-observation-refusal-names-a-unit-that-runs.R` (10 expectations) checks that the named units run
      at 2 and 5 blocks. The randomization test that the jackknife and BCa messages recommend now runs for
      incidence on a 2-block design (v1.0.7-TODO-76: p = 0.02 for the mean difference, 0.01 for the risk
      difference). The BCa refusal points to the percentile bootstrap per DECISION-v1.0.6-TODO-304.

<a id="todo-78"></a>
<!-- pre-split-id: 1.0.6/308; 2026-11-25 -->

- [x] TODO-78 (added 2026-11-20, coordinator, owner request; ds-survival-censoring-44358267779-f3): **Reject exact survival event time zero when recording a Design response.**
  - The audit found that bulk entry accepted zero and Weibull inference returned NA without explaining the zero time. Single-subject entry warned and replaced zero with machine epsilon.
  - Decided 2026-12-11 (owner): reject exact zero at Design response entry. See [DECISION-v1.0.6-TODO-308](COMPLETED_DECISIONS.md#DECISION-v1.0.6-TODO-308).
  - Verified 2026-12-11: both entry methods reject zero before writing responses, with assertions enabled or disabled. Positive exact times and left-censored bounds starting at zero still record correctly. Four focused test files passed with the updated R methods loaded over the installed package.

<a id="todo-79"></a>
<!-- pre-split-id: 1.0.6/310; 2026-11-25 -->

- [x] TODO-79 (added 2026-11-20, coordinator, owner request; ds-survival-censoring-44358267779-f5): **On
  interval-censored data `InferenceSurvivalCoxPHRegr` lists score / gradient / lik_ratio as supported but gives NA, a
  relabelled Wald interval, or an error.** `get_supported_testing_types()` returns all four types;
  `compute_lik_ratio_two_sided_pval()` returns NA with a warning naming an internal ("get_likelihood_test_spec()
  returned NULL") and advising `testing_type = "wald"`, which the constructor does not take (the setter is
  `set_testing_type()`); `compute_score_confidence_interval()` returns the Wald interval with a warning;
  `set_testing_type("score")` is accepted and only the next `compute_asymp_two_sided_pval()` errors. The help says
  score/gradient/LR/Bartlett "raise an informative error for such data". Fix (`R/EDI/R/inference_survival_coxph.R`,
  `get_supported_testing_types_impl` and the `icenReg` dispatch ~L360-395): on left-/interval-censored data return
  only `"wald"`, make `set_testing_type()` refuse the others at once, and make the score/gradient/LR methods raise the
  documented error naming `set_testing_type()` (no relabelled Wald interval). Test: on the finding's data each of these
  calls gives the documented error; right-censored data keeps all four types. Repro: survival-censoring F5.
  - Verified on the F5 visit-time data. General censoring lists only Wald and rejects the setter and direct
    non-Wald asymptotic calls before fitting. Right-censored data returns finite p-values and intervals for
    all four supported types. The Cox parametric-bootstrap regression also passes.

<a id="todo-80"></a>
<!-- pre-split-id: 1.0.6/311; 2026-11-25 -->

- [x] TODO-80 (added 2026-11-20, coordinator, owner request; ds-survival-censoring-44358267779-f6): **User-facing
  messages point to repo-internal documents that are not shipped.** Audit: `InferenceSurvivalStratCoxPHRegr$new()` and
  `InferenceSurvivalDepCensTransformRegr$new()` on interval-censored data say "see interval_censored_survival_response.md";
  `InferenceSurvivalCoxPHRegr$compute_rand_confidence_interval()` points to
  `metadata/finished_features/v1_0_5/randomization_ci_construction_audit.md`; neither file is installed.
  `grep -nE '"[^"]*(package_metadata|[A-Za-z_]+\.md|TODO-[0-9]+)[^"]*"'` over `R/EDI/R/*.R` and `R/EDI/src/*` (comment
  lines excluded) finds, 2026-11-20:
  - `R/EDI/R/inference_all_abstract.R:116`: "see interval_censored_survival_response.md" (StratCox, DepCensTransformRegr).
  - `R/EDI/R/inference_all_abstract_rand_ci.R:279`: "metadata/finished_features/v1_0_5/randomization_ci_construction_audit.md, section A."
  - `R/EDI/R/inference_all_abstract_rand_ci.R:337`: "See metadata/new_feature_plans/v1_1_0/incidence_randomization_cis.md."
  - `R/EDI/R/inference_all_abstract_rand_ci.R:357-358`: "See TODO-119 in metadata/future_release_plans/release_v1_0_5.md." (the
    RandCustom refusal of v1.0.7-TODO-72).
  - `R/EDI/R/inference_class_registry.R:325`: the same "See TODO-119 in ... release_v1_0_5.md." (registry refusal text).
  - `R/EDI/R/inference_class_registry.R:1184`: "(multimodal_log_liks.md)" (stereotype non-regularity note).
  - `R/EDI/R/helper_optimal_shared.R:39`: "DesignFixedGreedyDOptimal plan (see fix_design_hierarchy.md)" (an error).
  - `R/EDI/R/inference_procedure_regime.R:134`: "(TODO-192 regime note)" in a regime description string.
  Fix: replace each pointer with an installed help topic or article section (e.g. "Which classes accept interval
  censoring" in the censored-survival article, `?InferenceRand`), or drop it; keep internal references in comments.
  Add a source test that fails on any string literal in `R/` naming `package_metadata`, a `.md` file other than
  `REFERENCES.md`, or a `TODO-<n>`, so new ones cannot land. Repro: survival-censoring F6.

<a id="todo-81"></a>
<!-- pre-split-id: 1.0.6/314; 2026-11-25 -->

- [x] TODO-81 (added 2026-11-20, coordinator, owner request; ds-missing-data-44358267779-f1): **A `model_formula`
  naming a covariate that `"impute"` silently removed (an all-NA column) gives NA estimates with an unrelated `cbind`
  warning.** `x3 = NA_real_` for every subject is dropped from `get_X()` with no message (even `verbose = TRUE`); then
  `InferenceContinOLS$new(des, model_formula = ~ x1 + x3)` gives estimate NA, CI `NA NA`, `is_nonestimable()` FALSE, and
  only "number of rows of result is not a multiple of vector length" from `cbind(...)`; `InferenceContinLin` gives NA
  with reason `linear_model_design_unusable`. For an unknown name or a `drop_column`-removed column the constructor
  already stops with "model_formula contains variables not present in the available covariates"
  (`R/EDI/R/helper_additional_asserts.R` ~L38). Suspected: the formula check runs against the raw column names, while
  the all-NA column is dropped later inside the imputation step (`R/EDI/R/design_abstract.R`, `"impute"` branch
  ~L1180-1215). Fix: run the formula check against the columns that survive imputation and say why a column is gone
  ("x3 is NA for every subject and was removed before imputation"); with `verbose = TRUE`, or always, warn when
  imputation drops an all-NA column. Test: the finding's repro errors at `$new()` naming x3 for both classes. Repro:
  missing-data F1.

<a id="todo-82"></a>
<!-- pre-split-id: 1.0.6/315; 2026-11-25 -->

- [x] TODO-82 (added 2026-11-20, coordinator, owner request; ds-missing-data-44358267779-f2): **With
  `missingness_method = "error"`, covariate-adaptive sequential designs enroll subjects with NA covariates and fail later
  on a subject whose data are complete.** `DesignSeqOneByOneAtkinson` (p = 2) assigns subjects 1 to 4 although subject 1
  has `x2 = NA`; subject 5 fails with "Missing values detected in covariate(s): x2"; KK14/Atkinson with 3 covariates fail
  at t = 6. The message does not name the subject, and after it the trial cannot enroll anyone. The check lives in the
  lazy model-matrix build (`R/EDI/R/design_abstract.R` ~L1170-1177), which a sequential design first runs only when it
  needs covariates (after its burn-in). Fix: under `"error"`, check `anyNA(x_new)` in `add_one_subject()`
  (`R/EDI/R/design_seq_one_by_one_abstract.R` ~L79) before the subject is stored, and name the subject index and
  columns; also for `add_all_subjects_to_experiment()`. Test: the finding's repro errors at t = 1 naming subject 1 and
  x2; the design is unchanged after the error (see v1.0.6-TODO-196). Repro: missing-data F2.

<a id="todo-83"></a>
<!-- pre-split-id: 1.0.6/317; 2026-11-25 -->

- [x] TODO-83 (added 2026-11-20, coordinator, owner request; ds-missing-data-44358267779-f4): **An `Inf` covariate is
  accepted at enrollment, and inference later fails with `qr.default` "NA/NaN/Inf in foreign function call".**
  `add_all_subjects_to_experiment()` with `X$x2[3] = Inf` is accepted silently and `get_X()[3, ]` shows `Inf`;
  `InferenceContinOLS$compute_estimate()` then errors in `qr.default(X_mat)`. Responses are checked for finiteness
  (`assert_y()`), covariates are not; NaN is treated as missing and imputed. Fix: in `add_one_subject()` and
  `add_all_subjects_to_experiment()` refuse `Inf`/`-Inf` in numeric covariates with a message naming column and rows.
  Test: Inf in a fixed and a sequential design errors at entry naming x2 and row 3. Repro: missing-data F4.
  - Decided 2026-12-16 (owner): refuse `Inf` / `-Inf` covariates at entry; see [DECISION-v1.0.6-TODO-317](COMPLETED_DECISIONS.md#DECISION-v1.0.6-TODO-317).
  - Local implementation 2026-12-16: new `assert_finite_enrollment_covariates()` in
    `R/EDI/R/helper_additional_asserts.R` (sibling of `assert_complete_enrollment_covariates()`), called first thing
    in `DesignFixed$add_all_subjects_to_experiment()` and `DesignSeqOneByOne$add_one_subject()` (hence
    `add_one_subject_to_experiment_and_assign()`), before any state changes; always enforced (any
    `missingness_method`, asserts on or off). It raises `edi_infinite_covariate_error` (fields `columns`, `subjects`)
    with "Infinite values (Inf or -Inf) detected in covariates for subject 3 (x2). Covariates must be finite: ...".
    NA / NaN still go to `missingness_method`; factor / character / logical columns are skipped. These two methods
    are the only public covariate entry points (no constructor takes X). Test
    `R/EDI/tests/testthat/test-design-refuses-infinite-covariates.R` (41 expectations, all pass): fixed design x2 row
    3 under all three missingness methods, multi-row/column message, sequential -Inf at `add_one_subject()` and at
    subject 1, asserts off, design unchanged after refusal, NA/NaN handling, non-numeric columns. Existing
    missingness / sequential-entry / rollback test files still pass (203 expectations in 7 files); no existing test fed `Inf`
    covariates. NEWS bullet under Bug fixes.
  - Decided 2026-12-17 (owner): confirmed as built (classed error, always enforced, `Inf` before `NA`); see [DECISION-v1.0.7-TODO-83](COMPLETED_DECISIONS.md#DECISION-v1.0.7-TODO-83).

<a id="todo-84"></a>
<!-- pre-split-id: 1.0.6/318; 2026-11-25 -->

- [x] TODO-84 (added 2026-11-20, coordinator, owner request; ds-missing-data-44358267779-f5): **When `"drop_column"`
  removes every covariate, covariate-balancing designs run silently without covariates.** `dim(get_X())` is `40 0`
  and `DesignFixedRerandomization(prop_acceptable = 0.01)` and KK14 assign with no warning, even with `verbose = TRUE`;
  in a 60-farm trial the rerandomized Mahalanobis imbalance on the true covariates was 0.092 under `drop_column`
  against 0.019 under `impute`. `draw_ws_raw()` simply falls back to unrestricted draws when `ncol(private$X) == 0`
  (`R/EDI/R/design_fixed_rerandomization.R` ~L206-207; KK, Greedy, Atkinson and Optimal have similar paths). Fix: when a
  design that uses covariates for assignment ends up with zero columns after the missingness step, warn once (classed
  `edi_no_covariates_left_warning`) naming the dropped columns and suggesting `"impute"`. Test: the finding's repro
  warns for Rerandomization and KK14; a design with covariates left does not. Repro: missing-data F5.

<a id="todo-85"></a>
<!-- pre-split-id: 1.0.6/319; 2026-11-25 -->

- [x] TODO-85 (added 2026-11-20, coordinator, owner request; ds-missing-data-44358267779-f7): **In sequential designs
  `get_X_raw()` and `get_X()` reorder the covariate columns when the first subject has missing values.** Input `a b c`
  with the first subject missing `a` and `c` gives `names(get_X_raw())` = `b a c` and `colnames(get_X())` starting `b a
  c`; values stay aligned by name, but positional indexing (`get_X()[, 1]`, `get_covariates()` in an extension class)
  gets the wrong covariate. Fixed designs keep the input order. Suspected: `add_one_subject()`
  (`R/EDI/R/design_seq_one_by_one_abstract.R` ~L79) builds the first row's schema from its non-missing columns first
  and appends the all-NA ones (logical-typed) afterwards. Fix: fix the column order from `names(x_new)` of the first
  subject (and keep it as later subjects arrive), whatever their missingness. Test: the finding's repro gives `a b c`
  for both getters; allocations unchanged. Repro: missing-data F7.

<a id="todo-86"></a>
<!-- pre-split-id: 1.0.6/320; 2026-11-25 -->

- [x] TODO-86 (added 2026-11-20, coordinator, owner request; ds-missing-data-44358267779-f8): **`get_summary()` on
  `InferenceContinOLS` prints only the treatment row, though the docs promise the full coefficient table for
  model-based classes.** On complete data the output is a single `treatment` row (estimate -0.0535, SE 0.265); no
  intercept or covariate rows, so a user cannot see what imputed covariates or `*_is_missing` indicators contribute.
  `get_summary()` (`R/EDI/R/inference_all_abstract.R` ~L320) builds the table via `edi_build_summary_table()`; suspected:
  the OLS fast path caches only the treatment coefficient and SE, not the full coefficient vector and covariance with
  names, so the one-row fallback is used. Fix: have the OLS fit cache the named coefficient vector and its covariance
  (it already computes them), and check the other model-based classes for the same gap. Test: the finding's repro
  shows rows for the intercept, treatment, x1 and x2 matching `summary(lm())` to 1e-8. Repro: missing-data F8.
  Done 2026-11-27. Cause confirmed: `InferenceContinOLS` cached only the native fit (`b` unnamed, no vcov), so
  `edi_build_summary_table()` fell back to one row. Its fit now caches the named coefficients and
  `sigma2_hat * (X'X)^-1` (or the CR2 covariance on cluster designs). Survey of the other continuous classes:
  `InferenceContinLin` had the full table but lost its row names in the native QR reduction (fixed);
  `InferenceContinRobustRegr` printed one row (fixed: MASS `summary.rlm` covariance, or for the C++ backend
  `ssq_b_j / [(X'X)^-1]_jj * (X'X)^-1`, which is the same `XXinv` formula); `InferenceContinQuantileRegr` printed all
  rows with every SE NA (fixed: the nid-then-iid `summary.rq()` call now uses `covariance = TRUE`; this shared private
  also covers `InferencePropQuantileRegr`). Still one-row: the KK classes (`InferenceContinKKOLSOneLik`,
  `InferenceContinKKRobustRegrOneLik`, `InferenceContinKKQuantileRegrOneLik`, `InferenceContinKKGLMM` and the IVWC
  classes, whose stacked or combined fits carry internal column names or have no single coefficient table).
  Test: `R/dev_tests/testthat_bulk/test-continuous-model-get-summary-full-coefficient-table.R`.

### Audit-written bug tests that were skipped without a TODO, 2026-11-22
The numerical-robustness audit (PRs #51, #64, #71) added these tests with `skip("open a release TODO for this")`, and no TODO was ever opened for them. Each one was re-run on HEAD `ac08e642` (2026-11-22) with the skip removed, under `load_all(compile = FALSE)`. Every test that still fails now skips with a message citing its TODO.

<a id="todo-87"></a>
<!-- pre-split-id: 1.0.6/385; 2026-11-25 -->

- [x] TODO-87 (added 2026-11-22, coordinator, owner request; numerical-robustness-609a1f12ec78): **`InferencePropBetaRegr` marginal-mean-diff SE is NA when a covariate is on a large scale.**
  On HEAD, `se_big` is NA while the unit-scale SE is 0.0328. `generate_mod()` (`R/EDI/R/inference_proportion_beta.R` ~L741) discards the vcov when the raw `rcond(fi) < sqrt(eps)`, and that test depends on scale.
  Fix: test conditioning on `D^{-1/2} fi D^{-1/2}` with `D = diag(fi)`, or use the kernel's own invertibility flag.
  Test: `R/dev_tests/testthat_bulk/test-beta-regr-marginal-se-covariate-rescaling-invariance.R` ("beta regression marginal_mean_diff SE is invariant to rescaling a covariate"), currently skipped; remove the skip when fixed.
  Verified with the existing native library. The regression is enabled and the marginal SE and CI agree after rescaling a covariate by 20,000. The singular-fit regression still reports the SE as unavailable.

<a id="todo-88"></a>
<!-- pre-split-id: 1.0.6/386; 2026-11-25 -->

- [x] TODO-88 (added 2026-11-22, coordinator, owner request; numerical-robustness-23a66300445a): **Combined evidence returns NaN, or one p-value labelled as combined, when fewer than two rows have a positive custom weight.**
  On HEAD, `res0$pval` is NaN with all-zero weights, and with one positive weight the result is that row's p-value instead of NA. `run_all_inference_combine_pvalues()` (`R/EDI/R/inference_suite.R` ~L4273) counts a row as usable whenever its weight is finite, zero included.
  Fix: require `weights > 0` in `usable`, so the existing `n_used < 2 -> NA` branch fires.
  Test: `R/dev_tests/testthat_bulk/test-combined-evidence-zero-custom-weights-not-nan.R` ("combined evidence returns NA, not NaN or a single p-value, when fewer than two rows carry positive weight"), currently skipped; remove the skip when fixed.
  The regression is enabled and passed for zero, one, and two positively weighted rows. The suite's contributor
  metadata uses the same positive-weight rule.

<a id="todo-89"></a>
<!-- pre-split-id: 1.0.6/387; 2026-11-25 -->

- [x] TODO-89 (added 2026-11-22, coordinator, owner request; numerical-robustness-3165df9ca614): **The Cox R fallback kernel always reports `converged = TRUE`.**
  On HEAD, on a monotone-likelihood fit where `coxph.fit` runs out of iterations and warns, `fit_converged` differs from the reference flag. `.fit_survival_coxph_kernel()` (`R/EDI/R/inference_survival_coxph.R` L44/L69/L105) hard-codes `converged = TRUE` inside `suppressWarnings()`.
  Fix: derive `converged` from `coxph.fit` (`iter < iter.max`, no "Ran out of iterations") and pass it through the fixed-kernel wrapper.
  Test: `R/dev_tests/testthat_bulk/test-coxph-r-fallback-kernel-convergence-flag.R` ("Cox R fallback kernel reports convergence only when survival::coxph.fit converged"), currently skipped; remove the skip when fixed.

<a id="todo-90"></a>
<!-- pre-split-id: 1.0.6/388; 2026-11-25 -->

- [x] TODO-90 (added 2026-11-22, coordinator, owner request; numerical-robustness-6fbae0626f0b): **The combined conditional-Poisson restricted fit reports `converged = FALSE` at the exact restricted optimum.**
  On HEAD, `fit$converged` is FALSE even though the free-parameter estimates match the restricted MLE. `fast_cpoisson_combined_internal` (`R/EDI/src/fast_cpoisson_combined.cpp` ~L340) tests `grad.norm()` over all parameters, including the ones held fixed by `fixed_idx`.
  Fix: take the norm over `fixed_spec.free_idx` only, as the Newton step already does.
  Test: `R/dev_tests/testthat_bulk/test-cpoisson-combined-fixed-parameter-convergence-flag.R` ("combined cond-Poisson restricted fit reports convergence at the restricted optimum"), currently skipped; remove the skip when fixed.

<a id="todo-91"></a>
<!-- pre-split-id: 1.0.6/390; 2026-11-25 -->

- [x] TODO-91 (added 2026-11-22, coordinator, owner request; numerical-robustness-a98e2d9a3577): **`InferenceCountKKCondPoissonOneLik`'s pairs-only fallback always sets the SE to NA.**
  On HEAD, the SE is NA where the reference conditional-logit model SE is 0.173. `try_pairs_only()` (`R/EDI/R/inference_count_KK_cond_poisson.R` ~L2210) sets `s_beta_hat_T = NA_real_`, so studentized bootstrap replicates on that path have no SE.
  Fix: when `!estimate_only`, use the `[1,1]` entry of `solve(crossprod(X, X * n_k * p * (1 - p)))`, as `try_reservoir_only` does.
  Test: `R/dev_tests/testthat_bulk/test-kk-cond-poisson-pairs-only-fallback-standard-error.R` ("KK cond-Poisson pairs-only fallback reports the finite conditional-logit model SE"), currently skipped; remove the skip when fixed.

<a id="todo-92"></a>
<!-- pre-split-id: 1.0.6/391; 2026-11-25 -->

- [x] TODO-92 (added 2026-11-22, coordinator, owner request; numerical-robustness-5402ae828a70): **The off-optimum penalized neg-loglik is finite at an indefinite information matrix.**
  On HEAD, with `diag(2, -3)` the function returns -0.396 instead of Inf. `evaluate_penalized_neg_loglik_at()` (`R/EDI/R/inference_mixin_off_optimum_likelihood_eval.R` ~L99) uses `determinant()$modulus` and drops the sign, so the Jeffreys/Firth penalty is evaluated where it is undefined.
  Fix: return Inf unless `chol()` succeeds (or `$sign == 1`), and use `2 * sum(log(diag(R)))` as the log-determinant.
  Test: `R/dev_tests/testthat_bulk/test-off-optimum-penalized-loglik-indefinite-information.R` ("penalized neg-loglik is infeasible (Inf) when the information matrix is indefinite"), currently skipped; remove the skip when fixed.

<a id="todo-93"></a>
<!-- pre-split-id: 1.0.6/392; 2026-11-25 -->

- [x] TODO-93 (added 2026-11-22, coordinator, owner request; numerical-robustness-96505e151f00): **The cloglog full-data multistart does nothing on the estimate-only path.**
  On HEAD, a stalled primary fit is returned unchanged: `b[1]` is 1.64 against the MLE's -0.357. `.cloglog_full_data_multistart()` (`R/EDI/R/inference_ordinal_cloglog.R` L1) needs `neg_loglik`, which the estimate-only kernel never returns, so no candidate can be compared.
  Fix: have the estimate-only kernel return `neg_loglik`, or evaluate it in the helper. Related: v1.1.0-TODO-203 (gate the multistart on a certificate).
  Test: `R/dev_tests/testthat_bulk/test-ordinal-cloglog-estimate-only-multistart-repairs-stalled-fit.R` ("cloglog full-data multistart repairs a stalled primary fit on the estimate-only path"), currently skipped; remove the skip when fixed.

<a id="todo-94"></a>
<!-- pre-split-id: 1.0.6/397; 2026-11-25 -->

- [x] TODO-94 (added 2026-11-22, coordinator, owner request; numerical-robustness-f0b0281da215): **The stereotype logit parametric-bootstrap simulator breaks for a binary (K = 2) response.**
  On HEAD, `simulate_under_lik_null()` returns NULL and the parametric-bootstrap LR p-value is NA (with a warning). `gammas = params_null[(n_alpha + p + 1L):n_params]` (`R/EDI/R/inference_ordinal_stereotype_logit.R` ~L716) counts downward when there are no loadings, which gives `c(NA, beta)`.
  Fix: `gammas = if (n_gamma > 0L) params_null[n_alpha + p + seq_len(n_gamma)] else numeric(0)`. Check the same idiom at ~L44.
  Test: `R/dev_tests/testthat_bulk/test-stereotype-logit-binary-response-param-bootstrap-simulation.R` ("stereotype logit parametric LR bootstrap simulates a binary (K = 2) response"), currently skipped; remove the skip when fixed.
  Both loading slices now use `seq_len(n_gamma)`. The re-enabled binary regression passed through the public LR
  bootstrap method, and the ordinal null-refit regressions passed.

<a id="todo-95"></a>
<!-- pre-split-id: 1.0.6/398; 2026-11-25 -->

- [x] TODO-95 (added 2026-11-22, coordinator, owner request; numerical-robustness-5a9caf5f5780): **The estimate-only stratified-Cox helper reports `converged = TRUE` after hitting `iter.max`.**
  On HEAD, `res$converged` is TRUE for an unconverged coefficient. `cox_partial_likelihood_fit_estimate_only_fast()` (`R/EDI/R/inference_survival_strat_cox.R` ~L59-92) hard-codes the flag. This is the sibling of TODO-387.
  Fix: take the flag from `coxph.fit` (iterations below the cap and no "Ran out of iterations"), or return NULL when the cap is hit.
  Test: `R/dev_tests/testthat_bulk/test-strat-cox-estimate-only-fit-convergence-flag.R` ("estimate-only coxph.fit helper does not report convergence when the iteration cap is hit"), currently skipped; remove the skip when fixed.

<a id="todo-96"></a>
<!-- pre-split-id: 1.0.6/399; 2026-11-25 -->

- [x] TODO-96 (added 2026-11-22, coordinator, owner request; numerical-robustness-7110d0cf73ab): **The ZIP degeneracy check flags well-identified fits whose count intercept is below -15 (an uncentred covariate).**
  On HEAD, the marginal CI is `c(NA, NA)` on the raw covariate and `(-0.102, 0.957)` once it is centred. `zero_augmented_fit_is_degenerate()` (`R/EDI/R/inference_count_zero_augmented_poisson_abstract.R` ~L1699) uses `params[1] < -15`, which depends on where the covariates sit.
  Fix: drop the intercept rule, or check the fitted rates instead (e.g. `max(lambda)` near 0).
  Test: `R/dev_tests/testthat_bulk/test-zero-augmented-degeneracy-uncentered-covariate-intercept.R` ("ZIP marginal CI is finite and invariant to shifting an uncentered covariate"), currently skipped; remove the skip when fixed.

<a id="todo-97"></a>
<!-- pre-split-id: 1.0.6/400; 2026-11-25 -->

- [x] TODO-97 (added 2026-11-22, coordinator, owner request; numerical-robustness-dfcfe3aea2a6): **The Zhang combined p-value treats an underflowed matched-pairs p (p_M = 0) as missing, so the exact CI upper bound becomes +Inf.**
  On HEAD, `p_fn(8.5)` is 1.00 where it should be at most 0.05, and the upper endpoint is Inf where the expected value is below 0.5. In `zhang_combine_exact_pvals()` (`R/EDI/R/inference_helpers_zhang.R` L20-21), `has_M` requires `p_M > 0`.
  Fix: treat `p_M == 0` (or `p_R == 0`) as decisive (combined p = 0), or compute the components in log space. Related: v1.1.0-TODO-211 (tail-accurate combination).
  Test: `R/dev_tests/testthat_bulk/test-zhang-combined-pval-underflowed-matched-component.R` ("Zhang combined p-value does not drop an underflowed matched-pairs p-value and the exact CI stays finite"), currently skipped; remove the skip when fixed.

<a id="todo-98"></a>
<!-- pre-split-id: 1.0.6/401; 2026-11-25 -->

- [x] TODO-98 (added 2026-11-22, coordinator, owner request; numerical-robustness-c12c91fd6454): **The ZOIB marginal mean difference under bootstrap weights is wrong even with unit weights.**
  On HEAD, the unit-weight estimate differs from the unweighted ML estimate by 0.029, against a tolerance of 0.005. `compute_estimate_with_bootstrap_weights()` (`R/EDI/R/inference_proportion_zero_one_inflated_beta.R` ~L272) fits two independent binary logits for P(0) and P(1), then feeds them to `zoib_marginal_mean_diff_from_coefs()`, which expects softmax logits.
  Fix: fit the zero/one parts as one weighted multinomial logit with the interior as reference (or as a weighted `fast_zero_one_inflated_beta` fit). Related: v1.1.0-TODO-197.
  Test: `R/dev_tests/testthat_bulk/test-zoib-marginal-weighted-unit-weights-match-ml-estimate.R` ("ZOIB marginal mean diff under unit bootstrap weights matches the unweighted ML estimate"), currently skipped; remove the skip when fixed.
  - Done 2026-11-27 (agent): `compute_estimate_with_bootstrap_weights()` now fits the zero/one part as one weighted multinomial logit with the interior as reference (new private `zoib_weighted_inflation_softmax_fit()`, pure-R Newton-Raphson with step halving; matches `nnet::multinom` to 7 digits), so its coefficients are the softmax logits `zoib_marginal_mean_diff_from_coefs()` expects. On the test fixture the unit-weight vs ML gap fell from 0.029 to 0.0005 (the rest is the joint C++ fit's optimizer tolerance and betareg's beta part). Skip removed; the test passes. `test-zoib-marginal-estimand-delta-method-reference.R`, which pinned the old two-binary-logit reference, now uses a weighted `nnet::multinom` reference. The method's roxygen text was updated; its Rd needs regenerating.

### Process and save-format questions from the audit free-text sweep, 2026-11-22
Found by the 2026-11-22 sweep of every audit report for items written outside the structured findings.

<a id="todo-99"></a>
<!-- pre-split-id: 1.0.6/402; 2026-11-25 -->

- [ ] TODO-99 (added 2026-11-22, coordinator, owner request; audit free-text sweep, test-suite-health run 44358374710
  `mechanical.json` and numerical-robustness PRs #51/#64/#71): **Audit-written bug tests that are skipped without a
  TODO never reach any issue.** The numerical-robustness audit merges a failing test for each bug it finds behind
  `skip("open a release TODO for this")`, and audit-notes marks the finding `fixed`/`proposed`; test-suite-health
  reports these skips only as `unconditional-skip` in its own `mechanical.json`, which `audit_decisions.py` does not
  read. 17 such tests sat untracked until v1.0.7-TODO-87 / v1.0.7-TODO-88 / v1.0.7-TODO-89 / v1.0.7-TODO-90 / v1.0.6-TODO-197 / v1.0.7-TODO-91 / v1.0.7-TODO-92 / v1.0.7-TODO-93 / v1.0.6-TODO-198 / v1.0.6-TODO-199 / v1.0.6-TODO-200 / v1.0.6-TODO-201 / v1.0.7-TODO-94 / v1.0.7-TODO-95 / v1.0.7-TODO-96 / v1.0.7-TODO-97 / v1.0.7-TODO-98 (2026-11-22).
  - Owner decision pending: [DECISION-v1.0.6-TODO-402](PENDING_DECISIONS.md#DECISION-v1.0.6-TODO-402) (how should
    skipped audit tests without a TODO be surfaced?).
  - Rechecked 2026-12-22: all eight placeholder skips have been triaged. The annealing and robust Cox tests
    pass and are enabled (TODO-35 and TODO-24). The two SimulationFramework checks now select the four
    estimate rows in the long-format result and pass with one and two cores (v1.0.6-TODO-221).
    The Zhang min-p test still fails and cites v1.1.0-TODO-211.
    Three additional failures are tracked by [TODO-277](#todo-277), [TODO-278](#todo-278) and [TODO-279](#todo-279).

<a id="todo-100"></a>
<!-- pre-split-id: 1.0.6/403; 2026-11-25 -->

- [ ] TODO-100 (added 2026-11-22, coordinator, owner request; audit free-text sweep, docs-scenarios run 44883784401,
  save-load "could not do"): **A saved design or inference object carries its own method code.** R6 objects
  serialize their method closures, so `readRDS()` of a design saved under an older EDI keeps running the old code
  under a newer installed EDI, silently. `?Design` and the reproducibility vignette say nothing about it.
  - Owner decision pending: [DECISION-v1.0.6-TODO-403](PENDING_DECISIONS.md#DECISION-v1.0.6-TODO-403) (what should
    happen when an object saved under another EDI version is loaded?).
  - Documentation added to `?Design` and the reproducibility vignette: an RDS
    retains the object's R6 method bodies, while package helpers and native
    code can come from the installed version. Use the design's creation version
    to reproduce a saved analysis, or construct new objects to use current
    methods. The load behavior decision is still pending.
  - 2026-12-22: the save/load suite now creates two revisions of a design subclass and verifies that
    restoration retains the first revision's method body and version stamp after the generator changes.

<a id="todo-101"></a>
<!-- pre-split-id: 1.0.6/406; 2026-11-25 -->

- [x] TODO-101 (added 2026-11-22, coordinator, owner request; found by the v1.0.6-TODO-224 doc agent, from reading the
  code, not yet reproduced): **`DesignFixedBlockedCluster$set_m()` can store block ids that differ from the strata
  used to randomize.** Randomization draws always use `strata_cols`, while `set_m()` (inherited from
  `design_blocking_abstract.R` ~L76) only replaces what `get_block_ids()` reports; inference that reads
  `get_block_ids()` (blocked jackknife, block bootstrap, stratified tests) would then analyse different strata from
  the ones the allocation was drawn in. Fix: reproduce first; then either refuse `set_m()` on this class (or when the
  ids disagree with the strata) or make it re-derive the strata. Test: `set_m()` with ids that disagree with
  `strata_cols` errors (or the analysis strata equal the randomization strata).
  - Done 2026-11-27 (agent, uncommitted). Reproduced: on n = 40 with 2 `strata_cols` blocks, `set_m(rep(1:4, each = 10))`
    was accepted, `get_block_ids()` then reported 4 blocks while the draws were stratified on the 2. Fix (the "refuse"
    option): `set_m()` and `add_all_subject_matched_pair_ids()` in `design_blocking_abstract.R` call an optional private
    hook `assert_block_ids_match_randomization_strata()`, which `DesignFixedBlockedCluster` provides: it errors unless
    all subjects are added and the ids give the same partition as the `strata_cols` blocks (a relabelling is accepted).
    Other blocking designs are unchanged. The hook is declared in `design_component_registry.R` (BlockingStructure
    `optional_private_methods`). Test: `test-blocked-cluster-block-ids-match-randomization-strata.R`. The class's
    `set_m` roxygen is updated; its Rd needs the next roxygenize.

<a id="todo-102"></a>
<!-- pre-split-id: 1.0.6/431; 2026-11-25 -->

- [ ] TODO-102 (added 2026-11-25, agent, owner request: "we can run this on the post push"): **Real-data crash corpus: a push-triggered CI job that runs every applicable inference class on every catalog trial and counts errors, non-convergence and NAs.**
  - Why. `comprehensive_tests.R` runs on a handful of real covariate matrices capped at `max_n_dataset = 148` rows, with simulated responses. Real trials hit failures those don't: separation, constant or near-constant columns, real missingness patterns, ties, tiny arms, unequal allocation, heavy censoring, cluster columns with singletons. The experimental catalog (`metadata/experimental_datasets.csv`, 271 trials, median n = 135) supplies them with their real outcomes. This finds crashes and silent NAs; it says nothing about calibration (that is v1.1.0-TODO-271).
  - What it runs. One case per (catalog row, outcome, inference class applicable to that outcome's response type), on the CRAN-hosted rows with Redistribution `yes` (223 rows; data installed from CRAN at the catalog's pinned versions, never committed or uploaded). Each case builds the matching design from the catalog's treatment column (the documented design where the catalog has one, e.g. `cgd` blocked on `center`, else DesignFixedBernoulli with `w_precomputed` = the trial's real assignment, a cluster design where a cluster column exists), adds the covariates and the real outcome, and calls `compute_estimate()`, `compute_asymp_two_sided_pval()`, `compute_asymp_confidence_interval()` and, with a small seeded r / B, one randomization p-value and one bootstrap CI. Trials with more than two arms use the catalog's treatment-vs-control coding; multi-factor DOE rows (`solder`, `savings`) are skipped with a reason.
  - What it records. Per case and call: ok / error (message) / warning (message) / NA or non-finite / non-estimable (EDI's own refusal, which is expected and counted separately from a crash) / wall time. Output: a CSV artifact plus a step summary table by class and by dataset.
  - Gate. A committed baseline `R/dev_tests/ci/real_data_crash_corpus_baseline.csv` lists each case's expected status. The job fails on a new error, a new NA where the baseline had a value, or a case that times out (per-case limit, e.g. 60 s, so one hanging fit cannot stall the job); a case that improves is reported, and the baseline is refreshed by a script, the same pattern as the drift artifacts. Each baseline error or NA row cites an open TODO (release-prefixed), like an accepted calibration row; triaging the first run's errors into TODOs is part of this TODO.
  - Placement. A new push-triggered workflow (`real-data-crash-corpus.yml`), like `rpy-parity-push.yml` / `code-duplication-push.yml`: `on: push` to main with a path filter on `R/EDI/R/**`, `R/EDI/src/**`, the catalog CSV and the job's own scripts, plus `workflow_dispatch`. Not a required check. It installs EDI once (cached like the other push workflows) and the catalog's CRAN packages from a cached library (about 124 packages, so the cache matters), then runs the cases sharded by response type in a few jobs, keeping within the 20-concurrent-job budget it shares with push CI and the calibration waves (4 slots kept free).
  - Step 1. Write the case runner as a script usable locally (`Rscript R/dev_tests/real_data_crash_corpus.R [--datasets ...] [--classes ...]`), run it once in full, and record here: case count, total and per-response-type wall time, and the error / NA / non-estimable counts by class. If the full run is too slow for every push, report to the owner the options (a smaller per-push subset with the full corpus at release time, or path-filtered shards) before wiring the workflow.
  - Done when: the workflow runs on push and on dispatch, the baseline is committed with every error / NA row citing a TODO, `R/dev_tests/ci/README.md` documents the job and how to refresh the baseline, and a deliberately broken class (local check) makes the job fail.
  - Step 1 done 2026-11-26 (agent), locally against the installed EDI 1.0.5, 3 cores: 161 of the 223 rows resolve (the
    other 62 are factorials, crossovers, wide or counting-process outcomes, multi-column treatments; each skip reason is
    in the run's `_skips.csv`), giving 254 (trial, outcome) units, 2,371 cases and 11,809 calls in 72 min wall, ~166
    CPU-min (continuous 82, incidence 48, survival 18, ordinal 11, count 6, proportion < 1). Statuses: ok 10,269,
    warning 256, nonestimable 450, silent NA 299, timeout 535 calls (107 cases), error 0. Triaged into v1.0.7-TODO-181
    (silent NAs on trials of n <= 20), v1.0.7-TODO-234 (`InferenceSurvivalKMDiff` silent NAs), v1.0.7-TODO-235 (other
    silent NAs) and v1.0.7-TODO-236 (timeouts). Fast enough for every push, so the workflow is wired directly: seven
    2-core shards by response type.
  - Built 2026-11-26 (agent, uncommitted): `R/dev_tests/real_data_catalog.R` (loader, shared with
    v1.0.7-TODO-103), `R/dev_tests/real_data_crash_corpus.R`, `R/dev_tests/ci/real_data_crash_corpus_baseline.csv`,
    `.github/workflows/real-data-crash-corpus.yml`, `R/dev_tests/ci/README.md` section. Checked: a deliberately broken
    `InferenceSurvivalLogRank$compute_asymp_two_sided_pval` fails `--compare` (exit 1, one regression). Not yet run on
    GitHub. The baseline comes from EDI 1.0.5, so the first CI run on HEAD may report improvements or regressions that
    are 1.0.5 -> HEAD changes: review that run and refresh the baseline from its artifacts (`--from-results`).
  - Decided 2026-11-26 (owner): trials above 5,000 rows subsampled to 2,000; control vs the first other arm; percentile bootstrap; explained NAs count as nonestimable; see [DECISION-v1.0.7-TODO-102](COMPLETED_DECISIONS.md#DECISION-v1.0.7-TODO-102).
  - Baseline rebased 2026-11-26 on an install of the working tree with the v1.0.7-TODO-181/-182/-183 warning fixes, the
    2,000-row cap and the runner's impute-once-before-forking fix (not yet the v1.0.7-TODO-242 bootstrap fix): 11,809
    calls in 48 min on 3 cores (~125 CPU-min), 0 errors, 141 silent NAs (was 299; none from KMDiff now), 77 timed-out
    cases (was 107), 147 calls improved, no regressions. Every NA / timeout row cites v1.0.7-TODO-181, -183, -184, -187,
    -188 or -189.
  - Rebased again 2026-11-26 on an install with the v1.0.7-TODO-242 bootstrap fix: 11,809 calls in 29 min on 3 cores
    (~66 CPU-min, was ~125), 0 errors, 142 silent NAs, 25 timed-out cases (was 77), 233 calls improved, no
    regressions. The remaining timeouts are slow fits, not imputation: `InferenceSurvivalDepCensTransformRegr` (6),
    `InferenceIncidLogBinomial` (3), `InferenceIncidBinomialIdentityRiskDiff` (2) and one or two each of the other
    incidence classes, mostly on `tanf` and `causalweight::JC` (v1.0.7-TODO-236).
  - Status 2026-12-03 (agent): no change. The workflow is committed (`1435009b`) but GitHub does not know it yet
    (`gh run list --workflow real-data-crash-corpus.yml`: 404); it registers when it reaches `main`. Left: the
    first push / dispatch run on `main`, review of its improvements and regressions against the 1.0.5-based
    baseline, a baseline refresh with `--from-results`, then tick.
  - Status 2026-12-18 (agent): the workflow runs on every push to `main` (8 runs 2026-12-14 to 12-16; 07f89a8a's
    run 49926957500 green, 7 shards). Comparing that run's 7 results files with `--from-results --compare` gave
    0 regressions, 0 uncited baseline rows and 35 improved calls. The baseline was refreshed with `--write-baseline`
    (11,809 rows: 10,149 ok, 573 warning, 980 nonestimable, 107 timeout; TODO citations kept).
    - The gate does not count value -> refusal, so the transitions were reviewed by hand: 389 calls went from ok /
      warning to nonestimable (and 237 the other way). By reason: `leverage_one` 90 (the new HC2 default, below),
      `ordinal_cumulative_separation` 64 (separation classified before convergence, DECISION-v1.1.0-TODO-325c),
      dependent-censoring clamps 36 (`InferenceSurvivalDepCensTransformRegr`, v1.0.7-TODO-236),
      `rand_score_null_fit_unavailable` 33 (randomization score plan), `wald_mle_on_parameter_space_boundary` 28,
      model fit / SE unavailable 46, sandwich parts 32, and smaller groups. All are classed refusals with
      explaining warnings, none silent.
    - The `leverage_one` group is a judgment call for the owner: OLS and Lin Wald results are now NA on all of
      Project STAR's 8 outcomes and on 15 outcomes of 11 other trials, because one subject with leverage 1 (a singleton factor level)
      makes HC2 undefined.
  - Owner decision pending: [DECISION-v1.0.7-TODO-102](PENDING_DECISIONS.md#DECISION-v1.0.7-TODO-102) (HC2-HC5 with a
    unit at leverage 1: NA, a zero contribution from that unit, or HC1?).
  - Rechecked 2026-12-22: run 49926957500's seven shard artifacts match the refreshed baseline exactly by
    key and status (11,763 calls across 2,371 cases and 164 trials, 0 regressions, 0 uncited rows).
    The gate now detects transitions between errors and timeouts, and fails on unexpected catalog load or
    resolution errors rather than passing a partial corpus. A 20-call smoke run on `cgd` and `veteran` passes.
    GitHub lists successful push runs. Manual-dispatch verification and the leverage-1 decision remain open.

<a id="todo-103"></a>
<!-- pre-split-id: 1.0.6/432; 2026-11-25 -->

- [ ] TODO-103 (added 2026-11-25, agent, owner request: "make this a weekly run that only runs if any Design code changes"): **Design balance on real covariates: a weekly job that replays real trials' patients through every design and reports how well each balances their covariates.**
  - What it is. A benchmark, not validation: there is no right answer to check, and nothing fails on a worse number. For each catalog trial, keep its covariate matrix in row order (or enrollment order where the data carry one, e.g. `cgd$random`), discard its outcome and its assignment, and assign the subjects with each design: the fixed designs on the whole matrix, the sequential designs one subject at a time in that order, as in the README's "Sequential experimental data example → Real data" (Pocock-Simon on `medicaldata::strep_tb`). Repeat over seeded draws per design. It complements the calibration study's balance statistics (`R/dev_tests/calibration/calibration_study_balance.R`, `balance_calibration_study.R`), which measure balance on the campaign's simulated covariates; this measures it on real covariate distributions (skew, ties, factors with rare levels, missingness, correlated columns).
  - Metrics. Reuse `calibration_study_balance.R`'s statistics where they apply, so the two reports are comparable: standardized mean difference per covariate (max and mean over covariates), Mahalanobis imbalance, margin imbalance of each factor level, treated-share deviation from the design's target, plus each design's wall time. Report per design the median and spread over trials and draws, and the trial's own allocation as a reference row where the catalog has its assignment.
  - Data. The CRAN-hosted catalog rows with Redistribution `yes` (as in v1.0.7-TODO-102; data installed from CRAN at the pinned versions, never committed or uploaded). Rows far larger than a shard's budget are subsampled to n = 50, 200 and 1000, matching the calibration grid, with the subsample redrawn per draw. Designs that need settings (strata columns, block sizes, matching parameters) use the catalog's documented strata or cluster column where there is one and the design's defaults otherwise; record which.
  - Schedule. New workflow `design-balance-real-data.yml`: `on: schedule` weekly plus `workflow_dispatch` (with a `force` input). A first job decides whether to run: it runs only if a significant change (`scripts/significant_changes.py`, so comment- and whitespace-only edits do not count) touched Design code since the last successful run of this workflow (`R/EDI/R/design_*.R`, the design kernels in `R/EDI/src/` they call, e.g. `atkinson_assign.cpp`, `binary_match_search.cpp`, and the job's own scripts). Fails open like nightly.yml's `change-gate` (no earlier run, a force-pushed base or an API error means run). List the design kernels explicitly in the workflow, with a check that every `.cpp` reached from a `design_*.R` file is in the list (the `rpy-parity-push.yml` path list has a test of this kind).
  - Output. A report published like the nightly benchmark (a page under the GitHub Pages site, e.g. `benchmarks/design-balance/`, via the same pkgdown-artifact swap as `bench-pages`) plus the CSV of every (trial, design, draw) result as an artifact; the README's benchmark line links it once it has published.
  - Step 1. Write the runner as a script usable locally (`Rscript R/benchmark/design_balance_real_data.R [--datasets ...] [--designs ...] [--draws N]`), run it on a few trials (`cgd`, `lalonde.exp`, `STAR`, `indo_rct`) and record here the runtime per design and the full corpus estimate, so the workflow's sharding and draw count can be set.
  - Done when: the workflow skips a week with no Design change, runs on one with a change (or on `force`), publishes the report and CSV, and the benchmark section of `CONTRIBUTING.md` documents it.
  - Step 1 done 2026-11-26 (agent), locally, 2 draws, on `cgd` (n = 128, 10 covariates), `lalonde.exp` (445, 10),
    `indo_rct` (602, 29) and `STAR` (3,745 after the arm filter, 30 covariates, 28% of covariate values missing; run
    at n = 50, 200, 1000). Seconds per draw: every fixed design and the simple sequential ones (Bernoulli, iBCRD,
    Efron, Urn, PocockSimon) under 2 s up to n = 602 and 25-32 s for the fixed matching / optimal / rerandomization
    designs on STAR at n = 1000. The sequential designs that refit per arrival (Atkinson, KK14, KK21, KK21stepwise,
    SPBR, RandomBlockSize) take ~0.5 s per draw on `cgd`, ~2 s on `lalonde.exp`, ~50 s on `indo_rct`, 63-77 s on
    STAR at n = 50 and over 150 s (the limit) at n = 200 and 1000: missing covariates are the cause (v1.0.7-TODO-237).
    Wall time 96 min for the four trials, ~60 of it in the twelve timed-out (trial, n, design) runs. Full-corpus
    estimate (161 trials, extrapolated, not measured): ~30 CPU-hours with 3 draws and a 120 s limit per (trial, n,
    design), so the workflow runs 16 two-core shards. The run also fixed three runner bugs (strata for
    DesignFixedBlockedCluster must nest the clusters, else the design is skipped; stratified sequential designs take
    factor strata only; DesignFixedBinaryMatch needs an even n).
  - Built 2026-11-26 (agent, uncommitted): `R/benchmark/design_balance_real_data.R`,
    `.github/workflows/design-balance-real-data.yml`, `.github/scripts/check_design_balance_kernels.py` (23 kernels),
    the `design-balance/` carry-over in `pkgdown.yaml` and `nightly.yml` `bench-pages`, and the `CONTRIBUTING.md`
    paragraph (section 4, step 4). Not yet run on GitHub; the README link waits for the first published report.
  - Status 2026-12-03 (agent): no change. `design-balance-real-data.yml` is committed but not yet on `main`
    (`gh run list`: 404), so it has never run. Left: a `force` dispatch on `main`, a check that the next week with
    no Design change skips, the published report and the README link.
  - Status 2026-12-18 (agent): it reached `main` and ran once, on schedule (run 49211979236, 2026-12-14, f0bc7378),
    and failed three ways. (1) `check_design_balance_kernels.py` found `kk21_replay.cpp` (v1.0.7-TODO-226) missing
    from the kernel list. (2) Shard 12's R install failed in apt, a transient runner error. (3) The report job
    stopped on a shard CSV with no rows ("first five rows are empty"). (1) and (3) were fixed the same day in 3398026d:
    the list now has 24 kernels (the checker passes locally), and `db_main()` skips row-less shard files. No run
    since. Left: the next scheduled run (Sunday 2026-12-20) or a `force` dispatch by the owner, then the skip check,
    the published report and the README link.
  - Rechecked 2026-12-22: [scheduled run 50658488382](https://github.com/kapelner/EDI/actions/runs/50658488382)
    passed all 16 shards and published the [report](https://kapelner.github.io/EDI/benchmarks/design-balance/)
    for 164 trials. Added the README link. The publication step now fails after three unsuccessful pushes,
    and its success, unchanged-report, and failed-push paths pass against a temporary local Git remote.
    The no-change gate skipped in a local replay; the first scheduled skip on GitHub remains to be observed.
  - Rechecked 2026-12-23: manual dispatch [51098144703](https://github.com/kapelner/EDI/actions/runs/51098144703)
    succeeded on `95196c7b`. The `benchmark-results` branch contains the matching published report at
    `4085c631`. This adds dispatch evidence. The next no-change scheduled run remains to be observed.

## Drafted from calibration campaign 2026-11-15-e36c7710 (review)

Drafted by `R/dev_tests/calibration/triage_calibration_study.R` from the campaign's `summary/triage.csv`: one TODO per failing class x procedure x metric. Review each: edit, merge or delete it, and move kept ones into the implementation list.

<a id="todo-104"></a>
<!-- pre-split-id: 1.0.6/250; 2026-11-25 -->

- [x] TODO-104 (added 2026-11-19, drafted by `triage_calibration_study.R` from calibration campaign `2026-11-15-e36c7710`; owner to review): **`InferenceCountZeroInflatedPoisson`'s `rand` fails its null size gate; small n only: passes at the largest n.** 25 failing cell(s) (0 confirmed, 25 awaiting confirmation (campaign still running when drafted)) on 13 design(s): SeqOneByOne:KK14, Fixed:Bernoulli@0.2, Fixed:Blocking@0.2, Fixed:Greedy@0.2, Fixed:GreedyDOptimal@0.2, Fixed:iBCRD@0.2, Fixed:OptimalBlocks@0.2, Fixed:Rerandomization@0.2, SeqOneByOne:Bernoulli@0.2, SeqOneByOne:iBCRD@0.2, SeqOneByOne:RandomBlockSize@0.2, SeqOneByOne:SPBR@0.2, Fixed:OptimalBlocks; formulas ~., ~1; failing at n = 50, 200 (tested at n = 50, 200, 1000); effects null. Worst cell: Fixed:Greedy@0.2, ~1, n = 50, null: size 0.185 vs level 0.05 (1000 replicates). A finite-sample procedure should hold its level at every n, so this is most likely a bug. Reproduce: `Rscript R/dev_tests/calibration/run_calibration_study.R --response-type count --design 'DesignFixedGreedy@prob_T=0.2' --n 50 --effect null --only InferenceCountZeroInflatedPoisson --reps 1:200 --out-dir "$TMPDIR/cal_repro"`. Campaign summary: https://github.com/kapelner/EDI/blob/calibration-results/campaigns/2026-11-15-e36c7710/README.md. Any calibration_study_accepted.csv row for these cells cites this TODO. <!-- triage: count/CountZeroInflatedPoisson/rand/size -->
  - **Status 2026-11-27 (agent; not reproduced on the current tree):** run with `pkgload::load_all(compile = FALSE)`, the
    campaign's own data (`cal_study_run_rep()`, campaign seeds), rand only, r = 501: Fixed:Greedy@0.2 `~1` n = 50, reps
    1-200: size 0.060 [0.031, 0.102] (campaign 0.185); Fixed:Bernoulli@0.2 `~.` n = 200, reps 1-300: 0.040 [0.021, 0.069]
    (campaign 0.111). On the most extreme rejecting rep (Greedy@0.2 rep 163, p = 0.004) all 501 draw statistics equal an
    independent fresh fit on the permuted data to 1.5e-8, so the observed statistic and the draws use the same fit. The
    campaign ran at e36c7710 (2026-11-15), before the ZIP fixes for draws stuck on the zero-inflation ridge (chained warm starts
    gated 2026-11-16, never chained 2026-11-19 per DECISION-v1.0.6-TODO-61, ridge-start drop and pscl-start candidates in
    `fast_zero_augmented_poisson_cpp_guarded()`), and before the (1 + b) / (1 + B) p-value (v1.2.0-TODO-207). No code
    change here. The observed-statistic refit after `compute_estimate()` (the v1.0.7-TODO-239 pattern) gave a finite
    p-value in all 500 reps. Done when the next campaign passes these cells. Scripts: `/tmp/claude-1000/-home-kapelner-workspace-EDI/5699b673-1928-4f23-ac8c-1c7fbb50d48e/scratchpad/` (`run_cells.R`, `diag.R`, `wcheck2.R`, `*.rds`).
  - Status 2026-12-03 (agent): no change. Waiting for a new calibration campaign: `calibration-results` has none after
    `2026-11-15-e36c7710` (complete, simulated at e36c7710, before the fixes above), so these cells have no fresh
    confirmation yet. Agents do not launch campaigns.
  - Rechecked 2026-12-22. The finished original campaign confirmed 22 of 27 randomization size flags.
    All 27 corresponding cells appear in campaign `2026-12-16-07f89a8a`, wave 20 (results commit `2d95db5`),
    where all 186 ZIP null randomization cells completed with no size flags (size range 0.030–0.063).
    Closed with owner approval on 2026-12-22.

<a id="todo-105"></a>
<!-- pre-split-id: 1.0.6/251; 2026-11-25 -->

- [x] TODO-105 (added 2026-11-19, drafted by `triage_calibration_study.R` from calibration campaign `2026-11-15-e36c7710`; owner to review): **`InferenceCountZeroInflatedNegBin`'s `rand` fails its null size gate; persistent: fails at the largest n.** 95 failing cell(s) (8 confirmed, 87 awaiting confirmation (campaign still running when drafted)) on 31 design(s): Fixed:Bernoulli@0.2, Fixed:Bernoulli, Fixed:BinaryMatch, Fixed:Blocking, Fixed:Blocking@0.2, Fixed:Greedy, Fixed:Greedy@0.2, Fixed:GreedyDOptimal, Fixed:GreedyDOptimal@0.2, Fixed:iBCRD, Fixed:iBCRD@0.2, Fixed:OptimalBlocks, Fixed:OptimalBlocks@0.2, Fixed:Rerandomization, Fixed:Rerandomization@0.2, SeqOneByOne:Atkinson, SeqOneByOne:Bernoulli@0.2, SeqOneByOne:Bernoulli, SeqOneByOne:Efron, SeqOneByOne:iBCRD, SeqOneByOne:KK21, SeqOneByOne:KK21stepwise, SeqOneByOne:RandomBlockSize@0.2, SeqOneByOne:RandomBlockSize, SeqOneByOne:SPBR, SeqOneByOne:SPBR@0.2, SeqOneByOne:Urn, Fixed:MatchingGreedyPairSwitching, SeqOneByOne:iBCRD@0.2, SeqOneByOne:PocockSimon, SeqOneByOne:KK14; formulas ~., ~1; failing at n = 50, 200, 1000 (tested at n = 50, 200, 1000); effects null. Worst cell: SeqOneByOne:RandomBlockSize@0.2, ~., n = 50, null: size 0.109 vs level 0.05 (964 replicates). A finite-sample procedure should hold its level at every n, so this is most likely a bug. Reproduce: `Rscript R/dev_tests/calibration/run_calibration_study.R --response-type count --design 'DesignSeqOneByOneRandomBlockSize@prob_T=0.2' --n 50 --effect null --only InferenceCountZeroInflatedNegBin --reps 1:200 --out-dir "$TMPDIR/cal_repro"`. Campaign summary: https://github.com/kapelner/EDI/blob/calibration-results/campaigns/2026-11-15-e36c7710/README.md. Any calibration_study_accepted.csv row for these cells cites this TODO. <!-- triage: count/CountZeroInflatedNegBin/rand/size -->
  - **Status 2026-11-26 (agent; partial, not done):** the persistent n = 1000 `~1` flags are fixed on the current
    tree. Run with `pkgload::load_all(compile = FALSE)` (uncommitted tree of 2026-11-25), the campaign's own data
    (`cal_study_run_rep()`, confirmation seeds, reps 10001-10400), rand only, r = 501. Size with Clopper-Pearson 95%:

    | design | n | formula | reps | size now | campaign (5000 reps) |
    |---|---|---|---|---|---|
    | FixedBernoulli | 1000 | `~1` | 400 | 0.0275 [0.014, 0.049] | 0.0854 |
    | SeqOneByOneEfron | 1000 | `~1` | 400 | 0.0425 [0.025, 0.067] | 0.0902 |
    | FixedBinaryMatch | 1000 | `~1` | 400 | 0.0375 [0.021, 0.061] | 0.0826 |
    | FixedBlocking@0.2 | 1000 | `~1` | 400 | 0.0325 [0.017, 0.055] | 0.086 |

    Why: at n = 1000 `~1` (FixedBernoulli, 12 datasets, 6,012 draw fits), 0% of the draw fits are off the MLE now
    (best of three cold kernel fits plus `pscl::zeroinfl`, tolerance 1e-4 in nll). An emulation of the campaign's
    code (chained warm start, no guard) on the same datasets gives 72% off the MLE: median treatment-estimate error
    0.045, nll gap up to 9.3. The `~1` flags therefore come from the chaining (removed in c28bbb34) plus the missing
    guard. Each draw is warm-started from the full-data fit (anchored), and the guard refits about 33% of draw fits.
    Not yet measured: the n = 200 `~1` cells and the n = 50 `~.` cells.
    **Still open at n = 50 `~.`:** 12% of draw fits (FixedBernoulli, 30 datasets, 15,060 fits) stop at an interior
    local maximum. These fits are converged, with gradient about 1e-7 and zero-part coefficients about 1, so the
    guard does not flag them. The supremum is on a zero-part separation ridge, up to 13.6 nll units lower. Adding a
    plain cold-start candidate fixes about half (64 to 30 of 502 draws on one dataset). The likelihood has several
    ridges, so "always the MLE" is not reachable. A randomization test stays exact if every draw and the observed
    fit use the same deterministic fitting procedure, without a warm start taken from the observed fit. The size
    effect of these fits is not measured yet (0 of 30 rejections in the probe; the 2026-11-19 run gave 0.053 on
    other seeds). Scripts and outputs: `/tmp/claude-1000/zinb105/` (`run_cells.R`, `mle_check.R`,
    `mle_check_old.R`, `debug2.R`, `patched_guard.R`, `res_*.rds`, `mle_*.rds`).
    Next: measure the n = 200 `~1` and n = 50 `~.` cells (`run_cells.R`, 400 reps). If n = 50 `~.` is oversized, make
    the draw fit independent of the observed fit and add a cold-start candidate. Done when, as before, the next
    campaign confirms these cells.
  - **Status 2026-11-27 (agent; the remaining cells now pass):** the open items above are measured on the current tree
    (`load_all(compile = FALSE)`, campaign seeds, rand only, r = 501). Fixed:Bernoulli `~.` n = 50, reps 1-600: size 0.050
    [0.034, 0.071], 599 finite (campaign 0.095). Fixed:Greedy `~1` n = 200, reps 1-400: 0.058 [0.037, 0.085] (campaign
    0.093). So the n = 50 interior local maxima do not show up as oversize. On rep 3 (n = 50 `~.`), 5 of 501 draws differ from
    an independent fresh fit (up to 1.9), so the draws are not bit-for-bit a fresh fit, but no size effect is measurable.
    Possible follow-up, not a fix: `compute_treatment_estimate_during_randomization_inference()` passes the full fit's
    `cached_vc_params` as `fixed_idx` / `fixed_values`, and worker clones inherit them. Check that this cannot fix a
    draw's zero part at the observed-data values. Done when the next campaign passes these cells. Scripts: `/tmp/claude-1000/-home-kapelner-workspace-EDI/5699b673-1928-4f23-ac8c-1c7fbb50d48e/scratchpad/` (`run_cells.R`, `diag.R`, `wcheck2.R`, `*.rds`).
  - Status 2026-12-03 (agent): no change. Waiting for a new calibration campaign: `calibration-results` has none after
    `2026-11-15-e36c7710` (complete, simulated at e36c7710, before the fixes above), so these cells have no fresh
    confirmation yet. Agents do not launch campaigns.
  - Rechecked 2026-12-22. The finished original campaign confirmed 94 of 103 randomization size flags.
    All 103 corresponding cells appear in campaign `2026-12-16-07f89a8a`, wave 20 (results commit `2d95db5`),
    where all 186 ZINB null randomization cells completed with no size flags (size range 0.030–0.069).
    Closed with owner approval on 2026-12-22.

<a id="todo-106"></a>
<!-- pre-split-id: 1.0.6/252; 2026-11-25 -->

- [x] TODO-106 (added 2026-11-19, drafted by `triage_calibration_study.R` from calibration campaign `2026-11-15-e36c7710`; owner to review): **`InferenceCountRobustPoisson`'s `rand` fails its null size gate; persistent: fails at the largest n.** 2 failing cell(s) (0 confirmed, 2 awaiting confirmation (campaign still running when drafted)) on 2 design(s): SeqOneByOne:Atkinson, SeqOneByOne:Bernoulli@0.2; formulas ~1; failing at n = 200, 1000 (tested at n = 50, 200, 1000); effects null. Worst cell: SeqOneByOne:Bernoulli@0.2, ~1, n = 1000, null: size 0.076 vs level 0.05 (1000 replicates). A finite-sample procedure should hold its level at every n, so this is most likely a bug. Reproduce: `Rscript R/dev_tests/calibration/run_calibration_study.R --response-type count --design 'DesignSeqOneByOneBernoulli@prob_T=0.2' --n 1000 --effect null --only InferenceCountRobustPoisson --reps 1:200 --out-dir "$TMPDIR/cal_repro"`. Campaign summary: https://github.com/kapelner/EDI/blob/calibration-results/campaigns/2026-11-15-e36c7710/README.md. Any calibration_study_accepted.csv row for these cells cites this TODO. <!-- triage: count/CountRobustPoisson/rand/size -->
  - **Status 2026-11-27 (agent; no defect found, most likely chance across many cells):** the campaign's final report gives
    both cells the verdict `ok` (this TODO was drafted before confirmation). `InferenceCountPoisson`, `QuasiPoisson`,
    `RobustPoisson` and `NegBin` share the same rand statistic and data, and show the same 0.075 / 0.076 in these cells. Across 186
    Poisson rand null cells the mean size is 0.052, and the old 2 * min / r p-value floor adds about 0.002 at r = 501. Current tree
    (`load_all(compile = FALSE)`, r = 501), SeqOneByOne:Bernoulli@0.2 `~1` n = 1000: campaign seeds 1-400 give 0.065
    [0.043, 0.094]; confirmation seeds 10001-10400 give 0.045 [0.027, 0.070]. On rejecting rep 13 every draw equals a fresh
    fit (max diff 1e-11). Across 300 reps the realized n_T ranks uniformly among the design's redraws (mean 0.515, sd 0.285).
    Recommend closing as a false positive once the next campaign passes. Scripts: `/tmp/claude-1000/-home-kapelner-workspace-EDI/5699b673-1928-4f23-ac8c-1c7fbb50d48e/scratchpad/` (`run_cells.R`, `diag.R`, `wcheck2.R`, `*.rds`).
  - Status 2026-12-03 (agent): no change. Waiting for a new calibration campaign: `calibration-results` has none after
    `2026-11-15-e36c7710` (complete, simulated at e36c7710, before the fixes above), so these cells have no fresh
    confirmation yet. Agents do not launch campaigns.
  - Rechecked 2026-12-22. Both original flags cleared on confirmation and both cells appear in campaign
    `2026-12-16-07f89a8a`, wave 20 (results commit `2d95db5`). All 186 robust-Poisson null randomization cells
    completed without a size flag (size range 0.028–0.068). Closed with owner approval on 2026-12-22.
    The evidence supports retaining the existing robust-Poisson implementation.

<a id="todo-107"></a>
<!-- pre-split-id: 1.0.6/253; 2026-11-25 -->

- [x] TODO-107 (added 2026-11-19, drafted by `triage_calibration_study.R` from calibration campaign `2026-11-15-e36c7710`; owner to review): **`InferenceCountQuasiPoisson`'s `rand` fails its null size gate; small n only: passes at the largest n.** 1 failing cell(s) (0 confirmed, 1 awaiting confirmation (campaign still running when drafted)) on 1 design(s): SeqOneByOne:Atkinson; formulas ~1; failing at n = 200 (tested at n = 50, 200, 1000); effects null. Worst cell: SeqOneByOne:Atkinson, ~1, n = 200, null: size 0.075 vs level 0.05 (1000 replicates). A finite-sample procedure should hold its level at every n, so this is most likely a bug. Reproduce: `Rscript R/dev_tests/calibration/run_calibration_study.R --response-type count --design 'DesignSeqOneByOneAtkinson' --n 200 --effect null --only InferenceCountQuasiPoisson --reps 1:200 --out-dir "$TMPDIR/cal_repro"`. Campaign summary: https://github.com/kapelner/EDI/blob/calibration-results/campaigns/2026-11-15-e36c7710/README.md. Any calibration_study_accepted.csv row for these cells cites this TODO. <!-- triage: count/CountQuasiPoisson/rand/size -->
  - **Status 2026-11-27 (agent; not confirmed, no defect found):** the campaign's final report gives this cell `ok`.
    The rand statistic is the same as `InferenceCountPoisson` / `RobustPoisson` / `NegBin`, which show the same 0.075. On the current tree
    (`load_all(compile = FALSE)`, r = 501), SeqOneByOne:Atkinson `~1` n = 200: campaign seeds 1-400 give 0.085 [0.060,
    0.117], but independent confirmation seeds 10001-10600 give 0.050 [0.034, 0.071] (pooled 0.064). On seeds 1-400 the realized
    assignment ranks uniformly among the redraws on n_T and on covariate imbalance (two-sided 2.5% tails 0.058 and
    0.055), so the redraws match the design. Only the response statistic is over-dispersed on that seed set. Across all
    classes, Atkinson's mean rand null size in the campaign is 0.0475. If a later campaign flags Atkinson again, compare
    `assign_wt()` (sequential `compute_all_subject_data()` X, Bernoulli fallback on error) with `draw_ws_raw()`
    (`generate_permutations_atkinson_cpp()` on the final `private$X`): they are separate code paths. Scripts: `/tmp/claude-1000/-home-kapelner-workspace-EDI/5699b673-1928-4f23-ac8c-1c7fbb50d48e/scratchpad/` (`run_cells.R`, `diag.R`, `wcheck2.R`, `*.rds`).
  - The final campaign class report marks the Atkinson n = 200 `~1` randomization cell `ok`, consistent with the
    independent-seed size of 0.050 above. Closed the unconfirmed screen flag without a code or baseline change.

<a id="todo-108"></a>
<!-- pre-split-id: 1.0.6/254; 2026-11-25 -->

- [x] TODO-108 (added 2026-11-19, owner; from docs-claims audit finding `docs-claims-d1f53ee72`; CHANGES RESULTS):
  **`InferenceIncidNewcombeRiskDiff` p-value is the 1e-300 floor instead of 1 when delta sits on the interval boundary
  at every alpha.** With p_T = 1, p_C = 0 and delta = 1 the null is inside every Newcombe interval (the upper bound is
  capped at 1), but `compute_asymp_two_sided_pval(delta = 1)` returns 1e-300. The upper-boundary branch measures
  `ci[2] - delta`, which is exactly 0 at the floor, and `outside_at_floor = ... at_floor <= 0`
  (`R/EDI/R/inference_incidence_newcombe_univ.R` ~L197) counts that zero gap as outside. The doc (~L170) says the
  p-value is 1 in this case.
  - Fix: treat a zero gap as inside (`at_floor < 0` on the upper side, `at_floor > 0` on the lower side), and check the
    `inside_at_ceiling` test the same way. Remove the `skip()` in
    `R/dev_tests/testthat_bulk/test-newcombe-pval-boundary-estimate-equals-delta.R` and cite this TODO there.
  - Changes the p-value on boundary data: add a NEWS bullet under "Changes that alter results".
  - Done when: the un-skipped boundary test passes (p-value 1 at delta = 1 with p_T = 1, p_C = 0), the other Newcombe
    tests still pass, and NEWS notes the change.

<a id="todo-109"></a>
<!-- pre-split-id: 1.0.6/255; 2026-11-25 -->

- [x] TODO-109 (added 2026-11-19, owner; from docs-claims audit finding `docs-claims-dfa95cecb`): **KK g-computation
  failed fits are never marked non-estimable.** The docs (e.g. `InferenceIncidKKGCompRiskRatio`,
  `R/EDI/R/inference_incidence_KK_marginal.R` ~L315 and ~L419) say a working model that fails to converge, has no
  treatment-arm variation, or gives a zero all-control standardized risk is marked non-estimable via
  `is_nonestimable()`. In all three cases `shared()` (`R/EDI/R/inference_incidence_KK_gcomp_abstract.R` ~L550) calls
  `set_failed_fit_cache()`, which calls `gcomp_cache_failed_standardized_effects()` (`R/EDI/R/helper_gcomp.R`
  ~L114). That only writes NA effects and never calls `cache_nonestimable_estimate()`, so `cached_values$nonestimable`
  stays unset and `is_nonestimable()` returns FALSE. This affects every KK g-comp class (risk difference and risk
  ratio).
  - Fix: have the failed-fit path call `private$cache_nonestimable_estimate()` with a reason per failure mode (e.g.
    `gcomp_working_model_failed`, `gcomp_no_treatment_variation`, `gcomp_zero_control_risk`), keeping the NA estimate.
    Check that resampling replicates still count the failures as before.
  - Test: for each of the three failure modes, on each KK g-comp class, `compute_estimate()` is NA and
    `is_nonestimable()` is TRUE with the expected reason.
  - Done when: the new tests pass and the existing KK g-comp tests are unchanged.
  - **Merged 2026-11-20 (owner):** one item for every class that returns NA without flagging it non-estimable.
    Fix all of these together, with one shared helper or reason-naming convention, and remove each skip():
    - v1.0.7-TODO-114 (KK g-comp RD/RR): also an all-treated `DesignFixedBinaryMatch` design gives a finite
      estimate instead of non-estimable (`shared()` must check `w` variation / a missing treatment column); skip at
      `R/dev_tests/testthat_bulk/test-rand-bootstrap-and-kk-gcomp-fallback-branches-reference.R:179`.
    - v1.0.7-TODO-113 (`InferenceIncidWald` empty arm) is complete. Both empty-arm cases pass in
      `test-incid-wald-welch-ttest-dispatch-reference.R`.
    - v1.0.7-TODO-116 (`InferenceCountPoisson` weighted refit with non-finite beta_T); skip at
      `test-count-poisson-deferred-fit-weighted-refit-and-estimand-switch.R:100`.
    - v1.0.7-TODO-118 (`InferencePropBetaRegr` failed weighted refit, `inference_proportion_beta.R` ~L328); skip at
      `test-prop-beta-regr-deferred-fit-boundary-responses-and-weighted-refit.R:77`.
    - v1.0.7-TODO-119 (`InferencePropFractionalLogit` failed weighted refit, ~L216); skip at
      `test-fractional-logit-weighted-coefficient-reference.R:92`.
    The details of each stay in its own entry below. Done when all six are fixed and every skip() is gone.
  - 2026-11-29: the `InferenceOrdinalRidit` single-category case (NA estimate with `is_nonestimable()` FALSE) was fixed under v1.0.7-TODO-145 (reason `ordinal_single_category`).
  - Status 2026-12-03 (agent): all six done, with one shared mechanism and every skip() removed (R only).
    (a) G-computation (`gcomp_incid_fit_and_cache_effects()`, `R/EDI/R/helper_gcomp.R`, shared by the KK and non-KK
    incidence g-comp classes): the failure branch now calls `cache_nonestimable_estimate()` with the reason it
    already recorded (`gcomp_outcome_model_fit_unavailable`, `gcomp_standardized_effects_unavailable`,
    `gcomp_standard_error_unavailable`, `gcomp_standardized_effect_not_finite`). A design with a single arm stops
    first with `gcomp_no_treatment_variation` (v1.0.7-TODO-114). (b) Weighted refits
    (`run_isolated_weighted_refit()`, `R/EDI/R/inference_all_abstract.R`): a refit that returns a non-finite
    estimate is recorded in `last_weighted_refit` as non-estimable (stage `estimate`, reason
    `weighted_refit_estimate_not_finite`) when the class did not flag it itself. That covers v1.0.7-TODO-116,
    -118 and -119 at once, and every other class's weighted refit. Resampling counts NA replicates as before:
    the flag is extra information. Tests, with the skips removed and passing under `load_all(compile = FALSE)`:
    `test-rand-bootstrap-and-kk-gcomp-fallback-branches-reference.R` (62),
    `test-count-poisson-deferred-fit-weighted-refit-and-estimand-switch.R` (24),
    `test-prop-beta-regr-deferred-fit-boundary-responses-and-weighted-refit.R` (11),
    `test-fractional-logit-weighted-coefficient-reference.R` (79). All 118 test files matching
    gcomp / weighted-refit / nonestimable pass (2,331 expectations). One of them,
    `test-incidence-gcomp-risk-ratio-log-scale-bootstrap-and-jackknife-interval-formulas-reference.R`, errored
    before this change too (its bootstrap stubs lacked the newer `reimpute_missing_vals_each_resample` argument);
    the stubs now take `...`. NEWS entry added under Bug fixes.

<a id="todo-110"></a>
<!-- pre-split-id: 1.0.6/256; 2026-11-25 -->

- [x] TODO-110 (added 2026-11-19, found by the docs-claims test agent; finding `docs-claims-d38c37c85`): **`InferenceOrdinalPartialProportionalOddsRegr` docs misdescribe the last-resort bootstrap surrogate.**
  The roxygen of `compute_estimate_with_bootstrap_weights` (`R/EDI/R/inference_ordinal_partial_proportional_odds.R:97-101`) says that when every weighted backend fails the fallback is "a plain weighted binary-logistic surrogate fit ... that does not model the ordinal structure at all". `weighted_ordinal_bootstrap_surrogate_fit(method = "logistic")` (`R/EDI/R/globals.R:177-251`) actually fits a weighted `MASS::polr` proportional-odds model (`fit_type` "polr_logistic") and falls back to `lm.wfit`. The value returned is right; only the description is wrong.
  - Failing expectation: `expect_false(startsWith(sur$fit_type, "polr"))`, skipped at `R/dev_tests/testthat_bulk/test-partial-odds-backend-fallback-reference.R:145`.
  - Candidate fix (doc): say "weighted proportional-odds (polr) surrogate, falling back to weighted least squares", and change the test expectation to match.
  - Done when: fix it and remove the skip().
  - The help now describes both fallback fits. The re-enabled regression passed against a direct weighted `MASS::polr` fit, and the existing weighted least-squares fallback test passed.

<a id="todo-111"></a>
<!-- pre-split-id: 1.0.6/257; 2026-11-25 -->

- [x] TODO-111 (added 2026-11-19, found by the docs-claims test agent; finding `docs-claims-d7b766030`): **`InferenceOrdinalStereotypeLogitRegr` gives the wrong non-estimable reason when every covariate is dropped.**
  The docs (`R/EDI/R/inference_ordinal_stereotype_logit.R:872-874`) say a treatment-only fit (`~1` or all covariates dropped) is non-estimable with reason `stereotype_treatment_only_fit_not_identified`. `~1` does give it. With `~ xdup` (an exact copy of treatment, n = 120, 4 categories), 6 of 8 seeds give `stereotype_treatment_only_fit_at_loading_boundary`. In `generate_mod()` (about lines 584-624) the `length(attempt$fit$b) <= 1L` check only runs when the hardened refit returns a usable fit. When the treatment-only refit is rejected at a loading boundary, `attempt$fit` is NULL and the boundary reason wins.
  - Failing expectation: `expect_identical(...$cached_values$nonestimable_reason, "stereotype_treatment_only_fit_not_identified")`, skipped at `R/dev_tests/testthat_bulk/test-stereotype-logit-null-refit-history-independence.R:97`.
  - Candidate fix (code): when K >= 3 and the column-dropping ladder ends at treatment only, report `stereotype_treatment_only_fit_not_identified` whatever the boundary rejection says. Alternative (doc): name both reasons.
  - Done when: fix it and remove the skip().

<a id="todo-112"></a>
<!-- pre-split-id: 1.0.6/258; 2026-11-25 -->

- [x] TODO-112 (added 2026-11-19, found by the docs-claims test agent; finding `docs-claims-da2b1f69e`): **`InferenceOrdinalRidit`'s public bootstrap ignores `max_resample_attempts`.**
  The constructor docs (`R/EDI/R/inference_ordinal_ridit.R:106-109`) say a draw that loses an arm is redrawn up to `max_resample_attempts` times and is NA only after all attempts fail. Only the private `compute_fast_bootstrap_distr(B, n, y, dead, w)` (lines 299-330) uses the setting, and nothing on the public non-KK path calls it. The only caller is `inference_mixin_kk_passthrough.R:101`, with a different signature. With n = 10, 1 treated subject, B = 40 and seed 1, `approximate_bootstrap_distribution_beta_hat_T()` returns the identical vector with 14/40 NA for both `max_resample_attempts = 1L` and `50L`. That is about the no-redraw rate 0.9^10 ≈ 0.35.
  - Failing expectation: `expect_identical(sum(is.na(b50)), 0L)`, skipped at `R/dev_tests/testthat_bulk/test-ordinal-ridit-unweighted-scores-wald-and-fast-kernels-reference.R:179`.
  - Candidate fix (code): wire the redraw loop into the public non-KK bootstrap path, or delete the dead kernel and the parameter. Alternative (doc): say failed draws are NA and the parameter is unused.
  - Done when: fix it and remove the skip().

<a id="todo-113"></a>
<!-- pre-split-id: 1.0.6/259; 2026-11-25 -->

- [x] TODO-113 (merged into v1.0.7-TODO-109 on 2026-11-20. Added 2026-11-19, found by the docs-claims test agent; finding `docs-claims-d7661f482`): **`InferenceIncidWald` returns NA for an empty arm but never flags it non-estimable.**
  The docs (`R/EDI/R/inference_incid_wald.R:15`) say the class is non-estimable if either arm has zero subjects. With every subject treated, or every subject control, `compute_estimate()`, the CI and the p-value are NA as expected. But `is_nonestimable("estimate")` is FALSE and `get_nonestimable_reason()` is NULL. The cause is that `compute_incidence_wald_components()` (about lines 127-130) only sets `incidence_wald_se = NA` and never calls `cache_nonestimable_estimate()`.
  - Failing expectation: `expect_true(inf$is_nonestimable("estimate"))`, skipped at `R/dev_tests/testthat_bulk/test-incid-wald-welch-ttest-dispatch-reference.R:118`.
  - Candidate fix (code): in the empty-arm branch, call `private$cache_nonestimable_estimate("incidence_wald_empty_arm")`. Alternative (doc): say "returns NA" rather than "non-estimable".
  - Done when: fix it and remove the skip().

<a id="todo-114"></a>
<!-- pre-split-id: 1.0.6/260; 2026-11-25 -->

- [x] TODO-114 (merged into v1.0.7-TODO-109 on 2026-11-20; fix it there. Added 2026-11-19, found by the docs-claims test agent; finding `docs-claims-dcb561000`): **KK g-computation incidence classes do not flag a failed fit or a missing treatment arm as non-estimable.**
  The docs of `InferenceIncidKKGCompRiskDiff` (`R/EDI/R/inference_incidence_KK_marginal.R:313-316`) say a working model that fails to converge, or a design with no treatment-arm variation, marks the estimate non-estimable via `is_nonestimable()`. `InferenceIncidKKGCompRiskRatio` makes the same promise at `:417`. Two things go wrong for both classes:
  - Failed fit: with `fit_logistic_with_sandwich` injected to return NULL, the estimate is NA but `is_nonestimable("estimate")` is FALSE and the reason is NULL. `set_failed_fit_cache()` (`R/EDI/R/inference_incidence_KK_gcomp_abstract.R:338`, called at :551) writes NA effects and never calls `cache_nonestimable_estimate()`.
  - All subjects treated (`DesignFixedBinaryMatch`, n = 20, seed 3): the estimate is finite (RD -0.163, RR 0.658) and not flagged. The design matrix has no treatment column, but the class still standardizes over the remaining columns.
  - Failing expectations: `expect_true(inf$is_nonestimable("estimate"))`, `expect_false(is.null(inf$get_nonestimable_reason()))`, and `expect_true(is.na(est))` for the all-treated design. One skip at `R/dev_tests/testthat_bulk/test-rand-bootstrap-and-kk-gcomp-fallback-branches-reference.R:179` covers the whole block.
  - Candidate fix (code): `set_failed_fit_cache()` calls `private$cache_nonestimable_estimate(<reason>)`, and `shared()` marks the estimate non-estimable when `w` has no variation or the treatment column is missing from the fit.
  - Done when: fix it and remove the skip().
  - Status 2026-12-03 (agent): done under v1.0.7-TODO-109 (see its status); skip() removed and the test passes.

<a id="todo-115"></a>
<!-- pre-split-id: 1.0.6/261; 2026-11-25 -->

- [x] TODO-115 (added 2026-11-19, found by the docs-claims test agent; finding `docs-claims-d3906c9d4`): **`InferenceSuite` fills `ci_method` even when `compute_conf_intervals = FALSE`.**
  The `compute_conf_intervals` param doc (`R/EDI/R/inference_suite.R:4956`) says ci_a, ci_b and ci_method "stay present but always NA in results_table". ci_a and ci_b are NA, but ci_method is "wald" or "rand" on every row. `run_all_inference_one_class()` back-fills it (`R/EDI/R/inference_suite.R:1843`, `if (is.na(row$ci_method)) row$ci_method = method`).
  - Failing expectation: `expect_true(all(is.na(tbl$ci_method)))`, skipped at `R/dev_tests/testthat_bulk/test-run-all-inference-build-display-table-sorting-column-selection-and-ci-method-column-dropping-reference.R:89`.
  - Candidate fix: code (skip the back-fill when `compute_conf_intervals = FALSE`), or doc (say ci_method keeps the method label while ci_a and ci_b are NA).
  - Done when: fix it and remove the skip().
  - The re-enabled regression confirms that all three CI fields are `NA` with intervals disabled, and an enabled
    Wald run reports its method and finite bounds.

<a id="todo-116"></a>
<!-- pre-split-id: 1.0.6/262; 2026-11-25 -->

- [x] TODO-116 (merged into v1.0.7-TODO-109 on 2026-11-20; fix it there. Added 2026-11-19, found by the docs-claims test agent; finding `docs-claims-dccc6a08a`): **`InferenceCountPoisson` weighted refit with a non-finite treatment coefficient is not cached as non-estimable.**
  The method docs of `compute_estimate_with_bootstrap_weights` (`R/EDI/R/inference_count_poisson.R:456`) say a hardened weighted fit with a non-finite treatment coefficient "is cached as nonestimable and returns NA". With `fast_poisson_regression_weighted_cpp` mocked to return `b[2] = NA`, the estimate and `last_weighted_refit$s_beta_hat_T` are NA, but `last_weighted_refit$nonestimable` is FALSE and no reason is recorded. The code (about lines 461-512) sets the values to NA and never calls `cache_nonestimable_estimate()`.
  - Failing expectation: `expect_true(f$p$last_weighted_refit$nonestimable)`, skipped at `R/dev_tests/testthat_bulk/test-count-poisson-deferred-fit-weighted-refit-and-estimand-switch.R:100`.
  - Candidate fix (code): call `private$cache_nonestimable_estimate(<reason>)` on that path. Alternative (doc): say it returns NA with an NA SE.
  - Done when: fix it and remove the skip().
  - Status 2026-12-03 (agent): done under v1.0.7-TODO-109 (see its status); skip() removed and the test passes.

<a id="todo-117"></a>
<!-- pre-split-id: 1.0.6/263; 2026-11-25 -->

- [x] TODO-117 (added 2026-11-19, found by the docs-claims test agent; finding `docs-claims-d78c189b0`): **`InferenceOrdinalKKGLMM(use_rcpp = FALSE)` never fits: `glmmTMB::cumulative` does not exist.**
  The docs (`R/EDI/R/inference_ordinal_KK_combined.R:349`) say `use_rcpp = FALSE` fits via glmmTMB Laplace. `private$glmm_family()` (`:550`) calls `glmmTMB::cumulative(link = "logit")`, which the installed glmmTMB 1.1.14 does not export. Every fit prints "GLMM FIT ERROR: 'cumulative' is not an exported object from 'namespace:glmmTMB'", and the estimate is always NA. The documented `supports_likelihood_tests()` = FALSE part does hold.
  - Failing expectation: `expect_true(is.finite(est))`, skipped at `R/dev_tests/testthat_bulk/test-ordinal-kk-glmm-deferred-fit-wald-likelihood-tests-and-polish.R:106`.
  - Candidate fix (code): fit the `use_rcpp = FALSE` path with `ordinal::clmm`, as the weighted helper already does. Alternative (doc): say the path is unavailable, and refuse `use_rcpp = FALSE` at construction.
  - Done when: fix it and remove the skip().

<a id="todo-118"></a>
<!-- pre-split-id: 1.0.6/264; 2026-11-25 -->

- [x] TODO-118 (merged into v1.0.7-TODO-109 on 2026-11-20; fix it there. Added 2026-11-19, found by the docs-claims test agent; finding `docs-claims-d3a8c4d21`): **`InferencePropBetaRegr` weighted refit that fails is not cached as non-estimable.**
  The docs (`R/EDI/R/inference_proportion_beta.R:246-252`) say a hardened but still unreasonable weighted fit "is cached as nonestimable". With `fast_beta_regression_weighted_cpp` returning NaN coefficients and `stats::lm.wfit` failing, the refit returns NA, but `weighted_refit_is_nonestimable()` is FALSE and `last_weighted_refit$nonestimable_reason` is NULL. The failure branch (`:328-333`) only writes NA to `cached_values`, and `fit_ok` checks only finiteness, so there is no unreasonable-fit check at all.
  - Failing expectation: `expect_true(p$weighted_refit_is_nonestimable())`, skipped at `R/dev_tests/testthat_bulk/test-prop-beta-regr-deferred-fit-boundary-responses-and-weighted-refit.R:77`.
  - Candidate fix (code): call `private$cache_nonestimable_estimate("weighted_refit_failed")` in that branch. Alternative (doc): say NA is returned and nothing is marked.
  - Done when: fix it and remove the skip().
  - Status 2026-12-03 (agent): done under v1.0.7-TODO-109 (see its status); skip() removed and the test passes.

<a id="todo-119"></a>
<!-- pre-split-id: 1.0.6/265; 2026-11-25 -->

- [x] TODO-119 (merged into v1.0.7-TODO-109 on 2026-11-20; fix it there. Added 2026-11-19, found by the docs-claims test agent; finding `docs-claims-d412caeef`): **`InferencePropFractionalLogit` weighted refit that fails is not cached as non-estimable.**
  The docs (`R/EDI/R/inference_proportion_fractional_logit.R:180`) make the same promise as v1.0.7-TODO-118. With `fast_logistic_regression_weighted_cpp` mocked to return a NaN treatment coefficient, the refit returns NA for both `harden = FALSE` and `harden = TRUE`, but `weighted_refit_is_nonestimable()` is FALSE and the reason is NULL. The branch at `:216-220` never caches non-estimable.
  - Failing expectation: `expect_true(all(flagged))`, skipped at `R/dev_tests/testthat_bulk/test-fractional-logit-weighted-coefficient-reference.R:92`.
  - Candidate fix (code): the same one-line fix as v1.0.7-TODO-118. Alternative (doc).
  - Done when: fix it and remove the skip().
  - Status 2026-12-03 (agent): done under v1.0.7-TODO-109 (see its status); skip() removed and the test passes.

<a id="todo-120"></a>
<!-- pre-split-id: 1.0.6/266; 2026-11-25 -->

- [x] TODO-120 (added 2026-11-19, found by the docs-claims test agent; finding `docs-claims-d55fb24f7`): **`InferencePropGCompMeanDiff` public bootstrap ignores its screening arguments.**
  The docs (`R/EDI/R/inference_proportion_gcomp.R:261`, wrappers at `:268` and `:300`) say the screening arguments of `compute_bootstrap_two_sided_pval()` and `compute_bootstrap_confidence_interval()` reach the bootstrap-sample screen and are restored afterwards. The wrappers set `private$bootstrap_screening_control`, but the generic (`inference_all_abstract_non_param_boot.R:769` for the p-value, `:978` for the CI) calls `approximate_bootstrap_distribution_beta_hat_T(B, show_progress)`. That method overwrites the control with its own defaults (`inference_proportion_gcomp.R:353-359`). With n = 40 (20 per arm) and `min_group_n = n`, no resample can pass, yet the CI is finite, (0.111, 0.174), and the p-value is 0.105. Calling `approximate_bootstrap_distribution_beta_hat_T(min_group_n = n)` directly gives all-NA replicates, as expected. The restore part works.
  - Failing expectations: `expect_true(all(is.na(ci)))` and `expect_true(is.na(pval))`, skipped at `R/dev_tests/testthat_bulk/test-proportion-gcomp-bootstrap-sample-screening-contract.R:109`.
  - Candidate fix (code): give `approximate_bootstrap_distribution_beta_hat_T`'s screening args a NULL default and override the control only when they are supplied, or have the wrappers pass them through.
  - Done when: fix it and remove the skip().

<a id="todo-121"></a>
<!-- pre-split-id: 1.0.6/268; 2026-11-25 -->

- [x] TODO-121 (added 2026-11-20, agent; found fixing the bulk CI run 44616748908): **`InferenceContinRobustRegr`
  with `use_rcpp = FALSE` and the default `method = "MM"` returns a silent NA on an exact fit.** On a noise-free
  y = 3 + 2w (n = 40, one covariate x1 unrelated to y) `MASS::rlm(method = "MM")` errors ("incompatible dimensions",
  from its S-estimate start), `fit_rlm_model()` returns NULL, and `set_failed_fit_cache()`
  (`inference_continuous_robust_regr.R` ~L265) caches NA for the estimate with no nonestimable reason and no warning.
  `method = "M"` and the Rcpp backend both give 2 and `model_standard_error_unavailable` (the SE floor). Fix: record a
  nonestimable reason (and the usual warning) when every fit attempt fails, or fall back to an M start. The bulk test
  `test-continuous-robust-regr-se-floor-nonestimable-guard-reference.R` uses `method = "M"` for the rlm backend until
  then.

<a id="todo-122"></a>
<!-- pre-split-id: 1.0.6/270; 2026-11-25 -->

- [x] TODO-122 (added 2026-11-20, coordinator; from the v1.1.0-TODO-218 verification): **Permuted-block jackknife with
  few units per stratum is oversized.** Since 72ea20ba (v1.0.6-TODO-165 (3)) `DesignSeqOneByOneRandomBlockSize`
  resolves the automatic jackknife unit to "permuted_block", like SPBR. With few permuted blocks per stratum the
  jackknife-Wald test is too liberal: InferenceCountPoisson, RandomBlockSize, prob_T 0.2, n = 200, `~1` has size
  0.082 [0.066, 0.101] (16-20 deletion units, 3-4 in the smallest stratum), against 0.055 with the
  "observation_within_block" unit; SPBR is about 0.061 pooled over 3000 reps.
  - Decided 2026-11-20 (owner): option (a), switch to "observation_within_block" below ~5 blocks per stratum; see [DECISION-v1.0.6-TODO-270a](COMPLETED_DECISIONS.md#DECISION-v1.0.6-TODO-270a).
  Fix: in `resolve_jackknife_unit("auto")` (`inference_all_abstract_non_param_boot.R`), when any stratum has fewer than
  about 5 permuted-block units, use "observation_within_block" (delete one subject within its stratum, Wolter 2007
  Sec. 4.5) instead. Shared code, so it affects every
  class that uses the automatic unit. Done when: the threshold is a named constant, documented in the jackknife docs
  and NEWS ("Changes that alter results"), tested, and the RBS / SPBR cells above are nominal within MC error.
  Status 2026-11-20 (agent, uncommitted; R only, no build). Implemented: `resolve_jackknife_unit("auto")`
  (`inference_all_abstract_non_param_boot.R`) on SPBR and RandomBlockSize builds the permuted-block layout and returns
  "observation_within_block" when any stratum has fewer than `EDI_JACKKNIFE_MIN_PERMUTED_BLOCKS_PER_STRATUM` (5L, next
  to `EDI_JACKKNIFE_MIN_DELETION_UNITS` in `inference_all_abstract_jackknife.R`) units; explicit units unchanged. Also:
  RandomBlockSize without `strata_cols` can now reach that unit, and its `get_block_ids()` errors ("'length.out' must
  be of length 1"), so `jackknife_stratified_layout()` puts all subjects in one stratum there (was a silent fall-back
  to the plain "observation" unit with the normal reference). Cache keys are the resolved unit already
  (`jackknife_cache_key()`); InferenceCountPoisson's `use_within_block_jackknife_fallback()` needs "block", so it does
  not fire on these designs (tested). Docs: InferenceJackknife, SPBR, RandomBlockSize, InferenceCountPoisson roxygen
  + hand-edited Rd (checkRd clean apart from old non-ASCII notes), REFERENCES.md, NEWS. Tests: new
  testthat_bulk/test-jackknife-auto-unit-few-permuted-blocks-per-stratum-deletes-subjects.R (52 pass; 4 vs 5 blocks
  on SPBR and RBS, partial-block stratum, random sizes, no strata, Poisson); two SPBR layout tests in
  test-jackknife-stratified-units-spbr-and-fixed-blocking.R now ask for unit = "permuted_block" explicitly (their
  fixture has 2-3 blocks per stratum). Related jackknife tests and the call-graph acceptance test pass.
  Size (null, n = 200, prob_T 0.2, ~1, calibration DGP/seeds; 95% Clopper-Pearson):
  Poisson RBS reps 1-1500: class 0.050 [0.040, 0.062]; jackknife-Wald auto 0.051 [0.040, 0.063], explicit
  permuted_block 0.060 [0.049, 0.073]; switch fired in 95% of reps (smallest stratum 2-6 blocks); CI coverage 0.949.
  Poisson SPBR reps 1001-2000: 0.062 [0.048, 0.079], unchanged (smallest stratum 6-10 blocks, switch never fires;
  with reps 1-1000 at 0.063 the 2000-rep pool is ~0.062 [0.052, 0.074]); obs_within_block there 0.055 [0.042, 0.071].
  OLS (InferenceContinOLS) RBS reps 1-1000: jackknife-Wald auto 0.034 [0.024, 0.047] (permuted_block 0.044
  [0.032, 0.059]); CI coverage 0.966, so slightly conservative, not broken. Note: with the v1.0.6-TODO-165 (6) t
  reference already in, the permuted-block size on the RBS cell is 0.060, not the 0.082 measured before it.
  - Decided 2026-12-11 (owner): Restore the five-block threshold after the intervening increase to ten.
    The Poisson treatment-only SPBR automatic jackknife-Wald cell at n = 200 and prob_T = 0.2
    has an interim 0.08 size ceiling.
    See [DECISION-v1.0.6-TODO-270](COMPLETED_DECISIONS.md#DECISION-v1.0.6-TODO-270).
  - Verified with 79 focused test assertions and a treatment-only Poisson null grid at n = 100, 160, 200, 240,
    320, prob_T = 0.2 and 0.5, with 300 replicates per cell. The sufficient-statistics calculation matched
    all three public jackknife-Wald p-values on two EDI assignments per cell. At prob_T = 0.2, the automatic
    unit used permuted blocks on 0/300, 298/300, 299/300, 300/300 and 300/300 draws, respectively.
    Independent 2,000-draw runs put n = 200 size at 0.0545 (109/2,000, 95% CI 0.045–0.065) versus
    0.0515 for within-block deletion. The n = 320 screening result of 26/300 cleared on confirmation
    (88/2,000, 95% CI 0.035–0.054). The interim allowance applies only to the historical n = 200 cell.
    Reproduce with `R/dev_tests/calibration/probe_spbr_jackknife_grid.R` and its `confirm` argument.

<a id="todo-123"></a>
<!-- pre-split-id: 1.0.6/283; 2026-11-25 -->

- [x] TODO-123 (added 2026-11-20, coordinator; found by the v1.0.6-TODO-134 agent; needs a wheel rebuild): **Python
  `fast_beta_regression` returns `neg_loglik = nan`.** Same pattern as v1.0.6-TODO-134: the binding reads
  `ModelResult.neg_ll`, which `R/EDI/src/fast_beta_regression.cpp` never sets (R computes `$neg_loglik` separately).
  `python/tests/test_fast_beta_regression.py` documents it as "not a binding bug"; fix the binding (or set `neg_ll` in
  the kernel), pin the value against R, and drop that note.

<a id="todo-124"></a>
<!-- pre-split-id: 1.0.6/321; 2026-11-25 -->

- [x] TODO-124 (added 2026-11-20, coordinator; found by the v1.0.6-TODO-156 agent): **Cumulative-link ordinal warm start
  is overwritten.** In the four cumulative-link classes (PropOdds, OrderedProbit, Cauchit, Cloglog),
  `standard_model_cache_shared()` replaces the full warm start that `generate_mod()` just stored with
  `b = c(0, beta_T)` and no information matrix, so later refits (bootstrap, randomization, CI inversion) never get a
  full-length warm start. Check whether this costs iterations or changes any refit's optimum, and keep the full start.
  - Done 2026-11-27 (agent). Measured on two n = 150, 4-level, two-covariate data sets (HEAD vs fix, same seeds,
    fitter calls and `num_iter` counted): bootstrap CI (B = 200) needs 26% fewer solver iterations for PropOdds, 13-17%
    for OrderedProbit, 4-6% for Cauchit and Cloglog; randomization p-values, the LR CI and the LR parametric bootstrap
    change by 0-2% (their refits already got starts elsewhere) and their outputs are identical or differ by < 2e-6.
    No refit reached a different optimum: per-draw bootstrap estimates differ by at most 0.007, which is the solvers'
    default `tol = 1e-6` stopping noise (against a `tol = 1e-12` reference, cold and warm starts both miss by medians
    4e-5 to 3e-4 and maxima 6e-4 to 5e-3). Fix: `ordinal_cumlink_generate_mod()` (`R/inference_ordinal_ordered_probit.R`)
    now returns `params` and `fisher_information`, so the shared cache stores the full start. Keeping it naively broke
    separated data: on the quasi-separated n = 32 migration fixture the null refits warm-started from the diverged full
    fit stopped at neg_loglik 387 (probit, cloglog) or NaN (logit) against about 24 cold, and the PropOdds LR bootstrap
    p-value turned NA. New `ordinal_cumlink_start_on_boundary()` withholds a start when a subject's cumulative
    probability at a cutpoint bounding its observed category is within 1e-10 of 0 or 1; those fits keep the old
    (unusable) start and cold-start as before. Cauchit's heavy tails practically never cross that bound, and its null
    refits recovered from the boundary start anyway. Test: `tests/testthat/test-ordinal-cumlink-full-warm-start-kept.R`.

<a id="todo-125"></a>
<!-- pre-split-id: 1.0.6/322; 2026-11-25 -->

- [x] TODO-125 (added 2026-11-20, coordinator; found by the v1.0.6-TODO-117 / v1.0.6-TODO-118 agent): **ZINB with a large-scale
  zero-inflation covariate, and the unprobed users of the new convergence rule.** (1) ZINB with a covariate at x 1000 in
  the zero-inflation design gives -0.042 vs pscl -0.2125 (0 at + 1e5) on `colon`: the zero part saturates, its Hessian
  block is 0, so the new Newton-decrement rule cannot finish the fit and the old verdict stands. (2) ZIP / hurdle, ZOIB,
  the GLMMs, Weibull frailty and CLMM share the patched wrapper in `_helper_functions_core.h` but were not re-probed
  (hurdle NegBin cannot be kernel-swapped alone); probe them on raw / x 1000 / + 1e5 designs after the owner build.
  (3) Poisson and probit L-BFGS on raw `colon` still report not converged at the default 100-iteration cap.
  (4) (coordinator 2026-11-21, from the beta/ZINB reference-check agent) ZINB on raw `colon` (Xzi = intercept,
  treatment, age) reports converged under the patched kernels but stops at negLL 1252.196; pscl and the same kernel on
  `scale()`d X reach 1250.054. Its treatment coefficient (-0.2111 vs pscl -0.2126) is close only by luck. The reference
  check in `test-count-probit-kernels-scale-aware-convergence-colon.R` uses tolerance 3e-3; tighten it once this is fixed.
  - Status 2026-12-03 (agent): re-probed `fast_zinb_cpp` on the owner's 20:03 build (colon without `nodes`;
    Xzi = intercept, treatment, age). It is still wrong, and it is a **false `converged = TRUE`** in every bad case:

    | X | EDI treat | EDI nll | pscl treat | pscl nll |
    |---|---|---|---|---|
    | raw | -0.21106 | 1252.196 | -0.21258 | 1250.054 |
    | scaled | -0.21252 | 1250.054 | -0.21252 | 1250.054 |
    | age x 1000 | -0.04210 | 1258.793 | -0.21253 | 1250.054 |
    | age + 1e5 | -0.00000 | 1268.146 | -0.21782 | 1252.031 |

    Only the `scale()`d design reaches the MLE. An R-side standardization like v1.0.7-TODO-53's would fix x1000 and
    + 1e5 for the classes (beta_T is invariant when both parts carry an intercept), but not raw, which no
    reasonable threshold flags. The real fix is in the kernel: in-kernel column scaling as in
    `make_weibull_column_scaling()`, plus a stopping rule that does not accept a point 2-18 nll units short.
    Items (2) and (3) were not probed in this pass.
  - Local validation 2026-12-12 with the existing 18:52 native library (SHA-256 prefix `718c9da6`). The
    `test-count-probit-kernels-scale-aware-convergence-colon.R` suite passed. Targeted likelihood checks found:
    - ZINB on the same colon fixture remains 2.142, 8.739 and 18.092 negative log-likelihood units above the
      standardized `pscl::zeroinfl` reference on raw, age x 1000 and age + 1e5, respectively. Raw and shifted age
      still report convergence. The x 1000 fit now reports nonconvergence. The fully standardized EDI fit agrees
      with the reference.
    - ZIP and hurdle Poisson agreed with `pscl` across all four designs (absolute treatment differences below
      6e-6 and likelihood differences below 2e-6 after matching likelihood constants). Hurdle NegBin's truncated count
      fit had the same likelihood on all four designs. Its binary hurdle part reported convergence with excess negative
      log-likelihood of 2.496 (age x 1000) and 1.085 (age + 1e5), measured against a standardized binomial `glm.fit`.
    - On raw colon, default L-BFGS hit 100 iterations for both Poisson and probit. With a cap of 1000 they converged
      in 159 and 147 iterations, respectively. Relative to the standardized GLM reference, the treatment errors
      fell from 8.6e-6 to 5.2e-10 (Poisson) and from 0.0111 to 2.1e-5 (probit). The probit probe predates the
      newer working-tree C++ edits.
    - A seeded synthetic check (seed 301, 40 groups of four; treatment plus one covariate) compared raw, standardized,
      x 1000 and +1e5 designs with identical responses and group IDs. ZOIB and logistic GLMM converged across
      variants with negative log-likelihood differences below 4e-5. Poisson GLMM reported convergence on both
      stressed designs, about 0.270 above its standardized fit. Hurdle Poisson GLMM, ordinal GLMM, CLMM and
      normal Weibull frailty all reported nonconvergence on both stressed designs. Their largest excess negative
      log-likelihoods versus standardized inputs were 98.74, 8.76, 8.37 and 4.14, respectively. On standardized
      inputs, the logistic and Poisson GLMM, ordinal GLMM and CLMM, and Weibull frailty treatment coefficients
      agreed within 6e-5 with `lme4`, `ordinal`, and independent integration, respectively.
    - The native ZINB patch fits on rescaled count and inflation designs, applies a stricter convergence check
      on that basis, and maps coefficients, derivatives and covariance back to the caller's scale. The expanded
      colon reference test checks likelihood, convergence, covariance and an original-scale constrained warm start.
      A targeted `EDI_UNITY=0` compile passed all 28 ZINB assertions in that reference test and the existing
      Poisson-limit, zero-inflation-boundary, singular information and warm-start tests. When only the inflation
      design was stressed, both variants converged at negative log-likelihood 1250.054, matching `pscl`.
      The portable C++ mode passed a syntax check.
  - Follow-up on the 21:21 installed native library, 2026-12-12.
    - **Hurdle negative binomial.** Holding the count design standardized and changing only the binary hurdle
      design reproduces excess NLL of 2.4964 at age x 1000 and 1.0849 at age + 1e5. Both fits report convergence.
      Evaluating the score in standardized coordinates gives norms of 24.31 and 15.71, with positive-definite
      information and squared Newton decrements of 4.82 and 2.13. These are premature logistic L-BFGS stops.
      Standardizing only that design, choosing Newton for the kernel, or fitting the same binary design by
      IRLS recovered the standardized `glm.fit` likelihood within 2e-10 NLL. A 1,000-iteration cap alone
      also allowed inferior logistic L-BFGS fits. For closure, scale the binary block inside the native fit,
      map its coefficients, information and variances back, and assert the binary likelihood separately
      from the truncated-count likelihood.
      The 2026-12-13 patch implements this in the common native hurdle fitter and uses the mapped
      covariance in the R coefficient summary. The colon regression checks likelihood, covariance,
      original-scale warm information, and invariance of the truncated-count fit. Verified on the owner's
      2026-12-13 rebuild. All 23 assertions in the new hurdle regression passed. Both binary NLLs agree
      with `glm.fit` within 1.3e-11, and the installed R summary reports the standard errors from the
      mapped covariance. The existing `pscl`, Poisson-limit, unusable-design, warm-start and score-information
      tests also passed.
    - **Poisson GLMM.** The 60-node objective in the seed-301 four-row-group fixture has two local minima.
      The stressed cold fits land near log sigma -0.2593, NLL 296.5879. Profiling the standardized design
      with log sigma fixed finds a rise to 296.6393 at -0.235 and a lower minimum at -0.1433, NLL 296.3181.
      Independent 60-node quadrature gives the same objectives on the original and standardized designs,
      and a warm start mapped from the standardized solution recovers the lower value on both stressed
      designs. Tightening tolerance and raising the iteration cap did not move either cold fit to the better
      basin. Raw Newton recovered the lower minimum for x 1000 and stayed in the worse basin for +1e5.
    - The Poisson scale problem also affects pairs. At seeds 301–305 (80 pairs, generating random-intercept SD
      0.7, one treated subject per pair), seed 301 +1e5 reported nonconvergence and missed by 0.5222 NLL.
      Both stressed fits at seed 305 reported convergence and missed by 0.7604–0.7605 NLL. For closure,
      condition the design before start generation and multistart fitting, preserve the caller's parameter
      basis, and check the fixed-rule likelihood and fitted log sigma on the pair fixture.
    - Independent integration on the four-row-group fixture gives 296.5308 at the `lme4` reference,
      296.5789 at the better standardized 60-node fit, and about 296.7066 at the worse stressed fit.
      The standardized 320-node fit agrees with the integral (296.5308). The larger-group quadrature
      error belongs to [TODO-177](#todo-177). The scale-dependent basin selection also needs its own check on pairs.
  - Closed 2026-12-13. The native Poisson GLMM conditions badly scaled columns before generating cold starts
    and optimizing. It maps caller warm starts, fixed coefficients, information and covariance between the
    fitting and original bases and retains the existing quadrature rule. A targeted `EDI_UNITY=0` compile passed
    all 19 assertions in the independent 60-node paired regression and the existing reference, derivative and
    input-guard tests. All ten stressed fits across seeds 301–305 converged and agreed with their standardized
    fits within 7.2e-12 NLL. The weighted fixed-slope warm fit and estimate-only checks passed, and portable
    C++ mode passed a syntax check. On the installed build, raw Poisson and probit still report the 100-iteration
    cap correctly and converge with a larger cap. Larger-group quadrature remains tracked in TODO-177.

<a id="todo-126"></a>
<!-- pre-split-id: 1.0.6/325; 2026-11-25 -->

- [x] TODO-126 (added 2026-11-21, agent, owner request; found by the issue #66 review): **`R CMD check` hangs in
  "checking examples" on Windows.** Both Windows legs hit the 240-min job timeout on f49c200b (run 44636521403), and
  Windows devel again on 8d8c5f78 (run 44749244495). In the job logs (135956486361, 136332700594) `EDI-Ex.Rout` stays
  at 0 bytes after `* checking examples ...` starts, and the Rterm processes use about 1 min of CPU in 3+ hours: blocked
  (a deadlock or wait), not slow. Windows still finished in 56-90 min on e16dd7ae, so the cause is in the 18 commits of
  e16dd7ae..f49c200b. Candidate, not bisected: 91b4d62f changed the `InferenceSuite` `\donttest` example to
  `run_all_inference(methods = c("wald", "rand"), r = 99)` (compare the earlier Windows `\donttest{}` hang,
  release_v1_0_0.md:541); other R changes in the window are 72ea20ba, 5bdb9dfb and f4f0c7aa. (1) Make the next hang name
  its example: the Windows `EDI-Ex.Rout` is locked and empty, so have the check leg write each example's name to stderr
  (or run the examples with unbuffered output) and add a step timeout well under 240 min. (2) Bisect the window on a
  Windows leg and fix the example or the code it reaches (look first at parallel / fork / daemon paths, which differ on
  Windows). Done when both Windows legs finish `R CMD check` in under ~90 min again. Costs ~3 h of runner time per
  Windows leg per push until fixed.
  - Status 2026-12-03 (agent): the "Done when" holds. The last three completed `R-CMD-check.yaml` runs on `main` each
    finished both Windows legs well under 90 min: 45403920576 (2026-11-24: release 54 min, devel 69 min),
    45494251501 (2026-11-24: 67 / 66 min) and 46146743269 (2026-11-28: 66 / 68 min). The hang was never bisected; it
    stopped somewhere between 8d8c5f78 and the 2026-11-24 runs. Item (1) (naming the hanging example) was not
    done. If the hang returns, reopen with that step first.

<a id="todo-127"></a>
<!-- pre-split-id: 1.0.6/329; 2026-11-25 -->

- [x] TODO-127 (added 2026-11-21, agent, owner request; audit decision `code-duplication-db5595975`; low priority):
  **The unweighted log- and identity-binomial kernels ignore `warm_start_weights`.** `fit_constrained_binomial_cpp_impl`
  (`R/EDI/src/fast_log_binomial_regression.cpp:520-810`) never reads the argument and doesn't check its length; the
  weighted implementation uses it (L857-873) and the roxygen promises "initial working weights". Fitted values don't
  change and no R class passes it. Fix: port the weighted path's iteration-0 block and length check, or document the
  argument as unused and add the length check. Test: a wrong-length vector errors. [C++]
  - Status 2026-12-03 (agent): took the second option (document as unused, add the length check). In
    `fit_constrained_binomial()` (`R/EDI/src/fast_log_binomial_regression.cpp`), a wrong-length
    `warm_start_weights` now throws on the unweighted path too, and the values are still used only by the weighted
    fit. The four unweighted `@param warm_start_weights` lines and their Rd say "Ignored by this unweighted fit
    ...". New test `R/dev_tests/testthat_bulk/test-constrained-binomial-unweighted-warm-start-weights-length-checked.R`:
    6 pass with the kernel swap, and it skips on the installed binary. Needs the owner build (same file as
    v1.0.7-TODO-4), then rerun the test without skips. NEWS entry added.
  - Verified 2026-12-06: The four regenerated help pages document how the unweighted fit handles the argument.
    All six wrong-length regression assertions passed against the rebuilt EDI.

<a id="todo-128"></a>
<!-- pre-split-id: 1.0.6/330; 2026-11-25 -->

- [x] TODO-128 (added 2026-11-21, agent, owner request; mechanical findings `rd-m2fa7c1c1`, `rd-m362b49ad`,
  `rd-m3ca40610`, `rd-m6949d76a`, `rd-m77d445ee`, `rd-m7f2798f2`, `rd-m8e01cb35`, `rd-m8e01cb35-2`, `rd-m9706d359`,
  `rd-ma957805a`, `rd-maa4ffcbb`, `rd-maa4ffcbb-2`, `rd-mafc40b7d`, `rd-meda604bf`, `rd-mff4a0118`): **The
  `InferenceCountZeroInflatedPoisson`, `...ZeroInflatedNegBin`, `...HurdlePoisson`, `...HurdleNegBin` and
  `InferenceIncidGCompRiskRatio` examples emit separation or boundary warnings**, also on the published reference
  pages. Choose n, data or a seed so the zero / hurdle part isn't separated on any of the rd audit's 5 seeds, keeping
  each example under 4 s. Done when the rd audit's example check is clean for these classes.

<a id="todo-129"></a>
<!-- pre-split-id: 1.0.6/334; 2026-11-25 -->

- [x] TODO-129 (added 2026-11-21, agent, owner request; audit decision `docs-claims-d70b0515c`, claim 2): **Test
  `InferenceRandCustom`'s parallel-path contract.** The docs (`R/EDI/R/inference_rand_custom.R:84-86`) say a C++
  source string works on parallel paths while an external pointer or pre-compiled Rcpp function is valid in the main
  process only. No test checks either half, and both worker-count invariance helpers skip this class. Test: with a
  source-string statistic, `compute_rand_two_sided_pval()` under `set.seed()` is identical for `num_cores = 1` and
  `2`; with an external pointer or pre-compiled function, pin whatever the parallel path does (clear error or
  main-process fallback), and fix the docs if it differs. Test only.
  Verified with the compiled fixtures at one and two configured cores. All three forms give identical seeded
  p-values across core settings. Process-ID checks confirm that the observed statistic and reference draws run in
  the calling R process. The help now describes this behavior for ordinary matrix-based draws.

### Docs-scenario findings, run 44883784401, 2026-11-21
The docs-scenario audit (run 44883784401, merged as PR #78) followed the inference-suite, save-load,
simulation-framework, observational, incidence, count, ordinal and proportion articles and help pages against installed
1.0.4. Findings and repros: `metadata/audits/docs_scenario_findings/2026-11-21-run44883784401.md`; "Repro:
<area> F<k>" below names the block in that file. Each was re-checked on HEAD (779dc92c..6ed95ff3) on 2026-11-21 by
reading the code, most also by a small repro under `load_all(compile = FALSE)`. Findings an existing entry covers are
cited there: observational f1 (v1.0.6-TODO-185), incidence f7 (v1.0.7-TODO-76). Fixed or invalid ones are in
`metadata/audits/DISMISSED_DECISIONS.md` (observational f5-f8, fixed in ba1c3988; incidence f4, fixed in
ca01dd4b under v1.0.6-TODO-191; proportion f8, by design).

<a id="todo-130"></a>
<!-- pre-split-id: 1.0.6/338; 2026-11-25 -->

- [x] TODO-130 (added 2026-11-21, agent, owner request; docs-scenarios run 44883784401): **`max_secs_per_class` at
  1 core and the inherited `set_num_cores()` cluster in forked suite workers.**
  Ids: ds-inference-suite-44883784401-f3, ds-inference-suite-44883784401-f11, ds-observational-44883784401-f3.
  (1) At 1 core the suite uses `setTimeLimit(elapsed =, transient = TRUE)` (`R/EDI/R/inference_suite.R:1692-1693`):
  a limit that fires inside a per-draw `tryCatch` is swallowed, so a 69 s ZINB is reported `ok` at a 2 s limit, and
  one that fires in native code halts Rscript past every handler. b9a3519e (v1.0.6-TODO-179) fixed only the fork
  path; its "found, not changed" note recorded this. (2) After `set_num_cores(2)`, forked children inherit the
  socket cluster; `configured_worker_fn` in `run_all_inference_fork_dispatch()` (`inference_suite.R:~1535`) resets
  only the thread env vars, so a child's randomization p-value fails with "ignoring SIGPIPE signal" while the row
  stays `ok`, and later direct calls in the parent fail too. Fix: when `max_secs_per_class` is set, run every task
  through the fork dispatcher with kill-by-PID, also at 1 core; in a child, drop the inherited cluster handle without
  closing the parent's sockets and run inner work serially; a failed p-value never leaves status `ok`. Done when:
  the inference-suite F3 repro returns timeout rows and never reaches an outer `tryCatch`, and the F11 and
  observational F3 repros give the same p-values as at 1 core with a working direct call afterwards.
  - Status 2026-12-03 (agent): fixed in R (`R/EDI/R/inference_suite.R`). (1) `use_fork_cluster` is now also TRUE
    at 1 core whenever a finite `max_secs_per_class` is set (unix), so every task runs in a forked child that
    `run_all_inference_fork_dispatch()` kills by PID. (2) `configured_worker_fn` (child only) sets
    `edi_env$global_fork_cluster`, `global_mirai_num_cores` to NULL and `num_cores_override = 1L`, without
    stopping anything, since the sockets belong to the parent. Checks under `load_all(compile = FALSE)`: a ZINB rand
    task (r = 1999) at `max_secs_per_class = 2`, 1 core, comes back in 3.9 s as a `timeout` row. After
    `set_num_cores(2)`, a 2-core suite run gives the same rand p-values as 1 core (0.37 / 0.32), and a direct
    `compute_rand_two_sided_pval()` afterwards works. New test
    `R/dev_tests/testthat_bulk/test-run-all-inference-time-limit-one-core-and-inherited-cluster.R` (5 pass,
    needs `NOT_CRAN=true`, skipped on Windows). Existing suite tests pass: fork timeout row (34) and run-all-inference
    cases 27 / 28 / 29 (3 / 9 / 2), fork-worker seed core-count invariance (4). Not done: the observational F3
    repro (not available locally), and the "a failed p-value never leaves status ok" clause as a separate
    status rule. With the cluster fixed, that failure no longer occurs in the F11 repro. On Windows the 1-core path
    still uses `setTimeLimit()`, since there is no fork there.
  - Verified 2026-12-07 (agent): done. The observational F3 repro is in
    `audits/docs_scenario_findings/2026-11-21-run44883784401.md`; run on the merged tree (`load_all(compile = FALSE)`,
    with `set_num_cores(2)` and the unified `procedures =` argument) it gives the same six p-values at `num_cores`
    1 and 2, every row status `ok` with a finite value, no SIGPIPE message, and a direct jackknife-Wald p-value
    afterwards of 2.03e-58 (the finding's serial value). The status clause holds by construction:
    `run_all_inference()`'s `record()` gives a non-finite value status `nonest` and an error `error` / `timeout`, never
    `ok`. `test-run-all-inference-time-limit-one-core-and-inherited-cluster.R` passes (5).

<a id="todo-131"></a>
<!-- pre-split-id: 1.0.6/339; 2026-11-25 -->

- [x] TODO-131 (added 2026-11-21, agent, owner request; docs-scenarios run 44883784401): **Suite rows for skipped,
  refused or misspelled procedure types look like successes.**
  Ids: ds-inference-suite-44883784401-f1, ds-inference-suite-44883784401-f4, ds-inference-suite-44883784401-f7.
  With `compute_conf_intervals = FALSE`, CI-only bootstrap types (`basic`, `calibrated`, ...) still get rows with
  `pval = NA`, method columns filled, `status = "ok"`, no message: `inference_suite.R:1022` (and the CI twin ~L925)
  returns `method = entry$label` instead of NA, and `:1846-1847` back-fills both method columns (v1.0.7-TODO-115 is
  the `ci_method` half of this; fix both together and remove that TODO's skip). A misspelled type
  (`bootstrap = "percentil"`) passes `intersect()` at `:542` as zero types, builds a `type = NA` task (`:1255-1258`)
  and runs the default flavour, `ok`. A refused rand CI (QuasiPoisson/RobustPoisson lose `randomization_ci` on count,
  registry `:208-225`) returns `method = NA` at `:900`, back-filled to "rand", no message. Fix: don't build tasks for
  a side that is turned off; error in `run_all_inference()` on a type outside the known vocabularies, listing them
  (as for sentinels, ~L5116); put the refusal reason in `message` for a capability the class refuses here. Done
  when: the three repros give no row or an NA-method row with a message, and a typo errors naming the valid types.
  - Done 2026-11-27 (agent; `R/EDI/R/inference_suite.R`). `run_all_inference_build_tasks()` takes
    `compute_conf_intervals` and, with CIs off, builds no task for a sentinel or type that has only a CI; a requested
    type the class lacks gets no row (the `type = NA` fallback stays only for an unrestricted request whose probe
    found nothing, so a class that cannot be constructed still reports its error). `run_all_inference()` errors on a
    type no inference class accepts, listing the valid ones (`run_all_inference_known_types()` reads the
    `*_ci_types`/`*_pval_types` private fields off every generator, no hand table). The CI/p-value call helpers
    return `method = NA` plus a `skipped` reason for a refused capability, a type with no CI/p-value, or no
    Bartlett correction; the row's `message` carries it ("CI (rand) not run: randomization_ci is refused for this
    design (count response): ..."), and the method back-fill now runs only on error/timeout rows. A no-procedure
    row says "no requested procedure applies to this class". The v1.0.7-TODO-115 half was already in place (its
    test has no skip). Tests: new `test-inference-suite-skipped-refused-and-misspelled-procedure-rows.R`; updated
    `test-inference-suite-method-error-contracts.R` to the new contract; `...-run-all-inference-case-32.R` now passes
    `compute_conf_intervals = TRUE` (it expected `ci_method` with CIs off, failing since the v1.0.7-TODO-115 fix). Rd for `run_all_inference()`'s `methods` /
    `compute_conf_intervals` text needs the next roxygenize. The QuasiPoisson refusal text itself is still the
    "raw response scale" wording v1.0.7-TODO-132 calls false; it is passed through, so fixing it there fixes it here.

<a id="todo-132"></a>
<!-- pre-split-id: 1.0.6/340; 2026-11-25 -->

- [ ] TODO-132 (added 2026-11-21, agent, owner request; docs-scenarios run 44883784401): **Count estimand tags and the
  QuasiPoisson/RobustPoisson randomization-CI scale.**
  Ids: ds-inference-suite-44883784401-f2, ds-inference-suite-44883784401-f8.
  `EDI_INFERENCE_ESTIMAND_TAGS` (`R/EDI/R/inference_class_registry.R:1621-1634`) tags Poisson, Quasi, Robust, NegBin,
  ZIP and HurdlePoisson `log_rate_ratio_marginal` but HurdleNegBin and ZINB `log_rate_ratio_conditional`, while every
  object reports `get_estimand() == "conditional"`; Combined Evidence groups by these tags.
  `inference_model_scale_randomization_transform_for()` (`R/EDI/R/inference_all_abstract_rand_ci.R:21-31`) does not
  count Quasi/RobustPoisson as model-scale, so their rand-CI refusal says the estimate "is on the raw response scale"
  (false: it is the same log rate ratio as Poisson, whose rand CI works), and the message appends an internal TODO
  path (`inference_all_abstract_rand_ci.R:360-361`, `inference_class_registry.R:325`). Fix (the tags: owner
  decision below): treat Quasi/Robust as model-scale; drop the path from the message (see also
  v1.0.5-TODO-119's note). Done when: a test asserts every count class's tag agrees with `get_estimand()`, the Quasi
  rand CI is finite, and no user-facing message contains "package_metadata".
  - Owner decision pending: [DECISION-v1.0.6-TODO-340](PENDING_DECISIONS.md#DECISION-v1.0.6-TODO-340) (retag the GLM / count-part coefficients `log_rate_ratio_conditional`, or keep the current tags?).
  - 2026-12-22: QuasiPoisson and RobustPoisson now invert their randomization tests on the model’s log-rate scale
    and advertise the count CI. Both returned finite intervals containing the observed log rate ratio on a
    seeded count fixture. The current scale-refusal text already has no internal file path.

<a id="todo-133"></a>
<!-- pre-split-id: 1.0.6/341; 2026-11-25 -->

- [x] TODO-133 (added 2026-11-21, agent, owner request; docs-scenarios run 44883784401): **Suite print and Combined
  Evidence: row-vs-class counts, single-inference groups, the 1e-4 Cauchy floor, mangled numbers.**
  Ids: ds-inference-suite-44883784401-f5, ds-inference-suite-44883784401-f6, ds-inference-suite-44883784401-f9,
  ds-ordinal-44883784401-f10.
  (1) The print header uses `nrow(results_table)` as "class(es)" (`inference_suite.R:5529`), `summary()` mixes
  class and row counts (~L5577), and `n_used` counts zero-weight rows (`:4286`, footer `:4315`). (2) A group of one
  prints `p = NA` because `run_all_inference_combine_pvalues()` returns NA for n < 2 (`:4287`), though that p enters
  the overall combination. (3) The Cauchy combination clips every p to [1e-4, 1 - 1e-4] (`pval_eps`, `:4273`,
  `:4290`), so the combined p (1.05e-4) exceeds 19 of the 21 inputs; the floor is not in `?InferenceSuite`. (4) Long
  numbers are hard-wrapped with a hyphen (`:2051-2066`): `-4.22e-06` prints as `-4.22e--` / `06`. Fix: print
  "k rows / m classes" and label row counts; `n_used` counts weight > 0; a one-row group shows its own p; clip only
  the upper end (or eps ~1e-300; CCT is stable for small p) or document the floor; never wrap numeric cells. Done
  when: the F5 repro shows the right counts, a one-row group prints its p, `combined_evidence$pval` matches the
  Liu-Xie formula on the ordinal F10 table to 1e-8, and a wrap test on "-4.22e-06" gives one intact cell.
  - Done 2026-11-28 (agent), all in `inference_suite.R`. (1) The print header reads "k rows / m classes";
    `summary()` gains `n_rows` and prints "rows:" over the per-row status counts and "significant rows";
    `combined_evidence$n_classes_used` already counted only positive-weight rows (now tested and documented as a
    row count). (2) The per-estimand breakdown already showed a one-row group's own p (v1.0.6-TODO-194); the
    CI-forest plot's per-estimand label now does too. The overall combination still returns NA for fewer than 2
    usable rows. (3) The lower clip is now 1e-300 (upper cap 1 - 1e-4 kept), the transform is `cospi/sinpi` and
    the p-value `atan(1 / T) / pi`, so tiny p-values are exact; documented in `?InferenceSuite`. (4) Numeric cells
    are never wrapped or truncated, and the est/se/ci_a/ci_b columns widen from 8 to 9 characters. Verified by
    `testthat_bulk/test-inference-suite-print-row-class-counts-singleton-groups-cauchy-floor-and-intact-numeric-cells.R`
    (a synthetic 21-p table shaped like F10 matches Liu-Xie to 1e-8 relative error; a real suite run shows
    4 rows / 2 classes); the original docs-scenarios F5/F10 inputs were not rerun.
  - Decided 2026-11-29 (owner): keep the 1e-300 lower floor; see
    [DECISION-v1.0.7-TODO-133](COMPLETED_DECISIONS.md#DECISION-v1.0.7-TODO-133).

<a id="todo-134"></a>
<!-- pre-split-id: 1.0.6/342; 2026-11-25 -->

- [ ] TODO-134 (added 2026-11-21, agent, owner request; docs-scenarios run 44883784401): **The suite drops a valid
  exact p-value and CI when only the estimate is non-estimable, and keeps separated fits at full weight.**
  Ids: ds-incidence-44883784401-f9.
  `inference_suite.R:1759-1771` sets the row to "nonest" on any `is_nonestimable("any")`, discarding
  `InferenceIncidExactFisher`'s exact p (6.26e-05) and CI on zero-cell data (its `nonestimable_stage` is
  "estimate"), while GComp RR (p = 0, CI 2.7e-10 to 7.6e-10) with its own separation warning stays `ok` at full
  weight. Fix: keep the p/CI cells a class still returns when only the estimate stage is non-estimable; treat rows
  that raised a separation/boundary warning as the owner decides (below). Done when: on the incidence F9
  repro the Fisher row carries its p and CI and the separated rows do not enter the combination at full weight.
  - Owner decision pending: [DECISION-v1.0.6-TODO-342](PENDING_DECISIONS.md#DECISION-v1.0.6-TODO-342) (down-weight or exclude suite rows that raised a separation / boundary warning?).
  - 2026-12-22: Combined Evidence uses the status of the p-value call, so a valid Fisher p-value contributes
    when the estimate is unavailable. The exact CI accepts a valid infinite endpoint. A zero-cell test compares
    both with `stats::fisher.test()` and verifies the Fisher row receives weight.

<a id="todo-135"></a>
<!-- pre-split-id: 1.0.6/343; 2026-11-25 -->

- [x] TODO-135 (added 2026-11-21, agent, owner request; docs-scenarios run 44883784401): **User-facing help names
  unexported objects and internal developer files.**
  Ids: ds-inference-suite-44883784401-f10, ds-observational-44883784401-f4.
  `?InferenceSuite` sends users to the unexported `EDI_INFERENCE_SUITE_METHOD_SENTINELS`,
  `is_inference_class_compatible_with_design_metadata()`, `infer_inference_requires_blocking_design()` and
  `inference_class_registry.R` (`inference_suite.R:4432,4451,4790`). Roxygen on the observational path cites
  `fix_design_hierarchy.md`, internal TODOs and `draw_ws_raw()`: `design_observational.R:84-88`,
  `design_abstract.R:660-662,768,796`, `design_fixed_binary_match.R:54`, `design_fixed_greedy.R:79`,
  `design_fixed_greedy_d_optimal.R:159`, `design_class_registry.R:4`, `design_component_registry.R:3`,
  `design_class_factory.R:4`. Fix: list the sentinels inline (or export a getter), rewrite the `#'` lines to stand
  alone and keep internal pointers in `#` comments. This extends v1.0.7-TODO-80 (which covers message strings) to
  roxygen. Done when: a source test fails on any `#'` line naming `package_metadata`, an internal `.md` or
  `TODO-<n>`, and `man/InferenceSuite.Rd` names no unexported identifier.
  2026-11-22 (coordinator): the vignette part is done in commit 2bc1e336 (v1.0.6-TODO-224): a grep of
  `vignettes/` and `vignettes/articles/` for `ROADMAP.md`, `metadata/` and `release_v` found two links to
  unshipped repo files, `cookbook-count.Rmd` (`ROADMAP.md`) and `extending-edi.Rmd`
  (`metadata/contracts/new_model_creation.md`); both now link to the GitHub copies. The roxygen part
  stays open.

<a id="todo-136"></a>
<!-- pre-split-id: 1.0.6/344; 2026-11-25 -->

- [x] TODO-136 (added 2026-11-21, agent, owner request; docs-scenarios run 44883784401): **`InferenceCountRobustPoisson`
  returns a named estimate and p-value (`"treatment"`).**
  Ids: ds-inference-suite-44883784401-f12.
  `R/EDI/R/inference_all_abstract_count_likelihood.R:138` keeps the name of RobustPoisson's named `b_full`
  (`inference_count_robust_poisson.R:249`); every other count class returns unnamed numbers. Fix: `as.numeric(...)[1L]`
  as in `inference_all_abstract_asymp_lik_std_mod_cache.R:264`, same on the p-value path. Done when: a test over
  all count classes asserts `is.null(names())` on the estimate, CI and p-value.

<a id="todo-137"></a>
<!-- pre-split-id: 1.0.6/346; 2026-11-25 -->

- [x] TODO-137 (added 2026-11-21, agent, owner request; docs-scenarios run 44883784401): **`get_summary()` SEs disagree
  with the Wald SE for ZIP, HurdlePoisson and KK GLMM, and are all NA for HurdleNegBin.**
  Ids: ds-count-44883784401-f2, ds-count-44883784401-f3, ds-count-44883784401-f5.
  ZIP/HurdlePoisson build the summary from the model-based `fit$vcov`
  (`R/EDI/R/inference_count_zero_augmented_poisson_abstract.R:349-366`) while `compute_asymp_*` use a sandwich (SE
  0.3407 vs 0.5518, p 0.093 vs 0.299). `InferenceCountHurdleNegBin` (`inference_count_hurdle.R:375+`) caches no
  `full_vcov`/`summary_table`, so every SE is NA, the hurdle part is missing and the labels differ. KK GLMM: the Wald
  docs were fixed in 83e092b7 (rd-dc6614af5: the larger of model and jackknife SE), but `get_summary()` still shows a
  different SE from the one its Wald CI uses, depending on `use_rcpp`. Fix: fill the summary SE from the vcov the
  Wald path uses (or label the column) and cache HurdleNegBin's count/hurdle coefficients with `conditional:` /
  `hurdle:` names; relates to v1.1.0-TODO-56 items 2-3. Done when: for these four classes the summary's treatment SE
  equals the SE implied by the asymptotic CI and HurdleNegBin's labels match HurdlePoisson's.
  - Done 2026-11-27 (agent): ZIP / HurdlePoisson / ZINB compute the Wald SE before recording the summary, which
    takes its SE column from the sandwich covariance the Wald path uses (`se_vcov`) and its `conditional:w` row
    from the Wald SE itself (`se_treat`; synced again when `get_standard_error()` falls back to the information
    matrix); an estimate-only fit caches no table, so `get_summary()` refits with SEs. HurdleNegBin caches a
    table (`hurdle_negbin_summary_table()`) with `conditional:` / `hurdle:` rows and treatment row `w`, count SEs
    from the inverse observed information, hurdle SEs from the hurdle Fisher information, treatment SE = the Wald
    SE. KK GLMM: `shared()` writes the jackknife-inflated Wald SE into the glmmTMB (`use_rcpp = FALSE`) table's
    `w` row (the Rcpp path's one-row table already used it). Test:
    `tests/testthat/test-count-get-summary-treatment-se-matches-wald.R` (44 expectations, three call orders).
  - Decided 2026-11-29 (owner): flip HurdlePoisson's printed `hurdle:` rows to the documented P(Y > 0) sign (done
    2026-11-29); see [DECISION-v1.0.7-TODO-137](COMPLETED_DECISIONS.md#DECISION-v1.0.7-TODO-137).

<a id="todo-138"></a>
<!-- pre-split-id: 1.0.6/348; 2026-11-25 -->

- [x] TODO-138 (added 2026-11-21, agent, owner request; docs-scenarios run 44883784401): **Testing types are listed as
  supported, then refused or answered with "no error message was recorded".**
  Ids: ds-count-44883784401-f6, ds-incidence-44883784401-f5.
  `InferenceCountKKGLMM$get_supported_testing_types()` lists `lik_ratio_bartlett_approx`
  (`R/EDI/R/inference_all_abstract_asymp_lik.R:552-565`) but its `compute_asymp_*` switch
  (`inference_count_KK_combined.R:~208-236`) has no case: "Unsupported testing_type". On `InferenceIncidLogRegr` the
  public `compute_lik_ratio_bartlett_exact_*()` run although `supports_bartlett_likelihood_ratio_exact()` is FALSE
  (`inference_all_abstract_asymp_lik.R:288-303`) and return NA with the fallback text "no error message was recorded"
  (`helper_robust_sandwich.R:366-369`); the bad-value error of `set_testing_type()` lists all six types
  (`normalize_testing_type()`, `:601`) though `:98-108` then refuses bartlett_exact. The ordinal PO/cloglog classes
  show the same exact-Bartlett NA. Fix: add the bartlett_approx cases to KK GLMM; make the exact methods return NA
  with a specific reason (or error) when unsupported; list only `get_supported_testing_types_with_bartlett()` in the
  error. Done when: every class's listed testing types all run through `compute_asymp_*`, and the LogRegr exact
  warning names the real reason.
  - Done 2026-11-28 (agent): the KK GLMM `lik_ratio_bartlett_approx` cases were already in both `compute_asymp_*`
    switches (v1.0.6-TODO-208); the docs there now name them. The direct `compute_lik_ratio_bartlett_{exact,approx}_*()`
    methods return NA up front with an `edi_bartlett_unsupported_warning` (also an `edi_lik_test_unavailable_warning`)
    that names the missing factor and points to the supported Bartlett type, when the class runs likelihood tests but
    has no factor of that kind (`edi_bartlett_refuse_up_front()`); a class whose likelihood tests are off for the fit
    (Cox on interval-censored data) keeps its own error. The reason-less fallback text is replaced by
    `edi_lik_test_unrecorded_failure_reason()`, which names an unsupported Bartlett type or lists the steps that can
    fail, including the Bartlett factor. A bad `set_testing_type()` value now lists only the object's
    `get_supported_testing_types()`. The class sweep also found `InferenceIncidGCompRiskDiff`/`RiskRatio`, their KK
    variants and `InferencePropGCompMeanDiff` listing `"wald"` with no `set_testing_type()` at all ("attempt to apply
    non-function"); they now alias `InferenceAsymp`'s (and the `IncidenceKKGComputation` contract lists it). Test:
    `tests/testthat/test-supported-testing-types-all-run.R` sweeps every concrete registered class on Bernoulli /
    KK14 / blocked fixtures (121 objects) and checks every listed type sets, and its asymptotic p-value and CI run or
    refuse informatively.

<a id="todo-139"></a>
<!-- pre-split-id: 1.0.6/349; 2026-11-25 -->

- [x] TODO-139 (added 2026-11-21, agent, owner request; docs-scenarios run 44883784401): **`capabilities()` /
  applicability promise procedures the design refuses (randomization on `ObservationalDesign`, CMH's SE, the
  bootstrap on KK sequential designs).**
  Ids: ds-observational-44883784401-f2, ds-observational-44883784401-f12, ds-save-load-44883784401-f1.
  `get_design_excluded_inference_capabilities()` (`R/EDI/R/inference_class_registry.R:2800-2808`) excludes by the
  `DesignSeqOneByOne` class name only and never asks `supports_randomization_draw()`, so on `ObservationalDesign`
  `supports()` says TRUE for randomization test/CI/bootstrap, which then refuse. `InferenceIncidCMH`'s non-blocking SE
  path draws `w` (`inference_incidence_cmh.R:~197-211`) and hits the observational `draw_ws_raw()` stop
  (`design_observational.R:110-112`), though CMH is listed as applicable. On KK14/KK21 the bootstrap stops with "This
  method is not supported for DesignSeqOneByOne designs" (`inference_class_registry.R:2850-2858,2878`; intended, 1b2f1c74),
  but the KK help's method table lists it and the message names neither the method nor the class. Fix: exclude the
  randomization capabilities when `!supports_randomization_draw()`; mark CMH incompatible there (or cache a
  non-estimable SE with a classed warning); name the method, the class and the Bernoulli exception in the refusal and
  note the restriction in the KK table. Sibling of v1.0.7-TODO-76. Done when: on `ObservationalDesign*` `supports()`
  is FALSE for these and TRUE on Bernoulli, CMH is absent or NA-with-warning, and the KK14 error names the method
  and "DesignSeqOneByOneKK14".
  - Done 2026-11-27 (agent): `get_design_excluded_inference_capabilities()` now also asks the design
    (new `get_design_mechanism_excluded_inference_capabilities()`): `supports_randomization_draw()` FALSE drops
    `randomization_test`/`randomization_ci`, `supports_resampling_replay()` FALSE drops
    `randomization_bootstrap`/`randomization_bootstrap_ci`; the class-name list stays the only thing stubbed at
    construction (`get_design_class_excluded_inference_capabilities()`). The stub's refusal now reads "This method
    is not supported: <method>() cannot run on a <DesignClass> design ... DesignSeqOneByOneBernoulli is the only
    exception". `InferenceIncidCMH` is incompatible (`cmh_requires_randomization_draw`) with a non-blocking design
    that cannot draw `w`, so it is no longer listed as applicable on `ObservationalDesign`. The small-sample method
    table (`rd_small_sample_section()`) notes that the `bootstrap`/`rand_bootstrap` rows do not apply on sequential
    designs other than Bernoulli (Rd regenerates on the next roxygenize). Test:
    `tests/testthat/test-supports-agrees-with-design-refusals.R`.

<a id="todo-140"></a>
<!-- pre-split-id: 1.0.6/353; 2026-11-25 -->

- [x] TODO-140 (added 2026-11-21, agent, owner request; docs-scenarios run 44883784401): **`SimulationFramework` docs:
  `w` coding, a missing `get_errors()`, and what `$run()` returns.**
  Ids: ds-simulation-framework-44883784401-f1, ds-simulation-framework-44883784401-f2,
  ds-simulation-framework-44883784401-f3.
  `R/EDI/vignettes/notation-glossary.Rmd:41` says hooks get `w` in {-1,+1} and suggests `(w+1)/2`; they get {0,1}
  (`?SimulationFramework`, `simulations_framework.R:495,509`; the internal comment at `:3178-3180` is also wrong). The
  `stop_on_error` doc (`:598-603`) says to call `$get_errors()`, which only `SimulationFrameworkReport` has. The
  `$run()` description (`:848-853`) says it returns a `SimulationFrameworkReport`, while `@return` and the code
  (`invisible(self)`, `:1236,1972`) return the framework. Fix the three texts (or add a thin `get_errors()`). Done
  when: a test asserts the hook sees `w` in {0,1}, the documented error call works, and the `$run()` Rd agrees with
  itself.

<a id="todo-141"></a>
<!-- pre-split-id: 1.0.6/355; 2026-11-25 -->

- [x] TODO-141 (added 2026-11-21, agent, owner request; docs-scenarios run 44883784401): **`SimulationFramework`
  constructor accepts bad `alpha` / `sd_noise` and hides a design constructor's own error.**
  Ids: ds-simulation-framework-44883784401-f6, ds-simulation-framework-44883784401-f7,
  ds-simulation-framework-44883784401-f8.
  `alpha` is stored unchecked (`R/EDI/R/simulations_framework.R:755`; a later base-R check complains about `'p'`) and
  0 gives infinite CIs with coverage NA; a negative `sd_noise` (`:759`) fails later with a missing-outcomes message
  (note `:3904` treats `sd_noise <= 0` as zero noise for ordinal). A design parameter the constructor rejects is
  swallowed by `tryCatch(private$.build_design(...), error = function(e) NULL)` (`:2802-2806`) and reported as a
  design/inference compatibility warning (`:2840-2850`), even with `stop_on_error = TRUE`. Fix: validate
  `alpha` in (0, 1) and `sd_noise >= 0` at `$new()` naming the argument; keep the caught condition and show it (stop
  under `stop_on_error = TRUE`). Done when: alpha 0 / 1.5 / NA and `sd_noise = -1` error at `$new()`, and
  `list(DesignFixediBCRD = list(foo = 1))` with `stop_on_error = TRUE` errors with "unused argument (foo = 1)".

<a id="todo-142"></a>
<!-- pre-split-id: 1.0.6/358; 2026-11-25 -->

- [x] TODO-142 (added 2026-11-21, agent, owner request; docs-scenarios run 44883784401): **`DesignFixedBinaryMatch`
  accepts a `w_precomputed` that does not treat exactly one member of each pair.**
  Ids: ds-observational-44883784401-f9.
  The override (`R/EDI/R/design_fixed_binary_match.R:176-179`) builds the pairs and delegates; ba1c3988's
  `validate_w_precomputed()` checks clusters but not pairs, so a within-pair randomization test runs on a pair with
  two treated and one with none. Fix: after the pairs exist, error naming the first offending pairs (the
  v1.0.6-TODO-188 cluster-check pattern); consider `ObservationalDesignMatching` too. Done when: the observational F9
  repro errors and a valid one-per-pair `w` is stored unchanged.

<a id="todo-143"></a>
<!-- pre-split-id: 1.0.6/359; 2026-11-25 -->

- [x] TODO-143 (added 2026-11-21, agent, owner request; docs-scenarios run 44883784401): **Blocking/BCa text in the *(ticked by the TODO audit 2026-11-25 as v1.0.6-TODO-359: R/EDI/R/design_fixed_blocking.R:222; R/EDI/R/design_fixed_blocking.R:91; R/EDI/vignettes/articles/analyzing-an-existing-experiment.Rmd:351; R/EDI/vignettes/articles/analyzing-an-existing-experiment.Rmd:146)*
  existing-experiment article and `?DesignFixedBlocking` doesn't match the code.**
  Ids: ds-observational-44883784401-f10, ds-observational-44883784401-f11.
  With unequal strata and `equal_block_sizes = TRUE` the error comes at the first bootstrap/randomization call
  (blocks form lazily, `R/EDI/R/design_blocking_abstract.R:~290-325`), not "when subjects are added" (`@param`,
  `design_fixed_blocking.R:210-218`), "at `assign_w_to_all_subjects()`" (Details, L88-93) or "an inference fit"
  (`vignettes/articles/analyzing-an-existing-experiment.Rmd:350-353`). The same article (`:145-148`) says BCa is NA
  with 4 sites; since v1.0.6-TODO-1 / v1.0.6-TODO-165 the jackknife unit is `observation_within_block` and BCa is finite. Fix:
  preferably check equal sizes eagerly at the end of `add_all_subjects_to_experiment()` when the blocks are fixed by
  then; otherwise make the three texts name the real step; rewrite the BCa sentence. Done when: the F10 repro errors
  at the documented step, and help, article and chunk output agree.

<a id="todo-144"></a>
<!-- pre-split-id: 1.0.6/360; 2026-11-25 -->

- [x] TODO-144 (added 2026-11-21, agent, owner request; docs-scenarios run 44883784401): **Rd pages: constructor
  arguments that `$new()` rejects, and a stale risk-ratio scale note.**
  Ids: ds-incidence-44883784401-f1, ds-incidence-44883784401-f10, ds-ordinal-44883784401-f4.
  Members pinned as `name = OtherClass$public_methods$name` spill their `@param` tags into the next method's Arguments:
  `?InferenceIncidWald` documents `alpha`, `delta` (`inference_incid_wald.R:78-85` -> `man/InferenceIncidWald.Rd:183-185`)
  and `?InferenceIncidRiskDiff` `r`, `delta`, `type`, `permutations`, ... (`inference_incidence_risk_diff.R:65-75`),
  which `$new()` rejects; the pattern is in ~75 files. PO, cloglog, probit and cauchit document their constructors in
  `#` not `#'` comments (`inference_ordinal_proportional_odds.R:10-18`, `inference_ordinal_cauchit.R:~10-17`,
  `inference_ordinal_cloglog.R:~57-64`, `inference_ordinal_ordered_probit.R:~8-14`), so users see `Inference$new()`'s
  `harden`/`seed`, which they reject. The risk-ratio scale note was fixed in roxygen by f6d20e4d but
  `man/InferenceIncidLogRegr.Rd:35` was not regenerated, and LogBinomial (`:699`) / ModifiedPoisson (`:385`) don't
  point to GCompRiskRatio's ratio scale. Fix the roxygen, regenerate the Rd. Done when: a package-wide check that
  every `$new()` Arguments entry appears in its Usage passes, and all four risk-ratio pages name both scales.
  - Verified that Arguments entries appear in Usage for all 140 documented constructors with argument lists.
    Added cross-links and both null values to the log-binomial and modified-Poisson documentation, regenerated
    their Rd pages from source, and verified that all four risk-ratio pages name the log-scale and ratio-scale nulls.

<a id="todo-145"></a>
<!-- pre-split-id: 1.0.6/361; 2026-11-25 -->

- [x] TODO-145 (added 2026-11-21, agent, owner request; docs-scenarios run 44883784401): **Flagged non-estimable fits
  return NA (or a 0 estimate) with no warning.**
  Ids: ds-incidence-44883784401-f2, ds-incidence-44883784401-f6, ds-ordinal-44883784401-f8.
  `InferenceIncidLogBinomial` with a zero-event arm returns all NA with reason `model_fit_unavailable`
  (`inference_all_abstract_asymp_lik_std_mod_cache.R:260`), no warning; the KK conditional-logit OneLik
  (`inference_incidence_KK_cond_logit.R:298`, `extreme_treatment_coefficient`) and GLMM
  (`inference_incidence_KK_cond_logit_glmm_abstract.R:335,616`) classes do the same on matched pairs with no treated
  events. With every patient in one category, `InferenceOrdinalRidit` returns 0 / NA / NA with `is_nonestimable()`
  FALSE (`inference_ordinal_ridit.R:259-290`, in v1.0.7-TODO-109's scope), and `InferenceOrdinalPropOddsRegr` is
  flagged but reports an estimate of 0. Fix: the v1.0.6-TODO-191 convention package-wide: one classed
  `edi_procedure_na_warning` per object (outside resampling) naming the reason, raised from the shared non-estimable
  path (`cache_nonestimable_estimate()`, `inference_all_abstract.R:~1003`), with advice (exact Fisher / risk
  difference for a zero arm); Ridit flags `ordinal_single_category`; cumulative-link classes return NA when y has
  < 2 levels. Done when: each repro warns once and returns NA with `is_nonestimable()` TRUE.
  - Done 2026-11-29 (agent). New helpers `edi_warn_nonestimable_estimate_once()` /
    `edi_cache_nonestimable_estimate_and_warn()` (`inference_all_abstract_asymp_lik_std_mod_cache.R`) raise one
    `edi_nonestimable_estimate_warning` (an `edi_procedure_na_warning`, via `edi_warn_procedure_na()`) per object,
    silent inside resampling, with advice keyed on the reason. They are called from `standard_model_cache_shared()`
    (every StandardModelCache class with a NULL or non-finite fit), the KK cond-logit OneLik
    `shared_combined_likelihood()` and the KK cond-logit GLMM `shared()` / `shared_clogit_reservoir_logit()`, instead
    of from `cache_nonestimable_estimate()` itself (outside this fix's file scope; it would also warn on weighted
    and resampling refits). LogBinomial now names `log_binomial_arm_without_events` for an arm with no events;
    Ridit and PropOdds flag `ordinal_single_category` (both returned 0 before); the GLMM classes, which reported a
    diverged estimate (about -25) with only the SE flagged, now reject |treatment log OR| > 10 as
    `joint_likelihood_extreme_treatment_coefficient`. Probit / cauchit / cloglog already returned NA and now warn
    with `model_fit_unavailable`. Ridit is the Ridit piece of v1.0.7-TODO-109. Test:
    `R/dev_tests/testthat_bulk/test-nonestimable-estimate-warns-once-with-reason.R`.
  - Decided 2026-11-29 (owner): the cap is a constructor argument, `max_abs_reasonable_treatment_coef` (default 10), in
    both the KK cond-logit OneLik and KK GLMM classes (done 2026-11-29); see
    [DECISION-v1.0.7-TODO-145](COMPLETED_DECISIONS.md#DECISION-v1.0.7-TODO-145).
  - Not covered: `InferenceIncidRiskDiff` also calls `standard_model_cache_shared()` but passes no `self`
    (`inference_incidence_risk_diff.R`, outside this fix's scope), so it stays silent; pass `self = self` there to
    opt in.

<a id="todo-146"></a>
<!-- pre-split-id: 1.0.6/362; 2026-11-25 -->

- [x] TODO-146 (added 2026-11-21, agent, owner request; docs-scenarios run 44883784401): **Separation not detected:
  ModifiedPoisson, KK IVWC / KKModifiedPoisson, cumulative-link ordinal, and LogRegr parametric-bootstrap replicates.**
  Ids: ds-incidence-44883784401-f3, ds-incidence-44883784401-f8, ds-ordinal-44883784401-f9.
  `InferenceIncidModifiedPoisson` on zero-cell data gives log RR -22.3, CI (-22.85, -21.80), p = 0 with no boundary
  warning (`inference_incidence_modified_poisson.R:320`; KKModifiedPoisson similar, and KK cond-logit IVWC in
  incidence F6 gives a CI of about +/-21 500, unflagged). `InferenceOrdinalPropOddsRegr` under quasi-complete
  separation gives -14.81, CI +/-400, no flag, and its LR CI is NA with no warning (the ticked
  v1.0.6-TODO-63 / v1.0.6-TODO-72 / v1.0.6-TODO-73 / v1.0.6-TODO-76 covered logit, probit and KK GEE only). `InferenceIncidLogRegr`'s parametric bootstrap
  keeps near-separated replicates (log OR ~ -25): the bias-corrected estimate flips -2.23 to +1.03, CI upper bound
  +21, `n_extreme = 0` (`inference_ext_param_bootstrap_estimate.R:52-62,120-133`, threshold 50). Fix: detect an arm
  with all-zero fitted means / fitted probabilities 0 or 1 (helpers `helper_robust_sandwich.R:~751`), raise the
  separation warning and `cache_nonestimable_se()`; count separated bootstrap refits in `n_extreme` via a per-class
  hook; make an NA LR CI warn or return a one-sided interval. Done when: the incidence F3/F6 and ordinal F9 repros
  warn with NA Wald p and CI, and the incidence F8 repro has `n_extreme > 0` with those replicates excluded.
  - Verified 2026-12-04 on the audit fixtures. Both modified-Poisson fits and KK conditional-logit IVWC retain
    the finite stopping estimate and return NA Wald results with a separation warning. The cumulative-link
    fits verify the joint cutpoint/slope constraints. The proportional-odds fixture retains its LR p-value
    (5.39e-7) and its unavailable LR interval reports the reason. LogRegr's parametric bootstrap excluded
    3 of 199 separated draws (seed 1), with estimate -2.199 and CI (-3.415, -1.171). The three focused
    test files passed 106 assertions against the installed native library.

<a id="todo-147"></a>
<!-- pre-split-id: 1.0.6/363; 2026-11-25 -->

- [x] TODO-147 (added 2026-11-21, agent, owner request; docs-scenarios run 44883784401):
  **`InferenceOrdinalPartialProportionalOddsRegr`: a t(n-1) reference for an ML fit, and unknown `nonparallel` names
  silently ignored.**
  Ids: ds-ordinal-44883784401-f1, ds-ordinal-44883784401-f2.
  `df = n - 1` (`R/EDI/R/inference_ordinal_partial_proportional_odds.R:280,343,347,357`) makes the CI and p differ
  from `InferenceOrdinalPropOddsRegr` on the same fit (p 3.67e-05 vs 1.38e-05) with no non-parallel covariates;
  `nonparallel` is validated only against "treatment" (`:96-102`) and `intersect()` (`:426,456`) drops a typo. Fix:
  normal reference (label `Pr(>|z|)`); error on names not among the covariates, listing them. Done when: with
  `nonparallel = character(0)` PPO's CI and p equal PO's to 1e-8, and `nonparallel = "base_pian"` errors.

<a id="todo-148"></a>
<!-- pre-split-id: 1.0.6/364; 2026-11-25 -->

- [x] TODO-148 (added 2026-11-21, agent, owner request; docs-scenarios run 44883784401): **Cumulative-link R6 classes
  stop short of the MLE, and the PPO breakdown benchmark refits and overwrites the cache.**
  Ids: ds-ordinal-44883784401-f3, ds-ordinal-44883784401-f5.
  PO, cloglog, probit and cauchit call the kernels with the lbfgs defaults (maxit 100, tol 1e-6) and don't forward
  `optimization_alg` (`R/EDI/R/inference_ordinal_proportional_odds.R:111-145`, `inference_ordinal_cauchit.R:65-158`;
  stop rule `src/fast_ordinal_regression.cpp:147-205`): estimates differ from `ordinal::clm` in the 3rd significant
  digit (cauchit -0.5246 vs -0.5283), so Wald CIs and p are off and `set_optimization_alg("newton_raphson")` does
  nothing. `benchmark_asymp_two_sided_pval_breakdown()` on PPO refits warm-started (`inference_ordinal_partial_proportional_odds.R:255-290,488-517`),
  returns a different estimate and leaves it in the cache. Related: v1.0.7-TODO-124. Fix: Newton-polish the lbfgs
  result (or tighten tol) and forward `optimization_alg`; make the breakdown time the cached path or refit cold
  without writing the cache. Done when: on the F5 trials all four links match clm to 1e-5, and the breakdown's
  estimate and p equal the public methods' with the cache unchanged. [C++]
  - Status 2026-12-03 (agent, bounded probe; no code changed). Still reproduces on the current tree. On a seeded
    n = 300, 4-category fixture, `InferenceOrdinalPropOddsRegr` gives 0.7694609 against `ordinal::clm` 0.7695262
    (gap 6.5e-5), and `InferenceOrdinalCauchitRegr` gives 0.5544455 against 0.5543807 (gap 6.5e-5). Calling
    `fast_ordinal_regression_cpp` directly with `optimization_alg = "newton_raphson"` gives 0.7695262, matching clm
    to 1e-7; lbfgs with `tol = 1e-10, maxit = 500` gives 0.7695252. So no C++ change is needed for the polish. A
    newton_raphson refit warm-started at the lbfgs solution, accepted only when it converges and does not raise
    the negative log-likelihood, would do it. The natural place is `ordinal_fit_scaled()`
    (`inference_ordinal_proportional_odds.R` ~L297). That helper has 44 callers across PO, cloglog, probit,
    cauchit, adjacent-category and continuation-ratio fits, including the likelihood-test null refits, so every
    such result moves slightly toward the MLE and golden tests need review. That is why this pass did not apply
    it. Forwarding `private$optimization_alg` and the PPO breakdown cache are not done either.
  - Another symptom (2026-12-06, agent): `R/dev_tests/testthat_bulk/test-lazy-component-raw-clone-isolation.R`
    fails 1 of ~17,000 expectations (line 181, `InferenceOrdinalPropOddsRegr`: clone estimate off by 2.82e-5, tolerance
    1e-5). It is deterministic and also fails with HEAD's R code (18bd9adf) on the same `EDI.so`, so it predates the
    uncommitted work. Cause: the test clears the clone's `cached_values` but the clone keeps `fit_warm_start`, so it
    refits from the first lbfgs solution and stops at another point. Fixture (n = 40, `~ x1 + x2`): cold fit
    -0.1368452, warm refit -0.1368170, `ordinal::clm` -0.1367453 (max gradient 1.5e-12), `MASS::polr` -0.1367449.
    Resetting `fit_warm_start*` on the clone gives the cold value back. The Newton polish above fixes it, since both
    paths would then reach the MLE.
  - Done 2026-12-07 (agent, uncommitted; owner-approved C++ change and rebuild):
    - `ordinal_fit_run()` (`inference_ordinal_proportional_odds.R`), called from both branches of `ordinal_fit_scaled()`
      (so all its callers): L-BFGS fits run at `tol = 1e-14`, `maxit = 5000` unless the caller sets them
      (DECISION-v1.0.7-TODO-148a). Only the chosen algorithm runs; `set_optimization_alg()` reaches the kernels
      (DECISION-v1.0.7-TODO-148b), and a failed Newton-Raphson fit falls back to L-BFGS.
    - C++: `fast_ordinal_{cauchit,cloglog,probit}_regression_with_var_cpp` gained `maxit` / `tol` (defaults 100 / 1e-6,
      as before; they were hard-coded). RcppExports and their Rd regenerated. The Python bindings call the
      estimate-only kernels, which already had both, so they are unchanged; the rebuilt wheel passes all 847 tests.
    - `benchmark_asymp_two_sided_pval_breakdown()` (PPO) refits cold on a snapshot and restores `cached_values`,
      `best_X_colnames` and the `fit_warm_start*` fields on exit; its two direct kernel calls go through
      `ordinal_fit_scaled()`. The cloglog multistart restarts (`.cloglog_full_data_multistart()`) take the class's
      `optimization_alg` explicitly.
    - Done-when met on the `EDI_UNITY=0` install. F5 repro, treatment estimate gap to `clm`: cauchit 2.2e-6, cloglog
      3.3e-8, logit 6.7e-8, probit 3.4e-9. F3 repro: breakdown estimate and p equal the public methods'
      (-2.0670513, 1.378605e-05), cache unchanged.
    - New test `testthat_bulk/test-ordinal-cumulative-link-fits-reach-clm-mle-and-ppo-breakdown-keeps-cache.R`.
      NEWS under "Changes that alter results". Two existing tests changed (DECISION-v1.0.7-TODO-148c).
  - Decided 2026-12-07 (owner): (e) tighten L-BFGS (tol 1e-14), no polish; C++ `maxit` / `tol` for the three `*_with_var_cpp` kernels; see [DECISION-v1.0.7-TODO-148a](COMPLETED_DECISIONS.md#DECISION-v1.0.7-TODO-148a).
  - Decided 2026-12-07 (owner): pass `set_optimization_alg()` through; see [DECISION-v1.0.7-TODO-148b](COMPLETED_DECISIONS.md#DECISION-v1.0.7-TODO-148b).
  - Ordinal suite on the rebuilt install: 116 files, 19,342 pass, 8 fail: the 7 pre-existing failures and the
    AdjCat migration golden, whose completely separated fixture now dropped a covariate. That golden now uses a
    noisy fixture with a finite MLE (31 pass).
  - Decided 2026-12-07 (owner): accept; move the AdjCat golden to a fixture with an MLE; see [DECISION-v1.0.7-TODO-148d](COMPLETED_DECISIONS.md#DECISION-v1.0.7-TODO-148d).
  - Owner decision pending: [DECISION-v1.0.7-TODO-148c](PENDING_DECISIONS.md#DECISION-v1.0.7-TODO-148c) (confirm the two changed test expectations?).

<a id="todo-149"></a>
<!-- pre-split-id: 1.0.6/365; 2026-11-25 -->

- [x] TODO-149 (added 2026-11-21, agent, owner request; docs-scenarios run 44883784401): **Open-interval checks: a
  false "Element 1 is not <= 1" message, and two CI overrides with no alpha check.**
  Ids: ds-ordinal-44883784401-f6, ds-ordinal-44883784401-f7, ds-proportion-44883784401-f3.
  `checkmate::assertNumeric(x, lower = .Machine$double.xmin, upper = 1 - .Machine$double.eps)` prints the bound as
  "1", so alpha = 1 or `tau = 1` fails with "Element 1 is not <= 1" (e.g. `inference_all_abstract_asymp.R:22`,
  `inference_proportion_quantile_regr.R:81`, `inference_continuous_quantile_regr.R:257`; ~100 sites in ~66 files).
  `compute_asymp_confidence_interval()` on PO Wald (`inference_all_abstract_asymp_lik_std_mod_cache.R:20`) and
  `InferenceOrdinalRidit` (`inference_ordinal_ridit.R:225`) skip the check: alpha = 1.5 gives a reversed interval,
  alpha < 0 NaN. Fix: one helper `assert_open_unit_interval(x, name)` ("`alpha` must be strictly between 0 and 1
  (got 1)") used at every alpha/tau/prob site, including the two overrides (or inside
  `compute_z_or_t_ci_from_s_and_df()`). Done when: alpha 0, 1, 1.5 and tau 1 give that message on every class tried,
  and a source test bans the old pattern.
  - Replaced the scalar probability bounds with a shared check that names the argument and reports its value.
    Preserved the existing numerical margins and missing-value checks, added early validation to the
    StandardModelCache, Ridit and OLS CIs, and taught the contract extractor and source audit the shared check.
    The existing NA-argument regression file, including new open-interval cases, passes against the source tree.

<a id="todo-150"></a>
<!-- pre-split-id: 1.0.6/366; 2026-11-25 -->

- [x] TODO-150 (added 2026-11-21, agent, owner request; docs-scenarios run 44883784401): *(ticked by the TODO audit 2026-12-03: R/EDI/R/inference_ordinal_jonckheere_terpstra_test.R:25; R/EDI/man/InferenceOrdinalJonckheereTerpstraTest.Rd:29; R/EDI/src/fast_jonckheere_terpstra.cpp:211; R/EDI/R/inference_ordinal_jonckheere_terpstra_test.R:27; R/dev_tests/testthat_bulk/test-jonckheere-exact-enumeration.R:34)*
  **`?InferenceOrdinalJonckheereTerpstraTest` misstates the exact-enumeration cap.**
  Ids: ds-ordinal-44883784401-f12.
  The help (`R/EDI/R/inference_ordinal_jonckheere_terpstra_test.R:15-17,104-107`) says exact enumeration stops at one
  million allocations with a warning; `kMaxJTExactLeaves = 1e6` (`src/fast_jonckheere_terpstra.cpp:19-38,211`) counts
  treated-count tables given the category margins, so 2.5e25 allocations give an exact p with no warning. Fix the
  text, and state the two-sided convention (2 x min one-sided, which differs from coin on ties). Done when: the Rd
  matches the C++ and a test pins the 2 x min convention.
  Verified that the roxygen and Rd describe the one-million treated-count-vector cap and the two-sided formula.
  All four tests in `test-jonckheere-exact-enumeration.R` passed against the installed EDI package.

<a id="todo-151"></a>
<!-- pre-split-id: 1.0.6/367; 2026-11-25 -->

- [ ] TODO-151 (added 2026-11-21, agent, owner request; docs-scenarios run 44883784401): **Exact 0s and 1s in
  proportion outcomes: Beta's silent squeeze, QuantileRegr's eps clamp, and the cookbook's open-interval claim.**
  Ids: ds-proportion-44883784401-f1, ds-proportion-44883784401-f2, ds-proportion-44883784401-f10.
  `sanitize_beta_response()` (`R/EDI/R/helper_glm_fit.R:1110-1124`) applies the Smithson-Verkuilen squeeze to every
  y when any is 0 or 1, silently; `?InferencePropBetaRegr` (`inference_proportion_beta.R:21-23`) points to that
  undocumented function. `InferencePropQuantileRegr` clamps to `.Machine$double.eps` before the logit
  (`inference_continuous_quantile_regr.R:139`, `helper_math.R:26`), giving a "log-odds shift" of about +/-34 with
  p ~ 1e-117 at low/high tau, no warning. The proportion cookbook (`vignettes/cookbook-proportion.Rmd:52-53,64`) says
  fractional logit needs open-interval data and clips y; the class takes [0, 1]. Fix: document the squeeze (formula,
  Smithson & Verkuilen 2006) and warn once naming the counts and pointing to ZOIB / FractionalLogit; for QuantileRegr
  (and the rand kernel's `zero_one_logit_clamp`) as the owner decides (below; results change, NEWS); fix the cookbook
  text and drop the clipping from the fractional-logit chunk. Done when: the F1 and F2 repros warn (no silent +/-34),
  and cookbook and help agree.
  - Owner decision pending: [DECISION-v1.0.6-TODO-367](PENDING_DECISIONS.md#DECISION-v1.0.6-TODO-367) (`InferencePropQuantileRegr` on exact 0/1: Smithson-Verkuilen squeeze, or warn / error?).
  - 2026-12-22: beta regression warns at construction with counts of exact zeros and ones and points to
    endpoint-compatible models. An independent reference fit checks the Smithson–Verkuilen transformation.
    Updated the beta help and removed the fractional-logit cookbook’s unnecessary simulated response clipping.

<a id="todo-152"></a>
<!-- pre-split-id: 1.0.6/368; 2026-11-25 -->

- [x] TODO-152 (added 2026-11-21, agent, owner request; docs-scenarios run 44883784401):
  **`InferencePropZeroOneInflatedBetaRegr` returns NA with no warning for exact 1s without 0s and an uncentred
  covariate.**
  Ids: ds-proportion-44883784401-f4.
  Reproduced on HEAD (seed 1): raw age gives CI `NA NA`, `is_nonestimable()` TRUE, no warning; centred age gives
  (0.342, 0.745). Not root-caused (likely an ill-conditioned one-class inflation submodel in
  `R/EDI/R/inference_proportion_zero_one_inflated_beta.R`); seed 3 also gives a finite CI with `is_nonestimable()`
  TRUE (stale flag). Fix: standardize covariates inside the joint fit and back-transform, drop an empty boundary
  submodel, warn when the SE is still unavailable, and keep the flag consistent. Done when: raw and centred
  covariates give the same CI on the repro's seeds 1-6 and `is_nonestimable()` agrees with the CI.
  - **Done 2026-11-28 (agent):** root cause: with no exact 0s the zero submodel is empty and its MLE is at the
    boundary; with raw age the optimizer got there by driving the age slope to about -4 (linear predictor -75 to
    -300), that block of the observed information collapsed to ~1e-33, the C++ LU declared the joint information
    singular and returned an all-NA `vcov`, although the beta block (the likelihood factorizes, so the information
    is block diagonal) was fine. Seed 3's stale flag: `compute_estimate()` flagged the NA `vcov` SE while
    `get_standard_error()` got a finite SE from the observed-information rung. Fix (R only, no C++ change), in
    `R/EDI/R/inference_proportion_zero_one_inflated_beta.R`: new private `zoib_fit_standardized()` centres and
    scales covariates for the joint fit and maps params, vcov and information back; holds an empty zero or one
    submodel fixed at intercept -30, slopes 0; falls back to the inverse of the beta block when the joint inversion
    fails. `generate_mod()` and the reusable bootstrap worker's fast path both use it (so they still agree
    exactly). `compute_estimate()` tries the observed-information SE before flagging and warns once per fit when
    the SE is still unavailable. Repro seeds 1-6: raw and centred CIs agree to <1e-12 and `is_nonestimable()` is
    FALSE; the estimate matches `betareg` on interior rows to ~5e-5. Test:
    `R/dev_tests/testthat_bulk/test-zoib-uncentred-covariate-ones-without-zeros-ci-and-flag.R` (50 pass); all
    17 `test-zoib-*.R` pass, including v1.0.7-TODO-98's two. Not changed: the randomization-statistic refits and
    the likelihood-test null fits (`fit_null`) still use the raw-scale C++ call (raw vs centred score/gradient CIs
    differ by ~1e-4 there); with neither 0s nor 1s the estimate is still ~1e-4 from `betareg` (optimizer
    tolerance).

<a id="todo-153"></a>
<!-- pre-split-id: 1.0.6/369; 2026-11-25 -->

- [x] TODO-153 (added 2026-11-21, agent, owner request; docs-scenarios run 44883784401):
  **`InferencePropGCompMeanDiff(variance_fallback_methods = character(0))` loses the point estimate.**
  Ids: ds-proportion-44883784401-f5.
  `shared()` (`R/EDI/R/inference_proportion_gcomp.R:1093-1101`) calls `effects_are_usable(..., estimate_only = FALSE)`
  (`:613-616`), which needs a finite `se_md`; with an empty cascade `set_failed_fit_cache()` wipes `md` (0.1218 with
  `estimate_only = TRUE`, NA otherwise), no warning. The docs (`:30-36`) promise an NA variance only. Fix: keep `md`
  and cache a non-estimable SE with a reason (e.g. `variance_cascade_exhausted`) and a warning. Done when: the repro
  returns 0.1218369 with NA SE/CI and a reason.

<a id="todo-154"></a>
<!-- pre-split-id: 1.0.6/370; 2026-11-25 -->

- [x] TODO-154 (added 2026-11-21, agent, owner request; docs-scenarios run 44883784401):
  **`InferencePropZeroOneInflatedBetaRegr` doesn't check the variables in `model_formula_zero_one`.**
  Ids: ds-proportion-44883784401-f6.
  `initialize()` (`R/EDI/R/inference_proportion_zero_one_inflated_beta.R:130-142`) only runs `assertFormula()` on it;
  `~ bogus` returns NA silently, while the same typo in `model_formula` errors. Fix: also call
  `assertFormulaContext(model_formula_zero_one, ...)` (`helper_additional_asserts.R:28-44`). Done when: the repro errors
  naming `bogus`.

<a id="todo-155"></a>
<!-- pre-split-id: 1.0.6/371; 2026-11-25 -->

- [x] TODO-155 (added 2026-11-21, agent, owner request; docs-scenarios run 44883784401): **`InferencePropGCompMeanDiff`'s
  `"model_based"` variance fallback uses the unscaled Bernoulli information for a fractional response.**
  Ids: ds-proportion-44883784401-f7.
  `resolve_effect_variance()` / `model_based_covariance_matrix()` (`R/EDI/R/inference_proportion_gcomp.R:~786-840`,
  docs `:92-110`) use the binomial Fisher information, which `?InferencePropFractionalLogit` (`:12-20`) calls wrong for
  a fractional y; on the repro it is 2.5 x the sandwich SE. Fix (results change, NEWS): scale by the Pearson
  dispersion and document it. Done when: the `model_based` SE on the repro is about 0.0507 (quasi-binomial delta
  method).
  - Decided 2026-12-06 (owner): scale by the Pearson dispersion, covered by DECISION-v1.1.0-TODO-294k and folded into the HC plan; see [DECISION-v1.0.6-TODO-371](COMPLETED_DECISIONS.md#DECISION-v1.0.6-TODO-371).
  - Verified 2026-12-07 (agent): done. On the finding's repro the `model_based` SE is 0.05072926 (quasi-binomial
    reference 0.05072927; was 0.1174), robust 0.04713472 unchanged. `tests/testthat/test-prop-gcomp-model-based-fallback-se-dispersion-scaled.R`
    passes (22) against the installed build of 3b40f987; NEWS entry present.

<a id="todo-156"></a>
<!-- pre-split-id: 1.0.6/372; 2026-11-25 -->

- [x] TODO-156 (added 2026-11-21, agent, owner request; docs-scenarios run 44883784401): **The quantile classes offer a
  jackknife that is NA on clean data, and the warning blames separation.**
  Ids: ds-proportion-44883784401-f9.
  `InferencePropQuantileRegr`'s jackknife is NA on interior data with the generic "separation" reason
  (`R/EDI/R/inference_all_abstract_jackknife.R:590-591`, trigger `:678`); the delete-1 jackknife is not consistent for
  sample quantiles anyway. Fix: drop the jackknife capability for the Contin/Prop/KK quantile classes and update the
  small-sample table, or keep it with a quantile-specific reason; reword the generic text so separation is one
  possible cause. Done when: the repro either doesn't offer the jackknife or warns without mentioning separation.
  - **Done 2026-11-27 (agent):** the `Jackknife` component is dropped from all six quantile classes (class
    definitions and `inference_class_registry.R`); BCa keeps its acceleration jackknife (NonparametricBootstrap's
    helper; B = 501 BCa CI checked finite). The `jackknife_extreme_summary` / `..._extreme_finite_estimates` text now
    lists separation as one possible cause. Test: `tests/testthat/test-quantile-classes-offer-no-jackknife.R` (48 pass);
    registry, wiring, capability, Rd-link and quantile test files rerun, 0 failures. Still to do on the owner's side:
    roxygen (the six Rd pages and their small-sample tables still list the jackknife) and `drift_artifacts.sh
    regenerate` (`capability_matrix.csv/json`, `public_api_inventory.csv` still list it).
  - Decided 2026-12-03 (owner): keep the jackknife dropped from the six quantile classes; see [DECISION-v1.0.7-TODO-156](COMPLETED_DECISIONS.md#DECISION-v1.0.7-TODO-156).

<a id="todo-157"></a>
<!-- pre-split-id: 1.0.6/373; 2026-11-25 -->

- [x] TODO-157 (added 2026-11-21, agent; found by the v1.0.6-TODO-209 fix): **`InferenceIncidKKGEE` can never return a
  randomization p-value.** The KK GEE mixin's `compute_rand_two_sided_pval` override
  (`R/EDI/R/inference_mixin_kk_gee_shared.R` ~L125) stops with "not supported for incidence. Use Zhang method." unless
  the design is a rerandomization design, but the class accepts only KK designs, so the call always errors. The base
  method has allowed draw-based incidence p-values since 2026-10-20, so the refusal looks stale. Test either way.
  - Decided 2026-12-03 (owner): (a) drop the stale incidence refusal; `InferenceIncidKKGEE` uses the base draw-based randomization p-value; see [DECISION-v1.0.6-TODO-373](COMPLETED_DECISIONS.md#DECISION-v1.0.6-TODO-373).
  - Done 2026-12-03 (Claude; R only, no rebuild): the refusal in `inference_mixin_kk_gee_shared.R` is removed. Test: the KK GEE
    case in `R/EDI/tests/testthat/test-incidence-randomization-pval-all-designs.R` (finite p at delta = 0 on KK14, nonzero
    delta refused).
  - Status 2026-12-03 (agent): verified. `R/EDI/tests/testthat/test-incidence-randomization-pval-all-designs.R`
    passes 17/17 under `load_all(compile = FALSE)`, including the KK GEE case. Ticked.

<a id="todo-158"></a>
<!-- pre-split-id: 1.0.6/374; 2026-11-25 -->

- [ ] TODO-158 (added 2026-11-21, agent, owner request; found by the R-CMD-check triage of run 44749244495, follow-up to
  v1.0.6-TODO-117 and v1.0.7-TODO-125): **The Newton-decrement L-BFGS finish exposed two optimizer bugs.** (1)
  `fast_stereotype_logit_internal`'s cold start (beta = 0, where the loadings carry no information) sent a loading to
  +-Inf and stopped at a non-optimal boundary point that the old verdict called converged (n = 800, K = 3: neg-loglik
  755.7 vs the MLE 732.7; K = 5: 392.9 vs 269.8). Fix applied in `R/EDI/src/fast_stereotype_logit.cpp` (~L727): with no
  `warm_start_params`, K >= 3 and no caller-fixed gamma, fit with gamma held at 0 first, then release it (the in-kernel
  form of the R layer's `adjcat_two_stage` start, TODO-176). (2) `lbfgs_finish_with_newton_decrement`
  (`R/EDI/src/_helper_functions_core.h` ~L1507) kept the old verdict only when the Hessian was unusable at the first
  check, so a boundary fit (Gaussian LMM with the random-effect SD -> 0) whose damped steps improved the objective and
  then lost positive definiteness was reported as not converged. Fix applied: keep the old verdict whenever the
  Hessian is unusable. Five tests that still assumed the old behaviour were updated (information reuse, ordinal GLMM
  polish flags x2, stereotype multistart, stereotype hessian-allocs fixture). Verified 2026-11-21 by kernel swap
  (stereotype and Gaussian LMM kernels via `sourceCpp`, swapped into the namespace and `package:EDI`):
  `test-rcpp-fitting-equivalence.R` 81/81, `test-stereotype-logit-hessian-allocs.R` 18/18,
  `test-gaussian-lmm-hessian-prealloc.R` 19/19, and all 22 stereotype and 3 Gaussian LMM test files 386 pass / 0 fail.
  Done when, after the owner's rebuild with both patches, R-CMD-check is green on every leg and the v1.0.7-TODO-125 (2)
  probes of the other kernels sharing the finish (ZIP / hurdle, ZOIB, the GLMMs, Weibull frailty, CLMM) pass; the
  header change reaches every L-BFGS kernel, and only these two were swapped.
  - **Verified 2026-11-23 (agent) on the owner's 09:28 build with both patches:** `test-rcpp-fitting-equivalence.R` 81/81,
    `test-stereotype-logit-hessian-allocs.R` 18/18, `test-gaussian-lmm-hessian-prealloc.R` 19/19, and the three other
    files from the run 44749244495 failures pass. Still to confirm on CI after a push: R-CMD-check green on every leg, and
    the v1.0.7-TODO-125 (2) probes of the other kernels that share the finish.
  - Status 2026-12-18 (agent): cannot be confirmed yet. R-CMD-check has failed on every push to `main` since
    2026-12-14 (run 49926957723 on 07f89a8a: ubuntu release `[ FAIL 169 | ... | PASS 57502 ]` plus a "node stack
    overflow"). Nearly all failures are in the robust-SE / likelihood work in progress (e.g. 94 in
    `test-glm-fitters-sandwich-parts.R`, 24 in `test-information-inverse-inference-typed-guards.R`). Two of this TODO's
    own test files fail there:
    - `test-gaussian-lmm-hessian-prealloc.R:87` (warm vs cold start on a sigma_b = 0 boundary fit) already has an
      uncommitted fix in the working tree from another session.
    - `test-stereotype-logit-hessian-allocs.R:82` ("intercept-only model converges (K=4)") reproduces locally on the
      owner's 15:52 build: `converged = FALSE` with gradient norm 3.5e-14, 0 iterations and an information matrix with
      3 zero eigenvalues (`min_eigenvalue_information` NaN). With only a constant column, the loadings are aliased with
      the intercepts, so the fit is not identified. Under DECISION-v1.1.0-TODO-325 (information not positive definite
      means not converged), FALSE is the correct verdict and the test's expectation is stale. Left for the session
      fixing the CI failures, which is editing the neighbouring tests.
    Left: R-CMD-check green on every leg, then the v1.0.7-TODO-125 (2) probes.
  - 2026-12-22: updated the intercept-only stereotype test to require nonconvergence and singular information
    because the intercept aliases the thresholds. It passes with the Gaussian LMM boundary regression on the
    local native build. The latest main R-CMD-check run (50473438813) failed and the successful docs-only
    run (50175117293) skipped the test matrix. All-leg confirmation remains open.

<a id="todo-159"></a>
<!-- pre-split-id: 1.0.6/375; 2026-11-25 -->

- [x] TODO-159 (added 2026-11-21, coordinator, owner request; found by calibration campaign 2026-11-15-e36c7710 (simulated at e36c7710), screen flags after wave 24, confirmation pending): **`InferenceSurvivalWeibullRegr`: Wald / LR / gradient oversized at n = 1000 with `~1`, and score oversized at every n.**
  - Wald / LR / gradient, size and coverage: 4-5 cells each, all `~1`, n = 1000 (FixedBernoulli, FixediBCRD,
    FixedRerandomization at prob_T 0.5 and 0.2, SeqOneByOneRandomBlockSize); worst FixedRerandomization `~1` n = 1000:
    size 0.082 (level 0.05), coverage 0.918.
  - Score, size and coverage: 9 cells at n = 50, 200 and 1000, `~.` and `~1` (FixedBlocking@0.2, FixedOptimal@0.2,
    FixedRerandomization, FixedRerandomization@0.2, FixedBernoulli, FixediBCRD, SeqOneByOneiBCRD,
    SeqOneByOneRandomBlockSize); worst FixedOptimal@0.2 `~.` n = 50: size 0.147 (level 0.1), coverage 0.853.
  - v1.1.0-TODO-188 covers the score test at n = 50 only; these cells fail at large n too, so they are not small-sample.
    Since all four tests fail together at n = 1000 with `~1`, check first whether omitting the DGP covariates misspecifies
    the Weibull model (shape absorbs covariate heterogeneity), as v1.1.0-TODO-174 / -216 found for count models.
  - Repro: `Rscript R/dev_tests/calibration/run_calibration_study.R --response-type survival --design 'DesignFixedRerandomization' --n 1000 --effect null --only InferenceSurvivalWeibullRegr --reps 1:200 --out-dir "$TMPDIR/cal_repro"`. Campaign summary: https://github.com/kapelner/EDI/blob/calibration-results/campaigns/2026-11-15-e36c7710/README.md.
  - Done when: confirmation decides the cells; confirmed ones are fixed, or ruled inherent and documented, with
    calibration_study_accepted.csv rows citing this TODO.
  - Status 2026-11-23 (coordinator): every flagged cell is now decided (wave 29 of campaign 2026-11-15-e36c7710): 32 confirmed failing (2 at n = 200, 30 at n = 1000; Wald 8, score 11, LR 6, gradient 7) and 18 cleared (all 4 at n = 50, 2 at n = 200, 12 at n = 1000). The large-n excess is real, not screening noise: investigate (start with the `~1` misspecification check above).
  - **Investigated 2026-11-27 (agent): real for `~1`, caused by omitted-covariate misspecification, not a code bug;
    `~.` is nominal at n = 1000.** Harness reproduction (`cal_study_potential_outcomes()` + `cal_study_run_design()`,
    source tree under `load_all(compile = FALSE)`; script in the session scratchpad `surv/diag.R`), level 0.05, both
    the campaign's seeds (reps 1:400) and fresh seeds (reps 5001:5500), which the campaign never drew:

    | cell, n = 1000 | reps | Wald = score = LR = gradient | `survreg` LR | robust score / robust Wald |
    |---|---|---|---|---|
    | FixedBernoulli `~1`, campaign seeds | 400 | 0.088 | 0.088 | 0.065 / 0.060 |
    | FixedBernoulli `~1`, fresh seeds | 500 | 0.074 | 0.074 | 0.056 / 0.050 |
    | FixedBernoulli `~.`, campaign / fresh | 400 / 500 | 0.045 / 0.062 | same | 0.045 / 0.068 |
    | FixedRerandomization@0.2 `~1` / `~.`, campaign seeds | 300 | 0.047-0.050 / 0.043-0.060 | 0.047 / 0.053 | 0.040 / 0.073 |

    - Cause: the study's survival data are Weibull in the five covariates (`cal_gen_y()`: shape 1.5, scale
      exp(eta / 1.5)). `~1` drops them, so the marginal times are a Weibull mixture; the fitted shape falls to 1.12
      (1.51 under `~.`), and the model-based information for beta_T no longer equals the variance of its score,
      even under the sharp null with randomized treatment (the Weibull AFT is not a canonical GLM, so the
      treatment-only fit is not robust). A sandwich (Kent 1982 / Boos 1992) score test and `survreg(robust = TRUE)`
      Wald on the same fits bring it back to 0.050-0.056. Covariate-balancing designs mask it
      (Rerandomization@0.2 `~1` nominal).
    - The class is correct: all four tests reject in exactly the same replicates as `survival::survreg(dist =
      "weibull")` Wald / LR and a hand-coded model-based score test, in every cell. No null-refit, shape-boundary or
      censoring-information problem appears (censoring 32%; the score test uses the observed information, matching
      the hand computation).
    - The n = 50 / 200 score cells are v1.1.0-TODO-188 (small-sample); the `~.` n = 1000 cells did not reproduce on fresh seeds.
  - Decided 2026-12-11 (owner): Temporarily accept the 43 confirmed treatment-only rows whose documented cause is omitted covariates (34 null and 9 power rows). The thresholds are retained and the class help explains the effect. Remove the exceptions when the v1.1.0 robust defaults pass the corresponding calibration.
    See [DECISION-v1.0.7-TODO-159](COMPLETED_DECISIONS.md#DECISION-v1.0.7-TODO-159).

<a id="todo-160"></a>
<!-- pre-split-id: 1.0.6/376; 2026-11-25 -->

- [x] TODO-160 (added 2026-11-21, coordinator, owner request; found by calibration campaign 2026-11-15-e36c7710 (simulated at e36c7710), screen flags after wave 24, confirmation pending): **`InferenceSurvivalGLMMWeibullFrailtyLoggammaOneLik`: Wald / LR / gradient oversized at n = 1000 on KK14 (`~1`).**
  - One cell per test: SeqOneByOneKK14 `~1` n = 1000, size 0.080-0.081 (level 0.0525), coverage 0.919-0.920.
  - v1.1.0-TODO-184 covers Wald at n = 50 and v1.1.0-TODO-256 / -257 the score test; neither covers large n.
  - Repro: `Rscript R/dev_tests/calibration/run_calibration_study.R --response-type survival --design 'DesignSeqOneByOneKK14' --n 1000 --effect null --only InferenceSurvivalGLMMWeibullFrailtyLoggammaOneLik --reps 1:200 --out-dir "$TMPDIR/cal_repro"`. Campaign summary: https://github.com/kapelner/EDI/blob/calibration-results/campaigns/2026-11-15-e36c7710/README.md.
  - Done when: confirmation decides the cell (a single flag may clear); if confirmed, fixed or accepted with rows citing
    this TODO.
  - **Investigated 2026-11-27 (agent): not confirmed on independent seeds; any remaining excess is the `~1`
    misspecification already ruled inherent.** Harness reproduction as in v1.0.7-TODO-159 (scratchpad `surv/diag.R`),
    SeqOneByOneKK14 n = 1000, level 0.05: campaign seeds (reps 1:300) `~1` Wald / score / LR 0.080, gradient 0.077
    (this is the campaign's own draw, so it only reproduces the flag); fresh seeds (reps 5001:5300) `~1` 0.060 for all
    four (MCSE 0.013); `~.` 0.063 / 0.050. Pooled 600 `~1` replicates: 0.070 (MCSE 0.010), 1.7 SE above the 0.0525
    level. Plain Weibull (`survreg`, pairs ignored) on the same data: 0.037 / 0.040 (conservative, as expected on a
    matched design). The frailty z-statistic runs a median 1.15x the plain Weibull one (the within-pair comparison),
    and the frailty model is misspecified under `~1` (pairs share matched covariates, not a log-gamma frailty;
    reservoir singletons carry unmodelled heterogeneity), the mechanism of
    [DECISION-v1.1.0-TODO-184](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-184) (`~1` on matched designs:
    inherent). No code defect found.
  - Decided 2026-12-11 (owner): the ten existing confirmed treatment-only frailty rows document omitted covariates.
    Accept only those rows temporarily under [DECISION-v1.0.7-TODO-159](COMPLETED_DECISIONS.md#DECISION-v1.0.7-TODO-159).
    Retire them after the matching robust defaults pass calibration.

<a id="todo-161"></a>
<!-- pre-split-id: 1.0.6/377; 2026-11-25 -->

- [x] TODO-161 (added 2026-11-21, coordinator, owner request; found by calibration campaign 2026-11-15-e36c7710 (simulated at e36c7710), screen flags after wave 24, confirmation pending): **`InferenceSurvivalDepCensTransformRegr`: score test oversized at n = 1000.**
  - Size: FixedGreedyDOptimal `~.` n = 1000, size 0.075 (level 0.05). Coverage: FixedOptimal@0.2 `~.` n = 50, 0.867
    (level 0.9), and FixedGreedyDOptimal `~.` n = 1000.
  - v1.1.0-TODO-183 covers score / LR at n = 50 only (small-sample); the n = 1000 cell is outside it.
  - Repro: `Rscript R/dev_tests/calibration/run_calibration_study.R --response-type survival --design 'DesignFixedGreedyDOptimal' --n 1000 --effect null --only InferenceSurvivalDepCensTransformRegr --reps 1:200 --out-dir "$TMPDIR/cal_repro"`. Campaign summary: https://github.com/kapelner/EDI/blob/calibration-results/campaigns/2026-11-15-e36c7710/README.md.
  - Done when: confirmation decides the cells; the n = 50 coverage cell can join v1.1.0-TODO-183 if it confirms.
  - **Investigated 2026-11-27 (agent): the n = 1000 cell is not real; it is a seed fluke of the campaign's own draws.**
    Harness reproduction as in v1.0.7-TODO-159 (scratchpad `surv/diag.R`), FixedGreedyDOptimal n = 1000 `~.`, level
    0.05, 500 replicates each: campaign seeds (reps 1:500) score 0.076, Wald 0.076, LR / gradient 0.074, but the
    correctly specified Weibull `survreg` on the same data rejects 0.078 and log-normal `survreg` 0.068, so those draws
    are simply unlucky; fresh seeds (reps 5001:5500): score 0.048, Wald 0.048, LR 0.046, gradient 0.044 (Weibull
    `survreg` 0.044). `~1` is conservative on both (0.028 / 0.032). No class change. The n = 50 coverage cell was not
    rerun; it belongs with v1.1.0-TODO-183 (small-sample) if it confirms.
  - Lesson for confirming screen flags: `run_calibration_study.R --reps 1:R` reuses the campaign's seeds
    (`cal_study_seed(response_type, n, rep)`), so it reproduces the flagged draws instead of testing them; confirm on
    rep ranges the campaign never drew.
  - Checked the final campaign class report: all 978 null cells pass, including the FixedGreedyDOptimal n = 1000
    score size and coverage and the FixedOptimalBlocks prob_T = 0.2 n = 50 score coverage. No exception or code change
    is needed for these flags.

<a id="todo-162"></a>
<!-- pre-split-id: 1.0.6/378; 2026-11-25 -->

- [x] TODO-162 (added 2026-11-21, coordinator, owner request; found by calibration campaign 2026-11-15-e36c7710 (simulated at e36c7710), screen flags after wave 24, confirmation pending): **`InferenceSurvivalCoxPHRegr` and `InferenceSurvivalStratCoxPHRegr`: randomization test oversized at n = 200.**
  - CoxPHRegr: FixedGreedy and FixedGreedyDOptimal `~.` n = 200, size up to 0.075 (level 0.05).
    StratCoxPHRegr: SeqOneByOneEfron `~.` n = 200, size 0.076. Neither class has a calibration TODO.
  - A randomization test is exact under the design, so a confirmed excess is a bug (check the redraw uses the design's
    own randomization, and the Monte Carlo p-value's resolution), not small-sample behaviour.
  - Repro: `Rscript R/dev_tests/calibration/run_calibration_study.R --response-type survival --design 'DesignFixedGreedy' --n 200 --effect null --only InferenceSurvivalCoxPHRegr --reps 1:200 --out-dir "$TMPDIR/cal_repro"` (and `--design 'DesignSeqOneByOneEfron' --only InferenceSurvivalStratCoxPHRegr`). Campaign summary: https://github.com/kapelner/EDI/blob/calibration-results/campaigns/2026-11-15-e36c7710/README.md.
  - Done when: confirmation decides the three cells; confirmed ones are fixed.
  - **Investigated 2026-11-27 (agent): not real; the three cells are screening noise, no code change.** The campaign's
    own confirmation stage (`summary/confirmation_summary.csv`, 5,000 fresh replicates each) cleared all three: size
    0.0528 for FixedGreedy and FixedGreedyDOptimal (p = 0.19) and 0.0532 for StratCox on Efron (p = 0.16). Greedy and
    GreedyDOptimal give the same allocations at the defaults (documented in `design_fixed_greedy_d_optimal.R`), so
    those two "cells" are one set of data flagged twice (identical 264 / 5,000 hits). On current source
    (`load_all(compile = FALSE)`, `cal_study_run_rep()`, 300 fresh confirmation seeds 10001-10300): CoxPH Greedy
    `~.` 0.067, `~1` 0.063; StratCox Efron `~.` 0.057, `~1` 0.067, all within binomial noise of 0.05 (SE 0.013).
    Checks that rule out the suspected mechanisms: the class's 501 reference statistics equal a fresh
    `survival::coxph(Surv(y, d) ~ w_b + X)` per draw to 1e-7 (same draws, same p-value; no warm-start, cache or
    dropped-draw effect, all 501 finite), and the realized Greedy allocation's Mahalanobis imbalance ranks uniformly
    among the design's own redraws (60 replicates), so the redraws come from the design's randomization.
    Scripts: session scratchpad `t162/harness.R`, `diag.R`, `wrank.R`.

<a id="todo-163"></a>
<!-- pre-split-id: 1.0.6/379; 2026-11-25 -->

- [ ] TODO-163 (added 2026-11-21, coordinator, owner request; found by calibration campaign 2026-11-15-e36c7710 (simulated at e36c7710), screen flags after wave 24, confirmation pending): **`InferencePropQuantileRegr`: Wald oversized at n = 1000, FixedBernoulli prob_T 0.2.**
  - One cell: FixedBernoulli@0.2 `~.` n = 1000, size 0.076 (level 0.05), coverage 0.924. No calibration TODO covers it.
  - Investigate first if it confirms: the quantile-regression sandwich / kernel density bandwidth with about 200
    treated, and the 0/1 boundary of the proportion response.
  - Repro: `Rscript R/dev_tests/calibration/run_calibration_study.R --response-type proportion --design 'DesignFixedBernoulli@prob_T=0.2' --n 1000 --effect null --only InferencePropQuantileRegr --reps 1:200 --out-dir "$TMPDIR/cal_repro"`. Campaign summary: https://github.com/kapelner/EDI/blob/calibration-results/campaigns/2026-11-15-e36c7710/README.md.
  - Done when: confirmation decides the cell; if confirmed, fixed or accepted with rows citing this TODO.
  - **Investigated 2026-11-27 (agent): real but small, and the same cause as v1.0.7-TODO-180** (quantreg's "nid" Wald
    SE in `.extract_se_from_rq_fit()`, `helper_matching.R`, is too small when one arm is small). The campaign's
    confirmation (5,000 fresh replicates) measured size 0.0592 and coverage 0.9408; it was "cleared" only by the
    multiplicity-adjusted confirmation alpha (p = 0.002). Current source, 800 fresh seeds (10001-10800), n = 1000:
    | design (`~.`) | EDI Wald size | SD / nid SE | iid | Bofinger nid (`hs = FALSE`) | ker |
    |---|---|---|---|---|---|
    | Bernoulli@0.2 (~200 treated) | 0.060 | 1.034 | 0.050 (1.026) | 0.046 (0.994) | 0.021 (0.898) |
    | Bernoulli@0.5 | 0.055 | 1.002 | 0.051 | 0.049 | 0.020 |
    (size with that SE, SD/SE in brackets). EDI's estimate equals `quantreg::rq(qlogis(y) ~ w + X)` exactly, so the
    fit is right; the 0/1 boundary is not involved (y is clamped at 1e-4, beta data with phi = 10 rarely get there).
    Across the campaign's n = 1000 `~.` cells the prob_T 0.2 designs sit at 0.055-0.076 and the 0.5 designs at
    0.041-0.058. `~1` at Bernoulli@0.2 was also 0.070 here (SD/SE 1.07; Bofinger 0.066, iid 0.076, ker 0.045).
    The SE helper is not changed here (owner decision pending for v1.0.7-TODO-180, which shares it).
  - Decided 2026-11-27 (owner): accept the cell (shared ruling with v1.0.7-TODO-180), quantreg "nid" SE unchanged; see [DECISION-v1.0.7-TODO-180](COMPLETED_DECISIONS.md#DECISION-v1.0.7-TODO-180).
  - Status 2026-11-27 (agent): two rows in `calibration_study_accepted.csv` cite this TODO (FixedBernoulli@0.2, wald,
    `~.`, n = 1000, null: size 0.105, coverage 0.895). Stays open while those rows cite it.
  - Rechecked 2026-12-22 in campaign `2026-12-16-07f89a8a`, wave 20 (results commit `2d95db5`): the target
    cell completed 1,000 reps with size 0.076 and coverage 0.924, within its two owner-approved thresholds.
    Wave 22 (results commit `9897d0a`) reports the same 1,000 reps. Both acceptance rows remain active.

<a id="todo-164"></a>
<!-- pre-split-id: 1.0.6/381; 2026-11-25 -->

- [ ] TODO-164 (added 2026-11-21, owner request; from the `pkg-size` budget report, issue #66): **The R CMD check
  test phase got 36-60% slower on five of the six CRAN legs.** At commit `626f9964`, `tests_s` against the 8-week
  median: macos-latest-release 11.0 min vs 416 s (+59%), ubuntu-latest-devel 561 vs 351 s (+60%),
  ubuntu-latest-oldrel-1 507 vs 329 s (+54%), ubuntu-latest-release 463 vs 324 s (+43%), windows-latest-release
  15.0 vs 11.0 min (+36%); the run before (`8d8c5f78`) had macos at 13.0 min. Install, examples and total check time
  are within budget, so the growth is in `tests/testthat`. Find which test files grew (per-file timings from the
  check logs of a run before and after the jump), and either speed them up, move them to the bulk suite, or accept
  the new baseline with a reason here. Done when: the next budget run shows no `tests_s` flag, or the accepted new
  baseline is recorded.
  - Update 2026-11-23 (coordinator, owner request; budget run 45131875338 at `38d1b90a`, issue #66): macos-latest-release
    `tests_s` 15.0 min vs 446 s (+102%) and, new, total `check_s` 55.6 vs 41.7 min (+33%, the first `check_s` flag; it
    follows from the test phase, since install and examples are within budget); ubuntu-latest-oldrel-1 `tests_s` 560 vs
    405 s (+38%); the other legs' `tests_s` are back within budget. The source tarball grew to 3.07 MB (3.09 MB on
    Windows) from 2.80 MB at `01ee435d` (8-week median 2.75 MB): under the 4 MB warning, but find what added ~0.3 MB
    when looking at this TODO.
  - Status 2026-12-18 (agent): worse. Budget job of R-CMD-check run 49926957723 (07f89a8a): tarball 4.88 MB (CRAN limit
    5 MB), macOS `tests_s` 38.0 min (median 15.0), `check_s` 95.5 min. Growth since late November is spread over tests
    (+174 files, mostly robust-SE goldens), R, src, man and the v1.0.7-TODO-16 table (details in the decision). Done:
    the table now ships as `inst/extdata/calibration_measured.csv.xz` (xz -9e, 231 kB instead of 358 kB, same CSV
    text). The exporter writes xz, both readers use the new name, and `release.md` is updated. Both bulk tests that
    read it pass (65 + 62 expectations).
  - Owner decision pending: [DECISION-v1.0.7-TODO-164](PENDING_DECISIONS.md#DECISION-v1.0.7-TODO-164) (which test suites
    leave the shipped tests to get the tarball and check time back within budget).

<a id="todo-165"></a>
<!-- pre-split-id: 1.0.6/382; 2026-11-25 -->

- [x] TODO-165 (added 2026-11-21, owner request; from the `ci-self-check` audit, issue #20): **Eight workflows now take
  1.6-3.4x their 8-week median.** calibration-study 384 vs 114 min (ci-self-check-m17a2fb9e), audit-results-freshness
  113 vs 56 (ci-self-check-m4736ea4b), audit-python-vulns 103 vs 54 (ci-self-check-med42e85a), audit-generated-drift
  91 vs 47 (ci-self-check-md410b94c), audit-dead-code 134 vs 82 (ci-self-check-m03e51a70), audit-dependency-license 77
  vs 41 (ci-self-check-m6bcbb195), audit-ci-self-check 59 vs 35 (ci-self-check-m45af0b31), audit-allowlist-hygiene 50
  vs 29 (ci-self-check-m7f0b680b). Most medians rest on only 3 earlier runs, and several audits that rarely build EDI
  (python-vulns, dependency-license) roughly doubled together, which points at a shared step (package install or
  cache miss) rather than each audit's own work. Compare step timings of one slow and one normal run per workflow;
  fix the shared cause, or accept the new baseline here per workflow. Done when: the next ci-self-check run reports
  none of these ids, or each is accepted with a reason.

  - Accepted 2026-12-04 for the compared runs. GitHub Actions job timings show that the audit excess
    occurred mostly between jobs. The scheduled and manual runs have different baselines.

    | Workflow | Slow run / comparison | Reason for accepting the elapsed time |
    | --- | --- | --- |
    | calibration-study | 44677605078 / 43736391291 | The 262-job confirmation wave used 86.5 shard-step hours. The 261-job earlier wave used 3.1 because most jobs did no shard work. The slow wave hit the build cache. |
    | audit-results-freshness | 44358341342 / 44048313340 | The gap between jobs was 74 vs 33 minutes. Prepare and finish together took 90 vs 68 seconds. |
    | audit-python-vulns | 44358313949 / 44048295246 | The gap between jobs was 78 vs 32 minutes. The mechanical step took 8 seconds in both runs. |
    | audit-generated-drift | 44358277307 / 44048276794 | The gap between jobs was 73 vs 26 minutes. The R dependency step took 61 vs 50 seconds. |
    | audit-dead-code | 44358245826 / 44173431441 | Prepare and finish each took less than a minute. The three agent steps took 94 vs 92 seconds, with most elapsed time between jobs. |
    | audit-dependency-license | 44358253079 / 44048267640 | The gap between jobs was 63 vs 23 minutes. The mechanical step took 34 vs 35 seconds. |
    | audit-ci-self-check | 44358224033 / 44173419574 | The gap between jobs was 49 vs 22 minutes. The mechanical step took 44 vs 47 seconds. |
    | audit-allowlist-hygiene | 44358218249 / 44048243211 | The gap between jobs was 47 vs 16 minutes. Prepare and finish together took 73 vs 59 seconds. |


<a id="todo-166"></a>
<!-- pre-split-id: 1.0.6/383; 2026-11-25 -->

- [x] TODO-166 (added 2026-11-21, owner request; from the algorithm-audit drift report, issue #55): **Re-look at
  algorithm-audit row R (exact discrete nulls and enumeration), reviewed 2026-10-22.** Commit `8d8c5f78` (2026-11-20)
  changed its kernels (`R/EDI/R/inference_helpers_zhang.R`, `R/EDI/src/zhang_exact_speedups.cpp`). Follow
  `metadata/new_feature_plans/v1_0_5/algorithm_audit_runbook.md` for the row: check the change keeps the
  row's chosen algorithm and its comparator agreement, then update the row's `reviewed` date. Done when: the drift
  report lists no commits for row R.
  - 2026-12-03: reviewed the four flagged commits. Vectorizing Zhang's minimum-likelihood calculation
    and using its tail bound in the CI search preserve the exact component distributions and rule;
    scalar binomial/Fisher, Zhang p-value/CI, vector bound, and exact Jonckheere–Terpstra reference
    files passed. Updated row R's review date and confirmed that the offline drift report no
    longer lists row R.
  - **Reviewed 2026-12-09 (owner approved):** inspected `8d8c5f78` (2026-11-20) plus the two follow-up Row R commits
    `297cae6d` and `83e092b7` (2026-11-21), all in `inference_helpers_zhang.R` and `zhang_exact_speedups.cpp`
    (`v1.0.6-TODO-285`). All three are bit-identical speedups to the Zhang exact CI hull scan (C++ minimum-likelihood
    vectorized scan + exact tail-bound cutoff `t_cut`, FMA-fusion guard for `-march=native` parity with R rounding, and
    exact post-mode `long double` no-op tail truncation + C++ tail-bound combiner). Algorithm, estimand, and comparator
    agreement are unchanged. Updated Row R's `reviewed` date to `2026-12-09` in `algorithm_audit_row_map.json`, closed
    issue #55, and verified `algorithm_audit_drift.py --offline` lists no commits for Row R and `--release-gate` passes.

<a id="todo-167"></a>
<!-- pre-split-id: 1.0.6/384; 2026-11-25 -->

- [x] TODO-167 (added 2026-11-21, coordinator; found by the rand warm-start chaining study, see
  `metadata/audits/research_findings/2026-11-21-rand-warm-start-chaining-timing.md`):
  **`InferenceIncidKKCondLogitGLMMOneLik` randomization replicates disagree with a fresh fit and go NA silently.**
  On n = 150 `DesignFixedBinaryMatch` (75 pairs), r = 400, `num_cores = 1`: (1) the reused-worker statistic matches the
  observed estimate on the original assignment, but on permuted assignments 58 of 60 replicates differ from a fresh
  `compute_estimate()` on the permuted design (same y, X, pairs) by more than 1e-3, up to 0.44 (correlation 0.90);
  the same check on `InferenceCountKKGLMM` matches to 3e-9. First suspect: a per-draw cache (clogit / reservoir split,
  pair data) that the worker does not refresh. (2) With the full-data base warm start (v1.0.6-TODO-25) 43 of 400
  replicates are NA with no warning (7 with the old chaining, 0 of 60 with warm starts off); `na.rm` drops them and
  the p-value moves (0.112 vs 0.102). Example: on the mirrored assignment `1 - w` the worker returns NA while a fresh
  fit gives -0.6247. Fix (1) first, then check whether (2) remains; the randomization p-value of this class is
  unreliable until then. Test: worker replicate equals a fresh fit on several permuted draws, and no silent NA.

  - Verified 2026-12-04 on the current discordant-pair plus reservoir logistic likelihood. No randomization
    code change was needed. At n = 150 with 75 pairs and one core, all 400 draws were finite. The first 60
    draws, including the original and mirrored assignments, agreed with fresh fits to 1.11e-8 in absolute
    error. Added a 24-draw regression that compares the public worker distribution with fresh assignments.


<a id="todo-168"></a>
<!-- pre-split-id: 1.0.6/408; 2026-11-25 -->

- [x] TODO-168 (added 2026-11-22, coordinator, owner request; found by calibration campaign 2026-11-15-e36c7710 (simulated at e36c7710), screen flags after wave 27): **Ordinal randomization tests oversized in one shared cell, SeqOneByOneiBCRD prob_T 0.2, n = 50.**
  - `rand` size in SeqOneByOneiBCRD@0.2 `~.` n = 50: `InferenceOrdinalAdjCatLogitRegr` 0.074, `InferenceOrdinalCloglogRegr`
    0.074, `InferenceOrdinalContRatioRegr` 0.074, `InferenceOrdinalGCompMeanDiff` 0.079 (level 0.05); GCompMeanDiff also
    FixedBinaryMatch `~1` n = 50. No calibration TODO covers these.
  - Four classes share the same data in this cell and fail together, so suspect the design's redraws (iBCRD at prob_T
    0.2 and n = 50, sequential) or the Monte Carlo p-value rather than the classes. A randomization test is exact under
    the design, so a confirmed excess is a bug.
  - Repro: `Rscript R/dev_tests/calibration/run_calibration_study.R --response-type ordinal --design 'DesignSeqOneByOneiBCRD@prob_T=0.2' --n 50 --effect null --only InferenceOrdinalGCompMeanDiff --reps 1:200 --out-dir "$TMPDIR/cal_repro"`. Campaign summary: https://github.com/kapelner/EDI/blob/calibration-results/campaigns/2026-11-15-e36c7710/README.md.
  - Done when: confirmation decides the cells; confirmed ones are fixed.
  - Status 2026-11-23 (coordinator): wave 29 of campaign 2026-11-15-e36c7710: `InferenceOrdinalAdjCatLogitRegr` cleared by confirmation; `InferenceOrdinalCloglogRegr` (1 cell), `InferenceOrdinalContRatioRegr` (1) and `InferenceOrdinalGCompMeanDiff` (2) still pending confirmation.
  - Status 2026-11-23 (coordinator), wave 30 of campaign 2026-11-15-e36c7710: `InferenceOrdinalCloglogRegr` and `InferenceOrdinalContRatioRegr` cleared by confirmation (after `InferenceOrdinalAdjCatLogitRegr` in wave 29), and so did `InferenceOrdinalGCompMeanDiff` on FixedBinaryMatch `~1`. One cell left, pending: `InferenceOrdinalGCompMeanDiff` on SeqOneByOneiBCRD@0.2 `~.` n = 50, size 0.079 (level 0.05). Close this TODO if it clears too.
  - Done 2026-11-27 (agent): **no bug; a screen false positive, every cell cleared by confirmation.** The campaign's
    `confirmation_summary.csv` (calibration-results branch, 5,000 fresh replicates per cell, reps 10001+) gives rand size
    in SeqOneByOneiBCRD@0.2 `~.` n = 50: GCompMeanDiff 0.0528 (p 0.19), AdjCatLogit 0.0534, Cloglog 0.0502, ContRatio
    0.0546, OrderedProbit 0.0522, PropOdds 0.0512, PartialPropOdds 0.051 (StereotypeLogit still pending). The classes
    failed together because they share one event: the same 1,000 screen datasets and, unseeded, the same design-cached
    reference draws per replicate. Design checked on the working tree (`load_all(compile = FALSE)`, scripts
    `$TMPDIR/t168/law.R`, `pos.R`): `assign_wt()` and `draw_ws_raw()` both fix n_T = round(50 * 0.2) = 10 (all 1,000
    screen replicates had n_T = 10), the redraw is a uniform permutation of 10 treated, the same law as the realized
    allocation; per-position P(w_t = 1) realized vs 0.2: chi-square p 0.08 on the screen's 1,000 replicates (one
    position at z = 4.2) and 0.87 on 4,000 confirmation-seed replicates. A mean-difference rand test on the screen's
    own 1,000 datasets and design redraws (r = 501) has size 0.049 (old b/r rule) / 0.045 ((b+1)/(B+1)), so neither the
    design nor the p-value rule inflates this cell; at r = 501 the campaign's pre-v1.2.0-TODO-207 rule was ~5.2% exact.

<a id="todo-169"></a>
<!-- pre-split-id: 1.0.6/412; 2026-11-25 -->

- [x] TODO-169 (added 2026-11-23, coordinator, owner request; found by calibration campaign 2026-11-15-e36c7710 (simulated at e36c7710), wave 29): **`InferenceOrdinalCauchitRegr`: score / LR / gradient oversized, confirmed at n = 50, 200 and 1000.**
  - Wave 29: 28 cells confirmed failing (18 at n = 50, 10 at n = 1000), 10 cleared, 87 pending, across many designs
    and both allocations.
  - Worst confirmed: score at n = 50, size 0.170 / 0.167 / 0.166 (level 0.1) on FixedGreedy@0.2, FixedRerandomization@0.2,
    FixedOptimal@0.2, and 0.13-0.14 at prob_T 0.5 (SeqOneByOneBernoulli, SPBR, Efron, KK14, FixedOptimalBlocks,
    FixedBinaryMatch); LR and gradient at n = 1000, FixediBCRD@0.2 `~.`, size about 0.070 (level 0.05). Wald fails at
    n = 1000 too (SeqOneByOneRandomBlockSize@0.2, 0.082, pending).
  - v1.1.0-TODO-181 covers the likelihood tests at n = 50 as small-sample; the n = 1000 failures are outside it, so
    either the cauchit fit or its information is off, not only small-n asymptotics. Investigate first: observed vs
    expected information for the cauchit link (heavy tails make the expected information a poor fit to the curvature);
    convergence and boundary handling of the null fit used by score / LR / gradient; compare against `ordinal::clm(link =
    "cauchit")` on the failing cells. Also check the shared ordinal parametric-bootstrap simulator's sign mismatch
    (owner memory 2026-09-23, root-caused, not fixed; Cauchit among the affected), in case it shares code with these tests.
  - Repro: `Rscript R/dev_tests/calibration/run_calibration_study.R --response-type ordinal --design 'DesignFixediBCRD@prob_T=0.2' --n 1000 --effect null --only InferenceOrdinalCauchitRegr --reps 1:200 --out-dir "$TMPDIR/cal_repro"` (and `--design 'DesignFixedGreedy@prob_T=0.2' --n 50`). Campaign summary: https://github.com/kapelner/EDI/blob/calibration-results/campaigns/2026-11-15-e36c7710/README.md.
  - Done when: the cause is found and the n = 1000 cells pass, or the owner accepts them with a reason and
    calibration_study_accepted.csv rows citing this TODO; the n = 50 cells can stay under v1.1.0-TODO-181 if that is the cause.
  - Status 2026-11-23 (coordinator), wave 30 of campaign 2026-11-15-e36c7710: 82 cells confirmed failing (score 59, gradient 14, LR 9; size and coverage) across n = 50, 200 and 1000. Every Wald cell was cleared by confirmation, so Wald is out of scope (title updated). 6 cells still pending: score / LR / gradient, size and coverage, SeqOneByOneRandomBlockSize prob_T 0.5, n = 1000.
  - Status 2026-11-26 (agent): **not a class bug. The n = 200 / 1000 cells are harness misspecification, the n = 50
    score cells were fixed by v1.0.6-TODO-142, and the rest is small-n (v1.1.0-TODO-181).** 1000 replicates per cell
    on the campaign's seeds (reps 1:1000, `cal_study_run_rep()`'s generator), level 0.05, MCSE 0.007, working tree
    with `load_all(compile = FALSE)`; scripts `$TMPDIR/cauchit169/diag.R` (per-rep class p-values, `ordinal::clm`
    reference, null / full negative log-likelihoods, observed / expected / sandwich score) and `summ.R`.
    - Cause: the study's ordinal data are latent-logistic (`cal_gen_y()`: `eta + rlogis(n)`), so cauchit is
      misspecified, and with covariates (`~.`) a misspecified model's model-based variance is wrong under the null
      (every failing cell is `~.`). FixediBCRD@0.2 n = 1000 `~.`: Wald / score / LR / gradient 0.073 / 0.066 / 0.075 /
      0.076, `clm` LR 0.075, sandwich score 0.049, sandwich Wald 0.049. Same seeds with Cauchy latent errors (correct
      model): 0.049 / 0.048 / 0.051 / 0.051. FixedBinaryMatch n = 200 `~.`: logistic 0.084 / 0.077 / 0.089 / 0.093
      (sandwich score 0.049); Cauchy 0.042 / 0.044 / 0.048 / 0.050. The Wald test is as oversized as LR here,
      although the campaign cleared every Wald cell (not explained; not checked against the campaign's rows).
    - Hypothesis 1 (null fit): ruled out. The class's LR statistic equals `clm`'s within 2e-3 and no replicate's
      rejection differs, in any cell. Its negative log-likelihoods sit a constant ~0.006 (n = 1000) / ~0.0003 (n = 50)
      below `clm`'s in both fits (cancels in LR). Local optima exist at n = 50 (fits differing from `clm` by more than
      0.01: 2 of 1000 replicates on logistic data, 12 of 1000 on Cauchy data, in both directions, up to 0.48), but none
      changes a decision; none at n = 1000.
    - Hypothesis 2 (information): the campaign's pinned commit e36c7710 predates v1.0.6-TODO-142 (2026-11-19), when the
      score test's "fisher" information was still the observed Hessian. FixedGreedy@0.2 n = 50 `~.`: observed-information
      score 0.162 (campaign 0.170), current expected-information score 0.063 (Cauchy data 0.057). So the 55 n = 50 score
      cells pass on the current code; at n = 1000 expected vs observed is 0.066 vs 0.073, neither the cause.
    - Hypothesis 3 (n = 1000 convergence / boundary): ruled out; full and null fits agree with `clm` in all 1000
      replicates, no NA p-values.
    - Hypothesis 4 (`simulate_param_boot_ordinal_y()` sign bug): ruled out; it is called only from
      `simulate_under_lik_null()` (parametric bootstrap / Bartlett), not from the score / LR / gradient path.
    - Left for v1.1.0-TODO-181: n = 50 LR / gradient at FixedGreedy@0.2 are 0.122 / 0.123 on logistic data and
      0.096 / 0.104 on Cauchy data, equal to `clm`'s LR: small-sample, about 10 treated subjects.
    - No package change.
  - Decided 2026-11-27 (owner): (a), give the cauchit class latent-Cauchy calibration data via `CAL_DGP_BY_CLASS`, extended the same day (owner) to `InferenceOrdinalKKCLMMCauchit`; see [DECISION-v1.0.7-TODO-169](COMPLETED_DECISIONS.md#DECISION-v1.0.7-TODO-169).
  - Status 2026-11-27 (agent): rechecked on HEAD (per-rep p-values identical to the 2026-11-26 run). The excess does
    not grow with n: FixediBCRD@0.2 `~.` logistic-data robust / model Wald chi-square ratio 0.80 / 0.88 / 0.89 at
    n = 200 / 1000 / 3000 (1.00 on Cauchy data at n = 3000), and the campaign's 33-design means are 0.068 for all four
    tests, Wald included, at n = 1000. A constant model-variance shortfall under misspecification, not a non-regular
    fit and not a class bug; numbers in the decision.
  - Status 2026-11-27 (agent, ruling implemented; no R/EDI change): `CAL_DGP_BY_CLASS` maps
    `InferenceOrdinalCauchitRegr` to the new dgp `ordinal_cauchit` (`calibration_fast_tier_common.R`,
    `cal_gen_y_variant()`: the default ordinal model with `eta + rcauchy(n)` in place of `rlogis(n)`, same cuts -1, 0, 1
    and effect; no `CAL_DGP_SIGN_EFFECT_SCALE` entry, since the class's own null SD x sqrt(n) on Cauchy data is 3.53 vs the
    ordinal baseline's 3.783). Applies to both the study and the fast tier. The class's 24 rows of
    `calibration_study_truths.csv` were recomputed on Cauchy data (new `--only` flag of `calibrate_study_truths.R`,
    which merges one class's rows; no other row changed): `~.` truths now equal beta_T within MC error (e.g. n = 200
    power50 0.524 vs 0.524), `~1` truths are the marginal cauchit coefficient. Verified with `run_calibration_study.R`
    (`load_all(compile = FALSE)`, 400 reps, campaign seeds, MCSE ~0.011), FixediBCRD@0.2, level 0.05: n = 1000 null `~.`
    Wald / score / LR / gradient 0.048 / 0.045 / 0.050 / 0.050 (`~1` 0.058-0.065, rand 0.060 on the same seeds);
    n = 200 null `~.` 0.040 / 0.032 / 0.050 / 0.050 (`~1` 0.045-0.052); n = 200 power50 coverage of the new truths
    0.935-0.978, power 0.34-0.38 (`~.`). No accepted row cites this TODO, so none changed; the fast-tier cauchit rows
    (v1.1.0-TODO-181, n = 50) were left as they are. Done-when waits for the next campaign: tick when its cauchit
    n = 200 / 1000 cells pass on the new data.
  - Status 2026-11-27 (agent, ruling extended by the owner the same day): `InferenceOrdinalKKCLMMCauchit` is mapped to
    `ordinal_cauchit` too. The harness draws KK classes' responses from the same model as every class (no pair or
    random effect; pairs come from the design), so no KK variant was needed. It has no rows in
    `calibration_study_truths.csv` (matched-only classes never have truths), and `--only` for it now exits with "nothing
    to recompute"; the file is unchanged. Its tests are Wald, rand and rand_score; `rand` refits the CLMM per draw
    (~170 s per replicate at n = 200) and was not rerun, and it does not depend on the response model. 400 reps, campaign
    seeds, n = 200, level 0.05 (MCSE ~0.011), Wald / rand_score size: FixedBinaryMatch `~.` 0.033 / 0.037 on Cauchy data
    vs 0.087 / 0.052 on logistic data (`~1` 0.035 / 0.037 vs 0.037 / 0.037); SeqOneByOneKK14 `~.` 0.055 / 0.045, `~1`
    0.028 / 0.035. FixedBinaryMatch power50: Wald CI coverage of beta_T 0.968 (`~.`; true conditional value under the
    correct model, since there are no truths for KK classes), power 0.50 / 0.48. No accepted row names this class.
  - Same pattern: [DECISION-v1.0.7-TODO-23](COMPLETED_DECISIONS.md#DECISION-v1.0.7-TODO-23) (log-binomial class given
    logistic data), pending at the time, ruled the same way later on 2026-11-27 (dgp `incidence_log`).
  - Status 2026-12-02 (agent, uncommitted): targeted confirmation on independent seeds; the n = 200 / 1000 cells pass on
    the latent-Cauchy data. Working tree under `load_all(compile = FALSE)` (installed `EDI.so`, no `R/EDI/src` change
    pending), `run_calibration_study.R`, null, reps 6001:8000 (2,000 fresh replicates; the 2026-11-26/27 checks and the
    campaign used 1..1,000 and 10001+), Wald / score / LR / gradient (rand left out for time; the KK CLMM class Wald only,
    its rand / rand_score refit per draw and do not depend on the response model). Levels from
    `analyze_calibration_study.R`. Size (MCSE ~0.005), Wald / score / LR / gradient:

    | class, cell | n | level | `~.` | `~.` coverage | `~1` |
    |---|---|---|---|---|---|
    | CauchitRegr FixediBCRD@0.2 | 1000 | 0.0625 (rate) | 0.046 / 0.047 / 0.047 / 0.047 | 0.953-0.954 | 0.044-0.046 |
    | CauchitRegr SeqOneByOneRandomBlockSize@0.2 | 1000 | 0.0625 | 0.054 / 0.052 / 0.055 / 0.055 | 0.945-0.948 | 0.050-0.051 |
    | CauchitRegr FixedBinaryMatch | 200 | 0.0625 | 0.056 / 0.056 / 0.065 / 0.068 | 0.933-0.945 | 0.030-0.034 |
    | CauchitRegr FixedGreedy@0.2 | 50 | 0.10 (cap) | 0.061 / 0.055 / **0.113** / **0.117** | 0.892-0.942 | 0.014-0.053 |
    | KKCLMMCauchit FixedBinaryMatch (Wald) | 200 | 0.10 (unknown) | 0.056 | 0.944 | 0.042 |

    n = 200 / 1000: every cell passes (worst BinaryMatch n = 200 `~.` gradient 0.0675, p = 0.19; LR 0.065, p = 0.33).
    n = 50 FixedGreedy@0.2 (about 10 treated): score 0.055 confirms the v1.0.6-TODO-142 fix (campaign 0.170), but LR /
    gradient stay over the cap (0.113, p = 0.03; 0.117, p = 0.007), as on the campaign seeds (0.096 / 0.104); this is
    the small-sample case this TODO's Done-when leaves to v1.1.0-TODO-181 (no accepted row covers it yet; the next
    campaign may flag it). Not run (time): RandomBlockSize@0.5 n = 1000, FixediBCRD@0.2 n = 200, FixedRerandomization@0.2
    / SeqOneByOneBernoulli n = 50, KKCLMMCauchit on KK14 / KK21.
  - Decided 2026-12-11 (owner): keep this TODO open until the next campaign confirms the affected cells.
    See [DECISION-v1.0.7-TODO-21](COMPLETED_DECISIONS.md#DECISION-v1.0.7-TODO-21).
    The owner also approved the two FixedGreedy@0.2, n = 50, `~.` null-size exceptions. The calibration study ledger
    now uses 0.135 for LR and 0.14 for gradient, tracked under v1.1.0-TODO-181.

### Audit triage sweep, 2026-11-23
Found by the 2026-11-23 sweep of the audit reports and CI runs since 2026-11-21 22:30 UTC.
  - Closed 2026-12-22. On correctly specified latent-Cauchy data in campaign `2026-12-16-07f89a8a`,
    wave 20 (results commit `2d95db5`), all 396 n = 200 and 1000 Cauchit score / LR / gradient cells
    completed with no size or coverage flags. The 48 available KKCLMMCauchit cells at those sizes also
    completed without flags. None of the 198 n = 50 Cauchit score / LR / gradient cells were flagged.

<a id="todo-170"></a>
<!-- pre-split-id: 1.0.6/414; 2026-11-25 -->

- [x] TODO-170 (added 2026-11-23, coordinator, owner request; audit decision `code-duplication-d78867741`
  (`dup-de630ca1589f`), code-duplication run 45037204796, issue #61): **KK21's univariate beta t-statistic does not
  clamp y, so an exact 0 or 1 response freezes phi at its default.** `multivariate_beta_tstat`
  (`R/EDI/src/kk21_weights.cpp` ~L894-972) clamps y inside the beta log-likelihood (`std::max(yi, 1e-12)`,
  `std::min(yi, 1 - 1e-12)`, ~L952-953) and its caller clamps y to [1e-10, 1 - 1e-10] (~L1086-1089).
  `univariate_beta_tstat` (~L412-493) runs the same phi grid without the clamp (~L474-475), and its caller
  `kk21_beta_weights_cpp` (~L595-612) passes y unclamped (the clamp at ~L620 is only in the logit fallback). The design
  accepts proportion responses in [0, 1] inclusive (`design_abstract.R:1152`), so with one y exactly 0 or 1,
  `log(yi)` or `log1p(-yi)` is -inf, the log-likelihood is -inf for every phi, `ll > best_ll` never fires and
  `best_phi` stays at 10.0 instead of the profile-likelihood phi. The t-statistic stays finite, so the logit fallback
  does not run and the KK21 weights change silently. Reached by `DesignSeqOneByOneKK21` / `KK21stepwise` with
  `response_type = "proportion"` and `proportion_use_speedup = FALSE` (`design_seq_one_by_one_KK21.R` ~L436).
  Confirmed by reading HEAD (38d1b90a); not yet run. Fix: clamp y in `kk21_beta_weights_cpp` as the multivariate
  caller does, or share one phi-profile helper between the two functions (see v1.0.7-TODO-54). Test: y with an exact
  0 and 1 gives the same weights as y clamped to [1e-10, 1 - 1e-10], and the profile picks a phi other than 10.
  Changes KK21 weights (and so allocations) on such data; NEWS entry. [C++]

<a id="todo-171"></a>
<!-- pre-split-id: 1.0.6/415; 2026-11-25 -->

- [x] TODO-171 (added 2026-11-23, coordinator, owner request; audit decision `code-duplication-dc86f7ad2`
  (`dup-55ec9b7a429d`), code-duplication run 45037204796, issue #61): **`InferenceIncidModifiedPoisson`'s
  randomization-inference refit swallows timeouts and interrupts.** In
  `compute_treatment_estimate_during_randomization_inference` (`R/EDI/R/inference_incidence_modified_poisson.R`
  ~L142-176) the `tryCatch` around `fast_poisson_regression_cpp` uses `error = function(e) NULL` (~L164), so a time
  or CPU limit raised inside the fit becomes `NA_real_` and the randomization loop continues instead of aborting. The
  count sibling (`inference_count_robust_poisson.R` ~L192-204) rethrows control conditions with
  `if (is_edi_control_condition(e)) stop(e)` (`globals.R` ~L86-92). The incidence copy also omits
  `estimate_only = TRUE` in that refit (a speed difference; check that the warm-start Fisher it stores from
  `res$XtWX` is still valid if it is added). The other `error = function(e) NULL` handlers in the same file (~L229,
  ~L252, ~L266) need the same check. Confirmed by reading HEAD (38d1b90a). Fix: rethrow control conditions as the
  count class does (or use `private$resampling_error_to_na`), pass `estimate_only = TRUE`. Test: with
  `options(EDI.ci_timeout_deadline)` in the past, the randomization p-value / CI aborts with the timeout condition
  instead of returning a value; the randomization distribution is otherwise unchanged on a fixed seed.

<a id="todo-172"></a>
<!-- pre-split-id: 1.0.6/416; 2026-11-25 -->

- [x] TODO-172 (added 2026-11-23, coordinator, owner request; test-bulk-non-cran runs 44958883285 (91ec8e5c) and
  45131875335 (38d1b90a) failed, 45082880097 (29d59ae4) passed): **`test-simulation-worker-result-dispatch-contracts.R`
  fails intermittently in the bulk shard.** `R/dev_tests/testthat_bulk/test-simulation-worker-result-dispatch-contracts.R:181-182`
  ("observational DGP estimands override standard class-based estimands"): `out$errors` has length 1 and
  `out$results_dt$true_estimand` is NULL, for both the stateless and the stateful `custom_dgp`. The test file has not
  changed since be70fd55 (2026-09-18), and between the passing and the latest failing run `simulations_framework.R`
  changed only in roxygen, so the failure looks order-dependent (process state left by an earlier file in the same
  shard; see the `feedback_shard_process_state_poisoning` memory) or random. The other six files that failed in
  44958883285 were fixed on 2026-11-22; this one was not. Plan: (1) print `out$errors` (add it to the expectation's
  `info`) so the next failure names the error; (2) run the file alone and then directly after its shard neighbours (the
  shard-1 file list in the run log), with NOT_CRAN=true, to see whether the order triggers it; (3) fix the leaking
  state or the test. Done when the file passes in the shard on three consecutive bulk runs.

  - Verified 2026-12-04. Commit `d2d0376a` corrected the fixture after run 45131875335: both DGP
    variants had supplied -1/+1 assignments, and `assign_w_to_all_subjects()` requires 0/1. Restoring
    -1 locally reproduced the missing estimand and the recorded `design_build` error for both variants.
    The 0/1 fixture passed three times locally. All 18 shards passed on each of the next
    three completed runs after the last failure (45464178443, 45495083236, 45819278788;
    cancelled runs skipped). Failed assertions now print the worker's error message.


<a id="todo-173"></a>
<!-- pre-split-id: 1.0.6/418; 2026-11-25 -->

- [x] TODO-173 (added 2026-11-23, agent, owner request; code-duplication run 45037204796, issue #56): **Keep a
  code-duplication family's id, verdict and TODO citation when its code is edited.** A family id (`dup-<12 hex>`,
  `.github/scripts/audits/code_duplication.py` ~L341) hashes the two file paths and the normalized text of both
  regions, and each region runs from the jscpd match out to `EXTEND_LINES` (20) past each end. So it survives a pure
  move, but any edit inside or near either copy makes a new id. The family then comes back on issue #56 as a new
  decision, is judged again by Claude (`verdicts.json` is keyed by the id), and needs a new citation in
  v1.0.7-TODO-54. Evidence: the 2026-11-22 run listed 53 new decisions; 19 of them are on a file pair that
  v1.0.7-TODO-54 already cited under an older id, e.g. `design_abstract.R` vs `design_fixed_abstract.R` was
  `code-duplication-d6b10061f` (L405-498 / L90-191) and is now `code-duplication-dc6d70509` (L417-518 / L90-191).
  Fix: when a new family overlaps an earlier one (same file pair and, say, at least half of each region's lines in
  common), carry over the old family's verdict and decision id instead of minting new ones. Record the old-to-new id
  mapping in `verdicts.json` so citations and dismissals keep working. Re-judge only when the overlap is small or
  the structural differences changed. Alternatively, key families by file pair and the enclosing function or R6
  method names. Test: in a fixture, edit one line inside a judged region; the next detect() gives the same decision id
  and no new Claude batch.

  - Verified 2026-12-04. The weekly report retains the verdict and its ID when both regions overlap
    by at least half of each span and the normalized structural differences are unchanged. Ambiguous
    matches and changed structural differences are judged again. `verdicts.json` records content-ID
    aliases; historical verdicts can recover the previous diff from the last audit revision when the
    stored spans authenticate to the old hash. The 32-test audit suite passed, including edited and
    legacy judgments. The separate per-push comparison still matches code at the two Git revisions.


### Follow-ups from the v1.0.6-TODO-228 measurement, 2026-11-23

<a id="todo-174"></a>
<!-- pre-split-id: 1.0.6/419; 2026-11-25 -->

- [x] TODO-174 (added 2026-11-23, agent, from the v1.0.6-TODO-228 measurement): **Several L-BFGS kernels still report
  `converged = TRUE` at a wrong optimum on the colon age x 1000 / age + 1e5 designs.** With the v1.0.6-TODO-117 finish
  on, the Hessian at LBFGSpp's stop is not positive definite, so `lbfgs_finish_with_newton_decrement()` keeps the old
  "stopped before the cap" verdict. Measured (colon, etype 2, Obs vs Lev+5FU, pairs of consecutive rows in time order;
  negLL above the best fit of the same model on the `scale()`d design): `fast_ordinal_clmm_cpp` x1000 treatment 0 (+68),
  +1e5 0 (+65), truth -0.170; `fast_logistic_glmm_cpp` x1000 / +1e5 about -0.23 (+9), truth -0.263;
  `fast_clogit_plus_glmm_cpp` x1000 / +1e5 0 (+40); `fast_weibull_frailty_cpp` x1000 / +1e5 0.080 (+46 / +37), truth 0.347;
  ZINB already known (v1.0.6-TODO-117). `fast_ordinal_glmm_cpp` is also wrong there but reports `converged = FALSE`.
  Fix candidates: report not converged when the rule cannot judge a point that is far from stationary (e.g. a large
  relative gradient), retry from an internally column-scaled problem (the v1.0.6-TODO-112 Weibull approach), or use
  the expected information when the observed one is not PD. Repro scripts: the v1.0.6-TODO-228 session scratch
  (`colon.R`, not committed); the TODO-410 measurement note has the response and grouping construction.

  - 2026-12-04: reproduced on the installed build. The CLMM/ordinal GLMM already reject the two
    poorly scaled fits. Logistic GLMM, stacked conditional-logit/GLMM and Weibull frailty still
    reported convergence with relative gradient norms 0.060 to 1030, versus 0.009 or less on the
    raw/scaled controls. The shared L-BFGS fallback now refuses a relative gradient above 0.05
    when curvature cannot certify the stop, including when Hessian evaluation throws. Added a
    native test for both sides of the rule. The updated kernels and native test need a rebuild.
  - Verified 2026-12-06: On the rebuilt EDI, logistic GLMM, stacked conditional-logit/GLMM, Weibull frailty, CLMM and ordinal GLMM
    converged on all 10 raw and standardized controls and rejected convergence on all 10 poorly scaled colon fits.
    The standalone Catch2 test was not run.

<a id="todo-175"></a>
<!-- pre-split-id: 1.0.6/420; 2026-11-25 -->

- [x] TODO-175 (added 2026-11-23, agent, from the v1.0.6-TODO-228 measurement): **The ZINB NaN rescue spends 12 Newton
  steps on a fit that is thrown away.** On the benchmark `InferenceCountZeroInflatedNegBin` fixture (Poisson data, so
  theta goes to its boundary) the full ZINB L-BFGS run ends non-finite, `optimize_likelihood_lbfgs` retries the
  damped-Newton finish from the start (gradient norm 669, 13 numerical Hessians, 12 steps), the rescue fails the rule,
  and the kernel falls back to the reduced model anyway: fit time 12.2 -> 24.2 ms for no change in the result. Skip the
  rescue when the start is far from stationary, or cap its steps, and check that the TODO-169 NegBin rescue cases
  (smart cold start, age x 1000 / + 1e5) still succeed.
  - 2026-12-03 source review: the non-finite-start guard and the failed-fit Newton rescue
    are separate. ZINB and the known two-step NegBin rescues still share the latter.
    The gradient norm scales with the design, so a global norm cutoff would risk
    dropping the known scaled NegBin successes. A ZINB-specific budget needs
    comparison of full and reduced fits on the Poisson fixture and finite full-fit
    controls on an approved native build; no cutoff applied.
  - Status 2026-12-18 (agent): unchanged. The rescue lives in the shared `optimize_likelihood_lbfgs()`
    (`_helper_functions_core.h`, the "non-finite L-BFGS run" branch), which every L-BFGS kernel inlines. A ZINB-only
    budget needs a caller flag threaded through ZINB's three `optimize_likelihood` calls (`fast_zinb.cpp`). Deciding
    it needs the rescue's success rate on ZINB, which only an instrumented native build can count: a kernel swap
    of `fast_zinb.cpp` would still link the installed `EDI.so`'s inline copy of the optimizer.
  - Closed 2026-12-18 (agent): measured, and not needed. The status above was wrong about the swap: `optimize_likelihood_lbfgs()`
    is a template, so a `sourceCpp` copy of `fast_zinb.cpp` built against an instrumented copy of
    `_helper_functions_core.h` (linked to the owner's 15:52 `EDI.so`) runs its own instance. Counters on the
    non-finite-run rescue (attempts, Newton steps, successes):
    - The benchmark's own fixture (`generate_data(family = "poisson")`, `seed_for_class("InferenceCountZeroInflatedNegBin")`,
      `fast_zinb_cpp(X_bm, X_bm, y_bm, estimate_only = TRUE)` at n = 200 / 500 / 1000): the rescue is never entered.
      The 12-step rescue measured on 2026-11-23 no longer happens on this code.
    - 160 simulated datasets (Poisson, NB, ZINB at n = 200, Poisson at n = 50; 40 each). The kernel alone: 0 attempts.
      Through the class (estimate, Wald and LR p-values): 23 attempts costing 4 Newton steps in total, and 4 of them
      succeeded (all on Poisson data), turning a failed fit into a converged one.
    So the rescue costs almost nothing where it fails and is sometimes what makes a fit succeed. A ZINB cap would
    only lose those successes. No code change; the TODO-169 NegBin rescue cases are untouched.

<a id="todo-176"></a>
<!-- pre-split-id: 1.0.6/421; 2026-11-25 -->

- [x] TODO-176 (added 2026-11-23, agent, from the v1.0.6-TODO-228 measurement): **The benchmark ordinal generators leave
  the middle category empty.** `generate_kk_ordinal_pairs_data()` and the `"ordinal"` branch of `generate_data()` in
  `R/benchmark/benchmark_model_fits.R` set p1 = 1 / (1 + exp(eta - 1)) and p2 = 1 / (1 + exp(eta + 1)) - p1, which is
  always negative, so it is clamped to 1e-6 and y takes only 1 and 3 (199 / 201 on the CLMM pairs fixture). The
  ordinal kernels then fit a boundary model (log spacing of the cutpoints about -13), and `fast_ordinal_glmm_cpp`
  differs from `ordinal::clmm` by 0.38 / 0.18 on those fixtures while matching it to 1e-5 on colon. Fix the
  probabilities (cumulative P(Y <= k) = plogis(alpha_k - eta) with increasing alpha), note that it changes every ordinal
  benchmark dataset and timing, and check the ordinal GLMM vs clmm gap on boundary data separately.

<a id="todo-177"></a>
<!-- pre-split-id: 1.0.6/422; 2026-11-25 -->

- [ ] TODO-177 (added 2026-11-23, agent, from the v1.0.6-TODO-228 measurement; unverified): **Check whether the GLMM
  kernels compute the right likelihood for groups larger than two rows.** In a first colon attempt with groups of 6
  rows, `fast_logistic_glmm_cpp` reported a negLL of 190.7 where `lme4::glmer(nAGQ = 20)` on the same data and model
  gave 200.8 (a better likelihood than the reference, which should not happen for the same model), while
  `fast_gaussian_lmm_cpp` refuses groups larger than 2. KK designs only produce pairs and singletons, but the kernels
  accept any `group_id`. Compare each GLMM kernel (logistic, Poisson, ordinal CLMM / GLMM, hurdle Poisson, frailty)
  with glmer / clmm on groups of 3-6 rows, and either fix the likelihood or reject such groups as the LMM does.

  - Measured 2026-12-04. With 48 groups of 3–6 rows and moderate random intercepts, logistic, both
    ordinal kernels, truncated Poisson and Weibull frailty matched independent normal integration at
    their fitted parameters (absolute NLL error below 2e-9 at 80 nodes). Poisson's largest residual
    was 7.9e-5 at 320 nodes on the six-row fixture. The colon six-row discrepancy is reproducible:
    at the 80-node EDI optimum, NLL is 198.443 by the fixed rule and 206.650 by independent integration.
    At glmer's optimum the integral gives 200.797 (glmer reports 200.835). Evaluating that same point
    at 20, 80 and 320 fixed nodes gives 198.153, 200.576 and 200.796. Reversing row order keeps the
    likelihood unchanged. This is a quadrature accuracy problem at large random-effect SD, with no
    evidence the kernels group the rows incorrectly.
  - Decided 2026-12-11 (owner): Preserve larger-group support and qualify adaptive quadrature for the affected fits.
    The prototype in `R/dev_tests/probe_large_group_adaptive_glmm.R` passed objective, numerical score,
    numerical Hessian and fitted-parameter comparisons with independent integration on five logistic and
    Poisson fixtures with groups of 3 or 6. The largest 80-node fixed-rule NLL discrepancies were 0.0227 for
    logistic and 0.1134 for Poisson. The adaptive discrepancies across both families were at most 5.1e-6
    in NLL, 5.9e-5 in score, 1.9e-4 in Hessian and 3.4e-6 in fitted parameters.
    See [DECISION-v1.0.7-TODO-177](COMPLETED_DECISIONS.md#DECISION-v1.0.7-TODO-177).
  - `R/dev_tests/probe_large_group_quadrature_validation.R` exercises the original colon fixture and
    stressed cumulative-logit, truncated-Poisson, and normal Weibull frailty likelihoods with groups of
    three to six. The adaptive 320-node colon refit had independent NLL 200.7942 and agreed with the
    independent-integration fit to 2.5e-6 in its parameters. At the colon reference fit, 80 adaptive nodes
    missed the objective and score tolerances (errors 1.8e-5 and 1.8e-4). With 160 nodes, errors were
    1.1e-8 in NLL, 2.5e-7 in score, and 2.9e-6 in Hessian. At 320 nodes they fell below 1.5e-13,
    1.5e-10, and 4.7e-7, respectively. The 320-node objective error at the old fixed-rule optimum
    was 3.6e-7.
    At the three other stressed reference fits,
    fixed 80-node NLL errors were approximately 0.304, 8.31, and 0.772, respectively. Mode-centered
    quadrature at 80 nodes reduced those errors below 2e-6. At the generating parameters, existing native
    fixed-node score and Hessian checks also showed material errors for truncated Poisson and frailty
    even at 320 fixed nodes.
  - The installed R and Python fixed-node fits agreed across six kernels and three layouts
    (all singletons, all pairs, and mixed sizes one to six), with the same fixed log random-effect SD and
    80 nodes. Maximum gaps over the 18 comparisons were 3.2e-13 in parameters and 5.7e-13 in NLL.
    This establishes the comparison baseline. Implement the adaptive path and validate its native
    derivatives, fitted parameters, and singleton/pair parity in both bindings before enabling it.
  - Status 2026-12-18 (agent): partly overtaken. v1.1.0-TODO-324 (2026-12-15) added mode-centred adaptive
    Gauss-Hermite with exact centre / scale gradients as shared helpers (`adaptive_gh_centre()`,
    `adaptive_gh_centre_derivatives()` in `src/_glmm_engine.h`). Under DECISION-v1.1.0-TODO-324a (a), the hurdle-Poisson
    GLMM, Poisson GLMM and Weibull frailty kernels now use it (`fast_hurdle_poisson_glmm.cpp`, `fast_poisson_glmm.cpp`,
    `fast_weibull_frailty.cpp`, plus `kk_cluster_sandwich.cpp` and `rand_score_kk_mixed.cpp`). Not yet adaptive: the
    logistic GLMM (`fast_logistic_glmm.cpp`, this TODO's colon fixture, 80-node error 0.0227 in NLL), the ordinal CLMM /
    GLMM (`fast_ordinal_clmm.cpp`, `fast_ordinal_glmm.cpp`; stressed-fixture errors 0.304 / 0.772) and the clogit +
    GLMM kernel (`fast_clogit_plus_glmm.cpp`, 20 hard-coded plain nodes). Left: port the `_glmm_engine.h` adaptive path
    to those three, then the validation above (native derivatives, fitted parameters, singleton / pair parity in R and
    Python), re-pin per DECISION-v1.1.0-TODO-321h, and NEWS.
  - Logistic GLMM done 2026-12-18 (agent; source changed, needs the owner's build). `fast_logistic_glmm.cpp`'s
    objective was rewritten on the Poisson kernel's pattern: mode-centred adaptive rule with relative-accuracy weights
    (`glmm::gauss_hermite_rule_accurate()`), recentred from u = 0 on every evaluation; exact gradient including the
    centre and scale terms (Bernoulli eta-derivatives y - mu, -mu (1 - mu), -mu (1 - mu) (1 - 2 mu)); Hessian by
    central differences of that gradient; per-group score capture through `glmm_sandwich::ClusterScoreCapture`.
    The unused plain-rule `gauss_hermite_rule_log()` was removed. Verified by kernel swap against the 15:52 `EDI.so`:
    - Gradient vs central differences of the new NLL: max error 2.5e-9 (gradient norm 3-8), sigma 0.5-3, 20 and
      80 nodes.
    - NLL vs independent `integrate()` per group (40 groups of 3-6): at the default 20 nodes the error is 7.8e-7
      (sigma 2) and 9.4e-5 (sigma 3), against 5.9e-3 and 1.2e-2 for the old plain rule; at 80 nodes it is at rounding.
    - Fits vs `lme4::glmer(nAGQ = 25)`: groups of 3-6 (sigma 1-3, 6 fits), treatment estimate within 5e-5 (old
      rule off by up to 0.19 at sigma 3); pairs and singletons (12 fits), all coefficients within 6e-5 of glmer (old
      rule off by up to 9e-3 at sigma 2).
    - 7 existing test files (598 expectations: glmer agreement, NLL / score / Hessian references, cluster-sandwich
      parts, warm-start and input guards) pass with the swapped kernel.
    No R inference class calls this kernel (only Python's `edi_kernels.fast_logistic_glmm` and tests), so no R
    result changes. NEWS (Changes that alter results) and the `_core.pyi` docstring updated.
  - Left:
    - The owner's build, then the Python parity check (`probe_large_group_quadrature_parity.py`) on the rebuilt
      wheel.
    - The ordinal CLMM / GLMM and clogit + GLMM kernels. Suggested design: use the adaptive rule only for groups
      larger than 2. KK designs never form those, so the R KK CLMM / clogit results stay bit-identical (the plain
      rule is converged on pairs, 1e-5 SE at SD 1 per the DECISION-v1.1.0-TODO-324a table), while Python and
      direct-kernel callers with larger groups get the corrected integral. That needs, per link (logit, probit,
      cloglog, cauchit), the second and third eta-derivatives of the log category probability and its mixed
      derivatives in the thresholds, for the exact centre-term gradient. The generic `glmm::GLMMObjective` has none
      of these today (its Hessian is numerical).
  - Ordinal GLMM, ordinal CLMM and clogit + GLMM done 2026-12-18 (agent; source changed, needs the owner's build), on
    the suggested design: groups larger than 2 use the adaptive rule, pairs and singletons keep the plain rule.
    - `fast_ordinal_glmm.cpp`: `adaptive_group()`, with analytic row derivatives of the cumulative-logit log
      probability up to third order in eta (`row_derivs()`), and threshold derivatives of the centre by central
      differences at the fixed centre.
    - `fast_ordinal_clmm.cpp` + `_glmm_engine.h`: `OrdinalLikelihood::adaptive_row()` (l, l', l'', l''' in eta and the
      threshold derivatives of l, l', l'' from F, f, f' of the link, with f'' by central difference), and
      `GLMMObjective::adaptive_group_ll()` used by `value()` and `operator()`. `GLMMData` gained the
      relative-accuracy rule `gh_acc`. `adaptive_ok()` keeps cauchit on the plain rule: its group posterior is not
      log-concave, and the adaptive gradient was off by up to 3.6 against central differences.
    - `fast_clogit_plus_glmm.cpp`: `adaptive_group_ll()` for concordant groups larger than 2. They skip the Louis
      Hessian loops, and their Hessian block is central differences of their exact gradient.
    Verified by kernel swap against the 15:52 `EDI.so` (groups of 3-6, sigma 1-3):
    - gradient vs central differences 5e-9 or better for every kernel and adaptive link;
    - clogit Hessian vs differenced gradient 2.4e-10;
    - NLL vs `integrate()` at 20 nodes: ordinal GLMM 1.4e-5 at sigma 3 (plain rule 0.236); CLMM logit 1.1e-5,
      probit 3.0e-4, cloglog 1.1e-3 at sigma 3; clogit + GLMM 6.7e-5.
    - On pairs and singletons, likelihood, score, Hessian and fitted coefficients are bit-identical to the current
      build (ordinal GLMM, clogit), and the CLMM objective reproduces the old fits' reported neg_loglik exactly
      for all four links.
    - Tests with the swapped kernels, 0 failures:
      - ordinal GLMM: 5 files, 571 expectations;
      - CLMM: 10 files, 960 expectations, including the all-links clmm agreement (176) and stationary-fit KKT (327);
      - clogit: 14 files, 530 expectations.
      `test-incid-kk-cond-logit-glmm-migration-golden.R` errors identically with and without the swap (an R-side
      `fit_clogit_reservoir_logit` "attempt to apply non-function" from work in progress elsewhere).
    NEWS (Changes that alter results) records both entries.
  - Left: the owner's build, then the R and Python parity checks on the rebuilt package / wheel
    (`probe_large_group_quadrature_parity.py`), then tick. The cauchit CLMM's large-group accuracy is unchanged:
    a log-concavity-free rule (e.g. multi-mode adaptive or a finer plain rule) would be a separate item.
  - 2026-12-22: the rebuilt R logistic kernel agrees with independent integration on the original six-row-group
    colon fixture (NLL gap 3.54e-10, maximum parameter gap 1.04e-5). The probe checks the adaptive fit against
    the independently integrated optimum. For stressed ordinal, hurdle, and Weibull groups, the rebuilt native
    likelihood, score, and Hessian match the independent reference within 2.81e-7, 6.93e-6, and 1.80e-4. The local Python extension predates these changes. It
    missed the cross-binding NLL tolerance on the Poisson paired fixture by 4.47e-5, so a rebuilt wheel is needed.
  - 2026-12-23 (agent): the move of the logistic GLMM to adaptive quadrature (444db56f) is why
    `python/tests/test_fast_logistic_glmm.py::test_matches_r_fixture` fails `build-wheels` since 2026-12-22. Its stored R
    values were re-pinned on 2026-12-15 with the plain rule. On Linux and macOS only log(sigma) fails, by 1.5e-9 against
    a 1e-9 tolerance, and the rebuilt R package gives the same new value. On Windows the coefficients fail too, by up to
    5.4e-9. Against an independent optimum (trapezoid rule, two grids agreeing to 7e-16) the stored values, the rebuilt R
    values and the Windows coefficients are all within 1.4e-8, about 4e-8 standard errors; the stopping rule allows 1e-6.
    So no value is wrong: the 1e-9 tolerance is tighter than the stopping rule guarantees across platforms. Re-pinning from
    R would fix Linux and macOS but not Windows. Proposed: re-pin, and compare within the stopping rule (for example
    1e-7 absolute); not done, needs the owner's agreement.

<a id="todo-178"></a>
<!-- pre-split-id: 1.0.6/423; 2026-11-25 -->

- [x] TODO-178 (added 2026-11-23, agent; found by the v1.0.6-TODO-230 agent): **`InferenceAsympLik`'s
  `compute_asymp_*()` switch has no `stop()` default**, so a testing type with no branch returns `NULL` (the bug class
  v1.0.6-TODO-208 fixed in the subclasses). Add `stop("Unsupported testing_type: ", ...)` to both switches in
  `R/EDI/R/inference_all_abstract_asymp_lik.R` and sweep the remaining `switch(private$testing_type` sites that lack one
  (v1.0.6-TODO-208's sweep listed abstract_asymp_lik, std_mod_cache, logit, binomial_identity, log_binomial, beta, zoib,
  coxph, strat_cox). `set_testing_type()` validates names today, so this guards against a supported-type list and a
  switch drifting apart. Test: a class whose supported list names a type its switch lacks errors instead of returning
  `NULL` (inject via a test subclass).

<a id="todo-179"></a>
<!-- pre-split-id: 1.0.6/429; 2026-11-25 -->

- [ ] TODO-179 (added 2026-11-25, agent; found by nightly run 45494402590 on cf2beb67): **`InferenceOrdinalStereotypeLogitRegr`
  `asymp_ci` and `asymp_pval` were "equal but not identical" at 2 and 4 cores vs 1, on both fork and mirai, in the
  exhaustive worker-count sweep** (`reproducibility (ubuntu-latest-release)`, `test-aa-fork-...` and
  `test-zz-mirai-worker-count-invariance-registry.R`, 8 failures). The point estimate was identical. The same leg passed
  on a65304eb (run 45467685988) with the same runner image (ubuntu-26.04 20261116) and serial OpenBLAS, and no ordinal
  code changed in between (only e57fb3c5's randomization-CI speedup, which made the earlier classes finish sooner: the
  1-core pass reached the class at +1.0 min instead of +1.5 min). Not reproduced locally (MKL, load_all(compile =
  FALSE)): all three values bit-identical at 1, 2 and 4 cores. Ruled out so far: the C++ fit and
  `loglik_hessian` (serial, no OpenMP region, matrix-vector products only) and the R multistart loop (serial). The
  sweep now prints `all.equal(tolerance = 0)` with a value failure, so a recurrence names the component and size.
  Next: re-run the leg to see whether it recurs; if it does, find what the asymptotic path reads that depends on
  the thread budget or on earlier cases in the same process.
  - Recurred 2026-11-25 on 28e38d3a (nightly run 45561016892): mean relative difference 1.766e-16 (asymp_ci) and
    1.878e-16 (asymp_pval), identical at 2 and 4 cores, fork and mirai. OpenBLAS ruled out: Cholesky and inverse of the
    sweep's exact 8 x 8 information matrix (traced from `chol()`) are bit-identical at 1, 2 and 4 OpenBLAS threads, so
    the last bit moves earlier (the fit's other parameters, or `get_stereotype_logit_hessian_cpp`). Next: on the Ubuntu
    leg, dump the selected fit's full `params` and the information matrix at each core count and compare.
  - Decided 2026-11-25 (owner): both keys become known failures of the sweep (reported, not asserted) for the v1.0.5
    freeze; see [DECISION-v1.0.6-TODO-429](COMPLETED_DECISIONS.md#DECISION-v1.0.6-TODO-429).
  - Done when: the cause is found and fixed and both keys are removed from `worker_invariance_known_failures`.
  - Checked 2026-12-07 (agent; Ubuntu 24.04, R-devel r91033, OpenBLAS 0.3.26 pthread, merged tree under
    `load_all(compile = FALSE)`): not reproduced. Isolated, via the sweep's own `worker_invariance_run_once()` after
    `set_num_cores(1 / 2 / 4)`, `asymp_ci` (-1.8251623612870438, 3.2037095352325524) and `asymp_pval`
    (0.59107552035068944) are bit-identical at every core count, and neither call reaches `par_lapply`. The full
    exhaustive fork sweep (`EDI_EXHAUSTIVE_WORKER_TESTS=true`, 1 / 2 / 4 cores, 2,412 runs) passes 2,784 / 0, run
    twice; the two known keys are not asserted, and testthat swallowed the verbose report, so their `identical`
    flag in that process was not seen. One lead: in the sweep the stereotype `asymp_ci` call took 0.2 s at 1 core and
    0.0 s at 2 and 4, so the later calls may reuse a result cached in the process rather than refit; a last-bit
    difference between a cached and a fresh fit would explain a history-dependent failure. Next: run
    `worker_invariance_sweep("fork")` outside `test_that()` and print the stereotype rows, and look for a
    process-level cache in the stereotype multistart path.
  - Checked 2026-12-18 (agent; owner's 15:52 build, `load_all(compile = FALSE)`): still not reproduced.
    `worker_invariance_run_once()` for estimate / `asymp_ci` / `asymp_pval`, at cores 1, 2, 1, 2 in one process, gives
    bit-identical values every time (CI -1.8251623612870411 / 3.2037095352325506, p 0.591075520350689). The slow
    first call (0.41 s, then 0.02 s) is the one-time lazy-component load. Every run builds a fresh design and object,
    and `inference_ordinal_stereotype_logit.R` keeps no process-level cache (its only `<<-` fills a local candidate
    list). So the cached-result lead does not hold. The nightly log cannot say whether the known keys still differ,
    because testthat swallows the report. `worker_invariance_sweep()` (`helper-worker-count-invariance.R`) now prints
    `[worker-sweep] known failure <key> ...: identical | differs [all.equal at tolerance 0] serial <17 digits> vs
    <17 digits> (dispatched cores: ...)` to stderr for each known-failure comparison (checked locally). Next: read that
    line in the next nightly `reproducibility (ubuntu-latest-release)` log. If both keys are identical on several
    nightlies, remove them from `worker_invariance_known_failures` and tick. If they differ, the digits show which
    component moved.
  - 2026-12-22: the focused registry fixture returned bit-identical CIs and p-values at 1, 2 and 4 cores
    on fork and mirai on the local build. Scheduled nightly run 51014314432 skipped the reproducibility matrix
    at its codebase change gate. The known failures remain until the affected Ubuntu leg provides evidence.
  - Rechecked 2026-12-23: all five reproducibility legs and the cross-leg comparison succeeded in
    [nightly 51289336714](https://github.com/kapelner/EDI/actions/runs/51289336714). The known keys are
    informational, so the green job does not establish bit identity for those particular comparisons.

<a id="todo-180"></a>
<!-- pre-split-id: 1.0.6/430; 2026-11-25 -->

- [ ] TODO-180 (added 2026-11-25, agent, owner request; found by calibration campaign 2026-11-15-e36c7710 (simulated at e36c7710), screen flags after wave 35, confirmation pending): **`InferenceContinQuantileRegr`: Wald CI undercovers the true estimand at power20, n = 200, prob_T 0.2.**
  - Four screen flags (BH q < 0.05, rule rate_check, level 0.95), each over 500 replicates with formula `~.`:
    coverage 0.902 on FixediBCRD@0.2, and 0.912 on FixedGreedy@0.2, FixedGreedyDOptimal@0.2 and SeqOneByOneiBCRD@0.2.
    At prob_T 0.2 and n = 200 only 40 subjects are treated. Confirmation runs on fresh replicates are still pending;
    no QuantileRegr Wald cell at the null has failed.
  - Related: the campaign also reports estimate bias for this class at the null and at power20 (worst -0.171 at
    FixedGreedyDOptimal@0.2, `~1`, n = 200; reported, not gated), and v1.1.0 lists ContinQuantileRegr among the
    null-bias flags just over 0.1 SD. Undercoverage at a non-zero effect plus bias suggests checking the estimand
    (the true quantile treatment effect the campaign computes for the DGP) before the SE.
  - Investigate first: whether `coverage_truth` for this class matches what the fit estimates at a non-zero effect
    (owner memory 2026-09-22: a one-shot MC truth for the quantile classes once cached an implausible value); then the
    Wald SE (the sparsity / density estimate the quantreg-style SE uses) when the treated arm is small (40 subjects).
  - Repro: `Rscript R/dev_tests/calibration/run_calibration_study.R --response-type continuous --design 'DesignFixediBCRD@prob_T=0.2' --n 200 --effect power20 --only InferenceContinQuantileRegr --reps 1:200 --out-dir "$TMPDIR/cal_repro"`. Campaign summary: https://github.com/kapelner/EDI/blob/calibration-results/campaigns/2026-11-15-e36c7710/README.md.
  - Done when: confirmation clears the four cells (close this TODO), or the cause is found and fixed, or the owner
    accepts the cells with a reason and calibration_study_accepted.csv rows citing this TODO.
  - Investigated 2026-11-27 (agent): not the truth (pure shift DGP, so both median effects equal beta_T = 0.15879
    exactly; the table's 0.1615 / 0.1704 are off by 1-5% of the SE). Cause: the quantreg "nid" Wald SE is ~13% too
    small with 40 treated and covariates: iBCRD@0.2 `~.` 500 reps on current source, coverage 0.904 (power20) and 0.910
    (null), SD/SE 1.15, bias -0.06 SD; prob_T 0.5 gives 0.950, SD/SE 1.00; `~1` gives 0.944. The null cells fail
    equally but are held to the relaxed 0.90 at n = 200. Likely shared with v1.0.7-TODO-163 (same SE helper). Note:
    accepted rows are applied only to null cells by `analyze_calibration_study.R`.
  - Decided 2026-11-27 (owner): accept the cells, quantreg "nid" SE unchanged; see [DECISION-v1.0.7-TODO-180](COMPLETED_DECISIONS.md#DECISION-v1.0.7-TODO-180).
  - Status 2026-11-27 (agent): four rows in `calibration_study_accepted.csv` cite this TODO (power20 coverage, wald,
    `~.`, n = 200: FixediBCRD@0.2 at 0.86, FixedGreedy@0.2, FixedGreedyDOptimal@0.2 and SeqOneByOneiBCRD@0.2 at 0.87).
    `analyze_calibration_study.R` now honours accepted rows on power cells (new `effect` column after `n`, default
    "null"; existing verdicts unchanged on campaign 2026-11-15-e36c7710). Stays open while those rows cite it.
  - Rechecked 2026-12-22 in campaign `2026-12-16-07f89a8a`, wave 20 (results commit `2d95db5`): all four
    original power20 coverage cells completed 500 reps and passed at their approved thresholds. Coverage is
    0.902 for FixediBCRD and 0.912 for the other three. By wave 22 (results commit `9897d0a`), all six
    accepted power50 cells also completed 500 replicates, with coverage 0.902–0.914 and no flags.
    The five accepted power80 cells had yet to report. In 200 fresh local replicates per cell
    (seeds 16501–16700), coverage was 0.910–0.940 across the four continuous cells and 0.920
    for the proportion cell. All 15 ledger rows remain in place.
  - Wave 23 (`cd363acd`) also completed all four continuous power80 acceptance cells at 500 finite intervals apiece.
    Coverage was 0.902 for FixediBCRD and 0.912 for the other three. None was flagged. The proportion
    FixedRerandomization power80 cell is still absent from the archived wave. The accepted levels remain in effect.

### Real-data CI jobs (v1.0.7-TODO-102, v1.0.7-TODO-103), first runs, 2026-11-26

First full run of `R/dev_tests/real_data_crash_corpus.R` (v1.0.7-TODO-102), locally against the installed EDI
1.0.5: 254 (trial, outcome) units from 161 trials, 2,371 cases, 11,809 calls. No call raised an unexpected error. Silent
NAs (an NA with no warning) and timeouts (a case over 60 s) are below; every baseline row of either kind cites one of
these TODOs. Repro for any row: `Rscript R/dev_tests/real_data_crash_corpus.R --datasets <dataset> --classes <class>`.

<a id="todo-181"></a>

- [x] TODO-181 (added 2026-11-26, agent; found by v1.0.7-TODO-102's first run): **Silent NA estimates, p-values and CIs
  on very small real trials (n <= 20).** `InferenceContinLin` returns NA for the estimate, the Wald CI and p-value and
  the randomization p-value, with no warning, on 11 trials of 4 to 20 subjects (`asbio::potash`, `lmPerm::Hald17.4`,
  `smbdata::calcium` / `forage` / `heights` / `lupintrial` / `potato` / `tgw` / `voltage`, `SMPracticals::shoe`,
  `SpATS::wheatdata`); `InferenceContinOLS` returns NA Wald output on 7 of them and `InferenceContinQuantileRegr` on all 11.
  Most have p close to n after the arm filter, so the fit may be saturated; an NA is then right, but it should say why
  (a classed warning or a refusal), as other classes do.
  - Done when: each class either estimates on these data or explains its NA, and the corpus baseline rows move from
    `na` to `ok` / `nonestimable`.
  - Done 2026-11-26 (agent, uncommitted), reproduced and verified on HEAD (`load_all(compile = FALSE)`). Cause: the
    fits are saturated after the arm filter (the covariates are design columns such as `Block` / `Plot`, a 10-level
    `boy` factor on `SMPracticals::shoe`). Lin's interacted model needs 2 + 2p columns, so its estimate is NA on all
    11 (reason `linear_model_design_unusable`, already recorded but not shown); OLS keeps the estimate but has no
    residual degrees of freedom on 7, so its HC2 SE is NA; the quantile fit is skipped when rows <= columns (7) or
    its sandwich SE fails (the other 4). These NAs are right; they were silent. Now every call that returns one warns:
    `compute_estimate()` with `edi_estimate_unavailable_warning` (new `edi_estimate_unavailable_na()` in
    `helper_robust_sandwich.R`), the Wald CI / p-value with `edi_wald_unavailable_warning` carrying the fit's reason
    (`linear_model_design_unusable`, `no_residual_degrees_of_freedom`, `quantile_design_no_residual_degrees_of_freedom`,
    `quantile_sandwich_standard_error_unavailable`), on every call like `InferenceSurvivalKMDiff` (v1.0.7-TODO-234)
    via a new `once = FALSE` argument of `edi_wald_unavailable_na()` (default unchanged). Files:
    `helper_robust_sandwich.R`, `inference_continuous_lin.R`, `inference_continuous_ols.R`,
    `inference_continuous_quantile_regr.R` (the shared quantile helpers take an optional `self`; only the continuous
    class passes it, `InferencePropQuantileRegr` is unchanged); test
    `test-small-trial-linear-and-quantile-na-explained.R`. Corpus re-run on HEAD for these 11 trials x 3 classes:
    every estimate and Wald `na` call is now `nonestimable` (Lin 33, OLS 14, QuantileRegr 29); tests: the new file
    (27 expectations) and the 56 test files that use these classes or the NA warnings (4,613 expectations), 0 failures.
  - Still silent: the randomization p-value of Lin (11 trials) and QuantileRegr (7), because the shared path
    (`compute_rand_two_sided_pval` in `inference_all_abstract_rand.R`, the `is_nonestimable("estimate")` and
    non-finite observed-statistic returns) gives NA without a warning for any class whose estimate is NA. Fix it
    there once, for every class; it also covers v1.0.7-TODO-235's randomization rows. Left for that change because
    the file has another session's uncommitted edits. Keep this TODO open until then.
  - 2026-12-03: b00ad7f9 already routes both shared randomization paths through the observed-fit
    refusal warning. Tightened the existing per-call warning regression, which passed. Re-ran
    the 14 relevant trials (420 calls); all 44 cited baseline NAs were resolved (41 explained
    non-estimable calls and three finite results with warnings). Refreshed only those 44 rows.

<a id="todo-234"></a>

- [x] TODO-234 (added 2026-11-26, agent; found by v1.0.7-TODO-102's first run): **`InferenceSurvivalKMDiff` returns
  silent NAs on 29 real survival outcomes.** The asymptotic CI is NA with no warning on 29 outcomes (e.g. `colon`,
  `pbc`, `Gbsg_df`, `collett::tamoxifen` x 5, `cvGEE::aids`, `WA::hfaction_cpx12`), the asymptotic and randomization
  p-values on 10. The class already warns (`edi_km_median_not_reached_warning`) when a median is not reached; these
  paths return NA without it. Check whether the cause is the same (median not reached in one arm) and route it
  through the warning, or find the other cause.
  - Done when: no silent NA from this class in the corpus.
  - Fixed 2026-11-26 (agent, uncommitted), on HEAD via `pkgload::load_all(compile = FALSE)`. Cause: not a missing
    warning but warn-once. The class's two NA warnings fired once per object, so every later call returned the cached
    NA silently, and the corpus calls each method in turn on one object. 17 outcomes: median not reached; the estimate
    warned, the asymptotic CI and p-value and the randomization p-value after it did not. 12 outcomes: both medians
    reached but a Brookmeyer-Crowley bound non-finite; the Wald CI warned (`edi_wald_unavailable_warning`), the Wald
    p-value after it did not (randomization p-values there are finite). Fix in `R/EDI/R/inference_survival_km_diff.R`
    only: `compute_estimate()`, `compute_asymp_confidence_interval()`, `compute_asymp_two_sided_pval()` and
    `compute_rand_two_sided_pval()` (now a wrapper with InferenceRand's formals) re-raise the warning when the fit did
    not just raise it, so each NA-returning call warns exactly once; values unchanged. All 29 outcomes checked: every
    NA carries a warning, none twice. Tests: new `test-km-diff-every-na-call-explains-itself.R` (51 expectations);
    the "once per object" assertion in `test-km-diff-na-warns-with-reason.R` now expects the warning; 14 other test
    files that use the class pass. NEWS entry added; `man/` not regenerated (roxygen text changed).
  - The corpus baseline rows of this class should move from `na` to `nonestimable` once the corpus runs this code
    (the next CI run, or a local run against a HEAD install); the baseline was not edited here.
  - Decided 2026-11-29 (owner): (a), once per call everywhere; see [DECISION-v1.0.7-TODO-234](COMPLETED_DECISIONS.md#DECISION-v1.0.7-TODO-234).
  - Done 2026-11-29 (agent, uncommitted), on HEAD via `pkgload::load_all(compile = FALSE)`: the ruling applied
    package-wide. New call-scoped guard `edi_na_warning_first_in_call()` (`helper_robust_sandwich.R`): a warning's key
    is remembered in the frame of the outermost method of the object on the call stack, so one public call raises a
    given NA warning once (e.g. a CI that calls `compute_estimate()`) and the next call raises it again;
    `edi_warn_procedure_na()` uses it for every warning it emits. Per-object flags removed: `wald_unavailable_warned`
    (and the `once` argument of `edi_wald_unavailable_na()` added by v1.0.7-TODO-181, now always per call; KMDiff's
    resets of it), `rank_test_unavailable_warned`, `lik_test_unavailable_warned` (and log-binomial's reset of it),
    `bootstrap_nonfinite_na_warned` / `rand_bootstrap_nonfinite_na_warned`, `bca_boundary_warned` (BCa boundary and
    unstable), `nonestimable_estimate_warned`, `coxph_nonestimable_warned` (`inference_survival_coxph.R`, warn flags
    only), `hurdle_count_mle_not_finite_warned`, `exact_fisher_inf_warned`, `wald_mle_boundary_warned`
    (log-binomial) and ZOIB's `zoib_se_warning_issued` (now also silent inside resampling). A cached non-estimable
    fit now re-warns when `standard_model_cache_shared()` short-circuits, so every later estimate / Wald call on the
    object says why. Kept (not about an NA result): `treatment_not_identified_warned`
    (DECISION-v1.0.7-TODO-254), `logistic_separation_warned`, `zero_part_separation_warned`,
    `binomial_mle_boundary_warned`, `covariate_dropped_warned`, `cluster_independence_warned`,
    `lik_test_wald_fallback_warned` and `lik_ci_lik_ratio_fallback_warned` (substitutions, not NAs),
    `warned_no_parallel`, `warned_realized_imbalance`, `warn_hardened_column_drop`,
    `no_covariates_left_warning_emitted`, `warned_custom_prob_T_mismatch`, `exact_warned_classes`. Tests: new
    `test-na-result-warns-on-every-call.R` (registry sweep on degenerate trials, every class / method whose NA warns
    warns again on a second call and never twice in one call; bootstrap / randomization calls warn at most once per
    warning, never per draw); 8 test files that pinned once per object updated.

<a id="todo-235"></a>

- [x] TODO-235 (added 2026-11-26, agent; found by v1.0.7-TODO-102's first run): **Silent NAs on real data, other
  classes.** Calls that returned NA with no warning on trials above n = 20, by class (trials in brackets):
  `InferenceSurvivalCoxPHRegr` estimate, Wald and randomization (9: `cgd`, `udca` x 4, `supraclavicular` x 2,
  `BGPhazard::gehan`, `frailtypack::reduce`); `InferenceContinQuantileRegr` (5: `laryngoscope`, `CrossCarry::Water`,
  `coin::rotarod`, `hamlet::orxwide` x 2); `InferenceIncidLogBinomial` Wald CI (8); `InferenceIncidLogRegr`,
  `InferenceIncidProbitRegr` and `InferenceIncidModifiedPoisson` randomization p-value (6, 6, 3);
  `InferenceOrdinalStereotypeLogitRegr` (8); and 1 to 2 trials each for `InferenceContinRobustRegr`,
  `InferenceCountHurdleNegBin` / `HurdlePoisson` / `RobustPoisson` / `ZeroInflatedPoisson`, `InferencePropBetaRegr` /
  `QuantileRegr` / `ZeroOneInflatedBetaRegr`, `InferenceOrdinalGCompMeanDiff`, `InferenceAllSimpleAverageDiff`,
  `InferenceAllSimpleMeanDiffPooledVar`, `InferenceSurvivalRestrictedMeanDiff` / `StratCoxPHRegr` / `WeibullRegr`. The
  full list is the `na` rows of `R/dev_tests/ci/real_data_crash_corpus_baseline.csv` citing this TODO. Split into
  per-class TODOs as causes are found.
  - Done when: each silent NA either becomes a value or carries EDI's explanation.
  - Triage 2026-11-26 (agent), on HEAD via `load_all(compile = FALSE)`, each row rerun with the corpus's call order
    (estimate, Wald p-value, Wald CI, randomization, bootstrap on one object):
    - `InferenceSurvivalCoxPHRegr` (9 trials): fixed the silence. The fit set `coxph_extreme_coefficients` and returned
      NA with no warning; it now warns (`edi_estimate_unavailable_warning`, once per object, naming the diverged
      columns; `R/EDI/R/inference_survival_coxph.R`, test `test-coxph-diverged-coefficient-warns.R`). On 4 of the
      5 checked trials the diverged coefficient is a nuisance covariate, not the treatment: v1.0.7-TODO-240. Its
      later Wald / randomization calls on the same object stay silent (the warn-once pattern, DECISION-v1.0.7-TODO-234).
      Resolved 2026-11-29 by the v1.0.7-TODO-234 change: `coxph_nonestimable_warned` is gone and a cached
      non-estimable fit re-warns, so the later estimate, Wald, randomization and bootstrap calls on the object warn
      (checked on a degenerate all-censored-arm trial).
    - `InferenceIncidLogBinomial` Wald CI (8): warn-once. The Wald p-value warns (MLE on the boundary) and the CI on the
      same object returns the cached NA silently; a fresh object warns. Covered by DECISION-v1.0.7-TODO-234.
      Resolved 2026-11-29 by the v1.0.7-TODO-234 change: `wald_mle_boundary_warned` is gone, so the CI warns too.
    - `InferenceIncidLogRegr` / `ProbitRegr` / `ModifiedPoisson` randomization p-value (6 / 6 / 3): a call-history bug,
      not an NA estimate: v1.0.7-TODO-239.
    - `InferenceOrdinalStereotypeLogitRegr` (8): treatment-only fits are non-estimable by ruling but silent:
      v1.0.7-TODO-241.
    - Still silent after the v1.0.7-TODO-234 change (both calls on one object, no warning), found by its registry
      sweep on the degenerate 12-subject trials of `test-na-result-warns-on-every-call.R` (not the corpus):
      `InferenceAllSimpleAverageDiff` / `SimpleMeanDiffPooledVar` asymptotic CI and p-value on incidence, count and
      ordinal; `InferenceCountHurdleNegBin` estimate, CI and p-value, and the `HurdlePoisson` /
      `ZeroInflatedPoisson` / `ZeroInflatedNegBin` estimate (their Wald CI / p-value do warn); `InferenceIncidGCompRiskDiff`
      / `GCompRiskRatio` estimate, CI and p-value; `InferenceIncidRiskDiff`, `InferenceIncidWald`,
      `InferenceOrdinalRidit` and `InferencePropQuantileRegr` CI and p-value. These are silent NAs, not warn-once.
    - Not yet rechecked on HEAD: `InferenceContinQuantileRegr` on n > 20, `InferenceContinRobustRegr`, the count, proportion
      and other one-or-two-trial rows. They stay here.
    - Corpus loader issues seen on the way (not EDI bugs): `BGPhazard::gehan`'s `cens` is 1 = event, but the loader
      reads a column named `cens...` as 1 = censored, so that case is inverted (it shows 12 events of 42; the
      treatment coefficient runs to 19.6); `strep_tb` keeps `radiologic_6m` (the factor form of the `rad_num` outcome)
      as a covariate, so it predicts `improved` exactly.
  - Done 2026-11-29 (agent, uncommitted; owner request), on HEAD via `pkgload::load_all(compile = FALSE)`. Every NA on
    the list now warns on every call with a named reason (DECISION-v1.0.7-TODO-234); none was a bug with a finite
    answer available, so values are unchanged. Causes and fixes:
    - Wald CI / p-value with no usable standard error (`InferenceAllSimpleAverageDiff` / `SimpleMeanDiffPooledVar` on
      incidence, count and ordinal, `InferenceIncidRiskDiff`, `InferenceIncidWald`, `InferenceOrdinalRidit`; on the
      degenerate trials the outcome is constant in each arm, so every variance-based SE is 0). The shared z / t helpers
      (`compute_z_or_t_ci_from_s_and_df()` / `..._two_sided_pval_...()` and InferenceAsymp's
      `compute_wald_*_impl()`, `inference_all_abstract_asymp.R`) and PooledVar's own methods returned a bare NA; they now
      call the new `edi_wald_na_explained()`, which raises `edi_wald_unavailable_warning` with the reason from the new
      `edi_wald_na_reason()`: `no_outcome_variation_within_arms`, `fewer_than_two_subjects_in_an_arm`,
      `wald_standard_error_zero`, the fit's recorded estimate / SE reason, else `edi_wald_se_na_reason()`. This covers
      every class that uses those helpers. `edi_wald_unavailable_na()` now raises at most one Wald warning per call
      whatever the reason, and the Lin / quantile wrappers check the inputs first, so their own reason is the one shown.
    - NA estimates: `InferenceCountHurdleNegBin` (positive counts do not identify the count-part treatment effect; the
      reason is now `hurdle_negbin_count_treatment_unidentified`, was `hurdle_negbin_fit_unavailable`),
      `HurdlePoisson` / `ZeroInflatedPoisson` / `ZeroInflatedNegBin` (`zero_augmented_count_treatment_unidentified`),
      `InferenceCountRobustPoisson` (covariate fit not converged, quasi-separation: new reasons
      `robust_poisson_fit_not_converged` / `_fit_failed` / `_design_unusable`), `InferenceIncidGCompRiskDiff` /
      `GCompRiskRatio` (complete separation: no finite logistic fit; new reasons `gcomp_outcome_model_fit_unavailable`,
      `gcomp_standardized_effects_unavailable`, `gcomp_standard_error_unavailable`, `gcomp_standardized_effect_not_finite`,
      recorded in `cached_values$estimate_na_reason`). New `edi_estimate_na_explained()` raises
      `edi_estimate_unavailable_warning` unless the fit already explained the NA in that call; wired into
      CountLikelihoodPlumbing's, the zero-augmented, ZINB, RobustPoisson and incidence g-computation `compute_estimate()`.
      The g-computation CI / p-value pass the same reason. ZIP / hurdle Wald NAs now carry the fit's reason
      (`edi_wald_se_na_reason()`) instead of the generic one.
    - `InferencePropQuantileRegr` CI / p-value: the shared quantile helpers now get `self` from this class too
      (reason `quantile_sandwich_standard_error_unavailable` on the degenerate trial).
    - Randomization p-value with an NA observed estimate (corpus `laryngoscope` HurdlePoisson / ZIP): the two early
      returns in `inference_all_abstract_rand.R` now warn (`edi_procedure_na_warning`, procedure "randomization p-value",
      the fit's reason or `randomization_observed_statistic_unavailable`; muffled inside the rand CI searches like the
      other rand p-value NAs). This is the shared fix v1.0.7-TODO-181 asked for, so it also explains Lin's and
      QuantileRegr's randomization NAs; v1.0.7-TODO-181 itself was left for its owner to recheck and tick.
    - Helpers in `helper_robust_sandwich.R`: `edi_na_warning_raised_in_call()`, `edi_wald_na_reason()`,
      `edi_wald_inputs_usable()`, `edi_wald_na_explained()`, `edi_estimate_na_explained()`. Files: those two plus
      `inference_all_simple_mean_diff_pooled_var.R`, `inference_all_abstract_count_likelihood.R`,
      `inference_count_hurdle.R`, `inference_count_zero_augmented_poisson_abstract.R`, `inference_count_zero_inflated.R`,
      `inference_count_robust_poisson.R`, `helper_gcomp.R`, `inference_incidence_gcomp_abstract.R`,
      `inference_continuous_lin.R`, `inference_continuous_quantile_regr.R`, `inference_proportion_quantile_regr.R`.
    - Tests: `test-na-result-warns-on-every-call.R`'s registry sweep no longer skips a first call that returns a silent
      NA (it now fails on any registry class / method whose NA is silent; 63 explained cases, all 12 classes above
      reached), plus a reason test and a no-false-warning test (473 expectations). The 120 test files that use these
      classes or the NA warnings (8,270 expectations) and 46 structural / related files (1,295) pass, 0 failures.
    - Corpus, rerun on HEAD for every baseline row citing this TODO: all 23 move from `na` to `nonestimable`
      (`laryngoscope` x 11 count rows, `InferenceIncidLogBinomial` `asymp_ci` x 11, `cgd` `InferenceSurvivalStratCoxPHRegr`
      `asymp_ci`); the 44 `na` rows citing v1.0.7-TODO-181 also move to `nonestimable`; no `ok` / `warning` row
      regressed. Baseline not rebased. After the DECISION-v1.0.7-TODO-235 ruling (below) the RobustPoisson rows get
      values instead: `laryngoscope` `failures` and `smbdata::beetles` `Eggs` (v1.0.7-TODO-181 rows), all five calls
      each, move to `warning` (estimate 0.078 and -0.054; `na` -> `warning` for estimate / asymp_pval / asymp_ci,
      `nonestimable` -> `warning` for rand_pval / boot_ci); no other RobustPoisson count row changes (70 calls rerun).
  - Decided 2026-11-29 (owner): (b) ending in (c), a non-converged RobustPoisson point fit drops covariates through
    the bootstrap refit's hardened column drop, down to treatment-only; see [DECISION-v1.0.7-TODO-235](COMPLETED_DECISIONS.md#DECISION-v1.0.7-TODO-235).
  - Ruling implemented 2026-11-29 (agent, uncommitted), `inference_count_robust_poisson.R`: `generate_mod()` calls the
    new `robust_poisson_hardened_point_refit()` when the full fit gives no finite treatment coefficient (under
    `harden`, outside resampling). It runs `fit_with_hardened_qr_column_dropping()` with required columns 1, 2 and
    accepts a candidate only with a finite treatment coefficient and no coefficient beyond
    `POISSON_WARM_START_COEF_EDGE` (without that check `laryngoscope` stopped at an 11-column fit that "converged" with
    an intercept of 70 and fitted rates ~0). The kept columns (private `point_fit_cols`, copied into bootstrap workers
    by `duplicate()`) are used by every later fit, the randomization statistic (`best_X_colnames`) and the weighted
    refit (whose required columns are now 1, 2 as well); the index-keyed reduced-design caches are reset. Each public
    call (estimate, Wald CI / p-value, randomization) raises one `edi_covariate_dropped_warning` naming the dropped
    covariates (new `every_call` argument of `edi_warn_covariate_dropped_once()`). `laryngoscope` `failures`: 13
    covariates dropped, 6 kept (age, gender, asa, BMI, Mallampati, attempt1_time); estimate 0.078 (Wald CI -1.16 to
    1.32, p 0.90), equal to `glm.fit` on the reduced design (the treatment-only fit gives 0.79). Test
    `test-robust-poisson-nonconverged-fit-drops-covariates.R` (partial drop equals the direct reduced fit, treatment-only
    endpoint, per-call warning, silent in resampling, converged fits untouched).
  - Decided 2026-11-30 (owner): (c), reject a refit candidate whose smallest fitted mean is below 1e-8 times the
    mean count, instead of one with a coefficient beyond |15|; see [DECISION-v1.0.7-TODO-235b](COMPLETED_DECISIONS.md#DECISION-v1.0.7-TODO-235b).
    Implemented 2026-11-30 (agent, uncommitted): `robust_poisson_fit_on_zero_rate_boundary()` in
    `inference_count_robust_poisson.R`, used by `robust_poisson_hardened_point_refit()`.

<a id="todo-236"></a>

- [x] TODO-236 (added 2026-11-26, agent; found by v1.0.7-TODO-102's first run): **107 real-data cases take over 60 s.**
  With r = B = 49, most are trials of 2,000 to 5,000 subjects: `STAR` (8 outcomes, 7 continuous classes each),
  `clubSandwich::AchievementAwardsRCT`, `tanf`, `causalweight::JC`, `ResumeNames`. Some are small and worth a look
  first: `laryngoscope` (n = 99, 2 cases), `mosaicData::HELPrct` (n = 453, 4), `opt` (n = 809, 7), and one case each
  on `asaur::pharmacoSmoking` (113), `licorice_gargle` (233) and `pbc` (312). Find where the time goes (the
  randomization or bootstrap loop, or a single fit) for the small ones; for the large ones decide whether the corpus
  should cap n lower (`--n-max`) or allow a longer per-case limit.
  - Done when: the small-trial timeouts are explained or fixed, and the corpus's limits are set so that the baseline's
    remaining timeouts are deliberate.
  - Where the time goes (2026-11-26, agent; HEAD via `load_all(compile = FALSE)`, single core, per-call timing and
    Rprof). Two causes, both from missing covariates, explain the small trials that have them (`opt`, `laryngoscope`,
    `mosaicData::HELPrct`, `pbc`) and the incidence timeouts on `clubSandwich::AchievementAwardsRCT`; the same applies
    to `STAR` and `tanf` (28% / 13% of covariate values missing):
    1. The corpus constructs each class in a forked child, but the design's imputed matrix is only built on the first
       `get_X()`; the parent never builds it, so every class's `$new()` re-runs `missRanger`. On `opt` that is ~125 s
       per class (139 covariates, 25% missing) before any fit: `InferenceAllSimpleAverageDiff` spends 138 s in `$new()`
       and under 1 s in its five calls. Fix in the runner: call `des$get_X()` in the parent right after the design is
       built (checked: the forked `InferenceAllSimpleAverageDiff` case then takes 0.6 s). Left to the runner's owner
       (the coordinator is editing `real_data_crash_corpus.R`).
    2. Every rank-deficient bootstrap draw re-imputes too: v1.0.7-TODO-242. On `opt` the OLS percentile bootstrap at
       B = 5 takes 625 s even after the warm-up.
    The trials without missing covariates are slow because of their per-fit cost: `asaur::pharmacoSmoking`
    `InferenceSurvivalDepCensTransformRegr` 0.78 s per fit (B = 49 bootstrap 58 s), `licorice_gargle`
    `InferenceOrdinalStereotypeLogitRegr` 1.4 s per fit (rand 16 s + boot 28 s, ~45 s in all); at n = 2,000 on
    `causalweight::JC`, `InferenceIncidLogBinomial` ~52 s (rand 23 s, boot 27 s) and
    `InferenceIncidBinomialIdentityRiskDiff` ~88 s (each resample ~0.9 s against a 0.35 s base fit). Run alone, the
    other JC incidence classes take 1-5 s per case (`InferenceIncidLogRegr` 2.5 s, `InferenceIncidRiskDiff` 1.3 s), so
    their timeouts in a loaded run were contention, not cost.
  - Decided 2026-11-29 (owner): a 120 s per-case limit, `--n-max` 2,000; see [DECISION-v1.0.7-TODO-236](COMPLETED_DECISIONS.md#DECISION-v1.0.7-TODO-236).
  - Status 2026-11-29 (agent): the ruling is in. The runner's default `--timeout` is 120 (header, `parse_args`), and
    the workflow and `R/dev_tests/ci/README.md` say 120 s; the shard job's `timeout-minutes: 120` stays (the
    slowest shard here, incidence-2, took 14 min wall on 4 cores, ~20 fit-min; the `tanf` unit alone is ~14 min).
    Baseline rebased with the seven CI shards (`--response-types` / `--shard` as in the workflow, `--cores 4` each,
    installed EDI of 2026-11-29 01:04), merged with `--from-results ... --write-baseline`: 11,809 calls, timeouts 125
    calls (25 cases) -> 85 (17 cases). Totals old -> new: ok 10,646 -> 10,701, warning 282 -> 284, nonestimable
    644 -> 646, na 112 -> 93, timeout 125 -> 85, error 0 -> 0. Now within 120 s: `causalweight::JC`
    `InferenceIncidLogBinomial`, `licorice_gargle` `InferenceOrdinalStereotypeLogitRegr`, `tanf`
    `InferenceIncidProbitRegr` and five of the eight `STAR` `InferenceContinLin` outcomes.
    Root causes of the "fast class" timeouts, each run alone on one core with `--timeout 600` (not contention):
    - `STAR` `InferenceContinLin`: ~230 s per case (rand 138 s, boot 88 s), 94% in `qr_reduce_preserve_cols_cpp` on
      every draw: v1.0.7-TODO-251 (15 remaining timeout rows).
    - `tanf` incidence GLMs: quasi-separation from post-assignment covariates makes the hardened column-drop loop run
      ~40 non-converging fits per draw (LogRegr rand 252 s, boot 228 s): v1.1.0-TODO-277 (30 remaining rows).
    - Imputation is not the cause on either: it runs once per (trial, outcome) in the runner's parent before the
      forks (127 s on `STAR` `readk`, 20 s on `tanf`), never per call or per resample.
    Still timing out at 120 s and citing only this TODO, all slow fits rather than bugs found: `InferenceSurvivalDepCensTransformRegr`
    on six survival trials, `causalweight::JC` `InferenceIncidBinomialIdentityRiskDiff`, and `ResumeNames`
    `InferenceIncidLogBinomial` (alone: estimate 4.4 s, rand 221 s, boot 224 s; n = 4,870 sits just under the 5,000-row
    subsampling threshold, so it is not capped). The three `InferenceIncidLogBinomial` Wald-CI `na` rows that cited
    this TODO (`clubSandwich::AchievementAwardsRCT`, `laryngoscope`, `causalweight::JC`) now cite v1.0.7-TODO-235, which
    covers that warn-once NA. The rebase also found a regression, `Sleuth3::ex0431`
    `InferenceSurvivalDepCensTransformRegr` (ok -> model_fit_unavailable): v1.0.7-TODO-252. `--compare` of the shard
    results against the new baseline passes (0 regressions, 0 uncited rows). Not ticked: 40 timeout rows (8 cases)
    cite only this TODO.
  - Status 2026-12-18 (agent): the baseline was refreshed from CI run 49926957500 (v1.0.7-TODO-102). 46 stale rows
    were dropped: calls the merge kept from older runs that the current code no longer makes (e.g. `rand_pval` after
    a refused estimate). Two of those were the `asaur::pharmacoSmoking` and `liver_cirrhosis_prednisone_df`
    timeouts, which now refuse at once with `dep_cens_censoring_times_fit_exactly` (0.8 s for the whole case). The
    compare still passes. 25 timeout rows (5 cases) cite only this TODO: `InferenceSurvivalDepCensTransformRegr` on
    `pbc`, `Gbsg_df`, `LongCART::ACTG175` and `quantreg::uis`, and `ResumeNames` `InferenceIncidLogBinomial`.
    - `pbc` (n = 312, 20 model columns), the one small trial left: a single estimate takes 13.5 s on one core, 90%
      of it in `dep_cens_multistart_fit` (the multistart search over the copula parameter's starts), all in
      `fast_dep_cens_transform_optim_cpp`. The case's 49 randomization and 49 bootstrap refits therefore need about
      22 min. Over 800 s locally, so a slow class, not a hang. (The timeout row's `secs` sits on `estimate` only
      because the runner charges the whole case to its first call.)
    - Left (owner's choice, the "Done when"): make these deliberate. Either cite them as known slow fits, or give the
      corpus a per-class resampling budget (e.g. r = B = 9 for classes whose single fit takes over 5 s), or speed
      up the dep-cens multistart (fewer starts when the profile is flat).
  - Rechecked 2026-12-22: the verified CI baseline has 105 timeout rows for 21 cases, including the five
    cases that cite only this TODO. With ten resamples on the local installed EDI and two workers, all
    four dependent-censoring cases still exceeded 120 s. `ResumeNames` finished just within the cap
    (119.9 s wall, including 110.4 s for its bootstrap CI). A five-resample diagnostic failed the
    minimum usable draw checks, and `LongCART::ACTG175` still timed out even at five.
    Reducing the resampling budget alone does not resolve the four dependent-censoring timeouts.
  - Closed 2026-12-22 (owner): the five remaining cases are accepted as known slow fits, so the corpus limits stay as
    they are and the timeouts are deliberate. Speeding them up is [v1.1.0-TODO-336](release_v1_1_0.md#todo-336), which
    their 25 baseline rows now cite. The 10 `tanf` rows that also cited this TODO keep v1.1.0-TODO-277.

<a id="todo-237"></a>

- [x] TODO-237 (added 2026-11-26, agent; found by v1.0.7-TODO-103's Step 1): **Sequential designs are ~350x slower
  when covariates have missing values.** `DesignSeqOneByOneAtkinson` assigns 50 `STAR` subjects (30 covariates, 28% of
  values missing) in 33.2 s; the same 50 rows imputed beforehand take 0.09 s. The design-balance run shows the same
  pattern for KK14, KK21, KK21stepwise, SPBR and RandomBlockSize (63-77 s per draw at n = 50, over 150 s at n = 200).
  The likely cause is the `missingness_method = "impute"` path re-imputing the whole covariate matrix at every arrival.
  - Repro: the STAR subset built by `R/dev_tests/real_data_catalog.R` (`rdc_resolve()` then
    `rdc_outcome_subset(trial, 1)`), 50 rows, `add_one_subject_to_experiment_and_assign()` per row, with and without
    the NAs filled in.
  - Done when: the per-arrival cost with missing covariates is close to the complete-data cost (or the cause is
    documented and bounded), measured on this repro.
  - Cause confirmed 2026-11-26 (agent, Rprof on HEAD via `load_all(compile = FALSE)`): `add_one_subject()`
    (`design_seq_one_by_one_abstract.R`, both the preallocated and the general path) calls
    `covariate_impute_if_necessary_and_then_create_model_matrix()` at every arrival once t > p + 2 when
    `uses_covariates` and `assignment_rule_reads_model_matrix` are TRUE; that runs `missRanger` on all t rows
    (99% of the time; one call per arrival, nothing redundant: arrivals 33-50 of the repro take 1.5-3.3 s each).
    The fast designs either do not use covariates (Bernoulli, iBCRD, Efron, Urn) or already set
    `assignment_rule_reads_model_matrix = FALSE` (Pocock-Simon).
  - Fixed 2026-11-26 (agent, uncommitted):
    - SPBR and RandomBlockSize read only the raw strata (`Xraw`), never the model matrix: they now set
      `assignment_rule_reads_model_matrix = FALSE`. Assignments and the on-demand `get_X()` are bit-identical
      (test); 50 STAR subjects: ~60 s -> 0.1 s.
    - Atkinson, KK14, KK21, KK21stepwise genuinely read the imputed matrix at each arrival, and imputed values at t
      depend on all t rows, so no bit-identical speedup exists. First built as an opt-in global option; per the
      2026-11-27 ruling it is now the constructor argument `sequential_imputation` of every `DesignSeqOneByOne*`
      design, default `"incremental"` (`edi_sequential_missranger()`, end of `design_abstract.R`): keeps the last
      full fit's forests, imputes only new arrivals with missRanger's `predict()`, keeps earlier rows' imputed values,
      refits in full once t has grown by `imputation_refit_proportion` (default 0.25) since the last fit or when
      columns / levels / earlier rows change; only rows 1..t are used. `"full"` keeps the old behaviour. 50 STAR subjects, seed 7: Atkinson 58.6 ->
      10.2 s, KK14 60.6 -> 10.9 s, KK21 62.1 -> 10.7 s, 0 of 50 assignments differ from full in each. `indo_rct`
      (n = 602, 29 covariates, 3.3% missing): Atkinson 28.2 -> 8.5 s, KK14 26.6 -> 9.1 s; 23 and 38 of 602
      assignments differ from full.
    - Test: `test-sequential-design-imputation-per-arrival.R` (59 expectations). The 73 related test files: 3,406
      expectations, 0 failures (4 errors, all the sandbox's mirai socket denial or a concurrent-run artifact that passes
      alone).
  - Decided 2026-11-27 (owner): incremental imputation by default, as constructor arguments `sequential_imputation` and `imputation_refit_proportion` (0.25); see [DECISION-v1.0.7-TODO-237](COMPLETED_DECISIONS.md#DECISION-v1.0.7-TODO-237).
  - Implemented 2026-11-27 (agent, uncommitted): both arguments on `DesignSeqOneByOne` (validated with checkmate:
    `assertChoice`, `assertNumber`, plus > 0) and on all 11 concrete sequential designs, passed through to it and stored
    privately (clone() keeps them; tested); the options path is gone. Timings with the new default vs `"full"` (same
    run, loaded machine): 50 STAR subjects Atkinson 64.2 -> 16.0 s, KK14 73.1 -> 15.9 s, KK21 83.5 -> 20.7 s (0 of 50
    assignments differ); `indo_rct` Atkinson 52.6 -> 16.0 s, KK14 50.5 -> 24.1 s (23 and 38 of 602 differ). Complete
    covariates: identical assignments, no imputation (tested). No test or golden pinned seeded assignments of these
    designs on missing covariates: 73 package + 16 bulk test files, 14,411 expectations, 0 failures (4 errors: 3 mirai
    sandbox socket, 1 `test-seed-reproducibility-all-designs.R` core-invariance test that errors only inside a long
    multi-file run and passes alone, as it did before this change). To regenerate (not done here): the drift artifacts
    that list constructor arguments (`public_api_inventory.csv`, `checkmate_argument_contracts.csv`,
    `public_argument_contract_registry.csv`, the `public_argument_combination_*` CSVs, via `drift_artifacts.sh
    regenerate`), and the design-balance benchmark report (its gate fires on the design change).

<a id="todo-238"></a>

- [x] TODO-238 (added 2026-11-26, agent; audit decision `code-duplication-ded18c68a`): **A failed negative-binomial
  candidate can enter KK21 stepwise selection with score zero.** The negative-binomial scorer returns a negative
  sentinel on an unusable fit, which the selection loop converts to zero. If all remaining fits fail, the loop
  still inserts a candidate and conditions subsequent fits on it. A thrown ordinal fit is instead skipped.
  Decide whether to skip failed fits consistently, retaining a valid zero score as a distinct result. [C++]
  - Done when: the selector distinguishes a valid zero score from an unusable fit, including when every
    remaining candidate fails.

<a id="todo-239"></a>

- [x] TODO-239 (added 2026-11-26, agent; split from v1.0.7-TODO-235): **Incidence GLM randomization p-values are NA
  whenever the estimate was computed first on the same object.** `InferenceIncidLogRegr`, `InferenceIncidProbitRegr`
  and `InferenceIncidModifiedPoisson`: a fresh object's `compute_rand_two_sided_pval(r = 49)` returns a value (0.24 for
  probit on `RCT2::jd` `cdi`, whose estimate is an ordinary 0.104; 0.08 for logit on `laryngoscope`), but after
  `compute_estimate()` the same call returns NA with no warning and records
  `randomization_observed_statistic_unavailable`. Cause, found on HEAD 2026-11-26: the warm start the full fit stores
  makes the observed-statistic refit in `compute_treatment_estimate_during_randomization_inference()` (e.g.
  `inference_incidence_probit.R` ~L105) fail its reasonableness check; `private$clear_fit_warm_start()` before that
  call restores the value (-6.53 probit, -24.78 logit on `laryngoscope`). Output depends on call history, so
  `InferenceSuite` and any script that estimates first get NA. Not fixed here: `inference_incidence_probit.R`,
  `inference_incidence_modified_poisson.R` and `inference_all_abstract_rand.R` carry another session's uncommitted edits.
  - Repro: `RCT2::jd` (`cdi`) or `laryngoscope` (`intubation_overall_S_F`) built with
    `R/dev_tests/real_data_catalog.R` (`rdc_resolve`, `rdc_outcome_subset`, `rdc_new_design`, `rdc_add_responses`),
    then `inf$compute_estimate(); set.seed(1); inf$compute_rand_two_sided_pval(r = 49)` vs the same on a fresh object.
  - Done when: the randomization p-value is the same with and without a prior `compute_estimate()` (a test pins it),
    and the corpus rows citing this TODO are `ok`.
  - Done 2026-11-27 (agent): the stored warm start's Fisher matrix was the trigger (the warm beta alone is what a
    fresh object also uses); on (quasi-)separated data it is near-singular and the refit started from it leaves the
    coefficient cap. The observed-statistic refit in all three classes now retries without that Fisher, then cold.
    Test `tests/testthat/test-incidence-glm-rand-pval-independent-of-prior-estimate.R` (synthetic quasi-separated data)
    pins fresh == estimate-first. All 17 baseline rows citing this TODO, re-run under `load_all(compile = FALSE)` with
    the runner's call order (estimate, asymp p, asymp CI, then seeded `r = 49` rand p), return a value with no warning.
    The baseline CSV still says `na`: refresh it with `real_data_crash_corpus.R --write-baseline` once the installed
    EDI has this change (the runner uses `library(EDI)`). Same warm-Fisher refit pattern, not changed here (other
    owners' files): `inference_incidence_KK_marginal.R`, `inference_count_robust_poisson.R`,
    `inference_count_KK_combined.R`, `inference_ordinal_{gcomp,cloglog,cauchit,adj_cat_logit}.R`,
    `inference_proportion_zero_one_inflated_beta.R`, `inference_survival_dep_cens_transform.R`; no corpus row shows
    them failing this way.
  - 2026-11-29: those nine classes are tracked as [v1.0.7-TODO-257](#todo-257).

<a id="todo-240"></a>

- [x] TODO-240 (added 2026-11-26, agent; split from v1.0.7-TODO-235): **`InferenceSurvivalCoxPHRegr` returns NA for
  the treatment effect when only a nuisance covariate's coefficient diverges.** The fit treats the estimate as
  non-estimable when any coefficient passes |20| (`cox_partial_likelihood_coefficients_extreme()`), so a rare factor
  level or a missingness indicator with no events kills a well-defined treatment estimate. On HEAD the fit converges
  with a sensible treatment coefficient on `cgd` (`survival::coxph` gives -1.27; EDI's converged fit has a `hos.cat` level at 32.3),
  `supraclavicular` (-0.33 and 1.79; `fentanyl_is_missing` / `bmi_is_missing` near -22), `frailtypack::reduce` (0.08;
  `discharge` -20.4) and `udca` `varices.dt` (`stage` -23.6). Since v1.0.7-TODO-235 the NA now warns and names the
  diverged column; whether to report the treatment estimate in this case is an owner choice.
  - Decided 2026-11-29 (owner): (b) plus a warning, the divergence rule judges the treatment coefficient only; see [DECISION-v1.0.7-TODO-240](COMPLETED_DECISIONS.md#DECISION-v1.0.7-TODO-240).
  - Done when: the ruling is implemented and the corpus rows citing this TODO change status accordingly.
  - Done 2026-11-29 (agent), `R/EDI/R/inference_survival_coxph.R`: `cox_partial_likelihood_coefficients_extreme()`
    judges the treatment coefficient only (the weighted refit already passed it only the treatment coefficient). A
    diverged nuisance coefficient gives the estimate, an `edi_coxph_nuisance_diverged_warning` naming the column(s) on
    every public call (estimate, Wald / likelihood tests, randomization, bootstrap; silent in draws), and a Wald SE from
    the generalized inverse of the information (`cox_partial_likelihood_treatment_variance_generalized()`; NA with a
    `coxph_treatment_variance_*` reason when unstable). Estimate and SE equal `survival::coxph()`'s to ~1e-9 on `cgd`,
    both `supraclavicular` outcomes, `frailtypack::reduce` and `udca` `varices.dt`; the likelihood-ratio p-values equal
    survival's profile LR. Tests: `test-coxph-nuisance-divergence-reports-treatment-estimate.R`,
    `test-coxph-diverged-coefficient-warns.R` (treatment divergence still NA). Stratified Cox and the KK strat Cox
    classes already judged only the treatment coefficient (`max_abs_reasonable_coef`); unchanged.
  - Corpus (`--cores 1`, these four datasets, `load_all(compile = FALSE)`): the 25 `na` / `nonestimable` rows of `cgd`,
    `supraclavicular` (both outcomes), `frailtypack::reduce` and `udca` `varices.dt` become `warning` with a value,
    except `supraclavicular` `onset_first_sensory` `boot_ci` (still `nonestimable`: the interval, now from 11 of 49
    draws instead of 0, exceeds the stability cap). `udca` `death.dt` and `double.dt` `boot_ci` go `ok` ->
    `nonestimable` (bootstrap_extreme_confidence_interval): their draws with a diverged nuisance coefficient now count,
    and the old interval came from the few draws in which nothing diverged (5 of 49 in a seeded rerun). The baseline is
    not rebased here.
  - Left as is: the icenReg path (`generate_mod_icen()`, `coxph_icenreg_extreme_coefficients`) still voids the fit on
    any extreme coefficient.
  - Decided 2026-11-30 (owner): (c), on the icenReg path a diverged nuisance coefficient keeps the treatment
    estimate with the warning, and the SE is NA; see [DECISION-v1.0.7-TODO-240b](COMPLETED_DECISIONS.md#DECISION-v1.0.7-TODO-240b).
    Implemented 2026-11-30 (agent, uncommitted): `generate_mod_icen()` in `inference_survival_coxph.R` voids the fit only
    on the treatment coefficient, records the nuisance divergence (warning `se_reason`
    `coxph_icenreg_nuisance_diverged`) and returns an NA SE with that reason (new optional `se_na_reason` field read
    by `inference_all_abstract_asymp_lik_std_mod_cache.R`); `coxph_nuisance_diverged_wald_na()` now runs on this path
    too. Tests added to `test-coxph-icen-extreme-coefficients-guard-reference.R`.
  - On `cgd` the score / LR / gradient p-values stay NA (with `edi_lik_test_unavailable_warning`):
    the null refit with the treatment fixed fails to converge when 12 center / hos.cat coefficients run off.

<a id="todo-241"></a>

- [x] TODO-241 (added 2026-11-26, agent; split from v1.0.7-TODO-235): **`InferenceOrdinalStereotypeLogitRegr`
  returns a silent NA for a treatment-only fit.** With 3+ categories and no usable covariate (`respdis` y1-y4, p = 0;
  `sanon::skin` res2 / res3, p = 1) the owner ruling of 2026-11-08 makes the fit non-estimable
  (`stereotype_treatment_only_fit_not_identified` in `generate_mod()`), which is right, but the estimate, Wald and
  randomization calls return NA with no warning. Fix: warn with `edi_estimate_unavailable_na()` (the v1.0.7-TODO-181
  helper) at that point, naming the ruling and pointing at a covariate-adjusted formula or another ordinal class. Not
  done here: `inference_ordinal_stereotype_logit.R` carries another session's uncommitted edits. The `mixor::schizophrenia`
  randomization NA is the warn-once pattern (v1.0.7-TODO-234's decision) or this TODO; recheck after the fix.
  - Done when: these fits warn (a test pins it) and the corpus rows citing this TODO are `nonestimable`.

<a id="todo-242"></a>

- [x] TODO-242 (added 2026-11-26, agent; found by v1.0.7-TODO-236; done 2026-11-26, agent): **Every rank-deficient bootstrap draw re-runs the
  random-forest covariate imputation.** In the reusable bootstrap workers (`inference_all_abstract_non_param_boot.R`,
  the draw loader around L1689-1760), a draw whose direct `X` subset is not full rank (a rare level or binary covariate
  goes constant in the resample) sets `model_matrix_stale = TRUE`; the rebuild then goes through `get_X()` ->
  `covariate_impute_if_necessary_and_then_create_model_matrix()` (`design_abstract.R` ~L1176), which starts again from
  the raw covariates and calls `missRanger` on the resample. The loader had already set the worker design's `Ximp` to
  the resampled imputed matrix, and its v1.0.6-TODO-84 comment says the fallback should "rebuild it from the
  resampled Ximp", so the re-imputation looks unintended. Besides the cost, it gives rank-deficient draws freshly
  imputed covariates while full-rank draws keep the original imputation.
  - Evidence (HEAD via `load_all(compile = FALSE)`, single core): `opt` (n = 809, 139 covariates, 25% missing),
    `InferenceContinOLS`: estimate, Wald and randomization calls under 0.1 s, but the percentile bootstrap at B = 5
    takes 625 s, all of it under `missRanger` (Rprof), i.e. ~125 s per draw, one full imputation each.
    `clubSandwich::AchievementAwardsRCT` (n = 2,000, 3.4% missing): `InferenceIncidLogRegr` base fit 0.04 s, B = 49
    bootstrap 73 s (~1.5 s per draw = one imputation). Trials with no missing covariates are unaffected.
  - Fix to evaluate: let the stale rebuild skip imputation when the design's `Ximp` is the loader's resampled imputed
    matrix (a flag the loader sets with `Ximp`), and only re-derive the model matrix (drop constant / collinear columns).
    This changes the bootstrap draws that hit the fallback (they keep the original imputed values), so check it
    against the intent (bootstrap the analysis given the imputation, or re-impute per resample) before changing it;
    the param-boot worker (`inference_all_abstract_param_boot.R` ~L1024) and the subset path at
    `inference_all_abstract_non_param_boot.R` ~L2125 set `Ximp` the same way and may need the same flag.
  - Repro: `pkgload::load_all("R/EDI", compile = FALSE)`; build the `opt` / `Birthweight` case with
    `R/dev_tests/real_data_catalog.R` (`rdc_resolve()`, `rdc_outcome_subset()`, `rdc_new_design()`,
    `rdc_add_responses()`); `InferenceContinOLS$new(des)$compute_bootstrap_confidence_interval(B = 5, type = "percentile")`.
  - Decided 2026-11-26 (owner): a flag `reimpute_missing_vals_each_resample` on the base bootstrap function, default FALSE (keep the original imputation); see [DECISION-v1.0.7-TODO-242](COMPLETED_DECISIONS.md#DECISION-v1.0.7-TODO-242).
  - Done when: a rank-deficient draw costs about as much as a full-rank one on `opt`, with a test that pins the
    chosen behavior for the imputed values of such a draw.
  - Decided 2026-11-26 (owner): keep the original imputation by default, with a flag on the base bootstrap,
    `reimpute_missing_vals_each_resample`, default `FALSE`.
  - Done 2026-11-26 (agent, uncommitted). `compute_bootstrap_confidence_interval()`, `compute_bootstrap_two_sided_pval()`
    and `approximate_bootstrap_distribution_beta_hat_T()` of `InferenceNonParamBootstrap` take
    `reimpute_missing_vals_each_resample = FALSE`; nested internal calls inherit the caller's value (kept in
    `private$cached_values`, package-level helpers `edi_bootstrap_reimpute_*`, since the component contract in
    `contracts_mixins.R` lists every private member). FALSE: the reusable-worker loader and the slow subset path mark
    the draw's design `rebuild_model_matrix_from_ximp = TRUE` (new `Design` private field), so a rebuild starts from
    the resampled imputed rows and never calls `missRanger`. TRUE: no draw reuses the full-data matrix; each draw's
    design rebuilds from its raw covariates (one imputation per draw), the distribution is cached under its own key,
    the class batch kernel (`compute_fast_non_param_bootstrap_distr`) is bypassed, and an inference whose matrix
    differs from the design's (`model_formula`, dropped perfect predictors) refuses with an error. Without missing
    covariates neither setting changes anything (no new code path runs). Not given the flag: the parametric
    bootstrap (covariates fixed) and the Bayesian bootstrap (reweights rows, no resampled covariates); m-out-of-n and
    subsampling get the FALSE behavior through the same loader but no argument; class overrides of the three methods
    (gcomp, zero-augmented, dep-cens, KK passthrough) do not accept the argument yet.
  - Timings (HEAD, `load_all(compile = FALSE)`, single core, percentile CI): `opt` `InferenceContinOLS` B = 5: 625 s
    before, 0.6 s after; `clubSandwich::AchievementAwardsRCT` (n = 2,000) `InferenceIncidLogRegr` B = 49: 73 s before,
    1.0 s after.
  - Test: `R/EDI/tests/testthat/test-bootstrap-reimpute-missing-covariates-flag.R` (13 expectations). With the fix
    disabled the default path re-imputes 6 of 30 draws in it; with it, none.
  - Overrides done 2026-11-26 (agent): all eight class overrides of the three methods take the flag
    (`inference_incidence_gcomp_abstract.R`, `inference_incidence_gcomp.R`, `inference_incidence_KK_gcomp_abstract.R`,
    `helper_gcomp.R` RR basic path, `inference_count_zero_augmented_poisson_abstract.R`,
    `inference_survival_dep_cens_transform.R`, `inference_proportion_gcomp.R`, `inference_mixin_kk_passthrough.R`). They
    pass it through as given or as NULL when left out (`edi_bootstrap_reimpute_forward()`; a formal with a default is
    never "missing" in the callee, and forwarding FALSE would reset an enclosing TRUE). `InferencePropGCompMeanDiff`
    (its screened resampler) and the KK matched-pair-plus-reservoir resampler cannot re-impute and refuse TRUE when
    covariates are missing (`edi_assert_bootstrap_reimpute_not_requested()`). Test
    `test-bootstrap-reimpute-flag-accepted-by-every-class.R` walks the registry (Bernoulli and KK14 designs, six
    response types, complete and missing covariates); against the old overrides it fails 434 checks.
  - Extended 2026-11-26 (agent, owner request): the flag is also on the bootstrap-randomization test
    (`approximate_rand_bootstrap_distribution_beta_hat_T()`, `compute_rand_bootstrap_two_sided_pval()`,
    `compute_rand_bootstrap_confidence_interval()`), the m-out-of-n bootstrap and PRW subsampling (distribution,
    p-value, CI, `select_optimal_*`, `compute_subsampling_sensitivity()`, plus the g-computation overrides in
    `inference_incidence_gcomp.R`) and DepCens's `_basic` / `_bca` / `_studentized` CIs (pass-through, NULL
    forwarding). BRT with TRUE: each draw's resampled rows are imputed once, when the draws are made (or when
    supplied draws first reach a TRUE call, cached in `private$cached_values$brt_reimputed_ximp` by draws_id and
    index), and travel with the draw as `reimputed_Ximp`; both row loaders rebuild the model matrix from them
    without imputing again, so a CI over many deltas imputes each draw once (test: at most B imputations; locally 39
    imputations for B = 39). The fresh assignment is drawn on the re-imputed rows; TRUE draws get their own
    draws_id and cache key; the C++ batch kernels and the CI's closed-form affine inversion are skipped. m-out-of-n
    and subsampling key their distribution and pivot caches on the setting; a resample too small to impute gives an
    NA draw. Memory: TRUE keeps one imputed n x p table per BRT draw for the life of the call (or of the object, for
    supplied draws). Test `test-resampling-reimpute-flag-brt-subsampling-m-out-of-n.R` (7,130 expectations).
  - Jackknife (checked only, owner to decide): every jackknife unit (observation, block, cluster, pair / matched set,
    permuted block; `build_jackknife_deletion_draws()`, `inference_all_abstract_non_param_boot.R` ~L2181) fits its
    leave-out through the same two row loaders (`approximate_jackknife_distribution_beta_hat_T_private()` ~L2558:
    reused workers via `load_non_param_bootstrap_draw_into_worker()` -> `load_bootstrap_sample_into_design_backed_worker()`,
    else `bootstrap_subset_inference()`). Since the fix above, a standalone jackknife reuses the original full-data
    imputation for every leave-out, including one that drops the only subject with a rare level (before, such a
    rank-deficient leave-out re-imputed): `opt`-like check, n = 80 with 10 missing and a singleton level, 80
    leave-one-out fits, 0 imputations, 0.29 s. Inside a bootstrap call running with TRUE (the BCa acceleration), the
    jackknife inherits the setting and re-imputes each leave-out (BCa, B = 12, n = 80: 80 imputations). Defect
    found: `jack_distr_cache` is keyed `unit::n_draws` only, so after a TRUE BCa the same object's later default
    jackknife returned the re-imputed values (differed from a fresh default jackknife by up to 4.7e-4). Fixed
    2026-11-26: the cache key gets `::reimpute` under TRUE (`approximate_jackknife_distribution_beta_hat_T_private()`),
    pinned by a test in `test-resampling-reimpute-flag-brt-subsampling-m-out-of-n.R` (default jackknife after a TRUE BCa
    equals a fresh object's).
  - Decided 2026-11-29 (owner): the BCa jackknife follows TRUE, as it does now; see [DECISION-v1.0.7-TODO-242b](COMPLETED_DECISIONS.md#DECISION-v1.0.7-TODO-242b).

<a id="todo-243"></a>

- [x] TODO-243 (added 2026-11-26, agent; audit decision `code-duplication-d15664876`): **Cauchit can bypass the
  ordinal warm-start policy.** The cauchit fit and likelihood null refits read cached parameters and Fisher
  information directly. Probit and proportional odds use the common policy, which suppresses Fisher warm starts
  for wide problems, among other limits. Check whether cauchit needs the direct behavior and assess both numerical
  and runtime effects before aligning the accessors.
  - Finding 2026-11-27 (v1.0.7-TODO-124 agent): until v1.0.7-TODO-124 the direct reads were dormant. The shared
    cache replaced the stored start with a length-2 "beta" start, so cauchit's `get_fit_warm_start_for_length("params",
    n)` and `get_fit_warm_start_fisher(n)` returned NULL and its primary fit and null refits cold-started. They see a full
    start (with Fisher information) only now, so any measurement for this TODO must be taken after v1.0.7-TODO-124. In
    the v1.0.7-TODO-124 runs (n = 150, 6 parameters) cauchit's bootstrap needed 4-5% fewer iterations and its LR CI
    and LR bootstrap were unchanged; its null refit from a separated full-fit start converged to the cold-start optimum.
  - 2026-12-03: moved full, randomization and likelihood-null refits to the shared
    warm-start policy. The heavy tier retains Fisher starts through 50 parameters;
    wider refits keep coefficients only. Full and fixed-treatment kernel probes
    (n = 400, 7 and 54 parameters, interleaved) gave identical parameters and
    likelihoods with and without Fisher information. Wide null medians were 10.5 ms
    with Fisher and 5 ms without, on a busy host. The policy and Cauchit migration
    tests passed 93 expectations.

<a id="todo-244"></a>

- [ ] TODO-244 (added 2026-11-26, agent; audit decision `code-duplication-d2e855eb9`): **Check KK mixed-model jackknife SE inflation across outcomes.**
  The count KK GLMM increases its model-based standard error when the design jackknife gives a larger value. The ordinal KK GLMM reports the model standard error. Confirm whether both should use the same rule, including cases where one variance estimate is unavailable.
  - Measured 2026-12-04 on eight 50-subject, 25-pair null fixtures per outcome. The delete-pair SE
    exceeded model SE in 3/8 count fixtures (largest increase 20.2%) and 7/8 ordinal fixtures (14.0%).
    The count method can use the jackknife alone when the model SE is missing and the point estimate
    is finite. The ordinal native path currently marks both estimate and SE unavailable in that case.
    These fixtures quantify the difference without establishing calibration.
  - The native count Wald path now uses the larger of the model and pair-clustered CR3 SEs
    when CR3 applies (v1.2.0-TODO-269). Keep that current rule in the comparison with the
    proposed model-plus-jackknife rule. Ordinal still uses the model SE.
  - The local null simulation in `R/dev_tests/calibration/probe_kk_glmm_se_rules.R` uses Gaussian
    random intercepts by pair or reservoir subject, two prognostic covariates, and 400 replicates per
    outcome and design at n = 50. All rules use the same full-data estimate and normal reference.
    The native deletion refits matched the package jackknife on the first three fixtures per cell.
    The fully paired rejection and availability counts also matched a separate full package rerun.

    | Outcome and design | Model rejects | Jackknife rejects | Max(model, jackknife) rejects | Current Wald rejects |
    |---|---:|---:|---:|---:|
    | Count, 25 pairs | 20/400 | 28/400 | 15/400 | 15/400 |
    | Count, KK14 | 22/400 | 21/400 | 15/400 | 16/400 |
    | Ordinal, 25 pairs | 18/400 | 9/397 | 8/400 | 18/400 |
    | Ordinal, KK14 | 27/399 | 10/397 | 10/399 | 27/399 |

    KK14 averaged 19.84 pairs, with the other subjects in the reservoir. The ordinal floor reduced
    rejection from 4.5% to 2.0% in the fully paired design and from 6.8% to 2.5% on KK14. It supplied
    zero additional finite Wald results. Five ordinal trials had a usable model SE and an unavailable
    jackknife SE. In the ordinal KK14 cell, the mean finite Wald SE was 0.608 under the current rule
    and 2.844 with the jackknife floor. This evidence supports keeping the ordinal default in v1.0.7.
    No model-variance-only failure was rescued in these fixtures.
  - Owner decision pending: [DECISION-v1.0.7-TODO-244](PENDING_DECISIONS.md#DECISION-v1.0.7-TODO-244) (extend the count Wald rule to ordinal, and how to handle missing variance?).
  - 2026-12-22: updated the count GLMM’s Wald help to describe its current one-step CR3 approximation and
    the refitted-jackknife fallback. The earlier size experiment remains the evidence for the ordinal decision.

<a id="todo-245"></a>

- [x] TODO-245 (added 2026-11-26, agent; audit decision `code-duplication-d853f318a`): **Keep the stratified Cox prebuilt cache aligned with the fallback.**
  When the informative-row stratified native path fails, the all-rows fallback may still read the stratified prebuilt cache. If that retry succeeds, the likelihood context records strata = NULL and stratified = FALSE. Force the first attempt to fail in a regression fixture and check that the all-rows fallback uses an unstratified cache.

<a id="todo-246"></a>

- [x] TODO-246 (added 2026-11-26, agent; audit decision `code-duplication-dc61886c3`): **Accept a first GEE cluster
  label of -1.** The previous grouping code treated -1 as a sentinel. If the first sorted cluster had that label,
  the code tried to extend a group before creating it. The shared grouping code starts a group explicitly on the
  first row. The rebuilt R and Python fits both match the equivalent positively relabeled data exactly. [C++]

<a id="todo-247"></a>

- [x] TODO-247 (added 2026-11-26, agent, owner request; found by the likelihood-spec partial-match audit): **Use exact
  `[[ ]]` lookups for optional fit fields in the three shared files every likelihood class's fits pass through.**
  - `$` on an R list partially matches names, so asking a fit list for a field it lacks returns a field whose name
    starts with it. This was a real (latent) bug in two specs, now fixed with `[[ ]]` (uncommitted as of
    2026-11-26): `inference_count_zero_augmented_poisson_abstract.R` (HurdlePoisson / ZIP full-fit wrapper) and
    `inference_proportion_beta.R`, where `fit$information` matched `information_invertible` and the information hook
    returned a 1 x 1 TRUE instead of the matrix. Regression tests:
    `test-zero-augmented-likelihood-spec-exact-field-lookup.R`, `test-beta-regression-likelihood-spec-exact-field-lookup.R`.
  - Left unfixed because another session had these files staged: the generic consumers that read any spec's fit.
    - `R/EDI/R/inference_ext_likelihood_test_memoization.R` L37 and L83: the default `extract_start` reads
      `fit_obj$params %||% fit_obj$b %||% fit_obj$coefficients` (and the same for `null_fit`).
    - `R/EDI/R/inference_ext_param_bootstrap_estimate.R` L46: `fit$b %||% fit$params %||% fit$coefficients`.
    - `R/EDI/R/inference_ext_information_matrix.R` ~L41-70: `fit$fisher_information`, `fit$observed_information`,
      `fit$information_type` and, in the fallbacks, `fit$information`. The last is the same trap as the fixed bug
      whenever a fit carries `information_invertible` but no `information` and the spec has no information hook.
  - Risk today: none observed. A runtime scan of 53 likelihood classes with `options(warnPartialMatchDollar = TRUE)`
    at n = 120 and n = 40 found no partial match after the two fixes (13 classes produced no spec on the fixture and
    were checked statically only). The trap is theoretical: e.g. a null fit with no `params` and no `b` but one
    other `b*` element (a raw `glm` object has `boundary`) would make `$b` return it.
  - Fix: switch those reads to `fit[["params"]]`, `fit[["b"]]`, `fit[["coefficients"]]`, `fit[["information"]]` and so
    on (exact by default for lists; nested reads as `fit[["mod"]][["neg_ll"]]`); leave `$<-` assignments alone.
    Behaviour must not change.
  - Done when: the three files use exact lookups for optional fields; the two regression tests above and the
    likelihood test suites (`test-full-likelihood-migration-baseline.R`, `test-asymp-inference-paths.R`,
    `test-parametric-bootstrap-lr-all-capable-classes.R`) pass; and a rerun of the partial-match scan (harness
    `pm_scan.R`, kept in `/tmp/claude-1000/specaudit_work/` while it lasts) reports none.

<a id="todo-248"></a>

- [x] TODO-248 (added 2026-11-26, agent, owner request; found by the likelihood-spec partial-match audit, see
  v1.0.7-TODO-247): **`get_adjacent_category_logit_score_cpp()` (and `_hessian_cpp()`) segfault R when `params` has
  the wrong length.** [C++]
  - Found: the audit's runtime scan called `InferenceOrdinalAdjCatLogitRegr`'s spec `score` hook on a
    `generate_mod()` result that has no `params`, so `as.numeric(fit$params)` was `numeric(0)`; the kernel used it
    unchecked and R crashed. Normal use never passes such a fit (the hook gets `fit_null()` / full fits, which carry
    `params`), so no user path is known to hit it, but a crash instead of an error is never acceptable.
  - Cause: `R/EDI/src/fast_adjacent_category_logit.cpp` L259 (`get_adjacent_category_logit_score_cpp`) and L278
    (`get_adjacent_category_logit_hessian_cpp`) build `AdjacentCategoryLogitNegLogLik fun(X, y_mapped, K)` and call
    `fun(params, grad)` / `fun.hessian(params)` without checking that `params.size()` equals the layout the objective
    indexes (the ncol(X) coefficients plus the K - 1 category intercepts, per the class's parameter layout in
    `EDI_INFERENCE_LIKELIHOOD_PROPERTIES`), so Eigen reads past the end of the vector.
  - Fix: in both exports, `Rcpp::stop()` with a clear message when `params.size()` is not the expected length (and
    when `X.rows()` differs from `y`'s length); do the same check in any shared helper the `[[Rcpp::export]]`s go
    through, not only in the R hook. Check the sibling ordinal kernels' exported `get_*_score_cpp` /
    `get_*_hessian_cpp` (cumulative logit / probit / cloglog / cauchit, continuation ratio, stereotype, the KK
    conditional adjacent-category kernel) for the same missing check and add it where absent. Needs a targeted
    compile of the touched `.cpp` files only (CLAUDE.md: EDI_UNITY=0, no full rebuild).
  - Test: a testthat_bulk file (named for the behaviour) that calls each fixed export with a too-short and a too-long
    `params` (and `numeric(0)`) and expects an R error, not a crash; run it in a child R process (`callr` or
    `system2`) so a regression shows as a failed test instead of killing the test runner.
  - Done when: the exports stop with an error on a wrong-length `params`, the new test passes, and the existing
    adjacent-category tests (`test-adjacent-category-logit-kernel-vglm-acat-reference-score-hessian-and-fixed-coefficients.R`
    and the other `*adjacent-category*` files) still pass.
  - 2026-12-03: added length guards to 14 derivative exports (adjacent-category, four cumulative
    links, continuation ratio, and stereotype). The KK conditional adjacent-category code has no
    standalone score or Hessian export. Extended the existing bulk reference file with a child-R
    regression covering empty, short and long parameters and mismatched response lengths.
    R test syntax and diff checks pass. Native rebuild and regression execution remain open.
  - Verified 2026-12-06: The rebuilt EDI passed all 87 kernel reference assertions, including child-R checks of all 14 exports.
    Five related ordinal inference and randomization regressions passed another 59 assertions.

<a id="todo-249"></a>

- [x] TODO-249 (added 2026-11-27, agent, owner request; found by the class-architecture audit, v1.1.0-TODO-272, Opus
  subtree pass over the proportion classes; done 2026-11-27, agent): **`InferencePropBetaRegr` passed a warm start of the
  wrong length on three of its five refit paths.**
  - Found: the 2026-11-18 exact-length guard (ff5486d7: a start that is not exactly `ncol(X_fit)` long is no warm start)
    sat only in `compute_estimate_with_bootstrap_weights()`. The randomization refit
    (`compute_treatment_estimate_during_randomization_inference()`), `simulate_under_lik_null()` and the likelihood-test
    spec's `fit_null()` took `ws_args$start_beta` at any length.
  - Effect: on the bootstrap-randomization per-draw path (`run_rand_bootstrap_iteration()`, used with `debug = TRUE` or
    when worker reuse is off), a draw that leaves out every carrier of a rare binary covariate makes it constant; the
    subset fit drops it, the parent's longer cache stays (warm-start writes are blocked under "rand_bootstrap"),
    `fast_beta_regression_cpp()` stops with "warm_start_beta must have length N", and the draw silently becomes NA
    (11 of 100 null draws on the regression fixture). The default BRT path (reused workers) is not affected.
  - Fix: one private helper, `beta_regr_warm_start_beta(ws_args, n_coef, use_params_prefix = TRUE)`, used by all five
    sites (`generate_mod()` passes `use_params_prefix = FALSE`, unchanged behaviour). Normal inputs bit-identical
    before vs after (estimate, SE, CI, randomization, BRT, LR and LR parametric-bootstrap p-values, three setups).
  - Test: `R/EDI/tests/testthat/test-beta-regr-warm-start-wrong-length-on-reduced-design.R` (failed 1 / errored 3 on
    the old code: the three refit paths and 11/100 NA BRT draws; passes 26/0 now).
  - NEWS (not yet added): "InferencePropBetaRegr bootstrap randomization null draws on resamples that make a covariate
    constant are no longer NA."
  - Follow-up, not done: other classes may key a warm-start cache on `n_params` and pass `start_beta` at any length.

<a id="todo-250"></a>

- [x] TODO-250 (added 2026-11-28, agent, owner request; found probing a probit tail test for v1.0.7-TODO-60):
  **`fast_probit_regression_cpp(optimization_alg = "lbfgs")` ends at `neg_ll = NaN`, `converged = FALSE` and a wrong
  estimate when misfits sit far in the tails.**
  - Repro (under `load_all(compile = FALSE)`): `x = seq(-6, 6, length.out = 300)`, `set.seed(2)`,
    `y = as.numeric(x + rnorm(300, sd = 0.4) > 0)`, `y[c(5, 296)] = c(1, 0)`, `X = cbind(1, x)`. `glm` probit and the
    IRLS path give slope 0.676, neg_ll 57.70; L-BFGS gives slope 0.924, `neg_ll = NaN`, `converged = FALSE` (the R
    negLL at that slope is 63.18). On ordinary data (`set.seed(3)`, n = 200, slope 0.5) all three agree with `glm`.
  - Likely cause (not verified): `ProbitLbfgsObjective::operator()` (`R/EDI/src/fast_probit_regression.cpp` ~L62-82)
    builds the generalized residual from `phi / Phi` and `-phi / (1 - Phi)` with `Phi = pnorm_fast(eta)`; for eta above
    about 8.3, `1 - Phi` is exactly 0 (and `Phi` is 0 for eta below about -38), so iterates that pass through large
    |eta| give an Inf / NaN gradient. The objective itself already uses the fixed `fast_log_pnorm` (v1.0.7-TODO-60).
    The `hessian()` weight `phi^2 / max(1e-15, Phi(1 - Phi))` has the same tail cancellation.
  - Fix: compute the inverse Mills ratios in log space (`exp(log_dnorm(eta) - fast_log_pnorm(eta))` and
    `exp(log_dnorm(eta) - fast_log_pnorm(-eta))`) or with an asymptotic tail, and the same for the Fisher weight; check
    `get_probit_regression_score_cpp()` and the incidence probit class paths that call L-BFGS. C++ change: needs the
    owner's go-ahead for a targeted compile.
  - Done when: on the repro, L-BFGS matches `glm` to 1e-6 with a finite `neg_ll` and `converged = TRUE`; a test covers
    misfits at |eta| > 8 for both `optimization_alg` values.
  - 2026-11-29 (agent, owner approved the compile): fixed in source, `fast_probit_regression.cpp`. Cause confirmed:
    `ProbitLbfgsObjective` built the gradient from `phi / Phi` and `-phi / (1 - Phi)` with `pnorm_fast()`, which clamps
    at |eta| >= 8, so `1 - Phi` was 0 there; its `hessian()` weight had the same floor. Both now use log space
    (`probit_gen_residual_log_space()`, Fisher weight `exp(2 log phi - log Phi - log(1 - Phi))`), sharing the
    objective's `log_pnorm_lower/upper`. The IRLS paths are unchanged (they have their own v1.0.6-TODO-181 clamp
    handling). Verified by compiling this one file with `Rcpp::sourceCpp` into the scratchpad and swapping its five
    exports into the `load_all(compile = FALSE)` namespace (`EDI.so` is a unity build, so no relink; nothing written to
    `src/`). On the repro L-BFGS now gives slope 0.675935, `neg_ll` 57.69822, converged (old: 0.9097, NaN, FALSE);
    ordinary data unchanged (old vs new 2e-15). New test
    `R/dev_tests/testthat_bulk/test-probit-lbfgs-far-tail-misfits-match-glm.R` (both algorithms vs glm; also the
    probit extreme-tail test asked for with v1.0.7-TODO-60). All 21 probit test files: 381 pass, 1 fail, which also
    fails with the current `EDI.so`: `test-probit-saturated-fit-not-converged-reference.R`'s "the same saturated start
    is not reported as converged by the LBFGS path" expects `converged = FALSE` from the warm start (460900, 0, 0), but
    L-BFGS (old and new) escapes it and reaches the glm MLE, correctly reported converged; that expectation is stale.
  - 2026-11-29, later (agent, owner approved the compiles): the owner's two rebuilds still failed the new test (L-BFGS
    0.910 / NaN even from the glm MLE), although the scratchpad swap passed. Second cause, a **GCC 15.2 miscompile**:
    with `-O2` or higher plus `-fno-math-errno` (the owner's R `CXXFLAGS`; CRAN's default `-O2` keeps math-errno),
    `log_pnorm_upper()`'s old form, `std::log(0.5 * fast_erfc(x / sqrt 2))` for |x| < 6 with a `fast_log_pnorm(-x)`
    fallback, came out wrong (-9.698 for log(1 - Phi(4.055)), true -10.595) once inlined into the objective loop
    next to `log_pnorm_lower()`. Whether it triggers depends on the surrounding code (the unity group, or adding one
    exported debug function, changed it), which is why the swap passed. A 25-line standalone program reproduces it
    with plain `g++ -O2 -fno-math-errno`; `-O0`/`-O1`, `-fno-builtin`, `-fsanitize=undefined` and clang 
    are correct, and valgrind finds nothing. Fix: `log_pnorm_lower/upper()` now call `fast_log_pnorm()` directly
    (relative error under 3e-14 over |x| <= 30 with the failing flags). Verified in a scratchpad copy of unity group
    07 and standalone, both compiled with the owner's flags: L-BFGS slope 0.675935, `neg_ll` 57.69822, converged; the 21
    probit test files give 381 pass, 1 fail (the stale saturated-start test above). Nothing else in `src/` uses that
    guard-plus-fallback pattern.
  - Verified using the owner's 2026-12-02 native build: the two-algorithm far-tail regression passed 10/10, and
    the updated saturated-start test file passed 17/17, including the reference comparison if L-BFGS recovers.

<a id="todo-251"></a>

- [x] TODO-251 (added 2026-11-29, agent; found by v1.0.7-TODO-236): **`qr_reduce_preserve_cols_cpp` runs one full QR per
  candidate column, so a rank-deficient `InferenceContinLin` refit on `STAR` takes ~2.5 s, and it runs again on every
  randomization and bootstrap draw.** `InferenceContinLin` on `STAR` (`readk`, n = 3,745, 30 covariates, 27.5% of values
  missing, imputed matrix 88 columns, Lin matrix 3,745 x 178 of rank 167) timed out on all 8 outcomes (40 baseline
  calls). Run alone on one core against the installed EDI (`OMP_NUM_THREADS=1`), it is not contention: estimate 2.5 s,
  Wald p and CI < 0.1 s, rand p (r = 49) 138 s, percentile bootstrap (B = 49) 88 s, so ~230 s per case. Rprof: 94% of
  the time is in `.Call(qr_reduce_preserve_cols_cpp)` via `private$reduce_design_matrix_preserving_treatment()`
  (`R/EDI/R/inference_all_abstract.R` ~L1427), called from `InferenceContinLin`'s `shared()` (~L287) on every draw.
  On the saved Lin matrix: `qr_reduce_preserve_cols_cpp(X, c(1, 2))` 1.52 s, `qr_reduce_full_rank_cpp(X)` 0.03 s,
  `qr(X)` 0.03 s, `lm.fit` 0.03 s. Cause (`R/EDI/src/qr_reduce_design_matrix.cpp`): after the pivoted QR of the
  residualised remaining columns, the second loop rebuilds `X_trial` and runs a fresh `ColPivHouseholderQR` for every
  candidate column to confirm its rank, O(n p^3) for p columns; `try_cached_reduced_design_keep()` does not short-cut
  it on the resampled matrices (the profile shows the reduction on every draw; why the cached keep set is not reused
  was not checked). Imputation is not the cost here: it runs once per (trial, outcome) in the runner's parent (127 s
  on `STAR`, v1.0.7-TODO-236 note 1), never per call or per resample.
  - Fix: drop the per-candidate re-QR (take the residual QR's pivot and rank, or update one QR incrementally), and find
    why the cached keep set misses on Lin's draws. C++ change: needs the owner's go-ahead for a targeted compile.
  - Repro: `Rscript R/dev_tests/real_data_crash_corpus.R --datasets STAR --classes InferenceContinLin --cores 1 --timeout 600`.
  - Corpus at the 120 s limit (2026-11-29 rebase, 4 cores): the five outcomes with n <= 2,870 (`read2`, `read3`,
    `math1`, `math2`, `math3`) now finish in 80-115 s; `readk` (3,745), `mathk` (3,794) and `read1` (2,804) still time
    out (15 baseline rows cite this TODO).
  - Done when: an `InferenceContinLin` refit on the `STAR` Lin matrix costs about one QR (< 0.1 s), the reduction keeps
    the same columns as now (a test pins the keep set on a rank-deficient matrix), and the `STAR` corpus cases finish
    within 120 s.
  - 2026-11-29 (agent, owner request "every class path that drops or condenses columns uses
    `qr_reduce_preserve_cols_cpp`"): R side done, C++ speedup still open. New shared R entry point
    `edi_reduce_preserve_cols(X, required_cols, tol = 1e-7, implicit_intercept, keep_hint)` (`R/EDI/R/helper_model_matrix.R`):
    a full-rank `qr(X, tol)` check returns X unchanged (full-rank fits bit-identical); a valid `keep_hint` is reused
    after one `qr()`; otherwise the kernel runs with every column passed as required in priority order (required
    columns, then design order), so it keeps the same columns the old `qr()$pivot` code did. Passing only `c(1, 2)`
    lets the kernel choose the rest by residual norm, which moved beta_T by up to 100% (`InferenceCountQuasiPoisson`
    0.330 to 0.114, `InferenceIncidRiskDiff` 0.175 to 0.004) when a covariate was aliased with the treatment plus
    other covariates (beta_T is not identified there); see v1.0.7-TODO-254.
    - Migrated (A): `create_design_matrix()` (every class; was `drop_linearly_dependent_cols()`),
      `fit_with_hardened_qr_column_dropping()` rank set (about 30 classes; keeps its drop order, adds a revalidated
      `hardened_qr_keep_hint`), `fast_negbin_regression()` / `fast_negbin_regression_with_var()`,
      `InferenceCountKKCondPoissonOneLik` (combined-stack keep set and reservoir-only fit), the KK cond-logit GLMM
      stacked design, the three loggamma Weibull frailty candidate reductions (now with the implicit AFT intercept),
      `reduce_design_matrix_once()` (KK OLS / robust compound classes), `kk_strat_cox_drop_within_strata_aliased_cols()`
      (KK strat Cox, and through it `zero_augmented_drop_aliased_count_cols()`), the KK quantile IVWC pair-difference
      reduction (was `qr_reduce_full_rank_cpp`, now with the implicit intercept), the zero-augmented count design
      builder, and `cox_partial_likelihood_reduce_covariates()` (`InferenceSurvivalStratCoxPHRegr`, implicit intercept).
    - Checks: 52 classes x 5 rank-deficient fixtures (duplicate, linear combination plus complementary dummies,
      constant, factor level absent from one arm, covariate = treatment + covariate) over six response types, fixed and
      KK14 designs, before (original R files) vs after: 255 finite estimates and 247 finite SEs identical (max relative
      difference 0). Changed on purpose: `InferenceSurvivalGLMMWeibullFrailtyLoggammaOneLik` on the complementary-dummy
      fixture, -0.2647892 to -0.2647785 (4e-5 relative; the dummy pair summing to the AFT intercept is now dropped
      instead of left on a flat ridge); the negbin wrappers on covariates aliased with the intercept or treatment (they
      reduced the covariates alone and kept those, e.g. beta_T 0.129 to 0.408 and NA to finite SE). Test:
      `R/EDI/tests/testthat/test-rank-deficient-column-reduction-shared-kernel.R` (kernel mocked to count calls per
      registered site, beta_T against the full-matrix least-squares fit, and a source scan forbidding new
      `$pivot` / `qr_reduce_full_rank_cpp(` uses outside an allowlist).
    - Left as is (B): `try_cached_reduced_design_keep()` / `qr(X)$rank == ncol(X)` full-rank checks (OLS, risk diff,
      KK OLS one-lik, quantile, ZOIB, bootstrap rank certificates), the non-convergence walks (hardened dropper loop
      and the negbin progressive drop; v1.1.0-TODO-277), `drop_highly_correlated_cols()` (correlation threshold, not
      rank), the design-side covariate model matrix (`drop_linearly_dependent_cols()` without required columns; no
      intercept or treatment to keep, and changing it changes allocation), the perfect-predictor and
      treatment-identifiability checks, the randomization residualisation `qr.resid()`, `helper_optimal_shared.R`
      (design projection), `helper_robust_regression.R` (summary.rlm port), the survreg helpers
      (`robust_survreg_with_surv_object()`, `fast_weibull_regression(use_rcpp = FALSE)`; see v1.0.7-TODO-255), and the
      sites already on the kernel (`reduce_design_matrix_preserving_treatment*()`, KK quantile one-lik, CoxPH,
      `reduce_preserve_cols_matrix()`; their `c(1, 2)`-only call is v1.0.7-TODO-254). Update 2026-11-29: after
      DECISION-v1.0.7-TODO-254 these go through `edi_reduce_preserve_cols()` too (see v1.0.7-TODO-254).
    - C++ kernels that drop columns internally (C, not changed): `find_independent_cols()` in
      `compute_all_subject_data.cpp` (KK14 / KK21 / Atkinson subject data, Eigen threshold 1e-12) and
      `find_independent_cols_int()` in `generate_permutations.cpp` (Atkinson draws, FullPivHouseholderQR default);
      design-side, v1.0.7-TODO-253. Rank-revealing solves that drop nothing (fast_ols, robust, frailty and GLMM start
      values, `_helper_functions_core.h`) are not reductions.
  - 2026-11-29 (agent, owner go-ahead for a targeted compile of this one file): C++ speedup done in
    `R/EDI/src/qr_reduce_design_matrix.cpp`; exported signatures and `RcppExports` unchanged, `qr_reduce_full_rank_cpp`
    untouched. Both loops of `qr_reduce_preserve_cols_cpp` (required columns in order, then the residual-pivot
    candidates) now share one incremental basis: an orthonormal Q of the kept columns (classical Gram-Schmidt with one
    reorthogonalization pass); a candidate x is kept iff ||x - QQ'x|| > eps * max(n, k + 1) * (largest column norm among
    the kept columns and x). The second phase still orders candidates by the pivoted QR of the residualised remaining
    columns. The per-candidate `ColPivHouseholderQR(X_trial)` is gone.
    - Threshold: Eigen's own rule on X_trial is eps * min(n, k + 1) * maxPivot(). Mirroring it exactly reproduced a
      defect of the old kernel: at large n the roundoff residual of an exactly dependent column (about eps sqrt(n)
      ||x||) clears that threshold, so the old kernel kept, e.g., the last of a set of dummies summing to the intercept,
      and that roundoff direction then made every later independent column fail the trial QR. With every column passed
      as required (as `edi_reduce_preserve_cols()` does) it silently dropped real covariates: 6 of 119 columns kept on a
      4,000-row dummy matrix, up to 163 columns lost in one case. eps * max(n, k + 1) is below 1e-12 relative, far under
      the helper's tol = 1e-7, so the helper's prune still sets the final rank.
    - Agreement (2,500 random matrices x 2 modes = 5,000 calls, n 10 to 4,000, p 3 to 204; duplicates, linear combinations, dummy
      sets summing to the intercept, constants, rare-level factor dummies, bootstrap-resampled rows, centred Lin blocks
      `cbind(1, w, Zc, w * Zc)`, mixed scales 1e-3 to 1e3): `keep` identical in 4,957 of 5,000 calls (99.1%; all
      required 98.4%, `c(1, 2)` 99.8%). The 43 mismatches: 40 where the old kernel kept a column whose exact residual
      is roundoff (relative 2e-15; 32 of them then dropped real columns, 3 to 165 columns
      differing, and the old helper output had
      fewer columns than `qr(X, tol = 1e-7)$rank`; the new kernel had none), and 3 near-singular ties (lincomb, relative
      residual 1e-14 to 8e-14) that the new kernel keeps and the helper prunes back (helper output identical). Where
      the old kernel's keep set was full rank and of the right size (4,960 calls) agreement is 99.94%, the 3 ties
      being the rest. At the helper level (`edi_reduce_preserve_cols()` prune applied): 4,965 identical; 32 old
      silent drops; 3 `c(1, 2)` cases with the same size and another basis (the old set had a roundoff column).
      So the exact-dependency cases do not agree 100%: the old kernel is wrong on them, not the new one.
    - Compile check: the file compiled alone in `$TMPDIR` (`EDI_UNITY=0 R CMD SHLIB`, Makevars flags, -O3
      -march=native): no warnings, old or new; with `-Wall -Wextra` both files give the same 29 warnings, all in Rcpp /
      Eigen headers. `EDI.so` not relinked.
    - Kernel alone on the saved `STAR` Lin matrix (3,745 x 178, rank 167; one core, machine loaded): `c(1, 2)` 1.86 s
      to 0.10 s, all columns in order 2.32 s to 0.08 s, same 167 columns (identical keep); `qr(X)` 0.03 to 0.05 s. Over
      the 5,000 random calls: 79.7 s to 5.8 s.
    - Tests with the new kernel swapped into the namespace (`load_all(compile = FALSE)`, `NOT_CRAN=true`):
      `test-qr-reduce-preserve-cols.R` 14/14, `test-rank-deficient-column-reduction-shared-kernel.R` 128/128,
      `test-reused-worker-rank-deficient-draw-rebuilds-covariates.R` 153/153,
      `test-zero-augmented-count-rank-deficient-draw-refits.R` 92/92, `test-ordinal-kk-gee-rank-deficient-fallback.R`
      3/3, `test-beta-regr-warm-start-wrong-length-on-reduced-design.R` 26/26.
    - `STAR` `InferenceContinLin`, one core, `--timeout 600`, new kernel swapped in before the forks: estimate +
      rand (r = 49) + percentile boot (B = 49) per case: `readk` 196.7 s (old kernel, swapped in the same way) to
      24.9 s with the same estimate, p-value and CI; `read1` 17.1 s; corpus runner `mathk` 32.8 s, `math1` 18.2 s,
      `read2` 17.3 s, `math2` 13.5 s, `read3` 12.0 s, `math3` 11.5 s. All 8 outcomes are now under 120 s. (`readk` and
      `read1` were timed directly: their corpus units hit `EDI.rdb` missing while the owner's 16:46 reinstall ran.)
    - `tanf` `InferenceIncidLogRegr` with the new kernel: rand 236 s, boot 204 s (was 252 s / 228 s); it goes through
      the hardened dropper's refit walk (v1.1.0-TODO-277), so this kernel barely moves it.
    - Installed EDI: the owner's reinstall of 2026-11-29 16:46 already contains the new `.cpp` (the installed kernel
      keeps 119 columns on the 4,000-row check case; the old one kept 6); any older install needs the owner's own
      rebuild. The crash-corpus baseline rows citing v1.0.7-TODO-251 should be rebased against an install with this
      kernel.
    - Left: a test pinning the keep set on a rank-deficient matrix (scope this round was the `.cpp` only), and why
      `try_cached_reduced_design_keep()` misses on Lin's draws was not checked (at ~0.1 s per reduction it no longer
      matters for the corpus). `tol` (v1.0.7-TODO-253): add `double tol = -1` as a third argument (regenerate
      `RcppExports`, so it needs a rebuild), use tol in place of eps * max(n, k + 1) in the residual test (against
      ||r|| / ||x|| to match R's per-column `qr()` rule, or ||r|| / max_norm), `setThreshold(tol)` on the residual
      QR, then drop the R prune in `edi_reduce_preserve_cols()`.

<a id="todo-252"></a>

- [x] TODO-252 (added 2026-11-29, agent; found by the v1.0.7-TODO-236 baseline rebase): **`InferenceSurvivalDepCensTransformRegr`
  no longer fits `Sleuth3::ex0431`.** The 2026-11-26 baseline (installed EDI of that day) had estimate, Wald p-value,
  Wald CI and bootstrap CI `ok`; against the install of 2026-11-29 01:04 the estimate is NA with
  `model_fit_unavailable` (it warns), the bootstrap refuses (`bootstrap_original_estimate_unavailable`), and the Wald
  p-value and CI on the same object are silent NAs (the warn-once pattern of DECISION-v1.0.7-TODO-234). The trial is
  small and plain: n = 58, no covariates, no missing values. Deterministic (same result alone on one core). Not
  bisected; `R/EDI/R/inference_survival_dep_cens_transform.R` changed in e8054fe8 (2026-11-28), and the working tree
  has other uncommitted edits.
  - Repro: `Rscript R/dev_tests/real_data_crash_corpus.R --datasets Sleuth3::ex0431 --classes InferenceSurvivalDepCensTransformRegr`.
  - Done when: the fit returns an estimate again (or the refusal is explained and ruled correct), and the two baseline
    `na` rows citing this TODO are updated.
  - Bisected 2026-11-29 (agent, uncommitted fix). R-side bisect with the current `EDI.so` and
    `load_all(compile = FALSE)`: the R trees of f28707db and adffe077 (both 2026-11-26, baseline `ok`), e8054fe8 and
    HEAD all fail the same way, so no R change is the cause. Culprit: the C++ half of e8054fe8, the v1.0.7-TODO-60
    rewrite of `fast_log_pnorm()` (`src/fast_erfc.h`); `fast_survival_models_optim.cpp` itself is unchanged since
    2026-11-26. Mechanism: in ex0431 every control subject dies and the only 3 censored subjects (treatment arm) are
    all censored at 122, so `[1, w]` fits the censored log-times exactly and the likelihood has no maximum: the nll
    falls linearly in log sigma_cens (165.8 at log sigma_cens = -32 vs 255.6 at -2, same under either log-CDF). The
    old `fast_log_pnorm()` clamped x <= -8 to -35.05, so the Mills ratio in the analytic gradient,
    exp(log phi(w) - log Phi(w)), collapsed to ~0 there (0.14 at w = -8.5, 1e-7 at -10; true 8.6, 10.1): LBFGS saw
    a near-zero gradient and stopped at an arbitrary point it called converged. With the exact log-CDF the gradient
    keeps pointing down the unbounded direction, no start converges, and the fit is NA. The old `ok` was therefore
    not an MLE. On a simulated look-alike (58 rows, 3 treated censored at one time) one start still reports
    converged, at log sigma_cens = -11.8 with rho on the clamp, beta_T = 0.04, while other starts stop at 0.43 and
    0.73.
  - R-only change (uncommitted): `generate_mod()` in `inference_survival_dep_cens_transform.R` labels a failed fit
    `dep_cens_censoring_times_fit_exactly` (or `dep_cens_event_times_fit_exactly`) when `lm.fit` on the censored (or
    dead) rows has zero residuals. Label only: it runs after every start failed, so no estimate changes. Test:
    `tests/testthat/test-dep-cens-transform-no-covariate-tied-censoring.R` (untied no-covariate censoring gives a
    finite estimate; embedded ex0431 gives NA with the new reason; ex0431 is GPL (>= 2), redistribution `yes`). The
    corpus runner on the working tree (`load_all`): all 5 calls `nonestimable` with the new reason, 0 regressions.
    The baseline is not refreshed yet (it runs against the installed EDI, which lacks the change).
  - Decided 2026-11-30 (owner): (b), refuse up front; see [DECISION-v1.0.7-TODO-252](COMPLETED_DECISIONS.md#DECISION-v1.0.7-TODO-252).
  - Ruling implemented 2026-11-30 (agent, uncommitted): new private `dep_cens_unbounded_likelihood_reason(X)` in
    `inference_survival_dep_cens_transform.R`, called by `generate_mod()`'s `fit_fun` before any start on each design
    the column-drop walk tries. It returns `dep_cens_censoring_times_fit_exactly` (or `..._event_times_...`) when X
    fits that status's log-times exactly and some such coefficient vector keeps every other subject's log-time on or
    below the fitted line (then sigma -> 0 sends the likelihood to infinity: a proof, so no design with an MLE is
    refused). The post-failure label loop is gone. Tests added to `test-dep-cens-transform-no-covariate-tied-censoring.R`
    (ex0431 flagged; a layout with a late treated death is not; moving that death back flags it); all 15 DepCens test
    files pass under `load_all(compile = FALSE)`.
  - Verified on the installed 2026-12-02 build: the tied-censoring regression file passes all 7 expectations and
    the five ex0431 corpus calls return `nonestimable` with reason `dep_cens_censoring_times_fit_exactly`.
    Refreshed those baseline rows, including the two formerly silent NA calls.

<a id="todo-253"></a>

- [ ] TODO-253 (added 2026-11-29, agent; found by v1.0.7-TODO-251): **`qr_reduce_preserve_cols_cpp` has no tolerance
  argument, and two design-side C++ kernels drop columns with their own rules.** The kernel uses Eigen's default
  `ColPivHouseholderQR` threshold, far stricter than the `tol = 1e-7` of R's `qr()` that the old reductions used, so on
  a near-collinear column (relative residual 1e-10) it keeps a column R dropped. `edi_reduce_preserve_cols()` prunes the
  kernel's set with `qr(, tol)` to keep the old behaviour, at the cost of one more QR. The design-side
  `find_independent_cols()` (`compute_all_subject_data.cpp`, threshold 1e-12) and `find_independent_cols_int()`
  (`generate_permutations.cpp`, `FullPivHouseholderQR` default) each pick columns their own way.
  - Fix: add `tol` to `qr_reduce_preserve_cols_cpp` (`setThreshold`) with the v1.0.7-TODO-251 speedup in one targeted
    compile, drop the R prune, and decide whether the two design kernels should call the shared one. The speedup must
    keep the priority-order output: `edi_reduce_preserve_cols()` passes every column as required, so the kernel's first
    loop (one QR per column) is now the hot path, not the residual loop. C++ change: needs the owner's go-ahead.
  - Done when: the kernel takes `tol`, the R prune is gone, and
    `test-rank-deficient-column-reduction-shared-kernel.R` (near-collinear case) still passes.
  - 2026-12-04 (owner request, from the v1.0.7-TODO-52 follow-up): extend the v1.0.7-TODO-52 scale fix to the direct
    callers. v1.0.7-TODO-52 made `drop_linearly_dependent_cols()` (`helper_model_matrix.R`) run its rank test and
    reduction on a centred, unit-norm copy (`edi_rank_test_scaled_copy()`), so a large covariate offset (colon age +
    1e5) no longer drops an innocent column there. Twelve R files call `edi_reduce_preserve_cols()` or
    `qr_reduce_preserve_cols_cpp()` directly on the unscaled matrix and can still lose a column to covariate scale:
    `helper_glm_fit.R`, `helper_robust_regression.R`, `inference_all_abstract.R`,
    `inference_all_KK_quantile_regr_ivwc_abstract.R`, `inference_all_KK_quantile_regr_one_lik_abstract.R`,
    `inference_count_KK_cond_poisson.R`, `inference_incidence_KK_cond_logit_glmm_abstract.R`,
    `inference_mixin_kk_passthrough_compound.R`, `inference_survival_coxph.R`,
    `inference_survival_GLMM_weibull_frailty_loggamma.R`, `inference_survival_KK_strat_cox.R`,
    `inference_survival_strat_cox.R`. Preferred fix: do the scaling inside `edi_reduce_preserve_cols()` (or the
    kernel, alongside `tol`), so every caller gets it in one place, rather than patching each caller. The same
    question applies to the two design-side kernels above. Added done-when: the colon offset repro (age x 1000,
    age + 3e4, age + 1e5) keeps all columns through each direct caller's path, as
    `test-design-matrix-rank-check-scale-invariant.R` already checks for `drop_linearly_dependent_cols()`.
    Per [DECISION-v1.0.7-TODO-52](COMPLETED_DECISIONS.md#DECISION-v1.0.7-TODO-52) (2026-12-04) these drops stay silent too, as the docs now state.

  - 2026-12-04: the shared R reduction now checks rank, keep hints, and treatment aliasing on the
    scaled copy, including implicit-intercept callers. It returns the original matrix columns.
    The colon offset tests passed all 25 expectations. In the shared-kernel test file the numerical
    checks passed; its source survey flagged a direct pivot use in `DesignFixedRerandomization` that
    already exists in the checkout. The native tolerance and removal of the R prune still need a
    compatible build.
  - Owner decision pending: [DECISION-v1.0.7-TODO-253](PENDING_DECISIONS.md#DECISION-v1.0.7-TODO-253) (scope of the native QR tolerance change).
  - 2026-12-22: redirected the native Cox surrogate’s R-side rank check through the shared scaled reducer
    after centering within strata. The design-side KK21stepwise source survey records its intentional use
    of the existing least-squares pivot. The native tolerance and removal of the R prune remain open.
  - 2026-12-23: `qr_reduce_preserve_cols_cpp(X, required_cols, tol = -1)` takes the tolerance. With `tol >= 0` it keeps
    a column iff its residual exceeds `tol` times the column's own norm (the rule of R's `qr()`); negative keeps the
    machine-precision rule. `edi_reduce_preserve_cols()` passes its `tol` and the R prune is gone; the rank test still
    runs on the scaled copy. The v1.0.7-TODO-251 speedup was already in the file. Checked with the new `.cpp` compiled
    alone and swapped into the namespace: the old helper (prune) and the new one gave the same result on all 12,000
    calls (6,000 random matrices, each with an explicit and an implicit intercept: exact, dummy, near-collinear at
    1e-13 to 1e-3, treatment-aliased, scaled and offset columns), and `tol = -1` matched the old kernel on 4,500 of
    4,500. The shared-kernel test (new tolerance tests included) and the scale-invariance test (colon offsets) pass.
    Left: the owner's rebuild, a rerun of both test files against it, and the design-side ruling below. The two design
    selectors are unchanged; how often the shared rule would differ from them is in the decision.

<a id="todo-254"></a>

- [x] TODO-254 (added 2026-11-29, agent; found by v1.0.7-TODO-251): **The sites that call `qr_reduce_preserve_cols_cpp`
  with only the intercept and treatment required pick the other columns by residual norm, so when a covariate is
  aliased with the treatment plus other covariates, beta_T depends on that choice.** Affects
  `reduce_design_matrix_preserving_treatment()` (and its `_fixed_covariates` fallback), `reduce_preserve_cols_matrix()`
  (KK quantile IVWC), the KK quantile one-lik stack and CoxPH. Evidence: on 100 subjects with covariates x1, x2 and
  xw = w + x1, an interim v1.0.7-TODO-251 build that sent `create_design_matrix()` and the hardened dropper through
  the kernel with only `c(1, 2)` required moved `InferenceCountQuasiPoisson` from 0.330 to 0.114 and
  `InferenceIncidRiskDiff` from 0.175 to 0.004 (the kernel kept xw and dropped x1; the shipped migration passes every
  column in priority order instead and matches the old estimates exactly). The existing sites above have the same
  exposure; on these fixtures their residual-norm pick happened to be x1. In this case beta_T is not identified by
  the full matrix, so any answer is a convention.
  - Decided 2026-11-29 (owner): (a) design order everywhere, plus a once-per-object warning when the treatment is not
    identified; see [DECISION-v1.0.7-TODO-254](COMPLETED_DECISIONS.md#DECISION-v1.0.7-TODO-254).
  - Done when: the ruling is applied to every site, and a test pins beta_T on the xw = w + x1 fixture for each.
  - 2026-11-29 (agent): done per the ruling. The last direct kernel callers (`reduce_design_matrix_preserving_treatment()`
    and its fixed-covariates step, `reduce_preserve_cols_matrix()`, the KK quantile one-lik stack, both CoxPH sites) now
    call `edi_reduce_preserve_cols()`, so `qr_reduce_preserve_cols_cpp` has one R caller (the source scan in
    `test-rank-deficient-column-reduction-shared-kernel.R` enforces it). The helper takes `treatment_col` and, on
    rank-deficient input only (one more `qr()`), flags a treatment in the span of the other columns; given the object
    it raises `edi_treatment_not_identified_warning` once per object (`cached_values$treatment_not_identified_warned`),
    never inside a resampling operation, naming the dropped columns. Wired into `create_design_matrix()`, the hardened
    dropper (treatment = the required column named treatment / w, else the only one, else the second of `c(1, 2)`), and
    every class-method site. Free functions (`kk_strat_cox_drop_within_strata_aliased_cols()`, the zero-augmented and
    Cox-PL helpers, the negbin wrappers) have no object and stay silent; their classes reduce through a warning site
    first. 52-class x 5-fixture harness against the original code: every change is on a fixture where the warning
    fires, plus the `InferenceOrdinalGCompMeanDiff` fix of v1.0.7-TODO-256: `InferenceContinLin` absent level
    0.3846 to 0.3626 (level c only in the treated arm; `treatment:fc` aliases the treatment), the KK quantile IVWC
    classes on the KK absent-level fixture (continuous 1.2106 to 1.1201, proportion 0.6910 to 0.6738; small reservoir,
    two difference columns dropped). The other 250 finite estimates and all 247 finite SEs are unchanged. Tests: warning
    on xw = w + x1 (OLS; it also fires for LogRegr, Poisson, CoxPH, PropOdds, Lin), none on duplicate, dummy-pair,
    constant and absent-level covariates, once through a bootstrap and a randomization call (OLS, Lin), and design order
    for `reduce_design_matrix_preserving_treatment*()` where residual norm would keep a different column.

<a id="todo-255"></a>

- [x] TODO-255 (added 2026-11-29, agent; found by v1.0.7-TODO-251): **The survreg helpers reduce covariates without the
  intercept that `survreg` adds.** `robust_survreg_with_surv_object()` (`R/EDI/R/helper_robust_regression.R`, used by
  `helper_survival_fits.R` and the KK21 / KK21-stepwise designs' weights) and `fast_weibull_regression(use_rcpp = FALSE)`
  (`R/EDI/R/helper_glm_fit.R` ~L1043) call `drop_linearly_dependent_cols()` on X without an intercept column, so a
  covariate set summing to a constant (both dummies of a factor) is kept; `survreg` then reports an NA coefficient and
  `robust_survreg_with_surv_object()` retries with jitter up to `num_max_iter` (50) times before giving up. Not
  reproduced on a class; found by reading.
  - Fix: reduce with `edi_reduce_preserve_cols(X, 1L, implicit_intercept = TRUE)` where column 1 is the treatment, or
    with no required column in the generic helpers; check the KK21 design weights do not change on full-rank data.
  - Done when: a test with complementary dummies fits on the first try, and full-rank results are unchanged.
  - 2026-12-03: both R helpers rank the covariates together with an implicit intercept.
    A three-indicator fixture fits on the first try and agrees with a reference
    `survreg` factor fit. Full-rank fallback and both KK21 survival weight
    references also passed, for 56 expectations across four files.

<a id="todo-256"></a>

- [x] TODO-256 (added 2026-11-29, agent; found by v1.0.7-TODO-251): **`InferenceOrdinalGCompMeanDiff` gives -0.079 when a
  covariate equals treatment + another covariate, against 0.395 on the same data without that covariate; the other 28
  fixed-design classes that fit this fixture give their no-xw estimate.** Fixture: `DesignFixedBernoulli`, n = 100, alternating
  w, x1 and x2 standard normal (seed 101), xw = w + x1, ordinal y from `cut(0.5 w + 0.4 x1 - 0.2 x2 + rlogis(n))`.
  Not caused by the shared kernel's column rule: forcing priority order (design order) gives the same -0.079. Not
  investigated further; the class's fit path may hold xw fixed while toggling w, or build its matrix without the
  reduction `create_design_matrix()` applies.
  - Done when: the cause is found and the estimate either matches the no-xw estimate or the class refuses with a reason.
  - 2026-11-29 (agent): cause found and fixed. It is the non-identified case of DECISION-v1.0.7-TODO-254, made worse:
    `shared()` fitted `[w, X]` with no column reduction at all (only the weighted bootstrap path called
    `reduce_design_matrix_preserving_treatment()`), so the point estimate came from an aliased fit while the bootstrap
    used the reduced design. `shared()` now reduces the same way: xw = w + x1 gives 0.3951517, exactly the no-xw
    estimate, with the not-identified warning; the complementary-dummy fixture (d1 + d2 = 1, aliased with the
    thresholds) goes from 0.4144073 to 0.4010071, exactly the estimate with d2 removed.

<a id="todo-257"></a>

- [x] TODO-257 (added 2026-11-29, agent, owner request; follow-up to v1.0.7-TODO-239): **Nine more classes refit the
  randomization observed statistic from a stored warm start's Fisher matrix, the pattern that made the incidence GLM
  rand p-values NA after `compute_estimate()`.** v1.0.7-TODO-239 fixed `InferenceIncidLogRegr`,
  `InferenceIncidProbitRegr` and `InferenceIncidModifiedPoisson`: on (quasi-)separated data the stored Fisher is
  near-singular, the observed-statistic refit in `compute_treatment_estimate_during_randomization_inference()` leaves
  the coefficient cap, and `compute_rand_two_sided_pval()` returns NA with no warning (reason
  `randomization_observed_statistic_unavailable`) only when the estimate was computed first. The same warm-Fisher refit
  appears, unchanged, in `inference_incidence_KK_marginal.R`, `inference_count_robust_poisson.R`,
  `inference_count_KK_combined.R`, `inference_ordinal_gcomp.R`, `inference_ordinal_cloglog.R`,
  `inference_ordinal_cauchit.R`, `inference_ordinal_adj_cat_logit.R`, `inference_proportion_zero_one_inflated_beta.R`
  and `inference_survival_dep_cens_transform.R`. No real-data corpus row shows them failing this way yet.
  - Investigate first: for each, whether a quasi-separated (or boundary) fixture makes the estimate-first rand p-value
    differ from the fresh-object one; the fix is v1.0.7-TODO-239's (retry without the stored Fisher, then cold).
  - Done when: each class either has a test pinning fresh == estimate-first on such a fixture, or is shown not to be
    affected (with the reason recorded here).

  - Verified 2026-12-04. Eight callable classes agree with and without a prior estimate on
    zero-cell count/incidence, quasi-separated ordinal, and boundary-mass proportion fixtures.
    Tests check the public p-value and the finite refitted statistic. DepCensTransform explicitly
    refuses randomization because the treatment-dependent censoring model changes under
    reassignment, as pinned in its dedicated bulk test. No observed-refit code change was needed.


<a id="todo-207"></a>

- [x] TODO-207 (added 2026-11-29, agent; found by the native C++ suite, v1.0.7-TODO-12 target A):
  **`optimize_likelihood_lbfgs()` (`R/EDI/src/_helper_functions_core.h`) mishandles non-finite input.**
  - **F1:** it judges convergence on the gradient alone. With an objective of +Inf everywhere and a finite gradient
    that vanishes at (1, -2), it returns `converged = true` with `value = inf`. `optimize_likelihood_newton_then_lbfgs()`
    inherits this, so the default `"newton_raphson"` path reports it too. Plain Newton does not: it stops on a
    non-finite value.
  - **F2:** from a NaN start, LBFGSpp runs all `maxit` iterations: 5002 objective calls for `maxit` = 50, each line
    search using up its 100 trials. The result then says `hit_iteration_cap = true`, a cap rather than a non-finite
    failure.
  - Neither was seen on a real fit. Both came from analytic objectives in
    `cpp_tests/optimizer/test_optimizer_edge_cases.cpp`, which pins each as a `[!shouldfail]` test case.
  - Fix:
    - Never report `converged` unless the value is finite.
    - Evaluate the start once, and return a non-converged, not-capped failure when the value or gradient there is
      non-finite.
    - The header is included by most kernels, so the fix needs a user-run build (G1).
  - Done when: both `[!shouldfail]` tags are removed and those cases pass.
  - Done 2026-11-29 (agent): in `optimize_likelihood_lbfgs()`, a new `LbfgsStartCheckFunctor` checks LBFGSpp's own
    first evaluation (no extra objective call on a finite fit) and aborts the run when the start's value or gradient
    is non-finite; the result is `converged = false`, `hit_iteration_cap = false`, `niter = 0`, params = the start.
    After the run, a fit whose value or params are non-finite is never `converged`. The Newton-then-L-BFGS wrapper
    then keeps Newton's failed result, so the default path is fixed too. Finite fits are unchanged. Both
    `[!shouldfail]` tags are dropped; `test_optimizer`, `test_cox`, `test_smoke` pass in the gcc and ASan/UBSan
    builds. A 60 s `fuzz_coxph` run was clean (142k runs). A 60 s `fuzz_logistic_regression` run found
    `converged = true` with non-finite coefficients (n = 1, p = 4, special covariates, `newton_raphson`, smart cold
    start; base64 `KycjK2///0NMQVVERV9DT0RFXwESACsrxHY9AAArKysrKytvb29TU/8A`). That path is the logistic kernel's own
    Newton loop, which calls none of the changed code, so it is a separate, untracked defect. Needs the owner's rebuild
    (G1). Behaviour change: a finite start with an infinite likelihood but finite gradient no longer lets LBFGSpp
    step out into the finite region; it now fails at once.

<a id="todo-208"></a>

- [x] TODO-208 (added 2026-11-29, agent; found by the native C++ suite's Cox fuzz harness, v1.0.7-TODO-12 target C):
  **The Cox kernel reports `converged = true` with NaN coefficients when a covariate is NaN or Inf.**
  - Cause: a non-finite covariate makes `eta`, its max and every risk-set sum `S0` NaN. In both
    `compute_cox_neg_ll_only()` and `compute_cox_ll_grad_hess_fast()` (`R/EDI/src/fast_coxph_regression.cpp`), the
    guard `if (count_dk > 0 && S0 > 0)` is then false at every event time. So the negative log partial likelihood is
    0 everywhere, the gradient and Hessian are 0, and `cox_newton_raphson()` stops on |Δ neg-ll| = 0 < tol after one
    iteration.
  - Reachable from Python: the `edi_kernels.fast_coxph_regression` binding passes `X` to the kernel unchecked. Not
    checked whether the R front ends filter non-finite covariates first.
  - Minimal input: n = 1, one death, X = (NaN, NaN, NaN, NaN) with a NaN warm start. The fuzz artifact, base64:
    `nRAAEADT09PT0wn///7/AAAAC9MA`.
  - Fuzzing with finite covariates only found nothing else: 315k runs in 60 s, clean.
  - Fix: `cox_fit()` should return the unavailable result (NaN, not converged) when X or the warm start is
    non-finite, as it already does for data with no events. Consider failing loudly in the two likelihood functions
    when `S0` is NaN, instead of skipping the term.
  - Done when: the artifact is committed to `cpp_tests/fuzz/corpus/coxph/` as a regression case, and the harness
    replays it clean. Until then, the nightly `fuzz (coxph)` job is expected to find it again.
  - Done 2026-11-29 (agent): `cox_fit()` returns the unavailable result when any stratum's X or the warm start is
    non-finite, before either optimizer runs, so every Cox entry point (stratified included) is covered. The
    likelihood functions are unchanged. Regression: `cpp_tests/cox/` case "a non-finite covariate or warm start
    gives an unavailable fit" (NaN/±Inf covariate and NaN warm start, both algorithms) and the corpus seed
    `crash-nan-covariate-converged`. A fresh 60 s fuzz run was clean (174k runs). Needs the owner's rebuild to
    reach the installed package.

<a id="todo-209"></a>

- [x] TODO-209 (added 2026-11-29, agent, owner request; found while working on v1.1.0-TODO-272): **The pre-push hook
  does not regenerate help pages when a class's set of methods changes with no doc-comment edit.**
  - `scripts/pre-push` runs `R/fast_roxygenize.R` only when the pushed diff adds or removes a `#'` line, touches an
    `[[Rcpp::export]]`, or changes `R/fast_roxygenize.R` / `R/r6_method_link_rules.R`. Adding, removing or moving a
    component method, or rewiring a class in `define_inference_class()`, changes which method sections and links a
    page should have without touching any of those, so `man/*.Rd` goes stale.
  - Today `test-rd-component-methods-linked.R` catches the drift afterwards, so nothing ships broken, but the push
    fails instead of regenerating.
  - Fix: also trigger regeneration on such changes (e.g. a diff touching a `*Source` list, an `InferenceExt*` list
    or a `define_inference_class()` call), keeping the hook lean.
  - Done when: a push that only adds a component method regenerates the affected Rd pages.
  - 2026-12-03: the pre-push diff detects method signatures, method aliases and component
    wiring changes before invoking the existing generator. Bash syntax and eight
    focused diff cases passed, including a component-only method addition and
    two negative controls.
  - Closed 2026-12-12 after an end-to-end push to a temporary local remote. The fixture's sole pushed change added
    `ParametricLikelihoodBootstrap` to `InferenceCountPoisson` with no roxygen edits. The hook invoked
    `fast_roxygenize.R`, regenerated `InferenceCountPoisson.Rd` with links to both bootstrap diagnostic methods,
    and stopped the push with the regenerated-docs message before the install stage. Verified that the local remote
    stayed at the baseline commit.

<a id="todo-210"></a>

- [x] TODO-210 (added 2026-11-29, agent, owner request): **The Weibull-frailty loggamma migration golden test has 3
  failures.**
  - Seen 2026-11-29 in `R/dev_tests/testthat_bulk/test-survival-glmm-weibull-frailty-loggamma-*-migration-golden.R`
    (see also `testthat_bulk/_problems/test-survival-glmm-weibull-frailty-loggamma-ivwc-migration-golden-94.R`).
    They predate the v1.1.0-TODO-272 doc work and were not caused by it; not yet investigated.
  - Done when: the cause is found and either the code is fixed or the goldens are re-pinned with a reason.
  - Verified 2026-12-06: both goldens pass (35 IVWC and 43 OneLik assertions) against the rebuilt EDI.
    Fixed the case label so both goldens request 19 randomization draws and assert a finite p-value.
    The three historical failures still need a confirmed cause.
  - Checked 2026-12-07 (agent): both goldens pass on an `EDI_UNITY=0` build of 3b40f987 (IVWC 34, OneLik 43
    assertions). Cause still not confirmed: the `_problems/...-94.R` record is not in the repository, and the
    pre-5927ab99 test versions run against today's build stop on the unified-API move (the IVWC legacy generator read
    `approximate_bootstrap_distribution_beta_hat_T` from the mixin's public list, now private), not on the original
    failures. Reproducing them needs a build of the 2026-11-29 tree.
  - Checked 2026-12-18 (agent; owner's 15:52 build, `load_all(compile = FALSE)`): both goldens pass again (IVWC 36,
    OneLik 45 assertions, 0 failures). They have now passed on three builds (2026-12-06, 12-07, 12-18). The cause of the
    2026-11-29 failures can only be found by building that tree, which agents may not do (CLAUDE.md, no full builds).
    Proposal for the owner: close as not reproducible, with the goldens unchanged.
  - 2026-12-22: both migration tests again passed their assertions. The IVWC fixture still used an obsolete
    `rand_pval` label, leaving the randomization call at nine draws. It now overrides `randomization_pval`
    to 19 draws and verifies a finite p-value. This explains the current warning, while the cause of the
    three historical failures is unconfirmed.
  - Closed 2026-12-22 (owner): not reproducible. Both goldens pass on every build checked since (2026-12-06, 12-07,
    12-18 and 12-22), and their pinned values are unchanged. The cause of the three 2026-11-29 failures was never
    found; reopen if either golden fails again.

<a id="todo-211"></a>

- [x] TODO-211 (added 2026-11-29, agent, owner request): **`InferenceAllKKMeanDiffIVWC` is not bit-reproducible
  under a fixed seed.**
  - Two runs with the same seed differ by about 1e-16 relative. Harmless numerically, but it breaks exact-equality
    goldens and any test comparing results with `identical()`.
  - Likely cause (unverified): a summation whose order depends on threading or on hash/environment iteration order.
  - Done when: the cause is found and two identically seeded runs give identical results, or the tolerance is
    documented as intended.

  - Verified 2026-12-06. Five independent single-core R sessions used the same seed on the continuous,
    incidence, and ordinal KK14 fixtures, through both the production and forced reusable-worker paths.
    All six distributions were bit-identical across the five sessions. The historical sweep observed
    last-bit differences on the forced path on another build. The class now documents numerical
    reproducibility across builds and resampling paths. The existing cross-path sweep uses its
    `1e-8` absolute comparison tolerance. No estimator or RNG change was needed.


<a id="todo-212"></a>

- [x] TODO-212 (added 2026-11-29, agent, owner request; follow-up to v1.1.0-TODO-272): **Retire
  `InferenceKKPassThroughCompound`.**
  - It is the next candidate for deletion in the class-tree cleanup
    (`R/EDI/R/inference_all_abstract_KK_passthrough_compound.R`). It is still referenced from about ten files,
    including the KK OLS IVWC, KK cond-logit, KK robust-regression OneLik, KK quantile-regression IVWC, Weibull
    frailty normal, KK BAI and KK LWA Cox IVWC classes, `contracts_mixins.R` and `inference_class_registry.R`.
  - Done when: those classes get the behavior from a component or mixin instead, the class is deleted, and the
    registry, contracts, golden and wiring tests pass.

  - 2026-12-06: removed the production generator, registry entries and help topic. Concrete classes
    already compose KKCompound/KKPassThrough. Kept the original stacked-model helpers and rebuilt the
    legacy goldens with test-only parents. Four focused wiring, golden and resampling test files
    passed 122 assertions; the IVWC golden passed another 26. A registry-clear failure reproduced
    on the pre-change checkout. The broader mixin file hit an unrelated temporary-generator
    duplication error in the unified API's locked `estimate_context_store`.


<a id="todo-214"></a>

- [x] TODO-214 (added 2026-11-29, agent, owner request; found by the native C++ suite's logistic fuzz harness,
  v1.0.7-TODO-12 target C, during the v1.0.7-TODO-207 fuzz run): **The logistic kernel reports `converged = true`
  with NaN coefficients on non-finite covariates.**
  - The bug: `fuzz_logistic_regression` found a fit that reports `converged = true` with NaN coefficients. The input
    is 1 row, 4 covariates with NaN/Inf allowed, `newton_raphson`, smart cold start. It still reproduces on the
    fuzzer rebuilt with the v1.0.7-TODO-207 fix.
  - Probably separate from v1.0.7-TODO-207: it goes through the logistic kernel's own Newton/IRLS loop in
    `R/EDI/src/fast_logistic_regression.cpp` (roughly L200-456), which calls none of the shared optimizers. The
    kernel's L-BFGS branch (about L149) already sets `converged = fit.converged && allFinite`. It looks like the same
    bug as the Cox one (v1.0.7-TODO-208). Not proven: the input was not replayed on a build without the TODO-207
    change.
  - Crash input, base64: `KycjK2///0NMQVVERV9DT0RFXwESACsrxHY9AAArKysrKytvb29TU/8A`. Replay: decode it with
    `base64 -d > in.bin`, then run `fuzz_logistic_regression in.bin` (build: `cpp_tests/README.md`, Fuzzing).
  - Reachability: not checked whether the R front ends or the Python binding filter non-finite covariates first.
  - Fix (proposed): return the unavailable result (NaN, not converged) when X or the warm start is non-finite, before
    any optimizer runs, as v1.0.7-TODO-208 did for Cox; or make the Newton/IRLS loop's convergence test require
    finite coefficients and value. Check the probit and other kernels with their own Newton/IRLS loops for the same
    pattern.
  - Until fixed, the `sanitize` job of `.github/workflows/cpp-tests.yml` (60 s of fuzzing per harness) and the nightly
    `fuzz (logistic_regression)` job are expected to find it again.
  - Done when: a `cpp_tests/` regression case covers it, the crash input is committed to
    `cpp_tests/fuzz/corpus/logistic_regression/` and replays clean, and a 60 s fuzz run is clean.
  - Done 2026-12-03 (agent): cause found. The fuzz input's covariates were finite (up to +-1e300); the warm start held
    `inf`. Then eta was infinite, mu saturated at y = 1 exactly, the score was 0, and the IRLS `grad_norm < tol` test
    passed after one iteration at the non-finite start. So it was independent of v1.0.7-TODO-207.
    - Fix (`fast_logistic_regression_impl()`): a non-finite X or warm start returns the unavailable result (NaN
      coefficients, mu, XtWX and score; not converged, not capped) before either optimizer runs, as v1.0.7-TODO-208
      did for Cox. Also, the IRLS path never reports converged, or capped, with non-finite coefficients. Finite fits
      are unchanged.
    - Regression: the new target `cpp_tests/logistic/` (only `fast_logistic_regression.cpp`). It covers the decoded
      fuzz input, NaN/+-Inf covariates and warm starts under irls, newton_raphson and lbfgs, with and without
      estimate_only, plus a finite control. Against the unfixed kernel, 2 of its 3 cases fail (83 assertions).
    - The crash input is committed as `corpus/logistic_regression/crash-infinite-warm-start-converged` and replays
      clean. A 60 s fuzz run was clean (123k runs). All 22 CTest cases pass with gcc and under ASan/UBSan.
    - Needs the owner's rebuild to reach the installed package and the wheel. Not checked: the probit and other
      kernels with their own Newton/IRLS loops.

<a id="todo-215"></a>

- [x] TODO-215 (added 2026-11-30, agent, owner request; from the review of calibration campaign `2026-11-15-e36c7710`):
  **The calibration study's RMST truth is computed at the wrong horizon, so `InferenceSurvivalRestrictedMeanDiff`
  fails non-null coverage at n = 50.** This is a bug in the check, not in EDI.
  - Symptom: Wald coverage of the true estimand 0.73 at Fixed:Bernoulli n = 50 power50 (0.76 / 0.84 at
    Bernoulli@0.2 power50 / power20), both `~.` and `~1`; n = 200 passes (0.93), and the null cells pass at every n.
    Reproduced on the current tree (EDI installed 2026-11-30): 300 reps of Fixed:Bernoulli n = 50 power50 give
    coverage 0.69, mean estimate 0.465 against the truth file's 0.927.
  - Cause: with no user `tau`, the class uses the smaller arm's largest observed time
    (`R/EDI/R/inference_survival_rmst.R:365`, `rmst_default_horizon()`), which grows with n.
    `R/dev_tests/calibration/calibrate_study_truths.R` takes each class's truth as its estimate on samples of
    `--n-big` 20000, so the RMST truth is the difference at tau = 10-15, while n = 50 samples use tau = 3.56 (median;
    10-90%: 2.5-5.0). On the study's DGP: n = 20000 at the default tau gives 0.85-0.92; n = 20000 with tau fixed at
    3.56 gives 0.49-0.52; the n = 50 mean estimate is 0.485. The estimator is fine; the target is wrong. n = 200 is
    close enough to pass.
  - Fix (proposed): make the truth match the horizon each replicate uses. Either compute the RMST truth per replicate
    at that replicate's own tau (e.g. tabulate the n-big RMST difference on a grid of fixed tau with
    `InferenceSurvivalRestrictedMeanDiff$new(des, tau = t)` and interpolate in `cal_study_estimand_true()`), or have
    the study pass a fixed `tau` to this class in both the shards and `calibrate_study_truths.R`. The second is simpler
    but stops the study from testing the default horizon. Check other classes whose estimand depends on a
    data-driven horizon or quantile the same way.
  - Done when: the next campaign's RMST non-null cells at n = 50 pass, or any that still fail have another cause
    recorded here.
  - **Status 2026-12-01 (agent): per-replicate-tau truth implemented (uncommitted, calibration code only, no package
    change); the next campaign is what checks it.**
    - Correction: the first draft of this TODO also suggested checking `InferenceSurvivalKMDiff`. It does not apply:
      KMDiff estimates the difference in KM medians (`R/EDI/R/inference_survival_km_diff.R:4`), which has no horizon.
      It is removed from the Fix bullet.
    - Change, `calibration_study_common.R`:
      - `CAL_STUDY_HORIZON_CLASSES` (RMST: horizon = `private$rmst_horizon()`, fixed via `tau = t`) and
        `CAL_STUDY_HORIZON_GRID` (tau = 0.25-15 by 0.25).
      - `cal_study_replicate_horizon()`.
      - `cal_study_estimand_true(..., horizons, horizon_truths)` interpolates the grid truth linearly at the
        replicate's own horizon. Outside the grid, or where fewer than 75% of the n-big fits were finite, the truth is
        NA. Without a grid table it keeps the old truth.
      - `cal_study_run_rep()` records each horizon class's horizon at power effects only. Its new argument
        `horizon_truths` defaults to the table, so `run_calibration_study.R`'s CLI, the matrix fields and the ledger
        are unchanged. Pinned campaigns (shards check out their own commit) are unaffected.
    - Change, `calibrate_study_truths.R`: also writes `--horizon-out` (default
      `calibration_study_horizon_truths.csv`): the n-big estimate with tau fixed at each grid point, median of k = 8.
      Ran it as `--only InferenceSurvivalRestrictedMeanDiff --response-types survival --cores 3`: 96 jobs in 141 s,
      1,440 grid rows, 90 NA (grid points beyond the n-big horizon). Committed table:
      `R/dev_tests/calibration/calibration_study_horizon_truths.csv`. `calibration_study_truths.csv` is
      untouched; a scratch rerun changed only `mean_fit_secs` and the date.
    - Test: `R/dev_tests/testthat_bulk/test-calibration-horizon-dependent-truth-per-replicate.R`, 58/58
      expectations pass. The existing `test-calibration-kk-clmm-score-randomization-procedure.R` and
      `test-calibration-class-major-order.R` still pass.
    - Verified on the study's DGP: `cal_study_run_rep()`, Wald, installed EDI, 300 reps each. Coverage, old truth ->
      new truth:

      | Cell | Old truth | New truth (mean) | Coverage, old -> new |
      |---|---|---|---|
      | Fixed:Bernoulli n = 50 power50 | 0.927 | 0.514 | **0.693 -> 0.963** |
      | Bernoulli@0.2 n = 50 power50 | 0.947 | 0.472 | 0.747 -> 0.913 |
      | Bernoulli@0.2 n = 50 power20 | 0.483 | 0.245 | 0.830 -> 0.927 |
      | Fixed:Bernoulli n = 200 power50 | 0.394 | 0.324 | 0.923 -> 0.947 |

      `~.` and `~1` are identical, since the class ignores covariates. At n = 50 power50 the mean estimate is 0.465.
    - Still low: the prob_T 0.2 cells (0.91-0.93). The mean estimate there sits about 0.12 above the per-replicate
      truth (0.591 vs 0.472). That is the default horizon's bias at unequal allocation, which also shows at the null
      (v1.1.0-TODO-263: with tau fixed inside both arms' support the bias goes away). So those cells may still fail in
      the next campaign. The other cause is recorded here, as the Done-when allows.
    - Left: the next campaign (pinned after this is committed) must show the n = 50 prob_T 0.5 RMST non-null cells
      passing.
  - Rechecked 2026-12-22 in campaign `2026-12-16-07f89a8a`, wave 20 (results commit `2d95db5`): all 66
    available n = 50 Wald power20 coverage cells passed. Bernoulli coverage was 0.954 at equal allocation
    and 0.934 at prob_T 0.2, with 500 finite intervals per formula. The original power50 cells have not yet
    appeared in that snapshot. A local equal-allocation check on fresh seeds 16001–16200 gave 195/200
    coverage at power50 and 192/200 at power80 for each formula. The horizon-dependent truth tests passed.
  - Wave 22 (results commit `9897d0a`) added 66 completed n = 50 Wald power50 cells, all unflagged,
    bringing the n = 50 total to 132 at power20 and power50. The original Bernoulli power50 cells
    covered in 477/500 reps per formula at equal allocation and 458/500 at prob_T 0.2. The campaign
    had yet to publish the n = 50 power80 cells.
  - Resolved 2026-12-23. In archived wave 23 (`cd363acd`), all 132 published n = 50 Wald power20 / power50 cells
    remained unflagged, including the original failures. Those tests used the corrected replicate-specific horizon.
    Wave 23 did not yet contain n = 50 power80. A separate 300-replicate Wald check on fresh seeds 17201–17500
    had 283/300 coverage at Bernoulli@0.5 and 275/300 at Bernoulli@0.2 for each formula, with no missing intervals.
    The unequal-allocation bias of the default horizon remains tracked by v1.1.0-TODO-263.

<a id="todo-216"></a>

- [x] TODO-216 (added 2026-12-01, agent; found by the v1.0.7-TODO-10 triage of v1.1.0-TODO-159): **`InferenceOrdinalCloglogRegr`:
  the parametric-bootstrap estimate and CI were negated, and `compute_param_bootstrap_pval(delta)` tested `-delta`.**
  - Cause: `extract_param_bootstrap_estimate_coef()` (`R/EDI/R/inference_ext_param_bootstrap_estimate.R`) reads the
    treatment entry of the kernel's `params`. The cloglog kernel stores slopes with the opposite sign to
    `compute_estimate()` (which returns `-b_native`; `simulate_under_lik_null()` already flips them). So
    `compute_param_bootstrap_estimate()`, `compute_param_bootstrap_confidence_interval()` and the reflection
    p-value were all on the native scale.
  - Repro: calibration ordinal DGP, n = 200, effect 0.4, `~.`. The estimate is +0.108 and the asymptotic CI
    [-0.25, 0.47]. The parametric-bootstrap estimate came back as -0.110 and its CI as [-0.46, 0.25], and the p-value
    was 0.23 at delta = estimate and 0.99 at delta = -estimate. At delta = 0 the reflection is symmetric, so null
    p-values (and the calibration size cells) were never affected.
  - Fixed 2026-12-01 (uncommitted, R only): the cloglog class overrides `extract_param_bootstrap_estimate_coef()` to
    negate. Every caller indexes the treatment column, and cloglog's `simulate_under_lik_null()` ignores its `delta`
    argument, so this one flip is enough. With the fix applied to the installed EDI at runtime (`R6 $set`), the same
    data give estimate 0.123, CI [-0.25, 0.46], p(estimate) = 0.98, p(-estimate) = 0.29 and p(0) = 0.51.
    - Regression test: a new case in `R/EDI/tests/testthat/test-cloglog-parametric-bootstrap-native-sign.R`. It
      fails 5 expectations on the installed build and passes 14/14 with the patched method.
    - NEWS bullet under "Bootstrap, jackknife and other resampling". Rd is not affected: the comment is in the
      private list, not roxygen.
  - Sweep: I ran every class with `supports_param_bootstrap_estimate()` on Bernoulli, n = 200, effect 0.5, `~.`,
    B = 99. Of 25 classes, 22 returned an estimate and 3 returned NA (ZeroInflatedPoisson, HurdlePoisson,
    StratCoxPH). Cloglog was the only sign flip.
    - `InferenceSurvivalDepCensTransformRegr` gave a parametric-bootstrap estimate of 0.48 against 0.64, about 0.9 SE,
      with p(estimate) = 0.38. **Explained and fixed 2026-12-01 (uncommitted, R only):** `simulate_under_lik_null()`
      (`R/EDI/R/inference_survival_dep_cens_transform.R`, was L836) kept the observed censoring time of every unit
      censored in the data (`C_use = ifelse(dead_obs == 0L, y_obs, C_sim)`) and drew C from the fitted bivariate
      log-normal only for event units. The refit models C jointly with T, so the replicates were not draws from the
      model being refit. Not a sign error.
      - Evidence: on the sweep data the bootstrap mean sat 0.54-0.76 bootstrap SD from the estimate at n = 200 and
        0.58-0.72 SD at n = 1000 (it does not shrink with n); with C drawn from the model, -0.09 to 0.04 SD. On the
        n = 200 sweep data the CI moved from [0.11, 0.90] to [0.22, 1.00] and p(delta = estimate) from 0.40 to 0.91.
        On a model-true DGP (rho = 0.5, effect 0.5, 40 seeds) the shift was -0.070 / -0.086 at n = 200 / 1000, and
        -0.001 / -0.005 with the fix. At effect 0 there is no shift either way, so null-size cells could not see it.
      - Fix: `y_sim = pmin(T_sim, C_sim)`. The simulator is shared, so the LR parametric-bootstrap null draws change
        too. NEWS bullet under "Bootstrap, jackknife and other resampling".
      - Regression test: `R/EDI/tests/testthat/test-dep-cens-param-bootstrap-draws-censoring-from-model.R`, through
        the `EDI_CAPTURE_DEP_CENS_PARAM_BOOT_DRAW` hook: censored units' simulated times must sometimes exceed their
        observed times. It fails 2 expectations on the installed build and passes 8/8 with the fix patched in at
        runtime (about 3 s).
      - Calibration campaign 2026-11-15-e36c7710 ran no parametric-bootstrap cells for this class.
  - Done when: both regression tests pass on a build with the fixes (they need no compile, so the next user install
    covers them).
  - Cloglog verified 2026-12-01 on the user's build installed 06:28 EST (after f86ebbe7, which reworked the override
    into `edi_extract_param_bootstrap_coef()`): `test-cloglog-parametric-bootstrap-native-sign.R` passes 14/14.
  - Both verified 2026-12-03 on the user's build installed 16:15 EST: the cloglog test passes 14/14 and
    `test-dep-cens-param-bootstrap-draws-censoring-from-model.R` passes 8/8.
  - Both regression files pass on the user's 2026-12-02 build: cloglog 14/14 and dependent censoring 8/8
    with the latter file's non-CRAN tests enabled.

<a id="todo-217"></a>

- [x] TODO-217 (added 2026-12-01, agent, owner request; from the real-data null wave of v1.1.0-TODO-271 step 1; implemented 2026-12-04, package regression verified 2026-12-06): **Weibull
  smart cold start explodes when a factor level has no events, and the fit reports converged.**
  - Symptom: `cgd` (survival, n = 128, blocking on `center`, w redrawn independently of (X, y), 200 redraws),
    `InferenceSurvivalWeibullRegr` `~.`: score size 0.87-0.88, Wald 0.46-0.51, LR 0.39-0.53. `~1` is nominal.
  - Cause: `weibull_aft_start()` (`R/EDI/src/_helper_functions_core.h` ~L984-1033) starts from an OLS fit on the
    event rows only. In `cgd` two centers have no events, so on those rows the intercept is a linear combination of
    the center dummies (rank 20 against p of about 22-23). On the standardized scale the collinearity holds only to
    rounding, so the column-pivoted QR in `try_safe_ols_solve()` (~L895) returns coefficients near 1e14 instead of
    failing. L-BFGS (`fit_weibull_aft_with_column_scaling()` / `optimize_fixed_likelihood()`,
    `R/EDI/src/fast_weibull_regression.cpp` ~L360-369) stops after 1 iteration with `converged = TRUE` and gradient
    norm 1.8e6. `weibull_fit_failed()` (`R/EDI/R/inference_survival_weibull.R:29`) checks only `converged` and
    finiteness.
  - Evidence: accepted full fits have neg log-lik 480-646 against `survreg`'s 321-323 on the same columns; treatment
    estimates are far off, sometimes with the wrong sign (0.838 vs -0.558), SEs 0.12-0.13 vs 0.31-0.34. The null refit,
    warm-started from that fit, lands *below* the full fit (460 vs 492): LR p = 1 in 48% of redraws, score p < 1e-10 in
    80%. With `smart_cold_start = FALSE` forced at runtime: Wald 0.040, score 0.100, LR 0.065, gradient 0.065 (the
    0.10 score excess is the known small-sample one, v1.1.0-TODO-188).
  - Not seen by the simulated campaign (v1.0.7-TODO-159; worst size 0.147): its covariates are continuous, so no factor
    level is event-free. Related to v1.0.6-TODO-117 (shared L-BFGS convergence rule), which does not catch this case on
    the 2026-12-01 build.
  - Fix (C++, needs the user's build): check the rank of the event-row design in `weibull_aft_start()` and fall back
    (all positive rows, or the legacy zero start) when it is deficient; and reject any start whose neg log-lik is worse
    than the legacy start's. An R-side guard that rejects a standardized retry worse than the failed fit does not help:
    the first cold fit already false-converges.
  - Done when: the `cgd` `~.` null redraw sizes match the `smart_cold_start = FALSE` numbers above, and a regression
    test with an event-free factor level matches `survreg`'s log-likelihood and treatment estimate.
  - **Done 2026-12-04 (agent, owner request; uncommitted; C++ checked by sourceCpp-ing `fast_weibull_regression.cpp` and
    swapping it into the installed 2026-12-03 16:15 build, no package build):**
    - Mechanism, refined: the failing call is the class's refit on R-side centered and scaled columns. Centering turns
      the dummy of an event-free level into a constant on the event rows, collinear with the intercept up to rounding;
      on the raw 0/1 columns the same fit was fine (the zero column is caught exactly).
    - Fix in `R/EDI/src/_helper_functions_core.h`: `weibull_aft_start()` checks the rank of the event-row design
      (pivoted QR, threshold 1e-9) and falls back to all positive rows, then to no smart start (NaN `log_sigma`, so the
      caller uses the legacy start). `weibull_aft_start_or_legacy()` also drops a smart start whose neg log-lik
      (new helper `weibull_aft_start_neg_loglik()`) is non-finite or worse than the legacy start's by more than
      max(1, 10%). A strict "no worse" rule broke `test-weibull-cold-retry-and-zero-col-components.R` (estimate off
      by 3e-6): on an n = 40 intercept + treatment fit the OLS start is slightly worse than zero (58.2 vs 57.1) yet
      L-BFGS ends closer to the MLE from it.
    - `cgd` `~.` null redraws, 200 each, same harness and seeds (old / new / old with `smart_cold_start = FALSE`):
      score 0.875 / 0.110 / 0.105, Wald 0.520 / 0.080 / 0.080, LR 0.410 / 0.110 / 0.110, gradient 0.360 / 0.110 /
      0.110; `~1` identical in all three. New matches the no-smart-start arm. (The 0.040 / 0.065 figures above came
      from the step-1 harness with different redraws.) The remaining `~.` excess (22 parameters, 44 events at n = 128)
      is the small-sample one of v1.1.0-TODO-188, not this bug.
    - Test `test-weibull-start-with-event-free-factor-level.R` (new): fails 12 of 16 expectations on the old kernel,
      passes 16 / 16 on the new one; the 7 other Weibull test files pass (132 expectations), as does
      `test-smart-start-helpers.R`. NEWS bullet under Changes that alter results → Survival responses.
  - Verified 2026-12-06: the event-free factor-level regression passed all 16 assertions against the rebuilt EDI.

<a id="todo-218"></a>

- [x] TODO-218 (added 2026-12-01, agent, owner request; from calibration campaign 2026-11-15-e36c7710): **`InferenceAllSimpleWilcox`
  on discrete responses (count, ordinal): the Wald CI often excludes its own Hodges-Lehmann estimate (sometimes lower > upper),
  and the study's truth is a lattice value, so 474 non-null coverage cells fail.**
  - Symptom (campaign, power cells only; the null cells pass): Wald coverage of the true estimand, averaged over designs,
    ordinal 0.37-0.69 at power80 and 0.55-0.87 at power20 / power50 (n = 50 and 200), count 0.77-0.86 at n = 200 power50 /
    power80 (n = 50 passes). 332 ordinal + 142 count cells, both formulas, 21 designs. Continuous and proportion responses
    pass (0.96-0.98). The same cells carry the class's bias flags at n = 200 (198 count, 140 ordinal; reported, not gated).
  - (a) Package: local check 2026-12-01 (installed EDI, harness `run_calibration_study.R`, ordinal, DesignFixedBernoulli,
    n = 200, power80, reps 1:40): the HL estimate is 0 in 37 of 40 fits, but 62.5% of the 80 Wald CIs exclude the estimate
    (e.g. [2.1e-05, 0.99997] with estimate 0) and 2.5% are inverted ([4.0e-05, 1.1e-05]). Coverage of the truth 0 was
    0.375, as in the campaign. On heavily tied data the rank-sum inversion returns bounds a hair inside the lattice step
    instead of the step itself. Look at how the CI is inverted (the `stats::wilcox.test(conf.int = TRUE)`-style search in
    `R/EDI/R/inference_all_simple_wilcox.R` and its kernel) when the statistic is a step function of delta.
  - Part (a) fixed 2026-12-02 (agent, uncommitted): cause: the class returned `stats::wilcox.test(conf.int = TRUE,
    exact = FALSE)$conf.int` as is (`compute_asymp_confidence_interval()` and `shared()`), and stats finds each bound
    with `uniroot(tol = 1e-4)` on the ties-corrected, continuity-corrected z(delta), a step function that jumps only at
    the pairwise differences. On lattice data the jumps are large and the HL estimate (median of the differences) sits
    on one, so the 1e-4 fuzz lands the root on either side of it (excludes the estimate) or both roots around the same
    jump (inverted). On 2,000 random tied fixtures the stats interval excluded the median or was inverted in 315.
    Fix: new `wilcox_rank_sum_step_ci()` (pure R, no C++) inverts the step function exactly: between jumps z depends
    on delta only through #(D > delta) with the within-arm ties correction, so the bounds are order statistics
    D_(k) of the pairwise differences (selected without forming D when n_T n_C > 4e6); lower <= HL <= upper by
    construction. Used only when the responses have ties (`wilcox_ci_with_tie_fix()`), so untied results are
    bit-identical; on tied data each bound is on the same jump stats finds (max |exact - stats| 9.8e-5 over the 2,000
    fixtures), at the lattice value. The SE back-solved from the CI width follows; a degenerate `[0, 0]` interval
    (the test rejects every shift but the estimate: 15 of 40 reps of an n = 200, 4-level ordinal fixture, where stats
    gave about `[-5e-05, 4e-05]`) leaves that SE `NA`. Bootstrap, randomization and the other resampling CIs of the
    class do not use this inversion (checked on the fixture: they contain the estimate). Siblings:
    `InferenceAllKKWilcoxIVWC` and `InferenceSurvivalGehanWilcox` build z/t intervals around their estimates, so they
    cannot exclude them; KK Wilcox does take its point estimate from `stats::wilcox.test()$estimate` (the uniroot root
    of z = 0, fuzzed the same way on tied data, e.g. 2e-05 for 0), not fixed here. Test:
    `R/EDI/tests/testthat/test-simple-wilcox-tied-data-ci-contains-hl-estimate.R` (ordinal and count fixtures, stats
    agreement, bisection path, pinned untied values); `test-simple-wilcox-constant-arms-estimate-pval-and-ci.R`
    (bulk) now compares to stats with tolerance 2e-4. NEWS entry under Bug fixes / Inference. Harness re-check
    (`run_calibration_study.R` under `load_all(compile = FALSE)`, ordinal, DesignFixedBernoulli, n = 200, power80,
    reps 1:40, 80 Wald CIs): 0 exclude the estimate (was 62.5%), 0 inverted (was 2.5%), 30% degenerate `[0, 0]`,
    coverage of the truth 0 now 1.00 (was 0.375). Remaining: part (b) and the next campaign.
  - (b) Check: `calibrate_study_truths.R` takes the n = 20000 estimate as the truth; on lattice y the HL shift is exactly 0
    (ordinal at every power effect; count at power20 / power50) or 1 (count power80), while the n = 50 mean estimate is
    0.16-0.47 (ordinal) and 0.12-1.43 (count). The finite-n estimator does not converge smoothly to an interior target, so
    even a correct CI is held to a degenerate truth.
  - Decided 2026-12-22 (owner): report coverage of the lattice truth for count and ordinal non-null cells without
    including them in the gate. See [DECISION-v1.0.7-TODO-218](COMPLETED_DECISIONS.md#DECISION-v1.0.7-TODO-218).
  - Pre-push sign check (2026-12-02, agent): the part (a) step interval is closed at lattice points the class's own
    test rejects. Ordinal large-effect replicate (Fixed:Bernoulli, prob_T 0.5 and 0.2, both formulas): HL estimate 1,
    CI `[0, 1]`, but p at 0 is 4.5e-06 (1.1e-05 at prob_T 0.2) and p at 1 is 0.047 (0.054). The test accepts only the
    open step (0, 1), so no closed interval can both contain the estimate and leave out every rejected point; stats'
    `[2e-05, 0.99997]` passed the sign check only because it left out the estimate. The four `sign` rows are listed in
    `R/dev_tests/calibration/prepush_calibration_known_failures.csv` and still apply at the closed lattice endpoints.
  - Closed 2026-12-22. The tied-data interval regression passed on checkout sources. The planner keeps the non-null
    count and ordinal replicates and excludes their Wilcoxon coverage tests from the gate's family size. The
    analyzer retains observed coverage in the summary and labels those cells report-only. Removed all 474 obsolete
    coverage exceptions. A synthetic gate regression verifies that undercoverage is still flagged for the Wilcoxon
    null, continuous non-null Wilcoxon, and other ordinal methods.
  - Campaign `2026-12-16-07f89a8a`, wave 22 (results commit `9897d0a`), reported 396 discrete non-null Wald
    cells without flags under its original gate: count power20 and power50 (0.966–1.000 overall), and ordinal
    power20 (0.992–1.000). The remaining effect levels are descriptive under the new rule.

<a id="todo-219"></a>

- [ ] TODO-219 (added 2026-12-01, agent, owner request; from calibration campaign 2026-11-15-e36c7710): **The calibration gate
  does not track yield: cells whose p-value or CI is NA in every replicate are silently untested, and the roster plans
  procedures some classes never support.** A bug in the check.
  - The gate tests a cell only when it has at least 30 finite p-values / CIs (`MIN_FINITE`, `analyze_calibration_study.R`);
    yield is reported, never gated. Zero- or low-yield cells in the campaign (`calibration_summary.csv`, null stage):
    - `InferenceSurvivalKMDiff` Wald, n = 50, prob_T 0.2: n_p = n_ci = 0 on SeqOneByOneiBCRD, RandomBlockSize and SPBR; on
      the Fixed designs n_p was about 20% while n_ci was about 97%. On the installed build (2026-12-01) both are NA in
      20 of 20 reps on Fixed:Bernoulli@0.2 ("returned a non-finite interval"): the Brookmeyer-Crowley bound of the
      10-subject treated arm is unavailable and the Wald no longer falls back to the bootstrap (v1.0.6-TODO-225). So
      the class's small-arm Wald is never tested; its 6 failing power80 coverage cells (0.836-0.851, n = 50 prob_T 0.2,
      campaign build) are moot on the current build.
    - `InferenceOrdinalStereotypeLogitRegr` `~1`: all five procedures NA everywhere (nonestimable by design, documented
      in the class: a treatment-only stereotype fit is not identified). 33 designs x 3 n planned for nothing.
    - `InferenceSurvivalDepCensTransformRegr` `rand`: NA everywhere ("dep_cens_transform_randomization_not_supported").
    - `InferencePropFractionalLogit` score / LR / gradient: p-value NA everywhere; on the installed build
      `get_supported_testing_types()` is only `"wald"`, yet the harness records status "ok" with the message "does not
      expose a likelihood-test specification" and a CI.
    - `InferenceOrdinalKKCondAdjCatLogitRegr` `~1`: Wald and rand NA in every rep on the KK designs ("returned a non-finite
      interval / p-value"), and `~.` at n = 50 only 59%. Not documented as unsupported: find out whether a treatment-only
      conditional adjacent-category fit is meant to be nonestimable; if not, it is a package bug (move it to its own TODO).
    - `InferenceIncidCMH` Wald on DesignFixedOptimal: 0% at every n (the current roster no longer runs CMH there).
    - `InferencePropBetaRegr` `rand` `~1`, n = 200 / 1000: 0% in the campaign; finite on the installed build (2 of 2 reps,
      Fixed:Bernoulli n = 200), so fixed since the pin; re-check in the next campaign.
    - Covered elsewhere, listed for completeness: `InferenceIncidLogBinomial` Wald 32-46% (NA at boundary MLEs by design,
      v1.0.7-TODO-7); `InferenceIncidKKCondLogitGLMMOneLik` `~.` n = 50 37-76% (v1.0.7-TODO-21).
  - Fix: (1) the roster skips class x procedure x formula combinations the class declares unsupported or always
    nonestimable (`get_supported_testing_types()`, the stereotype `~1` rule); (2) the harness records a procedure the
    class refuses as an error, not status "ok"; (3) the gate (or the README) reports every supported cell whose yield is
    below a floor (e.g. 0.5) as its own failure kind, so a class that silently stops producing results fails visibly.
  - Done when: the next campaign plans no always-NA cells and its README lists low-yield cells, with a test of the gate
    on a synthetic stats file with a zero-yield cell.
  - Status 2026-12-02 (agent, uncommitted): the three fixes are in; left unticked because v1.0.7-TODO-220 must land
    before the next campaign plans no always-NA cell, the gate-vs-report choice is the owner's, and the campaign has not run.
    - (1) Roster: `cal_study_task_list()` (`R/dev_tests/calibration/calibration_study_common.R`), used by both the
      roster job (`cal_roster_enumerate()`) and the runner (`cal_study_run_rep()`), drops a task when the class's own
      `get_supported_testing_types()` (instance on the replicate's design with the task's formula, no fit) lacks its
      testing type, or when it matches `CAL_STUDY_UNSUPPORTED_TASKS` (stereotype `~1`, all procedures;
      DepCensTransformRegr `rand`; each entry cites the class's documentation). Roster diff for the current campaign
      config (6 response types x 33 design labels at n = 50, installed EDI of 2026-12-01): no (response type, design,
      class) row disappears (2,219 before and after), the plan loses 6,615 of its 130,050 tests (m_total 123,435). Dropped
      tasks (class x procedure x formula on one design label) / planned cells (x n x effect): IncidModifiedPoisson
      score / lik_ratio / gradient 198 / 1,782; PropFractionalLogit score / lik_ratio / gradient 198 / 1,782;
      OrdinalStereotypeLogitRegr `~1`, all five procedures 163 / 1,467; SurvivalDepCensTransformRegr `rand` 62 / 558.
      ModifiedPoisson was not in the list above: its instance is Wald-only (and its docs say only Wald inference is
      exposed), yet the suite returned finite score / LR / gradient results that the campaign gated as ordinary cells;
      moved to v1.0.7-TODO-221.
    - (2) Harness: `cal_run_tasks()` (`calibration_fast_tier_common.R`) records status `unsupported`, with p-value and CI
      NA and the refusal as message, when the class signals `edi_unsupported_procedure` or the suite's error is a
      testing-type refusal (`cal_procedure_refused()`). Before, FractionalLogit `score` was "ok" with the Wald interval
      counted as score coverage. Checked with `cal_run_tasks()` on the installed EDI (FractionalLogit score / LR /
      gradient, DepCensTransformRegr rand: all `unsupported`) and with `run_calibration_study.R` (2 replicates each of
      FractionalLogit, DepCensTransformRegr and StereotypeLogitRegr on Fixed:Bernoulli n = 50: only the planned tasks
      are written, all `ok`).
    - (3) Gate: `cal_gate_low_yield()` (`calibration_study_stats.R`) and `analyze_calibration_study.R`: a cell with at
      least 30 replicates whose share of finite p-values, or (null cells of a procedure with a CI) of finite CIs, is
      below `--min-yield` (default 0.5) is a low-yield cell: `low_yield_summary.csv`, `yield_p` / `yield_ci` /
      `low_yield` columns in `calibration_summary.csv` and `power_summary.csv`, a "Low yield" section, and a README page
      `low-yield.md` linked from the master and data pages (`render_calibration_study_readme.R`). Reported, not gated by
      default; `--gate-yield` also counts them in `gate_failures.txt`. Re-analysis of campaign 2026-11-15-e36c7710: gate
      unchanged (177 failing cells with the current accepted file, before and after; every other column identical),
      1,499 low-yield cells, 1,254 of them cells that (1) no longer plans. The other 245: LogBinomial Wald `~.` 101
      (v1.0.7-TODO-7), BetaRegr rand `~1` 62 (fixed since the pin, see above), KMDiff Wald 44, KKCondAdjCat 26
      (v1.0.7-TODO-220), CMH Wald 6, KKCondLogitGLMMOneLik 6 (v1.0.7-TODO-21).
    - Test: `R/dev_tests/testthat_bulk/test-calibration-low-yield-and-unsupported-procedures.R` (zero-yield cell in a
      synthetic stats file, the README page, `--gate-yield` / `--min-yield`, the refusal helper, and roster / harness on
      the installed EDI); the roster-vs-runner checks in `test-calibration-class-major-order.R` and
      `test-calibration-kk-clmm-score-randomization-procedure.R` now use `cal_study_task_list()`.
    - `InferenceOrdinalKKCondAdjCatLogitRegr` `~1`: a package bug, not by design (a zero-column logical matrix reaches
      C++); it also explains the `~.` 59% at n = 50. Moved to v1.0.7-TODO-220 and not added to the roster skip.
    - `InferenceSurvivalKMDiff` small-arm Wald: by design (v1.0.6-TODO-225: no bootstrap fallback). `survfit()`'s 95%
      Brookmeyer-Crowley upper limit for the treated arm's median is NA when that arm is small: at n = 50, prob_T 0.2
      (treated arm about 12 subjects, 8 events) it was NA in 10 of 10 replicates; at prob_T 0.5, 40-50% of arms; at n = 200,
      18 of 20 replicates are finite. Data-dependent, so not skipped; the low-yield report now lists those cells. No
      package change.
  - Local validation 2026-12-12: the focused low-yield and unsupported-procedure tests passed, including publication,
    optional gating, roster exclusions and harness refusals. The wave-63 archive replay covers 39,826 null and
    79,380 power cells. A 20% floor still flags 148 `InferenceSurvivalKMDiff` Wald cells, all at nominal n = 50
    (84 at prob_T 0.2 and 64 at prob_T 0.5). See the decision for the floor comparison and replay inputs. The next
    campaign still has to verify the updated roster and published yield report.
  - Owner decision pending: [DECISION-v1.0.7-TODO-219](PENDING_DECISIONS.md#DECISION-v1.0.7-TODO-219) (should low-yield
    cells fail the gate, and at what floor?).
  - Rechecked 2026-12-22: the focused yield and unsupported-procedure suite and the roster-order suite pass.
    All three December campaigns in the local `origin/calibration-results` archive publish low-yield reports,
    and none of their 35,119 observed stats rows match the four unsupported class/procedure groups above.
    The 2026-12-16-07f89a8a wave-5 report lists 221 cells below 0.5. The campaign is still provisional.
  - Follow-up 2026-12-23: wave 23 (`cd363acd`) recorded 1,335 low-yield cells and its 95,866 stats rows still
    omit the four unsupported combinations above. LaLonde had 12 OLS / Lin score, LR and gradient cells
    with 500 finite p-values and zero finite CIs. The shared likelihood inversion finalizer rejected valid
    endpoints above 10 in absolute value, including its Wald fallback. Continuous outcomes now scale the
    stability limit by the outcome SD when it exceeds one. All 36 likelihood intervals were finite on three
    LaLonde replays that previously produced classed NAs. The focused likelihood test checks this against
    the Gaussian model-variance reference. The yield-floor decision remains pending.

<a id="todo-220"></a>

- [x] TODO-220 (added 2026-12-02, agent; from v1.0.7-TODO-219): **`InferenceOrdinalKKCondAdjCatLogitRegr`: every
  treatment-only fit (`~1`) is NA, and `~.` loses fits at n = 50, because `clogit_helper()` hands C++ a logical
  zero-column matrix.** A package bug.
  - Cause: `clogit_helper()` (`R/EDI/R/helper_glm_fit.R`, the `X_mat` line) builds the no-covariate matrix as
    `matrix(nrow = length(y_m), ncol = 0L)`, which is logical; `collect_discordant_pairs_cpp()` maps it as
    `Eigen::Map<Eigen::MatrixXd>` and stops with "Wrong R type for mapped matrix". `ordinal_cond_clogit_shared_multi()`
    (`inference_ordinal_KK_cond_logit_abstract.R`) fits inside `fit_with_hardened_qr_column_dropping()`, which swallows the
    error, so the estimate is cached as `ordinal_cond_clogit_fit_unavailable`. That happens for `~1` always, and for `~.`
    whenever the column-dropping retries get down to the treatment column alone. Nothing in the class's documentation or
    in the conditional adjacent-category model makes a treatment-only fit non-identified. `clogit_helper()` has no other
    caller.
  - Repro (no fit needed):
    `EDI:::collect_discordant_pairs_cpp(c(1, 0, 1, 0), c(1, 0, 0, 1), matrix(nrow = 4, ncol = 0), c(1L, 1L, 2L, 2L))`
    errors; the same call with `matrix(numeric(0), nrow = 4, ncol = 0)` returns `nd = 2`.
  - Evidence (installed EDI of 2026-12-01, harness `cal_study_run_rep()`, ordinal, null, 20 replicates per cell, share of
    finite Wald p-values `~1` / `~.`): installed build: KK21 n = 50 0.00 / 0.70, n = 200 0.00 / 1.00; BinaryMatch 0.00 / 0.85
    and 0.00 / 1.00; KK14 0.00 / 0.60 and 0.00 / 1.00. With `clogit_helper()` replaced in the namespace by the same code
    using `matrix(numeric(0), nrow = length(y_m), ncol = 0L)` (R only, no C++ change): KK21 1.00 / 1.00 at both n;
    BinaryMatch 1.00 / 1.00; KK14 0.90 / 0.90 and 1.00 / 1.00. Campaign 2026-11-15-e36c7710: 24 low-yield `~1` cells (Wald,
    rand) and 2 `~.` cells (v1.0.7-TODO-219's re-analysis).
  - Fix: the one line in `clogit_helper()`; a regression test that `~1` on a KK ordinal fixture gives a finite estimate,
    SE and p-value. Estimates change wherever they used to be NA (no other result changes), so check the class's golden
    / reference tests, and expect new KKCondAdjCat `~1` rows in the next campaign.
  - Done when: fixed with the test, and the next campaign's KKCondAdjCat cells are no longer low yield.
  - Status 2026-12-02 (agent, uncommitted): fixed; left unticked only for the campaign item. R only, no C++ change and
    no rebuild needed beyond the user's next install.
    - Fix: `clogit_helper()` (`R/EDI/R/helper_glm_fit.R`) builds the covariate-free matrix as
      `matrix(numeric(0), nrow = length(y_m), ncol = 0L)` and forces `storage.mode(X_mat) = "double"` (so an integer
      or logical covariate frame cannot hit the same Eigen map either). NEWS entry under Bug fixes / Inference.
    - Test: `R/dev_tests/testthat_bulk/test-ordinal-kk-cond-adj-cat-logit-treatment-only-fit.R` (the helper with an
      empty covariate frame; `~1` on KK14 and KK21 gives a finite estimate, SE, p-value and a CI containing the
      estimate; a `~.` fit whose covariates are all dropped equals the `~1` fit). With the old line put back in the
      namespace it fails (1 error, 9 failures); with the fix it passes.
    - Class and KK cond-logit tests (current tree, `load_all(compile = FALSE)`), before and after: the 9 files
      `test-ordinal-kk-cond-adj-cat-logit-{weighted-bootstrap,deferred-fit-and-ordinal-guard,migration-golden}`,
      `test-ordinal-cond-clogit-shared-multi-guards-reference`, `test-ordinal-gcomp-and-conditional-setup-contracts`,
      `test-kk-cond-logit-ivwc-se-after-estimate-only-call`, `test-kk-clogit-onelik-pairs-and-reservoir-only-branches-reference`,
      `test-incidence-kk-classes-match-stacked-logistic-geeglm-and-poisson-references`,
      `test-infer-inference-response-types-and-likelihood-tier-name-rules-and-registry-agreement-reference`: all pass
      (the golden test does not use `~1`, so no golden value changed).
    - Other zero-column matrices: 18 `matrix(nrow = ..., ncol = 0)` / `matrix(NA, ...)` sites in `R/EDI/R` build logical
      zero-column matrices. A sweep wrapped every `.Call`-backed `*_cpp` function in the namespace to log any
      non-double zero-column matrix argument, then fitted all 46 non-abstract KK / GLMM / frailty classes on a KK14 design
      (n = 80, two seeds, `~1` and `~.`, estimate plus asymptotic CI): every result finite, and the only hit was
      `fast_cpoisson_combined_with_var_cpp` (`InferenceCountKKCondPoissonOneLik`, `X_r` from
      `inference_count_KK_cond_poisson.R` ~L2021 / ~L2308), whose arguments are `NumericMatrix`, which Rcpp coerces from
      logical, so it works. The other sites are replaced by `cbind()` branches before any C++ call. Only
      `Eigen::Map<Eigen::MatrixXd>` arguments reject a logical matrix.
    - Hidden-bug note (not redesigned): `fit_with_hardened_qr_column_dropping()` (`R/EDI/R/inference_all_abstract.R`
      ~L1507, `fit_error`) turns every non-control error from `fit_fun` into `NULL`, i.e. "fit failed, drop a column",
      so a programming error (wrong R type for a C++ map, a typo'd argument) looks the same as a non-converging fit and
      shows up only as NA results or spurious "dropped covariate(s)" warnings. A cheap guard would be to re-raise (or at
      least record in the nonestimable reason) errors whose message matches Rcpp type / argument errors ("Wrong R type",
      "unused argument", "could not find function"); left for the owner.
  - Status 2026-12-02 (agent, uncommitted): targeted confirmation on the working tree (`load_all(compile = FALSE)`;
    installed `EDI.so`, no `R/EDI/src` change pending): `~1` and `~.` now give results and pass the gate on the KK
    designs. `run_calibration_study.R`, ordinal, null, all of the class's procedures (Wald, rand), fresh seeds
    (reps 6001:7000 at n = 50, 6001:6500 at n = 200; the campaign drew 1..~1,000 and 10001+). Levels from
    `analyze_calibration_study.R` (Wald: cap 0.10 at n = 50, rate 0.075 at n = 200; rand: finite 0.05):

    | cell | reps | finite share `~1` / `~.` | Wald size `~1` / `~.` | Wald coverage `~1` / `~.` | rand size `~1` / `~.` |
    |---|---|---|---|---|---|
    | SeqOneByOneKK21, n = 50 | 1000 | 0.82 / 0.82 | 0.009 / 0.002 | 0.991 / 0.998 | 0.020 / 0.033 |
    | FixedBinaryMatch, n = 50 | 1000 | 0.95 / 0.95 | 0.006 / 0.001 | 0.994 / 0.999 | 0.017 / 0.035 |
    | SeqOneByOneKK21, n = 200 | 500 | 1.00 / 1.00 | 0.046 (0.009) / 0.038 (0.009) | 0.954 / 0.962 | 0.038 / 0.042 |

    Before the fix `~1` was 0% finite on these designs. No cell fails (size tests are one-sided). The remaining n = 50
    NAs (18% / 5%) are the same replicates for both formulas and come from the class's own |beta| <= 10
    quasi-separation guard (`ordinal_cond_clogit_fit_unavailable` after `fit_ok` rejects every column subset; checked on 4
    replicates), not from the bug. Two side findings, neither a gate failure: the n = 50 Wald is very conservative (size
    <= 0.009; |z| 99th percentile 1.83: estimates are ratios of a few discordant counts), and the separation guard is
    skipped for treatment-only fits, so 2-2.4% of n = 50 fits report beta_T = +-20.54 with SE ~1e4 (p ~ 0.999); opened as
    v1.0.7-TODO-222. Not run (time): KK14 and KK21stepwise, BinaryMatch n = 200. Stays open for the campaign item.
  - Decided 2026-12-11 (owner): keep this TODO open until the next campaign confirms the affected cells.
    See [DECISION-v1.0.7-TODO-21](COMPLETED_DECISIONS.md#DECISION-v1.0.7-TODO-21).
  - Closed 2026-12-22. In campaign `2026-12-16-07f89a8a`, wave 22 (results commit `9897d0a`), all 48
    null Wald and randomization cells completed, with no low-yield flags. The smallest finite Wald share was
    0.758 for `~1` and 0.752 for `~.`; every randomization cell had yield 1. The focused treatment-only
    fit regression passed on checkout sources.

<a id="todo-221"></a>

- [x] TODO-221 (added 2026-12-02, agent; from v1.0.7-TODO-219): **`InferenceSuite$run_all_inference()` runs score /
  lik_ratio / gradient for classes whose instance supports only Wald, and reports numbers for them.**
  - `run_all_inference_call_ci_for_method()` / `run_all_inference_call_pval_for_method()` (`R/EDI/R/inference_suite.R`)
    check `get_supported_testing_types()` only for the two Bartlett sentinels; score / lik_ratio / gradient pass on the
    class-level `likelihood_tests` capability. Found by v1.0.7-TODO-219's roster diff (installed EDI of 2026-12-01,
    Fixed:Bernoulli n = 50); among the study's classes only these two:
    - `InferencePropFractionalLogit` (`get_supported_testing_types()` = `"wald"`): p-value NA ("does not expose a
      likelihood-test specification") but a CI equal to the Wald interval to six digits, labelled score / lik_ratio /
      gradient.
    - `InferenceIncidModifiedPoisson` (`"wald"`; its documentation says only Wald inference is exposed, not likelihood-ratio,
      score or gradient tests): finite p-values (0.226 for all three against Wald 0.104 on that replicate) and CIs, so the
      suite gives results the class says it does not offer. Campaign 2026-11-15-e36c7710 gated them as ordinary cells.
  - The calibration study no longer plans these tasks (`cal_study_task_list()`), but `run_all_inference()` users still get
    the rows.
  - Fix: no task (as for the Bartlett sentinels and v1.0.7-TODO-131) for a testing-type sentinel the instance's
    `get_supported_testing_types()` lacks; check whether ModifiedPoisson's public score / LR / gradient methods also
    return numbers, and refuse them there too if so.
  - Done when: `run_all_inference()` returns no score / lik_ratio / gradient row for either class, with a test.
  - Status 2026-12-02 (agent, uncommitted): done. R only, no C++ change.
    - Why ModifiedPoisson returned numbers: it composes the likelihood-test component (capability
      `likelihood_tests`, from the component, not from `supports_likelihood_tests()`, which is FALSE), and the public
      `compute_score_*()` / `compute_lik_ratio_*()` / `compute_gradient_*()` methods
      (`R/EDI/R/inference_all_abstract_asymp_lik.R`) called their `_impl` without consulting
      `get_supported_testing_types()`; only `set_testing_type()` did. So the calls were wrongly allowed, and the
      Wald-only declaration is right: they were tests of the Poisson working model with the model-based variance
      (Var = mu), which on binary data overstates the variance (the class's own comment measured the naive Wald at
      0.26% size against 5%), not the Zou sandwich inference the class documents. On a Fixed:Bernoulli n = 50 replicate:
      Wald (sandwich) p 0.028, score / LR / gradient 0.143 / 0.137 / 0.132. Offering robust (sandwich-calibrated)
      score / LR tests through the `likelihood_test_variance = "robust"` mechanism (v1.1.0-TODO-174) would be a new
      feature, not a fix; not pursued, no owner decision opened.
    - Survey (all exported classes with the `likelihood_tests` capability, constructed on a Bernoulli / KK14 design,
      n = 80): 39 classes; only ModifiedPoisson and FractionalLogit had a supported-types set without score / LR /
      gradient, and both returned output for them (ModifiedPoisson finite p and CI; FractionalLogit NA p, finite CI).
      Every other class supports all three.
    - Fix, direct calls: the six public methods now return NA (p-value) / `c(NA, NA)` (CI) with an
      `edi_unsupported_procedure` warning (also `edi_lik_test_unavailable_warning`, fields `testing_type` / `reason`)
      when the instance's supported types lack the test (`edi_testing_type_refuse()` /
      `edi_testing_type_unsupported_na()`, same file). On left- / interval-censored data the class keeps its own refusal
      (Cox's "partial-likelihood inference is not supported" error, `test-coxph-general-censoring-non-wald-testing-type-rejected-reference.R`
      unchanged), mirroring `edi_bartlett_refuse_up_front()`.
    - Fix, suite (`R/EDI/R/inference_suite.R`): `run_all_inference_class_applicable_methods()` drops score / lik_ratio /
      gradient for an instance whose `get_supported_testing_types()` lacks them (`inference_class_supported_testing_types()`,
      one disposable construction per class, no fit), and `run_all_inference_call_ci_for_method()` /
      `_pval_for_method()` skip such a sentinel at call time with a reason (for a task built another way), as they already
      did for the Bartlett sentinels. On Fixed:Bernoulli n = 50 the suite now returns only the Wald row for each class
      (LogRegr / BetaRegr controls keep all four).
    - Test: `R/dev_tests/testthat_bulk/test-wald-only-classes-refuse-score-lik-ratio-gradient-calls-and-suite-rows.R`.
      NEWS entry under Bug fixes / Inference.
    - Tests run (current tree, `load_all(compile = FALSE)`): the 155 bulk files mentioning
      `get_supported_testing_types`, ModifiedPoisson, FractionalLogit or `run_all_inference`: two needed updating and
      now pass (`test-calibration-low-yield-and-unsupported-procedures.R`, which now writes FractionalLogit's unfiltered
      `score` tasks by hand because EDI no longer plans them, and the calibration harness counts the suite's new skip
      reason as a refusal, `CAL_REFUSAL_PATTERNS` / `cal_run_tasks()` in `calibration_fast_tier_common.R`; and the Cox
      general-censoring test, after the `has_general_censoring` carve-out). Five files fail for reasons outside this
      change (no file they test was edited here): `test-mixin-contracts.R` (ModifiedPoisson `max_abs_reasonable_coef`
      not in the declared component state), `test-inference-component-call-graph-acceptance-reference.R`
      (ModifiedPoisson "has no parsed definition"), `test-simple-estimator-migration-baseline.R` (private method count
      +1 on five simple classes), `test-asymp-lik-testing-type-and-information-preference-api-reference.R` (expects the
      pre-v1.0.7-TODO-138 "testing_type must be one of" message), `test-asymp-ci-and-pval-defined-for-every-supported-testing-type.R`
      (GComp risk-ratio Wald p-value "delta must be strictly positive").

<a id="todo-222"></a>

- [x] TODO-222 (added 2026-12-02, agent; from v1.0.7-TODO-220's calibration confirmation): **`InferenceOrdinalKKCondAdjCatLogitRegr`:
  the |beta_T| <= 10 separation guard is skipped for treatment-only fits, so `~1` (and a `~.` fit reduced to the
  treatment column) reports a diverged estimate (beta_T = +-20.54, SE ~1e4) instead of NA.**
  - Cause: `ordinal_cond_clogit_shared_multi()` (`R/EDI/R/inference_ordinal_KK_cond_logit_abstract.R`) applies
    `abs(mod$b[1]) <= 10` only through `fit_ok`, which `fit_with_hardened_qr_column_dropping()`
    (`R/EDI/R/inference_all_abstract.R` ~L1589) never calls when the matrix has no more columns than `required_cols`
    (`return(attempt_fit(...))`, unchecked). The caller's own check (~L80) tests only finiteness and `ssq_b_j > 0`.
    Covariate fits whose every subset fails `fit_ok` are NA ("ordinal_cond_clogit_fit_unavailable"), while the same
    data with `~1` returns the separated estimate: the two formulas disagree on what counts as estimable.
  - Evidence (calibration harness, ordinal, null, reps 6001:7000, working tree): SeqOneByOneKK21 n = 50: 20 of 817
    finite `~1` Wald rows have |beta_T| > 10 (all +-20.54, CI about +-25,000, p ~ 0.999), and 20 `~.` rows with the
    identical value; FixedBinaryMatch n = 50: 12 + 12 of 947; SeqOneByOneKK21 n = 200: none. Calibration is not hurt
    (p ~ 1 only makes the Wald more conservative), but estimates and bias summaries carry +-20.5 values.
  - Fix (small, R only): in `ordinal_cond_clogit_shared_multi()` cache `ordinal_cond_clogit_fit_unavailable` (or a
    separation-specific reason) when `abs(mod$b[1]) > 10` after the column-dropping call, so every path applies the
    same guard; regression test with a separated KK fixture for `~1`. Check whether other callers of
    `fit_with_hardened_qr_column_dropping()` rely on `fit_ok` for a bound that the treatment-only shortcut skips.
  - Done when: a treatment-only separated fit is NA with a reason, with a test; NEWS entry (estimates that were +-20.5
    become NA).
  - Status 2026-12-02 (agent, uncommitted): done. R only, no C++ change.
    - Walk (`fit_with_hardened_qr_column_dropping()`, `R/EDI/R/inference_all_abstract.R`): the no-droppable-column path
      (`!harden || ncol <= length(required_cols)`) now calls `fit_ok` on its one fit (an error inside `fit_ok` counts as
      not accepted; control conditions still propagate), and every path that consults `fit_ok` adds
      `fit_accepted = TRUE / FALSE` to the returned list (absent only on the zero-column path). The returned fit is
      unchanged on every path, so no caller changes behaviour unless it reads the flag. Chose a flag over returning
      `NULL`: the column-dropping path has always returned its last, rejected attempt when every subset fails, and
      callers rely on that (e.g. risk difference keeps a finite estimate, v1.0.6-TODO-197).
    - Caller (`ordinal_cond_clogit_shared_multi()`, `inference_ordinal_KK_cond_logit_abstract.R`): refuses
      (`ordinal_cond_clogit_fit_unavailable`) when `isFALSE(attempt$fit_accepted)`. This also covers `~ .` fits whose
      every subset failed, which used to come back as the last (treatment-only) attempt with the same +-20.54.
    - Callers checked (all 53 `fit_ok` closures parsed from `R/EDI/R/*.R`): none reads the new field, so none changes;
      the one `fit_ok` with a side effect (`InferenceIncidRiskDiff`'s `finite_estimate_fallback`) only records a fallback
      used when the fit is `NULL`, so an extra call on the treatment-only path is harmless; all `fit_ok`s already handle
      a `NULL` fit. Classes with the same latent problem (a bound only in `fit_ok`, kept fit when rejected) are listed in
      v1.0.7-TODO-223 (new), not changed here.
    - Test: `R/dev_tests/testthat_bulk/test-hardened-walk-fit-ok-verdict-and-separated-treatment-only-cond-adj-cat-fit-is-na.R`
      (the flag on each path, fit_ok errors, `harden = FALSE`; a KK14 n = 24 fixture whose treatment-only clogit fit
      is beta_T = -20.54, SE 1.3e4: now NA with the reason for `~ 1` and `~ .`; an ordinary fit unchanged). Updated:
      `test-ordinal-cond-clogit-shared-multi-guards-reference.R` (its mock walk now returns `fit_accepted`; the
      |beta| = 10.5 case is now non-estimable) and `test-kk-gee-predictors-df-candidates-hardening-reference.R` (asserted
      the exact `names(attempt)`). NEWS under "Changes that alter results / Ordinal responses".
    - Tests run (`load_all(compile = FALSE)`): the 20 bulk files mentioning the walk, KKCondAdjCat or `cond_clogit`, plus
      3 more walk callers' tests: all pass except `test-inference-hardened-qr-column-dropping-retry-reference.R` (1 error:
      its standalone copy of the walk cannot find `edi_reduce_preserve_cols()`, in the rank-reduction block this change
      does not touch; neither the test nor that helper differs from HEAD) and
      `test-dep-cens-transform-bootstrap-ci-validation-zero-exclusion-width-guard-and-wald-fallback-reference.R` (4
      failures on CI vector names in `dep_cens_validate_bootstrap_ci()`, unrelated).
    - Calibration, ordinal, null, fresh reps 8001:9000 (KK21) / 8001:8500 (BinaryMatch), working tree, levels from
      `analyze_calibration_study.R`:

      | cell | reps | finite | \|beta_T\| > 10 | Wald size `~1` / `~.` | Wald coverage `~1` / `~.` | rand size `~1` / `~.` |
      |---|---|---|---|---|---|---|
      | SeqOneByOneKK21, n = 50 | 1000 | 0.794 | 0 (was 20 of 817 at 6001:7000) | 0.0013 / 0.000 | 0.999 / 1.000 | 0.005 / 0.025 |
      | FixedBinaryMatch, n = 50 | 500 | 0.932 | 0 (was 12 of 947) | 0.009 / 0.006 | 0.991 / 0.994 | 0.009 / 0.022 |

      All pass (cap 0.10 Wald, 0.05 rand). The rand size fell (`~1` 0.020 -> 0.005 on KK21): half the diverged fits had a
      randomization p below 0.05 (10 of 20 on KK21, 8 of 12 on BinaryMatch at 6001:7000), because +-20.54 is extreme
      against the redraws. Without those rows the old run's rand size was 0.0075 / 0.021 (KK21 `~1` / `~.`) and 0.009 /
      0.027 (BinaryMatch), the same as now. The finite share drops by the 2-2.5% of fits that were diverged.

<a id="todo-223"></a>

- [x] TODO-223 (added 2026-12-02, agent; from v1.0.7-TODO-222's caller survey): **Other callers of the hardened
  column-dropping walk keep a fit their own `fit_ok` rejects, when no column can be dropped (`~ 1`) or every subset
  failed.**
  - `fit_with_hardened_qr_column_dropping()` (`R/EDI/R/inference_all_abstract.R`) returns its fit whether or not
    `fit_ok` accepted it; since v1.0.7-TODO-222 it reports the verdict as `attempt$fit_accepted` (TRUE / FALSE) on every
    path. Only `InferenceOrdinalKKCondAdjCatLogitRegr` reads it. A caller whose `fit_ok` holds a bound that its own
    post-fit check lacks reports the rejected fit: on the treatment-only path (`ncol <= length(required_cols)`, i.e. `~ 1`
    when the required columns are all the columns, or `harden = FALSE`), and when every column subset fails.
  - Static survey 2026-12-02 (not measured): `fit_ok` bounds not re-checked after the walk in
    - `InferenceSurvivalKKStratCoxPHOneLik` and the KK LWA Cox OneLik classes (converged, |beta_T| and SE <=
      `max_abs_reasonable_coef`; `required_cols = 1L`, so `~ 1` is the treatment-only path);
    - `InferenceSurvivalGLMMWeibullFrailtyNormalOneLik`'s combined fit (converged, |beta|, SE bounds; `required_cols = c(1, 2)`);
    - `InferenceOrdinalAdjCatLogitRegr` (|beta_T| <= `max_abs_reasonable_coef`; `required_cols = 1L`);
    - `InferenceSurvivalDepCensTransformRegr` (|beta_T| bound; `required_cols = c(1, 2)`);
    - `InferencePropBetaRegr` / `InferencePropFractionalLogit` (max |b| <= 100; all-subsets-failed path only);
    - convergence-only `fit_ok`s (Poisson / quasi-Poisson / ordered probit `require_convergence`), and the
      "reasonable fit" checks of log-binomial, binomial-identity and modified Poisson, where the caller may or may not
      re-check (the logit and probit classes do re-check).
  - Fix per class: refuse (NA with a reason) when `isFALSE(attempt$fit_accepted)`, as the KK conditional-logit driver
    now does, after checking that the rejected fits are really unusable (some `fit_ok`s may be stricter on purpose,
    e.g. requiring an SE where an estimate alone is still worth returning; the risk-difference class keeps a finite
    estimate on purpose, v1.0.6-TODO-197). Each is a change that alters results (NEWS).
  - Done when: each listed class either honours `fit_accepted` (with a test and a measured count of affected fits on the
    calibration DGP) or has a comment saying why it keeps a rejected fit.
  - 2026-12-06: honour the last candidate's verdict in the listed survival, ordinal, proportion
    and count callers. Keep a converged, bounded point estimate when only variance failed, with
    Wald unavailable. Log-binomial and modified Poisson already repeat point-fit checks and
    intentionally keep those estimates; binomial identity repeats both checks. The focused
    regression file passed 33 assertions. The calibration fast-tier null DGP (n = 50, 8 seeds,
    treatment-only and adjusted) yielded no non-NULL rejected candidates in 224 fits across 14
    classes, so no ordinary calibration fit in this sample was affected.


- [x] TODO-224 (added 2026-12-02, agent, owner request; regression from v1.0.7-TODO-222, commit `e52932e9`, not pushed): **`InferenceOrdinalStereotypeLogitRegr` (and `InferenceIncidBinomialIdentityRiskDiff`) crash with "`$ operator is invalid for atomic vectors`" when they reject a fit.**
  - Cause: v1.0.7-TODO-222 made `fit_with_hardened_qr_column_dropping()` (`R/EDI/R/inference_all_abstract.R` ~L1506) return `list(fit, X, keep, fit_accepted)`. Two callers reject a fit with `attempt$fit = NULL`:
    - `inference_ordinal_stereotype_logit.R:572`
    - `inference_incidence_binomial_identity.R:369`

    On a list that **deletes** the `fit` element. The next `attempt$fit` then partial-matches `fit_accepted`, a logical, so `is.null(attempt$fit)` is FALSE and `attempt$fit$params` errors. Before `fit_accepted` existed, `attempt$fit` was simply NULL, and the class returned NA with a reason.
  - Repro: the `ordinal` design in `R/EDI/tests/testthat/test-na-result-warns-on-every-call.R` (n = 12, `y` equals `w` + 1, so the fit separates). `InferenceOrdinalStereotypeLogitRegr$new(d)$compute_estimate()` errors. That test's bootstrap/randomization block fails 18 times. Also fails on `2fc15a9a`, before the v1.1.0-TODO-292 CI-name edits, so those did not cause it.
  - Fix:
    - set the element without deleting it (`attempt["fit"] = list(NULL)`), or keep a local `fit` variable;
    - read it with `attempt[["fit"]]` (exact match) in both files;
    - grep `R/EDI/R` for other `$fit = NULL` / `$fit` reads on this return value. `$` partial matching on any list that gains a longer-named field is the general hazard.
  - Done when:
    - the repro returns NA with the class's nonestimable reason instead of erroring;
    - `test-na-result-warns-on-every-call.R` passes;
    - a test rejects a fit in both classes, and checks that the result is NA and that `attempt[["fit"]]` is NULL.
  - Done 2026-12-02 (agent): both files now write `attempt["fit"] = list(NULL)` and read `attempt[["fit"]]` everywhere
    (`attempt$X` / `$keep` have no longer-named sibling and stay as they are). No other `$fit = NULL` in `R/EDI/R`. The
    repro returns NA (reason `model_fit_unavailable`); `test-na-result-warns-on-every-call.R` passes (473 expectations,
    source tree under `load_all(compile = FALSE)`). New `test-hardened-fit-rejection-returns-na-not-error.R`: the list
    idiom itself, Stereotype on the separated fixture, and IdentityRiskDiff with its reasonableness check forced FALSE;
    both class tests fail on the unfixed install (one errors).

<a id="todo-225"></a>

- [x] TODO-225 (added 2026-12-02 as TODO-181 on main, renumbered at the dev-1.0.6 merge, which already had a TODO-181; agent, owner request; found in the v1.0.5 release-cut regeneration, wave 1 at f4eb9cd2): **Comprehensive harness: a watchdog relaunch re-records earlier timeout and error rows, so results CSVs carry duplicate ids and the wave merge overstates catch-all costs about 10x.**
  - Symptom: wave 1's merged rows (`~/edi_release_1.0.5/work/c/rows/`, 15.35 M) hold about 234,000 duplicate ids:
    34,759 timeout rows and about 199,000 `status = "error"` / skip rows (for example "randomization tests with delta
    nonzero not supported", "design is not Fisher-exact"); only 2 duplicated `ok` result rows. Worst call:
    `incidence-soybean-FixediBCRD-b0.0-other` (147 watchdog relaunches, 48,885 s wall) wrote the same rep-1 timeout row
    for one `InferenceIncidBinomialIdentityRiskDiff` method up to 136 times (5,920 timeout rows for 91 distinct keys).
  - Cause (read from the code, not yet confirmed by a test): on every relaunch the worker resumes from its CSV, and
    `classify_comprehensive_existing_result_rows()` (`comprehensive_result_cache_classification.R`) leaves timeout rows
    and non-`ok` rows out of `completed_rows_cache`, so the worker reaches those calls again. A call that killed an
    earlier worker is in the watchdog's `outcomes.rds`, and `safe_call()` replays it through `handle_timeout()` /
    `handle_error()`, which writes another row. An error raised in-process is simply run and recorded again. So each
    relaunch appends one more copy of every earlier such row, and copies grow with the number of relaunches. The
    v1.0.5-TODO-204 watchdog change (the restart cap counts only relaunches without progress) lets long calls relaunch
    far more than 100 times, which makes this worse.
  - Impact:
    - Final tables are not affected: `finalize_comprehensive_study.R` keeps the last row per id.
    - `merge_comprehensive_study_wave.R` sums `duration_time_sec` over a catch-all call's rows without deduplicating,
      so `discovered.csv`'s `sec_per_rep` is inflated: 713,160 s for one rep of BinomialIdentityRiskDiff on soybean
      (the whole call took 48,885 s). The wave-2 planner therefore estimated 43,308 job-hours; deduplicated it is about
      4,460. Only scheduling order and packing are affected, not which pieces run.
    - Results files are larger, and every relaunch re-runs the in-process error calls; unverified whether a timeout
      that was caught in-process (not a kill) is also re-run for another 120 s on each relaunch.
  - Fix:
    1. Merge: compute `sec_per_rep` from rows deduplicated by `id` (`!duplicated(id, fromLast = TRUE)`, as finalize does).
    2. Harness: within one watchdog session, treat every row already in the CSV as completed on relaunch (for example,
       when `COMPREHENSIVE_ATTEMPT_MANIFEST_RESUME=1`, cache timeout and error rows too), or have `record_result()` skip
       an id already written with the same outcome. A fresh invocation keeps today's retry of timeout and error rows.
    3. Test: a fake worker under `run_comprehensive_tests_watchdog()` that is killed on several calls in turn writes
       exactly one row per id.
  - Not applied during the v1.0.5 release cut: main is frozen, and fixing it would mean another re-freeze. Waves 2+ of
    that regeneration run with the bug; their final tables are still correct.

  - Verified 2026-12-06. Relaunches skip all terminal records written during the current watchdog
    session, including errors and timeouts. A new session still retries failures already in the CSV.
    A process-level fixture killed three workers and recorded exactly one terminal row per ID in
    the current session, including retrying an older error. The cloud merge keeps the last row per
    ID for catch-all costs. Re-merging a fixture corrected its discovery cost from 240 to 120 seconds.

<a id="todo-182"></a>

- [x] TODO-182 (added 2026-12-06, agent, owner request; found by the step 3d results audit of the v1.0.5 release-cut regeneration at f4eb9cd2, 50 reps): **`compute_rand_confidence_interval(custom)` covers 0% on count and proportion classes.**
  - 13 new findings, coverage 0.000 over 450-2,100 rows each: CountZeroInflatedPoisson (`~.`, `~1`), CountHurdlePoisson
    `~1`, CountNegBin `~1`, PropBetaRegr, PropKKGEE, PropKKQuantileRegrOneLik, PropQuantileRegr (each `~.` and `~1`),
    PropKKGLMM `~1`. The baseline already holds the same 0.000 for CountKKGLMM, CountKKHurdlePoissonOneLik,
    CountPoissonKKGEE and PropKKGLMM `~.`. The plain `compute_rand_confidence_interval` of the same classes covers
    0.33-0.98, so the custom-statistic inversion is the suspect: most likely its interval is on a different scale from
    the class's estimand (the harness truth), or the inversion returns a degenerate interval. Unverified.
  - Rows: `todo = "v1.0.7-TODO-182"` in [`v1_0_5_release_cut_audit_new_findings.csv`](../audits/v1_0_5_release_cut_audit_new_findings.csv); raw rows in
    `~/edi_release_1.0.5/work/results/` (owner's machine).
  - Done when: the custom-statistic randomization CI either covers near 0.95 for these classes or is refused for
    them, with a test; the comprehensive rows regenerated.
  - Cause found 2026-12-07 (agent): a harness scale mismatch, already fixed on dev-1.0.6. At f4eb9cd2 (and on main)
    `comprehensive_tests.R` ran `compute_rand_confidence_interval(custom)` for every response type; its statistic is a
    mean difference (`mean_diff_stat_cpp`), but coverage is scored against the class's estimand (log rate ratio,
    logit effect), so it covers 0% by construction. dev-1.0.6's harness runs the custom CI for continuous and survival
    only (07b4e391, kept by the merge with main), and `InferenceRandCustom` refuses the randomization CI for count and
    proportion responses (`supports("randomization_ci")` FALSE, a message naming the log / logit shift). New test
    `testthat_bulk/test-rand-custom-ci-refused-for-count-and-proportion.R` (7 pass). Left: the comprehensive rows
    regenerated with this harness (owner's results machine), which drops these 13 findings.
  - Verified 2026-12-22: the harness and results audit now share the same response-scale rule. In a scratch
    regrade of the six response archives, 19 count/proportion custom CI groups (8 and 11, respectively) left the
    coverage report. All 27 continuous and survival custom CI groups remained. The new rule also applies to the
    current procedure label and takes effect when existing archives are audited again. The regression fixture tests
    both labels and confirms that ordinary Wald coverage is still graded for all three response types. The raw
    release rows were preserved, and the current harness skips the unsupported calls.

<a id="todo-183"></a>

- [ ] TODO-183 (added 2026-12-06, agent, owner request; found by the step 3d results audit of the v1.0.5 release-cut regeneration at f4eb9cd2, 50 reps): **Ordinal KK CLMM classes: "object '.staticInstance' not found" errors and bootstrap CIs with 0% coverage.**
  - 59 new findings on InferenceOrdinalKKCLMM, KKCLMMCloglog, KKCLMMCauchit and KKCLMMProbit. 29 are
    `programming_error`: one row each of "object '.staticInstance' not found" across bootstrap, randomization and
    jackknife methods (the string is not in `R/EDI/R`; it may come from a dependency's object state after a watchdog
    worker relaunch, see v1.0.7-TODO-181). The other 30 are under-coverage, down to 0.000, on Bayesian / m-out-of-n /
    parametric bootstrap, jackknife-Wald and Wald CIs.
  - Rows: `todo = "v1.0.7-TODO-183"` in [`v1_0_5_release_cut_audit_new_findings.csv`](../audits/v1_0_5_release_cut_audit_new_findings.csv).
  - Done when: the error is reproduced and fixed (or traced to the harness), the CIs' coverage explained or fixed,
    with tests.
  - Triage 2026-12-07 (agent; dev-1.0.6 tree, `load_all(compile = FALSE)`), not fixed:
    - ".staticInstance" is not in EDI (R or compiled), nor in the R functions or compiled libraries of any installed
      package (methods, Rcpp, ordinal, ucminf, R6, mirai, processx, callr, parallel, lme4, Matrix, data.table,
      survival, glmmTMB, TMB, ...). So it does not come from code on this machine; the harness side (v1.0.7-TODO-181's
      watchdog relaunch) stays the lead. Reproducing it needs the release-cut run's environment.
    - Coverage: the 30 rows are mixed (Wald 0.897; Bayesian bootstrap 0.49-0.81; studentized Bayesian 0.000 over 140
      rows), so more than one cause. One is the truth: of the four KK CLMM links only Cauchit has a
      `COVERAGE_MC_SPEC` entry; the others are graded against the raw additive shift beta_T. With a true latent
      logistic shift of 0.6 (DesignFixedBinaryMatch, 2 seeds), the fits settle near 0.6 for logit (0.42-1.07) but near
      0.3 for probit (0.26-0.65, about 0.6/1.7) and cloglog (0.28-0.70), so probit and cloglog are graded on the wrong
      scale. The harness comment that KKCLMMCloglog "converges cleanly to the true 0.6" does not hold here. Next: add
      MC truths for KKCLMMProbit and KKCLMMCloglog (and check logit) through the R7 convergence runbook, then re-grade;
      the studentized 0.000 cells need their own look (likely a degenerate studentized interval).
  - Status 2026-12-18 (agent): the "wrong scale" lead does not apply. Since the owner's 2026-11-11 ruling,
    `get_coverage_truth()` grades coverage at beta_T = 0 only, where every link's truth is 0. So the
    probit / cloglog MC truths are not what graded these rows, and the under-coverage was measured at the null. A null
    study on the current code (owner's 15:52 build, `load_all(compile = FALSE)`): `InferenceOrdinalKKCLMMProbit`,
    DesignFixedBinaryMatch, n = 60, ordinal y from x1 + logistic noise (4 levels), 30 replicates, B = 99. Wald covers
    30/30 (median width 1.35), the Bayesian-bootstrap percentile CI 29/30 (1.28) and the Bayesian-bootstrap
    studentized CI 29/30 (1.23), all 30 finite. The release cut's 0.000 for the studentized Bayesian bootstrap and the
    0.49-0.81 for the percentile do not reproduce on this tree. "`.staticInstance`" was not seen. Left: a rerun of the
    release grid's KK CLMM cells (owner) to confirm on its datasets, then drop or re-triage the 59 rows.
  - Status 2026-12-22: Cauchit and Cloglog now explicitly refuse public Bayesian-bootstrap procedures under
    [TODO-232](#todo-232). The broader release-grid coverage check and the origin of the historical worker error
    remain open.

<a id="todo-184"></a>

- [ ] TODO-184 (added 2026-12-06, agent, owner request; found by the step 3d results audit of the v1.0.5 release-cut regeneration at f4eb9cd2, 50 reps): **Anti-conservative tests: type-I error above 0.10 at alpha = 0.05 in 61 class x method cells.**
  - Worst: PropKKQuantileRegrOneLik (7 cells, up to 0.453), ContinKKQuantileRegrOneLik (4, up to 0.373),
    ContinKKOLSOneLik (9, up to 0.307), ContinLin (5, up to 0.282), CountKKCondPoissonOneLik (7, up to 0.240),
    ContinKKRobustRegrOneLik (2, 0.173), CountKKHurdlePoissonOneLik (2, 0.171). Also CountZeroInflatedNegBin (4),
    CountZeroInflatedPoisson (2), CountKKGLMM, CountQuasiPoisson, CountRobustPoisson, IncidRiskDiff (3),
    IncidBinomialIdentityRiskDiff (2), OrdinalGCompMeanDiff (3), PropQuantileRegr (2), PropGCompMeanDiff,
    SurvivalKKWeibullMarginal (2), SurvivalGLMMWeibullFrailtyNormalOneLik, SurvivalLogRank, SurvivalWeibullRegr.
    Mostly bootstrap / subsampling / m-out-of-n p-values on the KK OneLik classes.
  - Rows: `todo = "v1.0.7-TODO-184"` in [`v1_0_5_release_cut_audit_new_findings.csv`](../audits/v1_0_5_release_cut_audit_new_findings.csv).
  - Done when: each cell is fixed, refused, or documented as a known small-sample limitation with its owner's
    ruling.
  - Archive check 2026-12-22: the diamonds / FixedMatchingGreedy ZINB Bayesian percentile p-value slice rejected
    9 of 72 null tests at 0.05. This is archived evidence. The 61 release-cut cells still require individual
    confirmation or disposition.
  - **Status 2026-12-23 (Claude): two causes found, neither an EDI coding error; the fix needs a ruling. Not all cells are
    settled.** Method: the harness's null rebuilt outside it (same fixed data sets, n = 148-154, assignment redrawn, `B` =
    `r` = 151) on the build of 2026-12-23 01:33. Replicate counts are small, so sizes are rough.
    - **Randomization bootstrap, matched designs, `~.` (11 cells).** Copies of a resampled pair can land in opposite arms
      with the same responses, which narrows the null distribution when covariates are many per pair. Base R, 74 simulated
      pairs, 120 replicates: spread 0.98 / 0.95 / 0.82 / 0.68 / 0.31 of the right one and size 0.07 / 0.05 / 0.15 / 0.15 /
      0.44 at 2 / 7 / 23 / 32 / 45 covariates. A second run (300 replicates) gave 0.06 / 0.09 / 0.08 / 0.10 / 0.19 at 2 / 7 /
      15 / 23 / 32. Giving copies the same arm makes the size about 0, so it is not a repair. That EDI's own cells have this
      cause is inferred, not shown.
    - **m-out-of-n, `ContinKKOLSOneLik` `~.`.** Size 0.45 (diamonds) and 0.50 (ionosphere) on 40 replicates, 0.05 on
      pte_example and 0.03-0.05 with `~1`. EDI's draws match a base-R version (scaled spread 0.044 / 0.045 on diamonds, 0.028
      / 0.029 on ionosphere). A resample of m = 26 / 35 pairs has rank 14.5 / 21.3 for 25 / 34 coefficients, so the draws
      fit a smaller model and their spread is about half of the estimate's. Subsampling uses the same size rule but was
      not traced.
    - **`ContinLin` `~.` (5 cells).** Estimate and classical SE equal `lm()`'s to 1e-12 or better. With 47 (diamonds) and 66 (ionosphere)
      parameters the SE is 0.54 / 0.61 of the true spread and the size 0.43 / 0.25 (80 replicates, FixediBCRD); ANCOVA on
      the same data has 0.05 / 0.08. The default Wald is mostly NA on diamonds, but the Bayesian bootstrap still returns
      p-values (size 0.46-0.93).
    - **`IncidBinomialIdentityRiskDiff` Wald `~.` (2 cells): refused.** NA with reason
      `wald_mle_on_parameter_space_boundary` in all 49 replicates on pima and cancer.
    - **Still high, cause not known:** Bayesian studentized on `SurvivalKKWeibullMarginal` (0.16-0.19, 68 replicates) and
      `SurvivalGLMMWeibullFrailtyNormalOneLik` (0.11-0.20, 126), also with only 7 covariates; `CountKKHurdlePoissonOneLik` `~1`
      parametric bootstrap (0.10-0.15, 92); `SurvivalLogRank` m-out-of-n (0.11, 172); `IncidRiskDiff` Bayesian on cancer
      (0.11-0.12, 118).
    - **Too few replicates to judge (2-51):** the KK quantile, KK robust, `CountKKCondPoissonOneLik`, `CountKKGLMM`, `PropQuantileRegr`,
      ZINB, ZIP and `OrdinalGCompMeanDiff` cells.
    - `edi_randomization()` had size 0.01-0.09 in every cell where it was run.
  - Independent 2026-12-23 calibration used a paired least-squares coefficient under a sharp null, 74 pairs,
    240 datasets at each dimension, and 151 draws per p-value. With 2, 7, 15, 23, 32, and 45 covariates,
    pair-bootstrap randomization rejected 9, 8, 19, 26, 34, and 97 times. Reassignment without resampling
    rejected 7, 3, 14, 12, 7, and 12 times. The median ratio of the null-draw SDs fell from 0.974 to 0.308.
    This confirms the mechanism in this model. It does not establish a package-wide cutoff.
  - In six fresh diamonds null replicates on the installed package, adjusted Lin on FixedMatchingGreedy
    rejected in 6/6 for both Bayesian percentile and Wald p-values. On FixedBinaryMatch, adjusted KK OLS
    rejected in 3/6 for m-out-of-n and 0/6 for bootstrap randomization. This is a procedure replay with
    too few replicates to estimate the respective sizes. The six canonical archive files contain later
    context for all 61 findings but no original `f4eb9cd2` procedure rows.
  - Owner decision pending: [DECISION-v1.0.7-TODO-184](PENDING_DECISIONS.md#DECISION-v1.0.7-TODO-184) (refuse or only warn when there are too many parameters per unit?).

<a id="todo-185"></a>

- [ ] TODO-185 (added 2026-12-06, agent, owner request; found by the step 3d results audit of the v1.0.5 release-cut regeneration at f4eb9cd2, 50 reps): **CIs covering below 0.90 in 146 class x method cells (not counting v1.0.7-TODO-182/183).**
  - Largest groups: PropKKQuantileRegrOneLik (14), SurvivalGLMMWeibullFrailtyLoggammaIVWC (12, down to 0.437; first
    results for this class, see v1.0.5-TODO-14), CountKKCondPoissonOneLik (9), CountKKHurdlePoissonOneLik (9),
    IncidKKGEE (9, down to 0.615), PropKKGEE (9), ContinLin (7), CountKKGLMM (7, down to 0.280),
    IncidBinomialIdentityRiskDiff (7), CountQuasiPoisson / CountRobustPoisson (6 each, about 0.74), CountHurdleNegBin
    (5), IncidKKGCompRiskDiff / KKGCompRiskRatio (4 each, about 0.42), SurvivalWeibullRegr (4), IncidRiskDiff (4);
    the rest 1-3 each (34 classes in all).
  - Rows: `todo = "v1.0.7-TODO-185"` in [`v1_0_5_release_cut_audit_new_findings.csv`](../audits/v1_0_5_release_cut_audit_new_findings.csv).
  - Done when: as v1.0.7-TODO-184.
  - Archive check 2026-12-22: the diamonds / FixedBinaryMatch count KK GLMM basic-bootstrap interval covered
    57 of 68 null cases. The original coverage findings still require individual confirmation or disposition.

<a id="todo-186"></a>

- [ ] TODO-186 (added 2026-12-06, agent, owner request; found by the step 3d results audit of the v1.0.5 release-cut regeneration at f4eb9cd2, 50 reps): **Biased estimates (35 cells) and degenerate CIs (10 cells).**
  - `biased_estimate`: the Poisson-family count classes (CountPoisson, CountQuasiPoisson, CountRobustPoisson 5 each,
    CountNegBin 3, CountHurdleNegBin, CountZeroInflatedNegBin 2 each, CountHurdlePoisson, CountZeroInflatedPoisson),
    IncidGCompRiskRatio (4), IncidKKGCompRiskRatio (2), ContinQuantileRegr (2, mean bias +0.007/+0.013 against rmse
    0.18-0.22: significant only through the row count), OrdinalGCompMeanDiff, OrdinalPartialProportionalOddsRegr,
    PropQuantileRegr. Check first whether each is a harness truth-scale mismatch (rate ratio vs log rate ratio,
    marginal vs conditional) before calling it an estimator defect.
  - `degenerate_ci`: CountKKCondPoissonOneLik (4), CountKKHurdlePoissonOneLik (4), OrdinalPropOddsRegr (2).
  - Rows: `todo = "v1.0.7-TODO-186"` in [`v1_0_5_release_cut_audit_new_findings.csv`](../audits/v1_0_5_release_cut_audit_new_findings.csv).
  - Archive check 2026-12-22: the Poisson, quasi-Poisson and robust Poisson null estimates in the checked diamonds
    and abalone slices use the log-rate scale with truth zero. Their mean estimates ranged from -0.010 to 0.086.
    A ratio versus log-ratio mismatch does not explain those slices. The original bias and zero-width findings
    still require investigation.
  - Follow-up 2026-12-23: in the local canonical CSVs, the Bayesian-bootstrap subset had nine exact
    zero-width intervals among 1,134 finite conditional-Poisson rows, all on abalone / FixedBinaryMatch at
    commit `57dab442`, in percentile, basic and Wald. There were none among 1,757 hurdle-Poisson and 3,467
    proportional-odds rows. The shared Bayesian CI implementation could return identical finite endpoints.
    It now refuses such intervals with `bayesian_bootstrap_degenerate_confidence_interval` and retains the
    point estimate and Wald state. A focused test demonstrates both constant quantiles and a nonzero bootstrap
    SE whose Wald endpoints round to the same double. Bias and release-cut comparisons remain open.
  - Installed-package replay on abalone / FixedBinaryMatch at beta = 0 (reps 1–3, both formulas, B = 151):
    no exact zero-width interval. Conditional Poisson had 30 classed NAs. Hurdle Poisson had 23 finite
    intervals, five explicitly unidentified count treatment effects and two calls past the 30-second probe limit.
    This replay predates the shared R guard and does not explain the archived zero-width fits.

<a id="todo-187"></a>

- [ ] TODO-187 (added 2026-12-06, agent; owner ruling DECISION-v1.0.5-TODO-205, option 2; found by the step 3d results audit of the v1.0.5 release-cut regeneration at f4eb9cd2, 50 reps): **Moderately anti-conservative tests: type-I error above 0.07 and at most 0.10 at alpha = 0.05 in 99 class x method cells.**
  - Accepted into the 1.0.5 audit baseline, tracked here. Most cells: SurvivalWeibullRegr (10, up to 0.098),
    SurvivalKKLWACoxPHOneLik (7), SurvivalLogRank (7), CountZeroInflatedNegBin (6), SurvivalGLMMWeibullFrailtyLoggammaOneLik
    (6), PropKKGEE (5), SurvivalCoxPHRegr (5), ContinKKGLMM (4), IncidBinomialIdentityRiskDiff (4),
    PropKKQuantileRegrOneLik (4, up to 0.100); 27 more classes with 1-3 each. By method: Bayesian bootstrap 23,
    nonparametric bootstrap 14, asymptotic 9, Wald 9, likelihood ratio 9, m-out-of-n / bootstrap-randomization /
    subsampling 6 each, gradient / jackknife-Wald / score 5 each.
  - Rows: `todo = "v1.0.7-TODO-187"` in [`v1_0_5_release_cut_audit_new_findings.csv`](../audits/v1_0_5_release_cut_audit_new_findings.csv).
  - Done when: each cell is confirmed by a targeted rerun (more reps) and then fixed, or documented as a known
    small-sample property; findings that do not reproduce are dropped from the baseline.
  - Status 2026-12-22: held the accepted baseline for these findings pending new null replicates in the
    original cells. The archive regrade used the existing replicates.

<a id="todo-188"></a>

- [ ] TODO-188 (added 2026-12-07, agent; owner ruling DECISION-v1.0.5-TODO-207, option 2; found by the step 5 benchmarks of the v1.0.5 release cut at f4eb9cd2): **Bisect the benchmark slowdowns that neither the portable Python build nor an owner-accepted TODO explains.**
  - Python, still slower than the 2026-11-09 baseline with a host-tuned build (`EDI_PY_PORTABLE=OFF`, A/B on one host 2026-12-07): `CountNegBin` 4.1x (0.20 -> 0.89 ms) and 2.1x with summary, `CountQuasiPoisson` + summary 1.5x, `SurvivalWeibullRegr` interval-censored 1.3x, `OrdinalCauchitRegr` / `OrdinalCloglogRegr` / `OrdinalPropOddsRegr` 1.25-1.3x, `PropBetaRegr` 1.3x.
  - R (quiet host, factor 1.23; the baseline came from another host): `OrdinalJonckheereTerpstraTest` + Wald 2.1x, randomization CI for the mean difference (r = 1000) 1.8x, randomization p-value for the mean difference 1.4x, OLS covariate-adjusted randomization CI 1.3x, nonparametric bootstrap CI for OLS (B = 1000) 1.5x, `OrdinalGCompMeanDiff` / `OrdinalPropOddsRegr` 1.3x. The randomization rows may come from 264b95ec / bb0fa2b8 (v1.2.0-TODO-207/-263: the realized allocation is never drawn twice; p = (1 + b) / (1 + B)).
  - Allowlisted in `R/benchmark/benchmark_regression_allowlist.csv` (the two rows citing this TODO) so the v1.0.5 step 5 compare passes.
  - The KK CLMM / GLMM slowdowns (InferenceOrdinalCLMM 3.4-4x, KKCondLogitGLMM 3x) are not here: v1.0.6-TODO-410 already covers them (owner accepted 2026-11-23, the v1.0.6-TODO-169 Newton-decrement finish).
  - Done when: each row is bisected between edd40b27 and f4eb9cd2 and either fixed or accepted with its cause in the allowlist reason; then drop the two rows.
  - Status 2026-12-18 (agent): not started by an agent. Each bisect step needs an EDI build (R) or wheel build (Python) of an
    old commit, which CLAUDE.md does not allow agents to run, even in a scratch copy. Owner to run, or to authorize
    per-commit builds for this bisect.

<a id="todo-189"></a>

- [ ] TODO-189 (added 2026-12-07, agent; owner ruling DECISION-v1.0.5-TODO-206, option 1; found by the step 4 path-audit compare of the v1.0.5 release-cut regeneration at f4eb9cd2): **`InferenceOrdinalStereotypeLogitRegr`: `~1` refusal recorded without a classed warning; silent NAs in the `~.` label.**
  - Corrected 2026-12-07 (release-cut step 8 check of v1.0.5-TODO-178): the `[design_formula=~1]` label's `compute_estimate` is NA on all 3,800 release rows by design: the 2026-11-08 ruling (af6a86f0) makes `generate_mod` report a treatment-only fit with 3 or more categories as non-estimable. The gap there is only that the NA carries no classed warning, so the harness records `warnings=none` and the attempt summary and audit baseline count those rows as failed attempts (Stereotype coverage about 0.49; the `~.` label alone covers 2,011 / 2,128 = 0.945). Scope: (1) give that refusal a classed warning; (2) the real silent NAs in the `~.` label: `compute_estimate` NA on 63 of 4,300 rows, about 6% of score / LR / gradient CIs. Not serious.
  - 21 path-audit cell(s) and 9 default row(s) worse than the baseline, allowlisted in `path_audits_regression_allowlist.csv` (id `v105cut_silent_na_OrdinalStereotypeLogitRegr`) so 1.0.5 can ship; this TODO removes that row. Worst default rows (not-estimable rate, baseline -> release): `compute_estimate` 0.000 -> 0.477 (n = 8,100); `compute_asymp_confidence_interval` 0.019 -> 0.477 (n = 8,100); `compute_wald_confidence_interval` 0.019 -> 0.477 (n = 8,100); `compute_wald_two_sided_pval` 0.019 -> 0.477 (n = 8,100).
  - Most common message in the release rows: "Invalid output detected (NA/NaN/Inf) in compute_gradient_confidence_interval; warnings=none".
  - Rows: `d = "silent_na"` for this class in [`v1_0_5_release_cut_path_audit_worsenings.csv`](../audits/v1_0_5_release_cut_path_audit_worsenings.csv).
  - Done when: the cause is found (bisect between fe267250 and f4eb9cd2 on one failing dataset x design) and fixed, or the NA is refused with a classed warning and documented; then drop the allowlist row.
  - Probe 2026-12-07 (agent; dev-1.0.6 merged tree, `load_all(compile = FALSE)`; the release grid's datasets diamonds
    / ionosphere / abalone (`_dataset_load.R`), `~.` and `~1`, estimate plus Wald (exact for ExactBinomial) CI and
    p-value, on the class's designs): finite 18, warned_na 18; no silent NA (every NA carries a classed warning under
    DECISION-v1.0.7-TODO-234 (a) on this tree). Not reproduced here: the release grid's higher NA rate (different reps
    and effects). Left: rerun the release grid on this tree; drop the allowlist row if its NAs are now warned or gone,
    else bisect as written.

<a id="todo-190"></a>

- [ ] TODO-190 (added 2026-12-07, agent; owner ruling DECISION-v1.0.5-TODO-206, option 1; found by the step 4 path-audit compare of the v1.0.5 release-cut regeneration at f4eb9cd2): **`InferencePropKKGLMM`: results now NA without a warning more often than in the 1.0.5 baseline.**
  - Serious: the `(model_formula=~.)` labels' `compute_estimate` is NA on 66% of diamonds and ionosphere rows (FixedBinaryMatch, KK21stepwise) and 0% on boston, with no warning; the `~1` labels are fine. Every asymptotic and randomization method follows.
  - 16 path-audit cell(s) and 14 default row(s) worse than the baseline, allowlisted in `path_audits_regression_allowlist.csv` (id `v105cut_silent_na_PropKKGLMM`) so 1.0.5 can ship; this TODO removes that row. Worst default rows (not-estimable rate, baseline -> release): `compute_asymp_confidence_interval` 0.113 -> 0.367 (n = 2,700); `compute_asymp_two_sided_pval` 0.113 -> 0.367 (n = 2,700); `compute_estimate` 0.113 -> 0.367 (n = 2,700); `compute_gradient_confidence_interval` 0.113 -> 0.367 (n = 2,700).
  - Most common message in the release rows: "Invalid output detected (NA/NaN/Inf) in compute_asymp_confidence_interval; warnings=none".
  - Rows: `d = "silent_na"` for this class in [`v1_0_5_release_cut_path_audit_worsenings.csv`](../audits/v1_0_5_release_cut_path_audit_worsenings.csv).
  - Done when: the cause is found (bisect between fe267250 and f4eb9cd2 on one failing dataset x design) and fixed, or the NA is refused with a classed warning and documented; then drop the allowlist row.
  - Probe 2026-12-07 (agent; dev-1.0.6 merged tree, `load_all(compile = FALSE)`; the release grid's datasets diamonds
    / ionosphere / abalone (`_dataset_load.R`), `~.` and `~1`, estimate plus Wald (exact for ExactBinomial) CI and
    p-value, on the class's designs): finite 24, warned_na 12; no silent NA (every NA carries a classed warning under
    DECISION-v1.0.7-TODO-234 (a) on this tree). Not reproduced here: the release grid's higher NA rate (different reps
    and effects). Left: rerun the release grid on this tree; drop the allowlist row if its NAs are now warned or gone,
    else bisect as written.

<a id="todo-191"></a>

- [ ] TODO-191 (added 2026-12-07, agent; owner ruling DECISION-v1.0.5-TODO-206, option 1; found by the step 4 path-audit compare of the v1.0.5 release-cut regeneration at f4eb9cd2): **`InferenceSurvivalCoxPHRegr`: results now NA without a warning more often than in the 1.0.5 baseline.**
  - 31 path-audit cell(s) and 3 default row(s) worse than the baseline, allowlisted in `path_audits_regression_allowlist.csv` (id `v105cut_silent_na_SurvivalCoxPHRegr`) so 1.0.5 can ship; this TODO removes that row. Worst default rows (not-estimable rate, baseline -> release): `compute_bayesian_bootstrap_two_sided_pval_bca` 0.545 -> 0.633 (n = 12,600); `compute_bootstrap_two_sided_pval` 0.570 -> 0.619 (n = 9,000); `compute_bootstrap_two_sided_pval_bca` 0.570 -> 0.619 (n = 9,000).
  - Most common message in the release rows: "Invalid output detected (NA/NaN/Inf) in compute_bayesian_bootstrap_two_sided_pval_bca; warnings=none".
  - Rows: `d = "silent_na"` for this class in [`v1_0_5_release_cut_path_audit_worsenings.csv`](../audits/v1_0_5_release_cut_path_audit_worsenings.csv).
  - Done when: the cause is found (bisect between fe267250 and f4eb9cd2 on one failing dataset x design) and fixed, or the NA is refused with a classed warning and documented; then drop the allowlist row.
  - Probe 2026-12-07 (agent; dev-1.0.6 merged tree, `load_all(compile = FALSE)`; the release grid's datasets diamonds
    / ionosphere / abalone (`_dataset_load.R`), `~.` and `~1`, estimate plus Wald (exact for ExactBinomial) CI and
    p-value, on the class's designs): error 12, finite 36; no silent NA (every NA carries a classed warning under
    DECISION-v1.0.7-TODO-234 (a) on this tree). Not reproduced here: the release grid's higher NA rate (different reps
    and effects). Left: rerun the release grid on this tree; drop the allowlist row if its NAs are now warned or gone,
    else bisect as written.

<a id="todo-192"></a>

- [ ] TODO-192 (added 2026-12-07, agent; owner ruling DECISION-v1.0.5-TODO-206, option 1; found by the step 4 path-audit compare of the v1.0.5 release-cut regeneration at f4eb9cd2): **`InferenceIncidKKCondLogitGLMMOneLik`: results now NA without a warning more often than in the 1.0.5 baseline.**
  - Its `~w` row lost every observation in the filtered compare, and the other rows are NA without a warning. On the designs the baseline never ran (only the unfiltered step 4 compare sees them) `compute_estimate` is NA on 33% of 7,800 rows (0.059 in the baseline) and `compute_rand_two_sided_pval` on 35% (0); 57 more worsenings, allowlisted as `v105cut_silent_na_IncidKKCondLogitGLMMOneLik_all_designs`.
  - 28 path-audit cell(s) and 0 default row(s) worse than the baseline, allowlisted in `path_audits_regression_allowlist.csv` (id `v105cut_silent_na_IncidKKCondLogitGLMMOneLik`) so 1.0.5 can ship; this TODO removes that row. Worst default rows (not-estimable rate, baseline -> release): `~w | Asymptotic > Model-Based > est` (lost_observations); `~w | Asymptotic > Model-Based > wald > pval` (lost_observations); `~w | Asymptotic > Model-Based > wald > ci` (lost_observations).
  - Most common message in the release rows: "Invalid output detected (NA/NaN/Inf) in compute_asymp_confidence_interval; warnings=none".
  - Rows: `d = "silent_na"` for this class in [`v1_0_5_release_cut_path_audit_worsenings.csv`](../audits/v1_0_5_release_cut_path_audit_worsenings.csv).
  - Done when: the cause is found (bisect between fe267250 and f4eb9cd2 on one failing dataset x design) and fixed, or the NA is refused with a classed warning and documented; then drop the allowlist row.
  - Probe 2026-12-07 (agent; dev-1.0.6 merged tree, `load_all(compile = FALSE)`; the release grid's datasets diamonds
    / ionosphere / abalone (`_dataset_load.R`), `~.` and `~1`, estimate plus Wald (exact for ExactBinomial) CI and
    p-value, on the class's designs): finite 21, warned_na 15; no silent NA (every NA carries a classed warning under
    DECISION-v1.0.7-TODO-234 (a) on this tree). Not reproduced here: the release grid's higher NA rate (different reps
    and effects). Left: rerun the release grid on this tree; drop the allowlist row if its NAs are now warned or gone,
    else bisect as written.

<a id="todo-193"></a>

- [ ] TODO-193 (added 2026-12-07, agent; owner ruling DECISION-v1.0.5-TODO-206, option 1; found by the step 4 path-audit compare of the v1.0.5 release-cut regeneration at f4eb9cd2): **`InferenceCountKKHurdlePoissonOneLik`: results now NA without a warning more often than in the 1.0.5 baseline.**
  - Possible cause: d06dbb6f (v1.0.6-TODO-345, count-model warm starts).
  - 14 path-audit cell(s) and 10 default row(s) worse than the baseline, allowlisted in `path_audits_regression_allowlist.csv` (id `v105cut_silent_na_CountKKHurdlePoissonOneLik`) so 1.0.5 can ship; this TODO removes that row. Worst default rows (not-estimable rate, baseline -> release): `compute_gradient_confidence_interval` 0.000 -> 0.112 (n = 1,200); `compute_lik_ratio_confidence_interval` 0.000 -> 0.112 (n = 1,200); `compute_score_confidence_interval` 0.000 -> 0.110 (n = 1,200); `compute_lik_ratio_bartlett_two_sided_pval` 0.000 -> 0.108 (n = 1,200).
  - Most common message in the release rows: "Invalid output detected (NA/NaN/Inf) in compute_estimate; warnings=none".
  - Rows: `d = "silent_na"` for this class in [`v1_0_5_release_cut_path_audit_worsenings.csv`](../audits/v1_0_5_release_cut_path_audit_worsenings.csv).
  - Done when: the cause is found (bisect between fe267250 and f4eb9cd2 on one failing dataset x design) and fixed, or the NA is refused with a classed warning and documented; then drop the allowlist row.
  - Probe 2026-12-07 (agent; dev-1.0.6 merged tree, `load_all(compile = FALSE)`; the release grid's datasets diamonds
    / ionosphere / abalone (`_dataset_load.R`), `~.` and `~1`, estimate plus Wald (exact for ExactBinomial) CI and
    p-value, on the class's designs): finite 30, warned_na 6; no silent NA (every NA carries a classed warning under
    DECISION-v1.0.7-TODO-234 (a) on this tree). Not reproduced here: the release grid's higher NA rate (different reps
    and effects). Left: rerun the release grid on this tree; drop the allowlist row if its NAs are now warned or gone,
    else bisect as written.

<a id="todo-194"></a>

- [ ] TODO-194 (added 2026-12-07, agent; owner ruling DECISION-v1.0.5-TODO-206, option 1; found by the step 4 path-audit compare of the v1.0.5 release-cut regeneration at f4eb9cd2): **`InferenceOrdinalKKGLMM`: results now NA without a warning more often than in the 1.0.5 baseline.**
  - 19 path-audit cell(s) and 2 default row(s) worse than the baseline, allowlisted in `path_audits_regression_allowlist.csv` (id `v105cut_silent_na_OrdinalKKGLMM`) so 1.0.5 can ship; this TODO removes that row. Worst default rows (not-estimable rate, baseline -> release): `compute_lik_ratio_two_sided_pval` 0.120 -> 0.152 (n = 3,900); `compute_lik_ratio_confidence_interval` 0.091 -> 0.122 (n = 3,874).
  - Most common message in the release rows: "Invalid output detected (NA/NaN/Inf) in compute_lik_ratio_confidence_interval; warnings=none".
  - Rows: `d = "silent_na"` for this class in [`v1_0_5_release_cut_path_audit_worsenings.csv`](../audits/v1_0_5_release_cut_path_audit_worsenings.csv).
  - Done when: the cause is found (bisect between fe267250 and f4eb9cd2 on one failing dataset x design) and fixed, or the NA is refused with a classed warning and documented; then drop the allowlist row.
  - Probe 2026-12-07 (agent; dev-1.0.6 merged tree, `load_all(compile = FALSE)`; the release grid's datasets diamonds
    / ionosphere / abalone (`_dataset_load.R`), `~.` and `~1`, estimate plus Wald (exact for ExactBinomial) CI and
    p-value, on BinaryMatch and KK21stepwise): finite 33, silent_na 1, warned_na 2. Fixed: the one silent NA (diamonds,
    KK21stepwise, `~.`, estimate: the native fit fails, reason `kk_glmm_rcpp_failed`) came from the fit-failure paths in
    `inference_ordinal_KK_combined.R` calling `cache_nonestimable_estimate()` alone. They now use
    `edi_cache_nonestimable_estimate_and_warn()`, and `compute_estimate()` re-warns a cached non-estimable NA
    (DECISION-v1.0.7-TODO-234 (a)), so the NA carries `edi_nonestimable_estimate_warning` on every call. Test
    `testthat_bulk/test-ordinal-kk-glmm-failed-fit-warns-on-every-call.R` (7 pass); the ordinal KK GLMM / GEE files pass
    (316). Left: the NA-rate increase itself (release grid, bisect) and dropping the allowlist row after a release-grid
    rerun.

<a id="todo-195"></a>

- [ ] TODO-195 (added 2026-12-07, agent; owner ruling DECISION-v1.0.5-TODO-206, option 1; found by the step 4 path-audit compare of the v1.0.5 release-cut regeneration at f4eb9cd2): **`InferenceCountZeroInflatedPoisson`: results now NA without a warning more often than in the 1.0.5 baseline.**
  - 12 path-audit cell(s) and 2 default row(s) worse than the baseline, allowlisted in `path_audits_regression_allowlist.csv` (id `v105cut_silent_na_CountZeroInflatedPoisson`) so 1.0.5 can ship; this TODO removes that row. Worst default rows (not-estimable rate, baseline -> release): `compute_wald_confidence_interval` 0.236 -> 0.364 (n = 11,400); `compute_wald_two_sided_pval` 0.236 -> 0.364 (n = 11,400).
  - Most common message in the release rows: "Invalid output detected (NA/NaN/Inf) in compute_bayesian_bootstrap_two_sided_pval_studentized; warnings=none".
  - Rows: `d = "silent_na"` for this class in [`v1_0_5_release_cut_path_audit_worsenings.csv`](../audits/v1_0_5_release_cut_path_audit_worsenings.csv).
  - Done when: the cause is found (bisect between fe267250 and f4eb9cd2 on one failing dataset x design) and fixed, or the NA is refused with a classed warning and documented; then drop the allowlist row.
  - Probe 2026-12-07 (agent; dev-1.0.6 merged tree, `load_all(compile = FALSE)`; the release grid's datasets diamonds
    / ionosphere / abalone (`_dataset_load.R`), `~.` and `~1`, estimate plus Wald (exact for ExactBinomial) CI and
    p-value, on the class's designs): finite 27, warned_na 9; no silent NA (every NA carries a classed warning under
    DECISION-v1.0.7-TODO-234 (a) on this tree). Not reproduced here: the release grid's higher NA rate (different reps
    and effects). Left: rerun the release grid on this tree; drop the allowlist row if its NAs are now warned or gone,
    else bisect as written.

<a id="todo-196"></a>

- [ ] TODO-196 (added 2026-12-07, agent; owner ruling DECISION-v1.0.5-TODO-206, option 1; found by the step 4 path-audit compare of the v1.0.5 release-cut regeneration at f4eb9cd2): **`InferenceIncidKKGEE`: results now NA without a warning more often than in the 1.0.5 baseline.**
  - 8 path-audit cell(s) and 5 default row(s) worse than the baseline, allowlisted in `path_audits_regression_allowlist.csv` (id `v105cut_silent_na_IncidKKGEE`) so 1.0.5 can ship; this TODO removes that row. Worst default rows (not-estimable rate, baseline -> release): `compute_bootstrap_two_sided_pval_symmetric` 0.006 -> 0.092 (n = 2,393); `compute_estimate` 0.004 -> 0.036 (n = 11,700); `compute_bayesian_bootstrap_two_sided_pval` 0.006 -> 0.031 (n = 7,800); `compute_bayesian_bootstrap_two_sided_pval_symmetric` 0.006 -> 0.031 (n = 7,800).
  - Most common message in the release rows: "Invalid output detected (NA/NaN/Inf) in compute_bayesian_bootstrap_two_sided_pval_symmetric; warnings=none".
  - Rows: `d = "silent_na"` for this class in [`v1_0_5_release_cut_path_audit_worsenings.csv`](../audits/v1_0_5_release_cut_path_audit_worsenings.csv).
  - Done when: the cause is found (bisect between fe267250 and f4eb9cd2 on one failing dataset x design) and fixed, or the NA is refused with a classed warning and documented; then drop the allowlist row.
  - Probe 2026-12-07 (agent; dev-1.0.6 merged tree, `load_all(compile = FALSE)`; the release grid's datasets diamonds
    / ionosphere / abalone (`_dataset_load.R`), `~.` and `~1`, estimate plus Wald (exact for ExactBinomial) CI and
    p-value, on the class's designs): finite 36; no silent NA (every NA carries a classed warning under
    DECISION-v1.0.7-TODO-234 (a) on this tree). Not reproduced here: the release grid's higher NA rate (different reps
    and effects). Left: rerun the release grid on this tree; drop the allowlist row if its NAs are now warned or gone,
    else bisect as written.

<a id="todo-197"></a>

- [ ] TODO-197 (added 2026-12-07, agent; owner ruling DECISION-v1.0.5-TODO-206, option 1; found by the step 4 path-audit compare of the v1.0.5 release-cut regeneration at f4eb9cd2): **`InferenceOrdinalPairedSignTest`: results now NA without a warning more often than in the 1.0.5 baseline.**
  - 9 path-audit cell(s) and 2 default row(s) worse than the baseline, allowlisted in `path_audits_regression_allowlist.csv` (id `v105cut_silent_na_OrdinalPairedSignTest`) so 1.0.5 can ship; this TODO removes that row. Worst default rows (not-estimable rate, baseline -> release): `compute_asymp_confidence_interval` 0.645 -> 0.889 (n = 8,100); `compute_estimate` 0.645 -> 0.889 (n = 8,100).
  - Most common message in the release rows: "Invalid output detected (NA/NaN/Inf) in compute_estimate; warnings=none".
  - Rows: `d = "silent_na"` for this class in [`v1_0_5_release_cut_path_audit_worsenings.csv`](../audits/v1_0_5_release_cut_path_audit_worsenings.csv).
  - Done when: the cause is found (bisect between fe267250 and f4eb9cd2 on one failing dataset x design) and fixed, or the NA is refused with a classed warning and documented; then drop the allowlist row.
  - Probe 2026-12-07 (agent; dev-1.0.6 merged tree, `load_all(compile = FALSE)`; the release grid's datasets diamonds
    / ionosphere / abalone (`_dataset_load.R`), `~.` and `~1`, estimate plus Wald (exact for ExactBinomial) CI and
    p-value, on the class's designs): finite 36; no silent NA (every NA carries a classed warning under
    DECISION-v1.0.7-TODO-234 (a) on this tree). Not reproduced here: the release grid's higher NA rate (different reps
    and effects). Left: rerun the release grid on this tree; drop the allowlist row if its NAs are now warned or gone,
    else bisect as written.

<a id="todo-198"></a>

- [ ] TODO-198 (added 2026-12-07, agent; owner ruling DECISION-v1.0.5-TODO-206, option 1; found by the step 4 path-audit compare of the v1.0.5 release-cut regeneration at f4eb9cd2): **`InferenceSurvivalStratCoxPHRegr`: results now NA without a warning more often than in the 1.0.5 baseline.**
  - 8 path-audit cell(s) and 0 default row(s) worse than the baseline, allowlisted in `path_audits_regression_allowlist.csv` (id `v105cut_silent_na_SurvivalStratCoxPHRegr`) so 1.0.5 can ship; this TODO removes that row. Worst default rows (not-estimable rate, baseline -> release): `~w+. | Asymptotic > Model-Based > wald > pval` (estimability_drop); `~w+. | Asymptotic > Model-Based > wald > ci` (estimability_drop); `~w+. | Asymptotic > Model-Based > score > pval` (estimability_drop).
  - Most common message in the release rows: "Invalid output detected (NA/NaN/Inf) in compute_gradient_confidence_interval; warnings=none".
  - Rows: `d = "silent_na"` for this class in [`v1_0_5_release_cut_path_audit_worsenings.csv`](../audits/v1_0_5_release_cut_path_audit_worsenings.csv).
  - Done when: the cause is found (bisect between fe267250 and f4eb9cd2 on one failing dataset x design) and fixed, or the NA is refused with a classed warning and documented; then drop the allowlist row.
  - Probe 2026-12-07 (agent; dev-1.0.6 merged tree, `load_all(compile = FALSE)`; the release grid's datasets diamonds
    / ionosphere / abalone (`_dataset_load.R`), `~.` and `~1`, estimate plus Wald (exact for ExactBinomial) CI and
    p-value, on the class's designs): error 6, finite 18; no silent NA (every NA carries a classed warning under
    DECISION-v1.0.7-TODO-234 (a) on this tree). Not reproduced here: the release grid's higher NA rate (different reps
    and effects). Left: rerun the release grid on this tree; drop the allowlist row if its NAs are now warned or gone,
    else bisect as written.

<a id="todo-199"></a>

- [ ] TODO-199 (added 2026-12-07, agent; owner ruling DECISION-v1.0.5-TODO-206, option 1; found by the step 4 path-audit compare of the v1.0.5 release-cut regeneration at f4eb9cd2): **`InferencePropZeroOneInflatedBetaRegr`: results now NA without a warning more often than in the 1.0.5 baseline.**
  - 2 path-audit cell(s) and 4 default row(s) worse than the baseline, allowlisted in `path_audits_regression_allowlist.csv` (id `v105cut_silent_na_PropZeroOneInflatedBetaRegr`) so 1.0.5 can ship; this TODO removes that row. Worst default rows (not-estimable rate, baseline -> release): `compute_asymp_confidence_interval` 0.000 -> 0.041 (n = 8,100); `compute_asymp_two_sided_pval` 0.000 -> 0.041 (n = 8,100); `compute_wald_confidence_interval` 0.000 -> 0.041 (n = 8,100); `compute_wald_two_sided_pval` 0.000 -> 0.041 (n = 8,100).
  - Most common message in the release rows: "Invalid output detected (NA/NaN/Inf) in compute_asymp_confidence_interval; warnings=none".
  - Rows: `d = "silent_na"` for this class in [`v1_0_5_release_cut_path_audit_worsenings.csv`](../audits/v1_0_5_release_cut_path_audit_worsenings.csv).
  - Done when: the cause is found (bisect between fe267250 and f4eb9cd2 on one failing dataset x design) and fixed, or the NA is refused with a classed warning and documented; then drop the allowlist row.
  - Probe 2026-12-07 (agent; dev-1.0.6 merged tree, `load_all(compile = FALSE)`; the release grid's datasets diamonds
    / ionosphere / abalone (`_dataset_load.R`), `~.` and `~1`, estimate plus Wald (exact for ExactBinomial) CI and
    p-value, on the class's designs): finite 36; no silent NA (every NA carries a classed warning under
    DECISION-v1.0.7-TODO-234 (a) on this tree). Not reproduced here: the release grid's higher NA rate (different reps
    and effects). Left: rerun the release grid on this tree; drop the allowlist row if its NAs are now warned or gone,
    else bisect as written.

<a id="todo-200"></a>

- [ ] TODO-200 (added 2026-12-07, agent; owner ruling DECISION-v1.0.5-TODO-206, option 1; found by the step 4 path-audit compare of the v1.0.5 release-cut regeneration at f4eb9cd2): **`InferenceCountKKCondPoissonOneLik`: results now NA without a warning more often than in the 1.0.5 baseline.**
  - 5 path-audit cell(s) and 0 default row(s) worse than the baseline, allowlisted in `path_audits_regression_allowlist.csv` (id `v105cut_silent_na_CountKKCondPoissonOneLik`) so 1.0.5 can ship; this TODO removes that row. Worst default rows (not-estimable rate, baseline -> release): `~w+. | Asymptotic > Model-Based > wald > pval` (estimability_drop); `~w+. | Asymptotic > Model-Based > wald > ci` (estimability_drop); `~w+. | Asymptotic > Model-Based > score > ci` (estimability_drop).
  - Most common message in the release rows: "Invalid output detected (NA/NaN/Inf) in compute_asymp_two_sided_pval; warnings=none".
  - Rows: `d = "silent_na"` for this class in [`v1_0_5_release_cut_path_audit_worsenings.csv`](../audits/v1_0_5_release_cut_path_audit_worsenings.csv).
  - Done when: the cause is found (bisect between fe267250 and f4eb9cd2 on one failing dataset x design) and fixed, or the NA is refused with a classed warning and documented; then drop the allowlist row.
  - Probe 2026-12-07 (agent; dev-1.0.6 merged tree, `load_all(compile = FALSE)`; the release grid's datasets diamonds
    / ionosphere / abalone (`_dataset_load.R`), `~.` and `~1`, estimate plus Wald (exact for ExactBinomial) CI and
    p-value, on the class's designs): finite 36; no silent NA (every NA carries a classed warning under
    DECISION-v1.0.7-TODO-234 (a) on this tree). Not reproduced here: the release grid's higher NA rate (different reps
    and effects). Left: rerun the release grid on this tree; drop the allowlist row if its NAs are now warned or gone,
    else bisect as written.

<a id="todo-201"></a>

- [ ] TODO-201 (added 2026-12-07, agent; owner ruling DECISION-v1.0.5-TODO-206, option 1; found by the step 4 path-audit compare of the v1.0.5 release-cut regeneration at f4eb9cd2): **`InferenceOrdinalKKGEE`: results now NA without a warning more often than in the 1.0.5 baseline.**
  - 4 path-audit cell(s) and 1 default row(s) worse than the baseline, allowlisted in `path_audits_regression_allowlist.csv` (id `v105cut_silent_na_OrdinalKKGEE`) so 1.0.5 can ship; this TODO removes that row. Worst default rows (not-estimable rate, baseline -> release): `compute_rand_two_sided_pval` 0.727 -> 1.000 (n = 400).
  - Most common message in the release rows: "Invalid output detected (NA/NaN/Inf) in compute_asymp_confidence_interval; warnings=none".
  - Rows: `d = "silent_na"` for this class in [`v1_0_5_release_cut_path_audit_worsenings.csv`](../audits/v1_0_5_release_cut_path_audit_worsenings.csv).
  - Done when: the cause is found (bisect between fe267250 and f4eb9cd2 on one failing dataset x design) and fixed, or the NA is refused with a classed warning and documented; then drop the allowlist row.
  - Probe 2026-12-07 (agent; dev-1.0.6 merged tree, `load_all(compile = FALSE)`; the release grid's datasets diamonds
    / ionosphere / abalone (`_dataset_load.R`), `~.` and `~1`, estimate plus Wald (exact for ExactBinomial) CI and
    p-value, on the class's designs): finite 36; no silent NA (every NA carries a classed warning under
    DECISION-v1.0.7-TODO-234 (a) on this tree). Not reproduced here: the release grid's higher NA rate (different reps
    and effects). Left: rerun the release grid on this tree; drop the allowlist row if its NAs are now warned or gone,
    else bisect as written.

<a id="todo-202"></a>

- [ ] TODO-202 (added 2026-12-07, agent; owner ruling DECISION-v1.0.5-TODO-206, option 1; found by the step 4 path-audit compare of the v1.0.5 release-cut regeneration at f4eb9cd2): **`InferenceCountHurdleNegBin`: results now NA without a warning more often than in the 1.0.5 baseline.**
  - The harness's truth-based anomaly filter drops 8% of the asymptotic and Wald CIs (0% in the baseline). Possible cause: a65304eb (v1.0.6-TODO-411, Poisson-limit warm starts dropped).
  - 2 path-audit cell(s) and 2 default row(s) worse than the baseline, allowlisted in `path_audits_regression_allowlist.csv` (id `v105cut_silent_na_CountHurdleNegBin`) so 1.0.5 can ship; this TODO removes that row. Worst default rows (not-estimable rate, baseline -> release): `compute_asymp_confidence_interval` 0.000 -> 0.081 (n = 11,400); `compute_wald_confidence_interval` 0.000 -> 0.081 (n = 11,400).
  - Most common message in the release rows: "Truth-based anomaly filter in compute_asymp_confidence_interval".
  - Rows: `d = "silent_na"` for this class in [`v1_0_5_release_cut_path_audit_worsenings.csv`](../audits/v1_0_5_release_cut_path_audit_worsenings.csv).
  - Done when: the cause is found (bisect between fe267250 and f4eb9cd2 on one failing dataset x design) and fixed, or the NA is refused with a classed warning and documented; then drop the allowlist row.
  - Probe 2026-12-07 (agent; dev-1.0.6 merged tree, `load_all(compile = FALSE)`; the release grid's datasets diamonds
    / ionosphere / abalone (`_dataset_load.R`), `~.` and `~1`, estimate plus Wald (exact for ExactBinomial) CI and
    p-value, on the class's designs): finite 24, warned_na 12; no silent NA (every NA carries a classed warning under
    DECISION-v1.0.7-TODO-234 (a) on this tree). Not reproduced here: the release grid's higher NA rate (different reps
    and effects). Left: rerun the release grid on this tree; drop the allowlist row if its NAs are now warned or gone,
    else bisect as written.

<a id="todo-203"></a>

- [ ] TODO-203 (added 2026-12-07, agent; owner ruling DECISION-v1.0.5-TODO-206, option 1; found by the step 4 path-audit compare of the v1.0.5 release-cut regeneration at f4eb9cd2): **`InferenceContinKKQuantileRegrOneLik`: results now NA without a warning more often than in the 1.0.5 baseline.**
  - 2 path-audit cell(s) and 0 default row(s) worse than the baseline, allowlisted in `path_audits_regression_allowlist.csv` (id `v105cut_silent_na_ContinKKQuantileRegrOneLik`) so 1.0.5 can ship; this TODO removes that row. Worst default rows (not-estimable rate, baseline -> release): `~w+. | Asymptotic > Boot-Rand > stud > pval` (estimability_drop); `~w+. | Asymptotic > Boot-Rand > symm-t > pval` (estimability_drop).
  - Most common message in the release rows: "Invalid output detected (NA/NaN/Inf) in compute_rand_bootstrap_two_sided_pval_studentized; warnings=none".
  - Rows: `d = "silent_na"` for this class in [`v1_0_5_release_cut_path_audit_worsenings.csv`](../audits/v1_0_5_release_cut_path_audit_worsenings.csv).
  - Done when: the cause is found (bisect between fe267250 and f4eb9cd2 on one failing dataset x design) and fixed, or the NA is refused with a classed warning and documented; then drop the allowlist row.
  - Probe 2026-12-07 (agent; dev-1.0.6 merged tree, `load_all(compile = FALSE)`; the release grid's datasets diamonds
    / ionosphere / abalone (`_dataset_load.R`), `~.` and `~1`, estimate plus Wald (exact for ExactBinomial) CI and
    p-value, on the class's designs): finite 34, warned_na 2; no silent NA (every NA carries a classed warning under
    DECISION-v1.0.7-TODO-234 (a) on this tree). Not reproduced here: the release grid's higher NA rate (different reps
    and effects). Left: rerun the release grid on this tree; drop the allowlist row if its NAs are now warned or gone,
    else bisect as written.

  - Verified 2026-12-22: for KK21stepwise the current class reports no randomization-bootstrap capability, and
    direct studentized and symmetric-percentile-t calls both raise `edi_unsupported_procedure_error` with
    reason `design_restriction`. This explains the empty KK21stepwise replay. The historical release finding
    aggregates designs and still needs a check on fixed designs where the procedure is eligible.
  - 2026-12-23: the local fixed-design archive contains 172 missing adjusted p-values and 172 finite
    treatment-only p-values for the two procedures, concentrated on diamonds. On the installed package, an
    isolated `FixedBinaryMatch` replay of replicate 1 at beta = 0 ran both procedures at B = 151 on diamonds,
    ionosphere, and abalone. All 12 p-values were finite, including all six adjusted p-values. The release-grid
    exemption remains until a refreshed digest confirms the same result.
    On diamonds, all four p-values also remained finite when freshly rerun with `se = "class_default"`.
    The December CR1 default alone therefore does not explain the historical missing results.

<a id="todo-204"></a>

- [ ] TODO-204 (added 2026-12-07, agent; owner ruling DECISION-v1.0.5-TODO-206, option 1; found by the step 4 path-audit compare of the v1.0.5 release-cut regeneration at f4eb9cd2): **`InferenceOrdinalKKCondAdjCatLogitRegr`: results now NA without a warning more often than in the 1.0.5 baseline.**
  - 2 path-audit cell(s) and 0 default row(s) worse than the baseline, allowlisted in `path_audits_regression_allowlist.csv` (id `v105cut_silent_na_OrdinalKKCondAdjCatLogitRegr`) so 1.0.5 can ship; this TODO removes that row. Worst default rows (not-estimable rate, baseline -> release): `~w | Asymptotic > Model-Based > est` (estimability_drop); `~w | Exact > Randomization > vanilla > pval` (estimability_drop).
  - Most common message in the release rows: "Invalid output detected (NA/NaN/Inf) in compute_estimate; warnings=none".
  - Rows: `d = "silent_na"` for this class in [`v1_0_5_release_cut_path_audit_worsenings.csv`](../audits/v1_0_5_release_cut_path_audit_worsenings.csv).
  - Done when: the cause is found (bisect between fe267250 and f4eb9cd2 on one failing dataset x design) and fixed, or the NA is refused with a classed warning and documented; then drop the allowlist row.
  - Probe 2026-12-07 (agent; dev-1.0.6 merged tree, `load_all(compile = FALSE)`; the release grid's datasets diamonds
    / ionosphere / abalone (`_dataset_load.R`), `~.` and `~1`, estimate plus Wald (exact for ExactBinomial) CI and
    p-value, on the class's designs): finite 36; no silent NA (every NA carries a classed warning under
    DECISION-v1.0.7-TODO-234 (a) on this tree). Not reproduced here: the release grid's higher NA rate (different reps
    and effects). Left: rerun the release grid on this tree; drop the allowlist row if its NAs are now warned or gone,
    else bisect as written.

<a id="todo-205"></a>

- [ ] TODO-205 (added 2026-12-07, agent; owner ruling DECISION-v1.0.5-TODO-206, option 1; found by the step 4 path-audit compare of the v1.0.5 release-cut regeneration at f4eb9cd2): **`InferenceIncidExactBinomial`: results now NA without a warning more often than in the 1.0.5 baseline.**
  - 0 path-audit cell(s) and 1 default row(s) worse than the baseline, allowlisted in `path_audits_regression_allowlist.csv` (id `v105cut_silent_na_IncidExactBinomial`) so 1.0.5 can ship; this TODO removes that row. Worst default rows (not-estimable rate, baseline -> release): `compute_exact_confidence_interval` 0.000 -> 0.032 (n = 2,591).
  - Most common message in the release rows: "Invalid output detected (NA/NaN/Inf) in compute_exact_confidence_interval; warnings=none".
  - Rows: `d = "silent_na"` for this class in [`v1_0_5_release_cut_path_audit_worsenings.csv`](../audits/v1_0_5_release_cut_path_audit_worsenings.csv).
  - Done when: the cause is found (bisect between fe267250 and f4eb9cd2 on one failing dataset x design) and fixed, or the NA is refused with a classed warning and documented; then drop the allowlist row.
  - Probe 2026-12-07 (agent; dev-1.0.6 merged tree, `load_all(compile = FALSE)`; the release grid's datasets diamonds
    / ionosphere / abalone (`_dataset_load.R`), `~.` and `~1`, estimate plus Wald (exact for ExactBinomial) CI and
    p-value, on the class's designs): error 18, finite 42; no silent NA (every NA carries a classed warning under
    DECISION-v1.0.7-TODO-234 (a) on this tree). Not reproduced here: the release grid's higher NA rate (different reps
    and effects). Left: rerun the release grid on this tree; drop the allowlist row if its NAs are now warned or gone,
    else bisect as written.
  - Verification across TODO-189 through TODO-205 (2026-12-22): nine focused replay runs emitted 110 rows.
    The NA classifier found zero silent or unknown-warning NAs. On the pima / FixedBinaryMatch KK GEE
    replay (B = 151, both formulas), all four studentized Bayesian-bootstrap NAs carried a classed warning.
    The exact-binomial fixtures passed. The eligible fixed-design bootstrap-randomization cells
    of TODO-203 remain unverified. Keep the exemptions until the corresponding release digest confirms
    the findings are resolved.
  - Verification across TODO-189 through TODO-205 (2026-12-23): replayed selected archived dataset,
    design, allocation, effect, replicate, and formula combinations. Captured the returned values and
    condition classes before the comprehensive runner applied its missing-output and truth filters.
    The local archive has no per-call rows from the original `f4eb9cd2` release cut. Some adjusted fits
    hit the installed native library's two-argument QR entry point from the current three-argument
    wrapper. The diagnostic replays for those cases used the previous QR wrapper and reducer in a
    scratch process. Full release verification requires a native library matching the checkout.

    | TODO | Focused replay and repair |
    |---|---|
    | 189 | Treatment-only refusal uses one estimate warning with both existing classes. Score, LR, and gradient intervals explained their missing results. The adjusted replay needed the previous QR entry point. |
    | 190 | The selected proportion GLMM estimates and inference results were finite, including adjusted fits. |
    | 191 | The missing Cox resampling p-values carried classed warnings, including the Bayesian BCa boundary warning. |
    | 192 | Failed incidence joint fits and unavailable randomization null fits warned. Some adjusted fits needed the previous QR entry point. |
    | 193 | The public hurdle-Poisson estimate now warns using its recorded failure reason. The failure guard was also tested on consecutive calls. |
    | 194 | Replayed ordinal GLMM likelihood paths returned values or warned about unavailable fits. |
    | 195 | ZIP reported classed warnings for unavailable estimates, Wald results, and Bayesian-bootstrap p-values in the selected cases. |
    | 196 | Replayed incidence GEE estimates and Bayesian-bootstrap p-values were finite. The earlier pima studentized replay also covered the warned-NA case. |
    | 197 | The paired-sign estimate and Bayesian-bootstrap p-value now warn when there is no usable observed estimate. |
    | 198 | Selected stratified Cox gradient and Wald intervals were finite. A failed fit now also explains its missing estimate, including repeated estimate-only calls. |
    | 199 | Replayed zero-one-inflated beta Wald paths were finite. Some adjusted fits needed the previous QR entry point. |
    | 200 | The previous QR entry point reproduced a separated pairs-only abalone fit with treatment estimate −98.20 and Wald interval [−126.34, −70.07]. The grouped-binomial information had reciprocal condition number about 1.4e−12 after scaling to a correlation matrix. After the usability check the adjusted estimate, Wald results, and score interval return explained NAs. The treatment-only results stay finite. |
    | 201 | An observed-statistic failure now warns before the randomization failure recorder probes the fit with warnings muffled. |
    | 202 | The archived hurdle negative-binomial regressions include finite intervals rejected by the truth filter. Selected compatibility replays returned finite intervals or reported nonconvergence with a classed warning. Verify the interval anomaly rate with the current native fit. |
    | 203 | The eligible fixed-design studentized and symmetric-percentile-t procedures returned finite p-values in the focused replays. Full adjusted coverage still requires the matching QR build. |
    | 204 | The ordinal conditional adjacent-category estimate now warns with its recorded fit failure, including on cache hits. |
    | 205 | Exact-binomial intervals warn when no pairs are discordant and assertions are disabled. The focused exact tests cover no matched pairs, no discordant pairs, and valid results. |

    Refresh both release audit digests before retiring the exemptions. The scratch probes leave the
    canonical results untouched.

<a id="todo-206"></a>

- [ ] TODO-206 (added 2026-12-07, agent; owner ruling DECISION-v1.0.5-TODO-206, option 1; found by the step 4 path-audit compare of the v1.0.5 release-cut regeneration at f4eb9cd2): **Path-audit rows or cells lost in the release grid with no harness gate or classed warning to explain it.**
  - Classes: `SurvivalStratCoxPHRegr`, `OrdinalPairedSignTest`, `SurvivalKMDiff`, `SurvivalRestrictedMeanDiff`. (Corrected 2026-12-07: the 7 `IncidKKModifiedPoisson` gradient / LR / Bartlett / score default rows were listed here too; they are v1.0.5-TODO-19's intended removal, `likelihood_tier = "none"`, and their allowlist row now cites it.) The `SurvivalKMDiff` / `SurvivalRestrictedMeanDiff` randomization CIs (4; 91% NA in the baseline) have no release rows at all; none is on a slow-path list and the harness gates did not change between fe267250 and f4eb9cd2.
  - 9 path-audit cell(s) and 11 default row(s) worse than the baseline, allowlisted in `path_audits_regression_allowlist.csv` (ids `v105cut_unexplained_<class>`) so 1.0.5 can ship; this TODO removes those rows. Worst default rows (not-estimable rate, baseline -> release): `compute_gradient_confidence_interval` 0.000 -> none (n = NA); `compute_gradient_two_sided_pval` 0.000 -> none (n = NA); `compute_lik_ratio_bartlett_two_sided_pval` 0.000 -> none (n = NA); `compute_lik_ratio_confidence_interval` 0.000 -> none (n = NA).
  - Rows: `d = "unexplained"` for these classes in [`v1_0_5_release_cut_path_audit_worsenings.csv`](../audits/v1_0_5_release_cut_path_audit_worsenings.csv).
  - Done when: the cause is found (bisect between fe267250 and f4eb9cd2 on one failing dataset x design) and fixed, or the NA is refused with a classed warning and documented; then drop the allowlist rows.
  - Verified 2026-12-22: KM median and RMST explicitly refuse generic randomization CIs with distinct classed
    scale-mismatch errors. Those reasons are now in the two corresponding archive allowlist entries. The
    abalone / FixedBinaryMatch ordinal paired-sign replay emitted all 12 selected paths with finite results.
    In the diamonds / Bernoulli stratified Cox replay, two subsampling CIs were finite. One NA carried a classed
    warning and the other had an explicit non-estimability reason. The original archive removals still need a
    release-grid comparison.

<a id="todo-226"></a>

- [x] TODO-226 (added 2026-12-03, agent, owner request; implemented 2026-12-03 in fc14c6d9; C++ engine verified on the user's 16:15 EST build): **Randomization CIs under `DesignSeqOneByOneKK21` (and
  `KK21stepwise`) are approximate: the pairs depend on y, so at delta != 0 they depend on the assignment.**
  - KK21's covariate weights regress y on each covariate, and KK21stepwise's also on w. Under the sharp null
    H0: tau = delta with delta != 0, y(0) = y - delta * w, but the design matched on y = y(0) + delta * w, so the realized
    pairs depend on w. The randomization test conditions on the realized pairs (KK14's paired redraw), which is exact
    only when the pairs do not depend on w. So the test is exact for KK21 at delta = 0 (the comment at
    `design_seq_one_by_one_KK21.R:401` is right there) and approximate at delta != 0, and a CI covers the true tau
    exactly only if that test is exact. Bisection and the closed-form shortcut are affected alike. KK14's matching
    ignores y, so it is exact. DECISION-v1.0.5-TODO-53 accepted the approximation for KK21stepwise at the null only.
  - Checked 2026-12-02: same X and seed, different y gives different pairs under KK21 and KK21stepwise, identical under
    KK14.
  - Coverage, installed EDI 1.0.5, `InferenceContinKKOLSOneLik` randomization CI (alpha 0.05, r = 199), y =
    2 x1 + x2 + tau w + N(0, 1) with 2 noise covariates, 400 replicates per cell (Clopper-Pearson half-width about
    0.02): no cell undercovers. Coverage by n and tau:

    | Design | n = 40, tau = 0 / 1 / 3 / 10 | n = 100, tau = 0 / 1 / 3 / 10 |
    |---|---|---|
    | KK14 (exact) | 0.973 / 0.973 / 0.973 / 0.975 | 0.983 / 0.985 / 0.985 / 0.978 |
    | KK21 | 0.955 / 0.963 / 0.970 / 0.968 | 0.975 / 0.958 / 0.968 / 0.978 |
    | KK21stepwise | 0.955 / 0.955 / 0.960 / 0.963 | 0.978 / 0.978 / 0.975 / 0.975 |

    KK14's over-coverage is the known inclusive-tail conservatism at r = 199. KK21 shows no trend with tau, including
    tau = 10 (about 4 SD of y). Script: `kk_rand_ci_coverage.R` (agent scratchpad, not committed).
  - Decided 2026-12-03 (owner): (b), exact per-delta replay as an opt-in; see [DECISION-v1.0.7-TODO-226](COMPLETED_DECISIONS.md#DECISION-v1.0.7-TODO-226).
  - Decided 2026-12-03 (owner): keep the conditional test as the default, do not delete it; see [DECISION-v1.0.7-TODO-226](COMPLETED_DECISIONS.md#DECISION-v1.0.7-TODO-226).
  - Implemented 2026-12-03 (agent, uncommitted; `load_all(compile = FALSE)`):
    - `DesignSeqOneByOneKK21` gains `condition_on_ws_for_rand_tests` (default `TRUE`); KK21stepwise now hands its own
      flag to KK21. The replay moved from KK21stepwise to KK21 as `replay_sequential_draws(r, draw_seeds,
      response_for_w)`: draw j runs under `set.seed(draw_seeds[j])` (the caller's RNG stream is restored), and
      `response_for_w(w)` gives the earlier subjects' responses under the null and the replay's own assignments.
      The draws carry attrs `"m_mat"` and `"draw_seeds"`.
    - Inference (`inference_all_abstract_rand.R`): `generate_permutations()` keeps `draw_seeds`;
      `permutations_for_delta()`, called in `approximate_randomization_distribution_beta_hat_T()` after the shift
      setup, replays the same seeds on `y_delta + delta * w` (via `shift_randomization_responses()`, so log / logit
      transforms follow) for every delta != 0 and caches by delta on the design. `rand_draws_depend_on_delta()`
      turns off the affine shortcut (`supports_additive_delta_shift()`) and the deferred MC draw generation (also in
      `inference_mixin_kk_gee_shared.R`); seeds stay aligned when draws are trimmed, subset or an enumeration copy is
      dropped. A nonzero delta under interval / left censoring stops with a message in this mode.
    - Cost: one replay of the design per draw per delta. In R, about 1-1.3 ms per assignment (KK21, n = 60, r = 99:
      about 3 s per delta, about 70 s per CI of about 20 deltas), almost all interpreter overhead in `assign_wt()`
      (`quantile()` alone 30%; the C++ kernels under 10%).
    - C++ engine (2026-12-03, owner request): new `src/kk21_replay.cpp`, `kk21_replay_draws_cpp()`, runs the draws;
      `replay_step_plan()` (R) precomputes once per position what does not depend on the draw (branch; scaled
      matrices from `compute_all_subject_data()`; KK14's `solve(var(X_prev))` and F cutoff), so the per-draw work is
      the null responses, the existing weight kernels (called directly), the package's distance kernels, the
      bootstrap threshold and `R::rbinom()`, in R's RNG order. The threshold is the type-7 quantile found by Hoare's
      (1961) FIND (quickselect, expected O(B), deterministic middle pivot so no RNG is consumed), with R's exact
      interpolation expression. `replay_sequential_draws_r()` stays as the R reference (option
      `EDI.kk21_replay_engine = "r"`). Bit-identical draws and pairs to the R reference: 1,584 draws (KK21 and
      KK21stepwise, n = 60 / 100, 4 datasets, under a delta null) plus 18 configurations (continuous, incidence,
      count, proportion, survival; null responses; the KK14 burn-in branch with p = 10; negbin and beta kernels
      without speedups). A first version differed in 1 of 4 checks from last-bit arithmetic; fixed by summing the
      weights in long double as R's `sum()` does, calling the package's distance kernel instead of a copy, and
      keeping each product rounded (no fused multiply-add) in the quantile and proportion transforms. Speed at
      r = 99: 20-37x faster, about 30-50 us per assignment (vs about 1,000-1,300 us), most of it the weight fits.
      Verified by compiling only the new file (`Rcpp::sourceCpp`, linked against the existing `EDI.so`) under
      `load_all(compile = FALSE)`; the package needs a rebuild before the default engine works from source.
    - Also fixed in the R replay: it started each draw with an all-NA `m`, so KK14's match id `max(m) + 1` was NA on the
      burn-in branch (reached when matching starts before 2 (p + 2) responses exist, e.g. many covariates). It now
      starts empty, as a live trial does.
    - Docs: KK21 class Details ("Randomization draws") and argument; KK21stepwise `FALSE` bullet. NEWS: New features
      (KK21 argument), Changes that alter results (KK21stepwise `FALSE` at delta != 0).
    - Tests: `test-kk21-stepwise-replay-randomization-uses-replay-pairs.R` (7 tests: pairs and seeds per draw; the
      default draws keep the shortcut; replays reproducible from seeds and RNG-neutral; draws at delta = 1 equal the
      direct replay on the null responses; both worker paths agree; C++ engine identical to the R reference, also on
      the KK14 branch and for incidence / count / survival); permutation, replay and reused-worker files pass.
    - Replay plan cached across deltas (2026-12-03): `cached_replay_step_plan()` keys the plan on everything it depends
      on (n, X, response presence, lambda, burn-in settings) and keeps it in an environment created at construction,
      which every `duplicate()` shares (shallow clone), so a CI search builds it once (KK21, n = 100: 0.27 s -> 0.07 s
      per delta). Draws unchanged.
    - Runtime with the C++ engine (one trial, r = 199, KK OLS one-lik, machine partly loaded): p-value at delta = 1
      0.7-1.5 s exact vs 0.25-0.45 s conditional; CI 11-20 s exact vs 0.5-1.3 s conditional (the conditional CI uses
      the affine shortcut; the exact CI replays the design for each of about 20 deltas).
    - Coverage study (InferenceContinKKOLSOneLik randomization test at delta = tau, alpha = 0.05, r = 199; y = 2 x1 +
      x2 + tau w + N(0, 1), 2 noise covariates; exact and conditional p-value on the same data in every trial):
      - First run, 400 trials per cell, n in {40, 100}, tau in {0, 1, 3, 10}: exact 0.927-0.973, conditional
        0.948-0.985. Pooled over the 16 cells the two are indistinguishable (0.956 vs 0.959, McNemar p = 0.31). KK21 at
        n = 100 looked low (0.927-0.943 over its 4 cells, McNemar vs conditional p = 1e-4).
      - That cell was chosen for looking low, so it was re-tested on fresh seeds: 2,000 trials each, exact 0.950
        (tau = 0) and 0.943 (tau = 10, one-sided p = 0.075); KK21stepwise control 0.956. Live-vs-replay faithfulness
        checks (600 live trials vs 600 replay draws, fixed X and y0; 6 datasets at delta = 0, 5 at delta = 10) found the
        same pair counts and statistic distributions, no NA draws and sizes averaging 0.059 and 0.053.
      - Pre-specified decisive test, fresh seeds, KK21 n = 100, 4,000 trials at each of tau = 3 and 10: exact 0.952
        and 0.950, pooled 0.951 [0.946, 0.956], one-sided p (coverage < 0.95) = 0.67; exact p-values uniform (KS p =
        0.41, 0.37), rejection at 0.05 of 4.8% and 5.0%. Conditional 0.957 and 0.968. Conclusion: exact replay is valid;
        the first run's low KK21 cells were chance plus selection. The conditional test is conservative here, not
        anticonservative, so its approximation did not cost coverage in any setting studied.
      - Scripts (agent scratchpad, not committed): `kk_exact_replay_coverage.R`, `..._cpp.R`, `..._confirm.R`,
        `..._decisive.R`, `faithful_multi.R`, `faithful_delta.R`, `paired_tests.R`.

<a id="todo-227"></a>

- [x] TODO-227 (added 2026-12-03, agent; found by the new `poisson_regression` fuzz harness of the native C++ suite,
  v1.0.7-TODO-12 target C, written to check whether v1.0.7-TODO-214's gap is in other kernels): **The Poisson kernel
  reports `converged = true` with an infinite coefficient when the warm start is infinite and every weight is 0.**
  - Input: n = 1, p = 1, X = 1, y = 0, weight 0, warm start `inf`, `newton_raphson`, smart cold start off. Result:
    `b = inf`, `converged = true`, `num_iter = 0`, gradient norm 0. Crash input, base64: `M3kxiQcAAE9MRFBXRAA=`
    (replay: `cpp_tests/README.md`, Fuzzing).
  - Cause: with every weight 0, the objective and its gradient are 0 everywhere, even at `inf`. The
    `newton_raphson` path calls the shared `optimize_fixed_likelihood()` (`R/EDI/src/_helper_functions_core.h`),
    which sees a zero gradient at the start and reports converged at iteration 0. v1.0.7-TODO-207's start check tests
    the value and gradient (finite here), not the parameters. So the gap is in the shared optimizers, not only in
    this kernel: any kernel that hands them a non-finite warm start with a flat objective can hit it.
  - The other two new checks: `probit_regression` fuzzed clean for 60 s (122k runs). Poisson's own IRLS path was not
    seen failing.
  - Reachability: an all-zero weight vector plus an infinite warm start. Not checked whether the R front ends or the
    Python binding allow either.
  - Fix (proposed):
    - In the shared optimizers (`optimize_likelihood_newton()`, `optimize_likelihood_lbfgs()` and the wrappers),
      never report `converged` unless the returned parameters are finite, and fail at once on a non-finite start.
      That covers every kernel built on them.
    - Optionally also give `fast_poisson_internal()` the input guard of v1.0.7-TODO-214 (non-finite X or warm start
      returns the unavailable result).
    - The header is included by most kernels, so this needs the owner's rebuild (G1).
  - Until fixed, the `sanitize` job of `.github/workflows/cpp-tests.yml` and the nightly `fuzz (poisson_regression)`
    job are expected to find it again. The crash input is not in the committed corpus yet, so the replay passes.
  - Done when: a `cpp_tests/` regression case covers it (in `cpp_tests/optimizer/` for the shared rule), the crash
    input is committed to `cpp_tests/fuzz/corpus/poisson_regression/` and replays clean, and a 60 s fuzz run of every
    harness is clean.
  - Done 2026-12-03 (agent, owner request):
    - Shared optimizers (`R/EDI/src/_helper_functions_core.h`): `optimize_likelihood_lbfgs()` and
      `optimize_likelihood_newton()` fail at once on a non-finite start point, before any evaluation (not converged,
      not capped, `niter = 0`, value NaN). The Newton body moved unchanged to `optimize_likelihood_newton_impl()`;
      the wrapper also never reports converged or capped when the run ends at a non-finite point (a step that
      overflowed). Every wrapper and kernel built on them inherits this. Finite runs are unchanged.
    - Poisson kernel: the same input also failed through Poisson's own IRLS loop (`irls`), which calls none of the
      shared optimizers (second crash input, base64 `M3kxiQcAM3kxdBsbRAA=`). So `fast_poisson_internal()` got the
      v1.0.7-TODO-214 input guard (non-finite X or warm start returns the unavailable result), and its IRLS path never
      reports converged or capped with non-finite coefficients.
    - Regression: two cases in `cpp_tests/optimizer/`. A non-finite start on a flat objective under Newton, L-BFGS,
      Newton-then-L-BFGS, `optimize_likelihood` (both algorithms) and the fixed-parameter wrapper; and a Newton step
      that overflows to +Inf (checked on the pre-fix header: it reported converged with x = inf). Both crash inputs are
      committed to `corpus/poisson_regression/` and replay clean.
    - Results: all 24 CTest cases pass with gcc and under ASan/UBSan. 60 s fuzz runs of all four harnesses were clean
      (coxph 80k, logistic 120k, probit 162k, poisson 119k runs).
    - Needs the owner's rebuild (G1): the header is included by most kernels.

<a id="todo-228"></a>

- [x] TODO-228 (added 2026-12-03, agent; found while verifying v1.0.7-TODO-4): **`InferenceIncidLogBinomial`'s
  boundary-MLE Wald warning no longer fires only once per object.**
  `R/dev_tests/testthat_bulk/test-log-binomial-wald-na-at-boundary-mle.R` fails 1 of 45 expectations, at L67
  (`expect_false("edi_wald_mle_boundary_unavailable" %in% got$classes)`). After the first
  `compute_asymp_two_sided_pval()` has warned, each later Wald entry point (`compute_asymp_two_sided_pval()`,
  `compute_asymp_confidence_interval()`, `compute_wald_two_sided_pval(delta = 0.1)`,
  `compute_wald_confidence_interval(alpha = 0.1)`) warns `edi_wald_mle_boundary_unavailable` again. The values are
  still NA as intended. It fails on the installed 20:03 build and under `load_all(compile = FALSE)` with the
  log-binomial kernel unchanged, so it comes from a recent R change, not from v1.0.7-TODO-4. Likely suspects are
  the uncommitted Wald / refusal edits in the working tree (`inference_incid_wald.R`, the 2026-12-03
  static-refusal ruling). Note that the test's first call is wrapped in `tryCatch(..., warning class = function(w) w)`,
  which unwinds at the signal, so a "warned" flag set after `warning()` returns is never stored.
  - Fix: set the once-per-object flag before signalling (or check how the refusal-path rework records it), then
    rerun the test.
  - Done when: the test passes 45/45.

  - Verified 2026-12-06. [DECISION-v1.0.7-TODO-234](COMPLETED_DECISIONS.md#DECISION-v1.0.7-TODO-234)
    explicitly covers log-binomial Wald refusal, so the specific warning is once per public
    call. Updated the stale once-per-object expectation. The test also exposed a unified
    memo entry created under resampling that suppressed the next public warning. The unified
    memo now keys on the active resampling operation. All 45 assertions passed. The separate
    once-per-fit boundary diagnostic suite still has four failures, reproduced with the old memo key.

<a id="todo-229"></a>

- [x] TODO-229 (added 2026-12-06, Claude, owner request): **KK21 exact-replay draws do not reproduce the observed
  pairs, though at no effect they should.**
  - Finding (2026-12-06, while ruling DECISION-v1.1.0-TODO-300e): on `DesignSeqOneByOneKK21` with
    `condition_on_ws_for_rand_tests = FALSE`, `generate_permutations(20)` gave replays whose pairing (`m_mat`, matched
    ids canonicalized by first appearance, reservoir = 0) equalled the observed pairing in only 15%, 20% and 55% of
    draws (3 seeds, n = 50, continuous y = 0.5 x1 + noise, covariates x1, x2, `InferenceContinOLS`). KK21stepwise:
    5-20%, expected since its weights regress on w.
  - Why it matters: KK21's roxygen (`design_seq_one_by_one_KK21.R` ~L88-100, ~L459-466) says its marginal weights do
    not involve w, so with y fixed the pairs do not depend on the assignment; that is the argument that the default
    paired redraw (`condition_on_ws_for_rand_tests = TRUE`) is exact for the test of no effect. If replays at
    delta = 0 form different pairs, either (a) something other than w changes the matching between replays (replay
    seeds, a random threshold or tie-break, the KK14 fallback window, the lambda-quantile branch in
    `src/kk21_replay.cpp`), which leaves that argument intact, or (b) the pairs do depend on w, and the "exact at no
    effect" claim is wrong. Also check that the comparison itself is right (how `m` is stored on the design vs in
    `m_mat`, NA vs 0 for the reservoir, renumbering).
  - Do: reproduce on fixed seeds; replay with the observed assignment path (w forced to w_obs) and check the pairs
    match exactly (if not, the replay is not a faithful re-run); then replay with w changed at one step and trace
    which input to the matching moved. Report which of (a) / (b) holds; fix the code or the roxygen accordingly.
  - Related: v1.0.7-TODO-226 (replay rework), DECISION-v1.1.0-TODO-300e (score statistic refused on replay designs;
    revisit if (a) holds and replays turn out to reproduce the pairs once the extra randomness is understood).
  - Test: replays at delta = 0 with the observed path reproduce the observed pairing; and, per the outcome, either
    every replay at delta = 0 reproduces it (b ruled out) or the documented claim is corrected.
  - Done 2026-12-07 (agent, uncommitted): (a) holds, (b) is ruled out. Reproduced (n = 50, 3 seeds, R replay
    engine): 1-8 of 20 replays matched the observed pairing (responses after each subject or all at the end), and
    `num_boot = 5000` raised it to 5-17 of 20. The only random input to KK21's matching is the bootstrapped cutoff
    (`compute_bootstrapped_weighted_sqd_distances_cpp()`, `num_boot` random pairs), redrawn by every replay. With it
    replaced by a deterministic rule (every pairwise distance) in the trial and the replays, every replay reproduced
    the observed pairs (20/20, all seeds, both response timings) although all its assignments differed. The roxygen
    claim stands; `?DesignSeqOneByOneKK21` and the `draw_ws_raw()` comment now say why replays form other pairs.
    Test `testthat_bulk/test-kk21-replay-pairs-depend-only-on-responses-and-cutoff.R` (67 pass). KK21stepwise
    (weights regress on w) is unchanged and still documented as w-dependent.
  - Decided 2026-12-10 (owner): ungate KK21 replay for every class at delta = 0 (KK21stepwise still refuses); see [DECISION-v1.0.7-TODO-229](COMPLETED_DECISIONS.md#DECISION-v1.0.7-TODO-229).
  - Follow-up done 2026-12-10 (owner code change in `rand_score_draw_matrix()`, agent review, tests and docs; uncommitted):
    on `DesignSeqOneByOneKK21` replay the score statistic runs at delta = 0 for every class with the observed pairs
    (replay `w_mat` used, `m_mat` ignored); delta != 0 and the score CI refuse with
    `rand_score_replay_requires_delta_zero`; KK21stepwise replay still refuses. Tests: the ten
    `test-randomization-score-statistic-*.R` files (shared helper `helper-randomization-score-kk21-replay.R`) and
    `test-ordinal-kk-clmm-score-randomization-replayed-pairs.R` (renamed from `...-refuses-replayed-pairs.R`);
    shared-plumbing adds a hand p-value with the observed pairs (KK OLS, KK CLMM), a pairs-independent-of-coins check
    (trial and replays: same cutoff draws, flipped or arbitrary coins, identical pairs) and a KK21-replay null-size
    simulation (300 reps, n = 50, r = 199, y = 0.7 x1 + noise: rejection at 0.05 was 0.067 for
    `InferenceContinKKOLSOneLik` and 0.053 for `InferenceContinOLS`, MC SE 0.013; at 0.10, 0.087 and 0.120). Roxygen updated (Rd not regenerated).

<a id="todo-230"></a>

- [ ] TODO-230 (added 2026-12-07, agent, owner request; found by nightly run 47810153627, the first after the v1.0.5 release-cut digest at 0c7cb355): **Silent NAs the comprehensive NA gate sees once the digest records warning status, in 21 classes no TODO covers.** Numbered 230 because dev-1.0.6's `release_v1_0_7.md` already runs to TODO-229.
  - The release-cut regeneration (f4eb9cd2) rewrote `R/dev_tests/comprehensive_suite_na_audit.csv` with the "; warnings=" suffix, so 591,100 NA results that were "warning status unknown" (hard_later) are now classified: 338,838 silent, 2,021,606 warned. The nightly `silent_na_output` hard gate then failed on 478 class x function rows in 38 classes. 17 of those classes are v1.0.7-TODO-189 to -205 (worse than the 1.0.5 baseline, DECISION-v1.0.5-TODO-206 option 1); this TODO is the other 21, whose silent NAs are not worse than the baseline: `ContinKKGLMM`, `ContinKKRobustRegrOneLik`, `ContinLin`, `CountHurdlePoisson`, `CountKKGLMM`, `CountNegBin`, `CountPoisson`, `CountRobustPoisson`, `CountZeroInflatedNegBin`, `IncidKKCondLogitOneLik`, `OrdinalKKCLMM`, `OrdinalKKCLMMCauchit`, `OrdinalKKCLMMCloglog`, `OrdinalKKCLMMProbit`, `PropBetaRegr`, `PropKKQuantileRegrOneLik`, `SurvivalDepCensTransformRegr`, `SurvivalGLMMWeibullFrailtyLoggammaIVWC`, `SurvivalGLMMWeibullFrailtyLoggammaOneLik`, `SurvivalKKStratCoxPHOneLik`, `SurvivalWeibullRegr`.
  - Largest (silent NA results): `CountZeroInflatedNegBin` 15,346, `CountHurdlePoisson` 2,519, `OrdinalKKCLMMCauchit` 1,423, `ContinKKRobustRegrOneLik` 684, `OrdinalKKCLMM` 568, `CountNegBin` 469; 22,230 in all.
  - Allowlisted per class (`kind = "todo"`, `scope = "comprehensive"`, only the flagged functions) at the top of `R/dev_tests/na_audit_allowlist.csv`, above the generic BCa "intentional" rows so the 10 BCa groups that also returned NA silently are covered. The TODO-189 to -205 classes got rows citing their own TODO there too.
  - Done when: each class either returns a finite result or warns with a classed warning (`edi_procedure_na_warning` or a specific one) and records a reason; then drop its allowlist row. Per class, the gate artifact `comprehensive_suite_quality_gates.csv` (nightly run 47810153627) lists the functions and designs.
  - Worked 2026-12-07 (agent, uncommitted; dev-1.0.6 tree, `load_all(compile = FALSE)`). Probe of the 21 classes on the
    release grid's diamonds and abalone data (the harness's `_dataset_load.R`), their designs, `~.` and `~1`, with
    estimate, default / Wald / score / LR / gradient CIs, score p-value and bootstrap, Bayesian-bootstrap and
    studentized randomization-bootstrap p-values (B = 49; bootstraps skipped for the KK CLMM classes, see
    v1.0.7-TODO-232): every NA warned except three sources, now fixed:
    - `InferenceContinKKGLMM`: a failed fit (`kk_glmm_fit_failed`) cached the NA estimate silently, and every procedure
      built on it followed. Now `edi_cache_nonestimable_estimate_and_warn()` plus the cache-hit re-warn in
      `compute_estimate()`.
    - `compute_pval(procedure = edi_rand_bootstrap())` (all classes): its two early NA returns (fit non-estimable;
      observed statistic not finite) now warn (seen on `InferenceCountHurdlePoisson`, abalone).
    - `finalize_inverted_ci()` (all classes): an inverted score / LR / gradient interval with no usable Wald fallback
      recorded its reason but did not warn (seen on `InferenceSurvivalKKStratCoxPHOneLik`, abalone `~.`); it now warns
      (`edi_procedure_na_warning`).
    Test `testthat_bulk/test-silent-na-kk-glmm-and-rand-bootstrap-nonestimable-warn.R`; the randomization-bootstrap (19
    files) and CI-inversion (30 files) tests show no new failures (six inversion files fail identically without the
    change). The other 18 classes explained every NA, and their errors are clear refusals of unsupported procedures.
    Left: the grid rerun on this tree; drop each class's allowlist row once its rows show no silent NA (the release
    grid's largest counts, e.g. ZINB bootstrap p-values, were not reproduced here at B = 49).
  - Local verification 2026-12-13 used the installed EDI v1.0.6 DLL from 00:18 and isolated output directories.
    The focused silent-NA test passed 11 assertions, the ordinal KK CLMM warning test passed 20, and the NA-gate
    smoke test passed. Targeted comprehensive runs used the design, dataset and replicate examples from the
    historical NA digest, without narrowing the resampling variants.
    - The historical frailty loggamma IVWC asymptotic p-value on diamonds, FixedBinaryMatch, beta 0.5, rep 33
      now reports `edi_wald_unavailable_warning` with reason `estimate_unavailable`. Its CI warns too.
    - The KK stratified Cox score, LR and gradient CIs on abalone, FixedBinaryMatch, beta 0.5, rep 24 now have
      the declared reason `kk_strat_cox_combined_variance_unusable`. The ZINB Wald examples on abalone and
      diamonds are finite or have a declared estimation failure.
    - All 16 targeted runs across eight classes completed. The NA gate classified 444 rows with zero silent
      or unknown-warning NAs, seven warned NAs, 41 declared non-estimable results and 12 explicit refusals
      of unsupported ZINB BCa procedures. The ZINB Bayesian-bootstrap replay alone covered 80 rows at
      B = 151, including the historical abalone, Bernoulli, rep 22 example. The continuous linear interval
      replay on ionosphere, Bernoulli, beta 0, rep 11 warned with `edi_procedure_na_warning` for all five
      previously silent interval methods.
    - Keep the comprehensive exemptions until the release grid is rerun and its NA digest regenerated. The
      historical digest still supplies the gate's counts, including the one silent frailty loggamma IVWC row.
  - Focused warning fixtures passed again on 2026-12-22 for repeat NA estimates, randomization and bootstrap
    p-values and intervals, and Bayesian BCa intervals. A fresh release-grid digest is still needed before removing
    the 21 class exemptions.

<a id="todo-231"></a>

- [ ] TODO-231 (added 2026-12-07, agent; owner ruling on v1.0.5-TODO-26, 2026-12-07; numbered 231-233 because dev-1.0.6's file runs to TODO-229 and main has TODO-230; first found by the release-cut step 8 check of v1.0.5-TODO-26 at f4eb9cd2, 50-rep regeneration, EDI.so 520e7745): **`InferenceSurvivalKKWeibullMarginal` `~.` still gives outlying estimates on diamonds / FixedBinaryMatch.**
  - At beta 0: jackknife estimates 40.2, -20.2, -10.8 and full-sample estimates 23.7, 22.1; class `~.` RMSE 1.87 / 2.71 against 0.078 on `~1`. v1.0.5-TODO-26's target slice (diamonds / KK21stepwise) is clean (max error 0.150), so the remaining outliers sit on the matched-pair design. Not in the audit baseline or any other TODO.
  - Done when: the cause is found (one failing rep on diamonds / FixedBinaryMatch `~.`) and the fit either converges to a sane value or is refused with a classed warning.
  - Not reproduced 2026-12-07 (agent; dev-1.0.6 merged tree, `load_all(compile = FALSE)`): diamonds (the harness's
    `_dataset_load.R`, n = 148, 24 columns), FixedBinaryMatch, beta 0, the harness's survival DGP (15% random censoring
    plus everything above the 95th percentile, censored at a uniform fraction; lognormal noise SD 0.25): 60 reps, every
    estimate finite, `~.` RMSE 0.068 (max |estimate| 0.20), `~1` RMSE 0.093; no warning. The release cut ran main's
    code at f4eb9cd2; dev-1.0.6 has since changed the shared column reductions (v1.0.7-TODO-52 / -253 scale-invariant
    rank checks), a plausible but unconfirmed cause. Left: confirm on the release grid's diamonds / FixedBinaryMatch
    `~.` cells after a rerun on this tree, then close.
  - Replay 2026-12-22: in the local diamonds / FixedBinaryMatch null archive, jackknife estimates for
    reps 17 and 24 were -38.015 and 4.152. Rep 17 now returns a classed NA and rep 24 gives -0.0157
    (full-sample estimate 0.00998). The original release-cut outliers and their cause remain unverified.
  - 2026-12-23: the local historical diamonds slice has 99 finite estimates. The two jackknife rows above
    are its only estimates with magnitude above 0.142. Replayed both. Rep 17 signals
    `edi_covariate_dropped_warning` for `z` and `edi_procedure_na_warning` for the jackknife estimate, while rep 24
    again gives -0.0157. This verifies the current refusal on the local outlier. The five release-cut outliers
    quoted above come from a different archive and are still unmatched.

<a id="todo-232"></a>

- [x] TODO-232 (added 2026-12-07, agent; owner ruling on v1.0.5-TODO-31, 2026-12-07; first found by the release-cut step 8 check of v1.0.5-TODO-31 at f4eb9cd2, 50-rep regeneration, EDI.so 520e7745): **Ordinal KK CLMM: Bayesian-bootstrap rows mostly time out or are missing; silent NA estimates on Cauchit.**
  - Cloglog: ten Bayesian-bootstrap procedures, 7,673 rows, only 3,516 usable (3,368 timeouts at 120 s); 1,587 of 2,600 estimable contexts have no row at all (attempt coverage 0.00-0.72).
  - Cauchit: 0 of 8,633 Bayesian-bootstrap rows usable; `compute_estimate` NA with no warning on up to 238 of 400 rows per label.
  - Related: v1.0.7-TODO-183 (".staticInstance" errors, 0% CIs). Upstream clmm report: owner action.
  - Done when: the Bayesian bootstrap finishes within the per-call limit (or is refused for these links with a classed warning) and the Cauchit estimate NAs carry a reason or are fixed.

  - Silent NAs fixed 2026-12-07 (agent, uncommitted): every non-estimable path in `inference_ordinal_KK_clmm_abstract.R`
    cached its reason with `cache_nonestimable_estimate()` alone. They now use `edi_cache_nonestimable_estimate_and_warn()`,
    and `compute_estimate()` re-warns a cached non-estimable NA (DECISION-v1.0.7-TODO-234 (a)), so all four links' NA
    estimates carry `edi_nonestimable_estimate_warning` on every call. Test
    `testthat_bulk/test-ordinal-kk-clmm-nonestimable-estimate-warns-on-every-call.R` (20 pass); the KK CLMM test files
    pass except `test-calibration-kk-clmm-score-randomization-procedure.R` (2 failures, identical on the unchanged file).
  - Initial bootstrap diagnosis, 2026-12-07: weighted refits went through `ordinal`'s CLMM in R. Cauchit took 0.46 s
    per replicate with non-finite results and Cloglog took 0.15 s (n = 100).
  - Any native Bayesian-bootstrap implementation uses the pair-level integrated objective in
    [v1.1.0 TODO-309](release_v1_1_0.md#todo-309).
  - Owner ruling implemented 2026-12-22 ([DECISION-v1.0.7-TODO-232](COMPLETED_DECISIONS.md#DECISION-v1.0.7-TODO-232)):
    Cauchit and Cloglog no longer advertise Bayesian bootstrap and reject calls with
    `edi_unsupported_procedure_error`. The refusal gives alternatives and regression tests cover both public
    inference verbs, the unaffected logit and probit links, and classed estimate warnings. Native weighted refits
    are available for the qualification work in [v1.2.0 TODO-295](release_v1_2_0.md#todo-295).

<a id="todo-233"></a>

- [x] TODO-233 (added 2026-12-07, agent; owner ruling on v1.0.5-TODO-119, 2026-12-07; first found by the release-cut step 8 check of v1.0.5-TODO-119 at f4eb9cd2, 50-rep regeneration, EDI.so 520e7745): **ZIP and HurdlePoisson `~1` randomization CI excludes the point estimate on abalone.**
  - `compute_rand_confidence_interval` excludes the estimate in 332 of 1,817 (ZIP) and 208 of 1,502 (HurdlePoisson) abalone rows; the lower bound sits at the -8 search limit. Every other class contains the estimate in at least 0.98 of rows.
  - Done when: the CI search brackets the estimate (wider or adaptive bracket, or a refusal when the test cannot reject at the limit), checked on the abalone `~1` cells.
  - Cause found 2026-12-07 (agent; dev-1.0.6 tree, `load_all(compile = FALSE)`): not the search limit. The harness's
    abalone count response is 0 or 1 only (130 zeros, 18 ones), where the zero-inflated Poisson is not identified (only
    P(y = 1) is; the inflation probability and the rate trade off), so the ZIP `~1` estimate is arbitrary (-0.75 to 0.53
    over 12 seeds, no warning) and its randomization CI is not centred on it (estimate above the upper bound in 3 of 12).
    HurdlePoisson already refuses these data (NA, `edi_hurdle_count_mle_not_finite_warning`, v1.0.6-TODO-140).
  - Owner ruling implemented 2026-12-22 ([DECISION-v1.0.7-TODO-233](COMPLETED_DECISIONS.md#DECISION-v1.0.7-TODO-233)):
    ZIP now returns a classed non-estimability warning when the observed counts are all 0 or 1. The estimate,
    weighted refit and randomization fit paths share the data check. ZIP and HurdlePoisson return a classed NA
    interval when those fits cannot support inversion. Regression tests covered the refusal and a finite ZIP
    fit on data with higher counts. On a binary-count abalone replay, both models refused the estimate and CI
    for both formulas with their respective classed reasons.

<a id="todo-258"></a>

- [x] TODO-258 (added 2026-12-07, agent; found by the v1.0.7-TODO-41 strong-effect triage): **`InferenceCountKKCondPoissonOneLik`
  randomization draws diverge, so the test loses its power on a strong effect.** Data-shape cell
  `data_shape__seq_kk21__count__fixed__equal__none__yes__strong` (KK21, n = 40: 15 pairs, 10 in the reservoir; mean
  count 8.2 treated vs 1.4 control): observed estimate 1.706, randomization p 0.072 at r = 999 (0.059 at r = 101). The
  999 draws of the statistic range from -664 to 3.3e6, with 2.5% / 97.5% quantiles -22.5 / 3.0 and none NA: many
  permuted fits stop far from any finite MLE, and those diverged values fill both tails, so 7.6% of draws exceed the
  observed |estimate|. With 15 pairs to flip, a bounded statistic would give a p-value near 2^-15.
  - Investigate first: which permuted draws diverge (the pairs-only conditional fit with an arm whose pair
    differences are all zero, the reservoir part, or their IVW combination); whether the fit reports
    `converged = TRUE` there; whether other KK conditional classes (`InferenceIncidKKCondLogitOneLik`, ...) do the same.
  - Fix (candidates): treat a diverged or non-converged draw as non-estimable (as the class does for the observed
    fit), use a bounded statistic for the randomization test (e.g. the score), or cap the fit.
  - Done when: the cell's randomization p-value is below 0.05 with no diverged draw, and the data-shape matrix's
    known-issue row citing this TODO is removed.
  - Verified on the current R sources and existing native build. With the estimate statistic, the fixture
    reproduced p = 0.064 on 999 draws. Extreme coefficients came from nonconverged joint Newton fits started
    from the observed-data fit. A cold retry of the same likelihood recovered all 333 failed warm attempts
    after the fix. The class also rebuilds treated-minus-control covariate differences for each assignment.
    All 999 estimates were finite (range -1.265 to 1.697), and p = 0.002. On the 12 most extreme failed warm
    attempts, the accepted cold fits matched an independently optimized R likelihood to 1e-6 in their
    parameters. The focused 101-draw regression matches assignment-by-assignment cold fits. Removed the
    known-issue row.

<a id="todo-259"></a>

- [x] TODO-259 (added 2026-12-12, agent; found by the post-1.0.5 audit of `new_feature_plans/v1_0_5/calibration_gates.md`, "Later" list): **Calibration study: automatic GitHub issue per failing cell, build it or drop it.**
  - Resolved 2026-12-12: drop per-cell issue automation and keep the existing gate verdict and campaign report.
    See [DECISION-v1.0.7-TODO-259](COMPLETED_DECISIONS.md#DECISION-v1.0.7-TODO-259).

<a id="todo-260"></a>

- [x] TODO-260 (added 2026-12-12, agent; found by the post-1.0.5 audit of `new_feature_plans/v1_0_5/inference_validity_user_visibility.md`, section 2): **Verify the two `REFERENCES.md` entries written from memory.**
  - Koenker1994 (Prague symposium, pages 349-359) and BaiRomanoShaikh2021 (JASA 117(540), 1726-1737) were written from memory for the "Small-sample behaviour" Rd sections (86 `Inference*.Rd` files). Both ship in 1.0.5 and nothing records that anyone checked them.
  - Verified 2026-12-12. [Koenker's chapter](https://link.springer.com/chapter/10.1007/978-3-642-57984-4_29)
    confirms the author, year and pages 349–359. Updated the proceedings subtitle in REFERENCES.md and the
    four help pages that reproduce the entry. [Bai, Romano and Shaikh's published article](https://home.uchicago.edu/amshaikh/webfiles/pairs.pdf)
    confirms the title, JASA 117(540), pp. 1726–1737, publication online in 2021 and issue year 2022.

<a id="todo-261"></a>

- [x] TODO-261 (added 2026-12-12, agent, owner request; from the "Deviations" list of `new_feature_plans/v1_0_5/inference_convergence_rate_registry.md` line 202): **Convergence-rate registry: encode the lattice effect for discrete-outcome Wald tests.**
  - The registry (`inference_convergence_expectation()`, `R/EDI/R/inference_procedure_regime.R`) does not encode the O(n^-1/2) pointwise Wald coverage error that binomial-type discrete outcomes have (the lattice effect). The plan's author left it out because they were not sure enough of the citation. It is a candidate refinement of the incidence, count and ordinal Wald defaults.
  - Related: v1.0.7-TODO-260 (the same kind of citation check; do both together).
  - Done when: a citation is found and verified for the lattice-effect rate; the registry gives the incidence, count and ordinal Wald defaults a lattice-aware order with that citation; the calibration gate and the "Small-sample behaviour" Rd text follow it; or the owner declines it and records the ruling in `COMPLETED_DECISIONS.md`.
  - Resolved 2026-12-12: evidence supports an oscillatory coverage term for specific lattice statistics.
    Retain the current registry and gate defaults across incidence, count and ordinal classes.
    See [DECISION-v1.0.7-TODO-261](COMPLETED_DECISIONS.md#DECISION-v1.0.7-TODO-261).

### Compiled-code audit detector findings, run 46159677888, 2026-12-14

Owner review of the compiled-code audit's Stage 1-2 output (plan `new_feature_plans/v1_0_6/audit_jobs_framework.md` TODO-14), 2026-12-14: one TODO per kept detector finding; the rest are in `audits/DISMISSED_DECISIONS.md`. Each TODO cites its decision id as of that run and the id the next run gives it (the unit-naming fix renamed several units), so the audit's decisions issue counts it as cited. Shares are of EDI.so samples in that run's profile.

<a id="todo-262"></a>

- [x] TODO-262 (added 2026-12-14, agent, owner request; from the compiled-code audit, run 46159677888): **Probit IRLS: remove the 6 heap allocations inside the loop of `fast_probit_regression_internal`.**
  - Where: `R/EDI/src/fast_probit_regression.cpp:109`, 7.07% of EDI.so samples (the second-hottest EDI function). Detectors: allocation_in_loop malloc x6; also libm (erfc, exp, log1p, log), missed vectorization (6 remarks) and missed inlining (30+).
  - What: Top priority of this batch. Find which Eigen temporaries or vectors are allocated per iteration (the loop disassembly in the audit's work artifact names the call sites) and move them into preallocated workspace, as the robust-regression change in compiled-code PR #59 did.
  - Constraint: results must stay bit-for-bit on the same binary (owner decision D3) and pass the audit's D2 check; time it with the compiled-code audit's Stage 4 bench (`.github/scripts/compiled_code_verify.py`, 20 ABBA blocks, keep only at least 2% faster) or an equivalent before/after measurement.
  - Audit decision: `compiled-code-d7104560b`.
  - Done when: the change is measured faster with identical results and merged, and the next compiled-code run no longer reports the finding it targets; or it is shown not to help and the decision is dismissed with that reason.
  - Local implementation (2026-12-15): a per-file `-O2 -g` object of the current source puts all six `malloc` calls inside the IRLS loop. They are the `eta` vector, the step `delta`, the three LDLT buffers (matrix, transpositions, temporary) and the row buffer of the inlined `score_weighted_crossprod_colwise_assign`. They are real per-iteration allocations, not out-of-line growth paths as in v1.0.7-TODO-264, 265 and 267.
  - The change sizes `eta`, `delta`, the LDLT object and the row buffer once before the loop. It reuses them through `noalias` products, `LDLT::compute` and a local copy of the crossprod helper that takes the row buffer. The arithmetic order is unchanged. The new per-file object has no allocation left in the loop body.
  - A temporary `EDI_CORE_ONLY` harness compared old and new on 445 fixtures, with both portable `-O2` and the owner's native `-O3 -march=native` flags. All result fields matched bit-for-bit in both builds. The fixtures covered 6 sample sizes and 5 widths, weights with zeros, warm starts, absurd warm starts, warm Fisher information, fixed coefficients, iteration caps of 1 to 3, estimate-only fits, separation, a large-offset covariate, collinear and NaN columns, constant outcomes and L-BFGS. The 27 all-fixed fixtures threw the same error in both versions.
  - Five single-core runs of 20 ABBA blocks per workload timed full fits. With native flags, the pooled median speedups at 40×2, 200×5, 1,000×5 and 5,000×10 were 10.18%, 8.59%, 8.01% and 1.42%. The lower ends of the 95% intervals were 9.44%, 6.41%, 6.29% and 0.74%, so the first three workloads meet the 2% rule. With portable `-O2`, the medians were 2.08%, 2.73%, 3.10% and 2.13%, but the lower ends were 1.18%, −0.11%, 1.55% and 0.31%. No `-O2` workload meets the rule, and none is slower. The machine was heavily loaded (load average about 20). The audit's verify job builds with the runner's default flags, so it may not keep this change. Integration and a follow-up compiled-code audit are pending.
  - Decided 2026-12-15 (owner): keep the change on the native-flag evidence; see [DECISION-v1.0.7-TODO-262](COMPLETED_DECISIONS.md#DECISION-v1.0.7-TODO-262).
  - Status 2026-12-18 (agent): the change is committed (by ea8c6292, 2026-12-16). The only audit run since the TODO was
    filed (49467380376) ran on b0c41456, before it. Left: the next compiled-code audit (scheduled for the fourth Saturday,
    2026-12-26, or a `workflow_dispatch` of `audit-compiled-code.yml` on `main`) not reporting this TODO's finding.
  - 2026-12-23 (agent): two audit runs on `main` already cover the change (committed in b7b23eaf, not ea8c6292 as the
    line above says; the kernel is unchanged since): 50483937951 (2026-12-19, e2de5c19) and 51098138414 (2026-12-22,
    95196c7b). Both still count `malloc` x3 in the function (x7 in 49467380376, before the change), and the second lists
    `compiled-code-d7104560b` as open. No per-iteration allocation was found: in the owner's installed unity build the
    `malloc` calls made from EDI.so do not grow over 1 to 6 IRLS iterations (3 workloads), and no call the detector
    counts there (1) or in a local per-file `-O2 -g` build (5; the audit's own 3 sites were not inspected) lies on a
    cycle of the control-flow graph. They are setup and result code inside a backward jump's address range. The next
    audit will very likely report the id again. Left: the ruling below.
  - Decided 2026-12-23 (owner): close on the measured evidence and dismiss `compiled-code-d7104560b`; see
    [DECISION-v1.0.7-TODO-262a](COMPLETED_DECISIONS.md#DECISION-v1.0.7-TODO-262a). Ticked.

<a id="todo-263"></a>

- [x] TODO-263 (added 2026-12-14, agent, owner request; from the compiled-code audit, run 46159677888): **Cox gradient/Hessian: let the per-subject `S1`, `S2` and `sum_x_dk` updates vectorize.**
  - Where: `compute_cox_ll_grad_hess_fast`, `R/EDI/src/fast_coxph_regression.cpp:151`, 6.12% of samples; 19 missed-vectorization remarks.
  - What: The updates `r_x_exp_ptr[q] += wi * xi[q]`, the `S2` inner loop over `q2` and the `sum_x_dk` loop are element-wise over q (no cross-element sum), so vectorizing them leaves every result bit-identical. Likely blocker (read on 2026-12-14, not yet confirmed from the remarks): GCC cannot prove the output pointers and `xi` do not alias, and at -O2 its very-cheap cost model will not add a runtime alias check. Try `__restrict` locals, then check the remarks and timing. The backward running sum `S0` is serial by nature and stays as is (the sibling `compute_cox_neg_ll_only` finding was dismissed for that reason).
  - Constraint: results must stay bit-for-bit on the same binary (owner decision D3) and pass the audit's D2 check; time it with the compiled-code audit's Stage 4 bench (`.github/scripts/compiled_code_verify.py`, 20 ABBA blocks, keep only at least 2% faster) or an equivalent before/after measurement.
  - Audit decision: `compiled-code-d8c56ea6d`, `compiled-code-d664613b8`.
  - Done when: the change is measured faster with identical results and merged, and the next compiled-code run no longer reports the finding it targets; or it is shown not to help and the decision is dismissed with that reason.
  - Local implementation (2026-12-15): GCC 15's portable `-O2` vectorizer dump requires runtime alias checks for all three original loops. `__restrict` locals did not remove those checks. `EDI_SIMD` vectorized all three loops, but several full-fit and narrow-design workloads became slower. Native GCC already vectorizes the original loops with runtime alias checks.
  - The retained implementation uses mapped Eigen array updates for `S1`, the lower triangle of `S2`, and `sum_x_dk` at 16 or more covariates on SSE2 builds without AVX. The wider AVX build and narrow designs use the original updates because forcing mapped updates slowed those cases. The SSE2 harness disassembly shows packed multiply and add instructions at all three updates.
  - In 20 ABBA blocks with the final SSE2 guard, full fits improved 5.68% at 16 covariates (95% interval 2.66% to 7.93%) and 21.46% at 32 (10.67% to 23.48%). The median improvement at 17 covariates was 3.16% (−1.85% to 5.61%). The final portable and native harness builds each matched bit-for-bit on 280 kernel comparisons and 80 optimizer fits, including weights, ties, strata, fixed coefficients and both optimizers.
  - Rebuild follow-up (2026-12-15): the installed DLL matches the checkout's DLL and uses the AVX fallback in the 01:41:49 build (`-O3 -march=native`). All four Cox reference files passed, including the weighted surrogate file after `edi_ave_mean_cpp` became available. Independent Breslow `survival::coxph` comparisons also passed at 16, 17 and 32 covariates for stratified, fixed-coefficient and weighted fits.
  - The local audit's assembly detectors found only context-level libm calls in both AVX clones and the retained portable SSE2 mapped kernel. The portable disassembly contains three packed update loops. The Cox change reached `origin/main` in `239dc517`.
  - Closed 2026-12-15 after [compiled-code audit run 49467380376](https://github.com/kapelner/EDI/actions/runs/49467380376) succeeded on `b0c41456`. The audited hot set included `compute_cox_ll_grad_hess<false>` (6.39% of samples), which retains the original updates because forcing vectorization slowed narrow designs. Its residual audit decision `compiled-code-d91f7d102` is dismissed. The mapped SSE2 specialization did not appear in the audited hot set. Its three vectorized updates and bitwise parity were verified in the standalone harness. The procedures profile shard yielded no samples. The six model shards, including survival, supplied the audit profile.

<a id="todo-264"></a>

- [x] TODO-264 (added 2026-12-14, agent, owner request; from the compiled-code audit, run 46159677888): **Beta regression likelihood: replace the per-observation `Rf_digamma` calls and the allocation in `BetaRegression::operator()`.**
  - Where: `R/EDI/src/fast_beta_regression.cpp:50`, 5.21% of samples. Detectors: r_api_in_loop Rf_digamma x3, allocation_in_loop malloc x1; libm lgamma x2, log x15; missed vectorization (7).
  - What: `Rf_digamma` is a call into R's API on every observation and blocks inlining. Check whether the digamma arguments repeat across observations (e.g. phi-only terms) so they can be computed once per evaluation; otherwise a native digamma must match R's to the bit or the change is out. Move the allocation out of the loop.
  - Constraint: results must stay bit-for-bit on the same binary (owner decision D3) and pass the audit's D2 check; time it with the compiled-code audit's Stage 4 bench (`.github/scripts/compiled_code_verify.py`, 20 ABBA blocks, keep only at least 2% faster) or an equivalent before/after measurement.
  - Audit decision: `compiled-code-d4539cfec`, `compiled-code-d6716b264`.
  - Done when: the change is measured faster with identical results and merged, and the next compiled-code run no longer reports the finding it targets; or it is shown not to help and the decision is dismissed with that reason.
  - Closed 2026-12-14 by dismissal. `fast_digamma` already handles positive beta shapes natively, and `digamma_phi` is evaluated once before the observation loop. The two in-loop `Rf_digamma` call sites in the local `EDI.so` handle zero shapes from underflow. The third is the precision fallback before the loop.
  - Disassembly of the retained `fast_beta_regression.o` reproduces the `malloc` finding. Following branch targets puts the call on the growth path of the post-loop `grad.resize`, outside any cycle in the function. The local `EDI.so` likewise calls Eigen's resize after the observation loop. The audit uses instruction address ranges between backward jumps and their targets, which include this out-of-line growth path. Both decision IDs are recorded in `metadata/audits/DISMISSED_DECISIONS.md`.
  - Re-checked 2026-12-15 (v1.0.7-TODO-276): no candidate change to re-time with varied inputs (dismissed on disassembly); dismissal stands.

<a id="todo-265"></a>

- [x] TODO-265 (added 2026-12-14, agent, owner request; from the compiled-code audit, run 46159677888): **Negative-binomial likelihood: remove the 2 allocations and per-observation `Rf_digamma` calls in `NBLogLik::operator()`.**
  - Where: `R/EDI/src/fast_negbin_regression.cpp:92`, 3.2% of samples. Detectors: allocation_in_loop malloc x2, r_api_in_loop Rf_digamma x2; libm lgamma x2, log x4, exp x2; missed vectorization (13).
  - What: As v1.0.7-TODO-264 for beta regression: hoist digamma terms that depend only on theta out of the observation loop where possible, and preallocate the temporaries.
  - Constraint: results must stay bit-for-bit on the same binary (owner decision D3) and pass the audit's D2 check; time it with the compiled-code audit's Stage 4 bench (`.github/scripts/compiled_code_verify.py`, 20 ABBA blocks, keep only at least 2% faster) or an equivalent before/after measurement.
  - Audit decision: `compiled-code-dbe74f63a`, `compiled-code-de3a75efa`.
  - Done when: the change is measured faster with identical results and merged, and the next compiled-code run no longer reports the finding it targets; or it is shown not to help and the decision is dismissed with that reason.
  - Closed 2026-12-15 by dismissal. The retained per-file object allocates the coefficient copy and linear predictor before the observation loop. The current shared library also materializes the negated gradient product after that loop. Both `Rf_digamma` call sites are fallbacks for nonpositive arguments, in the theta setup and the distinct-count table fill. Positive arguments already use `fast_digamma` in those two places.
  - A temporary `EDI_CORE_ONLY` harness reused Eigen storage for the coefficient copy, predictor and gradient product. It matched bit-for-bit on 72 objective/gradient comparisons and 64 optimizer fits, including weights, fixed dispersion, warm starts and both optimizers. In three single-core runs of 20 ABBA blocks per workload, the pooled median full-fit speedups at 40, 150, 224 and 1,000 rows were 3.01%, −1.77%, 0.76% and 0.84%. The lower ends of the 95% intervals were 0.14%, −5.12%, −1.21% and −2.42%. The 150-row isolated objective was 5.11% faster (95% interval 2.92% to 8.68%), but its full fit did not speed up. No full-fit workload met the 2% threshold, so the kernel change was dropped.
  - Re-timed 2026-12-15 with varied inputs (v1.0.7-TODO-276): dismissal stands.

<a id="todo-266"></a>

- [x] TODO-266 (added 2026-12-14, agent, owner request; from the compiled-code audit, run 46159677888): **Ordinal logit and probit likelihood: fuse the CDF and PDF so `exp` is not computed twice per cutpoint.**
  - Where: `edi_ordinal::FixedOrdinalRegression::operator()`, `R/EDI/src/ordinal_fixed_link_helpers.h:264`, 2.93% of samples; libm exp x10, missed vectorization (8).
  - What: `cdf_and_pdf()` (line 132) fuses only cloglog. For logit it calls `cdf()` (one exp) and then `pdf()`, which calls `cdf()` again (a second exp); probit calls `pnorm_fast` and `dnorm_fast` separately. Compute `f = F * (1 - F)` from the same `F` for logit (bit-identical) and share the Gaussian exponent for probit if the two use the same one. Also: `level_index()` does a linear search over the levels for every observation on every evaluation; map `m_y` to level indices once in the constructor.
  - Constraint: results must stay bit-for-bit on the same binary (owner decision D3) and pass the audit's D2 check; time it with the compiled-code audit's Stage 4 bench (`.github/scripts/compiled_code_verify.py`, 20 ABBA blocks, keep only at least 2% faster) or an equivalent before/after measurement.
  - Audit decision: `compiled-code-d8a386e6c`, `compiled-code-da38c7650`.
  - Done when: the change is measured faster with identical results and merged, and the next compiled-code run no longer reports the finding it targets; or it is shown not to help and the decision is dismissed with that reason.
  - Local implementation (2026-12-15): the header is included by the logit kernel (`fast_ordinal_regression.cpp`), by the probit, cloglog and cauchit kernels through `ordinal_fixed_link_internal.h`, and by `rand_score_ordinal.cpp`, which calls `cdf_and_pdf()` for all four links. In per-file `-O2` objects, `operator()` calls `cdf()` out of line for the logit `F` and then runs a second `exp` inside the inlined `pdf()`. The detector counted only the inlined call sites.
  - The change adds a logit branch to `cdf_and_pdf()` that sets `f = F * (1 - F)` from the same `F`. That is exactly the expression `pdf()` uses, so it is bit-identical, and logit now runs one `exp` per cutpoint. It also maps `y` to level indices once in the constructor with the same linear search, so a value that matches no level (NaN) still gives -1. `operator()`, `neg_log_likelihood()` and `hessian()` read the map.
  - Probit was left alone. `pnorm_fast` gets its exponent inside `fast_erfc` as `exp(-ax * ax)` with `ax = |x| / sqrt(2)`, only when `ax` is at least 1. Below that it uses a rational approximation with no `exp`, and past 5.6 it calls libm `erfc`. `dnorm_fast` uses `exp(-0.5 * x * x)`. The two exponents are rounded differently, so sharing one would not be bit-identical.
  - A temporary `EDI_CORE_ONLY` harness built old and new into one binary, with both portable `-O2` and the native flags `-O3 -march=native -funroll-loops -fno-math-errno`. In both builds it compared 6,248 direct functor evaluations (likelihood, objective, gradient, Hessian twice on the same object, expected Hessian), 2,291 full fits on every result field, and 72 rand-score null fits. All matched bit-for-bit. The fixtures covered all four links with both predictor signs, n from 6 to 1,500, 2 to 9 levels, weights with zeros and negatives, an empty middle level, non-integer level codes, linear predictors scaled by 25 to 40, absurd warm starts, warm Fisher information, fixed coefficients, iteration caps, estimate-only fits, L-BFGS and Newton, NaN in `y`, and one-level responses. The 16 fits that threw gave the same error in both versions.
  - The link helpers were also called directly on 208,786 values per link, including ±0, the cutoffs, ±Inf and NaN. Only one result differed: probit at z = NaN, where the sign bit of the returned NaN changes with how the unchanged probit code is inlined.
  - Three single-core runs of 20 ABBA blocks per workload timed full fits (n = 1,000, 5 covariates, 5 levels unless stated). These are pooled median speedups with the lower end of the 95% interval, for the final header with this change and the kept part of v1.0.7-TODO-269:

    | Workload | Native | Portable `-O2` |
    |---|---|---|
    | logit fit, 200×3, 4 levels | 23.89% (23.65%) | 24.33% (24.07%) |
    | logit fit | 22.51% (22.00%) | 23.60% (23.19%) |
    | logit fit, 5,000×5, 4 levels | 21.32% (20.47%) | 20.93% (20.34%) |
    | probit fit | 9.49% (8.77%) | 9.11% (8.48%) |
    | cloglog fit | 10.39% (10.23%) | 10.36% (9.28%) |
    | cauchit fit | 8.07% (7.52%) | 8.31% (7.55%) |
    | logit objective | 26.40% (25.59%) | 28.05% (27.44%) |
    | logit objective, 9 levels | 27.88% (27.51%) | 27.20% (26.76%) |

  - Measured alone, this change gave pooled logit fit speedups of 15.5% to 20.9% with native flags and 15.9% to 19.5% with `-O2`, with lower ends of at least 11.7%. The level map alone gave 7% to 13% on probit, cloglog and cauchit fits in both builds, but only 3% to 7% on logit fits. Every full-fit workload meets the 2% rule in both builds. Integration and a follow-up compiled-code audit are pending.
  - Status 2026-12-18 (agent): the change is committed (by ea8c6292, 2026-12-16). The only audit run since the TODO was
    filed (49467380376) ran on b0c41456, before it. Left: the next compiled-code audit (scheduled for the fourth Saturday,
    2026-12-26, or a `workflow_dispatch` of `audit-compiled-code.yml` on `main`) not reporting this TODO's finding.
  - 2026-12-23 (agent): the logit fusion and the level map were committed in b7b23eaf, not ea8c6292 as the line above
    says, and are unchanged since. The 2026-12-19 and 2026-12-22 audit runs (50483937951, 51098138414) contain them and
    both still report `compiled-code-da38c7650`; `compiled-code-d8a386e6c` was the same function under a misprinted name
    and has not been reported since 2026-11-28. Counted at run time, logit makes 1 `exp` call per cutpoint in the
    objective with gradient (2 with the old header), also in the owner's installed build. The level map is built once,
    in the constructor. Probit was not fused, only given the level map, and the reason holds: over |x| from 1.42 to 7.9
    in steps of 1e-5, `exp(-ax * ax)` and `exp(-0.5 * x * x)` differ in 69.9% of the values. The audit counts call
    sites (`exp` x10 before and after), so it cannot show the change. Left: the ruling below.
  - Decided 2026-12-23 (owner): close on the measured evidence and dismiss `compiled-code-da38c7650`; see
    [DECISION-v1.0.7-TODO-262a](COMPLETED_DECISIONS.md#DECISION-v1.0.7-TODO-262a). Ticked.

<a id="todo-267"></a>

- [x] TODO-267 (added 2026-12-14, agent, owner request; from the compiled-code audit, run 46159677888): **Adjacent-category logit likelihood: remove the 4 allocations inside the loop of `AdjacentCategoryLogitNegLogLik::operator()`.**
  - Where: `R/EDI/src/fast_adjacent_category_logit.cpp:35`, 2.92% of samples. Detectors: allocation_in_loop _Znwm x3, malloc x1; missed vectorization (18); libm exp, log.
  - What: The exp recomputation in this function was already fixed by compiled-code PR #29; what is left is the per-row `operator new` and malloc calls. Preallocate the per-row vectors in the functor.
  - Constraint: results must stay bit-for-bit on the same binary (owner decision D3) and pass the audit's D2 check; time it with the compiled-code audit's Stage 4 bench (`.github/scripts/compiled_code_verify.py`, 20 ABBA blocks, keep only at least 2% faster) or an equivalent before/after measurement.
  - Audit decision: `compiled-code-db80dbf90`, `compiled-code-d4c1a9d49`.
  - Done when: the change is measured faster with identical results and merged, and the next compiled-code run no longer reports the finding it targets; or it is shown not to help and the decision is dismissed with that reason.
  - Local disassembly (2026-12-14): the retained per-file object puts the three scratch-vector allocations before the observation loop. Its `malloc` belongs to `grad.setZero(params.size())` and is reached only when the output gradient changes size. The local shared library calls Eigen's resize helper from the same setup path. Following branch targets in both artifacts puts every allocation outside the function's cycles. The detector's backward-jump address ranges include these sites. Reusing the three vectors would save allocations per objective evaluation.
  - Closed 2026-12-14 by dismissal. A temporary standalone binary compared the current objective with a functor-owned scratch-buffer candidate. Objectives, scores, Hessians, and fixed and unrestricted fits using L-BFGS and Newton matched bit-for-bit across six fixtures. Disassembly confirmed the candidate removes the scratch allocations from `operator()`.
  - Three single-core runs of 20 ABBA blocks per fixture gave median full-fit time reductions of 3.91%, 2.34%, and 2.14% at 40, 150, and 1,000 rows. The lower ends of the pooled 95% speedup intervals were 1.90%, 1.27%, and 0.63%, respectively. The isolated objective took 4.48%, 5.49%, and 5.17% longer, respectively. Buffer reuse missed the fit-speed threshold in the pooled results, so the kernel change was dropped.
  - Re-timed 2026-12-15 with varied inputs (v1.0.7-TODO-276): dismissal stands.

<a id="todo-268"></a>

- [x] TODO-268 (added 2026-12-14, agent, owner request; from the compiled-code audit, run 46159677888): **Robust regression IRLS: remove the remaining 13 heap allocations in `fast_robust_regression_internal`.**
  - Where: `R/EDI/src/fast_robust_regression.cpp:60`, 2.69% of samples. Detectors: allocation_in_loop malloc x13; missed vectorization (13), missed inlining (30+).
  - What: Compiled-code PR #59 removed the materialized weight arrays (`u`, `abs_u`, `tmp`); 13 malloc call sites inside loops remain in the 2026-11-28 build. Identify them and move them into workspace reused across iterations.
  - Constraint: results must stay bit-for-bit on the same binary (owner decision D3) and pass the audit's D2 check; time it with the compiled-code audit's Stage 4 bench (`.github/scripts/compiled_code_verify.py`, 20 ABBA blocks, keep only at least 2% faster) or an equivalent before/after measurement.
  - Audit decision: `compiled-code-de3442094`.
  - Done when: the change is measured faster with identical results and merged, and the next compiled-code run no longer reports the finding it targets; or it is shown not to help and the decision is dismissed with that reason.
  - Local implementation (2026-12-15): the audit did not keep its binary; its work artifact gives only the count. A per-file `-O2 -g` object of the audited commit (`4adb1f1d`) gives 16 `malloc` sites in the detector's backward-jump ranges. A control-flow graph built from branch targets, with calls that never return treated as exits, puts 8 of them outside every cycle. They are setup before the loop (the fixed-parameter spec, `X_free`, `y_adj`, the warm-start copies, `b_old`) and the warm-weights copy. Three more are growth paths inside the loop, reached only when `b_free`, `r` or `b_old` changes size, which never happens there.
  - The other 5 are real per-iteration allocations: the three LDLT buffers, the temporary for `y - X * b`, and the copy of the old residuals (`"M"` only). The loop also allocates every iteration inside helpers it calls out of line, which the detector does not count: the result and column buffer of `weighted_crossprod`, the result of `weighted_crossprod_rhs`, and the MAD buffer (`"M"` only). In the current source the LDLT constructor is no longer inlined. Of its 10 detector sites, only the residual temporary and the old-residual copy are real per-iteration allocations.
  - The change sizes all of these once before the loop and reuses them. It adds a local copy of the column-major branch of `weighted_crossprod` that writes into caller storage, with a comment that names the shared helper. It also uses `noalias` products, `LDLT::compute`, `r.noalias() = y - X * b` and a swap for the old residuals. The arithmetic order is unchanged. The new per-file object has no allocation left in the loop except two growth paths that need a size change. The detector still counts 10 sites in its ranges, so the next audit may report the finding again.
  - A temporary `EDI_CORE_ONLY` harness compared old and new on 1,828 fixtures, with both portable `-O2` and the native flags `-O3 -march=native -funroll-loops -fno-math-errno`. It compared every result field, plus the post-fit sandwich variance and information matrix. All 1,762 fits matched bit-for-bit in both builds, and the other 66 threw the same error in both versions. The fixtures covered `"M"` and `"MM"`, n from 4 to 1,500, 1 to 12 columns, outliers and leverage points, clean data, and exact fits of all rows or a majority. They also covered constant and tied responses, collinear columns, a large-offset covariate, and warm starts, including absurd ones. Other fixtures had warm weights with zeros, warm Fisher information, fixed coefficients (first, last or all) and fixed scales down to 1e-14. The rest varied the tuning constants, iteration caps from 1 to 3, tolerances, estimate-only fits and variance indices, including a fixed one. The fits that threw had every coefficient fixed, non-finite input, an unknown method or a wrong warm-start length.
  - The first benchmark repeated one identical fit. It made the native build look 4.3% slower at 200×5. A control build of the unchanged source stayed within 1.4%, but every single-change variant was 9% to 18% slower at 190 to 210 rows. Hardware counters showed 9% fewer instructions but up to seven times more branch misses, in the MAD sort. When the same fit repeats, the branch predictor learns that sort, and small code changes undo it. The benchmark therefore cycles through different datasets of the same size, as resampling draws do. With that, the control and the single changes were within noise.
  - Three single-core runs of 20 ABBA blocks per workload timed full fits (load average about 2). These are pooled median speedups with the lower end of the 95% interval:

    | Workload | Native | Portable `-O2` |
    |---|---|---|
    | `"M"` fit, 40×2 | 9.88% (9.62%) | 7.26% (6.89%) |
    | `"M"` fit, 200×5 | 1.87% (1.43%) | 2.15% (1.41%) |
    | `"M"` fit, 1,000×5 | 2.63% (2.35%) | 1.98% (1.42%) |
    | `"M"` fit, 5,000×10 | 0.64% (−0.01%) | 1.01% (0.58%) |
    | `"MM"` fit, 40×2 | 0.55% (0.10%) | −0.08% (−0.52%) |
    | `"MM"` fit, 200×5 | 0.77% (−0.09%) | 0.44% (−0.17%) |
    | `"MM"` fit, 1,000×5 | −0.34% (−1.23%) | 0.26% (−0.72%) |

  - The 2% rule is met at 40×2 in both builds and at 1,000×5 with native flags, and nowhere else. No workload is slower. The default `"MM"` spends nearly all its time in the fast-S search, which this change does not touch, so its fits did not change. The audited 2.69% came from the build of 2026-11-28, before the fast-S start existed, when `"MM"` fits were IRLS only. Integration and a follow-up compiled-code audit are pending.
  - Decided 2026-12-15 (owner): keep the change; see [DECISION-v1.0.7-TODO-268](COMPLETED_DECISIONS.md#DECISION-v1.0.7-TODO-268).
  - Status 2026-12-18 (agent): the change is committed (by ea8c6292, 2026-12-16). The only audit run since the TODO was
    filed (49467380376) ran on b0c41456, before it. Left: the next compiled-code audit (scheduled for the fourth Saturday,
    2026-12-26, or a `workflow_dispatch` of `audit-compiled-code.yml` on `main`) not reporting this TODO's finding.
  - Done 2026-12-23 (agent): the change was committed in b7b23eaf, not ea8c6292 as the line above says, and the IRLS loop
    is unchanged since. The two audit runs that contain it (50483937951, 2026-12-19; 51098138414, 2026-12-22) do not
    report `compiled-code-de3442094`. That is not evidence for the change: the function left the audit's hot list
    before it (last reported 2026-11-28, already absent on 2026-12-14), once `"MM"` started with the fast-S search.
    - The run-time count is the evidence. In the owner's installed unity build, the `malloc` and `operator new` calls
      made from EDI.so are the same for 1 to 6 IRLS iterations at 40x2, 200x5 and 1,000x5, for `"M"` (100 to 103 per
      default fit) and `"MM"` (4,192 to 5,693, nearly all from the fast-S search before the loop, v1.0.7-TODO-275), also
      with estimate-only fits, a fixed coefficient and, for `"M"`, a warm start.
    - Of the three `malloc` sites in the function that control flow could repeat, two never ran (the growth paths) and
      one ran at most once per fit, up to 20 iterations; its pattern fits the first sizing of `XtWX`.
    - If the function becomes hot again, the detector may still count sites by address range;
      [DECISION-v1.0.7-TODO-268](COMPLETED_DECISIONS.md#DECISION-v1.0.7-TODO-268) says to dismiss that report.

<a id="todo-269"></a>

- [x] TODO-269 (added 2026-12-14, agent, owner request; from the compiled-code audit, run 46159677888): **Ordinal Hessian: remove the 3 allocations in the loop and fuse the logit CDF/PDF/PDF-derivative in `FixedOrdinalRegression::hessian`.**
  - Where: `R/EDI/src/ordinal_fixed_link_helpers.h:302`, 1.97% of samples. Detectors: allocation_in_loop _Znwm x3; libm exp x16; missed vectorization (27).
  - What: `cdf_pdf_fpdf()` (line 147) fuses only cloglog: for logit it computes the same exp three times (cdf, then pdf and pdf_derivative each call cdf again). Fuse it as in v1.0.7-TODO-266 and preallocate the per-observation temporaries. Do it with v1.0.7-TODO-266.
  - Constraint: results must stay bit-for-bit on the same binary (owner decision D3) and pass the audit's D2 check; time it with the compiled-code audit's Stage 4 bench (`.github/scripts/compiled_code_verify.py`, 20 ABBA blocks, keep only at least 2% faster) or an equivalent before/after measurement.
  - Audit decision: `compiled-code-dbe5ec6b8`.
  - Done when: the change is measured faster with identical results and merged, and the next compiled-code run no longer reports the finding it targets; or it is shown not to help and the decision is dismissed with that reason.
  - Local implementation (2026-12-15): in a per-file `-O2 -g` object of the logit kernel, the three `operator new` calls in `hessian` are the `dq`, `v_upper` and `v_lower` vectors, allocated once before the observation loop. A control-flow graph built from branch targets puts them outside every cycle, once calls such as `__stack_chk_fail` that never return are treated as exits. As in v1.0.7-TODO-264 and 267, the detector's backward-jump address ranges include them. All 16 `exp` sites are inside the loop.
  - Moving the three vectors into the functor matched bit-for-bit but did not help. It was timed together with the logit fusion below, which alone leaves the other links unchanged. With `-O2`, probit and cloglog fits were about 5% slower and the probit Hessian 9.5% slower. With native flags, those fits were about 5% slower and the probit Hessian 17.5% slower. That part was dropped.
  - The kept part adds a logit branch to `cdf_pdf_fpdf()`: `F` from `cdf()`, then `f = F * (1 - F)` and `fp = f * (1 - 2F)`. These are exactly the expressions in `pdf()` and `pdf_derivative()`, so it is bit-identical, and logit computes one `exp` instead of three. In the `-O2` object, the helper's `exp` call sites drop from 8 to 6. In the native build, `-fno-math-errno` already let GCC merge them.
  - The same harness and fixtures as v1.0.7-TODO-266 matched bit-for-bit in both builds, on all functor evaluations, fits and rand-score fits. Calling the link helpers directly with native flags, this change alone changed cauchit values at 7,746 of 208,786 points. That happened only in the test wrapper, where both helpers are inlined into one function and GCC contracts the unchanged cauchit arithmetic into fused multiply-adds differently. The final header with both changes did not show it, and no package call site differed.
  - Three single-core runs of 20 ABBA blocks timed this change alone against the old header. These are pooled median speedups with the lower end of the 95% interval:

    | Workload | Native | Portable `-O2` |
    |---|---|---|
    | logit fit, 200×3, 4 levels | 6.34% (4.99%) | 6.69% (6.06%) |
    | logit fit, 1,000×5, 5 levels | 4.30% (3.14%) | 3.85% (2.59%) |
    | logit fit, 5,000×5, 4 levels | 13.48% (7.82%) | 4.13% (1.19%) |
    | logit Hessian, 1,000×5 | 14.69% (9.69%) | 17.54% (10.67%) |

  - Probit, cloglog and cauchit fits did not change: every median was within 1.5%. Five of the six logit fit workloads meet the 2% rule; the exception is the 5,000-row fit with `-O2`. With v1.0.7-TODO-266 in the same header, every workload meets it in both builds (timings in that entry). Integration and a follow-up compiled-code audit are pending.
  - Decided 2026-12-15 (owner): keep the logit Hessian fusion; see [DECISION-v1.0.7-TODO-269](COMPLETED_DECISIONS.md#DECISION-v1.0.7-TODO-269).
  - Status 2026-12-18 (agent): the change is committed (by ea8c6292, 2026-12-16). The only audit run since the TODO was
    filed (49467380376) ran on b0c41456, before it. Left: the next compiled-code audit (scheduled for the fourth Saturday,
    2026-12-26, or a `workflow_dispatch` of `audit-compiled-code.yml` on `main`) not reporting this TODO's finding.
  - 2026-12-23 (agent): the logit fusion was committed in b7b23eaf, not ea8c6292 as the line above says; it and
    `hessian()` are unchanged since. The two audit runs that contain it (50483937951, 51098138414) still report
    `compiled-code-dbe5ec6b8`: `operator new` x3, vectorization x30, inlining x2, and no longer any `exp`.
    - `exp` calls per cutpoint in the Hessian, counted at run time, old header to current: logit 3 to 1, probit 2.32 to
      2.32, cloglog 2 to 2, cauchit 0 to 0 (portable `-O2`). With the owner's native flags the old header already gave
      logit 1, probit 1.32 and cloglog 2, because `-fno-math-errno` lets GCC merge repeated `exp` calls. For probit that
      flag alone makes the difference (2.32 without it, 1.32 with it, at `-O2` and at `-O3`); for the old logit code it
      gave 2 at `-O2` and 1 with all the native flags.
    - Allocations: the part of the title about the 3 allocations was not done, by design. They are `dq`, `v_upper` and
      `v_lower`, made once per Hessian call: in the installed build each ran once at n = 5,000, and a probit Hessian
      call makes 16 `malloc` calls from EDI.so at n = 100, 1,000 and 5,000. Reusing them was measured slower and dropped.
    - Left: the ruling below.
  - Decided 2026-12-23 (owner): close on the measured evidence and dismiss `compiled-code-dbe5ec6b8`; see
    [DECISION-v1.0.7-TODO-262a](COMPLETED_DECISIONS.md#DECISION-v1.0.7-TODO-262a). Ticked.
  - Owner decision pending: [DECISION-v1.0.7-TODO-269b](PENDING_DECISIONS.md#DECISION-v1.0.7-TODO-269b) (dismiss `compiled-code-d0a2f4b8c`, or open a TODO?).

<a id="todo-270"></a>

- [x] TODO-270 (added 2026-12-14, agent, owner request; from the compiled-code audit, run 46159677888): **Constrained binomial IRLS: remove the allocation inside the loop of `fit_constrained_binomial_cpp_impl` (low priority).**
  - Where: `R/EDI/src/fast_log_binomial_regression.cpp:518`, 1.9% of samples. Detectors: allocation_in_loop malloc x1; libm exp x3, log1p x6, log x5. (Its R_ToplevelExec hits are the interrupt check and no longer count.)
  - What: Low priority: one allocation in a 1.9% function. Compiled-code PR #38 already removed the duplicated log terms here.
  - Constraint: results must stay bit-for-bit on the same binary (owner decision D3) and pass the audit's D2 check; time it with the compiled-code audit's Stage 4 bench (`.github/scripts/compiled_code_verify.py`, 20 ABBA blocks, keep only at least 2% faster) or an equivalent before/after measurement.
  - Audit decision: `compiled-code-d6e5ad019`.
  - Done when: the change is measured faster with identical results and merged, and the next compiled-code run no longer reports the finding it targets; or it is shown not to help and the decision is dismissed with that reason.
  - Local disassembly (2026-12-14): the retained per-file object allocates the factorization's matrix copy inside each IRLS iteration, immediately after `weighted_crossprod_rhs` and before `Eigen::LDLT::compute`. The local shared library also emits a trial-vector resize arm inside backtracking. That arm requires a length mismatch, while the trial vector, predictor, and step direction all have `nrow(X)` entries. The candidate for measurement reuses the LDLT object across iterations and calls the same `compute` routine.
  - Closed 2026-12-14 by dismissal. In a temporary `EDI_CORE_ONLY` harness, all result fields matched bit-for-bit on 48 comparisons covering log and identity links, boundary and interior fixtures, fixed and unrestricted coefficients, weighted fits, warm starts, and iteration-capped estimate-only fits.
  - Two single-core runs of 20 ABBA blocks each compared full fits on the log link. Pooled median times with LDLT reuse were 4.10% longer for the unrestricted boundary fit, 0.31% longer for the fixed boundary refit, 1.84% longer for the unrestricted interior fit, and 2.25% longer for the fixed interior refit. Every 95% interval included zero and missed the required 2% speedup at its lower bound. The kernel change was dropped.
  - Re-timed 2026-12-15 with varied inputs (v1.0.7-TODO-276): dismissal stands.

<a id="todo-271"></a>

- [x] TODO-271 (added 2026-12-15, agent; found while triaging the campaign 2026-12-14-b0c41456 log-binomial n = 50 cells
  under [v1.0.7-TODO-23](#todo-23)): **`InferenceIncidLogBinomial`: the null fit at delta = 0 can return unconverged at the
  right optimum, so the score, LR and gradient p-values are all NA.**
  - Entry rule: an NA where a value is defined.
  - Evidence (installed EDI built after b0c41456; FixedBlocking@0.5, n = 50, `~.`, log-link calibration data, reps
    1:400): `get_likelihood_test_spec()$fit_null(0)` returns NULL in 14 reps (32, 42, 45, 46, 82, 132, 162, 236, 265,
    290, 300, 306, 362, 398). In each one `fast_log_binomial_regression_cpp(fixed_idx = j, fixed_values = 0)` reports
    `converged = FALSE` from both the warm and the cold start, at a point whose negative log-likelihood is within 1e-5
    of an nloptr SLSQP reference. All three starts in `fit_null` therefore fail `is_log_binomial_fit_reasonable()`.
    In every case the reference null optimum has 1-3 rows on exp(X b) = 1:
    - rep 82: the iteration cap (100) is hit with `n_active_bounds = 0` and max eta = -2.1e-4. A row stays just
      inside the bound and is never held. This is the pattern v1.0.7-TODO-4 fixed for the full-data fit only.
    - rep 32: the cap is hit with one bound held, at max eta = -8e-7.
    - rep 300: the warm start stops unconverged at iteration 20 with 4 bounds held, and the cold start hits the cap.
  - Why it matters: the campaign rows are missing about 2.6% of p-values for this cell (974 / 1000), and the old
    campaign had a similar share. On the 400 reps none of the 14 would have rejected (reference LR p 0.06-0.89), so
    dropping them biases size up a little (LR 0.080 -> 0.083).
  - Where the cause is: the constrained kernel's convergence certificate for fixed-coefficient (null) fits near the
    boundary, in `R/EDI/src/fast_log_binomial_regression.cpp`. v1.0.7-TODO-4's binding-face score check covers the
    unrestricted full fit only. That kernel is shared with `InferenceIncidBinomialIdentityRiskDiff`, so coordinate
    with any open work there.
  - Investigation (bounded): apply the v1.0.7-TODO-4 face-score check and held-row rule to the `fixed_idx` path. Verify by
    kernel swap on these 14 reps: each must return a converged null fit within 1e-6 of the reference, interior fits
    must stay bit-identical, and no rep may lose convergence. Stop when that holds or when a rep shows it cannot hold.
  - Done when: the 14 reps return finite score / LR / gradient p-values on a rebuilt EDI, with a regression test, and a
    NEWS entry says the affected p-values moved from NA to a value.
  - Done 2026-12-18 (agent; owner's 15:52 build, `load_all(compile = FALSE)`). The cause is slower than the face
    check suggested: from the cold start the kernel needs 103-149 iterations, and the cap is 100. With `maxit = 2000`,
    reps 82, 32 and 300 converge at 149, 131 and 103 iterations. So the fix is in R, not the kernel:
    `continue_capped_log_binomial_fit()` (`inference_incidence_log_binomial.R`, listed in `contracts_mixins.R`)
    continues a null fit that hit the cap unconverged from its own point with `maxit = 1000`. Both null fits use it:
    the likelihood-test spec and the parametric-bootstrap spec. All 14 reps then converge (3 to 388 more iterations),
    pass `is_log_binomial_fit_reasonable()`, and sit within 4.3e-6 in negative log-likelihood of a BOBYQA polish
    started from them (11 of 14 within 1e-6).
    - Old vs new over reps 1:400 (same seeds): failing null fits 14 -> 0, and the other 386 reps have bit-identical
      LR and score p-values. LR p-values for the 14 are 0.06-0.89 (none rejects); LR size 0.083 over 386 -> 0.080
      over 400. The score test rejects in 3 of them (p 0.004, 0.007, 0.010), the boundary behavior of
      v1.0.7-TODO-23 (a).
    - Test: `testthat_bulk/test-log-binomial-capped-null-fit-continues-to-boundary-optimum.R` rebuilds reps 82 and 300
      from the calibration harness (16 expectations). NEWS: Bug fixes.

<a id="todo-272"></a>

- [ ] TODO-272 (added 2026-12-15, agent, owner request; found by calibration campaign 2026-12-14-b0c41456 against
  2026-11-15-e36c7710): **`InferenceIncidBinomialIdentityRiskDiff`: covariate-adjusted score / LR / gradient oversized
  at n = 1000 (null size 0.09-0.16, was about 0.05).** 45 newly failing `~.` cells (15 designs x prob_T, all three
  tests) plus 2 score cells at n = 50; Wald and every `~1` cell unaffected.
  - Entry rule: triage of a calibration flag, as [v1.0.7-TODO-23](#todo-23). Triage found no package bug (below), so
    the open item is the calibration data, not R/EDI.
  - **Investigated 2026-12-15 (agent): link misspecification at a boundary MLE, the same mechanism as
    v1.0.7-TODO-23; no code bug.** Harness reproduction (`cal_study_run_rep()` data path, campaign seeds 1..R,
    installed EDI built 2026-12-15 from the working tree; probes in the session scratchpad `idrd/probe.R`). Null
    rejection at 0.05, `~.`, n = 1000:

    | cell | reps | data / kernel | score | LR | gradient | MLE on boundary | covariates kept |
    |---|---|---|---|---|---|---|---|
    | FixedBernoulli@0.5 | 300 | logistic (study) / HEAD | 0.117 | 0.107 | 0.087 | 98% | 5 of 5 in 299 reps |
    | FixedBernoulli@0.5 | 300 | logistic (study) / e36c7710 kernel swapped in | 0.050 | 0.037 | 0.037 | 6% | 5 of 5 in 2 reps |
    | FixedBernoulli@0.5 | 300 | identity link, P = 0.5 + 0.1 eta / HEAD | 0.033 | 0.033 | 0.033 | 4% | all |
    | FixedBlocking@0.2 | 150 | logistic (study) / HEAD | 0.140 | 0.113 | 0.113 | 99% | all |
    | FixedBlocking@0.2 | 150 | identity link / HEAD | 0.020 | 0.027 | 0.020 | 5% | all |

    Campaign b0c41456 had 0.133 / 0.109 / 0.091 for the first row, so the reproduction matches.
    - Cause: the study draws incidence from a logistic model (`plogis(-0.5 + eta)`), so the identity-link `~.` model
      is misspecified; with five covariates its constrained MLE sits on 0 <= X b <= 1 in about 98% of n = 1000 fits,
      a non-regular estimator whose likelihood tests are anti-conservative and get worse as n grows (the
      v1.0.7-TODO-23 pattern).
    - The fits are correct. Full and null-restricted negative log-likelihoods match a `constrOptim` log-barrier refit
      to within 2.5e-5 (6 harness reps and 6 seeded fixtures; the kernel stops at its 1e-6 tolerance), and the LR p-value
      is the chi-square tail of that gap. LR depends only on those two maxima, so its excess cannot come from the score information: the
      Fisher-information default for the score test (DECISION-v1.1.0-TODO-311b) is not the cause. At n = 50
      (Bernoulli@0.5, 400 reps) the score test rejects 0.080 with Fisher information and 0.085 with observed
      information.
    - Why campaign e36c7710 looked nominal: its kernel predates the constrained-kernel fixes (v1.0.6-TODO-162,
      v1.0.6-TODO-203, v1.0.7-TODO-47's infeasible-start pull-in). With the old `fast_log_binomial_regression.cpp`
      swapped in under today's R code, the 5-covariate fit fails the class's fit checks, and the hardened refit drops covariates
      (it keeps all five in 2 of 300 reps, none in 12). The reduced models are interior and less misspecified. The
      campaign hides that warning (`suppressWarnings`). Today's kernel reaches the full constrained MLE and exposes the
      misspecification. The two n = 50 score cells (0.066 -> 0.083, about 1.4 combined SE) are most likely the same
      shift.
    - Regression test: `R/dev_tests/testthat_bulk/test-binomial-identity-covariate-adjusted-boundary-mle-is-constrained-optimum.R`
      (logistic data, `~.`: every covariate kept, full MLE on the boundary, full and null fits match `constrOptim`, LR
      p-value equals the chi-square tail of their gap). Passes, 9 expectations, `NOT_CRAN=true`.
    - No package change. `fast_log_binomial_regression.cpp` (shared with `InferenceIncidLogBinomial`) not touched.
  - Decided 2026-12-15 (owner): (c) identity-link calibration data plus a documentation sentence; see [DECISION-v1.0.7-TODO-272](COMPLETED_DECISIONS.md#DECISION-v1.0.7-TODO-272).
  - Done when: the owner rules. Under (a), add the dgp to `CAL_DGP_BY_CLASS` with its effect scale, recompute the
    class's truths (`calibrate_study_truths.R --only InferenceIncidBinomialIdentityRiskDiff`), and check FixedBernoulli
    and FixedBlocking@0.2 n = 1000 cells with `run_calibration_study.R`. Under (b), add accepted rows citing this TODO.
  - Status 2026-12-15 (agent): investigation done, see above; waiting on the owner decision.
  - Status 2026-12-15 (agent, ruling (c) implemented; no R/EDI code change, roxygen only): `CAL_DGP_BY_CLASS` maps
    `InferenceIncidBinomialIdentityRiskDiff` to the new dgp `incidence_identity`
    (`R/dev_tests/calibration/calibration_fast_tier_common.R`): P(y = 1) = 0.3 + 0.05 eta, clamped to [0.05, 0.95]
    as a guard only. Over 200,000 study subjects the null probabilities have mean 0.33 and range 0.105-0.547; treated
    probabilities reach at most 0.904 (n = 50 power80), so the clamp never binds at any study effect (fast tier p = 2
    data: 0.19-0.43 null, at most 0.73 at the sign check). The probed 0.5 + 0.1 eta was not used: its null range is
    0.11-0.99 and n = 50 power80 would push treated probabilities past 1.
  - Decided 2026-12-22 (owner): use a steeper identity-link slope and recompute the power calibration.
    See [DECISION-v1.0.7-TODO-272b](COMPLETED_DECISIONS.md#DECISION-v1.0.7-TODO-272b).
    - Effects: `CAL_DGP_STUDY_EFFECT_SCALE["incidence_identity"] = 4.158` = 0.9028 / (0.05 x 4.343); the class's `~.`
      null SD x sqrt(n) on these data is 0.9028 (FixedBernoulli@0.5, n = 1000, 300 reps; `~1` 0.8999). Risk
      differences 0.143 / 0.250 / 0.358 at n = 50, 0.072 / 0.125 / 0.179 at n = 200. Sign-check scale 4 (risk
      difference 0.30, against about 0.33 on the default data). `calibration_study_effects.csv` is unchanged (one row
      per response type; the per-dgp scale carries the class's own scale, as for `incidence_log`).
    - Truths: `calibrate_study_truths.R --only InferenceIncidBinomialIdentityRiskDiff --cores 1` rewrote the class's 24
      rows of `calibration_study_truths.csv` (n_big 20,000, k = 8; no other row changed). Every truth is within 0.0053
      of 0.05 x scale x effect (the identity link collapses, so `~1` and `~.` share it), MC SE of each truth 0.0016-0.0039.
    - Check, `cal_study_run_rep()` (installed EDI built 2026-12-15 from the working tree; p-values only except where
      coverage is shown; level 0.05), score / LR / gradient / Wald:

      | cell | reps | `~.` | `~1` |
      |---|---|---|---|
      | FixedBernoulli@0.5 n = 1000 null | 1-300 | 0.027 / 0.027 / 0.027 / 0.027 | 0.030 (all four) |
      | FixedBernoulli@0.5 n = 1000 null | 5001-5300 | 0.060 / 0.060 / 0.060 / 0.060 | 0.067 (all four) |
      | FixedBlocking@0.2 n = 1000 null | 1-300 | 0.057 / 0.057 / 0.057 / 0.051 | 0.053 / 0.050 / 0.053 / 0.050 |
      | FixedBernoulli@0.5 n = 50 null | 1-300 | 0.071 / 0.074 / 0.061 / 0.028 (Wald finite in 71) | 0.057 / 0.063 / 0.057 / 0.063 |
      | FixedBlocking@0.2 n = 50 null | 1-300 | 0.074 / 0.054 / 0.047 / 0.031 (Wald finite in 64) | 0.043 / 0.040 / 0.043 / 0.067 |
      | FixedBernoulli@0.5 n = 200 power20 | 200 | 0.180 / 0.185 / 0.185 / 0.176 | 0.185-0.190 |
      | FixedBernoulli@0.5 n = 200 power50 | 200 | 0.455 / 0.455 / 0.460 / 0.436; coverage 0.925-0.930 | 0.465-0.470; coverage 0.930 |
      | FixedBernoulli@0.5 n = 200 power80 | 200 | 0.725 / 0.735 / 0.735 / 0.713 | 0.745 |
      | FixedBernoulli@0.5 n = 50 power50 | 200 | 0.381 / 0.401 / 0.396 / 0.227 (Wald finite in 66) | 0.410-0.425 |

      The n = 1000 oversize is gone (it was 0.117 / 0.107 / 0.087 on logistic data); the Bernoulli n = 1000 seeds 1-300
      run low in `~1` as well, and fresh seeds are nominal (pooled 600: 0.044 `~.`, 0.048 `~1`). At n = 50 the `~.` MLE
      is on the boundary in about 76-79% of null reps even on identity-link data (Wald NA there, by design), and the
      score test at n = 50 runs 0.07 (the small-sample excess already accepted for this class at prob_T 0.2, v1.1 TODO-175
      rows; those 12 study and 2 fast-tier accepted rows are kept). Power sits a little under target at n = 200 (0.18 /
      0.46 / 0.73 for 0.20 / 0.50 / 0.80), as for the log-binomial class.
    - Docs: roxygen paragraph added in `R/EDI/R/inference_incidence_binomial_identity.R` (class block, after the
      "Validity requires ..." sentence): on data not following an identity-link model the constrained `~.` MLE often
      lies on the boundary and score / LR / gradient are anti-conservative, worse as n grows; the "Small samples"
      source note now says the campaign drew logistic data. Rd not regenerated (no roxygenize run).
    - Test: `R/dev_tests/testthat_bulk/test-calibration-identity-risk-difference-dgp.R` (mapping, scales,
      probabilities inside [0.05, 0.95] unclamped at every study effect and at the sign check, identity-link potential
      outcomes, truths equal the risk difference): 24 expectations pass with `NOT_CRAN=true`. Also passing: the
      equal-block, horizon-truth, shared-randomization-draws and fit-warnings calibration tests (36 / 58 / 10 / 49).
    - Stays open until a campaign on the new data confirms the n = 200 / 1000 cells (as v1.0.7-TODO-23); the next
      campaign's rows for this class are not comparable with earlier ones (dgp changed).
  - Rechecked 2026-12-22. In campaign `2026-12-16-07f89a8a`, wave 20 (results commit `2d95db5`), all
    396 n = 200 and 1000 score / LR / gradient cells completed on the implemented identity-link DGP
    without size or coverage flags. The wave used the original 0.05 slope. The model-misspecification warning
    is in both roxygen and the Rd help.
  - Implemented 2026-12-22: `P(y = 1) = 0.29 + 0.065 eta` with guards at 0.01 and 0.99.
    Recomputed the power-effect scale (3.263) from the adjusted null information and regenerated the 24
    identity-link truth rows using eight fits of 20,000 observations apiece. In 200 fresh Bernoulli
    replicates (seeds 16001–16200), adjusted score / LR / gradient null size at n = 1000 was 0.050–0.055.
    At n = 200 their power ranges were 0.190–0.200, 0.492–0.497 and 0.760–0.770, against targets
    0.20, 0.50 and 0.80. Adjusted Wald had finite p-values in 157–168 of 200 replicates per power effect.
    The identity-link DGP and boundary-optimum regressions pass. In the original FixedBlocking@0.2 n = 1000
    null cell, 200 fresh replicates (16501–16700) gave adjusted score / LR / gradient rejection rates of
    8/199, 9/200, and 9/199, respectively. Each unadjusted method rejected 9/200. Wave 22 still uses the
    original slope. The next pinned campaign must verify the steeper DGP.

<a id="todo-273"></a>

- [x] TODO-273 (added 2026-12-15, agent, owner request; follow-up to [v1.0.7-TODO-262](#todo-262) and [v1.0.7-TODO-268](#todo-268)): **Guard the two workspace copies of shared cross-product helpers against silent drift.**
  - What: v1.0.7-TODO-262 added `probit_score_crossprod_ws()` to `fast_probit_regression.cpp`, a copy of `score_weighted_crossprod_colwise_assign()` (`_helper_functions_core.h`) that takes the caller's row buffer. v1.0.7-TODO-268 added `robust_weighted_crossprod_into()` to `fast_robust_regression.cpp`, a copy of the column-major branch of `weighted_crossprod()` that writes into caller storage. Only a comment tied each copy to its original, so either side could change alone and the fits would stop being bit-identical to the old code without any test noticing. Preferred fix: one shared buffer-taking body. Fallback: keep the copies and add a native test that requires each copy to match its original bit for bit.
  - Done when: the drift risk is removed (one body), or a `cpp_tests/` target fails whenever a copy and its original disagree on any tested input, and CI builds it.
  - Done 2026-12-15 (agent): the fallback, a guard test. The shared-body version was built and measured first and rejected (below).
    - Tried first: `weighted_crossprod_colmajor_into()` and `score_weighted_crossprod_colwise_assign_ws()` in `_helper_functions_core.h`, with the existing helpers as thin allocating wrappers and the copies deleted. Bit-identity held. An old-vs-new harness linking both versions into one binary made 36,720 `memcmp` comparisons over 2,160 cases with zero mismatches, under portable `-O2` and native `-O3 -march=native -funroll-loops -fno-math-errno`. The cases covered n 0-5,000, p 0-31, six weight kinds (zeros, negative, tiny and huge, 0/1, NaN and Inf) and three covariate kinds. They covered column-major, row-major, `Map`, block, `Ref` and expression-weight inputs, plus reused and wrongly sized buffers. Full fits against both the local-copy version and HEAD also matched in both builds: probit 445 fixtures (27 threw the same error), robust 1,828 (66 threw the same error).
    - It was rejected on speed. Single-core ABBA timing against the local-copy version (2 runs of 20 blocks; load average 8-18) found the probit fit slower with native flags at every workload: 2.79%, 6.59%, 9.12% and 11.80% at 40×2, 200×5, 1,000×5 and 5,000×10, and every 95% interval excluded zero. With `-O2` it was within noise. GCC left the shared template out of line in the probit loop, while the old copy, which had internal linkage, was inlined. Forcing it inline (`always_inline`) changed the result bits of one fixture (`nan_x`, n = 30, p = 2) with native flags. Under the task's rule, that ruled the shared body out. Robust timings were within noise, but option 1 was dropped for both helpers (see the decision below).
    - Built: the two copies moved verbatim into a new internal header, `R/EDI/src/irls_crossprod_workspace.h`. It is included by both files and keeps the probit copy in an anonymous namespace, as before. The shared header is unchanged. Before and after the move, both translation units compiled to identical machine code in every function with `-O2` and native flags. Only the order of two COMDAT sections changed. So the fits are unchanged from v1.0.7-TODO-262 and v1.0.7-TODO-268.
    - Guard test: `cpp_tests/crossprod_copies/` (target `test_crossprod_copies`, header-only, registered in `cpp_tests/CMakeLists.txt`). It compares each copy with its original by `memcmp` on 1,620 cases per copy, including reused buffers. Both test cases pass. A copy edited to change the summation order fails it, for each copy. A rewrite that keeps the arithmetic, such as swapping the operands of the dot product, still passes, as it should. CI: `cpp-tests.yml` builds every target (`cmake --build` with no `--target`) and runs `ctest --no-tests=error`, so the new target runs there with no workflow change.
    - `-fsyntax-only` with the R headers passed on `fast_probit_regression.cpp`, `fast_robust_regression.cpp`, `irls_crossprod_workspace.h` and `_helper_functions_core.h`.
  - Decided 2026-12-15 (owner): share the robust body, keep the probit copy under its guard; see [DECISION-v1.0.7-TODO-273](COMPLETED_DECISIONS.md#DECISION-v1.0.7-TODO-273).
  - Option (b) implemented and checked 2026-12-15 (agent, commit b7b23eaf): one bit-for-bit difference found, in NaN sign bits only.
    - Built: `weighted_crossprod_colmajor_into()` in `_helper_functions_core.h` holds the column-major body, and `weighted_crossprod()`'s column-major branch calls it. The robust IRLS loop calls it with its reused buffers, so the robust copy is gone. The probit copy `probit_score_crossprod_ws()` stays in `irls_crossprod_workspace.h`. `cpp_tests/crossprod_copies/` now guards the probit copy and the shared body against the pre-refactor body.
    - Baseline: the parent of b7b23eaf. That commit also changed `compute_diagonal_inverse_entry()` (DECISION-v1.1.0-TODO-321n), so the "new" header was the parent's header with only the crossprod hunk applied. Its crossprod code matches HEAD's text exactly. The parent had no robust copy committed, so the robust comparison covers the v1.0.7-TODO-268 workspace change and this one together.
    - Helper level: old `weighted_crossprod()` against the new `weighted_crossprod()` and `weighted_crossprod_colmajor_into()`, by `memcmp`. Both versions were extracted verbatim into separate namespaces of one binary. There were 1,968 cases (n 0 to 5,000, p 0 to 31, six weight kinds, three covariate kinds) and 33,277 comparisons per build. Inputs were column-major, `Map`, `Ref`, block, `middleRows`, `middleCols`, row-major and expression weights. Buffers were reused, and some were wrongly sized. Portable `-O2`: 0 mismatches.
    - Native `-O3 -march=native -funroll-loops -fno-math-errno`: 15 mismatches. All came from the NaN/Inf weight kind with `middleRows` or `middleCols` inputs, where the column starts differ in alignment. Every differing entry was NaN in both versions. Only the sign bit differed (`7ff8…` against `fff8…`), and finite entries were identical. With weights carrying R's `NA` payload, some entries were `NA` in one version and a plain NaN in the other, which R can tell apart with `is.nan()`. A contiguous `Map` at an unaligned address showed no difference. GCC orders the operands of the vectorized dot product differently in the two inlining contexts, and that only shows when NaNs meet. Owner decision below.
    - Robust full fits: `fast_robust_regression_internal()` plus `fast_robust_regression_ssq_b_j_internal()`, every result field dumped as raw bytes, old and new in separate executables. 6,300 fixtures covered `"M"` and `"MM"`, n 4 to 1,500, p 1 to 12, outliers, exact fits, collinear columns and Cauchy errors. They also covered warm starts, warm weights with zeros, warm Fisher information, fixed coefficients, scales of 1e-12 and 1, caps of 1 to 3, a loose tolerance and estimate-only fits. All were identical with both flag sets; 240 threw the same error in both.
    - Other callers: `trail callers weighted_crossprod` found no symbol in the graph, so the callers came from grep. Four were checked under `EDI_CORE_ONLY`, each identical with both flag sets. Poisson IRLS (`fast_poisson_regression_internal`) and logistic (`fast_logistic_regression_internal`, the parent's file, so without v1.0.7-TODO-274) had 1,152 fixtures each. The log-binomial and identity-binomial constrained fits, plus expected information, had 576. The OLS HC2 sandwich (`ols_hc2_post_fit_result`) had 128.
    - Callers not checked: `kk21_weights.cpp`, `kk21_stepwise_survival.cpp`, `fast_probit_regression.cpp` (information and Hessian helpers), `fast_hurdle_negbin.cpp`, `fast_cpoisson_combined.cpp`, `fast_continuation_ratio_regression.cpp`, `fast_clogit_plus_glmm.cpp`, `fast_logistic_glmm.cpp`, `fast_weibull_regression.cpp`, `gcomp_speedups.cpp`, `_helper_functions.cpp`, the GLM sandwich in `robust_post_fit_speedups.cpp`, and `robust_null_unit_scores_internal()`. `fast_clogit_plus_glmm.cpp` and `fast_logistic_glmm.cpp` pass `middleRows` blocks, the input kind that showed the NaN-sign difference.
    - Timing: native flags, single core, 2 runs of 20 ABBA blocks, a fresh dataset for every timed unit, load average 6 to 18. Robust `"M"` 40×2 was 16.69% and 11.82% faster. Robust `"M"` 1,000×5 was 7.19% and 9.89% faster; that gain is mostly v1.0.7-TODO-268. Poisson 200×5 changed +0.41% (−4.07% to +3.63%) and −0.05% (−4.19% to +6.28%). The old-against-old control at robust 1,000×5 gave +2.51% (−3.76% to +7.07%) and +1.88% (−0.48% to +4.10%). So Poisson is within noise.
    - Tests: `test_crossprod_copies`, built against the working tree, passed 2 of 2 tests. `-fsyntax-only` with the R headers passed on `fast_robust_regression.cpp`, `fast_probit_regression.cpp`, `fast_logistic_regression.cpp` and `fast_poisson_regression.cpp`.
  - Owner decision pending: [DECISION-v1.0.7-TODO-273b](PENDING_DECISIONS.md#DECISION-v1.0.7-TODO-273b) (the shared crossprod body flips NaN sign bits (and NA against NaN) in native builds with NaN weights on block inputs: accept it, or go back to an inline body?).

### Compiled-code audit detector findings, run 49245051280, 2026-12-15

From the owner's review of the 10 open detector decisions that the higher hot-function cap (30, was 20) brought into view. The other 8 were dismissed in `metadata/audits/DISMISSED_DECISIONS.md` (2026-12-15).

<a id="todo-274"></a>

- [x] TODO-274 (added 2026-12-15, agent, owner request; from the compiled-code audit, run 49245051280): **Logistic IRLS: remove the per-iteration heap allocations in `fast_logistic_regression_impl`, as v1.0.7-TODO-262 did for probit.**
  - Where: the `run_irls` lambda in `R/EDI/src/fast_logistic_regression.cpp:246`, 0.97% of EDI.so samples, plus its share of `score_weighted_crossprod_colwise_assign`. Detectors: allocation_in_loop malloc x5; missed inlining (16) and missed vectorization (30) remarks.
  - What: each IRLS iteration constructs a new `Eigen::LDLT<Eigen::MatrixXd>` (matrix, transpositions and temporary buffers) and a new `delta` vector, and the inlined crossprod helper allocates its row buffer. Size them once before the loop and reuse them through `LDLT::compute`, `noalias` products and the buffer-taking crossprod copy in `R/EDI/src/irls_crossprod_workspace.h` (v1.0.7-TODO-273), keeping the arithmetic order unchanged. The same change was measured faster for probit (8–10% with native flags).
  - Constraint: results must stay bit-for-bit on the same binary (owner decision D3) and pass the audit's D2 check; time it with the compiled-code audit's Stage 4 bench (`.github/scripts/compiled_code_verify.py`, 20 ABBA blocks, keep only at least 2% faster) or an equivalent before/after measurement, with both portable `-O2` and native flags.
  - Audit decision: `compiled-code-d0387a1c6`.
  - Done when: the change is measured faster with identical results and merged, and the next compiled-code run no longer reports the finding it targets; or it is shown not to help and the decision is dismissed with that reason.
  - Local implementation (2026-12-15): in a per-file `-O2 -g` object of the current source, the lambda calls the `LDLT` constructor (three `malloc` calls: matrix, transpositions, temporary) and the shared `score_weighted_crossprod_colwise_assign` (one `malloc`, the row buffer) out of line on every iteration, and allocates `delta` inline. That makes the five per-iteration allocations the audit counted. The lambda's other `malloc` sites are resize paths of same-size assignments, which never run, or are once per pass (`beta_prev`, `step_prev`, the step-size exit's two vectors). With `malloc` wrapped at link time, a fit at n = 300 that ran both IRLS passes made 10 allocations more per iteration in the old code (5 per pass), and a constant number in the new code: 40 at 1 to 10 iterations with `-O2`, 46 with native flags.
  - The change sizes `delta`, the row buffer and the LDLT object once before `run_irls`, so both passes share them. It reuses them through `LDLT::compute`, assignment of the solve into `delta`, and `probit_score_crossprod_ws()` from `irls_crossprod_workspace.h` at both crossprod calls in the lambda (the loop and the last-step check). The `newton_decrement_converged` check, which runs once per pass, is unchanged. The arithmetic order is unchanged. The v1.0.7-TODO-273 guard test (`test_crossprod_copies`) still passes against the loop-swapped helper from compiled-code PR #109, so the copy matches its original.
  - A temporary `EDI_CORE_ONLY` harness built old and new into one binary and compared every result field and the step-halving count by `memcmp` on 1,579 fixtures, with both portable `-O2` and native `-O3 -march=native -funroll-loops -fno-math-errno -fno-semantic-interposition -fno-plt` flags. All matched bit-for-bit in both builds. The fixtures covered 7 sample sizes (5 to 6,000) and 6 widths (1 to 25), each with and without the smart cold start: weights with zeros, warm starts, absurd warm starts (±20, 8 and 50), warm Fisher information (sensible and near-singular), warm IRLS weights, fixed coefficients (also with weights and warm Fisher information), iteration caps of 1 to 3 and 5, estimate-only fits, separation, a large-offset covariate, a loose tolerance and L-BFGS, plus collinear, zero, NaN and fractional-outcome cases, an infinite warm start and constant outcomes. 296 fixtures took the safeguarded pass with step halvings, 312 did not converge and 309 hit the cap. The 74 all-fixed fixtures threw the same error in both versions.
  - Five single-core runs of 20 ABBA blocks per workload timed full fits (cold start unless stated). The machine was heavily loaded (load average 7 to 50). Pooled median speedups, with the 95% interval:

    | Workload | Native | Portable `-O2` |
    |---|---|---|
    | 40×2 | 11.24% (10.53% to 11.63%) | 8.26% (7.32% to 9.02%) |
    | 200×5 | 15.57% (14.94% to 16.34%) | 11.45% (11.04% to 11.84%) |
    | 200×5, smart cold start | 11.94% (11.25% to 13.06%) | 7.47% (6.60% to 8.80%) |
    | 1,000×5 | 16.19% (15.23% to 17.90%) | 13.63% (11.82% to 15.20%) |
    | 2,000×20 | 18.24% (10.58% to 22.06%) | 10.06% (−2.14% to 24.29%) |
    | 5,000×10 | 19.72% (12.69% to 27.69%) | 10.70% (3.54% to 14.42%) |

  - Every native workload meets the 2% rule. With `-O2`, five of the six do; the 2,000×20 interval is wide because the per-run medians ranged from −22% to +23% under the load, and its median is a 10% speedup. The change is kept in the working tree. Integration and a follow-up compiled-code audit are pending.
  - Status 2026-12-18 (agent): the change is committed (by ea8c6292, 2026-12-16). The only audit run since the TODO was
    filed (49467380376) ran on b0c41456, before it. Left: the next compiled-code audit (scheduled for the fourth Saturday,
    2026-12-26, or a `workflow_dispatch` of `audit-compiled-code.yml` on `main`) not reporting this TODO's finding.
  - 2026-12-23 (agent): the change was committed in b7b23eaf, not ea8c6292 as the line above says, and the file and the
    workspace header are unchanged since. The two audit runs that contain it (50483937951, 51098138414) still report
    `compiled-code-d0387a1c6`, with `malloc` x6 (x5 in 49467380376, before the change), vectorization x30, inlining x15.
    - No per-iteration allocation was found in the owner's installed unity build. At 200x5 and 1,000x5 the `malloc` calls
      from EDI.so are the same at caps of 1 to 8 iterations, both passes run: 61 cold, 92 with the smart cold start.
    - Safeguarded pass, far warm starts: up to 27 step halvings and 11 iterations, 43 to 54 calls. The one rise (46 to
      54, between caps of 2 and 3, then flat) is 8 calls and matches `newton_decrement_converged()`, once per pass: it
      returns early while the fit is saturated, and makes 8 allocations past that guard.
    - Of the 2 sites the detector counts in the installed lambda, neither ran in 17 fits (200x5), including warm
      information, warm weights and a fixed coefficient. The audit's own 6 sites were not inspected.
    - The v1.0.7-TODO-273 guard test (`test_crossprod_copies`) was built and passed (2 test cases).
    - Left: the ruling below.
  - Decided 2026-12-23 (owner): close on the measured evidence and dismiss `compiled-code-d0387a1c6`; see
    [DECISION-v1.0.7-TODO-262a](COMPLETED_DECISIONS.md#DECISION-v1.0.7-TODO-262a). Ticked.

<a id="todo-275"></a>

- [x] TODO-275 (added 2026-12-15, agent, owner request; from the compiled-code audit, run 49245051280): **Fast-S robust estimator: keep the I-step's LDLT and the per-start residual and MAD buffers in `SWork`.**
  - Where: `R/EDI/src/fast_robust_regression.cpp`: `edi_fast_s::i_step` (line 164, 1.91% of samples), the `evaluate` lambda in `edi_fast_s::fast_s_estimate` (line 251, 1.52%) and `edi_fast_s::mad_of` (line 125, 0.62%), about 4% together. Detectors: allocation_in_loop malloc x1, x2 and none; missed vectorization 10, 22 and 4 remarks.
  - What: `i_step` builds a new `Eigen::LDLT` and temporaries (`ws.w.cwiseProduct(y)`, the solve result) on every call, and runs nsamp starts × `kS_refine_steps` times plus the final refinements. `evaluate` allocates `r = y - X * b` for every start, and `mad_of` allocates a `std::vector` of |r| on every call. Move the LDLT, an |r| buffer and a residual buffer into `SWork` (one per `fast_s_estimate` call, so still no sharing across threads), and reuse them through `LDLT::compute` and `noalias`. Keep every sum in its current order. v1.0.7-TODO-268 did the same for `fast_robust_regression_internal` in this file and was kept.
  - Watch out: v1.0.7-TODO-270 found that LDLT reuse alone was not faster for the constrained binomial IRLS. Measure the three parts separately before keeping any of them.
  - Constraint: results must stay bit-for-bit on the same binary (owner decision D3), including the SplitMix64 start sequence, and pass the audit's D2 check; time it with the compiled-code audit's Stage 4 bench (`.github/scripts/compiled_code_verify.py`, 20 ABBA blocks, keep only at least 2% faster) or an equivalent before/after measurement.
  - Audit decision: `compiled-code-df303568a` (`compiled-code-dab0783fd` and `compiled-code-de2f5c756` dismissed 2026-12-16).
  - Done when: the change is measured faster with identical results and merged, and the next compiled-code run no longer reports the findings it targets; or it is shown not to help and the decisions are dismissed with that reason.
  - Local investigation (2026-12-15): in a per-file `-O2 -g` object of the current source (read with `objdump -dr --inlines` and its line table), `i_step` calls the `LDLT` constructor out of line on every call; it allocates the factorization's matrix, transpositions and temporary. Binding `ldlt.vectorD()` to `const Eigen::VectorXd&` makes a heap copy of D on every call as well. The six other `malloc` sites inlined in `i_step` are resize paths of same-size assignments (`Xs`, `rhs`, `b_new`, `r_new`, `b`), which never run. The `evaluate` lambda's two sites are both `Eigen::VectorXd r = y - X * b`, one allocation per start. `mad_of`'s one site is its `std::vector`. With `malloc` and `operator new` wrapped at link time, a fast-S search at n = 200, p = 5 made 19.0 allocations per start: about 8 in the two I-steps, 1 residual, 1 MAD buffer, and about 9 in the elemental draw (the row vector, the `PartialPivLU`, its solve and the by-value start). The draw's allocations are outside this TODO's scope. The weighted response `w.cwiseProduct(y)` showed no heap allocation at this size.
  - Three parts were built and measured separately, each behind its own switch: (1) LDLT reuse, meaning `ldlt`, `d` and `wy` in `SWork`, `LDLT::compute`, D copied into `ws.d` and the weighted response written to `ws.wy` before the GEMV; (2) a residual buffer `ws.r` for `evaluate`, filled by `r.noalias() = y - X * b`; (3) an |r| buffer `ws.abs_r` passed to `mad_of` and `s_scale`, resized to n and overwritten before `std::nth_element`, so the selection sees the same values in the same order. Allocations per start went from 19.0 to 11.3 with (1), and to 18.0 with (2) or (3) alone. With (1), the rest of a 10-start search (setup and the final refinement of the 5 best starts) made 54 allocations instead of 1,377.
  - A temporary `EDI_CORE_ONLY` harness (`/tmp/claude-1000/todo275/`) wrapped each version of the file in its own namespace and linked the old file and one variant into one binary. It compared every output field by `memcmp`: the `fast_s_estimate` coefficients, scale and ok flag, every `RobustModelResult` field of `fast_robust_regression_internal`, and every field of `robust_null_unit_scores_internal`'s `"MM"` null fit. There were 7,236 comparisons per binary: 5,220 fast-S searches, 1,848 full fits and 168 null fits. The sizes ran from n = 1 to 3,000 with p = 0 to 8 (p = 0 at five sizes, n <= p at 3×3), over 12 data kinds. The kinds were clean, 20% outliers, 10% leverage points, an exact fit of 60% of rows, an exact fit of all rows, rank-deficient X (a doubled column, a zero column), a binary treatment with dummies, Cauchy errors, constant y, tied y and a large-offset covariate. Extra starts were none, least squares, absurd (1e6), wrong-length plus least squares, and NaN plus zeros. nsamp was 0, 1, 7, 50 and 500 (0, 50 and 500 above n = 200). The full fits covered `"MM"` cold with and without the smart start, warm and absurd warm starts, a fixed first or last coefficient, a variance index, an iteration cap of 1, estimate-only fits with a loose tolerance, and `"M"` and fixed-scale controls. 532 searches (494 native) returned the exact-fit scale 0, and 192 cases threw the same error in both versions. All 7,236 matched bit-for-bit for each part alone and for the final source, with both portable `-O2` and native `-O3 -march=native -funroll-loops -fno-math-errno` flags (8 binaries).
  - Three single-core runs of 20 ABBA blocks per workload timed each part against the old file. Each block cycles 8 contaminated datasets of the same size, as v1.0.7-TODO-268 found necessary. "fast-S search" is `fast_s_estimate` with a least-squares extra start and 500 starts; `"MM"` fit is a cold `fast_robust_regression_internal` fit, whose time is nearly all fast-S. The machine was heavily loaded (load average 11 to 50, and other agents share cores 0 and 1). Pooled median speedups, with the 95% interval:

    | Workload | LDLT, native | LDLT, `-O2` | residual, native | residual, `-O2` | MAD, native | MAD, `-O2` |
    |---|---|---|---|---|---|---|
    | fast-S search, 40×2 | 4.07% (−1.54% to 10.74%) | 7.53% (−0.87% to 11.64%) | 4.19% (−0.25% to 7.50%) | 3.45% (−4.34% to 7.03%) | 3.19% (−1.11% to 13.87%) | 0.38% (−2.75% to 5.64%) |
    | fast-S search, 200×5 | 0.71% (−7.44% to 2.90%) | 2.74% (−1.30% to 9.06%) | 1.06% (−8.59% to 8.36%) | 2.61% (−1.94% to 8.51%) | 3.07% (−6.09% to 9.57%) | −1.13% (−6.85% to 4.49%) |
    | fast-S search, 1,000×5 | 2.61% (0.10% to 6.35%) | −4.82% (−9.10% to −1.23%) | −0.18% (−5.84% to 3.09%) | 4.94% (−0.63% to 8.50%) | 2.37% (−1.77% to 8.17%) | −1.38% (−4.07% to 1.12%) |
    | fast-S search, 2,000×8 | 0.29% (−1.62% to 3.32%) | −1.75% (−5.03% to 0.99%) | 1.32% (0.28% to 3.72%) | −0.65% (−3.86% to 3.06%) | 0.09% (−1.77% to 1.36%) | −1.60% (−2.99% to 2.02%) |
    | `"MM"` fit, 40×2 | 7.13% (−1.57% to 17.86%) | 5.86% (2.76% to 10.97%) | 0.51% (−5.04% to 6.87%) | −0.46% (−5.48% to 6.27%) | 3.11% (−5.30% to 7.85%) | −2.81% (−10.19% to 2.73%) |
    | `"MM"` fit, 200×5 | −3.07% (−9.05% to 2.72%) | 3.19% (−6.63% to 7.24%) | −1.16% (−10.36% to 6.91%) | 3.72% (−1.69% to 6.13%) | 4.89% (1.55% to 8.72%) | 0.84% (−6.36% to 3.31%) |
    | `"MM"` fit, 1,000×5 | 2.34% (−3.56% to 7.77%) | −2.71% (−4.65% to 0.54%) | −3.20% (−8.17% to 0.85%) | −0.65% (−3.15% to 1.78%) | −1.25% (−2.75% to 1.68%) | −0.60% (−3.42% to 2.96%) |
    | `"MM"` fit, 2,000×8 | 2.27% (−0.31% to 3.75%) | −1.01% (−3.75% to 1.73%) | 0.20% (−2.62% to 3.16%) | −1.45% (−3.68% to 0.24%) | −0.61% (−4.58% to 3.76%) | −1.56% (−3.11% to 0.60%) |

  - The residual and MAD buffers meet the 2% rule nowhere, so both were dropped (they were never applied to the source). The LDLT reuse met it only at the `-O2` `"MM"` fit at 40×2. Three more runs of LDLT at 40×2 and 1,000×5 did not reproduce that alone: 3.65% (−2.43% to 11.46%). Pooled over all six runs it was 5.24% (2.22% to 9.28%), while the `-O2` `"MM"` fit at 1,000×5 was 3.08% slower (−4.25% to −0.09%). With native flags, the six-run pools were 7.16% (−0.58%) for the `"MM"` fit at 40×2 and 0.49% (−2.92%) at 1,000×5; no native workload meets the rule. The arithmetic agrees: about 5,000 fewer allocations in a 500-start fit, at tens of nanoseconds each, is well under 1% of a 110 ms fit at 200×5. That matches v1.0.7-TODO-270, where LDLT reuse alone was not faster.
  - The LDLT reuse is in the working tree pending the owner's ruling. It is bit-identical (above), and its `-O2 -g` object no longer calls the `LDLT` constructor in `i_step`. The detector would still count 7 `malloc` sites there, all same-size resize paths, so the next audit may report the finding again.
  - Decided 2026-12-16 (owner): keep the LDLT reuse, drop the residual and MAD buffers; see [DECISION-v1.0.7-TODO-275](COMPLETED_DECISIONS.md#DECISION-v1.0.7-TODO-275). Open until the next compiled-code run: it should no longer report `compiled-code-df303568a` for `i_step`, or, if it reports only the same-size resize `malloc` sites, that decision gets dismissed with that reason.
  - Status 2026-12-18 (agent): the change is committed (by ea8c6292, 2026-12-16). The only audit run since the TODO was
    filed (49467380376) ran on b0c41456, before it. Left: the next compiled-code audit (scheduled for the fourth Saturday,
    2026-12-26, or a `workflow_dispatch` of `audit-compiled-code.yml` on `main`) not reporting this TODO's finding.
  - 2026-12-23 (agent): the LDLT reuse was committed in deb18202, not ea8c6292 as the line above says, and the fast-S code
    is unchanged since. The two audit runs that contain it (50483937951, 51098138414) no longer report any allocation in
    `i_step` (`malloc` x1 in 49467380376), but still report `compiled-code-df303568a` for vectorization x5 and
    inlining x2. The 2026-12-16 ruling covers a repeat report of `malloc` sites only, so the id was not dismissed.
    - Counted in the owner's installed build by calling its own functions with 10 to 500 starts: 11.05 to 11.25
      allocations per extra start at 200x5, 11.04 to 11.15 at 1,000x5 and 8.05 to 8.3 at 40x2. That agrees with the
      11.3 recorded above.
    - `i_step` called 1 to 50 times on one `SWork` made no allocation at any of the three sizes. What is left per start
      is in the elemental draw, the residual and the MAD buffer, which this TODO leaves alone.
    - Left: the ruling below.
  - Decided 2026-12-23 (owner): close on the measured evidence and dismiss `compiled-code-df303568a`; see
    [DECISION-v1.0.7-TODO-262a](COMPLETED_DECISIONS.md#DECISION-v1.0.7-TODO-262a). Ticked.

<a id="todo-276"></a>

- [x] TODO-276 (added 2026-12-15, agent, owner request): **Re-time the four dismissed compiled-code candidates (v1.0.7-TODO-264, 265, 267 and 270) with varied inputs.**
  - Where: the dismissal notes of [v1.0.7-TODO-264](#todo-264) (beta regression), [v1.0.7-TODO-265](#todo-265) (negative binomial), [v1.0.7-TODO-267](#todo-267) (adjacent-category logit) and [v1.0.7-TODO-270](#todo-270) (constrained binomial IRLS). Kernels: `R/EDI/src/fast_beta_regression.cpp`, `fast_negbin_regression.cpp`, `fast_adjacent_category_logit.cpp` and `fast_log_binomial_regression.cpp`.
  - What: each candidate was dismissed partly because it missed the 2% rule of `.github/scripts/compiled_code_verify.py`, timed by refitting one identical dataset. [v1.0.7-TODO-268](#todo-268) found that this style can mislead: with a repeated input the branch predictor learns data-dependent branches, and small layout changes then look like 9% to 18% slowdowns. Rebuild each candidate in a temporary `EDI_CORE_ONLY` harness, with old and new in one binary, re-check it bit for bit, and time full fits on different same-size datasets per timed unit, with an unchanged-vs-unchanged control.
  - Done when: each candidate either still misses 2% (the dismissal stands, with a sub-bullet on the old entry) or clears it in both builds or with native flags only (an owner decision on reopening it is added). No change goes to `R/EDI/src`.
  - Method (2026-12-15): one binary per build held three copies of the kernel file, renamed per copy: the current source, an identical control copy and the candidate. The harness built the current working-tree source in `$TMPDIR` with portable `-O2` and with the native flags `-O3 -march=native -funroll-loops -fno-math-errno`. Each timed unit fits a fresh set of same-size datasets once each (12 to 480 per unit, generated per block and shared by A and B within the block). The ABBA scoring copies the script: 20 blocks of A B B A, log ratio of means, median with a seeded bootstrap 95% interval, three single-core runs pooled (60 blocks). Each table cell gives the pooled median speedup and its 95% interval. The rule needs the lower end at 2% or more.
  - Machine: CPUs 0 and 1, the only ones agents may use, are hyperthread siblings and were shared with other jobs. A thread got about a quarter of a core, and wall-clock blocks varied by ±10% to ±20%. The final runs therefore timed thread CPU time (`CLOCK_THREAD_CPUTIME_ID`) with nothing else of this task running on CPU 1. The controls show the noise floor that remains: their medians range from −3.5% to 4.4%, and two control intervals exclude zero. A gain of 2% at the lower end needs a median of about 4% here.
  - v1.0.7-TODO-264: no timing. Its dismissal names no candidate change. `fast_digamma` already covers positive shapes and `digamma_phi` is already computed before the loop. The `malloc` the detector found is the growth path of the post-loop `grad.resize`, outside every cycle. With nothing left to move, there is nothing to re-time. The dismissal stands.
  - v1.0.7-TODO-267, functor-owned scratch vectors (`log_unnorm`, `prob`, `cdf` as `mutable` members sized in the constructor, reused by `operator()`): bit for bit in both builds on 912 direct objective, gradient and Hessian evaluations and 2,035 fits. The fixtures covered n from 6 to 1,000, 0 to 6 covariates, 2 to 7 levels, weights with zeros, covariates scaled by 30, fixed coefficients, warm starts (including absurd ones with warm Fisher information), iteration caps of 1 and 3, and L-BFGS and Newton. The 17 fits that threw gave the same error in both versions.

    | Workload | Candidate, native | Control, native | Candidate, `-O2` | Control, `-O2` |
    |---|---|---|---|---|
    | fit, 40×2, 4 levels | −1.16% (−2.49% to 4.29%) | −0.71% (−7.14% to 2.00%) | 3.75% (1.74% to 7.63%) | 1.08% (−1.63% to 6.89%) |
    | fit, 150×3, 5 levels | 0.27% (−2.83% to 1.92%) | 1.60% (−1.16% to 4.51%) | 2.55% (−0.07% to 4.35%) | −0.93% (−4.28% to 1.76%) |
    | fit, 1,000×5, 5 levels | −5.40% (−7.25% to −1.07%) | 1.89% (−0.22% to 4.20%) | 2.97% (0.46% to 4.74%) | 0.24% (−3.29% to 2.71%) |

    No workload meets the rule in either build. The closest is the `-O2` fit at 40×2 (lower end 1.74%), and with native flags the 1,000-row fit is slower. The dismissal stands.
  - v1.0.7-TODO-270, one `Eigen::LDLT` object declared before the IRLS loop and refactored with `ldlt.compute(XtWX)` each iteration: bit for bit in both builds on every result field of 1,024 fits. The fixtures covered the log and identity links, n from 12 to 1,000, 1 to 5 columns, and interior and boundary data. 248 of those fits ended with rows on a bound. They also covered weights with zeros, a fixed treatment or covariate coefficient, warm starts, warm weights with warm Fisher information, a cold start without smart start, and iteration caps of 1 and 2 (one estimate-only). Timing used the log link, fixing the treatment coefficient at 0 for the refits.

    | Workload | Candidate, native | Control, native | Candidate, `-O2` | Control, `-O2` |
    |---|---|---|---|---|
    | unrestricted boundary fit, 200×3 | 2.50% (−0.32% to 7.77%) | 1.14% (−1.75% to 4.57%) | 0.22% (−1.89% to 4.74%) | 2.19% (−1.43% to 5.05%) |
    | fixed boundary refit, 200×3 | 0.68% (−2.73% to 2.82%) | −0.17% (−3.15% to 3.08%) | 1.37% (−0.87% to 2.65%) | −1.21% (−4.62% to 1.92%) |
    | unrestricted interior fit, 200×3 | −3.41% (−4.76% to 0.35%) | 0.97% (−1.83% to 4.95%) | −1.86% (−7.25% to 2.56%) | −3.48% (−8.79% to −0.34%) |
    | fixed interior refit, 200×3 | −2.21% (−4.77% to −0.10%) | 0.09% (−2.93% to 2.67%) | 0.24% (−1.20% to 2.79%) | 0.10% (−2.36% to 3.42%) |
    | unrestricted interior fit, 1,000×5 | −1.73% (−3.39% to 1.44%) | 4.36% (−0.75% to 7.86%) | 2.62% (−0.35% to 3.96%) | 0.07% (−1.93% to 3.66%) |

    No workload meets the rule in either build, and every candidate median lies within the control range. The dismissal stands, in line with v1.0.7-TODO-275, where LDLT reuse alone was not faster.
  - v1.0.7-TODO-265, reused storage in `NBLogLik::operator()` for the coefficient copy, the linear predictor and the gradient product (computed into a member, then negated into `grad`): bit for bit in both builds on 360 objective/gradient comparisons (two calls on the same object each) and 1,080 fits. The fixtures covered n from 8 to 1,000, 1 to 7 columns, theta of 0.5, 3 and Poisson-like data, weights with zeros, fixed theta, a fixed coefficient, smart and warm starts (one with warm Fisher information), an estimate-only fit capped at 3 iterations, and L-BFGS and Newton. Timing used the package's call (`smart_cold_start = FALSE`, L-BFGS) on theta = 2 data.

    | Workload | Candidate, native | Control, native | Candidate, `-O2` | Control, `-O2` |
    |---|---|---|---|---|
    | fit, 40×2 | −0.32% (−1.92% to 3.40%) | −0.93% (−3.76% to 1.63%) | 1.38% (−1.01% to 2.72%) | −0.67% (−4.86% to 2.60%) |
    | fit, 150×3 | −0.73% (−3.33% to 1.07%) | 0.52% (−2.80% to 3.38%) | 1.64% (−0.22% to 5.68%) | 3.73% (1.13% to 6.46%) |
    | fit, 224×4 | −1.28% (−4.59% to 1.51%) | 1.14% (−2.82% to 3.56%) | 0.81% (−3.74% to 4.26%) | 1.77% (−0.52% to 3.59%) |
    | fit, 1,000×4 | 0.67% (−1.43% to 5.02%) | −0.64% (−5.94% to 1.88%) | −1.34% (−3.15% to 0.64%) | 0.34% (−2.29% to 3.73%) |

    No workload meets the rule in either build, and no candidate median is above 1.7%. The dismissal stands.
  - Result: all four dismissals stand, and no owner decision is needed. With varied inputs none of the three timed candidates comes near the 2% rule, so the repeated-input artifact of v1.0.7-TODO-268 did not hide a real gain in these kernels. The harness, the raw block files and the progress notes stayed in `$TMPDIR/retime_dismissed/` and were not committed. That includes the first wall-clock runs, set aside for contention.

### Audit regressions recovered from untracked skips, 2026-12-22

<a id="todo-277"></a>

- [ ] TODO-277 (added 2026-12-22, from TODO-99): **Combined conditional-Poisson Newton reports nonconvergence with large reservoir counts.**
  - The unrestricted fit reaches the optimum with reservoir counts around 1e8, but a one-ulp coefficient change can
    move the absolute score by about 1e-6. This reproduces on the installed EDI. It is distinct from TODO-90, which
    concerned counting fixed-parameter gradients in the restricted fit.
  - Test: `R/dev_tests/testthat_bulk/test-cpoisson-combined-convergence-large-counts-absolute-gradient-tolerance.R`.
    Done when the convergence flag and estimates pass the regression without loosening the fit enough to accept
    materially nonstationary solutions.
  - Status 2026-12-22 (agent): fixed in source (`fast_cpoisson_combined.cpp`), committed in b957024d, not yet in a built
    library. When the fit stops on a negligible step with the score above `tol`, it is now also accepted if the shared
    Newton decrement at that point (fresh information, free parameters) is at most 1e-6 standard errors. The test's fit has
    a decrement of 7e-11. Its skip is removed, and it now also requires that points 0.001 or more standard errors off the
    maximum are rejected. Verified (checked with the one touched file compiled outside the checkout and swapped into the loaded package): the named test and seven related files pass; of 1,500 random fits with counts
    from 1 to 1e9, 1,012 are bit-identical and 488 differ only in `converged` going from FALSE to TRUE.
    `InferenceCountKKCondPoissonOneLik` at counts of 1e8 goes from `NA` to an estimate with a standard error. Not verified:
    the rebuilt library and the Python binding. Until the rebuild the named test fails.
  - 2026-12-23: all five expectations passed on the installed R library dated 01:33. On the same inputs
    the local Python extension dated 2026-12-15 still reports nonconvergence, with fitted coefficients within
    2.5e-14 of R. Python verification awaits an updated extension.
  - 2026-12-23 (agent): no local Python extension contains the fix; the newest is still the 2026-12-15 one in
    `python/.venv` (a local build on 2026-12-22 stopped after 3 of 5 source groups). The binding passes `maxit`, `tol` and
    the convergence flag through unchanged and calls the same `fast_cpoisson_combined_internal()`.
    - Checked instead, not the extension itself: `fast_cpoisson_combined.cpp` compiled alone with the Python build's flags
      and Eigen 3.4.0. On 79 fits (reservoir counts 10 to 1e9) the flag and the iteration count equal the installed R's,
      coefficients agree within 3.7e-14 and standard errors within 6.7e-16 (relative). All 31 fits from a cold start
      converge, and all 48 started 0.001, 0.1 or 100 standard errors off the maximum are reported as not converged.
    - Added four Python tests to `python/tests/test_fast_cpoisson_combined.py` (same inputs as the R test). The convergence
      one fails on the 2026-12-15 extension, as it must until the rebuild; the three off-maximum ones pass.
    - CI's `build-wheels` compiled the extension at b957024d on Linux, macOS and Windows; those jobs then failed on
      `test_fast_logistic_glmm.py::test_matches_r_fixture` alone (855 other tests passed on Linux and macOS), which is unrelated to this kernel.
    - Left: the owner's rebuild from the repo root, `python/.venv/bin/python -m pip install -e "./python[test]"`, then
      `python/.venv/bin/python -m pytest python/tests/test_fast_cpoisson_combined.py`.

<a id="todo-278"></a>

- [ ] TODO-278 (added 2026-12-22, from TODO-99): **Negative-binomial log density loses precision near the Poisson limit.**
  - At size 1e15 and mean 3, all five native log-density results for counts 0 through 4 differ from
    `stats::dnbinom`. The zero-count result is about -7.11, versus -3 in the reference.
  - Test: `R/dev_tests/testthat_bulk/test-dnbinom-mu-kernel-large-size-precision.R`.
    Done when the native kernel agrees with the R reference in the near-Poisson and ordinary regimes.
  - Status 2026-12-22 (agent): fixed in source (`fast_dnbinom_mu()` in `fast_gamma_functions.h`), committed in b957024d, not
    yet in a built library. Above size 1e4 (the cutover the ZINB kernel uses) the `size * log(size)` terms are cancelled
    analytically; at or below 1e4 results are bit-identical. Against 50-digit references for sizes 1e5 to 1e15 the worst
    relative error goes from 1.4 to 1.8e-11. The skip is removed and the test now covers sizes 0.3 to `Inf`. Time per value
    (minimum, loaded machine): 82 to 85 ns at size 2, 62 to 51 ns at size 1e6. Verified (checked with the one touched file compiled outside the checkout and swapped into the loaded package): the named test and
    `test-utility-kernel-contracts.R` pass. Not verified: the rebuilt library, the Python binding, and the one internal
    caller (`fast_hurdle_negbin.cpp`, expected information; affected only for theta above 1e4), which cannot be loaded on
    its own. Until the rebuild the named test fails.
  - 2026-12-23: all 51 density expectations and 25 utility-kernel expectations passed on the installed R
    library dated 01:33. The local Python extension dated 2026-12-15 still differs from the Poisson-limit
    reference by as much as 6.64 in log density at size 1e15 and mean 3. Python verification awaits an
    updated extension. The installed R hurdle-NegBin Poisson-limit information test passed all 44 expectations.
  - 2026-12-23 (agent): no local Python extension contains the fix (newest 2026-12-15; see v1.0.7-TODO-277). Python reaches
    `fast_dnbinom_mu()` through `edi_kernels.fast_dnbinom_mu` directly, and through `fast_hurdle_negbin` and
    `fast_truncated_negbin_count` (expected information). All three call the same code as R.
    - Checked instead, not the extension itself: `fast_gamma_functions.h` compiled alone with the Python build's flags,
      against a 180-digit reference on 1,200 points (counts 0 to 400, means 0.001 to 1,000, 16 sizes from 0.3 to `Inf`).
      Worst relative error of the log density above size 1e4: 2.7e-15 (the old form: 3.5 at size 1e15). At or below 1e4 it
      is 9.4e-9, at a log density of 0.001 (absolute 9.4e-12), and bit-identical to before. Across the cutover the value
      moves by at most 2.4e-11. `stats::dnbinom` itself is off by up to 3.9e-8 above 1e4, so it is the weaker reference.
    - The hurdle caller: the 44 expectations do not cover it (they test the R-side repair and the fitted coefficients).
      Checked separately on the installed R library of 01:33 through `fast_truncated_negbin_count_cpp()`: the coefficient
      block of the expected information agrees with a direct sum within 3.1e-11 (relative) for theta 1.1e4 to 1e6, 1.8e-9
      at 1e8 and 1.1e-7 at 4.8e8, close to the largest start it accepts (log(theta) 20). The log(theta) row, which should
      vanish there, looks like rounding noise from about theta 1e6 on (-1.5e-4 at 4.8e8); see v1.0.7-TODO-281.
    - Added `python/tests/test_fast_dnbinom_mu.py` (exact reference). On the 2026-12-15 extension 24 of its 49 tests fail,
      all at size 1e5 or more; against the standalone kernel all 49 pass.
    - Left: the owner's rebuild (command in v1.0.7-TODO-277), then
      `python/.venv/bin/python -m pytest python/tests/test_fast_dnbinom_mu.py`.

<a id="todo-279"></a>

- [x] TODO-279 (added 2026-12-22, from TODO-99): **KK Wilcoxon reservoir rank variance overflows for large arms.**
  - Both reservoir expressions in `fast_kk_wilcox_parallel.cpp` multiply the arm counts as integers. In the
    50,000-per-arm regression the statistic is NaN instead of the reference value of approximately 1.59.
  - Test: `R/dev_tests/testthat_bulk/test-kk-wilcox-reservoir-large-arm-variance-overflow.R`.
    Done when both paths promote the counts before multiplication and the native regression passes.
  - Status 2026-12-22 (agent): fixed in source (`fast_kk_wilcox_parallel.cpp`), committed in b957024d, not yet in a built
    library. Both expressions promote the arm count before multiplying; no other integer product in that file can overflow
    this way. The skip is removed and the test now runs both code paths. Verified (checked with the one touched file compiled outside the checkout and swapped into the loaded package): NaN becomes the reference
    value on both paths, and the named test and five related files pass. Not verified: the rebuilt library. Until the
    rebuild the named test fails.
  - Resolved 2026-12-23: all three expectations passed on the installed 01:33 R build, including both reservoir
    paths and the independent rank-variance reference at 50,000 subjects per arm.

### Fits refused at a boundary since DECISION-v1.1.0-TODO-325, 2026-12-22

<a id="todo-280"></a>

- [ ] TODO-280 (added 2026-12-22, agent, owner request; found by the triage of R-CMD-check run 51097877263): **Fits whose
  maximum lies on a boundary became NA under the stricter stopping rule.** The rule needs a positive definite
  information matrix, so a kernel must certify its own boundary optima. Found and fixed (uncommitted):
  - `InferenceCountHurdleNegBin` without overdispersion: the Poisson limit was judged only after every retry, by which
    time theta had lost all precision (91 of 300 Poisson samples not converged, now 0), and weighted refits with large
    weights could land there on the first attempt. `fast_hurdle_negbin.cpp`.
  - `InferenceSurvivalDepCensTransformRegr`: atanh(rho) on its clamp, alone or with a censoring coefficient running to
    infinity. `dep_cens_finish_at_boundary()` in `fast_survival_models_optim.cpp`.
  - The matched part of `InferenceCountKKHurdlePoissonIVWC`: pair variance 0, or a stall at the starting sigma.
    `fast_hurdle_poisson_glmm.cpp`, through `certify_variance_lower_bound()`.
  - Not a boundary: `InferenceCountKKCondPoissonOneLik` returned NA from the default Wald on fully matched designs,
    because the sandwich helper required a combined model that the pairs-only fit does not store.
  - The same change updates the tests that still assumed the old rule, the model-based Wald default or public
    resampling methods.
  - Decided 2026-12-22 (owner): report the DepCens treatment estimate when only the censoring part runs off; see
    [DECISION-v1.0.7-TODO-280](COMPLETED_DECISIONS.md#DECISION-v1.0.7-TODO-280).
  - Decided 2026-12-22 (owner): (b), report a DepCens fit with rho on its clamp, with a classed warning; see
    [DECISION-v1.0.7-TODO-280b](COMPLETED_DECISIONS.md#DECISION-v1.0.7-TODO-280b). Implemented the same day, R only
    (`edi_dep_cens_rho_boundary_warning`, once per object). The clamp is not only a small-sample event: with true
    rho = 0.4 it was reached in 5 of 12 simulated datasets at n = 200 and 2 of 12 at n = 1000.
  - Done when, after the owner's rebuild, the 38 files that failed in run 51097877263 pass and R-CMD-check is green.
  - 2026-12-23 (agent): the first half of the Done-when is met, the second is not.
    - Local: on the owner's rebuilt library (860396c5, installed 23:33), all 38 files pass (the 38 are the ones failing on
      each Linux job). `test-bayesian-bootstrap.R` was run outside the agent sandbox, which blocks its worker sockets.
    - CI: the newest finished run, 51180362294 on b957024d (all the C++ fixes above), still fails on every platform,
      with 9 files instead of 43 over all jobs. Of the 38, 33 pass everywhere. Still failing on every platform:
      `test-studentized-resampling-se-per-replicate-sandwich.R` (differences of 1.8e-10),
      `test-weibull-frailty-loggamma-null-boundary.R` (Wald p 0.514 against 0.5185) and
      `test-zero-augmented-poisson-separated-zero-part-ridge-certification.R` (the ridge is not certified). On Windows only:
      `test-glm-fitters-sandwich-parts.R` and `test-hurdle-negbin-poisson-limit-information.R` (seed 5).
    - 860396c5 does not change the frailty or zero-augmented Poisson kernels, so those are likely to fail in CI again. They pass locally
      with native flags and CI builds portable, so the flags are the likely reason (not confirmed). Its run, 51441601985,
      was still queued.
    - Not from this TODO: `test-unsupported-procedures-raise-registry-errors.R` fails locally and on every platform since
      602c6f98, because its helper knows no ordinal response while two ordinal CLMM classes are now in the registry's
      list; `test-newcombe-pval-native-inversion.R` and `test-openmp-region-time-limit.R` fail on macOS only, and
      `test-robust-se-tier2-class-default-unchanged.R` on macOS and Windows (differences of 2e-11 or less).
    - Three hurdle NegBin files in `R/dev_tests/testthat_bulk` also fail on the new library:
      `test-hurdle-negbin-glmmtmb-weighted-bootstrap.R` (expects the glmmTMB refit that v1.1.0-TODO-321 replaced),
      `test-hurdle-negbin-aux-design-and-weighted-treatment-missing-guards-reference.R` and
      `test-count-hurdle-negbin-private-matrix-formula-frame-builders-and-fit-wrapper-reference.R` (a private helper
      is gone); the last two look like the same cause, not checked.

### Found while fixing v1.0.7-TODO-277 to v1.0.7-TODO-279, 2026-12-23

<a id="todo-281"></a>

- [ ] TODO-281 (added 2026-12-23, agent, owner request; found by the v1.0.7-TODO-278 agent): **The negative-binomial
  likelihood kernels lose precision near the Poisson limit, as the density kernel did.** Terms of order
  `size * log(size)` are subtracted directly.
  - Measured error of the total log-likelihood (60 subjects or fewer):
    - `fast_negbin_regression.cpp`: 3e-8 at size 1e6, 7e-6 at 1e8; not converged, NaN from 1e10.
    - `fast_hurdle_negbin.cpp` (truncated part): 5e-9 at 1e6, 4e-6 at 1e8; refuses 1e10.
    - `log_lik_nb.cpp`: 3e-9 at 1e6, 7e-6 at 1e8, 0.19 at 1e12, 189 at 1e15. The only R use found is commented out,
      apart from tests, so check first whether it should be removed instead.
  - Fix (proposed): the cancelled large-size form, as in `fast_dnbinom_mu_log_large_size()` (`fast_gamma_functions.h`)
    and `fast_zinb.cpp`, with matching score and Hessian terms. Check that the Poisson-limit handling of
    v1.0.7-TODO-280 still certifies the same fits.
  - Done when: each kept kernel agrees with a high-precision reference for sizes 1e5 to 1e15, results at ordinary sizes
    are unchanged, and a regression test covers both.
  - Status 2026-12-23 (agent): stopped for an owner decision; no source file changed. A prototype of the cancelled form
    for both fitted kernels matches a 70-digit reference, but every converged Poisson-limit fit then loses its
    `dispersion_at_poisson_boundary` flag. `log_lik_nb.cpp` has no caller outside tests, so it was not fixed.
    No regression test was added. v1.1.0-TODO-343 is being worked on in the same kernel.
  - Decided 2026-12-23 (owner): (a), adopt the accurate kernels and flag converged fits with theta above 1e4, after
    v1.1.0-TODO-343 is committed; see [DECISION-v1.0.7-TODO-281a](COMPLETED_DECISIONS.md#DECISION-v1.0.7-TODO-281a).
    The prototype is kept in the owner's local clone, `git show refs/prototypes/negbin-large-theta:negbin_large_theta.patch`.
  - Status 2026-12-23 (agent): 281a drafted outside the repo, not applied. With it, every hurdle NegBin likelihood test
    at the Poisson limit becomes NA (16 of 16 datasets).
  - Owner decision pending: [DECISION-v1.0.7-TODO-281c](PENDING_DECISIONS.md#DECISION-v1.0.7-TODO-281c)
    (raise the hurdle kernel's start limit, cap the starts in R, or hold theta fixed?).
  - Owner decision pending: [DECISION-v1.0.7-TODO-281b](PENDING_DECISIONS.md#DECISION-v1.0.7-TODO-281b)
    (remove the unused `neg_loglik_nb_cpp()`?).

<a id="todo-282"></a>

- [ ] TODO-282 (added 2026-12-23, agent, owner request; found by the v1.0.7-TODO-279 agent): **The exact
  Jonckheere-Terpstra test overflows an integer with large arms.** `max_stat2 = 2 * n_treat * n_control` in
  `exact_jonckheere_terpstra_pval_cpp()` (`R/EDI/src/fast_jonckheere_terpstra.cpp`) is an `int`.
  - Repro: 33,000 subjects per arm with fully tied responses stops with "vector::_M_fill_append". Less tied data of
    that size reaches the 1,000,000-allocation limit first and gets its clear error.
  - The statistic itself is also an `int` (`compute_jt_statistic2_from_counts()`), and the kernel allocates vectors
    of length `max_stat2 + 1`, so widening the type alone could ask for tens of GB. Fix (proposed): compute the bound in
    64 bits and refuse, with a clear error pointing to asymptotic inference, when it is too large. The fully tied case
    could return p = 1 directly.
  - Done when: the repro gives a correct p-value or that clear error, the other integer products in the file are
    checked, and a regression test covers it.
  - Status 2026-12-23 (agent): implemented, not yet in the built library. The bound is computed in 64 bits before any
    statistic; above 2^31 - 2 (32,768 or more per arm; the table would need over 18 GiB) the kernel stops with "exact
    enumeration exceeds the memory limit ... use asymptotic inference", which the class already turns into its warning
    and asymptotic p-value. Fully tied responses return p = 1 directly at any size, as the enumeration does. Also
    fixed: `n_treat * n_control` in the R asymptotic components was NA from 46,341 per arm. The file's other integer
    products are bounded by the checked limit. Verified by kernel swap: 3,000 random small inputs identical to the old
    kernel; `test-jonckheere-exact-large-arms.R` (new) and the 7 other files that use this kernel pass. Not verified:
    a rebuilt package. The new test fails until the rebuild.
  - Verified the remaining build dependency on 2026-12-23: the installed 01:33 library still produces
    `vector::_M_fill_append` at 33,000 subjects per arm and predates this TODO's source fix.

<a id="todo-283"></a>

- [x] TODO-283 (added 2026-12-23, agent, owner request; found by the v1.0.7-TODO-278 agent):
  **`test-hurdle-negbin-fit-and-design-unusable-guards-reference.R` has 2 failures.** They also occur on the installed
  build without the v1.0.7-TODO-278 fix.
  - Its last test makes `glmmTMB::glmmTMB()` fail and expects the weighted refit to be NA with reason
    `hurdle_negbin_weighted_fit_unavailable`; the refit now returns a value. Cause: since
    v1.1.0-TODO-321 the weighted refit uses EDI's native kernel and never calls glmmTMB
    (`inference_count_hurdle.R`, about line 532), so the mocked error has no effect. The test is out of date.
  - Done when: the test forces the failure in the fitter the refit really uses (or the guard
    is removed if it can no longer be reached).
  - Status 2026-12-23 (agent): done, test only. The guard is reachable; its reason is now
    `hurdle_negbin_weighted_fit_failed`. The test makes `fast_hurdle_negbin_cpp()` fail, checks that the mock was
    called, and first checks that the same refit succeeds with the real kernel. All 4 tests in the file pass on the
    current `EDI.so` (10 expectations; 2 failures before).
