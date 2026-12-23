[← Campaign 2026-12-16-07f89a8a summary](README.md)

# Figures: count

### Real-data null (re-randomization)

Real covariates and outcomes, the assignment redrawn from the named design independently of them: every test of a zero effect should reject about 5% of the time. Points: size; bars: exact 95% Monte Carlo interval; dashed: 0.05 and 0.10.

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/real-null-count-dark.png"><img alt="count real-data null size" src="figures/real-null-count.png"></picture>

### Null treatment effect (beta_T = 0)

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/overview-count-dark.png"><img alt="count overview: size and coverage by n" src="figures/overview-count.png"></picture>

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/size-coverage-count-dark.png"><img alt="count size and coverage" src="figures/size-coverage-count.png"></picture>

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/null-bias-count-dark.png"><img alt="count null bias" src="figures/null-bias-count.png"></picture>

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/pvalue-curves-count-dark.png"><img alt="count p-value curves" src="figures/pvalue-curves-count.png"></picture>

##### Convergence of the error with n

5504 of 5504 cells ran at two or more sample sizes; the others, and every cell whose error is below 2 Monte Carlo SE at fewer than two sizes, are `undetermined`.
The verdict is the noise-aware power-law fit (binomial / normal likelihood) against the registry's expected order; reported, not gated. See `summary/convergence_summary.csv` (also the log-log regression slope, biased toward 0 where |error| is Monte Carlo noise).

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/convergence-count-dark.png"><img alt="count convergence of the error with n" src="figures/convergence-count.png"></picture>

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/convergence-grid-count-wald-dark.png"><img alt="count convergence verdicts: wald" src="figures/convergence-grid-count-wald.png"></picture>

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/convergence-grid-count-score-dark.png"><img alt="count convergence verdicts: score" src="figures/convergence-grid-count-score.png"></picture>

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/convergence-grid-count-lik-ratio-dark.png"><img alt="count convergence verdicts: lik_ratio" src="figures/convergence-grid-count-lik-ratio.png"></picture>

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/convergence-grid-count-gradient-dark.png"><img alt="count convergence verdicts: gradient" src="figures/convergence-grid-count-gradient.png"></picture>

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/convergence-grid-count-bias-dark.png"><img alt="count convergence verdicts: bias (estimator)" src="figures/convergence-grid-count-bias.png"></picture>

### Non-null treatment effect (beta_T != 0)

Coverage and bias are measured against the true value of each class's own estimand; cells with no true value
(classes that apply only to matched designs, or failed large-sample fits) are shown as such and not tested.

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/overview-nonnull-count-dark.png"><img alt="count non-null overview" src="figures/overview-nonnull-count.png"></picture>

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/coverage-nonnull-count-dark.png"><img alt="count non-null coverage" src="figures/coverage-nonnull-count.png"></picture>

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/bias-nonnull-count-dark.png"><img alt="count non-null bias" src="figures/bias-nonnull-count.png"></picture>

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/power-designs-count-dark.png"><img alt="count power by design" src="figures/power-designs-count.png"></picture>

##### Convergence of the error with n

7695 of 7920 cells ran at two or more sample sizes; the others, and every cell whose error is below 2 Monte Carlo SE at fewer than two sizes, are `undetermined`.
The verdict is the noise-aware power-law fit (binomial / normal likelihood) against the registry's expected order; reported, not gated. See `summary/convergence_summary.csv` (also the log-log regression slope, biased toward 0 where |error| is Monte Carlo noise).

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/convergence-nonnull-count-dark.png"><img alt="count convergence of the error with n" src="figures/convergence-nonnull-count.png"></picture>

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/convergence-grid-nonnull-count-wald-dark.png"><img alt="count convergence verdicts: wald" src="figures/convergence-grid-nonnull-count-wald.png"></picture>

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/convergence-grid-nonnull-count-score-dark.png"><img alt="count convergence verdicts: score" src="figures/convergence-grid-nonnull-count-score.png"></picture>

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/convergence-grid-nonnull-count-lik-ratio-dark.png"><img alt="count convergence verdicts: lik_ratio" src="figures/convergence-grid-nonnull-count-lik-ratio.png"></picture>

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/convergence-grid-nonnull-count-gradient-dark.png"><img alt="count convergence verdicts: gradient" src="figures/convergence-grid-nonnull-count-gradient.png"></picture>

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/convergence-grid-nonnull-count-bias-dark.png"><img alt="count convergence verdicts: bias (estimator)" src="figures/convergence-grid-nonnull-count-bias.png"></picture>

[← Campaign 2026-12-16-07f89a8a summary](README.md)
