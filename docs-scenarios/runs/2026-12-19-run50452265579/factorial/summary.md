# Summary: factorial run, 2026-12-19 (EDI 1.0.6)

## Goal
The setting: a marketing 2 x 2 factorial with email subject line (A) and send time (B), 200 customers, and a binary purchase outcome. A careful applied statistician wants:
- a balanced 50/cell assignment;
- each main effect on the risk-difference scale with a CI and p-value, plus a design-based (randomization) p-value;
- the interaction with a CI;
- a clear statement of which estimand each EDI object targets: conditional vs marginal, RD vs log OR, adjusted vs unadjusted;
- cross-checks against `lm`/`sandwich`, `glm`, `mantelhaen.test` and `clubSandwich`.

## What I did (analysis.R; supporting checks in checks1-7.R; data in dat.csv)
- **Data.** Simulated with base R, seed 20261219. True cell risks: A0B0 .20, A1B0 .35, A0B1 .20, A1B1 .45, plus a small loyalty covariate effect. True main effect of A is .20, of B is .05; true interaction is .10.
- **Assignment.** Followed the article recipe: `DesignFixedFactorial(list(subject = 2))` for A, then `DesignFixedBlocking(strata_cols = "A")` for B. This gave 50 per cell.
- **Main-effect designs.** Built them as the article does: `DesignFixedBlocking` on the other factor, with `w_precomputed`.
- **Classes run** (main effects of A and B):
  - RiskDiff: default Wald (HC2 + Bell-McCaffrey), HC0, percentile bootstrap, jackknife-Wald, randomization p-value.
  - GCompRiskDiff.
  - LogRegr under all three estimands.
  - CMH, ExactFisher, SimpleAverageDiff.
- **Results.** The A main effect was RD 0.170, CI [0.043, 0.297], p = 0.009, randomization p = 0.02. The B main effect was 0.116 [-0.012, 0.243], p = 0.075.
- **Cross-checks.** Everything matched to 6 digits or better:
  - RiskDiff SEs for HC0/HC1/HC2/HC3/classical vs `sandwich::vcovHC`; the default CI vs clubSandwich CR2/Satterthwaite.
  - LogRegr SEs (HC0/HC2/HC3/classical) vs `glm` + `sandwich`; its marginal RD and log RR vs hand g-computation.
  - GComp delta-method SE vs my hand computation for HC0/HC2/classical.
  - CMH SE vs the documented formula.
  - ExactFisher vs `mantelhaen.test(exact = TRUE)`.
  - Randomization p-values with supplied `permutations`, for both the `score` and `estimate` statistics, vs my hand computation using the documented (1+b)/(1+B) doubled-smaller-tail rule.
- **Interaction.** Computed three ways; all agree at 0.2696 (true value 0.10; RD scale):
  - `lm(y ~ A*B + covs)` + HC0, as the article says: CI [0.025, 0.514], p = 0.031.
  - The difference of two EDI simple-effect estimates (RiskDiff on each level of B).
  - 2 x the EDI RiskDiff coefficient of the XOR contrast `C = 1{A == B}`, blocked on A with A and B as covariates. This reproduces the lm CI exactly.
  - On the logit scale, `glm` gives 1.21, p = 0.061.
  - The article says the interaction SE is about 2x the main-effect SE. Confirmed: 0.125 vs 0.064.
- **Other inputs.** `factors` validation (12 inputs), `n = NULL` with odd n, `seed` reproducibility, `get_w_factorial()` before and after assignment, `design_formula`, `missingness_method` (impute/drop_column/error) on the factorial design.
- **Unequal B.** B with 70/30 allocation within A (`prob_T = 0.3`), then the main-effect analysis with `equal_block_sizes` TRUE/FALSE.

## Which effect each object targets (docs vs behaviour)
- **InferenceIncidRiskDiff.** Covariate-adjusted LPM coefficient. In a balanced 2 x 2 with the other factor as a dummy, this is the main effect (the equal-weight average of the simple effects); without covariates it is exactly 0.17 = (0.04 + 0.30)/2. With unequal B (70/30) it is a precision-weighted average: 0.239, vs an equal-weight main effect of 0.267. The article's "What this recipe does not cover" warns about unequal cells, so I did not count this as a finding.
- **CMH and SimpleAverageDiff.** Unadjusted difference in means. CMH's SE is design-based on the blocks; SimpleAverageDiff ignores them.
- **GCompRiskDiff and LogRegr `marginal_mean_diff`.** Same marginal standardized RD (0.1705). GComp labels it "conditional" and refuses `estimand = "marginal_mean_diff"` (known f3, below).
- **LogRegr `conditional`.** Conditional log OR. **ExactFisher**: the common conditional log OR across the strata of B. Under an interaction the stratum ORs differ, so this is a weighted summary, not "the" main effect.
- **Docs claim** (`?Inference`, `?edi_estimand`): `estimand = "auto"` is "conditional" on every class. Confirmed as a label, including for GComp's marginal RD.

## Could not do / decisions made unattended
- **No randomization CI for an incidence outcome.** `supports("randomization_ci")` is FALSE on every incidence class, and a nonzero `delta` is refused for the randomization test. This is documented (0/1 response cannot be shifted). I used Wald, bootstrap and exact CIs instead.
- **No EDI class estimates the interaction** (as the article says). Decision: report `lm` + HC0 as the primary interaction result. The two EDI-based constructions are a consistency check only; they are my own idea, not a documented recipe.
- **The `score` vs `estimate` p-values differ** (0.008 vs 0.012 with the same permutations). I report the default (`score`) and log the docs conflict (F3).
- **Guesses:**
  - The incidence responses `y` were simulated with `p` slightly varying by loyalty; the risks stay inside (0, 1).
  - I assumed `DesignFixedBlocking(strata_cols = "A")` with a factor A is the intended B step, as in the article. Note that a 0/1 integer column would also be treated as categorical (Changed in 1.0.5).
- **Cross-check packages.** All were available (sandwich, clubSandwich, DescTools, exact2x2, coin, lmtest). emmeans and marginaleffects are not installed; not needed.

## New findings (findings.md)
- **F1:** the RiskDiff/GComp pages say the default Wald SE is HC0; it is HC2.
- **F2:** the CMH/ExtendedRobins unequal-block error suggests `equal_block_sizes = FALSE`, which cannot help those classes.
- **F3:** about 50 pages say the score randomization statistic is opt-in; it is the default, and it changes p.
- **F4:** RiskDiff returns no coefficients or vcov, and its summary has only the treatment row.
- **F5:** the "(got 2)" level-count message.
- **F6:** a sentence in the `?Inference` `get_summary()` docs is cut off ("at the 95 With any ...").

## Known findings re-checked
- `ds-factorial-44358267779-f1` (closed): fixed. The randomization p-value now works for incidence on DesignFixedBlocking (p = 0.02, hand check passes).
- `ds-factorial-44358267779-f2` (closed): behaves differently. `type = "Zhang"` is now refused with "the class registry lists "standard"", and no message recommends Zhang any more.
- `ds-factorial-44358267779-f3` (filed): behaves differently. Default BCa is still NA on a 2-block design, but the warning now recommends `type = "percentile"`, which works. Jackknife `auto`/`observation_within_block` works; `block` is NA with a warning.
- `ds-factorial-44358267779-f4` (closed): fixed. `list(a = 2.5)` is refused ("must be a whole number of levels >= 2 (got 2.5)").
- `ds-factorial-44358267779-f6` (closed): the message fires at `Inference$new()` for a `w_precomputed` design, matching the 1.0.6 docs. A new problem with what it suggests is logged as F2.
- `ds-factorial-44358267779-f7` (closed): not re-tested (no zero-event arm in this data). The help now documents NA plus `edi_procedure_na_warning`.
- `ds-factorial-46127655814-f1` (open): still reproduces. "Fisher exact inference requires iBCRD, blocking, or matching designs." and "InferenceIncidExtendedRobins requires a blocking design with equal block sizes and even allocation." both appear on DesignFixedFactorial, while the article still says the design "works with every inference class".
- `ds-factorial-46127655814-f2` (open): still reproduces. The `unit = "observation"` warning sends the user to `unit = "block"`, which is NA with 2 blocks.
- `ds-factorial-46127655814-f3` (open): still reproduces in the new API. `attr(ci, "estimand")` is "conditional" for GComp's marginal RD. `estimand = "marginal_mean_diff"` is refused, and the error says the class's estimand is "for a regression model, the model-scale coefficient".
- `ds-factorial-46127655814-f4` (open): related. `get_coefficients()` on GComp returns the logistic working coefficients, and `get_vcov()` with the default errors ("does not support the covariance matrix of edi_wald(se = "HC2") ... Use the class's resampling methods instead").
- `ds-factorial-46127655814-f5` (open): still reproduces. ExactFisher with `m =` blocks gives the pooled `fisher.test` p (0.01453).
- `ds-factorial-46127655814-f6` (open): still reproduces. 150/50 `w_precomputed` is accepted, and the redraws are all 100/100.
- `ds-factorial-46127655814-f7` (open): still reproduces. The row names are "2", "1", "1.1", "1.2", ...
- `ds-factorial-44358267779-f5` (dismissed): not re-argued.
