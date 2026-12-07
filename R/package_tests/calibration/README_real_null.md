# Real-data null wave of the monthly calibration study

v1.1.0-TODO-271 (`R/package_metadata/future_release_plans/release_v1_1_0.md`). The monthly calibration study
(`.github/workflows/calibration-study.yml`) simulates its outcomes. This wave adds real outcome distributions with a
known truth, and it runs first in every campaign.

## What it tests

Each unit keeps one real trial's covariates X and one outcome y and discards the trial's assignment. Every replicate
draws a fresh w from a *redraw design* D, independently of (X, y). The treatment then has no effect on anyone: the sharp
null holds exactly, whatever the outcome looks like (skew, ties, excess zeros, censoring, heavy tails). So every test of
a zero effect should reject at its nominal rate. Since w is independent of (X, y), a model-based class's pseudo-true
treatment coefficient is also its null value. Coverage of the null value is therefore tested like size.

The null holds for any D, so a trial whose catalog row says "Unknown ... assumed BCRD" is as usable as one with a
documented design. Each unit names its D: the documented design where the catalog has one (`cgd`: blocking on
`center`), else `DesignFixedBernoulli` at the trial's treated share.

## Units

`calibration_real_null_units.csv` has one row per (trial, outcome): the catalog key, the response type, the outcome
(as `R/package_tests/real_data_catalog.R` names it), the redraw design, and an optional per-replicate subsample size for
outcomes too large for a shard. The data are the catalog's pinned CRAN releases
(`R/package_metadata/experimental_datasets.csv`, CRAN-hosted rows with Redistribution `yes`). They are fetched as
source tarballs by `real_data_catalog.R`, never installed, committed or uploaded. Rows are complete cases on the
outcome. Covariate missingness is kept, since the designs impute it.

| unit | response | n | redraw design | classes (installed EDI 1.0.5) |
|---|---|---|---|---|
| `lalonde_exp` (`re78`) | continuous | 445 | Bernoulli, prob_T 0.42 | 7 |
| `indo_rct` (`outcome`) | incidence | 602 | Bernoulli | 14 |
| `hnp_cbb` (`count`) | count | 192 | Bernoulli | 11 |
| `PowderyMildew` (`sev`) | proportion | 60 | Bernoulli | 8 |
| `cgd` (`tstop/status`, first infection) | survival | 128 | blocking on `center` | 9 |
| `strep_tb` (`rad_num`) | ordinal | 107 | Bernoulli | 14 |

`polyps` (count, n = 22) was step 1's count dataset. The 30-subject guard leaves it out, and `hnp::cbb` (coffee-berry-borer
counts, overdispersed, 6% zeros) takes its place. That gives 63 (unit, class) units and 639 size / coverage tests.

## How it runs

The wave runs through the campaign's usual machinery, with nothing separate:

* **Label.** A unit's design label is `real:<id>:<RedrawDesign>`, e.g. `real:cgd:DesignFixedBlocking`. It stands
  where a simulated cell has its design label, in keys, the ledger, `plan.csv`, shard ids and the statistics' `design`
  column (with `prob_T` NA, i.e. 0.5). The helpers are `cal_real_*` in `calibration_study_plan_common.R` (no EDI).
* **Roster** (`build_calibration_study_roster.R`). The roster gets one row per (unit, class), with `n_fixed` set to the
  unit's n. The classes are those the installed EDI applies to a redraw of the unit
  (`EDI:::applicable_inference_class_names_for_design()`), minus the study's design-restricted classes off their
  design (`CAL_STUDY_CLASS_DESIGN_ONLY`). The tasks are the study's tier-1 procedures (Wald, score, LR, gradient,
  exact and one randomization test) through `cal_real_task_list()`: a class whose installed EDI has the score
  randomization statistic (v1.1.0-TODO-300) runs `rand_score` in place of the refit `rand`, and the others keep
  `rand` (owner 2026-12-07). On `hnp::cbb` the score test holds its level and costs about a fifth of the refit one. A unit whose data cannot be fetched or read, or
  with fewer than `CAL_REAL_NULL_MIN_N` complete cases, is left out with a message. `--real-null-units none` turns
  the wave off.
* **Planner** (`plan_calibration_study.R`). Effect `real_null` comes first in `CAL_PLAN_EFFECTS`, so its units are
  ranked ahead of every simulated unit. Each unit runs at its own n with `--real-null-reps` (default
  `CAL_REAL_NULL_REPS`) screening replicates. `--designs` and `--ns` do not apply to it. Packing, the 25-minute time
  box, dead-shard halving, the ledger, probes for classes with no cost yet, the slow-unit cap and confirmation work as
  for any unit. Costs come from the roster (seconds per replicate at the unit's n, from the previous campaign's
  `real_null` rows) or from this campaign's own measurement of the unit, and are never borrowed from or scaled like a
  simulated cell's. A campaign whose roster has no real-data rows (one pinned before the wave existed), or whose
  `EFFECTS` lacks `real_null`, plans none.
* **Runner** (`run_calibration_study.R --effect real_null --design real:...`; `calibration_real_null.R`). Replicate r
  seeds from (label, r) (`cal_real_seed()`), draws w from D and runs every class's tasks on the same draw. Its rows have
  the study's shape: `effect_label` `real_null`, `beta_T` 0, `estimand_true` equal to the null value, `n_nominal` the
  unit's n and `p` its number of covariates. Confirmation replicates (10001 on) are fresh draws, as for simulated cells.
* **Analysis** (`analyze_calibration_study.R`). Real-data cells go through the simulated null cells' levels: the rate
  rule is read with the redraw design, from `cal_real_redraw_design()`. They also share the accepted rows (`effect`
  `real_null`, `design` the label), the Benjamini-Hochberg screen over the whole plan, and the confirmation. They are then
  split off into `summary/real_null_summary.csv` and the "Real-data null (re-randomization)" block of the summary, and
  count in `gate_failures.txt`. The simulated tables, p-value curves, triage and convergence study exclude them (each
  unit has one n).
* **Exactness check.** A randomization test (`CAL_REAL_NULL_EXACT_PROCEDURES`: `rand`, `rand_score`) redrawn from
  the wave's own design is exact by construction. Once its unit is complete, each such cell's size is checked against
  0.05 by two one-sided exact binomial tests at 0.01 / (cells checked). A size above the band is a harness bug and
  fails. A size below it (conservative, e.g. a heavily tied ordinal outcome whose randomization distribution is
  discrete) fails only when `CAL_REAL_NULL_EXACT_RULE` is `"two_sided"`. The verdict is the `exact_check` column
  (`in band`, `anticonservative`, `conservative`, `too few results`) and `fail_exact`.
* **Figures and README.** `plot_calibration_study.R` writes `real-null-<rt>.png` (size per class x procedure x formula,
  one panel per unit) first in the figures fragment, so they appear on each response type's figures page.
  `render_calibration_study_readme.R` adds the campaign page `real-null.md`.
* **CI** (`calibration-study.yml`). The default `EFFECTS` of a new campaign starts with `real_null`. The roster job
  fetches the units' data into `.real-data-cache` (`EDI_REAL_DATA_CACHE`), kept in an Actions cache keyed by the
  catalog, its fetcher and the unit list. `real_null` shards restore it, and on a miss they fetch from CRAN themselves,
  which needs `httr2` in the runtime.

Accepted rows for real-data cells go in `calibration_study_accepted.csv` like any other, with `effect` `real_null`,
the unit's label as `design`, `prob_T` 0.5 and the unit's n. Each cites the open TODO that investigates the cell.

## Owner decisions to confirm

Each choice is one setting, recorded in `R/package_metadata/future_release_plans/PENDING_DECISIONS.md`:

| Decision | Setting |
|---|---|
| DECISION-v1.1.0-TODO-271a: which units | `calibration_real_null_units.csv` |
| DECISION-v1.1.0-TODO-271b: minimum n | `CAL_REAL_NULL_MIN_N` (30) |
| DECISION-v1.1.0-TODO-271c: replicates per unit | `CAL_REAL_NULL_REPS` (500), planner `--real-null-reps` |
| DECISION-v1.1.0-TODO-271d: exactness rule | `CAL_REAL_NULL_EXACT_RULE` (`"anticonservative"`) |

## Local smoke run

```sh
export OMP_NUM_THREADS=2 OPENBLAS_NUM_THREADS=2
d=$TMPDIR/rn
Rscript R/package_tests/calibration/build_calibration_study_roster.R --out $d/camp/roster.csv \
  --response-types continuous,count --designs DesignFixedBernoulli
Rscript R/package_tests/calibration/plan_calibration_study.R --campaign-dir $d/camp --roster $d/camp/roster.csv \
  --ns 50 --plan-out $d/camp/plan.csv --plan-only
Rscript R/package_tests/calibration/run_calibration_study.R --response-type count \
  --design real:hnp_cbb:DesignFixedBernoulli --n 192 --effect real_null --reps 1:2 --cores 1 --out-dir $d/wave/<shard-id>
Rscript R/package_tests/calibration/merge_calibration_study_wave.R --campaign-dir $d/camp --wave-dir $d/wave
Rscript R/package_tests/calibration/analyze_calibration_study.R --stats-dir $d/camp/stats --out-dir $d/camp/summary
```
