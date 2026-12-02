# Calibration Stress Study: Small n, Rare Events, Odd Errors and Odd Covariates

> **Release:** v1.1.0-TODO-288 (`../../future_release_plans/release_v1_1_0.md`). Added 2026-12-01 (agent, owner
> request), from a review of what the published calibration study can and cannot show about validity.
>
> **Builds on:** the monthly calibration study (`release_v1_2_0.md → TODO-36`,
> `.github/workflows/calibration-study.yml`, `R/package_tests/calibration/*calibration_study*`) and its
> rate-derived gate (`../v1_0_5/calibration_rate_derived_gate.md`). This plan reuses its runner, shard packing,
> mergeable statistics and triage; it does not change the monthly study.
>
> **Related:**
> - v1.1.0-TODO-271 (real-data null wave): real outcome distributions on real covariates, by re-randomization. This
>   plan is the simulated counterpart, aimed at the corners real trials rarely reach in volume.
> - `R/EDI/R/inference_procedure_regime.R` (`EDI_INFERENCE_PROCEDURE_REGIME`): the `finite_sample` / `asymptotic`
>   split this plan's verdicts follow.
> - v1.1.0-TODO-48 (cross-platform reproducibility): the stress cells' seeds must stay reproducible on any thread
>   count, as the monthly study's do.

## Why

The monthly study is tame for a validity check:

| Today | Value | What it cannot show |
|---|---|---|
| n | 50, 200, 1000 | Behaviour at the trial sizes where asymptotic tests break (10-30 subjects, 5-15 pairs). |
| Covariates | x1-x3 ~ N(0, 1), x4-x5 binary with P = 0.5 (`cal_study_gen_X()`) | Skew, leverage points, rare levels, p close to n. |
| Incidence | `plogis(-0.5 + eta)`: about 38% events | Rare events and separation. |
| Count | Poisson, `exp(0.5 + 0.6 eta)` | Excess zeros and overdispersion analysed with Poisson models. |
| Continuous | Gaussian errors | Heavy tails, skew, outliers. |
| Proportion | Beta, clamped to [1e-4, 1 - 1e-4] (`cal_gen_y()`) | Exact 0s and 1s. |
| Ordinal | 4 categories cut at -1, 0, 1 on a logistic latent | A category with ~1% of the mass. |
| Survival | Weibull, exponential censoring at rate 0.3 (moderate) | 80-90% censoring; tied times. |
| Designs | prob_T 0.5 and 0.2 | prob_T = 0.1; strata of 1-3 subjects. |
| Reps | 1,000 per null cell | Small inflation. |

The last row matters most. With 1,000 replicates, a procedure whose true size is 6% at alpha = 5% fails a single
one-sided exact binomial test at 0.05 only 36% of the time, and across a campaign's ~2,000 cells (Bonferroni
0.05 / 2000, as a rough stand-in for the Benjamini-Hochberg gate) 0.4% of the time. With 5,000 replicates that is 92%
and 18%; with 10,000, 99.7% and 64% (computed with `qbinom` / `pbinom`, 2026-12-01). Small-n fits are cheap, so
5,000-10,000 replicates per cell are affordable here where they are not in the monthly study.

## Principles

1. **Sharp null** (one exception, `hetero_arm`). Every other stress cell has effect 0 with y(0) = y(1) for every subject, which the study's
   potential-outcomes generator already gives (`cal_study_potential_outcomes()`: both arms drawn from the same RNG
   state). Then every procedure's estimand sits at its null value, whatever the model, so a misspecified model (a
   Poisson fit to overdispersed counts, a Gaussian model to t3 errors) still has an unambiguous truth. No power
   cells, no coverage-truth calibration (`calibrate_study_truths.R` is not needed): coverage is coverage of the null
   value.
2. **Split the verdicts by regime** (`EDI_INFERENCE_PROCEDURE_REGIME`):
   - `finite_sample`: promise size <= alpha at every n. `rand` (and variants like `rand_score`) is redrawn from the
     trial's own design, so it is gated on every design; an `exact` test is gated only on the design(s) its exactness
     is tied to, and reported like an asymptotic procedure elsewhere (owner ruling, DECISION-v1.1.0-TODO-288b). A
     significant excess in a gated cell is a bug: the triage drafts a bug TODO, and the cell is red in the report.
   - `asymptotic` (Wald, score, LR, gradient, bootstraps, jackknife): expected to break at n = 15. A failure is
     documentation, not a red X: the analysis finds, per (class, procedure, stress scenario), the smallest n at
     which size passes, and the help pages say "below n ~ X, use the exact or randomization test".
   - Coverage follows the same split.
3. **More replicates:** 10,000 per cell by default; the planner drops to 5,000 for a class whose measured cost would
   blow the budget (Step 1), never below.
4. **Its own campaign, report only.** A separate workflow (`calibration-stress.yml`), never a required check, never
   red in CI. Its results go to the `calibration-results` branch under `stress/<campaign-id>/`. It runs only when the
   monthly study is not running, so the two never compete for the 16 job slots.

## Stress scenarios

Each scenario changes **one thing** from a small-n base (the monthly study's covariates and models, at the stress
n values), so a failure points at its cause. A full factorial is not affordable and would not be easier to read.

**n values:** 10, 15, 20, 30. Matched-pair designs at 5, 8, 10 and 15 pairs (n = 10, 16, 20, 30;
`DesignFixedMatchingGreedyPairSwitching` rounds n up to a multiple of 4, `cal_study_effective_n()`).

| Id | Response | Change from the base | Notes |
|---|---|---|---|
| `base` | all six | none (small n only) | The reference every other row is read against. |
| `rare_events` | incidence | intercept set for 2% and 5% event rates | Many replicates have 0-1 events or complete separation. Classes that return NA or error there count against yield, reported separately from size. |
| `zero_heavy` | count | 70-80% zeros (zero-inflated), analysed by every count class, Poisson included | |
| `overdispersed` | count | negative binomial, size = 0.5-1, analysed by every count class | Poisson-model Wald/score/LR are expected to fail here at every n; the finding is their documented regime, not a bug. |
| `t3` | continuous | t3 errors (scaled to unit variance) | |
| `lognormal` | continuous | lognormal errors, centred | |
| `outliers` | continuous | 5% of subjects get an error of +-10 SD | |
| `hetero_arm` | continuous | weak null: average effect 0, error SD differs by arm, unequal arm sizes (e.g. n_T = 20 / n_C = 80, SDs 4 and 1, plus the stress n values) | **Not a sharp-null cell** (y(1) != y(0)); the calibration target of v1.1.0-TODO-289. Runs only the classes whose default randomization statistic is studentized, each also with `statistic = "estimate"` for contrast. Reported, never a bug TODO: the studentized test is only asymptotically valid under the weak null; watch for one with a robust SE still well above alpha at the largest n. Mean-type estimands only (DECISION-v1.1.0-TODO-288a). |
| `skewed_X` | all six | x1-x3 lognormal instead of normal | |
| `leverage_X` | all six | one or two subjects per trial with x1 at 6-8 SD | |
| `rare_level_X` | all six | x4 with P(level 1) = 0.05 | Often one level is empty at n = 10; classes must drop or handle it. |
| `wide_X` | all six | p = 10 covariates at n = 20 and 30 (p/n 0.33-0.5); at n = 10 and 15, p = 5 already gives p/n 0.33-0.5 | |
| `heavy_censoring` | survival | censoring rate set for 80% and 90% censored | About 2-3 events at n = 15. |
| `tied_times` | survival | times rounded to a coarse grid (about 5 distinct values) | Tests the Efron / Breslow tie paths. |
| `rare_category` | ordinal | 5 categories, the top one with ~1% of the mass | Usually empty at n <= 30. |
| `exact_01` | proportion | 10-20% of outcomes exactly 0 or 1, not clamped | Classes that cannot take 0/1 must refuse cleanly; a crash or a silent wrong answer is the finding. |

**Designs:** every design the monthly study runs, at prob_T = 0.5; those with `supports_unequal_allocation` also at
prob_T = 0.1 (`base` and the response-type rows only, not the covariate rows, to bound the cost). Stratified designs
(`DesignFixedBlocking`, `DesignSeqOneByOneSPBR`, `DesignSeqOneByOnePocockSimon`, ...) stratify on x4 and x5 as
today, which at n = 10-20 gives strata of 1-5 subjects; `rare_level_X` makes them smaller still. At prob_T = 0.1 and
n = 10, a Bernoulli trial often has no treated subject: that is a yield outcome, reported, not an error.

## Steps

**Step 1: measure first.** Add the scenario generators (one function per row, behind a `scenario` argument to the
study's data generators; the monthly study's `default` path stays byte-identical, checked by a test). Run 200
replicates of every (scenario, design, class) at n = 10 and 30 locally, and record: cost per replicate per class,
yield (share of replicates with a finite p-value), and size for `exact` / `rand` with its binomial interval. Report
to the owner: the campaign's total cost at 10,000 replicates, the classes that would need 5,000, and any
finite-sample cell already outside its interval (a likely bug, filed at once rather than waiting for the campaign).

**Step 2: the campaign.** If Step 1 is approved:
- **Seeds.** `cal_study_seed()` assumes n values at least 2 apart and fewer than 10,000 screening replicates
  (`n * 1e4 + rep`); the stress grid has n = 10, 15, 16, 20, 30 and 10,000 replicates, so it would collide. Give the
  stress study its own seed function that also keys the scenario (e.g. a hash of (response type, scenario, n) into a
  base, plus rep), and a test that no two cells of the plan share a seed.
- **Planner.** `plan_calibration_study.R` gets a `--study stress` mode that enumerates (scenario, response type,
  design, prob_T, n) units, null effect only, `--null-reps 10000`, and the same shard packing, time box and
  dead-shard halving.
- **Runner.** `run_calibration_study.R` passes the scenario through to `cal_study_run_rep()`; the result rows get a
  `scenario` column, and `CAL_STATS_CELL` gains `scenario` for the stress study (the monthly study's stats files
  keep their schema).
- **Analysis.** A stress mode in `analyze_calibration_study.R`:
  - Gated `finite_sample` cells (rand everywhere, exact on its design): exact one-sided binomial test of size <= alpha, Benjamini-Hochberg over the campaign, the
    same two-stage confirmation on fresh replicates. A confirmed failure goes to `triage_calibration_study.R`, which
    drafts a bug TODO (it already says "A finite-sample procedure should hold its level at every n, so this is most
    likely a bug").
  - `asymptotic` cells: no pass/fail. Per (class, procedure, scenario), the smallest n in the grid from which size
    stays within its interval of alpha (or "none up to 30"), with the size curve. This table is the documentation
    input.
  - Yield per cell (NA, error, refusal), reported apart from size so a class that returns NA on hard replicates does
    not look valid by dropping them. Size is reported both over finite p-values and with NA counted as "not
    rejected", and the report says which.
- **Workflow.** `calibration-stress.yml`: `workflow_dispatch` plus a quarterly schedule; same job graph as the
  monthly study (plan, build, roster, shards, analyze, publish); exits early and re-dispatches later if a
  `calibration-study` campaign is in progress. Never red: `analyze` reports, it does not fail the run.
- **Report.** `stress/<campaign-id>/README.md` on the results branch: the finite-sample failures first, then the
  small-n table for asymptotic procedures, then yield.

**Step 3: act on the results.**
- Each confirmed finite-sample failure: a bug TODO (drafted by the triage, owner reviews).
- Each asymptotic (class, procedure) with a threshold: a sentence in the class's help page and the inference
  vignette ("below n ~ X with <condition>, use `exact` or `rand`"), sourced from the published table so a later
  campaign can update it. Whether EDI should also warn at run time below the threshold is a separate owner decision,
  raised with the first results, not here.

## Done when

- A stress campaign has run end to end on GitHub and published its report.
- Every confirmed finite-sample failure has an open TODO (or an accepted row in a stress-study accepted file citing
  one, per the calibration-acceptance rule).
- The small-n thresholds of the asymptotic procedures are in the help pages for at least the classes the README's
  "getting started" examples use.
- The monthly study's results for an unchanged commit are byte-identical before and after this work (the scenario
  plumbing does not touch the `default` path).

## Decisions

- Decided 2026-12-02 (owner): keep `hetero_arm` as a report-only weak-null cell on the studentized-default classes; see
  [DECISION-v1.1.0-TODO-288a](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-288a).
- Decided 2026-12-01 (owner): `exact` is gated only on the design(s) it is tied to; see
  [DECISION-v1.1.0-TODO-288b](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-288b).
