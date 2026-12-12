# Phase 2 file ownership (v1.1.0-TODO-299)

Phase 2 of [`unified_procedure_api.md`](../../package_metadata/new_feature_plans/v1_1_0/unified_procedure_api.md)
runs one agent per procedure family in parallel in the shared checkout (§14). Each agent edits only the
files it owns. A change needed in a file another agent or the coordinator owns goes into the agent's report
as a proposed diff, not into the file.

## How a family plugs in

Each family registers itself from its own file with `edi_register_unified_family(name, schema, hooks,
shorthands, predicates)` (defined in `R/EDI/R/unified_api_schema.R`; the hooks are listed in its roxygen):

- the schema entry (arguments, kinds, legal values, defaults, the verbs each argument applies to);
- the constructor (`edi_*()`) with its roxygen;
- the hooks:
  - `mode`, `capability`, `supported_values`
  - `pre_validate`, `resolve`, `post_validate`, `value_predicates`
  - `one_sided` (§4b), `estimate_type_rule`, `ignores_estimate_type`
  - `call_state`, `old_args`, `dispatch`
  - `draws_plan`, `draws_shared`, `design_free`
- its named predicates.

The core files read only the registry. Adding an argument, a dispatch path or one-sided support does not
need a core edit.

## Family agents

| Agent | Family file (owned) | Old-method files under `R/EDI/R/` (owned) | Tests (owned) |
|---|---|---|---|
| (a) Wald + likelihood tests | `unified_api_family_wald_asymp.R` (`edi_wald`, `edi_asymp`, `edi_param_bootstrap`) | `inference_all_abstract_asymp.R`, `inference_all_abstract_asymp_lik.R`, `inference_all_abstract_asymp_lik_std_mod_cache.R`, `inference_all_abstract_param_boot.R`, `inference_ext_bartlett_approx.R`, `inference_ext_information_matrix.R`, `inference_ext_likelihood_test_memoization.R`, `inference_ext_param_bootstrap_estimate.R`, `inference_ext_ci_inversion.R` | new `tests/testthat/test-unified-api-family-wald-asymp-*.R` |
| (b) bootstrap / Bayesian / m-out-of-n / subsampling | `unified_api_family_bootstrap.R` (`edi_bootstrap`, `edi_subsampling`, `get_subsampling_sensitivity`) | `inference_all_abstract_non_param_boot.R`, `inference_all_abstract_bayesian_bootstrap.R`, `inference_ext_m_out_of_n_bootstrap.R`, `inference_ext_prw_subsampling.R`, `inference_ext_exchangeable_resampling_units.R`, `inference_ext_bca_bootstrap_ci.R`, `inference_ext_minimum_volatility_selector.R` | new `test-unified-api-family-bootstrap-*.R` |
| (c) randomization + bootstrap-randomization | `unified_api_family_randomization.R` (`edi_randomization`, `edi_rand_bootstrap`) | `inference_all_abstract_rand.R`, `inference_all_abstract_rand_ci.R`, `inference_all_abstract_rand_bootstrap.R`, `inference_all_abstract_rand_bootstrap_ci.R`, `inference_ext_quantile_rand_ci.R`, `inference_ext_sequential_mc_pval.R`, `contracts_resampling_draws.R` | new `test-unified-api-family-randomization-*.R` |
| (d) exact + model-free class tests + jackknife | `unified_api_family_exact_jackknife.R` (`edi_exact`, `edi_jackknife`) | `inference_all_abstract_exact.R`, `inference_helpers_zhang.R`, `inference_incidence_exact_binomial.R`, `inference_incidence_exact_zhang.R`, `inference_indicidence_exact_fisher.R`, `inference_all_abstract_jackknife.R`, the model-free class files (`inference_survival_log_rank.R`, `inference_survival_gehan_wilcox.R`, `inference_survival_km_diff.R`, `inference_survival_rmst.R`, `inference_all_simple_wilcox.R`, `inference_ordinal_paired_sign_test.R`, `inference_ordinal_jonckheere_terpstra_test.R`) | new `test-unified-api-family-exact-jackknife-*.R` |
| (e) `estimate_type` / `estimand` (TODO-6) | `unified_api_family_estimate.R` | `inference_all_abstract_marginal_estimand.R`, `helper_marginal_estimand.R`, `inference_all_abstract_resampling_core.R` (worker hooks) | new `test-unified-api-family-estimate-*.R`; `test-estimate-type-switch-drives-estimate-and-resampling.R` |

**Class files (`inference_<response>_*.R`)** that override a family's old method belong to that family, for that
method only. Where two agents need the same class file, the first one to touch it tells the coordinator, and the
second one sends a proposed diff.

## Coordinator-owned (no family agent edits)

- the core unified-API files: `R/EDI/R/unified_api_schema.R`, `unified_api_registry.R`, `unified_api_verbs.R`,
  `unified_api_result.R`;
- `R/EDI/R/unified_api_class_support_generated.R` (since Phase 4 item R1 the declared
  `unified_api_class_support.R`; its one-time generator was deleted in the Phase 4 removal step): a family
  that needs a new class-support field asks for it;
- `R/EDI/R/inference_all_abstract.R`, `contracts_mixins.R`, `inference_class_registry.R`;
- `R/EDI/DESCRIPTION` (Collate) and `R/EDI/NAMESPACE`;
- the migration map `R/EDI/inst/extdata/unified_api_migration_map.csv`;
- the golden snapshot and its tooling in this folder: `gate_unified_api_phase1.R`,
  `accepted_golden_exceptions.csv`, `compare_to_unified_api_golden.R`, `capture_unified_api_golden.R`;
- the shared tests:
  - `test-unified-api-auto-resolution-is-deterministic-and-concrete.R`
  - `test-unified-api-schema-and-registry-refusals.R`
  - `test-unified-api-memoization-and-shared-draws.R`
  - `test-unified-api-verbs-dispatch-to-existing-procedures.R`
  - `test-unified-api-calls-are-isolated-from-object-state.R`
  - `test-unified-api-wrapper-compatibility-and-argument-scope.R`
  - `test-unified-api-work-object-pool-reuses-fits-without-leaks.R`
  - `test-unified-api-numerics-delta-scale-and-accessor-names.R`
  - `helper-unified-api-fixtures.R`

## Gate

The Phase 2 gate is in plan §14: each family's golden cases pass, and the registry completeness test passes for
the family. Run it with `gate_unified_api_phase1.R` (`case_filter` on the family's methods). The deliberate
behaviour changes in `accepted_golden_exceptions.csv` are reported as `accepted_exception`, not as `fail`.
