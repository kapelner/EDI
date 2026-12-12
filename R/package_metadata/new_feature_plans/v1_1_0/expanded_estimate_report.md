# Should `InferenceParamBootstrap` Grow an `estimate_type` Field?

> **Architecture (2026-12-04):** follows `unified_procedure_api.md` (v1.1.0-TODO-299; ruled 2026-12-04,
> DECISION-v1.1.0-TODO-5h (d)): `estimate_type` becomes a **per-call argument** of `compute_estimate()` /
> `compute_pval()` / `compute_ci()` / `get_summary()` (default `"auto"` → `"raw"`), threaded into the bootstrap and
> randomization worker hooks; the stored switch, `set_estimate_type()` / `get_estimate_type()` and the constructor's
> `estimate_type` argument built under TODO-2 are removed (DECISION-v1.1.0-TODO-299b), and tuning (`B`, `unit`)
> moves into the procedure specs. **Conflicts with ruled decisions, to be revised only if 5h (d) is adopted:**
> DECISION-v1.1.0-TODO-5a (a′) (stateful switch + constructor argument) and DECISION-v1.1.0-TODO-5b (b)
> (`compute_estimate()` follows the stored type); the unified plan says so itself. See TODO-6 below.

> **Depends on:** gated decision only — but it *blocks the API shape* of `bias_correction_cox_snell.md`, `cordeiro_mccullagh_bias_correction_report.md`, and `median_bias_correction_likelihood_paths_report.md`: decide `estimate_type` before any of them adds another ad hoc `compute_*_estimate()` method. (Global ordering: see `_master.md`.)
>
> **v1.1.0-scoped (amended 2026-08-18, user decision):** briefly pulled forward into v1.0.0 alongside `marginal_estimand_report.md` for a joint decision, then moved back to v1.1.0 the same day — nothing in v1.0.0 scope actually needs `estimate_type` (`inference_suite_inspect.md`'s Combined Evidence Metric, the plan that motivated the pull, only reads `estimand`, never `estimate_type`), and this plan's own stated urgency (unblocking the Cox-Snell/Cordeiro-McCullagh/median-bias correction plans' API shape) is itself v1.1.0-scoped. See `release_v1_1_0.md`'s `TODO-1`/`TODO-5`. `marginal_estimand_report.md → TODO-1` was decided **yes** and stays in v1.0.0; when this plan's TODO-1 is eventually decided, check which `estimand` values that plan's TODO-3 already landed on so neither enum absorbs the other's.

> **Cross-reference (2026-08-15).** `marginal_estimand_report.md` proposes a
> **second, orthogonal switch** — `set_estimand()` (conditional vs. marginal
> target quantity) — deliberately kept off this plan's `estimate_type` axis:
> `estimate_type` values are different *estimators of the same estimand*
> (bias-correction variants), while the estimand is *which quantity is
> targeted*. Decide the two jointly (its TODO-1 is spliced with this plan's
> TODO-1 in `_master.md`) so neither enum absorbs the other's values.

> **Update (2026-08-14).** This report predates the completed
> `fix_inference_hierarchy.md` shallow-hierarchy migration (and, where cited
> below, the completed `fix_design_hierarchy.md`, SEXP-removal, and
> interval-censored-survival plans). The class this report's title asks about no longer exists as a class:
> `InferenceParamBootstrap` is now the `ParametricLikelihoodBootstrap`
> component, so "grow a field on the class" translates to "add the option to
> the component's methods/capability metadata", and the
> `supports_lik_ratio_param_bootstrap()` gating cited below is now the
> `parametric_likelihood_bootstrap` capability read. The design question and
> recommendation are otherwise unchanged.

## Context

Today every inference class has exactly one point estimate: `compute_estimate()`
is unambiguous, because there is only one way to estimate the parameter of
interest for a given model. That stopped being strictly true once
`InferenceParamBootstrap` grew a second way to estimate the same
parameter — the parametric-bootstrap bias-corrected estimate implemented in
this session as `compute_param_bootstrap_estimate()` (with its `_pval()` and
`_confidence_interval()` companions), living in
`R/inference_mixin_param_bootstrap_estimate.R` and spliced privately into
`R/inference_all_abstract_param_boot.R`. That method returns a *different*
number from `compute_estimate()` for the same fitted object: `2*theta_hat -
mean(theta_hat_star)` instead of the raw MLE.

This raised the natural design question: if the package is going to grow more
than one kind of estimate for a class (raw MLE, parametric-bootstrap
bias-corrected, and potentially others — Cox-Snell analytic correction,
jackknife bias correction, Firth's penalized-likelihood estimate), should
there be a single `estimate_type` switch analogous to the existing
`testing_type` switch, rather than one differently-named method per
correction?

## The existing precedent: `testing_type`

`InferenceAsympLik` already solves an analogous problem for *testing*: a
fitted model can be probed with a Wald, score, likelihood-ratio, or gradient
test, and the class exposes this as a single stateful field rather than four
separately-named public methods for every downstream consumer.

`R/inference_all_abstract_asymp_lik.R`:

```r
set_testing_type = function(testing_type = c("wald", "score", "gradient", "lik_ratio", "lik_ratio_bartlett_approx", "lik_ratio_bartlett_exact")){
	testing_type = private$normalize_testing_type(testing_type)
	supported = private$get_supported_testing_types_with_bartlett()
	if (!testing_type %in% supported) {
		stop(
			class(self)[1], " does not support testing_type = \"", testing_type,
			"\". Supported values are: ", paste(supported, collapse = ", "),
			call. = FALSE
		)
	}
	private$testing_type = testing_type
	invisible(self)
},
get_testing_type = function(){
	private$testing_type
},
```

Three properties of this design are worth calling out because they're exactly
what a candidate `estimate_type` would need to replicate:

1. **A validated setter.** `set_testing_type()` normalizes the input and
   checks it against `get_supported_testing_types_with_bartlett()` before
   accepting it, erroring immediately (not silently falling back) for
   unsupported values — the same defensive pattern used throughout this
   codebase's `compute_param_bootstrap_*` gating (`supports_param_bootstrap_estimate()`
   stopping with a descriptive message rather than returning `NA` silently).
2. **A per-class supported-values query**, so downstream code (and the
   `path_audits.html` generator) can introspect what's actually available
   for a given concrete class rather than hardcoding assumptions.
3. **A cache key that embeds the mode.** Testing results are memoized per
   `(testing_type, delta)` pair via `likelihood_test_delta_key()`
   (`R/inference_all_abstract.R`), so switching `testing_type` on a live
   object doesn't silently return stale results computed under a different
   mode.

Crucially, `testing_type` **never re-fits the model.** It only selects which
post-fit statistic is computed against the already-cached fit
(`private$cached_mod`). That constraint is what makes the pattern safe to
expose as mutable object state.

## Which candidate estimate corrections fit that same constraint?

| Candidate | Changes the fit? | Fits the `testing_type` pattern? |
|---|---|---|
| Raw MLE (`compute_estimate()`) | — (baseline) | yes |
| Parametric-bootstrap bias correction (`compute_param_bootstrap_estimate()`, implemented) | No — refits *replicates*, but the object's own `cached_mod` is untouched | yes |
| Cox-Snell analytic correction (not yet implemented; see `package_metadata/bias_correction_cox_snell.md`) | No — additive transform of the same theta_hat, using the same Fisher information already computed for `vcov()` | yes |
| Jackknife bias correction (not yet implemented) | No — built on leave-one-out refits of the same model spec, same shape as the parametric-bootstrap case | yes |
| Firth's penalized-likelihood estimate | **Yes** — changes the estimating equation itself (score + penalty = 0), so it changes what `private$fit_combined()`/the optimizer actually solves | **no** |

The dividing line is exactly the one `testing_type` already draws for tests:
does this option merely pick a different *summary of* the existing fit, or
does it require a materially different *fit*? Cox-Snell, jackknife
bias-correction, and the already-implemented parametric-bootstrap correction
are all pure post-hoc transforms of `private$cached_mod` — cheap to switch
between on a live object, safe to cache per-mode. Firth is not: giving it a
value in the same enum as `"cox_snell"` would let a user flip
`estimate_type` between `"cox_snell"` and `"firth"` on an object that was
never actually re-fit under the Firth penalty, silently returning a wrong
number rather than erroring.

## Recommendation

Add `estimate_type` mirroring `testing_type`'s architecture — `get`/`set`,
a `get_supported_estimate_types()` query, and a cache key generalizing
`likelihood_test_delta_key()` (e.g. `estimate_type_key()`) — but scope its
supported values to **pure post-fit transforms of one underlying fit**:

- `"raw"` (delegates to `compute_estimate()`)
- `"param_bootstrap"` (delegates to the already-implemented
  `compute_param_bootstrap_estimate()`)
- `"cox_snell"` (once implemented)
- `"jackknife_bc"` (once implemented)

Keep Firth off this axis entirely. It belongs as a distinct fitting method —
either its own concrete class, or an orthogonal flag that changes what
`fit_combined()` solves — not a value of `estimate_type`. Conflating "which
transform to apply to this fit" with "fit a different model" is exactly the
kind of architectural blur `testing_type`'s design has so far avoided.

## Current implementation status (as of this session)

`estimate_type` does **not** exist yet. What exists today is:

- `compute_param_bootstrap_estimate()` / `compute_param_bootstrap_pval()` /
  `compute_param_bootstrap_confidence_interval()` as **dedicated,
  independently-named public methods** on `InferenceParamBootstrap`
  (`R/inference_all_abstract_param_boot.R`), not dispatched through any
  `estimate_type`-style switch.
- Gating via `private$supports_param_bootstrap_estimate()`, which defaults to
  `isTRUE(private$supports_lik_ratio_param_bootstrap())` — the same boolean
  already tracked per-class as the `pboot` field in
  `package_tests/path_audits_source.R`.
- The private implementation (`run_param_bootstrap_estimate_batch()`,
  `run_param_bootstrap_estimate_replicates()`,
  `compute_param_bootstrap_estimate_impl()`) lives in a dedicated mixin,
  `R/inference_mixin_param_bootstrap_estimate.R`, registered in
  `R/mixin_contracts.R`'s `EDI_MIXIN_CONTRACTS`/`EDI_MIXIN_COMPOSITIONS`.

This means the package currently has **two live, uncoordinated conventions**
for "more than one way to get a number out of a fitted model": `testing_type`
(a stateful switch) and the ad hoc `compute_param_bootstrap_*` naming
(dedicated methods, no switch). If a second post-fit estimate correction
(Cox-Snell or jackknife bias-correction) is implemented before `estimate_type`
lands, it will most likely be added the same ad hoc way — as
`compute_cox_snell_estimate()` or similar — and retrofitting a unifying
`estimate_type` field afterward would mean deciding whether the dedicated
method names stay as thin wrappers around the new switch, or get deprecated
in favor of it. Better to make that call before a third method along the
same lines gets added.

## Open questions if this is pursued

1. **Does `compute_estimate()` itself dispatch on `estimate_type`, or does
   it stay hardcoded to the raw MLE, with a new `compute_estimate_typed()`
   (or similar) doing the dispatch?** Changing `compute_estimate()`'s
   behavior based on mutable object state is a bigger compatibility surface
   than adding a new method, since `compute_estimate()` is called
   unconditionally throughout the existing test harness
   (`package_tests/comprehensive_tests.R`) and downstream consumers with no
   awareness that its return value could now depend on prior state mutation.
2. **Should the dedicated `compute_param_bootstrap_estimate()` /
   `_pval()` / `_confidence_interval()` methods be kept as-is (thin,
   independently documented, independently testable) even after
   `estimate_type` exists**, with the switch calling into them rather than
   replacing them? This session's roxygen2 investigation (documented in the
   commit history of `R/inference_mixin_param_bootstrap_estimate.R`) is a
   concrete argument for keeping named public methods rather than routing
   everything through generic dispatch: named methods get full per-argument
   documentation for free, while a single dispatch method's behavior varies
   by an opaque string field.
3. **Does the CI/pval-inversion machinery need an `estimate_type`-aware
   cache key**, analogous to how `likelihood_test_delta_key()` embeds
   `testing_type`? If `compute_param_bootstrap_confidence_interval()` and a
   future `compute_cox_snell_confidence_interval()` both get folded under
   one dispatch method, their diagnostics (`get_last_param_bootstrap_estimate_diagnostics()`
   today) would need to be keyed by which correction produced them, not
   overwritten by whichever ran last.

## Implementation TODOs

Added 2026-08-14, derived from this report's own recommendation sections
(restated for the completed shallow-hierarchy/component architecture).

**Recommended execution order (added 2026-08-18, verified against
`fix_inference_hierarchy.md`'s current migration status):** none of this
plan's own TODOs are gated on Phase 1D's still-open items — TODO-2 lands
entirely on the `ParametricLikelihoodBootstrap` *component*, which is
already extracted and stable (Phase 1D's "Component Extraction" is done),
not on any specific concrete class's migration status. Order: TODO-1 →
TODO-3 → TODO-4 → TODO-5 (all three are scope/mechanism decisions, cheap
and unblocking) → TODO-2 (the actual implementation). **Release-line note
(amended 2026-08-18):** TODO-1 was originally a joint decision with
`marginal_estimand_report.md → TODO-1`, taken together so neither
resulting enum absorbs the other's values; that plan's TODO-1 has since
been decided (**yes**, v1.0.0-scoped) independently of this one (which
stays open, v1.1.0-scoped) — when this plan's TODO-1 is eventually
decided, check which `estimand` values `marginal_estimand_report.md →
TODO-3` already landed on.

- [ ] TODO-1: **Make a decision about whether to implement this at all — ask the user.** Do not start the items below until that decision is recorded here.
  - Decided 2026-12-02, revised 2026-12-03 (owner): implement as (a′), a stateful `set_estimate_type()` / `get_estimate_type()` read by the resampling hooks, plus an optional `estimate_type` constructor argument on the `Inference` root; see [DECISION-v1.1.0-TODO-5a](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-5a).
- [x] TODO-2: If pursued: implement `estimate_type` mirroring `testing_type` (get/set, `get_supported_estimate_types()`, `estimate_type_key()` cache key) scoped to pure post-fit transforms (`"raw"`, `"param_bootstrap"`, later `"cox_snell"`/`"jackknife_bc"`), now on the `ParametricLikelihoodBootstrap` component with capability-driven method presence.
  - Status 2026-12-02 (Claude, v1.1.0-TODO-5 step 1): not started; gated on TODO-1 (DECISION-v1.1.0-TODO-5a). Found since this plan was written: the jackknife bias correction already shipped as named methods (`compute_jackknife_estimate(unit)`, `compute_jackknife_bias_estimate(unit)`), so `"jackknife_bc"` would wrap an existing method, and both families take tuning arguments (`B`, `unit`) that a one-string switch does not carry.
  - Done 2026-12-02 (Claude), as ruled in DECISION-v1.1.0-TODO-5a (b), not as this item's stateful switch: no setter/getter, no stored type, no `estimate_type_key()`. On the `Inference` root (`R/EDI/R/inference_all_abstract.R`), so every class has them: `get_supported_estimate_types()` (`"raw"` always; `"param_bootstrap"` when the class supports `parametric_likelihood_bootstrap` and `private$supports_param_bootstrap_estimate()` is TRUE; `"jackknife_bc"` when it supports `jackknife` and `private$jackknife_always_nonestimable()` is FALSE) and `compute_typed_estimate(estimate_type = "raw", ...)`, which forwards `...` to `compute_estimate()` / `compute_param_bootstrap_estimate()` / `compute_jackknife_estimate()` (the bias-corrected estimate; `compute_jackknife_bias_estimate()` returns the bias) and errors with class `edi_estimate_type_not_supported`, naming the supported values. NegBin, HurdleNegBin, the zero-augmented Poisson abstract (HurdlePoisson, ZIP, ZINB) and DepCensTransform, whose jackknife methods are permanent unsupported stubs, now set `jackknife_always_nonestimable()` to TRUE, as the Wilcoxon classes did; see DECISION-v1.1.0-TODO-5d for the side effect on `run_all_inference()`. Tests: `R/EDI/tests/testthat/test-typed-estimate-dispatcher-forwards-to-named-methods.R`. A new correction adds one named method, one value and one capability check in `get_supported_estimate_types()`, plus one entry in `compute_typed_estimate()`'s value-to-method map.
  - Reopened 2026-12-03: the owner revised DECISION-v1.1.0-TODO-5a to (a′), the stateful switch this item described, plus a constructor argument; the 2026-12-02 dispatcher is being reworked into it.
  - Done 2026-12-03 (Claude), as revised: on the `Inference` root, not the parametric-bootstrap component (every class has it). `set_estimate_type()` / `get_estimate_type()` (default `"raw"`), an `estimate_type = "raw"` argument in every inference constructor (daughters gate it with `checkmate::assert_choice(estimate_type, edi_estimate_type_choices(self))`, the root with `set_estimate_type()`), and `get_supported_estimate_types()`. Owner addendum: the inference class registry is the single source of truth for the supported types (`get_inference_class_estimate_types()` in `inference_class_registry.R`: declared `estimate_types`, else derived from the `parametric_likelihood_bootstrap` / `jackknife` capabilities minus class-literal opt-outs and `jackknife_always_nonestimable()`); object-level support (`supports_param_bootstrap_estimate()`) is refused at use. Per DECISION-v1.1.0-TODO-5b (b), `compute_estimate()` returns the estimate for the current type through the single helper `private$compute_current_typed_estimate()` (typed value cached in its own type-keyed slot, never the raw one); `private$compute_raw_estimate()` and a raw mode stop the jackknife and parametric-bootstrap corrections from recursing. Cache key: instead of an `estimate_type_key()`, the resampling distribution caches and the randomization cache key carry a non-raw type (`edi_estimate_type_cache_key()`), and changing the type drops the type-dependent caches. The bootstrap worker and randomization statistic hooks read the type centrally; under a non-raw type the generic nonparametric bootstrap (percentile / basic / symmetric) and randomization p-value / CI resample the typed estimate, Wald is refused (DECISION-v1.1.0-TODO-5f), nested resampling is refused (5e), other procedures refuse (5g), and LR / score / gradient (Bartlett included) are independent of the type (owner addendum). `compute_typed_estimate()` removed. Tests: `test-estimate-type-switch-drives-estimate-and-resampling.R`, `test-typed-estimate-dispatcher-forwards-to-named-methods.R`.
- [ ] TODO-3: Resolve open question 1: whether `compute_estimate()` itself dispatches on `estimate_type` or a new typed method does (the report leans against mutating `compute_estimate()`'s meaning).
  - Decided 2026-12-03 (owner): (b) `compute_estimate()` follows the current `estimate_type`; see [DECISION-v1.1.0-TODO-5b](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-5b).
  - Status 2026-12-02 (Claude): the dispatcher built under TODO-2 is the separate typed method of 5b's option (a); `compute_estimate()` is unchanged and still raw. Nothing built forecloses either option, but option (b) would now also mean deciding what `compute_typed_estimate("raw")` returns. Left open for the owner.
  - Status 2026-12-03 (Claude): built as ruled (b) under TODO-2: each class's `compute_estimate()` opens with a one-line check that routes a non-raw type to `private$compute_current_typed_estimate()`; internal callers that need the raw estimate (the jackknife's theta_hat, `get_summary()`) call `private$compute_raw_estimate()`, and the jackknife / parametric-bootstrap corrections run in a raw mode. `compute_typed_estimate()` was removed as redundant. Not ticked here: the 5b bookkeeping is the owner's.
- [ ] TODO-4: Resolve open question 2: keep the dedicated `compute_param_bootstrap_*` methods as thin wrappers or deprecate them once the switch exists.
  - Decided 2026-12-04 (owner, via 5h (d)): the named methods are removed in v1.1.0 and their tuning arguments move into `edi_param_bootstrap()` / `edi_jackknife()` specs; see [DECISION-v1.1.0-TODO-5c](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-5c).
  - Status 2026-12-02 (Claude): the dispatcher built under TODO-2 only forwards to the named methods, which are unchanged and still documented one by one (5c's option (a)). Deprecating them (option (b)) would need only a warning in each named method plus moving its body behind the dispatcher. Left open for the owner.
  - Status 2026-12-03 (Claude): the stateful switch calls the named methods with their defaults (`B = 199`, `unit = "auto"`): `set_estimate_type()` carries no tuning arguments, so the named methods stay the only way to pass `B` / `unit` (an argument for 5c (a)). Still open.
- [ ] TODO-6 (added 2026-12-04, unified procedure API; ruled 2026-12-04, DECISION-v1.1.0-TODO-5h (d)): rework TODO-2's
  stored switch into the per-call argument: `estimate_type` on the four verbs and `get_summary()`, resolved by
  `edi_resolve_spec()` and recorded in every result (`unified_procedure_api.md` §3, §6); worker hooks receive the
  resolved type as an argument; the memoization key includes it (§8), which answers open question 3. Delete
  `set_estimate_type()` / `get_estimate_type()`, the `estimate_type` constructor argument and its `cached_values`
  slot, with defunct stubs. `compute_typed_estimate()` and the named `compute_param_bootstrap_*` /
  `compute_jackknife_*` methods also go (stubs); their tuning moves to `edi_param_bootstrap(B = )` and
  `edi_jackknife(unit = )`. The `bias()` accessor replaces `compute_jackknife_bias_estimate()`. Built as
  `unified_procedure_api.md` TODO-6; the tests in `test-estimate-type-switch-drives-estimate-and-resampling.R` carry
  over to per-call form. Open: how an estimate type's tuning reaches `compute_estimate()` (which takes no procedure
  spec): propose `compute_estimate(estimate_type = "param_bootstrap", procedure = edi_param_bootstrap(B = 999))`
  or a typed spec, to settle in `unified_procedure_api.md` TODO-1.
  - Note on TODO-4 / DECISION-v1.1.0-TODO-5c: DECISION-v1.1.0-TODO-299b removes every named procedure method in
    v1.1.0, so 5c becomes moot if 5h (d) is adopted; the pending decision is left to the owner.
  - Note on TODO-5: `unified_procedure_api.md` §3 lists a later `"firth"` estimate type and its Q2 asks whether
    `"auto"` should pick Firth on separated fits, which contradicts TODO-5 (Firth off this axis). Q2 was ruled
    2026-12-04 ("raw" always, DECISION-v1.1.0-TODO-299c); where Firth lives is
    [DECISION-v1.1.0-TODO-5i](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-5i), ruled
    2026-12-06: (c) a per-call `fit` spec (`edi_firth()`), so Firth stays off this axis.
- [x] TODO-5: Keep Firth off this axis (it is a different fitting method, not a post-fit transform), per the report's recommendation.
  - Status 2026-12-02 (Claude, v1.1.0-TODO-5 step 1): not ticked; nothing to keep Firth off until the axis exists (TODO-2). Every option in DECISION-v1.1.0-TODO-5a excludes Firth, and Firth is not implemented anywhere in `R/EDI/R` yet (only comments mention it).
  - Done 2026-12-02 (Claude): Firth is not a value of `get_supported_estimate_types()` (`compute_typed_estimate("firth")` errors as an unknown type, pinned in the TODO-2 test), and both methods' roxygen says why (a different fit, not a correction of this one).
