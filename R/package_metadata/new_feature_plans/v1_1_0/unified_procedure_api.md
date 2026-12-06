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
- `estimate_type` is a string (`"raw"`, `"param_bootstrap"`, `"jackknife_bc"`, later `"cox_snell"`, and `"firth"` only
  if [DECISION-v1.1.0-TODO-5i](../../future_release_plans/PENDING_DECISIONS.md#DECISION-v1.1.0-TODO-5i) (pending)
  puts Firth on this axis) or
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
| `estimate_type` | "auto" | "raw", always (DECISION-v1.1.0-TODO-299c); Firth and the other corrections are opt-in |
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
| `r` (randomization) | "auto" | **exact enumeration** when the design's number of distinct assignments is at most 10,000; otherwise 999 draws for p-values and 1999 for CIs (the inversion uses the same draws at every delta) |
| `edi_randomization(type, statistic)` | "auto" | `type`: "standard"; `statistic`: the class's 1.0.x statistic ("estimate" or "class_statistic"), or "studentized" where v1.1.0-TODO-289 makes it the default |
| `edi_randomization(ci_search)` | "auto" | today's `ci_search_control = NULL` |
| `edi_jackknife(unit)` | "auto" | today's `unit = "auto"` |
| `seed` | "auto" | the object's seed (`set_seed()` / the constructor's seed); if none was set, one integer is drawn from the session RNG **once per object** and stored, so every resampling call on the object uses the same stream unless given its own seed. This makes a bare p-value and a bare CI use the same draws, so they agree |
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
- LR / score / gradient / Bartlett: not offered for β_j (Wald shown, with a footnote).
- Randomization: never on a β_j row; a randomization procedure fills only the treatment row and the β_j rows fall back
  to Wald, with a footnote.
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

**Removed in 1.1.0** (no deprecation period, DECISION-v1.1.0-TODO-299b). Each removed public method is replaced by a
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
- [ ] TODO-2: The registry's family schema and class-support tables (§4c), the named predicates, `edi_validate_call()`
  and `edi_resolve_spec()`, and the spec constructors validated only from the schema; registry fields
  `default_procedure` and per-family supported values for every class, moved out of today's literal `match.arg()` /
  `assert_choice()` lists (generated from today's `type = NULL`
  resolutions, so resolution reproduces 1.0.x defaults before the 299g default changes are applied). Tests: every exported class resolves
  `"auto"` for each verb to a concrete spec, deterministically.
- [ ] TODO-3: `edi_result` class, `procedure_used()`, `resampled_draws()`, `test_statistic()` and `estimated_bias()` accessors, print methods.
- [ ] TODO-4: The four verbs plus `get_summary()` on the root class, dispatching to today's private implementations.
  Golden tests: for every class and every family, the verb with an explicit spec equals today's method with the same
  seed and tuning, under the D2 rule (numerical equivalence, not bit-for-bit; owner 2026-10-15).
- [ ] TODO-5: Memoization keyed on the resolved spec (§8); remove the state slots; `clear_cache()` / `cache_size()`.
  Tests: repeated identical calls hit the cache; any changed argument misses; p-value and CI share draws.
- [ ] TODO-6: Per-call `estimate_type` and `estimand` threaded into the worker hooks and the marginal-estimand
  paths; delete the stored switches (`estimate_type`, `estimand`) and the constructor argument (revision of 5a / 5b);
  registry entries for each family's supported estimands. Tests carried over from `test-estimate-type-switch-drives-estimate-and-resampling.R`.
- [ ] TODO-7: Remove every old public procedure method, setter and the constructor's `estimate_type` argument;
  add the defunct stubs and the old → new migration table (one map drives both). Test: every stub errors with
  `edi_defunct_procedure_method` and its message names a replacement that runs.
- [ ] TODO-7b: One-sided p-values per §4b: the signed statistic and single-tail rule in each family's private
  implementation, the registry's `one_sided` capability per family and type, refusals for the Bartlett variants and
  the symmetric types. Tests: direction consistency and duality (§4b rules) for every family on one class each; the
  randomization path unchanged.
- [ ] TODO-8: `get_summary()` per §7 (folds in v1.1.0-TODO-298 parts 2 and 3 if those have not shipped).
- [ ] TODO-9: Migrate Suite, the simulations framework, comprehensive tests, calibration harness and benchmarks to spec
  lists; one-time CSV column rename map.
- [ ] TODO-10: Rd (spec pages, verb pages, class pages slimmed), vignettes, README, NEWS.
- [ ] TODO-11: Python mirror.
- [ ] TODO-12: Remove the defunct stubs in a later release (no fixed date; they cost nothing to keep).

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
| **4. Removal** | 1 | Delete the old methods and setters, add the defunct stubs from the migration map, the static check for literal choice lists, the NEWS migration table; regenerate the Rd once (TODO-7, TODO-10). Plus the roadmap-audit additions R1–R5 and R7 below (owner 2026-12-06). | Full test suite in shards at 2 cores; independent review of the full diff; verb-keyed golden snapshot recaptured (R7) |
| **5. Default flips** | 1 | Apply every ruled default change, each as its own commit in this order (R6): DECISION-v1.1.0-TODO-299g (higher `B` / `r`, exact enumeration with the cost guard); the v1.1.0-TODO-294 tier SE defaults (that plan's TODO-10) together with v1.1.0-TODO-55 (CR2 on cluster designs, folded into 294 tier 4); robust `edi_asymp(variance = "auto")` (DECISION-v1.1.0-TODO-294d, `hc_sandwich_standard_errors_all_classes.md` TODO-25); the studentized randomization statistic default (v1.1.0-TODO-289 plan TODO-8). Run the LR-vs-score calibration check from the DECISION-v1.1.0-TODO-299d "Watch". | Calibration subset after each commit; path audits and benchmarks (release gates) |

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
  Rule for where a parameter lives: one that changes the fitted model (`moderator`, arm choices, penalties) is a
  constructor argument in the state key (R5); one that selects a target from one fit (time point, RMST horizon `tau`,
  quantile level, subgroup level, competing-risk cause, reference exposure, target population) is an estimand argument.
  Examples: `edi_estimand("survival_diff_at", time = 12)`, `edi_estimand("subgroup", level = "A")`. Phase 4 builds the
  spec and registers today's estimands (none takes an argument yet); parameterised estimands are added by the plans
  that need them. RMST `tau` stays a constructor argument until such a plan moves it.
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
  option that changes fitted values (fit penalties such as Firth or ridge, `moderator`, `tau`, arm choices, jitter
  replicates, multistart settings) is returned by `unified_state_key()` and so enters both the memo key and the
  cross-object resolution cache; `optimization_alg` / `harden` move there too. Test: a registry check that every
  such constructor argument appears in the state key.
- **R6. Phase 5 lists every ruled default change, one commit each, and the exact-enumeration rule gets a cost guard.**
  See the Phase 5 row. Enumeration (299g) applies only when the number of assignments is at most the Monte Carlo `r` it
  replaces, or at most 10,000 when the class's statistic is registered as cheap (closed-form or one-step; not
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
  ContinLin, ContinOLS, OrdinalKKGLMM, WeibullRegr (rel 0.001-0.026), independent of family (e)'s change; under
  investigation (agent H). Suite / SimulationFramework long-format reshape (DECISION-v1.1.0-TODO-299y) started (agent G).
