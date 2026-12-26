## Covered
- New unified verbs `compute_se/ci/pval(procedure = edi_wald(se =, df =, information =, nuisance =))` on all 8 fixed classes; every HC type cross-checked against sandwich (GLM classes: 7-digit agreement).
- NegBin `nuisance = "estimated"` vs a hand-coded M-estimator sandwich (matches); ZINB / hurdle NB HC0/HC1 vs hand-coded sandwiches (they use theta-estimated: F2).
- Cluster design (`DesignFixedCluster`, unequal cluster sizes) with Poisson / NB: CR0a, CR0b, CR1, CR2b, CR3 and Bell-McCaffrey df vs sandwich::vcovCL / clubSandwich (match).
- `edi_asymp(test, variance = "model"/"robust")` p-values and CI inversion on ZIP / ZINB / hurdle classes (robust LR CI falls back to Wald: F1).
- HurdlePoisson marginal estimands vs a manual delta method (match).
- `get_coefficients()` / `get_vcov()` / `get_summary()` consistency on two-part classes (F3).

## Not reached
- Studentized bootstrap types (`edi_bootstrap(type = "studentized", se = "HC3")`) and `edi_rand_bootstrap(se =)` on count classes.
- CR types on the ZIP / hurdle classes (CR0a/CR0b/CR1 only) on a cluster design; KK pair designs as clusters for `se = "CR2b"`.
- Whether the F6 silent divergence also hits ZINB at small n, and whether `harden = FALSE` exposes it.
- `edi_subsampling()` / `edi_bootstrap(m = "auto")` NA rules (the 0.8 usable fraction) on Poisson.
- The robust score CI on ZIP is much wider on one side ([-2.33, -0.01] vs model [-1.67, -0.02]); is that right?

## Workarounds
- `get_supported_values("wald", "nuisance")` returns only "held_fixed" unless you pass `se = "HC0"`: the answer depends on the other spec arguments given in `...`.
- `procedure_used(x)` prints the resolved spec; `attr(x, "diagnostics")$variance_used` shows whether a robust asymptotic test fell back to model variance.
- pscl's `sandwich()` for negbin zeroinfl / hurdle leaves theta out of the scores. Use a hand-coded per-unit-score sandwich (numDeriv, or central differences as in findings F2) as the reference instead.
- Extract the repros from findings.md with awk on the "### F" and "  ```r" markers to re-run them.

## Confusing docs
- ?edi_wald `se = "auto"` says the no-argument `get_summary()` uses "the same default sandwich on every coefficient row"; on ZIP / hurdle classes the table uses HC1 on the treatment row only (the table note says so).
- ?InferenceCountHurdlePoisson: the "Marginal" paragraph writes E[Y] = (1 - pi(x)) ... with "the hurdle-crossing probability", while the Description models P(Y > 0) = logit^-1(...) directly; pi is never defined.
- Error messages for refused `edi_wald()` specs all end in "Use the class's resampling methods instead", even from `get_vcov()` and for `df = "residual"`, where that advice does not apply.
- ?edi_wald `variance`: lists ZIP, HurdlePoisson and HurdleNegBin as supporting robust tests, but ZINB also accepts `variance = "robust"` (`get_supported_values` lists it); on a separated fit it silently falls back to model variance (diagnostics only).
