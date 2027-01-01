# `type = "score"` randomization tests for every inference class

Date: 2026-12-02. Owner request: "write a new plan to implement type=score for randomization tests throughout the
inference classes."

Release: v1.1.0 ([v1.1.0-TODO-300](../../future_release_plans/release_v1_1_0.md)); moved from v1.2.0-TODO-271 on
2026-12-03 (owner). Under v1.1.0-TODO-299 (`unified_procedure_api.md`) the per-call `type` argument goes
away; read `type = "score"` below as the score statistic choice in the randomization procedure spec
(`edi_randomization()`), whichever form that spec takes.
Precedent: the KK CLMM classes' opt-in `compute_rand_two_sided_pval(type = "score")`
([DECISION-v1.1.0-TODO-267](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-267),
`R/EDI/R/inference_ordinal_KK_clmm_abstract.R`, `compute_clmm_score_rand_pval()` ~L295).

## What it is

Fit the class's model once under the null (treatment coefficient fixed at 0, or the treatment term dropped), take
each unit's score contribution for the treatment parameter, r_i, and use T(w) = sum_i w_i r_i as the randomization
statistic. Under the sharp null of no effect y does not change with w, so the one null fit serves every redraw and each
redraw is a dot product (`crossprod(w_mat, r)`).

- **Exact.** A randomization test is exact under the sharp null for any statistic that is a fixed function of w given
  the data; only power changes (DECISION-v1.1.0-TODO-267 context).
- **Fast.** KK CLMM measured ~600x (n = 50) to ~2,000-3,000x (n = 1000) per p-value against the refit statistic.
- **Numerically robust.** No optimization per redraw: no non-convergence, no separation blow-up (an infinite
  logistic estimate has a finite score), no sigma-boundary or multistart local optima, no warm-start traps
  (v1.0.6-TODO-30). NA redraws, and the calibration yield flags they cause, largely go away; only the null fit can fail.
- **Power.** Locally most powerful against small effects in the model's treatment direction; to first order the refit
  estimate is I^-1 sum_i w_i r_i, so the two order the redraws almost alike (KK CLMM: cor(p) = 0.997; power 0.43 score
  vs 0.37 refit at n = 50). It targets the same direction as the refit statistic and gains nothing against other
  alternatives (e.g. a scale change).
- **Calibration cost.** The randomization p-value is 77% of calibration campaign 2026-11-15-e36c7710's CPU. A score
  option per family lets calibration and users get randomization p-values in seconds. While the default statistic stays
  the refit one, calibration must keep testing the default too (see Decisions).

## Scope rules

1. **Opt-in, default unchanged.** `type = "score"` joins `NULL` (refit statistic) and `"Zhang"` (incidence exact test)
   as a value of the existing `type` argument of `compute_rand_two_sided_pval()`
   (`R/EDI/R/inference_all_abstract_rand_ci.R` ~L98). A class that does not implement it refuses it with a classed
   `edi_unsupported_procedure` condition (the calibration harness's refusal handling relies on that).
2. **p-values at delta = 0 only.** For nonlinear coefficients (log-odds, log-rate, log-hazard, latent ordinal) there is
   no sharp null at delta != 0 (DECISION-v1.1.0-TODO-267b), so `type = "score"` refuses `delta != 0` and transformed
   responses there. Additive-shift families (continuous) support `delta != 0` (null fit refit at each delta), which
   also gives a score-based randomization CI; that is TODO-13 (required, owner 2026-12-03), built after the continuous
   family's p-value step. The four Weibull AFT survival classes join it on the log-time shift (treated times times
   exp(delta), censoring times shifted with them), whose sharp null is exactly their log time-ratio estimand
   ([DECISION-v1.1.0-TODO-300f](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-300f), owner 2026-12-06).
   The proportion classes join it on the logit shift logit(y(1)) = logit(y(0)) + delta (amended ruling, same
   decision): the CI is reported for delta and mapped to the sample mean difference tau(delta), which the sharp null
   makes computable and strictly increasing; refused when any y is exactly 0 or 1.
   The count classes join it on the rounded log shift (documented as approximate; same decision).
   **Same early stop as every statistic.** [DECISION-v1.1.0-TODO-268](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-268)
   (b), owner 2026-12-03: the sequential-MC stop is on by default at r >= 200 for every statistic, score included.
   The shared score path draws in batches through `compute_two_sided_pval_with_sequential_mc()` instead of one
   `crossprod(w_mat, r)` over all r (the KK CLMM version does the latter today); the score cache key stays distinct.
3. **The scores must not depend on the realized assignment.** r is computed from y, the covariates and design
   structure that every redraw shares. Checked 2026-12-02 for the KK designs (owner raised it):
   - **KK14 and KK21: valid.** Redraws hold the observed pairs fixed (`generate_permutations_matching_cpp(m)`, flip
     within pairs, coin-flip the reservoir; `src/generate_permutations.cpp` ~L448), and that conditioning is exact
     because the pairing depends only on covariates and arrival order (KK21: its weights regress y on each covariate
     with no treatment column, so under the sharp null they do not depend on w; `design_seq_one_by_one_KK21.R` ~L401).
     Scores from the observed pairing are as valid as the refit statistic.
   - **KK21stepwise with `condition_on_ws_for_rand_tests = TRUE` (the default): approximate**, as documented: its
     weights condition on w, so the pairing depends on the assignment. The score type inherits exactly the
     refit statistic's approximation; say so in its documentation.
   - **KK21stepwise with `condition_on_ws_for_rand_tests = FALSE`: exact replay, pairs change per redraw** (returned as
     `m_mat`). Scores from the observed pairing would make the statistic depend on the realized assignment and break
     exactness, so the class must either compute one null fit per replayed pairing (still far cheaper than a treatment
     refit) or refuse `type = "score"` there. Same rule for any other design whose redraws carry `permutations$m_mat`.
   TODO-2 re-checks this per design from the code and adds a test that `type = "score"` refuses (or recomputes) when
   `m_mat` is present. The shipped KK CLMM score type needs that guard too: it reads only `w_mat` and uses the
   observed pairing.
   - **KK21 with `condition_on_ws_for_rand_tests = FALSE` (2026-12-10, DECISION-v1.0.7-TODO-229, amending
     DECISION-v1.1.0-TODO-300e): exact at delta = 0 for every class.** KK21's pairs depend on the responses, the
     covariates and the matching cutoff's own random draws, never on the coin values (v1.0.7-TODO-229), so the observed
     pairs and the scores built on them are independent of the realized assignment; the score uses the replays'
     assignments (`w_mat`) and ignores their pairings (`m_mat`) (`rand_score_draw_matrix()`). The score p-value at
     delta != 0 and the score CI refuse there (`rand_score_replay_requires_delta_zero`: replay draws change with delta). Lifting that is v1.1.0-TODO-312.
     KK21stepwise replay still refuses. Tests: `testthat_bulk/test-randomization-score-statistic-shared-plumbing.R`
     (hand p-value with the observed pairs, null size by simulation: 300 reps, n = 50, r = 199, rejection at 0.05
     0.067 KK OLS / 0.053 OLS, pairs unchanged when the coins change) and the
     per-family score test files.
4. **Multi-part models score the reported estimand.** Where the treatment enters more than one model part (hurdle,
   zero-inflated, zero-one-inflated beta), the statistic is the score in the direction of the class's reported
   estimand (the gradient of the estimand in the parameters), not an arbitrary part, so it tests the null the class
   reports on. TODO-2 records each class's choice.
5. **Numerical machinery in C++** (owner rule, 2026-12-02): per-unit score contributions are computed by
   `EDI_CORE_ONLY` C++ cores with thin Rcpp wrappers; R validates, dispatches, caches and computes nothing numerical
   beyond the final p-value from the t0s. Where a kernel already returns only the total score
   (`get_*_score_cpp`), add a per-unit variant next to it and check that its sum equals the total.
6. **Shared plumbing, not per-class copies.** One private method in the randomization abstract does the draws, the
   cache key (`"type=score|"` + the usual key, so it never shares draws with the default), the tail counts and
   `alternative` handling; each class supplies only `rand_score_residuals()` (its null fit and per-unit scores) and its
   refusal conditions.
7. **Tests per family** (named for the behaviour, no TODO numbers): sum of per-unit scores equals the kernel's total
   score at the null fit; numeric derivative check; the p-value equals a reference R implementation on supplied
   permutations; null size by simulation (small, e.g. 300 reps at n = 50); `delta != 0` / transform refusals; agreement
   with the refit statistic's p-value (correlation) on the same data.
8. **Build rules** (repo `CLAUDE.md`): new C++ is verified by targeted compile / `sourceCpp` swap under
   `load_all(compile = FALSE)`; it lands after one of the owner's own builds.

## Sub-TODOs (in order)

- [x] TODO-1: **Shared plumbing** (3-5 days). Move the generic parts of `compute_clmm_score_rand_pval()` into the
  randomization abstract (`private$compute_score_rand_pval()`), with the `rand_score_residuals()` hook, the refusal
  conditions of rules 1-3 and the cache key; dispatch `type = "score"` from the shared `compute_rand_two_sided_pval()`;
  re-point the KK CLMM classes at it with identical results (their existing tests must pass unchanged). Document
  `type = "score"` once in the shared method's roxygen, listing the classes that offer it (generated from the class
  registry, not hand-kept).
  - Done 2026-12-06 (agent, owner request; R + C++ source, no rebuild, Rd not regenerated): `private$compute_score_rand_pval()`
    in `InferenceRand` (`R/EDI/R/inference_all_abstract_rand.R`) owns the draws, the `"type=score|"` cache key, the
    tail counts / `alternative`, the delta / transform / `args_for_type` refusals, the v1.1.0-TODO-296 replayed-pairing
    guard (moved from the CLMM classes) and the null-fit failure; reasons are generic (`rand_score_requires_fixed_pairs`,
    `rand_score_null_fit_unavailable`) and a class may rename them (`private$rand_score_reasons`; the KK CLMM classes
    keep their `kk_clmm_*` names). It draws in batches through `compute_two_sided_pval_with_sequential_mc()` (new
    `draw_t0s` argument there and in `get_randomization_distribution_prefix()`; the score path skips the affine
    delta-shift cache). `InferenceRandCI$compute_rand_two_sided_pval(type = "score")` dispatches to it; a class without
    the `rand_score_residuals()` hook refuses with a classed `edi_unsupported_procedure` error (reason
    `rand_score_statistic_not_offered`); the verb advertises `statistic = "score"` from the same hook. The KK CLMM
    override no longer dispatches the score itself; `compute_clmm_score_rand_pval()` stays only as a forwarding alias for
    the calibration harness's capability probe (move the probe to `rand_score_residuals` in TODO-10). Roxygen:
    `@param type` of `InferenceRandCI$compute_rand_two_sided_pval()` plus `@eval rd_rand_score_statistic_section()` on
    `InferenceRandCI` (class list from `edi_rand_score_statistic_classes()`, i.e. the registry). C++:
    `fast_ordinal_clmm_unit_scores_internal()` (`EDI_CORE_ONLY`) + `fast_ordinal_clmm_unit_scores_cpp()` in
    `src/fast_ordinal_clmm.cpp`, verified by `sourceCpp` (per-unit scores within 7e-15 of the R computation, sum within
    4.4e-14 of the kernel's total score, all four links). Results: identical p-values to the old CLMM path (72 of 72,
    supplied and seeded draws, three alternatives, R and C++ scores) with the early stop off, which is today's default.
    Test: `R/dev_tests/testthat_bulk/test-randomization-score-statistic-shared-plumbing.R`.
  - Left: (1) the owner's build must land the new export. 2026-12-06 (DECISION-v1.1.0-TODO-300b, owner: "don't keep
    R"): the R fallback `clmm_unit_scores_r()` and `edi_rcpp_export_available()` are deleted, `clmm_score_residuals()`
    calls `fast_ordinal_clmm_unit_scores_cpp()` only, `Rcpp::compileAttributes()` has been run (RcppExports carry the
    export), and the test compares the C++ against a test-only R reference with no skip. Until the build the CLMM score
    type returns NA (null scores unavailable). Landed with the owner's 2026-12-06 12:16 build: `fast_ordinal_clmm_unit_scores_cpp()` is in
    EDI.so; shared-plumbing test 91/0 (after an `unname()` fix in the test's R reference), CLMM score p-value test
    24/0, replayed-pairs test 16/0 (2 cores, `load_all(compile = FALSE)`). Ticked 2026-12-06; Rd is regenerated in
    the single v1.1.0-TODO-299 Phase 4 roxygenize, (3) belongs to v1.1.0-TODO-268, (4) was ruled
    (DECISION-v1.1.0-TODO-300c). (2) Rd regeneration. (3) The sequential-MC stop is on only where
    `private$randomization_mc_control` is set (CI search); turning it on by default at r >= 200 for every statistic is
    v1.1.0-TODO-268's code change, not done here. (4) Classes that pin `InferenceRand$compute_rand_two_sided_pval` (no
    `type` argument) reject `type = "score"` with R's unused-argument error on the old method (the verb refuses them
    with `edi_unsupported_procedure`). Ruled 2026-12-06 (DECISION-v1.1.0-TODO-300c, owner): do nothing; family steps
    wire the score type through the verb only, and v1.1.0-TODO-299 Phase 4 removes the old method.
- [x] TODO-2: **Inventory and validity audit** (2-3 days). From the class registry: every class with a randomization
  p-value, its family, its model's parameter vector, its reported estimand, whether its kernel has a total-score
  function, and which designs change structure per redraw (rule 3). Record the table here; it fixes the family order
  below. Check the shipped KK CLMM score type against rule 3.
  - Done 2026-12-06 (agent, owner request; read-only audit, no source or test change): see the section
    "TODO-2 audit (2026-12-06)" below the sub-TODO list. 84 classes in scope; the class table, the design table
    (rule 3), the KK CLMM rule-3 check (run under `load_all(compile = FALSE)`: the guard holds), the proposed family
    order and the refuse candidates. Owner decisions opened: DECISION-v1.1.0-TODO-300d (model-free and rank classes),
    -300e (replay designs: blanket refusal or per class), -300f (TODO-13 scope: Weibull / AFT log-time null),
    -300g (stereotype score direction).
  - 2026-12-10: -300e amended for KK21 by DECISION-v1.0.7-TODO-229 (KK21 replay: score offered at delta = 0 for every
    class, delta != 0 and the score CI refused; KK21stepwise replay still refused); see rule 3.
  - Follow-ups for TODO-3 (source / test edits, out of this audit's scope): (1) the existing replayed-pairs test
    (`test-ordinal-kk-clmm-score-randomization-refuses-replayed-pairs.R`) covers KK21 only; add a KK21stepwise
    `condition_on_ws_for_rand_tests = FALSE` case (it refuses today, checked by hand below). (2) The `type = "score"`
    roxygen of `InferenceRandCI$compute_rand_two_sided_pval()` does not say that on KK21stepwise with the default
    `condition_on_ws_for_rand_tests = TRUE` the score test is approximate, as the refit one is (rule 3 asks for it).
    (3) Rule-3 corollary for every family step: the null fit must drop **every** term that contains w (Lin's W x X^c
    interactions, a hurdle / zero-inflation / zero-one part's treatment column, a partial-PO nonparallel treatment),
    not only fix beta_T at 0; a nuisance parameter fitted with w present makes r depend on the realized assignment.
- [x] TODO-3: **Continuous** (3-5 days). OLS / Lin (score = treatment contrast of null residuals; existing native OLS
  kernel), robust regression (M-estimator psi residuals), quantile regression (rank-score statistic, Koenker), KK
  continuous classes. Additive family: note what `delta != 0` would need for TODO-13.
  - Done 2026-12-06 (agent, owner request; R + C++ source, no rebuild, Rd not regenerated). Hook
    `private$rand_score_residuals()` on `InferenceContinOLS`, `InferenceContinLin`, `InferenceContinRobustRegr`,
    `InferenceContinQuantileRegr` (not the shared `QuantileRegrSharedPrivate`: the proportion class waits for TODO-7),
    `InferenceContinKKOLSOneLik`, `InferenceContinKKRobustRegrOneLik`, `InferenceContinKKQuantileRegrOneLik` (leaf only,
    not the shared component). `InferenceContinKKGLMM` left to TODO-9; the model-free classes refuse (-300d). R helpers in
    `R/helper_kk_stacked_linear.R` (`continuous_rand_score_*`, `kk_continuous_rand_score_residuals()`). C++ (`EDI_CORE_ONLY`
    cores + thin exports): `ols_null_unit_scores_cpp()` (`src/fast_ols.cpp`; r = null least-squares residuals),
    `robust_null_unit_scores_cpp()` (`src/fast_robust_regression.cpp`; the kernel's IRLS on the null design, r =
    psi(e / s), s the null fit's MAD), `quantile_null_rank_scores_cpp()`, `kk_stacked_null_design_cpp()`,
    `kk_stacked_row_scores_to_units_cpp()` (new `src/rand_score_continuous.cpp`), shared header
    `src/_rand_score_helpers.h`. Lin's null drops w and every `treatment:<x>` interaction (rule-3 corollary). QR:
    Koenker rank scores from a `quantreg::rq.fit(method = "br")` null fit (DECISION-v1.1.0-TODO-300h). KK: the stacked
    model without the treatment column on the observed pairs, pair rows in a fixed orientation (w-free for least
    squares, the symmetric M-estimators and median QR), pair units get +-psi(e_k); layout from the design structure, not
    the reservoir's arm counts (-300k); KK QR with pairs at tau != 0.5 refuses (`rand_score_kk_quantile_requires_median`,
    -300i); robust scale -300j. Verb: classes whose old method has no `type` (robust, QR and the three KK) now get the
    score from `compute_pval(edi_randomization(statistic = "score"))` through a direct call of
    `private$compute_score_rand_pval()` in the randomization family's dispatch hook (`unified_api_family_randomization.R`);
    before, `edi_unified_call_old()` dropped `type = "score"` silently. `edi_rand_score_statistic_classes()` lists all
    seven (the class-support table needs no regeneration: the verb reads the hook). `Rcpp::compileAttributes()` run.
    Roxygen: a "Score randomization test" section on each class. Verified by `sourceCpp` swap under
    `load_all(compile = FALSE)`, 2 cores: `test-randomization-score-statistic-continuous.R` 111/0/0 (pass/fail/skip;
    without the swap 24 pass, 10 skip "needs the owner's build"), shared-plumbing test 98/0 (its toy-hook helper now
    unlocks an existing hook; the hookless-class checks use `InferenceAllSimpleAverageDiff`), CLMM replayed-pairs
    16/0. Null size (300 reps, n = 50, t3 errors, r = 199, alpha 0.05 / 0.10) and cor(score p, refit p) over 25 data
    sets with effects 0 to 0.8: OLS 0.033 / 0.087, 0.996; Lin 0.033 / 0.087, 0.984; robust 0.050 / 0.103, 0.975; QR
    0.040 / 0.087, 0.855; KK OLS 0.057 / 0.133, 0.987; KK robust 0.050 / 0.117, 0.943; KK QR 0.053 / 0.133, 0.700.
    Follow-up 2026-12-06 (2,000 reps, same DGP on KK14, n = 50, t3, r = 199, C++ via sourceCpp swap; MC SE ~0.007 at
    0.10): KK OLS 0.051 / 0.097, KK robust 0.049 / 0.102, KK QR 0.055 / 0.107. The 300-rep 0.133s were noise; size holds.
    TODO-13 needs (delta != 0): under H_delta the imputed control outcomes y0 = y - delta w are w-free, so one null fit
    per delta on y0 serves every redraw (T(w*) = sum w*_i r_i(delta)); the hook takes delta and the cache key carries
    it. OLS / Lin / KK OLS: r(delta) = M (y - delta w) = r(0) - delta M w is linear in delta, so the interval solves
    linear inequalities in closed form (one extra projection, of w). Robust / KK robust: one IRLS per delta, T not
    monotone in general, bracketing search. QR / KK QR: one rq fit per delta; rank scores are piecewise constant, so
    the p-value is a step function of delta (bisect on the step points). KK: build the stacked null design from y0;
    KK QR keeps its tau = 0.5 restriction.
  - Left: (1) the owner's build must land the five exports (until then the score statistic of these seven classes is NA
    with "null fit unavailable", by design, DECISION-v1.1.0-TODO-300b); then rerun the new test file without the swap.
    (2) Owner decisions DECISION-v1.1.0-TODO-300h, -300i, -300j, -300k. (3) Rd regeneration (v1.1.0-TODO-299 Phase 4
    roxygenize).
  - Closed 2026-12-06: the owner's 14:49 build exports all five functions; without the swap, under
    `load_all(compile = FALSE)` with NOT_CRAN=true, the continuous test file passes 111/0/0, shared plumbing 98/0,
    CLMM replayed pairs 16/0. Decisions -300h, -300i, -300j, -300k ruled (a) by the owner. Rd waits on Phase 4.
- [x] TODO-4: **Incidence** (3-5 days). Logistic, probit, log-binomial, binomial identity, modified Poisson, g-comp
  (score of the fitted outcome model), KK conditional-logit classes (conditional score). Separation is where the score
  helps most: include a separated data set in the tests.
  - Done 2026-12-06 (agent, owner request; R + C++ source, no rebuild, Rd not regenerated). Hook
    `private$rand_score_residuals()` on `InferenceIncidLogRegr` (r = y - expit(eta)), `InferenceIncidProbitRegr`
    (generalized residual y phi / Phi - (1 - y) phi / (1 - Phi), inverse Mills ratios in log space),
    `InferenceIncidLogBinomial` ((y - mu) / (1 - mu)), `InferenceIncidBinomialIdentityRiskDiff` ((y - mu) / (mu (1 -
    mu))), `InferenceIncidModifiedPoisson` and `InferenceIncidKKModifiedPoisson` (y - mu, Poisson working model),
    `InferenceIncidRiskDiff` (the linear probability model's null least-squares residuals, reusing
    `ols_null_unit_scores_cpp()`), `InferenceIncidGCompRiskDiff` / `RiskRatio` and `InferenceIncidKKGCompRiskDiff` /
    `RiskRatio` (logistic score: at beta_T = 0 the gradient of the marginal RD / log RR points along beta_T, so every
    estimand of the single-index classes scores beta_T; the KK all-subject classes' pairs only enter the SE), and
    `InferenceIncidKKCondLogitOneLik` (the combined model with beta_T = 0 on the observed pairs in a fixed orientation,
    layout from the design structure as DECISION-v1.1.0-TODO-300k; discordant pair units +-(y_a - expit(eta_k)),
    concordant pair units 0, reservoir units logistic residuals). Null fits: each class's own C++ kernel on the w-free
    [1 | X] (`count_rand_score_null_design()`, shared with the count family), the class's coefficient cap not applied;
    a null fit that the null design separates is accepted when converged or stationary, and scores below 1e-6 (the
    separated units, left at rounding level) are set to 0, so a fully separated null fit gives p = 1; log / identity
    links use the one-sided score at a boundary null fit (both: DECISION-v1.1.0-TODO-300o). KK GLMM / GEE incidence
    classes left to TODO-9; model-free classes refuse (-300d). R helpers at the end of `R/inference_incidence_logit.R`
    (`incidence_rand_score_glm()`, `incidence_rand_score_lpm()`, `kk_clogit_rand_score_residuals()`). C++ (new
    `src/rand_score_incidence.cpp`, `EDI_CORE_ONLY` cores + thin exports): `incidence_null_unit_scores_cpp()` (links
    "logit", "probit", "log", "identity", "poisson") and `kk_clogit_null_unit_scores_cpp()`. Shared plumbing touched:
    `rand_score_residuals` added to the `provides_private_methods` contracts of `IncidenceProbitLikelihood`,
    `IncidenceLogBinomialLikelihood` and `IncidenceModifiedPoissonLikelihood` (`R/contracts_mixins.R`; the hook lives
    in those component sources). `InferenceIncidKKCondLogitOneLik$compute_rand_two_sided_pval(type = "score")` skips the
    observed-estimate preflight (the score needs no estimate, so it works under separation). `Rcpp::compileAttributes()`
    run. Roxygen: a "Score randomization test" section on each of the 12 classes. Verb: all 12 get `statistic = "score"`
    from the hook; `InferenceIncidGCompRiskDiff` / `RiskRatio` (no `type` on the old method) through the family
    dispatch's direct call, the other ten also through `compute_rand_two_sided_pval(type = "score")`; `type = "Zhang"`
    unchanged (test). Verified by `sourceCpp` swap under `load_all(compile = FALSE)`, 2 cores:
    `test-randomization-score-statistic-incidence.R` 213/0/0 (pass/fail/skip, slow tests included; without the swap 52
    pass, 11 skip "needs the owner's build"). Checks: scores equal per-unit numeric derivatives of R log-likelihoods
    at the null fit, which equals `glm.fit()` on the null design (1e-5); sum(w r) equals the kernels' total treatment
    score on the design with w (`get_logistic_regression_score_cpp`, `get_probit_regression_score_cpp`,
    `get_log_binomial_regression_score_cpp`, `get_identity_binomial_regression_score_cpp`,
    `get_poisson_regression_score_cpp`; KK: the class's own `build_matching_combined_clogit_design_cpp()` design, whose
    beta_T-fixed logistic fit equals the null fit); w-invariance (all eight Bernoulli classes; KK flips within pairs
    and a redrawn reservoir); replay refusal (KK21, KK21stepwise); hand p-values on supplied draws (verb and old
    method); delta / transform refusals; Zhang; separation; low prevalence. Separation (n = 40): perfect and quasi
    separation by w give every class a finite score p-value <= 0.05, while the refit statistic is NA for probit,
    log-binomial, both g-computation, both KK g-computation classes and the KK conditional logit; a null design
    separated by a covariate gives r = 0 and p = 1 (noise-ordered 0.71 before the zeroing). Null size (300 reps, n = 50,
    Bernoulli DGP, KK14 for the KK classes, r = 199, alpha 0.05 / 0.10), cor(score p, refit p) over 25 data sets with
    effects 0 to 1.2 on the logit scale, median seconds per p-value (score / refit):

    | Class | size 0.05 / 0.10 | cor | s score / refit |
    |---|---|---|---|
    | LogRegr | 0.047 / 0.113 | 0.998 | 0.046 / 0.48 |
    | ProbitRegr | 0.047 / 0.110 | 0.999 | 0.058 / 0.54 |
    | LogBinomial | 0.060 / 0.127 (1 NA in 300) | 0.979 | 0.050 / 0.54 |
    | BinomialIdentityRiskDiff | 0.047 / 0.103 | 0.982 | 0.053 / 0.61 |
    | ModifiedPoisson | 0.050 / 0.120 | 0.997 | 0.056 / 0.57 |
    | RiskDiff | 0.050 / 0.113 | 0.999 | 0.038 / 0.33 |
    | GCompRiskDiff / RiskRatio | 0.047 / 0.113 | 0.999 / 0.998 | 0.04 / 0.55-0.62 |
    | KKGCompRiskDiff / RiskRatio | 0.053 / 0.093 | 0.999 | 0.036 / 0.56-0.59 |
    | KKModifiedPoisson | 0.057 / 0.093 | 0.999 | 0.039 / 0.43 |
    | KKCondLogitOneLik | 0.057 / 0.110 | 0.984 | 0.064 / 0.92 |

    MC SE ~0.013 at 0.05 and ~0.017 at 0.10 with 300 reps; the eight Bernoulli classes share data sets, so their size
    errors are correlated (the 0.11-0.13 at 0.10 is one draw of data sets, not eight). No NA score p-value in the
    agreement runs; one log-binomial null fit of 300 failed (NA with "null fit unavailable").
  - DECISION-v1.1.0-TODO-300n (b) implemented 2026-12-06 (agent; C++ source + R comments + roxygen, no rebuild, Rd not
    regenerated, export signature unchanged so no `compileAttributes()`): `count_null_unit_scores_cpp(direction =
    "marginal")` now returns r = (a_count / I_count) count + (a_zero / I_zero) zero, I each part's per-unit expected
    information of its eta at the null fit summed over all units (w-free; hurdle: (1 - p) lambda g'(lambda) and
    p (1 - p), so a_count / I_count = 1 / n; ZIP: closed forms in the source), and also returns `gradient` (a) and
    `information` (I_count, I_zero, I_cross); a part with information at rounding level (zero part at the -40
    boundary) gets weight 0. ZIP cross-part information not used (diagonal weights, as ruled): on 25 data sets (n = 60,
    Bernoulli, treatment lowering P(Y = 0) and raising the rate, effect 0 to 0.4, the same 199 draws) cor with the
    refit marginal p-value: hurdle raw gradient 0.52, weighted 0.994 (cross term is 0); ZIP raw 0.71, diagonal 0.921,
    2x2 block inverse 0.918, so the block inverse buys nothing (the decision's script run, other draws: 0.997 / 0.94).
    Rejection at 0.05 (weighted / refit): hurdle 0.16 / 0.16, ZIP 0.16 / 0.20. Null size under `marginal_mean_diff`
    (300 reps, n = 50, the zero-heavy DGP, r = 199, alpha 0.05 / 0.10): hurdle 0.053 / 0.110, ZIP 0.060 / 0.127 (MC SE
    ~0.017 at 0.10; the test is exact by construction), no NA. Tests (`sourceCpp` swap, 2 cores):
    `test-randomization-score-statistic-count.R` 163/0/0 with the slow tests (new: gradient vs numeric, information vs
    an expectation summed over y, weights, kernel-score identity with the weights, w-invariance of r / weights /
    information under the marginal estimand, marginal null size for both classes).
  - Left: (1) the owner's build must land the two exports (until then the score statistic of the ten GLM-type classes and
    the KK conditional logit is NA with "null fit unavailable"; `InferenceIncidRiskDiff` works now, its export is in
    the build); then rerun the new test file without the swap. (2) Owner decision DECISION-v1.1.0-TODO-300o. (3) Rd
    regeneration (v1.1.0-TODO-299 Phase 4 roxygenize).
  - Closed 2026-12-06: the owner's 19:03 build exports `incidence_null_unit_scores_cpp` and
    `kk_clogit_null_unit_scores_cpp`; without the swap (NOT_CRAN=true) the incidence test file passes 213/0/0.
    DECISION-v1.1.0-TODO-300o ruled (a). Size follow-up (2,000 reps, n = 50, same DGP, r = 199, alpha 0.05 / 0.10):
    LogBinomial 0.056 / 0.097 (10 of 2,000 NA: null fit unavailable), ModifiedPoisson 0.059 / 0.106; the 300-rep
    0.127 / 0.120 were noise.
- [x] TODO-5: **Count** (1 week). Poisson, quasi- and robust Poisson (same score), negative binomial (theta from the null
  fit), then hurdle Poisson / NB and zero-inflated Poisson / NB under rule 4. These are ~25% of calibration CPU today.
  When done, re-time the real-data null wave (v1.1.0-TODO-271, owner 2026-12-06): `hnp::cbb` costs 363 s a replicate
  with the refit statistic, mostly HurdleNegBin and ZeroInflatedNegBin.
  - Done 2026-12-06 (agent, owner request; R + C++ source, no rebuild, Rd not regenerated). Hook
    `private$rand_score_residuals()` on `InferenceCountPoisson`, `InferenceCountQuasiPoisson`, `InferenceCountRobustPoisson`
    (one Poisson score: r = y - mu at the Poisson fit of y on [1 | X]; the dispersion / sandwich only rescales T),
    `InferenceCountNegBin` (NB2 null fit with theta estimated in it, r = (y - mu) theta / (theta + mu); Poisson residuals
    at the theta -> Inf boundary), `InferenceCountHurdlePoisson`, `InferenceCountHurdleNegBin`,
    `InferenceCountZeroInflatedPoisson`, `InferenceCountZeroInflatedNegBin` (both parts' null designs without w) and
    `InferenceCountKKCondPoissonOneLik`. Rule 4: the conditional estimand (default of all four two-part classes) scores
    the count part's beta_T (hurdle: zero-truncated count part only, since the likelihood factorizes; ZIP / ZINB: the
    mixture's count-part score at the joint null fit); the hurdle Poisson / ZIP marginal estimands score the gradient
    of the g-computation mean contrast in (count beta_T, zero-part gamma_T) at the null fit (the same direction for
    `marginal_mean_diff` and `marginal_ratio`; DECISION-v1.1.0-TODO-300n). KK conditional Poisson: the class's combined
    model with beta_T = 0 on the observed pairs in a fixed orientation (the pair binomial at beta_T = 0 is the same
    either way), layout from the design structure (as ruled in DECISION-v1.1.0-TODO-300k), pair units +-(y_a - n_k
    expit(eta_k)), reservoir units Poisson residuals. Null fits: the classes' existing C++ kernels on the w-free designs
    (`fast_poisson_regression_cpp`, `negbin_fit_cpp`, `fast_zero_augmented_poisson_cpp_guarded`,
    `fast_zinb_cpp_guarded`, `fast_truncated_negbin_count_cpp`, `fast_cpoisson_combined_with_var_cpp` with beta_T
    fixed), also when a class's own fit is glmmTMB (`use_rcpp = FALSE`), as DECISION-v1.1.0-TODO-300j ruled for the
    robust classes; covariate reduction w-free (`edi_reduce_preserve_cols()` on [1 | X], on the positive rows for a
    hurdle count part). R helpers in `R/inference_all_abstract_count_likelihood.R` (`count_rand_score_*`,
    `kk_cpoisson_rand_score_residuals()`). C++ (new `src/rand_score_count.cpp`, `EDI_CORE_ONLY` cores + thin
    exports): `count_null_unit_scores_cpp()` (per-unit eta-derivatives for "poisson", "negbin", "hurdle_poisson",
    "hurdle_negbin", "zip", "zinb", plus the marginal direction; this is the ZINB score the audit found missing) and
    `kk_cpoisson_null_unit_scores_cpp()`. `Rcpp::compileAttributes()` run. Roxygen: a "Score randomization test"
    section on each class. Verb: all nine get `statistic = "score"` from the hook; `InferenceCountQuasiPoisson`,
    `InferenceCountRobustPoisson` and `InferenceCountKKCondPoissonOneLik` (no `type` on the old method) through the
    family dispatch's direct call, the other six also through `compute_rand_two_sided_pval(type = "score")`.
    Verified by `sourceCpp` swap under `load_all(compile = FALSE)`, 2 cores:
    `test-randomization-score-statistic-count.R` 143/0/0 (pass/fail/skip, with the slow tests; without the swap 24 pass,
    11 skip "needs the owner's build"); shared-plumbing 107/0, continuous 106/0 (2 slow skipped), CLMM replayed-pairs
    16/0. Checks: scores equal test-only R formulas at the null fit; the null fit is stationary for R log-likelihoods;
    sum(w r) equals the kernels' total treatment score on the design with w (`get_poisson_regression_score_cpp`,
    `get_negbin_regression_score_cpp`, `get_zero_augmented_poisson_score_cpp` both forms, `get_hurdle_negbin_count_score_cpp`,
    `get_cpoisson_combined_score_cpp` in the class's own treated-minus-control orientation) to 1e-7..1e-9; ZIP / ZINB
    per-unit count and zero eta-derivatives against numeric ones; the marginal direction against a numeric gradient of
    the marginal mean contrast; another w gives identical r (all eight Bernoulli classes; KK: flips within pairs and a
    redrawn reservoir); replay refusal (KK21, KK21stepwise); p-values equal a hand computation on supplied draws (verb
    and old method); delta / transform refusals; a low-mean data set (76% zeros) gives finite scores and p-values for
    all eight. Null size (300 reps, n = 50, zero-heavy NB-type DGP for the Bernoulli classes, KK14 Poisson for KK,
    r = 199, alpha 0.05 / 0.10) and cor(score p, refit p) over 25 data sets with effects 0 to 0.6, with the median
    seconds per p-value (score / refit): Poisson / quasi / robust (same data, same scores) 0.067 / 0.100,
    0.991, 0.03 s / 0.31 s; NegBin 0.057 / 0.103, 0.991, 0.05 / 0.54; hurdle Poisson 0.033 / 0.087, 0.982, 0.03 / 0.94;
    hurdle NB 0.047 / 0.083, 0.984, 0.08 / 10.96 (140x); ZIP 0.043 / 0.097, 0.900, 0.08 / 2.75; ZINB 0.043 / 0.100,
    0.890, 0.07 / 2.77; KK conditional Poisson 0.073 / 0.127, 0.977, 0.06 / 0.65 (a 1,500-rep follow-up on fresh seeds gave 0.047 / 0.096, so the 300-rep 0.127 was noise; MC SE ~0.008 at 0.10). No NA p-value in
    any run. Marginal estimands (DECISION-v1.1.0-TODO-300n): against the refit marginal estimate the as-built gradient
    direction agrees only at cor 0.59 (hurdle) / 0.65 (ZIP), an information-weighted direction at 0.997 / 0.94.
    TODO-13 needs (count, the rounded log shift, DECISION-v1.1.0-TODO-300f): under H_delta the imputed control counts
    y0(delta) = y for controls and round(y exp(-delta)) for treated units (the default CI's
    `shift_randomization_responses(inverse = TRUE)`) are w-free given the observed data, so one null fit per delta on
    y0 serves every redraw (T(w*) = sum w*_i r_i(delta)); the hook takes `delta` (`rand_score_hook_takes_delta()`) and
    the cache key carries it. Approximate as documented: rounding is not invertible (round(round(y e^-d) e^d) != y in
    general) and zeros never move, so y0 is a step function of delta and so is the p-value: bracket and bisect on the
    step points, no closed form. Two-part classes: the count-part estimand only (the zero part's data never move under
    the shift, so its null fit is the same for every delta); KK conditional Poisson: impute both pair members.
  - DECISION-v1.1.0-TODO-300n (b) implemented 2026-12-06 (agent; C++ source + R comments + roxygen, no rebuild, Rd not
    regenerated, export signature unchanged so no `compileAttributes()`): `count_null_unit_scores_cpp(direction =
    "marginal")` now returns r = (a_count / I_count) count + (a_zero / I_zero) zero, I each part's per-unit expected
    information of its eta at the null fit summed over all units (w-free; hurdle: (1 - p) lambda g'(lambda) and
    p (1 - p), so a_count / I_count = 1 / n; ZIP: closed forms in the source), and also returns `gradient` (a) and
    `information` (I_count, I_zero, I_cross); a part with information at rounding level (zero part at the -40
    boundary) gets weight 0. ZIP cross-part information not used (diagonal weights, as ruled): on 25 data sets (n = 60,
    Bernoulli, treatment lowering P(Y = 0) and raising the rate, effect 0 to 0.4, the same 199 draws) cor with the
    refit marginal p-value: hurdle raw gradient 0.52, weighted 0.994 (cross term is 0); ZIP raw 0.71, diagonal 0.921,
    2x2 block inverse 0.918, so the block inverse buys nothing (the decision's script run, other draws: 0.997 / 0.94).
    Rejection at 0.05 (weighted / refit): hurdle 0.16 / 0.16, ZIP 0.16 / 0.20. Null size under `marginal_mean_diff`
    (300 reps, n = 50, the zero-heavy DGP, r = 199, alpha 0.05 / 0.10): hurdle 0.053 / 0.110, ZIP 0.060 / 0.127 (MC SE
    ~0.017 at 0.10; the test is exact by construction), no NA. Tests (`sourceCpp` swap, 2 cores):
    `test-randomization-score-statistic-count.R` 163/0/0 with the slow tests (new: gradient vs numeric, information vs
    an expectation summed over y, weights, kernel-score identity with the weights, w-invariance of r / weights /
    information under the marginal estimand, marginal null size for both classes).
  - Left: (1) the owner's build must land the two exports (until then the score statistic of these nine classes is NA
    with "null fit unavailable", by design, DECISION-v1.1.0-TODO-300b); then rerun the new test file without the swap.
    (2) Done: DECISION-v1.1.0-TODO-300l ruled and implemented (both classes retagged `log_rate_ratio_conditional`,
    owner 2026-12-06); -300n ruled and implemented (above). Capability matrix regeneration pending (drift check). (3) Rd regeneration (v1.1.0-TODO-299 Phase 4 roxygenize). (4) Re-time the real-data null wave
    (v1.1.0-TODO-271, `hnp::cbb`) once the build is in: it needs the exports.
  - Closed 2026-12-06: the owner's 19:03 build exports `count_null_unit_scores_cpp` (with the -300n weights) and
    `kk_cpoisson_null_unit_scores_cpp`; without the swap (NOT_CRAN=true) the count test file passes 163/0/0.
    Size follow-up (2,000 reps, ZIP under `marginal_mean_diff`, zero-heavy DGP, n = 50, r = 199): 0.055 / 0.104.
    Capability matrix regenerated for the -300l retag. `hnp::cbb` re-timing: see v1.1.0-TODO-271.
- [x] TODO-6: **Ordinal** (1 week). Proportional odds and the other cumulative links (probit, cloglog, cauchit, partial
  PO), adjacent-category, stereotype, continuation ratio; ridit / Jonckheere-Terpstra / paired sign are rank tests
  already and are left as they are.
  - Done 2026-12-06 (agent, owner request; R + C++ source, no rebuild, Rd not regenerated). Hook
    `private$rand_score_residuals()` on `InferenceOrdinalPropOddsRegr`, `InferenceOrdinalOrderedProbitRegr`,
    `InferenceOrdinalCloglogRegr`, `InferenceOrdinalCauchitRegr` (cumulative link: r_i = (f(z_{i,y-1}) - f(z_{i,y})) /
    P(Y_i = y_i), the derivative of unit i's log-likelihood in its linear predictor, in the reported sign; the cloglog
    kernel's +x'b is negated), `InferenceOrdinalPartialProportionalOddsRegr` (treatment parallel; with `nonparallel`
    the null fit keeps one coefficient per threshold for those covariates: a new C++ partial-PO null likelihood, not
    VGAM / ordinal, so no refusal is needed), `InferenceOrdinalAdjCatLogitRegr` (r = y - E[Y] on the category codes),
    `InferenceOrdinalContRatioRegr` (r = sum over the unit's continuation rows of 1{y > j} - mu_j),
    `InferenceOrdinalStereotypeLogitRegr` (DECISION-v1.1.0-TODO-300g, both branches, below), `InferenceOrdinalGCompMeanDiff`
    (the PO score: at beta_T = 0 the marginal mean difference is 0 for every (alpha, gamma), so its gradient is along
    beta_T; checked numerically with the class's own `compute_md_gradient()`) and `InferenceOrdinalKKCondAdjCatLogitRegr`
    (the class's conditional adjacent-category likelihood with beta_T = 0 on the observed pairs, layout from the design
    structure as DECISION-v1.1.0-TODO-300k: only pairs whose units are in adjacent categories are informative, one
    logistic row each, lower-indexed unit first, no intercept, covariate differences; those units get +-(y01 -
    expit(eta_k)), every other unit 0; reservoir units are singleton strata in the class's own fit, so they carry no
    information there either). Ridit / JT / paired sign refuse (-300d, tested); KK GLMM / GEE / CLMM left to TODO-9.
    Null fits (rule 3): every term with w removed; null design = the class's covariates reduced to full rank with an
    intercept (`count_rand_score_null_design()`, w-free) minus that intercept, centred and scaled (scores invariant).
    The class's kernel fits the null model as a start (stereotype: cold fit, the adjacent-category start with gamma
    fixed at 0, and `.stereotype_multistart_candidates()`); the C++ core polishes every start by damped Newton
    (Levenberg-Marquardt, Armijo backtracking, analytic gradient, central-difference Hessian; lowest polished
    neg-loglik wins). **Convergence tolerance** (gradient of the null log-likelihood, every parameter): converged at
    max |X_null' r| (and every cutpoint / intercept / phi score) <= 1e-10 n; used at <= 1e-6 n (the 300o rule), or when
    every unit score is below 1e-6 (all units separated: scores zeroed, p = 1); otherwise NA "null fit unavailable".
    Scores below 1e-6 are zeroed as in -300o. Typical max |null score| after polishing: 1e-15..1e-9 in 3-5 steps
    (the kernels stop at ~1e-4, v1.0.7-TODO-148; stereotype ~5e-3). DECISION-v1.1.0-TODO-300q (ruled (a), owner 2026-12-06) records these
    calls. **Stereotype rule** ("does not determine phi", DECISION-v1.1.0-TODO-300p, ruled (a), owner 2026-12-06): K >= 3 and (1) no
    covariates, (2) the polished null fit not stationary (> 1e-6 n), (3) its observed information in (alpha, beta,
    interior phi), phi free, not positive definite, or (4) an interior phi_k with standard error > 0.5. Then the "sup"
    statistic U(w)' V^+ U(w) (max over all phi in R^K of the standardized score; U_k = sum_i w_i (1{y_i = k} - p_ik), V =
    sum_i (diag p_i - p_i p_i'), w-free; with no covariates = Pearson X^2 of w by y times n_T n_C / n^2), upper tail, so
    one-sided alternatives refuse (`rand_score_quadratic_requires_two_sided`). K = 2: always the logistic score. Shared
    plumbing touched: `private$compute_score_rand_pval()` accepts a hook result that is an n x q matrix with attribute
    `rand_score_quadratic` (T = ||R' w||^2, cache key prefixed `quadratic|`). R helpers at the end of
    `R/inference_ordinal_ordered_probit.R` (`ordinal_rand_score_*`, `kk_cond_adjcat_rand_score_residuals()`);
    `rand_score_residuals` added to the `provides_private_methods` contracts of the seven ordinal likelihood components
    (`R/contracts_mixins.R`). C++ (new `src/rand_score_ordinal.cpp`, `EDI_CORE_ONLY` cores + thin exports; exports for
    the owner's build check: **`ordinal_null_unit_scores_cpp`** (models "cumulative" with links logit / probit /
    cloglog / cauchit and optional `X_nonparallel`, "adjacent_category", "continuation_ratio"),
    **`stereotype_null_rand_scores_cpp`**, **`kk_cond_adjcat_null_unit_scores_cpp`**). `Rcpp::compileAttributes()` run.
    Roxygen: a "Score randomization test" section on each of the 10 classes. Verb: all 10 get `statistic = "score"` from
    the hook; nine through the family dispatch's direct call (no `type` on their old method), the KK class also through
    `compute_rand_two_sided_pval(type = "score")`. Verified by `sourceCpp` swap under `load_all(compile = FALSE)`, 2
    cores: `test-randomization-score-statistic-ordinal.R` 254/0/0 (pass/fail/skip, slow tests included; without the
    swap 53 results, 0 fail, 12 tests skip "needs the owner's build"); shared plumbing 129/0, continuous 112/0, count
    163/0, incidence 213/0, CLMM replayed pairs 16/0, CLMM score p-value 24/0 (its "other class refuses" check now uses
    `InferenceOrdinalRidit`: PropOdds offers the score). Checks: null fits = `ordinal::clm` (1e-5, all four links), `MASS::polr` (1e-4), partial PO =
    `clm(nominal =)` log-likelihood, adjacent-category / continuation-ratio = `VGAM::vglm(acat / cratio, parallel =
    TRUE)` log-likelihood (1e-6); stationarity under test-only R log-likelihoods; per-unit scores = numeric derivatives
    of those in each unit's eta (1e-6); sum(w r) = the kernels' total treatment score at (alpha, beta_T = 0, beta)
    (`get_ordinal_regression_score_cpp`, `get_ordinal_probit_regression_score_cpp`, `get_ordinal_cloglog_regression_score_cpp`,
    `get_ordinal_cauchit_regression_score_cpp`, `get_adjacent_category_logit_score_cpp`,
    `get_continuation_ratio_regression_score_cpp`, `get_stereotype_logit_score_cpp`; 1e-8) and, for KK, the class's own
    `collect_discordant_pairs_cpp()` rows; w-invariance (all nine non-KK classes, PPO with `nonparallel`; KK flips
    within pairs and a redrawn reservoir); replay refusal (KK21, KK21stepwise); hand p-values on supplied draws (verb,
    and the KK old method); delta / transform refusals; an empty and a single-unit category, K = 3 and K = 7; KK rows
    separated by the covariates give p = 1. Null size (300 reps, n = 50, Bernoulli, two covariates, KK14 for KK, r =
    199, alpha 0.05 / 0.10), cor(score p, refit p) over 25 data sets with effects 0 to 1.2, median seconds per p-value:

    | Class | size 0.05 / 0.10 | cor | s score / refit |
    |---|---|---|---|
    | PropOddsRegr | 0.053 / 0.120 | 0.998 | 0.056 / 0.75 |
    | OrderedProbitRegr | 0.060 / 0.120 | 0.999 | 0.045 / 0.64 |
    | CloglogRegr | 0.043 / 0.117 | 0.997 | 0.065 / 1.43 |
    | CauchitRegr | 0.063 / 0.120 | 0.973 | 0.063 / 0.80 |
    | PartialPO (`nonparallel = "x1"`) | 0.053 / 0.120 | 0.998 | 0.063 / 12.5 |
    | AdjCatLogitRegr | 0.070 / 0.133 | 0.999 | 0.058 / 0.62 |
    | ContRatioRegr | 0.057 / 0.127 | 0.998 | 0.059 / 0.63 |
    | StereotypeLogitRegr (17% of sets "sup") | 0.060 / 0.117 | 0.894 | 0.066 / 3.34 |
    | GCompMeanDiff | 0.053 / 0.120 | 0.999 | 0.049 / 0.56 |
    | KKCondAdjCatLogitRegr | 0.010 / 0.053 | 0.655 (refit NA in 10 of 25) | 0.034 / 1.05 |

    The nine non-KK classes share data sets and draws, so their size errors are correlated. Follow-up (2,000 reps, same
    DGP, fresh seeds): PropOdds 0.051 / 0.106, AdjCat 0.048 / 0.099, Stereotype 0.047 / 0.095; the 300-rep
    0.12-0.13 at 0.10 were noise. KK conditional adjacent-category is conservative: at n = 50 only ~5-8 pairs are in
    adjacent categories, so T takes few values and ties (counted in both tails) are common; its refit statistic is NA
    in 10 of 25 agreement sets (too few discordant rows).
  - Left: (1) the owner's build must land the three exports (until then the score statistic of these ten classes is NA
    with "null fit unavailable", by design, DECISION-v1.1.0-TODO-300b); then rerun the new test file without the swap.
    (2) Done: DECISION-v1.1.0-TODO-300p and -300q ruled (a), as built (owner 2026-12-06). (3) Rd regeneration (v1.1.0-TODO-299 Phase 4 roxygenize).
  - Closed 2026-12-06: the owner's 22:44 build exports `ordinal_null_unit_scores_cpp`, `stereotype_null_rand_scores_cpp`
    and `kk_cond_adjcat_null_unit_scores_cpp`; without the swap (NOT_CRAN=true) the ordinal test file passes 254/0/0,
    CLMM score p-value 24/0, shared plumbing 129/0. The owner regenerated the Rd at 22:39 (38 Rd files carry the
    "Score randomization test" section).
- [x] TODO-7: **Proportion** (3-5 days). Beta, fractional logit, zero-one-inflated beta (rule 4), proportion
  quantile regression.
  - Done 2026-12-07 (agent, owner request; R + C++ source, no rebuild, Rd not regenerated). Hook
    `private$rand_score_residuals()` (class-level private, so no component contract changes) on
    `InferencePropBetaRegr` (beta regression without w, phi estimated in the null fit, on the response the class fits:
    the Smithson-Verkuilen squeeze when any y is exactly 0 or 1; r_i = phi (y*_i - mu*_i) mu_i (1 - mu_i), y* = logit y,
    mu* = digamma(mu phi) - digamma((1 - mu) phi); single-index, so `marginal_mean_diff` shares the scores),
    `InferencePropFractionalLogit` (Bernoulli quasi-likelihood, 0 / 1 as they are, r = y - mu; the dispersion only
    rescales T), `InferencePropGCompMeanDiff` (the same fractional-logit working-model score: at beta_T = 0 the mean
    difference's gradient is (mean mu (1 - mu)) e_T, checked numerically with `gcomp_fractional_logit_point_estimate_cpp()`),
    `InferencePropZeroOneInflatedBetaRegr` (rule 4; null drops w from all three parts; conditional estimand = the beta
    part's score on the interior units, boundary units 0, as the likelihood factorizes; `marginal_mean_diff` = the
    information-weighted direction of DECISION-v1.1.0-TODO-300n (b): r = (a_b / I_b) u^b + [u^0 u^1] I_01^-1 (a_0, a_1)',
    the zero / one categories' 2 x 2 multinomial information, an empty category left out; cache keyed by estimand; no
    interior response = NA "null fit unavailable"), `InferencePropQuantileRegr` (as `InferenceContinQuantileRegr`, on
    the class's clamped logit(y); hook in the class's own private list, `QuantileRegrSharedPrivate` untouched) and
    `InferencePropKKQuantileRegrOneLik` (as the continuous KK QR on qlogis(y): stacked null on the observed pairs, layout
    from the design structure -300k, pairs at tau != 0.5 refuse with `rand_score_kk_quantile_requires_median` -300i).
    None refuses exact 0 / 1 responses: each scores them as its own model treats them (that, and the ZOIB direction,
    are DECISION-v1.1.0-TODO-300s). The KK proportion GLMM / GEE classes are TODO-9; the IVWC class is legacy. Null
    fits: the class's kernel (`fast_beta_regression_cpp`, `fast_logistic_regression_cpp`) on the w-free null design
    (`count_rand_score_null_design()`; ZOIB: the class's own `build_component_matrix()` covariates for each part, the
    beta part reduced on the interior rows) as start, polished in C++ by damped Newton as TODO-6 / -8 (converged at max
    |null score| <= 1e-10 n, used at <= 1e-6 n or all |r| < 1e-6, |r_i| < 1e-6 zeroed, ZOIB per part before weighting;
    300o / 300q carried over); the ZOIB multinomial null fit is C++ Newton from frequency starts. Quantile null fits are
    quantreg's (-300h). R helpers at the end of `R/inference_proportion_beta.R` (`prop_rand_score_covariates()`,
    `prop_rand_score_beta()`, `prop_rand_score_fractional_logit()`, `prop_rand_score_zoib()`). C++ (new
    `src/rand_score_proportion.cpp`, `EDI_CORE_ONLY` cores `proportion_null_unit_scores_internal()` /
    `zoib_null_unit_scores_internal()` + thin exports; exports for the owner's build check:
    **`proportion_null_unit_scores_cpp`** (models "beta", "fractional_logit"), **`zoib_null_unit_scores_cpp`**
    (directions "conditional", "marginal")); the quantile classes need no new export. `Rcpp::compileAttributes()` run.
    Roxygen: a "Score randomization test" section on each of the six classes. Verb: all six get `statistic = "score"`
    from the hook; five through the family dispatch's direct call (no `type` on their old method), the fractional logit
    also through its private `compute_rand_two_sided_pval_private(type = "score")` (tested). Verified by `sourceCpp`
    swap under `load_all(compile = FALSE)`, 2 cores: new `test-randomization-score-statistic-proportion.R` 149/0/0
    (pass/fail/skip, slow tests included; 140/0 with them skipped; without the swap 45 pass, 10 tests skip "needs the owner's build"); shared plumbing
    141/0, mixin contracts 1675/0, registry drift 5/0, continuous 106/0 (its "proportion QR not offered" check
    removed now that they offer it), KK QR golden 56/0 and the beta / fractional-logit / g-comp / ZOIB / quantile
    tests run all pass. Checks: beta null fits = `betareg` (log-likelihood 1e-8, coefficients 1e-5), fractional logit =
    `glm.fit(quasibinomial)` (1e-8), stationarity (X_null' r = 0), per-unit scores = numeric derivatives of test-only R
    log-likelihoods, sum(w r) = `get_beta_regression_score_cpp` / `get_zero_one_inflated_beta_score_cpp` treatment score
    at the null (1e-7..1e-8; ZOIB marginal: the weights times the three treatment scores); ZOIB multinomial = the class's
    `zoib_weighted_inflation_softmax_fit()`, gradient = numeric gradient of `zoib_marginal_mean_diff_functional()`,
    information / weights = R formulas, one empty category; QR scores = quantreg's dual - (1 - tau) at tau 0.5 / 0.3;
    w-invariance (all five non-KK classes, both estimands where offered; KK flips within pairs and a redrawn reservoir);
    replay refusal (KK21, KK21stepwise); hand p-values on supplied draws (two-sided, both one-sided, ZOIB marginal);
    delta / transform refusals and no score CI yet; responses within 1e-6 of the bounds (phi = 1.5) and 31% exact 0 / 1.
    Null size (300 reps, n = 50, beta responses with mean expit(0.2 + 0.5 x1), phi 12; ZOIB data with 4 zeros and 3
    ones; KK14 for KK; r = 199, alpha 0.05 / 0.10), cor(score p, refit p) over 25 data sets with effects 0 to 1.2 on the
    logit scale, median seconds per p-value:

    | Class | size 0.05 / 0.10 | cor | s score / refit |
    |---|---|---|---|
    | BetaRegr | 0.053 / 0.120 | 0.999 | 0.052 / 0.59 |
    | FractionalLogit | 0.057 / 0.127 | 0.999 | 0.050 / 0.53 |
    | GCompMeanDiff | 0.057 / 0.127 | 0.999 | 0.047 / 0.49 |
    | QuantileRegr | 0.033 / 0.100 | 0.935 | 0.039 / 0.69 |
    | ZeroOneInflatedBetaRegr (conditional) | 0.060 / 0.133 | 0.999 | 0.054 / 1.45 |
    | ZeroOneInflatedBetaRegr (`marginal_mean_diff`) | 0.060 / 0.097 | 0.992 | 0.089 / 1.68 |
    | KKQuantileRegrOneLik | 0.060 / 0.110 | 0.627 | 0.040 / 0.81 |

    No NA p-value in any run. The non-KK classes share data sets and draws, so their size errors are correlated (MC SE
    ~0.017 at 0.10). Follow-up (2,000 reps, same DGPs, fresh seeds, MC SE ~0.007 at 0.10): BetaRegr 0.045 / 0.108, FractionalLogit 0.051 / 0.106, ZOIB conditional 0.051 / 0.108, so the 300-rep 0.12-0.13 at 0.10 were noise. KK QR agrees less with its refit statistic (0.70 for the continuous KK QR in
    TODO-3): rank scores are coarse at n = 50. ZOIB marginal direction study (DECISION-v1.1.0-TODO-300s evidence): cor
    with the refit marginal p-value 0.996 (2 x 2 block, as built), 0.990 diagonal, 0.53 raw gradient, 0.41 beta part
    only.
    TODO-13 needs (logit-shift CI, DECISION-v1.1.0-TODO-300f amended): refuse when any y is exactly 0 or 1
    (v1.0.5-TODO-119; this p-value step does not refuse them). Under H_delta, logit(y_i(1)) = logit(y_i(0)) + delta, so
    each delta imputes both potential outcomes of every unit from the observed y: y_i(0) = expit(logit(y_i) - delta w_i),
    y_i(1) = expit(logit(y_i) + delta (1 - w_i)); y(0) is w-free given the data under the null, so one null fit per delta
    on the imputed y(0) serves every redraw, T(w*) = sum_i w*_i r_i(delta) with r(delta) the null-fit scores of y(0) (the
    hook takes `delta`, the cache key carries it; only delta = 0 cached). Beta / fractional logit / g-comp / ZOIB (no 0 /
    1 left, so the ZOIB reduces to its beta part): one polished C++ null fit per delta, r(delta) not linear and T not
    monotone in general, so the bracketing search of the robust classes; quantile classes: the null fit on logit(y) -
    delta w is exactly the additive continuous case (one rq fit per delta, step function, bisect on the step points;
    KK QR keeps tau = 0.5 with pairs). The interval [delta_lo, delta_hi] is reported and mapped to the mean difference
    tau(delta) = mean(y(1) - y(0)) of the imputed potential outcomes, strictly increasing in delta (each unit's
    expit(logit y_i + delta (1 - w_i)) - expit(logit y_i - delta w_i) is increasing), so [tau(delta_lo), tau(delta_hi)]
    (not mapped to the beta / fractional-logit coefficient). Tests: tau monotone, mapped interval against a hand
    inversion, coverage under a constant logit shift, the 0 / 1 refusal.
  - Left: (1) the owner's build must land the two exports (until then the score statistic of the beta, fractional
    logit, g-comp and ZOIB classes is NA with "null fit unavailable", by design, DECISION-v1.1.0-TODO-300b; the two
    quantile classes work now, their exports are in the build); then rerun the new test file without the swap. (2)
    DECISION-v1.1.0-TODO-300s ruled (a), owner 2026-12-07. (3) Rd regeneration (v1.1.0-TODO-299 Phase 4 roxygenize). (4) The
    proportion score CI (TODO-13).
  - Closed 2026-12-10: the owner's build (EDI.so 2026-12-07 11:11) exports every function this phase needs;
    without the swap (NOT_CRAN=true) the proportion test file passes 142/0/0. DECISION-v1.1.0-TODO-300s ruled (a). Rd regeneration is the owner's.
- [x] TODO-8: **Survival** (1 week). Cox PH and stratified Cox (the score is the (stratified) log-rank-type statistic
  from martingale residuals), Weibull, KK Cox / rank-regression classes, dependent-censoring transform (check it offers
  randomization at all: it refuses today).
  - Done 2026-12-06 (agent, owner request; R + C++ source, no rebuild, Rd not regenerated). Family assignment as the
    TODO-2 audit: six classes here; the normal / log-gamma Weibull frailty OneLik classes are in the audit's KK GLMM
    family and are left to TODO-9; `InferenceSurvivalLogRank`, `...GehanWilcox`, `...KMDiff`, `...RestrictedMeanDiff`
    refuse (-300d, tested); the KK rank-regression and the other survival IVWC classes are legacy (out of scope);
    `InferenceSurvivalDepCensTransformRegr` has no randomization p-value (moot). Hook `private$rand_score_residuals()`
    (class-level private, so no component contract changes) on `InferenceSurvivalCoxPHRegr`,
    `InferenceSurvivalKKLWACoxPHOneLik` (its estimate is the marginal Cox fit over every unit; pairs enter only the SE),
    `InferenceSurvivalStratCoxPHRegr` (covariate strata from `compute_survival_strata_ids_cpp()`, other covariates
    linear) and `InferenceSurvivalKKStratCoxPHOneLik` (strata = the design's pairs, the reservoir one more stratum, as
    the class's fit): r_i = the Breslow martingale residual delta_i - exp(eta_i) Lambda_0s(y_i) of the treatment-free
    null partial-likelihood fit. Every Cox class fits Breslow ties (no Efron anywhere in the survival classes), so the
    score uses Breslow; with no covariates T(w) is the log-rank statistic (stratified: the stratified log-rank).
    `InferenceSurvivalWeibullRegr` and `InferenceSurvivalKKWeibullMarginal` (pooled fit, pairs only in the SE): r_i =
    d log L_i / d eta_i at the treatment-free Weibull AFT null fit, (e^z - 1) / sigma for an event, e^z / sigma for a
    right-censored time, the interval form (u_L S_L - u_R S_R) / (sigma (S_L - S_R)) for left- / interval-censored times
    (`InferenceSurvivalWeibullRegr` with general censoring). Rule 3: null design = the class's covariates reduced to full
    rank with an intercept (`count_rand_score_null_design()`, w-free), centred and scaled; every unit enters
    (`InferenceSurvivalStratCoxPHRegr`'s own fit drops strata with one arm or no event and falls back to unstratified on
    fewer than 4 such rows, both w-dependent; the null keeps all units and strata); censoring indicators are data.
    Null fits: the class's C++ kernel on the null design as start (`fast_coxph_regression_cpp`,
    `fast_stratified_coxph_regression_cpp`, `fast_weibull_regression_cpp`, `fast_weibull_regression_general_cpp`),
    polished in C++ by damped Newton exactly as TODO-6 (converged at max |null score| <= 1e-10 n, used at <= 1e-6 n or
    all |r| < 1e-6; |r_i| < 1e-6 zeroed; 300o / 300q carried over); Cox columns aliased with the strata dropped by a
    w-free rank-revealing QR after within-stratum centring. `InferenceSurvivalCoxPHRegr` on left- / interval-censored
    data (icenReg NPMLE, no partial-likelihood score) refuses (`rand_score_cox_requires_right_censoring`, tested). R
    helpers at the end of `R/inference_survival_coxph.R` (`survival_rand_score_null_X()`, `cox_rand_score_residuals()`,
    `strat_cox_rand_score_residuals()`, `cox_rand_score_refuse_general_censoring()`) and of
    `R/inference_survival_weibull.R` (`weibull_rand_score_residuals()`). C++ (new `src/rand_score_survival.cpp`,
    `EDI_CORE_ONLY` cores `cox_null_unit_scores_internal()` / `weibull_null_unit_scores_internal()` + thin exports;
    exports for the owner's build check: **`cox_null_unit_scores_cpp`**, **`weibull_null_unit_scores_cpp`**).
    `Rcpp::compileAttributes()` run. Roxygen: a "Score randomization test" section on each of the six classes. Verb: all
    six get `statistic = "score"` from the hook through the family dispatch's direct call (none has `type` on its old
    method). Verified by `sourceCpp` swap under `load_all(compile = FALSE)`, 2 cores:
    `test-randomization-score-statistic-survival.R` 180/0/0 with the slow tests (176/0 with them skipped; without the
    swap 51 pass, 11 tests skip "needs the owner's build"); shared plumbing 135/0, mixin contracts 1675/0, the KK LWA /
    Weibull / KK-survival-reference / censoring-bounds / strat-Cox-fallback survival tests all pass. Checks: null fits and
    martingale residuals = `survival::coxph(ties = "breslow")` (plain, covariate strata, pair strata) to 1e-7..1e-8, and
    not Efron's on heavily tied times; no-covariate sums = `survival::survdiff` O - E (log-rank and stratified, exact);
    r_j = the numeric derivative of the R Breslow partial log-likelihood in a coefficient on the unit indicator e_j;
    Weibull null fits = `survival::survreg` (log-likelihood 1e-8; also `Surv(type = "interval2")`), r = numeric
    per-unit derivatives of R log-likelihoods; sum(w r) = `get_coxph_score_cpp`, `get_stratified_coxph_score_cpp`,
    `get_weibull_regression_score_cpp`, `get_weibull_regression_general_score_cpp` treatment score at the null (1e-9);
    KK LWA = the marginal Cox residuals, KK Weibull = the pooled Weibull scores; w-invariance (all six; KK flips within
    pairs and a redrawn reservoir); replay refusal (KK21, KK21stepwise); hand p-values on supplied draws (two-sided and
    both one-sided); delta / transform refusals; ~70% censoring, 5 distinct times, a stratum with one event. Null size
    (300 reps, n = 50, Weibull shape 1.5 times, ~30% exponential censoring, x1, x2 and a 3-level covariate s; KK14 for
    the KK classes; r = 199, alpha 0.05 / 0.10), cor(score p, refit p) over 25 data sets with effects 0 to 0.8, median
    seconds per p-value:

    | Class | size 0.05 / 0.10 | cor | s score / refit |
    |---|---|---|---|
    | CoxPHRegr | 0.037 / 0.077 | 0.995 | 0.096 / 0.85 |
    | StratCoxPHRegr | 0.053 / 0.083 | 0.988 | 0.088 / 0.85 |
    | WeibullRegr | 0.040 / 0.090 | 0.994 | 0.086 / 0.78 |
    | KKLWACoxPHOneLik | 0.027 / 0.083 | 0.995 | 0.083 / 0.68 |
    | KKStratCoxPHOneLik | 0.037 / 0.087 | 0.993 | 0.073 / 1.02 |
    | KKWeibullMarginal | 0.023 / 0.080 | 0.997 | 0.061 / 0.77 |

    No NA p-value in any run (size or agreement). The six classes per design share data sets and draws, so their size
    errors are correlated; MC SE ~0.013 at 0.05 with 300 reps. Follow-up on fresh seeds (500 reps, same DGP): KK LWA
    0.038 / 0.090, KK Weibull 0.034 / 0.096, so the 300-rep 0.027 / 0.023 at 0.05 were noise (the test is exact by
    construction; slightly conservative at 0.05 through ties counted in both tails is possible at n = 50).
    TODO-13 needs (Weibull log-time shift, DECISION-v1.1.0-TODO-300f; Cox classes stay at delta = 0, log HR has no
    sharp null): under H_delta the imputed control times y0 = y exp(-delta w) (event and censoring times alike,
    indicators unchanged) are w-free given the observed data, so one null Weibull fit on y0 serves every redraw:
    T(w*) = sum w*_i r_i(delta); the hook takes `delta` and the cache key carries it. General censoring: the treated
    units' y_L / y_R are rescaled the same way, i.e. the bounds `randomization_null_censoring_bounds(w_new = 0, ...)`
    already computes for the default statistic's template (the per-draw re-imposition of the shift that the default
    statistic needs is not needed for the score: nothing is refit per redraw). Shifting log y is not a reparametrization
    of the null fit (sigma and the censoring pattern on the log scale stay, the treated units move), so r(delta) is not
    linear and T(delta) not monotone in general: bracketing search with one polished null fit per delta (the robust-class
    route). `InferenceSurvivalKKWeibullMarginal` the same (pooled fit). Tests: coverage under a true log-time shift with
    censoring shifted alongside, interval-censored data through the null bounds, and the hand inversion.
  - Left: (1) the owner's build must land the two exports (until then the score statistic of these six classes is NA
    with "null fit unavailable", by design, DECISION-v1.1.0-TODO-300b); then rerun the new test file without the swap.
    (2) DECISION-v1.1.0-TODO-300r ruled (a), owner 2026-12-07. (3) Rd regeneration (v1.1.0-TODO-299 Phase 4 roxygenize). (4) The
    Weibull score CI (TODO-13).
  - Closed 2026-12-10: the owner's build (EDI.so 2026-12-07 11:11) exports every function this phase needs;
    without the swap (NOT_CRAN=true) the survival test file passes 182/0/0. DECISION-v1.1.0-TODO-300r ruled (a). Rd regeneration is the owner's.
- [x] TODO-9: **KK GLMM / GEE / compound classes** (1-2 weeks). Posterior-mean scores for the random-intercept GLMMs as in
  KK CLMM; GEE working scores; the pairs + reservoir compound classes score their combined likelihood. Rule 3 matters
  most here.
  - Done 2026-12-07 (agent, owner request; R + C++ source, no rebuild, Rd not regenerated). Hook
    `private$rand_score_residuals()` (class-level private; no component contract changes) on 11 classes; groups /
    clusters are the design's pairs, each reservoir unit its own (pair ids held by other than two units count as
    reservoir), never the realized arms (-300k); null design = the class's covariates reduced w-free with an intercept
    (`count_rand_score_null_design()`), centred and scaled:
    - GEE: `InferenceCountPoissonKKGEE` (Poisson-log), `InferenceIncidKKGEE` (binomial-logit), `InferencePropKKGEE`
      (quasi-binomial): the null GEE solved by Fisher scoring to 1e-10 n from the class's own `gee_pairs_singletons_cpp`
      start, exchangeable alpha re-estimated at each step by `fast_gee.cpp`'s moment estimator (null parameter count);
      r_i = d_i [V_g^-1 (y_g - mu_g)]_i. The KK GEE mixin's `compute_rand_two_sided_pval_private()` (it takes `type`)
      now dispatches `type = "score"` to the shared method.
    - GLMM (posterior-mean scores, GH node count = the class kernel's): `InferenceContinKKGLMM` (Gaussian LMM, ML, closed
      form r = V_g^-1 residuals; additive, so the hook takes `delta` and the score CI works through the TODO-13
      search), `InferenceCountKKGLMM` (Poisson, 60 nodes), `InferenceOrdinalKKGLMM` (cumulative logit, 20 nodes, the KK
      CLMM logit model), `InferenceSurvivalGLMMWeibullFrailtyNormalOneLik` (Weibull AFT, normal frailty on log time, 20).
    - Compound (rule 4: the reported estimand's likelihood): `InferencePropKKGLMM` (pairs exactly 0 / 1 are conditional-
      logit rows in a fixed orientation, +-(y_a - p); every other unit a logistic GH row, 20 nodes),
      `InferenceIncidKKCondLogitGLMMOneLik` (its likelihood is `InferenceIncidKKCondLogitOneLik`'s: reuses TODO-4's
      `kk_clogit_rand_score_residuals()`), `InferenceCountKKHurdlePoissonOneLik` (count part only: zero-truncated GLMM on
      positive matched counts, 7 nodes, entered when more than the coefficient count as the class does, plus Poisson
      reservoir rows; matched zeros score 0), `InferenceSurvivalGLMMWeibullFrailtyLoggammaOneLik` (Clayton-copula
      Weibull AFT; theta at the independence boundary fitted as its limit).
    - `InferenceOrdinalKKGEE` refuses (multgee, no C++ core; rule 5, as the audit): no hook, roxygen says so, tested.
      The KK CLMM classes are unchanged (TODO-1). IVWC classes out of scope.
    Null fits (DECISION-v1.1.0-TODO-300q / -300o carried over): the core polishes the start by damped Newton
    (analytic gradient, central-difference Hessian) to max |null score| <= 1e-10 n, used at <= 1e-6 n or when every
    |r_i| < 1e-6, scores below 1e-6 zeroed; starts are w-free (the class kernel without a w column where it takes one,
    else the w-free C++ GLM fit of the same rows); GH cores carry the GLMM engine's soft barrier on log s (|log s| > 5),
    so a variance at the boundary stops near log s = -5 with GLM-like scores. Never glmmTMB / geepack. R helpers at the
    end of `R/inference_mixin_kk_glmm_shared.R` (`kk_mixed_rand_score_layout()`, `kk_mixed_rand_score_null_X()`,
    `kk_gee_rand_score_residuals()`, `kk_lmm_rand_score_residuals()`, `kk_poisson_glmm_rand_score_residuals()`,
    `kk_ordinal_glmm_rand_score_residuals()`, `kk_prop_glmm_rand_score_residuals()`,
    `kk_hurdle_onelik_rand_score_residuals()`, `kk_weibull_frailty_rand_score_residuals()`,
    `kk_clayton_rand_score_residuals()`; frailty classes refuse general censoring,
    `rand_score_frailty_requires_right_censoring`). C++ (new `src/rand_score_kk_mixed.cpp`, `EDI_CORE_ONLY` cores
    `kk_gee_null_unit_scores_internal()`, `kk_lmm_null_unit_scores_internal()`, `kk_glmm_null_unit_scores_internal()`,
    `kk_clayton_null_unit_scores_internal()` + thin exports; exports for the owner's build check:
    **`kk_gee_null_unit_scores_cpp`**, **`kk_lmm_null_unit_scores_cpp`**, **`kk_glmm_null_unit_scores_cpp`** (row families
    "poisson", "ztpoisson", "logistic", "cumlogit", "weibull", plus fixed Poisson / conditional-logit rows),
    **`kk_clayton_null_unit_scores_cpp`**). `Rcpp::compileAttributes()` run. Roxygen: a "Score randomization test"
    section on each of the 11 classes and a "not offered" one on `InferenceOrdinalKKGEE`. Verb: all 11 get
    `statistic = "score"` from the hook; six through the family dispatch's direct call, the GEE three, the proportion
    GLMM and the conditional-logit GLMM also through `compute_rand_two_sided_pval(type = "score")` (tested). The other
    family test files' "not offered (TODO-9)" checks were updated. Verified by `sourceCpp` swap under
    `load_all(compile = FALSE)`, 2 cores: new `test-randomization-score-statistic-kk-mixed.R` 235/0/0 with the slow
    tests (222/0 with them skipped; without the swap 51 pass, 15 tests skip "needs the owner's build"); shared plumbing
    152/0, mixin contracts 1675/0, registry drift 5/0, the count / incidence / proportion / survival / ordinal /
    continuous score files 155 / 206 / 140 / 176 / 247 / 106, 0 failures (slow skipped), CLMM replayed pairs 16/0, CLMM
    score p-value 24/0, KK GEE fallback / separation / constant-response and GLMM C++ equivalence tests pass. Checks: GEE
    null fits = `geepack::geeglm(corstr = "fixed")` at the null alpha (1e-7), r = the R estimating function, sum(w r) =
    `gee_pairs_singletons_cpp`'s score at beta_T = 0 with its alpha (1e-9); LMM = `lme4::lmer(REML = FALSE)`; scores =
    numeric derivatives of test-only R GH / LMM marginal log-likelihoods (1e-6); ordinal = `fast_ordinal_clmm_unit_scores_cpp()`
    at the same parameters, `ordinal::clmm`; Poisson GLMM vs `glmer(nAGQ = 25)` and per-pair sums =
    `kk_glmm_cluster_scores_cpp()`; sum(w r) = `get_gaussian_lmm_score_cpp`, `get_poisson_glmm_score_cpp`,
    `get_ordinal_glmm_score_cpp`, `get_clogit_plus_glmm_score_cpp`, `get_hurdle_poisson_glmm_score_cpp` +
    `get_poisson_regression_score_cpp`, `get_weibull_frailty_score_cpp`, `get_clayton_weibull_aft_score_cpp` (1e-8; Clayton
    independence 1e-6; both Clayton branches); w-invariance (flips within pairs, redrawn reservoir; all 11); replay
    refusal (KK21, KK21stepwise); hand p-values on supplied draws (two-sided, greater; old method with `type`); delta /
    transform refusals, LMM delta != 0 = the null fit on y - delta w; all-pairs (`DesignFixedBinaryMatch`) and
    pairs-plus-reservoir layouts; variance at the boundary (no pair effect) for the six GLMM classes. Null size (300
    reps, n = 50, KK14, two covariates, pair effect sd 0.6, r = 199, alpha 0.05 / 0.10), cor(score p, refit p) over 25
    data sets with effects 0 to the family maximum, median seconds per p-value (score / refit):

    | Class | size 0.05 / 0.10 | cor | s score / refit |
    |---|---|---|---|
    | CountPoissonKKGEE | 0.047 / 0.093 | 0.999 | 0.042 / 2.37 |
    | IncidKKGEE | 0.047 / 0.097 | 0.999 | 0.040 / 2.32 |
    | PropKKGEE | 0.047 / 0.083 | 0.999 | 0.039 / 2.14 |
    | ContinKKGLMM | 0.057 / 0.147 | 1.000 | 0.048 / 0.30 |
    | CountKKGLMM | 0.043 / 0.100 | 1.000 | 0.057 / 5.20 |
    | OrdinalKKGLMM | 0.067 / 0.120 | 0.999 | 0.090 / 7.56 |
    | PropKKGLMM | 0.043 / 0.080 | 0.992 | 0.062 / 0.63 |
    | IncidKKCondLogitGLMMOneLik | 0.043 / 0.090 | 0.972 | 0.041 / 0.70 |
    | CountKKHurdlePoissonOneLik | 0.053 / 0.123 | 0.998 | 0.048 / 2.21 |
    | SurvivalGLMMWeibullFrailtyNormalOneLik | 0.037 / 0.067 | 0.995 | 0.057 / 0.68 |
    | SurvivalGLMMWeibullFrailtyLoggammaOneLik | 0.023 / 0.097 | 0.988 | 0.051 / 1.24 |

    No NA p-value in any run. MC SE ~0.013 at 0.05 and ~0.017 at 0.10 with 300 reps. Follow-up (1,000 reps, same DGPs, fresh seeds, MC SE ~0.007 / 0.0095): ContinKKGLMM 0.044 / 0.100, OrdinalKKGLMM 0.053 / 0.095, hurdle OneLik 0.045 / 0.090, Clayton (Loggamma) OneLik 0.060 / 0.117; the 300-rep 0.147 / 0.023 were noise (the test is exact by construction). Score p-values are 6x (LMM) to 80x (ordinal GLMM) faster than the refit statistic at n = 50.
    TODO-13 needs (count, the rounded log shift, DECISION-v1.1.0-TODO-300f): `InferenceCountKKGLMM` and
    `InferenceCountPoissonKKGEE`: under H_delta the imputed control counts y0(delta) (controls y, treated
    round(y exp(-delta))) are w-free given the observed data, so one null fit per delta on y0 with the same pair /
    reservoir layout serves every redraw (T(w*) = sum w*_i r_i(delta)); the hook takes `delta` and the cache key carries
    it. GLMM: the polished Poisson GLMM null fit on y0 (`kk_glmm_null_unit_scores_cpp("poisson", ...)` with y0); GEE: the
    null GEE on y0, alpha re-estimated at that fit (so r(delta) is not linear in delta). y0 is a step function of delta
    (rounding; zeros never move), so is the p-value: bracket and bisect on the step points, approximate as documented.
    The hurdle OneLik class would need the same on its positive matched counts (a count that rounds to 0 leaves the
    truncated part: the row layout then changes with delta, still w-free). `InferenceContinKKGLMM` already takes delta
    (additive, exact); the Weibull frailty OneLik classes (TODO-13's AFT list) need the log-time shift on y0 = y
    exp(-delta w) (censoring times alike) with the frailty / Clayton null fit per delta.
  - Left: (1) the owner's build must land the four exports (until then the score statistic of the ten classes other than
    `InferenceIncidKKCondLogitGLMMOneLik`, whose export is in the build, is NA with "null fit unavailable", by design,
    DECISION-v1.1.0-TODO-300b); then rerun the new test file without the swap. (2) DECISION-v1.1.0-TODO-300t
    (ordinal KK GEE refusal) and -300u (null fits as built) ruled (a), owner 2026-12-07. (3) Rd regeneration
    (v1.1.0-TODO-299 Phase 4 roxygenize). (4) TODO-13 parts above. (5) Calibration probe (TODO-10).
  - Closed 2026-12-10: the owner's build (EDI.so 2026-12-07 11:11) exports every function this phase needs;
    without the swap (NOT_CRAN=true) the KK mixed test file passes 237/0/0. DECISION-v1.1.0-TODO-300t and -300u ruled (a). Rd regeneration is the owner's.
- [ ] TODO-10: **Calibration** (2-3 days). Extend `CAL_EXTRA_PVAL_PROCEDURES$rand_score`
  (`R/dev_tests/calibration/calibration_fast_tier_common.R`) from the four KK CLMM classes to every class that
  offers the score type (from the registry), so size and power of `rand_score` are measured beside `rand` in the next
  campaign. That is the evidence for the default decision below.
  - 2026-12-11 (DECISION-v1.1.0-TODO-300w (c)): the score statistic is now the default, so the harness's `rand` task
    (the default `edi_randomization()`) runs the score wherever it is offered, and `rand_score` duplicates it. For the
    power comparison this TODO now needs the refit statistic as its own calibration-only procedure
    (`edi_randomization(statistic = "estimate")`, e.g. `rand_refit` in `CAL_EXTRA_PVAL_PROCEDURES`,
    `calibration_fast_tier_common.R`) and `rand_score` retired or kept as an alias. Its result is the revisit point of
    DECISION-v1.1.0-TODO-300w: a family where the score has less power than refit goes back to the refit default.
  - 2026-12-31 (Claude): built as a stand-alone paired study instead of a harness procedure,
    `R/dev_tests/calibration/compare_rand_score_refit_power.R`: both statistics on the same data and the same redraws,
    so the comparison is on the discordant pairs (exact McNemar) and needs far fewer replicates than two separate
    rejection rates. 66 classes, `~ 1` and `~ .`, n = 50, the study's 50%-power effect, 199 redraws. The local
    run of 2026-12-31 stopped with its session at 200-210 pairs per cell and its rows were lost; interim reading: power
    about equal overall, score 5-8 points lower for the four quantile-regression classes with `~ 1`. Redone on GitHub
    runners by `.github/workflows/rand-score-refit-power.yml` (1,000 pairs per cell); results and the per-family
    verdict to be added here.
- [x] TODO-11: **Default statistic (owner decision after TODO-10).** Per family, whether `type = "score"` becomes the
  default randomization statistic. DECISION-v1.1.0-TODO-267's revisit rule applies: only where calibration shows size
  and power at least as good as the refit statistic. A default change is a documented default change (NEWS, the D2
  numerical-equivalence rule does not cover a different statistic). If adopted, calibration can drop the refit `rand`
  procedure for those classes, which removes most of the randomization share of campaign CPU.
  - Decided 2026-12-11 (owner): (c) score is the default everywhere it runs, now, ahead of TODO-10; TODO-10's power study is the revisit point; see [DECISION-v1.1.0-TODO-300w](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-300w).
- [ ] TODO-12: **Studentized score (weak null)**, optional. T(w) divided by a robust SE of sum_i w_i r_i (linear in w, so
  cheap) makes the test valid for the weak null of zero average effect, not only the sharp null (owner rulings
  DECISION-v1.1.0-TODO-289 / -289b: studentizing needs a robust SE, not a model SE). Depends on the C++ robust-variance
  machinery of `hc_sandwich_standard_errors_all_classes.md`.
- [x] TODO-13: **Score-based randomization CI for additive families**, required (owner 2026-12-03: "TODO13 is not
  optional"). Continuous classes plus the four Weibull AFT survival classes (`InferenceSurvivalWeibullRegr`,
  `InferenceSurvivalKKWeibullMarginal` and the normal / log-gamma frailty OneLik classes) on the log-time shift
  ([DECISION-v1.1.0-TODO-300f](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-300f), owner 2026-12-06: "include the log-time shift for rand ci's"): one null fit per delta, so a CI search costs
  one fit per step instead of a full refit set. Survival tests cover censoring under the shift and general censoring
  through `randomization_null_censoring_bounds()`; built after the survival family's p-value step (TODO-8).
  Proportion classes (amended [DECISION-v1.1.0-TODO-300f](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-300f), owner 2026-12-06): `InferencePropBetaRegr`,
  `InferencePropFractionalLogit`, `InferencePropZeroOneInflatedBetaRegr`, `InferencePropGCompMeanDiff`,
  `InferencePropQuantileRegr`, `InferencePropKKQuantileRegrOneLik`, on the logit-shift null. Each delta imputes both
  potential outcomes, the null fit runs on the imputed y(0), and the delta interval maps to a mean-difference interval
  [tau(delta_lo), tau(delta_hi)], tau(delta) = mean(y(1) - y(0)) (strictly increasing). No mapping to the beta /
  fractional-logit coefficient. Refused with exact 0/1 responses (v1.0.5-TODO-119). Built after the proportion
  family's p-value step (TODO-7). Tests: tau monotone in delta; mapped interval against a hand inversion; coverage
  by simulation under a constant logit shift; the 0/1 refusal.
  Count classes (amended again, same decision, owner 2026-12-06): `InferenceCountPoisson`, `QuasiPoisson`,
  `RobustPoisson`, `NegBin`, `KKCondPoissonOneLik`, `CountKKGLMM`, `CountPoissonKKGEE`, and the hurdle /
  zero-inflated classes (count-part estimand), on the default CI's rounded log shift y(1) = round(y(0) exp(delta)).
  delta is the log rate ratio (exact before rounding); documented as approximate (rounding; zeros never move).
  Built after the count family's p-value step (TODO-5). Tests: coverage by simulation at low and moderate means,
  including a zero-heavy case, reported, not asserted to nominal.
  - Continuous part done 2026-12-06 (agent, owner request; R + C++ source, no rebuild, Rd not regenerated). Classes:
    `InferenceContinOLS`, `InferenceContinLin`, `InferenceContinRobustRegr`, `InferenceContinQuantileRegr`,
    `InferenceContinKKOLSOneLik`, `InferenceContinKKRobustRegrOneLik`, `InferenceContinKKQuantileRegrOneLik`. Their
    `rand_score_residuals(delta = 0)` hooks now take delta (null fit on y - delta w; only delta = 0 cached); a class
    whose hook has no `delta` formal (KK CLMM, the toy hooks) keeps the delta = 0 refusal and refuses the CI
    (`rand_score_ci_requires_additive_shift`). `compute_score_rand_pval()` accepts delta != 0 for the additive classes
    (cache key carries delta; transforms still refused); its draw handling moved to `private$rand_score_draw_matrix()`,
    shared with the CI. CI: `private$compute_score_rand_confidence_interval()` -> `rand_score_confidence_interval()`
    (`R/EDI/R/inference_all_abstract_rand.R`), one draw matrix for every delta (replay designs refused, -300e), all r
    draws per delta. Least squares (hook `rand_score_delta_slope()` = M w): closed form in C++, exact acceptance set
    by sweeping the B crossing points, hull reported (+-Inf when unbounded). Robust / QR / KK robust / KK QR: one null
    fit per delta, outward doubling search from the estimate with a two-step look-ahead, bisection to
    `pval_epsilon` x SE guess, rejected end reported (KK QR keeps the tau = 0.5 refusal). Dispatch:
    `compute_ci(edi_randomization(statistic = "score"))` (the verb now offers "score" for `ci` where the hook takes
    delta; straight to the private method, with the verb's permutations; records its delta = 0 score draws) and
    `InferenceRandCI$compute_rand_confidence_interval(type = "score")`. **C++ export for the owner's build check:**
    `rand_score_linear_ci_cpp()` (core `rand_score_linear_ci_internal()`, `EDI_CORE_ONLY`-safe, in
    `src/rand_score_continuous.cpp`); no other new export (the per-delta scores reuse `ols_null_unit_scores_cpp()`,
    `robust_null_unit_scores_cpp()`, `quantile_null_rank_scores_cpp()`, `kk_stacked_null_design_cpp()`,
    `kk_stacked_row_scores_to_units_cpp()`; quantreg null fit per delta, -300h). `Rcpp::compileAttributes()` run.
    Roxygen: "Score CI" paragraph in each class's "Score randomization test" section (and the delta != 0 sentence
    rewritten), `@param type` of `compute_rand_confidence_interval()`, registry-generated CI class list in
    `rd_rand_score_statistic_section()`.
    Verification (`sourceCpp` swap of `rand_score_continuous.cpp` under `load_all(compile = FALSE)`, 2 cores): new
    `test-randomization-score-statistic-continuous-ci.R` 157/0/0 (pass/fail/skip; without the swap 0 pass, 10 skip
    "needs the owner's build"); `test-randomization-score-statistic-continuous.R` 112/0/0 with and without the swap (its
    delta-refusal test now checks delta != 0 runs, transforms refused); shared plumbing 107/0; CLMM replayed pairs
    16/0. Closed-form endpoints exact at +-1e-6 against `compute_score_rand_pval(delta)`, closed form vs search within
    0.01, every class within one grid step of brute-force grid inversion.
    Coverage and width (n = 50, t3 errors, effect 0.5, r = 199, alpha 0.05; Bernoulli for the four model classes, KK14
    for the KK ones; score coverage over 300 reps, default CI over the first 50; width ratio = median paired
    score / default width on those 50; time per CI):

    | class | score coverage | default coverage (50) | median width score | width ratio | s/CI score | s/CI default |
    |---|---|---|---|---|---|---|
    | OLS | 0.977 | 0.98 | 1.92 | 0.99 | 0.04 | 0.11 |
    | Lin | 0.977 | 0.98 | 1.92 | 0.99 | 0.04 | 0.74 |
    | RobustRegr | 0.953 | 0.96 | 1.65 | 0.98 | 0.09 | 7.4 |
    | QuantileRegr | 0.973 | 0.94 | 1.83 | 1.11 | 0.09 | 9.1 |
    | KKOLSOneLik | 0.950 | 0.98 | 1.96 | 0.98 | 0.03 | 1.4 |
    | KKRobustRegrOneLik | 0.963 | 0.98 | 1.78 | 0.99 | 0.03 | 3.1 |
    | KKQuantileRegrOneLik | 0.960 | 0.94 | 2.04 | 0.99 | 0.06 | 8.6 |

    Left: (1) the owner's build must land `rand_score_linear_ci_cpp()` (until then the least-squares score CI errors
    with the missing symbol; the test file skips); (2) owner decision DECISION-v1.1.0-TODO-300m (CI conventions);
    (3) Rd regeneration (v1.1.0-TODO-299 Phase 4); (4) the AFT, proportion and count parts of this TODO (after TODO-8,
    -7, -5).
  - Survival / proportion / count parts done 2026-12-07 (agent, owner request; R source only, no C++ change, no rebuild,
    Rd not regenerated). Classes (22): survival `InferenceSurvivalWeibullRegr`, `InferenceSurvivalKKWeibullMarginal`,
    `InferenceSurvivalGLMMWeibullFrailtyNormalOneLik`, `InferenceSurvivalGLMMWeibullFrailtyLoggammaOneLik` (log-time
    shift); proportion `InferencePropBetaRegr`, `InferencePropFractionalLogit`, `InferencePropZeroOneInflatedBetaRegr`,
    `InferencePropGCompMeanDiff`, `InferencePropQuantileRegr`, `InferencePropKKQuantileRegrOneLik` (logit shift); count
    `InferenceCountPoisson`, `...QuasiPoisson`, `...RobustPoisson`, `...NegBin`, `...HurdlePoisson`, `...HurdleNegBin`,
    `...ZeroInflatedPoisson`, `...ZeroInflatedNegBin`, `InferenceCountKKCondPoissonOneLik`, `InferenceCountKKGLMM`,
    `InferenceCountPoissonKKGEE` and `InferenceCountKKHurdlePoissonOneLik` (count-part estimand; a hurdle class, so
    included; rounded log shift, approximate). Method: every hook now takes `delta`. Shared R helpers in
    `R/EDI/R/inference_all_abstract_rand.R`: `rand_score_imputed_controls()` (y0(delta) on the response type's shift, the
    default CI's inverse shift at the observed w: survival y exp(-delta w) for event and censoring times, bounds through
    `randomization_null_censoring_bounds(w_new = 0)` under general censoring; count round(y exp(-delta)) on treated;
    proportion expit(logit y - delta w)); `rand_score_at_delta()` (delta = 0: the cached scores as before; delta != 0:
    the family's existing helper runs with private$y, and y_L / y_R, swapped to y0 for the call and restored, cache
    restored, nothing cached; non-conditional estimands refuse delta != 0, `rand_score_shift_requires_conditional_estimand`);
    `rand_score_check_shift_domain()` (exact 0 / 1 proportions: the default CI's classed `edi_rand_ci_exact_zero_one_refused`,
    for the CI and the p-value at delta != 0); `rand_score_logit_shift_mean_difference()` (tau(delta)). The two quantile
    classes pass delta to `continuous_rand_score_cached()` on their logit response (additive there). The null fit per
    delta is the same C++ fit as at delta = 0 (one per delta). `rand_score_confidence_interval()`: the search runs on the
    shift scale (start = the class estimate, log time / log rate / logit; scale sd of log y, log1p y, logit y), the
    two-part count classes report the connected component containing the estimate (fixed se steps, no look-ahead;
    `EDI_RAND_SCORE_CI_CONNECTED_COMPONENT_CLASSES`), an isolated NA p-value (failed null fit) is stepped past / counted
    as accepted in bisection, and `InferencePropGCompMeanDiff` (estimand the mean difference) starts from the arms' mean
    logit difference and reports [tau(lo), tau(hi)] (delta interval in attribute `rand_score_logit_shift_ci`); the
    logit-scale proportion classes report the delta interval (the default CI's scale). Verb: the score CI checks the
    `randomization_test` capability and skips the default CI's scale-mismatch refusal (so the g-comp class gets it; a
    hook without delta is still refused by the `statistic` value check). Owner decision
    [DECISION-v1.1.0-TODO-300v](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-300v) (these
    choices), ruled 2026-12-07: (a) as built, except the three hurdle classes (`InferenceCountHurdlePoisson`,
    `...HurdleNegBin`, `...KKHurdlePoissonOneLik`) refuse the score CI (`rand_score_ci_hurdle_not_supported`,
    `EDI_RAND_SCORE_CI_REFUSED_CLASSES`); the connected component stays for the zero-inflated classes. **No new C++ export, no `compileAttributes()`**; the survival / proportion / KK
    mixed exports of TODO-8 / -7 / -9 (`weibull_null_unit_scores_cpp`, `proportion_null_unit_scores_cpp`,
    `zoib_null_unit_scores_cpp`, `kk_glmm_null_unit_scores_cpp`, `kk_gee_null_unit_scores_cpp`,
    `kk_clayton_null_unit_scores_cpp`) must still land in the owner's build; until then those classes' score CIs are NA
    ("null fit unavailable"); the count classes other than the KK GLMM / GEE ones run on the current EDI.so.
    Roxygen: the delta sentence of each class's "Score randomization test" section rewritten (survival / logit / rounded
    shift, count "approximate") plus a "Score CI" paragraph (22 sections); `edi_randomization()` details: count null
    approximate, score CI where the shift null exists. Tests: new
    `test-randomization-score-statistic-ci-survival-proportion-count.R` 367/0/0 (pass/fail/skip, slow tests included;
    without the swap 9 pass, 10 tests skip "needs the owner's build"): imputation by hand; p(delta) = hand p-value on
    supplied draws for all 22 classes (hook at delta = hook at 0 on a copy holding y0, 1e-8), also through the verb;
    endpoints vs brute-force grid inversion for all 22 (two-part classes: the grid's connected run); censoring times
    shifted with the event times; interval / left / right censoring (bounds = `randomization_null_censoring_bounds()`,
    0 / Inf kept, restored after); tau monotone, limits, hand imputation, g-comp CI = mapped hand inversion and = the
    fractional logit's delta interval; exact 0 / 1 refusal; replay (KK21), transform, marginal-estimand, Cox and KK
    proportion GLMM refusals; verb = private method; coverage (proportion 100 reps, count 60 reps reported); width /
    time vs the default CI. Family files updated (their delta-refusal tests now expect the hooks to take delta): survival
    182/0, count 162/0, proportion 142/0, kk-mixed 237/0 (slow tests included); continuous-ci 157/0, continuous 112/0,
    shared plumbing 152/0, registry drift 5/0, mixin contracts 1675/0, `test-ci-rand.R` 84/0, rand-custom shift 19/0,
    log-hazard / ordinal CI guards 4/0. Not mine (default-statistic paths, untouched): `test-rand-ci-estimand-scale-mismatch-refused.R`
    1 failure + 1 error (`InferenceAllSimpleAverageDiff` refused `randomization_ci`; KK quantile IVWC exact-0/1 message
    lacks "compute_asymp_confidence_interval"), likely pre-existing (not checked against HEAD).
    Coverage and width (n = 50, r = 199, alpha 0.05, `sourceCpp` swap, 2 cores): survival Weibull times with a true
    log-time shift 0.5 and censoring times shifted alongside; proportion beta control outcomes with a constant logit
    shift 0.5 (g-comp truth: the sample tau); count independent Poisson (moderate, mean ~2) or NB size 1 (zero-heavy,
    mean ~0.5, ~65% zeros) with rate ratio exp(0.4), not the rounded null itself; Bernoulli for model classes, KK14 for KK.
    Score coverage over 300 reps; default CI over the first 30 (10 for the slower count classes; zero-heavy: not run);
    width ratio = median paired score / default width; radius = score CIs with an end at the search radius; s/CI =
    seconds per CI (the run's first 14 rows used the search before the NA step-past change, which cannot affect a run
    without NA p-values):

    | class | DGP | score coverage | default coverage (n) | median width score | width ratio | median width default | radius | s/CI score | s/CI default |
    |---|---|---|---|---|---|---|---|---|---|
    | CountHurdleNegBin | moderate | 0.917 | 1.00 (10) | 0.848 | 1.24 | 0.699 | 8 | 0.07 | 114.7 |
    | CountHurdlePoisson | moderate | 0.917 | 1.00 (30) | 0.848 | 1.22 | 0.697 | 6 | 0.20 | 25.9 |
    | CountKKCondPoissonOneLik | moderate | 0.953 | 0.80 (10) | 0.917 | 0.98 | 0.867 | 0 | 0.08 | 6.2 |
    | CountKKGLMM | moderate | 0.957 | 0.80 (10) | 0.848 | 1.01 | 0.850 | 0 | 1.46 | 156.3 |
    | CountKKHurdlePoissonOneLik | moderate | 0.947 | 0.90 (10) | 0.849 | 1.09 | 0.774 | 7 | 0.18 | 22.0 |
    | CountNegBin | moderate | 0.960 | 0.97 (30) | 0.876 | 0.99 | 0.947 | 0 | 0.29 | 87.4 |
    | CountPoisson | moderate | 0.960 | 0.97 (30) | 0.849 | 1.00 | 0.964 | 0 | 0.43 | 10.0 |
    | CountPoissonKKGEE | moderate | 0.953 | 0.80 (10) | 0.848 | 0.83 | 0.850 | 0 | 0.39 | 38.2 |
    | CountQuasiPoisson | moderate | 0.960 | refused | 0.849 | - | - | 0 | 0.10 | - |
    | CountRobustPoisson | moderate | 0.960 | refused | 0.848 | - | - | 0 | 0.12 | - |
    | CountZeroInflatedNegBin | moderate | 0.960 | 1.00 (10) | 0.849 | 1.25 | 0.711 | 1 | 0.14 | 18.6 |
    | CountZeroInflatedPoisson | moderate | 0.960 | 1.00 (10) | 0.849 | 1.33 | 0.759 | 1 | 0.11 | 13.9 |
    | PropBetaRegr | moderate | 0.967 | 0.97 (30) | 0.782 | 1.00 | 0.761 | 0 | 0.11 | 9.4 |
    | PropFractionalLogit | moderate | 0.960 | 0.97 (30) | 0.777 | 0.99 | 0.746 | 0 | 0.09 | 8.3 |
    | PropGCompMeanDiff | moderate | 0.960 | refused | 0.160 | - | - | 0 | 0.08 | - |
    | PropKKQuantileRegrOneLik | moderate | 0.943 | 0.93 (30) | 0.951 | 0.88 | 1.039 | 0 | 0.07 | 13.6 |
    | PropQuantileRegr | moderate | 0.973 | 0.93 (30) | 0.992 | 1.06 | 0.869 | 0 | 0.09 | 12.7 |
    | PropZeroOneInflatedBetaRegr | moderate | 0.967 | 0.97 (30) | 0.781 | 1.00 | 0.757 | 0 | 0.15 | 21.3 |
    | SurvivalGLMMWeibullFrailtyLoggammaOneLik | moderate | 0.977 | 0.97 (30) | 1.085 | 1.00 | 1.093 | 0 | 0.19 | 26.0 |
    | SurvivalGLMMWeibullFrailtyNormalOneLik | moderate | 0.973 | 0.97 (30) | 1.078 | 0.98 | 1.089 | 0 | 1.02 | 15.4 |
    | SurvivalKKWeibullMarginal | moderate | 0.977 | 0.97 (30) | 1.079 | 1.02 | 1.080 | 0 | 0.10 | 10.1 |
    | SurvivalWeibullRegr | moderate | 0.943 | 0.90 (30) | 1.052 | 1.03 | 1.083 | 0 | 0.16 | 10.3 |
    | CountHurdleNegBin | zero-heavy | 0.936 | not run | 19.376 | - | - | 258 | 1.54 | - |
    | CountHurdlePoisson | zero-heavy | 0.943 | not run | 15.888 | - | - | 257 | 0.11 | - |
    | CountKKCondPoissonOneLik | zero-heavy | 0.940 | not run | 2.738 | - | - | 85 | 0.04 | - |
    | CountKKGLMM | zero-heavy | 0.943 | not run | 2.710 | - | - | 81 | 0.89 | - |
    | CountKKHurdlePoissonOneLik | zero-heavy | 0.946 | not run | 21.744 | - | - | 264 | 0.41 | - |
    | CountNegBin | zero-heavy | 0.937 | not run | 2.486 | - | - | 58 | 0.06 | - |
    | CountPoisson | zero-heavy | 0.937 | not run | 2.400 | - | - | 59 | 0.15 | - |
    | CountPoissonKKGEE | zero-heavy | 0.953 | not run | 2.487 | - | - | 58 | 0.23 | - |
    | CountQuasiPoisson | zero-heavy | 0.933 | not run | 2.400 | - | - | 59 | 0.03 | - |
    | CountRobustPoisson | zero-heavy | 0.933 | not run | 2.458 | - | - | 59 | 0.03 | - |
    | CountZeroInflatedNegBin | zero-heavy | 0.936 | not run | 2.458 | - | - | 86 | 0.14 | - |
    | CountZeroInflatedPoisson | zero-heavy | 0.930 | not run | 2.398 | - | - | 112 | 0.29 | - |

    Reading: survival and proportion near nominal and as wide as the default CI at 1/50-1/300 of its time. Count at
    moderate means: one-part classes 0.95-0.96, width = default; the two-part classes 0.92 (hurdle) / 0.96 (ZI), 1.2-1.3x
    the default's width (the rounded null is coarse for a count part). Zero-heavy: coverage 0.93-0.95 but one end often
    at the search radius (58-112 of 300 for one-part / ZI / KK classes, ~260 for the hurdle classes, median width 16-22):
    with most counts 0 the shift cannot be rejected on one side, as the approximate null predicts. Quasi / robust
    Poisson and g-comp have no default randomization CI (refused).
    Left: (1) the owner's build for the TODO-8 / -7 / -9 exports above, then rerun the new test file without the swap;
    (2) done: DECISION-v1.1.0-TODO-300v ruled, hurdle CI refusal implemented 2026-12-07; (3) Rd regeneration (v1.1.0-TODO-299 Phase 4). TODO-13 left unticked until (1) and
    (2): every class in scope is implemented and its tests pass under the swap.

  - Closed 2026-12-10: the owner's build (EDI.so 2026-12-07 11:11) exports every function this phase needs;
    without the swap (NOT_CRAN=true) the survival / proportion / count CI test file passes 358/0/0 (incl. the hurdle refusal test). DECISION-v1.1.0-TODO-300v ruled (a), hurdle classes refuse the score CI. Rd regeneration is the owner's.
## TODO-2 audit (2026-12-06)

Source: `EDI_UNIFIED_CLASS_SUPPORT` (`R/EDI/R/unified_api_class_support_generated.R`, 103 classes) read under
`pkgload::load_all(compile = FALSE)`: 99 have the `randomization_test` capability. Out of scope: the 14 legacy IVWC
classes (`InferenceAllKKMeanDiffIVWC`, `InferenceAllKKWilcoxIVWC`, `InferenceContinKKOLSIVWC`,
`InferenceContinKKQuantileRegrIVWC`, `InferenceContinKKRobustRegrIVWC`, `InferenceCountKKHurdlePoissonIVWC`,
`InferenceIncidKKCondLogitGLMMIVWC`, `InferenceIncidKKCondLogitIVWC`, `InferencePropKKQuantileRegrIVWC`,
`InferenceSurvivalGLMMWeibullFrailtyLoggammaIVWC`, `InferenceSurvivalGLMMWeibullFrailtyNormalIVWC`,
`InferenceSurvivalKKLWACoxPHIVWC`, `InferenceSurvivalKKRankRegrIVWC`, `InferenceSurvivalKKStratCoxPHIVWC`) and
`InferenceRandCustom` (user statistic). No randomization p-value at all: `InferenceIncidExactBinomial`,
`InferenceIncidExactFisher`, `InferenceIncidExactZhang`, `InferenceSurvivalDepCensTransformRegr` (so TODO-8's
dependent-censoring item is moot). That leaves **84 classes**: all-response simple 3, continuous 9, incidence 18,
count 9, ordinal 13, proportion 6, survival 10, KK GLMM / GEE / compound 16.

Column key. "Layout" is `EDI_INFERENCE_LIKELIHOOD_PROPERTIES` (`inference_class_registry.R` ~L1487); "tag" is
`EDI_INFERENCE_ESTIMAND_TAGS` (~L2137). Kernel paths are `R/EDI/src/`. "Per-unit" means a function that returns the
n per-unit treatment scores; only three exist: `fast_ordinal_clmm_unit_scores_cpp()` (`fast_ordinal_clmm.cpp:590`),
`kk_glmm_cluster_scores_cpp()` (`kk_cluster_sandwich.cpp:368`, per deletion unit x parameter for Poisson and
zero-truncated Poisson GLMMs), and the header-only `edi_glm_sandwich::glm_sandwich_parts()` (`glm_sandwich_parts.h`,
`scores` = n x k for logistic / Poisson unit terms; not yet included by any `.cpp`, v1.1.0-TODO-294 work). "Sharp null
at delta != 0" is about TODO-13: "yes" = an additive shift of y (or of log T for an AFT model) that is exactly the
estimand. "No `type`" = the class's `compute_rand_two_sided_pval()` has no `type` argument today (TODO-1 Left (4);
DECISION-v1.1.0-TODO-300c); 36 of the 84 have it. Single-index GLMs: at beta_T = 0 the gradient of a marginal estimand
(`set_estimand("marginal_mean_diff" / "marginal_ratio")`) is proportional to the treatment coordinate, so the score is
the same for every estimand; only multi-part models need a rule-4 direction.

### Class table

| Class | Family | Model; null fit estimates | Reported estimand (rule 4 direction) | Kernel total score; per-unit? | Sharp null at delta != 0 | Notes |
|---|---|---|---|---|---|---|
| `InferenceAllSimpleAverageDiff` | all-response (continuous step) | none: mean difference; null = intercept only | mean difference | none (closed form, r_i = y_i - ybar) | yes (continuous) | Score sum_i w_i (y_i - ybar) equals n_T x default when n_T is fixed; differs only on Bernoulli-type designs. Refuse candidate (DECISION-v1.1.0-TODO-300d). |
| `InferenceAllSimpleMeanDiffPooledVar` | all-response | as above | mean difference | none (closed form) | yes (continuous) | Same as above; no `type`. Refuse candidate (-300d). |
| `InferenceAllSimpleWilcox` | all-response | none: Hodges-Lehmann; rank-sum statistic | HL shift | none | yes (additive shift) | Rank test, native HL kernel already; no `type`. Refuse candidate (-300d). |
| `InferenceBaiAdjustedTKK14` | continuous | none: KK14 paired mean difference, Bai adjusted-t SE | mean difference | none | yes | Default already a linear contrast; requires `nbpMatching`; no `type`. Refuse candidate (-300d). |
| `InferenceBaiAdjustedTKK21` | continuous | as above, KK21 | mean difference | none | yes | As above. |
| `InferenceContinOLS` | continuous | OLS y ~ 1 + w + x; null (1, gamma), sigma^2 | mean difference (beta_T) | none (closed form X'e); native distribution kernel `compute_ols_distr_parallel_cpp` | yes (affine shift class, `EDI_INFERENCE_ADDITIVE_DELTA_SHIFT_CLASSES`) | Cluster designs: CR SE only, scores unaffected. First target for TODO-13. |
| `InferenceContinLin` | continuous | OLS y ~ 1 + w + Xc + w Xc (Lin 2013); null drops w **and** w Xc | mean difference (beta_T) | none (closed form) | yes (affine shift class) | Rule-3 corollary: interactions out of the null fit. |
| `InferenceContinRobustRegr` | continuous | M / MM regression (`fast_robust_regression.cpp:452`); null (1, gamma), scale | mean difference | none; psi(e_i / s) from null fit | yes | Quasi tier (no likelihood); score = sum w_i psi(e_i/s). No `type`. |
| `InferenceContinQuantileRegr` | continuous | linear QR at tau (`quantreg`); null (1, gamma) | QR treatment effect at tau | none; rank score tau - 1{e_i < 0} | yes | Null fit in `quantreg` (Fortran, not EDI C++; rule 5 note). Koenker rank-score test. No `type`. |
| `InferenceContinKKOLSOneLik` | continuous (KK compound) | stacked OLS: pair differences + reservoir; null gamma, sigma_d, sigma_r | mean difference | none (closed form) | yes (affine shift class) | Pair-difference rows: the null fit is invariant to orientation within a pair, so r_a = -r_b = e_ab / sigma_d^2 is w-free. Pairs fixed (rule 3: see design table). No `type`. |
| `InferenceContinKKRobustRegrOneLik` | continuous (KK compound) | stacked robust regression | mean difference | none | yes | As above with psi. No `type`. |
| `InferenceContinKKQuantileRegrOneLik` | continuous (KK compound) | stacked QR (`quantreg`) | QR effect | none | yes | As above with rank scores. No `type`. |
| `InferenceIncidLogRegr` | incidence | logistic; null (1, gamma) | log OR (conditional; marginal RD / RR via `set_estimand`) | `get_logistic_regression_score_cpp` (`fast_logistic_regression.cpp:506`); per-unit in `glm_sandwich_parts.h` | no (0/1) | Separation: score finite. |
| `InferenceIncidProbitRegr` | incidence | probit; null (1, gamma) | probit effect | `get_probit_regression_score_cpp` (`fast_probit_regression.cpp:397`); no | no | |
| `InferenceIncidLogBinomial` | incidence | log-binomial (constrained); null (1, gamma) | log RR | `get_log_binomial_regression_score_cpp` (`fast_log_binomial_regression.cpp:1072`); no | no | Registry: numerical score; feasible region boundary. |
| `InferenceIncidBinomialIdentityRiskDiff` | incidence | identity-binomial (constrained); null (1, gamma) | risk difference (conditional / marginal RD) | `get_identity_binomial_regression_score_cpp` (`:1203`); no | no | Feasible-region boundary. |
| `InferenceIncidModifiedPoisson` | incidence | Poisson working model, log link; null (1, gamma) | log RR | `get_poisson_regression_score_cpp` (`fast_poisson_regression.cpp:413`); per-unit in `glm_sandwich_parts.h` | no | |
| `InferenceIncidRiskDiff` | incidence | linear probability model (OLS); null (1, gamma) | risk difference | none (closed form) | no | |
| `InferenceIncidGCompRiskDiff` | incidence | logistic working model; null (1, gamma) | marginal RD (gradient at null is along beta_T, so logistic score) | logistic, as above | no | No `type`. |
| `InferenceIncidGCompRiskRatio` | incidence | as above | marginal RR (same direction) | logistic | no | No `type`. |
| `InferenceIncidKKGCompRiskDiff` | incidence | all-subject logistic, pair-clustered SE | marginal RD | logistic | no | Model ignores pairs: scores w-free on every design (relevant to -300e). No `type`. |
| `InferenceIncidKKGCompRiskRatio` | incidence | as above | marginal RR | logistic | no | As above. No `type`. |
| `InferenceIncidKKModifiedPoisson` | incidence | Poisson working model, pair-clustered SE | log RR | Poisson | no | Model ignores pairs (-300e). |
| `InferenceIncidKKCondLogitOneLik` | incidence (KK compound) | conditional logistic on discordant pairs + reservoir logistic, shared (beta_T, beta_x) | conditional log OR | logistic (`build_matching_combined_clogit_design_cpp` stacks the parts) | no | Orientation-invariant null fit, as KK OLS. |
| `InferenceIncidWald` | incidence | none: difference in proportions | RD | none | no | Refuse candidate (-300d). |
| `InferenceIncidNewcombeRiskDiff` | incidence | none (Wilson hybrid) | RD | none | no | No `type`. Refuse candidate (-300d). |
| `InferenceIncidMiettinenNurminenRiskDiff` | incidence | none (MN constrained-MLE score CI) | RD | none | no | No `type`. Refuse candidate (-300d). |
| `InferenceIncidCMH` | incidence | none: block-stratified difference (legacy class) | RD | none | no | Uses `get_block_ids()` (pairs on KK designs). Refuse candidate (-300d). |
| `InferenceIncidExtendedRobins` | incidence | none: block-stratified difference (legacy class) | RD | none | no | As CMH. Refuse candidate (-300d). |
| `InferenceIncidKKNewcombeRiskDiff` | incidence | none: pairs + reservoir inverse-variance combination | RD | none | no | IVWC-type compound despite the name. Refuse candidate (-300d). |
| `InferenceCountPoisson` | count | Poisson; null (1, gamma) | log rate ratio (conditional; marginal via `set_estimand`) | `get_poisson_regression_score_cpp` (`:413`); per-unit in `glm_sandwich_parts.h` | no (log shift with rounding is approximate) | Calibration hot spot. |
| `InferenceCountQuasiPoisson` | count | Poisson mean, quasi-likelihood | log rate ratio | Poisson (same score; dispersion cancels in the rank of T) | no | No `type`. |
| `InferenceCountRobustPoisson` | count | Poisson mean, sandwich SE | log rate ratio | Poisson | no | No `type`. |
| `InferenceCountNegBin` | count | NB2; null (1, gamma, log theta) | log rate ratio | `get_negbin_regression_score_cpp` (`fast_negbin_regression.cpp:336`); no | no | theta from the null fit (w-free). Poisson-limit boundary. |
| `InferenceCountHurdlePoisson` | count (two-part) | logistic hurdle + zero-truncated Poisson count part; null drops w from **both** parts | default `conditional` = count-part beta_T (score that coordinate); marginal estimands: gradient of log E[Y] contrast over both parts' w coefficients at the null fit | `get_zero_augmented_poisson_score_cpp` (`fast_zero_augmented_poisson.cpp:396`, `is_hurdle`); no | no | Rule 4. Tag says `log_rate_ratio_marginal` though the default estimand is the conditional coefficient: check the tag in TODO-5. |
| `InferenceCountHurdleNegBin` | count (two-part) | logistic hurdle + truncated NB2 | count-part beta_T (conditional only) | `get_hurdle_negbin_count_score_cpp` (`fast_hurdle_negbin.cpp:952`, count part only); no | no | Rule 4; theta nuisance. |
| `InferenceCountZeroInflatedPoisson` | count (two-part) | logistic inflation + Poisson; null drops w from both parts | as hurdle Poisson | `get_zero_augmented_poisson_score_cpp` (`is_hurdle = FALSE`); no | no | Rule 4; inflation boundary (non-regular). Tag vs default estimand as hurdle Poisson. |
| `InferenceCountZeroInflatedNegBin` | count (two-part) | logistic inflation + NB2 (`fast_zinb.cpp:906`) | count-part beta_T (conditional only) | none (registry: analytic score, numerical information; no exported score) | no | Rule 4; theta + inflation boundary. Needs a score export. |
| `InferenceCountKKCondPoissonOneLik` | count (KK compound) | conditional Poisson in pairs (binomial on y_T given pair total) + reservoir Poisson | conditional log rate ratio | `get_cpoisson_combined_score_cpp` (`fast_cpoisson_combined.cpp:195`); no | no | Orientation-invariant null fit. No `type`. |
| `InferenceOrdinalPropOddsRegr` | ordinal | cumulative logit; null (alpha, gamma) | log OR (proportional) | `get_ordinal_regression_score_cpp` (`fast_ordinal_regression.cpp:92`); no | no (DECISION-v1.1.0-TODO-267b) | No `type`. |
| `InferenceOrdinalOrderedProbitRegr` | ordinal | cumulative probit | probit effect | `get_ordinal_probit_regression_score_cpp` (`fast_ordinal_probit_regression.cpp:43`); no | no | No `type`. |
| `InferenceOrdinalCloglogRegr` | ordinal | cumulative cloglog | cloglog effect | `get_ordinal_cloglog_regression_score_cpp` (`fast_ordinal_cloglog_regression.cpp:80`); no | no | No `type`. |
| `InferenceOrdinalCauchitRegr` | ordinal | cumulative cauchit | cauchit effect | `get_ordinal_cauchit_regression_score_cpp` (`fast_ordinal_cauchit_regression.cpp:40`); no | no | No `type`. |
| `InferenceOrdinalPartialProportionalOddsRegr` | ordinal | partial PO (treatment always parallel) | log OR (proportional) | PO kernel when `nonparallel` is empty; none otherwise (VGAM / `ordinal::clm` fits) | no | Needs a C++ partial-PO core, or refuse when `nonparallel` is non-empty (rule 5). No `type`. |
| `InferenceOrdinalAdjCatLogitRegr` | ordinal | adjacent-category logit | log OR (adjacent category) | `get_adjacent_category_logit_score_cpp` (`fast_adjacent_category_logit.cpp:259`); no | no | No `type`. |
| `InferenceOrdinalContRatioRegr` | ordinal | continuation-ratio logit | log OR (continuation ratio) | `get_continuation_ratio_regression_score_cpp` (`fast_continuation_ratio_regression.cpp:207`); no | no | No `type`. |
| `InferenceOrdinalStereotypeLogitRegr` | ordinal | stereotype logit, phi multiplies beta | stereotype effect | `get_stereotype_logit_score_cpp` (`fast_stereotype_logit.cpp:861`); no | no | **Offered** ([DECISION-v1.1.0-TODO-300g](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-300g), owner 2026-12-06): phi from the null fit with the treatment column dropped (identified through the covariates), r_i = phi_{y_i} - sum_k phi_k p_ik; with no covariates, the maximum standardized score over phi. No `type`. |
| `InferenceOrdinalGCompMeanDiff` | ordinal | PO working model | marginal mean score difference (gradient at null along beta_T: PO score) | PO kernel | no | No `type`. |
| `InferenceOrdinalKKCondAdjCatLogitRegr` | ordinal (KK compound) | conditional adjacent-category logit on pairs (stacked binary expansion) + reservoir | adjacent-category log OR (conditional) | none exported (fits through `expand_adjacent_category_data_cpp` + logistic) | no | Orientation-invariant null fit. |
| `InferenceOrdinalRidit` | ordinal | none: ridit scores | Mann-Whitney effect | `fast_ridit_scores_cpp` (`fast_ridit_analysis.cpp:226`) gives per-unit ridits | no | Rank test; plan already leaves it. No `type`. Refuse candidate (-300d). |
| `InferenceOrdinalJonckheereTerpstraTest` | ordinal | none: JT / Mann-Whitney U | stochastic ordering | none | no | As above. |
| `InferenceOrdinalPairedSignTest` | ordinal | none: paired sign test | sign effect | none | no | As above. |
| `InferencePropBetaRegr` | proportion | beta regression, logit mean; null (1, gamma, log phi) | log OR of the mean (conditional / marginal MD) | `get_beta_regression_score_cpp` (`fast_beta_regression.cpp:291`); no | no (logit-shift of y is a sharp null but not the coefficient) | No `type`. |
| `InferencePropFractionalLogit` | proportion | quasi-binomial logit | log OR of the mean | logistic score kernel (quasi) | no | |
| `InferencePropZeroOneInflatedBetaRegr` | proportion (multi-part) | beta part + zero part + one part; null drops w from all three | default conditional = beta-part beta_T; marginal MD: gradient over the three parts' w coefficients | `get_zero_one_inflated_beta_score_cpp` (`fast_zero_one_inflated_beta.cpp:569`); no | no | Rule 4; inflation boundary. No `type`. |
| `InferencePropQuantileRegr` | proportion | QR on logit(y) (`quantreg`) | QR effect (logit scale) | none; rank scores | no (logit shift of y is a sharp null on that scale) | No `type`. |
| `InferencePropGCompMeanDiff` | proportion | fractional-logit working model | marginal mean difference (logit score at null) | logistic | no | No `type`. |
| `InferencePropKKQuantileRegrOneLik` | proportion (KK compound) | stacked QR on logit(y) | QR effect | none | no | No `type`. |
| `InferenceSurvivalCoxPHRegr` | survival | Cox PH; null gamma (no beta_T) | log HR | `get_coxph_score_cpp` (`fast_coxph_regression.cpp:1023`); no (per-unit = martingale-type score residuals) | no (log HR, `EDI_LOG_HAZARD_RATIO_INFERENCE_CLASSES`) | Interval-censored y goes through `icenReg`: refuse score there unless a C++ score exists. No `type`. |
| `InferenceSurvivalStratCoxPHRegr` | survival | auto-stratified Cox (strata from covariates via `compute_survival_strata_ids_cpp`) | log HR | `get_stratified_coxph_score_cpp` (`:1045`); no | no | Strata are covariate-only, fixed across redraws. No `type`. |
| `InferenceSurvivalWeibullRegr` | survival | Weibull AFT; null (1, gamma, log sigma) | log time ratio | `get_weibull_regression_score_cpp` (`fast_weibull_regression.cpp:525`), general censoring `:692`; no | **yes on log T** (multiplicative time shift = AFT coefficient; the default rand CI already inverts it) | DECISION-v1.1.0-TODO-300f. No `type`. |
| `InferenceSurvivalKKLWACoxPHOneLik` | survival (KK compound) | marginal Cox over pairs + reservoir | log HR | `get_coxph_score_cpp` | no | Model ignores pairs (-300e). No `type`. |
| `InferenceSurvivalKKStratCoxPHOneLik` | survival (KK compound) | Cox stratified by pair + reservoir term | log HR | `get_stratified_coxph_score_cpp` | no | Strata = observed pairs. No `type`. |
| `InferenceSurvivalKKWeibullMarginal` | survival | pooled Weibull AFT, pair-clustered SE | log time ratio | Weibull kernel | yes on log T (-300f) | Model ignores pairs (-300e). No `type`. |
| `InferenceSurvivalLogRank` | survival | none: mean martingale-residual difference (pooled null) | log-rank martingale difference | none (native `fast_logrank_stats_cpp`) | no (registry) | Default is already a score statistic of a w-free null fit. Refuse candidate (-300d). No `type`. |
| `InferenceSurvivalGehanWilcox` | survival | none: Peto-Prentice weighted residual difference | Gehan statistic | none (native) | no (registry) | As log-rank. |
| `InferenceSurvivalKMDiff` | survival | none: KM median difference | median difference | none | no (registry) | No model score; a log-rank score would test another direction. Refuse candidate (-300d). |
| `InferenceSurvivalRestrictedMeanDiff` | survival | none: RMST difference | RMST difference | none | no | As KM. |
| `InferenceContinKKGLMM` | KK GLMM | Gaussian LMM, pair random intercept; null (1, gamma, log sigma_e, log sigma_b) | mean difference | `get_gaussian_lmm_score_cpp` (`fast_gaussian_lmm.cpp:641`); no (closed-form BLUP-weighted residual) | yes | Pairs fixed (rule 3). No `type`. |
| `InferenceCountKKGLMM` | KK GLMM | Poisson GLMM, pair intercept; null (1, gamma, log sigma) | conditional log rate ratio | `get_poisson_glmm_score_cpp` (`fast_poisson_glmm.cpp:530`); per-unit: `kk_glmm_cluster_scores_cpp` (family 0) | no | Sigma boundary. No `type`. |
| `InferenceCountKKHurdlePoissonOneLik` | KK GLMM (two-part) | hurdle-Poisson GLMM, pairs + reservoir | conditional (count-part) log rate ratio | `get_hurdle_poisson_glmm_score_cpp` (`fast_hurdle_poisson_glmm.cpp:653`); per-unit: `kk_glmm_cluster_scores_cpp` (family 1) | no | Rule 4 (count part); null drops w from the hurdle part too. No `type`. |
| `InferenceCountPoissonKKGEE` | KK GEE | Poisson GEE, exchangeable within pairs (`gee_pairs_singletons_cpp`, `fast_gee.cpp:379`) | log rate ratio | none (r_i = [D' V^-1 (y - mu)]_i from the null fit) | no | Working correlation from the null fit (w-free). |
| `InferenceIncidKKGEE` | KK GEE | binomial logit GEE | log OR (marginal) | none | no | As above. |
| `InferenceIncidKKCondLogitGLMMOneLik` | KK compound | conditional logit (discordant pairs) + random-intercept logistic (concordant / reservoir) | conditional log OR | `get_clogit_plus_glmm_score_cpp` (`fast_clogit_plus_glmm.cpp:450`); no | no | Posterior-mean scores for the GLMM part. |
| `InferenceOrdinalKKGLMM` | KK GLMM | cumulative-logit GLMM; null (alpha, gamma, log sigma) | log OR (conditional) | `get_ordinal_glmm_score_cpp` (`fast_ordinal_glmm.cpp:600`); no | no | Same model family as KK CLMM; reuse its posterior-mean core. No `type`. |
| `InferenceOrdinalKKGEE` | KK GEE | local-odds-ratio GEE (`multgee::ordLORgee`) | log OR (proportional) | none (R package fit) | no | No C++ core (rule 5): refuse until one exists. |
| `InferenceOrdinalKKCLMM` | KK GLMM | CLMM logit | log OR (conditional) | **shipped**: `fast_ordinal_clmm_unit_scores_cpp` (per-unit) | no | Score type live (v1.1.0-TODO-267 / TODO-1); returns NA until the owner's build loads the new export (checked below). |
| `InferenceOrdinalKKCLMMProbit` / `Cauchit` / `Cloglog` (3 classes) | KK GLMM | CLMM probit / cauchit / cloglog | link effect (conditional) | shipped, as above | no | As above. |
| `InferencePropKKGLMM` | KK compound | conditional logit + random-intercept logit for proportions | logit effect on the mean (conditional) | `get_clogit_plus_glmm_score_cpp` | no | |
| `InferencePropKKGEE` | KK GEE | quasi-binomial logit GEE | log OR of the mean | none | no | |
| `InferenceSurvivalGLMMWeibullFrailtyNormalOneLik` | KK GLMM | Weibull AFT, normal frailty per pair (treatment column first) | log time ratio | `get_weibull_frailty_score_cpp` (`fast_weibull_frailty.cpp:266`); no | yes on log T (-300f) | No `type`. |
| `InferenceSurvivalGLMMWeibullFrailtyLoggammaOneLik` | KK GLMM | Clayton-copula Weibull AFT on pairs | log time ratio | `get_clayton_weibull_aft_score_cpp` (`fast_survival_models_optim.cpp:524`); no | yes on log T (-300f) | Copula boundary. No `type`. |

### Design table (rule 3)

The score is a fixed function of w when r depends only on y, X and structure that every redraw shares. Only the KK
classes (pairs), CMH / Extended Robins (blocks) and stratified models read design structure; every other class's
scores use y and X only, so for them only the w redraws matter and any design is fine.

| Design | Redraws | Evidence | Score from the observed structure |
|---|---|---|---|
| `DesignFixedBernoulli`, `DesignFixediBCRD`, `DesignSeqOneByOneBernoulli`, `DesignSeqOneByOneiBCRD` | w only | `design_fixed_bernoulli.R:92`, `design_fixed_ibcrd.R:97`, `design_seq_one_by_one_bernoulli.R:93`, `design_seq_one_by_one_ibcrd.R:145` | exact |
| `DesignFixedBlocking`, `DesignFixedOptimalBlocks`, `DesignSeqOneByOneSPBR` | w within fixed blocks / covariate strata | `design_fixed_blocking.R:303` (`block_ra_batch` on `get_block_ids()`), `design_fixed_optimal_blocks.R:278`, `design_seq_one_by_one_spbr.R:156` (strata keys from `Xraw`) | exact (optimal blocks are re-solved only in bootstrap replay, not in randomization draws) |
| `DesignFixedCluster`, `DesignFixedBlockedCluster` | cluster-level w, fixed cluster ids (and blocks) | `design_fixed_cluster.R:126`, `design_fixed_blocked_cluster.R:169` | exact |
| `DesignFixedBinaryMatch`, `DesignFixedMatchingGreedyPairSwitching` | w within fixed pairs (pairs from covariates, `bms$indicies_pairs`) | `design_fixed_binary_match.R:211`, `design_fixed_matching_greedy_pair_switching.R:207` | exact; `generate_permutations()` returns `m_mat = NULL` (checked) |
| `DesignFixedGreedy`, `DesignFixedGreedyDOptimal`, `DesignFixedRerandomization`, `DesignFixedFactorial` | w only; acceptance depends on X only | `design_fixed_greedy.R:170`, `design_fixed_greedy_d_optimal.R:306`, `design_fixed_rerandomization.R:236`, `design_fixed_factorial.R:130` | exact |
| `DesignSeqOneByOneEfron`, `Atkinson`, `PocockSimon`, `Urn`, `RandomBlockSize`, `DesignCustomSequential` | replayed sequential rule, new w per draw; no pairs | `design_seq_one_by_one_abstract.R:419` (generic replay), `..._efron.R:115`, `..._atkinson.R:125`, `..._pocock_simon.R:162`, `..._random_block_size.R:205` | exact (the random-block-size permuted blocks change per draw but only the jackknife reads them) |
| `DesignFixedCustom` | user `draw_assignments()` | `design_custom_extensions.R:23` | exact for the supplied law; an `m_mat` attribute would be caught by the guard |
| `DesignSeqOneByOneKK14` | flip within the observed pairs, coin-flip the reservoir | `design_seq_one_by_one_KK14.R:238` (`generate_permutations_matching_cpp`) | exact |
| `DesignSeqOneByOneKK21`, `condition_on_ws_for_rand_tests = TRUE` (default) | KK14 paired redraw on the observed pairs | `design_seq_one_by_one_KK21.R:467-470` | exact at delta = 0 (weights have no w column, `:459-466`) |
| `DesignSeqOneByOneKK21stepwise`, `TRUE` (default) | KK14 paired redraw | inherits KK21 (`design_seq_one_by_one_KK21_stepwise.R:238-243`) | **approximate**, as the refit statistic (weights use w); not yet said in the score roxygen (follow-up (2)) |
| `DesignSeqOneByOneKK21` / `KK21stepwise`, `FALSE` | full replay, new pairs per draw (`m_mat`, `draw_seeds`) | `design_seq_one_by_one_KK21.R:493-545`; `rand_draws_depend_on_response()` `:475` | **invalid** for pair-reading classes: refused before drawing (`rand_draws_depend_on_delta()`, `inference_all_abstract_rand.R:870`, guard `:1456`). The guard refuses every class there, including those whose scores do not read pairs: DECISION-v1.1.0-TODO-300e. Amended 2026-12-10 (DECISION-v1.0.7-TODO-229): KK21 `FALSE` runs at delta = 0 for every class (observed pairs, replay pairings ignored); KK21stepwise `FALSE` still refused |
| `DesignFixedOptimal`, `ObservationalDesign`, `ObservationalDesignBlocks`, `ObservationalDesignMatching` | no randomization draws | `supports_randomization_draw()` FALSE (`design_fixed_optimal.R:392`, `design_observational.R:90`) | n/a (refused upstream) |

Findings: no invalid case is unguarded. The only draws that carry their own structure are the KK21 / KK21stepwise
replays (the one `m_mat` producer, `inference_all_abstract_rand.R` ~L1543) and user-supplied `m_mat` / `m_vec`; both
are refused. Supplied plain `w_mat`s (even ones replayed on another design) are not refused: the statistic is still a
fixed function of w over the supplied set, and whether that set is the design's law is the caller's responsibility,
as for the refit statistic.

### KK CLMM rule-3 check (run 2026-12-06)

Under `pkgload::load_all("R/EDI", compile = FALSE)` (2 cores), n = 60 ordinal designs, r = 51 (31 for supplied draws),
through the old method, the verb (`compute_pval(edi_randomization(statistic = "score"))`) and the calibration alias
`compute_clmm_score_rand_pval()`:

- KK21 and KK21stepwise with `condition_on_ws_for_rand_tests = FALSE`: NA with `edi_unsupported_procedure`
  (`kk_clmm_score_rand_requires_fixed_pairs`) on all three paths and for all four links.
- KK14, KK21 default, KK21stepwise default, `DesignFixedBinaryMatch`: no refusal. With the loaded `EDI.so` (built
  08:45, before `fast_ordinal_clmm_unit_scores_cpp` was exported) the null fit then fails
  (`kk_clmm_score_null_fit_unavailable`): expected under DECISION-v1.1.0-TODO-300b (no R fallback) until the owner's
  build. With a toy hook (centred y) the same objects return finite p-values (0.19, 0.92, 0.15, 0.46), so the path
  past the guard works.
- Supplied permutations on KK14: `w_mat` list, bare matrix and unnamed list of w vectors run (p = 0.188, identical);
  `w_mat` + `m_mat`, draws with `m_vec`, and draws where only the last carries `m_vec` all refuse. A replay design's
  own `w_mat` with its `m_mat` stripped still refuses (design-level check). `generate_permutations()` returns
  `m_mat = NULL` on KK14 and binary match, non-NULL (with `draw_seeds`) on KK21 `FALSE`.

### Proposed family order (TODO-3..9)

1. **Continuous (TODO-3)** first, as planned: closed-form scores (no kernel work), the TODO-13 CI depends on it, and
   OLS / Lin / KK OLS are already affine-shift classes. Model-free classes per -300d.
2. **Count (TODO-5) before incidence**: largest calibration share (hurdle and zero-inflated ~25% of campaign CPU,
   2-8 ms per redraw), every model but ZINB has an exported total score, Poisson has per-unit terms in
   `glm_sandwich_parts.h`, and it informs v1.2.0-TODO-270's hurdle / ZI steps. Rule 4 needs the tag check noted above.
3. **Incidence (TODO-4)**: kernels for every model class, separation benefit; most incidence rand classes are
   model-free (-300d), so the model part is small.
4. **Ordinal (TODO-6)**: all cumulative links, adjacent-category and continuation-ratio have total scores; partial PO
   with `nonparallel` needs a C++ core or a refusal; stereotype per -300g.
5. **Survival (TODO-8)**: Cox / stratified Cox / Weibull kernels exist; log-rank / Gehan already score-type; KM / RMST
   per -300d; interval-censored Cox (`icenReg`) refuses.
6. **Proportion (TODO-7)**: beta and ZOIB kernels exist; small calibration share.
7. **KK GLMM / GEE / compound (TODO-9)** last, but the costliest refits (largest speedup per p-value, as KK CLMM): the
   CLMM template and `kk_glmm_cluster_scores_cpp` cover the GLMMs; the GEE classes need a working-score export;
   `InferenceOrdinalKKGEE` has no C++ fit.

**Refuse candidates.** No model or no score: the 18 classes marked -300d (refuse: ruled 2026-12-06, owner, [DECISION-v1.1.0-TODO-300d](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-300d)) (simple mean differences, Wilcoxon / HL,
Bai adjusted-t, Wald / Newcombe / MN / CMH / Extended Robins / KK Newcombe risk differences, ridit / JT / sign,
log-rank / Gehan (already score-type), KM median and RMST differences). Stereotype is offered after all (DECISION-v1.1.0-TODO-300g: phi from the treatment-free null fit; max over phi with no covariates). No C++
core: `InferenceOrdinalKKGEE`, partial PO with `nonparallel`, interval-censored Cox. Quantile-regression classes rely on
`quantreg` for the null fit (allowed only if the owner reads rule 5 as covering EDI's own numerics).

## Relation to other work

- **v1.2.0-TODO-270 (native refit loop for the default statistic).** Complementary. The refit loop speeds up the
  default `type = NULL` statistic; this plan adds a statistic that needs no refits. If TODO-11 makes the score the
  default for a family, that family's step in TODO-270 can be dropped. Do TODO-1..5 of this plan before TODO-270's
  TODO-8 / TODO-9 (hurdle and zero-inflated), so that decision is informed first.
- **v1.2.0-TODO-269 (KK GLMM / CLMM fit cost).** Independent: it makes the refit statistic and the model-based tests
  cheaper.
- **v4.0.0 `CPPABI-404`.** The per-unit score cores are R-free and reusable there (forward-compatibility rule 1 of
  `../v4_0_0/migrate_EDI_into_shared_cpp_backend.md`).

## Effort

About 6-10 weeks for TODO-1..10 (one engineer), most of it the per-family C++ per-unit score cores and their tests,
plus TODO-13 (required). TODO-12 is a separate, optional piece.

## Decisions

- TODO-11 (default statistic per family) is the owner's, after TODO-10's calibration evidence; it is raised as a
  `PENDING_DECISIONS.md` entry when TODO-10 has results, not before.
