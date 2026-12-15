# One Entry Point per Quantity: `compute_estimate` / `compute_se` / `compute_pval` / `compute_ci`

> **Release:** v1.1.0-TODO-299 (`../../future_release_plans/release_v1_1_0.md`). Drafted 2026-12-04 (Claude, owner
> request) **for owner review**; nothing is built. Moved from v2.0.0 the same day (owner: "We shouldn't wait until
> v2.0.0. It's already unwieldy"). The new verbs ship in v1.1.0 and **the old methods and setters are removed in
> v1.1.0 too**, with no deprecation period (owner, 2026-12-04: "we should deprecate immediately, there are not many
> users of EDI yet. We don't need a staggered rollout";
> [DECISION-v1.1.0-TODO-299b](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-299b)).
>
> **Status:** adopted 2026-12-04 (owner):
> [DECISION-v1.1.0-TODO-5h](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-5h) (d). It
> **revises** [DECISION-v1.1.0-TODO-5a](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-5a)
> (a′) and [DECISION-v1.1.0-TODO-5b](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-5b) (b):
> `estimate_type` becomes a per-call argument, and closes
> [DECISION-v1.1.0-TODO-5c](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-5c). Nothing is
> built yet.
>
> **Related:** v1.1.0-TODO-298 (`get_summary()` CIs, accessors and β_j rules; part 1 can ship first, parts 2 and 3 are
> carried into §7 here and built by TODO-8),
> v1.1.0-TODO-294 (`hc_sandwich_standard_errors_all_classes.md`, the HC defaults that `edi_wald()` uses),
> `expanded_estimate_report.md` (the estimate types), `bias_correction_cox_snell.md`, `firth_*` and Bartlett plans
> (new estimate types and test variants plug in as spec values, not as new methods).

## 1. Why

The public inference API grew one method per procedure. As of 2026-12-04:

- **About 45 public procedure methods** across the inference classes: `compute_asymp_*`, `compute_wald_*`,
  `compute_score_*`, `compute_gradient_*`, `compute_lik_ratio_*`, `compute_lik_ratio_bartlett{,_approx,_exact}_*`,
  `compute_lik_ratio_bootstrap_*`, `compute_param_bootstrap_*`, `compute_bootstrap_*`, `compute_bayesian_bootstrap_*`,
  `compute_m_out_of_n_bootstrap_*`, `compute_subsampling_*` (+ `_sensitivity`), `compute_rand_*`,
  `compute_rand_bootstrap_*`, `compute_exact_*`, `compute_jackknife_{std_error,estimate,bias_estimate}`,
  `compute_jackknife_wald_*`, `compute_mean_difference_estimand_*`, plus class-specific ones.
- **Three overlapping selection mechanisms:**
  1. **Stored switches**: `set_testing_type()` (wald, score, gradient, lik_ratio and four Bartlett variants) drives
     `compute_asymp_*`; `set_information_preference()`; `set_estimate_type()` / the constructor's `estimate_type`
     drive `compute_estimate()` and the bootstrap / randomization statistic (built 2026-12-03);
     `set_estimand()` (root class, `inference_all_abstract.R` ~L551; real on classes with the MarginalEstimand
     component: Poisson, quasi-Poisson, logit, binomial-identity, beta, zero-augmented Poisson, G-computation) changes
     *what* every procedure estimates (the conditional coefficient or a marginal effect such as a risk difference).
  2. **Method names**: the named methods ignore the switches (`compute_score_two_sided_pval()` is always score).
  3. **Per-call `type` arguments** inside each resampling family (bootstrap CI percentile / basic / studentized /
     bootstrap-t / symmetric-percentile-t / BCa / prepivoted / double / calibrated / smoothed; randomization NULL or
     "Zhang"; subsampling "centered" / "basic"; jackknife `unit`; …).
- Every new estimate type, SE type or test variant has added methods (Bartlett added six), Rd pages and contract
  entries. The same call can mean different things depending on earlier setter calls.

## 2. Goals and non-goals

**Goals**

- Four verbs, one per quantity: `compute_estimate()`, `compute_se()`, `compute_pval()`, `compute_ci()`, plus
  `get_summary()`.
- **Every choice is an argument of the call.** No stored setting changes what a call computes. Three axes:
  `estimand` (what is estimated), `estimate_type` (which estimator of it) and `procedure` (how uncertainty is
  quantified).
- **Smart defaults for every argument**, so a bare call works and is good practice; the default is resolved
  deterministically from the class, the design and the data.
- **Every result carries its fully resolved specification** (procedure, every tuning value actually used, seed,
  estimate type, estimand), so a result is unambiguous even when defaults were used.
- **Memoization that cannot change answers**: cached results are keyed on the full resolved specification, so caching
  is invisible.
- The class registry stays the single source of truth for what each class supports
  ([DECISION-v1.1.0-TODO-5a](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-5a) addendum), and
  **every argument check on the verbs and specs is derived from it** (§4c, owner 2026-12-04).

**Non-goals**

- No new statistical procedures; this reorganizes access to existing ones.
- No change to any numerical result for an explicitly specified procedure (golden values stay byte-identical when the
  old method and the new spec name the same procedure, seed and tuning).
- No change to designs.

## 3. The four verbs

```r
inf$compute_estimate(estimate_type = "auto", estimand = "auto")
inf$compute_se(procedure = "auto", estimate_type = "auto", estimand = "auto")
inf$compute_pval(delta = 0, alternative = "two.sided", procedure = "auto", estimate_type = "auto", estimand = "auto")
inf$compute_ci(alpha = 0.05, procedure = "auto", estimate_type = "auto", estimand = "auto")
inf$get_summary(alpha = 0.05, procedure = "auto", estimate_type = "auto", estimand = "auto")
```

- `procedure` is a **procedure spec** (§4) or `"auto"` (§5). A character shorthand is accepted for the zero-argument
  case (`procedure = "score"` ≡ `edi_asymp(test = "score")`, `procedure = "bootstrap"` ≡ `edi_bootstrap()`).
- `estimate_type` is a string (`"raw"`, `"param_bootstrap"`, `"jackknife_bc"`, later `"cox_snell"`; Firth is not on
  this axis: it is a `fit` spec, [DECISION-v1.1.0-TODO-5i](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-5i)) or
  `"auto"`. It applies to the estimate and to every procedure that reads it (bootstrap and randomization statistics);
  the likelihood tests ignore it, as ruled for 5a, and say so in the result.
- `estimand` is `"conditional"` (the class's treatment coefficient), a marginal estimand the class registers
  (e.g. `"risk_difference"`, `"risk_ratio"`, `"mean_difference"`, as `set_estimand()` accepts today) or `"auto"`
  (resolves to `"conditional"`, today's default). Classes without the MarginalEstimand component accept only
  `"conditional"`; anything else is refused with the existing `edi_estimand_not_supported` error. Each procedure
  family declares in the registry which estimands it supports (today the marginal estimands have their own Wald and
  resampling paths, e.g. `compute_mean_difference_estimand_*`).
- The p-value verb is `compute_pval()` with `alternative` ("two.sided", "less", "greater"), not
  `compute_two_sided_pval()`: the randomization p-value already takes `alternative`, and one-sided tests should not
  need a second verb. As of 2026-12-04 only the randomization p-value is one-sided-capable
  (`compute_rand_two_sided_pval(alternative = "two.sided" / "greater" / "less")`, `inference_all_abstract_rand.R`
  ~L712, tail rule `rand_pval_from_tail_counts()` ~L113, plus the class overrides that pass it through); every other
  family is two-sided only (Fisher's exact test calls `fisher.test(alternative = "two.sided")` internally).
  **Decided 2026-12-04 (owner):** `alternative` is offered on every family that can support it (§4b);
  [DECISION-v1.1.0-TODO-299a](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-299a). Families that cannot give a one-sided p-value refuse it through the registry.
- Each verb returns an `edi_result` (§6), which prints like today's number or interval and behaves as one in
  arithmetic (`as.numeric()`, `[1]`, `ci[2] - ci[1]`).
- `compute_se()` accepts only SE-producing specs (`edi_wald()`, `edi_bootstrap()`, `edi_jackknife()`); others are
  refused through the registry with the existing classed `edi_unsupported_procedure` errors.

### 3b. What stays outside the verbs

Four verbs cover the four quantities. Other outputs either ride on a result or stay as getters:

| Output | Today | In this plan |
|---|---|---|
| Resampling distribution (for plots, diagnostics) | public `approximate_randomization_distribution_beta_hat_T()` (`inference_all_abstract_rand.R` ~L354, overridden in `inference_survival_dep_cens_transform.R`); bootstrap draws internal | `resampled_draws(result)` on any resampling result: the memoized draws (§8), so no recomputation. The public `approximate_randomization_distribution_*` method is removed with the others |
| Test statistic (LR, z / t, score, randomization statistic) and its df | not returned | `test_statistic(result)` on every p-value result (and CI results built by test inversion) |
| Jackknife bias estimate | `compute_jackknife_bias_estimate()` | `estimated_bias(result)` on an estimate computed with a bias-correcting `estimate_type` (raw minus corrected), so `compute_estimate(estimate_type = "jackknife_bc")` carries it |
| Full coefficient vector and covariance matrix | private `cached_values` | `get_coefficients()` / `get_vcov()` accessors (v1.1.0-TODO-298 part 1), taking the same `estimate_type` / `edi_wald(se = )` arguments |
| Diagnostics: `compute_subsampling_sensitivity()`, `get_procedure_validity()`, `get_nonestimable_reason()` / `is_nonestimable()` | public methods | kept as they are: they describe how procedures behave on this object rather than produce inference results. `compute_subsampling_sensitivity()` is renamed `get_subsampling_sensitivity()` and takes an `edi_subsampling()` spec |

## 4. Procedure specs

One constructor per family. Each validates its own arguments, documents them in one Rd page, and is checked against the
class registry when the verb runs (a spec is class-agnostic until then). Every argument has a smart default (§5).

| Spec | Arguments (smart default) | Replaces |
|---|---|---|
| `edi_wald(se = "auto", df = "auto", information = "auto")` | `se`: "class_default" (the class's 1.0.x SE), "classical" (model-based), "HC0".."HC5", "HC4m", "CR0a", "CR0b", "CR1", "CR2a", "CR2b", "CR3" (aliases "CR0" = CR0a, "CR2" = CR2b), "jackknife", "bootstrap"; the HC / CR values are supported per class as v1.1.0-TODO-294's tier TODOs ship them (auto: "class_default" as built in Phase 1; the registry's `se_type_default`, the DECISION-v1.1.0-TODO-294 tier default, once that plan's TODO-10 flips each class); `df`: "auto" ("class_default", then the registry's `df_type_default` for the resolved `se`), "class_default", "bell_mccaffrey", "imbens_kolesar", "clusters", "residual", "normal", a number, or `Inf`; illegal `se` / `df` pairs refused (`hc_sandwich_standard_errors_all_classes.md` design points 1 and 4); `information`: "auto", "fisher", "observed" | `compute_asymp_*` under `testing_type = "wald"`, `compute_wald_*`, `compute_jackknife_wald_*`, `set_information_preference()` |
| `edi_asymp(test = "auto", information = "auto")` | `test`: "score", "gradient", "lik_ratio", "lik_ratio_bartlett_approx", "lik_ratio_bartlett_exact", "lik_ratio_bartlett_approx_design_conservative" (auto: §5) | `set_testing_type()`, `compute_score_*`, `compute_gradient_*`, `compute_lik_ratio_*`, `compute_lik_ratio_bartlett*_*` |
| `edi_param_bootstrap(statistic = "lik_ratio", B = "auto", seed = "auto", max_attempts_per_replicate = 2L)` | `statistic`: "lik_ratio", "estimate" | `compute_param_bootstrap_*`, `compute_lik_ratio_bootstrap_*` |
| `edi_bootstrap(type = "auto", B = "auto", resample = "auto", seed = "auto", weights = "multinomial", m = NULL, se = "auto")` (`na_policy` merged into `edi_control(na.rm = )`, §4a) | `type` for CIs: percentile, basic, studentized, bootstrap-t, symmetric-percentile-t, bca, prepivoted, double-bootstrap, calibrated, smoothed; for p-values: percentile, symmetric, studentized, bootstrap-t, bca. `resample`: "within_blocks", "resample_blocks". `weights`: "multinomial" (ordinary), "bayesian" (Dirichlet; types percentile, basic, wald, studentized, bootstrap-t, bca). `m`: NULL (n-out-of-n) or an integer / "auto" (m-out-of-n, `scaling = "sqrt_n"`). `se`: the SE the studentized types (`EDI_UNIFIED_STUDENTIZED_TYPES`) divide by, same values as `edi_wald(se)`, auto → "class_default" (later the tier default); "not_applicable" for the other types | `compute_bootstrap_*`, `compute_bayesian_bootstrap_*`, `compute_m_out_of_n_bootstrap_*` |
| `edi_subsampling(b = "auto", B = "auto", type = "auto", scaling = "sqrt_n", seed = "auto")` | `type`: "centered" (p-value), "basic" (CI) | `compute_subsampling_*`, `compute_rr_subsampling_*` |
| `edi_randomization(r = "auto", type = "auto", statistic = "auto", permutations = NULL, seed = "auto", ci_search = "auto", pval_epsilon = 0.005, se = "auto")` | `type`: "standard" (1.0.x NULL) or "Zhang" (p-value), "standard" (CI); `statistic`: "estimate", "score", "studentized", resolved-only "class_statistic" (auto: the class's 1.0.x statistic; "studentized" for the classes v1.1.0-TODO-289 makes default); `se`: the SE of the studentized statistic, as `edi_wald(se)`, "not_applicable" for the other statistics | `compute_rand_*` |
| `edi_rand_bootstrap(type = "auto", B = "auto", resample = "auto", seed = "auto", se = "auto")` | `type`: percentile, studentized, symmetric-percentile-t, smoothed; `se`: for the studentized types, as `edi_wald(se)`; "not_applicable" otherwise | `compute_rand_bootstrap_*` |
| `edi_exact(type = "auto", pval_epsilon = 0.005)` | `type`: "Fisher", "Binomial", "Zhang" (class-dependent) | `compute_exact_*` |
| `edi_jackknife(unit = "auto")` | `unit`: auto, observation, block, cluster, pair, matched_set, permuted_block, observation_within_block | `compute_jackknife_std_error()`, used by `edi_wald(se = "jackknife")` |

Operational arguments that never change a result (`show_progress`, `num_cores`, `min_number_usable_samples`,
`min_fraction_usable_samples`, `na.rm`, `reimpute_missing_vals_each_resample`) go into a single
`control = edi_control(...)` argument on each verb, defaulting to `edi_control()`. Of these, `na.rm`, the usable-sample
floors and reimputation *can* change a result; they are recorded in the result's spec like everything else (§6).

### 4a. Vocabulary added after review (owner rulings 2026-12-04)

**Adopted as Phase 1 named them** (DECISION-v1.1.0-TODO-299j):

- `edi_wald(se = "class_default", df = "class_default")`; the v1.1.0-TODO-294 HC names are legal in the schema, supported by no class until that TODO lands.
- `information = "adaptive"` (1.0.x `information_preference = "auto"`).
- `edi_asymp(test = "native" | "log_rank" | "lik_ratio_bartlett")`, and `B` / `seed` on `edi_asymp` for the approximate Bartlett. `test = "auto"`: LR, else score (DECISION-v1.1.0-TODO-299d), else `"native"`, else `"log_rank"`.
- `edi_randomization(type = "standard", statistic = "class_statistic")` (`"standard"` is 1.0.x `type = NULL`; `"class_statistic"` is e.g. the KK Wilcoxon statistic).
- `resample = "design_default"` (1.0.x `bootstrap_type = NULL`).
- `type = "centered"` / `"basic"` on the m-out-of-n bootstrap and subsampling.
- `pval_epsilon = "auto"` (Zhang exact needs 1e-6, others 0.005).
- `na_policy` (spec) and `na.rm` (control) merge into one argument, `edi_control(na.rm = )` (owner 2026-12-04); `na_policy` is removed from the specs.

**Homes for the old arguments** (DECISION-v1.1.0-TODO-299k):

| Old argument | New home |
|---|---|
| `rand_bootstrap_draws` | dropped (the memo shares draws keyed on spec and seed) |
| `bootstrap_type`, `subsampling_type`, `weighting_unit_type` | one `resample` argument on `edi_bootstrap()` (incl. `weights = "bayesian"` and m-out-of-n), `edi_subsampling()` (new) and `edi_rand_bootstrap()` |
| `args_for_type = list(Zhang = list(combination_method = ))` | `edi_exact(combination = "Fisher" \| "Stouffer" \| "min_p")` |
| `set_likelihood_test_variance()` | `edi_asymp(variance = "model" \| "robust")` |
| `transform_responses` | `edi_randomization(shift = "auto" \| "additive" \| "multiplicative" \| "logit")`, same on `edi_rand_bootstrap()`; `"auto"` by response type; resolves consistently with the `delta` scale (DECISION-v1.1.0-TODO-299l) |
| `ci_search_control$fallback` | `edi_randomization(on_search_failure = "fallback" \| "na" \| "error")`, default `"fallback"`; `procedure_used()` names the Wald / asymptotic fallback when it fires (DECISION-v1.1.0-TODO-299o) |
| `zero_one_logit_clamp`, `root_tolerance`, `max_root_iterations`, `max_expansions`, every `ci_search_control` entry | `edi_control(numerics = edi_numerics(...))`; defaults unchanged; in the memo key |

**`delta`** (DECISION-v1.1.0-TODO-299l): always an additive shift of the sharp null on the real line, null 0 (a
difference, or the `shift` scale: log ratio, log odds). The registry declares per class and estimand whether a nonzero
`delta` is supported; ratio-scale estimands (the G-computation RR classes) refuse it with
`edi_unsupported_procedure` (`delta_not_a_real_line_shift`), and `delta = 0` means no effect (RR = 1).

## 4b. One-sided p-values by family

`alternative = "greater"` tests H1: β_T > δ, `"less"` H1: β_T < δ (on the estimand's scale, after the class's
transform, e.g. log hazard ratio). The one-sided p-value is the single tail of a **signed** statistic, never half a
two-sided p-value computed from an unsigned one. A family offers `alternative` only where it has a signed statistic
whose one-sided reference distribution is justified; elsewhere `"greater"` / `"less"` are refused through the registry
with `edi_unsupported_procedure` (reason `one_sided_not_supported`), and `"two.sided"` is unchanged.

| Family / test | One-sided? | Signed statistic and tail |
|---|---|---|
| `edi_wald()` (all SE types, jackknife-Wald) | yes | z or t = (β̂ − δ) / SE; upper or lower tail of N(0,1) or t(df) |
| `edi_asymp(test = "score")` | yes | signed score U(δ) / √I(δ) |
| `edi_asymp(test = "lik_ratio")` | yes | signed root r = sign(β̂ − δ) √LR |
| `edi_asymp(test = "gradient")` | yes | signed root sign(β̂ − δ) √G |
| `edi_asymp(test = "lik_ratio_bartlett_*")` | **no** | a Bartlett factor corrects the χ² mean of LR, not the O(n^-1/2) mean bias of the signed root, so a signed Bartlett-corrected root is no better one-sided than r. Refused; the one-sided analogue is the modified signed root r* (Barndorff-Nielsen), new work tracked as v2.0.0-TODO-11 (`edi_asymp(test = "r_star")`) Also model-based variance only: no robust Bartlett-corrected LR exists, so `variance = "robust"` is refused (`likrat_correction_bartlett.md` TODO-8). |
| `edi_param_bootstrap(statistic = "lik_ratio")` | yes | parametric-bootstrap distribution of the signed root r under the null fit |
| `edi_param_bootstrap(statistic = "estimate")` | yes | tail of the null-simulated estimates |
| `edi_bootstrap()` types percentile, studentized, bootstrap-t, bca | yes | single tail of the centred (or studentized) replicate distribution, (count + 1) / (B + 1) as for randomization |
| `edi_bootstrap(type = "symmetric")` | **no** | symmetric by construction (|statistic|); refused |
| `edi_bootstrap(weights = "bayesian")` | yes, same types as the ordinary bootstrap (its "wald" type uses the Wald rule above) | |
| `edi_bootstrap(m = )`, `edi_subsampling()` ("centered") | yes | single tail of the scaled centred subsample statistic |
| `edi_randomization()` | yes (exists today) | `rand_pval_from_tail_counts()`; per `type`, as the registry records it (the Zhang type only if its statistic is signed) |
| `edi_rand_bootstrap()` | yes | single tail of the bootstrap-randomization null statistics; symmetric-percentile-t refused |
| `edi_exact()` | yes where the statistic is ordered: Fisher (`fisher.test(alternative = )` or the conditional hypergeometric tail), Binomial (binomial tail); Zhang per its construction | |
| Model-free class tests: log-rank, Gehan–Wilcoxon, KM difference, RMST, Wilcoxon rank-sum, sign test, Jonckheere–Terpstra | yes | each has a signed standardized statistic (log-rank O − E, rank sums, RMST difference); tail of its reference distribution |

Rules:

- **Direction consistency.** Every family's sign convention is "positive statistic ⇔ estimate above δ", so
  `"greater"` means the same thing whichever procedure runs; a test per family checks that `"greater"` and `"less"`
  p-values move in opposite directions as δ crosses β̂.
- **Duality.** For a continuous reference distribution p_greater + p_less = 1 (+ the mass at the observed value for
  discrete ones), and min(p_greater, p_less) × 2 equals the two-sided p-value for symmetric families (Wald, signed
  roots); asserted in tests.
- **Results.** `alternative` is part of the resolved spec, printed and in the cache key.
- **CIs.** One-sided confidence bounds (`compute_ci(alternative = )`) by inverting the one-sided test are a natural
  follow-on but are **not** decided here.

## 4c. Argument checks come straight from the registry

Owner requirement (2026-12-04): every argument check on the verbs and the spec constructors is derived from the
class registry; no verb, spec or class carries its own hand-written list of allowed values.

**Today (2026-12-04).** The registry (`inference_class_registry.R`, filled by `define_inference_class()` in
`contracts_mixins.R` ~L3623) already holds each class's components, capabilities, metadata and estimate types
(`get_inference_class_estimate_types()` ~L3302, read by `edi_estimate_type_choices()` for the constructor's
checkmate gate), and `EDI_INFERENCE_PROCEDURE_REGIME` / `edi_procedure_validity_for_object()`
(`inference_validity_lookup.R` ~L118) say which procedure labels a class supports on a design. But the *values* of
each procedure's arguments (bootstrap CI types, randomization `type`, exact `type`, jackknife `unit`, `testing_type`,
`information_preference`, estimands) are checked inside each method with literal `match.arg()` / `assert_choice()`
lists, some of them overridden per class.

**In this plan.** Two registry tables, and one validator that reads them:

1. **Family schema** (package-level, one entry per spec family): every argument of the spec with its kind (choice,
   integer, number, seed, logical, object), its full set of legal values or range, its default (`"auto"` or a
   constant), and which verbs it applies to (e.g. `edi_bootstrap(type = "symmetric")` only for `compute_pval`).
   The spec constructors validate their arguments against this table and nothing else.
2. **Class support** (per class, in each `define_inference_class()` declaration or derived from its components and
   capabilities, as estimate types are today): per verb, the supported families; per family, the subset of each
   choice argument's values the class supports (e.g. `edi_exact(type = c("Fisher"))`, `edi_wald(se = c("classical",
   "HC0", …))`); the supported `estimand`s, `estimate_type`s and `alternative`s (§4b); and `default_procedure` plus
   any class-specific `"auto"` resolutions (§5). Supports that depend on the object or data (censoring type,
   design blocking, separation, `use_rcpp`) are declared as **named predicates** registered once
   (`requires = "no_interval_censoring"`), not written inline in methods; the validator evaluates them on the object.

One validator, `edi_validate_call(verb, inf, args)`, is the only place checks happen:

- it resolves `"auto"` values (§5) and then checks every argument against the family schema and the class support
  table, evaluating the named predicates on the object;
- failures raise the existing classed conditions (`edi_unsupported_procedure`, `edi_estimand_not_supported`,
  `edi_estimate_type_procedure_unsupported`, a new `edi_invalid_argument` for schema violations) with a message built
  from the registry: the class, the argument, the value given and the legal values;
- `checkmate` assertions are generated from the schema (choice → `assert_choice`, integer ranges → `assert_int`,
  …), so the constructor gate and the verb gate cannot drift;
- `get_procedure_validity()`, `get_supported_estimate_types()`, the public argument-combination harness
  (`R/package_tests/public_api_inventory.R`), the Rd `@param` value lists and the migration map read the same tables.

Tests: (i) a static check that no verb, spec constructor or class `compute_*` implementation contains a literal choice
list (`match.arg(x, c(...))` / `assert_choice(x, c(...))` on a procedure argument); (ii) for every exported class
and verb, each legal combination the tables allow resolves and runs on a small design, and each value outside the
tables is refused with the registry-built message; (iii) registry completeness: every family argument has a schema
entry, every class has a support entry for every family its capabilities imply.

## 5. Smart defaults

Rule: every default is either a constant or `"auto"`, and `"auto"` resolves **deterministically** from (class,
design, data, the other arguments) to a concrete value, which is written into the result. The same object and call
always resolve the same way. Defaults are chosen so a bare call is defensible practice, and so that results do not
silently change from 1.0.x for the most common calls (§9 lists the deliberate changes).

| Argument | Default | Resolution rule |
|---|---|---|
| `alpha` | 0.05 | constant |
| `delta` | 0 | constant |
| `alternative` | "two.sided" | constant; "greater" / "less" where §4b allows |
| `estimate_type` | "auto" | "raw", always (DECISION-v1.1.0-TODO-299c); the corrections are opt-in |
| `fit` | `edi_ml()` | plain maximum likelihood, the only fit in v1.1.0; `edi_firth()`, `edi_median_br()`, `edi_ridge(lambda = )` / L1 / elastic net arrive in v1.4.0 (DECISION-v1.1.0-TODO-5i, `release_v1_4_0.md` TODO-14) |
| `estimand` | "auto" | "conditional" (today's default on every class) |
| `procedure` (CI, p-value) | "auto" | the class's registry `default_procedure`: `edi_wald()` for likelihood / GLM / Cox / quantile classes (what `testing_type = "wald"` gives today); the class's own test for model-free classes (log-rank, Gehan–Wilcoxon, KM difference, RMST, sign and rank tests); `edi_exact()` for the exact classes; `edi_randomization()` for `InferenceRandCustom`-style classes with no model |
| `procedure` (SE) | "auto" | `edi_wald()`'s SE; classes with no Wald SE fall back to `edi_jackknife()` if registered, else refuse |
| `edi_wald(se)`, and `se` on the studentized resampling specs | "auto" | "class_default" (1.0.x) as built in Phase 1; per class, once v1.1.0-TODO-294 ships its tier and that plan's TODO-10 flips it, the DECISION-v1.1.0-TODO-294 tier default (HC2 + Bell–McCaffrey df, HC2, HC1, CR2/CR1) from the registry's `se_type_default`; classes with their own robust SE keep it. "not_applicable" on non-studentized resampling types |
| `edi_wald(df)`, `information` | "auto" | `df`: "class_default" (today's `compute_z_or_t_*`), then `df_type_default` for the resolved `se` with v1.1.0-TODO-294's TODO-10; `information`: "adaptive" (1.0.x `information_preference = "auto"`) |
| `edi_asymp(test)` | "auto" | "lik_ratio" when the class registers it, else "score", else refuse; Bartlett variants opt-in (DECISION-v1.1.0-TODO-299d). TODO-2 checks the calibration study's LR-vs-score size on classes that have both |
| `edi_asymp(variance)` | "auto" | "robust" on each class whose robust likelihood tests exist and pass the n = 50 calibration check (registry, per test), else "model"; DECISION-v1.1.0-TODO-294d, rolled out by `hc_sandwich_standard_errors_all_classes.md` TODO-25; always "model" on the Bartlett variants (`likrat_correction_bartlett.md` TODO-8) |
| `B` (bootstrap) | "auto" | enough draws in each tail of the interval: at least 25 per tail for percentile / basic / symmetric (B = 25 / (α/2) − 1, so 999 at α = 0.05), at least 50 per tail for BCa / studentized / bootstrap-t (1999); 999 for p-values; 199 for the parametric bootstrap (each replicate is a refit pair) |
| `edi_bootstrap(type)` | "auto" | the class's registered default (today's `type = NULL` resolution), so results stay as in 1.0.x (DECISION-v1.1.0-TODO-299e); BCa is opt-in |
| `edi_bootstrap(resample)` | "auto" | the design's registered unit: "within_blocks" for blocked / stratified / KK designs, the plain resample otherwise (today's `bootstrap_type = NULL` resolution) |
| `edi_bootstrap(m)`, `edi_subsampling(b)` | "auto" | today's rules (`m`, `b` NULL resolution) |
| `r` (randomization) | "auto" | **exact enumeration** when the design's number of distinct assignments N_W is at most `max_N_W_exact_enumeration` (default 10,000, DECISION-v1.1.0-TODO-299aq); otherwise 999 draws for p-values and 1999 for CIs (the inversion uses the same draws at every delta). Built 2026-12-13 with the R6 cost guard, through `edi_randomization(enumeration = "auto")` (§14 status, Phase 5) |
| `edi_randomization(type, statistic)` | "auto" | `type`: "standard"; `statistic`: the class's 1.0.x statistic ("estimate" or "class_statistic"), or "studentized" where v1.1.0-TODO-289 makes it the default |
| `edi_randomization(ci_search)` | "auto" | today's `ci_search_control = NULL` |
| `edi_jackknife(unit)` | "auto" | today's `unit = "auto"` |
| `seed` | "auto" | the object's seed (`set_seed()` / the constructor's seed), else the design's seed (DECISION-v1.1.0-TODO-299ag); if neither was set, one integer is drawn from the session RNG **once per design** (DECISION-v1.1.0-TODO-328; it was once per object) and stored on the design, so every resampling call of every object on that design uses the same stream unless given its own seed. This makes a bare p-value and a bare CI use the same draws, so they agree |
| `edi_control(show_progress)` | `interactive()` | |
| `edi_control(num_cores)` | the object's setting | |

Each `"auto"` rule lives in one place (`edi_resolve_spec()`), reads the registry, and is unit-tested per family.

## 6. Results carry their spec

Accessors (DECISION-v1.1.0-TODO-299m): `procedure_used()`, `resampled_draws()`, `test_statistic()`, `estimated_bias()`.

```r
ci = inf$compute_ci()
ci
#> 95% CI for the treatment effect: [0.12, 0.81]
#> procedure: Wald, SE HC2 (Bell–McCaffrey df 37.4), estimate: raw
procedure_used(ci)  # the resolved edi_bootstrap(...) / edi_wald(...) object, every "auto" filled in
attr(ci, "seed")  # for resampling procedures
resampled_draws(ci) # resampling draws, from the cache
p = inf$compute_pval(procedure = edi_asymp(test = "lik_ratio"))
test_statistic(p)   # the LR statistic and its df
```

- `edi_result` is a thin S3 class over a numeric vector with attributes: `quantity` ("estimate", "se", "pval",
  "ci"), `spec` (resolved), `estimand` (resolved), `estimate_type` (resolved; "raw (ignored by this test)" for likelihood tests), `seed`,
  `alpha` / `delta`, `nonestimable_reason`, and procedure diagnostics (usable replicates, CI search status).
- `as.numeric()` drops the attributes, so existing arithmetic and `expect_equal()` comparisons keep working.
- Suite rows and the simulations framework store `format(spec)` as a column, which replaces today's procedure-name
  columns.

## 7. `get_summary()`

Uses the same `procedure` and `estimate_type` for the treatment row and returns an `edi_result` table with Estimate /
SE / statistic / p-value / CI columns and a `procedure` column. The intercept and covariate (β_j) rows follow
v1.1.0-TODO-298 part 3:

- SE: the Wald SE from the fit's covariance matrix, which is HC when `edi_wald(se = )` asks for it (the sandwich is a
  full matrix).
- Corrected estimates (Firth, Cox–Snell, `jackknife_bc`, `param_bootstrap`) when the correction produced the full
  vector.
- Bootstrap: percentile CIs only, from the same replicates (vector kept per replicate).
- LR / score / gradient / Bartlett, randomization, exact, jackknife (any procedure with no coefficient-level version):
  the table has the treatment row only, with a note pointing to `get_summary()` / `edi_wald()` for the β_j Wald rows
  (DECISION-v1.1.0-TODO-298c (c), owner 2026-12-15; until then the β_j rows fell back to Wald with a footnote).
- Interaction terms (treatment × covariate), if EDI supports them later, are treated like the treatment row.

## 8. Memoization

Today's caches stay, but every cache read and write goes through one key: a hash of (resolved spec, resolved
`estimand`, resolved `estimate_type`, seed, data signature — the existing `stable_signature` of `y`, `w`, `X`, weights and censoring). So:

- A cached result is returned only for an identical resolved request, which gives the same answer as recomputing.
  Caching is invisible and cannot make two calls disagree.
- CI-by-inversion keeps reusing the fit and draws across its delta grid (randomization, LR, bootstrap inversion): the
  draws are keyed on (spec minus delta, seed), the fits on (estimate type, null value).
- P-values and CIs from the same resampling spec and seed share draws, so their duality holds.
- `inf$clear_cache()` drops everything; caches are bounded per object (oldest-first eviction, default limit in
  `edi_control()`); memory use is reported by `inf$cache_size()`.
- The `cached_values` slots that encode state rather than results (`testing_type`, `information_preference`,
  `estimate_type`, `estimand`) are deleted.

## 9. What is removed, and the deliberate behaviour changes

**Removed in 1.1.0** (no deprecation period, DECISION-v1.1.0-TODO-299b). (Superseded 2026-12-15,
DECISION-v1.1.0-TODO-299as: the stubs described in the rest of this paragraph were built and then removed; a removed
name is now simply absent from the object.) Each removed public method is replaced by a
defunct stub that stops with a classed `edi_defunct_procedure_method` error naming the replacement call (e.g.
"`compute_score_two_sided_pval()` was removed in EDI 1.1.0; use `compute_pval(procedure = edi_asymp(test =
\"score\"))`"). The stubs compute nothing; they only turn an old call into a pointer. NEWS and a migration table
(old call → new call, generated from the same map the stubs use) document every removal:

- every per-procedure method listed in §1;
- `set_testing_type()` / `get_testing_type()`, `set_information_preference()`, `set_estimate_type()` /
  `get_estimate_type()`, the constructor's `estimate_type` argument, and `set_estimand()` / `get_estimand()`;
- `compute_two_sided_pval`-style names (the verb is `compute_pval(alternative = )`) and the public
  `approximate_randomization_distribution_*` methods (replaced by `resampled_draws()`);
- the old `type`/`bootstrap_type`/`args_for_type` arguments, which move into the specs.

**Deliberate behaviour changes** (listed in NEWS; all ruled 2026-12-04):

- `B` and `r` defaults rise (501 → 999 / 1999; 199 kept for the parametric bootstrap) and randomization enumerates
  exactly when feasible: more accurate, slower by about 2–4×.
- Seeds default to the object's seed, so repeated bare calls give identical results (today they differ unless the
  user seeds).
- The Wald SE default is the DECISION-v1.1.0-TODO-294 HC tier (already decided for v1.1.0; restated here).

## 10. Ripple

- **Internal callers.** The 156 internal `compute_estimate(` calls (2026-12-03 audit) become
  `private$compute_raw_estimate()` or `compute_estimate(estimate_type = ...)` with an explicit type; the bootstrap and
  randomization worker hooks receive the resolved type as an argument instead of reading state.
- **Contracts.** `contracts_mixins.R` `provides_private_methods` lists shrink to the families' private
  implementations; the public contract becomes the four verbs plus `get_summary()`.
- **Registry.** Each class declares `default_procedure` and, per family, its supported spec values. The constructor and
  the verbs validate against it (one lookup, as today).
- **Suite, simulations, comprehensive tests, the calibration harness and benchmarks** take a list of specs instead of
  procedure-name strings. The result CSV column names change, so the calibration accepted-rows file and the
  comprehensive-test CSVs need a one-time rename map.
- **Rd.** One page per spec constructor plus the four verbs replace about 45 method sections per class page.
- **Python package** mirrors the verbs and specs (`inf.compute_ci(procedure=edi.bootstrap(B=1999))`).
- **Vignettes, README, talk and grant examples** are rewritten to the verbs.

## 11. Owner questions (all decided 2026-12-04)

- **Q1.** ~~Accept this plan as DECISION-v1.1.0-TODO-5h option (d)?~~ **Decided 2026-12-04 (owner):** yes;
  [DECISION-v1.1.0-TODO-5h](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-5h).
- **Q2.** ~~`estimate_type = "auto"`: raw or Firth under separation?~~ **Decided 2026-12-04 (owner):** always
  "raw"; [DECISION-v1.1.0-TODO-299c](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-299c).
- **Q3.** ~~`edi_asymp(test = "auto")`: LR or Bartlett-approximate LR at small n?~~ **Decided 2026-12-04 (owner):**
  "lik_ratio", else "score"; [DECISION-v1.1.0-TODO-299d](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-299d).
- **Q4.** ~~`edi_bootstrap(type = "auto")`: 1.0.x default or BCa?~~ **Decided 2026-12-04 (owner):** keep each class's 1.0.x default; BCa opt-in; [DECISION-v1.1.0-TODO-299e](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-299e).
- **Q5.** ~~`procedure = "auto"` for likelihood classes: Wald or LR?~~ **Decided 2026-12-04 (owner):** Wald with the DECISION-v1.1.0-TODO-294 HC SE; [DECISION-v1.1.0-TODO-299f](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-299f).
- **Q6.** ~~raise `B` / `r` and enumerate exactly when feasible?~~ **Decided 2026-12-04 (owner):** yes, as drafted (§5, §9); [DECISION-v1.1.0-TODO-299g](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-299g).
- **Q7.** ~~`edi_result`: classed numeric or list?~~ **Decided 2026-12-04 (owner):** classed numeric with attributes; [DECISION-v1.1.0-TODO-299h](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-299h).
- **Q8.** ~~One-sided p-values everywhere possible, or only randomization?~~ **Decided 2026-12-04 (owner):** every
  family that can support it (§4b); [DECISION-v1.1.0-TODO-299a](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-299a).

## 12. TODOs

- [x] TODO-1: Owner review of this plan; Q1–Q8 all decided 2026-12-04 (DECISION-v1.1.0-TODO-5h, -299a to -299h).
- [x] TODO-2 (verified done 2026-12-12; `test-unified-api-auto-resolution-is-deterministic-and-concrete.R` 1,460 expectations pass on the installed build): The registry's family schema and class-support tables (§4c), the named predicates, `edi_validate_call()`
  and `edi_resolve_spec()`, and the spec constructors validated only from the schema; registry fields
  `default_procedure` and per-family supported values for every class, moved out of today's literal `match.arg()` /
  `assert_choice()` lists (generated from today's `type = NULL`
  resolutions, so resolution reproduces 1.0.x defaults before the 299g default changes are applied). Tests: every exported class resolves
  `"auto"` for each verb to a concrete spec, deterministically.
- [x] TODO-3 (verified done 2026-12-12: the four accessors and the `edi_result` S3 methods are exported in NAMESPACE; `test-unified-api-family-bootstrap-results-carry-draws.R`): `edi_result` class, `procedure_used()`, `resampled_draws()`, `test_statistic()` and `estimated_bias()` accessors, print methods.
- [x] TODO-4 (verified done 2026-12-12: verbs on the root class, Phase 1 / 2 gates and verb-keyed golden tests, Phase 4 closed; `get_summary()` is only the thin version, see TODO-8): The four verbs plus `get_summary()` on the root class, dispatching to today's private implementations.
  Golden tests: for every class and every family, the verb with an explicit spec equals today's method with the same
  seed and tuning, under the D2 rule (numerical equivalence, not bit-for-bit; owner 2026-10-15).
- [x] TODO-5 (verified done 2026-12-12: `clear_cache()` / `cache_size()` on the root class; `test-unified-api-memoization-and-shared-draws.R` 21 expectations pass): Memoization keyed on the resolved spec (§8); remove the state slots; `clear_cache()` / `cache_size()`.
  Tests: repeated identical calls hit the cache; any changed argument misses; p-value and CI share draws.
- [x] TODO-6 (verified done 2026-12-12: no `estimate_type` constructor argument, the setters and getters are defunct stubs; `test-unified-api-family-estimate-per-call-context.R`): Per-call `estimate_type` and `estimand` threaded into the worker hooks and the marginal-estimand
  paths; delete the stored switches (`estimate_type`, `estimand`) and the constructor argument (revision of 5a / 5b);
  registry entries for each family's supported estimands. Tests carried over from `test-estimate-type-switch-drives-estimate-and-resampling.R`.
- [x] TODO-7 (done 2026-12-07, Phase 4 removal step; R7 gate follows): Remove every old public procedure method, setter and the constructor's `estimate_type` argument;
  add the defunct stubs and the old → new migration table (one map drives both). Test: every stub errors with
  `edi_defunct_procedure_method` and its message names a replacement that runs.
- [x] TODO-7b (verified done 2026-12-12: registry `one_sided` hook per family, `test-unified-api-family-*-one-sided-pvalues.R`): One-sided p-values per §4b: the signed statistic and single-tail rule in each family's private
  implementation, the registry's `one_sided` capability per family and type, refusals for the Bartlett variants and
  the symmetric types. Tests: direction consistency and duality (§4b rules) for every family on one class each; the
  randomization path unchanged.
- [x] TODO-8 (verified done 2026-12-12: beta_j rows, `get_coefficients()`, `get_vcov()`, own Bell-McCaffrey df per DECISION-v1.1.0-TODO-298b; Rd, API inventory CSVs, README and `EDI.Rmd` current; the dispatch, summary and beta_j tests pass; the corrected-vector path is covered through its helper only, no class has a `returns_vector` estimate type yet, v1.4.0-TODO-14; `get_summary()` refuses the Bayesian / m-out-of-n bootstrap until v1.4.0-TODO-24 (owner 2026-12-12); DECISION-v1.1.0-TODO-298a, -298c and -298d decided 2026-12-15 (298c: treatment row only under a procedure with no coefficient-level version; 298d: `get_vcov(procedure = )`)): `get_summary()` per §7 (folds in v1.1.0-TODO-298 parts 2 and 3 if those have not shipped).
  - Status 2026-12-12 (partly): `get_summary(procedure = , estimate_type = , estimand = , control = , fit = , alpha = )` returns the one-row treatment table (Estimate, Std. Error, p-value, lower / upper, `procedure` column, notes) from the four verbs (`edi_unified_summary()` in `R/unified_api_verbs.R`; SE spec from `edi_unified_se_spec_of()`); tests `test-unified-api-verbs-dispatch-to-existing-procedures.R`, `test-unified-api-summary-se-uses-only-se-arguments.R`, `test-unified-api-summary-treatment-row-matches-the-verbs.R`. Not built: the intercept / covariate (beta_j) rows of §7 (Wald SE incl. HC, corrected estimates, percentile bootstrap CIs, footnotes), the CI columns of the no-argument table, and `get_coefficients()` / `get_vcov()` (v1.1.0-TODO-298 part 1; absent from `R/`). The no-argument call still prints the 1.0.x coefficient table (`edi_build_summary_table()`). Tests for beta_j rows (HC diagonal, corrected vector, same-replicate percentile CIs, no randomization on a beta_j row) wait for that code.
  - Status 2026-12-12 (later, built and verified by tests; not ticked: the Rd, README / vignette wording and one end-to-end corrected-vector check are open): `get_summary()` now has the beta_j rows of section 7 on classes with a full fit (`edi_summary_beta_rows()` in `R/unified_api_verbs.R`; the no-argument table gains two 95% Wald CI columns, the treatment row's being the class's own Wald interval). Verified: HC beta_j SEs equal the sandwich diagonal (OLS HC0 / HC3, logistic HC0 through the GLM engine); percentile bootstrap beta_j CIs come from the treatment's own resamples (the treatment column of the kept vectors equals `resampled_draws()` to 1e-10 on OLS, 1e-5 on logistic / Weibull); a corrected vector reaches the Estimate column (through the helper: no estimate type has `returns_vector = TRUE` yet, so there is no end-to-end case); no beta_j row carries a randomization or likelihood-test result (the rows equal the default Wald rows, with a footnote). `get_coefficients()` / `get_vcov()` are public methods of the root class (named vector / square symmetric matrix with the same names; `NULL` on a model-free class), also for Cox, Weibull and logistic (read from the fit list: `edi_full_fit_pieces()` in `inference_all_abstract.R`). Tests: `test-unified-api-get-coefficients-and-vcov-contracts.R`, `test-unified-api-summary-beta-rows-wald-sandwich-and-corrected.R`, `test-unified-api-summary-beta-rows-bootstrap-same-resamples.R`; expectations changed because the table is no longer one row: `test-get-summary-all-classes.R` (4 to 6 columns), `test-unified-api-summary-*.R` and `test-unified-api-verbs-dispatch-to-existing-procedures.R` (treatment row read by name). Decisions filed: DECISION-v1.1.0-TODO-298a / -298b / -298c (`PENDING_DECISIONS.md`). Not covered: beta_j rows for the Bayesian / m-out-of-n bootstrap, for a corrected `estimate_type` under the bootstrap, and for classes whose coefficient table is on another scale than the estimate (G-computation classes) or has no names (KK OLS-style internal names, Cox-style placeholder slots are handled).
- [x] TODO-9 (verified done 2026-12-12: no `$<removed method>()` call remains in `R/EDI/R/inference_suite.R`, `simulations_framework.R`, `R/package_tests` (outside the `todo55_*` / `todo56_*` resume snapshots and the 1.0.x golden-capture script) or `R/benchmark`; column rename map `inst/extdata/unified_api_csv_column_rename_map.csv`): Migrate Suite, the simulations framework, comprehensive tests, calibration harness and benchmarks to spec
  lists; one-time CSV column rename map.
- [ ] TODO-10 (mostly done, verified 2026-12-12: `man/` has no removed-method sections and an Rd per exported spec constructor, verb accessor and `edi_result` helper; no removed-method call in vignettes, README, `inst`; NEWS table current, 77 rows = map; 16 orphan `man-roxygen/` templates for removed methods deleted and stale R comments rewritten. Rd matches the roxygen source today (`Inference.Rd` has the current `get_summary()` and `clear_cache()` signatures); README and `EDI.Rmd` wording for the beta_j table added 2026-12-12. Re-verified 2026-12-15 (agent) after the DECISION-v1.1.0-TODO-299g / -299aq default flips and DECISION-v1.1.0-TODO-298d (c): roxygen regenerated in a scratch copy; `edi_wald.Rd` (B, r, enumeration, max_N_W_exact_enumeration) and `InferenceSuite.Rd` match roxygen; the `get_vcov(procedure = )` section of `Inference.Rd` applied from roxygen; the plan cite "§4b" removed from `compute_pval()`'s `alternative` doc; Suite `B` doc names the 50-per-tail types; stale 501 defaults fixed in `speed-and-scaling.Rmd`, `reporting-an-analysis.Rmd` and a NEWS bullet, `EDI.Rmd` names the `r` default and exact enumeration; no removed-method name in README, vignettes or `inst`; no plain N for allocation counts. Open: the seed-resolution Rd text (`edi_wald.Rd` `seed`, `Inference.Rd` `set_seed()`, `Design.Rd`, `SimulationFramework.Rd`) and a few class pages lag their in-progress roxygen source and need the next full roxygenize): Rd (spec pages, verb pages, class pages slimmed), vignettes, README, NEWS.
- [x] TODO-11 (closed as not applicable 2026-12-12, owner): Python mirror. `edi_kernels` binds kernels only (no inference objects, registry or verbs), so there is nothing for the verbs to mirror; the only Python change is the `r_contract` tuples. Decided 2026-12-12 (owner): (a), close until Python has inference objects; see [DECISION-v1.1.0-TODO-299an](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-299an).
- [x] TODO-12 (done 2026-12-15 in v1.1.0, owner, DECISION-v1.1.0-TODO-299as: the stubs, and, by the amendment the same day ("those argument errors also go in v1.1.0"), the defunct-argument errors too; `release_v1_4_0.md` v1.4.0-TODO-25 is closed. Earlier the same day the whole removal had been moved to v1.4.0; superseded): The migration map stays and documents every removed name and its replacement.
  - Status 2026-12-15 (later, owner: "remove the defunct procedure methods now"): done for the stubs. The per-object
    procedure-method stubs are removed in v1.1.0 itself (DECISION-v1.1.0-TODO-299as, amending the stub part of
    DECISION-v1.1.0-TODO-299b): `edi_install_defunct_procedure_methods()` and its binding / condition helpers, the
    generated `EDI_DEFUNCT_PROCEDURE_METHODS` / `..._ASYMP_NATIVE` tables (`unified_api_defunct.R`,
    `unified_api_defunct_table.R`), the generator `generate_defunct_procedure_methods.R`, and the calls in
    `Inference$initialize()` / `duplicate()`. A removed name is now absent from every object (R's plain
    "attempt to apply non-function"); test `test-unified-api-removed-methods-are-absent.R` replaces
    `test-unified-api-removed-methods-are-defunct-stubs.R`. The `edi_defunct_argument` errors were at first left
    to v1.4.0-TODO-25; by the owner's amendment the same day ("those argument errors also go in v1.1.0") they went in
    v1.1.0 too: a removed argument is now an ordinary unknown-argument error (`edi_invalid_argument` for a spec's `...`,
    R's "unused argument" for a deleted formal). The migration map and the NEWS migration table stay.

## 13. Risks

- **Size.** The largest API change since 1.0.0: about 90 class files of public signatures, the contracts, every test
  that calls a procedure method (most of ~6,000), and the Python package. With no deprecation period, the tests,
  Suite, simulations, comprehensive tests, calibration harness, vignettes and the Python mirror must all move in
  v1.1.0. Mitigation: TODO-4's golden tests pin each verb to today's method before removal; the migration map
  rewrites test calls mechanically; the removal (TODO-7) lands only after TODO-9 to TODO-11 have migrated every
  internal caller.
- **Existing users' code breaks on upgrade.** Owner judgement 2026-12-04: few users so far. Mitigation: the defunct
  stubs name the replacement, and NEWS carries the migration table.
- **Silent default drift.** `"auto"` resolution that depends on data (exact enumeration) can change which
  procedure runs when the data change. Mitigation: the resolved spec prints with every result and is stored in every
  Suite / simulation row.
- **Cache growth.** Keying on the full spec stores more entries. Mitigation: the per-object bound and `clear_cache()`.
- **Spec–class mismatch errors arrive at call time**, not at spec construction. Mitigation: the error names the class,
  the family and the supported values from the registry.

## 14. Execution (agents)

Owner request 2026-12-04. Principle: never change behaviour and structure in the same step. Snapshot today's
numbers, build new paths that reproduce them, migrate every caller, delete the old methods, and only then flip the
defaults (DECISION-v1.1.0-TODO-299g), so every golden-value change traces to one ruling.

| Phase | Agents | Work | Gate to the next phase |
|---|---|---|---|
| **0. Golden snapshot** | 1 | Record every current public procedure method's output on a fixed seed corpus (each exported class × supported response type × each family and each choice value, small B / r, one-sided where it exists), with a determinism re-run that flags nondeterministic cases, in `R/package_tests/unified_api_golden/`. The old methods are removed in the same release (DECISION-v1.1.0-TODO-299b), so this is the only record of what they returned. | Snapshot and comparison helper exist; coverage table in its README |
| **1. Foundation** | 1, serial, reviewed | Registry family schema and class-support tables (§4c), generated by a script from today's literal `match.arg()` / `assert_choice()` lists; `edi_validate_call()`, `edi_resolve_spec()`, the spec constructors, `edi_result`, the four verbs dispatching to today's private implementations, memoization keyed on the resolved spec (§8), and the old → new **migration map** as a data file (drives the defunct stubs, the NEWS table and the test rewrite). Plan TODO-2 to TODO-5. | Each verb with an explicit spec matches the snapshot under the D2 rule (numerical equivalence, not bit-for-bit, owner 2026-10-15); independent review of the diff |
| **2. Families** | 4–5 in parallel | One agent per family: (a) Wald + likelihood tests incl. the signed roots for one-sided (§4b); (b) bootstrap / Bayesian / m-out-of-n / subsampling; (c) randomization + bootstrap-randomization; (d) exact + model-free class tests; (e) `estimate_type` / `estimand` threaded into the worker hooks (TODO-6). Each moves its literal choice lists into the registry, implements one-sided support and the class overrides (TODO-7b). | The family's snapshot cases pass; registry completeness test passes for the family |
| **3. Callers** | 4 in parallel | Suite + simulations framework; comprehensive tests + calibration harness + benchmarks (with the CSV column rename map); the testthat suite, rewritten by a script driven by the migration map, with agents fixing the residue over shards of test files; the Python mirror (TODO-8 to TODO-11). | No internal caller of a removed method remains (grep check) |
| **4. Removal** | 1 | Delete the old methods and setters, add the defunct stubs from the migration map, the static check for literal choice lists, the NEWS migration table; regenerate the Rd once (TODO-7, TODO-10). Plus the roadmap-audit additions R1–R5 and R7 below (owner 2026-12-06). | Full test suite in shards at 2 cores [met 2026-12-07: every failure classified, Phase 4 ones fixed]; independent review of the full diff [met 2026-12-07: 4 bugs, 5 contract issues and the lazy-draws state-key issue fixed with regression tests]; verb-keyed golden snapshot recaptured (R7) [met 2026-12-07] |
| **5. Default flips** (done 2026-12-15 on flip 1; flips 2–4 handed to their plans, [DECISION-v1.1.0-TODO-299ar](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-299ar)) | 1 | Apply every ruled default change, each as its own commit in this order (R6): DECISION-v1.1.0-TODO-299g (higher `B` / `r`, exact enumeration with the cost guard); the v1.1.0-TODO-294 tier SE defaults (that plan's TODO-10) together with v1.1.0-TODO-55 (CR2 on cluster designs, folded into 294 tier 4); robust `edi_asymp(variance = "auto")` (DECISION-v1.1.0-TODO-294d, `hc_sandwich_standard_errors_all_classes.md` TODO-25); the studentized randomization statistic default (v1.1.0-TODO-289 plan TODO-8). Run the LR-vs-score calibration check from the DECISION-v1.1.0-TODO-299d "Watch". | Calibration subset after each commit; path audits and benchmarks (release gates) |

About 13–15 agent runs.

**Roadmap-audit additions (owner 2026-12-06, "do all").** Two read-only audits checked every TODO in v1.0.7–v4.0.0
against this plan (scratchpad reports, summarised in §14 status). Most future tests, SE types and estimators fit as new
spec values or `estimate_type` entries; these seven changes keep that true after Phase 4:

- **R1. Class support becomes declared, not generated (Phase 4).** `generate_unified_api_class_support.R` reads the
  old methods' formals, `get_supported_*()` and the golden snapshot, and `edi_unified_live_support()`
  (`unified_api_registry.R`) reads `compute_rand_two_sided_pval` / `compute_asymp_log_rank_*`; all are deleted in Phase
  4. Before deleting, freeze `EDI_UNIFIED_CLASS_SUPPORT` into per-class declarations (`define_inference_class()`
  metadata or per-family fragments, the §4c end state), point the live fallback at them, and keep the generator only as
  a one-time migration tool (then delete it). New classes, estimate types, SE tiers (v1.1.0-TODO-294 plan TODO-2) and
  capabilities are added by editing a declaration. Test: every exported class has a declaration; the declared table
  equals the last generated one.
- **R2. Estimand registry (Phase 4, with plan TODO-6).** Replace the literal estimand lists (`normalize_estimand()`,
  the "auto" = "conditional" rule, the hard-coded "non-conditional estimands get no randomization CI" refusal in
  `unified_api_registry.R`) with a package-level estimand schema: name, scale (additive / ratio / odds), no-effect
  value, `delta` rule (299l), display / Suite tag, randomization-testable flag. Per class: `default_estimand` and the
  supported families per estimand (generalising `testing_types_by_estimand`). One naming table keyed by (class,
  estimand) replaces the separate class-level `EDI_INFERENCE_ESTIMAND_TAGS`, so Suite grouping, combined evidence and
  plots follow the per-call estimand.
  **Estimand spec (owner 2026-12-06, option 4 of the roadmap audit's question A).** The per-call `estimand` argument
  takes a spec, `edi_estimand(name, ...)`, built on the same schema and validation machinery as the procedure specs
  (`edi_schema_arg()`, `edi_validate_call()`); each registered estimand declares its argument list, as a family does.
  A bare string is shorthand for `edi_estimand(<string>)` with every argument "auto" (so `estimand = "marginal_risk_diff"`
  keeps working). The resolved estimand spec, arguments included, enters the memo key and prints in `procedure_used()`.
  Rule for where a parameter lives: one that changes the fitted model (`moderator`, arm choices) is a
  constructor argument in the state key (R5), except the fit method (Firth, penalties), which is the per-call `fit`
  spec (DECISION-v1.1.0-TODO-5i); one that selects a target from one fit (time point, RMST horizon `tau`,
  quantile level, subgroup level, competing-risk cause, reference exposure, target population) is an estimand argument.
  Examples: `edi_estimand("survival_diff_at", time = 12)`, `edi_estimand("subgroup", level = "A")`. Phase 4 builds the
  spec and registers today's estimands (none takes an argument yet); parameterised estimands are added by the plans
  that need them. RMST `tau` stays a constructor argument until such a plan moves it.
  **Randomization shift from the estimand (DECISION-v1.1.0-TODO-299t (c), owner 2026-12-06).** `shift` is removed from
  `edi_randomization()` and `edi_rand_bootstrap()`; the sharp-null shift is the resolved estimand's scale (additive for
  differences, multiplicative for ratios, logit for odds ratios). Invariant, checked by a test over every class and its
  default estimand: the derived shift equals the 1.0.x "auto" transform (`edi_rand_auto_shift()` by response type), so no
  golden randomization value changes. Where they differ today (classes refused for a scale mismatch, e.g. RMST,
  Gehan–Wilcox) the class keeps its 1.0.x behaviour pending a ruling. `rand_shift_domain` moves to the estimand
  registry; migration-map rows for `transform_responses` / `shift` become "removed; set by the estimand".
- **R3. Estimate-type entries on private implementations (Phase 4, plan TODO-6).** Each `estimate_type` vocabulary
  entry (`inference_all_abstract.R`) becomes `{private_method, se_method (or NULL: use the raw SE), returns_vector,
  nests_resampling, families}`; `method` no longer names a public method (`compute_jackknife_estimate`,
  `compute_param_bootstrap_estimate` go in Phase 4). The Wald path uses the type's `se_method` when present (corrected
  SE for Cox–Snell / Cordeiro–McCullagh); `returns_vector` lets corrected coefficient vectors reach `get_summary()`
  (§7, v1.1.0-TODO-298). The `compute_estimate(procedure = )` tuning family becomes a vocabulary field instead of a
  switch. Update the comment that tells authors how to add a type.
- **R4. Registered data roles in the cache key (Phase 4).** `edi_unified_data_signature()` hashes a fixed list (y, w,
  X, dead, y_L, y_R). Make it read a registered list of per-subject data roles (today's six plus weights, cluster ids;
  later exposure, `event_type`, `treatment_received`, mediators, observed-outcome indicators), so a new role is one
  registration. Test: changing any registered role misses the memo.
- **R5. Model-defining constructor arguments in the state key (Phase 4).** Every constructor argument or object-level
  option that changes fitted values (`moderator`, `tau`, arm choices, jitter
  replicates, multistart settings) is returned by `unified_state_key()` and so enters both the memo key and the
  cross-object resolution cache; `optimization_alg` / `harden` move there too. Test: a registry check that every
  such constructor argument appears in the state key.
- **R6. Phase 5 lists every ruled default change, one commit each, and the exact-enumeration rule gets a cost guard.**
  See the Phase 5 row. Enumeration (299g) applies only when the number of assignments is at most the Monte Carlo `r` it
  replaces, or at most `max_N_W_exact_enumeration` (default 10,000, DECISION-v1.1.0-TODO-299aq) when the class's statistic is registered as cheap (closed-form or one-step; not
  GLMM / frailty refits, v1.1.0-TODO-302 / -304; the studentized statistic's per-assignment SE, v1.1.0-TODO-289, counts
  as not cheap unless closed-form).
- **R7. Verb-keyed golden baseline and two deletion-list additions (Phase 4 gate).** Recapture the golden corpus
  through the verbs (resolved specs as keys) after the removal, so Phase 5 and later items (v1.2.0-TODO-204, -208,
  -269) have a baseline; `capture_unified_api_golden.R` calls old methods. Add `set_likelihood_test_variance()` and its
  `likelihood_test_variance` slot (memo key) to the Phase 4 deletion list. Before the gate, recapture or accept the
  KK count GLMM Wald cases changed by the in-flight v1.2.0-TODO-269 CR3 SE floor.

Operating rules for every agent:

- **Shared checkout, disjoint files.** A git worktree has no compiled `EDI.so` and agents may not build one, so agents
  work in the shared checkout on disjoint file sets. (Test once whether copying the existing `EDI.so` into a
  worktree's `src/` lets `pkgload::load_all(compile = FALSE)` load; if it does, worktrees become an option.)
- **One owner per shared file.** `inference_class_registry.R`, `contracts_mixins.R` and `inference_all_abstract.R`
  are edited only by the coordinator; in phase 2 each family writes its registry entries to its own fragment file
  (`registry_family_<family>.R`), merged by the coordinator.
- **Machine load.** Every agent run capped at 2 cores (`taskset -c 0,1`, BLAS / OpenMP threads 2, `nice`); at most
  4–5 agents at once; no full builds (CLAUDE.md). New numerics (e.g. signed-root statistics) go in C++ with a
  targeted compile only. Merges and pulls set `EDI_SKIP_POST_PULL_INSTALL=1`.
- **Docs and commits.** No interim roxygenize; the Rd is regenerated once in phase 4. Each agent commits only its own
  paths, and only when the owner asks.

Status:

- Phase 0 done 2026-12-04: gate met. 103 classes, 126 fixtures, 53 methods, 13,879 cases (9,119 ok, 1,444 recorded
  refusals, 2,232 unsupported, 1,084 skipped by the 150 s/fixture budget or the nested-bootstrap cut; 0 timeouts). One
  nondeterministic case (`InferenceContinOLS` randomization draws, last-bit, within one process too). Coverage table
  and cuts in the folder's README; `capture_unified_api_golden.R redo --ids-file` fills skipped cases.
- Phase 1 built 2026-12-04: new files `R/EDI/R/unified_api_{schema,class_support_generated,registry,result,verbs}.R`,
  migration map `inst/extdata/unified_api_migration_map.csv` (71 rows), gate runner `gate_unified_api_phase1.R`. Gate:
  5,667 stratified golden cases, 15 differ, none from the dispatch (DECISION-v1.1.0-TODO-299i). Full `all` run not done.
  Review found 2 high (per-call estimand / seed leaking through `cached_values`) and 8 lesser issues; fixed by
  running every verb call on an isolated work object (plus a 1.0.x `set_estimand()` jackknife-cache fix for NEWS);
  gate back to the same 15 documented differences. Two more review rounds: per-call cost cut (own-context calls run on
  the caller, other contexts use a pool of up to 4 work objects keyed on the full context; fresh-call overhead 0.4–3 ms
  at n = 2000) and a pool test-type inheritance bug fixed (verified by the coordinator). **Phase 1 closed 2026-12-04.**
  Left for later phases: one-sided beyond randomization and `test_statistic()` for other families (Phase 2); delete the
  state slots, make bare `compute_estimate()` a verb, regenerate Rd and drop the 6 allowlist rows (Phase 4); a
  resampling result references its object until `resampled_draws()` is read. Plan TODO-2..5 stay unticked until those land.
- Rulings 2026-12-04: DECISION-v1.1.0-TODO-299i, -299j, -299k, -299l, -299n (see §4a). DECISION-v1.1.0-TODO-299m ruled: accessors `procedure_used()`, `resampled_draws()`, `test_statistic()`, `estimated_bias()`. No refactor decisions pending.
- Phase 2 prep started 2026-12-04 (serial, the Phase 1 agent): apply 299i–n to the foundation, add `edi_numerics()`,
  split per-family code into `unified_api_family_*.R` with an ownership map, so the family agents run in parallel.
- Phase 2 prep done 2026-12-04: accessors renamed, `edi_numerics()`, `delta` registry rule, 52 accepted golden exceptions
  (`accepted_golden_exceptions.csv`), per-family files + `PHASE2_FILE_OWNERSHIP.md`. Golden drift on
  `InferenceIncidBinomialIdentityRiskDiff` / `InferenceIncidLogBinomial` (old methods changed by a concurrent session) is
  being recaptured (`recapture_unified_api_golden_classes.R`). DECISION-v1.1.0-TODO-299o (CI search fallback) ruled the same day: (a).
- Phase 2 families (a)–(e) started 2026-12-04, five agents in parallel.
- Phase 2 families (a)–(e) done 2026-12-04; family gates: (a) 2,482 cases, 8 fail (IVWC drift); (b) 1,633, 28 fail (26
  warm-start draws + 2 IVWC drift); (c) 775, 27 fail (warm-start draws); (d) 2,371, 0 fail; (e) 789, 0 fail. Rulings
  299p, -299q done; pending 299r–u. Integration (merge list `PHASE2_COORDINATOR_MERGES.md`, one class-support
  regeneration, IVWC recapture, combined gate) started.
- Phase 2 integration done 2026-12-04: merge list applied (class support regenerated once; JT `exact_test` via the
  new `EDI_INFERENCE_CLASS_CAPABILITIES` map; migration map value-map syntax `where:what[old->new|...]` and row kind
  `class_method`); IVWC, HurdleNegBin and ZIP golden cases recaptured (old methods changed by a concurrent
  zero-part separation change). Tests: 18 unified files 4,015 expectations pass. Gate (5,667 stratified): 65 → 54 fail
  after recapture = 53 warm-start draws cases (DECISION-v1.1.0-TODO-299s pending) + 1 KKGEE jackknife_bc warm-start case
  (fix sent to family (e)). Open for Phase 3: family (b) item C (class-file `alternative` / `bootstrap_type` passthrough).
- **Phase 2 closed 2026-12-06** (owner). DECISION-v1.1.0-TODO-299s ruled (a): the 53 warm-start draws cases are in
  `accepted_golden_exceptions.csv` (105 rows), so the stratified gate's 54 fails reduce to the 1 KKGEE `jackknife_bc`
  case, fixed by family (e) (estimand-only jackknife partitions, no re-isolation inside an isolated call, all `cached_*`
  fields cleared on an isolated enter; KKGLMM bias 0.0181 fresh and after a prior fit). Family (e)'s round 8 re-check
  (789 setter subset, 232 jackknife cases, 14 targeted, 42 leak sequences, its tests) finished 2026-12-06: 0 fail in
  every set (KKGEE `219195d6c2ee2c8f` and KKGLMM `d7af44231c775f64` pass exactly; leak sequences max diff 0; its tests
  763/763). Record: on a non-fresh object the old jackknife methods can differ from the verb by up to rel 1e-2
  (KKGLMM; they reuse the caller's GLMM warm start); the verb is history-free; the old methods go in Phase 4.
  Pending, not blocking: DECISION-v1.1.0-TODO-299r, -299t, -299u.
- Phase 4 deletion list from family (e) (v1.1.0-TODO-299, plan TODO-6), 2026-12-06:
  1. Fields `private$estimate_type` (root) and `private$estimand` (InferenceMarginalEstimand); then
     `edi_effective_estimate_type()` / `edi_effective_estimand()` read only `private$estimate_context` (defaults "raw" /
     "conditional").
  2. `set_estimate_type()`, `get_estimate_type()`, `set_estimand()`, `get_estimand()` (and the root stubs). Internal
     `self$get_estimand()` readers (Poisson, QuasiPoisson, LogRegr, ZOIB, BetaRegr, zero-augmented and hurdle classes,
     asymp_lik, non_param_boot, exchangeable_resampling_units, inference_class_registry, helper_marginal_estimand) switch
     to `edi_effective_estimand(private)`.
  3. The constructor `estimate_type` argument in root and every daughter `initialize`, its checkmate gate and
     `edi_estimate_type_choices()`.
  4. `edi_estimate_context_set_stored()`, `edi_validate_estimate_type()`.
  5. `edi_estimate_context_swap()`, `private$estimate_context_store`, `edi_estimate_context_stamp()` once the setters
     are gone and the pool no longer enters a context (the isolated enter stays).
  6. `edi_estimate_type_worker_hook()`, `edi_worker_estimate_for_type()`; callers (non_param_boot, rand) call
     `edi_typed_worker_hook()` directly.
  7. The stored-switch part of `marginal_estimand_cache_key()` (`compute_current_typed_estimate()` stays).
  8. In `edi_unified_state_matches()` the estimate_type / estimand branches; `EDI_UNIFIED_CONTEXT_SWITCHES`,
     `EDI_UNIFIED_CONTEXT_DEFAULTS` and the work-object pool once testing_type and information_preference also leave.
  9. Tests: `test-estimate-type-switch-drives-estimate-and-resampling.R` (carried into the per-call file), the
     `set_estimand()` round-trip test in calls-isolated, the setter parts of
     `test-typed-estimate-dispatcher-forwards-to-named-methods.R`.
  10. Simulations (TODO-9): `run_all_inference_one_class(params = list(estimate_type = ...))` and `params$estimand`.
  11. Rd sections for these setters / getters and the constructor argument (single roxygenize).
- Phase 3 started 2026-12-06: four agents in parallel, disjoint files (A Suite + simulations framework + their tests +
  talk demo; B comprehensive tests, calibration, other `package_tests` scripts, benchmarks, CSV column rename map;
  C testthat rewrite script driven by the migration map + `tests/testthat` and `testthat_bulk`; D vignettes, README
  examples, roxygen `@examples`, Python `r_contract` references). Python note: `edi_kernels` binds kernels only and has
  no inference objects, so "mirror the verbs" (§11) has nothing to mirror yet; Phase 3 updates its references to R
  method arguments. Family (b) item C (class-file `alternative` / `bootstrap_type` passthrough) runs after family (e)'s
  round 8 finishes, to keep class files still during that run.
- Phase 3 family (b) item C done 2026-12-06: `alternative` / `bootstrap_type` threaded through the bootstrap overrides
  of 12 classes (four g-comp incl. KK, ZIP / ZINB / hurdle Poisson / hurdle NegBin, Weibull, KM diff, dep-cens,
  proportion g-comp); RR literal `bayesian_bootstrap_ci_types` replaced by `gcomp_rr_bayesian_bootstrap_ci_types` from the
  vocabulary; class support regenerated. Deliberate refusals kept: one-sided m-out-of-n / subsampling on the RR log pivot,
  `resample` on PropGComp (DECISION-v1.1.0-TODO-299v). Gate on these classes' 609 bootstrap cases 0 fail before and
  after; new `test-unified-api-bootstrap-class-overrides-pass-alternative.R` 170 pass. For Phase 4: `@param` docs for the
  new formals; the now permanently skipped "class without `alternative` is refused" test in
  `test-unified-api-family-bootstrap-one-sided-pvalues.R` (delete or make synthetic); old signatures left in the unused
  `inference_incidence_gcomp_abstract.R` / `inference_incidence_KK_gcomp_abstract.R` (delete if unused).
- Phase 3 agent B done 2026-12-06 (comprehensive tests, calibration, other `package_tests` scripts, R benchmarks):
  verbs with explicit specs; result key `function_run` now `<verb>[:<family>[:<arg>=<value>,...]]` (e.g.
  `compute_ci:bootstrap:weights=bayesian,type=bca`); value map `R/package_tests/unified_api_csv_value_rename_map.csv` and
  `apply_unified_api_csv_renames.py` renamed the stored CSVs in place (case ids recomputed). Old-method references:
  package_tests 466 -> 41 (all inventory keys of the public-argument harness, DECISION-v1.1.0-TODO-299w, plus
  baseline-delta and old-body helpers for Phase 4), R/benchmark ~100 -> 0. Before/after: deterministic rows identical
  (two at 1e-13, LogRank asymp p 1e-7 relative); Monte Carlo rows differ only by the `seed = "auto"` stream (explicit seed
  reproduces 1.0.x exactly); calibration rep values <= 1e-15. Coordinator fixes: `max_root_iterations` schema lower bound
  1 -> 0 (1.0.x accepted 0 = outer bracket only); `scripts/reused_worker_bitforbit_sweep.R` moved to
  `resampled_draws(compute_pval(procedure = edi_randomization(r, seed)))` (draws identical to the old method).
  For Phase 4: regenerate the public API / checkmate / suite-registry / capability inventories and the benchmark and
  calibration READMEs; relabel `comprehensive_slow_paths.R` exact_operations with the map and drop the read-time relabel;
  `na_audit_allowlist.csv` pattern `compute_jackknife_.*`; delete `comprehensive_rand_ci_uses_generic_implementation()`
  and its bulk test; historical folders `todo55_*`, `todo56_*`, `slow_path_recheck/` (delete or leave).
- Phase 3 agent D done 2026-12-06 (vignettes, roxygen `@examples`, repo README, Python `r_contract`): old-method calls
  vignettes 211 -> 0, README 18 -> 0, `@examples` 24 -> 0 (18 files, comment lines only); also moved the vignettes and
  README to the Suite / SimulationFramework `procedures` / `inference_procedures` arguments. Every vignette knitted
  old vs new with fixed object seeds: 0 numeric differences (two wall-clock timings). Python `r_contract` tuples point
  at `compute_ci` / `compute_pval` / `edi_randomization`; `python/tests/test_input_checks.py` resolves them through a
  proposed generated `R/package_tests/unified_api_schema_contracts.csv` (prototype in the agent's scratchpad) with a
  `LEGACY_CONTRACT_METHOD` fallback until Phase 4; 609 Python tests pass. Coordinator fix: `pval_epsilon` lower bound
  0 -> `.Machine$double.xmin` on edi_randomization / edi_rand_bootstrap / edi_exact (1.0.x refused 0). Gaps sent to a
  follow-up agent: RMST "auto" on interval-censored data (1.0.x asymp fell back to the bootstrap; the verb errors,
  unclassed) and MN `pval_epsilon` (no home; to `edi_numerics(root_tolerance)` per 299k). For Phase 4: generate the
  schema-contracts CSV from `extract_checkmate_argument_contracts.R` (tied to DECISION-v1.1.0-TODO-299w) and drop the
  Python fallback; Rd regeneration for the 18 `@examples`; `man-roxygen/` templates (36) that document old methods.
- Phase 3 follow-up F done 2026-12-06: RMST and KM difference on left/interval-censored data (1.0.x asymp methods
  silently returned the bootstrap): "auto" resolves to `edi_bootstrap()` there (1.0.x CI / p-value reproduced with the
  same seed; registry table `EDI_INFERENCE_ANALYTIC_DATA_REQUIREMENTS`, predicate `no_interval_censoring`, data-dependent
  resolutions excluded from the cross-object resolution cache), explicit `edi_wald()` / native asymp refused
  (`no_interval_censoring_not_met`); DECISION-v1.1.0-TODO-299x (bootstrap vs jackknife for the SE) pending. MN
  `pval_epsilon` now `edi_numerics(root_tolerance)` ("auto" = 1e-7; map arg `pval_epsilon=control:numerics$root_tolerance`).
  Registry diff applied by the coordinator. Gate on RMST / KMDiff / MN golden cases (288): 0 fail. Side finding: explicit
  `edi_wald()` on KMDiff right-censored data with an NA MOVER SE still stops unclassed (Phase 4 cleanup).
- Phase 3 agent A done 2026-12-06 (InferenceSuite, SimulationFramework, SimulationFrameworkReport, their tests, talk
  demo): `run_all_inference(procedures = , estimate_type = , estimand = )`, `SimulationFramework$new(inference_procedures = ,
  inference_quantities = )`; old `methods =` / `inference_types_and_params =` raise `edi_defunct_argument`; column map
  `inst/extdata/unified_api_csv_column_rename_map.csv` (8 rows); API shape choices in DECISION-v1.1.0-TODO-299y.
  Old-method references: inference_suite.R 102 -> 30 (all comprehensive-harness operation names kept as text in a
  `harness_operation` field; rename with the slow-path keys in Phase 4), simulations_framework.R 17 -> 0. Before/after on
  2-3 classes per response type: deterministic rows identical; resampling rows differ only by seed handling. Tests:
  161 + 2,047 expectations; open: KKGLMM `edi_param_bootstrap(statistic = "estimate")` returns NA on the isolated copy
  (verb bug, sent to family (e)); 3 untouched bulk files fail on class internals (likely concurrent class changes);
  21 of 33 Suite case files not run (6 min each).
- Roadmap audit 2026-12-06 (two read-only agents over v1.0.7–v4.0.0): verdict, most future tests / SE types /
  estimators fit as spec values or `estimate_type` entries; estimands, class support after Phase 4, the cache key and
  Phase 5 needed changes. Owner 2026-12-06 approved R1–R7 (see "Roadmap-audit additions" above the operating rules).
  Open questions from the audit, not yet filed: parameterised estimands, class-specific `se` values (design-based,
  DeLong, Sato, Greenwood), vector / set / curve result shapes, DECISION-v1.1.0-TODO-5i widened to all fit modifiers,
  randomization search plans vs common draws (v1.2.0-TODO-24 / -25 / -34), non-inferiority / TOST on ratio estimands,
  shared cold fit across estimand-only calls; ~50 plans need "implement via the verbs" notes (after Phase 4).
- Family (e) final 2026-12-06: KKGLMM param-bootstrap NA fixed (`edi_reset_fit_state()` used by the seeded-call
  isolation, work objects and `clear_cache()`; `clear_cache()` now also drops the fit); `edi_param_bootstrap(statistic =
  "estimate")` CI / p-value carry their replicate estimates via `resampled_draws()`. Still without draws (later work):
  `edi_param_bootstrap(statistic = "lik_ratio")` p-value and CI (CI needs a rule for which inverted delta's draws),
  `compute_estimate(estimate_type = "param_bootstrap")`, `edi_asymp(test = "lik_ratio_bartlett_approx")`. Stratified
  `--per 1` gate (3,510 cases): 7 fail, all asymptotic score / LR / gradient tests via a `testing_type` setter on
  ContinLin, ContinOLS, OrdinalKKGLMM, WeibullRegr (rel 0.001-0.026), independent of family (e)'s change. Agent H:
  all 7 are DECISION-v1.1.0-TODO-299i cases (old `compute_asymp_*()` ignores the testing_type setter; the verb equals
  the golden value of the named `compute_<test>_*` method) that the 12-04 stratified pick never sampled; added to
  `accepted_golden_exceptions.csv` (112 rows). About 88 more such siblings exist in the full golden (ContinLin, ContinOLS,
  Count KKCondPoissonOneLik / KKHurdlePoissonOneLik / Poisson, OrdinalKKGLMM, DepCensTransformRegr, WeibullRegr; the
  Count ones need a check for the design-conservative combination). Before the Phase 4 `all` gate: replace per-id
  acceptance for this pattern with a gate rule that compares such a case to the golden value of the named method. Suite / SimulationFramework long-format reshape (DECISION-v1.1.0-TODO-299y) started (agent G).
- DECISION-v1.1.0-TODO-299r fix applied 2026-12-06 (randomization CI fallback at 1 - alpha; NEWS). Gate on all 92 ok
  `compute_rand_confidence_interval` golden cases: 91 pass_exact, 1 fail (`InferenceCountNegBin` 263450d34d8ae94e, upper
  bound 0.9058 golden vs 0.9208 today); the fallback never fired there (checked with the 1.0.x level restored), and the
  old method today equals the verb, so the old method drifted after capture (cause not traced). NegBin recaptured
  (160 cases, 2 changed; capture time limit now settable via `EDI_GOLDEN_TIME_LIMIT`, the 92 s case exceeded 60 s).
  299x (d) implemented: interval-censored RMST / KM difference refuse "auto" (no default procedure).
- Agent C (testthat rewrite) reported 2026-12-06. Parse-tree rewriter and runners in
  `R/package_tests/unified_api_migration/` (rewriter self-test 64/64). Old-method calls in its scope: 3,431 in 585 files
  before, 1,310 in 271 files after. Per-file runs (599 files): expectations passed 56,668 before, 60,577 after; 9 tests
  in 7 files newly fail: 2 are agent A's (`test-sequential-nonparam-bootstrap-disabled.R` refusal text;
  `test-estimand-no-effect-value-centering.R` delta = 1 on risk ratio, refused under 299l), 5 are unchanged from
  be8d5bd8 and fail from drift (`test-exact-incidence-migration-baseline.R`, `test-kk-gee-logistic-separation-na-wald.R`,
  `test-kk-gee-separation-ordinal-and-jackknife.R`, `test-rand-custom-statistic-length-and-ci-refusal.R`,
  `test-resampling-extension-contracts.R`). Blocks that failed under the verbs were reverted to the old text and listed in
  `residue_reverted_blocks.csv` (330 rows, 161 files: 103 read private caches, 77 refused, 45 value change, 23 error,
  22 old error text, 20 warning count, 15 environment, 17 whole files). Phase 4 test deletions:
  `phase4_test_deletions.csv` (58 rows). Note: commit 124770d7 already contains C's mid-run test edits. Open findings
  for Phase 4 (coordinator to triage; none filed yet): (1) registry lists only bayesian weights for KK bootstrap
  classes although multinomial works; (2) PropGCompMeanDiff refuses `edi_wald()` and AllKKWilcoxIVWC the jackknife,
  where 1.0.x returned values; (3) unregistered test subclasses are refused; (4) refusals give the registry's generic
  reason, not the class-specific one; (5) a repeated KM-median verb call warns twice; (6) private caches are not left
  on the object (only `attr(result, "diagnostics")`); (7) callr-subprocess tests need a reinstall. Migration-map gaps:
  `scratchpad/phase3/C/proposed_migration_map_changes.md` (`approximate_rand_bootstrap_*` args; `debug`,
  `min_group_n`, `max_resample_attempts`; a public accessor for `get_supported_*`).
- Agent G (Suite / SimulationFramework long format, DECISION-v1.1.0-TODO-299y and -299aa) reported 2026-12-06. Long
  table via `get_results()`, wide view via `get_results(wide = TRUE)` (print / HTML / plots / combined evidence read
  it); SimulationFramework same columns plus rep / truth / covered. 299aa (a) and (b) built; (c) one seed per request
  (switch `EDI_INFERENCE_SUITE_SEED_PER_REQUEST`) and (d) subsampling / m-out-of-n refused, both built as recommended
  pending the ruling. Before/after: 0 deterministic cells differ; 67 resampling p-values differ (seed keyed by request
  id); simulation 24/24 rows match to 1e-8. Tests: 125 owned files 7,774 expectations, failures all outside the schema
  (7 mirai socket tests blocked by the sandbox; mc-registry roster labels; 299l delta = 1; TODO citations in other
  files; contin-kk-glmm / param-bootstrap simulator files owned elsewhere); Suite cases 01-33 516/516; 49 simulation
  bulk files 1,231/1,231. Bugs fixed on the way: `summarize()` power NA (data.table `alpha` column capture); minimum-B
  checks counting refused tasks. Judgment calls filed as DECISION-v1.1.0-TODO-299ab; verb refusals of 1.0.x procedures
  (agent C finding 2, plus finding 1) filed as DECISION-v1.1.0-TODO-299ac. Phase 4 must regenerate Rd / NAMESPACE
  (new R6 method `get_results`), the stale inventory CSVs listing `inference_types_and_params`, and the mc-registry
  roster expectations.
- Phase 3 gate check 2026-12-06 (calls `$<removed method>(` from the migration map, comment lines excluded): vignettes,
  R benchmarks, `scripts/`, `inst/` and `package_tests` scripts 0 (the 147 hits in `package_tests/todo5[56]_*` are
  gitignored 2026-10-16 snapshots). Package R code 92 calls in 30 files: the Phase 2 families, verbs and class
  internals that wrap the old methods, which Phase 4 removes or renames. Tests 1,014 calls (testthat 401 in 80 files,
  bulk 613 in 162): agent C's residue. Gate not met on tests; the residue is either Phase 4 deletions
  (`phase4_test_deletions.csv`) or blocks waiting on verb / registry fixes (C findings 3-6, DECISION-v1.1.0-TODO-299ac).
- Phase 3 test-residue agent done 2026-12-06. Verb fixes (registry / wald_asymp / verbs; new test
  `test-unified-api-refusal-reasons-and-subclass-support.R` 38/38): refusals carry the class / design reason and 1.0.x
  condition classes (generic kept in `registry_reason`); KM-median warns once per call (the p-value dispatch's second
  run for `test_statistic()` re-warned); unregistered subclasses take the ancestor's entry with a live capability
  overlay; `compute_estimate()` carries `procedure_failure_reason`. 95 of 330 residue blocks migrated; same 181 files
  48 failures before and after (pre-existing drift), no newly failing test. Residue 235 rows by status: other 137
  (68 behaviour, 34 value unchecked vs seed rule, 10 risk-ratio delta (299l), 9 no-Wald-SE classes where the verb
  errors in `get_standard_error()` but 1.0.x returned NA (verb bug: should be nonest, Phase 4), 11 drift, 5 misc),
  needs_design 55 (DECISION-v1.1.0-TODO-299ad), decision_299ac 22, callr_reinstall 16, phase4 5. Untraced:
  `compute_ci(alpha = 0, procedure = edi_randomization())` errors "attempt to apply non-function" instead of the
  schema refusal (`test-quantile-rand-ci-coverage.R`). Test-call count in residue files 1,172 -> 1,011.
- Owner 2026-12-06: there is no v1.0.7 branch; all work, including this refactor, stays on the current branch
  (`dev-1.0.6`). The earlier question whether v1.0.7 is cut from a branch without the refactor is closed.
- DECISION-v1.1.0-TODO-299ad (b) ruled yes 2026-12-06 (owner): parametric-bootstrap results carry their run diagnostics (B, n_success, n_failure, n_extreme, deterministic / reused-worker flags) in `attr(, "diagnostics")`; (a), (c), (d) still open.
- DECISION-v1.1.0-TODO-299ad (d) ruled yes 2026-12-06 (owner): a jackknife_bc refusal on a class with a declared jackknife reason raises `edi_unsupported_procedure_error` with that reason, keeping `edi_estimate_type_not_supported` as a second condition class.
- DECISION-v1.1.0-TODO-299ad (c) ruled 2026-12-06 (owner): drop the list-valued `m` / `b` selector form. Specs take "auto" (fixed n^0.7 rule) or a number; the minimum-volatility selectors `select_optimal_b_subsampling()` / `select_optimal_m_out_of_n_bootstrap()` stay public and are the two-step replacement. Phase 4: remove the `is.list(b)` / `is.list(m)` branches with the old methods; NEWS entry under removed behaviour. Only (a) of 299ad remains open.
- 299ad (c) recorded. Coordinator correction 2026-12-06: the 9 no-Wald-SE residue blocks (verb errors in `get_standard_error()`, 1.0.x overrides returned NA) wait on DECISION-v1.1.0-TODO-272d (error vs NA-with-reason on a missing SE), not a Phase 4 bug fix; the residue agent was told not to change it.
- DECISION-v1.1.0-TODO-299aa (c) ruled yes 2026-12-06 (owner: "yes, share seed"): one seed per request, as built by agent G; only (d) remains open.
- DECISION-v1.1.0-TODO-299aa (d) ruled yes 2026-12-06 (owner: "yes, too slow"); 299aa fully ruled and moved to COMPLETED_DECISIONS.
- DECISION-v1.1.0-TODO-299ac investigated 2026-12-06 (see the pending section): (1) KK bootstrap refusals come from the generated class-support table harvested only on KK14 fixtures (design-gated capability; verb checks values against the static table but the capability live); (2) PropGCompMeanDiff lacks "wald" because the Wald component is not composed (R6 name collision) although it implements the HC0 delta sandwich, and its auto default became randomization; (3) AllKKWilcoxIVWC jackknife is a deliberate 2026-12-03 registry exclusion.
- 299ad (b), (c), (d) implemented 2026-12-06 (residue agent): param-bootstrap run diagnostics on `attr(, "diagnostics")$param_bootstrap` / `$param_bootstrap_estimate` (fields of 1.0.x `get_last_param_bootstrap_diagnostics()`); a list-valued `m` / `b` refused with the two-step hint (4 blocks rewritten as two steps, 10 added to Phase 4 deletions); `jackknife_bc` refusal carries the class jackknife reason. New test `test-unified-api-param-bootstrap-run-diagnostics.R` 34/34; 36 files 0 failures before and after. Residue 235 -> 208 (other 129, decision_299ac 22, needs_design 17, callr_reinstall 16, phase4 15, decision_272d 9); old-method calls in residue files 976. The alpha = 0 crash is a test mock without verbs, not a verb bug. Open small question: under the verbs every resampling call is seeded, so a seedless (non-deterministic) parametric-bootstrap run is no longer possible; agent recommends accepting and deleting that test in Phase 4.
- DECISION-v1.1.0-TODO-299ae ruled 2026-12-06 (owner): parametric-bootstrap runs always seeded under the verbs; the seedless test is on phase4_test_deletions.csv.
- DECISION-v1.1.0-TODO-299ac ruled 2026-12-06 (owner, "restore all"): KK multinomial bootstrap via live value checks + wider harvest; PropGCompMeanDiff declares "wald"; AllKKWilcoxIVWC jackknife-replicate test leg restored through the worker path, jackknife inference stays refused as in 1.0.x. Implementation agent dispatched.
- DECISION-v1.1.0-TODO-299ad (a) ruled 2026-12-06 (owner): keep (i), unregistered subclasses use the nearest registered ancestor's entry with the live overlay (already built); 299ad closed. DECISION-v1.1.0-TODO-272e closed the same day (Phase 4 deletes the wrappers).
- DECISION-v1.1.0-TODO-299ab ruled 2026-12-06 (owner): all 11 long-format choices confirmed as built.
- DECISION-v1.1.0-TODO-272d ruled 2026-12-06 (owner): (b′) missing / zero / non-finite SE -> NA edi_result with nonestimable_reason in every family, never an error; NEWS entry. Implementation queued after the 299ac agent (same files).
- DECISION-v1.1.0-TODO-5i ruled 2026-12-06 (owner): (c), a per-call `fit` argument on every verb taking a spec object (`edi_ml()` default, `edi_firth()`, later `edi_median_br()`, `edi_ridge(lambda = )` / L1 / elastic net); in the memo key; each fit declares per class / procedure support in the registry. §3 and the §5 defaults table updated; R5 no longer lists fit penalties as constructor arguments. Firth implementation is `firth_penalties_report.md` (v1.1.0-TODO-5 step 4).
- DECISION-v1.1.0-TODO-299ac implemented 2026-12-06 (299ac agent). (1) The bootstrap family's value subsets for its design-gated schemes come from the live object: the validator's ctx gains `has_cap()` (= `edi_unified_has_capability()`, the capability gate's answer); `weights` and every `type` subset (ordinary / Bayesian / m-out-of-n / subsampling, `edi_unified_bootstrap_type_values()`) read the object's own lists when it offers the scheme on its design, the static table being the fallback. `generate_unified_api_class_support.R` now harvests over the golden fixture plus every other base design kind the golden harness knows and DesignFixedBinaryMatch; regenerated table: 47 KK-matching classes gain nonparametric_bootstrap / randomization_bootstrap(_ci) and their type lists and method defaults, no other class changes. (2) `EDI_INFERENCE_CLASS_CAPABILITIES$InferencePropGCompMeanDiff = "wald"` plus the generator's `ASYMP_NATIVE_DECLARED`: default procedure `asymp:native` (compute_asymp_*(), the 1.0.x HC0 sandwich with its error-to-NA wrapper), default SE the sandwich Wald; `edi_wald()` runs compute_wald_*() (same sandwich, same values, no wrapper). (3) AllKKWilcoxIVWC jackknife inference stays refused; the test's replicate leg runs `approximate_jackknife_distribution_beta_hat_T_private()`. All 22 decision_299ac residue blocks migrated and set to done (8 files, 38 tests, 185 expectations; the only failures are the 2 of the pre-existing non-299ac block "KK risk-ratio p-values reject a missing null value", a message drift). 22 test-unified-api-*.R files: 147 tests, 1 failure (a literal `assertChoice(alternative, c(...))` in another session's uncommitted inference_all_abstract_rand.R). Registry / gcomp set (20 files): 12 failures, all pre-existing and outside this change (test-sequential-nonparam-bootstrap-disabled.R expects "does not support" but gets the design_restriction text; the migration harness's custom-randomization legacy status).
- 2026-12-06 (owner): the correction plans (Cox-Snell, Cordeiro-McCullagh, score / gradient / Bartlett, Firth) moved to v1.4.0-TODO-14; v1.1.0 adds `fit = edi_ml()` (the only value) to every verb. Implementation queued with DECISION-v1.1.0-TODO-272d.
- 2026-12-06 (test-fix agent): 12 test failures fixed in the tests, no source change. (1) `test-sequential-nonparam-bootstrap-disabled.R` (11): the verbs refuse `edi_bootstrap()` / `edi_rand_bootstrap()` on dependent sequential designs at the capability gate (`edi_unified_raise_capability()`, reason `design_restriction`, "resampling subjects ... does not reproduce a sequential design"), not with the 1.0.x "does not support" text; the expectations now match the condition class `edi_unsupported_procedure_error` plus `reason == "design_restriction"` through a local helper. (2) `test-inference-migration-harness.R` (1): the legacy RandomizationTest-only custom class's incidence p-value is "ok" because DECISION-v1.0.6-TODO-303 (a) (1544ea8d) removed the `randomization_incidence_not_supported` refusal, not because of the regenerated class-support table; correct behaviour, so the test now expects "ok" on both sides and equal p-values. Both files pass (sequential 204/204, harness 42/42).
- 2026-12-06 (272d / 5i implementation agent): DECISION-v1.1.0-TODO-272d (b′) and DECISION-v1.1.0-TODO-5i built. (1) Missing SE: `edi_unified_wald_na_guard()` (unified_api_family_wald_asymp.R) wraps the `edi_wald()` CI / p-value (class SE and jackknife SE) and `edi_asymp(test = "native")`; it catches only the 1.0.x missing-SE errors (`get_standard_error()` "... to support Wald-type inference", partial PO "could not compute a finite model-based standard error"; refusals and argument errors still raise), returns the 1.0.x NA through `edi_wald_na_explained()` (one `edi_wald_unavailable_warning` per call), and on an all-NA value from a finite estimate probes the SE (cached `s_beta_hat_T`, `get_standard_error()`, or the jackknife summary). `compute_se()` under `edi_wald()` and `edi_jackknife()` turns a missing / zero / non-finite SE into NA. Reason text: "standard error is unavailable / is zero / is not finite" with the class diagnosis in parentheses (`edi_wald_na_reason()`); the dispatch's reason goes ahead of the fit's in `edi_unified_verb_compute()`. NEWS entry. The 9 `decision_272d` residue blocks can now be migrated (not done here). (2) `fit`: `edi_ml()` (class `edi_fit_ml` / `edi_fit`, not an `edi_spec`), `edi_as_fit()` validation (an `edi_invalid_argument` naming edi_ml()), `fit = edi_ml()` on compute_se / compute_pval / compute_ci / get_summary and on the compute_estimate wrapper; in `edi_unified_memo_key()` via `edi_unified_fit_key()` and recorded as `attr(result, "fit")`. Suite / SimulationFramework do not take it yet. Needs roxygenize for `export(edi_ml)`, `S3method(format/print, edi_fit)` and the Rd. Tests: `test-unified-api-missing-se-returns-na-with-reason.R`, `test-unified-api-fit-argument-ml-default.R` (12 tests, 135 expectations, 0 failures); all 24 test-unified-api-*.R: 159 tests, 1 failure (the known literal choice list in inference_all_abstract_rand.R).
- 2026-12-06 (final Phase 3 test-residue pass): 131 residue rows worked (`residue_reverted_blocks.csv`): 88 done, 29 phase4
  (25 blocks appended to `phase4_test_deletions.csv`), 8 needs_owner, 6 suspected_bug. By category: refusals / errors 38
  (33 done: 299l delta refusals, 299x interval-censored refusals, 299ac gaps already fixed, refusal class + reason instead
  of 1.0.x text; 5 phase4); value differs 38 (29 done, mostly an explicit spec seed or the memo turned off where a test
  stubs private methods; 6 suspected_bug, 1 needs_owner, 2 phase4); decision_272d 9 done (272d built); needs_design 17
  phase4 (299ad (b): t0s_rand / debug / worker internals); old error text / warning counts 29 (17 done, 7 needs_owner,
  5 phase4). Source fixes: (1) `edi_unified_validate_cached()` restores the session RNG and drops the object seed when
  validation fails (a refused call drew the auto seed); (2) `edi_unified_control_args()` keeps `min_fraction_usable_samples`
  for intervals (an explicit cap was ignored by every subsampling / m-out-of-n CI); (3) the bootstrap / subsampling
  `draws_plan` hooks pass `reimpute_missing_vals_each_resample = TRUE` (compute_se() and resampled_draws() ignored it);
  (4) `edi_unified_check_delta()` applies `EDI_INFERENCE_NONZERO_DELTA_UNSUPPORTED`'s "wald" entries to `edi_wald()` (the
  sign test returned p 0.744 at delta 0.3 against the 2026-12-03 ruling); (5) `edi_unified_verb_estimate()` muffles the
  jackknife-bias call's duplicate NA warning (jackknife_bc warned twice); (6) `edi_unified_probe_wald_se()` keeps the
  reason the call recorded (the RR jackknife's specific reason was overwritten by the generic one). Suspected bugs (tests
  left on the old methods): CoxPH and ZOIB-marginal Wald paths (1.0.x `compute_asymp_*()` vs `compute_wald_*()`, which
  `edi_wald()` runs, disagree: a finite CoxPH CI with the SE flagged unavailable; ZOIB marginal CI [-0.073, 0.315] vs
  [0.048, 0.194] while `compute_se()` agrees with the narrow one); seed = "auto" ignores the design seed (TODO-112: rand
  p-value no longer follows it, and the auto draw consumes the global RNG). Owner question filed:
  DECISION-v1.1.0-TODO-299af (once-per-object warnings become once per call for isolated resampling verb calls; 8 blocks).
  Behaviour note: an explicit `shift = "multiplicative"` on a count with zeros now runs (registry predicate allows zeros
  for counts) where 1.0.x refused `transform_responses = "log"`. Tests: 60 changed files 358 tests 16,353 expectations,
  9 failing tests, all pre-existing in blocks outside the residue rows (299l / message drift in 3 risk-ratio files, a private stub
  signature in the non-param-boot driver file, 2 RMST blocks); the 24 test-unified-api-*.R files 159 tests 5,135
  expectations, 2 failing (the known literal choice list; the OLS score-statistic refusal, stale against the concurrent
  v1.1.0-TODO-300 work). Residue now: done 110, phase4 45, other 23 (reads private state 7, whole file 16, untouched),
  callr_reinstall 16, needs_owner 8, suspected_bug 6.
- 2026-12-06 (owner request): the residue pass's suspected bugs filed. The two Wald-path disagreements (Cox unstable
  treatment variance; ZOIB `marginal_mean_diff`) are v1.1.0-TODO-305, to fix before Phase 4 deletes
  `compute_asymp_confidence_interval()`. The `seed = "auto"` / design-seed question is
  DECISION-v1.1.0-TODO-299ag (pending). Phase 3 closes once 299af and 299ag are ruled; v1.1.0-TODO-305 gates Phase 4.
- 2026-12-06: DECISION-v1.1.0-TODO-299ag ruled (a). `edi_unified_object_seed()` falls back to the design seed; §5
  row, `?edi_wald` `seed`, the reproducibility vignette and NEWS updated. Golden re-check of design-seeded cases and
  the two `test-rand-seed-reproducibility.R` blocks follow.
- 2026-12-06: DECISION-v1.1.0-TODO-299af ruled (a), once per resampling call; documented in `?Inference`
  ("Warnings under the unified verbs") and NEWS. The 8 `needs_owner` residue blocks follow.
- 2026-12-06: 299ag golden re-check. No golden case is affected: capture and comparator set `inf$set_seed()` on every
  case, so "auto" still resolves to the Inference seed (0 changed, 0 re-referenced, 0 flagged). Verified on 1,498 MC
  cases (cheapest per class x method, spec seed left "auto"): 0 fail. With the Inference seed cleared, 120 sampled
  cases resolve to the design seed, equal to an explicit `seed = <design seed>` run in all 120 (deterministic parts
  unchanged, draws differ). `test-rand-seed-reproducibility.R` on the verbs (whole file, 10/10); the residue rows are
  `done`. Unified API tests: 24 files, 3,327 pass, 1 fail, from a concurrent edit (literal `assertChoice(alternative,
  c(...))` in `inference_all_abstract_rand.R`).
- 2026-12-06: 299af, the 8 `needs_owner` residue blocks are on the verbs and `done`. Counts are once per resampling
  call, none per draw. 6 files, 190 pass, 0 fail.
- 2026-12-06: **Phase 3 closed** (owner request; coordinator check). Residue 208 rows: done 123, phase4 45, other 22
  (private-state readers and whole-file reverts, removed or rewritten with the Phase 4 deletions), callr_reinstall 16
  (need an installed build; rerun after the Phase 4 install), suspected_bug 2 (v1.1.0-TODO-305, in progress as the
  first Phase 4 item). 24 test-unified-api-*.R files 3,327 pass, 1 fail (another session's literal choice list at
  inference_all_abstract_rand.R:1419, which the Phase 4 static check covers). 299ag golden re-check: 0 cases affected
  (every golden case sets an Inference seed); 1,498 MC cases rerun with seed "auto", 0 fail. Phase 4 started:
  v1.1.0-TODO-305, then R1 / R4 / R5 in parallel; R2 / R3, the removal and the R7 gate follow.
- 2026-12-06: **v1.1.0-TODO-305 done.** ZOIB (marginal_mean_diff) and CoxPH (unstable treatment variance) now give `compute_ci(edi_wald())` = estimate ± q · `compute_se()` or NA with the SE's reason (class `get_standard_error()` overrides; no core edit); audit of 139 golden (class, estimand) pairs + 23 marginal pairs x 5 seeds found no other split; residue suspected_bug rows 2 -> 0; 3 ZOIB-marginal golden cases now NA (need accepted exceptions).
- 2026-12-06 (coordinator): v1.1.0-TODO-305 accepted. 3 ZOIB marginal golden cases (90670a00a343debe,
  b53f8e2e164042b5, e020abb95796ceec) added to `accepted_golden_exceptions.csv` (now NA with reason; the old value used
  the conditional SE). `test-zoib-uncentred-covariate-ones-without-zeros-ci-and-flag.R` expectation updated to the
  DECISION-v1.0.7-TODO-234 warn-every-call rule (50 pass). Residue suspected_bug rows: 0.
- 2026-12-06: **Phase 4 R1 / R4 / R5 done** (one agent; no old method or generator input deleted). **R1:** the
  class-support table is declared per class in `R/EDI/R/unified_api_class_support.R` (replaces
  `unified_api_class_support_generated.R`; DESCRIPTION Collate updated): 103 `edi_declare_class_support("<class>",
  <field> = ...)` calls (fields checked against `EDI_UNIFIED_CLASS_SUPPORT_FIELDS`, 37), `method_defaults` as
  `edi_class_support_method_defaults(<methods>, overrides = )` over the shared `EDI_UNIFIED_METHOD_DEFAULTS` (41 methods);
  `EDI_UNIFIED_CLASS_SUPPORT` is built from them and is `identical()` to the last generated table (frozen in
  `tests/testthat/fixtures/unified_api_class_support_frozen.R`; refresh it after a deliberate declaration edit). The
  subclass overlay and `edi_unified_live_support()` read the private gates (`get_supported_testing_types_with_bartlett`
  / `_impl`, `get_supported_information_preferences_impl`; equal to the public getters on all 103 classes) and
  `EDI_UNIFIED_LIVE_SUPPORT_DEFAULTS`, not `compute_rand_two_sided_pval()` formals or `compute_asymp_log_rank_*`. The
  generator is marked a one-time migration tool, writes only to `$EDI_CLASS_SUPPORT_HARVEST_OUT` / tempdir and diffs
  against the declarations. **R4:** `edi_register_data_role()` (`unified_api_verbs.R`); registered y, w, X, dead, y_L,
  y_R, cluster_ids (design cluster column); no per-subject weights exist in any class yet. **R5:**
  `EDI_UNIFIED_MODEL_STATE` (26 entries: harden, optimization_alg, smart_cold_start_default, model_formula, tau /
  rmst_tau, use_rcpp, max_resample_attempts, the GLMM bounds, hurdle / zero / zero-one formulas, rlm method, nonparallel, prob clips, reference,
  se_est_num_vectors, GLS fast paths, variance fallbacks, custom statistics, fit_seed for the log-gamma frailty fits) plus
  `EDI_UNIFIED_NON_MODEL_CTOR_ARGS` (6) cover every constructor argument of the 104 exported classes; the default
  `private$unified_state_key()` returns that state, and memo / pool / draws / resolution / estimate-context keys read it
  (the separate `optimization_alg` / `harden` terms are gone; `likelihood_test_variance` stays until R7). New tests
  `test-unified-api-class-support-is-declared.R` (6 tests, 351 expectations) and
  `test-unified-api-memo-key-data-roles-and-model-state.R` (8 tests, 281), both pass. The 24 existing
  test-unified-api-*.R files (NOT_CRAN): 5,139 expectations, the same 2 pre-existing failures before and after (literal
  choice list in inference_all_abstract_rand.R; KK CLMM `statistic = "score"`, v1.1.0-TODO-300). Golden sample (250
  cases, 93 classes x 48 methods): identical verdicts and diffs before and after. For the removal step: `method_defaults`
  and the fields `rand_pval_has_type` / `rand_pval_has_alternative` / `has_log_rank_test` / `asymp_native` are keyed on
  old method names / features (rekey by family); family-file formals probes remain (`edi_unified_bootstrap_method_formals()`,
  `edi_unified_supported_shifts()`, `edi_unified_assert_rand_bootstrap_one_sided()`, the KK CLMM `type` probe in
  unified_api_family_randomization.R); delete the generator and its README / PHASE2_FILE_OWNERSHIP.md mentions; R2 adds
  `default_estimand` / per-estimand families as declaration fields; v1.1.0-TODO-294 SE tiers now edit declarations.
- 2026-12-06: **Phase 4 R2 / R3 done** (one agent; no old method deleted). **R2:** estimand registry in the new
  `R/EDI/R/unified_api_estimand.R` (Collate after `unified_api_schema.R`): `edi_register_estimand()` / `EDI_ESTIMAND_SCHEMA`
  (name, scale additive / ratio / odds / none, no-effect value, delta rule real_line_shift / zero_only, Suite tag,
  `randomization_testable`, args as `edi_schema_arg()` entries); "conditional" takes scale / no-effect / delta / tag from
  the class's tag via `EDI_ESTIMAND_TAG_PROPERTIES` (every tag of `EDI_INFERENCE_ESTIMAND_TAGS`; RR = ratio, null 1,
  zero_only). Exported `edi_estimand(name, ...)` (string = shorthand; unregistered names raise
  `edi_estimand_not_supported`), resolved by `edi_resolve_estimand()` in `edi_validate_call()` ("auto" = the class's
  `default_estimand`); `call$estimand_spec` is in the memo and draws keys, on the result (`attr(, "estimand_spec")`) and
  printed by `print(procedure_used(r))`. Naming table `edi_estimand_name(class, estimand)` / `edi_estimand_naming_table()`
  (Suite `run_all_inference_estimand(cls, estimand)` reads it; `EDI_INFERENCE_ESTIMAND_TAGS` stays only as the data of its
  conditional column, because the registry is populated at source time before the estimand file). New declaration fields
  `default_estimand` and `families_by_estimand` (`edi_estimand_families()`; the non-conditional "randomization CI"
  refusal is now the estimand flag + `edi_estimand_supports_family()`), on all 103 declarations; `no_effect_by_estimand`
  / `delta_shift_by_estimand` are derived from the registry (`EDI_UNIFIED_CLASS_SUPPORT_DERIVED_FIELDS`, refused in a
  declaration), identical to the declared values they replace; frozen fixture refreshed. `normalize_estimand()` reads the
  registry. 299t (c): `shift` removed from both specs; resolved spec carries `attr(, "rand_shift")` =
  `edi_estimand_rand_shift()`; `rand_shift_domain` moved to the estimand file; `edi_unified_supported_shifts()` (formals
  probe) deleted. Shift invariant over 139 (class, response type, estimand) triples: 74 derive the 1.0.x shift (68 of 126
  under the default estimand); 65 differ and keep 1.0.x via `EDI_ESTIMAND_SHIFT_KEEPS_1_0_X` (10 response-type / scale
  pairs) pending DECISION-v1.1.0-TODO-299ah (filed). Migration map: `transform_responses=dropped` on the three rows plus
  an argument_rule row "removed; set by the estimand"; rewriter test updated (62 pass). Callers updated (test-permutations,
  7 bulk files, comprehensive_tests.R `ct_shift` removed). **R3:** vocabulary entries are {private_method, se_method,
  returns_vector, nests_resampling, families} plus tuning_family / tuning_verb / tuning_default / tuning_args;
  `estimate_type_param_bootstrap` / `estimate_type_jackknife_bc` are root private methods that still delegate to the public
  methods (the removal step moves the bodies in); `supplies_se` gone (Wald / asymp rules read `families`); Wald uses
  `se_method` (`edi_unified_wald_typed_se_dispatch()`, tested with a mock type); `compute_estimate(procedure = )` reads
  `tuning_family`. `method_defaults` not rekeyed (R2/R3 did not need it). Tests: 28 test-unified-api-*.R files 7,061
  expectations, the same 2 pre-existing failures (the third failure in that run was a stale keep-table entry, fixed and the
  file re-run: 1,219 pass); new `test-unified-api-estimand-registry-and-shift-from-estimand.R`,
  `test-unified-api-estimate-type-vocabulary-private-methods.R`. Golden sample:250 identical verdicts and details before /
  after; all 1,918 randomization golden cases identical (3 rand-bootstrap CI fails on AllSimple* pre-existing on HEAD).
- 2026-12-07: DECISION-v1.1.0-TODO-299ah ruled (d). Correction recorded: released 1.0.x defaulted to an additive
  shift (`transform_responses = "none"`); the response-type table came from this refactor (4afef59c). To apply after
  the removal step: additive for count / proportion / survival differences, refuse delta ≠ 0 and rand intervals for
  incidence, ordinal and rank cases, NEWS entry, golden delta ≠ 0 rand cases re-checked.
- 2026-12-07: **Phase 4 removal step done** (one agent; the R7 gate follows). 70 public names removed (Wald / asymp
  switch 6, likelihood tests 13, parametric bootstrap 5, bootstrap / Bayesian / m-out-of-n 12, subsampling 4,
  randomization 3, rand-bootstrap 3, exact 2, jackknife 4, setters / getters 18): their ~470 member definitions moved
  verbatim (parse-based mover) from `public` to `private` as `<name>_private` (the estimate-type ones folded into the
  vocabulary's `estimate_type_param_bootstrap` / `estimate_type_jackknife_bc` / `estimate_type_jackknife_bias`, R3);
  the stored estimand / estimate-type switches, their setters, the constructors' `estimate_type` (111 signatures) and
  `edi_estimate_type_choices()` / `edi_validate_estimate_type()` / `edi_estimate_context_set_stored()` deleted;
  `set_likelihood_test_variance()` private and its slot out of every memo key (R7). Each removed name is a defunct stub
  (active binding; `edi_defunct_procedure_method`, message names the replacement) installed by the root initialize from
  `unified_api_defunct_table.R`, generated from the migration map (`generate_defunct_procedure_methods.R`), which also
  generates the NEWS migration table (`generate_news_migration_table.R`, 75 rows). Dispatch: procedure keys
  `EDI_PROCEDURE_KEYS` (`<family>[:<mode>]:<verb>`, 49) map to the private methods; `method_defaults` rekeyed by them;
  fields `asymp_native_test` / `asymp_log_rank_test` / `randomization_one_sided` / `randomization_type_dispatch`;
  formals probes replaced by `edi_unified_procedure_takes()` (method_defaults; verified equal on 3,412 class x method
  pairs); generator deleted; frozen fixture refreshed (identical up to the rekey). Static check: literal choice lists
  replaced (rand `alternative`, score-CI `method`, KK GEE / dep-cens `alternative`). Owner rulings applied the same day:
  DECISION-v1.1.0-TODO-299ai (b) `inf$get_supported_values(family, arg, verb, ...)`; DECISION-v1.1.0-TODO-299ah (revised
  ruling: keep table replaced; the shift follows the response type as 1.0.x whatever the estimand, ordinal delta != 0
  and randomization intervals refused with `rand_shift_undefined_for_response_type`; all 503 randomization golden cases
  at delta != 0 / CIs rerun: 383 exact, 7 both-error, 110 ordinal refusals accepted under 299ah, 3 smoothed
  rand-bootstrap CIs on AllSimple* survival pre-existing on HEAD). Tests: 94 deletion rows applied, residue phase4 / other rows 43 deleted + 24 kept on the private
  implementations (`helper-unified-api-removed-method-calls.R`); 28 unified-API files pass except the pre-existing KK
  CLMM score case; golden sample:250 identical verdicts and details before / after each step. Rd / NAMESPACE
  regenerated once from current sources (`fast_roxygenize.R` copy without `compileAttributes`).
- 2026-12-07: **Phase 4 gate (R7 + removal leftovers)** (one agent plus 6 sub-agents; nothing committed). **R7:**
  `capture_unified_api_golden.R` rewritten to translate the 1.0.x corpus through the migration map into verb calls
  (stored as R code, keyed by the resolved spec; translation shared with `gate_unified_api_phase1.R`); 1.0.x capture
  kept as `capture_unified_api_golden_1_0_x.R` + `unified_api_golden.rds`. New baseline `unified_api_golden_verbs.rds`:
  11,989 verb cases from 12,798 1.0.x cases (809 aliases), 8,177 ok / 3,812 refusals, 0 timeouts after redo, 600 reruns
  0 nondeterministic. D2 vs 1.0.x: 8,727 exact, 94 within tolerance, 1,440 both-error, 45 pass_named_method + 35
  accepted_setter_ignored (new gate rules replacing per-id 299i acceptance), 210 accepted exceptions (4 added: sign test /
  Gehan-Wilcoxon nonzero-delta Wald now refused per the registry), 9 new_supports (299ac (2), 299q), 10 flagged
  (3 AllSimple* smoothed rand-bootstrap CIs pre-existing; 4 Newcombe explicit edi_wald() NA instead of an error, the
  validator should refuse; 3 Monte Carlo Bartlett-approx CIs). v1.2.0-TODO-269: 0 cases changed (CR3 SE below the model
  SE on the fixture for all three classes; 99 cases exact). README section "Verb-keyed baseline". **Leftovers:** (a) 62
  message strings rewritten to verb calls plus `edi_procedure_call_label()` / `edi_procedure_display()` for the
  estimate-type gate, NA warnings and assert contexts (internal labels and condition `procedure` fields keep the 1.0.x
  names: KMDiff reads them); (b) 2 used templates fixed, 34 unreferenced deleted, 198 roxygen mentions rewritten;
  (c) ordinal responses drop randomization_ci / randomization_bootstrap_ci (299ah), `edi_unified_has_capability()`
  honours registry exclusions over live gates (DepCens Bayesian bootstrap), ModifiedPoisson / FractionalLogit drop
  likelihood_tests; new `test-unified-api-supports-agrees-with-verb-refusals.R` (every class: supports(cap) iff the verb
  call is not refused, validation-only via a mocked compute step); (d) `testing_type` / `information_preference` slots
  stay: the asymp dispatch of ~30 classes and the work-object pool still read them (needs the test threaded through the
  private implementations); (e) Suite `harness_operation` and `EDI_COMPREHENSIVE_SLOW_PATHS$exact_operations` relabelled
  to procedure labels (typed suffix `:type=` / `,type=`); (f) public-argument fixtures / generator rebuilt from the
  schema (299w (a)), 10 smoke tests pass, generated CSVs 0 old names; (g) the 2 Python failures are a stale installed
  `_core` (built 2026-11-20, before the length checks of e8054fe8), not Phase 4 (596 pass). Vignette trust-table counts
  regenerated. **Full suite (2 cores, one process per file):** testthat 467 files / 2,147 tests: 35 bad, 6 Phase 4
  (fixed, re-run pass), 11 concurrent-transient (pass on re-run), 8 sandbox socket (mirai), 10 pre-existing. Bulk 1,470
  files / 6,297 tests: 155 bad: 73 Phase 4 (72 fixed incl. the vignette; open: `inference-class-registry` method-owner
  baseline needs a reviewed delta), ~74 pre-existing (stale tests from earlier rulings / C++ ports fc14c6d9, b00ad7f9,
  cb97f964 named CIs, 299l, R/EDI/R/graft symlink loop), 9 concurrent-transient, 1 sandbox. Rd regenerated once at the end
  (copy of fast_roxygenize.R without compileAttributes). For the independent review: full diff; Newcombe edi_wald();
  rand_score calibration seeds (299ag `seed = "auto"` draws per call, so rand and rand_score no longer share draws);
  the registry method-owner baseline; slots of (d).
- 2026-12-07: **Phase 4 review fixes** (one agent; nothing committed). (1) jackknife units: named predicate
  `jackknife_unit_design` (block / observation_within_block need blocking, permuted_block SPBR / RandomBlockSize, pair /
  matched_set matching, cluster clustered), evaluated by the validator on `edi_jackknife()`, nested
  `edi_wald(se = edi_jackknife())` and the `jackknife_bc` estimate (`edi_unified_check_value_predicates()`; predicates may
  carry `reason` / `why`); refusals `jackknife_unit_requires_*_design`; `get_supported_values("jackknife", "unit")` omits
  them; a jackknife NA SE carries the jackknife's recorded reason (272d). (2) incidence drops `randomization_bootstrap_ci`
  (`inference_response_type_excluded_capabilities()`, specific refusal `randomization_bootstrap_ci_incidence_not_supported`);
  `smoothed` rand-bootstrap gets predicate `rand_bootstrap_smoothing`; the supports test missed it because it mocks the
  implementation, so a second test runs the real rand-bootstrap CI up to its up-front refusals; capability_matrix
  regenerated. (3) `get_summary()` SE spec = only `compute_se()` arguments (`edi_unified_se_spec_of()`). (4) map column
  `replacement_asymp_native`, generated `EDI_DEFUNCT_PROCEDURE_METHODS_ASYMP_NATIVE`, class-aware stubs (asymp_native_test
  classes name `edi_asymp(test = "native")`), NEWS table rows. (5) verbs no longer get the NA guard (delta = NA ->
  edi_invalid_argument). (6) hook `check_verb_args`: LR param-bootstrap CI B >= 2/alpha - 1 (also on cached
  resolutions). (7) `compute_se(edi_wald(df = ))`: df resolves to "not_applicable" (tests rely on df being accepted, 294g).
  (8) assignment through a stub refused (`edi_defunct_procedure_method_assignment`) for setters / getters, missing privates
  and `compute_asymp_*` where the replacement is `edi_wald()`; `duplicate()` reinstalls the stubs (a clone had plain
  copies, so assignment on a duplicate was silently ignored). (9) `statistic = "studentized"` kept for v1.1.0-TODO-289,
  refused `randomization_studentized_statistic_not_yet_available`. Draws handle: confirmed (recompute under the new model
  state, stored under the old key); now edi_no_draws unless memoized. Tests: test-unified-api-* 31 -> 36 files, NOT_CRAN:
  before 8,421 pass / 1 fail, after 8,687 pass / 1 fail (the same pre-existing KK CLMM score case); golden sample:250
  identical verdicts and details. Rd regenerated once (fast_roxygenize.R copy without compileAttributes).
- 2026-12-07: **Phase 4 closed** (coordinator). Gate: full suites run and triaged (R7 log above); verb-keyed golden
  baseline recaptured (11,989 cases; 10 flagged, all explained: 3 pre-existing smoothed rand-bootstrap CIs, 4 Newcombe
  explicit `edi_wald()` NA vs 1.0.x unclassed error, 3 Monte Carlo Bartlett-approx); independent review done, its 4
  confirmed bugs and 5 contract issues plus the lazy-draws state-key issue fixed with regression tests (unified-API files
  8,687 pass / 1 pre-existing fail under NOT_CRAN; golden sample:250 identical). Open, outside the gate: Newcombe
  `edi_wald()` refuse vs NA (owner); KMDiff native CI duality and PropBetaRegr score p-value (class-level, to check
  against 1.0.x); private `testing_type` / `information_preference` slots still read by ~30 asymp dispatchers; the
  registry method-owner baseline; the 16 callr_reinstall blocks (need an installed build); owner housekeeping (the
  `R/EDI/R/graft` self-symlink, Python wheel rebuild for the e8054fe8 length checks, ~74 stale pre-existing bulk tests).
  Next: Phase 5.
- 2026-12-07: **DECISION-v1.1.0-TODO-299al implemented** (agent). The Wald family's `pre_validate` refuses `edi_wald()`
  with the class SE (`se = "auto"` / `"class_default"`, any df, every verb) on a class declaring `wald_unavailable = TRUE`
  (only `InferenceIncidNewcombeRiskDiff`; the field was declared but unread), `edi_unsupported_procedure` reason
  `wald_no_standard_error_use_native`, naming `edi_asymp(test = "native")` (`edi_unified_wald_refuse_no_class_se()`).
  No declaration changed (fixture untouched): "auto" already resolved to `asymp:native` (CI / p-value) and `jackknife`
  (SE). Kept, pending the owner (DECISION-v1.1.0-TODO-299am): the jackknife-Wald and `supports("wald")` TRUE (the `wald`
  capability also gates `edi_asymp(test = "native")`). `InferenceIncidKKNewcombeRiskDiff` has a real Wald SE: unchanged.
  4 golden cases accepted (`accepted_golden_exceptions.csv`). Test `test-newcombe-edi-wald-refused-names-native-test.R`.
- 2026-12-11: the 16 callr_reinstall residue blocks (10 files) run against the owner-installed build: all pass after 3
  test fixes (dep-cens validator now names the CI bounds, cb97f964; a callr child called the test-only helper
  `edi_test_removed_method()`, now the private implementation; ZIP Wald NA warns on every call per
  DECISION-v1.0.7-TODO-182). Residue CSV: no open rows.
- 2026-12-07..11: **R7 leftovers (d) and the registry method-owner baseline** (agent). (d) The private `testing_type` /
  `information_preference` slots and the `likelihood_test_variance` slot are gone. The resolved test / information /
  variance reach the private implementations as a call-scoped context (`call_testing_type`, `call_information_preference`,
  `call_likelihood_test_variance`, NULL outside a call), the `rand_call_shift` pattern: `edi_enter_asymp_call_context()`
  checks and sets it, and the verb restores it (`edi_unified_with_state()`, `edi_unified_with_lik_variance()`). Readers use
  `edi_call_testing_type()` / `edi_call_information_preference()` / `edi_call_likelihood_test_variance()` (68 + 2 + 3 sites,
  ~30 classes). No explicit argument: the readers are in ~30 `compute_asymp_*_private()` overrides and in helpers far below
  them, and their `(delta)` / `(alpha)` formals are harvested into `method_defaults`. The setters became
  `check_*_private()` (they validate and set nothing); the getters were removed; the class default is the constant
  `likelihood_test_variance_default`. The likelihood-test memo is tagged with the information / variance it was built
  under and is dropped when that changes. Switches were removed from the validation-cache keys; the pool key takes them
  from the resolved spec, and work objects check them once and no longer store them. Test shims in
  `helper-unified-api-removed-method-calls.R` (both copies). Verified: unified-API files before / after identical
  (11,886 -> 12,014 expectations; only the KK CLMM score case, v1.1.0-TODO-300, fails); 86 bulk files identical;
  `gate sample:250` identical; 3,121 asymp / Wald / param-bootstrap / randomization-CI golden cases before vs after:
  3,108 bit-identical. The rest are 4 Newcombe refusals (299al), 2 driver timeouts, and 7 Monte Carlo / separated-fit CIs
  that change between fresh processes on the unchanged tree too. **Registry baseline:** a reviewed v1.1.0-TODO-299 block
  was added to `inference_component_expect_reviewed_registry_baseline()`: the 70 stub names, the moves to `_private` /
  special names / `check_*`, the root verbs, and 8 cited helpers. The comparison still fails, on purpose, with deltas
  that v1.1.0-TODO-299 does not explain and that are left for review. 409 rows were already failing at fc14c6d9:
  `permutations_for_delta`, `rand_draws_depend_on_delta`, the `_generic` methods moving from public to private on
  13 classes, single-class helpers, the quantile classes losing Jackknife, RobustPoisson's sandwich helpers, and 2
  `initialize`. Also left: rand-score (v1.1.0-TODO-296 / 300e), v1.1.0-TODO-294 Wald parts, v1.1.0-TODO-302 GEE guards,
  v1.0.7-TODO-48 bandwidth, the uncited `param_bootstrap_estimate_refit_separated`, and `check_testing_type_private`
  on the 5 g-comp classes, which follows an unreviewed public `set_testing_type`. The call-graph acceptance test still
  errors before its comparison: the `define_incidence_likelihood_class` parser gap, open since adffe077.
- 2026-12-11: **Registry method-owner baseline accepted** (agent, owner request). The 1,026 flagged rows were
  checked against their TODOs and introducing commits, and reviewed-delta blocks were added to
  `inference_component_expect_reviewed_registry_baseline()`, one per group, with row counts pinned:
  - v1.0.7-TODO-226 (206 rows);
  - v1.1.0-TODO-300 with v1.1.0-TODO-296 and DECISION-v1.1.0-TODO-300e (480);
  - v1.0.7-TODO-48 (99);
  - v1.0.7-TODO-146 (40; the uncited `param_bootstrap_estimate_refit_separated` is that TODO's per-class
    separated-refit hook, from docs-scenario finding F8);
  - v1.1.0-TODO-294 (25, plus 2 RobustPoisson R helpers removed by the C++ port, plan TODO-13);
  - DECISION-v1.1.0-TODO-294l (1);
  - v1.1.0-TODO-302 (8);
  - v1.0.7-TODO-138 then v1.1.0-TODO-299 (5 g-comp `check_testing_type_private`);
  - 12 single-class helpers (v1.0.7-TODO-234 / 235 / 240 / 252 / 98 / 152, v1.1.0-TODO-272);
  - DECISION-v1.1.0-TODO-272f (19 `*_generic` aliases moved from public to private, 64 rows each way);
  - DECISION-v1.1.0-TODO-272h (2 `initialize`);
  - DECISION-v1.0.7-TODO-156 (6 quantile classes drop the Jackknife component and its 3 private methods; deliberate,
    owner 2026-12-03).

  `test-inference-class-registry.R` passes in full. The call-graph acceptance test still errors before its
  comparison: its AST parser only recognizes `define_inference_class()` / `R6Class()` calls, so the 2 classes built by
  `define_incidence_likelihood_class()` have no parsed definition. A fix would expand that factory's body with its
  arguments substituted; this is not trivial and is left open.
- 2026-12-11: **DECISION-v1.1.0-TODO-306 (a)** (agent). `InferencePropBetaRegr` and
  `InferencePropZeroOneInflatedBetaRegr` gain "fisher" in their declared `information` values (both estimands), and
  "auto" resolves to it for `edi_asymp(test = "score")` and the score CI (`supports_fisher_information()` TRUE; the
  spec's `fisher_information(fit)` returns the C++ fit's new `expected_information` field). `edi_wald()` and the Wald
  SE still use the observed information. Frozen class-support fixture refreshed (only these two classes' `information`
  / `information_by_estimand` changed). Golden: 12 verb cases changed by design (accepted, 18 1.0.x ids); 253 of the
  two classes' 273 cases bit-identical, the other 8 differ on the unchanged tree too. Takes effect after the owner's
  rebuild (v1.1.0-TODO-306).
- 2026-12-11: **DECISION-v1.1.0-TODO-299am (d)** (agent). The overloaded `wald` capability is split. A new
  capability `asymptotic_inference` (the class offers `edi_asymp()`'s own asymptotic test: native, log-rank) is
  provided next to `wald` by every component that provided `wald` (Wald, SimpleMeanDifference, the KK g-computation
  component, KKGEE, KKGLMM) and by `InferencePropGCompMeanDiff`'s class capabilities; `wald` now means only "has a
  Wald SE". `InferenceIncidNewcombeRiskDiff` excludes `wald` (EDI_INFERENCE_EXCLUDED_CAPABILITIES, reason
  `wald_no_standard_error_use_native`), so `supports("wald")` is FALSE; its default stays `asymp:native`, the
  jackknife-Wald stays. Switched to `asymptotic_inference`: the asymp family's `capability` hook (native / log-rank),
  the base `compute_asymp_*_private()` refusals, `run_all_inference()`'s "wald" (asymptotic default) sentinel, and
  the simulation framework's asymptotic gate. Kept on `wald`: the wald family hook, the live-support default
  procedure / SE (a Wald SE), the nonzero-delta table keys and reason codes. `public_methods_for_capability` split
  (`wald`: `compute_wald_*`, `asymptotic_inference`: `compute_asymp_*`). The class-support field `wald_unavailable`
  is removed (the Wald refusal reads "asymptotic_inference without wald"); every declaration with `wald` gains
  `asymptotic_inference`; frozen fixture refreshed (only those two changes). Only Newcombe's `supports()` changed.
- 2026-12-11: **Phase 4 closed, confirmed** (coordinator, owner request). The phase table's "[open]" on the independent
  review was stale: the review ran and its findings were fixed on 2026-12-07 ("Phase 4 review fixes" above). Every item
  the 2026-12-07 close left "open, outside the gate" is now resolved: Newcombe `edi_wald()` (DECISION-v1.1.0-TODO-299al
  refuse; follow-up 299am capability split in progress), KMDiff duality (DECISION-v1.1.0-TODO-307, docs), PropBetaRegr
  score p-value (DECISION-v1.1.0-TODO-306, C++ awaits the owner's rebuild), the `testing_type` /
  `information_preference` slots (removed), the registry method-owner baseline (accepted), the 16 callr_reinstall blocks
  (pass on the installed build). Not re-reviewed: the post-review changes (slot removal, 306, 299al, 299am, 311a/b/d)
  had their own tests and golden checks but no independent review. Owner housekeeping unchanged (`R/EDI/R/graft`
  self-symlink, Python wheel rebuild, ~74 stale pre-existing bulk tests). Next: Phase 5.
- 2026-12-11..12: **Full test suite run and triage** (agent, owner request; nothing committed). One R process per file, 2 cores,
  `load_all(compile = FALSE)`. testthat 479 files / 2,208 tests: 17 bad (8 sandbox mirai sockets, 9 stale tests, all
  fixed); bulk 1,490 files / 6,424 tests: 77 bad, including the ~74 pre-existing stale tests. Fixed in tests (~60 files),
  each citing the ruling: named CIs (DECISION-v1.1.0-TODO-292), once-per-call warnings (DECISION-v1.0.7-TODO-234,
  299af), delta as a real-line shift (299l), 299am `asymptotic_inference`, 299x, 306, C++ ports of the CR2 / sandwich
  helpers (fc14c6d9), DECISION-v1.0.7-TODO-254 reducer mocks, v1.0.7-TODO-50 / 42 / 127, the Phase 4 review fixes
  (1, 2, 5, 6, 7, 8) and unversioned changes in e8054fe8 / 4afef59c / 5927ab99. Package fixes: trailing "|" in the
  m-out-of-n / subsampling cache keys; `edi_ordinal_cumulative_data_separated()` reported separation on uncentred
  covariates (now centres and scales the covariate columns, verdict-invariant). Open: DECISION-v1.1.0-TODO-299ao
  (rand_score draws, written up), the user-facing internal-reference scan (27 runtime strings, 262 doc lines), the
  call-graph parser gap, the fork-timeout test (rand now finishes within 3 s). The final re-run was stopped when
  `load_all()` began failing on another session's in-progress edit (`InferenceContinKKOLSOneLik` undeclared private
  collision `get_score_test_information_matrix`); the changed files were each verified individually before that.
- 2026-12-12: **v1.1.0-TODO-313: information-matrix policy and provenance in the registry** (agent, owner request;
  nothing committed). `EDI_INFORMATION_POLICY` (procedure x {matrix, evaluated_at, user_choice, fallback}: Wald SE /
  test / CI observed at the MLE; score test at the null fit, score CI at the null fit of each delta, class default)
  and `EDI_INFERENCE_INFORMATION_PROVENANCE` (per likelihood class: what the fisher / observed / legacy hooks return,
  `equal_where`, `at_boundary`) in `inference_class_registry.R`, read through `edi_information_policy()`,
  `edi_information_source_for()`, `edi_information_class_default()`, `edi_information_offers_fisher()` and
  `edi_information_offered()`. The Wald SE, `get_information_matrix()`, the score-test information, the default
  source, the off-optimum fallback, the KK pass-through preferences and the 39 class-support `information` (7
  `information_by_estimand`) fields read it; the 12 `supports_fisher_information()` overrides and the KK OLS
  score-information override are gone. Static check `test-information-policy-registry-single-source.R`; numerical
  label test `test-information-provenance-labels.R` (40 classes, MLE and null fit; no new mislabel). Golden gate
  sample:250 identical before / after; frozen class-support fixture unchanged. Pending: DECISION-v1.1.0-TODO-313a
  (seven equal-by-theory classes not offering "fisher"), -313b (`edi_wald(information = )` is a hidden no-op).
- 2026-12-12: **DECISION-v1.1.0-TODO-313a (a) implemented** (agent). The seven equal-by-theory classes (OLS, Lin, KK
  OLS OneLik, the three KK conditional-logit classes, adjacent-category logit) offer "fisher" and "observed" (withheld
  entries dropped; frozen class-support fixture refreshed for those seven `information` fields only). Where the
  provenance says the two are equal by theory everywhere (these seven, Poisson, logistic, `edi_information_equality_note()`),
  `edi_unified_info_source()` adds `information_note` to the result's diagnostics; `procedure_used()` carries it as an
  attribute, `format.edi_result()` prints an `information:` line and `get_summary()` lists it in its notes.
- 2026-12-12: **DECISION-v1.1.0-TODO-313b (a) implemented** (agent). `edi_wald(information = "fisher")` is a real choice:
  on the classes whose Fisher hook is the expected information (probit, log / identity binomial, hurdle NB, the four
  cumulative links, beta, ZOIB) `compute_se()`, the Wald CI and p-value come from the Fisher hook at the MLE
  (`edi_unified_wald_fisher_dispatch()`, registry `EDI_INFORMATION_POLICY$wald_*$user_choice = TRUE`); "auto" /
  "observed" unchanged; equal-by-theory classes keep the class numbers with the 313a note; refused without an expected
  information, with a sandwich SE, and on a marginal estimand (delta-method SE). 8 golden rows accepted (cumulative-link
  Wald under information_preference = "fisher"). Finding: the log- and identity-binomial class SE is the IRLS expected
  information (documented exception), so all three values give that SE there.
- 2026-12-13: **Phase 5 started** (Claude, owner request "do phase 5 of the unified api"; owner scope the same day: do
  the first flip now, record the other three as blocked). One agent, in the shared checkout; nothing committed.
  - **Flip 1, DECISION-v1.1.0-TODO-299g: built.** `R/EDI/R/unified_api_draw_defaults.R` holds every "auto" draw
    count: bootstrap families (ordinary, Bayesian, m-out-of-n, subsampling) 999 for a p-value (SE: 501, see the
    2026-12-15 299aq note below), and for an
    interval `B = 25 / (alpha / 2) - 1` (50 per tail for BCa / studentized / bootstrap-t / symmetric percentile-t:
    1999 at alpha = 0.05); `edi_rand_bootstrap()` and `edi_randomization()` 999 / 1999; `edi_param_bootstrap()` 199
    and the Monte Carlo Bartlett 99 unchanged. Exact enumeration: new `edi_randomization(enumeration = "auto" |
    "exact" | "monte_carlo")`; "auto" enumerates when no `r` / `permutations` is given, the design's law is uniform
    over a listable set (iBCRD, fair Bernoulli, Blocking / Cluster with a fixed number treated, BinaryMatch), and N_W
    (the number of assignments the design can make; owner notation 2026-12-15) is at most the Monte Carlo r, or at
    most 10,000 for a cheap statistic (score; the closed-form classes of `EDI_RAND_CHEAP_REFIT_STATISTIC_CLASSES`, the
    R6 cost guard); an interval also needs N_W - 1 >= its minimum r. Under "exact" `r = N_W - 1` and `generate_permutations()` returns every assignment but the realized one (call-scoped
    `private$rand_call_enumeration`, set by `edi_unified_with_state()`; sequential-MC early stopping off), so
    p = b / N_W. Plumbing: the resolved `B` / `r` are now always passed to the private implementations (their own
    defaults stay 501, now reached only by internal callers); an interval's resolution is keyed on its alpha
    (`edi_unified_validate_cached()`), and alpha reaches the resolve hooks (`call_info$alpha`). Judgment calls filed
    as DECISION-v1.1.0-TODO-299aq, ruled 2026-12-15: the bootstrap SE keeps 501; new
    `edi_randomization(max_N_W_exact_enumeration = 10000L)`, the "auto" limit for a cheap statistic (for any other,
    the smaller of it and the Monte Carlo r); explicit "exact" lists up to max(100,000, the cap); the schema's count
    check now honours a `lower` above 1. Test `test-unified-api-draw-defaults-and-exact-enumeration.R` (score and refit
    exact p-values equal brute force; each enumeration is distinct, contains the realized assignment and covers the
    design's own draws). NEWS (Changes that alter results), `edi_wald.Rd` hand-edited, schema contracts CSV
    regenerated (one row). Gates run 2026-12-13 to 2026-12-15 (working tree loaded with `load_all(compile = FALSE)`
    from a copy, against a HEAD copy with the same `EDI.so`):
    - Tests: the 42 unified-API files (8,997 expectations) pass; the 124 other files that use default draws (30,020
      expectations) pass except two failures that reproduce on HEAD (the mirai-socket test in
      `test-bayesian-bootstrap.R`, a gitignored `_problems/` fragment).
    - Golden sample: of 187 explicit-B / r cases, 20 differ from the 2026-12-07 snapshot, identically on HEAD; 299g
      moves none.
    - Calibration subset (`run_calibration_study.R`, null, 400 reps): continuous / incidence / count / survival
      iBCRD n = 50, continuous BinaryMatch n = 50, continuous iBCRD n = 200. Rand size at 0.05 per class x formula
      row: median 0.045-0.051, none above 0.075. Against HEAD on the same seeds (continuous and incidence iBCRD n = 50;
      the HEAD run was stopped for memory after two units): every non-rand row identical (32,000), pooled rand size
      0.062 vs 0.060, rand p-value correlation 0.996. The study's smallest n (50) never enumerates.
    - Exact enumeration size check (2,000 null reps per cell, `auto` resolving to exact): iBCRD n = 12 (r = 923)
      AverageDiff 0.0485 / 0.1065 and OLS refit 0.0470 / 0.1015 at 0.05 / 0.10; BinaryMatch n = 20 (r = 1023)
      0.0495 / 0.1025; fair Bernoulli n = 10 (r = 1023) 0.0441 / 0.0882 (conservative; 5 reps NA where the realized
      assignment put everyone in one arm).
    - Path audits: output from the working tree is byte-identical to the HEAD copy's on the same results (compare
      PASS). Against the committed report the compare fails (670 rows) because the local gitignored comprehensive
      CSVs (2026-12-06) are a smaller set than the report was built from; the release run needs regenerated results.
    - Benchmarks: not run (host load average 12-23 throughout; the gate needs < 1). Python benchmark not needed for an
      R-only change.
  - **Flip 2, v1.1.0-TODO-294 tier SE defaults + v1.1.0-TODO-55: partly done before Phase 5, rest blocked.** Tiers 1-2
    (and CR2b on cluster / pair designs for them) flipped 2026-12-12 (HC plan TODO-10 progress note). Tiers 3-4 flip
    only when their SE types ship (HC plan rollout rule: a class switches in the change that ships its type): tier 3
    waits on HC plan TODO-2 to TODO-6, tier 4 on TODO-11 / TODO-12; the resampling families' studentized
    `se = "auto"` waits on HC plan TODO-7.
  - **Flip 3, robust `edi_asymp(variance = "auto")` (DECISION-v1.1.0-TODO-294d): blocked.** Needs robust likelihood
    tests per class (only HurdlePoisson and ZIP have per-unit scores today; the rest come with HC plan TODO-17 to
    TODO-22) and the n = 50 calibration check per class and statistic (HC plan TODO-25).
  - **Flip 4, studentized randomization default (v1.1.0-TODO-289 plan TODO-8): blocked.** The statistic is not built
    (plan TODO-2 to TODO-7; `statistic = "studentized"` is still refused). Ruled 2026-12-13
    (DECISION-v1.1.0-TODO-299ap): once built, it takes precedence over the score default (DECISION-v1.1.0-TODO-300w)
    on the 289b classes.
  - The LR-vs-score calibration check (DECISION-v1.1.0-TODO-299d "Watch") is not run yet.
- 2026-12-15: **Phase 5 closed on flip 1** (owner, DECISION-v1.1.0-TODO-299ar). Flips 2–4 are handed to the plans
  they wait on, each landing in the change that makes it possible, as its own commit with a calibration subset after
  it (path audits and benchmarks at the release run): flip 2 in `hc_sandwich_standard_errors_all_classes.md` TODO-10
  (tiers 3–4 with TODO-2 to TODO-6 / TODO-11 / TODO-12, the resampling `se = "auto"` with TODO-7), flip 3 in that
  plan's TODO-25, flip 4 in `studentized_randomization_test_weak_null.md` TODO-8. R6's order becomes the order they
  ship in. Left under v1.1.0-TODO-299: plan TODO-10 / TODO-12, committing flip 1.
- 2026-12-15: the DECISION-v1.1.0-TODO-299d "Watch" check (LR vs score null size, 44 cells of the Phase 5 calibration
  subset): score is not clearly better anywhere, so `edi_asymp(test = "auto")` stays `"lik_ratio"`; numbers in the
  decision's Watch line.
