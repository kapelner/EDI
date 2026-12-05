## Covered
- Offset guard (new): `offset()` is rejected in all 8 fixed-design classes and in zero/hurdle formulas; `stats::offset()` is not (F1).
- RobustPoisson = sandwich HC0 (not HC1); QuasiPoisson uses a normal reference (not glm's t).
- Bartlett approx CI/p consistency on Poisson/NegBin (good) and KKGLMM (broken, F6); Bartlett exact (NA, F3); lik_ratio_bartlett_approx_design_conservative on Poisson.
- param_boot estimate/CI/pval, LR-bootstrap B minimum rule, Bayesian bootstrap.
- QuasiPoisson marginal_mean_diff / marginal_ratio vs a manual delta method.
- DesignFixedBlocking with count: stratified JKn jackknife verified by hand; units observation/block/observation_within_block.
- missingness_method impute / drop_column / error, and include_is_missing_as_a_new_feature.
- KKCondPoissonOneLik estimate vs a hand-coded joint likelihood.
- Documented edge cases: no zeros (ZIP/ZINB error), positives all 1 in an arm (hurdle NA), small-n null with all 8 classes.

## Not reached
- KK hurdle classes (IVWC/OneLik) cross-check; KKGLMM vs glmer under other seeds; Bartlett on ZIP/hurdle.
- Whether F6 (Bartlett CI not inverting) also hits KKCondPoissonOneLik's Bartlett CI.
- Cluster designs with count outcomes; m-out-of-n / subsampling methods (the Poisson docs give specific NA rules and a 0.8 usable fraction).
- Marginal estimand on HurdlePoisson.

## Workarounds
- `get_matching_cluster_ids()` gives singletons (reservoir) their own ids, not 0; find the reservoir with `table(m) == 1`.
- To reuse one dataset across scripts: `des$overwrite_all_subject_assignments(w)` after `add_all_subjects_to_experiment()`.
- `compute_param_bootstrap_pval()` needs an explicit `delta = 0`.
- Help pages for the param-bootstrap methods are under ?InferenceParamBootstrap, not the count class pages. Find a method's page with `names(db)[sapply(db, function(r) any(grepl("method", paste(as.character(r), collapse=""))))]` over `tools::Rd_db("EDI")`.

## Confusing docs
- ?InferenceParamBootstrap: the Returns section of `compute_param_bootstrap_pval()` ends with internal developer text ("Shared replicate-running core ... $used_worker_path").
- ?InferenceCountKKCondPoissonOneLik: the Description includes method-level text about `supports_rand_pval_for_incidence()` and `private$should_use_design_randomization_for_incidence()`.
- `get_summary()` prints the table and also returns it visibly, so `print(inf$get_summary())` shows it twice.
- RobustPoisson's `compute_estimate()` / p-value return a value named "treatment"; the other count classes return unnamed numbers.
