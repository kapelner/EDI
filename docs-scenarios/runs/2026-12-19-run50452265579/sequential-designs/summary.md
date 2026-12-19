# Summary: sequential-designs, run 2026-12-19 (EDI 1.0.6)

## What I set out to do
A clinic enrolls patients one at a time over a year with no planned sample size (`n = NULL`),
two baseline covariates at arrival (`age_z` continuous; `severity` integer 0-4 with many ties),
continuous outcome measured 1-3 months after enrollment. A careful statistician wants: an
allocation that balances the covariates, is reproducible from a seed and an event log, keeps
matched pairs intact for KK designs, an interim look and a final analysis with estimate, 95% CI
and p-value, each cross-checked against `lm()` / `sandwich` / `clubSandwich` / `lme4`.

Data: simulated with base R (`sim_data.R`, seed 20261219): 60 patients on distinct days in
1..365, outcome delay 30-90 days, and three very late outcomes (subjects 4, 11, 27) arriving on
days 430, 420, 410 (after enrollment ended, in reverse order). True effect 0.8; a second run
with effect 0.

## What I finished (`analysis.R`)
- Efron, Atkinson, KK14 and KK21, all `n = NULL`, `seed = 7041`, events in calendar order
  (enrollment and outcome interleaved, out of order, late).
- Interim look at day 240 (43 enrolled, 27 outcomes). Inference on the live design is refused
  ("This experiment is incomplete as all responses aren't recorded yet."), as the article says.
  Because early subjects' outcomes are very late, the earlier run's "replay the first k
  subjects" workaround is not possible here. **Decision:** follow the article's
  complete-case recipe (`DesignFixedBernoulli` + `w_precomputed`, asymptotic OLS only),
  reported as a descriptive interim look with no alpha spending (the docs say the sequential
  designs have no interim analysis or stopping rule).
- Final results (effect 0.8, default `InferenceContinOLS` / `InferenceContinKKOLSOneLik`):

  | design | look | n | analysis | est | 95% CI | p | rand p (r=499) |
  |---|---|---|---|---|---|---|---|
  | Efron | interim (cc) | 27 | OLS | 1.070 | [0.397, 1.742] | 0.0034 | |
  | Efron | final | 60 | OLS | 1.017 | [0.501, 1.533] | 0.00023 | 0.004 |
  | Atkinson | interim (cc) | 27 | OLS | 0.823 | [0.095, 1.551] | 0.028 | |
  | Atkinson | final | 60 | OLS | 0.622 | [0.142, 1.102] | 0.012 | 0.028 |
  | KK14 | interim (cc) | 27 | OLS | 1.085 | [0.425, 1.746] | 0.0026 | |
  | KK14 | final | 60 | KKOLSOneLik | 0.797 | [0.247, 1.347] | 0.0059 | 0.016 |
  | KK21 | interim (cc) | 27 | OLS | 1.052 | [0.367, 1.737] | 0.0043 | |
  | KK21 | final | 60 | KKOLSOneLik | 1.108 | [0.611, 1.606] | 0.00008 | 0.004 |

  Null effect (final): Efron 0.217 (p 0.40), Atkinson -0.178 (p 0.46), KK14 -0.003 (p 0.99),
  KK21 0.308 (p 0.22). All CIs contain their estimates, all p in [0, 1], no NA.
- Cross-checks: `InferenceContinOLS` estimate = `lm()` exactly; its default CI/p are HC2 +
  Bell-McCaffrey df (matches `sandwich::vcovHC(HC2)` and `clubSandwich` CR2/Satterthwaite with
  singleton clusters exactly), not `lm()` (F1); with `edi_wald(se = "class_default")` it matches
  `confint(lm)` / `summary(lm)` exactly. On KK designs the default is pair-clustered CR2
  (matches `clubSandwich` CR2 with pair ids: SE 0.254, df 29.9, p 0.0246).
  `InferenceContinKKGLMM` = `lme4::lmer(REML = FALSE)` estimate (0.6005, singular fit in both).
- Matching promises: every pair has one treated and one control, the later member gets the
  opposite of the earlier; `draw_ws_according_to_design()` redraws keep every pair 1:1; with
  `n = NULL` matching starts once more than p + 2 subjects have arrived (first pair at t = 7);
  KK21 first uses weights exactly when 2(p + 2) = 8 outcomes are known (assignment 21 under
  delayed outcomes); weights favor the prognostic covariates.
- Reproducibility promises: replaying the event log in a fresh seeded design with random
  session noise in between gives identical w (all 4 designs) and identical pairs (KK);
  `n = NULL` and `n = 60` give the same w for Efron and Atkinson (KK14 differs, as the burn-in
  differs); repeated `draw_ws_according_to_design()` identical; `set_seed()` makes the
  randomization p reproducible; for KK21 the outcome timing changes 12 of 60 assignments
  (documented).
- Randomization CI/p duality on Efron (OLS) and KK14 (KKOLSOneLik): p = 0.05 at both CI
  endpoints with the same seed.
- KK21 and KK21stepwise with `n = NULL` and `condition_on_ws_for_rand_tests = TRUE/FALSE`:
  all run; the exact (FALSE) interval takes ~8-9 s (r = 99) vs 0.1 s; under FALSE the
  automatic CI statistic switches from "score" to "estimate" (consistent with the docs).
- `InferenceSuite` on a complete `n = NULL` KK21 design: 13 classes, all "ok", 23 s.
- Stale Inference object after continued open enrollment (F2).
- `sequential_imputation = "incremental"` vs `"full"` with missing covariates under
  `n = NULL` KK14 (both work, estimates 0.8043 vs 0.8049); `imputation_refit_proportion` and
  `sequential_imputation` validation messages are clear.
- Documented behaviours confirmed: a non-convertible covariate ("1.7a") is refused with a
  message naming the column and the design is unchanged; "1.7" for a numeric column is
  converted silently; subject n + 1 refused with a clear message when `n` is set.

## What I could not do and why
- An interim analysis that keeps the KK pair structure: no documented way to analyze a subset
  of a KK design, and the replay workaround needs early outcomes to be in. The complete-case
  interim analysis ignores pairs (the article says so).
- No group-sequential (alpha-spending) analysis exists in EDI; the interim results above are
  not adjusted for multiplicity.

## Places I had to guess
- Interim method (complete-case `DesignFixedBernoulli`, asymptotic only), per the article
  "When some outcomes never arrive".
- Which analysis to report as primary: `InferenceContinOLS` for Efron/Atkinson,
  `InferenceContinKKOLSOneLik` for KK (the article's recommendation), defaults otherwise.
- What `n` the KK14 threshold uses under `n = NULL` (still undocumented, known f2): the
  allocation under `n = NULL` equals none of n = 60, 120, 1000, 1e5 with the same start time.

## Known findings re-checked
- `ds-sequential-designs-44358267779-f1` (closed): still fixed; n = NULL designs are analyzed (suite, OLS, KKOLSOneLik).
- `ds-sequential-designs-44358267779-f2` (closed): still fixed; KK14/KK21 assign all 60 subjects under n = NULL.
- `ds-sequential-designs-44358267779-f6` (closed): still fixed; out-of-order and very late outcomes accepted under n = NULL.
- `ds-sequential-designs-46127655814-f2` (open): still reproduces; `?DesignSeqOneByOneKK14` and the article still define the threshold with "the design's target (planned) sample size" and say nothing about n = NULL (only `t_0_pct`).
