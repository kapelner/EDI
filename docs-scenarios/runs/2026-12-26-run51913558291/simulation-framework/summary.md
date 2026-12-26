# Summary: simulation-framework, run 2026-12-26 (EDI 1.0.7)

## What I set out to do
Plan a 50-subject two-arm trial with a continuous outcome and two baseline covariates (x1 ~ N(0,1), x2 ~ Bernoulli(0.4); control mean 1 + x1 + 0.5·x2; noise sd 1). The plan compares two designs:
- `DesignFixediBCRD` (25/25 complete randomization)
- `DesignFixedRerandomization` (prop_acceptable = 0.1, best of 10 on Mahalanobis distance)

and two analyses:
- `InferenceAllSimpleAverageDiff` (Welch)
- `InferenceContinOLS` (default HC2 / Bell-McCaffrey Wald, and a classical-SE Wald request)

plus the randomization test. For each cell I wanted power at betaT = 0.7, size at betaT = 0 and 95% CI coverage, from `SimulationFramework` with the new `inference_procedures` / `quantities` API (500 reps, 2 cores, about 1.4 min), its report, and a hand-rolled base-R check.

## What I finished
- `analysis.R`: the full framework run, `print(report)`, `summarize()`, per-replication consistency checks on the wide results, and a base-R simulation of 2000 reps per cell for five cells: iBCRD+Welch, iBCRD+lm classical, iBCRD+HC2/Bell-McCaffrey via `clubSandwich::coef_test(CR2, Satterthwaite)` with each subject its own cluster, rerandomization (best-of-10 by hand)+Welch, and rerandomization+lm.
  - All framework/hand comparisons agree within Monte Carlo error (|z| < 1.9 for rejection rate and coverage; MSE and CI length agree to 2 digits).
  - At the null the iBCRD framework sizes were 0.064–0.070 (z ≈ 1.7). A separate 3000-rep null run with another seed gave 0.047 / 0.049, so this was MC noise.
- Plausibility (power at 0.7 / size / coverage):

  | Design | Analysis | Power at 0.7 | Size | Coverage | Note |
  |---|---|---|---|---|---|
  | iBCRD | Welch | 0.37 | ≈0.05 | 0.95 | |
  | iBCRD | OLS-HC2 | 0.65 | ≈0.05 | 0.95 | |
  | Rerandomization | Welch Wald | 0.37 | 0.008 | 0.992 | conservative, as theory says; matches hand 0.0085 |
  | Rerandomization | randomization test | 0.59 | 0.056 | – | respects the design |
  | Rerandomization | OLS | 0.69 | 0.054–0.058 | 0.94 | |

  - Per replication: p in [0,1], CIs contain the estimate, Wald `p < alpha` ⇔ 0 outside the CI, `covered` = truth in CI, no NA.
- Resampling at n = 50, 150 reps:
  - Percentile bootstrap is mildly liberal (size 0.07–0.08, coverage 0.92) under iBCRD.
  - Randomization CIs are conservative (coverage 0.96–0.98). On one dataset I compared them with my own 20000-draw permutation inversion. At the framework's `r_rand` = 199, `pval_epsilon` = 0.02 the EDI interval is about 8% wider. At r = 1999 / ε = 0.005 it matches (1.577 vs 1.590), and the rand p-value matches base R (0.114 vs 0.1155). So this is tuning, not a bug.
  - Randomization p-values are on a 0.01 grid at r = 199 (two-sided, min 0.01), so `p < 0.05` acts like a level-0.04 test. This explains the rand-vs-Wald power gap.
- Doc claims checked and true:
  - `quantities` validation, the list form, and "estimate always computed".
  - Coverage omitted when no CI runs; power/size omitted when no p-value runs.
  - `inference_procedures = NULL` runs wald/exact(refused)/bootstrap(BCa, B = `B_boot`)/rand.
  - `r_rand` / `B_boot` fill `"auto"` counts.
  - Duplicate request ids are rejected with a clear message.
  - Bad `se` values are rejected.
  - Report `alpha` override changes power/size but not coverage_pval (in sim mode).
  - Identical results at num_cores 1 vs 2.
  - Resume (10 → 20 reps) equals a fresh 20-rep run (diff 4e-15).
  - `cov_draw_method = rbinom`, nonlinear Friedman with p = 5, the nonlinear + p = 2 error, unequal allocation `prob_T = 0.3` (sizes OK), `on_search_failure = "na"/"error"`.
  - Too-small `r` and B give clear warnings ("Increase r", "increase B").

## New findings (details in findings.md)
- F1: a report built from a file tests coverage against 0.95 even though the file records `alpha` on each CI row.
- F2: bare short procedure kinds (`"wald"`, `"rand"`, `"exact"`, `"bootstrap"`) silently become "refused / not_offered / attempt to apply non-function" unless the list name equals the kind.
- F3: the default `B_boot` = 201 with the default BCa bootstrap gives ~9% non-estimable reps at n = 50. The warnings are lost at num_cores > 1, and `summarize()` drops those reps without any message.

## Could not do / not reached
- An exact per-replication match of framework estimates against base R. The framework draws the noise and the assignment internally and the order of those draws is not documented, so I compared distributions only.
- Ordinal response, survival with the new long format, and KK designs with the new procedure API were left out for time.
- The cross-check packages (sandwich, clubSandwich, dfadjust, coin) were all installed.

## Guesses / decisions made without an answer
- "Realistic effect" = 0.7 outcome SD (≈ 0.5 SD of the marginal outcome).
- `prop_acceptable = 0.1` for rerandomization.
- I treated 0.064–0.070 null rejection at 500 reps as MC noise after the 3000-rep rerun.
- `procedure = "auto"` in `summarize()` means the requested spec, as documented.
- My hand-rolled rerandomization follows the help page's best-of-k description (k = round(1/0.1) = 10, squared Mahalanobis of means with S = sample covariance). The framework's results match it.

## Known findings re-checked
- `ds-simulation-framework-44883784401-f4` (closed): still fixed. Same seed gives identical results at num_cores 1 and 2, now including bootstrap and randomization p-values.
- `ds-simulation-framework-44883784401-f5` (closed): still fixed. Resuming 10 → 20 reps reproduces a fresh 20-rep run to 4e-15.
- `ds-simulation-framework-44883784401-f9` (closed): still fixed. `SimulationFrameworkReport$new(sim, alpha = 0.05)` on a 90% run keeps coverage_pval against 0.90 (0.773). The related file-mode behaviour is the new F1.
- `ds-simulation-framework-44883784401-f2` (dismissed): not re-argued. `SimulationFrameworkReport$new(sim)$get_errors()` used.
