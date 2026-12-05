# Summary: incidence (binary outcome), EDI 1.0.5, run 2026-12-05

## What I set out to do
A careful applied statistician analysing a 150-person vaccine trial with rare infections would want three things: the risk difference with a small-sample-robust CI (Newcombe / Miettinen-Nurminen), the odds ratio with an exact conditional CI and p-value, and the risk ratio. Every one of them should stay valid when the vaccine arm has zero infections, and each should agree with standard references to 3 digits. Earlier runs had already covered iBCRD 75/75, Bernoulli and BinaryMatch, so I spent the time on what they did not reach and on the pages changed since the last run: Wald, RiskDiff, ExactFisher, ExactZhang, ExactBinomial, ExtendedRobins, CMH and CondLogit.

## What I finished (all in `analysis.R`, output in `analysis.out`)
- **iBCRD, unequal arms (prob_T = 0.6: 90 vaccine / 60 placebo).** Two scenarios: rare events (3/90 vs 12/60) and a zero cell (0/90 vs 12/60).
  - Wald, Newcombe and MN risk differences match `DescTools::BinomDiffCI` to 6 digits.
  - RiskDiff matches `lm` + HC0 sandwich (est, CI, p).
  - LogRegr Wald and LR p match `glm` / deviance difference.
  - LogRegr LR CI on the rare data agrees with `confint(glm)` profile to 3 dp (-3.4954/-0.7781 for the `~1` model).
  - ExactFisher matches `fisher.test` for CI, alpha = 0.1 and `delta = -1`.
  - ModPoisson and LogBinomial match `glm` (+HC0) on the rare data.
  - BinomialIdentity's LR CI matches a hand profile likelihood to 6 digits once the hand optimizer is tightened.
- **Zero cell.** Each class's report, followed message by message:
  - LogRegr LR CI is `NA NA` (F1).
  - GComp advises a method it does not have (F2).
  - LR-bootstrap CI is `NA 514` (F7).
  - ExactFisher's estimate is NA with a warning, and its CI/p still match `fisher.test`.
- **DesignFixedBlocking by site (3 x 50), one site with no events.**
  - CMH matches the documented formula `(2/n) sqrt(sum n1b n0b/(nB-1))` exactly.
  - Stratified ExactFisher matches `mantelhaen.test(exact = TRUE)` (also at alpha = 0.1). `delta != 0` errors as documented.
  - ExtendedRobins runs. I could not check it, because the help page gives no formula (only "Azriel et al. 2026, Eq. 12-13").
  - Integer site enters regressions as a linear term (F3). Randomization p-value refused (F4).
- **Unequal blocks (40/50/60, factor site, `equal_block_sizes = FALSE`) with a zero cell.** CMH and ExtendedRobins refuse, as documented. Stratified Fisher matches `mantelhaen.test`. RiskDiff with a factor site matches `lm(... + factor(site))`.
- **DesignFixedBernoulli.** Zhang reduces to `fisher.test` as documented, and its CI inverts the minlike p. Its lower bound -5.6981 differs from `exact2x2(tsmethod = "minlike")` -5.6840, but I checked directly that the minlike p equals 0.05000 at -5.698, so EDI is right and exact2x2's bound is conservative. The default randomization p and `type = "Zhang"` work on Bernoulli.
- **KK14 sequential matching (67 pairs + 16 reservoir).** Zhang's Fisher, Stouffer and min_p combined p-values match a hand computation (`binom.test` on discordant pairs plus `fisher.test` on the reservoir) exactly, at 11 `delta` values each. The CI endpoints sit at the documented jumps. ExactBinomial matches `binom.test` / Clopper-Pearson, and its central p at `delta = -1` matches the central formula. Matched ExactFisher matches `mantelhaen.test(exact = TRUE)` with pairs plus a pooled reservoir stratum.
- **Resampling on rare data** (Newcombe, LogRegr, ModPoisson): BCa, percentile, m-out-of-n, subsampling, Bayesian bootstrap and jackknife. This turned up F5 (Bayesian CI and p disagree) and F6 (separated jackknife replicate kept silently).
- **Imputation and formulas.** Missing `age` (3 values) is imputed and gets an `age_is_missing` column; LogRegr equals `glm` on `get_X_imp()`. `model_formula = ~ 1` equals `glm(y ~ w)`, and GComp with `~ 1` equals the raw RD.

## What I could not do, and why
- ExtendedRobins SE: no formula in the help page, and the paper is not available offline. It ran, but I did not verify it.
- Randomization p-values on iBCRD and blocking designs are refused (known f7 and F4), so I had no design-based randomization test there. Exact Fisher / MH served as the conditional randomization test.
- `exact2x2::uncondExact2x2` exact RD/RR: EDI offers no exact RD or RR class, so there was nothing to compare against.
- InferenceSuite on the blocking designs and the Bartlett methods: not reached for lack of time.
- PropCIs, ratesci, logistf and brglm2 are not installed. I used DescTools, exact2x2, sandwich and stats instead.

## Places I had to guess
- The getters `get_matching_cluster_ids()` and `get_block_ids()` have no help page. I took `get_block_ids() == 0` to mean reservoir, and the hand Zhang/MH computations built on that reproduced EDI exactly.
- How "Stouffer (averaged z-scores)" turns two-sided p-values into z: I guessed `(z1 + z2)/sqrt(2)` with `z = qnorm(1 - p/2)`, and that matched EDI.
- How the "percentile" Bayesian-bootstrap p-value is computed: I identified it numerically as the mean-shifted test (F5).
- For the zero-cell LR interval, I took `(-Inf, profile upper bound)` as the right answer (F1).

## Known findings re-checked
- `ds-incidence-44883784401-f1` (RR scale inconsistency): still reproduces. GCompRR estimate 0.170 (ratio scale), while ModPoisson -1.787 and LogBinomial -1.744 are log ratios.
- `ds-incidence-44883784401-f2` (LogBinomial silent NA on zero cell): still reproduces. NA estimate, CI and p with no warning, also with `set_testing_type("lik_ratio")`.
- `ds-incidence-44883784401-f3` (ModifiedPoisson zero cell): behaves differently now. It warns `edi_covariate_dropped_warning` (covariates dropped because the treatment coefficient exceeds 25), but the reduced model still reports log RR -22.39, CI (-22.94, -21.84) and p = 0, with no separation warning.
- `ds-incidence-44883784401-f4` (dismissed; ExactFisher NA estimate): now documented and warns `edi_procedure_na_warning` with reason `exact_fisher_conditional_mle_infinite`. Not re-argued.
- `ds-incidence-44883784401-f6` (KK CondLogit zero cell): still reproduces for OneLik on KK14 (estimate NA, CI `NA NA`, no warning).
- `ds-incidence-44883784401-f7` (iBCRD rand p "Use Zhang" then refused): still reproduces with the same two messages. The same pair now also shows on DesignFixedBlocking (reported as F4, the false-docs angle), and the new separation warning of LogRegr/GComp also recommends `compute_rand_two_sided_pval()` on such designs.
- `ds-incidence-44883784401-f9` (GComp RR separated fit reported as ok): the GComp RR zero-cell output is still p = 0 with CI (1.0e-10, 3.1e-10), now with an `edi_logistic_separation_warning`. I did not re-run the Suite.
- f5, f8 and f10: not re-checked. f8's pattern (separated replicates kept silently) shows up again in the jackknife (F6).
