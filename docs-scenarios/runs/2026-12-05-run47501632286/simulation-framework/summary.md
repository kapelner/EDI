# Summary: SimulationFramework, planning a 50-subject trial (run 2026-12-05, EDI 1.0.5)

## What I set out to do
A trialist plans a 50-subject trial with two baseline covariates and a continuous outcome (signal x1 + 0.5·x2, noise SD 1, effect 0.8). Subjects arrive one at a time, so the two designs compared are sequential: `DesignSeqOneByOneBernoulli` (coin flip) and `DesignSeqOneByOneKK21` (on-line matching; lambda = 0.1, t_0_pct = 0.35). The analyses are `InferenceContinOLS` and the matched `InferenceContinKKOLSIVWC`, with `InferenceContinLin` added. A careful statistician wants power at betaT = 0.8, size at betaT = 0 with an exact binomial check against alpha, Wald CI coverage, MSE and CI length, each with Monte Carlo error. They also want an independent base-R check of one cell, and a randomization-test confirmation wherever the Wald test is not trustworthy. Earlier runs covered fixed designs, so I spent the time on sequential designs, the closed findings, and the response types and options earlier runs did not reach.

## What I finished
- `analysis.R`: framework run with 2 designs × 3 analyses × betaT {0, 0.8}, n = 50, 1000 reps, seed 2026, 2 cores (about 2 min). The `SimulationFrameworkReport` summary plus a hand-rolled base-R cell (coin flip + `lm`, 2000 reps per betaT).
  - **Agreement (SeqBernoulli + OLS):** size 0.048 (framework) vs 0.0485 (hand); power 0.784 vs 0.7645 (z ≈ 1.2); coverage 0.952 / 0.959 vs 0.952 / 0.961; MSE 0.0836 / 0.0811 vs 0.0877 / 0.0813; mean CI length 1.17 in both. All within Monte Carlo error.
  - **Plausibility:** every OLS / Lin cell has size between 0.039 and 0.052 (size_pval ≥ 0.13) and coverage 0.948 to 0.961. For the design comparison, power is 0.78 (coin flip) vs 0.79 (KK21) with OLS, so with a linear outcome matching gains little, as the article predicts.
  - **KK21 + KKOLSIVWC Wald test:** size 0.091 (size_pval 8.5e-8), coverage 0.91, MSE 0.12 vs 0.08 for OLS on the same design. A plain EDI loop outside the framework gives the same numbers (0.083 / 0.917 / 0.116), so the framework reports the procedure faithfully; the Wald test is anti-conservative at 25 pairs. Following the article's advice, the randomization check in `analysis.R` (150 reps, r_rand = 199, same generator) gives:

    | Procedure       | Size (null) | Power (betaT = 0.8) | CI coverage | CI length |
    |-----------------|-------------|---------------------|-------------|-----------|
    | Wald            | 0.093       | 0.69                | 0.91        | 1.17      |
    | Randomization   | 0.040       | 0.47                | 0.97 / 0.98 | 1.74      |

    A scratch run with the built-in linear DGP gave the same picture (Wald size 0.167, rand size 0.053). For a 50-subject trial the protocol should use the coin-flip or KK21 design with OLS (power about 0.78 to 0.79, size near 0.05). The matched IVWC analysis is only valid with the randomization test, which has much less power at this n.
  - All p-values are in [0, 1], every CI contains its estimate, and no NA/NaN/Inf appeared.
- **Re-checks:** closed findings F4, F5, F9 and F10 (see below). The `seed + i` promise holds exactly at 1 and 2 cores.
- **Other options exercised:**
  - outcome types: incidence (6 classes), count (4), survival (5), proportion (2 classes × 3 designs);
  - replication and caching: `Nrep_Y_w = 3`, `random_X_draws = FALSE` + `save_model_control_fits`, `reuse_cache = FALSE`;
  - custom data generation: `custom_dgp` (unequal 20/30 allocation, heteroskedastic noise), `make_estimand_fn`, `dgp_params`;
  - design lists: duplicate named design entries, unnamed generator entries;
  - reports: from a `.csv.bz2` file with `alpha = 0.10`;
  - bad inputs (wrong-length `y_linear_model`, NA covariates, nonlinear with p = 2, custom_dgp + sequential design, custom_dgp + crdg, `Nrep_W` 0 / -1 / 2.5).

## New findings (details in findings.md)
- F1: incidence risk-ratio classes (`GCompRiskRatio`, `ModifiedPoisson`) are scored against the logit betaT, so coverage is 0 even under the null.
- F2: the survival `betaT` multiplies the Weibull shape (crossing hazards); every survival class is scored against betaT, and "log-multiplicative" does not say what is multiplied. Cox coverage is 0.61, and its power at betaT = 0.5 (0.09) is about its size (0.08).
- F3: mean-difference class on count / proportion outcomes is scored against the log / logit betaT (proportion coverage 0).
- F4: non-integer `n`, `Nrep_W`, `Nrep_Y_w` are silently truncated, although `Nrep_W = 0` is rejected.

## Could not do / why
- Bootstrap types for the sequential-design cells: bootstrap is not supported for `DesignSeqOneByOne` designs (the inference object's `capabilities()` lists none, and the direct call errors with "This method is not supported for DesignSeqOneByOne designs."). The framework drops those rows without a captured error, which is consistent with "runs whichever … are supported", so I did not log it.
- Ordinal outcomes, the nonlinear Friedman DGP, and the mirai backend: not reached for lack of time.
- No cross-check package was missing. `survival` was used for the Weibull / Cox probes. The hand-rolled cell uses `stats::lm`.

## Places I had to guess
- What `betaT` means for survival: inferred by fitting per-arm Weibull models to the data the framework generated (via `keep_all_intermediate_data`), because the docs only say "log-multiplicative".
- That the right truth for RR / mean-difference classes is the marginal RR / mean difference, by analogy with how risk-difference classes are now treated after the fix of the known F10.
- KK21 settings (lambda = 0.1, t_0_pct = 0.35) were picked by me; the docs give no recommended values for n = 50.
- The `survival::survreg` shape/scale mapping (shape = 1/scale, scale = exp(intercept)) is standard R knowledge, not from EDI docs.

## Known findings re-checked
- `ds-simulation-framework-44883784401-f4` (closed): fixed. Same seed gives identical estimates at num_cores 1 and 2 (max |diff| = 0), and replication i matches `set.seed(seed + i)`.
- `ds-simulation-framework-44883784401-f5` (closed): fixed. A serial resume from 10 to 20 reps gives no duplicated estimates and matches a fresh 20-rep run (max diff 1.8e-15).
- `ds-simulation-framework-44883784401-f9` (closed): fixed. `SimulationFrameworkReport$new(sim, alpha = 0.10)` now tests coverage against 0.95 (coverage_pval 1.0 at coverage 0.95, matching `binom.test`).
- `ds-simulation-framework-44883784401-f10` (closed): fixed for risk differences. `InferenceIncidGCompRiskDiff` / `RiskDiff` / `MiettinenNurminenRiskDiff` get true_estimand 0.197 at betaT = 1 and coverage 0.95 to 0.96. The risk-ratio classes still have the old problem; this is reported as new F1.
- f1, f2, f3 (dismissed): not re-argued. f2/f3 behaviour is as now documented (`get_errors` lives on the report, `run()` returns the framework).
- f6, f7, f8 (filed): not re-tested this run.
