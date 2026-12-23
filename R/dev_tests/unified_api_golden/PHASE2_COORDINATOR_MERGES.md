# Phase 2 coordinator merge list (v1.1.0-TODO-299)

Changes the family agents proposed for coordinator-owned files, applied once every family has reported.

## From family (d), 2026-12-04
- [x] `R/EDI/R/unified_api_registry.R` ~L274: pass `inf = inf` to the `one_sided` hook (hooks already take `...`).
      - Integration 2026-12-04: done: the registry passes `inf = inf` when the hook takes `...` or `inf` (bootstrap / randomization hooks are `(spec, support)` only, so a blind `inf =` would error); schema roxygen updated.
- [x] `R/EDI/tests/testthat/test-unified-api-schema-and-registry-refusals.R` L65–75: stop expecting `edi_wald()` to
      refuse one-sided; check that the Bartlett variants refuse instead.
      - Integration 2026-12-04: done: InferenceIncidLogRegr + `edi_asymp(test = "lik_ratio_bartlett_approx", B = 19L, seed = 1L)` refuses one-sided (`one_sided_not_supported`); Wald one-sided now checked to work.
- [x] `R/EDI/tests/testthat/test-exact-incidence-migration-baseline.R`: add the 6 Phase 1 public methods
      (`cache_size`, `clear_cache`, `compute_ci`, `compute_pval`, `compute_se`, `get_subsampling_sensitivity`) to its
      method snapshots (6 failing expectations).
      - Integration 2026-12-04: done: the 6 methods added to both snapshot lists (legacy + migrated); file passes.
- Forwarded to family (a): model-free / jackknife one-sided routing in `unified_api_family_wald_asymp.R`.
- Forwarded to family (e): `EDI_JACKKNIFE_UNITS` in `inference_all_abstract_resampling_core.R` ~L58.
- Ruled 2026-12-04: DECISION-v1.1.0-TODO-299p (a) refuse one-sided Zhang + Stouffer (already in place).
- [x] DECISION-v1.1.0-TODO-299q (a), family (d) side done 2026-12-04 (gate 0 fail / 2,371; tests 567/567). Coordinator:
      1. Give `InferenceOrdinalJonckheereTerpstraTest` the capability `"exact_test"` via the registry's class-level
         capability declaration, NOT the `ExactTest` component (its public methods clash with JT's own).
      2. Regenerate the class-support table (generator L176 already reads `default_exact_type`; no generator change).
         Keep `default_procedure = "wald"`.
      3. Optional: JT `exact_test` row in `EDI_INFERENCE_NONZERO_DELTA_UNSUPPORTED$classes`
         (`inference_class_registry.R`); then (d) swaps its direct raise for `edi_stop_nonzero_delta_unsupported()`.
      4. Migration map: JT row for `compute_exact_two_sided_pval_for_treatment_effect()` →
         `compute_pval(procedure = edi_exact(type = "Jonckheere_Terpstra"))`.
      - Integration 2026-12-04: done 1–4: `EDI_INFERENCE_CLASS_CAPABILITIES` (inference_class_registry.R) gives JT `exact_test`, unioned into the class record at population; class support regenerated (JT exact_types "Jonckheere_Terpstra", default_procedure still "wald"); JT row in `EDI_INFERENCE_NONZERO_DELTA_UNSUPPORTED$classes` (family (d) can now swap its direct raise); migration-map row kind `class_method`.

## From family (c), 2026-12-04 (requested)
- [x] Migration map: `ci_search_control$fallback` → `spec:on_search_failure` (DECISION-v1.1.0-TODO-299o).
      - Integration 2026-12-04: done (compute_rand_confidence_interval arg_map + notes).

## From family (e), 2026-12-04
- [x] Apply `scratchpad/proposed/todo6_coordinator.diff` (inference_all_abstract.R + unified_api_verbs.R: per-call
      estimate context replaces the pool for estimand / estimate_type; ignores_estimate_type families run under raw) and
      `todo6_coordinator_tests.diff` (pool test expects 0 pool objects; calls-isolated retitle). Verified 2026-12-04 by (e): no HIGH-1 leak on 7 marginal classes; one ZOIB
      jackknife_bc warm-start leak fixed by isolating non-own contexts (diff updated). READY 2026-12-04: (e)'s final re-run: 42/42 leak sequences max diff 0, gate 0 fail / 789, per-call tests 132/132 on the overlay. (Was: HOLD until (e) verifies the
      Phase 1 HIGH-1 repro (InferenceCountPoisson marginal → conditional CI) on the overlay; the diff runs estimand calls on
      the caller object again. Scratchpad: /tmp/claude-1000/-home-kapelner-workspace-EDI/5699b673-1928-4f23-ac8c-1c7fbb50d48e/scratchpad/proposed/
      - Integration 2026-12-04: done: both diffs applied cleanly with `git apply`.
- Done by (e): `EDI_JACKKNIFE_UNITS` in resampling_core.
- Phase 4 deletion list: in (e)'s report (stored fields, setters/getters, constructor estimate_type, wrappers,
  setter-based tests, simulations params) — copy into plan §14 Phase 4 when closing Phase 2.

## From family (c), 2026-12-04 (done its side; gate 27 draws fails pending DECISION-v1.1.0-TODO-299s)
- [x] Apply proposed diffs in scratchpad `famc/proposed_diffs.md`:
      verbs (`out$draws %||% ...` in edi_unified_verb_compute; `spec = out$procedure_used %||% spec` in new_edi_result),
      result (print the fallback note; resampled_draws() roxygen), migration map (on_search_failure; transform_responses
      value map per method; `alternative=verb:alternative` on the rand-bootstrap p-value row; KK CLMM `type = "score"` →
      `spec:statistic = "score"`), regenerate class support (rand-bootstrap p-value gained `alternative`).
      - Integration 2026-12-04: done: verbs (reconciled with (b)'s diff: a family's `draws` element wins, exact matching, `procedure_used` and `bias` passed), result.R prints the fallback note and the resampled_draws() roxygen is updated (Rd at the Phase 4 roxygenize), migration map (value maps in brackets `where:what[old->new|...]`, parsed by the gate), class support regenerated.
- [x] Validation cache lacks the data signature: the shift-domain predicate (and any data-dependent predicate) could be
      served stale if `y` changes on the same object. Add the data signature to the per-object validation cache key.
      - Integration 2026-12-04: done: `edi_unified_data_signature(private)` added to the per-object validation cache key (the package-wide design-free cache is unaffected).
- Pending owner: DECISION-v1.1.0-TODO-299r (fallback level), -299s (27 draws exceptions), -299t (CI shift scope).

## From family (a), 2026-12-04 (done; gate 8 fail = InferenceIncidKKCondLogitIVWC drift, not dispatch)
- [x] Recapture `InferenceIncidKKCondLogitIVWC` golden cases (today's old Wald method returns NA,
      `kk_clogit_ivwc_separation`, where the snapshot has a value; legacy IVWC class changed since Phase 0):
      `recapture_unified_api_golden_classes.R recapture_<date> InferenceIncidKKCondLogitIVWC`.
      - Integration 2026-12-04: done: work/recapture_ivwc_20261204, 85 cases recomputed, 12 changed.
- [x] Generator: per-class `likelihood_test_variances` and `likelihood_test_variance_default` (snippet in (a)'s report;
      hooks read them with a live fallback meanwhile); regenerate.
      - Integration 2026-12-04: done: harvested with the family's own `edi_unified_lik_variance_support()` / `_default()` for classes with `set_likelihood_test_variance` (40 classes; 2 robust-capable; Hurdle default "robust").
- [x] Registry: pass `inf` to the `one_sided` hook (also requested by (d)); hooks accept `...`.
      - Integration 2026-12-04: done (see (d)'s item).
- [x] Shared test refusals L65–75: replace the Wald one-sided refusal with
      `InferenceIncidLogRegr` + `edi_asymp(test = "lik_ratio_bartlett_approx", B = 19L, seed = 1L)`.
      - Integration 2026-12-04: done (see (d)'s item).
- Done by (a): (d)'s model-free / jackknife one-sided routing merged; Weibull LR-bootstrap CI = Wald bounds explained
  (bootstrap p at the Wald seeds is within MC tolerance; diagnostics now say so).
- Pending owner: DECISION-v1.1.0-TODO-299u (one-sided on InferenceCountPoisson).
- Phase 4: Rd \usage drift (old setters' defaults now registry constants) resolves at the single roxygenize.

## From family (b), 2026-12-04 (done; gate 28 fail = 26 warm-start draws cases (DECISION-v1.1.0-TODO-299s) + 2 IVWC drift)
- [x] A. `scratchpad/proposed_verbs_draws.diff` (unified_api_verbs.R): keep a family's `draws` / `draws_note` when present,
      pass `draws` / `bias` with exact matching to new_edi_result(). Reconcile with (c)'s draws diff (same spot).
      - Integration 2026-12-04: done, reconciled with (c)'s diff. Studentized types now carry their first-level draws; shared test calls-isolated updated (nested types still edi_no_draws).
- [x] B. `scratchpad/proposed_generator.diff`: MOFN_* / SUBS_* types from `EDI_BOOTSTRAP_FAMILY_VOCABULARY` (REQUIRED before
      any regeneration, else those types come out empty).
      - Integration 2026-12-04: done; also JACKKNIFE_UNITS now read from `EDI_JACKKNIFE_UNITS` (the literal list it parsed is gone; it would have come out empty). No class lost m-out-of-n / subsampling types.
- [ ] C. Class files (gcomp ×4, zero-augmented Poisson, Weibull, dep-cens, KM diff, proportion gcomp; gcomp / KK marginal
      bayesian_bootstrap_ci_types literal): `alternative` / `bootstrap_type` passthrough. Refused cleanly until then → Phase 2
      follow-up or Phase 3.
      - Integration 2026-12-04: not a coordinator file: left for the family (b) follow-up / Phase 3.
- [x] D. Migration map: `alternative=verb:alternative` on the four bootstrap `*_two_sided_pval` rows;
      `bootstrap_type=spec:resample` on compute_bootstrap_two_sided_pval / _confidence_interval.
      - Integration 2026-12-04: done (plus `alternative` on the rand-bootstrap p-value row from (c)).
- IVWC: the 2 KKCondLogitIVWC Bayesian bootstrap-t fails are the same drift as (a)'s → covered by the IVWC recapture.
- Later: m-out-of-n `resample_blocks` with too few blocks still raises the old plain "m must satisfy" error (legal design;
  could become a classed refusal).

## Integration run, 2026-12-04 (all merge items above applied)
- Tests (NOT_CRAN=true, load_all(compile = FALSE)): all 18 `test-unified-api-*.R`, the estimate-type switch, exact-incidence
  baseline and get-summary files pass (0 failures); `test-rd-component-methods-linked.R` has its known failure (40 links,
  someone else's man-page regeneration).
- Gate, stratified, all families: 5,667 cases. 65 fails before recapture: 53 = DECISION-v1.1.0-TODO-299s warm-start draws
  (exactly the 53 known ids; no exception added), 11 = old-method drift on InferenceCountHurdleNegBin (9) and
  InferenceCountZeroInflatedPoisson (2) (zero-part separation change: today's old method returns exactly the verb's value),
  recaptured (work/recapture_zeropart_20261204, 336 cases, 24 changed; their 168 stratified cases then pass), and 1 =
  InferenceOrdinalKKGEE `compute_jackknife_bias_estimate` (219195d6c2ee2c8f, rel 1.6e-4): the old method fits the full data
  first and the jackknife warm-starts from it; the verb's jackknife_bc runs without that fit (verb after a prior
  compute_estimate() matches the old method exactly). Warm-start order dependence (v1.1.0-TODO-301 kind); left to family (e).
