### Real-data null (re-randomization)

Real covariates and outcomes, the assignment redrawn from the named design independently of them: every test of a zero effect should reject about 5% of the time. Points: size; bars: exact 95% Monte Carlo interval; dashed: 0.05 and 0.10.

#### Continuous

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/real-null-continuous-dark.png"><img alt="continuous real-data null size" src="figures/real-null-continuous.png"></picture>

#### Incidence

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/real-null-incidence-dark.png"><img alt="incidence real-data null size" src="figures/real-null-incidence.png"></picture>

#### Count

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/real-null-count-dark.png"><img alt="count real-data null size" src="figures/real-null-count.png"></picture>

#### Proportion

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/real-null-proportion-dark.png"><img alt="proportion real-data null size" src="figures/real-null-proportion.png"></picture>

#### Survival

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/real-null-survival-dark.png"><img alt="survival real-data null size" src="figures/real-null-survival.png"></picture>

#### Ordinal

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/real-null-ordinal-dark.png"><img alt="ordinal real-data null size" src="figures/real-null-ordinal.png"></picture>

### Null treatment effect (beta_T = 0)

#### Continuous

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/overview-continuous-dark.png"><img alt="continuous overview: size and coverage by n" src="figures/overview-continuous.png"></picture>

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/size-coverage-continuous-dark.png"><img alt="continuous size and coverage" src="figures/size-coverage-continuous.png"></picture>

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/null-bias-continuous-dark.png"><img alt="continuous null bias" src="figures/null-bias-continuous.png"></picture>

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/pvalue-curves-continuous-dark.png"><img alt="continuous p-value curves" src="figures/pvalue-curves-continuous.png"></picture>

##### Convergence of the error with n

2900 of 2900 cells ran at two or more sample sizes; the others, and every cell whose error is below 2 Monte Carlo SE at fewer than two sizes, are `undetermined`.
The verdict is the noise-aware power-law fit (binomial / normal likelihood) against the registry's expected order; reported, not gated. See `summary/convergence_summary.csv` (also the log-log regression slope, biased toward 0 where |error| is Monte Carlo noise).

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/convergence-continuous-dark.png"><img alt="continuous convergence of the error with n" src="figures/convergence-continuous.png"></picture>

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/convergence-grid-continuous-wald-dark.png"><img alt="continuous convergence verdicts: wald" src="figures/convergence-grid-continuous-wald.png"></picture>

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/convergence-grid-continuous-score-dark.png"><img alt="continuous convergence verdicts: score" src="figures/convergence-grid-continuous-score.png"></picture>

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/convergence-grid-continuous-lik-ratio-dark.png"><img alt="continuous convergence verdicts: lik_ratio" src="figures/convergence-grid-continuous-lik-ratio.png"></picture>

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/convergence-grid-continuous-gradient-dark.png"><img alt="continuous convergence verdicts: gradient" src="figures/convergence-grid-continuous-gradient.png"></picture>

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/convergence-grid-continuous-bias-dark.png"><img alt="continuous convergence verdicts: bias (estimator)" src="figures/convergence-grid-continuous-bias.png"></picture>

#### Incidence

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/overview-incidence-dark.png"><img alt="incidence overview: size and coverage by n" src="figures/overview-incidence.png"></picture>

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/size-coverage-incidence-dark.png"><img alt="incidence size and coverage" src="figures/size-coverage-incidence.png"></picture>

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/null-bias-incidence-dark.png"><img alt="incidence null bias" src="figures/null-bias-incidence.png"></picture>

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/pvalue-curves-incidence-dark.png"><img alt="incidence p-value curves" src="figures/pvalue-curves-incidence.png"></picture>

##### Convergence of the error with n

4614 of 4614 cells ran at two or more sample sizes; the others, and every cell whose error is below 2 Monte Carlo SE at fewer than two sizes, are `undetermined`.
The verdict is the noise-aware power-law fit (binomial / normal likelihood) against the registry's expected order; reported, not gated. See `summary/convergence_summary.csv` (also the log-log regression slope, biased toward 0 where |error| is Monte Carlo noise).

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/convergence-incidence-dark.png"><img alt="incidence convergence of the error with n" src="figures/convergence-incidence.png"></picture>

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/convergence-grid-incidence-wald-dark.png"><img alt="incidence convergence verdicts: wald" src="figures/convergence-grid-incidence-wald.png"></picture>

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/convergence-grid-incidence-score-dark.png"><img alt="incidence convergence verdicts: score" src="figures/convergence-grid-incidence-score.png"></picture>

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/convergence-grid-incidence-lik-ratio-dark.png"><img alt="incidence convergence verdicts: lik_ratio" src="figures/convergence-grid-incidence-lik-ratio.png"></picture>

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/convergence-grid-incidence-gradient-dark.png"><img alt="incidence convergence verdicts: gradient" src="figures/convergence-grid-incidence-gradient.png"></picture>

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/convergence-grid-incidence-bias-dark.png"><img alt="incidence convergence verdicts: bias (estimator)" src="figures/convergence-grid-incidence-bias.png"></picture>

#### Count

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

#### Proportion

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/overview-proportion-dark.png"><img alt="proportion overview: size and coverage by n" src="figures/overview-proportion.png"></picture>

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/size-coverage-proportion-dark.png"><img alt="proportion size and coverage" src="figures/size-coverage-proportion.png"></picture>

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/null-bias-proportion-dark.png"><img alt="proportion null bias" src="figures/null-bias-proportion.png"></picture>

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/pvalue-curves-proportion-dark.png"><img alt="proportion p-value curves" src="figures/pvalue-curves-proportion.png"></picture>

##### Convergence of the error with n

3016 of 3016 cells ran at two or more sample sizes; the others, and every cell whose error is below 2 Monte Carlo SE at fewer than two sizes, are `undetermined`.
The verdict is the noise-aware power-law fit (binomial / normal likelihood) against the registry's expected order; reported, not gated. See `summary/convergence_summary.csv` (also the log-log regression slope, biased toward 0 where |error| is Monte Carlo noise).

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/convergence-proportion-dark.png"><img alt="proportion convergence of the error with n" src="figures/convergence-proportion.png"></picture>

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/convergence-grid-proportion-wald-dark.png"><img alt="proportion convergence verdicts: wald" src="figures/convergence-grid-proportion-wald.png"></picture>

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/convergence-grid-proportion-score-dark.png"><img alt="proportion convergence verdicts: score" src="figures/convergence-grid-proportion-score.png"></picture>

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/convergence-grid-proportion-lik-ratio-dark.png"><img alt="proportion convergence verdicts: lik_ratio" src="figures/convergence-grid-proportion-lik-ratio.png"></picture>

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/convergence-grid-proportion-gradient-dark.png"><img alt="proportion convergence verdicts: gradient" src="figures/convergence-grid-proportion-gradient.png"></picture>

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/convergence-grid-proportion-bias-dark.png"><img alt="proportion convergence verdicts: bias (estimator)" src="figures/convergence-grid-proportion-bias.png"></picture>

#### Survival

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/overview-survival-dark.png"><img alt="survival overview: size and coverage by n" src="figures/overview-survival.png"></picture>

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/size-coverage-survival-dark.png"><img alt="survival size and coverage" src="figures/size-coverage-survival.png"></picture>

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/null-bias-survival-dark.png"><img alt="survival null bias" src="figures/null-bias-survival.png"></picture>

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/pvalue-curves-survival-dark.png"><img alt="survival p-value curves" src="figures/pvalue-curves-survival.png"></picture>

##### Convergence of the error with n

4246 of 4246 cells ran at two or more sample sizes; the others, and every cell whose error is below 2 Monte Carlo SE at fewer than two sizes, are `undetermined`.
The verdict is the noise-aware power-law fit (binomial / normal likelihood) against the registry's expected order; reported, not gated. See `summary/convergence_summary.csv` (also the log-log regression slope, biased toward 0 where |error| is Monte Carlo noise).

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/convergence-survival-dark.png"><img alt="survival convergence of the error with n" src="figures/convergence-survival.png"></picture>

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/convergence-grid-survival-wald-dark.png"><img alt="survival convergence verdicts: wald" src="figures/convergence-grid-survival-wald.png"></picture>

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/convergence-grid-survival-score-dark.png"><img alt="survival convergence verdicts: score" src="figures/convergence-grid-survival-score.png"></picture>

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/convergence-grid-survival-lik-ratio-dark.png"><img alt="survival convergence verdicts: lik_ratio" src="figures/convergence-grid-survival-lik-ratio.png"></picture>

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/convergence-grid-survival-gradient-dark.png"><img alt="survival convergence verdicts: gradient" src="figures/convergence-grid-survival-gradient.png"></picture>

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/convergence-grid-survival-bias-dark.png"><img alt="survival convergence verdicts: bias (estimator)" src="figures/convergence-grid-survival-bias.png"></picture>

#### Ordinal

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

#### Continuous

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/overview-nonnull-continuous-dark.png"><img alt="continuous non-null overview" src="figures/overview-nonnull-continuous.png"></picture>

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/coverage-nonnull-continuous-dark.png"><img alt="continuous non-null coverage" src="figures/coverage-nonnull-continuous.png"></picture>

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/bias-nonnull-continuous-dark.png"><img alt="continuous non-null bias" src="figures/bias-nonnull-continuous.png"></picture>

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/power-designs-continuous-dark.png"><img alt="continuous power by design" src="figures/power-designs-continuous.png"></picture>

##### Convergence of the error with n

3960 of 3960 cells ran at two or more sample sizes; the others, and every cell whose error is below 2 Monte Carlo SE at fewer than two sizes, are `undetermined`.
The verdict is the noise-aware power-law fit (binomial / normal likelihood) against the registry's expected order; reported, not gated. See `summary/convergence_summary.csv` (also the log-log regression slope, biased toward 0 where |error| is Monte Carlo noise).

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/convergence-nonnull-continuous-dark.png"><img alt="continuous convergence of the error with n" src="figures/convergence-nonnull-continuous.png"></picture>

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/convergence-grid-nonnull-continuous-wald-dark.png"><img alt="continuous convergence verdicts: wald" src="figures/convergence-grid-nonnull-continuous-wald.png"></picture>

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/convergence-grid-nonnull-continuous-score-dark.png"><img alt="continuous convergence verdicts: score" src="figures/convergence-grid-nonnull-continuous-score.png"></picture>

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/convergence-grid-nonnull-continuous-lik-ratio-dark.png"><img alt="continuous convergence verdicts: lik_ratio" src="figures/convergence-grid-nonnull-continuous-lik-ratio.png"></picture>

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/convergence-grid-nonnull-continuous-gradient-dark.png"><img alt="continuous convergence verdicts: gradient" src="figures/convergence-grid-nonnull-continuous-gradient.png"></picture>

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/convergence-grid-nonnull-continuous-bias-dark.png"><img alt="continuous convergence verdicts: bias (estimator)" src="figures/convergence-grid-nonnull-continuous-bias.png"></picture>

#### Incidence

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/overview-nonnull-incidence-dark.png"><img alt="incidence non-null overview" src="figures/overview-nonnull-incidence.png"></picture>

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/coverage-nonnull-incidence-dark.png"><img alt="incidence non-null coverage" src="figures/coverage-nonnull-incidence.png"></picture>

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/bias-nonnull-incidence-dark.png"><img alt="incidence non-null bias" src="figures/bias-nonnull-incidence.png"></picture>

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/power-designs-incidence-dark.png"><img alt="incidence power by design" src="figures/power-designs-incidence.png"></picture>

##### Convergence of the error with n

7574 of 7632 cells ran at two or more sample sizes; the others, and every cell whose error is below 2 Monte Carlo SE at fewer than two sizes, are `undetermined`.
The verdict is the noise-aware power-law fit (binomial / normal likelihood) against the registry's expected order; reported, not gated. See `summary/convergence_summary.csv` (also the log-log regression slope, biased toward 0 where |error| is Monte Carlo noise).

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/convergence-nonnull-incidence-dark.png"><img alt="incidence convergence of the error with n" src="figures/convergence-nonnull-incidence.png"></picture>

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/convergence-grid-nonnull-incidence-wald-dark.png"><img alt="incidence convergence verdicts: wald" src="figures/convergence-grid-nonnull-incidence-wald.png"></picture>

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/convergence-grid-nonnull-incidence-score-dark.png"><img alt="incidence convergence verdicts: score" src="figures/convergence-grid-nonnull-incidence-score.png"></picture>

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/convergence-grid-nonnull-incidence-lik-ratio-dark.png"><img alt="incidence convergence verdicts: lik_ratio" src="figures/convergence-grid-nonnull-incidence-lik-ratio.png"></picture>

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/convergence-grid-nonnull-incidence-gradient-dark.png"><img alt="incidence convergence verdicts: gradient" src="figures/convergence-grid-nonnull-incidence-gradient.png"></picture>

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/convergence-grid-nonnull-incidence-bias-dark.png"><img alt="incidence convergence verdicts: bias (estimator)" src="figures/convergence-grid-nonnull-incidence-bias.png"></picture>

#### Count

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

#### Proportion

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/overview-nonnull-proportion-dark.png"><img alt="proportion non-null overview" src="figures/overview-nonnull-proportion.png"></picture>

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/coverage-nonnull-proportion-dark.png"><img alt="proportion non-null coverage" src="figures/coverage-nonnull-proportion.png"></picture>

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/bias-nonnull-proportion-dark.png"><img alt="proportion non-null bias" src="figures/bias-nonnull-proportion.png"></picture>

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/power-designs-proportion-dark.png"><img alt="proportion power by design" src="figures/power-designs-proportion.png"></picture>

##### Convergence of the error with n

4356 of 4356 cells ran at two or more sample sizes; the others, and every cell whose error is below 2 Monte Carlo SE at fewer than two sizes, are `undetermined`.
The verdict is the noise-aware power-law fit (binomial / normal likelihood) against the registry's expected order; reported, not gated. See `summary/convergence_summary.csv` (also the log-log regression slope, biased toward 0 where |error| is Monte Carlo noise).

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/convergence-nonnull-proportion-dark.png"><img alt="proportion convergence of the error with n" src="figures/convergence-nonnull-proportion.png"></picture>

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/convergence-grid-nonnull-proportion-wald-dark.png"><img alt="proportion convergence verdicts: wald" src="figures/convergence-grid-nonnull-proportion-wald.png"></picture>

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/convergence-grid-nonnull-proportion-score-dark.png"><img alt="proportion convergence verdicts: score" src="figures/convergence-grid-nonnull-proportion-score.png"></picture>

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/convergence-grid-nonnull-proportion-lik-ratio-dark.png"><img alt="proportion convergence verdicts: lik_ratio" src="figures/convergence-grid-nonnull-proportion-lik-ratio.png"></picture>

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/convergence-grid-nonnull-proportion-gradient-dark.png"><img alt="proportion convergence verdicts: gradient" src="figures/convergence-grid-nonnull-proportion-gradient.png"></picture>

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/convergence-grid-nonnull-proportion-bias-dark.png"><img alt="proportion convergence verdicts: bias (estimator)" src="figures/convergence-grid-nonnull-proportion-bias.png"></picture>

#### Survival

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/overview-nonnull-survival-dark.png"><img alt="survival non-null overview" src="figures/overview-nonnull-survival.png"></picture>

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/coverage-nonnull-survival-dark.png"><img alt="survival non-null coverage" src="figures/coverage-nonnull-survival.png"></picture>

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/bias-nonnull-survival-dark.png"><img alt="survival non-null bias" src="figures/bias-nonnull-survival.png"></picture>

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/power-designs-survival-dark.png"><img alt="survival power by design" src="figures/power-designs-survival.png"></picture>

##### Convergence of the error with n

5812 of 5940 cells ran at two or more sample sizes; the others, and every cell whose error is below 2 Monte Carlo SE at fewer than two sizes, are `undetermined`.
The verdict is the noise-aware power-law fit (binomial / normal likelihood) against the registry's expected order; reported, not gated. See `summary/convergence_summary.csv` (also the log-log regression slope, biased toward 0 where |error| is Monte Carlo noise).

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/convergence-nonnull-survival-dark.png"><img alt="survival convergence of the error with n" src="figures/convergence-nonnull-survival.png"></picture>

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/convergence-grid-nonnull-survival-wald-dark.png"><img alt="survival convergence verdicts: wald" src="figures/convergence-grid-nonnull-survival-wald.png"></picture>

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/convergence-grid-nonnull-survival-score-dark.png"><img alt="survival convergence verdicts: score" src="figures/convergence-grid-nonnull-survival-score.png"></picture>

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/convergence-grid-nonnull-survival-lik-ratio-dark.png"><img alt="survival convergence verdicts: lik_ratio" src="figures/convergence-grid-nonnull-survival-lik-ratio.png"></picture>

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/convergence-grid-nonnull-survival-gradient-dark.png"><img alt="survival convergence verdicts: gradient" src="figures/convergence-grid-nonnull-survival-gradient.png"></picture>

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/convergence-grid-nonnull-survival-bias-dark.png"><img alt="survival convergence verdicts: bias (estimator)" src="figures/convergence-grid-nonnull-survival-bias.png"></picture>

#### Ordinal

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

