# Summary: inference-suite, EDI 1.0.7 (run 2026-12-26)

## What I set out to do
A careful applied statistician with a finished two-arm count trial wants: every applicable method side by side
(estimate, SE, CI, p), knowing which test answers which null; one pre-specified primary analysis justified by
the docs' validity statements; reference checks of the numbers; and confidence that the suite table equals
what each class gives when called alone. Earlier runs used iBCRD and Bernoulli designs, so this run used a
**sequential KK14 matching design** (`DesignSeqOneByOneKK14`, n = 120, 59 treated / 61 control, seed 11),
NB-overdispersed counts (true log RR 0.35), covariates age and a binary severity flag. 1.0.7 has a new API
(`procedures = list(... = edi_wald(), edi_randomization(), ...)`, `compute_pval()/compute_ci()`), so much of
this was new ground.

## What I finished
- Suite discovery: 15 classes (adds the 4 KK count classes), equal to `des$applicable_inference_class_names()`;
  `unavailable_due_to_missing_packages` empty.
- Full run, 6 requests (Wald, jackknife-Wald, LR, score, randomization r = 499, percentile bootstrap B = 499),
  CIs on, num_cores = 2: 90 wide rows in 2.2 min. `print()`, `summary()`, `get_results(wide = TRUE)`, long
  table (`reason`, `message`, `warnings`, `procedure`), combined evidence.
- Default request set (`procedures = NULL`, `quantities = c("estimate","pval")`, `basic_bootstrap = TRUE`,
  `r = B = 199`) on 5 classes: 40 rows in 18 s.
- `estimand = c("conditional","marginal_mean_diff","marginal_ratio")` in the suite and in direct calls.
- **Suite vs one-by-one: all 75 (class x request) rows with a result agree exactly** (max abs diff 0, rand rows
  using the seed recorded in the suite's `procedure` column; one score CI bound differs by 5e-7), and the
  refused/NA pattern is the same.
- Reference checks (all agree to >= 6 digits): NegBin estimate and LR p vs `MASS::glm.nb` (0.1433396; 0.3841446);
  Poisson CR2 SE on matched pairs vs `clubSandwich::vcovCR(type = "CR2")` (0.138681 vs 0.1386807) and
  Satterthwaite df 54.6 / p 0.303 vs the suite's t(54.63) / 0.3029; marginal mean difference vs glm g-computation
  (0.3676638 both).
- Primary analysis chosen (see below) and computed with r = 1999.

## Primary method and why
`InferenceCountNegBin` (the outcome is overdispersed; its estimate is the covariate-adjusted log rate ratio),
**randomization test and its inverted interval**, which redraws the KK14 design itself. Reasons from the docs:
`get_procedure_validity()` lists `rand` as the only `finite_sample` procedure (size_order Inf: exact under the
sharp null up to Monte Carlo error), the article says randomization tests must use the design actually run, and
`?InferenceSuite` says the bootstrap cannot replay a sequential design (it is refused here). Wald (CR2b, Bell-McCaffrey
df) and LR are sensitivity analyses. Result: log RR 0.143 (RR 1.15), randomization 95% CI (-0.195, 0.442),
p = 0.311 (r = 1999); Wald CI (-0.130, 0.417), p = 0.298; LR CI (-0.182, 0.469), p = 0.384. The trial does not show
an effect (the simulated true RR was 1.42; n = 120 is underpowered). Caveat from `?edi_wald`: the count sharp-null shift is a
rounded log shift, "so the count null is approximate" and the randomization p as a function of delta is not
monotone (seen directly), so the randomization CI is approximate.

## New findings (findings.md)
- F1 suite's bootstrap refusal message blames "count response" instead of the sequential design.
- F2 live screen table labels every estimand's rows with the first estimand; SE/df key ambiguous.
- F3 marginal-estimand randomization p at delta != 0 tests a log shift, contrary to `?edi_estimand`.
- F4 fully refused requests get `status = "ok"`; `summary()` says "refused: 0".

## Could not do / not reached
- No `html`/`pdf`/JSON outputs this time (earlier runs covered them); no null-effect or missing-covariate data;
  no `formulas`, `estimate_type = "jackknife_bc"`, `combined_evidence_weighting = "custom"` with task-id keys.
- Bayesian-bootstrap F5/F6 not re-checked (time).

## Guesses
- I took the `seed = <int>` in the suite's `procedure` string as the seed to reproduce a randomization row one by
  one; it reproduced exactly, so that reading seems right.
- I took "refused" rows' estimates (they still carry estimate and default SE) as intended.
- `compute_estimate(estimand = ...)` is not in that method's documented usage (only `estimate_only`); it worked anyway.

## Known findings re-checked
- `ds-inference-suite-47501632286-f4`: still reproduces. Wilcox randomization p = 1 (HL = 0) gives combined p 0.999 (6 requests) and prints `p =    1` (default set).
- `ds-inference-suite-47501632286-f7`: still reproduces. In the default-set table, `param_boot` and `param_boot_direct` rows both show `param boot`.
- `ds-inference-suite-47501632286-f2`: behaves differently. NegBin no longer lists `jackknife` in `capabilities()` or `get_procedure_validity()`, and the suite refuses it with "this class does not offer jackknife". It is consistent now.
- `ds-inference-suite-47501632286-f1`: behaves differently. Bartlett-exact on NegBin now errors with a correct "no exact (closed-form) Bartlett correction factor" reason. It still says `Use testing_type = "lik_ratio_bartlett_approx"`, an argument that is gone in 1.0.7 (it is `edi_asymp(test = )` now).
- `ds-inference-suite-47501632286-f3`: the article text still says "only the 5% with the smallest Mahalanobis imbalance are kept". Its methods paragraph says the best of `1/prop_acceptable` draws. Docs only; not re-run.
- `ds-inference-suite-44883784401-f5` (closed): no regression. The header says "90 rows / 15 classes" and summary says "classes: 15, rows: 90". The live progress bar still says "Classes 3/3" for 3 estimand tasks of 1 class (noted in F2).
- `ds-inference-suite-44883784401-f8` (closed): no regression. QuasiPoisson's randomization CI now works. The "estimate is on the raw response scale" refusal now appears only for the Wilcox / mean-difference classes, where it is true.
- `ds-inference-suite-44883784401-f12` (closed): no regression. RobustPoisson values compare equal after `as.numeric()`, and the one-by-one check found no naming issue.
