[← Campaign 2026-12-16-07f89a8a summary](README.md)

# Figures: ordinal

### Real-data null (re-randomization)

Real covariates and outcomes, the assignment redrawn from the named design independently of them: every test of a zero effect should reject about 5% of the time. Points: size; bars: exact 95% Monte Carlo interval; dashed: 0.05 and 0.10.

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/real-null-ordinal-dark.png"><img alt="ordinal real-data null size" src="figures/real-null-ordinal.png"></picture>

### Null treatment effect (beta_T = 0)

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/overview-ordinal-dark.png"><img alt="ordinal overview: size and coverage by n" src="figures/overview-ordinal.png"></picture>

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/size-coverage-ordinal-dark.png"><img alt="ordinal size and coverage" src="figures/size-coverage-ordinal.png"></picture>

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/null-bias-ordinal-dark.png"><img alt="ordinal null bias" src="figures/null-bias-ordinal.png"></picture>

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/pvalue-curves-ordinal-dark.png"><img alt="ordinal p-value curves" src="figures/pvalue-curves-ordinal.png"></picture>

##### Convergence of the error with n

6392 of 6420 cells ran at two or more sample sizes; the others, and every cell whose error is below 2 Monte Carlo SE at fewer than two sizes, are `undetermined`.
The verdict is the noise-aware power-law fit (binomial / normal likelihood) against the registry's expected order; reported, not gated. See `summary/convergence_summary.csv` (also the log-log regression slope, biased toward 0 where |error| is Monte Carlo noise).

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/convergence-ordinal-dark.png"><img alt="ordinal convergence of the error with n" src="figures/convergence-ordinal.png"></picture>

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/convergence-grid-ordinal-wald-dark.png"><img alt="ordinal convergence verdicts: wald" src="figures/convergence-grid-ordinal-wald.png"></picture>

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/convergence-grid-ordinal-score-dark.png"><img alt="ordinal convergence verdicts: score" src="figures/convergence-grid-ordinal-score.png"></picture>

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/convergence-grid-ordinal-lik-ratio-dark.png"><img alt="ordinal convergence verdicts: lik_ratio" src="figures/convergence-grid-ordinal-lik-ratio.png"></picture>

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/convergence-grid-ordinal-gradient-dark.png"><img alt="ordinal convergence verdicts: gradient" src="figures/convergence-grid-ordinal-gradient.png"></picture>

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/convergence-grid-ordinal-bias-dark.png"><img alt="ordinal convergence verdicts: bias (estimator)" src="figures/convergence-grid-ordinal-bias.png"></picture>

### Non-null treatment effect (beta_T != 0)

Coverage and bias are measured against the true value of each class's own estimand; cells with no true value
(classes that apply only to matched designs, or failed large-sample fits) are shown as such and not tested.

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/overview-nonnull-ordinal-dark.png"><img alt="ordinal non-null overview" src="figures/overview-nonnull-ordinal.png"></picture>

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/coverage-nonnull-ordinal-dark.png"><img alt="ordinal non-null coverage" src="figures/coverage-nonnull-ordinal.png"></picture>

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/bias-nonnull-ordinal-dark.png"><img alt="ordinal non-null bias" src="figures/bias-nonnull-ordinal.png"></picture>

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/power-designs-ordinal-dark.png"><img alt="ordinal power by design" src="figures/power-designs-ordinal.png"></picture>

##### Convergence of the error with n

9195 of 9207 cells ran at two or more sample sizes; the others, and every cell whose error is below 2 Monte Carlo SE at fewer than two sizes, are `undetermined`.
The verdict is the noise-aware power-law fit (binomial / normal likelihood) against the registry's expected order; reported, not gated. See `summary/convergence_summary.csv` (also the log-log regression slope, biased toward 0 where |error| is Monte Carlo noise).

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/convergence-nonnull-ordinal-dark.png"><img alt="ordinal convergence of the error with n" src="figures/convergence-nonnull-ordinal.png"></picture>

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/convergence-grid-nonnull-ordinal-wald-dark.png"><img alt="ordinal convergence verdicts: wald" src="figures/convergence-grid-nonnull-ordinal-wald.png"></picture>

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/convergence-grid-nonnull-ordinal-score-dark.png"><img alt="ordinal convergence verdicts: score" src="figures/convergence-grid-nonnull-ordinal-score.png"></picture>

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/convergence-grid-nonnull-ordinal-lik-ratio-dark.png"><img alt="ordinal convergence verdicts: lik_ratio" src="figures/convergence-grid-nonnull-ordinal-lik-ratio.png"></picture>

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/convergence-grid-nonnull-ordinal-gradient-dark.png"><img alt="ordinal convergence verdicts: gradient" src="figures/convergence-grid-nonnull-ordinal-gradient.png"></picture>

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/convergence-grid-nonnull-ordinal-bias-dark.png"><img alt="ordinal convergence verdicts: bias (estimator)" src="figures/convergence-grid-nonnull-ordinal-bias.png"></picture>

[← Campaign 2026-12-16-07f89a8a summary](README.md)
