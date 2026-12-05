# Summary: ordinal scenario, 2026-12-05 (EDI 1.0.5)

## What I set out to do
Analyze a simulated pain trial (n = 90, 5 ordered levels, level 5 unused in the treated arm, covariates age/female/base_pain) with every ordinal inference class the docs offer. For each, report the estimate, CI and p-value and cross-check against standard packages. The previous run covered the fixed-design classes thoroughly, so I re-ran those briefly and spent most of the time on what it did not reach: the KK-design ordinal classes, the changed GComp page, missing covariates, and DesignFixedBinaryMatch.

## What I finished
- **Fixed Bernoulli design (prob_T = 0.4, 62 control / 28 treated; treated arm has no level 5).** PO, PPO, AdjCat, Cloglog, Probit, Cauchit, ContRatio, Stereotype, GComp, JT and Ridit all give an estimate, a Wald CI and a p-value.
  - Against `ordinal::clm`, the logit, probit and cloglog fits agree to 3+ digits (est diff ≤ 1.1e-4). The cauchit difference is 7.3e-4 (known F5).
  - AdjCat agrees with `VGAM::vglm(acat(parallel = TRUE))` to 1e-4. ContRatio agrees with `VGAM cratio` (est diff 7e-5; SE about 0.15% larger in EDI).
  - The PO LR p-value (0.028801) and LR CI (0.0956, 1.7820) match the clm LR test and profile CI to 4–5 digits. Score and gradient p-values are close.
  - GComp agrees with my clm + delta-method reimplementation to 1e-4 (default and `~1`). With `~age` the difference is 1e-3, from the PO under-convergence (F5).
- **KK14 design (n = 90; 42 pairs + 6 reservoir).**
  - KKCLMM (logit/probit/cloglog/cauchit) and KKGLMM agree with `clm`/`clmm` to 5 digits (sigma_b ≈ 0). The `clmm` cloglog mismatch is the documented `ordinal` link swap, not EDI.
  - KKGEE agrees with `multgee::ordLORgee(LORstr = "uniform"/"category.exch")` exactly, with its sign negated as documented.
  - PairedSignTest matches a hand computation exactly.
  - KKCondAdjCat matches `clogit` only with strata = pair × cut (F1). Its treatment-only model gives NA (F2).
  - Resampling: randomization p (default and `type = "score"`, `alternative = "less"`), jackknife Wald CI/p and Bayesian bootstrap all work. The nonparametric bootstrap is rejected on KK14, as documented. KKGLMM's LR/score/gradient methods match clm, but `set_testing_type` is ignored (F3). `use_rcpp = FALSE` fails for KKGLMM (F4) and works for KKCLMM. delta ≠ 0 gives the error "TO-DO" (F5).
- **DesignFixedBinaryMatch.** All KK classes and PO run, including the percentile bootstrap and randomization p. KKCLMM agrees with `clmm` (0.94127 vs 0.94129).
- **Missing covariates.** `impute` works, with or without missingness indicators. `drop_column` agrees with `clm(yf ~ w + female)` (0.61601 vs 0.61565, again F5-sized). `error` stops at Inference `$new()` with a clear message.

## What I could not do, and why
- `ordinal_levels` (documented on ?Design `$new()`) cannot be tested: `DesignFixedBernoulli$new()` rejects it ("unused argument"), and ?Design says the class is abstract/internal. So I could not declare a level that is unused in both arms. I did not log this as a finding because the page is marked "Internal".
- I did not reach the InferenceSuite weighting options, blocking/cluster designs, KK21, or Stereotype with Bartlett-exact. I ran out of time.

## Places I had to guess
- What ?InferenceOrdinalGCompMeanDiff means by "expected category score": I assumed scores 1..K whatever the numeric coding (1,2,4,5,6 gave the same value as 1..5, which supports this).
- The KKGEE working LOR structure is not documented. By matching numbers it is `uniform` (= `category.exch` here).
- What KKCondAdjCat's stratum is: I inferred it by trying `clogit` variants (F1).
- Whether "TO-DO" (F5) is a deliberate stub. The docs say NA, so I logged it.

## Known findings re-checked
- `ds-ordinal-44883784401-f1`: still reproduces. PPO with no non-parallel terms gives CI (0.07646, 1.78045) and p 0.03304, against PO (0.08804, 1.76887) and p 0.03037.
- `ds-ordinal-44883784401-f2`: still reproduces. `nonparallel = "bogus"` is silently accepted (estimate 0.928456 = PO).
- `ds-ordinal-44883784401-f3`: behaves differently. `benchmark_asymp_two_sided_pval_breakdown()` no longer exists on InferenceOrdinalPropOddsRegr ("attempt to apply non-function"), so it cannot be compared.
- `ds-ordinal-44883784401-f5`: still reproduces (PO 0.928456 vs clm 0.928343; cauchit 1.068325 vs 1.067594). New symptoms:
  - The PO estimate depends on the numeric coding of the same ordered levels: 1..5 → 0.928456, 11..15 → 0.923954, 2,4,..,10 → 0.929826. GComp moves the same way (0.52733 vs 0.52501).
  - `set_optimization_alg("newton_raphson")` gives bit-identical estimates to `"lbfgs"`, so it does not help on the R6 class.
- `ds-ordinal-44883784401-f6`: still reproduces. alpha = 1.5 gives the reversed CI (1.2177, 0.6392); alpha = -0.1 gives NaN NaN with only a base "NaNs produced" warning.
- `ds-ordinal-44883784401-f7`: behaves differently. alpha = 1 no longer errors and returns the degenerate interval (0.928456, 0.928456).
- `ds-ordinal-44883784401-f8`: still reproduces. Ridit on a constant y gives estimate 0, CI NA NA, p NA, nonestimable FALSE, no warning.
- `ds-ordinal-44883784401-f9`: still reproduces. Under separation, PO gives -15.27 with CI (-350.5, 319.9), not flagged nonestimable, no warning, and the LR CI is NA NA. GComp under the same separation returns a finite CI (-1.864, -1.327) and p = 0 with no warning.
- `ds-ordinal-44883784401-f10`, `-f12`, `-f4`: not re-checked (f12 and f4 are dismissed; I did not run InferenceSuite).

## Cross-check packages
MASS, ordinal, VGAM, multgee, survival, glmmTMB and coin are all installed and were used (except coin).
