# `type = "score"` randomization tests for every inference class

Date: 2026-12-02. Owner request: "write a new plan to implement type=score for randomization tests throughout the
inference classes."

Release: v1.1.0 ([v1.1.0-TODO-300](../../future_release_plans/release_v1_1_0.md)); moved from v1.2.0-TODO-271 on
2026-12-03 (owner). Under v1.1.0-TODO-299 (`../v1_1_0/unified_procedure_api.md`) the per-call `type` argument goes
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
   family's p-value step.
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

- [ ] TODO-1: **Shared plumbing** (3-5 days). Move the generic parts of `compute_clmm_score_rand_pval()` into the
  randomization abstract (`private$compute_score_rand_pval()`), with the `rand_score_residuals()` hook, the refusal
  conditions of rules 1-3 and the cache key; dispatch `type = "score"` from the shared `compute_rand_two_sided_pval()`;
  re-point the KK CLMM classes at it with identical results (their existing tests must pass unchanged). Document
  `type = "score"` once in the shared method's roxygen, listing the classes that offer it (generated from the class
  registry, not hand-kept).
- [ ] TODO-2: **Inventory and validity audit** (2-3 days). From the class registry: every class with a randomization
  p-value, its family, its model's parameter vector, its reported estimand, whether its kernel has a total-score
  function, and which designs change structure per redraw (rule 3). Record the table here; it fixes the family order
  below. Check the shipped KK CLMM score type against rule 3.
- [ ] TODO-3: **Continuous** (3-5 days). OLS / Lin (score = treatment contrast of null residuals; existing native OLS
  kernel), robust regression (M-estimator psi residuals), quantile regression (rank-score statistic, Koenker), KK
  continuous classes. Additive family: note what `delta != 0` would need for TODO-13.
- [ ] TODO-4: **Incidence** (3-5 days). Logistic, probit, log-binomial, binomial identity, modified Poisson, g-comp
  (score of the fitted outcome model), KK conditional-logit classes (conditional score). Separation is where the score
  helps most: include a separated data set in the tests.
- [ ] TODO-5: **Count** (1 week). Poisson, quasi- and robust Poisson (same score), negative binomial (theta from the null
  fit), then hurdle Poisson / NB and zero-inflated Poisson / NB under rule 4. These are ~25% of calibration CPU today.
- [ ] TODO-6: **Ordinal** (1 week). Proportional odds and the other cumulative links (probit, cloglog, cauchit, partial
  PO), adjacent-category, stereotype, continuation ratio; ridit / Jonckheere-Terpstra / paired sign are rank tests
  already and are left as they are.
- [ ] TODO-7: **Proportion** (3-5 days). Beta, fractional logit, zero-one-inflated beta (rule 4), proportion
  quantile regression.
- [ ] TODO-8: **Survival** (1 week). Cox PH and stratified Cox (the score is the (stratified) log-rank-type statistic
  from martingale residuals), Weibull, KK Cox / rank-regression classes, dependent-censoring transform (check it offers
  randomization at all: it refuses today).
- [ ] TODO-9: **KK GLMM / GEE / compound classes** (1-2 weeks). Posterior-mean scores for the random-intercept GLMMs as in
  KK CLMM; GEE working scores; the pairs + reservoir compound classes score their combined likelihood. Rule 3 matters
  most here.
- [ ] TODO-10: **Calibration** (2-3 days). Extend `CAL_EXTRA_PVAL_PROCEDURES$rand_score`
  (`R/package_tests/calibration/calibration_fast_tier_common.R`) from the four KK CLMM classes to every class that
  offers the score type (from the registry), so size and power of `rand_score` are measured beside `rand` in the next
  campaign. That is the evidence for the default decision below.
- [ ] TODO-11: **Default statistic (owner decision after TODO-10).** Per family, whether `type = "score"` becomes the
  default randomization statistic. DECISION-v1.1.0-TODO-267's revisit rule applies: only where calibration shows size
  and power at least as good as the refit statistic. A default change is a documented default change (NEWS, the D2
  numerical-equivalence rule does not cover a different statistic). If adopted, calibration can drop the refit `rand`
  procedure for those classes, which removes most of the randomization share of campaign CPU.
- [ ] TODO-12: **Studentized score (weak null)**, optional. T(w) divided by a robust SE of sum_i w_i r_i (linear in w, so
  cheap) makes the test valid for the weak null of zero average effect, not only the sharp null (owner rulings
  DECISION-v1.1.0-TODO-289 / -289b: studentizing needs a robust SE, not a model SE). Depends on the C++ robust-variance
  machinery of `../v1_1_0/hc_sandwich_standard_errors_all_classes.md`.
- [ ] TODO-13: **Score-based randomization CI for additive families**, required (owner 2026-12-03: "TODO13 is not
  optional"). Continuous classes only (rule 2): one null fit per delta, so a CI search costs one fit per step instead
  of a full refit set.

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
