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
