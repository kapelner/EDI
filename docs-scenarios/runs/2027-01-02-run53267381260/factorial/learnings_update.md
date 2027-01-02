## Covered
- EDI is now 1.0.7. Closed findings 44358267779-f1/f2/f3/f4/f6/f7 all verified fixed in the direct verbs.
- `get_procedure_validity()` / `get_inference_procedure_validity()` on the main-effect objects (RiskDiff, GComp, CMH, LogRegr, ExactFisher), with a design object and with a class name, and with `procedure = "rand"` and bad labels.
- `estimate_type = "jackknife_bc"`: `compute_estimate()` matches a hand delete-1 jackknife BC. Every CI/p-value/SE procedure refuses it (F3). The jackknife-Wald is centred on it anyway (F4).
- `get_summary(procedure = edi_bootstrap(type = "percentile"))` on LogRegr: covariate rows (the other factor's effect) have percentile CIs, with SE = SD of the replicates and no p-value.
- `InferenceSuite$run_all_inference(classes =, procedures = list(wald =, rand =, exact = "exact"), max_secs_per_class =)` on the 2 x 2 main-effect design takes about 10 s for 5 classes. The suite refuses the rand p-value for incidence (F5).
- `edi_randomization(enumeration = "exact")` on a 12-subject 2 x 2 (N_W = 400): matches hand enumeration and `coin` exactly. One-sided (`alternative =`) rand p-values with `permutations =`. `delta != 0` for incidence is refused with a clear message.
- The XOR-contrast interaction matches `clubSandwich` CR2/Satterthwaite. A coverage sim (300 reps, n = 200) of the RiskDiff/GComp main effects and the XOR interaction gave 0.93-0.95.
- Seed claims in the changed `?Design`, on DesignFixedFactorial and DesignFixedBlocking: the same seed gives the same w; a repeated `draw_ws_according_to_design()` repeats itself; the global RNG is reset and not restored. On Blocking, `draw(r)[, 1]` depends on r (batched draws).
- DesignFixedFactorial's default `include_is_missing_as_a_new_feature = TRUE` adds an `age_is_missing` column.

## Not reached
- Continuous/count outcome on the 2 x 2 recipe with a rand CI, `delta` and `on_search_failure = "na"/"error"` (still never tested in this area).
- `InferenceSuite` `combined_evidence_weighting = "custom"` / `combined_evidence_estimands` validation; the `formulas = c(~1, ~.)` option.
- Whether the rand two-sided p-value is 2 x min(one-sided) or the |T| rule, on an asymmetric randomization distribution with exact enumeration (my n = 12 example was symmetric).
- The article's new claim that "the nonparametric bootstrap ... is slightly conservative on this design" (DesignFixedFactorial): a coverage check.
- `get_procedure_validity()$measured` contents vs your own coverage sim (the campaign ships RiskDiff on DesignFixedBlocking at n = 200: coverage 0.959).

## Workarounds
- To see which procedures an object can really run, use `inf$capabilities()` / `supports()`, not the `supported` column of `get_procedure_validity()` (F1).
- For rand p-values in a multi-class comparison on incidence, loop over classes with `compute_pval(procedure = edi_randomization())` instead of using `InferenceSuite` (F5).
- `run_all_inference(html = TRUE, output_dir = tempdir())` loses the file when R exits (xdg-open then complains). Use a folder inside the work dir.

## Confusing docs
- `?Design` (changed): the `capabilities()` text talks about "this TODO's implementation", private fields and internal helpers. The Saving section cites `R/EDI/tests/testthat/test-save-load-design.R`, which a user does not have.
- `get_procedure_validity()` `reference` strings cite internal files (`globals.R get_bootstrap_dispatch_policy`, `inference_ext_bartlett_approx.R`). CMH reports `n_eff_rule = "n_strata"`, `n_eff = 2` for a 200-subject trial, which reads as "effective sample size 2".
- `?edi_randomization` never says how the two-sided Monte Carlo p-value is formed. Observed: 2 x min((1 + b)/(1 + r)) one-sided. With `permutations =` on n = 200 it gave 0.00599, where |T| >= |t_obs| gives 0.00899.
- `?DesignFixedFactorial` says `draw_ws_raw()` is specific to this class, but it is not in the Public methods list.
