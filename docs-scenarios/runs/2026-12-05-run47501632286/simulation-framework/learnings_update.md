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
