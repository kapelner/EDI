[← Campaign 2026-12-16-07f89a8a summary](README.md)

# Data

* Tables: [`summary/calibration_summary.csv`](summary/calibration_summary.csv) (size, coverage, with n_eff, expected order, level and rule per cell),
  [`summary/confirmation_summary.csv`](summary/confirmation_summary.csv) (every cell the screen flagged, with its confirmation verdict),
  [`summary/triage.csv`](summary/triage.csv) (failing cells grouped by class x procedure x metric, with pattern, worst cell and a command to reproduce it),
  [`summary/low_yield_summary.csv`](summary/low_yield_summary.csv) (cells with finite p-values or CIs in fewer than half the replicates),
  [`summary/warnings_summary.csv`](summary/warnings_summary.csv) (cells whose fits raised warnings: rows per warning kind, model-changing flags),
  [`summary/null_bias_summary.csv`](summary/null_bias_summary.csv) (with the `bias_sd_large_n` flag),
  [`summary/power_summary.csv`](summary/power_summary.csv) (power, and coverage of the true estimand),
  [`summary/nonnull_bias_summary.csv`](summary/nonnull_bias_summary.csv) (bias at beta_T != 0, with `bias_sd_large_n`),
  [`summary/design_comparison.csv`](summary/design_comparison.csv) (paired power tests, each design vs Bernoulli),
  [`summary/convergence_summary.csv`](summary/convergence_summary.csv) and [`summary/convergence_points.csv`](summary/convergence_points.csv),
  [`summary/balance_summary.csv`](summary/balance_summary.csv) (covariate balance per design and n: Mahalanobis, SMD, variance ratio, KS, energy),
  [`summary/pvalue_curves.csv`](summary/pvalue_curves.csv) (null p-value CDF minus u, the p-value curve figures).
* Raw per-replicate rows: the `study-rows` artifact of each workflow run ([49927283790](https://github.com/kapelner/EDI/actions/runs/49927283790), [49992726209](https://github.com/kapelner/EDI/actions/runs/49992726209), [50053008377](https://github.com/kapelner/EDI/actions/runs/50053008377), [50142833339](https://github.com/kapelner/EDI/actions/runs/50142833339), [50206068347](https://github.com/kapelner/EDI/actions/runs/50206068347), [50268781074](https://github.com/kapelner/EDI/actions/runs/50268781074), [50335917082](https://github.com/kapelner/EDI/actions/runs/50335917082), [50399808926](https://github.com/kapelner/EDI/actions/runs/50399808926), [50441854115](https://github.com/kapelner/EDI/actions/runs/50441854115), [50464975393](https://github.com/kapelner/EDI/actions/runs/50464975393), [50498308617](https://github.com/kapelner/EDI/actions/runs/50498308617), [50536795688](https://github.com/kapelner/EDI/actions/runs/50536795688), [50576616862](https://github.com/kapelner/EDI/actions/runs/50576616862), [50609596827](https://github.com/kapelner/EDI/actions/runs/50609596827), [50647398198](https://github.com/kapelner/EDI/actions/runs/50647398198), [50666992998](https://github.com/kapelner/EDI/actions/runs/50666992998), [50690833929](https://github.com/kapelner/EDI/actions/runs/50690833929), [50729468559](https://github.com/kapelner/EDI/actions/runs/50729468559), [50766818612](https://github.com/kapelner/EDI/actions/runs/50766818612), [50831559573](https://github.com/kapelner/EDI/actions/runs/50831559573), [50894141647](https://github.com/kapelner/EDI/actions/runs/50894141647), [50949964053](https://github.com/kapelner/EDI/actions/runs/50949964053), [51001991131](https://github.com/kapelner/EDI/actions/runs/51001991131), [51063386423](https://github.com/kapelner/EDI/actions/runs/51063386423), [51159441814](https://github.com/kapelner/EDI/actions/runs/51159441814), [51245009710](https://github.com/kapelner/EDI/actions/runs/51245009710), [51279635274](https://github.com/kapelner/EDI/actions/runs/51279635274), [51320326103](https://github.com/kapelner/EDI/actions/runs/51320326103)), one `rows.csv.xz` per wave (read it in R with `read_csv_fast(xzfile("rows.csv.xz"))`; kept 60 days, so the last two campaigns; a GitHub login is needed to download).
  One row per replicate x class x formula x procedure:
  `inf_class` (EDI inference class), `inf_procedure` (`wald`, `score`, `lik_ratio`, `gradient`, `exact`, `rand`, and
  `rand_score` for the KK CLMM classes in campaigns that have it),
  `formula` (`~1` or `~.`), `beta_T_hat` (treatment-effect estimate), `ci_beta_T_a` / `ci_beta_T_b` (95% CI
  ends; NA for `rand` and `rand_score`, p-value only), `pval` (two-sided, H0: beta_T = `null_value`), `null_value` (0 on the
  class's scale), `fit_secs`, `status` (`ok`, `nonestimable`, `unsupported` (the class refused the procedure), `error`), `message` (error text), then the cell:
  `response_type`, `design`, `prob_T`, `n` (as run), `n_nominal` (as planned; pair-switching runs 52 for 50),
  `p` (covariates), `rep` (sets the seed: the same `rep` is the same subjects on every design), `effect_label`
  (`null`, `power20`, `power50`, `power80`), `beta_T` (the true effect, 0 under the null) and `estimand_true`
  (the true value of the class's own estimand, which coverage and bias are measured against: `null_value` under
  the null; NA at beta_T != 0 where there is none). Result columns
  are rounded to 7 significant digits; the published tables use the unrounded values.

[← Campaign 2026-12-16-07f89a8a summary](README.md)
