# Summary: incidence scenario, EDI 1.0.7 (2026-12-26)

## What I set out to do
A careful applied statistician analysing a 150-person vaccine trial with rare infections would want:
- the risk difference with a small-sample-robust interval (Newcombe / Miettinen-Nurminen), plus the Wald RD for comparison;
- the odds ratio with an exact conditional (Fisher) interval and p-value;
- the risk ratio (log-binomial / modified Poisson / g-computation);
- covariate-adjusted versions;
- randomization-based p-values;
- an honest account of what each method reports when the vaccine arm has zero infections.

Data: simulated with base R (`set.seed(2026)` for covariates age/female; `set.seed(77)` for outcomes):
- iBCRD 75/75 with 4/75 vs 20/75 infections, and a zero-cell version (0/75 vs 20/75);
- Bernoulli design, `prob_T = 0.4` (52/98 split), rare and zero-cell;
- DesignFixedBinaryMatch with 75 pairs, rare and zero-cell (d+ = 0);
- a 16-subject iBCRD pilot (1/8 vs 5/8) for exact randomization enumeration.

## What I finished (all cross-checks to ≥ 4 significant digits unless noted)
- **New API.** EDI 1.0.7 has a new unified API: `compute_estimate/se/pval/ci(procedure = edi_wald()/edi_asymp()/edi_exact()/edi_randomization()/edi_bootstrap()/edi_jackknife()/edi_param_bootstrap())`. The old `compute_*_confidence_interval` methods are gone. Everything below uses the new verbs.
- **RD**:
  - Wald matches the hand formula (CI, p, alpha = 0.1, delta = −0.1, one-sided).
  - Newcombe and MN match `DescTools::BinomDiffCI` (score, mn), on rare and zero-cell data.
  - `InferenceIncidRiskDiff` default (HC2 + Bell-McCaffrey df) matches `clubSandwich::coef_test(CR2, Satterthwaite)`, unadjusted and adjusted for age + female. Its `class_default` matches HC0 with the normal reference, `classical` matches `confint(lm)`, and HC3 matches `vcovHC` HC3 with t(n−p).
  - GComp RD matches the hand standardization; LogRegr `estimand = "marginal_mean_diff"` gives the same estimate, and its HC0 CI matches GComp's HC0 CI.
  - BinomialIdentity score and LR CIs invert their own p-values exactly (p = 0.05 at each bound), also on zero-cell data.
- **OR**:
  - ExactFisher matches `fisher.test` (estimate, CI, p, delta = −1, `alternative = "less"`, alpha = 0.1, `pval_epsilon`) and `exact2x2(tsmethod = "central")`; on matched pairs it matches `mantelhaen.test(exact = TRUE)`.
  - LogRegr HC2/classical match `glm` + `sandwich`. LRT and Rao p-values match `anova(test = "LRT"/"Rao")`, and the LR CI matches `confint(glm)` to 1e-4.
  - Probit HC2 matches.
  - Zhang on Bernoulli equals Fisher's p; its CI is within 0.004 of `exact2x2(minlike)`, which is known to be more conservative.
  - ExactBinomial matches `binom.test` / `exactci::binom.exact(central)` on discordant pairs.
  - KK CondLogit OneLik/IVWC estimates match `clogit`; the IVWC CI equals clogit's Wald CI.
- **RR**: LogBinomial and ModPoisson (HC2, HC0, classical) match `glm(binomial(log))` / `glm(poisson)` + `sandwich`. GComp RR's class_default CI equals the Katz log interval. The explicit-df formula `exp(log RR ± q·SE/RR)` from `?edi_wald` was confirmed for df = Inf and df = 30 (CI and p).
- **Randomization**: exact enumeration on the n = 16 pilot gives p = 0.118881, equal to the hypergeometric |RD| p and to Fisher's p. One-sided p = `phyper`. The `max_N_W_exact_enumeration` / `enumeration = "auto"` rules behave as documented. Monte Carlo randomization works on iBCRD.
- **Zero cell**:
  - Newcombe, MN, Wald RD, BinomialIdentity LR/score and ExactFisher (`-Inf` lower bound = `fisher.test`) all give valid output.
  - LogBinomial and the KK cond-logit classes now return NA with explicit warnings.
  - LogRegr / Probit / GComp warn about separation.
  - I followed every warning's advice literally. Results are in F2 and under the re-checks below.
- **InferenceSuite** `run_all_inference` with `procedures = list(edi_wald(), edi_exact(), edi_asymp(test = "lik_ratio"))` on zero-cell data.
- CI/p-value duality checked at the bounds for MN, Newcombe, Wald, LogRegr score/LR, LogBinomial score/LR and BinomialIdentity score/LR: all give p = 0.05 at the bounds.
- **Fisher duality**: ExactFisher's CI is the central interval, while its p-value is minlike (p = 0.025 / 0.038 at the bounds). This is the same as `fisher.test`, and the page does not claim the two are duals, so I did not report it.

## New findings (details in findings.md)
- **F1** (false docs): `?InferenceIncidGCompRiskRatio` says `delta` is on the ratio scale with `delta = 1` as no effect, but every `delta != 0` is refused, and `delta = 0` tests RR = 1. A non-unit RR null cannot be tested with this class.
- **F2** (useless message): on zero-cell data, the Wald-unavailable warning of LogBinomial / ModPoisson recommends `edi_bootstrap()`, which then returns NA. LogBinomial's stated reason (`sandwich_design_unavailable`) is not the real cause.
- **F3** (inconsistency): on iBCRD, jackknife `unit = "observation"` is advertised but refused with a message calling the design a one-block blocking design. `unit = "block"` then runs and is really leave-one-out, so the printed spec names the wrong unit.
- **F4** (false message): the `alpha` validation messages state contradictory legal ranges.

## What I could not do, and why
- I did not test blocked designs (CMH / ExtendedRobins on `DesignFixedBlocking`), Bartlett tests, subsampling or m-out-of-n, for lack of time (about 80 minutes). Earlier runs covered some of these.
- `logistf`, `brglm2`, `PropCIs` and `ratesci` are not installed, so I had no Firth / penalized reference for the zero-cell OR and no exact unconditional RD/RR reference.
- I could not compare EDI's jackknife numbers on separated data with a reference: the leave-one-out fit stops at an arbitrary point (glm −18.6, EDI about −25).

## Places I had to guess
- I used `model_formula = ~ 1` for all unadjusted cross-checks, because the default formula silently adjusts for every design covariate. This explained an apparent 1e-3 RiskDiff mismatch before I realized it.
- I took the pair ids for `DesignFixedBinaryMatch` from `des$get_block_ids()`, which is undocumented for this design.
- I read the suite's "N left out" count as counting rows (procedures), not classes.
- For F3, I assumed "observation" (plain leave-one-out) is the right unit for complete randomization, based on how `DesignFixedBernoulli` behaves.

## Known findings re-checked
- `ds-incidence-44883784401-f1` (closed): GComp RR still reports the raw ratio while LogBinomial/ModPoisson report the log RR, but the help page now documents this. The ratio-scale `delta` claim is wrong (new F1).
- `ds-incidence-44883784401-f2` (closed): fixed. LogBinomial zero-cell now gives NA with `edi_nonestimable_estimate_warning` (`log_binomial_arm_without_events`).
- `ds-incidence-44883784401-f3` (closed): fixed. ModPoisson zero-cell now warns about separation and returns NA CI/p with a reason (but see F2).
- `ds-incidence-44883784401-f4` (dismissed): ExactFisher NA estimate now comes with an explicit warning, as documented.
- `ds-incidence-44883784401-f6` (closed): fixed. On BinaryMatch with d+ = 0:
  - KK CondLogit OneLik / GLMM OneLik / GLMM IVWC return NA with warnings;
  - IVWC returns −21.2 with a separation warning and an NA CI;
  - GEE returns NA with a warning.
- `ds-incidence-44883784401-f7` (closed): fixed. iBCRD `edi_randomization()` p works (0.002). `type = "Zhang"` is refused with an honest message ("the class registry lists standard").
- `ds-incidence-44883784401-f9` (closed): changed. ExactFisher's row is still marked "nonest", but its exact p and CI now appear and enter the combined evidence. Separated fits are still marked "ok" (GComp RR p = 0, CI 2e-10 to 5e-10) but are left out of the combined p.
- `ds-incidence-47501632286-f1` (open): still returns `c(NA, NA)` for the LR CI on zero-cell data (profile upper bound is −2.640 by hand), but it is no longer silent: an `edi_procedure_na_warning` (`lik_ratio_confidence_interval_unavailable`) now fires. The score CI behaves the same.
- `ds-incidence-47501632286-f2` (open): still reproduces. The GComp RD/RR separation warning now recommends `procedure = edi_asymp(test = "lik_ratio")`, which is refused with "InferenceIncidGCompRiskDiff does not support likelihood tests".
- `ds-incidence-47501632286-f5` (open): behaves differently on my data. The default (percentile) Bayesian-bootstrap CI is (−3.31, −0.83) and the p-value is 0.004, which agree. I did not rebuild the original 1-event scenario.
- `ds-incidence-47501632286-f6` (open): still reproduces with 1 event in the vaccine arm:
  - LogRegr `estimate_type = "jackknife_bc"` gives +14.59 for a log OR of −3.29, and the jackknife-Wald CI is (−22.5, 51.6), with no warning;
  - ModPoisson's jackknife-Wald CI is now NA with a warning, but its `jackknife_bc` estimate (+14.86) still comes with no warning.
- `ds-incidence-47501632286-f7` (open): still reproduces. `edi_param_bootstrap(B = 199)` LR CI on zero-cell data is `c(NA, 364.16)` (with a warning), while the LR bootstrap p at 0 is 0.01.
- Not re-checked: `44883784401-f5`, `-f8`, `-f10`, `47501632286-f3`, `-f4` (blocking-design and Bartlett paths).
