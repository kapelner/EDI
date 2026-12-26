# Learnings: simulation-framework

Appended by each weekly docs-only scenario run.

## Run 2026-11-21 (run 44883784401, 8d8c5f78, ok)

## Covered
- Continuous outcome, n = 50, `DesignFixediBCRD` and `DesignFixedBinaryMatch` × `InferenceAllSimpleMeanDiffPooledVar`, `InferenceContinOLS`, `InferenceContinKKOLSOneLik`, betaT = c(0, 0.8), 1000 reps on 2 cores in under a minute; the hand-rolled iBCRD cell agrees.
- All eight `inference_types_and_params` names (boot percentile, rand_ci, rand_pval with `r_rand`/`B_boot` 199) at 150 reps, about 50 s on 2 cores.
- `Nrep_Y_w`, `n` vector, `X_mat`, `random_X_draws = FALSE`, report-from-file, report `alpha` override, resume, `custom_apply_treatment_and_noise`, `make_estimand_fn`, bad-input validation for alpha/betaT/Nrep_W/p/sd_noise.
- Incidence built-in DGP with Newcombe and G-comp risk differences (F10).

## Not reached
- `custom_dgp`; sequential designs (KK21, Efron) in the framework; survival (`prob_censoring`), count, ordinal, proportion response types; `save_model_control_fits` output; `reuse_cache = FALSE`; `inference_classes_and_params = NULL` / `design_classes_and_params = NULL` defaults (probably slow).
- Whether F4/F5 also affect cache-job seeds (`seed + 1000003 + job_idx`) and `Nrep_Y_w > 1`.
- Whether other risk-difference / marginal-effect classes (e.g. `InferenceIncidRiskDiff`, count/survival marginal estimators) are also scored against the raw betaT as in F10.

## Workarounds
- Record what a replication drew: return an extra field from `custom_replication_data_generator` and echo it through `make_estimand_fn` (it shows up as `true_estimand` in `get_results()`). This works at `num_cores > 1`, where `keep_all_intermediate_data` is not allowed.
- Use `SimulationFrameworkReport$new(sim)$get_errors()`; `sim$get_errors()` does not exist.
- Inference objects use `compute_estimate()` (not `compute_treatment_estimate()`); asymp p-values and CIs of MeanDiffPooledVar and ContinOLS are t-based (they match `t.test` and `lm`).

## Confusing docs
- `?SimulationFramework` mentions an "is_mean_diff gate" for the default ground truth but never says which classes pass it or what truth the others get.
- `simulation_mode` column in results/summaries is not documented.
- `vignette("notation-glossary")` hook row contradicts `?SimulationFramework` on the w encoding (F1).
- `?SimulationFramework` does not say whether `y_linear_model` returned by a custom generator is on the link scale for non-continuous responses.

## Run 2026-12-05 (run 47501632286, 50b927ec, ok)

## Covered
- Sequential designs in the framework: `DesignSeqOneByOneBernoulli` and `DesignSeqOneByOneKK21` (lambda = 0.1, t_0_pct = 0.35) × `InferenceContinOLS`, `InferenceContinLin`, `InferenceContinKKOLSIVWC`, n = 50, betaT = c(0, 0.8), 1000 reps in about 2 min on 2 cores. The KK class is silently dropped for the Bernoulli design, as documented.
- Hand-rolled base-R cell (coin-flip assignment + `lm`, 2000 reps) agrees with the framework's SeqBernoulli + OLS cell on size, power, coverage, MSE and CI length within Monte Carlo error.
- KK21 + KKOLSIVWC Wald test is oversized at n = 50 (size 0.091, coverage 0.91). A direct EDI loop outside the framework reproduces this (0.083 / 0.917), so it is the procedure, not the framework. Checked rand_pval / rand_ci at r_rand = 199 for that cell.
- Seeding: replication i draws exactly what `set.seed(seed + i)` gives, at num_cores 1 and 2 (checked by returning `runif(1)` from the generator and echoing it via `make_estimand_fn`).
- Closed findings F4, F5, F9 and F10 re-checked: fixed.
- Incidence classes with risk-difference, risk-ratio and log-OR scales (F1 here); count (Poisson, NegBin, RobustPoisson, MeanDiff); survival (Cox, Weibull, RMST, KM diff, log-rank); proportion (BetaRegr, MeanDiff). All ran without errors.
- `Nrep_Y_w = 3` (draws share (X, w); `rep` runs 1..Nrep_W*Nrep_Y_w; no w-rep id column; identical at 1 and 2 cores), `save_model_control_fits` + `random_X_draws = FALSE` (writes `<stem>_response_values/rv_continuous_linear_n30_p2_betaT0_5.csv`, yt - yc = betaT exactly), `reuse_cache = FALSE` (reruns identical).
- `custom_dgp` with 20/30 unequal allocation and heteroskedastic noise (`simulation_mode = "custom_dgp"`, size 0.045 to 0.058); custom_dgp + sequential design error and custom_dgp + crdg error are clear.
- Unnamed generator entries and duplicate named design entries (`DesignFixedRerandomization` twice with different `prop_acceptable`) are shown as separate rows labelled with their params.
- Report from a `.csv.bz2` file with `alpha = 0.10`; `print(report)`.

## Not reached
- Ordinal response type; `cond_exp_func_model = "nonlinear"` with p >= 5; `prob_censoring` values other than 0 / 0.25; `cov_draw_method` alternatives (e.g. `rbinom` covariates).
- Bootstrap types on fixed designs at n = 50 for the coverage question (sequential designs do not support bootstrap).
- Whether `inference_classes_and_params = NULL` (curated set) includes the RR / mean-diff classes hit by F1 / F3.
- The non-Unix `mirai` path and `options(EDI.mirai_stall_timeout_secs)`.
- What ground truth the KK-specific incidence classes (`InferenceIncidKKGCompRiskRatio`, `InferenceIncidKKModifiedPoisson`) get; probably the same as F1.

## Workarounds
- Check `custom_dgp` setups with `betaT = 0`: with the default `betaT = 1` the constructor warns "custom_dgp is set; betaT is ignored as the true estimand comes from the DGP function". The tryCatch(warning = ...) wrapper aborts on it.
- To see survival data the framework generates: `keep_all_intermediate_data = TRUE`, `num_cores = 1`, then `sim$get_all_intermediate_data()[[i]]$designs[[1]]$get_effective_time()` / `get_effective_dead()`. `get_y()` is NA for censored subjects.
- The survival DGP is Weibull with shape `exp(y_linear_model + betaT * w)` and scale `k_survival` (F2). To plan a proportional-hazards trial, write `custom_apply_treatment_and_noise` yourself.
- Bootstrap types are skipped without any captured error for sequential designs; `inf$capabilities()` on a hand-built inference object shows which procedures exist.

## Confusing docs
- `?SimulationFramework` `k_survival` is called a Weibull "scale", `survival_clamp` a "minimum Weibull shape", and `betaT` "log-multiplicative" for survival. Together they hide that the treatment multiplies the shape (non-proportional hazards).
- `?SimulationFramework` `seed` says only "Random seed for the entire simulation run". The seed + i per-replication rule is only in `vignette("reproducibility")` and the planning-a-study article.
- `?SimulationFrameworkReport` `alpha` from a file is "used for both", but the results file does not record the CI alpha, so a wrong `alpha` silently tests coverage against the wrong target (documented, easy to miss).

## Run 2026-12-26 (run 51913558291, 7a9736e7, ok)

## Covered
- New 1.0.7 API: `inference_procedures` (edi_wald(), edi_wald(se = "classical"/"HC3", df = "normal"), edi_randomization(r, on_search_failure), edi_bootstrap(type = "percentile"/default BCa), edi_exact (refused for continuous), bare kinds), `quantities` (vector, per-request list, "se" only, "ci" only), long and `wide = TRUE` results, `status`/`reason`/`message`/`procedure`/`alpha`/`truth`/`covered` columns.
- n = 50 design comparison: `DesignFixediBCRD` vs `DesignFixedRerandomization(prop_acceptable = 0.1)` × `InferenceAllSimpleAverageDiff` / `InferenceContinOLS` with crdg covariates (normal + binary). 500 reps × 2 betaT × 3 requests in about 1.4 min on 2 cores. Base-R hand cells (Welch, lm, clubSandwich CR2/Satterthwaite = HC2/BM, best-of-10 rerandomization) agree.
- Rerandomization: Welch/diff-in-means Wald and bootstrap are conservative (size ≈ 0.008), the randomization test keeps its size (0.056), OLS is fine.
- `prob_T = 0.3` unequal allocation for iBCRD and rerandomization, `cov_draw_method = stats::rbinom`, `cond_exp_func_model = "nonlinear"` (p = 5).
- Report alpha handling: sim mode, `alpha =` override, file mode with and without `alpha` (F1).
- Reproducibility across cores and resume with resampling procedures in the long format.

## Not reached
- Ordinal / survival / count responses with the new procedure API; KK designs + `edi_randomization` replay in the framework.
- `edi_rand_bootstrap()`, `edi_subsampling()`, `edi_jackknife()` coverage at n = 50 (they only ran, 2 reps).
- `alternative` / `delta` columns: no spec argument sets them in the framework. How to request a one-sided or non-zero-delta test in `SimulationFramework` is undocumented. Worth checking.
- Whether F2's name-dependence also affects `quantities = list(<kind> = ...)` when the request is unnamed.
- The `<stem>__elapsed.rds` sidecar file written next to every results file is not documented.

## Workarounds
- `Inference$compute_ci()` takes `alpha` first: pass `procedure = edi_randomization(...)` by name. A positional spec errors "invalid `alpha` = <edi_spec_wald>".
- To see per-replication BCa / rand warnings, run at `num_cores = 1`. At 2 cores they are lost, so check `pval_status` / `ci_status` in `get_results(wide = TRUE)` and compare `n_cov` / `n_pow` with `Nrep_W`.
- For tight randomization CIs, set `r_rand` ≥ 999 and `pval_epsilon` ≤ 0.005. The defaults (201 / 0.02) make the intervals about 8% wider than exact inversion.
- Rand p-values at r = 199 lie on a 0.01 grid (doubled one-sided, min 0.01). With the strict `p < alpha` rule this is effectively a 4% test, so use r = 999+ for power.
- Report from a file with `alpha =` set explicitly to the framework's alpha (F1).

## Confusing docs
- `?SimulationFramework` `inference_procedures`: the bare-kind shorthand list ("wald", "exact", "bootstrap", "rand") reads as if the value picks the procedure, but in practice the list name must match (F2). The constructor's error for a bad kind lists "randomization" but not "rand", although "rand" is accepted.
- `?SimulationFramework` `inference_procedures` error for an empty list says "Legal values: NULL, a named list of edi_*() specs", but unnamed lists of specs and bare strings are accepted too.
- `?edi_wald` (`se`): the "set" in the error message for a bad `se` omits "auto" while "Legal values" includes it.
- `?SimulationFrameworkReport` `alpha`: "always uses the alpha the CIs were built at" vs "When loading from a file, defaults to 0.05 and is used for both". The file now has an `alpha` column (F1).
- `?SimulationFramework` `num_cores`: the paragraph ends "Default `1`." right after the mirai stall-timeout text, so it reads as if the timeout defaults to 1.
