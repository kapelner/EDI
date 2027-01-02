# Summary: factorial designs, EDI 1.0.7 (run 2027-01-02)

## Goal
A 2 x 2 marketing factorial: email subject line (A) x send time (B), n = 200, binary purchase outcome. The data were simulated in base R with a fixed seed. A has a main effect (log-OR 0.9), B has no effect at A = 0, and there is a small interaction (log-OR 0.35). Covariates are age and prior purchases. A careful applied statistician would want:
- a balanced 2 x 2 assignment (50 per cell);
- each main effect (averaged over the other factor) with a CI, a model-based p-value and a design-based p-value, cross-checked against standard software;
- the interaction with a CI and a p-value, with its lower power acknowledged;
- a clear statement of the estimand each EDI object targets.

## What was done (see `analysis.R`; scratch scripts in `scratch/`)
- **Assignment** followed the article recipe: A via `DesignFixedFactorial(factors = list(subject_line = 2))`, then B via `DesignFixedBlocking(strata_cols = "A")`. The cells came out 50/50/50/50. `get_w_factorial()` level = w + 1, as documented.
- **Main effects.** Each factor was analysed on a `DesignFixedBlocking` blocked on the other factor, with `w_precomputed`.

  | Effect | Class | Estimate | 95% CI | Wald p | Rand p |
  |---|---|---|---|---|---|
  | A (subject line), RD | RiskDiff | 0.1435 | [0.037, 0.250] | 0.0085 | 0.010 |
  | A, RD | GCompRiskDiff | 0.1431 | — | 0.0081 | 0.009 |
  | A, RD | CMH | 0.150 | — | 0.0077 | 0.016 |
  | A, log OR | ExactFisher (exact) | 0.988 | [0.197, 1.831] | exact p = 0.0120 | — |
  | B (send time), RD | RiskDiff | 0.0005 | [-0.106, 0.107] | 0.993 | 0.998 |

  Cross-checks:
  - RiskDiff = `lm` + `sandwich::vcovHC(HC2)`: estimates and SEs agree to all printed digits.
  - ExactFisher = `mantelhaen.test(exact = TRUE)` on the log scale: 0.98807 / 0.19684 / 1.83106, p = 0.012021, identical.
  - An exact-enumeration randomization p-value (n = 12, 400 within-block assignments) equals hand enumeration and `coin::independence_test(distribution = "exact")` (0.26 and 0.08).
  - The article's claim that in a balanced 2 x 2 the no-interaction coefficient is the average of the simple effects was verified: RiskDiff with `model_formula = ~ B` or `~ 1`, and CMH, all give 0.15, which equals the cell-mean average.
- **Interaction** (risk-difference scale):
  - `lm(y ~ A*B + covs)` with HC2: 0.0360, CI [-0.1726, 0.2445], p = 0.734.
  - Inside EDI, via the XOR contrast `C = 1{A == B}` blocked on A, 2 x the estimate = 0.03599, CI [-0.17262, 0.24460], p = 0.73399. This matches `clubSandwich::coef_test(CR2, Satterthwaite)` (df 186, p = 0.734).
  - On the logit scale, `InferenceIncidLogRegr` on the XOR design: 2 x estimate = `glm` A:B = 0.2679.
- **Coverage simulation** (300 reps, n = 200, truth from 2e5 covariate draws): RiskDiff A 0.947, RiskDiff B 0.933, GComp A 0.943, XOR interaction 0.953. The mean interaction CI width (0.44) is twice the main-effect width (0.22), as the article says.
- **Newly exercised:**
  - `get_procedure_validity()` / `get_inference_procedure_validity()`;
  - `estimate_type = "jackknife_bc"` in every verb;
  - `get_summary(procedure = edi_bootstrap())` covariate rows on LogRegr;
  - `InferenceSuite$run_all_inference(procedures = list(...))`;
  - `edi_randomization(enumeration = "exact")`, one-sided rand p-values, `delta != 0`;
  - the seed promises of the changed `?Design` page (same seed gives the same allocation; a repeated draw repeats; the caller's RNG stream is not restored);
  - `include_is_missing_as_a_new_feature = TRUE` (default on DesignFixedFactorial).

## What the docs say about which effect each object targets
- The article says the treatment coefficient, with the other factor in X and no product term, is the main effect in a balanced 2 x 2. That holds for RiskDiff, GComp and CMH on the RD scale (verified).
- LogRegr and ExactFisher target a conditional (log) odds ratio. That is not an average of simple effects on any scale, and the article does not discuss it.
- Every object reports `estimand = "conditional"`, including GComp's marginal RD (known finding 46127655814-f3, still true).
- The article says no EDI class estimates the interaction; the XOR workaround is not documented.

## Could not do / skipped
- Randomization CI for incidence: refused, as documented ("randomization_ci_not_supported").
- A randomization test of the interaction: the article says it does not apply, so it was not attempted.
- A continuous/count outcome with a rand CI and `delta`, and `on_search_failure`: out of scope for a binary task, and the rand CI is refused for incidence.
- The HTML report from `run_all_inference(html = TRUE)` was written to `output_dir`. It was not inspected.

## Guesses / decisions
- Treated B (send time) as randomized within A (the article's recipe), and analysed the main effect of A blocked on B. The data have 2 blocks, so the default BCa bootstrap is NA. I used `type = "percentile"`, as the warning says.
- The two-sided Monte Carlo randomization p-value appears to be 2 x min(one-sided), with (1 + b)/(1 + r) one-sided. With supplied permutations it gave 0.00599, where the |T| >= |t_obs| rule gives 0.00899. The docs never state the two-sided rule (only b / N_W for exact enumeration). I did not log this as a finding because doubling is a valid convention. It is listed under Confusing docs in learnings.
- F4: my reading is that the intended behaviour is "label it jackknife_bc", based on `?edi_wald` `df`.

## Known findings re-checked
- `ds-factorial-44358267779-f1` (closed): fixed. `compute_pval(edi_randomization())` works for incidence on both designs. However the suite still refuses it (new F5).
- `ds-factorial-44358267779-f2` (closed): the Zhang refusal now names the registry reason `zhang_incidence_randomization_not_met`. It no longer says the outcome is not incidence.
- `ds-factorial-44358267779-f3` (closed): the BCa NA warning now recommends `type = "percentile"`. Fixed.
- `ds-factorial-44358267779-f4` (closed): `list(s = 2.5)` now errors ("must be a whole number of levels >= 2 (got 2.5)"). Fixed.
- `ds-factorial-44358267779-f6` (closed): the unequal-block message now explains that B_target cannot equalise categorical strata. Fixed.
- `ds-factorial-44358267779-f7` (closed): the ExactFisher NA estimate now warns (`exact_fisher_conditional_mle_infinite`). Fixed.
- `ds-factorial-46127655814-f1` (open): still reproduces. "Fisher exact inference requires iBCRD, blocking, or matching designs." on DesignFixedFactorial; ExtendedRobins refuses too.
- `ds-factorial-46127655814-f2` (open): behaves differently. The `unit = "observation"` warning now names `unit = "observation_within_block"`. But the `unit = "block"` NA warning still points only to the randomization test or the model-based SE.
- `ds-factorial-46127655814-f3` (open): still reproduces. The suite labels LogRegr "log_odds_ratio_marginal", CMH "mean_difference" and Fisher "log_odds_ratio_conditional"; `attr(ci, "estimand")` is "conditional" for all.
- `ds-factorial-46127655814-f6` (open): still reproduces. DesignFixedFactorial accepts a 150/50 `w_precomputed` silently.
- `ds-factorial-46127655814-f7` (open): still reproduces. `get_w_factorial()` row names are "2", "2.1", "1", ...
- `ds-factorial-50452265579-f4` (open): still reproduces. `InferenceIncidRiskDiff$get_coefficients()` is NULL, and `get_summary(edi_bootstrap())` shows the treatment row only.
- `ds-factorial-50452265579-f5` (open): still reproduces ("got 2" for 2 + 1e-12).
- `ds-factorial-50452265579-f6` (open): still reproduces in `?Inference` `get_summary()`: "confidence-interval columns at the 95 With any of the unified arguments".

## Cross-check packages
sandwich, lmtest, clubSandwich and coin were available and used. stats `mantelhaen.test` and `glm` were used too. Nothing was missing.
