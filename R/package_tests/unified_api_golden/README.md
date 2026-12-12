# Unified procedure API: golden snapshot of the old per-procedure methods

v1.1.0-TODO-299, Phase 0 of
[`unified_procedure_api.md`](../../package_metadata/new_feature_plans/v1_1_0/unified_procedure_api.md).
The refactor replaces about 45 public per-procedure methods (and the `set_testing_type()` /
`set_information_preference()` / `set_estimate_type()` / `set_estimand()` switches) with
`compute_estimate()` / `compute_se()` / `compute_pval()` / `compute_ci()`, and deletes the old methods in
the same release. This folder records what every old public method returns today, so later phases can
show that each new verb call gives the same numbers. Phase 0 changed nothing under `R/EDI/`.

Captured 2026-12-04 from the working tree (EDI 1.0.5, branch `dev-1.0.6`; the git HEAD is stored in
the snapshot's `meta`), loaded with `pkgload::load_all(compile = FALSE)`.

## Files

| File | What |
|---|---|
| `capture_unified_api_golden.R` | **Verb-keyed snapshot (R7, since 2026-12-07)**: translates the 1.0.x corpus into verb calls and runs them. Modes: `plan`, `run`, `rerun`, `redo`, `merge`, `compare` (see "Verb-keyed baseline" below) |
| `capture_unified_api_golden_1_0_x.R` | The Phase 0 capture through the old methods (historical; cannot run after Phase 4, which removed them) |
| `run_unified_api_golden.sh` | Driver of the verb-keyed capture: plan, 2 shards, fresh-process rerun, merge, compare (all pinned to cores 0,1). The 1.0.x driver is in git history |
| `unified_api_golden_verbs.rds`, `unified_api_golden_verbs_cases.csv` | The verb-keyed snapshot and its index (one row per verb call: the call as R code, the resolved-spec key, status, values count, `legacy_case_id`) |
| `unified_api_golden_verbs_vs_1_0_x.csv` | D2 comparison of the verb snapshot with the 1.0.x snapshot, one row per 1.0.x case |
| `plan_verbs.rds`, `work_verbs/` | Run state of the verb-keyed capture |
| `compare_to_unified_api_golden.R` | Comparator for later phases (D2 tolerances), plus `selfcheck` |
| `summarize_unified_api_golden.R` | Prints the coverage tables below from the CSV |
| `unified_api_golden.rds` | The snapshot (xz, ~0.9 MB): `meta`, `designs`, `index`, `cases`, `results`, `rerun_results` |
| `unified_api_golden_cases.csv` | One row per case: id, class, response type, design, method, args, setters, seed, status, condition, elapsed, `rerun`, `nondeterministic` |
| `plan.rds`, `work/` | Run state of the 1.0.x capture (case plan, result chunks, logs); safe to delete |

**Git note.** The repo's `.gitignore` ignores `*.rds` (line 18), so `unified_api_golden.rds` and
`plan.rds` are not picked up by `git add`; committing the snapshot needs `git add -f` (owner's call).
The CSV holds the index but not the values.

## What a case is

A case is one call: (class, response type, fixture design, setters, method, arguments, seed). Every case
runs on a **fresh** inference object, built on a fixture design rebuilt deterministically from a fixed
seed, with the design-level permutation cache cleared. The setters (estimand, estimate_type,
information_preference, testing_type, in that order) are applied, then `set.seed(20261204)` and
`inf$set_seed(20261204)` immediately before the call. So a case does not depend on any other case or on
the order they run in, and a later phase can recompute any single case alone
(`build_golden_case_object()` in the comparator does exactly this).

Recorded per case: status (`ok`, `error`, `timeout`, `timeout_hard`, `unsupported`, `skipped_budget`),
the numeric value(s) and their names (numeric / logical leaves only; list results are walked
recursively; wall-clock fields such as `elapsed_sec` are dropped), condition class and message,
warnings (class: message), `get_nonestimable_reason()` when the object reports nonestimable, and the
elapsed time. `case_id` is the first 16 hex digits of the md5 of the case key, so it is stable across
re-plans (re-planning reproduced all 13,879 ids except the 116 whose arguments were deliberately
changed).

### Corpus

* **Classes:** all 103 exported, non-abstract inference classes in the registry
  (`inference_class_registry_as_list()`), the 14 exported IVWC classes included. `InferenceRandCustom`
  (no registered response type) runs on the continuous fixture with an R statistic
  `function(y, w, dead) mean(y[w == 1]) - mean(y[w == 0])`.
* **Fixtures:** one design per (class, supported response type): 126 fixtures. n = 48, covariates
  `x1 ~ N(0, 1)`, `x2` binary, a 2-level `stratum`; responses: continuous (linear + noise), incidence
  (logistic), count (Poisson, so with zeros), proportion (logit-normal in [0.02, 0.98]), ordinal
  (4 levels, latent logistic), survival (exponential, about 25% right-censored). Candidate designs in
  order: `DesignFixediBCRD`, `DesignFixedBernoulli`, `DesignSeqOneByOneKK14`, `DesignFixedBlocking`
  (KK-only classes: KK14 then KK21; blocking-only: blocking), then uncensored survival / proportion
  with exact 0 and 1 as fallbacks. The first design the class constructs on and gives a finite
  `compute_estimate()` is used (`designs` in the RDS records the choice and why earlier ones failed).
  Used: iBCRD 64, KK14 56, uncensored survival 3 (pooled-variance mean difference, simple Wilcoxon and
  KK Wilcoxon IVWC refuse censoring), Bernoulli 2 (exact Zhang; stereotype logit did not fit on the
  iBCRD fixture), blocking 1 (extended Robins).
* **Calls per fixture** (one factor at a time, not the full Cartesian product):
  * `compute_estimate()`, and under every non-raw `get_supported_estimate_types()` value; under each
    non-raw estimate type also the bootstrap p-value and CI, the randomization p-value and the asymptotic
    p-value (the procedures that read the estimate type).
  * every non-default `get_supported_estimands()` value: estimate, asymptotic CI / p-value, Wald CI,
    bootstrap CI / p-value, jackknife SE, randomization p-value.
  * `compute_asymp_confidence_interval()` (alpha 0.05, 0.1) and `compute_asymp_two_sided_pval()`
    (delta 0, 0.25), then under every non-Wald `get_supported_testing_types()` value (CI at 0.05,
    p-value at delta 0 and 0.25), and under every `get_supported_information_preferences()` value
    (default testing type and score).
  * `compute_{wald,score,lik_ratio,gradient,lik_ratio_bartlett,lik_ratio_bartlett_approx,lik_ratio_bartlett_exact}_{confidence_interval,two_sided_pval}`
    at alpha 0.05 / 0.1 and delta 0 / 0.25; `compute_asymp_log_rank_two_sided_pval_for_treatment_effect()`.
  * parametric bootstrap: `compute_lik_ratio_bootstrap_*`, `compute_param_bootstrap_{estimate,confidence_interval,pval}`.
  * exact: CI and p-value at the defaults and alpha / delta variants, and `type` = Fisher, Binomial,
    Zhang where the class has the `exact_test` capability.
  * randomization: p-value at delta 0 / 0.25 x `alternative` two.sided / greater / less, `type = "Zhang"`
    on incidence, CI at alpha 0.05 / 0.1, `approximate_randomization_distribution_beta_hat_T()`.
  * randomization bootstrap, nonparametric bootstrap, Bayesian bootstrap: CI at alpha 0.05 / 0.1 and
    p-value at delta 0 / 0.25 with the default type, then every type in the class's
    `get_supported_*_{ci,pval}_types()`; `bootstrap_type` within_blocks / resample_blocks for the
    randomization bootstrap and m-out-of-n p-values; the class-specific
    `compute_bootstrap_confidence_interval_{basic,bca,studentized}`.
  * m-out-of-n bootstrap and subsampling CI / p-value, `compute_subsampling_sensitivity()`.
  * jackknife: SE, estimate, bias estimate, Wald CI / p-value (`unit = "auto"`), and the SE for each of
    the 7 other `unit` values.
  * every other public `compute_*` / `approximate_*` method found on the object, at its defaults
    (`approximate_{bootstrap,bayesian_bootstrap,jackknife,m_out_of_n_bootstrap,rand_bootstrap,subsampling}_distribution_beta_hat_T`).
* **Sizes:** B = 49 for every bootstrap-family call (B = 19 for the nested CI types double-bootstrap,
  prepivoted, calibrated), Bartlett-approx B = 49, r = 99 for randomization p-values and CIs, r / B = 49
  for the `approximate_*_distribution_*` calls, `show_progress = FALSE`.
* **Status meanings:** `unsupported` = the method's capability (from `public_methods_for_capability` in
  `contracts_mixins.R`) is not in the live `inf$capabilities()`, so it was not called. `error` = it was
  called and raised a condition; these are snapshot too (the new verbs must refuse the same calls).
  `skipped_budget` = planned but not run for time (see below).

## Cuts made for the time budget

The brief asked for about an hour at 2 cores. What was cut:

1. **Nested bootstrap CI types** (double-bootstrap, prepivoted, calibrated) run at least 25 x 25 refits on
   a 5-point alpha grid whatever B is (`ci_calibrated_bootstrap()`), about 10 s per call on the fastest
   classes. They were captured only for `InferenceAllSimpleMeanDiffPooledVar` (all 6 types),
   `InferenceContinOLS`, `InferenceIncidLogRegr`, `InferenceCountPoisson`, `InferencePropBetaRegr`,
   `InferenceOrdinalPropOddsRegr` and `InferenceSurvivalCoxPHRegr`: 153 cases `skipped_budget` elsewhere.
2. **Per-fixture budget of 150 s** of case time, added 30 minutes into the run when a few classes turned
   out to need 40-670 s per call (negative-binomial and hurdle count models' randomization and Bartlett
   CIs, the KK GLMMs' score / LR CIs, Weibull frailty bootstraps). Cases run in priority order
   (estimates, then asymptotic / likelihood / exact / jackknife, then each resampling family at its
   defaults, then the per-argument variants), so a slow class keeps its most important cases; 931 cases
   on 70 fixtures were `skipped_budget` this way. The fixtures that hit the cap hardest:
   `InferenceOrdinalStereotypeLogitRegr` (144 cases), `InferenceCountKKGLMM` (117),
   `InferenceCountZeroInflatedNegBin` (94), `InferenceOrdinalKKGLMM` (78), `InferencePropKKGLMM` (66),
   `InferenceSurvivalKKRankRegrIVWC` (53), `InferenceOrdinalKKCLMMCauchit` (46),
   `InferenceSurvivalGLMMWeibullFrailtyNormalIVWC` (44). The first ~4,000 cases ran before the cap, so
   the classes that ran early (the all-type classes, continuous, the count GLMs) have full coverage.
   To fill the gaps later: `Rscript capture_unified_api_golden.R redo --ids-file <ids>` (no budget).
3. Not varied at all: `weighting_unit_type` (Bayesian bootstrap), `subsampling_type`, `scaling`, `m` / `b`,
   `transform_responses`, `permutations`, `args_for_type`, `ci_search_control`, `pval_epsilon`,
   `na.rm`, the usable-sample floors, reimputation, interval-censored survival and model formulas.

`setTimeLimit(elapsed = 60)` is set around each call but cannot interrupt native code, so some calls ran
longer than 60 s and still returned `ok`; no case ended `timeout`. A worker stuck in one case is killed
by the driver after 25 minutes and the case recorded `timeout_hard`; none remain (9 cases were
mislabelled that way by a harness crash during the run and were recomputed with `redo`).

## Tolerances (D2) used by the comparator

From the owner's rule D2 (2026-10-15, `new_feature_plans/cross_platform_reproducibility.md`,
"Release-to-release equivalence"), written out in `compare_to_unified_api_golden.R`:

| Output | Rule |
|---|---|
| status, condition (error vs value), number of values, NA / Inf pattern, integer-valued outputs | exact |
| closed-form floats | abs diff <= 1e-10 x max(1, abs(old)) (`pass_closed_tol`) |
| iterative-solver floats | <= 1e-6 x max(1, abs(old)) (`pass_solver_tol`; reported, so each can be checked against that class's documented solver tolerance; 10x the loosest documented tolerance would be 1e-5) |
| Monte Carlo outputs, same seed and B / r | same as above (identical draws), and a p-value may also move by up to 2 steps of 1/(B+1) or 1/(r+1) through near-tied replicates (`pass_mc_tie`); a moved Monte Carlo CI bound is a `fail` to look at |
| old error | new must error too (`pass_both_error`); the condition class may differ (the new verbs raise registry-built classed conditions) and both are reported |
| old `unsupported` | not compared; a new value there is reported `new_supports` |
| old `skipped_budget` / timeouts | not compared |
| `nondeterministic = TRUE` | skipped unless `include_nondeterministic = TRUE` (then compared at the solver tolerance) |

The cross-platform `REPRO_FLOAT_TOL = 1e-8` is not used: this is a same-machine comparison.

## How to compare a later phase

```r
pkgload::load_all("R/EDI", compile = FALSE)
source("R/package_tests/unified_api_golden/compare_to_unified_api_golden.R")
golden = load_unified_api_golden()
cmp = compare_to_unified_api_golden(function(case, inf) {
  # case: class, response_type, design_kind, method, args, setters, seed
  # inf:  fresh object on the same fixture, seed set, old setters NOT applied
  my_old_to_new_call(case, inf)  # e.g. inf$compute_ci(alpha = case$args$alpha, procedure = edi_wald())
}, golden, case_filter = function(case) grepl("^compute_wald_", case$method))
print_golden_comparison(cmp)
```

`Rscript compare_to_unified_api_golden.R selfcheck --n 150` replays the old methods for a random sample
through the same comparator (a sanity check of the harness while the old methods still exist).

## How to regenerate

(The 1.0.x capture below needs the old methods, removed in Phase 4; it is kept as the record of how the
snapshot was made. For the current baseline see "Verb-keyed baseline" at the end.)

```bash
cd R/package_tests/unified_api_golden
rm -rf work plan.rds          # only for a fresh capture; keep them to resume
bash run_unified_api_golden.sh "$PWD" 0.1   # plan -> 2 shards -> 10% rerun -> merge
Rscript summarize_unified_api_golden.R      # tables for this README
```

Each R process is one thread (`OMP/OPENBLAS/MKL_NUM_THREADS=1`, `set_num_cores(1)`,
`set_package_threads(1)`, `inf$num_cores <- 1`), both shards are pinned to cores 0,1 with
`taskset -c 0,1 nice -n 10`, and EDI is loaded with `pkgload::load_all(compile = FALSE)`; nothing is
compiled. Each worker restarts after 15 minutes of work and resumes by `case_id`.
The 2026-12-04 run took 2 h 2 min of wall time for plan + shards + rerun + merge (7,328 s; 3.05 h of
summed case time over the two shards), plus about 10 minutes of `redo` and re-merge.

## Determinism check

`rerun` recomputed a random 10% of the cases that ran (plus every randomization case of
`InferenceContinOLS`, `InferenceContinLin`, `InferenceContinKKOLSOneLik`, `InferenceContinKKOLSIVWC`),
1,126 cases, in fresh processes and in reverse order, and `merge` flags every case whose status,
condition class or values are not bit-identical (timeouts are not compared).

**Result: 1 nondeterministic case of 1,126.** `InferenceContinOLS` `approximate_randomization_distribution_beta_hat_T(r = 49, delta = 0)`:
40 of the 49 draws differ in the last bit (max abs diff 2.8e-15). A follow-up probe built the same case
4 times in one process on fresh objects and got the golden values twice and the rerun values twice,
so the known last-bit nondeterminism in the OLS randomization distribution is **real**, and it is not
only across processes. It is far inside the D2 closed-form tolerance, and the other 72 rerun
randomization-family cases on the four OLS-type classes (p-values, CIs, randomization-bootstrap
p-values / CIs; 62 of them `ok`) were bit-identical. `InferenceContinLin`, `InferenceContinKKOLSOneLik` and `InferenceContinKKOLSIVWC`
distributions were identical in their reruns (one rerun each, so this does not prove they are immune).

## Coverage

13,879 cases on 103 classes, 126 fixtures, 53 public methods. Self-check (`selfcheck --n 150`,
old methods replayed through the comparator): 132 `pass_exact`, 18 `pass_both_error`, 0 fail.

| status | cases |
|---|---|
| ok | 9,119 |
| error (snapshot of a refusal or failure) | 1,444 |
| timeout / timeout_hard | 0 |
| unsupported (capability absent, not called) | 2,232 |
| skipped_budget | 1,084 |

The errors are mostly the classes' own refusals: `bootstrap_type` on a non-blocking design (182),
Bartlett-exact LR not available (144), procedures refused under `estimate_type = "jackknife_bc"`
(~280), jackknife units the design lacks (~200), randomization / randomization-bootstrap at nonzero delta
or as a CI on 0/1 responses (150), m-out-of-n / subsampling helpers that refuse KK designs (150), and
`m must satisfy 5 <= m <= 0.` (56; m-out-of-n with `bootstrap_type = "resample_blocks"` on a design
without blocks, a confusing message worth a look).

Per method (`classes` = classes exposing the method in at least one planned case; `classes_ok` = classes
with at least one `ok` case):

| method | classes | classes_ok | ok | error | timeout | timeout_hard | unsupported | skipped_budget |
|---|---|---|---|---|---|---|---|---|
| `approximate_bayesian_bootstrap_distribution_beta_hat_T` | 97 | 80 | 95 | 0 | 0 | 0 | 9 | 8 |
| `approximate_bootstrap_distribution_beta_hat_T` | 99 | 50 | 64 | 0 | 0 | 0 | 50 | 8 |
| `approximate_jackknife_distribution_beta_hat_T` | 93 | 73 | 88 | 0 | 0 | 0 | 11 | 17 |
| `approximate_m_out_of_n_bootstrap_distribution_beta_hat_T` | 99 | 50 | 64 | 50 | 0 | 0 | 0 | 8 |
| `approximate_rand_bootstrap_distribution_beta_hat_T` | 99 | 50 | 64 | 0 | 0 | 0 | 50 | 8 |
| `approximate_randomization_distribution_beta_hat_T` | 100 | 93 | 116 | 0 | 0 | 0 | 1 | 6 |
| `approximate_subsampling_distribution_beta_hat_T` | 99 | 50 | 64 | 50 | 0 | 0 | 0 | 8 |
| `compute_asymp_confidence_interval` | 103 | 98 | 575 | 0 | 0 | 0 | 10 | 8 |
| `compute_asymp_log_rank_two_sided_pval_for_treatment_effect` | 2 | 2 | 2 | 0 | 0 | 0 | 0 | 0 |
| `compute_asymp_two_sided_pval` | 103 | 98 | 723 | 140 | 0 | 0 | 11 | 12 |
| `compute_bayesian_bootstrap_confidence_interval` | 97 | 81 | 723 | 2 | 0 | 0 | 52 | 121 |
| `compute_bayesian_bootstrap_two_sided_pval` | 97 | 81 | 699 | 2 | 0 | 0 | 52 | 143 |
| `compute_bootstrap_confidence_interval` | 99 | 50 | 608 | 77 | 0 | 0 | 151 | 218 |
| `compute_bootstrap_confidence_interval_basic` | 1 | 1 | 1 | 0 | 0 | 0 | 0 | 0 |
| `compute_bootstrap_confidence_interval_bca` | 1 | 1 | 1 | 0 | 0 | 0 | 0 | 0 |
| `compute_bootstrap_confidence_interval_studentized` | 1 | 1 | 1 | 0 | 0 | 0 | 0 | 0 |
| `compute_bootstrap_two_sided_pval` | 99 | 50 | 435 | 77 | 0 | 0 | 151 | 61 |
| `compute_estimate` | 103 | 103 | 276 | 0 | 0 | 0 | 0 | 0 |
| `compute_exact_confidence_interval` | 103 | 3 | 9 | 6 | 0 | 0 | 242 | 4 |
| `compute_exact_two_sided_pval_for_treatment_effect` | 103 | 3 | 9 | 6 | 0 | 0 | 242 | 4 |
| `compute_gradient_confidence_interval` | 41 | 37 | 74 | 4 | 0 | 0 | 0 | 4 |
| `compute_gradient_two_sided_pval` | 41 | 37 | 74 | 4 | 0 | 0 | 0 | 4 |
| `compute_jackknife_bias_estimate` | 93 | 83 | 98 | 0 | 0 | 0 | 16 | 2 |
| `compute_jackknife_estimate` | 93 | 83 | 98 | 0 | 0 | 0 | 16 | 2 |
| `compute_jackknife_std_error` | 93 | 83 | 591 | 202 | 0 | 0 | 132 | 16 |
| `compute_jackknife_wald_confidence_interval` | 93 | 83 | 196 | 0 | 0 | 0 | 32 | 4 |
| `compute_jackknife_wald_two_sided_pval` | 93 | 83 | 196 | 0 | 0 | 0 | 32 | 4 |
| `compute_lik_ratio_bartlett_approx_confidence_interval` | 41 | 32 | 63 | 12 | 0 | 0 | 0 | 7 |
| `compute_lik_ratio_bartlett_approx_two_sided_pval` | 41 | 31 | 62 | 12 | 0 | 0 | 0 | 8 |
| `compute_lik_ratio_bartlett_confidence_interval` | 41 | 33 | 65 | 12 | 0 | 0 | 0 | 5 |
| `compute_lik_ratio_bartlett_exact_confidence_interval` | 41 | 1 | 2 | 72 | 0 | 0 | 0 | 8 |
| `compute_lik_ratio_bartlett_exact_two_sided_pval` | 41 | 1 | 2 | 72 | 0 | 0 | 0 | 8 |
| `compute_lik_ratio_bartlett_two_sided_pval` | 41 | 32 | 64 | 12 | 0 | 0 | 0 | 6 |
| `compute_lik_ratio_bootstrap_confidence_interval` | 40 | 31 | 61 | 4 | 0 | 0 | 6 | 9 |
| `compute_lik_ratio_bootstrap_two_sided_pval` | 40 | 32 | 64 | 0 | 0 | 0 | 6 | 10 |
| `compute_lik_ratio_confidence_interval` | 41 | 37 | 74 | 4 | 0 | 0 | 0 | 4 |
| `compute_lik_ratio_two_sided_pval` | 41 | 37 | 74 | 4 | 0 | 0 | 0 | 4 |
| `compute_m_out_of_n_bootstrap_confidence_interval` | 99 | 50 | 122 | 0 | 0 | 0 | 95 | 27 |
| `compute_m_out_of_n_bootstrap_two_sided_pval` | 99 | 50 | 125 | 113 | 0 | 0 | 182 | 68 |
| `compute_param_bootstrap_confidence_interval` | 40 | 32 | 64 | 0 | 0 | 0 | 6 | 10 |
| `compute_param_bootstrap_estimate` | 40 | 32 | 32 | 3 | 0 | 0 | 0 | 5 |
| `compute_param_bootstrap_pval` | 40 | 32 | 64 | 0 | 0 | 0 | 6 | 10 |
| `compute_rand_bootstrap_confidence_interval` | 99 | 29 | 237 | 75 | 0 | 0 | 140 | 25 |
| `compute_rand_bootstrap_two_sided_pval` | 99 | 50 | 346 | 141 | 0 | 0 | 193 | 46 |
| `compute_rand_confidence_interval` | 100 | 42 | 92 | 0 | 0 | 0 | 139 | 15 |
| `compute_rand_two_sided_pval` | 100 | 94 | 623 | 224 | 0 | 0 | 7 | 59 |
| `compute_score_confidence_interval` | 41 | 37 | 74 | 4 | 0 | 0 | 0 | 4 |
| `compute_score_two_sided_pval` | 41 | 37 | 74 | 4 | 0 | 0 | 0 | 4 |
| `compute_subsampling_confidence_interval` | 99 | 50 | 122 | 0 | 0 | 0 | 94 | 28 |
| `compute_subsampling_sensitivity` | 99 | 50 | 64 | 50 | 0 | 0 | 0 | 8 |
| `compute_subsampling_two_sided_pval` | 99 | 50 | 122 | 0 | 0 | 0 | 94 | 28 |
| `compute_wald_confidence_interval` | 99 | 95 | 249 | 2 | 0 | 0 | 2 | 4 |
| `compute_wald_two_sided_pval` | 99 | 95 | 234 | 4 | 0 | 0 | 2 | 4 |


## Phase 1 gate (v1.1.0-TODO-299, unified_procedure_api.md TODO-2 to TODO-5)

| File | What |
|---|---|
| `gate_unified_api_phase1.R` | Translates every golden case through the migration map (`R/EDI/inst/extdata/unified_api_migration_map.csv`) into a verb call with an explicit spec and compares it here; modes `stratified` (every class x method, up to `--per` cases each), `all`, `sample:N`, `summary`; resumable by chunk; `--exclude-dir` skips cases compared in another run |
| `phase1_gate/` | Gate run state (`chunk_*.rds`, ignored by git) and `gate_results.csv` (one row per compared case) |

```bash
OMP_NUM_THREADS=2 nice taskset -c 0,1 Rscript R/package_tests/unified_api_golden/gate_unified_api_phase1.R \
  R/package_tests/unified_api_golden/phase1_gate stratified --per 3 --max-old-elapsed 60
```


## Verb-keyed baseline (R7, v1.1.0-TODO-299 Phase 4 gate, 2026-12-07)

After the Phase 4 removal the old methods are defunct stubs, so `capture_unified_api_golden.R` was rewritten to call
the verbs. The 1.0.x snapshot above (`unified_api_golden.rds`, `unified_api_golden_cases.csv`,
`capture_unified_api_golden_1_0_x.R`) stays as the historical record; the verb-keyed snapshot is the baseline for
Phase 5 and later items that change verb values on purpose (v1.2.0-TODO-204, -208, -269): compare against
`unified_api_golden_verbs.rds`, not the 1.0.x one.

**How it is built.** `plan` takes every 1.0.x case that ran (`ok` / `error`) or was refused by the capability registry
(`unsupported`) and translates it once through the migration map (`golden_verb_call()`, the Phase 1 gate's rules,
which `gate_unified_api_phase1.R` now calls) into the verb call that replaced it, stored as R code, e.g.
`inf$compute_ci(alpha = 0.05, procedure = edi_bootstrap(B = 49L, seed = 20261204L), control = edi_control(show_progress = FALSE))`;
draws and bias are read with `resampled_draws()` / `estimated_bias()`. 1.0.x cases that map to the same call are kept
once (`legacy_aliases`). Cases the 1.0.x run skipped for time were not planned (no reference). Each case runs on a
fresh object on the same fixture, with the same seed set before the call and passed explicitly to every Monte Carlo
spec, and is keyed by what the verb resolved (`resolved_key`: procedure key, printed resolved spec, estimand spec,
alpha / delta / alternative / estimate type). No fixture budget (every planned case completed in 1.0.x); the per-call
limit is `EDI_GOLDEN_TIME_LIMIT` (60 s; the 2 randomization CIs that exceeded it, NegBin and Weibull-frailty IVWC,
were redone at 900 s). A case that crashes its worker twice is recorded `timeout_hard` instead of retried.

**Run 2026-12-07:** 11,989 verb cases from 12,798 1.0.x cases (809 aliases), 0 untranslated; 8,177 `ok`, 3,812
refusals / errors (the 1.0.x `unsupported` cases now refuse in the validator), 0 timeouts after the redo. Determinism:
600 cases (5%) rerun in fresh processes in reverse order, 0 nondeterministic. 1 h 56 min wall at 2 cores (two
single-threaded shards), concurrent with the full test-suite run.

**Comparison with 1.0.x** (`compare`; D2 rule of `compare_to_unified_api_golden.R`, accepted exceptions, and two
rules for DECISION-v1.1.0-TODO-299i cases where 1.0.x `compute_asymp_*()` ran under `set_testing_type()`:
`pass_named_method` when the verb equals the 1.0.x named method `compute_<test>_*()` on the same fixture and
arguments, `accepted_setter_ignored` when the 1.0.x value equals the same call without the setter, i.e. 1.0.x ignored
it). This replaces per-id acceptance for that pattern:

| verdict | 1.0.x cases |
|---|---|
| pass_exact | 8,727 |
| pass_closed_tol / pass_solver_tol | 47 / 47 |
| pass_named_method / accepted_setter_ignored (299i rules) | 45 / 35 |
| pass_both_error | 1,440 |
| accepted_exception (`accepted_golden_exceptions.csv`) | 210 |
| new_supports (1.0.x `unsupported`, verb returns a value: InferencePropGCompMeanDiff Wald, DECISION-v1.1.0-TODO-299ac (2); exact Jonckheere-Terpstra p-value, -299q) | 9 |
| skip_unsupported / skip_nondeterministic | 2,226 / 2 |
| fail (flagged for review) | 10 |

The 10 flagged cases: 3 smoothed randomization-bootstrap CIs of the `InferenceAllSimple*` classes on survival
(pre-existing on HEAD before Phase 4, see the plan's §14 log); 4 `InferenceIncidNewcombeRiskDiff` explicit
`edi_wald()` calls (1.0.x `compute_wald_*()` stopped with an unclassed "must implement get_standard_error()" error; the
verb returns NA with a procedure-NA warning; the validator should probably refuse); 3 Monte Carlo Bartlett-corrected
LR intervals (`InferenceCountZeroInflatedNegBin` and `InferenceOrdinalStereotypeLogitRegr` under
`set_testing_type("lik_ratio_bartlett_approx")`, which 1.0.x did honour, at another replicate count / stream than the
verb's resolved `B = 99`; `InferenceOrdinalKKGLMM` Bartlett CI at B = 49, relative 7e-4). Added to the accepted
exceptions: 4 nonzero-delta Wald p-values of the sign test and Gehan-Wilcoxon (1.0.x `compute_wald_*()` never checked
the registry's no-shifted-null refusal; `edi_wald()` follows it, as 1.0.x `compute_asymp_two_sided_pval()` did).

**v1.2.0-TODO-269 (CR3 SE floor of the KK count GLMM / hurdle / conditional-Poisson classes):** no case changed. On
the n = 48 KK14 fixture the CR3 SE (0.154, 0.205, 0.147) is below the model SE (0.193, 0.230, 0.214) for all three
classes, so the floor never binds; all their Wald / asymptotic / estimate cases pass exactly (99 cases).

**DECISION-v1.1.0-TODO-306 (beta-regression score test on the expected information, 2026-12-11):** the 273 verb cases
of `InferencePropBetaRegr` and `InferencePropZeroOneInflatedBetaRegr` were recomputed against this snapshot with the
new kernels swapped in (`sourceCpp` of the two edited files under `load_all(compile = FALSE)`; no rebuild). 12 change
by design, the score p-values and score CIs (6 per class: CI at alpha 0.05 and 0.10, p at delta 0 and 0.25, and the
`information = "adaptive"` CI and p); their 18 1.0.x case ids are in `accepted_golden_exceptions.csv`. 8 more differ
from the snapshot on the unchanged tree too (2 cluster-jackknife SEs now refused on the iBCRD fixture, 6 ZOIB Bayesian
bootstrap CIs / draws), so they are not from this change. The other 253 are bit-identical.

```bash
cd R/package_tests/unified_api_golden
rm -rf work_verbs plan_verbs.rds      # only for a fresh capture; keep them to resume
bash run_unified_api_golden.sh "$PWD" 0.05   # plan -> 2 shards -> 5% rerun -> merge -> compare
Rscript capture_unified_api_golden.R compare  # re-compare after editing accepted_golden_exceptions.csv
```
