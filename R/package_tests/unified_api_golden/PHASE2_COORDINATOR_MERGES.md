# Phase 2 coordinator merge list (v1.1.0-TODO-299)

Changes the family agents proposed for coordinator-owned files, applied once every family has reported.

## From family (d), 2026-12-04
- [ ] `R/EDI/R/unified_api_registry.R` ~L274: pass `inf = inf` to the `one_sided` hook (hooks already take `...`).
- [ ] `R/EDI/tests/testthat/test-unified-api-schema-and-registry-refusals.R` L65–75: stop expecting `edi_wald()` to
      refuse one-sided; check that the Bartlett variants refuse instead.
- [ ] `R/EDI/tests/testthat/test-exact-incidence-migration-baseline.R`: add the 6 Phase 1 public methods
      (`cache_size`, `clear_cache`, `compute_ci`, `compute_pval`, `compute_se`, `get_subsampling_sensitivity`) to its
      method snapshots (6 failing expectations).
- Forwarded to family (a): model-free / jackknife one-sided routing in `unified_api_family_wald_asymp.R`.
- Forwarded to family (e): `EDI_JACKKNIFE_UNITS` in `inference_all_abstract_resampling_core.R` ~L58.
- Ruled 2026-12-04: DECISION-v1.1.0-TODO-299p (a) refuse one-sided Zhang + Stouffer (already in place).
- [ ] DECISION-v1.1.0-TODO-299q (a): add the `exact_test` capability and class-support entry (exact type
      `"Jonckheere_Terpstra"`) for `InferenceOrdinalJonckheereTerpstraTest` (generator + regenerate); family (d) adds the
      schema value and dispatch to the existing C++ tails.

## From family (c), 2026-12-04 (requested)
- [ ] Migration map: `ci_search_control$fallback` → `spec:on_search_failure` (DECISION-v1.1.0-TODO-299o).
